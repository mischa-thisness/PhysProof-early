#!/usr/bin/env python3
"""
smoke-session-svg.py — validate session SVGs for template-smell, overflow,
text collisions, and layout-band straddling.

Non-blocking warnings (exit 0) so it can be wired into end-session.sh without
breaking the end flow. Flags:

  - nested translate+scale groups whose content bbox escapes the viewBox
  - any <g transform="scale(N)"> with N > 20 (the buddy_scale = 26 signature)
  - speech-bubble-shaped rects inside the phase-topology-ring zone
  - pairs of <text> elements whose bounding boxes overlap (session-294 bug:
    left-panel header at translate(40,78) crashed into right-panel header
    at translate(390,78))
  - <text> baselines sitting inside a layout-band gutter on 900x300 SVGs
  - <text> font-size below the 8pt floor (readability)
  - OVERSIZE: an emitted strip (900x70 / 360x150 / 900x120 feature) over the
    4000-byte message cap (the old fireworks bug — the API truncates and it
    renders garbled)
  - MOBILE-ILLEGIBLE: a portrait variant (viewBox width <= 480) whose text
    falls below the legibility floor after the phone-column down-scale
  - HONESTY-MISMATCH (--check-generators): a non-genuine target rendered as PROVED

2026-06-16 additions (see docs/SVG-PROTOCOL.md):
  - UNSAFE-ANIMATION: <script>/foreignObject/on*=/javascript: — ALWAYS blocking
    (the dashboard sanitizer strips it; the art renders broken / is unsafe)
  - MOBILE-TWIN-MISSING: a text-bearing 900x300 canvas with no session-NNN.mobile.svg
  - HONESTY-BADGE-MISMATCH: a named non-genuine result dressed up as PROVED/QED
  - PRINCIPLE-CAPTION-MISSING: no plain-language "why" caption / annotated arrows
  - LAYOUT-SKETCH-ABSENT / -MISSING-ROW: the mandatory <!-- LAYOUT … --> block
  - STRUCTURAL-DUP: skeleton >=82% similar to a recent session (recycled scaffold)
  - LOW-CONTRAST: text vs background below WCAG 3.0
  - UNIQUENESS-COLLISION / PRINCIPLE-ECHO / HONESTY-ANIM (--check-generators)

Usage:
    python3 scripts/smoke-session-svg.py              # check all JOURNAL/session-*.svg
    python3 scripts/smoke-session-svg.py --latest     # check only the most recent
    python3 scripts/smoke-session-svg.py PATH.svg ... # check specific files
    python3 scripts/smoke-session-svg.py --strict ... # exit 1 on a real bug
    python3 scripts/smoke-session-svg.py --counts ... # one-line count summary, exit 0
    python3 scripts/smoke-session-svg.py --mobile-width N ...  # phone column width (default 360)
    python3 scripts/smoke-session-svg.py --check-generators   # drive + check the strip generators
    python3 scripts/smoke-session-svg.py --heartbeat-svgs     # validate heartbeats.json SVGs (advisory)
  Opt-in strict gates (grandfathered — apply only to the file under test):
    --require-twin       block on MOBILE-TWIN-MISSING
    --require-sketch     block on LAYOUT-SKETCH-*
    --require-contrast   block on LOW-CONTRAST
"""
import re
import sys
import glob
import xml.etree.ElementTree as ET
from pathlib import Path

VIEWBOX_RE = re.compile(r'viewBox\s*=\s*"([-\d.\s]+)"')
NESTED_RE = re.compile(
    r'<g\s+transform="translate\(([-\d.]+)\s*,\s*([-\d.]+)\)"[^>]*>\s*\n'
    r'\s*<g\s+transform="scale\(([-\d.]+)\)"'
)
CONTENT_RE = re.compile(
    r'<(?:ellipse|circle|rect|path|line|polygon|text)\b[^/>]*'
    r'(?:cx|x|x1)\s*=\s*"([-\d.]+)"[^/>]*'
    r'(?:cy|y|y1)\s*=\s*"([-\d.]+)"'
)
RECT_RE = re.compile(
    r'<rect\s+x="([-\d.]+)"\s+y="([-\d.]+)"\s+width="([-\d.]+)"\s+height="([-\d.]+)"'
)


def parse_viewbox(text):
    m = VIEWBOX_RE.search(text)
    if not m:
        return None
    parts = m.group(1).split()
    if len(parts) != 4:
        return None
    return tuple(float(p) for p in parts)


def local_bbox_estimate(group_body):
    xs, ys = [], []
    for m in CONTENT_RE.finditer(group_body):
        xs.append(float(m.group(1)))
        ys.append(float(m.group(2)))
    if not xs:
        return None
    # Include a rough radius/size pad so ellipses/circles don't clip.
    pad = 2.0
    return (min(xs) - pad, min(ys) - pad, max(xs) + pad, max(ys) + pad)


# --- Text layout checks ------------------------------------------------------
# Added after session 294 shipped with three overlapping layout bands. The
# deprecated-template checks above don't see modern hand-composed bugs:
# pairs of <text> elements whose estimated bboxes collide, or text baselines
# inside the conventional band gutters.

# 900x300 session SVG convention: title / art-body / metrics / attribution
# bands with narrow gutters between. Text whose baseline lands in a gutter is
# a strong signal the layout is wrong (or at least under-spaced).
BAND_GAPS_900x300 = [
    (50, 60, "title/art"),
    (225, 235, "art/metrics"),
    (278, 285, "metrics/attribution"),
]

FONT_SIZE_FLOOR = 8.0         # anything smaller is flagged as unreadable
CHAR_WIDTH_FACTOR = 0.55      # monospace+sans average; conservative overestimate
OVERLAP_Y_FACTOR = 1.5        # how close in y to consider "same row"
OVERLAP_X_PAD = 8.0           # horizontal clearance required between text boxes

# Generated-strip checks (2026-06 overhaul). The dashboard API truncates
# SVG-bearing event messages at 4000 bytes (routes.js msgLimit); the old
# celebration generator emitted ~16-27 KB, so strips arrived garbled. Only the
# *emitted* strips are message-capped — briefing/celebration (900x70) and their
# 360x150 mobile twins; session art (900x300) and heartbeat art ride other
# pipelines with much larger caps, so OVERSIZE is scoped to strip dimensions.
LEVELS = ("intuitive", "undergrad", "grad")
VIEWPORTS = ("desktop", "mobile")
SVG_BYTE_BUDGET = 3980   # under routes.js msgLimit=4000. The cap counts UTF-16
                         # code units; our UTF-8 byte count is >= that, so a strip
                         # under this byte budget is always under the real cap.
# Portrait variants (viewBox width <= this) are shown at the phone column width;
# their text must clear the legibility floor after the container down-scales.
MOBILE_VARIANT_MAX_W = 480
MOBILE_PX_FLOOR = 8.0
MOBILE_WIDTH = 360            # assumed phone column width (overridable: --mobile-width)


def _is_strip(vb):
    """A message-emitted strip: 900x70 desktop, <=360x<=160 mobile twin, or the
    900x120 keystone *feature* strip (2026-06-16). All three are emitted to the
    live feed and share the 4000-byte message cap."""
    if vb is None:
        return False
    w, h = int(round(vb[2])), int(round(vb[3]))
    return h <= 70 or (w <= 360 and h <= 160) or (w == 900 and h <= 130)

_TRANSLATE_RE = re.compile(
    r'translate\(\s*([-\d.]+)\s*(?:[,\s]+\s*([-\d.]+)\s*)?\)'
)


def _parse_translate(transform_str):
    if not transform_str:
        return 0.0, 0.0
    m = _TRANSLATE_RE.search(transform_str)
    if not m:
        return 0.0, 0.0
    tx = float(m.group(1))
    ty = float(m.group(2)) if m.group(2) is not None else 0.0
    return tx, ty


def _strip_ns(elem):
    # ElementTree adds {namespace} prefixes; drop them for simple tag matching.
    for e in elem.iter():
        if isinstance(e.tag, str) and '}' in e.tag:
            e.tag = e.tag.split('}', 1)[1]


def _sanitize_for_xml(text):
    """Escape stray '<' / '>' / '&' inside double-quoted attribute values.
    Hand-authored SVGs sometimes include raw comparison operators in aria-
    labels (e.g., V<=0.5 in session 294); strict XML parsers reject these,
    but the browser renders fine. Escaping those characters lets our layout
    checks still run without nagging the author to fix the markup first."""
    def fix(m):
        s = m.group(0)
        return (s
                .replace("&", "&amp;")
                .replace("&amp;amp;", "&amp;")     # idempotent guard
                .replace("&amp;lt;", "&lt;")
                .replace("&amp;gt;", "&gt;")
                .replace("&amp;quot;", "&quot;")
                .replace("&amp;#", "&#")
                .replace("<", "&lt;")
                .replace(">", "&gt;"))
    return re.sub(r'"[^"]*"', fix, text)


def _collect_texts(text):
    """Return list of dicts with resolved absolute (x_left, x_right, y, fs,
    content) for every <text> in the SVG. Walks the element tree, maintaining
    a translate-stack and inherited font-size / text-anchor."""
    try:
        root = ET.fromstring(text)
    except ET.ParseError:
        try:
            root = ET.fromstring(_sanitize_for_xml(text))
        except ET.ParseError:
            return None
    _strip_ns(root)

    texts = []

    def walk(node, ox, oy, fs_inh, anchor_inh):
        # Skip subtrees that don't render visible layout text.
        if node.tag in ("defs", "style", "title", "desc", "metadata"):
            return
        tx, ty = _parse_translate(node.get("transform", ""))
        nox, noy = ox + tx, oy + ty
        fs_attr = node.get("font-size")
        try:
            fs = float(fs_attr) if fs_attr else fs_inh
        except ValueError:
            fs = fs_inh
        anchor = node.get("text-anchor", anchor_inh)

        if node.tag == "text":
            try:
                x = float(node.get("x", "0") or 0)
                y = float(node.get("y", "0") or 0)
            except ValueError:
                x, y = 0.0, 0.0
            # ''.join(itertext()) absorbs <tspan> content too.
            content = "".join(node.itertext()).strip()
            if content:
                width = len(content) * fs * CHAR_WIDTH_FACTOR
                abs_x = nox + x
                abs_y = noy + y
                if anchor == "middle":
                    x_left = abs_x - width / 2
                elif anchor == "end":
                    x_left = abs_x - width
                else:
                    x_left = abs_x
                texts.append({
                    "x_left": x_left,
                    "x_right": x_left + width,
                    "y": abs_y,
                    "fs": fs,
                    "content": content[:60],
                })
            # Don't recurse into <text> children (tspans already absorbed).
            return

        for child in node:
            walk(child, nox, noy, fs, anchor)

    walk(root, 0.0, 0.0, 12.0, "start")
    return texts


def check_text_layout(text, vb):
    """Return findings about text collisions, gutter placement, and font-size
    floor violations."""
    findings = []
    texts = _collect_texts(text)
    if texts is None:
        findings.append("  PARSE-ERROR: ElementTree could not parse SVG")
        return findings

    # Pairwise collision detection. Vertical bbox = [y - 0.75*fs, y + 0.25*fs]
    # (ascender up, descender down). Allow 3px leading slack between rows.
    # Texts sharing a baseline (|Δy| < 2) are treated as intentional inline
    # splits: they're allowed to abut horizontally without the 8px pad.
    for i, a in enumerate(texts):
        a_top = a["y"] - 0.75 * a["fs"]
        a_bot = a["y"] + 0.25 * a["fs"]
        for b in texts[i + 1:]:
            b_top = b["y"] - 0.75 * b["fs"]
            b_bot = b["y"] + 0.25 * b["fs"]
            # Vertical bbox must actually intersect.
            vpad = 3.0
            if a_bot + vpad <= b_top:
                continue
            if b_bot + vpad <= a_top:
                continue
            same_line = abs(a["y"] - b["y"]) < 2.0
            h_pad = 0.0 if same_line else OVERLAP_X_PAD
            if a["x_right"] + h_pad <= b["x_left"]:
                continue
            if b["x_right"] + h_pad <= a["x_left"]:
                continue
            findings.append(
                f"  TEXT-OVERLAP: "
                f'"{a["content"]}" (y={a["y"]:.0f}, x={a["x_left"]:.0f}-{a["x_right"]:.0f}) vs '
                f'"{b["content"]}" (y={b["y"]:.0f}, x={b["x_left"]:.0f}-{b["x_right"]:.0f})'
            )

    # Gutter / band straddling — only for 900x300 session SVGs.
    if vb is not None and int(round(vb[3])) == 300 and int(round(vb[2])) == 900:
        for t in texts:
            for y0, y1, name in BAND_GAPS_900x300:
                if y0 < t["y"] < y1:
                    findings.append(
                        f"  BAND-GUTTER: "
                        f'"{t["content"]}" baseline y={t["y"]:.0f} sits in the '
                        f'{name} gutter ({y0}-{y1})'
                    )
                    break

    # Font-size floor.
    for t in texts:
        if t["fs"] < FONT_SIZE_FLOOR:
            findings.append(
                f"  FONT-TOO-SMALL: "
                f'"{t["content"]}" font-size={t["fs"]:g} below {FONT_SIZE_FLOOR:g}pt floor'
            )

    # Mobile-variant legibility: a portrait twin (vb width <= 480) renders at the
    # phone column width, so its viewBox-unit fonts down-scale by mobile_w/vb_w.
    # The effective on-screen px must still clear the floor. (Wide desktop
    # variants are NOT checked here — they are hidden on phones in favour of the
    # twin, so flagging them would be noise.)
    if vb is not None and vb[2] and vb[2] <= MOBILE_VARIANT_MAX_W:
        scale = MOBILE_WIDTH / vb[2]
        for t in texts:
            eff = t["fs"] * scale
            if eff < MOBILE_PX_FLOOR:
                findings.append(
                    f"  MOBILE-ILLEGIBLE: "
                    f'"{t["content"]}" ~{eff:.1f}px effective at {MOBILE_WIDTH}px column '
                    f'(< {MOBILE_PX_FLOOR:g}px floor; font-size={t["fs"]:g} on a {int(vb[2])}-wide canvas)'
                )

    return findings


# --- 2026-06-16 checks: animation-safety, honesty badge, principle caption,
# --- layout sketch, structural uniqueness, contrast, mobile twin -------------

_UNSAFE_RE = re.compile(r'<script\b|<foreignobject\b|<iframe\b|<embed\b|<object\b|javascript:', re.I)
_ON_HANDLER_RE = re.compile(r'\son[a-z]+\s*=', re.I)
_TEXT_EL_RE = re.compile(r'<text\b([^>]*)>(.*?)</text>', re.S)
_XML_COMMENT_RE = re.compile(r'<!--.*?-->', re.S)


def _strip_xml_comments(text):
    """Comments are not markup the sanitizer can execute.

    s860: `<!-- ===== the predicate: folding to one ===== -->` tripped
    `_ON_HANDLER_RE` — whitespace, `on`, `e`, whitespace, `=` — and
    UNSAFE-ANIMATION is the one ALWAYS-blocking finding, so an ordinary
    English word before a separator was a hard block on honest art. Any
    hand-authored SVG whose comment ends in a word followed by `=` hits it.
    The scan below runs on markup only; an `onclick=` inside a real tag is
    unaffected."""
    return _XML_COMMENT_RE.sub(' ', text)


def check_animation_safety(text):
    """Declarative-only animation, mirroring shell.js ppSanitizeSvg's fail-closed
    branch. UNSAFE-ANIMATION is ALWAYS blocking (a stripped <script>/foreignObject/
    on*= handler renders the art broken, or is a security hole). The perf cap is
    advisory — the deprecated 050-era token-stream/orbit-swarm profile."""
    findings = []
    markup = _strip_xml_comments(text)
    m = _UNSAFE_RE.search(markup)
    if m:
        findings.append(
            f'  UNSAFE-ANIMATION: contains "{m.group(0)}" — the dashboard sanitizer '
            f'strips this (art renders broken / is unsafe)')
    if _ON_HANDLER_RE.search(markup):
        findings.append('  UNSAFE-ANIMATION: inline on*= event handler — '
                        'declarative <animate>/<animateTransform>/@keyframes only')
    # Embedded Lean-source links: the dashboard sanitizer neuters any href that
    # is not #local or http(s) (shell.js ppSanitizeSvg). Flag the ones that would
    # silently break (advisory; javascript: is already caught as UNSAFE above).
    for m in re.finditer(r'(?:xlink:href|href)\s*=\s*"([^"]*)"', text):
        href = m.group(1).strip()
        if href and not (href.startswith('#') or href.startswith('https://')
                         or href.startswith('http://')):
            findings.append(f'  LINK-BLOCKED: href "{href[:44]}" is neither #local nor '
                            f'http(s) — the dashboard sanitizer will neuter it')
            break
    # In-app source-popup hooks: data-lean-file must match /api/file's validator
    # (^PhysProof/[\w/]+\.lean$) or openLeanFile() 404s. Advisory.
    for m in re.finditer(r'data-lean-file\s*=\s*"([^"]*)"', text):
        lp = m.group(1).strip()
        if lp and not re.match(r'^PhysProof/[\w/]+\.lean$', lp):
            findings.append(f'  LEAN-LINK-BADPATH: data-lean-file "{lp[:48]}" will not match '
                            f'/api/file (^PhysProof/[\\w/]+\\.lean$) — the popup 404s')
            break
    animated = len(re.findall(r'<animate\b|<animateTransform\b|<animateMotion\b|animation\s*:', text))
    total = len(re.findall(r'<(?:circle|rect|line|path|polyline|polygon|ellipse|text|use)\b', text))
    if animated > 120 or total > 1500:
        findings.append(f'  ANIM-OVERBUDGET: {animated} animated / {total} elements '
                        f'(perf cap ~120 animated / ~1500 total)')
    return findings


def _text_runs(text):
    """(attrs, inner_text) for every <text> element, tspans flattened, entities
    minimally unescaped. Used by the principle-caption and contrast checks."""
    out = []
    for m in _TEXT_EL_RE.finditer(text):
        inner = re.sub(r'<[^>]+>', '', m.group(2))
        inner = re.sub(r'\s+', ' ', inner).strip()
        inner = (inner.replace('&amp;', '&').replace('&lt;', '<')
                 .replace('&gt;', '>').replace('&quot;', '"'))
        out.append((m.group(1), inner))
    return out


def _badge_token_for(pk):
    """The honesty token a proved-result SVG must carry for its proof_kind.
    Shared with check_generators so the two paths agree."""
    return {"genuine": "PROVED", "axiom_discharged": "DISCHARGED",
            "specified": "SPECIFIED", "vacuous": "VACUOUS"}.get(pk)


def db_name_index(db_path):
    """decl_name -> proof_kind, for the honesty-badge cross-check."""
    import json
    try:
        es = json.loads(Path(db_path).read_text()).get("sorrys", [])
    except Exception:
        return {}
    idx = {}
    for e in es:
        dn = e.get("decl_name")
        if dn:
            idx[dn] = e.get("proof_kind")
    return idx


_IDENT_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_']{6,}")


def check_honesty_badge(text, name_idx):
    """Advisory for session SVGs: if the art names exactly one tracked theorem
    and that theorem is NOT genuine, it must not be dressed up as PROVED/QED
    without its honest token. Conservative (single clear named result) to keep
    false positives near zero."""
    if not name_idx:
        return []
    named = {}
    for m in _IDENT_RE.finditer(text):
        ident = m.group(0)
        if ident in name_idx:
            named[ident] = name_idx[ident]
    # Only act on a single, unambiguous named result.
    nongenuine = {k: v for k, v in named.items() if v in ("specified", "axiom_discharged", "vacuous")}
    if len(named) != 1 or not nongenuine:
        return []
    pk = next(iter(nongenuine.values()))
    tok = _badge_token_for(pk)
    triumphant = re.search(r'\b(PROVED|QED)\b', text)
    if triumphant and (tok is None or tok not in text):
        return [f'  HONESTY-BADGE-MISMATCH: names a {pk} result but shows '
                f'"{triumphant.group(0)}" without its honest "{tok}" token']
    return []


def _plain_ratio(s):
    if not s:
        return 0.0
    ok = sum(1 for c in s if c.isalpha() or c in " ,.;:'-")
    return ok / len(s)


def check_principle_caption(text, vb):
    """Advisory: the art should teach the PRINCIPLE (the 'why') — pass if it
    carries a plain-language sentence, >=2 annotated arrows, or a structured
    <!-- PRINCIPLE: … --> marker. The plain-ratio guard keeps a dense symbolic
    metrics line from satisfying this spuriously."""
    if '<!-- PRINCIPLE' in text or re.search(r'\bPRINCIPLE\s*:', text):
        return []
    if len(re.findall(r'marker-end\s*=', text)) >= 2:
        return []
    for _attrs, inner in _text_runs(text):
        if len(inner) >= 40 and len(inner.split()) >= 6 and _plain_ratio(inner) >= 0.6:
            return []
    return ['  PRINCIPLE-CAPTION-MISSING: no plain-language principle caption / '
            '>=2 annotated arrows / <!-- PRINCIPLE --> marker (teach the "why")']


_SKETCH_RE = re.compile(r'<!--\s*LAYOUT', re.I)
_SKETCH_BLOCK_RE = re.compile(r'<!--\s*LAYOUT(.*?)-->', re.S | re.I)
_SKETCH_ROW_RE = re.compile(
    r'\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*"([^"]*)"\s*\)')


def check_layout_sketch(text, vb):
    """The mandatory <!-- LAYOUT … --> comment: one (x,y,w,fs,"content") row per
    text run. Every rendered <text> must match a sketch row by content-prefix or
    by position (±14px). Advisory by default; blocking under --require-sketch."""
    if not _SKETCH_RE.search(text):
        return ['  LAYOUT-SKETCH-ABSENT: no <!-- LAYOUT … --> block '
                '(list each text run as (x, y, est_width, font_size, "content"))']
    findings = []
    rows = []
    bm = _SKETCH_BLOCK_RE.search(text)
    if bm:
        for rm in _SKETCH_ROW_RE.finditer(bm.group(1)):
            rows.append((float(rm.group(1)), float(rm.group(2)), rm.group(5)))
    for t in (_collect_texts(text) or []):
        ok = False
        for sx, sy, sc in rows:
            prefix = sc.strip()[:10]
            if prefix and prefix in t["content"]:
                ok = True
                break
            if abs(sx - t["x_left"]) <= 14 and abs(sy - t["y"]) <= 14:
                ok = True
                break
        if not ok:
            findings.append(f'  LAYOUT-SKETCH-MISSING-ROW: rendered text '
                            f'"{t["content"]}" (x={t["x_left"]:.0f}, y={t["y"]:.0f}) '
                            f'has no matching sketch row')
    return findings


_SKEL_TAGS = ("circle", "rect", "line", "polyline", "polygon", "ellipse", "text")


def structural_skeleton(text):
    """A multiset (set) of TAG:gx:gy tokens on a 20px grid — the element
    skeleton, geometry-rounded so genuine variation reads as different while a
    recycled scaffold reads as the same."""
    try:
        root = ET.fromstring(text)
    except ET.ParseError:
        try:
            root = ET.fromstring(_sanitize_for_xml(text))
        except ET.ParseError:
            return set()
    _strip_ns(root)
    toks = set()
    for e in root.iter():
        tag = e.tag if isinstance(e.tag, str) else ''
        if tag not in _SKEL_TAGS:
            continue
        xy = None
        for ax, ay in (("cx", "cy"), ("x", "y"), ("x1", "y1")):
            v = e.get(ax)
            if v is not None:
                try:
                    xy = (float(v), float(e.get(ay) or 0))
                    break
                except ValueError:
                    pass
        if xy:
            toks.add(f'{tag}:{int(xy[0] // 20)}:{int(xy[1] // 20)}')
    return toks


def _jaccard(a, b):
    if not a or not b:
        return 0.0
    return len(a & b) / len(a | b)


_SKELETON_CACHE = {}


def _cached_skeleton(p: Path):
    key = str(p.resolve())
    if key not in _SKELETON_CACHE:
        _SKELETON_CACHE[key] = structural_skeleton(p.read_text())
    return _SKELETON_CACHE[key]


def check_uniqueness(path, text, recent):
    """Advisory: flag a session SVG whose element skeleton is >=82% Jaccard-
    similar to any of the recent sessions (recycled scaffolding — the canonical
    050-era gauge-ring/orbit-swarm reuse)."""
    sk = structural_skeleton(text)
    if not sk:
        return []
    best, who = 0.0, None
    resolved_self = Path(path).resolve()
    for rp in recent:
        rp_path = Path(rp)
        if rp_path.resolve() == resolved_self:
            continue
        try:
            j = _jaccard(sk, _cached_skeleton(rp_path))
        except Exception:
            continue
        if j > best:
            best, who = j, rp_path.name
    if best >= 0.82:
        return [f'  STRUCTURAL-DUP: {Path(path).name} is {best*100:.0f}% '
                f'skeleton-similar to {who} (recycled scaffolding?)']
    return []


def _lum(hexc):
    s = (hexc or '').lstrip('#')
    if len(s) != 6:
        return None
    try:
        rgb = [int(s[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    except ValueError:
        return None
    rgb = [(c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4) for c in rgb]
    return 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]


def _contrast(fg, bg):
    lf, lb = _lum(fg), _lum(bg)
    if lf is None or lb is None:
        return None
    hi, lo = max(lf, lb), min(lf, lb)
    return (hi + 0.05) / (lo + 0.05)


_BG_RECT_RE = re.compile(r'<rect[^>]*\bwidth="([\d.]+)"[^>]*\bfill="(#[0-9a-fA-F]{6})"')


def check_contrast(text, vb):
    """Advisory: WCAG contrast of each directly-filled <text> vs the canvas
    background. Skips ghost labels (opacity < 0.3) and gradient-filled text."""
    findings = []
    bg = '#131a33'
    if vb:
        for m in _BG_RECT_RE.finditer(text):
            try:
                if abs(float(m.group(1)) - vb[2]) < 2:
                    bg = m.group(2)
                    break
            except ValueError:
                continue
    for attrs, inner in _text_runs(text):
        if not inner:
            continue
        fm = re.search(r'fill="(#[0-9a-fA-F]{6})"', attrs)
        if not fm:
            continue
        om = re.search(r'opacity="([\d.]+)"', attrs)
        if om:
            try:
                if float(om.group(1)) < 0.3:
                    continue
            except ValueError:
                pass
        cr = _contrast(fm.group(1), bg)
        if cr is not None and cr < 3.0:
            findings.append(f'  LOW-CONTRAST: text "{inner[:30]}" {cr:.1f}:1 on {bg} (< 3.0)')
    return findings


def check_mobile_twin_present(path, vb, text):
    """A text-bearing 900x300 session canvas must ship session-NNN.mobile.svg.
    Blocking under --strict --require-twin (grandfathered: only the file under
    test is checked, never the whole corpus)."""
    if vb is None or int(round(vb[2])) != 900 or int(round(vb[3])) != 300:
        return []
    if not (_collect_texts(text) or []):
        return []
    twin = Path(path).with_name(Path(path).stem + '.mobile.svg')
    if not twin.exists():
        return [f'  MOBILE-TWIN-MISSING: {Path(path).name} is a text-bearing '
                f'900x300 canvas with no {twin.name} (mandatory for text-bearing art)']
    return []


def session_findings(path, text, vb, name_idx, recent, opts):
    """Run the session-scoped checks (twin/honesty/principle/sketch/uniqueness/
    contrast) for one journal file. `opts` carries require_* flags (unused here —
    severity is applied by the caller via the finding tag)."""
    out = []
    out += check_mobile_twin_present(path, vb, text)
    out += check_honesty_badge(text, name_idx)
    out += check_principle_caption(text, vb)
    # check_layout_sketch moved OUT of this bundle at s895 — it now runs on
    # every text-bearing SVG at the call site, not only the desktop canvas.
    out += check_uniqueness(path, text, recent)
    out += check_contrast(text, vb)
    return out


def check_svg(path: Path) -> list:
    return check_svg_text(path.read_text())


def check_svg_text(text: str, heartbeat: bool = False) -> list:
    findings = []
    vb = parse_viewbox(text)
    if vb is None:
        findings.append(f"  no viewBox found")
        return findings
    vb_x, vb_y, vb_w, vb_h = vb

    # Animation sanitizer-safety — applies to EVERY surface, always blocking
    # (mirrors shell.js ppSanitizeSvg: a <script>/foreignObject/on*=/javascript:
    # would be stripped and the art would render broken — or is unsafe).
    findings.extend(check_animation_safety(text))

    # Byte budget — only for message-emitted strips (see SVG_BYTE_BUDGET note).
    # Heartbeat SVGs ride the /api/heartbeats pipeline (16 MiB), not the 4000-byte
    # event-message cap, so they are exempt even at strip-like dimensions.
    if _is_strip(vb) and not heartbeat:
        nbytes = len(text.encode("utf-8"))
        if nbytes > SVG_BYTE_BUDGET:
            findings.append(
                f"  OVERSIZE: {nbytes} bytes > {SVG_BYTE_BUDGET} — the dashboard API "
                f"truncates SVG event messages at 4000 bytes (strip would render garbled)"
            )

    # Template-smell: scale > 20 is the buddy_scale = 26 signature.
    for m in re.finditer(r'transform="scale\(([-\d.]+)\)"', text):
        s = float(m.group(1))
        if s > 20:
            findings.append(
                f"  TEMPLATE-SMELL: <g transform=\"scale({s})\"> — deprecated generator signature"
            )

    # Overflow from nested translate+scale groups.
    for m in NESTED_RE.finditer(text):
        tx, ty, s = float(m.group(1)), float(m.group(2)), float(m.group(3))
        # Grab body until the matching closing tags — simple heuristic.
        start = m.end()
        body_end = text.find('</g>', start)
        if body_end == -1:
            continue
        body = text[start:body_end]
        lb = local_bbox_estimate(body)
        if lb is None:
            continue
        x1, y1, x2, y2 = lb
        ax1 = tx + x1 * s
        ay1 = ty + y1 * s
        ax2 = tx + x2 * s
        ay2 = ty + y2 * s
        # Only flag meaningful overflow. 1-4px is within anti-aliasing /
        # padding-estimate slack; 5+ is visible clipping.
        slop = 5.0
        off = []
        if vb_x - ax1 > slop:
            off.append(f"{vb_x - ax1:.0f}px off LEFT")
        if vb_y - ay1 > slop:
            off.append(f"{vb_y - ay1:.0f}px off TOP")
        if ax2 - (vb_x + vb_w) > slop:
            off.append(f"{ax2 - (vb_x + vb_w):.0f}px off RIGHT")
        if ay2 - (vb_y + vb_h) > slop:
            off.append(f"{ay2 - (vb_y + vb_h):.0f}px off BOTTOM")
        if off:
            findings.append(
                f"  OVERFLOW: translate({tx},{ty}) scale({s}) group — " + ", ".join(off)
            )

    # Speech-bubble in phase-ring zone (default ring center at (510, 150), r≈92).
    # Deprecated generator hardcoded bubble at buddy-local (260, -30).
    # s714 fix: the template's bubbles were ROUNDED rects (rx=). Requiring a
    # rounded corner keeps the guard for real bubble regressions and stops
    # false positives on hand-composed square rects (spectrum bands, bars)
    # that merely pass through this zone.
    ring_cx, ring_cy, ring_r = 510, 150, 100
    for m in RECT_RE.finditer(text):
        tag_end = text.find(">", m.start())
        tag = text[m.start():tag_end if tag_end > 0 else m.end()]
        if "rx=" not in tag:
            continue
        rx, ry, rw, rh = (float(x) for x in m.groups())
        if 100 < rw < 400 and 15 < rh < 30:  # bubble shape
            cx = rx + rw / 2
            cy = ry + rh / 2
            # Bubbles placed inside nested translate groups: approximate by
            # inspecting absolute position after any outer translate.
            for nm in NESTED_RE.finditer(text):
                if nm.start() < m.start() < text.find('</g>', nm.end()):
                    tx, ty = float(nm.group(1)), float(nm.group(2))
                    cx += tx
                    cy += ty
                    break
            dx, dy = cx - ring_cx, cy - ring_cy
            if (dx * dx + dy * dy) ** 0.5 < ring_r:
                findings.append(
                    f"  COLLISION: rect at ({rx:.0f},{ry:.0f}) {rw:.0f}x{rh:.0f} "
                    f"sits inside phase-ring zone (center {ring_cx},{ring_cy} r{ring_r})"
                )

    # Text layout: collisions, gutter placement, font-size floor.
    findings.extend(check_text_layout(text, vb))

    return findings


def check_generators():
    """Drive both scripted strip generators over representative targets and run
    the strip checks on their output. The generators pipe straight to emit.sh —
    nothing lands on disk — so this self-test is how end-session.sh validates
    them. Also confirms the honesty badge matches each target's proof_kind.
    Non-blocking. Returns a list of finding strings."""
    import json
    import subprocess
    here = Path(__file__).resolve().parent
    root = here.parent
    findings = []
    try:
        es = json.loads((root / ".sorry-db").read_text()).get("sorrys", [])
    except Exception:
        es = []

    def first(pred):
        return next((e.get("decl_name") for e in es if e.get("decl_name") and pred(e)), None)

    samples = []
    g = first(lambda e: e.get("proof_kind") == "genuine" and e.get("description"))
    if g:
        samples.append((g, "genuine", "PROVED"))
    sp = first(lambda e: e.get("proof_kind") == "specified")
    if sp:
        samples.append((sp, "specified", "SPECIFIED"))
    ax = first(lambda e: e.get("proof_kind") == "axiom_discharged")
    if ax:
        samples.append((ax, "axiom_discharged", "DISCHARGED"))
    nd = first(lambda e: e.get("proof_kind") == "genuine" and not e.get("description"))
    if nd:
        samples.append((nd, "genuine", "PROVED"))
    longest = max((e.get("decl_name", "") for e in es), key=len, default="")
    if longest:
        samples.append((longest, None, None))
    samples.append(("nonexistent_target_zzz", None, None))  # not-found fallback
    # Adversarial names force the auto-layout / ellipsize path: an overlap or a
    # sub-floor font on ANY of these is a real bug (gating). 2026-06-16.
    for adv in ("x" * 80, "A.B.C.D.E.very_long_qualified_name_that_should_ellipsize",
                "Σπεκτράλ_θεώρημα_über_größe", "a"):
        samples.append((adv, None, None))

    celeb = here / "generate-celebration-svg.py"
    for tgt, pk, badge_tok in samples:
        for lvl in LEVELS:
            for vp in VIEWPORTS:
                tag = f"celebration[{tgt[:26]} {lvl}/{vp}]"
                r = subprocess.run(
                    ["python3", str(celeb), tgt, "--level", lvl, "--viewport", vp,
                     "--db", str(root / ".sorry-db")],
                    capture_output=True, text=True)
                if r.returncode != 0 or not r.stdout.strip():
                    findings.append(f"  GEN-FAIL: {tag}: {r.stderr.strip()[:120]}")
                    continue
                findings.extend(f"  {tag}:{f}" for f in check_svg_text(r.stdout))
                if badge_tok and badge_tok not in r.stdout:
                    findings.append(f"  HONESTY-MISSING: {tag}: expected badge '{badge_tok}'")
                if pk and pk != "genuine" and badge_tok != "PROVED" and "PROVED" in r.stdout:
                    findings.append(f"  HONESTY-MISMATCH: {tag}: non-genuine ({pk}) rendered as PROVED")
                # A non-genuine result must not animate as a 'resolved' proof.
                if pk and pk != "genuine" and 'fill="freeze"' in r.stdout:
                    findings.append(f"  HONESTY-ANIM: {tag}: non-genuine ({pk}) uses a "
                                    f"resolving fill=\"freeze\" animation")
                # The caption must teach, not echo the decl name.
                if lvl == "intuitive":
                    runs = [t for _a, t in _text_runs(r.stdout) if t]
                    if len(runs) >= 2 and runs[0] and runs[0] == runs[1]:
                        findings.append(f"  PRINCIPLE-ECHO: {tag}: caption repeats the primary line")

    # Feature strip (900x120) must stay under the byte cap and render valid.
    if g:
        rf = subprocess.run(
            ["python3", str(celeb), g, "--feature", "--db", str(root / ".sorry-db")],
            capture_output=True, text=True)
        if rf.returncode == 0 and rf.stdout.strip():
            findings.extend(f"  feature[{g[:24]}]:{f}" for f in check_svg_text(rf.stdout))

    # Uniqueness: distinct decls must produce visually distinct strips — the seed
    # engine working. The "visual signature" is the SVG with text + aria-label
    # stripped, so it compares the actual motif geometry AND colour (not the decl
    # text, which trivially differs). Identical signature => UNIQUENESS-COLLISION
    # (the seed isn't reaching the art).
    def _visual_sig(svg):
        s = re.sub(r'<text\b[^>]*>.*?</text>', '', svg, flags=re.S)
        return re.sub(r'aria-label="[^"]*"', '', s)

    distinct = [e.get("decl_name") for e in es
                if e.get("proof_kind") == "genuine" and e.get("decl_name")][:18]
    sigs = {}
    for dn in distinct:
        ru = subprocess.run(
            ["python3", str(celeb), dn, "--level", "undergrad", "--viewport", "desktop",
             "--db", str(root / ".sorry-db")], capture_output=True, text=True)
        if ru.returncode == 0 and ru.stdout.strip():
            sigs[dn] = _visual_sig(ru.stdout)
    keys = list(sigs)
    for i, a in enumerate(keys):
        for b in keys[i + 1:]:
            if sigs[a] == sigs[b]:
                findings.append(f"  UNIQUENESS-COLLISION: '{a[:24]}' and '{b[:24]}' "
                                f"produced visually identical strips")

    brief = here / "generate-briefing-svg.py"
    for lvl in LEVELS:
        for vp in VIEWPORTS:
            tag = f"briefing[{lvl}/{vp}]"
            r = subprocess.run(
                ["python3", str(brief), "0", "green", "824", "813", "8", "3", "98", "75",
                 "--level", lvl, "--viewport", vp,
                 "--priority", str(root / ".priority-ranking.json"),
                 "--db", str(root / ".sorry-db")],
                capture_output=True, text=True)
            if r.returncode != 0 or not r.stdout.strip():
                findings.append(f"  GEN-FAIL: {tag}: {r.stderr.strip()[:120]}")
                continue
            findings.extend(f"  {tag}:{f}" for f in check_svg_text(r.stdout))
    return findings


def _heartbeat_mode(strict, counts_only):
    """Validate the heartbeat SVGs (svg + svg_mobile) from heartbeats.json. They
    ride the /api/heartbeats pipeline, so they were previously unvalidated.
    Advisory (animation-safety is the only hard block). 2026-06-16."""
    import json
    root = Path(__file__).resolve().parent.parent
    hb = root / "heartbeats.json"
    if not hb.exists():
        print("smoke-session-svg(heartbeats): heartbeats.json not found — run extract-heartbeats.py")
        return 0
    try:
        entries = json.loads(hb.read_text()).get("entries", [])
    except Exception as e:
        print(f"smoke-session-svg(heartbeats): could not read heartbeats.json: {e}")
        return 0
    flagged = 0
    checked = 0
    unsafe = 0
    for e in entries:
        label = e.get("label", "?")
        for key in ("svg", "svg_mobile"):
            svg = e.get(key)
            if not svg or "<svg" not in svg:
                continue
            checked += 1
            f = check_svg_text(svg, heartbeat=True)
            vb = parse_viewbox(svg)
            if vb is not None:
                f += check_principle_caption(svg, vb)
                f += check_contrast(svg, vb)
            if f:
                flagged += 1
                unsafe += sum('UNSAFE-ANIMATION' in x for x in f)
                if not counts_only:
                    print(f"heartbeat {label} [{key}]:")
                    for x in f:
                        print(x)
    print(f"smoke-session-svg(heartbeats): {checked} SVG(s) checked, {flagged} flagged"
          + (f", {unsafe} UNSAFE" if unsafe else ""))
    return 1 if (strict and unsafe) else 0


def main():
    global MOBILE_WIDTH
    args = sys.argv[1:]
    strict = '--strict' in args
    counts_only = '--counts' in args
    check_gen = '--check-generators' in args
    heartbeat_mode = '--heartbeat-svgs' in args
    require_twin = '--require-twin' in args
    require_sketch = '--require-sketch' in args
    require_contrast = '--require-contrast' in args
    flags = ('--strict', '--counts', '--check-generators', '--heartbeat-svgs',
             '--require-twin', '--require-sketch', '--require-contrast')
    args = [a for a in args if a not in flags]
    if '--mobile-width' in args:
        i = args.index('--mobile-width')
        try:
            MOBILE_WIDTH = float(args[i + 1])
            del args[i:i + 2]
        except (IndexError, ValueError):
            del args[i:i + 1]

    if heartbeat_mode:
        return _heartbeat_mode(strict, counts_only)

    if check_gen:
        findings = check_generators()
        gating = [f for f in findings
                  if any(k in f for k in ('OVERSIZE', 'MOBILE-ILLEGIBLE', 'HONESTY', 'GEN-FAIL',
                                          'UNSAFE-ANIMATION', 'UNIQUENESS-COLLISION',
                                          'TEXT-OVERLAP', 'FONT-TOO-SMALL', 'PRINCIPLE-ECHO'))]
        if counts_only:
            print("smoke-session-svg(generators): "
                  + ("clean" if not findings else f"{len(findings)} finding(s)"))
        elif findings:
            print("generators:")
            for f in findings:
                print(f)
        else:
            print("smoke-session-svg(generators): clean")
        return 1 if (strict and gating) else 0

    all_sessions = [p for p in sorted(glob.glob('JOURNAL/session-*.svg'))
                    if not p.endswith('.mobile.svg')]
    if not args:
        paths = all_sessions
    elif args == ['--latest']:
        paths = all_sessions[-1:]
    else:
        paths = args

    name_idx = db_name_index(Path(__file__).resolve().parent.parent / ".sorry-db")

    total_warnings = 0
    flagged_files = 0
    overlap_count = band_count = font_count = oversize_count = mobile_count = 0
    twin_count = badge_count = caption_count = sketch_count = 0
    dup_count = contrast_count = anim_safe_count = anim_perf_count = 0
    parse_error_count = 0
    for p in paths:
        path = Path(p)
        if not path.exists():
            print(f"{p}: not found", file=sys.stderr)
            continue
        text = path.read_text()
        vb = parse_viewbox(text)
        findings = check_svg_text(text)
        # The LAYOUT sketch is required of EVERY text-bearing SVG, not just the
        # desktop session canvas — docs/SVG-PROTOCOL.md: "Open every text-bearing
        # SVG with a machine-checked <!-- LAYOUT … --> sketch comment
        # (MANDATORY)". Until s895 the check rode in the 900x300-only bundle
        # below, so a mobile twin or a heartbeat SVG with NO sketch at all
        # passed clean. Found by deleting the opener from a twin and watching
        # the gate stay green — a documented requirement with no enforcement
        # behind it, which is the same class this session spent the day on.
        # Advisory by default (blocks only under --strict --require-sketch), so
        # widening the scope cannot break a close-out.
        if vb and (_collect_texts(text) or []):
            findings += check_layout_sketch(text, vb)
        # The REST of the session-scoped checks stay desktop-only, on purpose: a
        # twin does not need a twin, the principle caption and honesty badge
        # live on the desktop canvas, and uniqueness compares against the 8
        # preceding session canvases (grandfathered: each file is judged on its
        # own; old files are not re-validated unless listed).
        if vb and int(round(vb[2])) == 900 and int(round(vb[3])) == 300:
            recent = [q for q in all_sessions if q < p][-8:]
            findings += session_findings(path, text, vb, name_idx, recent, None)
        if findings:
            flagged_files += 1
            total_warnings += len(findings)
            for f in findings:
                if 'TEXT-OVERLAP' in f:
                    overlap_count += 1
                elif 'BAND-GUTTER' in f:
                    band_count += 1
                elif 'FONT-TOO-SMALL' in f:
                    font_count += 1
                elif 'OVERSIZE' in f:
                    oversize_count += 1
                elif 'MOBILE-ILLEGIBLE' in f:
                    mobile_count += 1
                elif 'MOBILE-TWIN-MISSING' in f:
                    twin_count += 1
                elif 'HONESTY-BADGE' in f:
                    badge_count += 1
                elif 'PRINCIPLE-CAPTION-MISSING' in f:
                    caption_count += 1
                elif 'LAYOUT-SKETCH' in f:
                    sketch_count += 1
                elif 'STRUCTURAL-DUP' in f:
                    dup_count += 1
                elif 'LOW-CONTRAST' in f:
                    contrast_count += 1
                elif 'UNSAFE-ANIMATION' in f:
                    anim_safe_count += 1
                elif 'PARSE-ERROR' in f:
                    parse_error_count += 1
                elif 'ANIM-OVERBUDGET' in f:
                    anim_perf_count += 1
            if not counts_only:
                print(f"{path.name}:")
                for f in findings:
                    print(f)

    extra = (f" oversize={oversize_count} mobile={mobile_count} twin={twin_count} "
             f"badge={badge_count} caption={caption_count} sketch={sketch_count} "
             f"dup={dup_count} contrast={contrast_count} anim_unsafe={anim_safe_count}")
    if counts_only:
        if flagged_files == 0:
            print(f"smoke-session-svg: clean ({len(paths)} SVG)")
        else:
            print(
                f"smoke-session-svg: {flagged_files}/{len(paths)} flagged · "
                f"overlaps={overlap_count} band={band_count} font={font_count}{extra}"
            )
    elif flagged_files == 0:
        print(f"smoke-session-svg: {len(paths)} SVG(s) clean")
    else:
        print(
            f"smoke-session-svg: {flagged_files}/{len(paths)} SVG(s) flagged, "
            f"{total_warnings} warning(s) "
            f"(overlap={overlap_count} band={band_count} font={font_count}{extra})"
        )

    # UNSAFE-ANIMATION and PARSE-ERROR are ALWAYS blocking (broken/unsafe markup):
    # a session canvas that cannot be parsed is at least as broken as one with
    # unsafe animation, and previously shipped as "clean" because PARSE-ERROR was
    # emitted as a finding but never counted (2026-06-18). Other strict blocks:
    # collisions, sub-floor text, oversize strips, illegible mobile variants —
    # plus the opt-in --require-* gates. Band-gutter, honesty-badge, caption,
    # dup, contrast, anim-perf stay advisory.
    blocking = anim_safe_count + parse_error_count
    if strict:
        blocking += overlap_count + font_count + oversize_count + mobile_count
        if require_twin:
            blocking += twin_count
        if require_sketch:
            blocking += sketch_count
        if require_contrast:
            blocking += contrast_count
    return 1 if blocking else 0


if __name__ == '__main__':
    sys.exit(main())

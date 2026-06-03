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
  - OVERSIZE: an emitted strip (900x70 / 360x150) over the 4000-byte message
    cap (the old fireworks bug — the API truncates and it renders garbled)
  - MOBILE-ILLEGIBLE: a portrait variant (viewBox width <= 480) whose text
    falls below the legibility floor after the phone-column down-scale
  - HONESTY-MISMATCH (--check-generators): a non-genuine target rendered as PROVED

Usage:
    python3 scripts/smoke-session-svg.py              # check all JOURNAL/session-*.svg
    python3 scripts/smoke-session-svg.py --latest     # check only the most recent
    python3 scripts/smoke-session-svg.py PATH.svg ... # check specific files
    python3 scripts/smoke-session-svg.py --strict ... # exit 1 on a real bug
    python3 scripts/smoke-session-svg.py --counts ... # one-line count summary, exit 0
    python3 scripts/smoke-session-svg.py --mobile-width N ...  # phone column width (default 360)
    python3 scripts/smoke-session-svg.py --check-generators   # drive + check the strip generators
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
SVG_BYTE_BUDGET = 4096
# Portrait variants (viewBox width <= this) are shown at the phone column width;
# their text must clear the legibility floor after the container down-scales.
MOBILE_VARIANT_MAX_W = 480
MOBILE_PX_FLOOR = 8.0
MOBILE_WIDTH = 360            # assumed phone column width (overridable: --mobile-width)


def _is_strip(vb):
    """A message-emitted strip: 900x70 desktop or <=360x<=160 mobile twin."""
    if vb is None:
        return False
    w, h = int(round(vb[2])), int(round(vb[3]))
    return h <= 70 or (w <= 360 and h <= 160)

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


def check_svg(path: Path) -> list:
    return check_svg_text(path.read_text())


def check_svg_text(text: str) -> list:
    findings = []
    vb = parse_viewbox(text)
    if vb is None:
        findings.append(f"  no viewBox found")
        return findings
    vb_x, vb_y, vb_w, vb_h = vb

    # Byte budget — only for message-emitted strips (see SVG_BYTE_BUDGET note).
    if _is_strip(vb):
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
    ring_cx, ring_cy, ring_r = 510, 150, 100
    for m in RECT_RE.finditer(text):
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


def main():
    global MOBILE_WIDTH
    args = sys.argv[1:]
    strict = '--strict' in args
    counts_only = '--counts' in args
    check_gen = '--check-generators' in args
    args = [a for a in args if a not in ('--strict', '--counts', '--check-generators')]
    if '--mobile-width' in args:
        i = args.index('--mobile-width')
        try:
            MOBILE_WIDTH = float(args[i + 1])
            del args[i:i + 2]
        except (IndexError, ValueError):
            del args[i:i + 1]

    if check_gen:
        findings = check_generators()
        gating = [f for f in findings
                  if any(k in f for k in ('OVERSIZE', 'MOBILE-ILLEGIBLE', 'HONESTY', 'GEN-FAIL'))]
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

    if not args:
        paths = sorted(glob.glob('JOURNAL/session-*.svg'))
    elif args == ['--latest']:
        paths = sorted(glob.glob('JOURNAL/session-*.svg'))[-1:]
    else:
        paths = args

    total_warnings = 0
    flagged_files = 0
    overlap_count = 0
    band_count = 0
    font_count = 0
    oversize_count = 0
    mobile_count = 0
    for p in paths:
        path = Path(p)
        if not path.exists():
            print(f"{p}: not found", file=sys.stderr)
            continue
        findings = check_svg(path)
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
            if not counts_only:
                print(f"{path.name}:")
                for f in findings:
                    print(f)

    extra = f" oversize={oversize_count} mobile={mobile_count}" if (oversize_count or mobile_count) else ""
    if counts_only:
        # One-line summary suitable for end-session.sh banner.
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

    # Strict mode: exit 1 on a real bug — collisions, sub-floor text, an
    # oversize strip (would be truncated), or an illegible mobile variant.
    # Band-gutter alone stays advisory (1px crossings are common).
    if strict and (overlap_count or font_count or oversize_count or mobile_count):
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())

#!/usr/bin/env python3
"""svg_physics_common.py — shared helpers for the scripted strip SVGs.

The 2026-06 SVG overhaul turned the briefing/celebration strips from abstract
decoration into *physics-bearing* art: each strip names the actual theorem /
frontier target, reads at a chosen level (intuitive / undergrad / grad), and is
honesty-labelled by its `.sorry-db` proof_kind. It also fixes a live bug — the
old celebration generator emitted ~16-27 KB, but the dashboard API truncates
SVG-bearing event messages at 4000 bytes (routes.js `msgLimit`), so strips
arrived garbled. A handful of labelled elements + one compact domain motif keeps
every variant well under the cap.

This module carries everything both generators share:
  * `.sorry-db` / `.priority-ranking.json` lookups
  * the honesty-bucket -> label map (no overclaiming)
  * a small DOMAIN-KEYED motif library (spectral ladder, holonomy loop, root
    lattice, oscillator chain, bit-erasure well, Cech nerve, diagonal matrix,
    expanding frontier) chosen by file/tag/name keywords — NOT at random
  * the compact strip composer used for every (level, viewport) variant

See docs/SVG-PROTOCOL.md § Generated strip SVGs.
"""
from __future__ import annotations

import json
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
PRIORITY = ROOT / ".priority-ranking.json"

LEVELS = ("intuitive", "undergrad", "grad")
VIEWPORTS = ("desktop", "mobile")

# Canonical canvases (docs/SVG-PROTOCOL.md). Desktop is unchanged ("keep the
# sizing the same"); the mobile twin is a taller portrait-ish banner so its
# text clears the legibility floor at a ~360px phone column.
CANVAS = {
    "desktop": (900, 70),
    "mobile": (360, 150),
}

# ── Palette ──────────────────────────────────────────────────────────
# One restrained dark palette; the domain motif is tinted by `tint` and the
# honesty badge by its tone. Hex chosen to match the dashboard theme.
BASE = {
    "bg0": "#0b1020",
    "bg1": "#131a33",
    "panel": "#1b2547",
    "text": "#e8edff",
    "dim": "#8b9bd4",
    "faint": "#5b6aa0",
}
TONE = {           # honesty bucket -> badge colour
    "proved": "#5ad6a0",   # genuine
    "axiom": "#fbbf24",    # axiom_discharged — rests on a discharged axiom
    "muted": "#8b9bd4",    # specified / vacuous — no genuine proof content
    "open": "#7f93c8",     # open / stuck / frontier
}
# Per-domain accent tints for the motif backdrop.
DOMAIN_TINT = {
    "spectral": "#5eead4",
    "gauge": "#a78bfa",
    "lie": "#f0abfc",
    "qft": "#7dd3fc",
    "info": "#fcd34d",
    "sheaf": "#86efac",
    "operator": "#67e8f9",
    "frontier": "#93c5fd",
}


# ── XML / text helpers ───────────────────────────────────────────────
def xesc(s: str) -> str:
    return (str(s).replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace('"', "&quot;"))


def truncate(s: str, n: int) -> str:
    s = (s or "").strip()
    return s if len(s) <= n else s[: max(0, n - 1)].rstrip() + "…"


def humanize(decl: str) -> str:
    """Plain-words fallback for the intuitive line when `description` is absent.

    Splits snake_case / dotted names into readable words. Best-effort only.
    """
    name = (decl or "").split(".")[-1]
    name = re.sub(r"_unconditional$", " (unconditional)", name)
    words = re.split(r"[_\s]+", name)
    out = " ".join(w for w in words if w)
    return out or decl


def basename(path: str) -> str:
    return (path or "").split("/")[-1]


# ── Data lookups ─────────────────────────────────────────────────────
def load_db(path: Path | str | None = None) -> dict:
    p = Path(path) if path else SORRY_DB
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {}


def db_entries(db: dict) -> list:
    return db.get("sorrys", []) if isinstance(db, dict) else []


def lookup_target(db: dict, target: str) -> dict | None:
    """Find a sorry-db entry by its short decl_name (== target or *.target)."""
    if not target:
        return None
    for e in db_entries(db):
        dn = e.get("decl_name") or ""
        if dn == target or dn.endswith("." + target):
            return e
    # fall back to the fully-qualified `name` field
    for e in db_entries(db):
        nm = e.get("name") or ""
        if nm.endswith(target):
            return e
    return None


def load_priority(path: Path | str | None = None) -> dict:
    p = Path(path) if path else PRIORITY
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {}


def top_frontier(prio: dict) -> tuple[dict | None, bool]:
    """Return (top target, is_genuine_frontier). When no target is_frontier,
    fall back to the highest-score standing gap and flag it honestly."""
    targets = (prio or {}).get("targets", []) if isinstance(prio, dict) else []
    if not targets:
        return None, False
    fr = [t for t in targets if t.get("is_frontier")]
    if fr:
        return fr[0], True
    return targets[0], False


# ── Honesty ──────────────────────────────────────────────────────────
def honesty_badge(entry: dict | None) -> tuple[str, str]:
    """(label, tone) for a proved/target entry, driven by proof_kind/status.

    Never label non-genuine work as a clean proof — ties to the five-bucket
    honest-count (PROTOCOLS.md) and docs/SVG-PROTOCOL.md § Honesty in SVGs.
    """
    pk = (entry or {}).get("proof_kind")
    st = (entry or {}).get("status")
    vac = (entry or {}).get("vacuous")
    if st in ("open", "stuck"):
        return ("OPEN", "open")
    if vac or pk == "vacuous":
        return ("VACUOUS · no proof content", "muted")
    if pk == "specified":
        return ("SPECIFIED · type-level", "muted")
    if pk == "axiom_discharged":
        return ("DISCHARGED · rests on an axiom", "axiom")
    if pk == "genuine":
        return ("PROVED", "proved")
    return ("RECORDED", "open")


def is_triumphant(entry: dict | None) -> bool:
    """True when the entry genuinely earns a celebratory framing."""
    return (entry or {}).get("proof_kind") == "genuine" and \
        (entry or {}).get("status", "done") == "done"


# ── Domain detection ─────────────────────────────────────────────────
_DOMAIN_KEYS = [
    ("spectral", ("spectr", "eigen", "diagonal", "resolvent", "pvm", "stone")),
    ("gauge", ("gauge", "connection", "bundle", "holonomy", "wilson", "curvature", "fiber")),
    ("lie", ("lie", "su(", "sun", "spin", "root", "killing", "weyl", "clebsch", "casimir")),
    ("qft", ("qft", "lattice", "wightman", "fock", "field", "haag", "lcqft", "boson", "fermion")),
    ("info", ("landau", "bekenstein", "kolmogorov", "thermo", "entropy", "bit", "erasure",
              "margolus", "holograph", "born", "solomonoff")),
    ("sheaf", ("sheaf", "cohomolog", "cech", "nerve", "metatheory", "elephant")),
    ("operator", ("matrix", "hermitian", "courant", "fischer", "operator", "hilbert", "adjoint")),
]


def pick_domain(entry: dict | None) -> str:
    hay = " ".join(str((entry or {}).get(k, "")) for k in ("decl_name", "name", "file"))
    hay += " " + " ".join((entry or {}).get("tags", []) or [])
    hay = hay.lower()
    for dom, keys in _DOMAIN_KEYS:
        if any(k in hay for k in keys):
            return dom
    return "frontier"


# ── Motif library ────────────────────────────────────────────────────
# Each renders a compact (<~25 element) backdrop inside the box (x,y,w,h),
# tinted by `tint`, drawn at low opacity so text reads over it. One subtle
# animation max. Returns an SVG fragment string.
def _ladder(x, y, w, h, tint):
    # eigenvalue ladder with a visible gap — the spectral / mass-gap motif.
    cy = y + h * 0.62
    parts = [f'<line x1="{x}" y1="{cy:.0f}" x2="{x+w}" y2="{cy:.0f}" stroke="{tint}" stroke-width="1" opacity="0.45"/>']
    xs = [0.06, 0.30, 0.44, 0.56, 0.66, 0.74, 0.80]  # ground + gap + accumulating band
    for i, fx in enumerate(xs):
        cx = x + w * fx
        r = 3.2 if i == 0 else 2.2
        op = 0.9 if i == 0 else 0.6
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r}" fill="{tint}" opacity="{op}"/>')
    # gap bracket between ground and first excited
    gx0, gx1 = x + w * 0.06, x + w * 0.30
    parts.append(f'<path d="M{gx0:.0f} {cy-7:.0f} Q{(gx0+gx1)/2:.0f} {cy-13:.0f} {gx1:.0f} {cy-7:.0f}" fill="none" stroke="{tint}" stroke-width="1" opacity="0.7"/>')
    parts.append(f'<text x="{(gx0+gx1)/2:.0f}" y="{cy-15:.0f}" fill="{tint}" font-size="8" text-anchor="middle" opacity="0.8">Δ</text>')
    return "".join(parts)


def _loop(x, y, w, h, tint):
    # holonomy loop with a parallel-transport arrow — gauge motif.
    cx, cy, r = x + w * 0.5, y + h * 0.5, min(w, h) * 0.34
    parts = [f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="none" stroke="{tint}" stroke-width="1.4" opacity="0.55"/>']
    # a little frame (tangent vector) rotating around the loop
    parts.append(f'<path d="M{cx+r:.0f} {cy:.0f} l-6 -4 m6 4 l-6 4" stroke="{tint}" stroke-width="1.2" fill="none" opacity="0.8">'
                 f'<animateTransform attributeName="transform" type="rotate" from="0 {cx:.0f} {cy:.0f}" to="360 {cx:.0f} {cy:.0f}" dur="9s" repeatCount="indefinite"/></path>')
    return "".join(parts)


def _lattice(x, y, w, h, tint):
    # hexagonal root lattice — Lie-group motif.
    parts = []
    cx, cy = x + w * 0.5, y + h * 0.5
    step = min(w, h) * 0.26
    for k in range(6):
        ang = math.pi / 3 * k
        px, py = cx + step * math.cos(ang), cy + step * math.sin(ang)
        parts.append(f'<line x1="{cx:.0f}" y1="{cy:.0f}" x2="{px:.0f}" y2="{py:.0f}" stroke="{tint}" stroke-width="0.8" opacity="0.4"/>')
        parts.append(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="2.1" fill="{tint}" opacity="0.7"/>')
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="2.6" fill="{tint}" opacity="0.9"/>')
    return "".join(parts)


def _chain(x, y, w, h, tint):
    # coupled-oscillator beads on a standing wave — QFT motif.
    cy = y + h * 0.55
    pts = []
    n = 40
    for i in range(n + 1):
        fx = i / n
        px = x + w * fx
        py = cy - math.sin(fx * math.pi * 3) * h * 0.22
        pts.append(f"{px:.0f},{py:.1f}")
    parts = [f'<polyline points="{" ".join(pts)}" fill="none" stroke="{tint}" stroke-width="1" opacity="0.45"/>']
    for fx in (0.16, 0.5, 0.84):
        px = x + w * fx
        py = cy - math.sin(fx * math.pi * 3) * h * 0.22
        parts.append(f'<circle cx="{px:.0f}" cy="{py:.1f}" r="2.4" fill="{tint}" opacity="0.8"/>')
    return "".join(parts)


def _well(x, y, w, h, tint):
    # potential well with a ball settling — Landauer / information motif.
    cx = x + w * 0.5
    top, bot = y + h * 0.2, y + h * 0.78
    parts = [f'<path d="M{x+w*0.12:.0f} {top:.0f} Q{cx:.0f} {bot+18:.0f} {x+w*0.88:.0f} {top:.0f}" fill="none" stroke="{tint}" stroke-width="1.3" opacity="0.5"/>']
    parts.append(f'<circle cx="{cx:.0f}" cy="{bot:.0f}" r="3" fill="{tint}" opacity="0.85"><animate attributeName="cy" values="{bot-6:.0f};{bot:.0f};{bot-6:.0f}" dur="3.4s" repeatCount="indefinite"/></circle>')
    return "".join(parts)


def _nerve(x, y, w, h, tint):
    # overlapping covers with intersection nodes — sheaf / Cech motif.
    cy = y + h * 0.5
    r = min(w, h) * 0.3
    cxs = [x + w * 0.36, x + w * 0.5, x + w * 0.64]
    parts = []
    for cx in cxs:
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="none" stroke="{tint}" stroke-width="1" opacity="0.4"/>')
    for cx in (x + w * 0.43, x + w * 0.57):
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="1.8" fill="{tint}" opacity="0.8"/>')
    return "".join(parts)


def _diag(x, y, w, h, tint):
    # diagonal matrix — abstract operator motif.
    n = 4
    cell = min(w, h * 1.4) / (n + 1)
    ox = x + w - cell * (n + 0.6)
    oy = y + (h - cell * n) / 2
    parts = []
    for i in range(n):
        for j in range(n):
            on = (i == j)
            parts.append(f'<rect x="{ox+j*cell:.0f}" y="{oy+i*cell:.0f}" width="{cell-2:.0f}" height="{cell-2:.0f}" rx="1" '
                         f'fill="{tint}" opacity="{0.85 if on else 0.12}"/>')
    return "".join(parts)


def _frontier(x, y, w, h, tint):
    # expanding horizon arcs — default / frontier motif.
    cx, cy = x + w * 0.5, y + h + 6
    parts = []
    for i, r in enumerate((h * 0.7, h * 1.0, h * 1.3)):
        parts.append(f'<path d="M{cx-r:.0f} {cy:.0f} A{r:.0f} {r:.0f} 0 0 1 {cx+r:.0f} {cy:.0f}" fill="none" '
                     f'stroke="{tint}" stroke-width="1" opacity="{0.5 - i*0.13:.2f}"/>')
    return "".join(parts)


_MOTIFS = {
    "spectral": _ladder, "gauge": _loop, "lie": _lattice, "qft": _chain,
    "info": _well, "sheaf": _nerve, "operator": _diag, "frontier": _frontier,
}


def render_motif(domain: str, x, y, w, h) -> str:
    fn = _MOTIFS.get(domain, _frontier)
    tint = DOMAIN_TINT.get(domain, DOMAIN_TINT["frontier"])
    return f'<g opacity="0.85">{fn(x, y, w, h, tint)}</g>'


# ── Strip composer ───────────────────────────────────────────────────
def _badge(label, tone, x, y, fs):
    col = TONE.get(tone, TONE["open"])
    w = int(len(label) * fs * 0.62) + 14
    return (f'<g><rect x="{x}" y="{y}" width="{w}" height="{fs+8}" rx="{(fs+8)//2}" '
            f'fill="{col}" opacity="0.16"/>'
            f'<text x="{x+7}" y="{y+fs+1}" fill="{col}" font-size="{fs}" '
            f'font-weight="700" letter-spacing="0.04em">{xesc(label)}</text></g>')


def render_strip(content: dict, viewport: str = "desktop") -> str:
    """Compose one strip variant.

    content = {
      'badge': (label, tone), 'kicker': str, 'primary': str,
      'secondary': str, 'domain': str
    }
    Returns a complete <svg ...>...</svg> string, well under the 4 KB cap.
    """
    w, h = CANVAS.get(viewport, CANVAS["desktop"])
    dom = content.get("domain", "frontier")
    badge_label, tone = content.get("badge", ("RECORDED", "open"))
    kicker = content.get("kicker", "")
    primary = content.get("primary", "")
    secondary = content.get("secondary", "")
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
        f'font-family="ui-monospace,Menlo,monospace" role="img" '
        f'aria-label="{xesc(badge_label)}: {xesc(primary)}. {xesc(secondary)}">',
        f'<rect width="{w}" height="{h}" rx="4" fill="{BASE["bg1"]}"/>',
        f'<rect width="{w}" height="3" fill="{DOMAIN_TINT.get(dom, "#93c5fd")}" opacity="0.55"/>',
    ]
    if viewport == "desktop":
        # motif backdrop on the right third
        out.append(render_motif(dom, w * 0.66, 8, w * 0.30, h - 14))
        out.append(_badge(badge_label, tone, 14, 9, 9))
        if kicker:
            out.append(f'<text x="{14 + len(badge_label)*9*0.62 + 26:.0f}" y="18" '
                       f'fill="{BASE["faint"]}" font-size="8.5">{xesc(truncate(kicker, 40))}</text>')
        out.append(f'<text x="14" y="42" fill="{BASE["text"]}" font-size="13" '
                   f'font-weight="600">{xesc(truncate(primary, 64))}</text>')
        out.append(f'<text x="14" y="58" fill="{BASE["dim"]}" font-size="9">'
                   f'{xesc(truncate(secondary, 92))}</text>')
    else:
        # portrait mobile: stacked, larger fonts. The motif sits in a dedicated
        # bottom band with clear separation from the secondary text above it (a
        # motif's only text — the spectral Δ — must not crowd the caption).
        out.append(_badge(badge_label, tone, 14, 16, 11))
        if kicker:
            out.append(f'<text x="14" y="42" fill="{BASE["faint"]}" font-size="10">'
                       f'{xesc(truncate(kicker, 34))}</text>')
        # primary may wrap to two lines on mobile
        for i, line in enumerate(_wrap(primary, 32)[:2]):
            out.append(f'<text x="14" y="{66 + i*20}" fill="{BASE["text"]}" font-size="13" '
                       f'font-weight="600">{xesc(line)}</text>')
        out.append(f'<text x="14" y="108" fill="{BASE["dim"]}" font-size="10">'
                   f'{xesc(truncate(secondary, 40))}</text>')
        out.append(render_motif(dom, 12, 122, w - 24, 24))
    out.append("</svg>")
    return "".join(out)


def _wrap(s: str, n: int) -> list:
    s = (s or "").strip()
    words, lines, cur = s.split(), [], ""
    for wd in words:
        if len(cur) + len(wd) + 1 <= n:
            cur = (cur + " " + wd).strip()
        else:
            if cur:
                lines.append(cur)
            cur = wd
    if cur:
        lines.append(cur)
    return lines or [""]

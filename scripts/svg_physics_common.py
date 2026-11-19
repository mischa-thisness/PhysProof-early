#!/usr/bin/env python3
"""svg_physics_common.py — shared engine for the scripted strip SVGs.

The 2026-06 SVG overhaul turned the briefing/celebration strips from abstract
decoration into *physics-bearing* art: each strip names the actual theorem /
frontier target, teaches the PRINCIPLE its subject embodies, reads at a chosen
level (intuitive / undergrad / grad), and is honesty-labelled by its `.sorry-db`
proof_kind. It also fixes a live bug — the old celebration generator emitted
~16-27 KB, but the dashboard API truncates SVG-bearing event messages at 4000
bytes (routes.js `msgLimit`), so strips arrived garbled.

The 2026-06-16 rewrite makes every strip *unique* and *self-explaining*:

  * a deterministic PER-THEOREM seed (`seed_of` + `Rng`) drives `derive_params`
    so two spectral theorems render with different eigenvalue counts, gap width,
    hue, phase, jitter and accent — no two strips look alike, yet a given decl is
    always identical (reproducible; no Math.random / salted hash()).
  * a 22-motif DOMAIN-KEYED library (was 8) chosen by file/tag/name keywords,
    each teaching one physics principle, each parametrised by the seed.
  * a MEASUREMENT-DRIVEN auto-layout (`text_w` / `fit` / fixed text/motif columns)
    so text never overlaps the motif or itself, for ANY decl-name length.
  * a per-domain plain-language PRINCIPLE caption (the *why*, not the symbols).
    Since 2026-11-16 the keyword lines, the `info` line and the no-keyword
    fallback name the SUBJECT ("about the mass gap: …"; "no plain-language
    summary yet; the Lean statement is the claim") rather than assert a result,
    because the caption is picked from the decl's name and description and
    cannot tell a theorem from its refutation (see the comment above PRINCIPLE).
  * meaningful, sanitizer-safe declarative animation (SMIL <animate*>): a
    `fill="freeze"` *resolving* animation is reserved for genuine proofs; open /
    specified / axiom-discharged strips get only neutral ambient motion (or none)
    so motion never implies a completion that didn't happen.
  * an optional 900x120 *feature* strip for keystone proofs, giving the principle
    its own legible row.

See docs/SVG-PROTOCOL.md § Generated strip SVGs.
"""
from __future__ import annotations

import colorsys
import hashlib
import json
import math
import re
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
PRIORITY = ROOT / ".priority-ranking.json"

# In-app Lean source: the strip footer carries data-lean-file (and data-lean-
# line); the dashboard's document-level click delegation (shell.js) catches it
# and calls openLeanFile(path, line), which opens the lean-file-modal popup and
# scrolls to the proof — no leaving the SPA. DOMPurify keeps data-* attributes,
# so the hook survives sanitization. The path must match /api/file's validator
# (^PhysProof/[\w/]+\.lean$), which is exactly the .sorry-db `file` format.
LEAN_PATH_RE = re.compile(r"^PhysProof/[\w/]+\.lean$")
LINK_COL = "#8fb4ff"

LEVELS = ("intuitive", "undergrad", "grad")
VIEWPORTS = ("desktop", "mobile")

# Canonical canvases (docs/SVG-PROTOCOL.md). Desktop strip is unchanged; the
# mobile twin is a taller portrait banner so its text clears the legibility
# floor at a ~360px phone column; the feature strip is a taller desktop strip
# reserved for keystone proofs (gives the principle caption its own row).
CANVAS = {
    "desktop": (900, 122),   # figure zone + a 3-line text ladder: technical
    "mobile": (360, 198),    # name / plain meaning / general principle, then
    "feature": (900, 150),   # the linked locator
}

# ── Palette ──────────────────────────────────────────────────────────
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
# Per-domain accent tints for the motif backdrop. Hue-rotated per theorem.
DOMAIN_TINT = {
    "spectral": "#5eead4",
    "gauge": "#a78bfa",
    "lie": "#f0abfc",
    "qft": "#7dd3fc",
    "info": "#fcd34d",
    "sheaf": "#86efac",
    "operator": "#67e8f9",
    "frontier": "#93c5fd",
    "measurement": "#fca5a5",
    "darwinism": "#fdba74",
    "itfrombit": "#a3e635",
    "pregeometry": "#c4b5fd",
    "holography": "#fde047",
    "cosmology": "#f9a8d4",
    "computable": "#2dd4bf",
    "gut": "#f87171",
    "classical": "#38bdf8",
    "distribution": "#d8b4fe",
    "measure": "#6ee7b7",
    "functional_integral": "#818cf8",
    "awareness": "#e879f9",
    "condensed": "#34d399",
}

CHAR_WIDTH_FACTOR = 0.55   # MUST match smoke-session-svg.py so what we lay out is
                           # exactly what the linter measures.


# ── XML / text helpers ───────────────────────────────────────────────
def xesc(s: str) -> str:
    return (str(s).replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace('"', "&quot;"))


def truncate(s: str, n: int) -> str:
    s = (s or "").strip()
    return s if len(s) <= n else s[: max(0, n - 1)].rstrip() + "…"


def text_w(s: str, fs: float, factor: float = CHAR_WIDTH_FACTOR) -> float:
    """Estimate rendered width in user units (matches the validator)."""
    return len(s or "") * fs * factor


def fit(s: str, fs: float, max_w: float) -> str:
    """Ellipsize `s` to fit `max_w` at font-size `fs` (binary search on length)."""
    s = (s or "").strip()
    if text_w(s, fs) <= max_w:
        return s
    lo, hi = 0, len(s)
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if text_w(s[:mid] + "…", fs) <= max_w:
            lo = mid
        else:
            hi = mid - 1
    return (s[:lo].rstrip() + "…") if lo else "…"


def humanize(decl: str) -> str:
    """Plain-words fallback for the intuitive line when `description` is absent."""
    name = (decl or "").split(".")[-1]
    name = re.sub(r"_unconditional$", " (unconditional)", name)
    words = re.split(r"[_\s]+", name)
    out = " ".join(w for w in words if w)
    return out or decl


def basename(path: str) -> str:
    return (path or "").split("/")[-1]


def lean_link_ok(file: str) -> bool:
    """True when `file` is a path the dashboard's /api/file viewer will accept."""
    return bool(file and LEAN_PATH_RE.match(str(file)))


def _footer_link(x, y, label, fs, lean_file=None, lean_line=None, fill=None):
    """The footer <text>. When `lean_file` is a viewer-valid path, carry
    data-lean-file (+ data-lean-line) so a click opens the dashboard's in-app
    Lean source popup (underlined, link-coloured, ↗, cursor:pointer) — the
    delegation in shell.js handles it. DOMPurify keeps data-* + style, so the
    hook survives. Otherwise a plain dim line."""
    if lean_link_ok(lean_file):
        attrs = f' data-lean-file="{xesc(lean_file)}"'
        try:
            if lean_line and int(lean_line) > 0:
                attrs += f' data-lean-line="{int(lean_line)}"'
        except (TypeError, ValueError):
            pass
        return (f'<text x="{x}" y="{y}" font-size="{fs}"{attrs} style="cursor:pointer" '
                f'text-decoration="underline" fill="{LINK_COL}">{xesc(label)} ↗</text>')
    return (f'<text x="{x}" y="{y}" font-size="{fs}" '
            f'fill="{fill or BASE["dim"]}">{xesc(label)}</text>')


def _lin(a: float, b: float, n: int) -> list:
    if n <= 1:
        return [a]
    return [a + (b - a) * i / (n - 1) for i in range(n)]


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
    targets = (prio or {}).get("targets", []) if isinstance(prio, dict) else []
    if not targets:
        return None, False
    fr = [t for t in targets if t.get("is_frontier")]
    if fr:
        return fr[0], True
    return targets[0], False


# ── Honesty ──────────────────────────────────────────────────────────
def honesty_badge(entry: dict | None) -> tuple[str, str]:
    """(label, tone) for a proved/target entry, driven by proof_kind/status."""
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


def is_keystone(entry: dict | None) -> bool:
    """A keystone proof earns the taller 900x120 feature strip: a hard result,
    a cascade that unblocks many downstream results, or a flagged frontier."""
    if not entry:
        return False
    diff = ((entry.get("difficulty") or "").lower()).replace(" ", "-")
    if diff in ("hard", "very-hard", "millennium"):
        return True
    if len(entry.get("blocks") or []) >= 3:
        return True
    return bool(entry.get("is_frontier"))


# ── Deterministic per-theorem uniqueness engine ──────────────────────
def seed_of(decl: str) -> int:
    """Stable 64-bit seed from a decl_name. Reproducible across processes/runs
    (NOT Python hash(), which is salted per-process via PYTHONHASHSEED)."""
    h = hashlib.sha1((decl or "").encode("utf-8")).digest()
    return int.from_bytes(h[:8], "big")


class Rng:
    """SplitMix64 deterministic stream. Same seed -> same sequence."""
    __slots__ = ("s",)

    def __init__(self, seed: int):
        self.s = seed & 0xFFFFFFFFFFFFFFFF

    def _next(self) -> int:
        self.s = (self.s + 0x9E3779B97F4A7C15) & 0xFFFFFFFFFFFFFFFF
        z = self.s
        z = ((z ^ (z >> 30)) * 0xBF58476D1CE4E5B9) & 0xFFFFFFFFFFFFFFFF
        z = ((z ^ (z >> 27)) * 0x94D049BB133111EB) & 0xFFFFFFFFFFFFFFFF
        return z ^ (z >> 31)

    def unit(self) -> float:
        return (self._next() >> 11) / float(1 << 53)

    def rng(self, lo: float, hi: float) -> float:
        return lo + (hi - lo) * self.unit()

    def irange(self, lo: int, hi: int) -> int:
        return lo + int(self.unit() * (hi - lo + 1))

    def pick(self, seq):
        return seq[int(self.unit() * len(seq)) % len(seq)]


@dataclass(frozen=True)
class MotifParams:
    hue_rot: float      # degrees, HSL rotation off the domain tint
    count: int          # primary element count (eigenvalues / nodes / arcs)
    gap: float          # normalized gap/spacing fraction
    phase: float        # radians, global phase offset
    amp: float          # normalized amplitude fraction
    stroke_w: float     # stroke rhythm
    skew: float         # asymmetry / tilt
    anim_dur: float     # seconds, animation period (difficulty-scaled)
    accent_idx: int     # highlighted element (ground state / fixed point)
    jitter: tuple       # per-node (dx, dy) nudges, length == count


# Per-domain primary-count ranges so each motif reads at the right density.
_DOMAIN_COUNT = {
    "spectral": (5, 7), "lie": (6, 6), "qft": (3, 4), "operator": (4, 4),
    "darwinism": (5, 7), "itfrombit": (6, 8), "pregeometry": (6, 8),
    "cosmology": (1, 1), "computable": (4, 5), "gut": (3, 3),
    "classical": (3, 4), "condensed": (2, 2), "measurement": (3, 4),
}
_DIFF_DUR = {
    "trivial": 6.5, "easy": 7.5, "medium": 9.0, "moderate": 9.0,
    "hard": 11.0, "very-hard": 13.0, "very hard": 13.0, "millennium": 13.0,
}


def derive_params(decl: str, domain: str, difficulty: str = "") -> MotifParams:
    r = Rng(seed_of(decl or domain or "frontier"))
    hue = r.rng(-26.0, 26.0)
    lo, hi = _DOMAIN_COUNT.get(domain, (4, 6))
    count = max(2, r.irange(lo, hi))
    gap = r.rng(0.16, 0.38)
    phase = r.unit() * 2.0 * math.pi
    amp = r.rng(0.14, 0.30)
    stroke = r.rng(0.8, 1.5)
    skew = r.rng(-0.18, 0.18)
    dur = _DIFF_DUR.get((difficulty or "").lower(), 9.0) + r.rng(-0.8, 0.8)
    accent = r.irange(0, count - 1)
    jitter = tuple((r.rng(-1.5, 1.5), r.rng(-1.5, 1.5)) for _ in range(count))
    return MotifParams(hue, count, gap, phase, amp, stroke, skew, dur, accent, jitter)


_DEFAULT_PARAMS = derive_params("", "frontier", "")


def _hex_to_hls(hex_color):
    s = (hex_color or "").lstrip("#")
    if len(s) != 6:
        return None
    try:
        r, g, b = (int(s[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
    except ValueError:
        return None
    return colorsys.rgb_to_hls(r, g, b)


def _hls_to_hex(h, l, sat):
    r2, g2, b2 = colorsys.hls_to_rgb(h % 1.0, max(0.0, min(1.0, l)), max(0.0, min(1.0, sat)))
    return "#%02x%02x%02x" % (round(r2 * 255), round(g2 * 255), round(b2 * 255))


def rotate_hue(hex_color: str, deg: float) -> str:
    """Rotate a hex colour's hue by `deg` degrees in HSL. No new deps."""
    hls = _hex_to_hls(hex_color)
    if hls is None:
        return hex_color
    h, l, sat = hls
    return _hls_to_hex(h + deg / 360.0, l, sat)


def lighten(hex_color: str, dl: float = 0.18, ds: float = 0.06) -> str:
    """Lighten + slightly saturate a hex colour (for glow highlights)."""
    hls = _hex_to_hls(hex_color)
    if hls is None:
        return hex_color
    h, l, sat = hls
    return _hls_to_hex(h, l + dl, sat + ds)


def make_palette(domain: str, p: "MotifParams") -> tuple:
    """A 3-colour palette seeded per theorem: (primary, accent, glow). The
    accent is a hue-rotated complement so every strip reads as two-tone, and
    the glow is a brightened primary for halos. Different decls → different
    hue_rot → a different palette, so no two strips share a colour scheme."""
    base = DOMAIN_TINT.get(domain, DOMAIN_TINT["frontier"])
    primary = rotate_hue(base, p.hue_rot)
    accent = rotate_hue(base, p.hue_rot + 148.0 + p.skew * 40.0)
    glow = lighten(primary, 0.24, 0.05)
    return (primary, accent, glow)


def _halo(cx, cy, r, col, op=0.22):
    return f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r:.1f}" fill="{col}" opacity="{op}"/>'


# ── Domain detection ─────────────────────────────────────────────────
# Ordered specific-first so a Quantum-Darwinism / it-from-bit / cosmology decl
# is not swallowed by the broad qft / operator / frontier buckets.
_DOMAIN_KEYS = [
    ("itfrombit", ("itfrombit", "it_from_bit", "it-from-bit", "wheeler", "brainfuck",
                   "tape", "cellular", "automaton", "turing", "rule110", "register_machine")),
    ("awareness", ("aware", "isaware", "kleene", "self_refer", "introspect",
                   "honest_count", "participatory", "alphabetiz")),
    ("darwinism", ("darwin", "redundan", "fragment", "einselect", "pointer_state",
                   "broadcast", "objectiv")),
    ("measurement", ("born", "measurement", "collapse", "decoher", "lindblad",
                     "bell", "hidden_variable", "lhv")),
    ("pregeometry", ("pregeom", "causal", "causet", "poset", "sprinkle", "regge",
                     "spin_network", "tensor_network", "hasse")),
    ("holography", ("bekenstein", "holograph", "bousso", "horizon_area", "area_law",
                    "entropy_bound", "ryu")),
    ("cosmology", ("cyclic", "bounce", "ekpyrot", "conformal", "ccc", "cosmolog",
                   "aeon", "friedmann", "desitter", "de_sitter")),
    ("gut", ("grand_unif", "su5", "so10", "spin10", "symmetry_break", "higgs",
             "weinberg", "unification")),
    ("computable", ("computable", "certified", "approx", "cauchy", "real_arith",
                    "rational_approx", "gap_correct")),
    ("distribution", ("schwartz", "tempered", "distribution", "fourier", "mollif",
                      "test_function")),
    ("functional_integral", ("functional_integral", "gaussian_measure", "cameron",
                             "martin", "reflection_positiv", "path_integral",
                             "osterwalder", "schwinger")),
    ("classical", ("hamilton", "symplect", "poisson", "lagrang", "phase_space",
                   "geodesic", "kepler", "newton")),
    ("condensed", ("condensed", "tight_binding", "hubbard", "ising", "chern",
                   "topolog", "band_structure")),
    ("measure", ("riesz", "signed_measure", "perron", "frobenius", "zeta",
                 "riemann_hyp", "positivity")),
    ("spectral", ("spectr", "eigen", "diagonal", "resolvent", "pvm", "stone",
                  "mass_gap", "massgap", "gap")),
    ("gauge", ("gauge", "connection", "bundle", "holonomy", "wilson", "curvature",
               "fiber", "yang")),
    ("lie", ("lie", "su(", "sun", "spin(", "root", "killing", "weyl", "clebsch",
             "casimir", "representation")),
    ("qft", ("qft", "wightman", "fock", "field", "haag", "lcqft", "boson",
             "fermion", "creation", "annihil")),
    ("info", ("landau", "kolmogorov", "thermo", "entropy", "shannon", "kraft",
              "erasure", "margolus", "solomonoff", "compression")),
    ("sheaf", ("sheaf", "cohomolog", "cech", "nerve", "elephant", "descent")),
    ("operator", ("matrix", "hermitian", "courant", "fischer", "operator",
                  "hilbert", "adjoint", "unbounded", "schmidt", "trace")),
]


def pick_domain(entry: dict | None) -> str:
    hay = " ".join(str((entry or {}).get(k, "")) for k in ("decl_name", "name", "file"))
    hay += " " + " ".join((entry or {}).get("tags", []) or [])
    hay = hay.lower()
    for dom, keys in _DOMAIN_KEYS:
        if any(k in hay for k in keys):
            return dom
    return "frontier"


# ── Principle captions (the "why") ───────────────────────────────────
# The caption is chosen from the decl's name, description and domain, never from
# its proof, so it cannot know whether the strip shows a theorem or that
# theorem's refutation: emit.sh asks for a celebration strip on every `proved`
# event that names a target, and a target absent from .sorry-db
# (`free_scalar_not_hasMassGap` and `naive_landauer_fails_imperfect_erasure` on
# 2026-11-16) would still get one. A line that asserts a result ("the spectrum
# has a strictly positive mass gap") is then false on one member of a theorem /
# refutation pair. That defect was latent: as of 2026-11-18 no `proved` event
# had named either refutation, so no archived strip carries one. Two of the
# changed lines were live as wrong verdicts: the fallback's "pushes the
# boundary", and the mass-gap line on 27 briefing strips (sessions 983-1012)
# under the open NEXT GAP target Wightman_massGap_implies_OS_massGap. Since 2026-11-16
# the `info` line and every keyword line in `_SUBJECT_LINES` NAME THE SUBJECT
# ("about the mass gap: …") instead of asserting a result, and the no-keyword
# fallback says plainly that no summary exists. Only those eight lines changed.
# The other domain lines still state a textbook principle of their
# field and can still read as a claim about the decl (spectral asserts a gap;
# holography a boundary-area cap); they are unchanged here, spectral because
# docs/SVG-PROTOCOL.md quotes it. Pinned by tests/test-svg-principle-captions.py.
FRONTIER_CAPTION = "no plain-language summary yet; the Lean statement is the claim"

PRINCIPLE = {
    "spectral": "energy levels sit in a discrete ladder with a gap above the ground state",
    "gauge": "carrying a frame around a loop rotates it — that twist is the field",
    "lie": "the symmetry's building blocks form a rigid, balanced root pattern",
    "qft": "a field is infinitely many coupled oscillators; particles are its modes",
    "info": "about information: entropy, coding, computation and heat",
    "sheaf": "local pieces glue into a global whole exactly when their overlaps agree",
    "operator": "in its own eigenbasis the operator is just a diagonal matrix",
    "measurement": "measurement picks one branch with probability equal to its amplitude squared",
    "darwinism": "the world looks classical because one fact is copied across many witnesses",
    "itfrombit": "physical law runs on an underlying computation — 'it' from 'bit'",
    "pregeometry": "spacetime is a discrete web of cause and effect, not a smooth backdrop",
    "holography": "a region's information is capped by its boundary area, not its volume",
    "cosmology": "the universe contracts to a bounce and re-expands across aeons",
    "computable": "a real number is a stream of rationals with a shrinking certified error",
    "gut": "one big symmetry shatters into the Standard Model below a critical energy",
    "classical": "the system flows along closed orbits that preserve phase-space area",
    "distribution": "a spike and a spread-out wave are Fourier partners of each other",
    "measure": "a positive functional is secretly integration against a measure",
    "functional_integral": "the amplitude sums over every field history between the endpoints",
    "awareness": "a system that maps onto a stable description of itself has a fixed point",
    "condensed": "allowed energies form bands; a gap and a winding number label the phase",
    "frontier": FRONTIER_CAPTION,
}

# Keyword subject lines, first match wins (same keywords, order and domain
# condition as before 2026-11-16; only the wording changed). Each entry is
# (substrings of the lowercased decl_name/description/name, domains it is
# restricted to or None, subject line).
_SUBJECT_LINES = (
    (("mass_gap", "massgap"), None,
     "about the mass gap: whether the spectrum has a gap above the vacuum"),
    (("undecid",), None,
     "about decidability: which questions an algorithm can settle"),
    (("kraft",), None,
     "about prefix-free codes and Kraft's inequality on code lengths"),
    (("landauer",), None,
     "about Landauer's principle: how erasing information relates to heat"),
    (("reflection",), ("functional_integral", "qft"),
     "about reflection positivity of Euclidean correlation functions"),
    (("bell", "hidden_variable", "lhv"), None,
     "about Bell inequalities and local hidden-variable models"),
)


def principle_for(domain: str, entry: dict | None) -> str:
    """The strip's plain-language caption for `entry` in `domain`. A keyword
    subject line wins over the domain line; an unknown domain falls back to
    FRONTIER_CAPTION. It reads the decl's name, description and domain, never
    the proof, and does not try to read polarity words such as `not_`, so a
    keyword or fallback line has to be true of a statement and of its
    refutation alike."""
    base = PRINCIPLE.get(domain, PRINCIPLE["frontier"])
    hay = " ".join(str((entry or {}).get(k, "")) for k in
                   ("decl_name", "description", "name")).lower()
    for keys, domains, line in _SUBJECT_LINES:
        if any(k in hay for k in keys) and (domains is None or domain in domains):
            return line
    return base


# ── Motif library (22 scientific diagrams) ───────────────────────────
# Each renderer draws a canonical textbook figure for its domain (researched
# 2026-06-16) inside the box (x,y,w,h), mapping a 300x84 design space via X()/Y()
# so coordinates are absolute (the layout linter reads them directly). Two-tone:
# `c` = primary structure, `a` = accent (the key feature), `g` = glow halo.
# Ornament (axis labels, ticks) is gated on `det` (the tall desktop/feature
# canvas) so the short mobile band stays a clean core. A `fill="freeze"`
# *resolving* animation is honest only for a genuine proof (`resolved`).
def _arrow(x1, y1, x2, y2, col, sw=1.3, op=0.9, head=5.0):
    ang = math.atan2(y2 - y1, x2 - x1)
    a1, a2 = ang + 2.5, ang - 2.5
    return (f'<line x1="{x1:.0f}" y1="{y1:.0f}" x2="{x2:.0f}" y2="{y2:.0f}" '
            f'stroke="{col}" stroke-width="{sw}" opacity="{op}"/>'
            f'<polyline points="{x2+head*math.cos(a1):.0f},{y2+head*math.sin(a1):.0f} '
            f'{x2:.0f},{y2:.0f} {x2+head*math.cos(a2):.0f},{y2+head*math.sin(a2):.0f}" '
            f'fill="none" stroke="{col}" stroke-width="{sw}" opacity="{op}"/>')


def _mapper(x, y, w, h):
    return (lambda v: x + v * w / 300.0), (lambda v: y + v * h / 84.0)


def _ladder(x, y, w, h, pal, p, resolved):
    # spectral: energy-level diagram with a spectral gap Δ above the ground state
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(28), Y(78), X(28), Y(6), c, 1.2, 0.6)]
    if det:
        out.append(f'<text x="{X(8):.0f}" y="{Y(13):.0f}" fill="{c}" font-size="8" opacity="0.7">E</text>')
    levels = [18, 34, 50, 66]
    for i, ly in enumerate(levels):
        ground = (i == len(levels) - 1)
        col = a if ground else c
        op = 0.95 if ground else 0.7
        op0 = op
        anim = ''
        out.append(f'<line x1="{X(60):.0f}" y1="{Y(ly):.0f}" x2="{X(150):.0f}" y2="{Y(ly):.0f}" '
                   f'stroke="{col}" stroke-width="{1.6 if ground else 1}" opacity="{op0}">{anim}</line>')
        if det:
            out.append(f'<line x1="{X(24):.0f}" y1="{Y(ly):.0f}" x2="{X(28):.0f}" y2="{Y(ly):.0f}" '
                       f'stroke="{c}" stroke-width="0.8" opacity="0.4"/>')
    out.append(f'<line x1="{X(176):.0f}" y1="{Y(50):.0f}" x2="{X(176):.0f}" y2="{Y(66):.0f}" '
               f'stroke="{a}" stroke-width="1.2" opacity="0.9"><animate attributeName="opacity" '
               f'values="0.4;1;0.4" dur="{p.anim_dur*0.4:.1f}s" repeatCount="indefinite"/></line>')
    out.append(f'<line x1="{X(172):.0f}" y1="{Y(50):.0f}" x2="{X(180):.0f}" y2="{Y(50):.0f}" stroke="{a}" stroke-width="1.1" opacity="0.85"/>')
    out.append(f'<line x1="{X(172):.0f}" y1="{Y(66):.0f}" x2="{X(180):.0f}" y2="{Y(66):.0f}" stroke="{a}" stroke-width="1.1" opacity="0.85"/>')
    out.append(f'<text x="{X(188):.0f}" y="{Y(62):.0f}" fill="{a}" font-size="9" opacity="0.95">Δ</text>')
    return "".join(out)


def _loop(x, y, w, h, pal, p, resolved):
    # gauge: Wilson loop / holonomy — transport around C rotates the frame by θ
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    cx, cy, r = X(150), Y(44), min(w * 0.12, h * 0.4)
    bx, by = cx + r, cy
    out = [_halo(cx, cy, r * 0.9, g, 0.16),
           f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="none" stroke="{c}" stroke-width="2" opacity="0.7"/>',
           f'<polyline points="{cx+6:.0f},{cy-r-3:.0f} {cx+11:.0f},{cy-r+1:.0f} {cx+6:.0f},{cy-r+4:.0f}" '
           f'fill="none" stroke="{c}" stroke-width="1.1" opacity="0.7"/>',
           f'<circle cx="{bx:.0f}" cy="{by:.0f}" r="2.4" fill="{c}" opacity="0.9"/>',
           _arrow(bx, by, bx + 26, by, c, 1.5, 0.85),
           _arrow(bx, by, bx + 20, by - 17, a, 1.7, 0.95)]
    out.append(f'<path d="M{bx+26:.0f} {by:.0f} A26 26 0 0 0 {bx+20:.0f} {by-17:.0f}" '
               f'fill="none" stroke="{a}" stroke-width="1" opacity="0.6"/>')
    if det:
        out.append(f'<text x="{X(118):.0f}" y="{Y(48):.0f}" fill="{c}" font-size="8" opacity="0.7">C</text>')
        out.append(f'<text x="{bx+28:.0f}" y="{by-10:.0f}" fill="{a}" font-size="9" opacity="0.95">θ</text>')
    return "".join(out)


def _lattice(x, y, w, h, pal, p, resolved):
    # lie: A2 (su(3)) root system — hexagonal star of six roots, two simple roots
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    O = (X(150), Y(42))
    R = min(w * 0.13, h * 0.4)
    out = [_halo(O[0], O[1], R * 0.5, g, 0.16)]
    simple = {0, 2}
    verts = []
    for k in range(6):
        ang = math.pi / 3 * k
        vx, vy = O[0] + R * math.cos(ang), O[1] + R * math.sin(ang)
        verts.append((vx, vy))
    out.append('<polygon points="' + " ".join(f"{vx:.0f},{vy:.0f}" for vx, vy in verts) +
               f'" fill="none" stroke="{c}" stroke-width="0.8" opacity="0.4"/>')
    for k, (vx, vy) in enumerate(verts):
        col = a if k in simple else c
        sw = 1.8 if k in simple else 1.2
        op = 0.95 if k in simple else 0.7
        op0 = op
        anim = ''
        out.append(f'<line x1="{O[0]:.0f}" y1="{O[1]:.0f}" x2="{vx:.0f}" y2="{vy:.0f}" '
                   f'stroke="{col}" stroke-width="{sw}" opacity="{op*0.7:.2f}"/>')
        out.append(f'<circle cx="{vx:.0f}" cy="{vy:.0f}" r="{2.6 if k in simple else 2}" fill="{col}" opacity="{op0}">{anim}</circle>')
    out.append(f'<circle cx="{O[0]:.0f}" cy="{O[1]:.0f}" r="2.6" fill="{c}" opacity="0.95"/>')
    if det:
        out.append(f'<text x="{verts[0][0]+5:.0f}" y="{verts[0][1]+4:.0f}" fill="{a}" font-size="8" opacity="0.95">α₁</text>')
        out.append(f'<text x="{verts[2][0]-16:.0f}" y="{verts[2][1]-2:.0f}" fill="{a}" font-size="8" opacity="0.95">α₂</text>')
    return "".join(out)


def _chain(x, y, w, h, pal, p, resolved):
    # qft: Feynman s-channel — e+e- annihilate to a virtual photon γ producing a pair
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    v1, v2 = (X(110), Y(42)), (X(190), Y(42))
    legs = [((X(20), Y(14)), v1), ((X(20), Y(70)), v1),
            (v2, (X(280), Y(14))), (v2, (X(280), Y(70)))]
    out = []
    for (p0, p1) in legs:
        out.append(f'<line x1="{p0[0]:.0f}" y1="{p0[1]:.0f}" x2="{p1[0]:.0f}" y2="{p1[1]:.0f}" '
                   f'stroke="{c}" stroke-width="1.3" opacity="0.7"/>')
    # incoming fermion-flow arrowheads (midway on the two left legs)
    for (p0, p1) in legs[:2]:
        mx, my = (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2
        ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
        out.append(f'<polyline points="{mx-4*math.cos(ang-2.5):.0f},{my-4*math.sin(ang-2.5):.0f} '
                   f'{mx:.0f},{my:.0f} {mx-4*math.cos(ang+2.5):.0f},{my-4*math.sin(ang+2.5):.0f}" '
                   f'fill="none" stroke="{c}" stroke-width="1.1" opacity="0.7"/>')
    # wavy virtual photon between the vertices
    wd = [f'M{v1[0]:.0f} {v1[1]:.0f}']
    n = 7
    for i in range(1, n + 1):
        px = v1[0] + (v2[0] - v1[0]) * i / n
        wd.append(f'q{(v2[0]-v1[0])/n/2:.0f} {-7 if i%2 else 7} {(v2[0]-v1[0])/n:.0f} 0')
    out.append(f'<path d="{" ".join(wd)}" fill="none" stroke="{a}" stroke-width="1.8" opacity="0.9"/>')
    out.append(f'<circle cx="{v1[0]:.0f}" cy="{v1[1]:.0f}" r="3" fill="{c}" opacity="0.95"/>')
    out.append(f'<circle cx="{v2[0]:.0f}" cy="{v2[1]:.0f}" r="3" fill="{c}" opacity="0.95"/>')
    if det:
        out.append(f'<text x="{X(12):.0f}" y="{Y(12):.0f}" fill="{c}" font-size="8" opacity="0.7">e⁻</text>')
        out.append(f'<text x="{X(12):.0f}" y="{Y(78):.0f}" fill="{c}" font-size="8" opacity="0.7">e⁺</text>')
        out.append(f'<text x="{X(144):.0f}" y="{Y(30):.0f}" fill="{a}" font-size="9" opacity="0.95">γ</text>')
    return "".join(out)


def _well(x, y, w, h, pal, p, resolved):
    # info: Landauer double-well erasure — two bit states collapse to one, cost kT ln2
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(24), Y(72), X(24), Y(8), c, 1.1, 0.55),
           _arrow(X(24), Y(72), X(290), Y(72), c, 1.1, 0.55),
           f'<path d="M{X(40):.0f} {Y(30):.0f} C{X(80):.0f} {Y(78):.0f} {X(110):.0f} {Y(78):.0f} '
           f'{X(150):.0f} {Y(50):.0f} C{X(190):.0f} {Y(78):.0f} {X(220):.0f} {Y(78):.0f} '
           f'{X(260):.0f} {Y(30):.0f}" fill="none" stroke="{c}" stroke-width="1.6" opacity="0.7"/>']
    out.append(f'<line x1="{X(150):.0f}" y1="{Y(50):.0f}" x2="{X(150):.0f}" y2="{Y(72):.0f}" '
               f'stroke="{a}" stroke-width="1" opacity="0.6" stroke-dasharray="2 2"/>')
    if resolved:
        out.append(f'<circle cx="{X(95):.0f}" cy="{Y(64):.0f}" r="4" fill="{a}" opacity="0.95">'
                   f'<animate attributeName="cx" values="{X(95):.0f};{X(150):.0f}" dur="1.2s" fill="freeze"/>'
                   f'<animate attributeName="cy" values="{Y(64):.0f};{Y(70):.0f}" dur="1.2s" fill="freeze"/></circle>')
    else:
        out.append(f'<circle cx="{X(95):.0f}" cy="{Y(64):.0f}" r="4" fill="{a}" opacity="0.95"/>')
    if det:
        out.append(f'<text x="{X(10):.0f}" y="{Y(14):.0f}" fill="{c}" font-size="8" opacity="0.7">U</text>')
        out.append(f'<text x="{X(89):.0f}" y="{Y(82):.0f}" fill="{c}" font-size="8" opacity="0.6">0</text>')
        out.append(f'<text x="{X(204):.0f}" y="{Y(82):.0f}" fill="{c}" font-size="8" opacity="0.6">1</text>')
        out.append(f'<text x="{X(154):.0f}" y="{Y(46):.0f}" fill="{a}" font-size="8" opacity="0.95">kT ln2</text>')
    return "".join(out)


def _nerve(x, y, w, h, pal, p, resolved):
    # sheaf: Čech nerve — local sections over U,V glue iff they agree on the overlap
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    cu, cv, cy, r = X(126), X(174), Y(44), min(w * 0.135, h * 0.38)
    out = [f'<circle cx="{cu:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="{c}" opacity="0.08"/>',
           f'<circle cx="{cu:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.6"/>',
           f'<circle cx="{cv:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="{c}" opacity="0.08"/>',
           f'<circle cx="{cv:.0f}" cy="{cy:.0f}" r="{r:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.6"/>',
           f'<ellipse cx="{X(150):.0f}" cy="{cy:.0f}" rx="{(cv-cu)*0.55:.0f}" ry="{r*0.78:.0f}" '
           f'fill="{a}" opacity="0.18" stroke="{a}" stroke-width="1" stroke-opacity="0.5"/>']
    # local section arcs meeting at the overlap top
    mtop = Y(22)
    out.append(f'<path d="M{cu-r+4:.0f} {Y(30):.0f} Q{cu:.0f} {Y(14):.0f} {X(150):.0f} {mtop:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.7"/>')
    out.append(f'<path d="M{X(150):.0f} {mtop:.0f} Q{cv:.0f} {Y(14):.0f} {cv+r-4:.0f} {Y(30):.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.7"/>')
    out.append(f'<circle cx="{X(150):.0f}" cy="{mtop:.0f}" r="2.6" fill="{a}" opacity="0.95"/>')
    if det:
        out.append(f'<text x="{cu-r-1:.0f}" y="{cy+3:.0f}" fill="{c}" font-size="8" opacity="0.75">U</text>')
        out.append(f'<text x="{cv+r-6:.0f}" y="{cy+3:.0f}" fill="{c}" font-size="8" opacity="0.75">V</text>')
        out.append(f'<text x="{X(150):.0f}" y="{cy+r*0.78+9:.0f}" fill="{a}" font-size="8" '
                   f'text-anchor="middle" opacity="0.95">U∩V</text>')
    return "".join(out)


def _diag(x, y, w, h, pal, p, resolved):
    # operator: spectral decomposition — A is diagonal in its eigenbasis (λ on the diagonal)
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    L, R, T, B = X(62), X(198), Y(14), Y(74)
    out = [f'<polyline points="{L:.0f},{T:.0f} {L-6:.0f},{T:.0f} {L-6:.0f},{B:.0f} {L:.0f},{B:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.75"/>',
           f'<polyline points="{R:.0f},{T:.0f} {R+6:.0f},{T:.0f} {R+6:.0f},{B:.0f} {R:.0f},{B:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.75"/>']
    cols = [L, X(110), X(150), R]
    rows = [T, Y(34), Y(54), B]
    for gx in cols[1:3]:
        out.append(f'<line x1="{gx:.0f}" y1="{T+2:.0f}" x2="{gx:.0f}" y2="{B-2:.0f}" stroke="{c}" stroke-width="0.5" opacity="0.25"/>')
    for gy in rows[1:3]:
        out.append(f'<line x1="{L+2:.0f}" y1="{gy:.0f}" x2="{R-2:.0f}" y2="{gy:.0f}" stroke="{c}" stroke-width="0.5" opacity="0.25"/>')
    out.append(f'<line x1="{X(74):.0f}" y1="{Y(24):.0f}" x2="{X(186):.0f}" y2="{Y(66):.0f}" stroke="{a}" stroke-width="6" opacity="0.14"/>')
    diag = [(X(82), Y(29), "λ₁"), (X(122), Y(49), "λ₂"), (X(162), Y(69), "λ₃")]
    for i, (dx, dy, lab) in enumerate(diag):
        anim = ''
        op0 = 0.95
        if det:
            out.append(f'<text x="{dx:.0f}" y="{dy:.0f}" fill="{a}" font-size="9" '
                       f'font-weight="600" opacity="{op0}">{lab}{anim}</text>')
        else:
            out.append(f'<circle cx="{dx:.0f}" cy="{dy-3:.0f}" r="3" fill="{a}" opacity="{op0}">{anim}</circle>')
    if det:
        out.append(f'<text x="{X(232):.0f}" y="{Y(48):.0f}" fill="{c}" font-size="9" opacity="0.7">A</text>')
    return "".join(out)


def _frontier(x, y, w, h, pal, p, resolved):
    # frontier: Huygens wavefronts — nested arcs expanding from a source, accent edge
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    sx, sy = X(40), Y(42)
    out = [_halo(sx, sy, 5, g, 0.3), f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="2.6" fill="{c}" opacity="0.9"/>']
    radii = [min(w, h * 1.8) * v for v in (0.12, 0.2, 0.28)]
    for i, rr in enumerate(radii):
        out.append(f'<path d="M{sx:.0f} {sy-rr:.0f} A{rr:.0f} {rr:.0f} 0 0 1 {sx:.0f} {sy+rr:.0f}" '
                   f'fill="none" stroke="{c}" stroke-width="1" opacity="{0.55-i*0.12:.2f}"/>')
    rf = min(w, h * 1.8) * 0.34
    out.append(f'<path d="M{sx:.0f} {sy-rf:.0f} A{rf:.0f} {rf:.0f} 0 0 1 {sx:.0f} {sy+rf:.0f}" '
               f'fill="none" stroke="{a}" stroke-width="2" opacity="0.85"><animate attributeName="opacity" '
               f'values="0.4;0.9;0.4" dur="{p.anim_dur*0.4:.1f}s" repeatCount="indefinite"/></path>')
    out.append(f'<line x1="{sx:.0f}" y1="{sy:.0f}" x2="{X(272):.0f}" y2="{sy:.0f}" stroke="{c}" stroke-width="0.8" opacity="0.35" stroke-dasharray="2 3"/>')
    if det:
        out.append(f'<text x="{X(28):.0f}" y="{sy-6:.0f}" fill="{c}" font-size="8" opacity="0.7">S</text>')
        out.append(f'<text x="{X(276):.0f}" y="{sy+3:.0f}" fill="{c}" font-size="8" opacity="0.6">r</text>')
    return "".join(out)


def _born(x, y, w, h, pal, p, resolved):
    # measurement: Bloch sphere — qubit state vector at angle θ between the poles
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    cx, cy = X(150), Y(42)
    R = min(w * 0.13, h * 0.4)
    out = [f'<ellipse cx="{cx:.0f}" cy="{cy:.0f}" rx="{R:.0f}" ry="{R:.0f}" fill="none" stroke="{c}" stroke-width="1.3" opacity="0.65"/>',
           f'<ellipse cx="{cx:.0f}" cy="{cy:.0f}" rx="{R:.0f}" ry="{R*0.32:.0f}" fill="none" stroke="{c}" stroke-width="0.8" opacity="0.4"/>',
           f'<line x1="{cx:.0f}" y1="{cy-R-4:.0f}" x2="{cx:.0f}" y2="{cy+R+4:.0f}" stroke="{c}" stroke-width="0.8" opacity="0.45"/>',
           f'<circle cx="{cx:.0f}" cy="{cy-R:.0f}" r="1.6" fill="{c}" opacity="0.7"/>',
           f'<circle cx="{cx:.0f}" cy="{cy+R:.0f}" r="1.6" fill="{c}" opacity="0.7"/>']
    tipx, tipy = cx + R * 0.7, cy - R * 0.7
    out.append(_arrow(cx, cy, tipx, tipy, a, 1.7, 0.95))
    out.append(f'<circle cx="{tipx:.0f}" cy="{tipy:.0f}" r="2" fill="{a}" opacity="0.95">'
               f'<animate attributeName="cx" values="{tipx:.0f};{cx+R*0.78:.0f};{tipx:.0f}" dur="{p.anim_dur:.1f}s" repeatCount="indefinite"/></circle>')
    out.append(f'<path d="M{cx:.0f} {cy-R*0.55:.0f} A{R*0.55:.0f} {R*0.55:.0f} 0 0 1 {cx+R*0.4:.0f} {cy-R*0.38:.0f}" fill="none" stroke="{a}" stroke-width="1" opacity="0.6"/>')
    if det:
        out.append(f'<text x="{cx+5:.0f}" y="{cy-R-3:.0f}" fill="{c}" font-size="8" opacity="0.75">|0⟩</text>')
        out.append(f'<text x="{cx+5:.0f}" y="{cy+R+9:.0f}" fill="{c}" font-size="8" opacity="0.75">|1⟩</text>')
        out.append(f'<text x="{cx+8:.0f}" y="{cy-4:.0f}" fill="{a}" font-size="8" opacity="0.95">θ</text>')
    return "".join(out)


def _redundancy(x, y, w, h, pal, p, resolved):
    # darwinism: hub-and-spoke — system S's pointer state redundantly imprinted on fragments
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    sx, sy = X(80), Y(42)
    sr = min(w * 0.055, h * 0.16)
    out = [_halo(sx, sy, sr + 3, g, 0.2),
           f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{sr:.0f}" fill="none" stroke="{c}" stroke-width="1.6" opacity="0.8"/>',
           _arrow(sx, sy + 4, sx, sy - 5, a, 1.6, 0.95, 4)]
    frags = [(X(150), Y(18)), (X(214), Y(34)), (X(214), Y(66)), (X(150), Y(72))]
    fr = min(w * 0.034, h * 0.1)
    for k, (fx, fy) in enumerate(frags):
        hot = (k == 1)
        col = a if hot else c
        out.append(f'<line x1="{sx+sr:.0f}" y1="{sy:.0f}" x2="{fx:.0f}" y2="{fy:.0f}" stroke="{c}" stroke-width="0.8" opacity="0.35"/>')
        out.append(f'<circle cx="{fx:.0f}" cy="{fy:.0f}" r="{fr:.0f}" fill="none" stroke="{col}" stroke-width="{2 if hot else 1.2}" opacity="{0.95 if hot else 0.6}"/>')
        op0 = 0.9
        anim = ''
        out.append(f'<line x1="{fx:.0f}" y1="{fy+2:.0f}" x2="{fx:.0f}" y2="{fy-3:.0f}" stroke="{col}" stroke-width="1.4" opacity="{op0}">{anim}</line>')
    if det:
        out.append(f'<text x="{sx-3:.0f}" y="{sy+sr+11:.0f}" fill="{c}" font-size="8" opacity="0.75">S</text>')
        out.append(f'<text x="{frags[1][0]+fr+2:.0f}" y="{frags[1][1]+3:.0f}" fill="{a}" font-size="8" opacity="0.95">E</text>')
    return "".join(out)


def _tape(x, y, w, h, pal, p, resolved):
    # itfrombit: Turing tape with a read-write head — computation under the bits
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    n = 7
    cw = (X(264) - X(12)) / n
    top, bot = Y(30), Y(56)
    out = [f'<rect x="{X(12):.0f}" y="{top:.0f}" width="{X(264)-X(12):.0f}" height="{bot-top:.0f}" '
           f'fill="none" stroke="{c}" stroke-width="1" opacity="0.6"/>']
    for i in range(1, n):
        gx = X(12) + cw * i
        out.append(f'<line x1="{gx:.0f}" y1="{top:.0f}" x2="{gx:.0f}" y2="{bot:.0f}" stroke="{c}" stroke-width="0.7" opacity="0.4"/>')
    bits = "1011010"
    rr = Rng(seed_of("tape" + str(p.phase)))
    if det:
        for i in range(n):
            b = rr.irange(0, 1)
            out.append(f'<text x="{X(12)+cw*(i+0.5):.0f}" y="{Y(48):.0f}" fill="{c}" '
                       f'font-size="9" text-anchor="middle" opacity="0.65">{b}</text>')
        out.append(f'<text x="{X(2):.0f}" y="{Y(48):.0f}" fill="{c}" font-size="9" opacity="0.5">…</text>')
        out.append(f'<text x="{X(270):.0f}" y="{Y(48):.0f}" fill="{c}" font-size="9" opacity="0.5">…</text>')
    hc = X(12) + cw * 3.5
    poly = ";".join(f'{X(12)+cw*(k+0.5)-5:.0f},{bot+9:.0f} {X(12)+cw*(k+0.5)+5:.0f},{bot+9:.0f} {X(12)+cw*(k+0.5):.0f},{bot+1:.0f}' for k in range(n))
    out.append(f'<polygon points="{hc-5:.0f},{bot+9:.0f} {hc+5:.0f},{bot+9:.0f} {hc:.0f},{bot+1:.0f}" fill="{a}" opacity="0.95">'
               f'<animate attributeName="points" values="{poly}" dur="{p.anim_dur:.1f}s" calcMode="discrete" repeatCount="indefinite"/></polygon>')
    if det:
        out.append(f'<text x="{hc-3:.0f}" y="{bot+20:.0f}" fill="{a}" font-size="8" opacity="0.95">q</text>')
    return "".join(out)


def _causet(x, y, w, h, pal, p, resolved):
    # pregeometry: causal-set Hasse diagram — sprinkled events with causal links rising in time
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    nodes = [(40, 64), (145, 58), (92, 46), (228, 50), (176, 34), (260, 24), (208, 12), (124, 20)]
    links = [(0, 2), (1, 2), (2, 4), (3, 4), (4, 7), (5, 6), (7, 6)]
    accent_links = {(4, 7), (5, 6)}
    out = []
    for li, (i, j) in enumerate(links):
        p0, p1 = nodes[i], nodes[j]
        hot = (i, j) in accent_links
        col = a if hot else c
        out.append(f'<line x1="{X(p0[0]):.0f}" y1="{Y(p0[1]):.0f}" x2="{X(p1[0]):.0f}" y2="{Y(p1[1]):.0f}" '
                   f'stroke="{col}" stroke-width="{1.3 if hot else 1}" opacity="{0.85 if hot else 0.5}"/>')
    for k, (nx, ny) in enumerate(nodes):
        out.append(f'<circle cx="{X(nx):.0f}" cy="{Y(ny):.0f}" r="2.4" fill="{c}" opacity="0.85"/>')
    out.append(_arrow(X(22), Y(74), X(22), Y(12), a, 1.1, 0.6))
    if det:
        out.append(f'<text x="{X(26):.0f}" y="{Y(16):.0f}" fill="{a}" font-size="8" opacity="0.8">t</text>')
        out.append(f'<text x="{X(200):.0f}" y="{Y(58):.0f}" fill="{c}" font-size="8" opacity="0.6">≺</text>')
    return "".join(out)


def _holobound(x, y, w, h, pal, p, resolved):
    # holography: bulk-boundary disk — region info lives on the bounding area (S~A)
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    cx, cy = X(150), Y(42)
    R = min(w * 0.115, h * 0.38)
    out = [f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{R:.0f}" fill="{c}" opacity="0.1"/>',
           f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{R:.0f}" fill="none" stroke="{c}" stroke-width="1.4" opacity="0.6"/>']
    m = 12
    for k in range(m):
        ang = 2 * math.pi * k / m
        x1, y1 = cx + R * math.cos(ang), cy + R * math.sin(ang)
        x2, y2 = cx + (R + 5) * math.cos(ang), cy + (R + 5) * math.sin(ang)
        out.append(f'<line x1="{x1:.0f}" y1="{y1:.0f}" x2="{x2:.0f}" y2="{y2:.0f}" '
                   f'stroke="{a}" stroke-width="1.4" opacity="0.6"/>')
    out.append(f'<line x1="{cx+R:.0f}" y1="{cy:.0f}" x2="{cx+R+6:.0f}" y2="{cy:.0f}" '
               f'stroke="{a}" stroke-width="2.2" opacity="0.95"><animateTransform '
               f'attributeName="transform" type="rotate" from="0 {cx:.0f} {cy:.0f}" '
               f'to="360 {cx:.0f} {cy:.0f}" dur="{p.anim_dur:.1f}s" repeatCount="indefinite"/></line>')
    for ang in (0.6, 2.4, 4.2):
        out.append(f'<line x1="{cx+R*math.cos(ang):.0f}" y1="{cy+R*math.sin(ang):.0f}" x2="{cx:.0f}" y2="{cy:.0f}" stroke="{c}" stroke-width="0.6" opacity="0.3"/>')
    if det:
        out.append(f'<text x="{cx-13:.0f}" y="{cy+3:.0f}" fill="{c}" font-size="8" opacity="0.6">bulk</text>')
        out.append(f'<text x="{cx+R+3:.0f}" y="{cy-R+2:.0f}" fill="{a}" font-size="8" opacity="0.9">S~A</text>')
    return "".join(out)


def _cycle(x, y, w, h, pal, p, resolved):
    # cosmology: bouncing scale factor a(t) — contraction to a non-zero minimum, then re-expansion
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(24), Y(74), X(24), Y(8), c, 1.1, 0.55),
           _arrow(X(24), Y(70), X(290), Y(70), c, 1.1, 0.55)]
    d = (f"M{X(40):.0f} {Y(16):.0f} C{X(80):.0f} {Y(56):.0f} {X(100):.0f} {Y(56):.0f} {X(120):.0f} {Y(56):.0f} "
         f"C{X(150):.0f} {Y(56):.0f} {X(165):.0f} {Y(18):.0f} {X(190):.0f} {Y(18):.0f} "
         f"C{X(215):.0f} {Y(18):.0f} {X(232):.0f} {Y(56):.0f} {X(250):.0f} {Y(56):.0f} "
         f"C{X(266):.0f} {Y(56):.0f} {X(276):.0f} {Y(30):.0f} {X(282):.0f} {Y(20):.0f}")
    out.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="1.6" opacity="0.75"/>')
    out.append(f'<line x1="{X(24):.0f}" y1="{Y(56):.0f}" x2="{X(270):.0f}" y2="{Y(56):.0f}" stroke="{a}" stroke-width="0.9" opacity="0.55" stroke-dasharray="3 3"/>')
    out.append(f'<circle cx="{X(110):.0f}" cy="{Y(56):.0f}" r="3" fill="{a}" opacity="0.95">'
               f'<animateMotion path="{d}" dur="{p.anim_dur:.1f}s" repeatCount="indefinite"/></circle>')
    if det:
        out.append(f'<text x="{X(12):.0f}" y="{Y(14):.0f}" fill="{c}" font-size="8" opacity="0.7">a</text>')
        out.append(f'<text x="{X(286):.0f}" y="{Y(78):.0f}" fill="{c}" font-size="8" opacity="0.6">t</text>')
        out.append(f'<text x="{X(96):.0f}" y="{Y(66):.0f}" fill="{a}" font-size="8" opacity="0.9">min</text>')
    return "".join(out)


def _interval(x, y, w, h, pal, p, resolved):
    # computable: a real as nested shrinking certified intervals converging on x
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [f'<line x1="{X(12):.0f}" y1="{Y(74):.0f}" x2="{X(292):.0f}" y2="{Y(74):.0f}" stroke="{c}" stroke-width="1" opacity="0.55"/>']
    lim = X(176)
    out.append(f'<line x1="{lim:.0f}" y1="{Y(12):.0f}" x2="{lim:.0f}" y2="{Y(78):.0f}" stroke="{a}" stroke-width="1" opacity="0.7" stroke-dasharray="2 2"/>')
    out.append(f'<circle cx="{lim:.0f}" cy="{Y(74):.0f}" r="2.6" fill="{a}" opacity="0.95"/>')
    brackets = [(70, 282, 20), (110, 244, 34), (144, 208, 48), (162, 190, 62)]
    for k, (lx, rx, ly) in enumerate(brackets):
        anim = ''
        op0 = 0.7
        out.append(f'<path d="M{X(lx):.0f} {Y(ly)-5:.0f} L{X(lx):.0f} {Y(ly)+5:.0f} M{X(lx):.0f} {Y(ly):.0f} '
                   f'L{X(rx):.0f} {Y(ly):.0f} M{X(rx):.0f} {Y(ly)-5:.0f} L{X(rx):.0f} {Y(ly)+5:.0f}" '
                   f'fill="none" stroke="{c if k % 2 else a}" stroke-width="1.3" opacity="{op0}">{anim}</path>')
    if det:
        out.append(f'<text x="{lim+3:.0f}" y="{Y(18):.0f}" fill="{a}" font-size="8" opacity="0.95">x</text>')
        out.append(f'<text x="{X(40):.0f}" y="{Y(18):.0f}" fill="{c}" font-size="8" opacity="0.6">aₙ</text>')
        out.append(f'<text x="{X(286):.0f}" y="{Y(18):.0f}" fill="{c}" font-size="8" opacity="0.6">cₙ</text>')
    return "".join(out)


def _breaking(x, y, w, h, pal, p, resolved):
    # gut: gauge-coupling unification — three running couplings meet at the GUT scale M_U
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(30), Y(74), X(290), Y(74), c, 1.1, 0.55),
           f'<line x1="{X(30):.0f}" y1="{Y(74):.0f}" x2="{X(30):.0f}" y2="{Y(10):.0f}" stroke="{c}" stroke-width="1.1" opacity="0.55"/>']
    meet = (X(250), Y(22))
    starts = [(64, a, "g₁"), (46, c, "g₂"), (30, c, "g₃")]
    for sy, col, lab in starts:
        out.append(f'<line x1="{X(40):.0f}" y1="{Y(sy):.0f}" x2="{meet[0]:.0f}" y2="{meet[1]:.0f}" stroke="{col}" stroke-width="1.4" opacity="0.7"/>')
    out.append(f'<line x1="{meet[0]:.0f}" y1="{meet[1]:.0f}" x2="{meet[0]:.0f}" y2="{Y(74):.0f}" stroke="{a}" stroke-width="0.9" opacity="0.6" stroke-dasharray="3 3"/>')
    halo = (f'<animate attributeName="r" values="4;6;4" dur="2s" repeatCount="indefinite"/>')
    out.append(f'<circle cx="{meet[0]:.0f}" cy="{meet[1]:.0f}" r="4" fill="{a}" opacity="0.95">{halo}</circle>')
    if det:
        out.append(f'<text x="{X(44):.0f}" y="{Y(64)+3:.0f}" fill="{a}" font-size="8" opacity="0.85">g₁</text>')
        out.append(f'<text x="{X(44):.0f}" y="{Y(44)-3:.0f}" fill="{c}" font-size="8" opacity="0.6">g₂</text>')
        out.append(f'<text x="{meet[0]-8:.0f}" y="{Y(74)+8:.0f}" fill="{a}" font-size="8" opacity="0.9">Mᵤ</text>')
    return "".join(out)


def _flow(x, y, w, h, pal, p, resolved):
    # classical: Hamiltonian phase portrait — nested orbits, separatrix, center & saddles
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    cx, cy = X(150), Y(42)
    out = [_arrow(X(20), cy, X(288), cy, c, 1, 0.5),
           _arrow(cx, Y(76), cx, Y(8), c, 1, 0.5)]
    for k in (1, 2):
        rx, ry = X(150 + 18 * k) - cx, Y(42 + 12 * k) - cy
        out.append(f'<ellipse cx="{cx:.0f}" cy="{cy:.0f}" rx="{rx:.0f}" ry="{ry:.0f}" fill="none" stroke="{c}" stroke-width="0.9" opacity="{0.6-k*0.12:.2f}"/>')
    sL, sR = X(70), X(230)
    out.append(f'<path d="M{sL:.0f} {cy:.0f} C{X(110):.0f} {Y(10):.0f} {X(190):.0f} {Y(10):.0f} {sR:.0f} {cy:.0f} '
               f'C{X(190):.0f} {Y(74):.0f} {X(110):.0f} {Y(74):.0f} {sL:.0f} {cy:.0f} Z" fill="none" stroke="{a}" stroke-width="1.3" opacity="0.8"/>')
    for sxp in (sL, sR):
        out.append(f'<path d="M{sxp-3:.0f} {cy-3:.0f} L{sxp+3:.0f} {cy+3:.0f} M{sxp-3:.0f} {cy+3:.0f} L{sxp+3:.0f} {cy-3:.0f}" stroke="{a}" stroke-width="1.2" opacity="0.85"/>')
    out.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="2.2" fill="{c}" opacity="0.9"/>')
    rx1, ry1 = X(168) - cx, Y(54) - cy
    orbit = f"M{cx+rx1:.0f} {cy:.0f} A{rx1:.0f} {ry1:.0f} 0 1 1 {cx+rx1-0.1:.0f} {cy:.0f}"
    out.append(f'<circle r="2" fill="{a}" opacity="0.9"><animateMotion path="{orbit}" dur="{p.anim_dur:.1f}s" repeatCount="indefinite"/></circle>')
    if det:
        out.append(f'<text x="{X(282):.0f}" y="{cy+11:.0f}" fill="{c}" font-size="8" opacity="0.6">θ</text>')
        out.append(f'<text x="{cx+4:.0f}" y="{Y(14):.0f}" fill="{c}" font-size="8" opacity="0.6">ω</text>')
    return "".join(out)


def _kernel(x, y, w, h, pal, p, resolved):
    # distribution: Fourier pair — a Dirac δ spike and its spread-out wave transform
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [f'<line x1="{X(12):.0f}" y1="{Y(64):.0f}" x2="{X(140):.0f}" y2="{Y(64):.0f}" stroke="{c}" stroke-width="1" opacity="0.55"/>',
           f'<line x1="{X(168):.0f}" y1="{Y(64):.0f}" x2="{X(296):.0f}" y2="{Y(64):.0f}" stroke="{c}" stroke-width="1" opacity="0.55"/>']
    out.append(_arrow(X(40), Y(64), X(40), Y(16), a, 1.8, 0.9))
    out.append(f'<path d="M{X(170):.0f} {Y(40):.0f} Q{X(186):.0f} {Y(18):.0f} {X(202):.0f} {Y(40):.0f} '
               f'T{X(234):.0f} {Y(40):.0f} T{X(266):.0f} {Y(40):.0f} T{X(296):.0f} {Y(40):.0f}" '
               f'fill="none" stroke="{a}" stroke-width="1.5" opacity="0.85"/>')
    out.append(_arrow(X(146), Y(40), X(166), Y(40), c, 1, 0.6))
    if det:
        out.append(f'<text x="{X(44):.0f}" y="{Y(22):.0f}" fill="{a}" font-size="9" opacity="0.95">δ</text>')
        out.append(f'<text x="{X(148):.0f}" y="{Y(34):.0f}" fill="{c}" font-size="8" opacity="0.7">FT</text>')
        out.append(f'<text x="{X(130):.0f}" y="{Y(74):.0f}" fill="{c}" font-size="8" opacity="0.6">x</text>')
        out.append(f'<text x="{X(288):.0f}" y="{Y(74):.0f}" fill="{c}" font-size="8" opacity="0.6">k</text>')
    return "".join(out)


def _riesz(x, y, w, h, pal, p, resolved):
    # measure: Riesz — a positive functional is integration against a measure (area under f)
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(26), Y(68), X(284), Y(68), c, 1.1, 0.55),
           _arrow(X(26), Y(68), X(26), Y(12), c, 1.1, 0.55)]
    curve = (f"M{X(40):.0f} {Y(68):.0f} C{X(80):.0f} {Y(14):.0f} {X(150):.0f} {Y(10):.0f} {X(200):.0f} {Y(40):.0f} "
             f"S{X(262):.0f} {Y(60):.0f} {X(270):.0f} {Y(68):.0f}")
    out.append(f'<path d="{curve} Z" fill="{a}" opacity="0.18" stroke="none"/>')
    out.append(f'<path d="{curve}" fill="none" stroke="{c}" stroke-width="1.5" opacity="0.7"/>')
    for i, sxp in enumerate((90, 140, 190)):
        topy = (30, 16, 40)[i]
        out.append(f'<line x1="{X(sxp):.0f}" y1="{Y(68):.0f}" x2="{X(sxp):.0f}" y2="{Y(topy):.0f}" '
                   f'stroke="{a}" stroke-width="0.9" opacity="0.45"/>')
    if det:
        out.append(f'<text x="{X(108):.0f}" y="{Y(22):.0f}" fill="{c}" font-size="8" opacity="0.7">f</text>')
        out.append(f'<text x="{X(150):.0f}" y="{Y(58):.0f}" fill="{a}" font-size="8" opacity="0.9">∫f dμ</text>')
    return "".join(out)


def _path(x, y, w, h, pal, p, resolved):
    # functional_integral: path integral with Osterwalder-Schrader reflection at τ=0
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [f'<line x1="{X(150):.0f}" y1="{Y(8):.0f}" x2="{X(150):.0f}" y2="{Y(78):.0f}" stroke="{a}" stroke-width="1.2" opacity="0.75" stroke-dasharray="3 3"/>']
    el, er = (X(30), Y(42)), (X(270), Y(42))
    offs = [(-12, 8), (0, 0), (12, -8)]
    for di, (o1, o2) in enumerate(offs):
        out.append(f'<path d="M{el[0]:.0f} {el[1]:.0f} C{X(70):.0f} {Y(42)+o1:.0f} {X(110):.0f} {Y(42)+o2:.0f} {X(150):.0f} {Y(42)+o2:.0f}" fill="none" stroke="{c}" stroke-width="1" opacity="0.6"/>')
        out.append(f'<path d="M{X(150):.0f} {Y(42)+o2:.0f} C{X(190):.0f} {Y(42)+o2:.0f} {X(230):.0f} {Y(42)+o1:.0f} {er[0]:.0f} {er[1]:.0f}" fill="none" stroke="{c}" stroke-width="1" opacity="0.6"/>')
    out.append(f'<circle cx="{el[0]:.0f}" cy="{el[1]:.0f}" r="3" fill="{c}" opacity="0.9"/>')
    out.append(f'<circle cx="{er[0]:.0f}" cy="{er[1]:.0f}" r="3" fill="{c}" opacity="0.9"/>')
    if det:
        out.append(f'<text x="{X(138):.0f}" y="{Y(18):.0f}" fill="{a}" font-size="9" opacity="0.95">τ</text>')
        out.append(f'<text x="{X(250):.0f}" y="{Y(76):.0f}" fill="{c}" font-size="8" opacity="0.6">Θ</text>')
    return "".join(out)


def _fixedpoint(x, y, w, h, pal, p, resolved):
    # awareness: Kleene fixed point — a self-loop, f(e)=e (a description of itself)
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    nx, ny, nr = X(150), Y(40), min(w * 0.062, h * 0.22)
    out = [_arrow(X(80), ny, nx - nr, ny, c, 1.2, 0.6),
           _halo(nx, ny, nr + 2, g, 0.18),
           f'<circle cx="{nx:.0f}" cy="{ny:.0f}" r="{nr:.0f}" fill="none" stroke="{c}" stroke-width="1.8" opacity="0.8"/>',
           f'<text x="{nx:.0f}" y="{ny+4:.0f}" fill="{c}" font-size="10" text-anchor="middle" opacity="0.9">e</text>']
    d = f"M{nx+nr:.0f} {ny-4:.0f} C{nx+nr+34:.0f} {ny-30:.0f} {nx+nr+34:.0f} {ny+30:.0f} {nx+nr:.0f} {ny+4:.0f}"
    out.append(f'<path d="{d}" fill="none" stroke="{a}" stroke-width="1.6" opacity="0.8"/>')
    out.append(f'<polygon points="{nx+nr-1:.0f},{ny+2:.0f} {nx+nr+8:.0f},{ny+1:.0f} {nx+nr+5:.0f},{ny+9:.0f}" fill="{a}" opacity="0.9"/>')
    out.append(f'<circle r="2" fill="{a}" opacity="0.9"><animateMotion path="{d}" dur="{p.anim_dur*0.8:.1f}s" repeatCount="indefinite"/></circle>')
    if det:
        out.append(f'<text x="{nx+nr+30:.0f}" y="{ny+3:.0f}" fill="{a}" font-size="9" opacity="0.9">f</text>')
        out.append(f'<text x="{nx:.0f}" y="{ny+nr+14:.0f}" fill="{a}" font-size="8" text-anchor="middle" opacity="0.9">f(e)=e</text>')
    return "".join(out)


def _band(x, y, w, h, pal, p, resolved):
    # condensed: band structure E(k) — valence & conduction bands with a gap and Chern label
    c, a, g = pal
    X, Y = _mapper(x, y, w, h)
    det = h > 48
    out = [_arrow(X(30), Y(76), X(30), Y(8), c, 1.1, 0.55),
           _arrow(X(30), Y(76), X(284), Y(76), c, 1.1, 0.55)]
    out.append(f'<path d="M{X(60):.0f} {Y(16):.0f} Q{X(155):.0f} {Y(50):.0f} {X(250):.0f} {Y(16):.0f}" fill="none" stroke="{c}" stroke-width="1.5" opacity="0.7"/>')
    out.append(f'<path d="M{X(60):.0f} {Y(72):.0f} Q{X(155):.0f} {Y(40):.0f} {X(250):.0f} {Y(72):.0f}" fill="none" stroke="{c}" stroke-width="1.5" opacity="0.7"/>')
    out.append(f'<line x1="{X(200):.0f}" y1="{Y(42):.0f}" x2="{X(200):.0f}" y2="{Y(48):.0f}" stroke="{a}" stroke-width="1.3" opacity="0.9"/>')
    out.append(f'<line x1="{X(196):.0f}" y1="{Y(42):.0f}" x2="{X(204):.0f}" y2="{Y(42):.0f}" stroke="{a}" stroke-width="1.1" opacity="0.85"/>')
    out.append(f'<line x1="{X(196):.0f}" y1="{Y(48):.0f}" x2="{X(204):.0f}" y2="{Y(48):.0f}" stroke="{a}" stroke-width="1.1" opacity="0.85"/>')
    out.append(f'<circle cx="{X(60):.0f}" cy="{Y(72):.0f}" r="2" fill="{a}" opacity="0.9"><animateMotion '
               f'path="M0 0 Q{X(155)-X(60):.0f} {Y(40)-Y(72):.0f} {X(250)-X(60):.0f} 0" dur="{p.anim_dur:.1f}s" repeatCount="indefinite"/></circle>')
    if det:
        out.append(f'<text x="{X(16):.0f}" y="{Y(12):.0f}" fill="{c}" font-size="8" opacity="0.7">E</text>')
        out.append(f'<text x="{X(278):.0f}" y="{Y(72):.0f}" fill="{c}" font-size="8" opacity="0.6">k</text>')
        out.append(f'<text x="{X(206):.0f}" y="{Y(48):.0f}" fill="{a}" font-size="8" opacity="0.9">Δ</text>')
        out.append(f'<text x="{X(232):.0f}" y="{Y(22):.0f}" fill="{a}" font-size="8" opacity="0.9">C=1</text>')
    return "".join(out)


_MOTIFS = {
    "spectral": _ladder, "gauge": _loop, "lie": _lattice, "qft": _chain,
    "info": _well, "sheaf": _nerve, "operator": _diag, "frontier": _frontier,
    "measurement": _born, "darwinism": _redundancy, "itfrombit": _tape,
    "pregeometry": _causet, "holography": _holobound, "cosmology": _cycle,
    "computable": _interval, "gut": _breaking, "classical": _flow,
    "distribution": _kernel, "measure": _riesz, "functional_integral": _path,
    "awareness": _fixedpoint, "condensed": _band,
}


def render_motif(domain: str, x, y, w, h, params: MotifParams | None = None,
                 tone: str = "proved") -> str:
    fn = _MOTIFS.get(domain, _frontier)
    p = params or _DEFAULT_PARAMS
    pal = make_palette(domain, p)
    resolved = (tone == "proved")
    return f'<g opacity="0.95">{fn(x, y, w, h, pal, p, resolved)}</g>'


# ── Strip composer ───────────────────────────────────────────────────
def badge_width(label: str, fs: float) -> float:
    return int(len(label) * fs * 0.62) + 14


def _short_badge(label: str) -> str:
    return (label or "").split(" · ")[0]


def _badge(label, tone, x, y, fs):
    col = TONE.get(tone, TONE["open"])
    w = badge_width(label, fs)
    return (f'<g><rect x="{x}" y="{y}" width="{w:.0f}" height="{fs+8}" rx="{(fs+8)//2}" '
            f'fill="{col}" opacity="0.16"/>'
            f'<text x="{x+7}" y="{y+fs+1}" fill="{col}" font-size="{fs}" '
            f'font-weight="700" letter-spacing="0.04em">{xesc(label)}</text></g>')


# Desktop text/motif columns. The text column ends a full GUTTER before the
# motif box begins, so text and motif are disjoint by construction — no
# overlap is possible for any decl-name length.
PAD_L = 14
MOTIF_X = 594
GUTTER = 12
TEXT_R = MOTIF_X - GUTTER          # 582
TEXT_W = TEXT_R - PAD_L            # 568


def _backdrop(w, h, dom, params, rx, gbox):
    """The colourful base layer drawn under every strip: a vertical panel
    gradient, a seeded accent-radial glow over the motif zone, and a primary→
    accent→glow gradient top bar. `gbox=(cx,cy,rx,ry)` positions the glow; ids
    are suffixed per-palette so multiple strips can be inlined without clashing."""
    c, a, g = make_palette(dom, params)
    uid = c.lstrip("#")[:4] + a.lstrip("#")[:2]
    parts = [
        f'<defs>'
        f'<linearGradient id="pn{uid}" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0" stop-color="#16203f"/><stop offset="1" stop-color="#0a0f1f"/></linearGradient>'
        f'<linearGradient id="br{uid}" x1="0" y1="0" x2="1" y2="0">'
        f'<stop offset="0" stop-color="{c}"/><stop offset="1" stop-color="{a}"/></linearGradient>',
    ]
    if gbox:
        parts.append(f'<radialGradient id="gl{uid}" cx="0.5" cy="0.5" r="0.5">'
                     f'<stop offset="0" stop-color="{a}" stop-opacity="0.32"/>'
                     f'<stop offset="1" stop-color="{a}" stop-opacity="0"/></radialGradient>')
    parts.append('</defs>')
    parts.append(f'<rect width="{w}" height="{h}" rx="{rx}" fill="url(#pn{uid})"/>')
    if gbox:
        gx, gy, grx, gry = gbox
        parts.append(f'<ellipse cx="{gx:.0f}" cy="{gy:.0f}" rx="{grx:.0f}" ry="{gry:.0f}" '
                     f'fill="url(#gl{uid})"/>')
    parts.append(f'<rect width="{w}" height="4" rx="2" fill="url(#br{uid})"/>')
    return "".join(parts)


def render_strip(content: dict, viewport: str = "desktop", feature: bool = False) -> str:
    """Compose one strip variant.

    content = {
      'badge': (label, tone), 'kicker': str, 'primary': str, 'secondary': str,
      'domain': str, 'decl': str (seed), 'principle': str, 'difficulty': str
    }
    Returns a complete <svg ...>...</svg> string, well under the 4 KB cap.
    """
    if feature and viewport == "desktop":
        fsvg = _render_feature(content)
        # A very long Lean-source href on a heavy motif can push the taller
        # feature strip over the message cap; fall back to the leaner standard
        # strip (which still carries the link + explainer) rather than truncate.
        if len(fsvg.encode("utf-8")) <= 3940:
            return fsvg
    w, h = CANVAS.get(viewport, CANVAS["desktop"])
    dom = content.get("domain", "frontier")
    badge_label, tone = content.get("badge", ("RECORDED", "open"))
    kicker = content.get("kicker", "")
    primary = content.get("primary", "")
    secondary = content.get("secondary", "")
    principle = content.get("principle", "")
    seed_key = content.get("decl") or primary or dom
    params = derive_params(seed_key, dom, content.get("difficulty", ""))
    _pc, _pa, pg = make_palette(dom, params)   # explainer colour = bright glow tint

    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
        f'font-family="ui-monospace,Menlo,monospace" role="img" '
        f'aria-label="{xesc(badge_label)}: {xesc(primary)}. {xesc(principle or secondary)}">',
    ]
    meaning = content.get("meaning", "")
    if viewport == "desktop":
        out.append(_backdrop(w, h, dom, params, 4, (745, 58, 154, 54)))
        out.append(render_motif(dom, MOTIF_X, 8, w - MOTIF_X - 8, h - 16, params, tone))
        out.append(_badge(badge_label, tone, PAD_L, 9, 9))
        if kicker:
            kx = PAD_L + badge_width(badge_label, 9) + 8
            avail = TEXT_R - kx
            if avail >= 40:
                out.append(f'<text x="{kx:.0f}" y="19" fill="{BASE["faint"]}" '
                           f'font-size="8.5">{xesc(fit(kicker, 8.5, avail))}</text>')
        prim = primary
        if text_w(prim, 14) > TEXT_W and "." in prim:
            prim = prim.split(".")[-1]
        # name -> plain meaning -> general principle -> linked locator
        out.append(f'<text x="{PAD_L}" y="40" fill="{BASE["text"]}" font-size="14" '
                   f'font-weight="600">{xesc(fit(prim, 14, TEXT_W))}</text>')
        if meaning:
            out.append(f'<text x="{PAD_L}" y="60" fill="{BASE["dim"]}" font-size="10.5">'
                       f'{xesc(fit(meaning, 10.5, TEXT_W))}</text>')
        if principle:
            out.append(f'<text x="{PAD_L}" y="79" fill="{pg}" font-size="10" '
                       f'font-style="italic" opacity="0.95">{xesc(fit(principle, 10, TEXT_W))}</text>')
        lf = content.get("lean_file", "")
        linked = lean_link_ok(lf)
        out.append(_footer_link(PAD_L, 101, fit(secondary, 9, TEXT_W - (16 if linked else 0)),
                                9, lf, content.get("lean_line")))
    else:
        # Portrait twin: stacked name -> meaning -> principle -> locator -> figure.
        tw = w - 28
        out.append(_backdrop(w, h, dom, params, 8, (180, 178, 150, 20)))
        out.append(_badge(_short_badge(badge_label), tone, 14, 18, 11))
        out.append(f'<text x="14" y="56" fill="{BASE["text"]}" font-size="14" '
                   f'font-weight="600">{xesc(fit(primary, 14, tw))}</text>')
        if meaning:
            for i, line in enumerate(_wrap(meaning, 40)[:2]):
                out.append(f'<text x="14" y="{80 + i*18}" fill="{BASE["dim"]}" font-size="10.5">'
                           f'{xesc(fit(line, 10.5, tw))}</text>')
        if principle:
            for i, line in enumerate(_wrap(principle, 38)[:2]):
                out.append(f'<text x="14" y="{122 + i*18}" fill="{pg}" font-size="11" '
                           f'font-style="italic" opacity="0.95">{xesc(fit(line, 11, tw))}</text>')
        lf = content.get("lean_file", "")
        linked = lean_link_ok(lf)
        out.append(_footer_link(14, 162, fit(secondary, 10, tw - (18 if linked else 0)),
                                10, lf, content.get("lean_line")))
        out.append(render_motif(dom, 12, 170, w - 24, 26, params, tone))
    out.append("</svg>")
    return "".join(out)


def _render_feature(content: dict) -> str:
    """The 900x120 keystone feature strip: the principle caption gets its own
    legible row beneath the symbolic statement, and the motif runs full height."""
    w, h = CANVAS["feature"]
    dom = content.get("domain", "frontier")
    badge_label, tone = content.get("badge", ("RECORDED", "open"))
    kicker = content.get("kicker", "")
    primary = content.get("primary", "")
    secondary = content.get("secondary", "")
    principle = content.get("principle", "")
    seed_key = content.get("decl") or primary or dom
    params = derive_params(seed_key, dom, content.get("difficulty", ""))
    tint = rotate_hue(DOMAIN_TINT.get(dom, "#93c5fd"), params.hue_rot)

    meaning = content.get("meaning", "")
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
        f'font-family="ui-monospace,Menlo,monospace" role="img" '
        f'aria-label="{xesc(badge_label)}: {xesc(primary)}. {xesc(meaning or principle)}">',
        _backdrop(w, h, dom, params, 5, (745, 76, 156, 64)),
        render_motif(dom, MOTIF_X, 10, w - MOTIF_X - 8, h - 20, params, tone),
        _badge(badge_label, tone, PAD_L, 12, 10),
    ]
    if kicker:
        kx = PAD_L + badge_width(badge_label, 10) + 8
        avail = TEXT_R - kx
        if avail >= 40:
            out.append(f'<text x="{kx:.0f}" y="24" fill="{BASE["faint"]}" '
                       f'font-size="9">{xesc(fit(kicker, 9, avail))}</text>')
    prim = primary
    if text_w(prim, 15) > TEXT_W and "." in prim:
        prim = prim.split(".")[-1]
    out.append(f'<text x="{PAD_L}" y="52" fill="{BASE["text"]}" font-size="15" '
               f'font-weight="600">{xesc(fit(prim, 15, TEXT_W))}</text>')
    if meaning:
        out.append(f'<text x="{PAD_L}" y="76" fill="{BASE["dim"]}" font-size="11.5">'
                   f'{xesc(fit(meaning, 11.5, TEXT_W))}</text>')
    if principle:
        out.append(f'<text x="{PAD_L}" y="100" fill="{tint}" font-size="11.5" '
                   f'font-style="italic" opacity="0.92">{xesc(fit(principle, 11.5, TEXT_W))}</text>')
    lf = content.get("lean_file", "")
    linked = lean_link_ok(lf)
    out.append(_footer_link(PAD_L, 128, fit(content.get("locator", ""), 9.5, TEXT_W - (16 if linked else 0)),
                            9.5, lf, content.get("lean_line"), fill=BASE["faint"]))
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

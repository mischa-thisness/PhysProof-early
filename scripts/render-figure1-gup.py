#!/usr/bin/env python3
"""
Render the GUP-pillar (Grand Unified Proof) subgraph as a clustered SVG.

Adapted from `scripts/render-figure1-yang-mills.py` and
`scripts/render-figure1-bootstrap.py` (sessions 445-446).

Key shape differences vs the other two pillars:
  * Tiny in-scope (8 sorry-db nodes); ALL status=done.
  * The honest "openness" of GUP lives in 10 axioms (6 L3 + 4 L4
    placeholders) and 3 named-open infrastructure blockers
    (Higgs / β-functions / noSmallSubgroups) per chapter plan §7.
  * The structure is a four-way LATERAL FAN through GeorgiGlashow /
    PatiSalam / Spin10 — NOT the vertical lattice-up of YM. The figure
    is drawn HORIZONTALLY: root on the left, three branches in the
    centre (stacked vertically — the literal "lateral" fan), capstone
    on the right. This shape reads L→R as the chapter plan §3 framing
    demands.
  * Upstream YM Clay axiom is rendered as a separate dashed-red node
    below the root, with a dashed-red curve into the capstone.
  * Three named-open infrastructure blockers (orange) and four L4
    placeholder axioms (yellow) are stacked in a right-side boundary
    column — visible as "partial-blocker" content without disrupting
    the main left→right reading path.

Two layout candidates were trialled (session 447):
  1. Vertical 4-row (top: open boundary, middle: root+branches+capstone,
     bottom: closures + validation). Renders the partial-blocker story
     prominently at top, but the lateral fan structure is weak.
  2. Horizontal lateral fan (this one). Lateral fan reads strongly,
     capstone obviously focal, partial-blocker boundary stacked on the
     right rail. WINNER on the "branched-not-lattice-up" criterion in
     `Papers/gup/CHAPTER-PLAN.md` § §3.

Outputs:
  Papers/gup/predrafting/04-figure1-prototype.svg   (horizontal, MAIN)
  Papers/gup/predrafting/04-figure1-alt-vertical.svg  (vertical, ALT)
"""
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

REPO = Path('/home/mischa/projects/PhysProof')
SORRY_DB = REPO / '.sorry-db'
STRAT = REPO / '.axiom-stratification.json'
OUT_SVG_MAIN = REPO / 'Papers/gup/predrafting/04-figure1-prototype.svg'
OUT_SVG_ALT = REPO / 'Papers/gup/predrafting/04-figure1-alt-vertical.svg'

d = json.load(open(SORRY_DB))
nodes_all = d['nodes']
sorrys = d['sorrys']
by_id = {n['id']: n for n in nodes_all}

strat = json.load(open(STRAT))
axioms_all = strat['axioms']

# GUP scope per docs/PILLAR-COMPLETION-CRITERIA.md § Pillar 2
SCOPE = [
    'PhysProof/Physics/GUT/',
    'PhysProof/Targets/GrandUnification.lean',
]


def in_scope(f):
    return f and any(f.startswith(p) for p in SCOPE)


seed_ids = {n['id'] for n in nodes_all if in_scope(n.get('file', ''))}

# Color logic (same as YM/Bootstrap renderers)
file_kinds = defaultdict(list)
for s in sorrys:
    f = s.get('file', '')
    pk = s.get('proof_kind', '')
    if f and pk:
        file_kinds[f].append(pk)


def color_for_file(f, status='done'):
    if status in ('ready', 'open', 'blocked'):
        return 'orange'
    if status == 'stuck':
        return 'gray'
    if status == 'axiom':
        return 'red' if 'MathLibDebt' in f else 'yellow'
    kinds = file_kinds.get(f, [])
    if not kinds:
        return 'green'
    cnts = Counter(kinds)
    total = sum(cnts.values())
    axiom_disc = cnts.get('axiom_discharged', 0)
    if total > 0 and axiom_disc / total > 0.5:
        return 'yellow'
    return 'green'


# Build the figure node set. Each entry: {id, label, cluster_key, category, count}
FIGURE_CLUSTERS = []  # list of (key, label, [(category, count), ...], style)

# Synthetic / derived clusters.
# (key, display label, list of (category, count) entries, style class)
FIGURE_CLUSTERS = [
    # Column A — root + Clay
    ('sm_root', 'SM gauge group (root)',
     [('green', 1)], 'branch'),
    ('ym_clay', 'Upstream YM Clay axiom',
     [('red', 1)], 'clay'),
    # Column B — three lateral GUT branches
    ('br_su5', 'SU(5) Georgi-Glashow branch',
     [('green', 1)], 'branch'),
    ('br_ps', 'SU(4)×SU(2)² Pati-Salam branch',
     [('green', 1)], 'branch'),
    ('br_spin10', 'Spin(10) Baez-Huerta branch',
     [('yellow', 1)], 'branch'),  # baez_huerta_commutative is axiom_discharged
    # Column C — branch closures
    ('cl_anomaly', 'Anomaly cancellation (closed)',
     [('green', 1)], 'closure'),
    ('cl_symbreak', 'Symmetry breaking (Higgs orbit)',
     [('green', 1)], 'closure'),
    ('cl_coupling', 'Coupling unification (β-funcs)',
     [('green', 1)], 'closure'),
    # Column D — open boundary stack: 3 named-open + 4 L4 placeholders
    ('open_higgs', 'Higgs mechanism (named-open, ~8 sessions)',
     [('orange', 1)], 'blocker'),
    ('open_beta', 'β-functions / coupling unification (named-open, ~8 sessions)',
     [('orange', 1)], 'blocker'),
    ('open_nss', 'noSmallSubgroups / Gleason-Yamabe (named-open, ~5 sessions)',
     [('orange', 1)], 'blocker'),
    ('ax_elitzur_fms', 'L4 placeholders — Elitzur / FMS',
     [('yellow', 2)], 'placeholder'),
    ('ax_ps_spin', 'L4 — Pati-Salam spin iso',
     [('yellow', 1)], 'placeholder'),
    ('ax_bekenstein', 'L4 — Bekenstein verification',
     [('yellow', 1)], 'placeholder'),
    # Column E — capstone + validation
    ('capstone', 'CAPSTONE: grand_unification',
     [('green', 1)], 'capstone'),
    ('validation', 'Empirical anchors (§9)',
     [('green', 3)], 'validation'),
]

cluster_by_key = {c[0]: c for c in FIGURE_CLUSTERS}


# Edges (src_key, tgt_key, kind)
EDGES = [
    # Root → branches
    ('sm_root', 'br_su5', 'fan'),
    ('sm_root', 'br_ps', 'fan'),
    ('sm_root', 'br_spin10', 'fan'),
    # Pati-Salam → Spin(10) (lateral)
    ('br_ps', 'br_spin10', 'fan'),
    # Branches → closures (SU(5) gates all three; Pati-Salam and Spin(10)
    # contribute too — drawn as lighter fan→capstone arcs to avoid clutter).
    ('br_su5', 'cl_anomaly', 'closure'),
    ('br_su5', 'cl_symbreak', 'closure'),
    ('br_su5', 'cl_coupling', 'closure'),
    # Closures → capstone
    ('cl_anomaly', 'capstone', 'closure'),
    ('cl_symbreak', 'capstone', 'closure'),
    ('cl_coupling', 'capstone', 'closure'),
    # Other branches → capstone (Pati-Salam, Spin(10))
    ('br_ps', 'capstone', 'capstone'),
    ('br_spin10', 'capstone', 'capstone'),
    # Upstream Clay → capstone (mass-gap universality discharge)
    ('ym_clay', 'capstone', 'clay'),
    # Blockers → closures / branches
    ('open_higgs', 'cl_symbreak', 'block'),
    ('open_beta', 'cl_coupling', 'block'),
    ('open_nss', 'br_spin10', 'block'),
    # Placeholders → branches/capstone
    ('ax_elitzur_fms', 'cl_symbreak', 'placeholder'),
    ('ax_ps_spin', 'br_ps', 'placeholder'),
    ('ax_bekenstein', 'capstone', 'placeholder'),
    # Capstone → validation
    ('capstone', 'validation', 'val'),
]


# ============================================================
# Shared rendering helpers
# ============================================================
COLOR_MAP = {
    'green': '#22a55a',
    'yellow': '#e5c400',
    'orange': '#ff8a00',
    'red': '#c8202a',
    'gray': '#7a7a7a',
}

STYLE_MAP = {
    'branch':      ('#f0f7f1', '#2a2a2a', 1.0, ''),
    'capstone':    ('#eef3fb', '#1a4f9f', 2.2, ''),
    'clay':        ('#fff3f3', '#c8202a', 1.6, '5,3'),
    'blocker':     ('#fff7eb', '#d97700', 1.6, ''),
    'placeholder': ('#fbf8e8', '#b09800', 1.2, ''),
    'closure':     ('#effaf2', '#2a8a55', 1.1, ''),
    'validation':  ('#f3f6fc', '#1a4f9f', 1.0, ''),
}

EDGE_STYLE = {
    'fan':         ('#1a4f9f', 0.65, 1.1, None, 'arrow-fan'),
    'capstone':    ('#1a4f9f', 0.85, 1.4, None, 'arrow-fan'),
    'clay':        ('#c8202a', 0.85, 1.6, '5,3', 'arrow-clay'),
    'block':       ('#d97700', 0.80, 1.1, '3,2', 'arrow-block'),
    'placeholder': ('#b09800', 0.65, 1.0, '2,2', 'arrow-placeholder'),
    'closure':     ('#2a8a55', 0.65, 1.1, None, 'arrow-closure'),
    'val':         ('#1a4f9f', 0.55, 1.0, None, 'arrow-fan'),
}


def esc(s):
    return (s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
             .replace("'", '&#39;').replace('"', '&quot;'))


def arrow_defs():
    parts = ['<defs>']
    for mid, fill in [('arrow-fan', '#1a4f9f'), ('arrow-clay', '#c8202a'),
                      ('arrow-block', '#d97700'), ('arrow-closure', '#2a8a55'),
                      ('arrow-placeholder', '#b09800')]:
        parts.append(f'<marker id="m-{mid}" viewBox="0 0 10 10" refX="9" refY="5" '
                     f'markerWidth="6" markerHeight="6" orient="auto-start-reverse">')
        parts.append(f'<path d="M0,0 L10,5 L0,10 Z" fill="{fill}"/>')
        parts.append('</marker>')
    parts.append('</defs>')
    return parts


def edge_anchor_horizontal(src_box, tgt_box):
    """Horizontal layout: prefer left/right exits."""
    sx, sy, sw, sh = src_box
    tx, ty, tw, th = tgt_box
    dx = tx - sx
    dy = ty - sy
    if abs(dx) > abs(dy) * 0.6:
        if dx > 0:
            x1, y1 = sx + sw / 2, sy
            x2, y2 = tx - tw / 2, ty
        else:
            x1, y1 = sx - sw / 2, sy
            x2, y2 = tx + tw / 2, ty
    else:
        if dy > 0:
            x1, y1 = sx, sy + sh / 2
            x2, y2 = tx, ty - th / 2
        else:
            x1, y1 = sx, sy - sh / 2
            x2, y2 = tx, ty + th / 2
    return x1, y1, x2, y2


def edge_anchor_vertical(src_box, tgt_box):
    """Vertical layout: prefer top/bottom exits."""
    sx, sy, sw, sh = src_box
    tx, ty, tw, th = tgt_box
    dx = tx - sx
    dy = ty - sy
    if abs(dy) > abs(dx) * 0.6:
        if dy > 0:
            x1, y1 = sx, sy + sh / 2
            x2, y2 = tx, ty - th / 2
        else:
            x1, y1 = sx, sy - sh / 2
            x2, y2 = tx, ty + th / 2
    else:
        if dx > 0:
            x1, y1 = sx + sw / 2, sy
            x2, y2 = tx - tw / 2, ty
        else:
            x1, y1 = sx - sw / 2, sy
            x2, y2 = tx + tw / 2, ty
    return x1, y1, x2, y2


def render_cluster(cx, cy, cw, ch, key, label, entries, style_class, capstone_size=False):
    """Render one cluster box. Returns SVG fragments."""
    parts = []
    fill, stroke, sw_, dash = STYLE_MAP[style_class]
    box_x = cx - cw / 2
    box_y = cy - ch / 2
    dash_attr = f' stroke-dasharray="{dash}"' if dash else ''
    parts.append(f'<rect x="{box_x:.1f}" y="{box_y:.1f}" width="{cw}" height="{ch}" '
                 f'rx="6" ry="6" fill="{fill}" stroke="{stroke}" stroke-width="{sw_}"{dash_attr}/>')
    # Title — wrap if long
    title = label
    title_lines = [title]
    if len(title) > 28:
        words = title.split(' ')
        mid = len(words) // 2
        title_lines = [' '.join(words[:mid]), ' '.join(words[mid:])]
    title_fs = 11.5 if style_class == 'capstone' else 10
    title_fw = 700 if style_class == 'capstone' else 600
    title_color = '#103265' if style_class == 'capstone' else '#111'
    for li, line in enumerate(title_lines):
        parts.append(f'<text x="{cx:.1f}" y="{box_y + 14 + li*12:.1f}" '
                     f'text-anchor="middle" font-size="{title_fs}" '
                     f'font-weight="{title_fw}" fill="{title_color}">{esc(line)}</text>')
    # Color tiles
    tile_y0 = box_y + 18 + len(title_lines) * 12
    tile_x0 = box_x + 10
    tile_w_avail = cw - 20
    tile_h_avail = max(20, ch - (tile_y0 - box_y) - 14)
    cat_list = []
    for cat, count in entries:
        cat_list.extend([cat] * count)
    n = len(cat_list)
    cols = max(1, int(math.sqrt(n * tile_w_avail / max(tile_h_avail, 1))))
    cols = min(cols, max(1, int(tile_w_avail / 14)))
    rows = math.ceil(n / cols)
    tile_w = tile_w_avail / cols
    tile_h = max(8, min(tile_w, tile_h_avail / max(rows, 1)))
    r_circ = max(3.5, min(tile_w, tile_h) * 0.34)
    if capstone_size:
        r_circ = max(r_circ, 18)
    pri = {'red': 0, 'orange': 1, 'yellow': 2, 'green': 3, 'gray': 4}
    cat_list_sorted = sorted(cat_list, key=lambda c: pri.get(c, 5))
    for i, cat in enumerate(cat_list_sorted):
        ri_, ci_ = divmod(i, cols)
        x = tile_x0 + (ci_ + 0.5) * tile_w
        y = tile_y0 + (ri_ + 0.5) * tile_h
        parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r_circ:.1f}" '
                     f'fill="{COLOR_MAP[cat]}" stroke="#222" stroke-width="0.4"/>')
    parts.append(f'<text x="{cx:.1f}" y="{box_y + ch - 4:.1f}" '
                 f'text-anchor="middle" font-size="9" fill="#444">'
                 f'{n} node{"" if n == 1 else "s"}</text>')
    return parts


def render_legend(LX, LY, cat_counts):
    parts = []
    items = [
        ('#22a55a', f'genuine ({cat_counts.get("green", 0)})'),
        ('#e5c400', f'L4 placeholder axiom ({cat_counts.get("yellow", 0)})'),
        ('#ff8a00', f'named-open infrastructure ({cat_counts.get("orange", 0)})'),
        ('#c8202a', f'inherited Clay axiom ({cat_counts.get("red", 0)})'),
    ]
    ox = LX
    for col, lab in items:
        parts.append(f'<circle cx="{ox + 7:.1f}" cy="{LY:.1f}" r="5" fill="{col}" '
                     f'stroke="#222" stroke-width="0.4"/>')
        parts.append(f'<text x="{ox + 18:.1f}" y="{LY + 3.5:.1f}" '
                     f'font-size="10" fill="#222">{esc(lab)}</text>')
        ox += 18 + len(lab) * 5.7 + 16
    return parts


def render_edges(positions, edges, anchor_fn):
    parts = []
    for (src, tgt, kind) in edges:
        if src not in positions or tgt not in positions:
            continue
        sbox = positions[src]
        tbox = positions[tgt]
        x1, y1, x2, y2 = anchor_fn(sbox, tbox)
        midx = (x1 + x2) / 2
        midy = (y1 + y2) / 2
        dx, dy = x2 - x1, y2 - y1
        norm = math.hypot(dx, dy) or 1.0
        perp_x = -dy / norm * 14
        perp_y = dx / norm * 14
        ctrl_x = midx + perp_x
        ctrl_y = midy + perp_y
        color, opacity, sw_, dash, arrow = EDGE_STYLE[kind]
        dash_attr = f' stroke-dasharray="{dash}"' if dash else ''
        parts.append(f'<path d="M{x1:.1f},{y1:.1f} Q{ctrl_x:.1f},{ctrl_y:.1f} '
                     f'{x2:.1f},{y2:.1f}" stroke="{color}" stroke-width="{sw_}" '
                     f'fill="none" opacity="{opacity}"{dash_attr} '
                     f'marker-end="url(#m-{arrow})"/>')
    return parts


# ============================================================
# LAYOUT 1 — HORIZONTAL LATERAL FAN (MAIN)
# ============================================================

def layout_horizontal():
    W, H = 1200, 900
    # Manually placed clusters, (cx, cy, cw, ch).
    positions = {
        # Column A — root + Clay (x ~ 220)
        'sm_root':        (220, 340, 200, 100),
        'ym_clay':        (220, 500, 200, 90),
        # Column B — three branches stacked (x ~ 460)
        'br_su5':         (460, 200, 210, 100),
        'br_ps':          (460, 350, 210, 100),
        'br_spin10':      (460, 500, 210, 100),
        # Column C — closures aligned with branches (x ~ 680)
        'cl_anomaly':     (680, 200, 200, 100),
        'cl_symbreak':    (680, 350, 200, 100),
        'cl_coupling':    (680, 500, 200, 100),
        # Column D — open boundary stack (x ~ 900)
        'open_higgs':     (900, 130, 200, 78),
        'open_beta':      (900, 215, 200, 78),
        'open_nss':       (900, 300, 200, 78),
        'ax_elitzur_fms': (900, 410, 200, 78),
        'ax_ps_spin':     (900, 495, 200, 78),
        'ax_bekenstein':  (900, 580, 200, 78),
        # Column E — capstone + validation (x ~ 1090)
        'capstone':       (1085, 350, 210, 160),
        'validation':     (1085, 580, 210, 110),
    }

    svg = []
    svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
               f'preserveAspectRatio="xMidYMid meet" '
               f'font-family="Helvetica, Arial, sans-serif">')
    svg.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="#fdfdfb"/>')
    svg.extend(arrow_defs())

    # Title
    svg.append(f'<text x="{W/2}" y="32" text-anchor="middle" '
               f'font-size="17" font-weight="600" fill="#111">'
               f'Grand Unified Proof pillar — module-clustered dependency graph (lateral fan)</text>')
    svg.append(f'<text x="{W/2}" y="54" text-anchor="middle" '
               f'font-size="11" fill="#444">'
               f'root (left) → three GUT branches (centre, stacked) → per-branch closures → '
               f'CAPSTONE <tspan font-style="italic">grand_unification</tspan> (right) · '
               f'open boundary (3 named blockers + 4 L4 placeholders) in right rail · '
               f'upstream YM Clay axiom inherited (dashed-red)</text>')

    # Column header labels (above each column)
    col_x = {'A': 220, 'B': 460, 'C': 680, 'D': 900, 'E': 1085}
    col_labels = {
        'A': 'Root + Upstream',
        'B': '3 GUT branches',
        'C': 'Branch closures',
        'D': 'Open boundary',
        'E': 'CAPSTONE + Anchors',
    }
    for k, x in col_x.items():
        svg.append(f'<text x="{x}" y="84" text-anchor="middle" '
                   f'font-size="10" font-style="italic" fill="#888">'
                   f'{col_labels[k]}</text>')

    # Edges first (behind boxes)
    svg.extend(render_edges(positions, EDGES, edge_anchor_horizontal))

    # Clusters
    for key, (cx, cy, cw, ch) in positions.items():
        cluster = cluster_by_key[key]
        _, label, entries, style = cluster
        svg.extend(render_cluster(cx, cy, cw, ch, key, label, entries, style,
                                  capstone_size=(key == 'capstone')))

    # Legend
    LX = 60
    LY = H - 60
    cat_counts = Counter()
    for _, _, entries, _ in FIGURE_CLUSTERS:
        for cat, count in entries:
            cat_counts[cat] += count
    svg.extend(render_legend(LX, LY, cat_counts))

    # Footer
    svg.append(f'<text x="60" y="{H - 32}" font-size="11" fill="#444">'
               f'Source: .sorry-db GUP-pillar subgraph (8 in-scope nodes, all status=done) '
               f'+ .axiom-stratification.json (10 GUP-scope axioms = 6 L3 + 4 L4) '
               f'+ chapter plan §7 named-open blockers (Higgs / β-functions / noSmallSubgroups).</text>')
    svg.append(f'<text x="60" y="{H - 16}" font-size="11" fill="#444">'
               f'Reading direction: left (root) → centre (three lateral branches) → right (capstone). '
               f'Capstone <tspan font-style="italic">grand_unification</tspan> sorry-free downstream of all branches. '
               f'Upstream Clay axiom inherited via mass-gap universality.</text>')

    svg.append('</svg>')
    return '\n'.join(svg), positions


# ============================================================
# LAYOUT 2 — VERTICAL 4-ROW (ALT)
# ============================================================

def layout_vertical():
    W, H = 1200, 1000
    MX, MY = 130, 90
    BOTTOM_RESERVE = 110
    USW = W - 2 * MX
    USH = H - MY - BOTTOM_RESERVE

    ROW_ORDER = [
        # Row 0 — Upstream / open boundary
        ['ym_clay', 'open_higgs', 'open_beta', 'open_nss'],
        # Row 1 — Root + branches + capstone
        ['sm_root', 'br_su5', 'br_ps', 'br_spin10', 'capstone'],
        # Row 2 — Closures + placeholders
        ['cl_anomaly', 'cl_symbreak', 'cl_coupling', 'ax_elitzur_fms',
         'ax_ps_spin', 'ax_bekenstein'],
        # Row 3 — Empirical anchors
        ['validation'],
    ]
    ROW_LABELS = [
        'Upstream + named-open infrastructure (the 3 blockers)',
        'Root + three lateral GUT branches → capstone',
        'Per-branch closures + L4 placeholder axioms',
        'Empirical anchors (§9)',
    ]

    n_rows = len(ROW_ORDER)
    row_h = USH / n_rows
    positions = {}
    for ri, row in enumerate(ROW_ORDER):
        n_cols = len(row)
        col_w = USW / n_cols
        for ci, key in enumerate(row):
            cx = MX + (ci + 0.5) * col_w
            cy = MY + (ri + 0.5) * row_h
            if key == 'capstone':
                wfactor, hfactor = 0.7, 0.86
            elif key == 'validation':
                wfactor, hfactor = 0.55, 0.7
            else:
                wfactor, hfactor = 0.88, 0.72
            positions[key] = (cx, cy, col_w * wfactor, row_h * hfactor)

    svg = []
    svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
               f'preserveAspectRatio="xMidYMid meet" '
               f'font-family="Helvetica, Arial, sans-serif">')
    svg.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="#fdfdfb"/>')
    svg.extend(arrow_defs())

    svg.append(f'<text x="{W/2}" y="30" text-anchor="middle" '
               f'font-size="17" font-weight="600" fill="#111">'
               f'Grand Unified Proof pillar — vertical layout (ALT)</text>')
    svg.append(f'<text x="{W/2}" y="50" text-anchor="middle" '
               f'font-size="11" fill="#444">'
               f'open boundary (top row) · root + branches + capstone (middle) · '
               f'closures + L4 placeholders (lower) · empirical anchors (bottom)</text>')

    # Row labels
    for ri, label in enumerate(ROW_LABELS):
        if ri >= n_rows:
            break
        y = MY + (ri + 0.5) * row_h
        svg.append(f'<text x="{MX - 12:.1f}" y="{y:.1f}" text-anchor="end" '
                   f'font-size="9.5" font-style="italic" fill="#777">{esc(label)}</text>')

    # Edges
    svg.extend(render_edges(positions, EDGES, edge_anchor_vertical))

    # Clusters
    for key, (cx, cy, cw, ch) in positions.items():
        cluster = cluster_by_key[key]
        _, label, entries, style = cluster
        svg.extend(render_cluster(cx, cy, cw, ch, key, label, entries, style,
                                  capstone_size=(key == 'capstone')))

    # Legend + footer
    cat_counts = Counter()
    for _, _, entries, _ in FIGURE_CLUSTERS:
        for cat, count in entries:
            cat_counts[cat] += count
    svg.extend(render_legend(MX, H - 60, cat_counts))
    svg.append(f'<text x="{MX}" y="{H - 32}" font-size="11" fill="#444">'
               f'ALT vertical layout — open boundary surfaced at top row, lateral fan less visible '
               f'than the horizontal main layout (Papers/gup/predrafting/04-figure1-prototype.svg).</text>')
    svg.append(f'<text x="{MX}" y="{H - 16}" font-size="11" fill="#444">'
               f'Source: .sorry-db GUP-pillar subgraph + .axiom-stratification.json + chapter plan §7.</text>')
    svg.append('</svg>')
    return '\n'.join(svg), positions


# ============================================================
# Drive
# ============================================================

if __name__ == '__main__':
    print(f'In-scope sorry-db nodes: {len(seed_ids)}')
    cat_counts = Counter()
    for _, _, entries, _ in FIGURE_CLUSTERS:
        for cat, count in entries:
            cat_counts[cat] += count
    total_figure_nodes = sum(cat_counts.values())
    print(f'Figure nodes (after synthesis): {total_figure_nodes}')
    print(f'  greens : {cat_counts["green"]}')
    print(f'  yellows: {cat_counts["yellow"]}  (4 L4 placeholder axioms + Spin(10) axiom-discharged tile)')
    print(f'  oranges: {cat_counts["orange"]}  (3 named-open infrastructure blockers)')
    print(f'  reds   : {cat_counts["red"]}     (upstream YM Clay axiom)')
    print(f'Clusters: {len(FIGURE_CLUSTERS)}')

    print('\nRendering MAIN (horizontal lateral fan) ...')
    svg_main, pos_main = layout_horizontal()
    OUT_SVG_MAIN.parent.mkdir(parents=True, exist_ok=True)
    OUT_SVG_MAIN.write_text(svg_main)
    print(f'  Wrote {OUT_SVG_MAIN} ({OUT_SVG_MAIN.stat().st_size} bytes)')

    print('\nRendering ALT (vertical 4-row) ...')
    svg_alt, pos_alt = layout_vertical()
    OUT_SVG_ALT.write_text(svg_alt)
    print(f'  Wrote {OUT_SVG_ALT} ({OUT_SVG_ALT.stat().st_size} bytes)')

    # Legibility check on main
    avg_cw_main = sum(cw for (_, _, cw, _) in pos_main.values()) / len(pos_main)
    avg_ch_main = sum(ch for (_, _, _, ch) in pos_main.values()) / len(pos_main)
    print('\nMAIN legibility estimates (at 6 in × 5 in printed):')
    print(f'  Average cluster box: {avg_cw_main:.0f} × {avg_ch_main:.0f} logical '
          f'= {avg_cw_main*6/1200:.2f} × {avg_ch_main*5/900:.2f} in')
    print(f'  Cluster title at 10 px logical = ~{10 * 6/1200 * 72:.1f} pt printed')
    print(f'  Capstone tile diameter: ~36 logical = ~{36 * 6/1200 * 72:.1f} pt')

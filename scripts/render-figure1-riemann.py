#!/usr/bin/env python3
"""
Render the Riemann-pillar subgraph as a TWO-TRACK clustered SVG.

Adapted from `scripts/render-figure1-yang-mills.py`,
`scripts/render-figure1-bootstrap.py`, and `scripts/render-figure1-gup.py`
(sessions 445-446). Session 447 / 2026-05-10.

Key shape differences vs the prior three pillars:
  * Two-track structure is LOAD-BEARING per Riemann CHAPTER-PLAN §3:
      - Track B (in-house RH stack) on the LEFT — green/yellow spine of
        spectral theory → PVMs → Stone → Hurwitz-zeta → Berry-Keating
        Path β projections → spectral bridge.
      - Track A (Mathlib upstream campaign) on the RIGHT — residue-theorem
        suite as a cluster of pending upstream PRs (structurally yellow:
        engineering-open, not mathematics-open).
  * The lone red node = `berry_keating_operator_existence_axiom`. Shown
    discrete for figure clarity though it lives inline in
    `PhysProof/Targets/RiemannHypothesis.lean`. Sits at the Track B/Track A
    junction below the spectral bridge.
  * Track A nodes are synthetic — they aren't in `.sorry-db` because they
    are upstream Mathlib PRs (per `.mathlib-contributions.json`'s
    residue_theorem entry, status=drafted, 0 filed).
  * Two opaque-Prop placeholders (`MontgomeryPairCorrelationHolds`,
    `ConnesTraceFormulaHolds`) at L4 are surfaced as yellow tiles in
    the Empirical anchor / Connes corner.

Outputs:
  Papers/riemann/predrafting/04-figure1-prototype.svg
  Papers/riemann/predrafting/04-figure1-alt-radial.svg  (alternative layout)
"""
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

REPO = Path('/home/mischa/projects/PhysProof')
SORRY_DB = REPO / '.sorry-db'
STRAT = REPO / '.axiom-stratification.json'
MATHLIB = REPO / '.mathlib-contributions.json'
OUT_SVG = REPO / 'Papers/riemann/predrafting/04-figure1-prototype.svg'
ALT_SVG = REPO / 'Papers/riemann/predrafting/04-figure1-alt-radial.svg'

d = json.load(open(SORRY_DB))
nodes_all = d['nodes']
sorrys = d['sorrys']
by_id = {n['id']: n for n in nodes_all}

strat = json.load(open(STRAT))
axioms_all = strat['axioms']

# Riemann scope per docs/PILLAR-COMPLETION-CRITERIA.md § Pillar 4
SCOPE = [
    'PhysProof/Targets/RiemannHypothesis.lean',
]


def in_scope(f):
    return f and any(f.startswith(p) for p in SCOPE)


seed_ids = {n['id'] for n in nodes_all if in_scope(n.get('file', ''))}

# Closure (transitive blockedBy)
visited = set(seed_ids)
frontier = list(seed_ids)
while frontier:
    nxt = []
    for nid in frontier:
        n = by_id.get(nid)
        if not n:
            continue
        for dep in (n.get('blockedBy') or []):
            if dep not in visited:
                visited.add(dep)
                nxt.append(dep)
    frontier = nxt
visited = {i for i in visited if i in by_id}

# Color logic (shared with YM/Bootstrap/GUP)
file_kinds = defaultdict(list)
for s in sorrys:
    f = s.get('file', '')
    pk = s.get('proof_kind', '')
    if f and pk:
        file_kinds[f].append(pk)


def color_node(n):
    status = n.get('status')
    if status == 'stuck':
        return 'gray'
    if status in ('ready', 'open', 'blocked'):
        return 'orange'
    if status == 'done':
        kinds = file_kinds.get(n.get('file', ''), [])
        if not kinds:
            return 'green'
        cnts = Counter(kinds)
        total = sum(cnts.values())
        axiom_disc = cnts.get('axiom_discharged', 0)
        if total > 0 and axiom_disc / total > 0.5:
            return 'yellow'
        return 'green'
    return 'gray'


# In-scope + closure per-node records
nodes = []
for nid in visited:
    n = by_id[nid]
    nodes.append({
        'id': nid,
        'label': n.get('label', nid),
        'file': n.get('file', ''),
        'phase': n.get('phase', 0),
        'status': n.get('status'),
        'category': color_node(n),
        'in_scope': nid in seed_ids,
    })

# --- Synthetic nodes ---
#
# Track B (in-house) — Riemann pillar headline axiom (the lone red node).
# Although the axiom lives inline in RiemannHypothesis.lean, the dashboard
# tracks only one node for that file. For Figure 1 we surface the axiom
# as its own visual node so the §1 "single red node" framing reads cleanly.
BK_AXIOM = '__berry_keating_axiom__'
nodes.append({
    'id': BK_AXIOM,
    'label': 'berry_keating_operator_existence_axiom',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean',
    'phase': 10,
    'status': 'axiom',
    'category': 'red',
    'in_scope': True,
})

# Path β projection theorems — 9 sorry-free downstream theorems in
# RiemannHypothesis.lean that surface as a stable consumer surface for
# the axiom. Aggregated into a single tile-cluster for figure clarity;
# the individual theorem names are referenced in §6.7.
PATH_BETA = '__path_beta_projections__'
nodes.append({
    'id': PATH_BETA,
    'label': 'Path β projections (9 theorems, iter-15)',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean',
    'phase': 10,
    'status': 'done',
    'category': 'green',
    'in_scope': True,
})

# Berry-Keating structural-typing nodes (synthetic for figure structure).
BK_OPERATOR_STRUCT = '__bk_operator_struct__'
BK_PROPERTY = '__bk_property__'
BK_UNCONDITIONAL = '__bk_unconditional__'
SPECTRAL_BRIDGE = '__spectral_bridge__'
nodes.append({
    'id': BK_OPERATOR_STRUCT, 'label': 'BerryKeatingOperator (structure)',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'done', 'category': 'green', 'in_scope': True,
})
nodes.append({
    'id': BK_PROPERTY, 'label': 'BerryKeatingOperatorExistenceProperty',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'done', 'category': 'yellow', 'in_scope': True,
})
nodes.append({
    'id': BK_UNCONDITIONAL, 'label': 'berryKeatingConjecture_unconditional',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'done', 'category': 'green', 'in_scope': True,
})
nodes.append({
    'id': SPECTRAL_BRIDGE, 'label': 'spectralBridge (conditional RH)',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'done', 'category': 'yellow', 'in_scope': True,
})

# Hurwitz-zeta specialisation path — Mathlib bridge nodes (yellow:
# specialised path is structurally green, but the Hurwitz infrastructure
# is partially Mathlib-imported).
HURWITZ_ZETA = '__hurwitz_zeta__'
ZETA_FUNCEQ = '__zeta_funceq__'
nodes.append({
    'id': HURWITZ_ZETA, 'label': 'Hurwitz-ζ → Riemann-ζ (Mathlib base)',
    'file': '<Mathlib.NumberTheory.LSeries.ZetaEquiv>', 'phase': 6,
    'status': 'done', 'category': 'green', 'in_scope': False,
})
nodes.append({
    'id': ZETA_FUNCEQ, 'label': 'Functional equation (Loeffler-Stoll)',
    'file': '<Mathlib.NumberTheory.LSeries>', 'phase': 6,
    'status': 'done', 'category': 'green', 'in_scope': False,
})

# Prime Number Theorem — dual external formalisations (PNT+, strongpnt).
PNT_EXT = '__pnt_external__'
nodes.append({
    'id': PNT_EXT, 'label': 'PNT (PNT+ · strongpnt, external)',
    'file': '<external: github.com/AlexKontorovich/PrimeNumberTheoremAnd>',
    'phase': 6, 'status': 'done', 'category': 'green', 'in_scope': False,
})

# Track A — Mathlib upstream campaign (synthetic; status=drafted, 0 PRs
# filed against the v4.0.0 ≥ 3-PR exit criterion). Per
# `.mathlib-contributions.json` residue_theorem entry.
TRACK_A_CAUCHY = '__track_a_cauchy__'
TRACK_A_SINGULARITIES = '__track_a_singularities__'
TRACK_A_RESIDUE = '__track_a_residue__'
TRACK_A_ARGPRIN = '__track_a_argprin__'
TRACK_A_ROUCHE = '__track_a_rouche__'
TRACK_A_SPECTRAL = '__track_a_spectral_thm__'
for nid, lbl in [
    (TRACK_A_CAUCHY, 'Cauchy integral formula (drafted PR)'),
    (TRACK_A_SINGULARITIES, 'Singularities classification (drafted PR)'),
    (TRACK_A_RESIDUE, 'Residue formula (drafted PR series)'),
    (TRACK_A_ARGPRIN, 'Argument principle (drafted PR)'),
    (TRACK_A_ROUCHE, 'Rouché theorem (drafted PR)'),
    (TRACK_A_SPECTRAL, 'spectral_theorem_bounded_self_adjoint (drafted PR)'),
]:
    nodes.append({
        'id': nid, 'label': lbl,
        'file': '<Mathlib upstream: leanprover-community/mathlib4>',
        'phase': 1, 'status': 'mathlib-drafted',
        'category': 'orange',
        'in_scope': False,
    })

# Two opaque-Prop placeholders (Montgomery + Connes) — L4 axioms.
MONT_PLACEHOLDER = '__mont_placeholder__'
CONNES_PLACEHOLDER = '__connes_placeholder__'
nodes.append({
    'id': MONT_PLACEHOLDER, 'label': 'MontgomeryPairCorrelationHolds (L4 placeholder)',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'axiom', 'category': 'yellow', 'in_scope': True,
})
nodes.append({
    'id': CONNES_PLACEHOLDER, 'label': 'ConnesTraceFormulaHolds (L4 placeholder)',
    'file': 'PhysProof/Targets/RiemannHypothesis.lean', 'phase': 10,
    'status': 'axiom', 'category': 'yellow', 'in_scope': True,
})

# Numerical anchors / empirical (chapter plan §9).
ANCHOR_GOURDON = '__anchor_gourdon__'
ANCHOR_ODLYZKO = '__anchor_odlyzko__'
ANCHOR_GUE = '__anchor_gue__'
for nid, lbl in [
    (ANCHOR_GOURDON, 'Numerical zeros (Gourdon 2004: 10^13)'),
    (ANCHOR_ODLYZKO, 'Odlyzko pair-correlation data'),
    (ANCHOR_GUE, 'GUE eigenvalue statistics (quantum chaos)'),
]:
    nodes.append({
        'id': nid, 'label': lbl,
        'file': '<empirical anchor (§9)>',
        'phase': 9, 'status': 'empirical',
        'category': 'green',  # validated against measurement
        'in_scope': False,
    })


# Cluster assignment per CHAPTER-PLAN §3.
def cluster_of(n):
    nid = n['id']
    f = n['file']
    # ---- TRACK A (Mathlib upstream campaign) — right side ----
    if nid in (TRACK_A_CAUCHY, TRACK_A_SINGULARITIES,
               TRACK_A_RESIDUE, TRACK_A_ARGPRIN, TRACK_A_ROUCHE):
        return 'Track A — Residue theorem campaign (drafted)'
    if nid == TRACK_A_SPECTRAL:
        return 'Track A — Spectral thm bounded SA (drafted)'
    # ---- TRACK B (in-house RH stack) — left side ----
    # Spectral / unbounded-operator infrastructure
    if f.startswith('PhysProof/Analysis/UnboundedOperator/'):
        base = f.split('/')[-1]
        if base in ('Basic.lean', 'Adjoint.lean', 'Spectrum.lean'):
            return 'Unbounded operator core (Track B)'
        if base in ('SpectralMeasure.lean', 'SpectralTheorem.lean'):
            return 'Spectral theorem + measure (Track B)'
        if base in ('PVMIntegration.lean', 'PVMMeasureIntegration.lean'):
            return 'PVM integration (Track B)'
        if base in ('StonesTheorem.lean', 'HilleYosida.lean', 'Semigroup.lean'):
            return 'Stone\'s theorem + semigroups (Track B)'
        if base == 'AnalyticVector.lean':
            return 'Spectral theorem + measure (Track B)'
        return 'Unbounded operator core (Track B)'
    if nid == HURWITZ_ZETA or nid == ZETA_FUNCEQ:
        return 'ζ specialisation + funct. eqn (Mathlib base)'
    if nid == PNT_EXT:
        return 'PNT (external dual formalisations)'
    # Riemann file synthetic nodes
    if nid == BK_OPERATOR_STRUCT:
        return 'Berry-Keating operator structure'
    if nid == BK_PROPERTY:
        return 'BK property (iter-15 typed)'
    if nid == BK_AXIOM:
        return 'CLAY-CLASS AXIOM — Berry-Keating existence'
    if nid == PATH_BETA:
        return 'Path β projections (downstream surface)'
    if nid == BK_UNCONDITIONAL:
        return 'BK unconditional (axiom-discharged)'
    if nid == SPECTRAL_BRIDGE:
        return 'Spectral bridge (conditional RH)'
    if nid == MONT_PLACEHOLDER or nid == CONNES_PLACEHOLDER:
        return 'L4 placeholders — Montgomery / Connes'
    # Riemann file's single real .sorry-db node
    if f.startswith('PhysProof/Targets/RiemannHypothesis.lean'):
        return 'CAPSTONE: riemann_hypothesis'
    # Empirical anchors (§9)
    if nid in (ANCHOR_GOURDON, ANCHOR_ODLYZKO, ANCHOR_GUE):
        return 'Empirical anchors (§9)'
    return 'Other support'


clusters = defaultdict(list)
for n in nodes:
    clusters[cluster_of(n)].append(n)

print(f'In-scope .sorry-db nodes: {len(seed_ids)}')
print(f'Closure size (in-house spectral deps): {len(visited)}')
print(f'Total figure nodes: {len(nodes)} '
      f'({len(visited)} closure + {len(nodes) - len(visited)} synthetic)')
print(f'Clusters: {len(clusters)}')
for cname, cnodes in sorted(clusters.items()):
    cc = Counter(n['category'] for n in cnodes)
    print(f'  {cname:55} : {len(cnodes):2d} nodes  {dict(cc)}')

# ---- Layout: two-column two-track, hierarchical ----
#
# The figure is split into TWO TRACKS via two vertical columns.
# Track B (in-house) on the left; Track A (Mathlib upstream) on the right.
# Within Track B, foundation-up from bottom to capstone at top.

# Manual cluster positions (relative coordinates 0..1 normalised inside each
# track band; converted to absolute below).
#
# x_band = 'B-left' / 'B-mid' / 'B-right' (Track B sub-columns)
#          'A'      (Track A column, far right)
# row    = 0 (foundations / bottom) → 5 (capstone / top)
#
# We use 6 rows × 4 columns. Track B occupies 3 columns; Track A 1.

CLUSTER_GRID = {
    # row 0 — Foundations of Track B
    'Unbounded operator core (Track B)':       (0, 0),
    'Stone\'s theorem + semigroups (Track B)': (0, 1),
    'PNT (external dual formalisations)':       (0, 2),
    # row 1 — Spectral theorem + PVM
    'Spectral theorem + measure (Track B)': (1, 0),
    'PVM integration (Track B)':            (1, 1),
    'ζ specialisation + funct. eqn (Mathlib base)': (1, 2),
    # row 2 — Berry-Keating operator structure (transition row)
    'Berry-Keating operator structure': (2, 0),
    'BK property (iter-15 typed)':      (2, 1),
    'Path β projections (downstream surface)': (2, 2),
    # row 3 — Berry-Keating axiom (lone red node, centrally placed)
    'CLAY-CLASS AXIOM — Berry-Keating existence': (3, 1),
    # row 4 — Unconditional + spectral bridge
    'BK unconditional (axiom-discharged)': (4, 0),
    'Spectral bridge (conditional RH)':    (4, 2),
    # row 5 — Capstone target + L4 placeholders
    'CAPSTONE: riemann_hypothesis':                (5, 1),
    'L4 placeholders — Montgomery / Connes':       (5, 0),
    'Empirical anchors (§9)':                      (5, 2),

    # Track A column (right side, vertical mini-stack)
    'Track A — Residue theorem campaign (drafted)': ('A', 'top'),
    'Track A — Spectral thm bounded SA (drafted)':  ('A', 'bottom'),
}

# Manual edges (directed cluster→cluster). Mostly inferred from CHAPTER-PLAN §3.
MANUAL_EDGES = [
    # Track B chain (foundations → capstone)
    ('Unbounded operator core (Track B)', 'Spectral theorem + measure (Track B)', 'flow'),
    ('Spectral theorem + measure (Track B)', 'Stone\'s theorem + semigroups (Track B)', 'flow'),
    ('Spectral theorem + measure (Track B)', 'PVM integration (Track B)', 'flow'),
    ('Stone\'s theorem + semigroups (Track B)', 'Berry-Keating operator structure', 'flow'),
    ('PVM integration (Track B)', 'Berry-Keating operator structure', 'flow'),
    ('Unbounded operator core (Track B)', 'Berry-Keating operator structure', 'flow'),
    # Hurwitz-zeta specialisation → BK operator
    ('ζ specialisation + funct. eqn (Mathlib base)', 'Berry-Keating operator structure', 'flow'),
    ('ζ specialisation + funct. eqn (Mathlib base)', 'Path β projections (downstream surface)', 'flow'),
    ('PNT (external dual formalisations)', 'ζ specialisation + funct. eqn (Mathlib base)', 'flow'),
    # BK structure → BK property (iter-15 upgrade)
    ('Berry-Keating operator structure', 'BK property (iter-15 typed)', 'flow'),
    # BK property ↔ axiom (the named conclusion ≡ the axiom)
    ('BK property (iter-15 typed)', 'CLAY-CLASS AXIOM — Berry-Keating existence', 'clay'),
    # Axiom → unconditional + spectral bridge
    ('CLAY-CLASS AXIOM — Berry-Keating existence', 'BK unconditional (axiom-discharged)', 'clay'),
    ('CLAY-CLASS AXIOM — Berry-Keating existence', 'Spectral bridge (conditional RH)', 'clay'),
    # Path β surface threads from the property
    ('BK property (iter-15 typed)', 'Path β projections (downstream surface)', 'flow'),
    # Unconditional + spectral bridge → capstone
    ('BK unconditional (axiom-discharged)', 'CAPSTONE: riemann_hypothesis', 'capstone'),
    ('Spectral bridge (conditional RH)', 'CAPSTONE: riemann_hypothesis', 'capstone'),
    ('Path β projections (downstream surface)', 'CAPSTONE: riemann_hypothesis', 'capstone'),
    # L4 placeholders feed RH context (Montgomery / Connes)
    ('L4 placeholders — Montgomery / Connes', 'CAPSTONE: riemann_hypothesis', 'placeholder'),
    # Empirical anchors
    ('CAPSTONE: riemann_hypothesis', 'Empirical anchors (§9)', 'val'),
    # Track A → Track B (residue infra feeds zeta + spectral)
    ('Track A — Residue theorem campaign (drafted)', 'ζ specialisation + funct. eqn (Mathlib base)', 'track_a'),
    ('Track A — Spectral thm bounded SA (drafted)', 'Spectral theorem + measure (Track B)', 'track_a'),
]


def esc(s):
    return (s.replace('&', '&amp;')
             .replace('<', '&lt;')
             .replace('>', '&gt;')
             .replace("'", '&#39;')
             .replace('"', '&quot;'))


def render(out_svg_path, layout_kind):
    """Render a SVG. layout_kind = 'twocolumn' (primary) or 'radial' (alt)."""
    W, H = 1200, 1080
    MX, MY = 130, 90
    BOTTOM_RESERVE = 130
    USW = W - 2 * MX
    USH = H - MY - BOTTOM_RESERVE

    COLOR_MAP = {
        'green': '#22a55a',
        'yellow': '#e5c400',
        'orange': '#ff8a00',
        'red': '#c8202a',
        'gray': '#7a7a7a',
    }

    cluster_positions = {}

    if layout_kind == 'twocolumn':
        # Track B occupies leftmost ~72% of the canvas, Track A the rightmost ~22%
        # (with ~6% gutter between).
        B_LEFT_FRAC = 0.72
        GUTTER_FRAC = 0.04
        A_FRAC = 1 - B_LEFT_FRAC - GUTTER_FRAC

        B_USW = USW * B_LEFT_FRAC
        A_USW = USW * A_FRAC
        A_X0 = MX + USW - A_USW

        # Track B has 6 rows × 3 columns
        n_rows = 6
        n_cols = 3
        row_h = USH / n_rows
        col_w = B_USW / n_cols

        for cname, pos in CLUSTER_GRID.items():
            if cname not in clusters:
                continue
            r, c = pos
            if r == 'A':
                # Track A column
                cx = A_X0 + A_USW * 0.5
                if c == 'top':
                    cy = MY + USH * 0.25
                else:
                    cy = MY + USH * 0.62
                wfactor = 0.86
                hfactor = 0.16
                cluster_positions[cname] = (cx, cy, A_USW * wfactor, USH * hfactor)
            else:
                cx = MX + (c + 0.5) * col_w
                cy = MY + (r + 0.5) * row_h
                # Axiom and capstone get distinctive shapes
                if cname.startswith('CLAY-CLASS AXIOM'):
                    wfactor, hfactor = 0.88, 0.62
                elif cname.startswith('CAPSTONE'):
                    wfactor, hfactor = 0.88, 0.72
                else:
                    wfactor, hfactor = 0.88, 0.72
                cluster_positions[cname] = (cx, cy, col_w * wfactor, row_h * hfactor)
    elif layout_kind == 'radial':
        # ALT LAYOUT — radial: the Berry-Keating axiom at the centre,
        # foundations as outer ring on the left half (Track B), Mathlib
        # campaign as outer arc on the right (Track A). Used for the
        # rejected-alternative SVG.
        cx0, cy0 = W / 2, MY + USH / 2
        radius_b = USW * 0.36
        radius_a = USW * 0.40

        B_LIST = [
            'Unbounded operator core (Track B)',
            'Stone\'s theorem + semigroups (Track B)',
            'Spectral theorem + measure (Track B)',
            'PVM integration (Track B)',
            'ζ specialisation + funct. eqn (Mathlib base)',
            'PNT (external dual formalisations)',
            'Berry-Keating operator structure',
            'BK property (iter-15 typed)',
            'Path β projections (downstream surface)',
            'BK unconditional (axiom-discharged)',
            'Spectral bridge (conditional RH)',
            'CAPSTONE: riemann_hypothesis',
            'L4 placeholders — Montgomery / Connes',
            'Empirical anchors (§9)',
        ]
        # arrange B nodes around left semicircle, top→bottom
        n_b = len(B_LIST)
        for i, cname in enumerate(B_LIST):
            if cname not in clusters:
                continue
            # angle from top-left arc: π/2 → 3π/2 going CCW
            ang = math.pi / 2 + math.pi * (i + 0.5) / n_b
            cx = cx0 + radius_b * math.cos(ang)
            cy = cy0 + radius_b * math.sin(ang)
            cluster_positions[cname] = (cx, cy, 180, 70)
        # Track A on right
        A_LIST = ['Track A — Residue theorem campaign (drafted)',
                  'Track A — Spectral thm bounded SA (drafted)']
        for i, cname in enumerate(A_LIST):
            if cname not in clusters:
                continue
            ang = -math.pi / 2 + math.pi * (i + 0.5) / len(A_LIST)
            cx = cx0 + radius_a * math.cos(ang)
            cy = cy0 + radius_a * math.sin(ang)
            cluster_positions[cname] = (cx, cy, 200, 80)
        # Axiom at centre
        if 'CLAY-CLASS AXIOM — Berry-Keating existence' in clusters:
            cluster_positions['CLAY-CLASS AXIOM — Berry-Keating existence'] = (cx0, cy0, 220, 90)

    svg = []
    svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" preserveAspectRatio="xMidYMid meet" font-family="Helvetica, Arial, sans-serif">')
    svg.append('<style>')
    svg.append('  .cluster-box { fill: #fafaf6; stroke: #2a2a2a; stroke-width: 1.0; }')
    svg.append('  .cluster-box.capstone { stroke: #1a4f9f; stroke-width: 2.2; fill: #eef3fb; }')
    svg.append('  .cluster-box.clay { stroke: #c8202a; stroke-width: 2.4; fill: #fff3f3; }')
    svg.append('  .cluster-box.track-a { stroke: #d97700; stroke-width: 1.4; stroke-dasharray: 5,3; fill: #fff7eb; }')
    svg.append('  .cluster-box.placeholder { stroke: #b09800; stroke-width: 1.2; fill: #fbf8e8; }')
    svg.append('  .cluster-box.validation { stroke: #1a4f9f; stroke-width: 1.0; fill: #f3f6fc; }')
    svg.append('  .cluster-box.path-beta { stroke: #2a8a55; stroke-width: 1.6; fill: #effaf2; }')
    svg.append('  .cluster-title { font-size: 10.5px; font-weight: 600; fill: #111; text-anchor: middle; }')
    svg.append('  .cluster-title.capstone { font-size: 12px; font-weight: 700; fill: #103265; }')
    svg.append('  .cluster-title.clay { font-size: 11.5px; font-weight: 700; fill: #7a121b; }')
    svg.append('  .cluster-count { font-size: 9px; fill: #444; text-anchor: middle; }')
    svg.append('  .nodelet { stroke: #222; stroke-width: 0.4; }')
    svg.append('  .clusedge { stroke: #6a6a6a; fill: none; opacity: 0.55; }')
    svg.append('  .clusedge-flow { stroke: #4a6a8a; opacity: 0.6; }')
    svg.append('  .clusedge-capstone { stroke: #1a4f9f; opacity: 0.85; }')
    svg.append('  .clusedge-clay { stroke: #c8202a; opacity: 0.9; stroke-dasharray: 4,2; }')
    svg.append('  .clusedge-track_a { stroke: #d97700; opacity: 0.85; stroke-dasharray: 5,3; }')
    svg.append('  .clusedge-placeholder { stroke: #b09800; opacity: 0.7; stroke-dasharray: 2,2; }')
    svg.append('  .clusedge-val { stroke: #1a4f9f; opacity: 0.55; }')
    svg.append('  .title { font-size: 17px; font-weight: 600; fill: #111; }')
    svg.append('  .subtitle { font-size: 11px; fill: #444; }')
    svg.append('  .legend-text { font-size: 10px; fill: #222; }')
    svg.append('  .track-banner { font-size: 11px; font-weight: 600; fill: #555; text-anchor: middle; letter-spacing: 0.6px; }')
    svg.append('  .row-label { font-size: 9.5px; fill: #777; font-style: italic; }')
    svg.append('</style>')
    svg.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="#fdfdfb"/>')

    # Arrowhead marker definitions
    svg.append('<defs>')
    for mid, fill in [('arrow', '#4a6a8a'), ('arrow-clay', '#c8202a'),
                      ('arrow-track-a', '#d97700'), ('arrow-capstone', '#1a4f9f'),
                      ('arrow-placeholder', '#b09800')]:
        svg.append(f'<marker id="m-{mid}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">')
        svg.append(f'<path d="M0,0 L10,5 L0,10 Z" fill="{fill}"/>')
        svg.append('</marker>')
    svg.append('</defs>')

    # Title
    if layout_kind == 'twocolumn':
        layout_descr = 'two-track two-column layout'
    else:
        layout_descr = 'radial alternative layout'
    svg.append(f'<text x="{W/2}" y="30" text-anchor="middle" class="title">Riemann Hypothesis (spectral bridge) pillar — module-clustered dependency graph</text>')
    total_cats = Counter(n['category'] for n in nodes)
    subtitle = (
        f'{len(nodes)} figure nodes across {len(cluster_positions)} clusters · '
        f'{layout_descr} · '
        f'lone red node = <tspan font-style="italic">berry_keating_operator_existence_axiom</tspan> · '
        f'Track A = drafted Mathlib PRs (0 filed against ≥3 exit criterion)'
    )
    svg.append(f'<text x="{W/2}" y="52" text-anchor="middle" class="subtitle">{subtitle}</text>')

    # Track banners (twocolumn layout only)
    if layout_kind == 'twocolumn':
        # Track B banner across most of the figure
        B_LEFT_FRAC = 0.72
        GUTTER_FRAC = 0.04
        A_FRAC = 1 - B_LEFT_FRAC - GUTTER_FRAC
        B_USW = USW * B_LEFT_FRAC
        b_cx = MX + B_USW / 2
        a_cx = MX + USW - USW * A_FRAC / 2
        svg.append(f'<text x="{b_cx:.1f}" y="76" class="track-banner">TRACK B — IN-HOUSE RH STACK (PhysProof)</text>')
        svg.append(f'<text x="{a_cx:.1f}" y="76" class="track-banner">TRACK A — MATHLIB UPSTREAM</text>')
        # Dashed vertical divider between the two tracks
        sep_x = MX + B_USW + USW * GUTTER_FRAC / 2
        svg.append(f'<line x1="{sep_x:.1f}" y1="{MY:.1f}" x2="{sep_x:.1f}" y2="{MY + USH:.1f}" stroke="#bbb" stroke-dasharray="6,4" stroke-width="0.8"/>')

        # Row gutter labels (Track B side only)
        ROW_LABELS = [
            'Foundations (unbounded op + Stone + PNT)',
            'Spectral theorem + PVM + ζ specialisation',
            'Berry-Keating structure + iter-15 typing',
            'CLAY-CLASS axiom (lone red)',
            'Axiom-discharged + spectral bridge',
            'Capstone + L4 placeholders + anchors',
        ]
        row_h = USH / 6
        for ri, label in enumerate(ROW_LABELS):
            y = MY + (ri + 0.5) * row_h
            svg.append(f'<text x="{MX - 12:.1f}" y="{y:.1f}" text-anchor="end" class="row-label">{esc(label)}</text>')

    def edge_anchor(src_box, tgt_box):
        sx, sy, sw, sh = src_box
        tx, ty, tw, th = tgt_box
        dx = tx - sx
        dy = ty - sy
        if abs(dy) > abs(dx) * 0.7:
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

    EDGE_CLS_MAP = {
        'flow': ('clusedge-flow', 'arrow'),
        'capstone': ('clusedge-capstone', 'arrow-capstone'),
        'clay': ('clusedge-clay', 'arrow-clay'),
        'track_a': ('clusedge-track_a', 'arrow-track-a'),
        'placeholder': ('clusedge-placeholder', 'arrow-placeholder'),
        'val': ('clusedge-val', 'arrow-capstone'),
    }

    # Render edges
    for (src_c, tgt_c, kind) in MANUAL_EDGES:
        if src_c not in cluster_positions or tgt_c not in cluster_positions:
            continue
        sbox = cluster_positions[src_c]
        tbox = cluster_positions[tgt_c]
        x1, y1, x2, y2 = edge_anchor(sbox, tbox)
        midx = (x1 + x2) / 2
        midy = (y1 + y2) / 2
        dy = y2 - y1
        dx = x2 - x1
        norm = math.hypot(dx, dy) or 1.0
        perp_x = -dy / norm * 16
        perp_y = dx / norm * 16
        ctrl_x = midx + perp_x
        ctrl_y = midy + perp_y
        cls, arrow = EDGE_CLS_MAP[kind]
        stroke_w = (1.8 if kind == 'clay' else (1.4 if kind == 'capstone' else 1.1))
        svg.append(f'<path class="{cls}" d="M{x1:.1f},{y1:.1f} Q{ctrl_x:.1f},{ctrl_y:.1f} {x2:.1f},{y2:.1f}" stroke-width="{stroke_w:.1f}" marker-end="url(#m-{arrow})"/>')

    # Render clusters
    for cname, (cx, cy, cw, ch) in cluster_positions.items():
        cnodes = clusters[cname]
        box_x = cx - cw / 2
        box_y = cy - ch / 2
        cls = 'cluster-box'
        title_cls = 'cluster-title'
        if cname.startswith('CAPSTONE'):
            cls = 'cluster-box capstone'
            title_cls = 'cluster-title capstone'
        elif cname.startswith('CLAY-CLASS AXIOM'):
            cls = 'cluster-box clay'
            title_cls = 'cluster-title clay'
        elif cname.startswith('Track A'):
            cls = 'cluster-box track-a'
        elif 'L4 placeholders' in cname:
            cls = 'cluster-box placeholder'
        elif cname == 'Empirical anchors (§9)':
            cls = 'cluster-box validation'
        elif cname == 'Path β projections (downstream surface)':
            cls = 'cluster-box path-beta'
        svg.append(f'<rect class="{cls}" x="{box_x:.1f}" y="{box_y:.1f}" width="{cw:.1f}" height="{ch:.1f}" rx="6" ry="6"/>')

        # Title (wrap if long)
        title_lines = [cname]
        if len(cname) > 28:
            words = cname.split(' ')
            best_break = len(words) // 2
            title_lines = [' '.join(words[:best_break]), ' '.join(words[best_break:])]
        for li, line in enumerate(title_lines):
            ty_line = box_y + 14 + li * 13
            svg.append(f'<text x="{cx:.1f}" y="{ty_line:.1f}" class="{title_cls}">{esc(line)}</text>')
        title_lines_n = len(title_lines)

        # Color tiles
        tile_y0 = box_y + 18 + title_lines_n * 12
        tile_x0 = box_x + 10
        tile_w_avail = cw - 20
        tile_h_avail = ch - (tile_y0 - box_y) - 16
        n_count = len(cnodes)
        cols_ = max(1, int(math.sqrt(n_count * tile_w_avail / max(tile_h_avail, 1))))
        cols_ = min(cols_, max(1, int(tile_w_avail / 14)))
        rows_ = math.ceil(n_count / cols_)
        tile_w = tile_w_avail / cols_
        tile_h = max(8, min(tile_w, tile_h_avail / max(rows_, 1)))
        r_circ = max(3.5, min(tile_w, tile_h) * 0.34)
        if cname.startswith('CLAY-CLASS AXIOM'):
            r_circ = max(r_circ, 15)
        elif cname.startswith('CAPSTONE'):
            r_circ = max(r_circ, 14)
        pri = {'red': 0, 'orange': 1, 'yellow': 2, 'green': 3, 'gray': 4}
        cnodes_sorted = sorted(cnodes, key=lambda n: pri.get(n['category'], 5))
        for i, nn in enumerate(cnodes_sorted):
            ri_, ci_ = divmod(i, cols_)
            x = tile_x0 + (ci_ + 0.5) * tile_w
            y = tile_y0 + (ri_ + 0.5) * tile_h
            col = COLOR_MAP.get(nn['category'], '#999')
            svg.append(f'<circle class="nodelet" cx="{x:.1f}" cy="{y:.1f}" r="{r_circ:.1f}" fill="{col}"/>')
        svg.append(f'<text x="{cx:.1f}" y="{box_y + ch - 4:.1f}" class="cluster-count">{n_count} node{"" if n_count == 1 else "s"}</text>')

    # Legend at bottom
    LX = MX
    LY = H - 56
    legend_items = [
        ('#22a55a', f'genuine ({total_cats.get("green", 0)})'),
        ('#e5c400', f'axiom-discharged / L4 placeholder ({total_cats.get("yellow", 0)})'),
        ('#ff8a00', f'Track A drafted (Mathlib upstream) ({total_cats.get("orange", 0)})'),
        ('#c8202a', f'CLAY-CLASS axiom (Berry-Keating, 1)'),
    ]
    ox = LX
    for (col, lab) in legend_items:
        svg.append(f'<circle cx="{ox + 7:.1f}" cy="{LY:.1f}" r="5" fill="{col}" class="nodelet"/>')
        svg.append(f'<text x="{ox + 18:.1f}" y="{LY + 3.5:.1f}" class="legend-text">{esc(lab)}</text>')
        ox += 18 + len(lab) * 5.7 + 14

    # Footer
    svg.append(f'<text x="{MX}" y="{H - 32:.1f}" class="subtitle">Source: .sorry-db Riemann-pillar subgraph ({len(seed_ids)} in-scope + {len(visited) - len(seed_ids)} closure deps) + .axiom-stratification.json ({sum(1 for ax in axioms_all if ax.get("file","").endswith("RiemannHypothesis.lean"))} RH-scope axioms) + .mathlib-contributions.json Track A campaign (residue_theorem + spectral_theorem_bounded, drafted).</text>')
    svg.append(f'<text x="{MX}" y="{H - 16:.1f}" class="subtitle">Two-track structure per CHAPTER-PLAN §3 / §10.5 — Track B in-house RH stack (left) + Track A Mathlib upstream campaign (right). Capstone <tspan font-style="italic">riemann_hypothesis</tspan> at PhysProof/Targets/RiemannHypothesis.lean:625 (conditional theorem, scope-out by s397).</text>')

    svg.append('</svg>')

    out_svg_path.parent.mkdir(parents=True, exist_ok=True)
    out_svg_path.write_text('\n'.join(svg))
    print(f'\nWrote {out_svg_path} ({out_svg_path.stat().st_size} bytes)')

    # Legibility check
    if cluster_positions:
        avg_cw = sum(cw for (_, _, cw, _) in cluster_positions.values()) / len(cluster_positions)
        avg_ch = sum(ch for (_, _, _, ch) in cluster_positions.values()) / len(cluster_positions)
        print(f'  Legibility (at 6 in x 5 in printed):')
        print(f'    Average cluster box: {avg_cw:.0f} x {avg_ch:.0f} logical = {avg_cw*6/W:.2f} x {avg_ch*5/H:.2f} in')
        print(f'    Cluster title at 10.5px logical = ~{10.5 * 6/W * 72:.1f} pt')
        print(f'    Per-node tile diameter (typ.): ~{min(avg_cw/4, avg_ch/4):.0f} logical = ~{min(avg_cw/4, avg_ch/4) * 6/W * 72:.1f} pt')


# Render both layouts
render(OUT_SVG, 'twocolumn')
render(ALT_SVG, 'radial')

# Color summary
total_cats = Counter(n['category'] for n in nodes)
print(f'\nColor distribution across all {len(nodes)} figure nodes:')
for k in ('green', 'yellow', 'orange', 'red', 'gray'):
    print(f'  {k}: {total_cats.get(k, 0)}')

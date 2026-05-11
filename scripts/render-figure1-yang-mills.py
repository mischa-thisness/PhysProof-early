#!/usr/bin/env python3
"""
Render the YM-pillar subgraph as a CLUSTERED layout: 12 module clusters arranged
hierarchically by phase, with node-counts and color stripes per cluster.
Far more legible at 6in x 5in than the 109-node force/hierarchical layout.

Outputs: appends a second SVG variant to compare. This one becomes the recommended figure.
"""
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

REPO = Path('/home/mischa/projects/PhysProof')
SORRY_DB = REPO / '.sorry-db'
OUT_SVG = REPO / 'Papers/yang-mills/predrafting/04-figure1-prototype.svg'

d = json.load(open(SORRY_DB))
nodes_all = d['nodes']
sorrys = d['sorrys']
by_id = {n['id']: n for n in nodes_all}

SCOPE = [
    'PhysProof/Physics/QFT/',
    'PhysProof/Targets/YangMillsMassGap.lean',
    'PhysProof/Targets/MassGapFromLattice.lean',
    'PhysProof/Targets/MassGapFromOS.lean',
    'PhysProof/Targets/ConstructiveProofChain.lean',
    'PhysProof/Targets/SpectralGapHierarchy.lean',
    'PhysProof/Targets/SpectralGapUndecidability.lean',
    'PhysProof/Foundations/InformationThermodynamics/',
    'PhysProof/Foundations/Holography/',
    'PhysProof/Foundations/Pregeometry/',
]
def in_scope(f):
    return f and any(f.startswith(p) for p in SCOPE)

seed_ids = {n['id'] for n in nodes_all if in_scope(n.get('file',''))}

# Closure
visited = set(seed_ids)
frontier = list(seed_ids)
while frontier:
    nxt = []
    for nid in frontier:
        n = by_id.get(nid)
        if not n: continue
        for dep in (n.get('blockedBy') or []):
            if dep not in visited:
                visited.add(dep)
                nxt.append(dep)
    frontier = nxt
visited = {i for i in visited if i in by_id}

# Color logic
file_kinds = defaultdict(list)
for s in sorrys:
    f = s.get('file','')
    pk = s.get('proof_kind','')
    if f and pk:
        file_kinds[f].append(pk)

def color_node(n):
    status = n.get('status')
    if status == 'stuck':
        return 'gray'
    if status in ('ready', 'open', 'blocked'):
        return 'orange'
    if status == 'done':
        kinds = file_kinds.get(n.get('file',''), [])
        if not kinds:
            return 'green'
        cnts = Counter(kinds)
        total = sum(cnts.values())
        axiom_disc = cnts.get('axiom_discharged', 0)
        if total > 0 and axiom_disc / total > 0.5:
            return 'yellow'
        return 'green'
    return 'gray'

# Build node records
nodes = []
for nid in visited:
    n = by_id[nid]
    nodes.append({'id': nid, 'label': n.get('label',nid), 'file': n.get('file',''),
                  'phase': n.get('phase',0), 'status': n.get('status'),
                  'category': color_node(n), 'in_scope': nid in seed_ids})

# Synthetic Clay axiom
CLAY_ID = '__clay_axiom__'
nodes.append({'id': CLAY_ID, 'label': 'constructive_yang_mills_existence_axiom',
              'file': 'PhysProof/Axioms/MathLibDebt.lean', 'phase': 8,
              'status': 'axiom', 'category': 'red', 'in_scope': True})

# Group nodes into 12 module-clusters
def cluster_of(n):
    f = n['file']
    if n['id'] == CLAY_ID: return 'Clay axiom'
    if f.startswith('PhysProof/Targets/YangMillsMassGap'): return 'YM headline (Targets/YM)'
    if f.startswith('PhysProof/Targets/MassGapFromLattice'): return 'Lattice strategy'
    if f.startswith('PhysProof/Targets/MassGapFromOS'): return 'OS strategy'
    if f.startswith('PhysProof/Targets/SpectralGap'): return 'Spectral gap targets'
    if f.startswith('PhysProof/Physics/QFT/Axioms/'): return 'Wightman axioms (QFT/Axioms)'
    if f.startswith('PhysProof/Physics/QFT/Constructive/'): return 'Constructive QFT'
    if f.startswith('PhysProof/Physics/QFT/FreeField/'): return 'Free field / Fock'
    if f.startswith('PhysProof/Physics/QFT/Renormalization/'): return 'Renormalization'
    if f.startswith('PhysProof/Physics/QFT/TwoDimensional/'): return '2D toy model'
    if f.startswith('PhysProof/Foundations/Holography/'): return 'Holography triangle'
    if f.startswith('PhysProof/Foundations/InformationThermodynamics/'): return 'Info-thermo triangle'
    if f.startswith('PhysProof/Foundations/Pregeometry/'): return 'Pregeometry triangle'
    if f.startswith('PhysProof/Foundations/ItFromBit/'): return 'ItFromBit support'
    if f.startswith('PhysProof/Analysis/UnboundedOperator/'): return 'Unbounded operators'
    if f.startswith('PhysProof/Analysis/'): return 'Analysis support'
    if f.startswith('PhysProof/Algebra/'): return 'Lie groups / algebra'
    if f.startswith('PhysProof/Geometry/'): return 'Geometry / bundles'
    if f.startswith('PhysProof/Physics/'): return 'Physics support'
    if f.startswith('PhysProof/Validation/'): return 'Validation anchors'
    return 'Other support'

# Position clusters
clusters = defaultdict(list)
for n in nodes:
    clusters[cluster_of(n)].append(n)

# Print cluster summary
print(f'Clusters: {len(clusters)}')
cluster_meta = {}
for cname, cnodes in clusters.items():
    color_counts = Counter(n['category'] for n in cnodes)
    cluster_meta[cname] = {'count': len(cnodes), 'colors': dict(color_counts)}
    print(f'  {cname:35} : {len(cnodes):3d} nodes  {dict(color_counts)}')

# Layout: arrange clusters hierarchically (phase rows)
# Manually assign phase rows (most logical for the chapter §3 framing)
ROW_ORDER = [
    # Row 0 (top): theoretical-physics foundations / branches
    ['Holography triangle', 'Info-thermo triangle', 'Pregeometry triangle'],
    # Row 1: supporting infrastructure (math)
    ['Unbounded operators', 'Analysis support', 'Lie groups / algebra', 'Geometry / bundles'],
    # Row 2: free field + Wightman axiomatic + ItFromBit support
    ['Wightman axioms (QFT/Axioms)', 'Free field / Fock', 'ItFromBit support', 'Physics support'],
    # Row 3: constructive build
    ['Constructive QFT', 'Renormalization', '2D toy model'],
    # Row 4: targets, hub
    ['Lattice strategy', 'OS strategy', 'Spectral gap targets'],
    # Row 5: Clay headline
    ['YM headline (Targets/YM)', 'Clay axiom'],
]

# Flatten and verify
present = set(clusters.keys())
laid_out = {c for row in ROW_ORDER for c in row}
missing = present - laid_out
extras = laid_out - present
if missing:
    print(f'Missing from layout: {missing}')
if extras:
    print(f'In layout but no nodes: {extras}')

# Add a row 6 for "Validation anchors" and "Other support" if present
extra_row = [c for c in present if c not in laid_out]
if extra_row:
    ROW_ORDER.append(extra_row)
    print(f'Appended extra row: {extra_row}')

# ------- Render SVG -------
W, H = 1200, 1000
MX, MY = 80, 90
USW = W - 2*MX
USH = H - 2*MY

COLOR_MAP = {
    'green': '#22a55a',
    'yellow': '#e5c400',
    'orange': '#ff8a00',
    'red': '#c8202a',
    'gray': '#7a7a7a',
}

# Compute row dimensions
n_rows = len(ROW_ORDER)
row_h = USH / n_rows
cluster_positions = {}
for ri, row in enumerate(ROW_ORDER):
    visible = [c for c in row if c in clusters]
    if not visible: continue
    n_cols = len(visible)
    col_w = USW / n_cols
    for ci, cname in enumerate(visible):
        cx = MX + (ci + 0.5) * col_w
        cy = MY + (ri + 0.5) * row_h
        cluster_positions[cname] = (cx, cy, col_w * 0.86, row_h * 0.7)

# Edges: aggregate cluster-to-cluster
cluster_of_id = {n['id']: cluster_of(n) for n in nodes}
cluster_edges = Counter()
for n in nodes:
    if n['id'] == CLAY_ID:
        cluster_edges[(cluster_of_id[CLAY_ID], 'YM headline (Targets/YM)')] += 1
        continue
    src = by_id.get(n['id'])
    if not src: continue
    sc = cluster_of_id[n['id']]
    for tgt in (src.get('blocks') or []):
        if tgt in cluster_of_id and cluster_of_id[tgt] != sc:
            cluster_edges[(sc, cluster_of_id[tgt])] += 1

def esc(s):
    return s.replace('&','&amp;').replace('<','&lt;').replace('>','&gt;').replace("'", '&#39;').replace('"','&quot;')

svg_parts = []
svg_parts.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" preserveAspectRatio="xMidYMid meet" font-family="Helvetica, Arial, sans-serif">')
svg_parts.append('<style>')
svg_parts.append('  .cluster-box { fill: #fafaf6; stroke: #2a2a2a; stroke-width: 1.0; }')
svg_parts.append('  .cluster-box.clay { stroke: #c8202a; stroke-width: 1.6; }')
svg_parts.append('  .cluster-box.target { stroke: #1a4f9f; stroke-width: 1.4; }')
svg_parts.append('  .cluster-title { font-size: 10.5px; font-weight: 600; fill: #111; text-anchor: middle; }')
svg_parts.append('  .cluster-count { font-size: 9px; fill: #444; text-anchor: middle; }')
svg_parts.append('  .nodelet { stroke: #222; stroke-width: 0.4; }')
svg_parts.append('  .clusedge { stroke: #6a6a6a; fill: none; opacity: 0.55; }')
svg_parts.append('  .clusedge-clay { stroke: #c8202a; opacity: 0.9; }')
svg_parts.append('  .title { font-size: 17px; font-weight: 600; fill: #111; }')
svg_parts.append('  .subtitle { font-size: 11px; fill: #444; }')
svg_parts.append('  .legend-text { font-size: 10px; fill: #222; }')
svg_parts.append('  .row-label { font-size: 9.5px; fill: #888; font-style: italic; }')
svg_parts.append('</style>')
svg_parts.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="#fdfdfb"/>')

# Title
svg_parts.append(f'<text x="{W/2}" y="30" text-anchor="middle" class="title">Yang-Mills mass gap pillar — module-clustered dependency graph</text>')
svg_parts.append(f'<text x="{W/2}" y="50" text-anchor="middle" class="subtitle">{len(nodes)} nodes aggregated into {len(cluster_positions)} clusters · cluster-cluster edges sized by count · color tiles inside clusters show per-cluster verdict distribution</text>')

# Row labels (descriptive)
ROW_LABELS = [
    'Structural triangles (Foundations/)',
    'Mathematical infrastructure',
    'Wightman axiomatic / free field / glue',
    'Constructive build (lattice, RG, 2D)',
    'Hub: pillar targets',
    'Headline + Clay axiom',
]
for ri, label in enumerate(ROW_LABELS):
    if ri >= n_rows: break
    y = MY + (ri + 0.5) * row_h
    svg_parts.append(f'<text x="{MX - 8:.1f}" y="{y:.1f}" text-anchor="end" class="row-label">{esc(label)}</text>')

# Render cluster edges first (so they go behind boxes)
import math
for (src_c, tgt_c), w in cluster_edges.items():
    if src_c not in cluster_positions or tgt_c not in cluster_positions: continue
    sx, sy, sw, sh = cluster_positions[src_c]
    tx, ty, tw, th = cluster_positions[tgt_c]
    # Edge from bottom of source box to top of target box
    # Approximate: from box edges
    # Find boundary points
    dx = tx - sx; dy = ty - sy
    # Anchor at bottom-middle of source and top-middle of target if going down
    if dy > 0:
        x1, y1 = sx, sy + sh/2
        x2, y2 = tx, ty - th/2
    elif dy < 0:
        x1, y1 = sx, sy - sh/2
        x2, y2 = tx, ty + th/2
    else:
        x1, y1 = sx + sw/2 * (1 if dx > 0 else -1), sy
        x2, y2 = tx + tw/2 * (-1 if dx > 0 else 1), ty
    midx = (x1+x2)/2
    midy = (y1+y2)/2 - (12 if dy > 0 else -12)
    sw_clay = (src_c == 'Clay axiom') or (tgt_c == 'Clay axiom')
    cls = 'clusedge-clay' if sw_clay else 'clusedge'
    stroke_w = max(0.6, min(3.5, math.sqrt(w) * 0.9))
    svg_parts.append(f'<path class="{cls}" d="M{x1:.1f},{y1:.1f} Q{midx:.1f},{midy:.1f} {x2:.1f},{y2:.1f}" stroke-width="{stroke_w:.1f}"/>')

# Render clusters
for cname, (cx, cy, cw, ch) in cluster_positions.items():
    cnodes = clusters[cname]
    box_x = cx - cw/2
    box_y = cy - ch/2
    # Cluster style
    cls = 'cluster-box'
    if cname == 'Clay axiom':
        cls = 'cluster-box clay'
    elif 'YM headline' in cname or 'strategy' in cname or 'Spectral gap targets' in cname:
        cls = 'cluster-box target'
    svg_parts.append(f'<rect class="{cls}" x="{box_x:.1f}" y="{box_y:.1f}" width="{cw:.1f}" height="{ch:.1f}" rx="6" ry="6"/>')
    # Title
    svg_parts.append(f'<text x="{cx:.1f}" y="{box_y + 14:.1f}" class="cluster-title">{esc(cname)}</text>')
    # Color tiles (mini-grid) — one colored circle per node
    tile_y0 = box_y + 24
    tile_x0 = box_x + 10
    tile_w_avail = cw - 20
    tile_h_avail = ch - 36
    n = len(cnodes)
    # arrange in grid
    cols = max(1, int(math.sqrt(n * tile_w_avail / max(tile_h_avail, 1))))
    cols = min(cols, max(1, int(tile_w_avail / 12)))  # at least 12 px per tile
    rows = math.ceil(n / cols)
    tile_w = tile_w_avail / cols
    tile_h = min(tile_w, tile_h_avail / max(rows, 1))
    r_circ = min(tile_w, tile_h) * 0.34
    # Sort by status priority: red > orange > yellow > green > gray
    pri = {'red':0,'orange':1,'yellow':2,'green':3,'gray':4}
    cnodes_sorted = sorted(cnodes, key=lambda n: pri.get(n['category'], 5))
    for i, nn in enumerate(cnodes_sorted):
        ri, ci = divmod(i, cols)
        x = tile_x0 + (ci + 0.5) * tile_w
        y = tile_y0 + (ri + 0.5) * tile_h
        col = COLOR_MAP.get(nn['category'], '#999')
        svg_parts.append(f'<circle class="nodelet" cx="{x:.1f}" cy="{y:.1f}" r="{r_circ:.1f}" fill="{col}"/>')
    # Count label at bottom
    svg_parts.append(f'<text x="{cx:.1f}" y="{box_y + ch - 4:.1f}" class="cluster-count">{n} node{"" if n == 1 else "s"}</text>')

# Legend at bottom
LX, LY = MX, H - 38
total_cats = Counter(n['category'] for n in nodes)
legend_items = [
    ('#22a55a', f'genuine ({total_cats.get("green", 0)})'),
    ('#e5c400', f'axiom-discharged ({total_cats.get("yellow", 0)})'),
    ('#ff8a00', f'open / ready ({total_cats.get("orange", 0)})'),
    ('#c8202a', f'Clay axiom (1, headline open)'),
    ('#7a7a7a', f'permanent admission ({total_cats.get("gray", 0)})'),
]
ox = LX
for (col, lab) in legend_items:
    svg_parts.append(f'<circle cx="{ox + 7:.1f}" cy="{LY:.1f}" r="5" fill="{col}" class="nodelet"/>')
    svg_parts.append(f'<text x="{ox + 18:.1f}" y="{LY + 3.5:.1f}" class="legend-text">{esc(lab)}</text>')
    ox += 18 + len(lab) * 5.5 + 16

# Footer
svg_parts.append(f'<text x="{MX}" y="{H - 14}" class="subtitle">Source: .sorry-db YM-pillar subgraph (109 nodes after blockedBy-transitive closure of {len(seed_ids)} in-scope nodes + Clay axiom). Clusters by Lean module dir.</text>')

svg_parts.append('</svg>')

OUT_SVG.write_text('\n'.join(svg_parts))
print(f'Wrote clustered version: {OUT_SVG} ({OUT_SVG.stat().st_size} bytes)')

# Compute legibility figures
# Average cluster size
avg_cw = sum(cw for _, (_,_,cw,_) in cluster_positions.items()) / len(cluster_positions)
avg_ch = sum(ch for _, (_,_,_,ch) in cluster_positions.items()) / len(cluster_positions)
print(f'\nClustered legibility estimates (at 6 in x 5 in printed):')
print(f'  Average cluster box: {avg_cw:.0f} x {avg_ch:.0f} logical = {avg_cw*6/W:.2f} x {avg_ch*5/H:.2f} in')
print(f'  Cluster title at 10.5px logical = {10.5 * 6/W * 72:.1f} pt')
print(f'  Per-node tile: ~{min(avg_cw/4, avg_ch/4):.0f} logical = {min(avg_cw/4, avg_ch/4) * 6/W * 72:.1f} pt diameter')

#!/usr/bin/env python3
"""
Render the Bootstrap-pillar (It from Bit) subgraph as a clustered SVG.

Adapted from `scripts/render-figure1-yang-mills.py` (session 445).

Key differences from the YM renderer:
  * Smaller in-scope set (28 vs 54 nodes).
  * Capstone `bf_it_from_bit` is CLOSED, not open — colored green; figure
    centers on it.
  * The §6 universe-is-typechecker correspondence in `digital_physics` pulls
    50+ YM-side physics nodes as dependencies. These are aggregated into a
    single labelled cluster `Cross-pillar deps (YM physics infrastructure)`
    so the Bootstrap structure remains visible.
  * Cubitt-Perez-Garcia-Wolf undecidability is shown as a distinct cluster
    with the same green palette — it's a PROVED boundary, not an open
    conjecture. (Color-coded gray with red outline to signal "boundary" not
    "open".)

Outputs:
  Papers/bootstrap/predrafting/04-figure1-prototype.svg
"""
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

REPO = Path('/home/mischa/projects/PhysProof')
SORRY_DB = REPO / '.sorry-db'
OUT_SVG = REPO / 'Papers/bootstrap/predrafting/04-figure1-prototype.svg'

d = json.load(open(SORRY_DB))
nodes_all = d['nodes']
sorrys = d['sorrys']
by_id = {n['id']: n for n in nodes_all}

# Bootstrap pillar scope per docs/PILLAR-COMPLETION-CRITERIA.md
SCOPE = [
    'PhysProof/Foundations/ItFromBit/',
    'PhysProof/Targets/DigitalPhysicsBootstrap.lean',
    'PhysProof/Targets/ItFromBitBridge.lean',
    'PhysProof/Targets/ItFromBitUAT.lean',
    'PhysProof/Targets/NeuralVerification.lean',
    'PhysProof/Targets/SpectralGapHierarchy.lean',
    'PhysProof/Targets/SpectralGapUndecidability.lean',
    'PhysProof/Foundations/Metatheory/',
    'PhysProof/Physics/Quantum/BellTheorem.lean',
]

def in_scope(f):
    return f and any(f.startswith(p) for p in SCOPE)

seed_ids = {n['id'] for n in nodes_all if in_scope(n.get('file', ''))}

# Files that we want to keep at the per-node granularity in the figure.
# Anything outside this set, but pulled in by blockedBy from in-scope nodes,
# is folded into the synthetic "Cross-pillar deps" cluster.
KEEP_PATHS = [
    'PhysProof/Foundations/ItFromBit/',
    'PhysProof/Targets/DigitalPhysicsBootstrap.lean',
    'PhysProof/Targets/ItFromBitBridge.lean',
    'PhysProof/Targets/ItFromBitUAT.lean',
    'PhysProof/Targets/NeuralVerification.lean',
    'PhysProof/Targets/SpectralGapHierarchy.lean',
    'PhysProof/Targets/SpectralGapUndecidability.lean',
    'PhysProof/Foundations/Metatheory/',
    'PhysProof/Foundations/Awareness/',           # awareness_core only — anchor referenced by metatheory
    'PhysProof/Physics/Quantum/BellTheorem.lean',
    'PhysProof/Physics/Quantum/HilbertSpaceQM.lean',  # immediate dep of Bell
    'PhysProof/Physics/CondensedMatter/BandGap.lean', # immediate dep of spectral_hierarchy
]

def keep_per_node(f):
    return f and any(f.startswith(p) for p in KEEP_PATHS)

# Transitive closure (1-hop deps only really matter here; trace anyway)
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

# Partition closure
keep_ids = {nid for nid in visited if keep_per_node(by_id[nid].get('file', ''))}
ympool_ids = visited - keep_ids  # YM-side baggage from digital_physics

# Color logic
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


# Build per-node records (only the keep set)
nodes = []
for nid in keep_ids:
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

# Cluster mapping. Each module-cluster is a row+column slot in the figure.
def cluster_of(n):
    f = n['file']
    if f.startswith('PhysProof/Foundations/ItFromBit/'):
        # The chain is large enough to deserve subdivisions
        base = f.split('/')[-1]
        if base == 'Brainfuck.lean':
            return 'BF syntax + RM'
        if base == 'RegisterMachine.lean':
            return 'BF syntax + RM'
        if base == 'Compiler.lean':
            return 'BF syntax + RM'
        if base == 'TuringComplete.lean':
            return 'BF Turing-complete'
        if base == 'Interpreter.lean':
            return 'BF interpreter'
        if base == 'HardwareInTheLoop.lean':
            return 'BF interpreter'
        if base == 'GapDetector.lean':
            return 'Gap detector (95-instr)'
        if base.startswith('GapCorrectness'):
            return 'Gap-correctness pipeline'
        if base == 'ItFromBit.lean':
            return 'CAPSTONE: it_from_bit'
        return 'ItFromBit support'
    if f == 'PhysProof/Targets/DigitalPhysicsBootstrap.lean':
        return 'Universe-as-typechecker (§6)'
    if f == 'PhysProof/Targets/ItFromBitBridge.lean':
        return 'Bridge (reverse direction)'
    if f == 'PhysProof/Targets/ItFromBitUAT.lean':
        return 'UAT + Neural'
    if f == 'PhysProof/Targets/NeuralVerification.lean':
        return 'UAT + Neural'
    if f == 'PhysProof/Targets/SpectralGapHierarchy.lean':
        return 'Spectral-gap targets'
    if f == 'PhysProof/Targets/SpectralGapUndecidability.lean':
        return 'CPGW undecidability (§7)'
    if f == 'PhysProof/Foundations/Metatheory/HonestGaps.lean':
        return 'HonestGaps (paper §8)'
    if f.startswith('PhysProof/Foundations/Metatheory/'):
        # Split: Lean4Lean adapter & VExpr & Soundness on one side;
        # In-Verse Elephant correspondence trio on the other.
        base = f.split('/')[-1]
        if base in ('VExpr.lean', 'Lean4LeanAdapter.lean', 'Soundness.lean'):
            return 'Lean4Lean adapter (Carneiro)'
        if base in ('RevElephantTaxonomy.lean', 'AwarenessRevElephantBridge.lean', 'SheafOfSorries.lean'):
            return 'In-Verse Elephant correspondence'
        return 'Metatheory (other)'
    if f.startswith('PhysProof/Foundations/Awareness/'):
        return 'AWARENESS anchor (Pillar 5)'
    if f == 'PhysProof/Physics/Quantum/BellTheorem.lean':
        return 'Bell exclusion (§8)'
    if f == 'PhysProof/Physics/Quantum/HilbertSpaceQM.lean':
        return 'Bell exclusion (§8)'
    if f == 'PhysProof/Physics/CondensedMatter/BandGap.lean':
        return 'Spectral-gap targets'
    return 'Other'


clusters = defaultdict(list)
for n in nodes:
    clusters[cluster_of(n)].append(n)

# Synthesize a YM-side cluster representing the digital_physics deps.
# Render as a single "node-pool" placeholder so the §1 figure isn't flooded.
ympool_summary = {
    'count': len(ympool_ids),
    'green': 0,
    'yellow': 0,
    'orange': 0,
    'gray': 0,
    'red': 0,
}
for nid in ympool_ids:
    n = by_id[nid]
    rec = {
        'id': nid,
        'label': n.get('label', nid),
        'file': n.get('file', ''),
        'phase': n.get('phase', 0),
        'status': n.get('status'),
        'category': color_node(n),
        'in_scope': False,
    }
    ympool_summary[rec['category']] = ympool_summary.get(rec['category'], 0) + 1

print(f'In-scope nodes: {len(seed_ids)}')
print(f'Per-node keep set: {len(keep_ids)}')
print(f'YM-side dependency pool (folded): {len(ympool_ids)}')
print()
print(f'Clusters: {len(clusters)}')
cluster_meta = {}
for cname, cnodes in clusters.items():
    color_counts = Counter(n['category'] for n in cnodes)
    cluster_meta[cname] = {'count': len(cnodes), 'colors': dict(color_counts)}
    print(f'  {cname:38} : {len(cnodes):2d} nodes  {dict(color_counts)}')

# Total color distribution (per-node nodes only)
total_cats = Counter(n['category'] for n in nodes)
print(f'\nPer-node color distribution (Bootstrap-proper):')
for k, v in sorted(total_cats.items()):
    print(f'  {k}: {v}')

# ---- Layout ----
# 6 rows × variable columns, hierarchical by §-section role.

ROW_ORDER = [
    # Row 0 — Foundations of the chain (top, BF side)
    ['BF syntax + RM', 'BF interpreter', 'BF Turing-complete', 'Gap detector (95-instr)'],
    # Row 1 — Gap-correctness pipeline
    ['Gap-correctness pipeline'],
    # Row 2 — Capstone in middle (centered, green)
    ['CAPSTONE: it_from_bit'],
    # Row 3 — Wheeler-paper §-pieces (extensions)
    ['Bridge (reverse direction)', 'Universe-as-typechecker (§6)', 'Lean4Lean adapter (Carneiro)'],
    # Row 4 — Boundary + verification + exclusion
    ['Spectral-gap targets', 'CPGW undecidability (§7)', 'Bell exclusion (§8)', 'UAT + Neural'],
    # Row 5 — Metatheoretic / paper-§8 admission
    ['AWARENESS anchor (Pillar 5)', 'In-Verse Elephant correspondence', 'HonestGaps (paper §8)'],
]

ROW_LABELS = [
    'Computational substrate (BF + RM + Turing-complete)',
    'Gap-correctness pipeline (sorry-free)',
    'CAPSTONE — Wheeler’s It from Bit, proved',
    'Wheeler extensions — Bridge, §6, Lean4Lean',
    'Boundary, validation, exclusion (§7, §8, UAT)',
    'Metatheoretic anchors + paper §8 admissions',
]

# Verify coverage
present = set(clusters.keys())
laid_out = {c for row in ROW_ORDER for c in row}
missing = present - laid_out
extras = laid_out - present
if missing:
    print(f'\nMissing from layout: {missing}')
    ROW_ORDER.append(sorted(missing))
    ROW_LABELS.append('Other (auto-appended)')
if extras:
    print(f'In layout but no nodes: {extras}')

# ------- Render SVG -------
W, H = 1200, 1080
MX, MY = 80, 90
# Reserve 100 px at bottom for ympool + legend + footer
BOTTOM_RESERVE = 180
USW = W - 2 * MX
USH = H - MY - BOTTOM_RESERVE

COLOR_MAP = {
    'green': '#22a55a',
    'yellow': '#e5c400',
    'orange': '#ff8a00',
    'red': '#c8202a',
    'gray': '#7a7a7a',
}

n_rows = len(ROW_ORDER)
row_h = USH / n_rows
cluster_positions = {}
for ri, row in enumerate(ROW_ORDER):
    visible = [c for c in row if c in clusters]
    if not visible:
        continue
    n_cols = len(visible)
    col_w = USW / n_cols
    for ci, cname in enumerate(visible):
        cx = MX + (ci + 0.5) * col_w
        cy = MY + (ri + 0.5) * row_h
        # The capstone row has only 1 column — widen its box a bit
        wfactor = 0.55 if cname == 'CAPSTONE: it_from_bit' else 0.86
        cluster_positions[cname] = (cx, cy, col_w * wfactor, row_h * 0.7)

# Cluster-to-cluster edges (aggregated from per-node blockedBy)
cluster_of_id = {n['id']: cluster_of(n) for n in nodes}
cluster_edges = Counter()
for n in nodes:
    src = by_id.get(n['id'])
    if not src:
        continue
    sc = cluster_of_id[n['id']]
    for tgt in (src.get('blocks') or []):
        if tgt in cluster_of_id and cluster_of_id[tgt] != sc:
            cluster_edges[(sc, cluster_of_id[tgt])] += 1


def esc(s):
    return (s.replace('&', '&amp;')
             .replace('<', '&lt;')
             .replace('>', '&gt;')
             .replace("'", '&#39;')
             .replace('"', '&quot;'))


svg = []
svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" preserveAspectRatio="xMidYMid meet" font-family="Helvetica, Arial, sans-serif">')
svg.append('<style>')
svg.append('  .cluster-box { fill: #fafaf6; stroke: #2a2a2a; stroke-width: 1.0; }')
svg.append('  .cluster-box.capstone { stroke: #22a55a; stroke-width: 2.4; fill: #effbf2; }')
svg.append('  .cluster-box.boundary { stroke: #c8202a; stroke-width: 1.6; fill: #fff3f3; }')
svg.append('  .cluster-box.target { stroke: #1a4f9f; stroke-width: 1.4; }')
svg.append('  .cluster-box.ympool { stroke: #999; stroke-dasharray: 4,3; fill: #f4f4f0; }')
svg.append('  .cluster-title { font-size: 10.5px; font-weight: 600; fill: #111; text-anchor: middle; }')
svg.append('  .cluster-title.capstone { font-size: 11.5px; font-weight: 700; fill: #154d2b; }')
svg.append('  .cluster-count { font-size: 9px; fill: #444; text-anchor: middle; }')
svg.append('  .nodelet { stroke: #222; stroke-width: 0.4; }')
svg.append('  .clusedge { stroke: #6a6a6a; fill: none; opacity: 0.55; }')
svg.append('  .clusedge-capstone { stroke: #22a55a; opacity: 0.85; }')
svg.append('  .clusedge-boundary { stroke: #c8202a; opacity: 0.85; }')
svg.append('  .title { font-size: 17px; font-weight: 600; fill: #111; }')
svg.append('  .subtitle { font-size: 11px; fill: #444; }')
svg.append('  .legend-text { font-size: 10px; fill: #222; }')
svg.append('  .row-label { font-size: 9.5px; fill: #888; font-style: italic; }')
svg.append('  .ympool-tag { font-size: 9.5px; fill: #555; font-style: italic; text-anchor: middle; }')
svg.append('</style>')
svg.append(f'<rect x="0" y="0" width="{W}" height="{H}" fill="#fdfdfb"/>')

# Title
svg.append(f'<text x="{W/2}" y="30" text-anchor="middle" class="title">Digital Physics Bootstrap (It from Bit) pillar — module-clustered dependency graph</text>')
svg.append(f'<text x="{W/2}" y="50" text-anchor="middle" class="subtitle">{len(nodes)} per-node entries across {len(cluster_positions)} clusters · capstone <tspan font-style="italic">it_from_bit</tspan> is closed (green) · boundary (CPGW §7) is proved, not open</text>')

# Row labels
for ri, label in enumerate(ROW_LABELS):
    if ri >= n_rows:
        break
    y = MY + (ri + 0.5) * row_h
    svg.append(f'<text x="{MX - 8:.1f}" y="{y:.1f}" text-anchor="end" class="row-label">{esc(label)}</text>')

# Render cluster edges first (so they go behind boxes)
for (src_c, tgt_c), w in cluster_edges.items():
    if src_c not in cluster_positions or tgt_c not in cluster_positions:
        continue
    sx, sy, sw, sh = cluster_positions[src_c]
    tx, ty, tw, th = cluster_positions[tgt_c]
    dx = tx - sx
    dy = ty - sy
    if dy > 0:
        x1, y1 = sx, sy + sh / 2
        x2, y2 = tx, ty - th / 2
    elif dy < 0:
        x1, y1 = sx, sy - sh / 2
        x2, y2 = tx, ty + th / 2
    else:
        x1, y1 = sx + sw / 2 * (1 if dx > 0 else -1), sy
        x2, y2 = tx + tw / 2 * (-1 if dx > 0 else 1), ty
    midx = (x1 + x2) / 2
    midy = (y1 + y2) / 2 - (12 if dy > 0 else -12)
    cls = 'clusedge'
    if 'CAPSTONE' in src_c or 'CAPSTONE' in tgt_c:
        cls = 'clusedge-capstone'
    elif 'CPGW' in src_c or 'CPGW' in tgt_c or 'HonestGaps' in src_c or 'HonestGaps' in tgt_c:
        cls = 'clusedge-boundary'
    stroke_w = max(0.6, min(3.5, math.sqrt(w) * 0.9))
    svg.append(f'<path class="{cls}" d="M{x1:.1f},{y1:.1f} Q{midx:.1f},{midy:.1f} {x2:.1f},{y2:.1f}" stroke-width="{stroke_w:.1f}"/>')

# Render clusters
for cname, (cx, cy, cw, ch) in cluster_positions.items():
    cnodes = clusters[cname]
    box_x = cx - cw / 2
    box_y = cy - ch / 2
    cls = 'cluster-box'
    title_cls = 'cluster-title'
    if cname == 'CAPSTONE: it_from_bit':
        cls = 'cluster-box capstone'
        title_cls = 'cluster-title capstone'
    elif 'CPGW' in cname or 'HonestGaps' in cname:
        cls = 'cluster-box boundary'
    elif 'Spectral-gap targets' in cname or 'UAT' in cname or 'Bridge' in cname:
        cls = 'cluster-box target'
    svg.append(f'<rect class="{cls}" x="{box_x:.1f}" y="{box_y:.1f}" width="{cw:.1f}" height="{ch:.1f}" rx="6" ry="6"/>')
    # Title (wrap long names into two lines)
    title_lines = [cname]
    if len(cname) > 30:
        words = cname.split(' ')
        mid = len(words) // 2
        title_lines = [' '.join(words[:mid]), ' '.join(words[mid:])]
    for li, line in enumerate(title_lines):
        ty_line = box_y + 14 + li * 13
        svg.append(f'<text x="{cx:.1f}" y="{ty_line:.1f}" class="{title_cls}">{esc(line)}</text>')
    title_lines_n = len(title_lines)
    # Color tiles
    tile_y0 = box_y + 18 + title_lines_n * 12
    tile_x0 = box_x + 10
    tile_w_avail = cw - 20
    tile_h_avail = ch - (tile_y0 - box_y) - 18
    n_count = len(cnodes)
    cols = max(1, int(math.sqrt(n_count * tile_w_avail / max(tile_h_avail, 1))))
    cols = min(cols, max(1, int(tile_w_avail / 14)))
    rows = math.ceil(n_count / cols)
    tile_w = tile_w_avail / cols
    tile_h = max(8, min(tile_w, tile_h_avail / max(rows, 1)))
    r_circ = max(3.5, min(tile_w, tile_h) * 0.34)
    if cname == 'CAPSTONE: it_from_bit':
        r_circ = max(r_circ, 14)
    pri = {'red': 0, 'orange': 1, 'yellow': 2, 'green': 3, 'gray': 4}
    cnodes_sorted = sorted(cnodes, key=lambda n: pri.get(n['category'], 5))
    for i, nn in enumerate(cnodes_sorted):
        ri_, ci_ = divmod(i, cols)
        x = tile_x0 + (ci_ + 0.5) * tile_w
        y = tile_y0 + (ri_ + 0.5) * tile_h
        col = COLOR_MAP.get(nn['category'], '#999')
        svg.append(f'<circle class="nodelet" cx="{x:.1f}" cy="{y:.1f}" r="{r_circ:.1f}" fill="{col}"/>')
    # Count label
    svg.append(f'<text x="{cx:.1f}" y="{box_y + ch - 4:.1f}" class="cluster-count">{n_count} node{"" if n_count == 1 else "s"}</text>')

# YM-pool placeholder in reserved bottom area, right side; legend on left.
GRID_BOTTOM = MY + USH  # y where the row grid ends
pool_w = 270
pool_h = 60
pool_x = W - MX - pool_w
pool_y = GRID_BOTTOM + 16
svg.append(f'<rect class="cluster-box ympool" x="{pool_x:.1f}" y="{pool_y:.1f}" width="{pool_w:.1f}" height="{pool_h:.1f}" rx="6" ry="6"/>')
svg.append(f'<text x="{pool_x + pool_w/2:.1f}" y="{pool_y + 16:.1f}" class="cluster-title">Cross-pillar deps (YM physics)</text>')
svg.append(f'<text x="{pool_x + pool_w/2:.1f}" y="{pool_y + 32:.1f}" class="ympool-tag">{ympool_summary["count"]} nodes · not Bootstrap content</text>')
svg.append(f'<text x="{pool_x + pool_w/2:.1f}" y="{pool_y + 50:.1f}" class="ympool-tag">imported by §6 typechecker labelling</text>')

# Connect ympool to §6 with a dashed arc from the bottom of §6
if 'Universe-as-typechecker (§6)' in cluster_positions:
    dpx, dpy, dpw, dph = cluster_positions['Universe-as-typechecker (§6)']
    x1 = dpx + dpw / 2
    y1 = dpy + dph / 2
    x2 = pool_x
    y2 = pool_y + pool_h / 2
    mx = (x1 + x2) / 2 + 30
    my = (y1 + y2) / 2 + 10
    svg.append(f'<path d="M{x1:.1f},{y1:.1f} Q{mx:.1f},{my:.1f} {x2:.1f},{y2:.1f}" stroke="#999" stroke-dasharray="4,3" fill="none" stroke-width="0.8"/>')

# Legend at bottom-left in reserved area
LX = MX
LY = pool_y + 18
legend_items = [
    ('#22a55a', f'genuine ({total_cats.get("green", 0)})'),
    ('#e5c400', f'axiom-discharged ({total_cats.get("yellow", 0)})'),
    ('#ff8a00', f'open / ready ({total_cats.get("orange", 0)})'),
    ('#7a7a7a', f'permanent admission ({total_cats.get("gray", 0)})'),
]
ox = LX
for (col, lab) in legend_items:
    svg.append(f'<circle cx="{ox + 7:.1f}" cy="{LY:.1f}" r="5" fill="{col}" class="nodelet"/>')
    svg.append(f'<text x="{ox + 18:.1f}" y="{LY + 3.5:.1f}" class="legend-text">{esc(lab)}</text>')
    ox += 18 + len(lab) * 5.5 + 16

# Footer
svg.append(f'<text x="{MX}" y="{H - 14}" class="subtitle">Source: .sorry-db Bootstrap-pillar subgraph ({len(seed_ids)} in-scope + {len(keep_ids) - len(seed_ids)} immediate deps shown per-node; {len(ympool_ids)} YM-physics deps folded). Capstone <tspan font-style="italic">it_from_bit</tspan> at PhysProof/Foundations/ItFromBit/ItFromBit.lean:328.</text>')

svg.append('</svg>')

OUT_SVG.write_text('\n'.join(svg))
print(f'\nWrote {OUT_SVG} ({OUT_SVG.stat().st_size} bytes)')

# Legibility check
avg_cw = sum(cw for (_, _, cw, _) in cluster_positions.values()) / len(cluster_positions)
avg_ch = sum(ch for (_, _, _, ch) in cluster_positions.values()) / len(cluster_positions)
print(f'\nLegibility estimates (at 6 in x 5 in printed):')
print(f'  Average cluster box: {avg_cw:.0f} x {avg_ch:.0f} logical = {avg_cw*6/W:.2f} x {avg_ch*5/H:.2f} in')
print(f'  Cluster title at 10.5px logical = ~{10.5 * 6/W * 72:.1f} pt')
print(f'  Per-node tile diameter (typ.): ~{min(avg_cw/4, avg_ch/4):.0f} logical = ~{min(avg_cw/4, avg_ch/4) * 6/W * 72:.1f} pt')

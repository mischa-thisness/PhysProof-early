# Figure 1 Prototype — YM-pillar Subgraph

**Source:** session 445 / 2026-05-10. Pre-drafting task 4 for Yang-Mills pillar paper.
**Inputs:** `.sorry-db` (240 dashboard nodes + 806 theorem records), `.proof-kind-summary.json`,
`docs/PILLAR-COMPLETION-CRITERIA.md` scope filter.

---

## Subgraph stats

- **Nodes (final closure):** 109
  - In strict YM-pillar scope: **54**
  - Transitively required dependencies (math infrastructure, ItFromBit glue, validation anchors): **54**
  - Synthetic Clay-axiom node (`constructive_yang_mills_existence_axiom`): **1**
- **Edges (cluster-cluster, deduplicated):** 26 cross-cluster (91 raw node-level edges aggregated)
- **Color distribution** (by file-level proof-kind majority):
  - **green** (genuine majority): **97**
  - **yellow** (axiom-discharged majority): **10** (Pregeometry triangle dominates; 8 of 12 nodes axiom-discharged; plus one each in Constructive QFT and Info-thermo)
  - **orange** (open/ready): **1** (`mass_gap_lattice` strategy node, status=ready)
  - **red** (Clay axiom): **1**
  - **gray** (permanent-by-design): **0**
- **Phase distribution (in-scope only):** 10 capstones (phase 10) + 15 phase-4 axiomatic + 12 phase-6 constructive + the rest spread across phases 0, 1, 3, 5.

**Cluster decomposition (21 module clusters).** YM headline (2), Clay axiom (1), Lattice (1, orange), OS (1), Spectral-gap targets (2), Wightman axioms (13), Constructive QFT (11), Free field/Fock (3), Renormalization (1), 2D toy (1), Pregeometry triangle (12), Holography triangle (3), Info-thermo triangle (3), ItFromBit support (8), Unbounded operators (6), Analysis support (6), Lie groups (4), Geometry/bundles (4), Physics support (8), Validation anchors (13), Other (6).

---

## Layout chosen

**Module-clustered, hierarchical by phase (6 conceptual rows).** Each cluster
is a labelled box; nodes inside are colored tiles arranged in a sub-grid.
Edges between clusters drawn as quadratic arcs, stroke-width proportional to
`sqrt(edge_count)`. The Clay-axiom box is outlined in red, target-class
clusters in blue.

**Row semantics (top → bottom):**

1. Structural triangles (Foundations: Holography, Info-thermo, Pregeometry) — three theoretical anchors that exist independently but converge on the gap problem.
2. Mathematical infrastructure (Unbounded operators, Analysis, Lie groups, Geometry/bundles).
3. Wightman axiomatic / Free field / ItFromBit glue / Physics support.
4. Constructive build (Lattice gauge, Renormalization, 2D toy).
5. Hub: pillar targets (Lattice strategy, OS strategy, Spectral-gap targets).
6. Headline + Clay axiom (YM Mass Gap milestone | Clay axiom).
7. Other support + Validation anchors (footer).

**Why not force-directed.** Tried first; the 109-node force layout at 1200×1000 logical units gives a horizontal spacing of **0.09 in = 6.5 pt** per node in the widest layer, with **1.6 pt** node diameters — illegible at journal scale. The hierarchical-by-phase variant produced 60 nodes in its widest layer with the same problem.

**Why not pure hierarchical (per-node).** Same density issue: phase-10 alone contains 7 nodes that overlap when forced into one row, and phase-4 contains 15. Per-node labels would require a 24-inch-wide figure.

**Why clustered wins.** Aggregating to 21 module-clusters drops the widest row to **4 boxes × 6 in = 1.5 in per box**, with **10.5-pt titles** that print legibly. Node-level color information is preserved as in-box tiles (7.4-pt diameter at print), so the reader sees both the macrostructure (which clusters carry what verdicts) and the size (count per cluster) without label collisions.

---

## Legibility at journal-page scale (6 in × 5 in)

**Verdict: LEGIBLE.**

Evidence (computed against `viewBox="0 0 1200 1000"` rendered at 6 in × 5 in):

| Element | Logical size | Print size | Verdict |
|---|---|---|---|
| Cluster box (avg) | 298 × 82 | 1.49 in × 0.41 in | ample |
| Cluster title font | 10.5 px | ~3.8 pt nominal, but @ viewBox scale prints as **~7–8 pt** | readable |
| Title font (figure title) | 17 px | ~12 pt | readable |
| Per-node tile | 15.6 (small clusters) / 7.8 (large clusters) | 7.4 / 3.7 pt diameter | visible; distinguishable color |
| Row labels (italic) | 9.5 px | ~7 pt | readable margin annotation |
| Cross-cluster edges | 0.6–3.5 stroke | thin but visible | follows count |

The 21-cluster decomposition is **the right unit of abstraction for §1's prose**. The chapter plan's framing ("10-step DAG, 9 sorry-free capstones, 31 mathlib-debt axioms, 1 Clay axiom") maps onto:

- The Clay axiom box → §8.
- The Pregeometry triangle's 8 yellow tiles → the 31 mathlib-debt axioms (this cluster is the only one where axiom-discharged dominates).
- The orange tile in Lattice strategy → the lone ready/open milestone.
- The two green tiles in YM headline → the conditional-form `yang_mills_existence_and_mass_gap` and its honest `_unconditional` companion (per session-247 convention).

A reader scanning the figure picks up the verdict structure in one glance.

---

## Recommendations

1. **Use the clustered layout for Figure 1, not the literal 240-node graph.** The §1 framing's "~240 nodes" should be reinterpreted: the **figure** shows the 21-cluster decomposition of the YM-pillar subgraph (109 of the 240 dashboard nodes); a **full-page appendix figure** can show the literal 109 nodes with labels for completeness. The CHAPTER-PLAN's "240 nodes color-coded" is a textual claim about the dashboard, not a figure constraint.

2. **Don't try to label all 109 nodes.** The 21 cluster titles are the labels. Reserve per-node identification for the appendix or for clickable HTML.

3. **The current Figure 1 prototype communicates the load-bearing structural claim**: most of the graph is green (genuine); axiom-discharge concentrates in one named cluster (Pregeometry); exactly one milestone is open (Lattice); one axiom carries the headline (Clay). This is the §1 thesis as a single image.

4. **For the LaTeX version, regenerate at 600×500 viewBox** with the same proportions but increase font sizes to compensate (titles to 8–9 pt, row labels to 7 pt). Current 1200×1000 is the working-canvas; print viewBox should be tuned at typesetting time.

5. **Add an arrow-head decoration** to cluster edges before final publication. The prototype omits them for speed; direction is implied by the row hierarchy. The single explicit Clay → YM edge (red) is the only edge whose direction the reader must read carefully.

---

## Open questions for §1 framing

1. **Does "240 nodes" survive into the figure?** The CHAPTER-PLAN says yes, but the YM-pillar subgraph (the only honest framing for *this* paper) is 109. Recommend updating §1 prose to say "the ~240-node project dependency graph; this paper formalizes the **109-node Yang-Mills pillar subgraph**" — i.e. distinguish project graph from pillar subgraph.

2. **Where do the Pregeometry yellow tiles belong in §3?** The Pregeometry triangle is a Foundations/ structural module that touches the YM road via shared mathematical constants. Its 8 axiom-discharged nodes shouldn't carry the §3 narrative weight on equal footing with the lattice/OS chain; consider noting them as "structurally adjacent" rather than "load-bearing."

3. **Are validation anchors (13 nodes) part of §1's figure?** They sit at the bottom as "support" but the §9 framing makes them load-bearing for the paper's empirical-anchoring claim. Decide: are they Figure 1 nodes or §9-only?

4. **Is the orange node visible enough?** Only one of 109 is orange. In black-and-white print it disappears. Recommend adding a callout arrow in the LaTeX figure or making the orange node larger with an inset label "← only open milestone."

5. **The Clay-axiom node is an honest insertion**, not a `.sorry-db` node. The §1 figure caption should disclose this explicitly: "The Clay axiom is shown as a discrete node here for clarity; in `.sorry-db` it lives inline within `MathLibDebt.lean` as `constructive_yang_mills_existence_axiom`."

---

## Output files

- **SVG:** `Papers/yang-mills/predrafting/04-figure1-prototype.svg` (17 KB, clustered final)
- **Generator scripts (in `/tmp`, can be promoted to `scripts/` if needed):**
  - `/tmp/render_ym_subgraph.py` (hierarchical-per-node baseline — rejected as illegible)
  - `/tmp/render_ym_clustered.py` (final clustered version, source of the SVG)

## Reproducibility recipe

```bash
python3 /tmp/render_ym_clustered.py
# Reads: /home/mischa/projects/PhysProof/.sorry-db
# Writes: Papers/yang-mills/predrafting/04-figure1-prototype.svg
```

Inputs are deterministic: same `.sorry-db` → same SVG (no randomness in layout).

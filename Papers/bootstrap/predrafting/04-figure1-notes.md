# Figure 1 Prototype — Bootstrap-pillar Subgraph

**Source:** session 446 / 2026-05-10. Pre-drafting task #4 for the Digital
Physics Bootstrap (It from Bit) pillar paper.
**Inputs:** `.sorry-db` (240 dashboard nodes + 806 theorem records),
`docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 3 scope.
**Renderer:** `scripts/render-figure1-bootstrap.py` (adapted from
`scripts/render-figure1-yang-mills.py`, session 445).

---

## Subgraph stats

- **Nodes in strict Bootstrap-pillar scope:** **28** (BF chain + BF gap detector +
  gap-correctness pipeline + 5 Targets + Metatheory trio + Bell + HonestGaps).
- **Per-node closure shown in the figure:** **31** (28 in-scope + 3 immediate
  dependencies kept at per-node granularity: `awareness_core`, `hilbert_qm`,
  `band_gap`).
- **YM-side dependency pool (folded into a single placeholder):** **54** nodes,
  reached by `digital_physics`'s 65-element `blockedBy` set into the Yang-Mills
  physics graph (the §6 universe-as-typechecker correspondence labels β/δ/ι/ζ/η
  across `Physics/QFT/`, `Physics/Classical/`, `Analysis/UnboundedOperator/`,
  `Geometry/FiberBundle/`, etc.). These are NOT Bootstrap content; folding them
  prevents the figure from being flooded with YM nodes.
- **Cluster-cluster edges drawn:** 11 (deduplicated from per-node `blocks`
  pointers).
- **Color distribution** (per-node, Bootstrap-proper only):
  - **green (genuine):** **30**
  - **yellow (axiom-discharged majority):** **0**
  - **orange (open / ready):** **0**
  - **gray (permanent admission, paper-§8):** **1** (`HonestGaps.is_implies_ought_gap`
    cluster — preserved as permanent by policy)
  - **red:** **0** (no Clay-class axiom in Bootstrap scope)

**The figure is overwhelmingly green.** This is the §1 thesis as a single image:
*the centre node (`it_from_bit`) is closed, not open*. Compare to YM's Figure 1
where 1 of 109 nodes was red (Clay axiom) and 10 yellow (Pregeometry triangle).

---

## Layout chosen

**Module-clustered, hierarchical by §-section role (6 rows).** Each cluster is
a labelled box; nodes inside are colored circles arranged in a sub-grid. Edges
between clusters drawn as quadratic arcs.

**Row semantics (top → bottom):**

| Row | Label | Clusters |
|---|---|---|
| 0 | Computational substrate | BF syntax + RM · BF interpreter · BF Turing-complete · Gap detector (95-instr) |
| 1 | Gap-correctness pipeline (sorry-free) | Gap-correctness pipeline (6 files) |
| 2 | **CAPSTONE — Wheeler's It from Bit, proved** | `it_from_bit` (single green node, wide green-outlined box) |
| 3 | Wheeler extensions | Bridge (reverse direction) · Universe-as-typechecker (§6) · Lean4Lean adapter (Carneiro) |
| 4 | Boundary, validation, exclusion | Spectral-gap targets · CPGW undecidability (§7) · Bell exclusion (§8) · UAT + Neural |
| 5 | Metatheoretic + paper §8 admissions | AWARENESS anchor (Pillar 5) · In-Verse Elephant correspondence · HonestGaps (paper §8) |

The Cubitt-Perez-Garcia-Wolf undecidability cluster sits at row 4 with a **red box
outline** but a **green interior tile** — signalling: "this is a *proved* boundary,
not an open conjecture." The chapter plan asks for the CPGW node to be shown as
"distinct, not red." This box-outline-vs-tile-color split is the chosen device.

The 54 YM-physics deps live in a separate **dashed-grey rectangle below the
cluster grid**, with a dashed arc back to the `Universe-as-typechecker (§6)`
cluster — visually labelling them as cross-pillar baggage.

**Why not pure hierarchical (per-node by phase).** Tried (`/tmp/bootstrap_alt_hierarchical.svg`).
The 31 per-node closure splits unevenly across 10 phase rows: phase 0 has 14
nodes (BF substrate + Metatheory + Bell), other rows mostly 1 node. Worst-row
spacing at 6 in × 5 in print is **0.37 in / node** — workable for an appendix
but conveys none of the §-section narrative the chapter plan asks for.

**Why clustered wins for §1.**
- The capstone is *positionally* in the middle row, with a distinctive
  green-outlined wide box — the green centre lands as soon as a reader scans.
- The §-section row labels in the gutter directly link the figure to the paper's
  table of contents (Computational substrate ↔ §3 · CAPSTONE ↔ §5 · Wheeler
  extensions ↔ §6 · Boundary ↔ §7/§8 · HonestGaps ↔ §8 admissions).
- The cluster boundary device (red outline + green interior for CPGW; greyed
  dashed rectangle for the YM-pool) cleanly carries the chapter plan's two
  visual conventions ("centre is GREEN, not RED" + "boundary is shown, not
  hidden") in a single image.

---

## Legibility at journal-page scale (6 in × 5 in)

**Verdict: LEGIBLE.**

Evidence (computed against `viewBox="0 0 1200 1080"` rendered at 6 in × 5 in):

| Element | Logical size | Print size | Verdict |
|---|---|---|---|
| Cluster box (avg) | 315 × 94 | 1.58 in × 0.44 in | ample |
| Cluster title font | 10.5 px | ~7–8 pt nominal | readable |
| Capstone title font (bolder) | 11.5 px | ~8.5 pt | distinct |
| Figure title | 17 px | ~12 pt | readable |
| Per-node tile diameter | ~24 logical | ~8.5 pt | visible; distinguishable color |
| Row labels (italic, gutter) | 9.5 px | ~7 pt | readable margin annotation |
| Cross-cluster edges | 0.9 stroke | thin but visible | follows count |
| Capstone box stroke | 2.4 px | ~1.7 pt | prominently distinct |
| YM-pool dashed-grey rect | 270 × 60 logical | 1.35 in × 0.28 in | clearly secondary |

The 16-cluster decomposition is **the right unit of abstraction** for the
Bootstrap pillar's §1. A reader scanning the figure picks up:
1. The chain (top three rows are green); the capstone sits in the middle (also
   green, outlined in green); the boundary and exclusions follow below.
2. The lone non-green tile (HonestGaps, paper §8, grey) sits at the bottom
   right — the figure shows the paper is honest about its admitted gaps.
3. The YM-physics baggage is dashed-grey, off the main grid — *labelled* as
   present, but visually subordinate.

---

## Color taxonomy alignment with YM Figure 1

| Color | Meaning | YM Figure 1 count (109 nodes) | Bootstrap Figure 1 count (31 nodes) |
|---|---|---|---|
| green | genuine | 97 | **30** |
| yellow | axiom-discharged | 10 | 0 |
| orange | open / ready | 1 | 0 |
| red | Clay-class axiom | 1 | 0 |
| gray | permanent admission | 0 | **1** |

**The 30/31 green ratio is the §1 thesis verbatim.** The single non-green is
HonestGaps — *by policy* permanent, *visibly* on the figure.

---

## Recommendations for paper §1

1. **Caption the figure as:** *"Bootstrap-pillar dependency subgraph
   (28 in-scope nodes, 16 module clusters). The capstone `it_from_bit` sits at
   the centre of the figure and is closed (green-outlined box, green interior
   tile). The Cubitt-Perez-Garcia-Wolf undecidability cluster on the boundary
   carries a red outline to mark it as *the boundary*, but its tile is green:
   the undecidability is a proved theorem, not an open conjecture. The 54
   YM-physics nodes pulled in by §6's universe-as-typechecker correspondence
   are aggregated into the dashed-grey rectangle to keep the Bootstrap
   structure visible."*

2. **§1 paragraph 2 should explicitly name the green centre.** *"Figure 1
   shows the Bootstrap subgraph. The centre node — `bf_it_from_bit`,
   wide-bordered in green — is closed. This is the visual departure from
   participatory-realism, philosophy-of-physics, and digital-physics figures
   that came before: Wheeler's thesis is **a theorem**, not a graph position."*

3. **§1 paragraph 4 (the boundary) can lean on the red-outline-green-interior
   visual device.** *"The cluster outlined in red is the boundary —
   Cubitt-Perez-Garcia-Wolf 2015. Its tile is green because the undecidability
   itself is formalised (in `SpectralGapUndecidability.lean`) as a sorry-free
   theorem; the *physical* predicate it concerns is not decidable."*

4. **For the LaTeX version**, regenerate at 600×540 viewBox with identical
   proportions but bump cluster-title font to ~9 pt, row labels to ~7 pt.
   Current 1200×1080 is the working-canvas; print viewBox tuned at typesetting
   time.

5. **Add an arrow-head decoration** to cluster edges before final publication.
   The prototype omits them for speed; direction is implied by the row
   hierarchy (top→bottom). The two `clusedge-capstone` edges (CAPSTONE→Bridge
   and CAPSTONE→Universe) are the explicit dependency-direction edges a reader
   may want to trace.

---

## Open questions for §1 framing

1. **Does the YM-pool placeholder land?** The 54 nodes are real graph
   dependencies but not paper content. The dashed-grey rectangle is honest
   about that. Alternative: omit the placeholder entirely and add a footnote.
   Recommendation: **keep the placeholder** — it makes the §6 cross-pillar
   structure visible without requiring the reader to consult §6 prose.

2. **Is the HonestGaps tile prominent enough?** It's the lone non-green at
   31×31 logical (~3.5 pt diameter on print). The paper-§8 admissions are
   load-bearing for the honesty story. Consider an inset arrow + label
   "← paper §8 admissions (permanent)" in the LaTeX figure.

3. **`bf_it_from_bit` vs `it_from_bit`.** The `.sorry-db` id is `bf_it_from_bit`
   (a dashboard-graph label); the Lean theorem name is `it_from_bit`. The §1
   prose should use the Lean name; the figure tile carries the dashboard id
   internally but the cluster label reads `CAPSTONE: it_from_bit`. This is
   consistent — clarify in the caption.

4. **Does the figure need an appendix per-node version?** The chapter plan
   §3 walks the chain at per-file granularity; a full-node appendix figure
   (~31 nodes × ~50 pt per node) would fit on a portrait page. Optional —
   the §3 prose is already self-contained.

---

## Output files

- **SVG:** `Papers/bootstrap/predrafting/04-figure1-prototype.svg` (11 KB,
  clustered final)
- **Renderer (production):** `scripts/render-figure1-bootstrap.py` (adapted
  from `scripts/render-figure1-yang-mills.py`)
- **Alternative layout (rejected as illegible for §1):** `/tmp/bootstrap_alt_hierarchical.svg`
  (per-node phase rows, 10 rows × variable cols).

## Reproducibility recipe

```bash
python3 scripts/render-figure1-bootstrap.py
# Reads: /home/mischa/projects/PhysProof/.sorry-db
# Writes: Papers/bootstrap/predrafting/04-figure1-prototype.svg
```

Inputs are deterministic: same `.sorry-db` → same SVG (no randomness in
layout). The renderer respects the scope paths from
`docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 3 exactly.

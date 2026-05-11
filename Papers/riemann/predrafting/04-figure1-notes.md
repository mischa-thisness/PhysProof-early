# Figure 1 Prototype — Riemann-pillar Subgraph

**Source:** session 447 / 2026-05-10. Pre-drafting task #4 for the
Riemann Hypothesis (spectral bridge) pillar paper.
**Inputs:** `.sorry-db` (240 dashboard nodes + 806 theorem records),
`.axiom-stratification.json` (3 RH-scope axioms: 1 L2 + 2 L4),
`.mathlib-contributions.json` (Track A campaign ledger),
`docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 4 scope paths.
**Renderer:** `scripts/render-figure1-riemann.py` (adapted from
`scripts/render-figure1-yang-mills.py`,
`scripts/render-figure1-bootstrap.py`,
`scripts/render-figure1-gup.py`, sessions 445-446).

---

## Subgraph stats

- **In-scope `.sorry-db` nodes (`PhysProof/Targets/RiemannHypothesis.lean`):** **1**
  (just `riemann_hypothesis`).
- **Transitive closure (in-house spectral dependencies via `blockedBy`):** **7**
  (`riemann_hypothesis` + `spectral_thm` + `stones_thm` + `unbounded_basic` +
  `spectral_measure` + `spectrum` + `adjoint`).
- **Synthetic nodes added for figure structure:** **20**:
    - 5 Berry-Keating internal pieces (`BerryKeatingOperator` structure,
      iter-15 property, the lone axiom, Path β projection surface,
      unconditional companion, spectral bridge).
    - 1 Hurwitz-ζ → Riemann-ζ Mathlib bridge node + 1 functional equation
      node (Loeffler-Stoll 2025).
    - 1 PNT external-formalisation reference node (PNT+ / strongpnt).
    - 6 Track A Mathlib upstream campaign nodes (residue-theorem suite +
      `spectral_theorem_bounded_self_adjoint`).
    - 2 L4 placeholder-axiom nodes (`MontgomeryPairCorrelationHolds`,
      `ConnesTraceFormulaHolds`).
    - 3 empirical anchor nodes (Gourdon 10^13, Odlyzko pair-correlation,
      GUE statistics).
- **Total figure nodes:** **27** across **16 module clusters**.
- **Cluster-to-cluster edges (manually authored from CHAPTER-PLAN §3):** **21**
  (flow / capstone / clay / track_a / placeholder / val).
- **Color distribution:**
  - **green (genuine):** **16** — the spectral-theory spine, Path β
    projections, the BK unconditional, the capstone, empirical anchors.
  - **yellow (axiom-discharged / L4 placeholder):** **4** — BK property
    (iter-15 typed), spectral bridge (conditional on the axiom),
    Montgomery + Connes placeholders.
  - **orange (Track A drafted Mathlib PRs):** **6** — the 5 residue-theorem
    suite entries + `spectral_theorem_bounded_self_adjoint`. All marked
    `drafted` per `.mathlib-contributions.json`; 0 actually filed against
    the v4.0.0 ≥ 3-PR exit criterion.
  - **red (CLAY-CLASS axiom):** **1** —
    `berry_keating_operator_existence_axiom`. The §1 "single red node"
    framing's exact referent.
  - **gray (permanent admission):** **0** — Riemann pillar carries no
    paper-§8 permanent admissions (those live in AWARENESS / In-Verse
    Elephant).

This matches the CHAPTER-PLAN §1's "~40-60 nodes" target loosely: the
strict `.sorry-db` closure is only 7, but the figure surfaces the
Berry-Keating internal structure (5 synthetic), the Track A campaign
(6 synthetic), and the L4 placeholders + empirical anchors (5
synthetic) to make the §3 narrative readable as a single image. The
true scope of formal content is small; the figure's job is to make
the **two-track** structure visible.

---

## Layout chosen — TWO-COLUMN, TWO-TRACK

**Primary file:** `Papers/riemann/predrafting/04-figure1-prototype.svg` (14 KB).

The figure is split into two **track-banner-labelled columns**:
- **TRACK B — IN-HOUSE RH STACK (PhysProof)** occupies the leftmost
  72% of the canvas, organised as a 6-row × 3-column grid.
- **TRACK A — MATHLIB UPSTREAM** occupies the rightmost 22%, a vertical
  two-cluster mini-stack with dashed-orange outlines (the visual
  language for "engineering-open, not in-house proof gap").

A dashed grey vertical divider sits between the two tracks. Both
banners run across the top of their respective regions.

**Row semantics (Track B, top → bottom):**

| Row | Label | Track B content |
|-----|-------|-----------------|
| 0 | Foundations | Unbounded operator core · Stone's theorem + semigroups · PNT (external) |
| 1 | Spectral theorem + PVM + ζ | Spectral theorem + measure · ζ specialisation + functional equation (Mathlib base) |
| 2 | Berry-Keating structure | `BerryKeatingOperator` structure · BK property (iter-15 typed) · Path β projection surface |
| 3 | **CLAY-CLASS axiom (lone red)** | `berry_keating_operator_existence_axiom` — centrally placed, distinctive red double-bordered box |
| 4 | Axiom-discharged + spectral bridge | BK unconditional (`berryKeatingConjecture_unconditional`) · spectral bridge (conditional RH) |
| 5 | Capstone + L4 + anchors | `riemann_hypothesis` capstone (blue-bordered) · Montgomery / Connes L4 placeholders · Empirical anchors (§9) |

**Track A column (right side):**
- Top half: 5-tile cluster "Residue theorem campaign (drafted)" — the
  named-residue-theory suite (Cauchy / singularities / residue formula /
  argument principle / Rouché).
- Bottom half: 1-tile cluster "`spectral_theorem_bounded_self_adjoint`
  (drafted)" — the second Mathlib campaign entry that feeds Track B's
  spectral theorem cluster.

**Edge semantics (5 distinct edge classes, all arrowheaded):**
- **flow** (grey-blue, solid): in-house Track B dependency flow.
- **capstone** (blue, thick): paths that close to the
  `riemann_hypothesis` capstone.
- **clay** (red, dashed): edges that touch the Berry-Keating axiom —
  axiom-discharge connections, the BK property → axiom equivalence.
- **track_a** (orange, dashed): Track A → Track B cross-track
  dependencies (residue theorem feeds ζ specialisation;
  `spectral_theorem_bounded` feeds the in-house spectral theorem
  cluster).
- **placeholder** (mustard-dotted): L4 placeholders feeding the
  capstone context.
- **val** (blue, thin): capstone → empirical anchors.

---

## Alternative layout — RADIAL (rejected as less legible)

**File:** `Papers/riemann/predrafting/04-figure1-alt-radial.svg` (13 KB).

Tried a radial layout with the Berry-Keating axiom at the center,
Track B nodes around the left semicircle, Track A on the right. The
visual is striking — the axiom as the structural focal point. But the
legibility numbers are worse:

| Metric | Two-column (primary) | Radial (alt) |
|---|---|---|
| Avg cluster box | 198 × 107 logical | 185 × 72 logical |
| Per-node tile diameter (min) | ~13.5 logical (4.8 pt print) | ~4.1 logical (1.5 pt print) |
| Track B vs Track A separation | **explicit vertical divider + dual banners** | implicit (left vs right halves) |
| Row-by-row foundation→capstone narrative | **direct, top-to-bottom** | clockwise (forces reader to follow an arc) |
| Reproduces CHAPTER-PLAN §3 two-track | **literally** | conceptually |

The radial layout's central-axiom focal point is dramatic but loses
the foundation-up reading the §3 narrative needs. **Two-column wins.**

---

## Legibility at journal-page scale (6 in × 5 in)

**Primary figure verdict: LEGIBLE.**

Evidence (computed against `viewBox="0 0 1200 1080"` rendered at
6 in × 5 in):

| Element | Logical size | Print size | Verdict |
|---|---|---|---|
| Cluster box (avg, Track B) | 198 × 107 | 0.99 in × 0.49 in | ample |
| Cluster box (Track A) | 194 × 137 | 0.97 in × 0.64 in | slightly taller (intentional) |
| Track banners | 11 px | ~8 pt | readable |
| Cluster title (Track B) | 10.5 px | ~7.5 pt | readable |
| Cluster title (capstone) | 12 px | ~8.5 pt | distinct |
| Cluster title (CLAY axiom) | 11.5 px | ~8.2 pt | distinct |
| Per-node tile (Track B typ.) | ~15 logical | ~5.4 pt | visible, distinguishable color |
| Per-node tile (CLAY axiom) | 15 logical (boosted) | ~5.4 pt | visible |
| Per-node tile (capstone) | 19.4 logical (boosted) | ~7 pt | prominent |
| Track A tile (residue PRs) | 13.5 logical | ~4.8 pt | visible |
| Cross-cluster edges | 1.1–1.8 stroke | thin but visible | follows edge kind |
| CLAY axiom box stroke | 2.4 px | ~1.7 pt | prominently distinct |
| Track A box stroke | 1.4 px dashed | thin dashed | clearly secondary |

The 16-cluster decomposition is **the right unit of abstraction** for
§1: a reader scanning the figure picks up:

1. **TWO TRACKS** are visible immediately — left banner + right banner
   + dashed divider make this unambiguous.
2. The lone red box in the middle row of Track B is THE Clay-class
   axiom (`berry_keating_operator_existence_axiom`). It sits below the
   Berry-Keating structure row and above the axiom-discharged
   theorems — the §6.7 / §8 structural-typing story is geometrically
   visible (BK structure → BK property → axiom → unconditional + bridge).
3. The Track A column on the right is structurally yellow (5 orange
   tiles + 1 orange tile, both clusters with dashed orange borders) —
   the §10.5 framing's "engineering-open, not mathematics-open" reads
   at a glance.
4. The capstone (blue-bordered, bottom-center of Track B) is the
   single conditional theorem this paper produces. The L4 placeholders
   sit to its left, the empirical anchors to its right.

A reader who has read the YM / Bootstrap / GUP figures will recognise
the visual language (clustered boxes, color tiles for verdict, row
labels in the gutter) and immediately see what is **new** here: the
two-track split.

---

## Color taxonomy alignment with prior pillars

| Color | Meaning | YM (109 nodes) | Bootstrap (31) | GUP (~19) | Riemann (27) |
|---|---|---|---|---|---|
| green | genuine | 97 | 30 | majority | **16** |
| yellow | axiom-discharged / L4 placeholder | 10 | 0 | 4 | **4** |
| orange | open / ready / Track A drafted | 1 | 0 | 3 | **6** |
| red | Clay-class axiom | 1 | 0 | 1 (inherited) | **1** |
| gray | permanent admission | 0 | 1 | 0 | **0** |

**The 6 orange nodes are the Riemann-pillar signature.** No prior
pillar's Figure 1 has had Track A representation; the Riemann figure
introduces it. The §10.5 chapter section is the paper's most
distinctive structural contribution, and the figure shows it.

---

## Recommendations for paper §1

1. **Caption the figure as:** *"Riemann-pillar dependency subgraph
   (1 in-scope `.sorry-db` node + 6 closure dependencies + 20 synthetic
   nodes surfacing Berry-Keating internal structure, the Mathlib
   upstream campaign, L4 placeholders, and empirical anchors; 16 module
   clusters total). The figure is split into TWO TRACKS by a vertical
   divider. Track B (left, 72%) is the in-house RH stack —
   foundation-up from unbounded-operator infrastructure through PVMs,
   Stone's theorem, Hurwitz-ζ specialisation, and the iter-15
   Berry-Keating typing upgrade, to the `riemann_hypothesis` capstone
   (conditional theorem). Track A (right, 22%) is the Mathlib upstream
   residue-theorem campaign — dashed orange to signal `drafted, 0 PRs
   filed`. The lone red box at the centre of Track B is
   `berry_keating_operator_existence_axiom`, the conjecture this paper
   does not attempt to discharge. The Berry-Keating axiom is shown as
   a discrete node for figure clarity; it lives inline in
   `PhysProof/Targets/RiemannHypothesis.lean:365`."*

2. **§1 paragraph 2 should explicitly name the two tracks:**
   *"Figure 1 shows the Riemann subgraph in two tracks. Track B
   (left) is the in-house RH stack: 7 dashboard nodes plus 13 synthetic
   pieces capturing Berry-Keating internal structure. Track A (right) is
   the Mathlib upstream residue-theorem campaign — 6 drafted PRs (0
   filed) named in `.mathlib-contributions.json` and tracked by
   `scripts/mathlib-contribution-tracker.py`. The two tracks are
   different in kind: Track B is **mathematics**, Track A is
   **engineering**. The paper distinguishes them throughout."*

3. **§1 paragraph 3 leans on the lone red node:**
   *"The single red node in the figure is
   `berry_keating_operator_existence_axiom`. It sits at row 3 of Track
   B, below the iter-15 typed `BerryKeatingOperatorExistenceProperty`
   and above the axiom-discharged `berryKeatingConjecture_unconditional`
   and the conditional `spectralBridge`. This is the Hilbert-Polya
   conjecture; PhysProof states it, types it, and lets nine projection
   theorems (the Path β surface, green box at row 2 right) consume it
   structurally — but does not claim to construct it. The retirement
   plan in §8 names target files but does not estimate a timeline."*

4. **For the LaTeX version,** regenerate at 600×540 viewBox with
   identical proportions but bump cluster titles to 8.5 pt, row
   labels to 7 pt, and consider increasing track-banner letter-spacing
   slightly for emphasis. Current 1200×1080 is the working canvas;
   print viewBox tuned at typesetting time.

5. **Arrow heads are present on all directional edges.** The
   foundation-up reading is enforced by the arrowheads; the red dashed
   clay-edges from the axiom box make the §6.7 / §8 structural-typing
   transformation visually traceable.

6. **The dashed vertical divider between Tracks B and A is
   load-bearing.** Without it, the right-column orange cluster looks
   like just another part of the in-house graph. With it, the §10.5
   framing reads at a glance.

---

## Open questions for §1 framing

1. **Does the Track A column survive into the LaTeX figure?** The §10.5
   treatment is one of the paper's most distinctive structural
   contributions; the figure should preserve its visual prominence.
   Recommendation: **keep the two-column layout** for the LaTeX cut.

2. **Is the dashed divider too subtle?** At print scale the 0.8 px
   stroke at 6,4 dasharray is faint. Recommend bumping to 1.2 px and
   widening the dashes for the LaTeX cut.

3. **Should the lone red node be larger?** Currently boosted to r=15
   (~5.4 pt diameter print). The capstone is r=19.4 (~7 pt). For
   §1's "single red node" framing we may want the axiom node to be
   the most visually striking element — consider boosting to r=22
   and the capstone to r=20 to give the axiom a slight visual
   primacy. (Counterargument: the capstone is the figure's bottom-line
   target; the axiom is the figure's bottom-line *open*.)

4. **Is "Path β projections (downstream surface)" prominent enough as
   a single green tile?** The 9 projection theorems are the
   structurally-typed consumer surface — §6.7's set-piece. Consider
   exploding this cluster into 9 sub-tiles for the LaTeX version,
   matching the chapter plan's enumeration. (At 9 sub-tiles, each
   would be ~7 logical = ~2.5 pt — borderline. A 3×3 tile grid at
   ~12 logical per tile is feasible.)

5. **Does the figure benefit from an appendix per-node version?**
   The 7-node closure plus the inline Berry-Keating internal structure
   could be drawn at literal per-theorem granularity in ~25-30 nodes
   — a one-page appendix figure. Decision deferred to drafting time.

6. **Should empirical anchors be in Figure 1, or moved to §9?** They
   sit at the bottom-right of Track B as 3 green tiles. The §9 framing
   is structurally distinct from §3's graph framing, but the YM,
   Bootstrap, and GUP figures all include validation anchors at the
   bottom. Consistency argues to keep them; the §1 caption already
   names them.

---

## Output files

- **Primary SVG:** `Papers/riemann/predrafting/04-figure1-prototype.svg`
  (14 KB, two-column two-track layout — RECOMMENDED).
- **Alternative SVG:** `Papers/riemann/predrafting/04-figure1-alt-radial.svg`
  (13 KB, radial layout — rejected as less legible).
- **Renderer:** `scripts/render-figure1-riemann.py` (renders both
  layouts).

## Reproducibility recipe

```bash
python3 scripts/render-figure1-riemann.py
# Reads: /home/mischa/projects/PhysProof/.sorry-db
#        /home/mischa/projects/PhysProof/.axiom-stratification.json
#        /home/mischa/projects/PhysProof/.mathlib-contributions.json
# Writes:
#   Papers/riemann/predrafting/04-figure1-prototype.svg
#   Papers/riemann/predrafting/04-figure1-alt-radial.svg
```

Inputs are deterministic: same `.sorry-db` /
`.axiom-stratification.json` / `.mathlib-contributions.json` →
same SVGs (no randomness in layout). The renderer respects the
scope path from `docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 4
exactly (`PhysProof/Targets/RiemannHypothesis.lean`).

The synthetic node set is hard-coded in the renderer per
CHAPTER-PLAN §3's 10-step Track B / Track A decomposition. When the
chapter plan adds or removes structural pieces, update the
synthetic-node block and the `CLUSTER_GRID` / `MANUAL_EDGES`
mappings accordingly.

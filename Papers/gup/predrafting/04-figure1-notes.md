# Figure 1 Prototype — GUP-pillar Subgraph

**Source:** session 447 / 2026-05-10. Pre-drafting task #4 for the Grand
Unified Proof pillar paper.
**Inputs:** `.sorry-db` (240 dashboard nodes; 8 in GUP scope),
`.axiom-stratification.json` (10 GUP-scope axioms = 6 L3 + 4 L4),
`docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 2 scope,
`Papers/gup/CHAPTER-PLAN.md` §§3, §7 framing.
**Renderer:** `scripts/render-figure1-gup.py` (adapted from
`scripts/render-figure1-yang-mills.py` session 445 and
`scripts/render-figure1-bootstrap.py` session 446).

---

## Subgraph stats

- **In-scope sorry-db nodes:** **8** — `sm_gauge_group`, `gut_anomaly`,
  `gut_georgi_glashow`, `gut_pati_salam`, `gut_spin10`,
  `gut_symmetry_breaking`, `gut_coupling`, `grand_unification`.
  All status=done.
- **Figure nodes after synthesis:** **19** across 16 clusters:
  - 8 sorry-db in-scope
  - 1 synthetic upstream YM Clay axiom (inherited via mass-gap universality)
  - 3 synthetic named-open infrastructure blockers per chapter plan §7
    (Higgs / β-functions / noSmallSubgroups) — these don't yet exist
    as sorry-db nodes because the corresponding files are skeletal;
    rendered as orange to surface the partially-blocked story
  - 4 synthetic L4 placeholder axioms per `.axiom-stratification.json`
    (Elitzur, FMS, Pati-Salam spin iso, Bekenstein verification) —
    rendered as yellow
  - 3 synthetic empirical-anchor nodes per chapter plan §9 (proton
    lifetime / weak mixing / asymptotic freedom)
- **Edges drawn:** 20 (manually authored to communicate the fan
  structure; not all per-node `blockedBy` edges are rendered — only
  the cluster-cluster summaries that carry meaning at this resolution)
- **Color distribution** (per-tile counts):
  - **green (genuine):** **10** (8 in-scope closed + capstone tile
    inherits closure + 3 validation anchors − 2 because two in-scope
    nodes are non-green)
  - **yellow (L4 placeholder axiom):** **5** (Spin(10) is
    axiom-discharged majority; 4 L4 placeholders)
  - **orange (named-open infrastructure):** **3** (Higgs, β-funcs, NSS)
  - **red (inherited Clay axiom):** **1**

**The 10 green / 5 yellow / 3 orange / 1 red distribution is the §1
thesis verbatim:** GUP has 8 closed sorry-db nodes, 5 admitted
weakening axioms (L4 + Spin(10) baez-huerta-commutative), 3 named-open
infrastructure pieces with retirement plans, and 1 inherited Clay
axiom. **Partially blocked, not shaped.** The figure shows this
visually without prose.

---

## Layouts tried

### Layout 1 — Horizontal lateral fan (SELECTED, MAIN)

Five-column horizontal layout, left → right, viewBox 1200×900:

| Column | Content |
|---|---|
| A (x≈220) | `SM gauge group (root)` (top), `Upstream YM Clay axiom` (bottom — dashed red) |
| B (x≈460) | Three lateral branches stacked: `SU(5)`, `Pati-Salam`, `Spin(10)` |
| C (x≈680) | Three per-branch closures (anomaly / symmetry breaking / coupling) |
| D (x≈900) | Right rail — 3 named-open blockers (orange) stacked above 4 L4 placeholders (yellow) |
| E (x≈1085) | `CAPSTONE: grand_unification` (top, blue-outlined wide box) above `Empirical anchors §9` |

Each cluster is a rounded-rectangle with a 10 pt italicized title and one
or more colored tile-circles inside. Inter-cluster edges are quadratic
Bezier arcs with distinct color/dash style per kind:
fan (blue solid) · capstone (blue thick) · clay (red dashed) ·
block (orange dashed) · placeholder (yellow dashed) ·
closure (green) · val (blue thin).

### Layout 2 — Vertical 4-row (ALT, kept for comparison)

Same 19 nodes / 16 clusters but arranged top-down:

| Row | Content |
|---|---|
| 0 (top) | Upstream Clay + 3 named-open blockers |
| 1 | Root + 3 branches + capstone (right-anchored) |
| 2 | Per-branch closures + 4 L4 placeholders |
| 3 (bottom) | 3 empirical anchors |

Same color/dash conventions; only positions differ. File:
`Papers/gup/predrafting/04-figure1-alt-vertical.svg`.

---

## Legibility verdict — main layout wins on the spec criterion

**Verdict: MAIN (horizontal lateral fan) is the production-quality layout.**

Both layouts are legible at journal-page scale. Average cluster box on
the main is **203 × 96 logical = 1.02 × 0.53 in at 6 × 5 in print**,
with 10 pt titles (printed at ~7–8 pt nominal) and 13 pt capstone tile
circle. The vertical alt has similar absolute legibility.

The **selection criterion** is the chapter plan §3 framing requirement:

> *"the pillar's laterally-branched (not lattice-up) structure should
> be visible in the layout"*

| Criterion | Horizontal main | Vertical alt |
|---|---|---|
| Lateral fan reads at a glance | **YES** — three branches stacked vertically with explicit fan-out from SM root → branches → capstone | Weak — fan reads as "row of three branches with capstone tucked to the right" |
| Capstone visually focal | **YES** — right-anchored, blue-outlined wide box, eye lands there from L→R reading | Right-end of middle row, less commanding |
| Partial-blocker story | Visible — orange/yellow stacked in right rail D, doesn't disrupt main path | Stronger — top row explicitly labels "the 3 blockers" |
| Upstream YM dependency | Clearly secondary — dashed red lower-left, arcs into capstone | More prominent (top-left), could over-weight Clay axiom narrative |
| Edge clutter | Moderate — closure→capstone edges parallel, blockers fan into closures | Higher — top-row blockers descend into row 2 closures crossing row 1 branches |
| Reader-eye sweep direction | L→R, intuitive for narrative reading | T→B, more like a build-stack |

**The horizontal lateral fan wins on three of the most load-bearing
criteria** (lateral fan visibility, capstone prominence, edge clarity).
The vertical alt wins on partial-blocker prominence; we accept that
loss because §1 prose already names the partial-blocker story
explicitly and the orange/yellow right-rail still reads clearly.

---

## Comparison with sibling pillar figures

| Pillar | Nodes | Greens | Yellows | Oranges | Reds | Grays | Layout |
|---|---|---|---|---|---|---|---|
| Yang-Mills (s445) | 109 | 97 | 10 | 1 | 1 | 0 | 6-row hierarchical |
| Bootstrap (s446) | 31 | 30 | 0 | 0 | 0 | 1 | 6-row hierarchical (capstone-centred) |
| **GUP (s447)** | **19** | **10** | **5** | **3** | **1** | 0 | **5-column horizontal** |

**Why GUP gets a different layout.** YM and Bootstrap are *vertically
stacked builds* (lattice → spectral → headline; substrate → capstone →
boundary). GUP is a *lateral fan* (root → three parallel branches →
unified capstone). The shape difference is content, not coincidence;
the figure honors it.

**Why GUP's mix is the most heterogeneous.** GUP is the only one of
the three with red + orange + yellow co-occurring on a small node
count. This is the visual signature of *partially blocked*: each
weakening kind contributes, none dominates. YM has 97/109 green
(shaped); Bootstrap has 30/31 green (closed); GUP has 10/19 green
(partial — half the figure is non-green). The §1 thesis "GUP is
partially blocked, not shaped" lands in one image.

---

## Recommendations for paper §1

1. **Caption the figure:** *"GUP-pillar dependency subgraph (8
   in-scope sorry-db nodes, 16 clusters, lateral-fan layout). Three
   GUT branches (SU(5) Georgi-Glashow, Pati-Salam, Spin(10)
   Baez-Huerta) fan out from the Standard-Model gauge group and
   converge on `grand_unification` (right, blue-outlined). Three
   named-open infrastructure blockers (Higgs / β-functions /
   noSmallSubgroups) and four L4 placeholder axioms occupy the right
   rail — visible as the pillar's partial-blocker boundary. The
   upstream Yang-Mills Clay axiom (lower-left, dashed red) is
   inherited via the mass-gap universality discharge."*

2. **§1 paragraph 2 should name the visual signature.** *"Figure 1
   shows the GUP subgraph. **Half the figure is non-green** — orange
   (3 named-open infrastructure blockers), yellow (4 L4 placeholder
   axioms + the Spin(10) algebraic axiom), red (1 inherited Clay
   axiom). This is the §1 thesis verbatim: GUP is partially blocked,
   not shaped."*

3. **§1 paragraph 3 (the fan) can lean on the layout.** *"The lateral
   fan structure visible in Figure 1 is content, not decoration. GUP's
   open questions are plural by construction (§8): the SM gauge group
   embeds into multiple candidate unifying groups, and each branch's
   closure (anomaly cancellation, symmetry breaking, coupling
   unification) progresses independently. The figure makes this
   plurality kernel-checkable."*

4. **For the LaTeX version**, regenerate at 600×450 viewBox with
   identical proportions but bump cluster-title font to ~9 pt.
   Current 1200×900 is the working canvas; print viewBox tuned at
   typesetting time.

5. **The dashed-red Clay-axiom edge** is the load-bearing pedagogical
   device. It tells the reader "GUP inherits an open Yang-Mills
   problem" before §6's prose makes the same point.

---

## Open questions for §1 framing

1. **Does the 19-node figure-count survive §1 prose, or do we say
   "8 in-scope + 11 synthetic"?** Recommend the latter — the synthetic
   nodes (Clay, blockers, placeholders, anchors) are real graph
   participants but not sorry-db nodes; honest framing distinguishes
   them.

2. **The Spin(10) tile is yellow because of one axiom-discharged
   theorem (`baez_huerta_commutative`).** §6.4 of the chapter plan
   discusses this — the §1 caption should acknowledge that "Spin(10)"
   reads yellow not because Spin(10) is broken but because its
   capstone is L4-axiom-discharged. Consider a footnote in the caption.

3. **Should the closures column (anomaly / symbreak / coupling) be
   separate from branches at all?** They're per-branch progress
   theorems, not parallel building blocks. The two-column branch +
   closure split visualizes "what's proved inside each branch" but
   could be collapsed to per-branch annotations. Decision: **keep
   separate** — the four-column structure better matches the §3
   six-subsection decomposition.

4. **Empirical anchors §9 placement.** Currently below capstone in
   column E. Alternative: stretch across the bottom row (like the alt
   vertical layout does). Decision: **keep as right-column** — they
   are downstream of the capstone, not a parallel concern.

5. **The 3 named-open infrastructure blockers don't exist as sorry-db
   nodes today.** This is honest (they're skeletal files, not open
   sorrys). But a reviewer might ask "why aren't these sorrys?" The
   §7.B retirement plans address this. Consider adding a footnote in
   the §1 caption: *"Named-open infrastructure blockers are
   chapter-plan §7.B items; they will graduate to sorry-db nodes when
   the corresponding theorems are stated."*

---

## Output files

- **MAIN SVG:** `Papers/gup/predrafting/04-figure1-prototype.svg`
  (horizontal lateral fan, 14.5 KB)
- **ALT SVG:** `Papers/gup/predrafting/04-figure1-alt-vertical.svg`
  (vertical 4-row layout, 14.3 KB, kept for comparison)
- **Renderer (production):** `scripts/render-figure1-gup.py` — single
  script produces both via `layout_horizontal()` and
  `layout_vertical()`. Adapted from sibling YM / Bootstrap renderers.

## Reproducibility recipe

```bash
python3 scripts/render-figure1-gup.py
# Reads:  /home/mischa/projects/PhysProof/.sorry-db
#         /home/mischa/projects/PhysProof/.axiom-stratification.json
# Writes: Papers/gup/predrafting/04-figure1-prototype.svg
#         Papers/gup/predrafting/04-figure1-alt-vertical.svg
```

Inputs are deterministic — same `.sorry-db` + same
`.axiom-stratification.json` → same SVG (no randomness in layout).
The renderer respects the scope paths from
`docs/PILLAR-COMPLETION-CRITERIA.md` § Pillar 2 exactly.

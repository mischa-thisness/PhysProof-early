# M1 route options: the missing theorem is false

Date: 2026-10-12. Author: Claude (Opus 5.5), the "M1 route options" thread of the PhysProof Claude project, working read-only on legion-cachy against main `b6bd625ff`. Eleven Opus 5.5 subagents ran in one workflow (`wf_478af1bd-4cb`): a truth check, a Lean degeneracy probe, four route drafters, one adversarial reviewer per route and a completeness critic. I re-ran the Lean probe and checked the counterexample with my own code. This is a study for Mischa's decision. It authorizes no unit, records nothing in `.roads.json` or `.proposals.json`, and changes no source file.

## The answer in one paragraph

M1's last open unit, U4b-iii, needs a theorem that is false. To instantiate `WilsonLoopExpectation` from the constructed Wilson measure on the side-4 torus, every rectangle `W(I,J)` has to be strictly positive for every β > 0. The 5×5 rectangle, which wraps the torus once in both directions, is negative: `W(5,5) = −β⁷/65536 + O(β⁹)`, and heat-bath simulations of exactly the tree's action find it negative at β = 1.5 to 2.0. This is a hand-checkable exact computation confirmed by four independent numerical methods, not a kernel-checked proof. Separately, the unit's verify clause can be met today by a vacuous instance (μ = ν makes every "rectangle" backtrack to W ≡ 1), which is kernel-checked. So U4b-iii cannot be discharged honestly on this carrier by any amount of proof work. The decision is how to retire or retarget it. My recommendation is **reflect**: retire U4b-iii and record M1 at the scope actually proved, and open a separate reflection-positivity road for Codex after its limit resets on Oct 18.

## 1. What is proved today (live tree)

- The Wilson–Gibbs measure is constructed with Z > 0 and normalization proved, for any N and any finite edge set: `WilsonGibbs.wilsonGibbs_isProbability` (`WilsonGibbsMeasure.lean:206`), `partitionZ_pos` (`:94`).
- The constructed loop function: `LatticeRectangle.wilsonW` (`RectangleExpectation.lean:186`), with `|W| ≤ 1` (`:193`), `W(1,1)` equal to the plaquette expectation (`:205`) and `W(0,0) = 1` (`:223`).
- Every unit plaquette is strictly positive at β > 0 for the full SU(2), d = 4, side-4 torus action: `WilsonTorusSymmetry.four_plaqExpectation_pos` (`WilsonTorusSymmetry.lean:316`, session 953). It rests on the aggregate sign `WilsonFullPlaquetteSign.fullPlaquetteReading_pos` (`:139`) and the torus symmetry `plaqExpectation_torus_eq` (`:269`). Codex's direction audit predates both, so its "recommended bounded return" is already done.
- Singleton-action positivity, `PlaquettePositivity.plaqExpectation_pos` (`:103`), and the Haar-point zero, `RectangleHaarPoint.wilsonW_haar_zero` (`:214`).
- Not in the tree: any rectangle beyond 1×1 for the full action, any positivity for SU(N ≥ 3), and any instance of `WilsonLoopExpectation`.

## 2. The missing theorem, stated precisely

U4b-iii's verify clause asks for a `WilsonLoopExpectation` (`LatticeGaugeTheory.lean:716`) whose `expectation` is `wilsonW` at a concrete lattice, with `expectation_pos : ∀ I J, 0 < expectation I J` proved and β > 0 visible in the type. On the full side-4 torus that is exactly

```lean
def M1MissingTheorem : Prop :=
  ∀ (β : ℝ), 0 < β → ∀ (x : Site 4 4) (μ ν : Fin 4), μ ≠ ν →
    ∀ I J : ℕ, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J
```

A scratch probe kernel-checks that this is a well-typed Prop and that it yields the instance (`expectation := wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1`, the other two fields from `abs_wilsonW_le_one`). `∀ I J` includes rectangles that wrap the side-4 torus in one or both directions.

The parts that are easy are now kernel-checked in scratch (`degen_rect.lean`, 134 lines, axioms only `propext`, `Classical.choice`, `Quot.sound`; I re-ran it, 6.8 s):
- `wilsonW_I_zero`, `wilsonW_zero_J`: the rows I = 0 and J = 0 are exactly 1 for every μ, ν, action and β.
- `wilsonW_one_one_pos`: `0 < W(1,1)` for every μ ≠ ν at β > 0, in both orientations of the square.

The open content was therefore every I, J ≥ 1 other than (1,1).

## 3. Finding: the missing theorem is false (evidence grade)

**The counterexample.** Take x = 0, μ = 0, ν = 1, I = J = 5 on the SU(2), d = 4, side-4 torus with the full action.
- Centre parity (the mechanism of `RectangleHaarPoint.lean:201`) kills every order below β⁷. The loop traverses 12 links an odd number of times, and the smallest set of plaquettes with that mod-2 boundary is the 7-plaquette cross (row 0 ∪ column 0 of the loop's plane). It is unique, and every filling has odd size, so the β⁸ term also vanishes.
- The β⁷ coefficient is the Haar integral `E[(1/2) tr H_loop · ∏_{p∈cross} (1/2) tr U_p]`. Eight gluing steps reduce it to `2⁻¹⁶ · E[tr g · tr g³] = −2⁻¹⁶`, because `tr g³ = χ_{3/2} − χ_{1/2}` for SU(2).
- So `W(5,5) = −β⁷/65536 + O(β⁹)`, which is negative on some interval (0, β₀).
- Geometric reason: in the cover the loop bounds a 5×5 square. On the 4×4 torus plane, subtracting the whole plane once leaves the cross with multiplicity 3 on the corner plaquette, and a triple winding has coefficient −1 in the fundamental representation.
- All base points and planes give the same value by the torus symmetries (`WilsonTorusSymmetry.lean:219`), so no μ ≠ ν instance exists on this carrier.

**Independent checks (none is a Lean proof):**

| Check | Who | Result |
|---|---|---|
| Exact SU(2) gluing engine, each rule checked numerically | truth agent | coefficient −1/65536 |
| Hand derivation of the same coefficient | route drafter "expand", working separately | −1/65536 |
| Brute-force Haar Monte Carlo over all 20 links, no gluing (1.6·10⁷ samples) | truth agent | −0.00186 ± 0.00013 vs exact −0.00195 (unscaled traces) |
| My own Haar Monte Carlo, written from the tree's definitions (4·10⁶ samples) | orchestrator | −1.52·10⁻⁵ ± 0.20·10⁻⁵ vs −1.53·10⁻⁵ (z = −7.8); control (3,3) positive at z = +8.7 |
| Kennedy–Pendleton heat bath, 4⁴ torus, the tree's action, 3 × 40,000 sweeps per β | truth agent | W(5,5) = −1.71·10⁻⁴ ± 0.39 (β = 1.5), −5.32·10⁻⁴ ± 0.38 (1.75), −1.417·10⁻³ ± 0.037 (2.0); positive by β = 2.5 |
| My own heat bath (separate code, 4 runs × 20,000 sweeps) | orchestrator | W(5,5) = −4.40·10⁻⁴ ± 0.79 (β = 1.75), −1.384·10⁻³ ± 0.10 and −1.385·10⁻³ ± 0.09 (β = 2.0, two seeds); +4.08·10⁻² at β = 3.0 |

The leading-order prediction −β⁷/65536 gives −2.6·10⁻⁴, −7.7·10⁻⁴ and −1.95·10⁻³ at β = 1.5, 1.75, 2.0, consistent in sign and size with the simulations. The heat bath also checks the code: W(1,1) = 0.5016 at β = 2.0, the known SU(2) plaquette value.

**Grade.** Evidence grade, not kernel grade. The only kernel-checked link is the trivial implication "W(5,5) < 0 for small β → ¬M1MissingTheorem". Making the negative result kernel-grade is route "kernel" below.

**Two further findings, both independent of the counterexample:**
- *The verify clause is gameable (kernel-checked).* `wilsonW_self : wilsonW P β x μ μ I J = 1` holds for every action and β, because the μ = ν "rectangle" backtracks. The resulting `WilsonLoopExpectation` instance meets U4b-iii's clause word for word, with an unused 0 < β binder. Any restated clause must require μ ≠ ν, real content for I, J ≥ 1, and actual use of β > 0.
- *The interface is infinite-volume.* `stringTension` (`LatticeGaugeTheory.lean:701`) is a limit of `creutzRatio W n n` as n → ∞ (`:683`). On a side-4 torus, W(n,n) for n > 4 is a wrapped loop with no area-law meaning, and here it can be 0 or negative. `WilsonLoopExpectation` has no β, no L and no code consumer (rg finds only docstrings). A fixed finite torus is the wrong carrier for it.

**Where positivity holds, as far as is known:**

| Region (μ ≠ ν, β > 0) | Status |
|---|---|
| I = 0 or J = 0 | W = 1, kernel-checked in scratch |
| (1,1) | strictly positive, from the tree plus a short scratch bridge |
| 1 ≤ I, J ≤ 4 | expected strictly positive: reflection positivity gives W ≥ 0, the leading strong-coupling terms are all positive, and the heat bath is positive wherever it resolves; strict positivity for all β is unproved |
| one extent ≤ 4, the other > 4 | W ≥ 0 by reflection positivity (literature, not in the tree); strictness open, and some leading coefficients vanish exactly |
| both extents > 4 | **false in general**: (5,5) < 0; other cases mixed or unknown |

Reflection positivity is not in the tree. The references are Osterwalder and Seiler, Ann. Phys. 110 (1978) 440, for link reflections; Menotti and Pelissetto, Commun. Math. Phys. 113 (1987) 369, for site reflections; and Bachas, Phys. Rev. D 33 (1986) 2723, for its use on rectangular loops. Volumes and years were confirmed through citing works; page ranges are from memory.

## 4. The routes

All five routes share one fact: no route reaches M1MissingTheorem, because it is false. They differ in what replaces it. Sizes use the M2 road's measured pace, 14 modules and about 5,700–5,900 lines over sessions 939–944, so roughly 850–950 lines per session. Every route that writes Lean also waits on two gates: the direction audit's pause ("Further proof writing remains paused until the existing publication queue catches up"), and a registry path claim.

### close: retire U4b-iii and record M1 at its proven scope

- **What it does.** U4b-iii is marked superseded, citing the (5,5) refutation (labelled evidence grade) and the kernel-checked gameable clause. M1's `target_claim` stays verbatim, with a dated scope note beside it. Proved: the measure, Z > 0, |W| ≤ 1 for any N and finite E; the I = 0 and J = 0 rows; W(1,1) > 0 for μ ≠ ν (SU(2), d = 4, L = 4, full action); singleton-action plaquette positivity. Not proved: any larger rectangle, any instance, SU(N ≥ 3). The unmet clauses of U4 ("has a constructed instance") and U4b-ii (met only at 1×1 with a singleton action) are annotated, and the comment at `LatticeGaugeTheory.lean:731-733`, which still promises a U4b instance, is amended to cite the finding.
- **Lean.** One audit module of about 100–150 lines, already green in scratch: `forwardLeg_add`, `loopHolonomy_reverseWalk`, `wilsonW_self`, `wilsonW_I_zero`, `wilsonW_zero_J`, `wilsonW_one_one_pos`. The degenerate instance appears only as an unnamed `example`. A named `def` would itself satisfy U4's recorded clause and become a closure hazard.
- **Honesty risk.** It proves no new sign theorem. It is closure by scope note unless the note, the U4, U4b-ii and U4b-iii annotations and the docstring amendment all land in the same integrator edit. `scripts/road.py` has no supersede command; the road status is a hand edit, and `road.py list` will show 7 of 8 units landed.
- **Size.** About half a session. An optional separate unit, G1, would extend unit-plaquette positivity to SU(N ≥ 2) on any periodic torus with L ≥ 2 (about 220–370 lines, one session), so that "SU(N)" in the claim becomes true for plaquettes.
- **Governance.** Level 3: it changes the scope of a road Mischa approved. The integrator records it.

### reflect: close, plus a separate reflection-positivity road (recommended)

- **What it adds.** Everything in close, plus a new road (not M1's retarget) that builds Osterwalder–Seiler reflection positivity for the tree's actual `wilsonGibbs` measure, which the tree has never had. Today its OS and transfer positivity rests on the axiom `transferMatrix_spectral_square_root_exists` (`TransferMatrix.lean:582`) and the degenerate witness `trivialOSKernelDecomposition` (`:1016`).
- **End statements** (typechecked as Props in scratch, nothing proved):
  - `W(1,1)^(I·J) ≤ W(I,J)`, hence `0 < W(I,J)` on a box;
  - `0 ≤ W(I,J)` whenever the extent in the reflected direction is ≤ 4, with any other extent.
- **Stage A, site reflections.** Strict positivity on {0,1,2,4}², and W ≥ 0 when one extent is even and ≤ 4, for every real β. About 1,000–1,500 lines, roughly 1.5–3 sessions. Well anchored: `reflectConfig` follows `WilsonTorusSymmetry.lean` (434 lines, one session), the Fubini split follows `WilsonBlockResampling.lean` (497 lines), and the loop bookkeeping follows `RectangleHaarPoint.lean` (641 lines).
- **Stage B, link reflections.** Adds extents 1 and 3, so the strict box becomes I, J ≤ 4. About 450–800+ lines with no anchor in the tree. Mathlib has no positive-definite-kernel or Schur-product support for the exp-series step; axial gauge fixing via `integral_siteGauge` (`WilsonTorusGaugeMeasure.lean:102`) is an alternative. This is the riskiest part.
- **Honesty risk.** It is a restricted-range replacement theorem: strict only on a box, ≥ 0 on strips, nothing where both extents exceed 4. The ≥ 0 strip theorem must never be fed into a `0 ≤` field of `WilsonLoopExpectation`; that was option (c) of the expired proposal, which was rejected. (3,3) is the fragile cell: its strictness for all β needs Stage B.
- **Value.** The most Yang–Mills value of any route: it is the first genuine OS-positivity ingredient for the actual measure. That value grows if site RP is stated for general even L rather than pinned to 4⁴.
- **Cost to you.** Close now (half a session of Claude). The road itself goes to Codex's quota after Oct 18, and can be named in the Codex prompt the sibling thread is writing, with a stop rule after Stage A.

### restate: keep M1 open, retargeted to a finite box (level 3)

- **What it does.** `WilsonLoopExpectation` is re-documented as the infinite-volume interface (fields unchanged), and M1's open unit becomes the strict target `∀ β > 0, x, μ ≠ ν, I < 4, J < 4: 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J`, with L = 4 pinned in the type.
- **Honesty risk.** It replaces M1's approved consumer ("WilsonLoopExpectation instantiated, fields proved"), and the proposal must say so. The target stays open and unpriced: the I, J < 4 box contains extent 3, so it depends on reflect's riskiest Stage B. The independent critic judged it to be reflect's governance without reflect's mathematics.
- **Size.** 150–250 lines for the restatement; the follow-on proof is research-grade and unpriced.

### kernel: make the refutation kernel-grade first

- **What it does.** Proves `∃ β₀ > 0, ∀ β ∈ (0, β₀], wilsonW (N := 2) (torusPlaquettes 4 4) β 0 0 1 5 5 < 0` in Lean, so that ¬M1MissingTheorem is a theorem in the spirit of `haar_point_refutes_positivity`.
- **What it needs.** SU(2) Haar second and fourth moments (`E[(tr g)⁴] = 2`); none is in Mathlib or the tree. It also needs single-coordinate Fubini on `configMeasure`, centre-parity vanishing for products, the Z₂ minimal-filling bound (a parity cochain plus a covering count), and an explicit remainder bound. β₀ comes out tiny, around 10⁻²⁶ to 10⁻¹⁴.
- **Size.** 1,600–2,600 lines, 2–3 sessions; the first unit alone is 750–1,350 lines.
- **Value.** Makes the governance record kernel-grade, with no positive content and little Yang–Mills value. Its proposed small-β positive half is strictly dominated by reflect and should be dropped.

### park: record the evidence now, decide after Codex returns

- **What it does.** Zero Lean. The integrator copies the scratch evidence into META, and one level-3 question goes out. No status changes.
- **Risk.** The last question on this interface, prop-2026-08-31-001, expired unanswered and counted as rejection. M1 would stay active with a false, gameable unit in the meantime.

## 5. Recommendation

**reflect.** Honesty first: U4b-iii cannot be discharged, so it has to be retired with the finding written down, and close does that at half a session. Reflect adds the one piece of new mathematics any route offers, at no cost to this week's Claude budget, because the road runs on Codex's quota after Oct 18 with a stop rule after Stage A.

The independent critic preferred close alone. Its reasons were cost and the risk that a new road also stalls. The disagreement is only whether to queue the RP road now. If you would rather not commit Codex's next week to new mathematics, answer **close**. Restate and kernel are honest but weaker, and park risks expiring like the last question did.

## 6. Conditions any route must meet

These come from the reviewers and the critic.
- Label the (5,5) refutation "evidence grade, not kernel-checked" everywhere. Label the gameable clause "kernel-checked". Keep the two grades separate.
- No named in-tree `def … : Constructive.WilsonLoopExpectation` built from the μ = ν case; use `example` only.
- Land the road status edit, the scope note, the U4, U4b-ii and U4b-iii annotations and the `LatticeGaugeTheory.lean:731-733` comment amendment together, by the integrator.
- Copy the scratch evidence (listed below) to META before this session's tmpfs scratchpad disappears.
- Any restated clause pins L = 4 (L ≤ 2 collapses the box to cells already proved) and requires μ ≠ ν and real use of β > 0.

## 7. Evidence

The bundle `m1-route-options-2026-10-12-evidence.tar.gz` (in the project library beside this file) contains:
- `probes/m1_missing.lean`: the missing theorem as a Prop, and the instance it would yield.
- `agents/degen/degen_rect.lean`: `wilsonW_self`, the vacuous instance, the I = 0 and J = 0 rows, `wilsonW_one_one_pos`; kernel-checked with standard axioms.
- `agents/draft-*/`: each drafter's statement probes (`rp_box.lean`, `restate_check.lean`, `m1_scope.lean`, `m1_expand_statements.lean`).
- `agents/truth/`: `lattice.py` (an exact model of `rectangleLoop`), `beta0.out` (β = 0 values for I, J ≤ 20), `scan_odd_17.out` (leading coefficients for I ≤ J ≤ 17), `trace55.out` (the 8-step gluing), `brute_check.out`, `rules_check.out`, `hb_summary.out` and the scripts. Raw heat-bath traces are omitted for size.
- `mycheck/`: my own `haar55.py` and `hb.py` with outputs.
- `wf_result.json`: the full structured output of all eleven agents.

## 8. What this study did not do

It did not build, commit or push anything, touch `.roads.json`, `.proposals.json` or governance files, start the loop, or authorize a unit. The exceptions to "no Lean" are scratch probes run with `lake env lean` against existing oleans. Strict positivity for 1 ≤ I, J ≤ 4 at all β > 0 is expected but unproved. The claim that (L+1, L+1) is negative on every side L ≥ 4 is a conjecture and was computed only at L = 4. Sides L ≤ 3 were not examined.

## Appendix: orchestrator heat bath

`mycheck/hb.py` is separate code from the truth agent's. It uses a Kennedy–Pendleton heat bath with quaternion SU(2) links on the 4⁴ torus, with the tree's action `S = Σ_{x, μ<ν} (1 − ½ tr U_p)`, a cold start and 300 thermalization sweeps. W is averaged over all 256 sites and the 12 ordered planes, with errors from 50 bins.

| β | sweeps | W(1,1) | W(5,5) | z |
|---|---|---|---|---|
| 1.75 | 20,000 | 0.42715 ± 0.00015 | −4.40·10⁻⁴ ± 0.79·10⁻⁴ | −5.6 |
| 2.0 (seed 12) | 20,000 | 0.50145 ± 0.00019 | −1.384·10⁻³ ± 0.10·10⁻³ | −13.7 |
| 2.0 (seed 11) | 20,000 | 0.50096 ± 0.00024 | −1.385·10⁻³ ± 0.09·10⁻³ | −15.2 |
| 3.0 | 20,000 | 0.72425 ± 0.00009 | +4.08·10⁻² ± 0.04·10⁻² | +108.6 |

This agrees with the truth agent's independent runs (−5.32·10⁻⁴ ± 0.38·10⁻⁴ at 1.75, −1.417·10⁻³ ± 0.037·10⁻³ at 2.0) and with the sign change between β = 2.25 and 2.5. W(5,5) is negative at intermediate coupling and positive again at stronger coupling β ≥ 2.5. So the failure of `expectation_pos` is not confined to an asymptotically small β.

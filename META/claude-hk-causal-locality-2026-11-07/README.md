# claude-hk-causal-locality-2026-11-07 — corrected Haag-Kastler locality wall and causal-complement bridge

Worker: Claude Code (Claude Opus 5.5), workflow worker in worktree
`.worktrees/claude-hk-causal-locality-2026-11-07`, branch
`claude/claude-hk-causal-locality-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hk-causal-locality-2026-11-07.md`
(units 1 and 2; the adversarial review's REVISED unit 2 followed where it differs).

## What landed

Two new modules, nothing else in the library changed.

| File | Lines | Grade |
|---|---|---|
| `PhysProof/Physics/QFT/Axioms/CausalComplementBridge.lean` | 288 | every theorem `assert_pure_kernel` |
| `PhysProof/Physics/QFT/Axioms/LCQFTCausalLocality.lean` | 959 | 16 theorems `assert_pure_kernel`, 21 declarations `assert_no_sorry` (inherit LCQFT placeholder axioms) |

No `sorry`, no new `axiom`, no edit to any existing declaration, no edit to
`HaagKastler.lean`, `LCQFT.lean`, `CausalMixin.lean` or `PhysProof.lean`. The old wall
`haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:587, sorry at :600) and its
`.sorry-db` record are untouched; the public Open count does not move.

Both modules build through `scripts/lake-build.sh` (exit 0, "Build completed successfully");
both are CONFORMING under `scripts/check-module-header.py`. Evidence: `build-receipt.json`,
`detectors.txt`, `probes/`.

## Declarations

### CausalComplementBridge.lean (namespace `PhysProof`, pure kernel)

| Declaration | Line | Plain statement |
|---|---|---|
| `spacelikeSeparated_iff_lorentz` | 174 | Two events are spacelike separated in the causal order `MinkowskiPrecedes` iff their Lorentz interval `(x-y)²` is strictly positive. |
| `subset_causalComplement_iff` | 196 | `O₂ ⊆ causalComplement O₁` iff `SpacelikeSeparatedRegions O₁ O₂`. |
| `rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions` | 212 | For `0 < a`, the specific double cones `rightDoubleCone a`, `leftDoubleCone a` are nonempty and spacelike separated (NOT a claim about arbitrary double cones). |
| `timelike_pair_disjoint_not_causalComplement` | 225 | Control: `{0}` and `{e₀}` are disjoint sets, yet `{e₀}` is not in the causal complement of `{0}`. |
| `null_pair_not_separated` | 244 | Control: the lightlike pair `0`, `(1,1,0,0)` is in neither relation. |

### LCQFTCausalLocality.lean (namespace `PhysProof.LCQFT`)

Structures and definitions:

| Declaration | Line | Role |
|---|---|---|
| `CausalGlobHyp` | 205 | `GlobHypSpacetime.{0}` plus a causal order on its points, as data (shape (c)). |
| `CausalGlobHyp.Prec` / `.Sep` / `.SepRegions` | 210 / 214 / 219 | The object's own causal order, separation, region separation. |
| `CausalEmbedding` | 226 | `LocMorphism` that preserves and reflects the causal order. |
| `CausalEmbedding.id` / `.comp` | 234 / 240 | Category structure. |
| `LocCovMonoidFunctor` | 257 | Monoid-valued functor, pushes are monoid homs. |
| `LocCovMonoidQFT` | 281 | Adds Einstein causality keyed on causal separation. NO time-slice field. |
| `CausalGlobHyp.mink` / `.region` | 291 / 297 | Minkowski space and its regions as causal objects. |
| `CausalEmbedding.regionEmbed` / `.regionIncl` / `.symMorph` / `.symOnRegion` | 302 / 309 / 316 / 323 | Region embeddings, inclusions, causal symmetries. |
| `traceRel` / `traceCon` / `TraceAlg` / `tracePush` | 491 / 495 / 499 / 523 | The spacelike trace monoid and its pushforward. |
| `traceQFT` | 569 | The trace-monoid model of `LocCovMonoidQFT`. |
| `freeFunctor` | 762 | Mutant: free monoids, every functor field, no causality. |
| `CausalGlobHyp.ofMixin` | 820 | Objects from the s799 `CausalOrderOn` mixin. |
| `TraceModel.ptA`, `ptB`, `detGen`, `detect`, `detectQ`, `countGen`, `countB`, `countBQ` | 585-673 | Witness points and the detectors used by the separating checks. |

Headline theorems:

| Declaration | Line | Plain statement |
|---|---|---|
| `haagKastler_is_lcqft_on_minkowski_local` | 375 | **The corrected wall.** For every `LocCovMonoidQFT`, the Minkowski region net has isotony as a law (3 clauses), Haag-Kastler locality at full grade (observables of spacelike-separated regions commute after embedding), and covariance over causal symmetries. |
| `haagKastler_is_lcqft_on_minkowski_local_hkLocality` | 420 | The locality clause with `HKTheory.locality`'s exact hypothesis `O₂ ⊆ causalComplement O₁`. |
| `locCovMonoidFunctor_isotony_covariance` | 431 | Honest accounting: the isotony and covariance clauses hold for every `LocCovMonoidFunctor`, causality field or not. |
| `trace_causality` | 553 | Einstein causality holds in the trace model (pure kernel). |
| `locCovMonoidQFT_nonempty` | 577 | The class is inhabited by `traceQFT`. |
| `trace_mink_timelike_noncomm` | 703 | Non-vacuity: in `traceQFT` the generators of the timelike pair `0`, `(1,0,0,0)` do not commute, so `A(Minkowski)` is non-commutative. |
| `trace_refutes_range_keyed` | 730 | `{ptA}`, `{ptB}` have disjoint embedded ranges, yet their embedded generators do not commute. |
| `trace_refutes_range_keyed_field` | 751 | The range-keyed causality field (the LCQFT.lean TODO) is false in `traceQFT`. |
| `freeFunctor_fails_locality` | 772 | Mutant control: without causality, the locality clause fails on `{0}`, `{(0,1,0,0)}`. |
| `trace_local_not_surjective` | 799 | The old `IsCauchyMorphism` holds for `regionEmbed {ptA}`, yet its push is not surjective: no U46-009 collapse. |
| `mink_eq_ofMixin` / `region_eq_ofMixin` | 826 / 830 | Shape (c) consumes the approved shape (a) by `rfl`. |
| `isCausalSymmetry_dilation` / `dilation_not_isometric` | 840 / 859 | Boundary guard: `x ↦ 2x` is a causal symmetry and not an isometry, so the covariance clause includes dilations. |

Helper theorems (all guarded): `CausalEmbedding.sep_map` 248, `CausalGlobHyp.mink_sepRegions_iff` 334,
`TraceModel.map_id_apply` 454, `TraceModel.map_comp_apply` 461, `TraceModel.commute_map_words` 470,
`traceCon_of_rel` 501, `trace_gen_commute` 506, `traceCon_le_ker` 513, `tracePush_coe` 526,
`tracePush_mk'` 531, `tracePush_id` 536, `tracePush_comp` 542, `TraceModel.ptA_precedes_ptB` 590,
`TraceModel.ptB_ne_ptA` 596, `TraceModel.detGen_commute` 606, `TraceModel.traceCon_mink_le_ker` 630,
`TraceModel.old_cauchy_holds_for_point` 644, `TraceModel.countGen_commute` 658,
`TraceModel.traceCon_mink_le_ker_countB` 665, `TraceModel.countB_map_val` 676,
`TraceModel.countBQ_push_ptA` 687.

Name changes from the spec, for library hygiene only (no content change): the spec's `mink`,
`region`, `regionEmbed`, `regionIncl`, `symMorph`, `symOnRegion` live under the
`CausalGlobHyp` / `CausalEmbedding` namespaces and are opened selectively in the file; the
probe's witness helpers live under `PhysProof.LCQFT.TraceModel`. The spec's
`doubleCones_spacelike` is `rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions`, per
the review. Additions beyond the spec, from the unit review probe: `trace_refutes_range_keyed_field`,
`locCovMonoidFunctor_isotony_covariance`, `haagKastler_is_lcqft_on_minkowski_local_hkLocality`,
`isCausalSymmetry_dilation`, `dilation_not_isometric`, and `example`s for the degenerate
one-element model and the dilation clause.

## Axioms (measured, `probes/check_axioms_all.out`)

* Bridge: all five theorems `[propext, Classical.choice, Quot.sound]`.
* Wall, `_hkLocality`, `locCovMonoidFunctor_isotony_covariance`, `trace_refutes_range_keyed(_field)`,
  `freeFunctor_fails_locality`, `trace_local_not_surjective`: kernel three plus
  `IsGloballyHyperbolicP.placeholder`, `HasCauchySurfaceP.placeholder`,
  `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder`.
* `traceQFT`, `locCovMonoidQFT_nonempty`: `[propext, Quot.sound]` plus `CausallyConvexM.placeholder`,
  `PreservesOrientationM.placeholder` (no `Classical.choice`).
* `trace_mink_timelike_noncomm`, `mink_eq_ofMixin`: kernel three plus `HasCauchySurfaceP.placeholder`,
  `IsGloballyHyperbolicP.placeholder`.
* `trace_causality`, `CausalEmbedding.sep_map`, the free-monoid lemmas, `isCausalSymmetry_dilation`,
  `dilation_not_isometric`: pure kernel.
* `sorryAx`: 0 occurrences across all 126 constants of both modules.

The placeholders are LCQFT.lean's pre-existing debt, inherited through the default fields of
`GlobHypSpacetime` and `LocMorphism`; this submission adds none.

## Non-vacuity and mutant controls

* `traceQFT` is a non-degenerate model: `trace_mink_timelike_noncomm` (non-commutative global algebra).
* `trace_refutes_range_keyed_field`: the corrected causality axiom is strictly weaker than the
  range-keyed one, and the range-keyed one is false in a model.
* `freeFunctor_fails_locality`: the locality clause is carried by `einsteinCausality`; drop it and
  the clause fails.
* `trace_local_not_surjective`: local algebras do not exhaust the global one although the old
  Cauchy predicate holds, so the U46-009 constant-net collapse does not happen.
* Bridge controls: `timelike_pair_disjoint_not_causalComplement` (not disjointness in disguise),
  `null_pair_not_separated` (light-cone convention). The review's `≥ 0` sign mutant, which breaks
  the iff, is a META probe receipt only (`probes/bridge_sign_mutant_check.lean`, sha256 prefix
  `ed43b4dd9391af07`, re-run against this worktree's build: exit 0, `mutant_breaks_bridge`
  pure kernel).
* The degenerate one-element model also inhabits the class (an `example` in the file), so
  inhabitation alone is not evidence; the evidence is the non-commutativity and the mutant.

## What this does NOT prove

* It does not close, restate or re-point `haagKastler_is_lcqft_on_minkowski_unconditional`.
* The locality clause is a projection of the class's own causality field (BFV's sense of
  Haag-Kastler recovery); four of the five clauses are functoriality.
* No C*-structure, no state or vacuum, no Poincare representation, no dynamics. `traceQFT` is a
  universal combinatorial model, not a physical QFT.
* Regions carry the ambient causal order restricted to the region; this is the region's own
  order only for causally convex regions.
* The domain category is causal, not isometric: dilations are causal symmetries, so whether
  massive theories are natural models of `LocCovMonoidQFT` is not addressed.
* No time-slice axiom; universe 0 only.
* No `HKTheory` is produced from a `LocCovMonoidQFT` (that needs C*-algebras, a vacuum and a
  `PoincareCover` action, and waits on the HaagKastler.lean thread).
* Nothing states or bears on `hasMassGap`.

## Relation to the open target

Target: `haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:587). It is degenerate as
stated (provable by a `PEmpty` witness, s649/s920). This submission supplies the corrected wall as
a NEW declaration beside it, which makes option (A') "retire the old wall as a statement finding and
re-point its record at `haagKastler_is_lcqft_on_minkowski_local`" available. It does not take that
option: changing the statement, retiring or re-pointing the record, or moving the Open count is
Mischa's decision (DIRECTIVES s837).

HaagKastler.lean / hasMassGap dependency, measured with proof bodies included
(`probes/check_hk_closure_with_proofs.out`): the wall and every trace-model headline have 0
HaagKastler.lean constants and 0 hasMassGap constants in their closure. Only
`_hkLocality` reaches HaagKastler.lean (`causalComplement`, `lorentzInner_sub_self_comm`), and
the bridge's double-cone result reaches 28 HaagKastler.lean constants (wedge and double-cone
geometry), all read only.

## Integrator requests

1. **Root imports in `PhysProof.lean`**, after line 828
   (`import PhysProof.Physics.QFT.Axioms.CausalMixin`):
   ```
   import PhysProof.Physics.QFT.Axioms.CausalComplementBridge
   import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
   ```
2. **Glossary / new-module review entries** for: `CausalGlobHyp`, `CausalEmbedding`,
   `LocCovMonoidQFT`, `traceQFT` (spacelike trace monoid), `haagKastler_is_lcqft_on_minkowski_local`,
   `subset_causalComplement_iff`. New dashboard ids: `causal_complement_bridge`,
   `lcqft_causal_locality` (both `blocks: lcqft`).
3. **Decision packet for Mischa (spec unit 3), not filed by this worker:** the continuity record
   s920-haag-kastler-restatement (`JOURNAL/continuity/6ac926b6-f126-426b-b9eb-518998adc6f3.json`)
   still presents the refuted sketch (B) as sound. It should be superseded by a packet pointing at
   this submission, with the four decisions the spec lists: (1) old wall A'/B'/C'; (2) approve shape
   (c) `CausalGlobHyp` beside the approved (a) mixin; (3) direction of the U46-009 time-slice repair;
   (4) open-count presentation (s920-statement-finding-walls-open-count).
4. **Queue U46-009** (spec unit 4): `IsCauchyMorphism` reduces to a nonempty image under the
   placeholders; `trace_local_not_surjective` is now an in-tree witness that the existing `timeSlice`
   would exclude a non-degenerate model.
5. **Instrument finding (record follow-up).** In Lean 4.36, `ConstantInfo.value?` returns `none`
   for theorems (`probes/check_instrument_thm_bodies.out`: `value?=false` for three theorems). The
   triage's `check_hk_dependency.lean` and the unit-review `#hkdeps` walk used `value?`, so their
   "type+value closure" omitted every proof body (control: the same `value?` walk, run here in
   `probes/check_axioms_all.out`, reports 1 HaagKastler constant for `subset_causalComplement_iff`;
   the fixed walker reports 2, adding `lorentzInner_sub_self_comm`, which only a proof body uses). Re-measured with the fixed walker: the triage conclusions still
   hold (old wall 0, companion `haagKastler_is_lcqft_on_minkowski_causal` 0, new wall 0). Any
   project script that computes dependency closures through `value?` should be checked.
6. **Optional follow-on (not done, outside claimed paths):** `freeScalar_causal_locality` under
   `PhysProof/Physics/QFT/FreeField/`, transporting `FreeScalarVacuumAlgebraNet.locality` through
   `subset_causalComplement_iff` (review probe `check_freescalar_transport.lean`).

## Dropped

Nothing from the focus was dropped. Per the review, the `≥ 0` sign mutant stays in META only.

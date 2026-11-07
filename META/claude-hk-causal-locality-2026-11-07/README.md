# claude-hk-causal-locality-2026-11-07 — corrected Haag-Kastler locality wall and causal-complement bridge

Worker: Claude Code (Claude Opus 5.5), workflow worker in worktree
`.worktrees/claude-hk-causal-locality-2026-11-07`, branch
`claude/claude-hk-causal-locality-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hk-causal-locality-2026-11-07.md`
(units 1 and 2; the adversarial review's REVISED unit 2 followed where it differs).

Commits: `ee9f508ec` (first submission), `d39e0eab1` (fix round, answering two adversarial
reviews; see "Fix round") and a round-2 polish commit on top of it (this README's version; see
"Round 2" at the end).

## What landed

Two new modules, nothing else in the library changed.

| File | Lines (`wc -l`) | Grade |
|---|---|---|
| `PhysProof/Physics/QFT/Axioms/CausalComplementBridge.lean` | 292 | every theorem `assert_pure_kernel` (5) |
| `PhysProof/Physics/QFT/Axioms/LCQFTCausalLocality.lean` | 1151 | 19 declarations `assert_pure_kernel`, 27 `assert_no_sorry` (inherit LCQFT placeholder axioms) |

Both files end with a newline. `scripts/check-module-header.py` reports `lines` one higher
(293 and 1152) because it counts the pieces of `text.split("\n")`, which include the empty
string after the final newline.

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
| `spacelikeSeparated_iff_lorentz` | 178 | Two events are spacelike separated in the causal order `MinkowskiPrecedes` iff their Lorentz interval `(x-y)²` is strictly positive. |
| `subset_causalComplement_iff` | 200 | `O₂ ⊆ causalComplement O₁` iff `SpacelikeSeparatedRegions O₁ O₂`. |
| `rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions` | 216 | For `0 < a`, the specific double cones `rightDoubleCone a`, `leftDoubleCone a` are nonempty and spacelike separated (NOT a claim about arbitrary double cones). |
| `timelike_pair_disjoint_not_causalComplement` | 229 | Control: `{0}` and `{e₀}` are disjoint sets, yet `{e₀}` is not in the causal complement of `{0}`. |
| `null_pair_not_separated` | 248 | Control: the lightlike pair `0`, `(1,1,0,0)` is in neither relation. |

### LCQFTCausalLocality.lean (namespace `PhysProof.LCQFT`)

Structures and definitions:

| Declaration | Line | Role |
|---|---|---|
| `CausalGlobHyp` | 233 | `GlobHypSpacetime.{0}` plus a causal order on its points, as data (shape (c)). |
| `CausalGlobHyp.Prec` / `.Sep` / `.SepRegions` | 238 / 242 / 247 | The object's own causal order, separation, region separation. |
| `CausalEmbedding` | 254 | `LocMorphism` that preserves and reflects the causal order. |
| `CausalEmbedding.id` / `.comp` | 262 / 268 | Category structure. |
| `LocCovMonoidFunctor` | 285 | Monoid-valued functor, pushes are monoid homs. |
| `LocCovMonoidQFT` | 316 | Adds Einstein causality keyed on causal separation. NO time-slice field (see the caveat below). |
| `CausalGlobHyp.mink` / `.region` | 326 / 332 | Minkowski space and its regions as causal objects. |
| `CausalEmbedding.regionEmbed` / `.regionIncl` / `.symMorph` / `.symOnRegion` | 337 / 344 / 351 / 358 | Region embeddings, inclusions, causal symmetries. |
| `traceRel` / `traceCon` / `TraceAlg` / `tracePush` | 528 / 532 / 536 / 560 | The spacelike trace monoid and its pushforward. |
| `traceQFT` | 615 | The trace-monoid model of `LocCovMonoidQFT`. |
| `freeFunctor` | 861 | Mutant: free monoids, every functor field, no causality. |
| `CausalGlobHyp.ofMixin` | 982 | Objects from the s799 `CausalOrderOn` mixin. |
| `TraceModel.ptA`, `ptB`, `detGen`, `detect`, `detectQ` | 631-685 | Witness points and the timelike-pair detector. |
| `TraceModel.pointGen`, `pointCount`, `pointCountQ` | 697-721 | The point-`p` counter, on letters, words and traces (fix round; replaces the `ptB`-only counter). |
| `TraceModel.timeSlab` | 749 | The open slab `|t| < 1` (fix round). |

Headline theorems:

| Declaration | Line | Plain statement |
|---|---|---|
| `haagKastler_is_lcqft_on_minkowski_local` | 412 | **The corrected wall.** For every `LocCovMonoidQFT`, the Minkowski region net has isotony as a law (3 clauses), Haag-Kastler locality at full grade (observables of spacelike-separated regions commute after embedding), and covariance over causal symmetries. |
| `haagKastler_is_lcqft_on_minkowski_local_hkLocality` | 457 | The locality clause with `HKTheory.locality`'s exact hypothesis `O₂ ⊆ causalComplement O₁`. |
| `locCovMonoidFunctor_isotony_covariance` | 468 | Honest accounting: the isotony and covariance clauses hold for every `LocCovMonoidFunctor`, causality field or not. |
| `trace_causality` | 590 | Einstein causality holds in the trace model (pure kernel). |
| `locCovMonoidQFT_nonempty` | 623 | The class is inhabited by `traceQFT`. |
| `trace_mink_timelike_noncomm` | 784 | Non-vacuity: in `traceQFT` the generators of the timelike pair `0`, `(1,0,0,0)` do not commute, so `A(Minkowski)` is non-commutative. |
| `trace_refutes_range_keyed` | 813 | `{ptA}`, `{ptB}` have disjoint embedded ranges, yet their embedded generators do not commute. |
| `trace_refutes_range_keyed_field` | 834 | The range-keyed causality field (the LCQFT.lean TODO) is false in `traceQFT`. |
| `einsteinCausality_of_range_keyed` | 846 | (fix round) For every `LocCovMonoidFunctor`, the range-keyed field implies the corrected one (causally separated ranges are disjoint, by reflexivity of the order). With the previous row, the corrected field is strictly weaker. |
| `freeFunctor_fails_locality` | 871 | Mutant control: without causality, the locality clause fails on `{0}`, `{(0,1,0,0)}`. |
| `trace_push_not_surjective_of_notMem` | 896 | (fix round) In `traceQFT`, if `p ∉ O` then `A(O) → A(Minkowski)` is not surjective. |
| `trace_push_surjective_iff` | 912 | (fix round) In `traceQFT`, `A(O) → A(Minkowski)` is surjective iff `O = Set.univ`. |
| `trace_violates_timeSlice` | 943 | (fix round) For ANY predicate `IsCauchy` on causal embeddings that accepts the embedding of some region `O ≠ Set.univ`, the time-slice axiom "every `IsCauchy` push is surjective" is false in `traceQFT`. |
| `trace_timeSlab_not_surjective` | 954 | (fix round) The open slab `|t| < 1` contains the hyperplane `t = 0` and is causally convex, yet its push in `traceQFT` is not surjective: a correctly keyed time-slice axiom fails too. |
| `trace_local_not_surjective` | 973 | The degenerate U46-009 `IsCauchyMorphism` holds for `regionEmbed {ptA}`, and its push is not surjective. Only the first conjunct is U46-009-specific; the second is an instance of `trace_push_not_surjective_of_notMem`. |
| `mink_eq_ofMixin` / `region_eq_ofMixin` | 988 / 992 | Shape (c) consumes the approved shape (a) by `rfl`. |
| `isCausalSymmetry_dilation` / `dilation_not_isometric` | 1003 / 1022 | Boundary guard: `x ↦ 2x` is a causal symmetry and not an isometry, so the covariance clause includes dilations (besides orthochronous Poincare maps; time reversal is not a causal symmetry). |

Helper theorems (all guarded): `CausalEmbedding.sep_map` 276, `CausalGlobHyp.mink_sepRegions_iff` 369,
`TraceModel.map_id_apply` 491, `TraceModel.map_comp_apply` 498, `TraceModel.commute_map_words` 507,
`traceCon_of_rel` 538, `trace_gen_commute` 543, `traceCon_le_ker` 550, `tracePush_coe` 563,
`tracePush_mk'` 568, `tracePush_id` 573, `tracePush_comp` 579, `TraceModel.ptA_precedes_ptB` 636,
`TraceModel.ptB_ne_ptA` 642, `TraceModel.detGen_commute` 652, `TraceModel.traceCon_mink_le_ker` 676,
`TraceModel.old_cauchy_holds_for_point` 690, `TraceModel.pointGen_commute` 704,
`TraceModel.traceCon_mink_le_ker_pointCount` 711, `TraceModel.pointCount_map_val` 724,
`TraceModel.pointCountQ_push_of_notMem` 734, `TraceModel.pointCountQ_gen` 741,
`TraceModel.timeZero_subset_timeSlab` 754, `TraceModel.timeSlab_causallyConvex` 762,
`TraceModel.ptB_notMem_timeSlab` 771.

Removed in the fix round (superseded by the point-parametric counter; nothing outside this
branch used them): `TraceModel.countGen`, `countB`, `countBQ`, `countGen_commute`,
`traceCon_mink_le_ker_countB`, `countB_map_val`, `countBQ_push_ptA`.

Name changes from the spec, for library hygiene only (no content change): the spec's `mink`,
`region`, `regionEmbed`, `regionIncl`, `symMorph`, `symOnRegion` live under the
`CausalGlobHyp` / `CausalEmbedding` namespaces and are opened selectively in the file; the
probe's witness helpers live under `PhysProof.LCQFT.TraceModel`. The spec's
`doubleCones_spacelike` is `rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions`, per
the review. Additions beyond the spec, from the unit review probe: `trace_refutes_range_keyed_field`,
`locCovMonoidFunctor_isotony_covariance`, `haagKastler_is_lcqft_on_minkowski_local_hkLocality`,
`isCausalSymmetry_dilation`, `dilation_not_isometric`, and `example`s for the degenerate
one-element model and the dilation clause; from the honesty review (fix round): the time-slice
lemmas above and `einsteinCausality_of_range_keyed`.

## Axioms (measured, `probes/check_axioms_round2.out`)

Census of every non-internal constant of both modules with `collectAxioms`, re-run on the
round-2 build with the unchanged fix-round probe (`probes/check_axioms_fix_round.lean`, copied
under a new name; its output differs from `probes/check_axioms_fix_round.out` only in the probe
file name on two linter-warning lines):
CausalComplementBridge 5 constants, 5 pure kernel; LCQFTCausalLocality 131 constants, 63 pure
kernel. `sorryAx`: 0 occurrences in any axiom set. Grouped by measured axiom set (theorems
first, then the definitions with the same set):

* Bridge: all five theorems `[propext, Classical.choice, Quot.sound]`.
* Kernel three plus all four placeholders (`IsGloballyHyperbolicP.placeholder`,
  `HasCauchySurfaceP.placeholder`, `CausallyConvexM.placeholder`,
  `PreservesOrientationM.placeholder`): the wall, `_hkLocality`,
  `locCovMonoidFunctor_isotony_covariance`, `trace_refutes_range_keyed(_field)`,
  `freeFunctor_fails_locality`, the four time-slice theorems
  (`trace_push_not_surjective_of_notMem`, `trace_push_surjective_iff`,
  `trace_violates_timeSlice`, `trace_timeSlab_not_surjective`), `trace_local_not_surjective`,
  `TraceModel.old_cauchy_holds_for_point`, `TraceModel.pointCountQ_push_of_notMem`; the
  definitions `CausalEmbedding.regionEmbed` / `.regionIncl` / `.symMorph` / `.symOnRegion`.
* `einsteinCausality_of_range_keyed`: kernel three plus `CausallyConvexM.placeholder`,
  `PreservesOrientationM.placeholder` only, without `IsGloballyHyperbolicP.placeholder` or
  `HasCauchySurfaceP.placeholder` (it is stated for every `LocCovMonoidFunctor` and mentions no
  Minkowski object). Round 1 put it in the four-placeholder group, which overstated its debt.
* `[propext, Quot.sound]` plus `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder`
  (no `Classical.choice`): `locCovMonoidQFT_nonempty`, `tracePush_id`, `tracePush_comp`; the
  definitions `traceQFT`, `freeFunctor`. `tracePush_id` and `tracePush_comp` reach the
  placeholders through `CausalEmbedding.id` / `.comp`, which use the `LocMorphism` default
  fields; the first submission's summary wrongly grouped them with the pure-kernel lemmas (the
  file's `assert_no_sorry` guards were already correct).
* Kernel three plus `HasCauchySurfaceP.placeholder`, `IsGloballyHyperbolicP.placeholder`:
  `trace_mink_timelike_noncomm`, `mink_eq_ofMixin`, `region_eq_ofMixin`,
  `CausalGlobHyp.mink_sepRegions_iff`, `TraceModel.detGen_commute`,
  `TraceModel.traceCon_mink_le_ker`, `TraceModel.traceCon_mink_le_ker_pointCount`,
  `TraceModel.pointCountQ_gen`; the definitions `CausalGlobHyp.mink` / `.region`,
  `TraceModel.detectQ`, `TraceModel.pointCountQ`.
* `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder` only, no kernel axiom:
  the definitions `CausalEmbedding.id` / `.comp` and the structures `LocCovMonoidFunctor`,
  `LocCovMonoidQFT` with their generated constants (their two `mk.injEq` lemmas also carry
  `propext`).
* Pure kernel (a subset of the kernel three): every bridge theorem, `CausalGlobHyp.Prec` /
  `.Sep` / `.SepRegions` / `.ofMixin`, `CausalEmbedding.sep_map`, the free-monoid lemmas,
  `traceCon_of_rel`, `trace_gen_commute`, `traceCon_le_ker`, `tracePush_coe`, `tracePush_mk'`,
  `trace_causality`, the witness lemmas `TraceModel.ptA_precedes_ptB`, `ptB_ne_ptA`,
  `pointGen_commute`, `pointCount_map_val`, the three time-slab lemmas,
  `isCausalSymmetry_dilation`, `dilation_not_isometric`; the definitions `traceRel`,
  `traceCon`, `TraceAlg`, `tracePush`, `TraceModel.ptA` / `ptB` / `detGen` / `detect` /
  `pointGen` / `pointCount` / `timeSlab`; the structures `CausalGlobHyp`, `CausalEmbedding`
  with their generated constants (empty axiom set, except `[propext]` for their `mk.injEq`).

The placeholders are LCQFT.lean's pre-existing debt, inherited through the default fields of
`GlobHypSpacetime` and `LocMorphism`; this submission adds none.

## Non-vacuity and mutant controls

* `traceQFT` is a non-degenerate model of the class WITHOUT time-slice:
  `trace_mink_timelike_noncomm` (non-commutative global algebra).
* `trace_refutes_range_keyed_field` with `einsteinCausality_of_range_keyed`: the corrected
  causality axiom is strictly weaker than the range-keyed one, and the range-keyed one is false
  in a model.
* `freeFunctor_fails_locality`: the locality clause is carried by `einsteinCausality`; drop it and
  the clause fails.
* **Time-slice caveat (fix round).** `traceQFT` violates EVERY time-slice axiom, contentful or
  not: a region's algebra exhausts `A(Minkowski)` only when the region is all of Minkowski space
  (`trace_push_surjective_iff`), so any time-slice axiom whose Cauchy predicate accepts a proper
  region fails (`trace_violates_timeSlice`), including a correctly keyed BFV Axiom 4, which
  accepts the causally convex slab `|t| < 1` around `t = 0` (`trace_timeSlab_not_surjective`).
  `trace_local_not_surjective` therefore shows only that the degenerate U46-009 predicate holds
  for a one-point region; it is not evidence that a repaired time-slice axiom would admit
  `traceQFT`. The class's only non-degeneracy witness exists because the class has no
  time-slice axiom; adding any time-slice axiom excludes `traceQFT`, and whether a class with a
  contentful time-slice axiom has a non-commutative model is OPEN.
* Bridge controls: `timelike_pair_disjoint_not_causalComplement` (not disjointness in disguise),
  `null_pair_not_separated` (light-cone convention). The review's `≥ 0` sign mutant, which breaks
  the iff, is a META probe receipt only (`probes/bridge_sign_mutant_check.lean`, sha256 prefix
  `ed43b4dd9391af07`, re-run against this worktree's fix-round build: exit 0).
* The degenerate one-element model also inhabits the class (an `example` in the file), so
  inhabitation alone is not evidence; the evidence is the non-commutativity and the mutant.

## What this does NOT prove

* It does not close, restate or re-point `haagKastler_is_lcqft_on_minkowski_unconditional`.
* The locality clause is a projection of the class's own causality field (BFV's sense of
  Haag-Kastler recovery); four of the five clauses are functoriality.
* No C*-structure, no state or vacuum, no Poincare representation, no dynamics. `traceQFT` is a
  combinatorial model, not a physical QFT. No universal property of `traceQFT` among models of
  the class is stated or proved (informal remark, not kernel-checked: under the evident notion
  of morphism, which the file does not define, it is not initial, because the identity and the
  trivial family sending everything to `1` are two different endomorphisms). What is true is
  per object: `TraceAlg M` is the monoid presented by the points of `M` with exactly the
  spacelike commutation relations, and `Con.lift` gives that presentation its universal
  property.
* Regions carry the ambient causal order restricted to the region; this is the region's own
  order only for causally convex regions.
* The domain category is causal, not isometric: dilations are causal symmetries, so whether
  massive theories are natural models of `LocCovMonoidQFT` is not addressed.
* No time-slice axiom; universe 0 only. U46-009 decides how a contentful time-slice axiom would
  be keyed, and adding any time-slice axiom excludes `traceQFT` (see the caveat above).
* No `HKTheory` is produced from a `LocCovMonoidQFT` (that needs C*-algebras, a vacuum and a
  `PoincareCover` action, and waits on the HaagKastler.lean thread).
* Nothing states or bears on `hasMassGap`.
* The BFV numbering used in docstrings (Def 2.1 spacelike separation, Axiom 3 causality,
  Axiom 4 time-slice) is inherited from LCQFT.lean's docstrings and was not re-verified against
  the paper in this task.

## Relation to the open target

Target: `haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:587). It is degenerate as
stated (provable by a `PEmpty` witness, s649/s920). This submission supplies the corrected wall as
a NEW declaration beside it, which makes option (A') "retire the old wall as a statement finding and
re-point its record at `haagKastler_is_lcqft_on_minkowski_local`" available. It does not take that
option: changing the statement, retiring or re-pointing the record, or moving the Open count is
Mischa's decision (DIRECTIVES s837).

HaagKastler.lean / hasMassGap dependency, measured with proof bodies included
(`probes/check_axioms_round2.out`, walker using `value? (allowOpaque := true)`): 130 of the 131
LCQFTCausalLocality constants (the wall, every trace-model and time-slice headline) have 0
HaagKastler.lean constants and 0 hasMassGap constants in their closure. Only `_hkLocality`
reaches HaagKastler.lean (`causalComplement`, `lorentzInner_sub_self_comm`). In the bridge,
`rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions` reaches 28 HaagKastler.lean constants,
all read only: 15 wedge and double-cone constants (`DoubleCone` and `DoubleCone._proof_1`,
`rightDoubleCone` and `rightDoubleCone._proof_1`, `leftDoubleCone`, the two `_nonempty` and
two wedge-subset lemmas, `rightWedge`, `leftWedge`, `closedRightWedge`, `closedLeftWedge`,
`rightWedge_leftWedge_neg_separated`, `rightDoubleCone_leftDoubleCone_causalCompletion_separated`),
11 causal-complement and causal-completion constants (`causalComplement`,
`causalComplement_antitone`, four `causalComplement_*Wedge` lemmas, `causalCompletion`,
`causalCompletion.eq_1`, `causalCompletion_mono`, two `causalCompletion_*Wedge` lemmas), and 2
Lorentz-form lemmas (`lorentzInner_self_eq`, `lorentzInner_sub_self_comm`). Full list:
`probes/check_axioms_round2.out`. The other bridge theorems reach 1
or 2 (`causalComplement`, `lorentzInner_sub_self_comm`). No bridge or locality constant has a
hasMassGap-named constant or `sorryAx` in its closure.

## Integrator requests

1. **Root imports in `PhysProof.lean`**, after line 828
   (`import PhysProof.Physics.QFT.Axioms.CausalMixin`), both in the SAME integration merge as
   this branch:
   ```
   import PhysProof.Physics.QFT.Axioms.CausalComplementBridge
   import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
   ```
   Until they land, the branch fails `make orphan-check` (`scripts/check-orphans.sh` fails on any
   PhysProof/ module unreachable from PhysProof.lean; `scripts/orphan-allowlist.txt` is empty),
   and a plain `lake build` (lakefile `defaultTargets = ["PhysProof"]`) does not compile either
   module. PhysProof.lean belongs to the integrator (docs/COORDINATION.md:140), so this worker
   did not edit it.
2. **Glossary / new-module review entries** for: `CausalGlobHyp`, `CausalEmbedding`,
   `LocCovMonoidQFT`, `traceQFT` (spacelike trace monoid), `haagKastler_is_lcqft_on_minkowski_local`,
   `subset_causalComplement_iff`, `trace_violates_timeSlice`. New dashboard ids:
   `causal_complement_bridge`, `lcqft_causal_locality` (both `blocks: lcqft`).
3. **Decision packet for Mischa (spec unit 3), not filed by this worker:** the continuity record
   s920-haag-kastler-restatement (`JOURNAL/continuity/6ac926b6-f126-426b-b9eb-518998adc6f3.json`)
   still presents the refuted sketch (B) as sound. It should be superseded by a packet pointing at
   this submission, with the four decisions the spec lists: (1) old wall A'/B'/C'; (2) approve shape
   (c) `CausalGlobHyp` beside the approved (a) mixin; (3) direction of the U46-009 time-slice repair;
   (4) open-count presentation (s920-statement-finding-walls-open-count). The packet must carry
   the time-slice caveat with decision (3): `traceQFT`, the class's only non-commutative witness,
   violates every time-slice axiom, a correctly keyed BFV Axiom 4 included
   (`trace_violates_timeSlice`, `trace_timeSlab_not_surjective`). Choosing any time-slice repair
   that is then ADDED to `LocCovMonoidQFT` excludes `traceQFT` and reopens the question of
   non-degeneracy; whether a class with a contentful time-slice axiom has a non-commutative
   model is open.
4. **Queue U46-009** (spec unit 4): `IsCauchyMorphism` reduces to a nonempty image under the
   placeholders; `TraceModel.old_cauchy_holds_for_point` (the first conjunct of
   `trace_local_not_surjective`) is the in-tree witness that the degenerate predicate accepts a
   one-point region. The second conjunct is NOT U46-009-specific: by
   `trace_push_surjective_iff` the push of every proper region in `traceQFT` is non-surjective,
   so `traceQFT` violates every time-slice axiom, contentful or not
   (`trace_violates_timeSlice`; the slab instance `trace_timeSlab_not_surjective`). Repairing
   the Cauchy predicate does not by itself make `traceQFT` a model of a class with time-slice;
   the U46-009 entry should say so, and record that a non-commutative model of
   `LocCovMonoidQFT` plus a contentful time-slice axiom is an open question.
5. **Instrument finding (record follow-up).** In Lean 4.36.0-rc2,
   `ConstantInfo.value?` returns `none` for theorems unless called with `allowOpaque := true`
   (`Lean/Declaration.lean:459-464` in the toolchain source;
   `probes/check_instrument_thm_bodies.out`: `value?=false` for three theorems). The triage's
   `check_hk_dependency.lean` and the unit-review `#hkdeps` walk used plain `value?`, so their
   "type+value closure" omitted every proof body (control: the plain `value?` walk in
   `probes/check_axioms_all.out` reports 1 HaagKastler constant for
   `subset_causalComplement_iff`; the fixed walker reports 2, adding
   `lorentzInner_sub_self_comm`, which only a proof body uses). Re-measured with the fixed walker:
   the triage conclusions still hold (old wall 0, companion
   `haagKastler_is_lcqft_on_minkowski_causal` 0, new wall 0). In-repo check, done in the fix
   round (CLOSED, no repo change needed): the only in-repo Lean use of `value?` is
   `scripts/ExportProofDeclarations.lean:150`, which passes `allowOpaque := true`; the other two
   closure walkers, `scripts/validation_axiom_evidence.py:44-51` (embedded Lean) and
   `PhysProof/Foundations/InformationTheory/CompassionateDecisionAudit.lean:22-26`, match on
   `.thmInfo v => v.value` directly and so include proof bodies. The finding is worth a record
   entry for scratch probes, which is where the defect lived.
6. **Optional follow-on (not done, outside claimed paths):** `freeScalar_causal_locality` under
   `PhysProof/Physics/QFT/FreeField/`, transporting `FreeScalarVacuumAlgebraNet.locality` through
   `subset_causalComplement_iff` (review probe `check_freescalar_transport.lean`).
7. **Commit-message correction.** The body of `ee9f508ec` says "Nothing here touches
   HaagKastler.lean or hasMassGap". It should say "edits": the bridge reads 28 HaagKastler.lean
   constants and `_hkLocality` reads 2, as this README says. The fix-round commit message records
   the correction; history was not rewritten.

## Dropped

Nothing from the focus was dropped. Per the review, the `≥ 0` sign mutant stays in META only.

## Fix round (two adversarial reviews of `ee9f508ec`)

Blocking defect (time-slice scope misrepresented): FIXED, docs plus new lemmas. The reviewer's
scratch lemma was landed and generalised: `trace_push_not_surjective_of_notMem`,
`trace_push_surjective_iff`, `trace_violates_timeSlice` (any time-slice predicate accepting a
proper region), `trace_timeSlab_not_surjective` (slab contains `t = 0` and is causally convex,
both proved), all `assert_no_sorry`. Rewritten at every site the review named: the "Where it
breaks" time-slice bullet (now "No time-slice axiom; U46-009 decides how a contentful one would
be keyed, and adding any time-slice axiom excludes `traceQFT`"), the `LocCovMonoidQFT`
docstring, the `trace_local_not_surjective` docstring and README rows, the non-vacuity list,
integrator request 4 and the decision-(3) caveat in request 3. Also the dashboard `desc`, the
NARRATIVE and the wall's docstring, which made the same implicit claim.

Non-blocking notes, all addressed:

* "universal model": reworded per object (presentation + `Con.lift`); non-universality and
  non-initiality stated (file `traceQFT` docstring and "Where it breaks"; README).
* "dilations as well as Poincare transformations": now "orthochronous Poincare
  transformations", time reversal excluded.
* "Every declaration that touches ..." and "Pure kernel: the trace-monoid combinatorics":
  replaced by the measured lists (file "Where it breaks" and guard comments; README Axioms).
* Bridge "all wedge and double-cone geometry": replaced by the 15 / 11 / 2 breakdown of the 28
  constants (bridge "Where it breaks"; README).
* Commit message "touches": corrected in the new commit message and request 7.
* "strictly weaker": the implication half is now in tree, `einsteinCausality_of_range_keyed`.
* Instrument follow-up: closed (request 5).
* BFV numbering: marked as inherited, not re-verified (file REFERENCES, README).
* Implementer summary: `tracePush_id` / `tracePush_comp` grade corrected (README Axioms).
* Orphan check / default target: stated in request 1.
* Provenance probes: `check_hk_monoid_restatement.lean`, `check_unit_review.lean` and the
  reviewer's `rh_probe.lean` (with their `.out`) copied to `probes/`, sha256 in
  `build-receipt.json`.
* longLine warnings: house style, unchanged.

## Round 2 (2026-11-07, polish after the round-1 recheck, verdict accept)

Documentation-only. No declaration statement, body, name or guard changed; the census output
is the same as the fix round's (see "Axioms").

* `LCQFTCausalLocality.lean`, module docstring "Where it breaks", first bullet: "every
  trace-model headline" is now "every trace-model headline except `trace_causality`", which is
  pure kernel (`[propext, Quot.sound]`). The same bullet now names the non-pure helpers
  exactly (`TraceModel.old_cauchy_holds_for_point` and the detector and point-counter lemmas on
  the Minkowski trace algebra), and lists the pure witness lemmas by name instead of "the
  witness-point lemmas", which could be read as including `old_cauchy_holds_for_point`. The
  edit adds 3 lines, and every declaration follows it, so each moved down by 3; the line columns
  above were recomputed from the round-2 file.
* README "Axioms": regrouped by measured axiom set. `einsteinCausality_of_range_keyed` moved out
  of the four-placeholder group into its own bullet (kernel three plus `CausallyConvexM` and
  `PreservesOrientationM` placeholders only). `region_eq_ofMixin`,
  `CausalGlobHyp.mink_sepRegions_iff`, `TraceModel.old_cauchy_holds_for_point` and the
  definitions are now placed in their groups, so the list covers every constant in the census.
* README "What this does NOT prove": the claim that `traceQFT` is not initial is now labelled
  an informal remark, not kernel-checked, using the wording of the `traceQFT` docstring.
* README line counts: 1151 (`wc -l`) for the edited module, with the linter's +1 explained.
* Receipts: both module targets built through the wrapper (exit 0; LCQFTCausalLocality
  recompiled, the unchanged CausalComplementBridge replayed); census, detectors and module-header
  linter re-run; `build-receipt.json` regenerated for round 2 (it keeps pointers to the earlier
  receipts' probes) and `detectors.txt` given a round-2 section; the census output is
  `probes/check_axioms_round2.out`.


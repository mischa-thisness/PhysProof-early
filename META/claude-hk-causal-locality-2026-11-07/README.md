# claude-hk-causal-locality-2026-11-07 — corrected Haag-Kastler locality wall and causal-complement bridge

Worker: Claude Code (Claude Opus 5.5), workflow worker in worktree
`.worktrees/claude-hk-causal-locality-2026-11-07`, branch
`claude/claude-hk-causal-locality-2026-11-07`, base `ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `PhysProof-scratch/claude-loop-2026-11-07/specs/claude-hk-causal-locality-2026-11-07.md`
(units 1 and 2; the adversarial review's REVISED unit 2 followed where it differs).

Commits: `ee9f508ec` (first submission) and a fix-round commit on top of it (this README's
version). The fix round answers two adversarial reviews; see "Fix round" at the end.

## What landed

Two new modules, nothing else in the library changed.

| File | Lines | Grade |
|---|---|---|
| `PhysProof/Physics/QFT/Axioms/CausalComplementBridge.lean` | 292 | every theorem `assert_pure_kernel` (5) |
| `PhysProof/Physics/QFT/Axioms/LCQFTCausalLocality.lean` | 1148 | 19 declarations `assert_pure_kernel`, 27 `assert_no_sorry` (inherit LCQFT placeholder axioms) |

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
| `CausalGlobHyp` | 230 | `GlobHypSpacetime.{0}` plus a causal order on its points, as data (shape (c)). |
| `CausalGlobHyp.Prec` / `.Sep` / `.SepRegions` | 235 / 239 / 244 | The object's own causal order, separation, region separation. |
| `CausalEmbedding` | 251 | `LocMorphism` that preserves and reflects the causal order. |
| `CausalEmbedding.id` / `.comp` | 259 / 265 | Category structure. |
| `LocCovMonoidFunctor` | 282 | Monoid-valued functor, pushes are monoid homs. |
| `LocCovMonoidQFT` | 313 | Adds Einstein causality keyed on causal separation. NO time-slice field (see the caveat below). |
| `CausalGlobHyp.mink` / `.region` | 323 / 329 | Minkowski space and its regions as causal objects. |
| `CausalEmbedding.regionEmbed` / `.regionIncl` / `.symMorph` / `.symOnRegion` | 334 / 341 / 348 / 355 | Region embeddings, inclusions, causal symmetries. |
| `traceRel` / `traceCon` / `TraceAlg` / `tracePush` | 525 / 529 / 533 / 557 | The spacelike trace monoid and its pushforward. |
| `traceQFT` | 612 | The trace-monoid model of `LocCovMonoidQFT`. |
| `freeFunctor` | 858 | Mutant: free monoids, every functor field, no causality. |
| `CausalGlobHyp.ofMixin` | 979 | Objects from the s799 `CausalOrderOn` mixin. |
| `TraceModel.ptA`, `ptB`, `detGen`, `detect`, `detectQ` | 628-682 | Witness points and the timelike-pair detector. |
| `TraceModel.pointGen`, `pointCount`, `pointCountQ` | 694-718 | The point-`p` counter, on letters, words and traces (fix round; replaces the `ptB`-only counter). |
| `TraceModel.timeSlab` | 746 | The open slab `|t| < 1` (fix round). |

Headline theorems:

| Declaration | Line | Plain statement |
|---|---|---|
| `haagKastler_is_lcqft_on_minkowski_local` | 409 | **The corrected wall.** For every `LocCovMonoidQFT`, the Minkowski region net has isotony as a law (3 clauses), Haag-Kastler locality at full grade (observables of spacelike-separated regions commute after embedding), and covariance over causal symmetries. |
| `haagKastler_is_lcqft_on_minkowski_local_hkLocality` | 454 | The locality clause with `HKTheory.locality`'s exact hypothesis `O₂ ⊆ causalComplement O₁`. |
| `locCovMonoidFunctor_isotony_covariance` | 465 | Honest accounting: the isotony and covariance clauses hold for every `LocCovMonoidFunctor`, causality field or not. |
| `trace_causality` | 587 | Einstein causality holds in the trace model (pure kernel). |
| `locCovMonoidQFT_nonempty` | 620 | The class is inhabited by `traceQFT`. |
| `trace_mink_timelike_noncomm` | 781 | Non-vacuity: in `traceQFT` the generators of the timelike pair `0`, `(1,0,0,0)` do not commute, so `A(Minkowski)` is non-commutative. |
| `trace_refutes_range_keyed` | 810 | `{ptA}`, `{ptB}` have disjoint embedded ranges, yet their embedded generators do not commute. |
| `trace_refutes_range_keyed_field` | 831 | The range-keyed causality field (the LCQFT.lean TODO) is false in `traceQFT`. |
| `einsteinCausality_of_range_keyed` | 843 | (fix round) For every `LocCovMonoidFunctor`, the range-keyed field implies the corrected one (causally separated ranges are disjoint, by reflexivity of the order). With the previous row, the corrected field is strictly weaker. |
| `freeFunctor_fails_locality` | 868 | Mutant control: without causality, the locality clause fails on `{0}`, `{(0,1,0,0)}`. |
| `trace_push_not_surjective_of_notMem` | 893 | (fix round) In `traceQFT`, if `p ∉ O` then `A(O) → A(Minkowski)` is not surjective. |
| `trace_push_surjective_iff` | 909 | (fix round) In `traceQFT`, `A(O) → A(Minkowski)` is surjective iff `O = Set.univ`. |
| `trace_violates_timeSlice` | 940 | (fix round) For ANY predicate `IsCauchy` on causal embeddings that accepts the embedding of some region `O ≠ Set.univ`, the time-slice axiom "every `IsCauchy` push is surjective" is false in `traceQFT`. |
| `trace_timeSlab_not_surjective` | 951 | (fix round) The open slab `|t| < 1` contains the hyperplane `t = 0` and is causally convex, yet its push in `traceQFT` is not surjective: a correctly keyed time-slice axiom fails too. |
| `trace_local_not_surjective` | 970 | The degenerate U46-009 `IsCauchyMorphism` holds for `regionEmbed {ptA}`, and its push is not surjective. Only the first conjunct is U46-009-specific; the second is an instance of `trace_push_not_surjective_of_notMem`. |
| `mink_eq_ofMixin` / `region_eq_ofMixin` | 985 / 989 | Shape (c) consumes the approved shape (a) by `rfl`. |
| `isCausalSymmetry_dilation` / `dilation_not_isometric` | 1000 / 1019 | Boundary guard: `x ↦ 2x` is a causal symmetry and not an isometry, so the covariance clause includes dilations (besides orthochronous Poincare maps; time reversal is not a causal symmetry). |

Helper theorems (all guarded): `CausalEmbedding.sep_map` 273, `CausalGlobHyp.mink_sepRegions_iff` 366,
`TraceModel.map_id_apply` 488, `TraceModel.map_comp_apply` 495, `TraceModel.commute_map_words` 504,
`traceCon_of_rel` 535, `trace_gen_commute` 540, `traceCon_le_ker` 547, `tracePush_coe` 560,
`tracePush_mk'` 565, `tracePush_id` 570, `tracePush_comp` 576, `TraceModel.ptA_precedes_ptB` 633,
`TraceModel.ptB_ne_ptA` 639, `TraceModel.detGen_commute` 649, `TraceModel.traceCon_mink_le_ker` 673,
`TraceModel.old_cauchy_holds_for_point` 687, `TraceModel.pointGen_commute` 701,
`TraceModel.traceCon_mink_le_ker_pointCount` 708, `TraceModel.pointCount_map_val` 721,
`TraceModel.pointCountQ_push_of_notMem` 731, `TraceModel.pointCountQ_gen` 738,
`TraceModel.timeZero_subset_timeSlab` 751, `TraceModel.timeSlab_causallyConvex` 759,
`TraceModel.ptB_notMem_timeSlab` 768.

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

## Axioms (measured, `probes/check_axioms_fix_round.out`)

Census of every non-internal constant of both modules with `collectAxioms`:
CausalComplementBridge 5 constants, 5 pure kernel; LCQFTCausalLocality 131 constants, 63 pure
kernel. `sorryAx`: 0 occurrences in any axiom set.

* Bridge: all five theorems `[propext, Classical.choice, Quot.sound]`.
* Wall, `_hkLocality`, `locCovMonoidFunctor_isotony_covariance`, `trace_refutes_range_keyed(_field)`,
  `einsteinCausality_of_range_keyed`, `freeFunctor_fails_locality`, the four time-slice
  theorems, `trace_local_not_surjective`: kernel three plus
  `IsGloballyHyperbolicP.placeholder`, `HasCauchySurfaceP.placeholder`,
  `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder`.
* `traceQFT`, `locCovMonoidQFT_nonempty`: `[propext, Quot.sound]` plus `CausallyConvexM.placeholder`,
  `PreservesOrientationM.placeholder` (no `Classical.choice`).
* `trace_mink_timelike_noncomm`, `mink_eq_ofMixin`: kernel three plus `HasCauchySurfaceP.placeholder`,
  `IsGloballyHyperbolicP.placeholder`.
* Also NOT pure kernel, although they are trace-monoid lemmas: `tracePush_id`, `tracePush_comp`
  (through `CausalEmbedding.id` / `.comp`, which use the `LocMorphism` default fields),
  `TraceModel.detGen_commute`, `TraceModel.traceCon_mink_le_ker`,
  `TraceModel.traceCon_mink_le_ker_pointCount`, `TraceModel.pointCountQ_push_of_notMem`,
  `TraceModel.pointCountQ_gen` (through `mink` / `region`). The first submission's summary
  wrongly grouped `tracePush_id` and `tracePush_comp` with the pure-kernel lemmas; the file's
  guards (`assert_no_sorry`) were already correct.
* Pure kernel: `CausalGlobHyp.Prec` / `.Sep` / `.SepRegions` / `.ofMixin`,
  `CausalEmbedding.sep_map`, the free-monoid lemmas, `traceCon_of_rel`, `trace_gen_commute`,
  `traceCon_le_ker`, `tracePush_coe`, `tracePush_mk'`, `trace_causality`, the witness-point and
  time-slab lemmas, `isCausalSymmetry_dilation`, `dilation_not_isometric`.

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
  the class is stated or proved (it is not initial: its trivial natural endomorphism makes maps
  out of it non-unique). What is true is per object: `TraceAlg M` is the monoid presented by
  the points of `M` with exactly the spacelike commutation relations, and `Con.lift` gives that
  presentation its universal property.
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
(`probes/check_axioms_fix_round.out`, walker using `value? (allowOpaque := true)`): 130 of the 131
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
`probes/check_axioms_fix_round.out`. The other bridge theorems reach 1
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

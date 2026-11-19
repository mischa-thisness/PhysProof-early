# s1063: the four LCQFT placeholders cannot be read as their textbook properties while their axioms stand

**Task:** `claude-lcqft-placeholder-intended-readings-2026-11-19` (session 1062 loop, wave 3;
Claude Code worker (Opus 5.5)). Base `1b787c6a0`. Toolchain `leanprover/lean4:v4.36.0-rc2`.

**Informs decision:** no continuity record holds an open decision on these four axioms. A
search of `JOURNAL/continuity/*.json` for `IsGloballyHyperbolicP`, `HasCauchySurfaceP`,
`CausallyConvexM` and `PreservesOrientationM` finds nothing. The nearest open decision is
**`s920-haag-kastler-restatement`** (`JOURNAL/continuity/6ac926b6-f126-426b-b9eb-518998adc6f3.json`).
It asks whether the Haag-Kastler wall should be retired, or replaced by an honest LCQFT layer
keyed on `CausalOrderOn`. Any such layer has to decide what to do with `IsCauchyMorphism`
(LCQFT.lean:383), whose conjuncts are `HasCauchySurfaceP` and `CausallyConvexM`, and with
the placeholder fields of `GlobHypSpacetime` and `LocMorphism`. The opaque census
(`META/s1062-opaque-placeholder-census`, which informs `s918-node-trust-kernel-census`) lists
these four among the 63 opaque-Prop axioms and leaves "whether an intended reading would
keep its axiom true" unexamined. This package examines that question for the four LCQFT
placeholders. Proposed decision id for the integrator to record:
**`s1063-lcqft-placeholder-retirement-route`** (question under "What it means" below).

**Kind:** META evidence. Not in the build. No in-tree statement, axiom, sorry, label or count
changes. Root import: none.

## The question

`PhysProof/Physics/QFT/Axioms/LCQFT.lean` declares four opaque Props, each asserted by an
axiom for every argument:

| Opaque (line) | Arguments | Axiom (line) | Used as the default of |
|---|---|---|---|
| `IsGloballyHyperbolicP` (126) | `carrier : Type*`, `dim : ℕ` | `.placeholder` (130) | `GlobHypSpacetime.isGloballyHyperbolic` |
| `HasCauchySurfaceP` (136) | `carrier`, `dim` | `.placeholder` (139) | `GlobHypSpacetime.hasCauchySurface` |
| `CausallyConvexM` (166) | `{M N : GlobHypSpacetime}`, `map : M.carrier → N.carrier` | `.placeholder` (170) | `LocMorphism.causallyConvex` |
| `PreservesOrientationM` (175) | `{M N}`, `map` | `.placeholder` (179) | `LocMorphism.preservesOrientation` |

The intended readings are stated in the tree itself:

* the `GlobHypSpacetime` docstring (lines 142-150): global hyperbolicity means "(1) no
  closed causal curves (strong causality), and (2) causal intervals J⁺(p) ∩ J⁻(q) are
  compact", and equivalently "M admits a Cauchy surface" (Bernal-Sánchez 2003);
* the `LocMorphism` docstring (lines 187-190): morphisms must preserve "1. The causal
  structure (order-preserving) … 3. Causal convexity";
* `PhysProof/Axioms/MathLibDebt.lean:1468-1477` and `:1546-1548`: causally convex region
  (O'Neill §14), Cauchy surface (Geroch 1970), global hyperbolicity (Bernal-Sánchez 2003),
  and "orientation-preserving condition for LCQFT spacetime morphisms" (Brunetti, Fredenhagen
  and Verch 2003, §2.1).

The retirement plan in the docstrings is "unfolding requires a pseudo-Riemannian metric
layer" (lines 124-125), and in `IsCauchyMorphism`'s docstring "once a real Lorentzian metric
lands, unfold the opaques and prove the real BFV condition". The question: can any of the
four be unfolded into its textbook meaning with its axiom kept?

**Finding:** no, for any of the four, under each reading tested here. No opaque takes a
metric, an order or a topology. The two map opaques see only the two skeletons and a bare
function, and their axioms assert them on every function. The two spacetime opaques see
only `(carrier, dim)`. Each Prop is carried by default, and each textbook property is
violated, by spacetimes and maps that are either in-tree objects (`minkowskiGlobHyp`,
`CausalGlobHyp.mink`, the s793 order) or are built here by applying in-tree constructors
(`minkowskiRegion`, `minkowskiRegionEmbed`, `causalSymmetryMorphism`, `CausalOrderOn`,
`CausalGlobHyp`, `CausalEmbedding.regionEmbed`) to new arguments: `{0, e₀}`, the puncture
`ℝ⁴ \ {e₀/2}`, `x ↦ -x`, parity, and chaotic orders. The specific morphisms, parity,
`minkLorentzian` and the chaotic spacetimes are new in this package. So every reading that
entails the property makes the axiom false. A later metric layer does not change this (prose, not checked). For
the spacetime opaques, the signature `(carrier, dim)` cannot see an added metric. For the map
opaques, the counterexamples stay in place under any enrichment of `GlobHypSpacetime` in
which `minkowskiGlobHyp` keeps its standard causal structure, as long as the axiom still
quantifies over every map.

## What is proved

File: `LCQFTPlaceholderReadings.lean`, namespace `PhysProof.S1063LCQFTReadings`, 101
declarations plus 5 `example`s. **60 are pure kernel**: `#print axioms` shows at most
`propext`, `Classical.choice` and `Quot.sound`, and each has an `assert_pure_kernel` guard.
**41 use project axioms.** Each of these 41 builds or mentions a concrete `GlobHypSpacetime`
value, which cannot be written without `IsGloballyHyperbolicP.placeholder` and
`HasCauchySurfaceP.placeholder`, because the field types are opaque. Some also build a
`LocMorphism`, which adds `CausallyConvexM.placeholder` and `PreservesOrientationM.placeholder`.
Each of the 41 axiom lists is pinned exactly by `#guard_msgs` on `#print axioms`. The file
imports `PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`.

The table marks each declaration PK (pure kernel), GH (the two `GlobHypSpacetime` axioms) or
GH+X (those two plus axiom X; "all 4" means all four placeholders).

| Declaration | Axioms | Statement (informal) |
|---|---|---|
| `minkowskiPrecedes_antisymm` | PK | `x ≼ y ≼ x → x = y` for the s793 order. **Not new**: transported from the in-tree `PoissonMinkowskiCausalSet.precedes_antisymm` (on `EuclideanSpace ℝ (Fin 4)`) along `WithLp.toLp`. |
| `isAntisymmOrder_iff_not_closedLoop`, `minkowski_isAntisymmOrder` | PK | Antisymmetry ⇔ no closed causal loop (two distinct mutually related points). The s793 order has none. |
| `timeOnly_not_antisymm` | PK | Twin of M2: the time clause `x₀ ≤ y₀` alone is not antisymmetric. The Lorentz clause makes the order causal. |
| `pairAB_not_causallyConvex` | PK | `{0, e₀}` is not causally convex: `0 ≼ e₀/2 ≼ e₀` and `e₀/2 ∉ {0, e₀}`. |
| `timeSlab_isCausallyConvex`, `univ_isCausallyConvex`, `singleton_isCausallyConvex` | PK | Positive controls. The slab is the in-tree `timeSlab_causallyConvex`. The singleton case uses antisymmetry. |
| `pairEmbed_image_not_causallyConvex` | all 4 | The `LocMorphism` that the in-tree constructor `minkowskiRegionEmbed` gives at `{0, e₀}` carries `CausallyConvexM` (its own field) and has a non-convex image. |
| `causalEmbedding_reflects_but_image_not_convex` | all 4 | The causal embedding that the in-tree constructor `CausalEmbedding.regionEmbed` gives at `{0, e₀}` preserves and reflects the order, and its image is not convex. Order reflection, which `LCQFTCausalLocality` calls the "shadow" of convexity, is strictly weaker. |
| **`convexityReading_not_universal`** | GH | For EVERY `P` on maps into `minkowskiGlobHyp`: if `P f` entails convexity of `range f`, then `P` fails on some injective map. |
| `causallyConvexM_universal_reading_incompatible` | GH | "`CausallyConvexM` holds on all injective maps" and "it entails convex image" are jointly refutable, without `CausallyConvexM.placeholder`. |
| **`causallyConvexM_convexityReading_false`** | GH+`CausallyConvexM` | With the current axiom, `CausallyConvexM f` does not entail convexity of `range f`. |
| `neg_precedes_iff` | PK | `-x ≼ -y ↔ y ≼ x`, for all `x y`. |
| `negMorphism`, `negIsometric` | all 4 | `x ↦ -x` as a `LocMorphism`, and as an `IsometricLocMorphism` of `minkLorentzian` (Minkowski space with interval `⟪x-y, x-y⟫`; GH; built here, since the tree's only `LorentzianGlobHypSpacetime` is `timelikeLine`). Both carry `PreservesOrientationM`. |
| **`timeOrientationReading_not_universal`** | PK | For EVERY `P` on self-maps of Minkowski space that entails "preserves `≼`", `P` fails on some injective Lorentz map. |
| **`preservesOrientationM_timeReading_false`** | GH+`PreservesOrientationM` | With the current axiom, `PreservesOrientationM` does not entail time-orientation preservation. |
| `parity_isLorentzMap`, `parity_isOrthochronous`, `parity_isCausalSymmetry`, `parityMatrix_det` | PK | Parity `x¹ ↦ -x¹` is an orthochronous Lorentz map and a causal symmetry, and `det = -1`. |
| `affineRep_unique`, `parity_not_detSign`, `neg_detSign`, `id_detSign`, `translation_detSign` | PK | `DetSignReading f` means every affine representation `f x = A x + a` has `0 < det A`. Parity fails it. `x ↦ -x` (det `(-1)⁴ = 1`), the identity and translations satisfy it. |
| `orientation_readings_independent` | PK | `x ↦ -x`: det reading yes, time reading no. Parity: time reading yes, det reading no. |
| **`detSignReading_not_universal`** | PK | For EVERY `P` that entails the det reading, `P` fails on some Lorentz causal symmetry. |
| **`preservesOrientationM_detReading_false`**, `preservesOrientationM_bfvReading_false` | GH+`PreservesOrientationM` | With the current axiom, `PreservesOrientationM` entails neither the det reading nor the conjunction "time orientation and det sign". |
| `isometric_orientation_readings_violated` | all 4 | `negIsometric` and `parityIsometric` (the latter built from the in-tree `causalSymmetryMorphism`) carry `PreservesOrientationM`. The first violates time orientation, the second the det sign. |
| `id_translation_bfv` | PK | Controls: the identity and every translation satisfy both readings. |
| `chaoticOrder_not_antisymm`, `chaotic_singleton_not_causallyConvex` | PK | The chaotic order (everything precedes everything) has closed loops on any type with two points. Under it, `{true}` is not convex (twin of M1). |
| `chaoticGlobHyp_props_and_loop` | GH | `(Bool, 2)` with the chaotic order: both placeholder Props hold, and `true ≼ false ≼ true`. |
| **`carrierDimReading_refuted`** | PK | For EVERY `P : Type → ℕ → Prop` with `P Bool 2`: `P α d` does not entail antisymmetry of every causal order on `α`. |
| `falseReading_entails_antisymm` | PK | Twin of M5: with `P = False` the entailment holds vacuously, so the hypothesis `P Bool 2` does real work. |
| **`globHypReading_not_universal`**, `isGloballyHyperbolicP_antisymmReading_false`, `hasCauchySurfaceP_antisymmReading_false` | GH | The same with the order attached through `CausalOrderOn`, and the instances at both opaques. |
| `minkowskiGlobHyp_order_blind` | GH | `minkowskiGlobHyp` carries the s793 order (antisymmetric) and admits the chaotic `CausalOrderOn` (not antisymmetric). No `P(carrier, dim)` true at Minkowski space entails antisymmetry of every attached order. |
| `minkChaotic_same_skeleton`, `mink_ne_minkChaotic`, **`noCarrierDimPredicate_decides_antisymm`**, `causalGlobHyp_antisymmReading_false` | GH | `CausalGlobHyp.mink` and `minkChaotic` have the same skeleton and are different objects. No `P(carrier, dim)` satisfies `P M.carrier M.dim ↔ antisymmetric M.order` for all `M : CausalGlobHyp`. |
| **`punctured_diamond_not_compact`** | PK | In `ℝ⁴ \ {e₀/2}` (subspace topology, restricted order), the causal diamond between `0` and `e₀` is not compact: `e₀/2` is a limit of diamond points `(1/2 + t, 0, 0, 0)`. |
| `minkowski_diamond_compact`, `minkowskiGlobHyp_diamondsCompact` | PK / GH | Positive control: every causal diamond of Minkowski space is compact. Transported from the in-tree `PoissonMinkowskiCausalSet.diamond_compact`. |
| `puncturedRegion_not_diamondsCompact`, **`compactDiamondReading_not_universal`**, `isGloballyHyperbolicP_compactDiamondReading_false`, `hasCauchySurfaceP_compactDiamondReading_false` | GH | The punctured region carries both placeholder Props, and its in-tree order has a non-compact diamond. No `P(carrier, dim)` true there entails compact diamonds on every Minkowski region. This part uses no chaotic order. |

The 5 `example`s instantiate the results on concrete cases. Among them: the in-tree
`canonical_covariance` applied to parity, which shows that the canonical net's covariance
clause transports along a spatial reflection; the generic convexity theorem applied to the
reading "the image is convex" itself; and `carrierDimReading_refuted` applied at
`IsGloballyHyperbolicP` through its axiom.

### The mechanism in one paragraph

An axiom of the form `∀ map, CausallyConvexM map` assigns the Prop to every map at once, so
it holds for the maps that break convexity as well. The inclusion of the two events
`0` and `e₀ = (1, 0, 0, 0)` is injective, hence a `LocMorphism`, but the event `e₀/2` sits on
the worldline between them and is missing from the image. `x ↦ -x` is an injective isometry
that swaps past and future, and parity keeps past and future but mirrors space. For the two
spacetime predicates, the opaque sees `(carrier, dim)` and nothing else. A chaotic order on
the same carrier, or a puncture that leaves the carrier type a set of points like any other,
changes the causal structure without changing the arguments the opaque can see.

## What it means for the retirement (options, prose, not checked)

1. **"Unfold the opaque and keep the axiom" is refuted for all four.** Here "unfold" means
   unfolding into a meaning that entails the tested property: causal convexity of the image
   in the target's attached order; preservation of `MinkowskiPrecedes` or a positive
   determinant; antisymmetry of the attached order (no closed causal loops); compactness of
   the attached order's diamonds. Kept as an axiom, the unfolded opaque would make the
   environment inconsistent. Enriching `GlobHypSpacetime` with a metric later would not
   change this (prose, not checked). For the map opaques, as long as `minkowskiGlobHyp`
   keeps its standard causal structure, the inclusion of `pairAB` would still exist, and an
   axiom over every map would still cover it. For the spacetime opaques, the signature
   `(carrier, dim)` still could not see the metric.
2. **Routes that survive** (options for Mischa). Prior observation: the 2026-09-03 audit
   finding `U46__audit-008` (`META/audit-2026-09-03/raw/findings/U46__audit.jsonl`, line 8)
   already called these four axioms "of the vacuous-axiom class" and proposed retiring
   `CausallyConvexM.placeholder` first, by defining causal convexity in the order form over
   `CausalOrderOn` and proving it for `minkowskiRegionEmbed` of causally convex regions. That
   is route (b)/(c) below. This package supplies kernel evidence for that informal
   observation; it does not originate the proposal. (a) Keep the opaque + axiom pairs as they
   are. They are consistent, since each opaque stores `True` (census), but they carry no
   content. The docstrings and `MathLibDebt` comments that call them "global hyperbolicity",
   "causal convexity" and "orientation-preserving" would then need to say that they cannot
   be unfolded while the axiom stands. (b) Re-type each opaque so that it takes the
   structure it talks about (an order, a metric, a topology), and drop the axiom or restrict
   it to the inputs where the property is a theorem. Every construction site would then owe
   a proof. On present evidence, `minkowskiRegionEmbed {0, e₀}` and `negMorphism` would be
   rejected, and the region and symmetry constructors of `CausalMixin` and
   `LCQFTCausalLocality` would need hypotheses. (c) Move the content to the order-carrying
   layer that already exists: `CausalGlobHyp` / `CausalEmbedding` carry the order as data.
   `causalEmbedding_reflects_but_image_not_convex` shows that their `reflect_prec` field is
   not convexity, so a convexity field would have to be added there. Nothing here decides
   among (a)-(c).
3. **`IsCauchyMorphism` and the time-slice field.** U46-009 already found that
   `IsCauchyMorphism` reduces to "nonempty image" (and `LCQFTCausalLocality`'s
   `old_cauchy_holds_for_point` shows it for a point). This package shows the matching fact
   for the two conjuncts that look contentful. Under the current axioms, `CausallyConvexM`
   and `HasCauchySurfaceP` are not merely unproved: they cannot be given their BFV meaning
   at all. So a repaired time-slice axiom cannot be obtained by unfolding them. It needs
   new, structure-taking predicates.
4. **Physically.** A `LocMorphism` is meant to embed a smaller spacetime into a larger one
   as a self-contained laboratory: nothing can leave it and come back (causal convexity),
   and past and future and handedness are kept (orientation). The placeholders put this seal
   on every injective map: on a lab made of two events with the worldline between them
   removed, on the map that runs time backwards, on the mirror. Likewise "globally
   hyperbolic" is stamped on a two-point world where each point is in the other's past, and
   on Minkowski space with a point removed, where a causal diamond loses its tip-to-tip
   compactness. The axioms are consistent only because they say nothing.

## What is NOT proved

* **No axiom and no opaque is shown false or inconsistent.** With the opaques left opaque,
  each can be modelled by `True` (the census records the stored value), and then every
  axiom holds. That argument is metatheoretic, not kernel-checked. Only the readings that
  entail the tested properties are refuted.
* **The textbook definitions are not formalized.** The tree has no causal curves, no
  Lorentzian manifolds and no Cauchy surfaces. The links from each textbook notion to the
  property tested in Lean are standard but prose, not checked here. (i) Curve-causal-convexity
  implies the order form `IsCausallyConvex`: if `x ≼ z ≼ y`, the broken causal line
  `x → z → y` is a causal curve with endpoints in the set. (ii) "No closed causal curves"
  implies antisymmetry of `J⁺`: distinct `x ≼ y ≼ x` concatenate to a closed causal curve.
  (iii) Global hyperbolicity includes compact diamonds (the in-tree docstring's clause (2)).
  (iv) A Cauchy surface implies global hyperbolicity (Geroch 1970). (v) BFV morphisms
  preserve orientation and time orientation (Brunetti, Fredenhagen and Verch 2003, §2.1,
  cited through `MathLibDebt.lean`, not re-read in this run).
* **The punctured spacetime's own order.** The in-tree region order is the ambient order
  restricted, while the textbook `J⁺` of `ℝ⁴ \ {p}` is defined by causal curves inside the
  punctured space. For the endpoints used, the two diamonds agree (prose, not checked): `p =
  e₀/2` is timelike to both `0` and `e₀`, so no null segment from `0` or into `e₀` passes
  through `p`, and timelike connections can be bent around `p`. So the intrinsic diamond is
  the ambient diamond minus `p`, which is the set shown non-compact.
* **Where the orders come from.** Every concrete causal order the tree itself attaches is
  antisymmetric: the s793 instance (`minkowski_isAntisymmOrder`) and its restrictions to
  regions through `HasCausalOrder.instSubtype` (a restriction of an antisymmetric relation is
  antisymmetric; immediate, not stated as a separate lemma). The tree's other
  order-attaching declarations (`CausalOrderOn.toHasCausalOrder`, `CausalGlobHyp.ofMixin`)
  are generic. So Part E's causality refutation rests on a newly attached chaotic order. It
  is type-legal (`CausalOrderOn` and `CausalGlobHyp` accept any preorder, `HasCausalOrder`'s
  docstring allows closed causal curves, and `LocCovMonoidQFT` quantifies over every
  `CausalGlobHyp`), but no in-tree spacetime carries it. Part F is the global-hyperbolicity
  refutation that uses the tree's own order and topology.
* **Readings that ignore the attached structure are not covered.** For the spacetime
  opaques, a reading phrased through structure the tree does not attach (say, an order
  chosen per carrier type by `Classical.choice`) can be consistent with the axiom. It would
  constrain nothing that `CausalOrderOn`, `CausalGlobHyp` or the LCQFT layer uses.
* **Universes.** The counterexamples live in universe 0, and the readings are stated there.
  A universe-polymorphic reading restricts to universe 0 and is covered. Nothing is
  instantiated at other universes.
* **Topology.** Part F uses Minkowski regions with the subspace topology of `Fin 4 → ℝ`.
  The opaques take no topology, and no topology is attached to a general `GlobHypSpacetime`.
* **The s920 draft** `META/s920-structure-census/LocMorphism/P1_structure.lean` was not used
  or ported: its `STATUS.md` says nothing there may be cited. Everything here was rebuilt.
* No in-tree statement, axiom, sorry, label or count changes. Nothing is retired or
  relabelled.
* **Live-feed wording.** Two first-round live-feed events overstate "in-tree" in the way
  corrected above, and cannot be edited: the `proved` event says the readings are "refuted
  on in-tree objects", and the `code` event calls `negMorphism` and parity "in-tree
  LocMorphisms". The accurate statement is the one in "Finding" above: in-tree objects, or
  in-tree constructors applied to new arguments. The `code` event's counts (100/60/40)
  predate one added theorem; the current counts are 101/60/41. The two first-round commit
  messages, already pushed, use the same wording: 0b87224fc ("in-tree Minkowski maps break
  each textbook reading", "exhibits in-tree objects that carry each Prop") and d07b533a6
  ("any in-tree object that violates a textbook property"). So does the first-round
  `strategy` event ("build in-tree Minkowski maps"). For all three, the accurate statement
  is again the one in "Finding". The `code` event's analogy also says that `x ↦ -x` "keeps
  handedness". It does not: `x ↦ -x` is PT, which keeps the determinant sign (the spacetime
  orientation of Part D) and reverses both time orientation and spatial handedness. One
  correction event covering these was emitted in review round 2.

## Negative controls (`controls/`, each expected to FAIL; not part of the evidence build)

Each control imports the main module (built with `--olean`).

| Mutant | Change | Observed failure | Twin (proved in main file) |
|---|---|---|---|
| `M1ChaoticSingleton` | run `singleton_isCausallyConvex`'s proof under the chaotic order on `Bool` | `unsolved goals case false … ⊢ False` | `chaotic_singleton_not_causallyConvex` |
| `M2TimeOnlyAntisymm` | antisymmetry with the Lorentz clause dropped | `linarith failed to find a contradiction` at coordinates 1, 2 and 3 (`a✝ : x 1 < y 1 ⊢ False`) | `timeOnly_not_antisymm` |
| `M3NegOrthochronous` | prove the time reading for `x ↦ -x` by parity's route (Lorentz map + orthochronous) | `linarith failed … hu : FuturePointingCausal u, a✝ : -u 0 < 0 ⊢ False` (orthochronicity, the only false step) | `neg_not_timeOrientation` |
| `M4ParityDetPositive` | claim `0 < det parityMatrix` | `unsolved goals ⊢ False` after `norm_num` on `0 < -1` | `parityMatrix_det`, `parity_not_detSign` |
| `M5DropReadingHypothesis` | drop `hP` from `globHypReading_not_universal` | `unsolved goals … ⊢ P chaoticGlobHyp.carrier chaoticGlobHyp.dim` | `falseReading_entails_antisymm` |
| `M6GuardInstrument` | `assert_pure_kernel` on `causallyConvexM_convexityReading_false` | `assert_pure_kernel failed: … [PhysProof.LCQFT.CausallyConvexM.placeholder, …HasCauchySurfaceP.placeholder, …IsGloballyHyperbolicP.placeholder]` | (instrument) |
| `M7GuardMsgsPin` | pin that declaration's axiom list without `CausallyConvexM.placeholder` | `❌️ Docstring on #guard_msgs does not match generated message` with diff exactly `+ CausallyConvexM.placeholder` | (instrument) |

M1-M5 each fail at the mathematically false or missing step, not on a type error, and the main
file proves the twin. M6 and M7 are instrument checks: they show that the 60
`assert_pure_kernel` guards and the 41 `#guard_msgs` pins detect the project axioms. M7's
first version failed for a second reason as well: printed names are qualified relative to
the open namespaces, and the control did not open `PhysProof.LCQFT`. Now it opens the same
namespace as the main file, so the diff is only the dropped axiom.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1063-lcqft-placeholder-intended-readings/LCQFTPlaceholderReadings.lean --olean
# then each control (expected exit 1):
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1063-lcqft-placeholder-intended-readings/controls/M1ChaoticSingleton.lean
```

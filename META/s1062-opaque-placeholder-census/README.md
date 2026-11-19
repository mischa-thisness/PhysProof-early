# s1062: census of the opaque-placeholder axioms

**Task:** `claude-opaque-placeholder-census-2026-11-16` (session 1062, Claude Code worker
(Opus 5.5)). Base `d1e7780fc`. Toolchain `leanprover/lean4:v4.36.0-rc2`.
**Informs decision:** `s918-node-trust-kernel-census` (open; `JOURNAL/continuity/500f4476-e401-497a-a27d-9eda14e9ecbd.json`):
whether node trust levels should be recomputed from the kernel axiom closure. No open
decision is about the opaque placeholders as such; this is the nearest, because a closure
recompute would count every placeholder below as kernel impurity. It also completes the
s919 axiom sweep (`META/s919-scope/axiom-sweep/DIGEST.md`), which checked 3 opaque-Prop
axioms by hand (`qd-pregeo/OpaquePropAxioms.lean`) and the two Lie-algebra-valued form
placeholders (`gauge-positive/GaugePlaceholders.lean`).
**Kind:** META evidence. Not in the build, not a gate or detector. No in-tree statement,
label, ledger, sorry or count changes. Root import: none.

## The question

60 of the 91 live axioms are named `*.placeholder`. Each is meant to be an opaque Prop with
an axiom that asserts it. Is that what each one is, judged from the kernel environment and
not from the name? Is each consistent with the rest of the library? Does it carry any
content as typed? Which structure fields does it make automatic?

## What the instrument found

`OpaquePlaceholderCensus.lean` imports `PhysProof` and walks `env.constants` (it does not
read `allLiveAxiomItems` as its source). A project axiom is an `axiomInfo` constant
declared in a `PhysProof` / `PhysProof.*` module, with the `native_decide` auxiliaries
counted apart. Each type is classified syntactically (`forallTelescope`, no reduction):

| Class | Meaning | Count |
|---|---|---|
| (i) opaque-own-binders | `∀ x₁ … xₙ, C x₁ … xₙ` with `C` an `opaque`, applied to exactly the axiom's binders, in order | **63** |
| (i') opaque-other-args | a proposition headed by an `opaque` applied to anything else | 1 (`weakN_through_adapter`) |
| (ii) data | the type is not a proposition | 6 |
| (iii) other | every other proposition | 21 |
| total project axioms | | **91** |
| `native_decide` auxiliaries (not in the 91) | | 32 |

Cross-checks, all exact (`CENSUS-SUMMARY` in `census.out`):

* The environment's 91 short names equal the 91 names of `.axiom-stratification.json`
  (base `d1e7780fc`, read from the working tree, identical to `git show HEAD:`) and the 91
  of `PhysProof.Axioms.allLiveAxiomItems`, in both directions.
* The 60 `*.placeholder` names of the JSON are exactly the class-(i) axioms whose name ends
  in `.placeholder`. No `*.placeholder` axiom falls outside class (i).
* Class (i) has 3 more members, the bare opaque Props s919 checked:
  `strong_qd_implies_approx_sbs`, `order_plus_number_eq_geometry`,
  `bekenstein_constrains_causet_size`. So the instrument's count is 63 = 60 + 3.
* 48 of the 63 have no binders at all: the axiom asserts one fresh propositional constant
  (`BootstrapHolds`, `HolographicPrincipleHolds`, ...), and its statement mentions no
  physical object. 45 of those 48 have exactly one direct user. For 44 of them it is a
  theorem whose statement is exactly the opaque Prop (for example
  `the_bootstrap : BootstrapHolds`). The 45th user is `grand_unified_bootstrap`, which
  uses `BekensteinVerificationBoundHolds.placeholder` for one conjunct. The 3 s919 axioms
  have no user.
* Every one of the 64 opaques heading a class-(i) or (i') axiom stores the value
  `fun xs => @default Prop instInhabitedProp`, which is `True`.
* Class (ii) holds three predicate declarations (`IsDefEq` and the two SheafOfSorries
  falsifiers, axioms whose type ends in `Prop`) and three data constants
  (`OSHamiltonian_axiom`, `cubitt_perez_wolf_encoding`, `borchers_wightman_hk_net`).
  Classes (ii) and (iii) are outside this item and are only listed.

## What is kernel-checked (the file fails to compile if any of it fails)

For each of the 63 class-(i) axioms and the one class-(i') axiom `A : ∀ xs, C args`:

1. **Not closed trivially.** `intros; exact trivial` does not close `A`'s type, and the
   kernel rejects `fun xs => True.intro` at that type with "declaration type mismatch".
   `OpaquePlaceholderExamples.lean` repeats this literally, one `example` per class-(i)
   axiom, with `fail_if_success (intros; exact trivial)` and
   `fail_if_success (intros; exact True.intro)` and then `exact @A`. The goal is
   `type_of% @A`, so nothing is retyped by hand.
2. **Model.** With `C` replaced by its stored kernel value and beta-reduced, the same script
   closes the goal and the kernel accepts `fun xs => True.intro`. The proof is added as
   `PhysProofMeta.OpaquePlaceholderCensus.model.<A>`. Its `collectAxioms` contains no
   project axiom. 57 of the 64 have no axioms at all. 7 (`KillingFormNegativeDefinite`,
   `LieAlgValued1Form/2FormIsSmooth`, `LieGroupRepIsSmooth`, `HauptvermutungHolds`,
   `MalamentTheoremHolds`, `WickTwoPointCompatible`) show the standard three, which come
   from Mathlib structures named in the statement.
3. **Readers.** For every other project axiom, and for the 32 `native_decide` auxiliaries,
   the file computes the dependency closure of the axiom's type: the types of all
   constants, the values of definitions, the constructors of inductive types, and the
   inductive of a constructor or recursor. Opaque and theorem values are not followed.
   Only project constants are expanded. The scan finds:
   * `IsGloballyHyperbolicP` and `HasCauchySurfaceP` are read by
     `CausallyConvexM.placeholder` and `PreservesOrientationM.placeholder`, through
     `GlobHypSpacetime` in their binders. Both readers are class (i) themselves.
   * `LieAlgValued1FormIsSmooth` is read by the private `gribov_no_global_gauge_axiom`,
     through `ConnectionForm`. This is the only reader of a class-(i) opaque outside class
     (i).
   * `AgreesWithLean4Lean`, the opaque of the class-(i') axiom, is read by the other three
     `*_through_adapter` axioms.
   * The other 60 class-(i) opaques are read by no other axiom.
4. **Joint models for the two outside readings.**
   `joint.gribov_admissible_false`: the Gribov axiom with
   `GribovAdmissibleTopology := False` is proved by `intros; contradiction`. Its axioms are
   the standard three plus `LieAlgValued1FormIsSmooth.placeholder`. That placeholder comes
   from constants in the statement (the gauge-slice notion is built from connections
   whose smoothness field defaults to it). The Gribov axiom itself is not among them.
   `joint.adapter_false.*`: all four adapter axioms with `AgreesWithLean4Lean := False`.
   No axioms at all, which reproduces s919's `adapterTheory_empty`.
5. **Locality.** Let R be the 65 reinterpreted opaques (63 class-(i), plus
   `GribovAdmissibleTopology` and `AgreesWithLean4Lean`). Let Q be the 68 axioms re-proved
   under that reading (63 + Gribov + 4 adapters). None of the 23 remaining project axioms,
   and none of the 32 `native_decide` auxiliaries, has a member of R in its dependency
   closure (`CENSUS-LOCALITY`).

## What follows at the meta level (not kernel-checked)

This part rests on the standard reading of Lean's kernel: an `opaque` is a typed atom, no
typing rule uses its stored value, so a model may interpret it as any element of its type.

* **Consistency, relative to the rest.** Take any model of the 23 remaining project axioms
  plus the 32 `native_decide` auxiliaries, with opaques read freely. Reread every class-(i)
  opaque as the constant `True` family, and `GribovAdmissibleTopology` and
  `AgreesWithLean4Lean` as `False`. By item 5, none of the 23 + 32 changes truth value. The
  68 re-proved axioms become true: their conclusion is `True`, or a hypothesis is `False`.
  Those re-proofs inspect nothing else, so they survive the change in meaning of
  `GlobHypSpacetime`, `ConnectionForm` and the rest. So the full library is consistent if
  the 23 + 32 are. This census does not touch the consistency of the 23; for several of
  them, see the s919 DIGEST.
* **No content as typed.** Let φ be a statement whose dependency closure avoids R. If φ is
  provable from the full environment, then φ holds in every such model of the 23 + 32. In
  this sense the 63 placeholders say nothing about anything except their own opaques.
  Statements whose closure does reach a class-(i) opaque (anything about a
  `GlobHypSpacetime` or a `LieGroupRep`, for example) are outside this argument. For those,
  the census records only that the placeholder fills the field for every input.
* **Not provable without itself.** Items 1 and 2 are evidence that `A` is unprovable
  without itself, not a proof. A proof would exhibit a model of the other axioms that
  refutes `A`, for instance by reading `C` as the constant-`False` family. That needs an
  instance of `A`'s binders and a locality argument like the one above. Neither is done
  here.

## What it means for `s918-node-trust-kernel-census`

63 of the 91 project axioms would count as "kernel impurity" in a closure-based trust
recompute. Yet each becomes a theorem, with no project axiom, once its opaque is read as its
own stored value (`True`). 62 of the 63 are read by no axiom outside class (i). The
exception, `LieAlgValued1FormIsSmooth` (read by the Gribov axiom), has a checked joint
model. Whether
a recompute should weigh these 63 like the 28 others (for example as a separate tier) is the
owner's decision. This census supplies the classification and does not move any count,
label or tier.

## The 63 class-(i) axioms

Generated from the `CENSUS-I` and `CENSUS-AXIOM` lines of `census.out`. Every row passed
items 1 and 2. "Direct value users" counts the project constants whose value names the
axiom, including auxiliary `_proof_n` terms and default-value functions. "Read by
another axiom" comes from item 3.

| # | Axiom (short name) | Module | Binders | Direct value users | Defaulted fields | Read by another axiom |
|---|---|---|---|---|---|---|
| 1 | `BarrettCraneAmplitudeHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 2 | `BDActionContinuumLimitHolds.placeholder` | Foundations.Pregeometry.BenincasaDowkerAction | 0 | 1 | - | - |
| 3 | `bekenstein_constrains_causet_size` | Foundations.Pregeometry.CausalSet | 0 | 0 | - | - |
| 4 | `BekensteinVerificationBoundHolds.placeholder` | Targets.GrandUnification | 0 | 1 | - | - |
| 5 | `BitCountDeterminesDimensionHolds.placeholder` | Foundations.Pregeometry.DimensionalEmergence | 0 | 1 | - | - |
| 6 | `BitsToGeometryHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 7 | `BondIsBekenstein.placeholder` | Foundations.Pregeometry.TensorNetwork | 1 | 1 | - | - |
| 8 | `BootstrapHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 9 | `BoussoBoundHolds.placeholder` | Targets.HolographicEntropy | 0 | 1 | - | - |
| 10 | `CasiniBoundHolds.placeholder` | Targets.HolographicEntropy | 0 | 1 | - | - |
| 11 | `CausallyConvexM.placeholder` | Physics.QFT.Axioms.LCQFT | 3 | 11 | `LocMorphism.causallyConvex` | - |
| 12 | `CdtPhaseStructureHolds.placeholder` | Foundations.Pregeometry.CausalDynamicalTriangulations | 0 | 1 | - | - |
| 13 | `CdtSpectralDimensionReductionHolds.placeholder` | Foundations.Pregeometry.CausalDynamicalTriangulations | 0 | 1 | - | - |
| 14 | `CheegerMullerSchraderHolds.placeholder` | Foundations.Pregeometry.ReggeCalculus | 0 | 1 | - | - |
| 15 | `ConnesTraceFormulaHolds.placeholder` | Targets.RiemannHypothesis | 0 | 1 | - | - |
| 16 | `ConstructorRetainsAbility.placeholder` | Foundations.ConstructorTheory.Task | 3 | 5 | `Constructor.retains_ability` | - |
| 17 | `ContinuumLimitImpliesPoincareHolds.placeholder` | Physics.QFT.Constructive.SymmetryRecovery | 0 | 1 | - | - |
| 18 | `ElitzurTheoremHolds.placeholder` | Physics.GUT.SymmetryBreaking | 0 | 1 | - | - |
| 19 | `EntanglementIsGeometryHolds.placeholder` | Targets.HolographicEntropy | 0 | 1 | - | - |
| 20 | `EPRLAmplitudeHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 21 | `FmsMechanismHolds.placeholder` | Physics.GUT.SymmetryBreaking | 0 | 1 | - | - |
| 22 | `GeometryToGravityHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 23 | `GravityToMatterHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 24 | `HartleHawkingNoBoundaryHolds.placeholder` | Physics.Quantum.WheelerDeWitt | 0 | 1 | - | - |
| 25 | `HasCauchySurfaceP.placeholder` | Physics.QFT.Axioms.LCQFT | 2 | 7 | `GlobHypSpacetime.hasCauchySurface` | class (i): `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder` |
| 26 | `HauptvermutungHolds.placeholder` | Foundations.Pregeometry.FaithfulEmbedding | 4 | 1 | - | - |
| 27 | `HolographicPrincipleHolds.placeholder` | Targets.HolographicEntropy | 0 | 1 | - | - |
| 28 | `IsGloballyHyperbolicP.placeholder` | Physics.QFT.Axioms.LCQFT | 2 | 6 | `GlobHypSpacetime.isGloballyHyperbolic` | class (i): `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder` |
| 29 | `IsPerfectHaPPY.placeholder` | Foundations.Pregeometry.TensorNetwork | 3 | 2 | `HaPPYCode.isPerfect` | - |
| 30 | `ItFromBitHandlesContinuousSymmetriesHolds.placeholder` | Physics.QFT.Constructive.SymmetryRecovery | 0 | 1 | - | - |
| 31 | `KillingFormNegativeDefinite.placeholder` | Algebra.LieGroup.CompactSimple | 5 | 1 | - | - |
| 32 | `KleitmanRothschildHolds.placeholder` | Foundations.Pregeometry.FaithfulEmbedding | 1 | 1 | - | - |
| 33 | `LawWithoutLawHolds.placeholder` | Foundations.Pregeometry.DimensionalEmergence | 0 | 1 | - | - |
| 34 | `LieAlgValued1FormIsSmooth.placeholder` | Geometry.FiberBundle.Connection | 7 | 7 | `LieAlgValued1Form.smooth` | other: `gribov_no_global_gauge_axiom` (private) |
| 35 | `LieAlgValued2FormIsSmooth.placeholder` | Geometry.FiberBundle.Curvature | 7 | 4 | `LieAlgValued2Form.smooth` | - |
| 36 | `LieGroupRepIsSmooth.placeholder` | Algebra.LieGroup.Representations | 7 | 6 | `LieGroupRep.smooth` | - |
| 37 | `MalamentTheoremHolds.placeholder` | Foundations.Pregeometry.FaithfulEmbedding | 3 | 1 | - | - |
| 38 | `MeraEntanglementAreaLawHolds.placeholder` | Foundations.Pregeometry.TensorNetwork | 0 | 1 | - | - |
| 39 | `MontgomeryPairCorrelationHolds.placeholder` | Targets.RiemannHypothesis | 0 | 1 | - | - |
| 40 | `MyrheimMeyerDimensionHolds.placeholder` | Foundations.Pregeometry.Sprinkling | 0 | 1 | - | - |
| 41 | `order_plus_number_eq_geometry` | Foundations.Pregeometry.CausalSet | 0 | 0 | - | - |
| 42 | `PageWoottersMechanismHolds.placeholder` | Physics.Quantum.WheelerDeWitt | 0 | 1 | - | - |
| 43 | `PatiSalamSpinIsomorphismHolds.placeholder` | Physics.GUT.PatiSalam | 0 | 1 | - | - |
| 44 | `PregeometryThesisHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 45 | `PreservesOrientationM.placeholder` | Physics.QFT.Axioms.LCQFT | 3 | 10 | `LocMorphism.preservesOrientation` | - |
| 46 | `ReggeParallelsWilsonHolds.placeholder` | Foundations.Pregeometry.ReggeCalculus | 0 | 1 | - | - |
| 47 | `RideoutSorkinClassificationHolds.placeholder` | Foundations.Pregeometry.ClassicalSequentialGrowth | 0 | 1 | - | - |
| 48 | `SpinfoamBoundaryHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 49 | `SpinfoamCompositionHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 50 | `SpinfoamCosmologicalConstantHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 51 | `SpinfoamPartitionFunctionHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 52 | `SpinfoamReggeLimitHolds.placeholder` | Foundations.Pregeometry.SpinfoamModel | 0 | 1 | - | - |
| 53 | `SpinNetworkFromTriangulationHolds.placeholder` | Foundations.Pregeometry.SpinNetwork | 0 | 1 | - | - |
| 54 | `SpinNetworkHolonomyHolds.placeholder` | Foundations.Pregeometry.SpinNetwork | 0 | 1 | - | - |
| 55 | `SpontaneousDimensionalReductionHolds.placeholder` | Foundations.Pregeometry.DimensionalEmergence | 0 | 1 | - | - |
| 56 | `SprinklingExpectedCountHolds.placeholder` | Foundations.Pregeometry.Sprinkling | 0 | 1 | - | - |
| 57 | `strong_qd_implies_approx_sbs` | Foundations.QuantumDarwinism.SpectrumBroadcast | 0 | 0 | - | - |
| 58 | `UniverseBitCountBoundHolds.placeholder` | Targets.PregeometryTarget | 0 | 1 | - | - |
| 59 | `VerlindeEntropicGravityHolds.placeholder` | Physics.Quantum.JacobsonDerivation | 0 | 1 | - | - |
| 60 | `VolumeOperatorSelfAdjointHolds.placeholder` | Foundations.Pregeometry.SpinNetwork | 0 | 1 | - | - |
| 61 | `WdwVsStoneHolds.placeholder` | Physics.Quantum.WheelerDeWitt | 0 | 1 | - | - |
| 62 | `WickTwoPointCompatible.placeholder` | Physics.QFT.Constructive.WickRotation | 9 | 1 | `WickRotation.twoPointCompatible` | - |
| 63 | `WilsonActionClassicalLimitHolds.placeholder` | Physics.QFT.Constructive.SymmetryRecovery | 0 | 1 | - | - |

## The fields they make automatic

Ten fields of project structures have a type headed by a class-(i) opaque (`CENSUS-FIELD`).
Nine take the placeholder axiom as their default value, so a value of the structure can be
written with the field left out. The tenth, `LieAlgValued2Form.smooth`, has no default. Its
four direct users (`CurvatureForm`, `LieAlgValued2Form.zero`, the `Neg` instance and
`localFieldStrength`, through their `_proof_3` terms) pass the axiom explicitly. Whether there is a default or not, the
field accepts every input: the axiom proves its proposition for all arguments.

| Structure | Field | Opaque | Default |
|---|---|---|---|
| `ConstructorTheory.Constructor` | `retains_ability` | `ConstructorRetainsAbility` | placeholder (`_default`) |
| `LCQFT.GlobHypSpacetime` | `isGloballyHyperbolic` | `IsGloballyHyperbolicP` | placeholder (`_default`) |
| `LCQFT.GlobHypSpacetime` | `hasCauchySurface` | `HasCauchySurfaceP` | placeholder (`_default`) |
| `LieGroupRep` | `smooth` | `LieGroupRepIsSmooth` | placeholder (`_default`) |
| `Pregeometry.HaPPYCode` | `isPerfect` | `IsPerfectHaPPY` | placeholder (`_default`) |
| `WickRotation` | `twoPointCompatible` | `WickTwoPointCompatible` | placeholder (`_default`) |
| `LieAlgValued1Form` | `smooth` | `LieAlgValued1FormIsSmooth` | placeholder (`_default`) |
| `LCQFT.LocMorphism` | `causallyConvex` | `CausallyConvexM` | placeholder (`_default`) |
| `LCQFT.LocMorphism` | `preservesOrientation` | `PreservesOrientationM` | placeholder (`_default`) |
| `LieAlgValued2Form` | `smooth` | `LieAlgValued2FormIsSmooth` | none (filled explicitly at each construction) |

Eight more default functions are inherited by extending structures (`CENSUS-DEFAULTFN`,
kind `_inherited_default`):

- `LCQFT.CausalEmbedding.causallyConvex._inherited_default` -> `LCQFT.CausallyConvexM.placeholder`
- `LCQFT.CausalEmbedding.preservesOrientation._inherited_default` -> `LCQFT.PreservesOrientationM.placeholder`
- `LCQFT.CausalGlobHyp.hasCauchySurface._inherited_default` -> `LCQFT.HasCauchySurfaceP.placeholder`
- `LCQFT.CausalGlobHyp.isGloballyHyperbolic._inherited_default` -> `LCQFT.IsGloballyHyperbolicP.placeholder`
- `LCQFT.IsometricLocMorphism.causallyConvex._inherited_default` -> `LCQFT.CausallyConvexM.placeholder`
- `LCQFT.IsometricLocMorphism.preservesOrientation._inherited_default` -> `LCQFT.PreservesOrientationM.placeholder`
- `LCQFT.LorentzianGlobHypSpacetime.hasCauchySurface._inherited_default` -> `LCQFT.HasCauchySurfaceP.placeholder`
- `LCQFT.LorentzianGlobHypSpacetime.isGloballyHyperbolic._inherited_default` -> `LCQFT.IsGloballyHyperbolicP.placeholder`

The five structures the scout named are all here: `GlobHypSpacetime`, `WickRotation`,
`Constructor`, `LieGroupRep` and `LieAlgValued1Form/2Form`. The census adds
`LocMorphism` (2 fields) and `HaPPYCode.isPerfect`. Part 2 of
`OpaquePlaceholderExamples.lean` builds each defaulted structure on a degenerate input,
leaves the field out, and runs `#print axioms`:

| Definition | Input | Placeholder axioms it carries |
|---|---|---|
| `unitSpacetime` | carrier `Unit`, dim 4 | `IsGloballyHyperbolicP`, `HasCauchySurfaceP` |
| `emptySpacetime` | carrier `Empty`, dim 0 | the same two |
| `emptyToUnit` | the empty map, as a `LocMorphism` | those two, plus `CausallyConvexM`, `PreservesOrientationM` |
| `wickRotation_any` | any Wightman theory, any OS theory | `WickTwoPointCompatible` (and the standard three) |
| `idConstructor` | identity transform, identity task | `ConstructorRetainsAbility` |
| `unitRep` | trivial hom of the one-point group on `ℂ` | `LieGroupRepIsSmooth` (and the standard three) |
| `emptyHaPPY` | 0 bulk, 0 boundary, bond dimension 2 | `IsPerfectHaPPY` |

`WickRotation w os` is itself a `Prop` (`#check` in the examples file). Its one field is a
proof, so `wickRotation_any` proves that a Wick rotation exists between any Wightman
theory and any OS theory. These seven declarations depend on placeholder axioms on
purpose: that dependence is the evidence. None is a claim about physics.

## Controls

In `OpaquePlaceholderCensus.lean`, each control must come out as stated or the file fails
(`CONTROL` lines in `census.out`):

| Control | Kind | Expected | Observed |
|---|---|---|---|
| C1a | classifier, positive | `∀ c d, IsGloballyHyperbolicP c d` is (i) | (i) |
| C1b | classifier mutant: argument `d + 1` | (i') | (i') |
| C1c | classifier mutant: binders swapped | (i') | (i') |
| C1d | classifier mutant: negated | (iii) | (iii) |
| C1e | classifier mutant: transparent head `TransparentTwin` | (iii) | (iii) |
| C1f | classifier mutant: `ℕ → Prop` | (ii) | (ii) |
| C2a/b | the script and kernel term on the transparent twin | close / accepted | close / accepted |
| C2c/d | the same on `IsGloballyHyperbolicP` with the same binders | fail / rejected for a type mismatch | fail / "declaration type mismatch" |
| C3 | model step on an opaque storing `False` | no model | no model |
| C4 | reader scan without the constructor edge | misses `IsGloballyHyperbolicP` behind `GlobHypSpacetime` | found with the edge, missed without |

The C2d check requires the kernel's message to be a type mismatch. A first draft passed
C2d on a "declaration has metavariables" rejection, an unelaborated term rather than the
opaque. The control now instantiates and checks for metavariables first, and the census
applies the same type-mismatch requirement to every axiom.

`controls/MutantTransparentTwin.lean` must FAIL to compile, and does (exit 1):
`error: The tactic provided to 'fail_if_success' succeeded but was expected to fail:
(intros; exact trivial)`. It runs a Part 1 example with the opaque replaced by a
transparent `True`-valued twin. So the Part 1 examples pass because of opacity, not
because the script can never succeed.

## What this does not cover

* Whether an intended reading of an opaque would keep its axiom true. The axioms quantify
  over all arguments; a real definition (continuity for `LieGroupRepIsSmooth`, perfect
  tensors for `IsPerfectHaPPY`, ...) may fail on some of them. Not examined here.
* Consistency of the 23 remaining project axioms and the 32 `native_decide` auxiliaries.
  The relative-consistency argument starts from a model of them.
* The meta-level arguments above are not formalized. The kernel checks are the per-axiom
  rejections, the model theorems, the joint models, the locality scan and the controls.
* The reader scan is a syntactic dependency closure over the elaborated environment at
  base `d1e7780fc`. It is not a semantic dependence analysis. It over-approximates (it
  follows every definition body), and its one blind spot by design is opaque and theorem
  values (justified above).
* Universe arguments are not compared in the class-(i) test; only the term arguments are.

## Reproduce

From the worktree root (the census reads `.axiom-stratification.json` from the current
directory):

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/OpaquePlaceholderCensus.lean > META/s1062-opaque-placeholder-census/census.out
python3 META/s1062-opaque-placeholder-census/gen_examples.py META/s1062-opaque-placeholder-census/census.out > META/s1062-opaque-placeholder-census/OpaquePlaceholderExamples.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/OpaquePlaceholderExamples.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/controls/MutantTransparentTwin.lean   # must exit 1
```

The census takes about 85 s (one pass over every constant per scan); the examples file
about 5 s. Both import `PhysProof` whole, which brings in `AxiomCarriers` and
`AssertNativeCount` transitively. That is harmless for META files outside the build, and
neither file imports them directly.

## Files

| File | What it is |
|---|---|
| `OpaquePlaceholderCensus.lean` | the instrument, joint models, locality check, controls C1-C4 |
| `census.out` | its full output (`CENSUS-AXIOM`, `CENSUS-FIELD`, `CENSUS-DEFAULTFN`, `CENSUS-I`, `CENSUS-SUMMARY`, `JOINT`, `CENSUS-LOCALITY`, `CONTROL` lines) |
| `gen_examples.py` | writes the examples file from `census.out` |
| `OpaquePlaceholderExamples.lean` | Part 1: 63 literal `fail_if_success` examples; Part 2: defaulted fields on concrete inputs |
| `controls/MutantTransparentTwin.lean` | the negative control, which must fail |
| `receipt.json` | checks, axioms, controls, limitations |

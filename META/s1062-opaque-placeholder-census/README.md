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

Cross-checks (`CENSUS-SUMMARY` in `census.out`). They are enforced: the file throws if the
JSON is missing, unparsable or lists no axiom, if the ledger is empty, if the sizes differ,
or if any name is in one list and not the other (control C5 below). The first version
printed a mismatch without throwing and read a missing JSON as an empty list; the
verifiers caught this, and it is fixed.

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

## What is checked, and by what

Three different things check the items below, and they are not equally strong:

* **the kernel**: Lean's kernel accepts or rejects a declaration;
* **the elaborator**: a tactic script runs or fails;
* **this file's own MetaM code**: `classify`, `depClosure`, `shortName` and the field
  scans compute a result. Here the trust base is that code as written, not the kernel.
  `depClosure` does not follow opaque or theorem values, by design. Control C4 shows its
  constructor edge is load-bearing, and C1 runs `classify` on five mutants.

"Enforced" means the file fails to compile on a wrong outcome; "printed" means the result
is only written to `census.out`.

For each of the 63 class-(i) axioms and the one class-(i') axiom `A : ∀ xs, C args`:

1. **Not closed trivially** (elaborator and kernel; enforced). `intros; exact trivial`
   does not close `A`'s type, and the kernel rejects `fun xs => True.intro` at that type
   with "declaration type mismatch". `OpaquePlaceholderExamples.lean` repeats the script
   half literally, one `example` per class-(i) axiom, with
   `fail_if_success (intros; exact trivial)` and `fail_if_success (intros; exact True.intro)`
   and then `exact @A`. The goal is `type_of% @A`, so nothing is retyped by hand.
2. **Model** (kernel; enforced). With `C` replaced by its stored kernel value and
   beta-reduced, the same script closes the goal and the kernel accepts
   `fun xs => True.intro`. The proof is added with `addDecl` as
   `PhysProofMeta.OpaquePlaceholderCensus.model.<A>`. Its `collectAxioms` contains no
   project axiom. 57 of the 64 have no axioms at all. 7 (`KillingFormNegativeDefinite`,
   `LieAlgValued1Form/2FormIsSmooth`, `LieGroupRepIsSmooth`, `HauptvermutungHolds`,
   `MalamentTheoremHolds`, `WickTwoPointCompatible`) show the standard three, which come
   from Mathlib structures named in the statement. Each model theorem replaces only its
   own opaque. Other opaques that occur in its statement (for example
   `IsGloballyHyperbolicP` inside `GlobHypSpacetime` in the binders of
   `CausallyConvexM.placeholder`) stay as they are.
3. **Readers** (MetaM scan; printed). For every other project axiom, and for the 32
   `native_decide` auxiliaries, the file computes the dependency closure of the axiom's
   type: the types of all constants, the values of definitions, the constructors of
   inductive types, and the inductive of a constructor or recursor. Opaque and theorem
   values are not followed. Only project constants are expanded. The scan finds:
   * `IsGloballyHyperbolicP` and `HasCauchySurfaceP` are read by
     `CausallyConvexM.placeholder` and `PreservesOrientationM.placeholder`, through
     `GlobHypSpacetime` in their binders. Both readers are class (i) themselves.
   * `LieAlgValued1FormIsSmooth` is read by the private `gribov_no_global_gauge_axiom`,
     through `ConnectionForm`. This is the only reader of a class-(i) opaque outside class
     (i).
   * `AgreesWithLean4Lean`, the opaque of the class-(i') axiom, is read by the other three
     `*_through_adapter` axioms.
   * The other 60 class-(i) opaques are read by no other axiom.
4. **Joint models for the two outside readings** (kernel; enforced).
   `joint.gribov_admissible_false`: the Gribov axiom with
   `GribovAdmissibleTopology := False` is proved by `intros; contradiction`. Its axioms are
   the standard three plus `LieAlgValued1FormIsSmooth.placeholder`. That placeholder comes
   from constants in the statement (the gauge-slice notion is built from connections
   whose smoothness field defaults to it). The Gribov axiom itself is not among them.
   `joint.adapter_false.*`: all four adapter axioms with `AgreesWithLean4Lean := False`.
   No axioms at all, which reproduces s919's `adapterTheory_empty`.
5. **Locality** (MetaM scan; enforced). Let R be the 65 reinterpreted opaques (63
   class-(i), plus `GribovAdmissibleTopology` and `AgreesWithLean4Lean`). Let Q be the 68
   axioms re-proved under that reading (63 + Gribov + 4 adapters). None of the 23 remaining
   project axioms, none of the 32 `native_decide` auxiliaries, and none of the four safe
   non-project axioms other than `sorryAx` (`propext`, `Classical.choice`, `Quot.sound`,
   `sandwichedRenyiEntropy_DPI_ax`) has a member of R in its dependency closure
   (`CENSUS-LOCALITY`). For the non-project four this is automatic, since their modules do
   not import PhysProof; the scan only confirms it. The last of the four,
   `sandwichedRenyiEntropy_DPI_ax`, is outside T and T₀ (item 6); scanning it as well is
   harmless.
6. **The base, measured** (MetaM scan and Lean's `collectAxioms`; printed, except for the
   enforced checks named below). `CENSUS-BASE` lists every axiom in the environment after
   `import PhysProof` that is not a project axiom:
   * safe: `propext`, `Classical.choice`, `Quot.sound`, `sorryAx`, and
     `sandwichedRenyiEntropy_DPI_ax` (module `QuantumInfo.Finite.Entropy.DPI`, from the
     quantumInfo dependency);
   * unsafe: the compiler axioms of `Init.Prelude` (`lcProof`, `lcCast`, `lcUnreachable`,
     `lcAny`, `lcErased`, `lcVoid`, `isScalarObj`, `Quot.lcInv`). `lcProof` proves every
     proposition, but the kernel refuses an unsafe constant inside a safe declaration, so
     none of them can occur in a theorem.

   No project axiom is unsafe (enforced). 40 project declarations name `sorryAx` directly
   in their value. For 3 of them the statement's dependency closure reaches a member of R:
   `horizontalLift_exists_unconditional` and `horizontalLift_unique` (through
   `LieAlgValued1FormIsSmooth`), and `LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional`
   (through `IsGloballyHyperbolicP`, `HasCauchySurfaceP`, `CausallyConvexM` and
   `PreservesOrientationM`).

   A safe axiom can still depend on `sorryAx` through its own statement, so the base's
   dependence on `sorryAx` is measured too, not assumed. `CENSUS-BASE-SORRY` runs Lean's
   `collectAxioms` (what `#print axioms` reports) on all 127 safe axioms other than
   `sorryAx` (91 project, 32 `native_decide` auxiliaries, 4 non-project) and on every
   project constant:
   * exactly one of the 127 has `sorryAx` in its closure: `sandwichedRenyiEntropy_DPI_ax`.
     Its statement mentions `SandwichedRelRentropy`, the one constant of its type whose
     closure contains `sorryAx`, and its `collectAxioms` is `propext`,
     `sandwichedRenyiEntropy_DPI_ax`, `sorryAx`, `Classical.choice`, `Quot.sound`.
     quantumInfo's own source records the same: a `#guard_msgs` on
     `#print axioms sandwichedRenyiEntropy_DPI_ax` in
     `QuantumInfo/Finite/Entropy/DPI.lean`. The axiom restates the sorried theorem
     `sandwichedRenyiEntropy_DPI` (`type_of%`);
   * no project axiom and no `native_decide` auxiliary has `sorryAx` in its closure
     (enforced);
   * no project declaration depends on `sandwichedRenyiEntropy_DPI_ax` (enforced), and none
     names directly a non-project constant whose closure contains `sorryAx` (enforced);
   * 51 project declarations have `sorryAx` in their closure: the 40 above, which name it
     directly, and 11 built on them (`holonomy`, `holonomyGroup`, `parallelTransport` and
     their lemmas, `massGap_equivalence`, `wick_rotation_wightman_to_schwinger`; the full
     list is in `census.out`). By the previous point, every one of the 11 reaches
     `sorryAx` through one of the 40.

## What follows at the meta level (not checked by any machine)

This part rests on the standard reading of Lean's kernel: an `opaque` is a typed atom, no
typing rule uses its stored value, so a model may interpret it as any element of its type.
Let T be the safe axioms whose closure does not contain `sorryAx`: the 91 project axioms,
the 32 `native_decide` auxiliaries, `propext`, `Classical.choice` and `Quot.sound`
(item 6). Two safe axioms are excluded: `sorryAx` itself, and
`sandwichedRenyiEntropy_DPI_ax`, whose statement depends on `sorryAx` through
`SandwichedRelRentropy`. No project declaration uses the latter, so apart from `sorryAx`
every axiom that a project declaration depends on is in T (item 6). Let T₀ be T without
the 68 re-proved axioms: the 23 remaining project axioms, the 32 auxiliaries and the
standard three.

* **Consistency of the axioms, relative to T₀.** Take any model M of T₀, with opaques read
  freely. Let M' reread every class-(i) opaque as the constant `True` family, and
  `GribovAdmissibleTopology` and `AgreesWithLean4Lean` as `False`. By item 5, no axiom of
  T₀ changes truth value, so M' is a model of T₀. Each re-proof is a theorem whose axioms
  lie in T₀, plus `LieAlgValued1FormIsSmooth.placeholder` for the Gribov one. That
  placeholder holds in M' by its own model theorem. So by soundness every re-proof holds
  in M', whatever M' does to the other opaques its statement mentions (item 2's last
  point). Each re-proof's statement is its axiom with the axiom's own reinterpreted opaques
  replaced by the values M' gives them, so all 68 re-proved axioms hold in M'. Hence T has a model if T₀ does.
  This is a statement about the axioms, not about the library. The 40 declarations that
  name `sorryAx`, and everything built on them (11 more, item 6), are not consequences of
  T, and the argument says nothing about them. In particular it says nothing about whether the
  statements of the 3 sorried declarations of item 6, which reach reinterpreted opaques,
  are consistent with the placeholders. This census does not touch the consistency of T₀
  itself; for several of the 23, see the s919 DIGEST.
* **No content as typed.** Let φ be a statement whose dependency closure avoids R, and
  suppose φ is derivable with axioms in T, so without `sorryAx`. Then φ holds in every
  model of T₀: it holds in M' by soundness, and M' agrees with M on φ. In this sense the 63
  placeholders say nothing about anything except their own opaques. Statements whose
  closure does reach a class-(i) opaque (anything about a `GlobHypSpacetime` or a
  `LieGroupRep`, for example) are outside this argument. For those, the census records only
  that the placeholder fills the field for every input.
* **Not provable without itself.** Items 1 and 2 are evidence that `A` is unprovable
  without itself, not a proof. A proof would exhibit a model of the other axioms that
  refutes `A`, for instance by reading `C` as the constant-`False` family. That needs an
  instance of `A`'s binders and a locality argument like the one above. Neither is done
  here.

## What it means for `s918-node-trust-kernel-census`

63 of the 91 project axioms would count as "kernel impurity" in a closure-based trust
recompute. Yet each becomes a theorem, with no project axiom, once its opaque is read as its
own stored value (`True`). By the reader scan (item 3), 62 of the 63 are read by no axiom
outside class (i). The exception, `LieAlgValued1FormIsSmooth` (read by the Gribov axiom),
has a kernel-checked joint model. Whether a recompute should weigh these 63 like the 28
others (for example as a separate tier) is the owner's decision. This census supplies the
classification and does not move any count, label or tier.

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

The four structures the scout named are all here: `GlobHypSpacetime`, `WickRotation`,
`Constructor` and `LieGroupRep`. The census adds `LieAlgValued1Form/2Form` (2 fields; s919
had checked them in `gauge-positive/GaugePlaceholders.lean`), `LocMorphism` (2 fields) and
`HaPPYCode.isPerfect`. Of the 15 class-(i) axioms with binders, 10 feed one of these
fields; `BondIsBekenstein`, `HauptvermutungHolds`, `KillingFormNegativeDefinite`,
`KleitmanRothschildHolds` and `MalamentTheoremHolds` feed none. Part 2 of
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
(`CONTROL` lines in `census.out`). What checks each one: C1, C4 and C5 this file's MetaM
code; C2a, C2c and C3 the elaborator; C2b and C2d the kernel.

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
| C5a | cross-check input: a missing stratification JSON | throws | throws ("no such file or directory") |
| C5b | cross-check input: `controls/empty-stratification.json`, which lists no axiom | throws | throws ("lists no axiom") |
| C5c | ledger mutant: one real name dropped, `BogusOpaqueCensus.placeholder` added | cross-check throws | throws, naming both (`ledger_missing_in_env`, `env_missing_in_ledger`) |
| C5d | the same comparison on the real inputs | passes | passes |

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
* Consistency of T₀: the 23 remaining project axioms, the 32 `native_decide` auxiliaries
  and the non-project axioms `propext`, `Classical.choice` and `Quot.sound`. The
  relative-consistency argument starts from a model of them.
* `sorryAx` and the 40 project declarations that name it, with the 11 built on them.
  The argument is about the axioms T, and those declarations are not consequences of T.
  Three of them have statements that reach a reinterpreted opaque
  (`horizontalLift_exists_unconditional`, `horizontalLift_unique`,
  `LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional`). Whether those statements are
  consistent with the placeholders is not examined. `sandwichedRenyiEntropy_DPI_ax` is
  outside T as well, because its statement depends on `sorryAx`; no project declaration
  uses it (item 6). The unsafe compiler axioms of `Init.Prelude` are also outside T, since
  no safe declaration can use them.
* The meta-level arguments above are not formalized. The kernel checks are the per-axiom
  rejections, the 64 model theorems, the 5 joint models and controls C2b/C2d. The
  classification, the reader and locality scans, the cross-checks and controls C1, C4 and
  C5 are computed by this file's MetaM code, whose trust base is that code as written.
  `CENSUS-BASE-SORRY` calls Lean's own `collectAxioms` (the `#print axioms`
  implementation, which reads the axiom lists stored in the imported `.olean` files),
  driven by this file's code.
* The reader scan is a syntactic dependency closure over the elaborated environment at
  base `d1e7780fc`. It is not a semantic dependence analysis. It over-approximates (it
  follows every definition body), and its one blind spot by design is opaque and theorem
  values (justified above).
* Universe arguments are not compared in the class-(i) test; only the term arguments are.

## Corrections from the first review round

Independent verifiers checked the first submission (`417873ec5`). Their findings, and what
changed:

* **Base of the meta-level argument (major).** The first version said "the full library is
  consistent if the 23 + 32 are" and stated conservativity for anything "provable from the
  full environment". Both left out `sorryAx` and `sandwichedRenyiEntropy_DPI_ax`, which are
  in the environment after `import PhysProof`. With `sorryAx` the conservativity claim, as
  worded, was false (`False` is "provable"). The claims are now about the axiom set T
  above, the base is measured (item 6), and the sorried declarations are named as outside
  the argument. Checking the same axis further found the unsafe compiler axioms of
  `Init.Prelude`, which are listed and excluded for the reason given in item 6.
* **"Kernel-checked" was stretched.** The first version used it for the reader and
  locality scans and for controls C1 and C4, which are computed by this file's MetaM code.
  The labels are now split three ways, as in "What is checked, and by what".
* **Cross-checks failed open.** Now enforced, with control C5.
* **The joint-model docstring** said every restatement used no axioms. The Gribov one uses
  `LieAlgValued1FormIsSmooth.placeholder`; the docstring now says so.
* **"Five structures the scout named"** was four; corrected above.
* **The Gribov argument.** The first version argued that the Gribov joint model holds
  "whatever `LieAlgValued1FormIsSmooth` is read as", from the shape of its proof. That is
  not needed. Under the joint reading the placeholder holds by its own model theorem, so
  soundness carries the Gribov theorem over. The meta-level section now argues it this way.

Two phrases in earlier commit messages on this branch are inaccurate, and the history is
not rewritten:

* `f38b4bfcd` says the 68 axioms are "re-proved under one reading (kernel-checked,
  parametric proofs)". No single kernel-checked artifact re-proves all 68 under the joint
  reading. Each model theorem replaces only its own opaque. The Gribov joint model keeps
  the original `LieAlgValued1FormIsSmooth` and depends on its placeholder. That they hold
  together under the joint reading is the meta-level soundness argument above.
* `f38b4bfcd` also says zero-binder placeholders are "restated by a same-named theorem (44
  of 45 users)". It should say: by a theorem whose statement is exactly the opaque. The
  names differ (for example `ContinuumLimitImpliesPoincareHolds` is restated by
  `continuum_limit_implies_poincare`).
* `a2248476c`, `f38b4bfcd` and `417873ec5` speak of consistency and conservativity
  "relative to the 23 remaining axioms" without naming the rest of the base. The base is
  T₀ as defined above, and `sorryAx` is excluded.

Live-feed events from the first round over-stated two things. Event `61c37c7c` said the
census added one field to the scout's list; it added three (`LocMorphism.causallyConvex`,
`LocMorphism.preservesOrientation`, `HaPPYCode.isPerfect`). It also said the other 15
axioms "feed 10 structure fields"; 10 of the 15 feed a field and 5 feed none. Event
`2223235a` said the placeholders "provably" hold nothing outside their own fields. That is
the meta-level argument, not a proof. A precision event in this round corrects all three.
The "proved" event `20afb870` triggered the feed's default caption about pushing the
boundary of what is rigorously proved, which over-states a META census. This round uses no
"proved" event.

## Corrections from the second review round

Independent verifiers checked the repaired submission (`2a581ef8f`). Two minor claims
findings remained:

* **T contained an axiom that depends on `sorryAx`.** The repaired text defined T as "the
  safe axioms other than `sorryAx`" and put `sandwichedRenyiEntropy_DPI_ax` in T and T₀,
  then said a derivation "with axioms in T" was "so without `sorryAx`". That was false for
  any derivation using the DPI axiom: its statement mentions `SandwichedRelRentropy`, whose
  closure contains `sorryAx`, and its `#print axioms` lists `sorryAx`. A model of T₀ as
  described would also have had to interpret the sorried propositions inside
  `SandwichedRelRentropy`. `CENSUS-BASE` could not see this: `depClosure` expands only
  project constants, and the non-project locality scan reads only the constants a type
  names directly. Fix: the census now measures the base's dependence on `sorryAx` with
  `collectAxioms` (`CENSUS-BASE-SORRY`, item 6). T is now the safe axioms whose closure
  does not contain `sorryAx`: the 91 project axioms, the 32 auxiliaries and the standard
  three. `sandwichedRenyiEntropy_DPI_ax` is excluded alongside `sorryAx`, and the census
  enforces that no project declaration depends on it or names directly any non-project
  constant that depends on `sorryAx`. The impact on project content is nil. The
  verifiers' probe and this census agree: 51 project declarations depend on `sorryAx`,
  the 40 that name it and 11 built on them, so "the 40 and everything built on them" was
  already complete.
* **Event `2223235a` said of the mass-gap chain that "its trust question is the 23, not
  the 91".** That left out the chain's open sorries. The placeholders do not touch the
  chain, but its trust question is the 23 remaining axioms plus open sorries such as
  `Wightman_massGap_implies_OS_massGap` (`Reconstruction.lean`, the file's one sorry) and
  `latticeGapSurvivesContinuumLimit_unconditional`. Both are among the 40 sorried
  declarations, and `massGap_equivalence` is among the 11 built on them. Event `1d1eef8d`
  (type `explain`) corrects this and the DPI point. The earlier precision events
  (`1c26a383`, `785c772c`, `47ef774e`) did not correct this phrase.

The pushed commit `2a581ef8f` is not rewritten. Its title says "base measured, sorry
outside it", and its body says "the axiom set T (no sorryAx)". At that commit, T contained
`sandwichedRenyiEntropy_DPI_ax`, whose own closure contains `sorryAx`, so `sorryAx` was not
wholly outside the base. The correct statement is the one above: T excludes both
`sorryAx` and `sandwichedRenyiEntropy_DPI_ax`, as measured by `CENSUS-BASE-SORRY`.

## Reproduce

From the worktree root (the census reads `.axiom-stratification.json` from the current
directory):

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/OpaquePlaceholderCensus.lean > META/s1062-opaque-placeholder-census/census.out
python3 META/s1062-opaque-placeholder-census/gen_examples.py META/s1062-opaque-placeholder-census/census.out > META/s1062-opaque-placeholder-census/OpaquePlaceholderExamples.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/OpaquePlaceholderExamples.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-opaque-placeholder-census/controls/MutantTransparentTwin.lean   # must exit 1
```

The census takes about 100 s (one pass over every constant per scan); the examples file
about 5 s. Control C5b reads `controls/empty-stratification.json`, a fixture in this
directory. Both import `PhysProof` whole, which brings in `AxiomCarriers` and
`AssertNativeCount` transitively. That is harmless for META files outside the build, and
neither file imports them directly.

## Files

| File | What it is |
|---|---|
| `OpaquePlaceholderCensus.lean` | the instrument, joint models, locality check, base measurement, controls C1-C5 |
| `census.out` | its full output (`CENSUS-AXIOM`, `CENSUS-FIELD`, `CENSUS-DEFAULTFN`, `CENSUS-I`, `CENSUS-SUMMARY`, `JOINT`, `CENSUS-LOCALITY`, `CENSUS-BASE`, `CENSUS-BASE-SORRY`, `CONTROL` lines) |
| `gen_examples.py` | writes the examples file from `census.out` |
| `OpaquePlaceholderExamples.lean` | Part 1: 63 literal `fail_if_success` examples; Part 2: defaulted fields on concrete inputs |
| `controls/MutantTransparentTwin.lean` | the negative control, which must fail |
| `controls/empty-stratification.json` | fixture for control C5b: a stratification file listing no axiom |
| `receipt.json` | checks, axioms, controls, limitations |

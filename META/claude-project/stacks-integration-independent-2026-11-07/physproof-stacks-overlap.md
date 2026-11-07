# PhysProof and Stacks: how much real mathematical overlap is there?

Sources: W at ef1273f89, R = AxiomMath/Stacks at 5ed82d14, M = Mathlib 9d581dff. I only read text; no Lean or Lake ran on any file. My helper scripts are in `/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-funny-kare-2b278c/d856f912-9557-4209-852d-a903d2a8a813/scratchpad/overlap/` (`census2.py`, `mtags.py`, `useAdd.py`; `tags.py` is a copy of E/tools/tags.py). I did not open any of the excluded analyses, and I did not come across another agent's Stacks analysis by accident.

**Verdict: almost no overlap.** Importing Stacks would close **none** of PhysProof's 8 open sorries and **none** of its axioms. It would not shorten any existing proof I could find. The only overlap is in one small metatheory cluster (3 files) and the cocycle files of the fiber-bundle code. Even there, what the Stacks repo adds is mostly reference material and tag metadata that Mathlib already partly supplies.

## (a) Import census

Method: `python3 -I census2.py W census2.json`. It strips nested comments and parses each file's header imports. It covers 1,201 files under `W/PhysProof/**/*.lean`; there are no `StacksCore*` files (the count is 1,201 with and without that exclusion).

| Mathlib prefix imported directly | Files (of 1,201) |
|---|---|
| any `Mathlib.*` | 684 (50 of them import all of `Mathlib`) |
| AlgebraicGeometry | **0** |
| CategoryTheory.Sites / Sheaf / Abelian / Monoidal / Limits | **0 / 0 / 0 / 0 / 0** |
| CategoryTheory (other) | 1: `Physics/QFT/Axioms/LCQFT.lean` (only `Functor.Basic` and `NatTrans`, lines 73-74) |
| Topology.Sheaves | **0** |
| Algebra.Homology | **0** |
| Algebra.Category | **0** |
| AlgebraicTopology | 2 (`Topology/PresentationVanKampen.lean`, `Topology/SphereCover.lean`; fundamental groupoid) |
| RingTheory | 7 (Lie/SU(2) files, `FourierOperators`, `PiSeries`) |
| RepresentationTheory | 2 |
| FieldTheory | 1 (`PoincareGroup.lean`) |
| NumberTheory | 10 |
| GroupTheory | 7 |
| LinearAlgebra | 68 |
| *for contrast:* Analysis / MeasureTheory / Topology / Probability | 297 / 96 / 72 / 21 |

- Files that directly import a core Stacks-domain prefix (AG, CategoryTheory, Topology.Sheaves, Homology, Algebra.Category, AlgebraicTopology, RingTheory, FieldTheory, RepresentationTheory): **12 (1.0%)**.
- Adding GroupTheory and NumberTheory: 27 (2.2%). Adding LinearAlgebra as well: 89 (7.4%).
- The 50 files that import all of Mathlib get Stacks-domain Mathlib only transitively. No file in PhysProof mentions `AlgebraicGeometry`, `Presheaf`, `HomologicalComplex`, `ChainComplex`, `GrothendieckTopology`, `PrimeSpectrum` or `TopCat` (each grep count is 0). The two `Scheme` hits are English prose ("Scheme note", `WBosonTest.lean:209`).

**PhysProof's own algebra, topology and category constructions:**

- `CategoryTheory/CechSetCohomology.lean` (988 lines, 0 sorries, 0 axioms). Set-level Čech cohomology over principal down-set covers of a directed graph.
  - Degree 0: gluing at `:217 gluingProperty_holds`, uniqueness at `:233`.
  - Nonabelian 1- and 2-cocycles that are constant on each overlap: `:260`, `:322`.
  - Witnesses: `:612 h1Nontrivial_triangle`, `:932 h2Nontrivial_tetrahedron`.
  - It imports only `Mathlib.Logic.Relation` and `Mathlib.Algebra.Group.End`. It deliberately avoids Mathlib: "no Mathlib category theory needed at the set level" (`:11`).
- `Foundations/Metatheory/SheafOfSorries.lean` (564 lines). It has 2 axioms (`:392`, `:440`) and 2 sorries (`:428`, `:468`); the sorries are "permanent-by-design … DO NOT DISCHARGE" (`:429-430`).
- `Foundations/Metatheory/LiveImportHollow.lean` (639 lines), which applies the Čech machinery to the live import graph.
- `Topology/` (3 files, 789 lines). These prove spheres are simply connected via two charts and a van Kampen-style argument (`TwoChartSimplyConnected.lean:195`, `SphereCover.lean:115`). Mathlib has no such instance (`grep SimplyConnectedSpace` in M finds only consumers in `Topology/Homotopy/Lifting.lean`).
- `Algebra/` (101 files), all in `Algebra/LieGroup`: E8, Spin, SU(n), SO(n), octonions.
- `Geometry/FiberBundle/` (54 files). The cocycle and torsor code is at:
  - `PrincipalBundle.lean:370` (`transitionFunction`) and `:384` (`transition_cocycle`);
  - `LocalTriviality.lean:459` and `:490`;
  - `NormedBaseBundle.lean:190` (`NormedBundleCocycle`) and `:277` (`gaugeTransform`).
- `Mathlib/SymMapDescent.lean` and `Mathlib/IteratedTensor.lean`: symmetric and exterior tensors for Fock space.
- Homology or cohomology elsewhere: only mentions. One is a future-work comment, "prove integrality using de Rham / Čech cohomology" (`FiberBundle/Curvature.lean:889`); the rest are prose (`RevElephantTaxonomy.lean:89`, `Math2Test.lean:134`).

## (b) Each overlap area, paired with Stacks

**Open items.** These come from `.sorry-db`: 8 open, 32 permanent, 1 orphaned.

- **Open sorries:**
  - `self_verification_chain` (Soundness:574)
  - `horizontalLift_exists_unconditional` and `horizontalLift_unique` (FiberBundle/Connection:1598, :1620; an ODE / path-lifting problem)
  - `haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT:587; blocked because "`A.algebra` carries no multiplication", `:582-584`)
  - `Wightman_massGap_implies_OS_massGap`
  - `latticeGapSurvivesContinuumLimit_unconditional`
  - `uv_stability`
  - `uniform_area_law_unconditional`

  None is in Stacks' subject area.
- **Axioms.** There are 108 at column 0 plus 1 indented (`grep -rnE '^(private |protected )?axiom [^ ]+( *[:({\[]|\s*$)'` gives 108). This differs from the ledger's dated figure of 163. In the Stacks-adjacent area:
  - The two SheafOfSorries falsifier axioms (`:392`, `:440`) are opaque Prop-valued schemas by design.
  - `clebschGordan_equivariant_iso_inhabited_axiom` (SU2Irreps:841) is SU(2) representation theory.
- **Ledger and blockers report.** The high-leverage axioms in `docs/AXIOM-LEDGER.md` §2a are Killing–Cartan, SU(n) simple connectivity and spectral theory (lines 129-150). The 10 gaps in `docs/MATHLIB-BLOCKERS-REPORT.md` (lines 146-532) are inner-product structure on Sym/Ext, Hilbert-space completion, spectral PVMs, Gaussian measures, Sylvester's law of inertia, Lie group simplicity, smooth principal bundles, the Schur test, Spin(10) and spectral-gap decidability. **None is a Stacks topic.**

**Physics vocabulary in Stacks.** `grep -rlE` over StacksCore and StacksFrontier finds 0 files for `[Qq]uantum`, `[Pp]hysic`, `Hamiltonian`, `Yang`, `Gauge` and `spectral gap`. The "Hilbert space" hits are Hilbert schemes.

| # | PhysProof (file:line) | Stacks (file:line), tag, tier | Class |
|---|---|---|---|
| 1 | `CechSet.gluingProperty_holds` and `gluesTo_unique_on_cover` (CechSetCohomology:217, :233): degree-0 gluing for the presheaf of all A-valued functions | `add_to_stacks 006T` and `006V` (Frontier `Topology/Sheaves/Sheaf/Basic.lean:29`, `Sheaf/OfContinuousMaps.lean:23-25`). These are *registrations of Mathlib's* `TopCat.Presheaf.IsSheafUniqueGluing` and `TopCat.sheafToTop`. | **B** against Mathlib (a special case: Alexandrov topology, indiscrete codomain). Stacks adds only the tag. |
| 2 | The down-set cover, called "Alexandrov site" (SheafOfSorries:8, linked at `:17`) | No Alexandrov material in R (`grep -rl Alexandrov` = 0). Mathlib has `Alexandrov.principalOpen` and a Kan-extension sheaf (M `Topology/Sheaves/Alexandrov.lean:42`). The nearest Stacks items are `@[stacks 0057]` (`Topology/Dimension/FiniteSpaces.lean:96`) and `0CN1` (`Order/PreorderVsPartialOrder.lean:48-93`). | **B** against Mathlib; **C** for Stacks |
| 3 | Nonabelian `IsOneCocycle` / `H1Nontrivial` (CechSetCohomology:260, :291) | Stacks' Čech theory is for abelian presheaves: `cechComplex` (`03AM`, `03OL`; Frontier `CategoryTheory/Sites/Cohomology/Cech/ComplexOfAFamily.lean:149`) and `01EG` (`Topology/Sheaves/Cohomology/Cech/DegreeZeroAndTheSheafCondition.lean:444`). Mathlib already has nonabelian `OneCocycle` and `H1` (M `CategoryTheory/Sites/NonabelianCohomology/H1.lean:123, :197`). | **B** against Mathlib (plausibly instantiable; not verified); **C** for Stacks |
| 4 | `IsTwoCocycle` / `H2Nontrivial` with nonabelian Γ, a "fixed composition-order convention" (CechSetCohomology:322, :343; caveat at `:89-91`) | Gerbes, which are the proper nonabelian H²: `06P2 IsGerbeOver` (Frontier `CategoryTheory/Sites/Gerbe/Basic.lean:116`); 16 tagged rows in `Sites/Gerbe/` | **C**: shows what a proper nonabelian H² looks like. Closes nothing. |
| 5 | SheafOfSorries falsifier axioms and sorries (:392/:421/:428, :440/:461/:468) | None | **D** (permanent by design) |
| 6 | Transition cocycles and gauge transforms of principal G-bundles (PrincipalBundle:370/384, LocalTriviality:459/490, NormedBaseBundle:190/277) | Torsors and H¹ for **abelian** sheaves: `02FQ torsorCohomologyClassification` (Frontier `Topology/Sheaves/Cohomology/Torsors/FirstCohomologyClassification/Classification.lean:501`), `0B8R` (`…/Torsors/LocalTriviality.lean:735`), `03AJ torsorIsoClassesEquivH1` (`CategoryTheory/Sites/Cohomology/Torsors/FirstCohomology/EquivH1.lean:360`), `04UJ` (`…/CategoryOfTorsors.lean:87`). Mathlib has `FiberBundleCore` (M `Topology/FiberBundle/Basic.lean:419`). | **C**: Stacks covers only the abelian case, and PhysProof's structure groups SU(N) are nonabelian; partial **B** against Mathlib `FiberBundleCore` |
| 7 | Instanton number via Chern–Weil, still a placeholder `0` (Curvature:889-891) | 1,498 of 1,513 Stacks files mentioning "chern" are under `AlgebraicGeometry/` (algebraic Chern classes on schemes) | **D** for smooth bundles |
| 8 | `symMap_descent_injective_thm` and `piTensorOfIter` (SymMapDescent:368, :154). The axiom was already retired in s333. | `00DN symmetricPower_free` and `exteriorPower_free` (Frontier `LinearAlgebra/SymmetricPower/Free.lean:298, :36`); `00CZ PiTensorProduct.lift` (Core, an `add_to_stacks` registration, `LinearAlgebra/PiTensorProduct/Basic.lean:8`) | **C**: Stacks works over arbitrary rings and has no char-0 symmetrizer and no inner products |
| 9 | `exteriorEuler_vector_mul` and `joint_coordinate_contraction_kernel` (EuclideanCliffordContractionKernel:53, :145) | Koszul identity `contraction_comp_wedgeLeft_add_wedgeLeft_comp_contraction` (`@[ega "III 1.1.7"]`, Frontier `LinearAlgebra/ExteriorPower/Koszul.lean:171`); `contractLeft_graded_leibniz` (`ExteriorAlgebra/Prod.lean:650`) | **C**: PhysProof already gets this in a few lines from Mathlib's `contractLeft_ι_mul` |
| 10 | Lie simplicity, Killing form, `compact_simple_classification` (CompactSimple:320, :854) | `traceRadical_eq_bot` and the normalizer result (Frontier `AlgebraicGeometry/EtaleCohomology/Trace/IrreducibleLieNormalizer.lean:90, :155`). These assume an algebraically closed field of characteristic 0 and cite Tag 03VH only in the doc header (`:33`); there is no attribute. | **C**, weak. PhysProof works with real compact forms. |
| 11 | Simply connected spheres, van Kampen (Topology/*) | None. Stacks' "VanKampen" hits are van Kampen colimits in category theory (adhesive categories), not topology. | **D** |
| 12 | LCQFT functor sorry (LCQFT:587) | None; the blocker is an operator-algebra layer | **D** |
| 13 | SU(2) Clebsch–Gordan axiom (SU2Irreps:841) | Stacks representation theory is 2 files on Ext¹ over group algebras | **D** |

**Tally:** class A has **0** pairs. Class B has 4 pairs (rows 1, 2, 3, 6), and in every one the duplicated content is **Mathlib**, which PhysProof already depends on, not Stacks. Class C has 6. Class D has the rest.

## (c) Reverse direction

**Stacks tags.** I found no PhysProof declaration whose statement *is* a Stacks-tagged statement as typed. CechSet's gluing statements (`:217`, `:233`) are stated over an arbitrary relation and a `List` cover, with no topology. Tagging them `@[stacks 006T]` or `@[stacks 006V]` would overclaim, so the honest form is a "cf." in the docstring.

**Stacks-tagged Mathlib names PhysProof already uses.** These are token matches, so the count is a lower bound: a name used after `open` with a short, underscore-free form is missed.

- From Mathlib's own `@[stacks]` tags (`mtags.py`; 592 rows, 400 tags, 555 declarations in M), PhysProof uses 4 declarations in 7 files:
  - `Module.Finite.of_surjective` (0519)
  - `Rat.cast_injective` (09FR)
  - `Complex.finrank_real_complex` (09G4)
  - `Algebra.norm` (0BIF)
- From Stacks' `add_to_stacks` registrations, PhysProof uses 24 distinct names in 123 files (after removing 3 false positives: `Derivation`, `Specializes`, `Associated`). They are dominated by basic definitions:
  - `Module.finrank` (073Z/09G3), 336 occurrences
  - `IsTopologicalGroup` (0B1Z), 224
  - `ConnectedSpace` (004S), 62
  - `TensorProduct` (05G4), 31
  - `PiTensorProduct.lift` (00CZ), `IsSimpleModule` (0741), `TotallyDisconnectedSpace` (04MC)

  All of these are Mathlib declarations; the Stacks repo only attaches tags to them.

**Sample of @[wikidata] / @[dlmf] candidates.** I verified every ID on wikidata.org (`wbsearchentities` / `wbgetentities`) or dlmf.nist.gov.

| PhysProof declaration | ID | Fit |
|---|---|---|
| `constructive_yang_mills_existence_axiom` (Targets/YangMillsMassGap:492) | Q1078496 "Yang–Mills existence and mass gap" | Topic tag on an axiom |
| `p_ne_np_open` (PvsNPCompiled:757) | Q746242 "P versus NP problem" | Topic tag (permanent sorry) |
| `riemann_hypothesis_axiom` (RiemannHypothesis:944) | Q205966 | **Redundant**: Mathlib's `RiemannHypothesis` already carries it (M `NumberTheory/LSeries/RiemannZeta.lean:184`) |
| `chsh_inequality` (BellTheorem:277) | Q5011347 "CHSH inequality" | Good |
| `chsh_tsirelson_ceiling` (TsirelsonBound:226) | Q56324150 "Tsirelson's bound" | Good. **Not** `tsirelson_bound` (BellTheorem:381), whose statement is only `2√2 = √8 ∧ 2 < 2√2` |
| `uncertainty_principle` (HilbertSpaceQM:321) | Q44746 "uncertainty principle" | Good (Robertson form; Wikidata has no separate item for that) |
| `quantum_no_cloning_from_constructors` (InformationMedium:267) | Q1751823 "no-cloning theorem" | Weak: the statement is existential (`∃ S …`), so "cf." only |
| `stonesEquivB` (StonesTheorem:3680) | Q4455030 "Stone's theorem on one-parameter unitary groups" | Good |
| `bekensteinBound` (BekensteinBound:203) | Q815018 "Bekenstein bound" | Definition tag |
| `kolmogorovComplexity_codeInterp_not_computable` (KolmogorovUncomputable:1409) | Q1456811 "Kolmogorov complexity" | Good |
| `casimirEnergyPerAreaFromZeta_eq` (CasimirModeSum:192) | Q275393 "Casimir effect" | Good |
| `riemannZeta_neg_three`, `riemannZeta_neg_one` (CasimirModeSum:165, :152) | dlmf 25.6.E3 ("ζ(−n) = −B_{n+1}/(n+1)") | Instance of the formula |
| `bernoulli_four_eq` (CasimirModeSum:146) | DLMF Table 24.2.T3 (lists B₄ = −1/30) | Good |
| `finite_mode_cube_sum_eq_nicomachus` (CasimirModeSum:132) | Q2197859 "squared triangular number" | Good |
| `bcs_eulerMascheroni_mem_interval` (BCSGapRatio:179) | Q273023; dlmf 5.2.E3 | Good |
| `bcsGapRatio` (BCSGapRatio:81) | Q722131 "BCS theory" | Topic |
| `hydrogenTransition` (HydrogenSpectrum:131) | Q661248 "Rydberg formula" | Good |
| `clebschGordanDecomp` (SU2Irreps:753) | Q898619 "Clebsch–Gordan coefficient" | UNVERIFIED fit: the neighbouring docstring says the "Lean statement does not encode" the full decomposition (`:849-850`) |
| Landauer theorems (`ThermoTriangle:206/233`) | Q657486 "Landauer's principle" | UNVERIFIED fit: I did not read the statements |

Lesson from this sample: a cross-reference tag asserts content, and 3 of the 19 rows would mislead if the tag were applied by name alone (`tsirelson_bound`, the existential no-cloning statement, `clebschGordanDecomp`).

## (d) In numbers

- **Closures:** 0 of 8 open sorries, 0 of 32 permanent sorries (2 are in a Stacks-adjacent area, and both are not to be discharged by design), and 0 of about 109 axioms.
- **Files that would materially benefit** (a shorter proof or a closed item): **0 of 1,201**.
- **Files where Stacks is useful as reference or documentation:** 3 metatheory files (CechSetCohomology, SheafOfSorries, LiveImportHollow; 2,191 lines). Also about 3 bundle-cocycle files that could cite 02FQ/03AJ as the abelian analogue. That is about 0.5% of the tree.
- **Duplication worth removing:** about 4 places, and all of it is against **Mathlib**, not Stacks:
  - `TopCat.sheafToTop`
  - `Alexandrov.principalOpen`
  - `PresheafOfGroups.OneCocycle`
  - `FiberBundleCore`

  Whether those can be swapped in is UNVERIFIED. Nothing was built, and CechSet avoids Mathlib on purpose.
- **Cost of importing:** StacksCore's 445 modules buy PhysProof essentially nothing beyond tag metadata. Of the 1,152 StacksCore attribute rows, 690 are `add_to_stacks` registrations of Mathlib declarations (E/tag-inventory-summary.json). Mathlib's `@[stacks]`, `@[wikidata]` and `@[dlmf]` attributes already exist in PhysProof's Mathlib (`Mathlib/Tactic/CrossRefAttribute.lean:17-22`), so the cross-reference route needs **no Stacks import**.

**Not checked:** I could not build anything (no compilation was allowed), and I did not use the GitHub API.

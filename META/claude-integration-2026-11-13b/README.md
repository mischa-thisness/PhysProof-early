# Integration round, 2026-11-13, second batch (Claude integrator): nine Gemini branches

## Authority

Mischa, integrator thread, 2026-11-13T01:08:01Z: "review, integrate, push (origin/main + sourcehut/main), and deploy the 9 orthogonal submitted Gemini 4 Carbon branches", naming each task and SHA, with the wiring for the retirement of `freeScalarField_locality_axiom` (96 to 95).

The instruction asks for review first. This is the disposition of all nine.

## Result

| # | Unit | Head | Outcome |
|---|---|---|---|
| 1 | gemini-free-scalar-locality-pure-kernel-2026-11-12 | 3c9f1c5b1 | **Landed** here, with records and one import fix. |
| 2 | gemini-grid-agsp-area-law-2026-11-12 | 62c0da52f | **Held.** |
| 3 | gemini-grid-agsp-local-cutrank-2026-11-12 | aa9402a03 | **Held** (builds on #2). |
| 4 | gemini-dashboard-observatory-and-labs-2026-11-11 | 7b7790328 | **Held.** |
| 5 | gemini-arch-layers-and-lean-followups-2026-11-12 | 05fbb7fe1 | Landed earlier (main 1166e9381). |
| 6 | gemini-infra-digest-and-linter-ci-2026-11-12 | 0ad96ea57 | Landed earlier (main 1166e9381). |
| 7 | gemini-lint-records-namespace-fix-2026-11-12 | b20bf9c6c | **Held.** |
| 8 | gemini-smooth-lift-and-qft-controls-2026-11-12 | 434700b05 | **Landed** here, with two docstring corrections. |
| 9 | gemini-schwartz-yukawa-o4-control-2026-11-12 | 9b67fe3fd | **Landed** here, with a de-duplication patch and a scope note. |

Five of nine are on main. The base of this batch is main 1166e9381 and the integration branch is `claude/integrate-2026-11-13b`. Units 5 and 6, and the first review of units 1, 2 and 4, are in `META/claude-integration-2026-11-13/README.md`.

The nine were not orthogonal: units 8 and 9 both declared `PhysProof.Physics.QFT.Axioms.swapTimeSpace01`, and unit 9 imports unit 8's file, so the pair did not build as submitted.

## Unit 1: the axiom retirement

The review found it sound. `freeScalarField_locality_axiom` (a private axiom) is replaced by the theorem `freeScalarField_locality`. Its type is identical to the axiom's, as source text and as the fully elaborated term. The proof composes two results that were already pure kernel on main. A proof-erased comparison of 3,486 constants found no changed definition or statement in the 111 downstream modules. `freeScalarField`, `freeScalarField_massGap_unconditional`, `hydrogen_hamiltonian_selfadjoint_unconditional` and `OS_reconstruction_unconditional` lose the axiom from their closures.

Integrator commits fa5679338 and baacc08b9 add what the retirement needs:

- **Ledgers.** `MathLibDebt`: the name moves from `activeMathlibDebtItems` (17 to 16) to `retiredMathlibDebtItems` (26 to 27). `LiveAxiomInventory`: 96 to 95. The root check added in 17e770231 confirms 95 listed and 95 in the environment.
- **Root guard.** `PhysProof.lean` imports `ScalarMassShell` and runs `assert_axiom_retired` for the name.
- **`.sorry-db`.** Six done records pointed at `ScalarField.lean` for declarations that moved to `ScalarMassShell.lean`. They are repointed. The provenance census is unchanged (667 present, 133 vanished) and Done stays 650. Without this the next scan would have marked them vanished and the published count would have fallen to 644.
- **Headline scope ledger.** Prose and card now say 17 kernel-pure lines and 9 with project axioms, nine distinct axioms. `OS_reconstruction_unconditional` keeps its `toy_model` grade.
- **Public wording.** The `ScalarField` card and docstring said "all 7 Wightman axioms" are proved. The repo's `WightmanTheory` structure does not state tempered continuity, test-function linearity, hermiticity or vacuum cyclicity. The text now says every field of that structure is proved, and names what the structure leaves out.
- **Import fix (baacc08b9).** The unit put `assert_axiom_retired` in `ScalarField.lean`. That needs `Util.AxiomCarriers`, which imports `Util.AssertNativeCount`, and the kernel-trust report then tagged `ScalarField` and 75 modules downstream of it as compiler-trusted: 1106 kernel-pure (87.1%) against main's 1180 (93.1%). The leaf guard and the import are removed; the root guard stays. After the fix: 1182 kernel-pure, 5 direct, 83 transitive.

That regression passed 32 green gates, because the gate set did not run `detect-kernel-trust-extension.py`. It does now.

## Units 8 and 9

**Unit 8** changes three modules in response to the 2026-11-12 scope notes. No declaration is removed or renamed, the scope notes are kept verbatim with dated updates, and everything is pure kernel. Two docstrings claimed more than is proved and are corrected (f4b315a8a):

- `meanFieldWightmanTheory_isNonGaussian` said the model has a non-vanishing connected 4-point function. The model is a c-number field with `W₂(f, g) = W₁(f) · W₁(g)`; its truncated functions above order 1 vanish. The predicate `isNonGaussian` holds because it compares `W₄` with the pairings only.
- `su2SinConnection` is single-generator, so its holonomy is abelian.

**Unit 9** adds `SchwartzYukawaControl.lean`: an O(4)-invariant massive free-scalar two-point form on Schwartz space with reflection positivity proved. The review found it sound, pure kernel and not vacuous: every defining integral is proved integrable, and `S₂(θw, w) > 0` on an explicit witness. Changes at integration (f4b315a8a):

- The duplicate `swapTimeSpace01` and a second O(4)-breaking theorem for the Gaussian control are removed (63 lines; the reviewer's patch, compiled against unit 8 and against plain main).
- The card no longer says it blocks `os_recon`: there is no import or use relation.
- The header said the Gaussian control "has infinite rank"; no such theorem exists. A docstring described an `m ≤ 0` case the definition excludes. Both are fixed.
- A scope note says the form is defined as a Fourier multiplier, that the mass-gap bundle is a lower bound on the decay rate (it holds for every `0 < m' ≤ m`), and that the decay theorem is an inequality.

DIRECTIVES.md (2026-10-17) leaves it to Mischa whether an n = 1 free-field control is wanted. Naming this branch in the instruction is taken as that decision.

## Why units 2 and 3 are held

Unit 3 leaves `GridAGSP.lean` byte-identical to the version held earlier today. Five items were confirmed by two verifiers each:

- **Citation.** `GridAGSPLocalHamiltonian.lean` cites "Anshu, Arad, Vidick, Entanglement area law for 2D frustrated-free spin systems (2022)" at arXiv 2010.06522 with DOI 10.1007/s00220-022-04381-y. That arXiv id is a paper on Specht ideals by Shibata and Yanagawa, and the DOI returns 404.
- **False header claim.** The header of `GridAGSP.lean` still states a contraction rate for `spectralStepCLM` that is not proved and is false.
- **Names.** Two theorems are still named `area_law_*`, and the new module presents a use of one as an area-law result. With δ = 0 the hypothesis forces the operator to be the projector onto the ground state.
- **No composition.** No theorem turns an AGSP with δ > 0 into an entropy bound. The only place the two halves meet is the flat-band case.
- **Controls.** Both new controls sit on a one-qubit cut, where every operator has cut rank at most 4, so the ranks they certify (4 and 6^m) constrain nothing.

The Lean is sound and pure kernel, and `GridAreaLaw.lean` is untouched. The reviewer's judgement is that no statement needs to change: the fixes are two theorem names, header text, the citation and controls on a cut where the bound says something.

## Why unit 7 is held

It changes `scripts/lint-name-existence.py`. The gate path (`--summary`, used by `name-exists-lint`) is unchanged in output and exit code. The `--check-records` mode has two confirmed problems:

- The new `fabricated_path` check reports real files as fabricated: 903 findings on main's records, at least 553 of which name files that exist (under `.lake/packages`, tracked `META` files, or files that moved).
- A new directory rule accepts `PhysProof.Physics.QFT.Constructive`, which is neither a module nor a namespace. Both verifiers rated this minor.

## Unit 4

Unchanged since the first review today. The six confirmed items are in `META/claude-integration-2026-11-13/README.md`.

## Validation

All runs are at the integration tip baacc08b9 plus this receipt.

- **Build:** the wrapper's full build ran 20827 jobs and exited 0. Root lint found 0 errors in 40637 declarations. The root inventory check and both `assert_axiom_retired` lines are in that build.
- **Gates:** 33 of 33 exit 0: orphans (1270 of 1270), omnibus-check, imports (22), axiom census, sorry scan, axiom-discharge, proof-kind, architecture-layers (green), conditional-form (0 undisclosed), exfalso, unused-hyp, contagion, guards, honesty self-test, nolint (13/13), warrant-empty, kernel-trust, stratification, headline-scope-check, eight test suites, the conditional-form self-test, the atlas build and round-trip, the worker-memos test and `make lean-linter-test`.
- **Counts:** 650 done (568 genuine, 22 specified, 60 axiom-discharged), 8 open, 32 permanent. Unchanged. Project axioms: 95 (was 96).
- **Kernel trust:** 1182 kernel-pure, 5 direct, 83 transitive (main: 1180 / 5 / 83).
- **Atlas:** 1270 modules, 36944 declarations, 37161 nodes, 157641 edges. bin.gz is 933,772 B of 1,048,576 B.
- **Dashboard:** no file under `dashboard/` is changed by this batch; `npm run build` passes.

## Follow-ups

For Gemini: units 2, 3, 4 and 7 as above; the minor findings at the end of this file; base new work on current main.

For Mischa: whether README roadmap row 4 (free field) should now read as achieved, given the wording above; session 1061 ownership; D2; Yes 2.

`review-result.json` in this folder is the full review output for units 3, 7, 8 and 9 (4 reviewers, 18 verifier votes).

## Verified findings

Each row was checked by two verifiers told to refute it.


### smooth-lift

| Severity | Finding | Where | Votes | Disposition |
|---|---|---|---|---|
| blocking | Merge-time name clash with unit 9: both declare PhysProof.Physics.QFT.Axioms.swapTimeSpace01. This unit alone builds; landing both as submitted does not. | `PhysProof/Physics/QFT/Axioms/SchwartzMassiveControl.lean` | real (blocking) / real (major) | Fixed at integration: the duplicate was removed from unit 9's file. |

### yukawa

| Severity | Finding | Where | Votes | Disposition |
|---|---|---|---|---|
| blocking | Build break when landed with unit 8: both declare PhysProof.Physics.QFT.Axioms.swapTimeSpace01 | `PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean` | real (blocking) / real (blocking) | Fixed at integration with the reviewer's tested patch (63 lines removed). |

### agsp

| Severity | Finding | Where | Votes | Disposition |
|---|---|---|---|---|
| blocking | The card and REFERENCES block cite a paper that does not exist as cited: the arXiv link opens an unrelated algebra paper and the DOI does not resolve | `PhysProof/Targets/GridAGSPLocalHamiltonian.lean` | real (blocking) / real (blocking) | Unit held (with #2). |
| blocking | Held finding 4 is open: the module header still states a contraction rate for spectralStepCLM that is not proved and is false | `PhysProof/Targets/GridAGSP.lean` | real (blocking) / real (blocking) | Unit held (with #2). |
| major | Held finding 1 is open and now propagates: two theorems are still named area_law_*, and the new module presents a use of one as an area-law result | `PhysProof/Targets/GridAGSP.lean` | real (major) / real (major) | Unit held (with #2). |
| major | Held finding 2 is open: no theorem turns an AGSP with delta > 0 into an entropy bound, and the only composition is the flat-band case where the filter is the projector | `PhysProof/Targets/GridAGSPLocalHamiltonian.lean` | real (major) / real (major) | Unit held (with #2). |
| major | Both new positive controls certify a cut rank that every operator has, so the boundary-bond rank rules are never tested where they say something | `PhysProof/Targets/GridAGSPLocalHamiltonian.lean` | real (major) / real (major) | Unit held (with #2). |

### lint-records

| Severity | Finding | Where | Votes | Disposition |
|---|---|---|---|---|
| blocking | Directory rule accepts a name that is neither a module, a namespace nor a declaration | `scripts/lint-name-existence.py` | real (minor) / real (minor) | Unit held. |
| major | New `fabricated_path` check reports real files as fabricated | `scripts/lint-name-existence.py` | real (major) / real (major) | Unit held. |

## Claims checked


### smooth-lift

| Verdict | Claim | Evidence |
|---|---|---|
| true | Every 2026-11-12 Scope note block is preserved verbatim, with a dated Update bullet beneath each | For each of the three files the old `## Scope note (integration review, 2026-11-12)` block (minus its closing `-/`) is a verbatim substring of the new file; 'Scope note' occurs once in old and new. Update (2026-11-12) bullets are appended inside the same block. No note was deleted. |
| true | SmoothHorizontalLift delegates matrix_entry_nnnorm_le, matrixEntryCLM and hasDerivAt_matrix_entry to MatrixHorizontalLift while preserving all public names and type signatures | Environment dump old (main oleans) vs new (overlay): module SmoothHorizontalLift has 0 removed constants, 0 type changes, 15 added. Only `matrixEntryCLM`'s definition body changed (now `MatrixHorizontalLift.entryL i j`). No file outside the module references these names (git grep). |
| true | The lift is now genuinely ContDiff ℝ 1, instantiated on both su2RotationLift and su2SinLift | `contDiff_one_of_horizontalLift_continuous : Continuous A → IsSmoothMatrixHorizontalLift A γ → ContDiff ℝ 1 γ`. The assumption is global continuity of A plus the everywhere-HasDerivAt ODE. Both controls discharge it (`continuous_const`, `continuous_su2SinConnection`). `#print axioms contDiff_one_su2SinLift`: [propext, Classical.choice, Quot.sound]. |
| partly | Interval C¹ regularity (contDiffOn_one_of_horizontalLift_continuousOn) | Proved, but for the hypothesis `∀ t ∈ Icc a b, HasDerivWithinAt γ _ (Icc a b) t`, not for the module's `IsIntervalMatrixHorizontalLift` (right derivative on Ico a b). The docstring at lines 168-169 says so; the Update bullet does not. |
| partly | su2SinConnection is a concrete non-constant time-varying SU(2) control | Non-constant and time-varying: true (`su2SinConnection_nonconstant`). It is not non-abelian: probes pass for `su2SinLift t = su2RotationLift 1 (1 - Real.cos t)`, `su2SinConnection t = su2ConstConnection (Real.sin t) 0`, and commutation of all values. The unit does not use the word non-abelian (0 hits). |
| true | TemperedWightmanEnhancement: fieldMap_add / fieldMap_smul fields replaced by fieldMap_seminorm_bound, kept as derived @[simp] lemmas; fieldMapVectorCLM : SchwartzSpace4 →L[ℝ] H | Structure change is stated in the commit message and the Update bullet. The two names survive as theorems with the same argument shape. `fieldMapVectorCLM` and `fieldMap_vector_continuous` exist and are pure kernel. The @[simp] attribute on the two derived lemmas never fires (see findings). No module outside this file uses the structure. |
| true | PoincareCover invariance of Lebesgue integration (schwartzIntegral_poincareActTestFn) | `∀ (g : PoincareCover) (f : SchwartzSpace4), schwartzIntegral (poincareActTestFn g f) = schwartzIntegral f`. It is invariance of the Lebesgue integral on ℝ⁴ under f ↦ f(Λ⁻¹(· − a)), via det Λ = 1 and translation invariance. It is not a statement about a Haar measure on the group. `poincareActTestFn` is the real affine pullback (WightmanAxioms.lean:345). Axioms: the standard three. |
| true | meanFieldWightmanTheory is a non-zero inhabitant, with its 1D scope boundary recorded | fieldMap ≠ 0 and W₂(bump, bump) = 1 are proved. Probes: `meanFieldWightmanTheory.poincareRep = fun _ => 1 := rfl`, `spinRep = fun _ _ _ => 1 := rfl`, `commonDomain = ⊤ := rfl`; H = ℂ; momentum generators are the trivial group's. So the field is non-zero, the Hilbert space is one-dimensional and the Poincaré action is the identity. `not_isNontrivial_meanFieldWightmanTheory` is proved and the Update bullet calls it a 1 |
| partly | meanFieldWightmanTheory has a non-vanishing connected 4-point function (isNonGaussian) | The predicate holds (W₄ = 1, the three pairings sum to 3). Probes also show W₁(bump) = 1, W₂(f,g) = W₁(f)·W₁(g) and W₄ = W₁·W₁·W₁·W₁ for all test functions, so every truncated function above order 1 is zero. The predicate omits one-point terms. |
| true | massiveGaussianKernel_not_O4_invariant and massiveGaussianSchwartzTwoPoint_not_O4_invariant are pure-kernel negative controls | Kernel level: `K(swap(timeDisp(2m+2)), swap 0) ≠ K(timeDisp(2m+2), 0)` for m > 0, proved as a strict inequality (exp(−(m+1)(2m+2)) < exp(−m(2m+2))). Smeared level: explicit f = timeReflect positiveTimeWitness, g = timeShift (2m+16) positiveTimeWitness with S₂(f∘R, g∘R) < S₂(f, g). `swapTimeSpace01 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4`, so it is in O(4); it has determinant −1. Module compiles in 24 s, standard axioms only. |
| true | 0 sorry, 0 custom axioms (pure kernel) | Probe over every non-internal constant of the three overlay modules (93 + 64 + 108): `non-standard-axiom users: []` for each. No sorry, axiom, native_decide, nolint or set_option in the added lines. Guards: 44→66, 26→52, 56→68 assert lines, 0 removed. |
| partly | Closes all five integration-review findings | The five are the minor qft findings in META/claude-integration-2026-11-12b/review-result.json. Four are closed outright. The inhabitant finding is closed in letter (fieldMap ≠ 0); the model is still on H = ℂ with identity Poincaré action. The major SchwartzTwoPointTie finding is not among them; its Scope note is kept. |
| true | Receipt: conditional-form 26 / 4, dashboard YAML lint 630/630, imports at baseline | On a scratch tree of main plus the three files: `SUMMARY: 26 conditional-form, 4 tautological / 26999 total theorems` exit 0 (main: 26964); `dashboard-yaml-lint: 630/630 valid, 0 errors, 49 warnings`. The three files contain no bare `import Mathlib`; the imports gate itself could not run in scratch (baseline file absent). |
| unchecked | Receipt: full root build 20823 jobs, exit 0, 0 module linter warnings | Not built. Overlay compile of the three modules against main's oleans exits 0, and `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof` reports 0 errors in 2937 declarations. The compile emits one Lean linter warning at SmoothHorizontalLift.lean:607:56. |
| true | Receipt: line numbers, byte sizes and SHA256 of the three files | Ten spot-checked line numbers match; sizes 48300 / 39607 / 86045 and the three SHA256 values match `sha256sum` of the files at 434700b05. |
| true | No PhysProof.lean change is needed | PhysProof.lean at 434700b05 imports the three modules at lines 282, 599 and 605. The three files are byte-identical at 221e73044 and at main 1166e9381, and no other unit in this round touches them. |

### yukawa

| Verdict | Claim | Evidence |
|---|---|---|
| true | 0 sorry, 0 custom axioms, 112 declarations | Overlay compile against main 1166e9381 oleans with the lakefile options: EXIT 0, no warnings, about 6 s. Env probe over the compiled module: 151 constants, 0 with any axiom other than propext, Classical.choice, Quot.sound. User-facing: 100 theorems (5 are auto-generated congr_simp) + 17 defs = 112 source declarations. Source grep finds no sorry, native_decide, axiom, opaque, nolint or option override; 60 assert_no_so |
| partly | The kernel is the free massive propagator | yukawaMultiplier m ξ = ((2π)²‖ξ‖² + m²)⁻¹ and yukawaFormGeneral = Re ∫ conj(F f) F g · multiplier, which under Mathlib's e^{-2πi<x,ξ>} convention is the Fourier-multiplier form of (-Δ + m²)⁻¹. That identification is by definition: no position-space kernel and no Green identity is stated. 'Yukawa' here names this propagator; nothing about a Yukawa coupling appears. |
| true | O(4) invariance is for the full orthogonal group | #check: yukawaForm_o4_invariant : ∀ {m} (hm : 0 < m) (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (f g : SchwartzSpace4), yukawaForm m hm (schwartzOrthogonalPullback R f) (schwartzOrthogonalPullback R g) = yukawaForm m hm f g. It is a specialisation of yukawaFormGeneral_orthogonal_invariant, stated for every finite-dimensional real inner product space E. Translation invariance is a separate theorem. |
| true | OS reflection positivity is proved, not assumed | yukawaForm_reflection_pos : ∀ (f : SchwartzSpace4), SupportedInPositiveTime f → 0 ≤ yukawaFormGeneral m hm (timeReflect f) f, with no other hypothesis. It follows from yukawaForm_timeReflect_self_eq_laplace (S2(θf,f) = ∫ (2ω)⁻¹ ‖L f‖²). Axioms: [propext, Classical.choice, Quot.sound]. yukawa_positiveTimeWitness_pos gives strict positivity on positiveTimeWitness, so the class and the form are not degenerate. |
| true | yukawaSchwartzTwoPoint inhabits SchwartzEuclideanTwoPoint with every field proved | S₁ := 0, S₂ := yukawaForm; continuous_left/right, symm, reflection_symm, reflection_pos, translation_invariant and cluster are each supplied by a theorem in the module. #print axioms yukawaSchwartzTwoPoint: [propext, Classical.choice, Quot.sound]. |
| true | The inhabitant is non-degenerate (rank ≥ 2 on OSPreHilbert) | two_le_rank_osPreHilbert_yukawaForm : 2 ≤ Module.rank ℝ (OSSchwartz.OSPreHilbert (yukawaForm m hm) ⋯). OSPreHilbert is the single-order (n = 1) quotient before completion, which its own docstring calls a prototype and not the OS pre-Hilbert space; the unit's docstring says 'Single-Order'. Connected variance is strictly positive (yukawa_connected_variance_pos). |
| partly | SchwartzOSMassGapHypotheses inhabitation and mass-gap decay | yukawa_satisfies_massGapHypotheses : SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint m hm) m is proved, all three fields. The bundle is a lower bound on the decay rate: a probe theorem shows it also holds for every 0 < m' ≤ m (pure kernel). Nothing shows it fails for m' > m, so m is not shown to be the gap. |
| true | No Wightman reconstruction or SchwartzTwoPointTie claim | grep for SchwartzTwoPointTie, WightmanTheory, fieldMap, hasMassGap, Wightman, reconstruct in the unit: no hits. The receipt says field-operator reconstruction is not constructed. |
| true | Integrals converge; no statement holds by Bochner's zero default | integrable_yukawaIntegrand (m > 0) backs the form's definition and its linearity. integrable_spatialSliceFourier, integrable_yukawaLaplaceMode_integrand, integrable_yukawaLaplaceFiber and integrable_yukawaSliceMultiplier back the Laplace bridge; the Fubini swaps are given integrability proofs. Headline statements mention only yukawaForm. Strict positivity theorems (yukawaFormGeneral_self_pos_of_ne_zero, yukawa_positi |
| partly | Laplace bridge goes via the cosine-Laplace integral and 1D Fourier inversion | fourierInv_yukawaSlice is used by yukawaSlice_fubini_identity, which feeds yukawaForm_timeReflect_eq_laplace. integral_Ioi_exp_neg_mul_cos has no user in the module (probe: direct users []); fourier_exp_neg_abs is proved from Mathlib's integral_exp_mul_complex_Ioi/Iic. |
| partly | Explicit O(4) symmetry breaking of the massiveGaussian control | massiveGaussianKernel_not_o4_invariant : ¬ ∀ R x, massiveGaussianKernel m (R x, 0) = massiveGaussianKernel m (x, 0). This is about the kernel function. The unit has no statement that the bilinear form or massiveGaussianSchwartzTwoPoint is not invariant; unit 8 has one. |
| true | Receipt gates: imports 22 at baseline, 0 conditional-form hits, dashboard-yaml-lint 631/631 | On a scratch tree of main 1166e9381 plus the unit: 'imports GATE: green — 22 nuclear imports, at baseline'; 'SUMMARY: 26 conditional-form, 4 tautological / 27059 total theorems' with 0 mentions of the unit; 'SUMMARY: 631/631 files fully valid, Errors: 0'. Also 'architecture-layers: green — 16 upward edge(s), all registered debt' with 1269 modules. |
| unchecked | Receipt: targeted lake build completed (18267 jobs) | lake build was not run. The overlay compile of the same source against main's oleans exits 0. |
| true | Compatible with main and the root lint | A probe importing PhysProof (root) and the unit elaborates with no duplicate-declaration error. '#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof' over the unit and its dependencies: 'Found 0 errors in 2789 declarations'. |
| false | The nine branches are orthogonal | Unit 8 (434700b05) adds def swapTimeSpace01 to SchwartzMassiveControl.lean, which this unit imports, in the same namespace. Compiling the unit against unit 8's SchwartzMassiveControl: 'SchwartzYukawaControl.lean:1669:4: error: `PhysProof.Physics.QFT.Axioms.swapTimeSpace01` has already been declared'. The registry row lists dependencies: []. No exact name collision with the other seven branches. |

### agsp

| Verdict | Claim | Evidence |
|---|---|---|
| false | Held finding 1 is closed (area_law_of_exact_boundary_agsp is a log-rank bound with the area scaling assumed; delta = 0 forces K = \|Omega><Omega\|) | git diff 62c0da52f aa9402a03 -- PhysProof/Targets/GridAGSP.lean prints nothing. GridAGSP.lean:820-829 still reads '(hagsp : IsCutOperatorAGSP Ω A K D 0) ... (hD : D ≤ d_cut ^ k) (hk : (k : ℝ) ≤ boundary A)'. The new module instantiates it in exactly the degenerate form: bellDimer_richardsonStep_eq_projector (new file 958-961) proves 'richardsonStepMatrix bellDimerParentHamiltonian 0 1 1 = stateProjector originBellDim |
| false | Held finding 2 is closed (the Richardson half and the entropy half compose) | grep IsCutOperatorAGSP over both files: the only hypothesis use is GridAGSP.lean:825 with delta = 0. richardson_boundary_isCutOperatorAGSP (new file 515-531) and grid_hamiltonian_richardson_isCutOperatorAGSP (816-830) conclude delta = richardsonRatio ^ m. The one place the two meet is Control A, where r = 0 ('richardsonRatio 0 1 1 = 0', line 959). probe_ratio_zero_iff: r = 0 iff E_max = E0 + Delta (pure kernel). In C |
| partly | Held finding 3 is closed (IsCutOperatorAGSP has a non-degenerate satisfying instance and a rejecting control) | New satisfying instances: Control A (line 979, K = \|Phi><Phi\|, D = 4, delta = 0, entangled state) and Control B (lines 1052-1054, D = 6^m, delta = (3/5)^m, entangled state). Control B for m >= 1 is a real instance of the fixed-point and contraction clauses. The rank clause is uninformative in both (see finding). No statement of the form '¬ IsCutOperatorAGSP' exists in either file (grep '¬': only '¬ HasCutSchmidtRan |
| false | Held finding 4 is closed (module header's contraction rate for spectralStepCLM) | GridAGSP.lean:23-26 unchanged: 'both the endpoint affine filter `spectralStepCLM` and the optimal shifted-center Richardson filter `richardsonFilterCLM` fix `Ω`, preserve `(ℂ ∙ Ω)ᗮ`, and contract every orthogonal state ... at rate'. Yesterday's counterexample re-run against the aa9402a03 overlay: endpoint_filter_not_at_richardson_rate depends on [propext, Classical.choice, Quot.sound]. |
| true | 100% pure kernel, 0 sorry, 0 custom axioms on the new module | Overlay compile of both files exit 0. probes/ProbeAx.lean (Lean.collectAxioms over every public constant of each module): GridAGSP theorems=38 defs=15, GridAGSPLocalHamiltonian theorems=47 defs=11, 'nonstandard-axiom decls=[]' for both. grep finds no sorry, native_decide, axiom or implemented_by in the new file; three uses of decide. |
| true | 60 declarations = 11 definitions + 49 theorems (47 public, 2 private); assert_no_sorry on all 49 and assert_pure_kernel on all 60 | grep counts in GridAGSPLocalHamiltonian.lean: theorem 49 (2 private), def 11, assert_no_sorry 49, assert_pure_kernel 60; a script confirms every declared name has its guard and no guard names a missing declaration. |
| true | Both modules compile against main 1166e9381 and no declaration name clashes with main | Scratch overlay (symlink mirror of main's oleans, lean -o per module with the lakefile options, no build lock): GridAGSP 4.9 s, GridAGSPLocalHamiltonian 3.5 s, exit 0, no warning or error lines. probes/ProbeClash.lean with 'import PhysProof': 'checked 111 names; clashes with main env: []'. The other units in this round touch no file under Targets/Grid* or Physics/Quantum/Grid*. |
| true | grid_hamiltonian_richardson_isCutOperatorAGSP: for IsGridHamiltonian with UniqueGround and FullSystemGap, the m-step Richardson matrix at E_max = 3 L^2 J is a ((2 + \|boundaryEdges A\| q^2)^m, r^m) cut-operator AGSP with \|boundaryEdges A\| = boundary A and 0 <= r < 1 | Statement at new file 816-830 reads as claimed; the rank is derived from IsGridHamiltonian alone (hamiltonian_boundary_decomposition, hasCutSchmidtRankLe_of_boundaryEdge), not assumed. Non-vacuous: probe_grid_theorem_instance instantiates it at L = 2, q = 2, J = 2 on the local Bell-dimer Hamiltonian (rank base 10, ratio 23/25), pure kernel. The unit itself only #checks it. |
| true | An affine shift alpha*1 + beta*(H_A + H_Ac) of a decoupled bulk has cut rank at most 2 regardless of volume | hasCutSchmidtRankLe_affine_supported_bulk, new file 304-315; hypotheses are only SupportedOn H_A A and SupportedOn H_Ac Aᶜ; pure kernel. |
| true | Control A: unique ground state, gap 1, ceiling 1, IsCutOperatorAGSP at rank 4 and delta 0, rank 1 impossible, entropy = log 2, entropy <= log 2 * boundary | bellDimer_parent_hamiltonian_agsp_control, new file 974-983, pure kernel. Each conjunct is true. Three caveats are in the findings: K₁ is \|Ω><Ω\|, rank 4 holds for every operator on this cut, and the last conjunct follows from the sixth. |
| true | Control B: IsGridHamiltonian 2, unique ground state, gap 1, and a (6^m, (3/5)^m) IsCutOperatorAGSP family for every m | local_bellDimer_grid_agsp_control, new file 1048-1054, pure kernel. The Hamiltonian is the existing edge-dressed one from GridEdgeGround.lean. The same family holds with rank 4 for every m (probe_controlB_trivial_rank). |
| partly | The two controls are non-degenerate | State: entangled in both (entropy log 2, not a product). Operator: Control A's K is the rank-one projector onto the ground state; Control B's K is the identity at m = 0 and, for m >= 1, (1 - (2/5) H)^m. Rank clause: probes/ProbeSem2.lean probe_every_operator_rank_four (K : Operator 2 2) : HasCutSchmidtRankLe originCornerCut K 4, pure kernel, so D = 4 and D = 6^m hold for every operator on this cut. |
| true | GridAreaLaw.uniform_area_law_unconditional remains untouched and open | git diff --quiet 1166e9381 aa9402a03 -- PhysProof/Targets/GridAreaLaw.lean exits 0. probes/ProbeOpen.lean in the overlay: 'uniform_area_law_unconditional depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]' and 'declarations in the unit that mention UniformAreaLaw or uniform_area_law_unconditional: []'. |
| true | Honesty detectors: 0 hits on GridAGSPLocalHamiltonian.lean | main's detect-conditional-form, detect-unused-hypothesis, detect-exfalso-vacuous and detect-vacuous run on scratch copies of both files: total_theorems 93, 0 findings in each. |
| true | dashboard-yaml-lint: 0 errors and 0 warnings on the new card | main's scripts/dashboard-yaml-lint.sh on a scratch copy: 'SUMMARY: 1/1 files fully valid, Errors: 0, Warnings: 0'. The lint does not check that blocks/blockedBy ids exist. |
| partly | lake-build of PhysProof.Targets.GridAGSPLocalHamiltonian: 0 errors, 0 warnings | Not rebuilt with lake. Overlay compile on main: no warning lines. The trace in Gemini's worktree (.worktrees/gemini-grid-agsp-local-cutrank-2026-11-12/.lake/build/lib/lean/PhysProof/Targets/GridAGSPLocalHamiltonian.trace) has 22 info entries and no warning or error entry; that build was on base b71d40d8f. |
| true | Root gating linters pass on the new declarations | probes/ProbeLint.lean: '#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof' over the module's import closure: 'Found 0 errors in 394 declarations'. Default #lint reports 34 docBlame errors, none on a declaration of this unit. |
| false | 62c0da52f is a reviewed predecessor (receipt line 5, commit body) | git log dates: aa9402a03 2026-11-12T17:38:22-07:00; 1166e9381 (the receipt that held 62c0da52f) 2026-11-12T18:25:18-07:00. The predecessor was submitted, then held. |
| partly | The three cited papers exist as cited | arXiv:1301.1162 (Arad, Kitaev, Landau, Vazirani) and arXiv:0705.2024 (Hastings, JSTAT P08024) match. The third does not: arxiv.org/abs/2010.06522 is Shibata and Yanagawa, 'Elementary construction of minimal free resolutions of the Specht ideals...' (math.AC); doi.org/10.1007/s00220-022-04381-y returns HTTP 404. |
| partly | imports gate green at 50 nuclear imports, at baseline | Not re-run. Main's baseline is now 22 (2026-11-12b receipt). The unit's four import lines are all PhysProof modules (GridAreaLaw, GridEdgeBell, GridAGSP, GridParentHamiltonian), so it adds no whole-library import. |

### lint-records

| Verdict | Claim | Evidence |
|---|---|---|
| true | Typed scope stack: sections and mutual blocks no longer pop or extend namespaces | Dumped the new qual_decls_and_ns for main and classified every PhysProof.-prefixed entry in a Lean probe (import PhysProof): 36536 entries = 32861 decl, 1878 private, 1139 decl+ns, 574 ns, 84 mixed, 0 NONE. Instrumented tracker over 1268 files: 0 `end` without a pop, 0 unrecognised scope-like lines; 555 files end with one unclosed `noncomputable section`, which Lean allows. |
| partly | Every finding that disappears is a real false positive | Old 1563 findings / 3575 checked, new 1449 / 12552 over JOURNAL, META, docs, Papers and root md (3797 files). 1021 findings (459 names) disappear. Lean env: 376 declarations, 10 private declarations, 67 namespaces, 3 namespace+directory, 1 `PhysProof.lean` (root file exists), and 2 directory-only names (`PhysProof.Physics.QFT.Constructive`, `PhysProof.Foundations.InformationTheory`) that are no declaration, namespace |
| partly | Cross-file namespace resolution does not let a short name resolve through an unrelated namespace | Namespace branch is exact-match: fixture with `foo` only in PhysProof.Alpha flags `PhysProof.Beta.foo`; on main `PhysProof.GridAreaLaw.stones_theorem` is flagged. The module-path branch (pre-existing, kept at line 967) still resolves any source token: old and new both accept `PhysProof.Targets.GridAreaLaw.hsep` and `PhysProof.Targets.GridAreaLaw.stones_theorem`. |
| true | Handles `end` without a name, nested sections, reopened namespaces, private and protected declarations | Fixtures F1, F2, F6: new flags exactly the fake names (`PhysProof.N.top`, `PhysProof.N.top2`, `PhysProof.N.Inner.a`, `PhysProof.Foo.z`, `PhysProof.N.Foo.q`, `PhysProof.N.r`) and accepts every real one, including a section named like its namespace. |
| partly | Names inside comments and strings are not registered | Block, nested, line and doc comments and the `/-/--` opener are handled (fixture F7: `PhysProof.Ghost.in_comment`, `PhysProof.N.in_doc`, `PhysProof.N.in_weird` flagged). A multi-line string literal is not: `_lean_comments.py` ends a string at the newline, so `PhysProof.N.Evil.in_string` is accepted while Lean reports `Unknown identifier`. No instance on main (0 NONE above). |
| true | Declaration header matching extended to `public` and `meta`, dotted names and `_root_.` | New regex vs canonical DECL_RE over main's cleaned sources: 36214 lines matched by both with the same name, 0 only by the old, 8 only by the new (all `public def` in PhysProof/Linter.lean). Mutant ignoring `_root_.` fails test_declaration_modifiers_and_cli_exit_codes. |
| true | Receipt: Wave 4 receipt goes from 11 false positives to 0 across 72 citations | Old on the w4 worktree: `FABRICATED RECORD CITATIONS (11)`; new: `check-records OK: 72 citation(s) verified across 1 file(s).` Same 11 and 72 with main as root. |
| true | Receipt: 6 tests pass; self-test ALL PASS; test-infra-audit-fixes check-records test passes; own receipt verifies 11 citations | From an extracted symlink mirror of main: `Ran 6 tests in 12.447s OK`; `--self-test` prints `ALL PASS`, exit 0 (817249 tokens from 12242 files here; the receipt says 818225 / 12355); `-k test_lint_name_existence_check_records` OK; `check-records OK: 11 citation(s) verified`. |
| true | A planted mutant makes a test fail | 14 mutants in the new logic, 10 killed (named section as namespace, closed-scope reject dropped, named end pops one frame, no backtick blanking, any .lean path exists, full qualification dropped, mutual untracked, child of any namespace trusted, directory rule dropped, `_root_.` ignored). Survivors: qual set fed every token, old loose step-4 rule, bare `end` pops nothing, unmatched named `end` pops top. |
| true | The INTEGRITY_CHECKS gate does not change | Makefile:409 lists name-exists-lint; Makefile:1519 runs `--summary` with no `--strict`. AST diff: only _load_record_decl_universe, _module_or_qualified_exists, check_records and self_test change; scan, main, name_present, build_token_set are identical. Both versions print `name-existence: 81 critical (57 name, 24 path), 332 advisory, 141 planned` and exit 0; the finding lists are equal. |
| true | `--check-records` is not in a hook or gate | `git grep` for check-records / lint-name-existence at 1166e9381 over Makefile, scripts, .githooks, .claude, tests: the only caller is tests/test-infra-audit-fixes.py:707-748. |
| false | Receipt: `.lean` citations pass when backed by an actual `.lean` file | JOURNAL/session-317.md:16 cites `.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean`, which exists (4383 bytes); new prints `[fabricated_path] lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean`. |
| partly | Receipt: `.decl-index.json` and the two sets hold only genuinely declared names | The sets also hold every suffix of a qualified name (line 899-902) and whatever an untracked `.decl-index.json` lists. On main the index changes nothing: runs with and without it give the same 1531 findings on a frozen mirror. |
| true | Zero Lean source changes; three files touched; merges cleanly | `git show --stat b20bf9c6c`: receipt.md, scripts/lint-name-existence.py, tests/test-lint-records-namespaces.py. `git diff --name-only 221e73044 1166e9381` over those paths is empty. scripts/_lean_comments.py, _lean_decl_re.py and _atomic_json.py are identical between 1166e9381 and b20bf9c6c. |

## Overstatements


### smooth-lift

| Where | Claim | What the code does |
|---|---|---|
| TemperedWightman.lean:611-612 docstring; header line 57; Scope note Update bullet line 78 | meanFieldWightmanTheory has a non-vanishing connected 4-point function / is isNonGaussian | Only the project predicate holds (W₄ = 1 against pairings summing to 3). The field is a c-number with W₁ ≠ 0; all n-point functions are products of one-point functions, so the truncated 4-point function is 0. |
| receipt.md §1B | schwartzIntegral_poincareActTestFn proved via MeasureTheory.addHaar_image_linearMap and lorentzMatrix_det | Neither name occurs in the file (0 hits each). The proof uses `Measure.map_linearMap_addHaar_eq_smul_addHaar` and `Λ_inv.prop.2.1`. The receipt also cites `HasDerivAt.continuousAt` for the C¹ theorems, which the code does not use. |
| receipt.md §2 | 0 errors, 0 module linter warnings | The overlay compile of SmoothHorizontalLift.lean emits one Lean linter warning at 607:56 (unused simp argument). Zero errors is confirmed. |
| SmoothHorizontalLift.lean:8 (@dashboard label, unchanged) and line 14 (relevance) | 'Smooth Matrix Horizontal Lift'; 'proves C¹ lifts & semigroup law' | The most that is proved is ContDiff ℝ 1 under Continuous A; nothing is C^∞, and existence of lifts is shown only for the two explicit controls. The relevance line now describes a refactor ('Delegates matrix entry norms...') in place of why the module matters. |
| SmoothHorizontalLift.lean:497 section header and 569 docstring | 'Non-Trivial Concrete SU(2) Horizontal-Lift Positive Controls'; 'Genuinely time-varying non-constant skew-Hermitian su(2) connection' | True as worded, but both controls live in the same one-generator so(2); the sin control is the constant control reparametrized. Only the constant one is labelled single-generator. |
| SmoothHorizontalLift.lean:98-99 Update bullet | Proved ContDiff ℝ 1 / ContDiffOn ℝ 1 regularity when A is continuous | The ContDiffOn result needs a derivative within [a,b] at every point of [a,b]; it does not apply to IsIntervalMatrixHorizontalLift as defined. |
| TemperedWightman.lean:17-36 header | Strong vector-norm seminorm temperedness is one of 'four standard Streater-Wightman regularity and algebraic clauses' left implicit | The Streater-Wightman axiom is weak temperedness of matrix elements; strong continuity of f ↦ φ(f)ψ is a consequence there. Here it is assumed as a structure field and not derived from matrixElementCLM. |
| SchwartzMassiveControl.lean:47-56, 364-366 docstrings | Not invariant under 'O(4) Euclidean rotations' | The witness is the coordinate swap x₀ ↔ x₁, a reflection with determinant −1. Non-invariance under O(4) is what is proved, and the theorem names say O4. Non-invariance under a proper rotation follows easily but is not stated. |
| 434700b05 commit message | We close all five integration-review findings | Four closed outright. The inhabitant finding is closed in letter (fieldMap ≠ 0), with H = ℂ and identity Poincaré action. The major SchwartzTwoPointTie finding from the same review is outside the five and unchanged. |

### yukawa

| Where | Claim | What the code does |
|---|---|---|
| Module header lines 38-40 and 104-107; commit message bullet 2 | The propagator is bridged to the Laplace representation 'via ∫₀^∞ e^{-ωt} cos(p₀t) dt = ω/(p₀²+ω²) and 1D Fourier inversion'; 'hence' the Fourier transform of e^{-ω\|t\|}. | integral_Ioi_exp_neg_mul_cos is used by no declaration. The bridge runs through fourier_exp_neg_abs and fourierInv_yukawaSlice. |
| Module header line 88 | massiveGaussianSchwartzTwoPoint 'has infinite rank'. | No rank statement about the Gaussian control exists in the repository. |
| Docstring of yukawa_semigroup_decay, line 1285 | 'Exact Dispersion-Resolved Semigroup Formula'. | The theorem is the inequality S2(θf, T_τ f) ≤ e^{-mτ} S2(θf, f). |
| Docstring of yukawaFormGeneral, lines 289-291 | For m ≤ 0 a linear map is still obtained through Bochner's zero default. | The definition takes hm : 0 < m, and nothing is proved for m ≤ 0. |
| Module header lines 88-91; card relevance; PLAIN block | The Gaussian control 'violates O(4) Euclidean rotation invariance (proved explicitly below)'. | The theorem is about the kernel function at (R x, 0). The unit has no statement that the bilinear form is not invariant. |
| @dashboard card, lines 7-8 | blocks: os_recon; blockedBy: os_axioms. | Reconstruction.lean neither imports nor uses the module, and the module's import closure does not contain OsterwalderSchrader.lean. |
| PLAIN block ('exponential mass-gap decay'); card desc; yukawa_satisfies_massGapHypotheses | Reads as: the control has mass gap m. | A decay bound at rate m is proved. The hypothesis bundle holds for every 0 < m' ≤ m and is not refuted above m. |
| Receipt, 'Honest Scope' section | S2 = (-Δ + m²)⁻¹. | True as the definition of the Fourier multiplier. No theorem relates the form to the Laplacian or to a position-space kernel. |
| Receipt, section 1 | schwartzFourierReal is built 'via SchwartzMap.fourierTransformCLM ℂ'. | The code uses SchwartzMap.fourierTransformCLM ℝ (line 169). |

### agsp

| Where | Claim | What the code does |
|---|---|---|
| GridAGSPLocalHamiltonian.lean:15 (@dashboard relevance) | 'Connects local gapped Hamiltonians ... directly to quantitative IsCutOperatorAGSP certificates ... Validated on genuinely entangled Bell-dimer Hamiltonians (S(rho_A) = log 2 > 0)' | The certificates are real but nothing consumes them: no entropy bound is derived from any (D, δ) with δ > 0. On both controls the certified rank is at or above the rank every operator has across the chosen cut (kernel-checked). Honest wording: 'Upper-bound rules for operator Schmidt rank across a cut, and a (D, δ) pair for powers of the one-step Richardson matrix of a gapped grid Hamiltonian. The pair is not area-law |
| GridAGSPLocalHamiltonian.lean:37 (NARRATIVE) | 'Section 1 proves the complete operator cut-rank calculus' | Section 1 proves upper-bound rules (zero, identity, local, sum, scalar, product, power). There is no lower bound, no adjoint or transpose rule and no statement that the bounds are attained. |
| GridAGSPLocalHamiltonian.lean:967-973 and 56-57 (Control A docstring and NARRATIVE) | 'its 1-step Richardson filter K₁ has contraction factor 0 ... and directly feeds area_law_of_exact_boundary_agsp' | K₁ is the projector \|Φ⁺⟩⟨Φ⁺\| (the unit's own line 960). The Hamiltonian 1 - \|Φ⁺⟩⟨Φ⁺\| is a global four-site matrix, not a sum of local terms. The rank 4 comes from the state's Schmidt rank 2, which already gives entropy <= log 2; the route through the 'area law' theorem returns the weaker 2 log 2. |
| GridAGSPLocalHamiltonian.lean:1042-1047 (Control B docstring), commit body | 'an explicit (6 ^ m, (3 / 5) ^ m) IsCutOperatorAGSP family for every m' | True, and the same family holds with rank 4 for every m, because every operator on this grid has cut rank <= 4 across a one-qubit region. At m = 0 the operator is the identity. 6 * 3/5 = 18/5 and 6 * (3/5)^2 = 54/25 are both above 1, so the pair is outside the regime the AGSP literature uses (literature remark, not checked against the paper text). |
| GridAGSPLocalHamiltonian.lean:59-61, receipt section 2, commit body last paragraph | uniform_area_law_unconditional is 'genuinely open pending 2D spatial truncation and multi-scale detectability coarse-graining' (and 'approximate-AGSP Fannes-Audenaert tail summation') | This names one unverified route as what the target is waiting for. Nothing in Lean supports it. The 2026-11-13 receipt records that the tracked route is the port of the TNLean formalisation (decision s937-area-law-port-route). Honest wording: 'remains open; this module does not bear on it.' |
| GridAGSPLocalHamiltonian.lean:400-401 | 'Matrix realization of the optimal 1-step Richardson spectral-gap filter' | No optimality statement is proved, as noted for GridAGSP.lean:247-252 yesterday. |
| META/gemini-grid-agsp-local-cutrank-2026-11-12/receipt.md:5 and commit body | 'Reviewed Predecessor Commit' / 'Built ... on reviewed predecessor 62c0da52f' | The predecessor was submitted, not reviewed, when this was committed (17:38 -0700); it was held 47 minutes later (1166e9381, 18:25 -0700). The unit is stacked on a held module. |
| receipt section 2 | 'completely eliminating the naive volume factor (L ^ 2) ^ m from the per-step operator cut-rank base!' | The per-step base is indeed 2 + boundary A * q^2. The volume returns through the degree: the same paragraph says m = Θ(L² J / Δ) for O(1) contraction, so the bound at fixed contraction grows like exp(L² log boundary A). |
| GridAGSP.lean:8-14, 33-34, 910 and commit 62c0da52f (all unchanged) | 'the AGSP area-law bridge'; 'the exact boundary-factored AGSP area law'; 'Non-vacuous positive and negative controls' | Unchanged from the text that was held. See the 2026-11-13 receipt's gridagsp overstatement table; every row still applies. |

### lint-records

| Where | Claim | What the code does |
|---|---|---|
| receipt.md, Summary of Changes, `.lean` File & Cross-File Namespace Resolution | Backticked `.lean` citations "pass when backed by an actual `.lean` file and report `fabricated_path` when absent". | Only files at the root, under PhysProof/ or tests/, or cited by full repo-relative path pass. Mathlib files on disk, tracked META files cited by basename and dot-prefixed paths are reported as fabricated: at least 553 of the 903 new path findings on main's records name real files. |
| commit message, second bullet | The new resolution verifies package directories and namespaces "while still flagging ghost modules and closed-scope namespace combinations". | A module or namespace name that does not exist passes whenever a directory of the same dotted path exists (`PhysProof.Physics.QFT.Constructive`), and `PhysProof.<real module path>.<any source token>` still passes. |
| receipt.md, Summary of Changes, first section, last bullet | The qualified sets are populated from declared namespaces, source declarations and index entries, "never arbitrary file tokens". | True of the two sets apart from suffix qualifications such as `Expr.correct_lit`, but acceptance still falls back to the all-tokens set at line 967, so a local `have` name resolves after a real module path. |
| receipt.md, `_is_excused` bullet | Blanking code spans prevents an identifier substring like `nonexistent` in a code span from excusing itself or neighbouring spans. | It holds when the 260- or 80-character window does not cut a span. When it does, ticks pair off by one and the prose is blanked instead of the code; one new false finding on main (`tied`) comes from this. |
| receipt.md, Remaining Work & Integrator Notes | "None". | The new test file is in no Makefile target, and the self-test target is not part of `make test`, so nothing runs the 6 tests unless the integrator wires them. |

## Minor findings (one reviewer, not verified)


### smooth-lift

- **The new SchwartzOSTheory import silently rebinds `SchwartzSpace4` in TemperedWightman, changing the elaborated type of the structure fields and 13 existing theorems (definitionally equal, not a weakening)** (`PhysProof/Physics/QFT/Axioms/TemperedWightman.lean`)
- **meanFieldWightmanTheory_isNonGaussian docstring claims a non-vanishing connected 4-point function; the model is a deterministic c-number field whose truncated functions above order 1 all vanish** (`PhysProof/Physics/QFT/Axioms/TemperedWightman.lean`)
- **su2SinConnection is again inside the one-generator subalgebra; su2SinLift is su2RotationLift 1 reparametrized, and its docstring does not say so** (`PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean`)
- **New intervalHorizontalLift_zero_unique_of_bounded has no positive control; the orphan-premise report gains one high-tier row** (`PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean`)
- **The interval C¹ theorem is stated for a different hypothesis than the module's interval-lift predicate, and nothing connects the two** (`PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean`)
- **@[simp] on the derived fieldMap_add / fieldMap_smul never fires: the explicit `_enh` argument does not occur in the left-hand side** (`PhysProof/Physics/QFT/Axioms/TemperedWightman.lean`)
- **One new Lean linter warning (unused simp argument)** (`PhysProof/Geometry/FiberBundle/SmoothHorizontalLift.lean`)

### yukawa

- **Near-duplicate of unit 8's theorem, with names differing only in letter case** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **Header and commit say the Laplace bridge goes via the cosine-Laplace integral; that lemma is used by nothing** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **The mass-gap bundle holds at every rate 0 < m' ≤ m on this control; nothing shows m is the gap** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **Header says massiveGaussianSchwartzTwoPoint 'has infinite rank'; no rank theorem for it exists** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **yukawa_semigroup_decay docstring is headed 'Exact Dispersion-Resolved Semigroup Formula'; the statement is one inequality** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **yukawaFormGeneral docstring describes an m ≤ 0 case that the definition excludes** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **New @dashboard card places the control between os_axioms and os_recon; neither edge is an import or use relation** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)
- **schwartzOrthogonalPullback and productTwoPoint restate existing API at E = Spacetime4** (`PhysProof/Physics/QFT/Axioms/SchwartzYukawaControl.lean`)

### agsp

- **Held finding 3 is partly closed: there is still no rejecting statement for IsCutOperatorAGSP** (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)
- **Control A's last conjunct follows from its sixth, and richardson_boundary_isCutOperatorAGSP states its conclusion twice** (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)
- **boundaryEdges, card_boundaryEdges_eq_boundary and not_forwardAdjacent_symm repeat existing declarations in the same namespace** (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)
- **The card's blocks and blockedBy ids name nodes that do not exist** (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)
- **The new module's card and narrative omit the volume scaling that the GridAGSP header and the unit's own receipt state** (`PhysProof/Targets/GridAGSPLocalHamiltonian.lean`)
- **Yesterday's minor items on GridAGSP.lean and its receipt are all unchanged** (`PhysProof/Targets/GridAGSP.lean`)

### lint-records

- **The new test file is run by nothing** (`tests/test-lint-records-namespaces.py`)
- **Test 6 depends on another worktree by absolute path and on live declaration names** (`tests/test-lint-records-namespaces.py`)
- **Module-path branch still resolves any source token (pre-existing, kept for one-segment remainders)** (`scripts/lint-name-existence.py`)
- **Names that exist only in the untracked `.decl-index.json` now verify as namespaces and full names** (`scripts/lint-name-existence.py`)
- **Parser edge cases that accept a fake name or flag a real one; no instance on main** (`scripts/lint-name-existence.py`)
- **Backtick blanking in `_is_excused` pairs ticks by position in a truncated window** (`scripts/lint-name-existence.py`)

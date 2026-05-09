### PhysProof/Physics/Classical/Hamiltonian.lean
**Confidence:** 86
**Summary:** Legendre transform, Hamilton flow, symplectic form, energy conservation — fully proved with Mathlib calculus.

- Honest-count: 7 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `legendreTransform`, `hamilton_eulerLagrange_equiv`, `canonicalSymplecticForm_nondegenerate` carry concrete content.
- Contagion: clean
- Physical realism: pass — Mathlib NormedAddCommGroup configuration space, supercoercivity hypothesis on Lagrangian.
- Witness depth: full at the autonomous-Lagrangian / NormedAddCommGroup level.
- Documentation: pass — Arnold + Goldstein references, ~931 LOC structured exposition.

**Justification:** Full assert_no_sorry guard on all seven declarations. The Legendre involutivity proof and the Euler-Lagrange ↔ Hamilton equivalence are nontrivial calculus over a NormedAddCommGroup — proper mathematical work, not a stub.  Documentation cites Arnold's *Mathematical Methods of Classical Mechanics* and Mathlib infrastructure choices are coherent. Push down only because abstraction over NormedAddCommGroup leaves the path-integral / generalized-coordinate cases as future scope.

### PhysProof/Physics/Classical/Lagrangian.lean
**Confidence:** 87
**Summary:** Fundamental lemma + first variation + Euler-Lagrange equivalence; ~896 LOC fully proved.

- Honest-count: 5 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — Frechet-derivative based formulation, no vacuous quantifiers.
- Contagion: clean
- Physical realism: pass — autonomous Lagrangian on NormedAddCommGroup configuration space; integration-by-parts handled.
- Witness depth: full
- Documentation: pass — explicit references to Mathlib's integration_by_parts and differentiation_under_integral lemmas.

**Justification:** All five core declarations (`fundamental_lemma_calculus_of_variations`, `first_variation_formula`, `first_variation_by_parts`, `action_stationary_iff_eulerLagrange`, `isEulerLagrange`) carry assert_no_sorry guards. The proof is over 800 lines of substantive Frechet-derivative calculus, not stub-level. Mathlib usage is principled (the integration-by-parts step is the genuinely hard ingredient and is correctly invoked).

### PhysProof/Physics/Classical/Maxwell.lean
**Confidence:** 84
**Summary:** Maxwell as U(1) Yang-Mills; Bianchi + 3+1 decomposition + gauge invariance proved via Schwarz symmetry.

- Honest-count: 5 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `electromagneticTensor_eq_fieldStrength` checks the Yang-Mills bracket vanishes for U(1).
- Contagion: clean
- Physical realism: pass — Jackson 3rd ed. + Bleecker referenced; Killing form normalization explicit.
- Witness depth: full at the smooth-1-form level on ℝ⁴.
- Documentation: pass — substantive narrative tying Maxwell to non-abelian Yang-Mills.

**Justification:** All five guards present: `maxwellAction`, `maxwellAction_eq_yangMills`, `maxwellBianchi`, `maxwell_3plus1`, `maxwell_gauge_invariance`. The Bianchi identity proof uses Schwarz symmetry of mixed partials; the gauge-invariance proof uses linearity of `fderiv`. The U(1)-as-special-case-of-YM identification is structurally important for the larger PhysProof attack on the Yang-Mills mass gap.

### PhysProof/Physics/Classical/Noether.lean
**Confidence:** 85
**Summary:** Noether's conservation theorem + three classical instances (translation/rotation/time-translation) on autonomous Lagrangian.

- Honest-count: 5 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `ActionSymmetry` carries the smooth-1-parameter family explicitly; conservation stated as time-derivative of charge equals zero.
- Contagion: clean
- Physical realism: pass — three regularity hypotheses on the trajectory, named explicitly.
- Witness depth: full
- Documentation: pass.

**Justification:** All five guards (`NoetherCharge`, `noether_conservation`, three corollaries). The narrative explicitly notes the `sorry`'d hypotheses are regularity, not the conservation argument. Substantive mathematical content: ~767 LOC. Push down only because the formulation is over a generic NormedAddCommGroup rather than over a specific principal-bundle gauge field.

### PhysProof/Physics/Classical/YangMillsClassical.lean
**Confidence:** 84
**Summary:** Classical Yang-Mills action with Lie-algebra connection; gauge invariance + Bianchi proved Schwarz-style; Bleecker reference.

- Honest-count: 6 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `GaugeField` requires NormedAddCommGroup gauge algebra and explicit field strength.
- Contagion: clean
- Physical realism: pass — Bleecker's Theorem 3.3.1 explicitly cited for gauge covariance.
- Witness depth: full at the abstract-Lie-algebra-valued-1-form level.
- Documentation: pass.

**Justification:** Six guards present (`yangMillsAction`, `ymLieAlgebra`, `bianchi_identity`, `fieldStrength_gauge_covariant`, `yangMillsAction_gauge_invariant`). Substantive proof of Bianchi via Schwarz symmetry of mixed partial derivatives applied to Lie-bracket-valued 2-forms. AdjointRep skip is for a structure, not a theorem (legitimate). Push down because formulation is over a generic NormedAddCommGroup gAlg without compactness or simplicity hypothesis — the latter come in YM2D.

### PhysProof/Physics/CondensedMatter/BandGap.lean
**Confidence:** 84
**Summary:** Band gap = mass gap definitional bridge; SSH + silicon instantiations with PVM/spectral-projection wiring.

- Honest-count: 5 genuine (3 def + 2 theorem)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `eigenspaceProjection` and `finiteDimPVM` carry concrete spectral content; SpectralMeasureSupportsSpectrum taken as hypothesis.
- Contagion: clean
- Physical realism: pass — SSH model is the concrete test case for topological band gap; ~983 LOC.
- Witness depth: full for finite-dimensional spectral case (SSH), declared-only for the L²-of-Bloch case.
- Documentation: pass — explicit milestone framing connecting QCD mass gap to band gap.

**Justification:** This is a milestone module: it makes precise the project-level identity HasBandGap := HasMassGap, applied uniformly to the SSH chain and silicon. The eigenspace-projection construction is non-trivial finite-dim spectral theory. The hypothesis form for SpectralMeasureSupportsSpectrum is honest (matches the ItFromBitBridge convention).

### PhysProof/Physics/CondensedMatter/BlochTheory.lean
**Confidence:** 80
**Summary:** Bloch waves, band structure, direct/indirect band gap definitions on EuclideanSpace ℝ; sorry-free.

- Honest-count: 1 genuine (`hasIndirectBandGap`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — BandStructure.ordered is built into the structure as an axiom of the type.
- Contagion: clean
- Physical realism: pass — proper distinction between direct and indirect gap (relevant for optical transitions in GaAs vs silicon).
- Witness depth: declared-only at the BandStructure-as-axiom level (BandStructure ordering taken as a structure axiom rather than derived from a Hamiltonian).
- Documentation: pass — Asbóth + Ashcroft & Mermin cited.

**Justification:** Smaller file (~227 LOC) but clean. The single guard is on `hasIndirectBandGap`, which is a direct definition (not a theorem). Berry connection / Chern number explicitly deferred. Push down because there is no derivation of the BandStructure from a Hamiltonian; the ordering is a field of the structure.

### PhysProof/Physics/CondensedMatter/CrystalLattice.lean
**Confidence:** 82
**Summary:** Bravais lattice, reciprocal lattice via 2π(Aᵀ)⁻¹, Brillouin zone (Wigner-Seitz cell); fully sorry-free.

- Honest-count: 3 genuine (`BravaisLattice.position`, `reciprocalBasis`, `BrillouinZone`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — uses `LinearIndependent` for basis, Mathlib's matrix-inverse formulation for the reciprocal basis.
- Contagion: clean
- Physical realism: pass — proper integer-coordinate `LatticeSiteVec` to avoid floating-point lattice translations.
- Witness depth: full
- Documentation: pass — Ashcroft-Mermin Ch 4-5, von Laue diffraction context.

**Justification:** Three previously sorry'd declarations now closed. The reciprocal-basis formula is computed explicitly via `Matrix.basisMatrix⁻¹ᵀ` rather than left abstract. Brillouin zone defined as Wigner-Seitz cell is the physically correct definition. Push down because Miller indices and the 14-Bravais-classification are deferred (acknowledged in `gemini-suggest`).

### PhysProof/Physics/CondensedMatter/TightBinding.lean
**Confidence:** 88
**Summary:** Tight-binding Hamiltonian as Hermitian matrix → CLM → UnboundedOperator with full spectral theorem proved.

- Honest-count: 6 genuine (1 def + 5 theorem/instance)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — full operator-domain handling at all six declarations.
- Contagion: clean
- Physical realism: pass — proper bridge from finite-dim matrix to UnboundedOperator with domain ⊤.
- Witness depth: full at the finite-dim case; bridge to infinite-dim spectral framework is correctly stated.
- Documentation: pass — Ashcroft-Mermin Ch 10 + SSH 1979 + Asboth-Oroszlany-Palyi 2016.

**Justification:** Genuinely valuable bridge module. `TightBindingHamiltonian.isSelfAdjoint` is a careful proof going matrix Hermiticity → CLM self-adjointness via star-algebra structure → inner-product symmetry → UnboundedOperator self-adjointness with explicit domain equality and adjoint-value verification. `spectrum_eq_eigenvalues` uses rank-nullity / closed-bijective-bounded-inverse machinery. This is exactly the operator-domain handling that Quantum/ files often skip — done right here. Push up because of full kernel/spectrum bridging.

### PhysProof/Physics/GUT/AnomalyCancellation.lean
**Confidence:** 82
**Summary:** Group-theoretic anomaly cancellation A(5̄)+A(10)=0 + gravitational anomaly + Spin(10) singlet 16; clean.

- Honest-count: ~7 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — anomaly coefficients packaged as `AnomalyCoefficient` (not a vacuous `True`).
- Contagion: clean
- Physical realism: pass — hypercharges with multiplicities (3·2·1/6 + 3·2/3 + ... = 0) computed in ℚ.
- Witness depth: full at the integer-anomaly-coefficient level; group-representation-theoretic content (Tr_R(T^a {T^b, T^c}) = A(R) d^abc) is taken as the *defining* convention.
- Documentation: pass — Bilal arXiv:0802.0634 + Adler 1969 + Georgi-Glashow 1974.

**Justification:** Numbers verified by `norm_num` and `simp` — the SU(5) anomaly miracle is a concrete calculation that's now machine-checked. The gravitational anomaly cancellation `gravitational_anomaly_cancels'` uses the hypercharge function from `StandardModelGroup.lean` rather than hard-coding. Push down because A(R) is taken as an integer parameter in the structure rather than computed from the representation; the underlying Tr identity is not in scope.

### PhysProof/Physics/GUT/CouplingUnification.lean
**Confidence:** 78
**Summary:** Beta coefficients (SM + MSSM), one-loop running, unification condition, Weinberg angle 3/8 at GUT.

- Honest-count: 5+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `unification_condition` packages the two equations correctly.
- Contagion: clean
- Physical realism: pass — measured couplings at M_Z from PDG 2024 in `measuredCouplings`.
- Witness depth: declared-only at the running-coupling level (no proof that the SM beta-coefficients arise from the SM matter content; they are postulated).
- Documentation: pass — Georgi-Quinn-Weinberg 1974 + Dimopoulos-Raby-Wilczek + Langacker-Luo.

**Justification:** Properly handles the GUT-normalized U(1) factor 5/3. The Weinberg-angle = 3/8 at the GUT scale is proved cleanly (`weinbergAngle_at_GUT`). The asymptotic-freedom signs (`b₃, b₂ > 0`, `b₁ < 0`) are checked. Push down because the β-coefficients are taken as numerical constants — the derivation `b_i = (11/3)C₂(G_i) − (4/3)Σ T(R_j) − (1/3)Σ T(S_k)` from particle content is not formalized.

### PhysProof/Physics/GUT/GeorgiGlashow.lean
**Confidence:** 86
**Summary:** SU(5) Georgi-Glashow with explicit block-diagonal SM↪SU(5) embedding, Z₆ kernel proof, fermion reps; substantive proof.

- Honest-count: 6+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `inclSM_SU5_mem` proves the image lies in `Matrix.specialUnitaryGroup (Fin 5) ℂ` (det = 1 + unitary).
- Contagion: clean
- Physical realism: pass — hypercharge powers (−2,+3) chosen so det = α⁻⁶·α⁶ = 1; explicit `circle_zpow_neg2_mul_exp` and `circle_exp_pi3_cubed` lemmas.
- Witness depth: full at the matrix-group level; the embedding map is constructed with `inclSM` as a `MonoidHom`.
- Documentation: pass — Baez-Huerta §3.1, Theorem 1, Cor 1 cited.

**Justification:** Real mathematical content. The unitarity argument for the embedding goes via `scaled_unitary_ct_mul` (sublemma) + `Matrix.fromBlocks_one` + `Matrix.submatrix_one_equiv`. Determinant check uses block-fromBlocks det formula + zpow arithmetic in `Circle`. The Z₆ kernel proof (`inclSM_kernel_isZ6`) and quotient-injectivity are nontrivial group-theoretic computations.

### PhysProof/Physics/GUT/PatiSalam.lean
**Confidence:** 78
**Summary:** Pati-Salam SU(4)×SU(2)×SU(2) embedding, kernel-Z₃, PS≅(Spin(6)×Spin(4))/Z₂ axiom-discharged.

- Honest-count: 4 genuine + 1 axiom-discharged
- Open sorrys: 0
- Axioms: 1 L4 (`PatiSalamSpinIsomorphismHolds.placeholder`)
- Statement integrity: pass — `inclSM_PS_kernel_isZ3` proved; `patiSalam_spin_isomorphism` is an opaque-Prop axiom-discharge.
- Contagion: clean
- Physical realism: pass — SU(4) Pati color-lepton unification + SU(2)_R left-right symmetric.
- Witness depth: declared-only on the spin-isomorphism (PS ≅ (Spin(6)×Spin(4))/Z₂ requires Clifford algebras Lawson-Michelsohn).
- Documentation: pass — Pati-Salam 1973/1974 + Baez-Huerta §4.

**Justification:** The structural pieces (PS group as triple product, SM↪PS embedding, Z₃ kernel) are properly proved. The spin-isomorphism is honestly axiom-discharged via `PatiSalamSpinIsomorphismHolds.placeholder` (level 4), with the retirement plan named (Mathlib + PhysProof Clifford-algebra support). Push down because the SM↪SU(4)→Spin(6) lift is not formalized.

### PhysProof/Physics/GUT/Spin10Model.lean
**Confidence:** 73
**Summary:** Spin(10) GUT axiomatized with Baez-Huerta commutative diagram axiom-discharged; one-generation 16-spinor decompositions.

- Honest-count: 3+ genuine + 1 axiom-discharged
- Open sorrys: 0
- Axioms: 6 L3 (`Spin10`, `Spin10.instGroup`, `Spin10.instTopologicalSpace`, `Spin10.instCompactSimpleLieGroup`, `inclSU5_Spin10`, `inclPS_Spin10`)
- Statement integrity: pass — Spin(10) and the embeddings axiomatized, dimension/decomposition formulas (10+5+1=16, 4·2+4·2=16, 2^4=16) proved by `norm_num`.
- Contagion: clean
- Physical realism: pass — explicit one-generation breakdown including the Spin(10)-required ν_R singlet.
- Witness depth: declared-only — `Spin10` is `axiom Spin10 : Type`; no construction via `CliffordAlgebra (10, 0)`.
- Documentation: pass — Baez-Huerta Theorem 3 (Levi Conant Prize 2013) + Lawson-Michelsohn cited.

**Justification:** Substantially axiom-loaded but honestly so — six L3 (physics-standard) axioms for the group + double-cover-into-Spin(10) embeddings, plus the Baez-Huerta commutative-diagram axiom. The retirement path is explicitly named (Mathlib's `CliffordAlgebra` is partial). Push down per "When torn, justify the lower score" — this is a stub at the actual-Spin-group level, even though the dimension/decomposition formulas are real. Accept on documentation and citation quality.

### PhysProof/Physics/GUT/StandardModelGroup.lean
**Confidence:** 82
**Summary:** SM gauge group SU(3)×SU(2)×U(1) and the Z₆ subgroup quotient that makes GUT embeddings work.

- Honest-count: 3 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `smKernelGenerator` defined explicitly; `smKernel_order` proved.
- Contagion: clean
- Physical realism: pass — hypercharge function + colorDim + weakIsospinDim provided as the matter-content basis for AnomalyCancellation.
- Witness depth: full at the matrix-group + product-group level.
- Documentation: pass — Baez-Huerta cited; explicit physics narrative on why the Z₆ quotient matters for GUT embeddings.

**Justification:** Foundation file for the GUT subdirectory; all three guards (`smKernelGenerator`, `inst_SMKernel.Normal_L216`, `smKernel_order`) carry explicit content. The hypercharge function/dimension data are reused by AnomalyCancellation and CouplingUnification. Push down only because the U(1) is taken as Mathlib's `Circle` rather than the discrete cyclic subgroup of a particular order.

### PhysProof/Physics/GUT/SymmetryBreaking.lean
**Confidence:** 70
**Summary:** GUT Higgs Mexican-hat potential, VEV diag(-1/3,-1/3,-1/3,1/2,1/2), stabilizer ≅ SM/Z₆, Elitzur+FMS axiom-discharged.

- Honest-count: 5 genuine + 2 axiom-discharged (~6 sorrys total)
- Open sorrys: 0 (but `stabilizer_is_standard_model` has 2 transitive sorrys per file comment)
- Axioms: 2 L4 (`ElitzurTheoremHolds`, `FmsMechanismHolds`)
- Statement integrity: pass — `gutBreakingVEV` is concrete diagonal matrix; `stabilizer_is_standard_model` claims an isomorphism, not a vacuous existential.
- Contagion: clean (no contagion-db entry); the two transitive sorrys are noted in the assert_no_sorry block.
- Physical realism: pass — explicit SU(5) → SM via VEV; honest framing of Elitzur as a no-go for naive SSB.
- Witness depth: declared-only at the Elitzur theorem (lattice gauge theory measure absent) and FMS mechanism (frontier of constructive QFT).
- Documentation: pass — Higgs/Englert-Brout 1964 + Georgi-Glashow 1974 + Elitzur 1975 + Fröhlich-Morchio-Strocchi 1980/1981.

**Justification:** Substantive proofs of `gutBreakingVEV_traceless`, `gutBreakingVEV_hermitian`, `inclSM_mem_stabilizer`, `stabilizer_le_inclSM_range` — these establish the SM is contained in the stabilizer of the VEV. The `stabilizer_is_standard_model` capstone is correctly disabled in the assert_no_sorry block (transitive sorrys remain). The Elitzur and FMS axiom-discharges are honest Mathlib-debt placeholders with retirement plans named (lattice gauge measure, frontier constructive QFT). Push down because of the transitive-sorry caveat and the L4 axiom load.

### PhysProof/Physics/QFT/Axioms/CPTTheorem.lean
**Confidence:** 80
**Summary:** CPT theorem via 4-ingredient Jost decomposition (forward-tube, BHW, Jost-points, antiunitary lift); ~1950 LOC, axiom-discharged.

- Honest-count: 7+ genuine + 1 axiom-discharged
- Open sorrys: 0
- Axioms: 2 L2 (`wightman_forward_tube_analyticity_axiom`, `wightman_reconstruction_antiunitary_axiom`)
- Statement integrity: pass — `cpt_theorem` conditional-form takes the CPT operator as input and projects (per honest-count framework) with `cpt_theorem_unconditional` companion sorry'd at the level of an existential CPT operator on a Wightman theory.
- Contagion: clean
- Physical realism: pass — Jost (1957) decomposition into 4 ingredients (forward-tube analyticity / Bargmann-Hall-Wightman / Jost-point reflection / antiunitary lift); each named at L2 with retirement plan.
- Witness depth: declared-only on the analytic-extension obligation (multi-variable holomorphy of distribution-valued maps not in Mathlib).
- Documentation: pass — Streater-Wightman Thm 4-3, Jost 1957, Bogolubov-Logunov-Oksak-Todorov; explicit retirement plan in `.planning/jost_cpt_retirement_plan.md`.

**Justification:** Massive (~1950 LOC) and structurally serious. The session-344 axiom decomposition explicitly opens 4 retirable Mathlib-debt slots (each named with citations) rather than a single monolithic axiom. The `cpt_theorem_unconditional` and `cpt_implies_equal_masses_unconditional` companions follow the project's session-247 convention. The explicit honesty-framing at line 442 ("iter-8 cannot retire A the way iter-5 retired C and iter-7 retired B") shows live awareness of the structural-typing-vs-genuine-witness distinction. Push down because the file remains heavily axiomatized with no Mathlib-side derivation in immediate reach.

### PhysProof/Physics/QFT/Axioms/HaagKastler.lean
**Confidence:** 79
**Summary:** Haag-Kastler local-net axiomatization; Wightman→HK transfer axiom-discharged via Borchers construction + Kallen-Lehmann transfer.

- Honest-count: 5 genuine + 1 axiom-discharged + 1 honest-unconditional
- Open sorrys: 0
- Axioms: 2 L2 (`borchers_wightman_hk_net`, `borchers_wightman_hk_gap_transfer`)
- Statement integrity: pass — `BorchersWightmanHKNetProperty` named def + property witness, both unfold to existential.
- Contagion: clean
- Physical realism: pass — `HKTheory` carries causal-complement / locality / Poincare-action / vacuum / hasMassGap fields with proper algebraic content.
- Witness depth: declared-only at the level of the Borchers construction (Segal quantization + double commutant + Reeh-Schlieder + Kallen-Lehmann not yet formalized).
- Documentation: pass — Borchers 1962 + Haag *Local Quantum Physics* + Glimm-Jaffe Ch 18.

**Justification:** The split into two named L2 axioms (`net` + `gap_transfer`) is structurally cleaner than a single monolithic axiom. The `BorchersWightmanHKNetProperty` def + Path β projections (extract `hk`, extract gap-transfer) provide a stable surface that survives axiom retirement. `wightman_to_haagKastler_unconditional` honest companion present (capstone, honest-unconditional). Push down because the Mathlib-side of the Borchers construction is genuinely far away.

### PhysProof/Physics/QFT/Axioms/LCQFT.lean
**Confidence:** 65
**Summary:** Locally Covariant QFT category-theoretic functor Loc→Obs; 4 L4 placeholder axioms for Lorentzian-geometry primitives.

- Honest-count: ~6 genuine
- Open sorrys: 0
- Axioms: 4 L4 (`CausallyConvexM`, `HasCauchySurfaceP`, `IsGloballyHyperbolicP`, `PreservesOrientationM`)
- Statement integrity: finding — `SpacelikeSeparated` is honestly weakened to range-disjointness (acknowledged in narrative as strictly weaker than the metric-based notion).
- Contagion: clean
- Physical realism: finding (acknowledged) — without a Lorentzian metric on `GlobHypSpacetime`, the spacelike-separation predicate cannot encode the genuine causal condition.
- Witness depth: declared-only — every Lorentzian-geometric notion is axiomatized rather than constructed.
- Documentation: pass — explicit narrative note on the metric-layer gap; Brunetti-Fredenhagen-Verch / Brunetti-Fredenhagen referenced.

**Justification:** Heavily reliant on opaque-Prop placeholders for Lorentzian-geometric primitives. The narrative is candidly honest about the weakening (`spacelikeSeparated := range disjointness`) and what would be needed to lift to genuine spacelike separation. The functorial wrapper (`LocCovQFT`, `LocMorphism.id`, `LocMorphism.comp`) is correctly built. Push down sharply per "When torn, justify the lower score": four L4 placeholders for primitives that should be derived from a metric, plus the documented weakening of the central physical predicate.

### PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean
**Confidence:** 81
**Summary:** Osterwalder-Schrader axiomatization (Schwinger functions, reflection positivity, Euclidean covariance, mass-gap-as-decay).

- Honest-count: 2 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `OSTheory` structure carries real fields, no `True` placeholders.
- Contagion: clean
- Physical realism: pass — `OSTheory.hasMassGap` defined as exponential decay rate of S₂ (the Euclidean-side gap predicate matching Wightman gap under reconstruction).
- Witness depth: declared-only on `isReflectionPositive` standalone def (placeholder support condition); the OSTheory fields carry mathematical content.
- Documentation: pass — Osterwalder-Schrader 1973/1975 + Glimm-Jaffe Ch 6 cited.

**Justification:** The 5 OS axioms are explicitly stated; the `OSTheory` structure groups them as ordinary record fields with concrete Schwinger-function types (rather than vacuous Props). `hasMassGap` and `hasMassGapWithConstant` as decay-rate predicates are well-typed. Push down because no concrete OSTheory witness is constructed in this file (the lattice instances live elsewhere) and because `isReflectionPositive` standalone has a placeholder support condition.

### PhysProof/Physics/QFT/Axioms/PoincareGroup.lean
**Confidence:** 84
**Summary:** Poincare group (semidirect product) + SL(2,ℂ) double cover + 7 jostPath / sl2cToLorentzMatrix theorems.

- Honest-count: 7+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `sl2cToLorentzMatrix_preserves_metric`, `_det`, `_orthochronous`, `_mul` cover the four genuine SL(2,ℂ)→SO⁺(1,3) properties.
- Contagion: clean
- Physical realism: pass — semidirect product `ℝ⁴ ⋊ SL(2,ℂ)`; Lorentz signature (-,+,+,+) consistent with Convention.lean.
- Witness depth: full at the matrix-group level.
- Documentation: pass — Weinberg QFT Vol I + Hall *Lie Groups* §4.1 + Streater-Wightman cited.

**Justification:** Substantive (~1372 LOC) construction of SO⁺(1,3) and its double cover SL(2,ℂ) acting on ℝ⁴, including: lorentzAction, sl2c_to_lorentz with the 4 explicit properties (det = 1 by Cayley-Hamilton; metric preservation ηᵀΛΛ = η; orthochronous via Λ⁰₀ ≥ 1), jostPath, negI_in_identityComponent. The PoincareCover (`ℝ⁴ ⋊ SL(2,ℂ)`) is the universal cover required for Wigner classification. Push up modestly because the 7 SL(2,ℂ) properties are individually proved.

### PhysProof/Physics/QFT/Axioms/Reconstruction.lean
**Confidence:** 78
**Summary:** OS reconstruction theorem — Euclidean → Wightman; ~1996 LOC; OSReconstructionWithMassGapProperty + Path β projections.

- Honest-count: 11 genuine + 4 honest-unconditional + 1 axiom-discharged
- Open sorrys: 0
- Axioms: 1 L2 (`os_reconstruction_with_mass_gap_and_nontriviality_axiom`)
- Statement integrity: pass — `OSReconstructionWithMassGapProperty` named def + Path β projections (.hilbertSpace, .qft, .qft_isNontrivial, .qft_hasMassGap, .gap_pos) for stable surface.
- Contagion: clean
- Physical realism: pass — full mass-gap-transfer claim (Δ Schwinger decay = Δ Hamiltonian spectrum) made explicit.
- Witness depth: declared-only at the GNS-style reflection-positivity-quotient + Hille-Yosida + analytic-continuation + Perron-Frobenius transfer (none of the four steps in Mathlib).
- Documentation: pass — Osterwalder-Schrader 1973/1975 + Glimm-Jaffe Ch 6-7 + Nelson 1973.

**Justification:** Heavily structured around the iter-11 named-def + Path β projection pattern. The explicit framing "iter-11 cannot retire this axiom the way iter-7 retired bargmann_hall_wightman_extension_axiom" is honest about the boundary between structural retirement and real construction. The four `*_unconditional` capstones (OS_reconstruction, OS_massGap_implies_Wightman_massGap, etc.) are honest sorry'd companions. Push down because four ingredients of the OS chain are jointly Mathlib-blocked and the axiom remains as the load-bearing primitive.

### PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean
**Confidence:** 80
**Summary:** Wightman-7 axiomatization (W0-W7) as `WightmanTheory`; smearing, vacuum, hasMassGap, fourthHaarMoment_SUN; ~1074 LOC.

- Honest-count: 5 genuine + 1 statement-bug noted
- Open sorrys: 4 transitive (in skipped guards)
- Axioms: none local
- Statement integrity: finding (acknowledged + addressed) — the originally-flagged `isNonGaussian_implies_isNontrivial` was FALSE (counterexample: 1D Hilbert space, scalar field); REMOVED in session 193. Replacement `isNonGaussian_implies_field_nonzero` proved.
- Contagion: clean (no chain-head from this file directly)
- Physical realism: pass — `WightmanTheory` carries 7 axioms as actual fields (Hilbert space, vacuum + uniqueness, Poincare rep, spectral condition, locality, smearing).
- Witness depth: full at the structural-record level; concrete Wightman witnesses (free scalar field) live in ScalarField.lean.
- Documentation: pass — Streater-Wightman + Haag *LQP* + Glimm-Jaffe + Jaffe-Witten Clay statement.

**Justification:** This is THE structural file for the Yang-Mills attack. The originally false statement-bug (`isNonGaussian_implies_isNontrivial`) was honestly removed and replaced with the correct `isNonGaussian_implies_field_nonzero` — a textbook example of session 153's statement-verification protocol working. The fourth Haar moment for SU(N) (= 2 by Weingarten) is proved with `positivity` and used to certify non-Gaussianity of YM. Four transitive-sorry skips in the assert_no_sorry block are honestly noted.

### PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean
**Confidence:** 79
**Summary:** Polymer model + Kotecky-Preiss condition + cluster expansion convergence + weak-coupling mass gap; ~765 LOC.

- Honest-count: 12+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `KoteckyPreissCondition`, `cluster_expansion_convergence`, `cluster_expansion_exponentialDecay` carry concrete content.
- Contagion: clean
- Physical realism: pass — polymer formulation (γ : Type with PolymerType class) is standard for Glimm-Jaffe-style cluster expansions.
- Witness depth: declared-only at the level of the abstract polymer model — concrete polymer realization for lattice YM is not in scope here.
- Documentation: pass — substantive narrative tying KP to weak-coupling mass gap.

**Justification:** Substantive Mathlib-debt-free file. The KP geometric-parameter analysis (`kpGeometricParameter_nonneg`, `_lt_one`, `kpMargin_pos`, `_resilient`, `_sub`) is real work tying convergence radius bounds to weak-coupling regimes. Push down because the file is at the abstract polymer level and does not instantiate to any specific lattice gauge theory.

### PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean
**Confidence:** 73
**Summary:** Yang-Mills continuum limit theorem statement (Clay Millennium Prize target) — conditional + honest-unconditional.

- Honest-count: 3 genuine + 1 honest-unconditional
- Open sorrys: 0 (the `_unconditional` companion is sorry'd by design as the Millennium Prize target)
- Axioms: none local
- Statement integrity: pass — `yang_mills_continuum_limit_unconditional` is the actual Clay-class open statement, tagged `millennium-prize`, `capstone`, `honest-unconditional`.
- Contagion: clean
- Physical realism: pass — RGFlow + AsymptoticFreedom + SchwingerFamily + ContinuumLimitExists + ContinuumMassGap structures.
- Witness depth: declared-only — by design. The `_unconditional` companion is the open target.
- Documentation: pass — Glimm-Jaffe Ch 19 + Balaban + Jaffe-Witten Clay statement.

**Justification:** Properly framed as a placeholder for the Millennium Prize. The conditional-form `yang_mills_continuum_limit` takes the conclusion as hypotheses (per session-247 convention) and the `_unconditional` companion is the honest sorry. ContinuumMassGap and ContinuumLimitExists carry real structural content. Push down because of the inherently aspirational scope.

### PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean
**Confidence:** 84
**Summary:** Lattice sites, link variables, plaquette, Wilson action, gauge transforms — substantive concrete framework.

- Honest-count: 13+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `plaquetteVariable`, `wilsonAction_gauge_invariant`, `wilsonAction_scale`, `creutzRatio_areaLaw`, `areaLaw_implies_confinement` carry real content.
- Contagion: clean
- Physical realism: pass — Wilson 1974 lattice action with proper gauge-transform invariance.
- Witness depth: full at the finite-lattice level over an abstract gauge group G.
- Documentation: pass — Wilson 1974 + Creutz + Migdal + Drouffe-Zuber.

**Justification:** Concrete and substantive — `plaquetteVariable_gauge_transform`, `wilsonLoop_gauge_invariant`, the area-law / confinement / Creutz-ratio theorems are all genuinely proved. The `latticeMassGap_pos` + supporting infrastructure feeds directly into LatticeLimit.lean. This is one of the cleanest files in the QFT/Constructive subdirectory.

### PhysProof/Physics/QFT/Constructive/LatticeLimit.lean
**Confidence:** 65
**Summary:** Statement of `latticeGapSurvivesContinuumLimit` — one trivial proof from a uniform-bound hypothesis (the actual content is the Millennium Prize).

- Honest-count: 1 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding — the proof is `linarith [huniform a ha]` starting from a uniform-lower-bound hypothesis. The theorem is true but trivial *given the hypothesis*; the genuine content is establishing the hypothesis (which is the Millennium Prize).
- Contagion: clean
- Physical realism: pass — Glimm-Jaffe + Balaban + Jaffe-Witten cited as the real-content references.
- Witness depth: declared-only — the hypothesis form means the statement does not connect to actual lattice gauge theory definitions.
- Documentation: pass — explicit acknowledgement in the source comment ("STRATEGY: First prove the easy consequence, then strengthen the hypotheses to connect to actual lattice gauge theory definitions").

**Justification:** Tiny file (~104 LOC). The single theorem honestly notes "The HARD part (not yet stated) is proving the uniform bound itself from cluster expansion + RG analysis. DIFFICULTY: The statement above is trivial from `huniform`. The real content is in the hypotheses — proving `huniform` is the Millennium Prize." Push down because this is a placeholder, even though candidly so.

### PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean
**Confidence:** 76
**Summary:** RG flow + asymptotic freedom + UV stability + Balaban structural package + coupling recursion.

- Honest-count: 6+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `asymptotic_freedom_SUN`, `uv_stability` carry concrete RG content.
- Contagion: clean
- Physical realism: pass — one-loop β-coefficient `b₀ = 11N/3` for SU(N), positivity of which is asymptotic freedom.
- Witness depth: declared-only at the Balaban-block-spin level — the multi-scale RG analysis is at structural level rather than full Balaban derivation.
- Documentation: pass — Balaban 1984 + Brydges + Polchinski.

**Justification:** Substantive infrastructure: `BalabanStructuralPackage` + `CouplingRecursion` + `coupling_control` + a candid `theorem does NOT yet guarantee that couplings chain across steps`. The `linkDecayProduct_independent_of_k` is a useful sublemma. Push down because the actual Balaban analysis is ~500 pages of mathematical physics; this file gives the structural shape.

### PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean
**Confidence:** 71
**Summary:** Continuous-symmetry recovery in continuum limit; 3 axiom-discharged + os1VanishingRate quantitative bounds.

- Honest-count: 4+ genuine + 3 axiom-discharged
- Open sorrys: 0
- Axioms: 3 L4 (`WilsonActionClassicalLimitHolds`, `ContinuumLimitImpliesPoincareHolds`, `ItFromBitHandlesContinuousSymmetriesHolds`)
- Statement integrity: pass — `os1VanishingRate_nonneg`, `_bound`, `_quantitative`, `_tendsto_zero` are real quantitative results.
- Contagion: clean
- Physical realism: finding — three opaque-Prop axioms for the level-4 physics-extended claims (Wilson action classical limit, continuum→Poincare, IFB-handles-continuous-symmetries).
- Witness depth: declared-only on the three L4 axiom-discharges.
- Documentation: pass — narrative explicitly notes "Both are sorry-free" for the gauge-invariance / hypercubic-symmetry parts.

**Justification:** The os1VanishingRate quantitative analysis is real work. The three L4 axiom-discharges are honest placeholder Props, not deceptions. Push down because the three placeholder axioms are level 4 (physics-extended) and represent claims that require substantive constructive QFT work to retire.

### PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean
**Confidence:** 78
**Summary:** Thermodynamic limit existence + OS preservation + gap preservation; ~1360 LOC; 3 mathlib-debt axioms with Path β projections.

- Honest-count: 16+ genuine + 3 honest-unconditional
- Open sorrys: 0
- Axioms: 1 L2 (`mathlib_debt_limit_kernel_weak_star`) + 2 L3 (`mathlib_debt_limit_cluster_decomposition`, `mathlib_debt_limit_temperedness`)
- Statement integrity: pass — `LimitKernelWeakStarProperty` named def + projections (.representation, .decay_bound, .gap_pos, .bound_pos, .exists_kernel_with_gap, .kernel_bounded_at_coincident).
- Contagion: clean
- Physical realism: pass — geometric Cauchy bound + Schwinger Cauchy + uniform-bound transfer + cluster decomposition + temperedness as separate axioms.
- Witness depth: declared-only — the three axioms encode the Mathlib-debt at weak-* / cluster-decomposition / temperedness layers.
- Documentation: pass — substantive narrative + Path β explanations.

**Justification:** Heavyweight constructive-QFT file. The decomposition into three named axioms (rather than one monolithic) makes the dependency structure explicit and individually retirable. The Path β projections (.representation, .decay_bound, .gap_pos) provide a stable consumer surface. The three `_unconditional` companions follow the session-247 convention. Push down because of the L2 axiom + 2 L3 axioms baseline load.

### PhysProof/Physics/QFT/Constructive/TransferMatrix.lean
**Confidence:** 76
**Summary:** Transfer matrix on SpatialLatticeHilbert; positivity + spectral square root via Mathlib-debt axiom; Path β projections.

- Honest-count: 14+ genuine + 1 honest-unconditional
- Open sorrys: 0
- Axioms: 1 L2 (`transferMatrix_spectral_square_root_exists`)
- Statement integrity: pass — TransferMatrixSquareRootProperty named def + projections.
- Contagion: clean
- Physical realism: pass — kernel symmetry, nonnegativity, real-valued, ≤ 1 are all proved.
- Witness depth: declared-only on the spectral square root (which is functional-calculus-on-bounded-self-adjoint and is in Mathlib in some forms — retirement plan named).
- Documentation: pass — Glimm-Jaffe Ch 7-19; explicit framing of the "sorry'd quantity" ↔ trace function gap.

**Justification:** Real spectral content. The 7 kernel-positivity/symmetry theorems (`transferMatrix_kernel_ne_zero`, `_eq_ofReal`, `_real_pos`, `_symm`, `_le_one`, `_nonneg_real`, `_mul`) are individually proved. The `transferMatrix_squareRoot_*` family of 7 theorems uses the axiom as a black box but proves real spectral identities about the result. Push down because the L2 axiom is load-bearing for `transferMatrix_positive`, and the file admits remaining transitive content.

### PhysProof/Physics/QFT/Constructive/WickRotation.lean
**Confidence:** 72
**Summary:** Wick rotation Wightman ↔ Schwinger; mass-gap equivalence; ~364 LOC; transitively sorry'd via Reconstruction.

- Honest-count: 3 genuine
- Open sorrys: 0 directly
- Axioms: 1 L4 (`WickTwoPointCompatible.placeholder`)
- Statement integrity: pass — `wick_rotation_wightman_to_schwinger`, `schwinger_two_point_decay`, `massGap_equivalence` carry real content.
- Contagion: poisoned via `Wightman_massGap_implies_OS_massGap` (sorry'd in Reconstruction.lean) — guards explicitly disabled per file comment.
- Physical realism: pass — proper Wick rotation mapping the mass gap on both sides.
- Witness depth: declared-only — the `wick_rotation` and `massGap_equivalence` rely on Reconstruction's sorry'd internals.
- Documentation: pass.

**Justification:** Real bridging content but transitively dependent on Reconstruction.lean. The file explicitly notes the assert_no_sorry skips: "wick_rotation_wightman_to_schwinger" and "massGap_equivalence" are transitively sorry'd via Reconstruction. The L4 placeholder `WickTwoPointCompatible` is candid. Push down because of the transitive-sorry chain through Reconstruction.

### PhysProof/Physics/QFT/FreeField/FockSpace.lean
**Confidence:** 76
**Summary:** Bosonic + fermionic Fock space via in-house Hilbert completion (s328-329); CCR/CAR/Pauli proved with ~9 private mathlib-debt axioms.

- Honest-count: ~28 genuine
- Open sorrys: 0 directly (one mathlib-blocker entry for `FermionNParticleSpace.instCompleteSpace` listed `done` in sorry-db)
- Axioms: ~9 private (private axioms, not in axiom-stratification): `bosonGramPerm_cons_laplace`, 4 `fermionDualMapExt*`, `creation_adjoint_axiom`, plus 2 mathlib-debt for fermionicCreation/Annihilation bounded
- Statement integrity: pass — `BosonNParticleSpace`/`FermionNParticleSpace` are the public completion-typed Hilbert spaces (s328-329 refactor); `creation`, `annihilation`, `ccr`, `car`, `pauli_exclusion` carry concrete operator-valued content.
- Contagion: clean (no public def-level chain head; the s328-329 refactor closed the `instCompleteSpace` gap on the boson side and left the fermion side closed via the algebraic-tensor-blocker entry)
- Physical realism: pass — proper √(n+1) bound on bosonic creation; pauli_exclusion = `c†(f)² = 0`; ccr/car proved via inner-product-space machinery.
- Witness depth: full at the algebraic side; the analytic side relies on private mathlib-debt axioms for permanent-Laplace expansion + Gram-determinant definiteness on exterior algebra.
- Documentation: pass — Reed & Simon Vol II Ch X.7; the s328-329 commit history is documented inline; ~6664 LOC.

**Justification:** This is the largest file in the project and the structural backbone for free QFT. The session 328-329 in-house refactor closed the long-standing FockSpace mathlib-blocker by wrapping `BosonNParticleSpace = HilbertSymmetricPower (BosonNParticleSpaceAlg h n)` and the fermion analogue, then defining `creationH`/`annihilationH` via `ContinuousLinearMap.completion` of the harness's CLM upgrades. CCR and CAR are genuinely proved (not specified). The remaining private axioms are documented Mathlib gaps (Mathlib has no permanent Laplace expansion or exterior-algebra Gram-det definiteness yet) with named retirement plans. Push down per "When torn, justify the lower score" — the private-axiom load is real even though each axiom is principled.

### PhysProof/Physics/QFT/FreeField/FockSpaceContinuityHarness.lean
**Confidence:** 80
**Summary:** Thin alias file for the migrated FockSpace continuity harness (boundedness + CLM upgrades); ~117 LOC.

- Honest-count: ~6 genuine (mostly aliases / `#check` statements)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — examples instantiate `creationComponent_bounded`, `annihilationComponent_bounded`, `creationComponentL`, `annihilationComponentL`, `creationH`, `annihilationH` at concrete h.
- Contagion: clean
- Physical realism: pass — Reed-Simon Vol II Ch X.7 reference + UniformSpace.Completion citation.
- Witness depth: declared (alias surface) + full (the bound theorems were closed by the s322 / s328-329 work in FockSpace.lean).
- Documentation: pass — explicit s329 migration narrative.

**Justification:** Small file kept as a stable URL/citation target post-s329. The `assert_no_sorry` guards on `BoseFockSpace.creationComponent_bounded` and `annihilationComponent_bounded` confirm the underlying content is closed. Push up modestly because the file's role (preserve external references) is clearly delivered.

### PhysProof/Physics/QFT/FreeField/ScalarField.lean
**Confidence:** 71
**Summary:** Free scalar field as Wightman witness; ~1312 LOC; 12+ private mathlib-debt axioms for Poincare-rep / energy-momentum / spectral fields.

- Honest-count: 10+ genuine
- Open sorrys: 0 directly (sorry-db has `segalFieldFn` listed as `done`)
- Axioms: ~12 private mathlib-debt: `freeScalarField_separable`, `_poincareRep`, `_poincareRep_mul`, `_one`, `_unitary`, `_vacuum_invariant`, `_vacuum_unique`, `_energyMomentumOp`, `_momentum_selfAdjoint`, `_spectralMeasureH`, `_jointSpectralMeasure`, `_spectralCondition`, `_fieldMap_map_add`, `_fieldMap_map_smul`
- Statement integrity: pass — `massShellEmbed_hasTemperateGrowth`, `massShellRestrictionFn_memLp`, `freeScalarField_isWightman`, `freeScalarField_massGap`, `freeScalarField_twoPoint` carry real content.
- Contagion: poisoned via `segalFieldFn` → `freeScalarField` (medium severity, 4 direct downstream).
- Physical realism: pass — mass-shell measure on V⁺_m, Reed-Simon Vol II §X.7 + Glimm-Jaffe Ch 3; segal field = a(h) + a†(h) per RS convention.
- Witness depth: declared-only on the Poincare-invariance fields; full on the kinematic content (mass-shell + L²(dΩ_m) two-point function).
- Documentation: pass — explicit narrative on the dangerous-contagion-vs-axiom-lift tradeoff (axiom is safer than sorry'd `def`).

**Justification:** Heavily-axiomatized but the axiom-vs-sorry choice is explicitly justified via CLAUDE.md §Contagion Awareness. The 12+ private axioms encode the Wightman W-axiom fields (Fock-space separability, Poincare rep, group homomorphism, unitarity, vacuum invariance/uniqueness, P_μ self-adjointness, joint spectral measure with V⁺ support, fieldMap linearity). Each axiom is named with a citation. The kinematic content (mass-shell measure, mass-shell restriction, the two-point function ⟨Ω, φ(f)φ(g)Ω⟩ = ⟨f̃_m, g̃_m⟩) is genuinely proved. Push down because of the segalFieldFn contagion (4 downstream consumers) and the heavy axiom load.

### PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean
**Confidence:** 65
**Summary:** Epstein-Glaser renormalization framework; pointwise-function placeholder type makes the central theorem trivially closeable.

- Honest-count: 4 genuine (1 def + 3 theorem)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding (acknowledged) — `distribution_extension_exists` is closed via `⟨T, fun _ _ => rfl⟩` (the function itself is its own extension); the file explicitly notes "with pointwise-function types, T itself is a valid extension. The non-trivial content of the Epstein-Glaser extension theorem arises when T is a *distribution* (continuous linear functional on Schwartz space)." `timeOrderedProduct` returns `fun _ => 0` (the zero function — free theory at zero coupling).
- Contagion: clean
- Physical realism: pass — narrative on causal ordering, spacelike separation, scaling degree, Bogoliubov construction is technically correct.
- Witness depth: declared-only — pointwise-function type is the wrong type for Epstein-Glaser; refactor to tempered distributions is named.
- Documentation: pass — Epstein-Glaser 1973 + Scharf + Brunetti-Fredenhagen + Hormander.

**Justification:** Honest about its limitations. The `distribution_extension_exists` proof works because the type is a pointwise function rather than a continuous linear functional on Schwartz space — once the type is upgraded, the theorem will require genuine content. `timeOrderedProduct` is a "trivial stub: zero function = T-products of free theory at zero coupling" with explicit note that the inductive Bogoliubov construction is deferred. Push down sharply per "When torn, justify the lower score" — the central theorem is true at the wrong type-level, and the timeOrderedProduct is a legitimate but deeply restrictive stub.

### PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean
**Confidence:** 85
**Summary:** Exact 2D Yang-Mills SU(N) — Migdal heat kernel formula, transfer-matrix eigenvalues, closed-form mass gap Δ = g²N/2.

- Honest-count: 7 genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `partitionFunction2D_pos`, `wilson_loop_decays`, `partitionFunction_SU2_summable`, `large_N_phase_transition_2d` carry concrete content.
- Contagion: clean
- Physical realism: pass — proper Migdal 1975 + Witten 1991 references; exact solvability used to certify mass gap positivity sorry-free.
- Witness depth: full for the SU(2) case with quadratic Casimir C₂(j) = j(j+1); abbreviated for general SU(N).
- Documentation: pass — Migdal + Witten + Eriksson Master Map audit.

**Justification:** Validation target — the entire point is sorry-free positivity for the 2D mass gap, which benchmarks the constructive QFT pipeline. `quadraticCasimir_nonneg`, `partitionFunction2D_pos`, `wilson_loop_decays`, `partitionFunction_SU2_summable` (using comparison test) are all proved. `large_N_phase_transition_2d` references the Douglas-Kazakov transition. Push up because the validation role is delivered cleanly.

### PhysProof/Physics/Quantum/BekensteinBound.lean
**Confidence:** 84
**Summary:** Bekenstein bound S ≤ 2πRE; landauer-bekenstein duality; finite-spectrum constraint via exp(2πRE).

- Honest-count: 5+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `bekensteinBound_pos`, `_mono`, `bekenstein_constrains_spectrum`, `landauer_bekenstein_dual` carry concrete inequality content.
- Contagion: clean
- Physical realism: pass — natural units (ℏ=c=k_B=1); Casini 2008 derivation (positivity of relative entropy) cited; Sgr A* and M87* explicitly noted.
- Witness depth: full at the closed-form-inequality level.
- Documentation: pass — Bekenstein 1981 + Casini 2008 + Bousso 1999 + Bousso-Casini 2014.

**Justification:** Clean inequality file. The `bekenstein_constrains_spectrum` theorem connects the abstract `FiniteSpectrum := List ℕ` to physical realizability. The Landauer-Bekenstein duality is genuinely two-sided. Push up because the It-from-Bit framing is internally consistent and externally validated (Sgr A* / M87* via BekensteinTest.lean).

### PhysProof/Physics/Quantum/BellTheorem.lean
**Confidence:** 88
**Summary:** First Lean-4 formalization of Bell's theorem — CHSH ≤ 2 for LHV, 2√2 quantum violation, Tsirelson bound, no-LHV result.

- Honest-count: 8+ genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `LocalHiddenVariableModel` carries measure / probability / measurability / dichotomic-bound fields; `chsh_inequality`, `quantum_violates_chsh`, `tsirelson_bound`, `bells_theorem` all properly formulated.
- Contagion: clean
- Physical realism: pass — singlet correlation `-cos(θ_a − θ_b)` is the standard QM prediction; Hensen et al. 2015 loophole-free citation.
- Witness depth: full — every step proved; CHSH pointwise → integral → bound; `bells_theorem` discharges via the contradiction with the QM prediction.
- Documentation: pass — Bell 1964 + CHSH 1969 + Tsirelson 1980 + Aspect 1982 + Hensen 2015.

**Justification:** Substantively proved using Mathlib's `MeasureTheory.Integral.Bochner.Basic`. The `chsh_pointwise` algebraic identity (|a₀b₀ + a₀b₁ + a₁b₀ - a₁b₁| ≤ 2) is closed via the b₀±b₁ split + sign-case analysis. The `quantum_violates_chsh` calculation reduces to `cos(π/4) = √2/2` and `linarith`. `bells_theorem` falls out as `linarith` from `chsh_inequality` + `quantum_violates_chsh`. This is a reference-grade Lean formalization. Push up because a foundational result of QM is delivered cleanly.

### PhysProof/Physics/Quantum/HarmonicOscillator.lean
**Confidence:** 80
**Summary:** Quantum harmonic oscillator with creation/annihilation, Hermite functions, ccr, eigenstates, coherent states; ~3009 LOC.

- Honest-count: ~19 genuine
- Open sorrys: ~3 transitive (in skipped guards: `coherentState_eigenstate`, `hermiteFunction_orthonormal`)
- Axioms: none local
- Statement integrity: pass — `ccr` (canonical commutation), `hermiteFunction_eigenstate`, `creation_annihilation_L2_adjoint`, `hermiteFunction_pointwise_bound`, `csInnerSeries_deriv_summable_bound` all formulated against L²(ℝ).
- Contagion: clean (no contagion-db chain head)
- Physical realism: pass — proper algebraic approach: a, a†, [a,a†]=1; Hermite functions as ONB of L²; coherent states as eigenstates of annihilation.
- Witness depth: declared-only on `creation_annihilation_L2_adjoint` (integration by parts) and `hermiteFunction_pointwise_bound` (Agmon inequality at O(n^{1/4})); the orthonormality result is *modulo* the adjoint sorry.
- Documentation: pass — Sakurai Ch 2 + Reed-Simon Vol I Ch V.3 + Folland *QFT*.

**Justification:** Substantial substance: ~3009 LOC, with `ccr`, `hermiteFunction_eigenstate`, `HO_ground_state_energy`, `hermiteFunction_succ_deriv` all proved. The detailed sorry analysis ("NOT discrete Levinson", "NOT Gaussian envelope", "Agmon inequality gives O(n^{1/4})") is a mature post-mortem matching session 153's statement-verification protocol. Push down only because the assert_no_sorry block honestly skips three guards ("transitive sorry") for the deepest L²-spectral results.

### PhysProof/Physics/Quantum/HilbertSpaceQM.lean
**Confidence:** 88
**Summary:** Hilbert-space QM foundations — observables, expectation, variance, uncertainty principle (Robertson), unitary time evolution, Ehrenfest.

- Honest-count: ~5 genuine
- Open sorrys: 0 directly (1 transitive skip on `timeEvolution_unitary` per comment in guard block)
- Axioms: none local
- Statement integrity: pass — `Observable` is the (bounded) self-adjoint operator structure; `uncertainty_principle` ≥ (1/2) |⟨[A,B]⟩|; `timeEvolution_unitary` U(t)†U(t) = 1; `ehrenfest` correctly framed as iff.
- Contagion: clean
- Physical realism: pass — proper bounded-operator approximation; explicit note that unbounded Hamiltonians are in `UnboundedOperator` module.
- Witness depth: full at the bounded-operator level; the unbounded case is correctly delegated.
- Documentation: pass — von Neumann, Sakurai, Reed-Simon Vol I, Griffiths, Teschl all cited.

**Justification:** This is one of the cleanest Quantum/ files. The Robertson uncertainty principle is proved in 4 steps (stdDev as norm of shifted operator → commutator-inner identity → ‖z − conj(z)‖ ≤ 2‖z‖ → Cauchy-Schwarz). `timeEvolution_unitary` discharged via `NormedSpace.exp_mem_unitary_of_mem_skewAdjoint` + the skew-adjoint argument for `(-iHt)·A`. `ehrenfest` carefully isolates the case where the commutator is self-adjoint (and hence zero), making the iff genuinely informative. Push up because operator-domain handling is correctly bounded/unbounded delegated.

### PhysProof/Physics/Quantum/JacobsonDerivation.lean
**Confidence:** 78
**Summary:** Jacobson 1995 — Einstein equations from thermodynamics; SymBilinForm + null-determines-tensor + Clausius-on-all-horizons.

- Honest-count: 4 genuine + 2 axiom-discharged
- Open sorrys: 0
- Axioms: 2 L4 (`GravityIsEquationOfStateHolds`, `VerlindeEntropicGravityHolds`)
- Statement integrity: pass — `null_determines_tensor` is real algebra (10-component basis decomposition); `jacobson_einstein_from_thermodynamics` is correctly framed as ∃ f, R = 8πG·T + f·η.
- Contagion: clean
- Physical realism: pass — Lorentzian bilinear forms on ℝ⁴ + Minkowski metric η = diag(-1,1,1,1) + null vectors + Clausius/Unruh/Bekenstein/Raychaudhuri narrative.
- Witness depth: full at the abstract algebraic level (the "if Clausius holds on ALL null vectors then Einstein") — declared-only on the `gravity_is_equation_of_state` and `verlinde_entropic_gravity` capstones.
- Documentation: pass — Jacobson 1995 + Padmanabhan 2010 + Verlinde 2011 + Unruh + Raychaudhuri.

**Justification:** The core mathematical result `null_determines_tensor` is genuinely proved: 10 component constraints + bilinearity decomposition over the standard basis + scalar extension. `jacobson_einstein_from_thermodynamics` is then a direct application. The two L4 axiom-discharges (gravity-as-EOS and Verlinde) are honest level-4 placeholders for narrative-level claims. Push down because of the L4 axiom load on the capstones.

### PhysProof/Physics/Quantum/SchrodingerEquation.lean
**Confidence:** 71
**Summary:** Schrödinger equation; Born rule preservation under self-adjoint Hamiltonian; hydrogen Hamiltonian self-adjointness as conditional + honest-unconditional.

- Honest-count: 4 genuine + 1 specified + 1 honest-unconditional
- Open sorrys: 0
- Axioms: none local (uses freeScalarField axioms transitively)
- Statement integrity: finding (acknowledged) — `hydrogen_hamiltonian_selfadjoint` carries a `@audit false-signature session:197` line comment ("vacuously satisfiable until strengthened"); the conditional-form takes the conclusion as input. The `_unconditional` companion exists but at a weak level (existence of *some* self-adjoint UnboundedOperator on *some* Hilbert space, discharged via the free-scalar `P_0` operator).
- Contagion: clean directly; transitively via freeScalarField.
- Physical realism: finding — the hydrogen Coulomb potential −e²/|x| is named but not constructed; Kato-Rellich + Sobolev H²(ℝ³) + Hardy inequality are correctly named as the Mathlib gap.
- Witness depth: full on `schrodinger_equation`, `schrodinger_unitarity`, `stationary_states_orthogonal`, `schrodingerWavefunction` (using Mathlib's `Laplacian.laplacian`); declared-only on the hydrogen-Hamiltonian self-adjointness.
- Documentation: pass — Reed-Simon Vol II Ch X.16 + Stone 1932 + Sakurai + Teschl + Griffiths.

**Justification:** Mixed quality. The Born-rule preservation `born_rule_preserved` correctly takes `hDerivZero` as a hypothesis encoding the integration-by-parts step ∫ ψ̄ Δψ ∈ ℝ — once self-adjointness is the right type, the proof is clean (deriv = 0 → constant → 1). The `schrodingerWavefunction` definition uses Mathlib's Laplacian (genuine improvement). The hydrogen statement-bug is openly flagged with explicit refactoring path. Push down sharply per "When torn, justify the lower score" because the load-bearing capstone (`hydrogen_hamiltonian_selfadjoint`) is candidly weakened to a vacuously-satisfiable signature, even though the framing is fully honest.

### PhysProof/Physics/Quantum/WheelerDeWitt.lean
**Confidence:** 73
**Summary:** Wheeler-DeWitt minisuperspace ODE for FLRW; problem of time + Page-Wootters + Hartle-Hawking + de Sitter turning point.

- Honest-count: 3 genuine + 3 axiom-discharged
- Open sorrys: 0
- Axioms: 3 L4 (`WdwVsStoneHolds`, `PageWoottersMechanismHolds`, `HartleHawkingNoBoundaryHolds`)
- Statement integrity: pass — `WheelerDeWittEquation` carries the ODE pointwise (`-Ψ'' + UΨ = 0`) + differentiability + normalizability fields; `MinisuperspaceWDW.potential` is the explicit FLRW potential.
- Contagion: clean
- Physical realism: pass — closed/open/flat curvature parameter; cosmological constant; Hartle-Hawking no-boundary + Page-Wootters as level-4 narrative claims.
- Witness depth: declared-only on the three capstones (Stone vs WDW, Page-Wootters, Hartle-Hawking); full on the de Sitter turning-point computation.
- Documentation: pass — DeWitt 1967 + Hartle-Hawking 1983 + Page-Wootters 1983 + Isham 1992.

**Justification:** Solid structural file: `WheelerDeWittEquation` carries real fields (not bare `True` Props), `deSitter_turning_point` is proved sorry-free at a² = 3/Λ, `flat_potential_eq` and `potential_at_zero` are clean. The three L4 placeholder Props (Stone-vs-WDW, Page-Wootters, Hartle-Hawking) are honestly framed as level-4 conceptual bridges with named retirement plans. Push down because the three capstones are level 4 (physics-extended) opaque-Prop axiom-discharges, even though they are properly cited.

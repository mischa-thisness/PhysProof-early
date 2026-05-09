# PhysProof File Confidence Report

**Generated:** 2026-05-09T01:19:37Z
**Session:** 438
**Rubric version:** 1
**Files rated:** 232 / 232

## Methodology

Eight parallel `general-purpose` agents (Opus, model-pinned) rated every `.lean`
file under `PhysProof/`. Each rating reflects expert-scrutiny survival of the
file's declarations as honest, physically meaningful, kernel-checked mathematics
— not whether `lake build` succeeds (every file already typechecks).

**Eight rubric axes:** honest_count composition · open sorrys · axiom load
(stratified L1–L5) · statement integrity · contagion · physical realism ·
witness depth · documentation.

**Anchors held within ±2 across independent agents:**
`Awareness/Core` 92 (target 92) · `HonestGaps` 86 (target 85) ·
`ConstructiveProofChain` 32 (target 30) · `MutationTest` 86 (target 85) ·
`ParticleZooTest` 88 (target 88) · `FundamentalConstantsTest` 91 (target 90).

**Distribution:** mean 82.31 · median 85 · range [32, 92]. Skewed left;
93/232 files in 85–89 bin (peak), 169/232 at 85+, 6/232 below 65.

**Bottom 5 (lowest confidence):**
1. `PhysProof/Targets/ConstructiveProofChain.lean` (32) — CRITICAL contagion via sorry'd `def` poisoning 17 downstream
2. `PhysProof/Targets/PregeometryTarget.lean` (50) — six L4 placeholders without `_unconditional` companions
3. `PhysProof/Geometry/FiberBundle/Curvature.lean` (58) — placeholder bracket = 0 collapses Bianchi/Bogomolny content
4. `PhysProof/Targets/HolographicEntropy.lean` (60) — four L4 capstones without companions
5. `PhysProof/Targets/MassGapFromLattice.lean` (62) — capstone without companion

**Top 5 (highest confidence) — all at 92:**
- `PhysProof/Foundations/Awareness/Core.lean`
- `PhysProof/Foundations/ItFromBit/Brainfuck.lean`
- `PhysProof/Foundations/ItFromBit/RegisterMachine.lean`
- `PhysProof/Foundations/Units.lean`
- `PhysProof/Analysis/Measure/SignedRiesz.lean`

## Per-file ratings

Files are ordered alphabetically by path.

---

### PhysProof/Algebra/LieGroup/CompactSimple.lean
**Confidence:** 84
**Summary:** Compact simple Lie group typeclass with Killing-Cartan classification axiom and SO(3)/SU(n) structure

- Honest-count: 24 genuine + 1 vacuous (placeholder Killing form on opaque LieAlgebraOf placeholder)
- Open sorrys: 0
- Axioms: compact_simple_classification (L3 Physics Standard, Knapp Ch. VI Killing-Cartan)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (NSS, T2, compact, connected, non-abelian, simple — full bundle)
- Witness depth: full
- Documentation: pass

**Justification:** 1133 LOC defining CompactSimpleLieGroup typeclass with five axioms (topGroup/compact/connected/t2/non_abelian/simple/noSmallSubgroups) that require connected non-abelian topology. The classification theorem is a principled L3 axiom (Killing-Cartan, Knapp Ch. VI) explicitly framed as honest discharge rather than sorry'd theorem. center_finite (455) and center_totallyDisconnected (354) close substantial van-Dantzig + NSS arguments; SU(2) non-abelian via explicit Pauli matrix witness (759) and block-diagonal embedding suEmbedHom. lieDim_pos handles all 9 Dynkin types via `cases`. Note: file ends at line 1133 but DB references SOConnectivity lines (cross-namespace assert_no_sorry guards). Bröcker-tom Dieck + Hall + Adams + Knapp + Killing + Cartan all cited.

---

### PhysProof/Algebra/LieGroup/MatrixLieGroup.lean
**Confidence:** 84
**Summary:** SU(n)/U(n) matrix Lie groups with Killing form negative definite, simply_connected via debt axiom

- Honest-count: 22 genuine + 1 axiom-discharged (simply_connected via su_n_simply_connected_axiom)
- Open sorrys: 0
- Axioms: su_n_simply_connected_axiom (L2 Mathlib Debt, Bröcker-tom Dieck III.8.13)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass
- Witness depth: full
- Documentation: pass

**Justification:** 1444 LOC anchoring SU(n) matrix Lie group structure: SpecialUnitaryGroup as subtype with U·U†=1∧det=1, killingForm_negative_definite proved via PosSemidef of X·X† and skew-Hermitian, expMap with surjective exponential argument (1088), connected (1190), simply_connected (1228) discharged via L2 mathlib-debt axiom su_n_simply_connected_axiom citing Bröcker-tom Dieck III.8.13 fibration LES + π₁(S^n)=0 + SU(2)≅S³ as named retirement plan (Mathlib gaps each ~200-1000 LOC). Pauli matrix generators T₁,T₂,T₃ defined as skew-Hermitian traceless via fin_cases (1240); commutators [Tᵢ,Tⱼ]=εᵢⱼₖTₖ proved by ring (1283/1289/1295). Hall + Brocker-tom Dieck + Horn-Johnson cited. Dashboard integrity 100/findings 0.

---

### PhysProof/Algebra/LieGroup/Representations.lean
**Confidence:** 78
**Summary:** Lie group representations with Schur's lemma; smoothness as opaque placeholder + L2 axiom; gluonRep_dim is rfl tautology

- Honest-count: 12 genuine + 1 vacuous (gluonRep_dim is `rfl` on definitional equality)
- Open sorrys: 0 (highest_weight_classification skip-listed in assert_no_sorry as still sorry'd very-hard target)
- Axioms: LieGroupRepIsSmooth.placeholder (L2 Mathlib Debt, opaque Prop until [TopologicalSpace V] refactor)
- Statement integrity: pass with finding (gluonRep_dim flagged tautological)
- Contagion: clean
- Physical realism: pass
- Witness depth: declared-only at LieGroupRepIsSmooth (opaque); full at Schur's lemma
- Documentation: pass

**Justification:** 1599 LOC. Schurs_lemma (294) is a real proof: ker/range G-invariance + irreducibility case-split + ext-via-zero. schurs_lemma_endo (373) uses Module.End.exists_eigenvalue over algebraically-closed ℂ. The smoothness condition LieGroupRepIsSmooth is opaque + L2 mathlib-debt axiom; iter-20 docstring (s346) explicitly audits this against four rejected fraudulent shapes (∃ ts, Continuous; ∃ φ, ∀ g, φ g = ρ g; ρ 1 = 1) and concludes the opaque+axiom shape is the honest minimum until [TopologicalSpace V] refactor. gluonRep_dim is flagged tautological (proof body `rfl` on definitional equality DynkinType.dim (.A 2) = 8, tags: tautological/definitional-rfl/tracked-tautology). highest_weight_classification (1201) marked very-hard, lives in skip-list (per assert_no_sorry comment). Hall + Knapp + Fulton-Harris + Schur all cited.

---

### PhysProof/Algebra/LieGroup/SOConnectivity.lean
**Confidence:** 73
**Summary:** SO(n) connectivity via Cayley + SO(3) simplicity + four mathlib-blocker axioms (sun_center_finite, sun_simple, son_simple, psu_simple) + opaque exceptionals G2/E8

- Honest-count: 20 genuine + 4 axiom-discharged (sun_center_finite, sun_simple, son_simple, psu_simple)
- Open sorrys: 0
- Axioms: 10 L3 Physics Standard (G₂, E₈ as Type + topology + group + T2 + CompactSimpleLieGroup); plus L2 mathlib-debt axioms son_simple_axiom, su_n_simply_connected_axiom-like discharges
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (Cayley transform argument, NSS, free transitive action all genuine)
- Witness depth: full at SU(n)/SO(n) compact simple; declared-only at exceptionals G2/E8
- Documentation: pass

**Justification:** 3320 LOC, the most ambitious file in the shard. so_connected proved by Cayley-transform DenseRange.preconnectedSpace argument (skew_dotProduct_self_zero, skew_add_smul_injective). so3_no_proper_normal_subgroup is an honest 1600+ LOC eigenvalue + Givens rotation + conjugacy class argument (so3_pi_rotations_conjugate, so3_iterate_to_pi_rotation, so3_no_proper_normal_subgroup). instCompactSimpleLieGroupSU (3092) wires SU(n) simple via su2_simple (n=2) + sun_simple (n≥3); the latter is one of four named L2 mathlib-blocker axioms each with full retirement plan citing Hall Cor. 3.47 / Knapp Thm IV.8 and naming the Mathlib gap (so(n) as LieSubalgebra, exp surjectivity, closed-normal ↔ Lie-ideal). Exceptional groups G₂/E₈ are L3 axioms — opaque types + instance axioms — explicitly framed as Killing-Cartan postulates with named Mathlib.Algebra.Lie.SerreConstruction retirement path. Honesty is exemplary: every discharge is tagged, named, and documented. Score reflects significant L3-axiom load on the exceptionals.

---

### PhysProof/Algebra/LieGroup/SU2Irreps.lean
**Confidence:** 80
**Summary:** SU(2) spin-j irreps with twice-spin encoding; Clebsch-Gordan dimension proved combinatorially; equivariant iso via L2 axiom

- Honest-count: 10 genuine + 1 axiom-discharged (clebschGordanDecomp_unconditional via clebschGordan_equivariant_iso_inhabited_axiom)
- Open sorrys: 0
- Axioms: clebschGordan_equivariant_iso_inhabited_axiom (L2 Mathlib Debt, Wigner D-matrices + CG coefficient unitaries + Schur orthogonality)
- Statement integrity: pass (s394 reformulation closed an architectural sorry into a named axiom)
- Contagion: clean
- Physical realism: pass
- Witness depth: full at dim-counting; declared-only at full equivariant iso
- Documentation: pass

**Justification:** 400 LOC. Twice-spin Nat encoding sidesteps half-integer arithmetic. clebschGordanDecomp (245) gives a real combinatorial proof of the dimension identity Σ_k spinDim k = (j₁+1)(j₂+1) via Finset.sum_image + Nat.sub_add_cancel + le_total case split; this is the genuine content. The full type-level equivariant isomorphism is captured in opaque ClebschGordanEquivariantIso + L2 axiom clebschGordan_equivariant_iso_inhabited_axiom (added s394) replacing a previous sorry on Nonempty(opaque). Retirement plan: Wigner D-matrices + CG coefficient unitaries + Schur orthogonality, ~500-1000 LOC if implemented in PhysProof. clebschGordanDecomp_unconditional discharged against the named axiom — honest reformulation per s394 verifier finding. Hall Thm 4.18 + Rovelli-Smolin cited.

---

### PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean
**Confidence:** 86
**Summary:** SO(n) with full SU(2)→SO(3) double cover + Bakry-Émery curvature for SU(N) Haar measure

- Honest-count: 28 genuine
- Open sorrys: 0
- Axioms: 0 in shard's stratification
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass
- Witness depth: full
- Documentation: pass

**Justification:** 2227 LOC. SpecialOrthogonalGroup defined as subtype with A·Aᵀ=1∧det A=1, Group instance fully proved. SU2_double_covers_SO3 (3404 in concatenation; 1820+ in this file) via adjointMatrix orthogonal + det=1 + ker_subset_pair {±I} + surj_of_trace_pos + SU2_to_SO3_surjective — all genuine 100s-of-LOC arguments using eigenvalue and trace analysis. Bakry-Émery curvature ρ=N/4 for SU(N), specialized to SU(2)=1/2 and SU(3)=3/4 (QCD), with log-Sobolev constant theorem chain. Zero axioms in shard's axiom-stratification — file is structurally clean. Hall Ch. 1-3 + Bakry-Émery + Ledoux + Eriksson §14.1 cited. Dashboard integrity 100/findings 0.

---

### PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean
**Confidence:** 80
**Summary:** Wightman-style OVD structure with adjoint OVD constructed sorry-free, one principled axiom for adjoint vector existence.

- Honest-count: 2 axiom-discharged uses (`adjointFieldMap_vec`, `adjointFieldMap_vec_spec`); rest genuine. Adjoint OVD constructor proved end-to-end.
- Open sorrys: 0 (one open `axiom adjointFieldMap_exists_axiom` is a stated principle, not a sorry).
- Axioms: `adjointFieldMap_exists_axiom` (L3 Physics Standard, Wightman axiom: adjoint field existence).
- Statement integrity: pass — common dense invariant domain, weak continuity stated as tempered distribution, domain-invariance separated from adjoint-domain-invariance, conjugate-symmetry chain explicit.
- Contagion: clean (no `.contagion-db` chain in this file).
- Physical realism: pass — Streater-Wightman Ch. 3 anchor; explicit subtlety that weak continuity does NOT give adjoint existence is documented openly.
- Witness depth: full at the OVD/adjoint-OVD level for real-valued Schwartz inputs; full charged-field theory deferred (correct constraint, not a gap).
- Documentation: pass — Reed-Simon Vol II, Streater-Wightman, Glimm-Jaffe, Bogolubov all cited with DOIs; session-197 audit note explicit.

**Justification:** This file builds the operator-valued tempered distribution structure correctly: a `commonDomain : Submodule ℂ H` plus `domain_dense`, the linear `fieldMap : SchwartzSpace n → (commonDomain →ₗ[ℂ] H)`, and BOTH `domain_invariant` and the load-bearing separate `domain_invariant_adjoint` field that the session-197 audit added when the original conflation was found. The adjoint OVD construction (`adjoint`) is fully proved including domain-invariance, weak continuity (via Mathlib `conjCLE`), and the double-adjoint domain invariance via `domain_invariant`. The single named axiom `adjointFieldMap_exists_axiom` is honestly the Wightman axiom in textbook form (Streater-Wightman Ch. 3); the docstring explicitly admits weak-continuity-plus-linearity does not entail adjoint-vector existence and points at the future structural fix. Two `assert_no_sorry` skip-comments mark transitive-sorry boundaries (`wightmanFunction`, `adjointFieldMap_exists` wrapper removed s241).

---

### PhysProof/Analysis/Distribution/SchwartzSpace.lean
**Confidence:** 90
**Summary:** Thin type alias over Mathlib `SchwartzMap` with denseRange Lp result, fully sorry-free.

- Honest-count: 1 genuine theorem + 3 inferInstance type-class wrappers + 2 abbrev aliases.
- Open sorrys: 0; `assert_no_sorry schwartzSpace_denseRange_toLp`.
- Axioms: none.
- Statement integrity: pass — proper EuclideanSpace ℝ (Fin n) + complex variant, density on Lp.
- Contagion: clean.
- Physical realism: pass — Schwartz space as test-function space for Wightman QFT, Rudin/Reed-Simon/Hörmander/Schwartz original cited.
- Witness depth: full — Mathlib's `SchwartzMap.denseRange_toLpCLM` is the discharger.
- Documentation: pass — full reference block with DOIs.

**Justification:** Clean foundation file. Real-valued `SchwartzSpace n := SchwartzMap (EuclideanSpace ℝ (Fin n)) ℝ` and complex `SchwartzSpaceC n` aliases plus inherited `TopologicalSpace`, `AddCommGroup`, `Module ℝ` instances via `inferInstance`. The single proper theorem `schwartzSpace_denseRange_toLp` is a one-line application of Mathlib's `SchwartzMap.denseRange_toLpCLM` for `1 ≤ p < ∞`. The `gemini-suggest` ACCEPTED note about a complex-primary form is forward-looking but explicitly deferred. No pollution.

---

### PhysProof/Analysis/Distribution/TemperedDistribution.lean
**Confidence:** 89
**Summary:** Real and complex tempered distributions with Mathlib-bridged Fourier transform; integrability proof full.

- Honest-count: 8 genuine declarations (delta, ofFunction, deriv, fourier round-trip pair).
- Open sorrys: 0; full `assert_no_sorry` block.
- Axioms: none.
- Statement integrity: pass — design-decision note (session 153) on real-Schwartz Fourier impossibility is correct and the file delegates Fourier to Mathlib's complex framework via `MathTemperedDistributionC`.
- Contagion: clean.
- Physical realism: pass — `fourier_fourierInv` and `fourierInv_fourier` discharged via Mathlib's `instFourierTransform`/`instFourierPair`.
- Witness depth: full on the public surface; the deleted `TemperedDistribution.fourierTransform` documented as type-incorrect.
- Documentation: pass — Reed-Simon Vol I, Rudin, Hörmander, Schwartz original, Strichartz cited.

**Justification:** A clean refactor outcome. `delta` uses `BoundedContinuousFunction.evalCLM`, `ofFunction` packages a polynomial-growth integrability proof through `(1+‖x‖)^N` factoring + Mathlib `add_pow_le` + `μ.integrable_pow_neg_integrablePower`, `deriv` is the standard transpose via Mathlib `LineDeriv.lineDerivOpCLM`. The Fourier transform deliberately routes through Mathlib's complex `TemperedDistribution E F` (with `𝓢(E, ℂ)` test functions) — the file's narrative and the deleted-API note explain why the original real-valued attempt was type-incorrect. The integrability lemma's `Integrable.mono'` pivot dominates by `C * 2^N * ‖φ x‖ + C * 2^N * (‖x‖^N * ‖φ x‖)` and uses `Mathlib.Analysis.Distribution.SchwartzSpace.Basic`'s `integrable_pow_mul`.

---

### PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean
**Confidence:** 78
**Summary:** Gaussian measure structure with concrete charFun predicate, pullback construction sorry-free, one Mathlib-debt axiom for Cameron-Martin.

- Honest-count: ~12 genuine; one Tier-1 discharge (`dirac_zero_covariance`); one strong unconditional (`placeholder_unconditional`) closed via `multivariateGaussian` pullback; `cameron_martin_withDensity` is axiom-discharged.
- Open sorrys: 0 in this file (companion `assert_no_sorry GaussianCharFunctionHolds.placeholder_unconditional` was made sorry-free in session 347 iter 4).
- Axioms: `cameron_martin_withDensity_axiom` (L3-equivalent — Bogachev Thm 2.6.1 with named retirement plan).
- Statement integrity: pass — concrete `charFun μ ξ = exp(⟪ξ,m⟫·I − ⟪ξ,Cξ⟫/2)` (s346 iter18 retirement of opaque-as-Prop antipattern), strong content not vacuous; mean+covariance+positivity+symmetry recorded.
- Contagion: clean.
- Physical realism: pass — covariance positivity AND symmetry both required; `multivariateGaussian` finite-dim pullback bridge built from scratch with `covarianceMatrix_isHermitian` and `covarianceMatrix_posSemidef` proved via lifted-vector argument.
- Witness depth: full on finite-dim Hilbert spaces; infinite-dim retirement plan named (Kolmogorov extension Bogachev Thm 2.2.4).
- Documentation: pass — Bogachev, Glimm-Jaffe Ch. 3, Cameron-Martin original 1944 paper, Da Prato-Zabczyk all cited.

**Justification:** Strong post-session-346 file. The session-244 vacuous opaque-Prop pattern was retired and replaced by a concrete `GaussianCharFunctionHolds` predicate that unfolds to the literal Mathlib `MeasureTheory.charFun` identity. Two Tier-1 honest discharges (`dirac_zero_covariance`, `of_charFun_eq`) plus the unconditional `placeholder_unconditional` closed in session 347 iter 4 by pulling back Mathlib's `multivariateGaussian m S` from `EuclideanSpace ℝ ι` along `b.repr.symm` — `covarianceMatrix_isHermitian`, `covarianceMatrix_posSemidef`, `covarianceMatrix_quadratic_eq` are the bridge, and the charFun identity follows by `LinearIsometryEquiv.inner_map_eq_flip` + `ProbabilityTheory.charFun_multivariateGaussian`. The remaining `cameron_martin_withDensity_axiom` is honestly cited (Bogachev Thm 2.6.1) with the upstream-gap analysis and the explicit retirement-blocker note. `cameronMartinDensity_integral_one` and the subspace algebra are real proofs.

---

### PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean
**Confidence:** 80
**Summary:** Concrete OS Hilbert space via SeparationQuotient + Completion, OS form full, OSHamiltonian axiomatized.

- Honest-count: 11 genuine + 1 axiom-discharged (`OSHamiltonian`).
- Open sorrys: 0; `assert_no_sorry` on `OSHilbertSpace`, `euclideanTimeReflection_involutive`.
- Axioms: `OSHamiltonian_axiom` (L3 Physics Standard, Glimm-Jaffe Thm 6.1.2).
- Statement integrity: pass — θ involution `Function.Involutive` proved, OS sesquilinear form bilinear/symmetric/PSD via OS1+OS2, `PreInnerProductSpace.Core` instance verified.
- Contagion: clean.
- Physical realism: pass — OSHilbertSpace constructed concretely via `UniformSpace.Completion (SeparationQuotient _)` rather than a sorry'd type; full Osterwalder-Schrader axioms encoded as `ReflectionPositive` structure.
- Witness depth: declared at OS structural level; OSHamiltonian still axiom (full Hille-Yosida on OS Hilbert space deferred per session-197 honest promotion).
- Documentation: pass — Osterwalder-Schrader 1973+1975, Neeb-Olafsson, Glimm-Jaffe Ch. 6, Simon Pphi2 cited.

**Justification:** This file does the right structural work that a faithful Osterwalder-Schrader 1975 §2 reading demands. The reflection θ : (τ, x) → (-τ, x) is proved involutive by direct case-split on `i = 0`. `ReflectionPositive` packages OS1 (symmetry) and OS2 (positivity) as field hypotheses, the OS form `osForm rp f g := S₂(θf, g)` is built and proved bilinear/symmetric/PSD, the `PreInnerProductSpace.Core` is a real instance (not a stub), and crucially `OSHilbertSpace` is the concrete `UniformSpace.Completion (SeparationQuotient (positiveTimeTestFunctions))` rather than an opaque type. The single `OSHamiltonian_axiom` is the principled Glimm-Jaffe Thm 6.1.2 statement — the docstring explicitly admits the full proof needs Hille-Yosida on the OS Hilbert space (which is in `Semigroup.lean` + `HilleYosida.lean` but not yet wired through). Push-down by ~3 from a higher band only because the OS Hamiltonian is still gated by an axiom rather than constructed from `Semigroup.generator`.

---

### PhysProof/Analysis/HilbertSchmidt.lean
**Confidence:** 80
**Summary:** Hilbert-Schmidt structures in finite-dim form, full sqrt + spectral decomp via Mathlib CFC and `eigenvectorBasis`.

- Honest-count: 5 genuine theorems + 1 structure + 4 defs.
- Open sorrys: 0 (5 `assert_no_sorry` guards including transitive-sorry skip on `hilbertSchmidtNormSq_basis_independent`).
- Axioms: none.
- Statement integrity: pass — basis-independence proved via `LinearMap.trace_eq_sum_inner` + `apply_norm_sq_eq_inner_adjoint_right`; `IsHilbertSchmidt` requires `Fintype ι` (current finite-dim restriction explicit in narrative).
- Contagion: clean.
- Physical realism: pass — explicit limitation to finite-dim flagged in `gemini-suggest DEFERRED`; transfer-matrix kernel boundedness via Heine-Cantor on compact.
- Witness depth: declared-only at finite-dim Hilbert space level; infinite-dim variant deferred (current structure works for condensed-matter applications per docstring).
- Documentation: pass — Reed-Simon Vol I Thm VI.22/VI.16/VI.23/VI.9, Simon Trace Ideals, Conway cited.

**Justification:** The `IsHilbertSchmidt` definition uses a `Fintype`-indexed ONB which forces finite-dimensionality and is honest about that — a correct engineering choice for the lattice transfer-matrix application (the file's stated downstream consumer). `hilbertSchmidtNormSq_basis_independent` reduces both sums to `re(Tr(T†T))` via Mathlib's `LinearMap.trace_eq_sum_inner` and `T.apply_norm_sq_eq_inner_adjoint_right`. `hilbertSchmidt_isCompact` falls out of `LocallyCompactSpace.of_finiteDimensional_of_complete` once a Fintype ONB exists. `compactSelfAdjoint_spectralDecomp` is built directly on Mathlib's `LinearMap.IsSymmetric.eigenvectorBasis` + `eigenvalues_antitone`. `positiveSelfAdjoint_sqrtExists` uses Mathlib `CFC.sqrt` and `CFC.sqrt_mul_sqrt_self`. `continuousKernel_hilbertSchmidtNorm_finite` is a clean compact + bounded + integral step. All reference names check out. The infinite-dim limitation is the only reason this isn't 90+.

---

### PhysProof/Analysis/Measure/SignedRiesz.lean
**Confidence:** 92
**Summary:** In-house signed Riesz–Markov–Kakutani representation theorem proved, sorry-free via Hahn-Jordan + Mathlib regular-measure machinery.

- Honest-count: ~30 genuine declarations; capstone existence-and-uniqueness `signed_riesz_representation` and Cybenko-corollary `signed_riesz_nonzero_measure` both honest proofs.
- Open sorrys: 0 (`assert_no_sorry signed_riesz_nonzero_measure`, `signed_riesz_representation`).
- Axioms: none introduced; depends on Mathlib's `RealRMK.rieszMeasure`, `Measure.ext_of_integral_eq_on_compactlySupported`, `CompactlySupportedContinuousMap.continuousMapEquiv`, `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure`.
- Statement integrity: pass — uniqueness uses `[PseudoMetrizableSpace K]` + compact + Borel; the `BoundedContinuousFunction.integrable` integrability obligations against Jordan parts are individually built; signed-measure equality threaded through `toJordanDecomposition.toSignedMeasure` round-trip.
- Contagion: clean (no `.contagion-db` chain).
- Physical realism: pass — sup of `{φ g : 0 ≤ g ≤ f}` is the textbook (Folland §7.3) functional positive-part construction; `bddPosPartExtCLM` and `bddNegPartExtCLM` follow operator-norm + cone-additive structure.
- Witness depth: full at the compact T2 + pseudo-metrizable level which is the relevant assumption for the Cybenko 1989 retirement plan named in the file header.
- Documentation: pass — Folland Real Analysis §7.3, Rudin Functional Analysis §6, Mathlib link to `RealRMK.rieszMeasure` cited.

**Justification:** Major in-house build. The s402 iter-2 charter audit named this file as the retirement path for `multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989). The 1298-line file builds the positive-part-of-functional construction `bddPosPartSet → bddPosPart → bddPosPartExtCLM` carefully (non-empty + bounded-above set, monotonicity, smul-nonneg, super- and sub-additivity, additivity, cone-additivity into a CLM), proves φ = φ⁺ - φ⁻ (`phi_eq_bddPosPartExtCLM_sub_bddNegPartExtCLM`), applies `RealRMK.rieszMeasure` to each part, and lands the existence-and-uniqueness `signed_riesz_representation` by routing the signed-measure equality through `Measure.ext_of_integral_eq_on_compactlySupported` after bridging `C(K, ℝ) ≃ C_c(K, ℝ)` via `CompactlySupportedContinuousMap.continuousMapEquiv`. Pseudo-metrizable + compact T2 forces every finite measure to be `Regular` automatically. The Cybenko corollary `signed_riesz_nonzero_measure` is the consumer interface for the retirement plan. As of session 419 (per CLAUDE.md), the 18-session arc that built this is operationally complete. This is one of the highest-quality in-house build artefacts in `Analysis/`.

---

### PhysProof/Analysis/PerronFrobenius.lean
**Confidence:** 88
**Summary:** Maximizing-sequence + compactness Perron-Frobenius for compact positive self-adjoint operators, sorry-free.

- Honest-count: 5 main theorems + 2 private helpers, all genuine.
- Open sorrys: 0; `assert_no_sorry` on `perronFrobenius_simpleLargestEigenvalue`, `eigenvector_from_maximizing_seq`, `exists_maximizing_seq`, `perronFrobenius_gap`, `eigenvalue_le_norm`.
- Axioms: none.
- Statement integrity: pass — explicit `(hcompact : IsCompactOperator T)` + symmetric inner-product + positivity hypotheses in every theorem; `hsimple` is supplied externally as the simplicity hypothesis (correct: simplicity from positivity-improving needs a separate Krein-Rutman argument).
- Contagion: clean.
- Physical realism: pass — `transferKernel_positivityImproving` connects to `Real.exp_pos` for the lattice transfer matrix; the gap theorem hypothesis structure correctly factors out simplicity from the spectral gap.
- Witness depth: full for compact positive SA on real Hilbert spaces; the simplicity hypothesis is exposed (not buried) which is honest.
- Documentation: pass — Reed-Simon Vol IV Thm XIII.43-44, Glimm-Jaffe 3.4.2-3.4.3, Krein-Rutman 1948 cited.

**Justification:** A thoroughly proved file with the classical Reed-Simon Vol IV Thm XIII.43 maximizing-sequence proof. `exists_maximizing_seq` constructs Rayleigh-quotient-near-‖T‖ unit vectors via `T.norm_eq_iSup_rayleighQuotient` + the case split on the `y = 0` corner. `eigenvector_from_maximizing_seq` extracts the convergent subsequence via `IsCompactOperator.isCompact_closure_image_closedBall`, applies the key inequality `‖Tx - ‖T‖x‖² ≤ 2‖T‖(‖T‖ - ⟨Tx,x⟩)` (`norm_sub_smul_sq_le`) to conclude the residual `T(x_φ(n)) - ‖T‖ • x_φ(n) → 0`, and lands the eigenvector limit by `‖T‖⁻¹ • w`. `perronFrobenius_gap` decomposes correctly: `eigenvalue_le_norm` gives `ev₁ ≤ ‖T‖`, the simplicity hypothesis + orthogonality forces strict inequality. The `hsimple` external hypothesis is the right architectural choice — promoting the simplicity-from-positivity-improving fact into the type signature would conflate two distinct theorems.

---

### PhysProof/Analysis/SpectralGap/CorrelationDecay.lean
**Confidence:** 85
**Summary:** Spectral gap ↔ exponential decay theorem (both directions) + log-Sobolev path; both Hastings-Koma directions sorry-free, with explicit honest disclaimer about SpatialSeparation triviality.

- Honest-count: ~30 genuine, including `spectral_gap_implies_exponential_decay`, `exponential_decay_implies_spectral_gap`, `spectral_gap_dichotomy`, `logSobolev_implies_spectral_gap`.
- Open sorrys: 0 (~30 `assert_no_sorry` guards).
- Axioms: none.
- Statement integrity: finding mitigated — the file makes a transparent disclaimer that the converse direction's `SpatialSeparation A B d` is currently `0 < d` (no lattice metric), which makes the converse hypothesis apply to ALL bounded operators. The proof exploits this to extract `H` is 1-dimensional via `rankOne` and then locate the gap via projection dichotomy. NOTE in the docstring marks this as physically meaningful only after `SpatialSeparation` is upgraded.
- Contagion: clean.
- Physical realism: pass with caveat — the `ExcitedDecayBound` predicate correctly factors out the Lieb-Robinson dependency for the forward direction; the converse honest disclaimer is the right shape for a spectral-vs-decay equivalence.
- Witness depth: declared-only on the converse — the proof works at the trivial-SpatialSeparation level (which forces `H = ℂ • Ω`); the full Hastings-Koma 2006 lattice version is named as future work.
- Documentation: pass — Nachtergaele-Sims 2006, Hastings-Koma 2006, Hastings 2004 LSM, Lieb-Robinson 1972, Stroock-Zegarlinski 1992 cited with DOIs/arXiv.

**Justification:** Strong but the converse direction's structural caveat is the reason for ~85 not 90+. Forward (`spectral_gap_implies_exponential_decay`) is clean: excited-subspace decomposition (`connectedCorrelation_excited_subspace`) + Cauchy-Schwarz + `ExcitedDecayBound` (the honest external Lieb-Robinson assumption). Improved bound `connectedCorrelation_norm_le_improved` (factor 1 not 2) via Pythagorean theorem + `excited_component_norm_le`. Converse (`exponential_decay_implies_spectral_gap`) cleverly uses `rankOne` operators to force `v = ⟨Ω, v⟩ • Ω` for all `v` once correlations vanish; PVM countable-additivity then gives the gap via classical excluded middle on `∃ Δ, E(Ioo 0 Δ) = 0`. The narrative is honest: "this proof exploits the trivial `SpatialSeparation` abstraction" is stated openly. `logSobolev_implies_spectral_gap` is genuine: LSI → Poincare via `lsi_implies_poincare`, then DirichletFormLink encodes the Stroock-Zegarlinski chain. `HasMassGap.weaken` does the right Ici / Ioo intersection algebra.

---

### PhysProof/Analysis/SpectralTheory/PVMBridge.lean
**Confidence:** 82
**Summary:** Bounded-transform pipeline (B = T(I+T²)^{-1/2}) constructed in 1800 lines, with one Mathlib-debt axiom for the bounded spectral PVM existence.

- Honest-count: ~55 genuine + 1 axiom-discharged (`bounded_spectral_theorem`, `spectralPVM_exists`); `spectralPVM` is an `Exists.choose` of an axiom-backed existential.
- Open sorrys: 0 in this file (transitive sorry on `bounded_spectral_theorem` skipped via `spectralPVM_exists` axiom).
- Axioms: `spectralPVM_exists_axiom` (L2/L3 Mathlib Debt — Reed-Simon Vol I Thm VII.2 PVM existence; not in stratification.json yet but principled named axiom).
- Statement integrity: pass — `BoundedSelfAdjoint` structure forces self-adjointness via inner-product equation, `cfcApply` uses Mathlib's CFC `cfc f T.toClm` machinery, `boundedTransformClm_isSelfAdjoint` proved end-to-end via density of `T.domain` and the `gramSqrt_comm_T_on_domain` commutativity.
- Contagion: clean (`spectralPVM` def uses `Exists.choose` of an axiom-backed existential; the sorry is in `Prop`-valued form, not in the def body, eliminating contagion).
- Physical realism: pass — Schmüdgen 10.2/10.3 bounded-transform proof structure: imag-unit in resolvent set, `resolventAtI`, `gramResolvent S = R(-i)R(i) = (I+T²)^{-1}`, `gramSqrt = CFC.sqrt(S)`, then `B x = T(√S x)` with `‖B‖ ≤ 1` via energy identity.
- Witness depth: full on the BoundedSelfAdjoint side; the PVM existence is axiomatized but with explicit named retirement plan (~500 LOC PVM construction).
- Documentation: pass — Reed-Simon Vol I Thm VII.2-VII.3, Schmüdgen Prop 10.2/10.3, Conway Ch IX, Kadison-Ringrose, von Neumann 1930 original cited.

**Justification:** This file is a heroic ~1800 line construction of the bounded transform via the Schmüdgen pathway. The `BoundedSelfAdjoint` structure is correctly defined, `BoundedSelfAdjoint.cfcApply` plugs into Mathlib's continuous-functional-calculus, `cfcApply_id`/`cfcApply_const`/`cfcApply_mul`/`cfcApply_add`/`cfcApply_spectrum` are all proved. The bounded-transform pipeline is exhaustively built: `selfAdjoint_imagUnit_in_resolventSet` → `resolventAtI`/`resolventAtNegI` → `gramResolvent` (S = R(-i)R(i)) → `gramSqrt = CFC.sqrt(S)` → `gramSqrt_maps_to_domain` → `boundedTransformClm` → `boundedTransformClm_isSelfAdjoint` (end-to-end density-of-D(T) argument). The `spectralPVM_exists_axiom` is principled: docstring explicitly names Reed-Simon Vol I Thm VII.2 and the Birman-Solomyak alternative, with the 500+ line construction outlined. Push-down only because the file's stated deliverable (`bounded_spectral_theorem`) is axiom-discharged rather than proved. The 50+ supporting lemmas (`gramResolvent_isSelfAdjoint`, `gramResolvent_norm_le_one`, `gramResolvent_inner_nonneg`, `energy_identity`, `gramResolvent_comm_resolventAtI`, `gramSqrt_comm_T_on_domain`, etc.) are all genuine.

---

### PhysProof/Analysis/UnboundedOperator/Adjoint.lean
**Confidence:** 87
**Summary:** Adjoint, symmetric, self-adjoint, ess-self-adjoint definitions plus Hellinger-Toeplitz and T ⊆ T**, all genuine proofs.

- Honest-count: ~12 genuine; `adjoint` is sorry-free up to closability hypothesis; `hellinger_toeplitz` and `le_adjoint_adjoint` proved.
- Open sorrys: 0 (`assert_no_sorry hellinger_toeplitz`; the others have skip comments noting transitive-sorry from upstream).
- Axioms: none.
- Statement integrity: pass — explicit symmetric-vs-self-adjoint distinction (T ⊆ T* vs T = T*), closability hypothesis required for `adjoint`, ext-of-domain proof for symmetric/self-adjoint distinct.
- Contagion: clean.
- Physical realism: pass — Reed-Simon Vol I Ch VIII / Schmüdgen Ch 1 anchor; the `IsClosable.isClosable` direction is the right architectural choice (Reed-Simon Vol I Thm VIII.1 forward direction).
- Witness depth: full at the unbounded-adjoint level for closable operators.
- Documentation: pass — Reed-Simon Vol I, Schmüdgen GTM 265 cited; `gemini-suggest` annotations in source.

**Justification:** The file correctly captures the symmetric-vs-self-adjoint distinction that Reed-Simon Vol II Ch X emphasizes — `IsSymmetric T := T.IsExtensionOf T*`, `IsSelfAdjoint T := IsSymmetric T ∧ T*.IsExtensionOf T`. The `adjoint T hclosable : UnboundedOperator H` requires the closability hypothesis which is exactly the Reed-Simon Vol I Thm VIII.1 condition for `D(T*)` to be dense. `IsSelfAdjoint.isSymmetric`, `IsSelfAdjoint.isClosable`, `IsSelfAdjoint.isClosed` are the standard chain. `hellinger_toeplitz` (everywhere-defined symmetric → bounded) is the canonical functional-analysis result. `le_adjoint_adjoint : T ⊆ T**` covers Reed-Simon Vol I Thm VIII.1's reverse direction. The `assert_no_sorry hellinger_toeplitz` is real, but the other guard lines mark transitive sorries upstream.

---

### PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean
**Confidence:** 76
**Summary:** Nelson analytic-vector theorem stated as principled named axiom; orbit machinery (~1400 LOC) built sorry-free with named retirement plan.

- Honest-count: ~35 genuine lemmas building toward the axiom-stated capstone.
- Open sorrys: 0 in this file (all lemmas are real proofs; the capstone is a named axiom).
- Axioms: `nelson_analytic_vector_ess_self_adjoint_axiom` (L2 Mathlib Debt — Nelson 1959 / Reed-Simon X.39, named retirement plan ~360 LOC).
- Statement integrity: pass — `AnalyticOrbit T x` structure correctly encodes (seq, seq_zero, seq_in_domain, seq_step, radius_pos, series_summable); `HasDenseAnalyticVectors` predicate honest.
- Contagion: clean.
- Physical realism: pass — Nelson's theorem is the textbook bridge from "symmetric on dense core" to ess-self-adjoint, which is the right anchor for QFT Hamiltonian construction (`Schwartz space`/`C₀^∞`/Fock-polynomial states).
- Witness depth: declared at the orbit-data level (Nelson's hypothesis); full Stone-flavoured reconstruction (~360 LOC) deferred to later sessions per the explicit retirement plan.
- Documentation: pass — Nelson 1959 *Ann. of Math.* + Reed-Simon Vol II Thm X.39 cited; full retirement plan in axiom docstring.

**Justification:** Session-422 scaffold for the in-house Nelson analytic-vector theorem. The orbit machinery is real: `AnalyticOrbit.zero`, `AnalyticOrbit.smul`, `AnalyticOrbit.add` are all sorry-free constructors building to `analyticSubmodule T : Submodule ℂ H`; the formal exponential `expOrbit` is built from the orbit data with bounded-norm + summability arguments (`norm_expOrbit_le`, `summable_complex_smul`, `hasSum_expOrbit`, `expOrbit_add`, `expOrbit_smul`); continuity (`continuousAt_expOrbit_zero`, `continuousOn_expOrbit_closedBall`, `continuousAt_expOrbit`) and first-derivative-at-zero (`hasDerivAt_expOrbit_zero`, `hasDerivAt_expOrbit_zero_via_shift`) are the building blocks for the ~360 LOC retirement plan named in the axiom docstring. The capstone `nelson_analytic_vector_ess_self_adjoint_axiom` is honestly an axiom (not a sorry'd theorem) per the s422 stylistic choice — preserves the open-sorry count at zero attackable while making the structural commitment explicit. Push-down to ~76 because the headline result is axiom-stated, but the supporting infrastructure is unusually high quality for a scaffold session.

---

### PhysProof/Analysis/UnboundedOperator/Basic.lean
**Confidence:** 90
**Summary:** Foundation module: dense-domain unbounded operators, graph, IsClosed, IsClosable, IsCore, IsExtensionOf, restrict — all sorry-free.

- Honest-count: 9 declarations, all genuine.
- Open sorrys: 0 (`assert_no_sorry UnboundedOperator.ext`).
- Axioms: none.
- Statement integrity: pass — `UnboundedOperator` structure is `(domain : Submodule ℂ H, domain_dense, toFun : domain →ₗ[ℂ] H)`; graph as `Submodule ℂ (H × H)`; closure/core/extension definitions match Reed-Simon Vol I Ch VIII.
- Contagion: clean.
- Physical realism: pass — explicit `domain_dense` field is the correct architectural choice for the QFT use case (Hamiltonian on a dense subspace).
- Witness depth: full at the foundational level (definitions + ext + restrict + ofContinuousLinearMap + IsClosed.isClosable).
- Documentation: pass — Reed-Simon Vol I Ch VIII, Schmüdgen Ch 1, Mathlib `LinearPMap` cross-reference.

**Justification:** Solid foundation. The `UnboundedOperator` structure correctly carries `domain : Submodule ℂ H`, `domain_dense : Dense (domain : Set H)`, and `toFun : domain →ₗ[ℂ] H` — this is the right level of generality for the project's downstream needs. `graph` lives as a submodule of `H × H` which is what makes `IsClosed` (graph closed) and `IsClosable` (closure of graph is a graph) meaningful. `IsCore S hST` and `IsExtensionOf T S` (S's graph ⊆ T's graph) are textbook (Reed-Simon Vol I Thm VIII.1). `IsClosed.isClosable` is the honest forward direction. `restrict T S hST` is the clean restriction operator constructor.

---

### PhysProof/Analysis/UnboundedOperator/HilleYosida.lean
**Confidence:** 87
**Summary:** Full Hille-Yosida + Lumer-Phillips theorems, sorry-free, via Yosida approximation.

- Honest-count: ~18 main theorems including `hille_yosida`, `lumer_phillips`, `hille_yosida_forward`, `hille_yosida_reverse`, `yosida_exp_contraction`, `yosida_approx_converges_on_domain`.
- Open sorrys: 0 (~14 `assert_no_sorry` guards including `hille_yosida`, `lumer_phillips`).
- Axioms: none introduced in this file.
- Statement integrity: pass — `(0, ∞) ⊆ ρ(A)` resolvent condition + `‖R(r,A)‖ ≤ 1/r` + closedness are the Hille-Yosida hypotheses; dissipativity + range surjectivity are the Lumer-Phillips hypotheses.
- Contagion: clean.
- Physical realism: pass — Engel-Nagel/Pazy textbook anchors; semigroup generators on Banach spaces fit the construction.
- Witness depth: full on the contraction-semigroup ↔ closed-densely-defined-resolvent-bounded characterization.
- Documentation: pass — Engel-Nagel Ch II + Pazy Ch 1 + Yosida Functional Analysis Ch IX cited; 8600 citations on Pazy.

**Justification:** This is one of the highest-quality files in the project: a 2845-LOC sorry-free Hille-Yosida proof. The Yosida approximation `A_r = -r²R(r,A) - rI` is built (`yosidaApprox`), the convergence `A_r x → A x` for `x ∈ D(A)` is proved (`yosida_approx_converges_on_domain`), the exponentials `exp(t·A_r)` are bounded contractions (`yosida_exp_contraction`), the Cauchy-sequence argument (`yosida_exp_cauchy`) lifts to the limit semigroup. Forward direction (`hille_yosida_forward`) extracts closedness + resolvent-set membership from a generator. Reverse direction (`hille_yosida_reverse`) builds the semigroup from the resolvent conditions via Yosida exponentials. `lumer_phillips` builds on `dissipative_resolvent_doubling` + `dissipative_surjective_resolvent` to characterize via dissipativity. The `norm_exp_le_exp_norm_clm` lemma + `exp_diff_bound_of_contraction_commute` + `dissipative_shiftByScalar_norm_bound` are all real proofs. Mathlib has no comparable result; this is purely in-house.

---

### PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean
**Confidence:** 76
**Summary:** PVM integration infrastructure (3806 LOC); two named Mathlib-debt axioms backing the L²-convergence of step approximations + indicator-bounded tendsto.

- Honest-count: ~80 genuine lemmas (cauchySeq variants for continuous f, integralBounded definition, integralUnbounded extension); 2 axiom-discharged (`weighted_stepFun_L2_convergence` is itself an axiom, `integralBounded_indicatorBdd_tendsto` discharged via axiom).
- Open sorrys: 0 in this file (multiple `assert_no_sorry` skip-comments mark transitive-sorries through `stepApprox_convergence` / `weighted_stepFun_L2_convergence`).
- Axioms: `weighted_stepFun_L2_convergence` (L2 Mathlib Debt — Reed-Simon Vol I Thm VII.2 spectral integral convergence; named retirement plan named in `Axioms/MathLibDebt.lean`); `integralBounded_indicatorBdd_tendsto_axiom` (private, Mathlib-debt PVM-DCT-flavoured).
- Statement integrity: pass — the s402 retirement note explicitly addresses the prior false `stepFun_tendsto_ae_of_finite_borel_measure` axiom (provably wrong for indicator of dyadic rationals, retired); the current `weighted_stepFun_L2_convergence` is the L²-aggregate form which IS provable up to the named `~200+ LOC ENNReal-Real bridging` plumbing.
- Contagion: clean (no sorry'd defs in this file).
- Physical realism: pass — dyadic Riemann-sum step approximations + Reed-Simon Vol I §VII.2 anchor; `integralBounded` and `integralUnbounded` correctly factor into bounded + truncation-Cauchy + extension to dense subspace.
- Witness depth: declared on the `stepApprox_convergence` general-bounded-measurable-f side (sorry-free for continuous f via `cauchySeq_stepApprox`); full general-measurable-f integration depends on the named axiom retirement.
- Documentation: pass — Reed-Simon Vol I Thm VII.2, Folland §6 dominated convergence cited; Mathlib `tendsto_integral_of_dominated_convergence` and `Submartingale.ae_tendsto_limitProcess` named as upstream analogues.

**Justification:** The largest file in `Analysis/` (3806 LOC) and the workhorse of PVM-based functional calculus. The dyadic step-approximation `stepApprox E f n` is constructed, the family-disjoint + sum-of-norms-squared = norm-of-projection-squared invariants are proved, `cauchySeq_stepApprox_fixed` is proved for `m ≥ n` via Heine-Cantor uniform continuity for continuous f, `integralBounded` is defined via `pvmIntegralMap` wrapped in a CLM, and `integralBounded_comp`/`integralBounded_adjoint` cover the algebra. `integralUnbounded` then extends to the truncation-domain via `cauchySeq_truncIntegrals`. The two axioms are honestly cited Mathlib-debt items. The s402 retirement note showing the prior `stepFun_tendsto_ae_of_finite_borel_measure` axiom was FALSE (counterexample: indicator of dyadic rationals — the dyadic step function never sees the irrationals where the function is 1) and was retired-and-replaced is significant honesty work. Push-down to ~76 because the centerpiece capability (general-measurable-f convergence) is axiom-backed; many sub-results inherit the transitive sorry through `integralBounded`'s use of `stepApprox_convergence`.

---

### PhysProof/Analysis/UnboundedOperator/PVMMeasureIntegration.lean
**Confidence:** 88
**Summary:** Bridge lemmas connecting PhysProof PVM step-functions to Mathlib's lintegral against the scalar PVM measure, sorry-free.

- Honest-count: 4 genuine bridge theorems + 2 helpers (`dyadicLeft`, monotonicity).
- Open sorrys: 0 (file has full coverage by design).
- Axioms: none.
- Statement integrity: pass — `lintegral_indicator_scalarPVMMeasure`, `lintegral_simpleFun_scalarPVMMeasure`, `lintegral_stepFun_eq_sum_scalarPVM` all use Mathlib `lintegral_indicator_one`, `lintegral_finset_sum`, scalar measure linearity correctly.
- Contagion: clean.
- Physical realism: pass — the bridge enables `MeasureTheory.ext_of_forall_integral_eq_of_IsFiniteMeasure` to land the spectral-measure uniqueness (downstream in `SpectralTheorem.lean`).
- Witness depth: full at the base-case (indicator + simple function) bridge level.
- Documentation: pass — Reed-Simon Vol I §VII.2, Folland Ch 2-3, Conway Ch IX cited.

**Justification:** A clean small bridge file (258 LOC). The two base-case bridges are the right scope: `lintegral_indicator_scalarPVMMeasure` says `∫⁻ 𝟙_{Ico a b} d(scalarPVMMeasure E x) = scalarPVMMeasure E x (Ico a b)`, and `lintegral_simpleFun_scalarPVMMeasure` extends to finite sums of indicators via `lintegral_finset_sum`. `lintegral_stepFun_eq_sum_scalarPVM` is the dyadic-step-function variant. These are exactly what `weighted_stepFun_L2_convergence` would need if the surrounding plumbing (~200+ LOC) is closed. A targeted, well-scoped bridge module.

---

### PhysProof/Analysis/UnboundedOperator/Semigroup.lean
**Confidence:** 89
**Summary:** C₀-semigroup definitions + generator + integral identity + closedness + density of generator domain, sorry-free.

- Honest-count: 11 declarations including `C0Semigroup` structure, `generator`, `semigroup_integral_identity`, `generator_isClosed`, `approx_ident_in_generator_domain`.
- Open sorrys: 0; full `assert_no_sorry` coverage.
- Axioms: none.
- Statement integrity: pass — `C0Semigroup` carries `apply : { r : ℝ // 0 ≤ r } → H →L[ℂ] H` with subtyped non-negative time + `apply_zero = id` + `apply_comp` + strong continuity at `0+`; `generator` defined via `lim_{t→0+} (T(t)x - x)/t`.
- Contagion: clean.
- Physical realism: pass — Engel-Nagel + Reed-Simon Vol II + Pazy textbook structure faithfully captured; the integral identity `T(t)x - x = ∫₀ᵗ T(s)(Ax) ds` is the Pazy Thm 1.2.4 form.
- Witness depth: full at the C₀-semigroup core; the connection to OS reconstruction is named as `gemini-suggest DEFERRED`.
- Documentation: pass — Engel-Nagel One-Parameter Semigroups Ch II, Pazy Ch 1.2.4, Reed-Simon Vol II cited.

**Justification:** A clean 1125-LOC file with sorry-free generator theory. The `C0Semigroup` structure correctly subtypes time as `{ r : ℝ // 0 ≤ r }`, defines `apply_zero = id`, `apply_comp` for composition, and strong continuity. The `generator` is the textbook `Ax = lim_{t→0+} (T(t)x - x)/t`. `semigroup_integral_identity` proves the Pazy Thm 1.2.4 form via the fundamental theorem of calculus (`orbit_intervalIntegrable`). `generator_isClosed` proves the generator's graph is closed in `H × H` via the integral identity. `approx_ident_in_generator_domain` shows that `(T(t)x - x)` as `t → 0+` lies in the generator's domain (the Pazy-style approximate-identity argument). `TExtend` extends the contraction to all `t ∈ ℝ` for application convenience.

---

### PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean
**Confidence:** 80
**Summary:** Projection-valued measure infrastructure built from scratch (995 LOC), with stepApprox + dyadic family + scalarMeasure infrastructure; carries transitive-sorry via `stepApprox_convergence`.

- Honest-count: ~38 genuine lemmas (orthogonal-projection norm bounds, ico-dyadic disjointness, sum_norm_sq_proj, stepApprox algebra, dyadic_family_disjoint, scalarPVMMeasure structure).
- Open sorrys: 0 in this file (`stepApprox_convergence` is `def` shape sorry-free here; the gap is in `PVMIntegration.lean`'s use of `weighted_stepFun_L2_convergence` axiom).
- Axioms: none introduced in this file.
- Statement integrity: pass — `OrthogonalProjection` carries `toClm`, `idempotent`, `self_adjoint`; `ProjectionValuedMeasure` carries `proj_empty`, `proj_univ`, `proj_inter`, `proj_iUnion_disjoint`; `scalarMeasure x y S := ⟨x, (proj S).toClm y⟩` is the standard sesquilinear scalar measure.
- Contagion: clean (no sorry'd defs).
- Physical realism: pass — PVM is the correct measure-theoretic encoding of the Born rule; `proj_inter` (multiplicativity) + countable-additivity are Reed-Simon Vol I §VII.2 standard.
- Witness depth: full at the PVM structural level + step-approximation algebra; the L²-convergence final step depends on the upstream axiom in PVMIntegration.
- Documentation: pass — Reed-Simon Vol I Thm VII.2, Schmüdgen anchor; full reference block.

**Justification:** A foundational 995-LOC build of the projection-valued-measure infrastructure that Mathlib does not have. The `OrthogonalProjection` structure and zero/id/le/`apply_apply`/`norm_apply_le`/`opNorm_le_one` are the standard wrappers. The `ProjectionValuedMeasure` structure encodes the four standard PVM axioms (`proj_empty`, `proj_univ`, `proj_inter` (multiplicativity), `proj_iUnion_disjoint` (σ-additivity)). The dyadic-step approximations `stepApprox E f n` are built, `ico_dyadic_disjoint` (intervals at scale 1/2^n are disjoint by index), `sum_norm_sq_proj_le` (Bessel-style upper bound), `norm_stepApprox_diff_le` (the session-153 fix replacing a false squared bound with a correct triangle inequality decomposition). `dyadicFamily` extends naturally to all of ℕ → Set ℝ for the `proj_iUnion_disjoint` invocation. `hasSum_norm_sq_proj` is the σ-additivity-norm-sum form. `scalarPVMMeasure E x` is an `MeasureTheory.Measure` (concrete).

---

### PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean
**Confidence:** 78
**Summary:** Spectral theorem for unbounded self-adjoint operators stated and discharged via principled Mathlib-debt axioms; supporting lemma chain (~2900 LOC) is genuine.

- Honest-count: ~100 supporting lemmas (functionalCalculus_polynomial, integer_grid_bessel, stepApprox_eq_of_proj_Ico_eq, ib_indep, ib_resolvent_left_inverse, etc.); 3 axiom-discharged headlines (`spectral_theorem`, `proj_inner_diag_of_measurable_agreement`, `scalarMeasure_agree_Ico_of_represents`); 1 explicitly tagged `axiom-discharged` (`spectral_theorem` in `.sorry-db`).
- Open sorrys: 0 (multiple `assert_no_sorry` guards on supporting lemmas; the axiom-backed headlines have no sorry token).
- Axioms: `spectral_theorem_axiom` (L2-equivalent — Reed-Simon Vol I Thm VIII.6 / Schmüdgen Thm 5.8); `proj_inner_diag_of_measurable_agreement` (private, Borel-determinedness Mathlib-debt); `scalarMeasure_agree_Ico_of_represents` (private, Stieltjes inversion for spectral measures); `constructSpectralPVM_domain_scalarMeasure_axiom`.
- Statement integrity: pass — `SpectralMeasure.Represents T hsa` correctly factors through `D(T) = D(integralUnbounded id)` + scalar inner-product agreement; `spectral_theorem` returns `∃! E : SpectralMeasure T hsa, E.Represents T hsa`. Tag `likely-false-statement` on `stepApprox_succ` is annotated as session-177 counterexample.
- Contagion: clean (axiom bodies, not sorry bodies).
- Physical realism: pass — Reed-Simon Vol I Thm VIII.4-VIII.6 + Schmüdgen Thm 5.8 anchor; the bounded-transform pipeline is the textbook strategy.
- Witness depth: declared at the `Represents` level via axioms; full PVM construction (~500 LOC) deferred per the named retirement plan.
- Documentation: pass — Reed-Simon, Schmüdgen, Birman-Solomyak, Hall *Quantum Theory for Mathematicians*, von Neumann original 1930 cited; all axioms have detailed Mathlib-gap analyses.

**Justification:** The headline file (2958 LOC) of `Analysis/UnboundedOperator/`. The capstone `spectral_theorem` is honestly axiom-discharged (Reed-Simon Vol I Thm VIII.6) but the supporting infrastructure is genuine: `idℂ : ℝ → ℂ` measurability, `tfc f n` truncation (with bounded-norm + measurability proofs), `cauchySeq_tfc` (the Pythagorean Cauchy condition for the integer-grid truncation), `tendsto_tfc`, `integralUnbounded_eq_limUnder` (limit characterization of unbounded integrals), `ib_indep` (integralBounded independence of the witnessing measurable hypothesis), `ib_resolvent_left_inverse` (key resolvent identity), `OrthogonalProjection.ext_of_diag_inner` (unique-from-diagonal-inner-product). The 3 axioms are honest: `spectral_theorem_axiom` carries Reed-Simon Vol I Thm VIII.6 + Schmüdgen Thm 5.8 + Birman-Solomyak Ch 5 citations and explicitly notes the construction would need additional `~500 LOC` of scalar-PVM-measure infrastructure. `proj_inner_diag_of_measurable_agreement` axiomatizes the Borel-regularity that PVMs are uniquely determined by their action on Borel sets. `scalarMeasure_agree_Ico_of_represents` axiomatizes the Stieltjes inversion (μ uniquely determined by `μ([a,b))` for all `a < b`). The `stepApprox_succ` tag `likely-false-statement, session-177-counterexample` is a transparent annotation (the file's session-177 audit found it false; status remains `done` because the body still typechecks). Push-down because of the axiom-discharged capstone, but this is a high-effort, well-cited, well-decomposed file.

---

### PhysProof/Analysis/UnboundedOperator/Spectrum.lean
**Confidence:** 88
**Summary:** Resolvent set / spectrum / point-continuous-residual decomposition with self-adjoint reality, residual-empty, and resolvent-set-open all sorry-free.

- Honest-count: ~14 genuine theorems including `spectrum_eq_union`, `spectrum_real`, `resolvent_identity`, `residualSpectrum_empty_of_isSelfAdjoint`, `resolventSet_isOpen`.
- Open sorrys: 0 (`assert_no_sorry closed_bijective_boundedInverse`, `spectrum_eq_union`, `resolventSet_isOpen`).
- Axioms: none.
- Statement integrity: pass — `shiftByScalar T z := (T - z·I)|_{D(T)}`; `resolventSet T = {z | bijective shift + bounded inverse}`; `resolvent T z hz := (shiftByScalar)⁻¹` as `H →L[ℂ] H`; spectrum = ℂ \ ρ; the standard point/continuous/residual decomposition.
- Contagion: clean.
- Physical realism: pass — `IsSymmetric.norm_shiftByScalar_le` ((|Im z| · ‖x‖ ≤ ‖(T - z)x‖) is the textbook injectivity-for-symmetric step), `IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero` is the surjectivity step.
- Witness depth: full at the spectrum/resolvent-decomposition level for closed unbounded operators.
- Documentation: pass — Reed-Simon Vol I Thm VII.11 + Kato Perturbation Theory cited.

**Justification:** A clean 862-LOC spectrum module. The `shiftByScalar T z` correctly carries the domain-restriction. `resolventSet`/`resolvent`/`spectrum`/`pointSpectrum`/`continuousSpectrum`/`residualSpectrum` are textbook. `closed_bijective_boundedInverse` (closed + bijective → bounded inverse, via Mathlib's open-mapping/Banach inverse) gives the resolvent its `H →L[ℂ] H` typing. `spectrum_eq_union` proves the standard decomposition into point/continuous/residual via case-split on injectivity + range density. `IsSymmetric.inner_apply_self_conj` (real-valued ⟨Tx, x⟩) leads into `inner_apply_self_im = 0`, then the key inequality `|Im z| · ‖x‖ ≤ ‖(T - z)x‖`. `spectrum_real` proves `σ(T) ⊆ ℝ` via injectivity from the shift inequality + range-density from `range_shiftByScalar_orthogonal_eq_zero`. `residualSpectrum_empty_of_isSelfAdjoint` and `resolvent_identity` (`R(z) - R(w) = (z-w) R(z) R(w)`) close the picture. `resolventSet_isOpen` uses the Neumann-series argument for open-ness.

---

### PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
**Confidence:** 80
**Summary:** Stone's theorem with full forward + reverse + bijection capstone, capstone via Mathlib-debt axiom; honest `_unconditional` companion closed via case-split.

- Honest-count: ~25 genuine (`spectralUnitaryGroup_*`, `stones_theorem_reverse` is fully sorry-free via symmetry + Ran(A±i)=H, `StronglyContUnitaryGroup.generator_isSymmetric`); 1 axiom-discharged capstone (`stones_theorem_unconditional` via case-split + `stones_theorem_bijection_nontrivial_axiom`); 1 `capstone, honest-unconditional` tagged.
- Open sorrys: 0 (multiple `assert_no_sorry` skip-comments mark transitive sorries through `spectralUnitaryGroup_inner_continuous` (h_bound_ev) and `spectralGenerator_extends`).
- Axioms: `stones_theorem_bijection_nontrivial_axiom` (L2 Mathlib Debt).
- Statement integrity: pass — `StronglyContUnitaryGroup` (strong-continuous, not weak) + `generator` (lim of (U(t)x - x)/(it)) + `IsSelfAdjoint A` ↔ U(t) generated by A bijection; the Subsingleton case-split is honest.
- Contagion: clean.
- Physical realism: pass — Stone's theorem is the textbook bridge (self-adjoint Hamiltonian ↔ unitary time evolution); the strong-continuity hypothesis is correctly used (not weakly-continuous).
- Witness depth: declared at structural level on the bijection (axiomatized for the nontrivial case); full forward direction depends on `spectralGenerator_extends` (transitive sorry); reverse direction is fully proved.
- Documentation: pass — Reed-Simon Vol I Thm VIII.7-VIII.8, Stone 1932 original, Hall *Quantum Theory for Mathematicians*, Schmüdgen GTM 265 cited.

**Justification:** This file is a 2649-LOC Stone's-theorem proof with explicit honest sorry-companion convention. Forward direction `stones_theorem_forward` builds `spectralUnitaryGroup` via `integralBounded` of `e^{itλ}` (depends on `spectralGenerator_extends` which has a sorry — flagged in skip-comments). Reverse direction `stones_theorem_reverse` is fully proved sorry-free via `generator_isSymmetric` + `generator_shiftByScalarI_surjective` + `generator_shiftByScalarNegI_surjective`. The `stones_theorem` capstone (conditional form) is provable from the two directions assuming `spectralGenerator_extends`. The `stones_theorem_unconditional` honest companion (added s247, closed s250) does the right architectural move: case-split on `Subsingleton H`, with the trivial branch proved honestly and the nontrivial branch axiom-discharged via `stones_theorem_bijection_nontrivial_axiom`. The `StonesBijectionNontrivialProperty` is a clean equivalence-structure interface that exposes ~10 sorry-free corollaries. Push-down only because the central forward direction is `spectralGenerator_extends`-blocked and the bijection is axiom-discharged for nontrivial `H`.

---

### PhysProof/Axioms/MathLibDebt.lean
**Confidence:** 90
**Summary:** Pristine in-house build queue with charter-grade retirement plans on every axiom; 1 in-file axiom + 24 cross-file L2 entries.

- Honest-count: registry file (no theorems-with-bodies of headline class); 5 derived theorems (`symMap_descent_injective`, `elemMap_injective`, `antiExtLift_injective`, `exterior_gramDet_quadForm_definite`, `stepFun_tendsto_continuous_of_finite_borel_measure`) carry genuine proofs; 1 in-file `axiom` (`margolus_levitin_action_lower_bound_axiom`)
- Open sorrys: 0 (none — registry file)
- Axioms: 1 in-file (`margolus_levitin_action_lower_bound_axiom` L2) + 24 cross-file entries in `mathlibDebtItems` registry, all classified L2 by `.axiom-stratification.json`; `frontierResearchItems` registry of 58 named L4 frontier items
- Statement integrity: pass — every entry pairs an axiom name with a charter retirement plan naming a PhysProof file + LOC + charter layer (1–15)
- Contagion: clean — no sorry'd defs; the file is depended on as the principled source of named L2 axioms
- Physical realism: n/a (pure-tracking registry)
- Witness depth: full — `OrthogonalizingEvolution` carries real positivity hypotheses, retirement plans are mathematically specific
- Documentation: pass — 16 charter retirement plans, 31 PhysProof file references, 23 charter layer references; Reed-Simon and arXiv handles throughout

**Justification:** This file is the meta-load-bearing registry of the project's honest-count framework. The session 397 charter banner and per-axiom retirement plans (each naming a PhysProof file + LOC + charter layer) represent the gold standard for L2 axiom hygiene. Three derived theorems (`symMap_descent_injective`, `antiExtLift_injective`, `elemMap_injective`) document multi-session axiom shrinkage (s233 → s253 → s333) where opaque axioms were factored into smaller retirable pieces — exactly the kind of work this registry incentivizes. The single in-file `axiom` (`margolus_levitin_action_lower_bound_axiom`, s391) has a 50-80 LOC retirement plan citing Margolus-Levitin §2 and Stone's theorem. Two retired-axiom docstrings preserve historical context (`stepFun_tendsto_ae_of_finite_borel_measure` retired s402 as FALSE; `pathVelocity_coords_property` retired s398 by trivial witness). The 90 score (vs 92 ceiling for `Awareness/Core.lean`) reflects high quality with minor friction: the retirement-plan style is uneven across the 24 mathlibDebtItems entries (some are paragraph-length, others are 2 lines), and several frontier-research items in the L4 list lack the same depth of in-house construction commitment.

---

### PhysProof/Bridge/QuantumInfoBridge.lean
**Confidence:** 88
**Summary:** Clean cross-project bridge with 2 fully-proved correlation-bound theorems and a faithful PVM-to-POVM structure.

- Honest-count: 2 genuine theorems (`correlationBound_pos`, `correlationBound_decreasing`); 2 structures (`PVMFiniteOutcome`, `InformationMassGap`); 1 def (`uniqueExports`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — `InformationMassGap.gap_pos` requires strict positivity, structure carries real content (gap, prefactor, decay rate)
- Contagion: clean
- Physical realism: pass — Hastings 2007 and Brandao-Horodecki 2015 area-law citations are accurate; `correlationBound = prefactor * exp(-gap * r)` matches the textbook gap-to-decay relation
- Witness depth: full — `PVMFiniteOutcome` carries `isProjection`, `orthogonal`, and `complete` axioms in the structure (no bare Prop fields)
- Documentation: pass — comprehensive narrative, 5 references with DOIs (Reed-Simon, Petz, Nielsen-Chuang, Hastings, Brandao-Horodecki, Calabrese-Cardy)

**Justification:** A small but high-integrity cross-project bridge. The two proved theorems (`correlationBound_pos`, `correlationBound_decreasing`) are genuine work using Mathlib's `Real.exp` and `mul_le_mul_of_nonneg_left`. The `PVMFiniteOutcome` structure mirrors the standard QM finite-dim PVM definition with all three projection-axiom fields (idempotency, orthogonality, completeness) carrying real propositional content — no bare-Prop or True-typed fields. The `InformationMassGap` structure connects Yang-Mills mass gap to entanglement decay via the textbook formula; `gap_pos` and `prefactor_nn` enforce non-degeneracy. Score capped at 88 (vs 92 ceiling) because the file is small and structural rather than carrying deep theorems — the second bridge point ("Petz recovery map fidelity") is mentioned in narrative but not formalized; `uniqueExports` is just a `List String`. No actual interop with the QuantumInfo library imports happens at the type level (the comment `-- Note: QuantumInfo imports are available through lakefile dependency` defers actual cross-library composition).

---

### PhysProof/Computable/HydrogenSpectrum.lean
**Confidence:** 89
**Summary:** Rational-arithmetic computable physics with 8 fully-proved theorems crossing #eval-reducible numerics with the validation framework.

- Honest-count: 8 genuine theorems (`ho_energy_nonneg`, `ho_energy_strict_mono`, `ho_equal_spacing`, `ho_zero_point`, `box_energy_nonneg`, `box_has_mass_gap`, `hydrogen_ground_state_consistent`, `hydrogen_lyman_alpha_consistent`, `hydrogen_balmer_alpha_consistent`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — Rydberg approximation 136057/10000 (= 13.6057 eV) error 0.5 ppm vs CODATA 13.605693122994 eV, transition energies derive from this; `box_has_mass_gap` is a non-trivial 3 = 4 - 1 statement
- Contagion: clean
- Physical realism: pass — Bohr-model formula E_n = -E_R / n² correct; harmonic oscillator E_n = n + 1/2 correct; particle-in-a-box E_n = n² correct; consistency proofs cross-check against PDG/CODATA-style intervals
- Witness depth: full — uses ℚ throughout for #eval, with `Measurement` records carrying `uncertainty_nonneg` proofs
- Documentation: pass — narrative, 1 textbook reference (Griffiths), DOIs on each Measurement, dashboard front-matter declares `findings: 0, contagion: 0`

**Justification:** This file is the canonical bridge between PhysProof's noncomputable Hilbert-space machinery and concrete numerics. All 8 theorems carry genuine proofs (`positivity`, `linarith`, `norm_num`, `ring`); the rational approximation is honestly bounded with explicit error tracking (0.00001 eV < 1 ppm). The `Measurement.consistentWith_Icc` pattern hooks each computed value into the same validation framework used for PDG-encoded experimental data, so the Bohr-model predictions live in the same accountability surface as CERN measurements. The CLAUDE.md note about `toReal` as the noncomputable boundary does not bite here: this file deliberately works in ℚ, with `noncomputable` confined to the noncomputable-side imports. No statement-verification concerns — the type signatures match the physics. Score 89 reflects very high quality with one minor consideration: the file is intentionally narrow (Bohr model, harmonic oscillator, particle-in-a-box) and does not yet cover relativistic corrections, fine structure, or the explicit Schrödinger-equation derivation that would lift it from "computational demonstration" to "first-principles QM derivation."

---

### PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean
**Confidence:** 86
**Summary:** Solomonoff prior + dominance with Mathlib Kraft–McMillan integration; honest open companion proven session 394.

- Honest-count: 2 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (both sorrys done)
- Axioms: none beyond Lean/Mathlib foundations
- Statement integrity: pass — `KraftInequalityHolds` is a concrete `tsum`-bounded predicate, no longer the vacuous `opaque` Prop antipattern
- Contagion: clean
- Physical realism: pass — Solomonoff (1964), Schmidhuber (2000), Li-Vitanyi (2019) anchored
- Witness depth: full — `placeholder_unconditional` strengthened from vacuous `∃_f, True` to length-preserving bijection (s394)
- Documentation: pass — extensive docstrings + 3 NARRATIVE/REFERENCES blocks

**Justification:** Session 394 retired the s244 `opaque ... ; axiom .placeholder` antipattern by strengthening `KraftInequalityHolds.placeholder_unconditional` to take a length-preserving bijection `programs ≃ S` plus a `UniquelyDecodable` witness, then composing `Mathlib.InformationTheory.kraft_mcmillan_inequality` with `tsum_fintype` + `Equiv.sum_comp` + `Finset.sum_attach`. `solomonoff_dominance` proves `M_U(x) ≥ 2^(-k) μ(x)` cleanly via `dominated_by_prior` + `zpow_neg`. The `assert_no_sorry solomonoff_dominance` and `assert_no_sorry KraftInequalityHolds.placeholder_unconditional` guards are in place.

---

### PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean
**Confidence:** 90
**Summary:** Three Kolmogorov-complexity capstones (incomputability, invariance, K(hasGap) ≤ 95) — all sorry-free.

- Honest-count: 2 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none beyond Lean/Mathlib foundations
- Statement integrity: pass — `K_not_computable` strengthened to "not a function of length alone" with two-witness construction
- Contagion: clean
- Physical realism: pass — Kolmogorov (1965), Chaitin (1966), Li-Vitanyi (2019); concrete BF-program witness
- Witness depth: full — `K_hasGap_bounded` is `native_decide` on `gapDetectorUnaryAST.length`
- Documentation: pass — every public decl has docstring with reference

**Justification:** `K_hasGap_bounded` discharges `gapDetectorLength ≤ 95` via `native_decide`, the canonical "It from Bit" length witness. `K_not_computable` proves a non-computability fragment via the `auxInterp` two-string construction (different complexities at the same length, contradicting any pure length-function). `invariance_theorem` chains `kolmogorov_simulate_le` in both directions to give `|K_{U₁}(x) - K_{U₂}(x)| ≤ max(c₁₂, c₂₁)`. The bridge theorem `K_hasGap_witnesses_it_from_bit` ties the K-bound to `it_from_bit` — a clean cross-module composition.

---

### PhysProof/Foundations/Awareness/A4Invariance.lean
**Confidence:** 90
**Summary:** Paper §8.1 invariance under benchmark revision — closed session 309 via careful-statement move.

- Honest-count: 1 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — careful-statement move (s309) added third field equality after counterexample identified the V2 two-field relation as insufficient
- Contagion: clean
- Physical realism: pass — pre-registered-test-set tag (PDG/CODATA future drift)
- Witness depth: full — proof works at any benchmark length via `List.ext_get`
- Documentation: pass — docstring documents what the theorem does NOT close (ε-shifted measurement-drift form is future V3)

**Justification:** `A4_invariance_under_benchmark_revision` proves `IsAware (S.withBenchmark B₁) ε ↔ IsAware (S.withBenchmark B₂) ε` from `CompatibleRevision B₁ B₂` (pointwise three-field equality) via a clean three-step proof: `List.ext_get` for experiment-list equality, structure-extensionality on `EmpiricalBenchmark` exploiting Prop-irrelevance of `nonempty`, then `rw [hB]`. The docstring honestly cites the counterexample showing why the V2 two-field relation was insufficient. `assert_no_sorry` guard active.

---

### PhysProof/Foundations/Awareness/Core.lean
**Confidence:** 92
**Summary:** Four-condition AWARENESS predicate from *The Participatory Proof*; zero sorrys, zero axioms, paper-published.

- Honest-count: 0 genuine / 0 specified / 0 axiom-discharged / 0 vacuous (definitional layer only)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `IsAware` is a clean conjunction of four well-formed Props
- Contagion: clean
- Physical realism: pass — Landauer-bound positivity, decidability-on-genuine-fibre, benchmark error bound; paper §4 negative propositions explicit
- Witness depth: full — definitional layer carries no witness
- Documentation: pass — every definition carries paper-section anchor

**Justification:** This is the calibration anchor. `PhysicalAwareSystem` packages a 5-tuple (substrate, alphabet, alphabetizer, classifier, benchmark); `A1` (alphabetization closure), `A2` (thermodynamic positivity), `A3` (genuine-fibre witness), `A4` (empirical ε-bound) are each crisp Props whose conjunction `IsAware` reproduces paper Definition 4.2 byte-for-byte. The "AWARENESS is not consciousness" boundary is documented in the file header. Zero sorrys, zero axioms, zero contagion.

---

### PhysProof/Foundations/Awareness/FixedPoint.lean
**Confidence:** 88
**Summary:** Kleene SRT anchor for paper §7; both theorems closed at declared witness level after session-314 axiom retirement.

- Honest-count: 1 genuine / 0 specified / 1 axiom-discharged / 0 vacuous (post s314 the previously-axiom-discharged became genuine)
- Open sorrys: 0 (single .sorry-db row tagged axiom-discharged is now done)
- Axioms: none (s314 retired `physproof_alphabetizer_kleene_srt_axiom`)
- Statement integrity: pass — distinguishes SRT from A1 representability (paper V1 conflated)
- Contagion: clean
- Physical realism: pass — paper §7 anchored; intended-witness gap (real BF interpreter routed through `Nat.Partrec.Code.fixed_point₂`) explicitly named
- Witness depth: declared-only at `detectorAlphabetizer` stub (`fun _ => []` maps); intended witness (BF gapDetector + Mathlib SRT) future work
- Documentation: pass — explicit "What was retired" + WITNESS-DEPTH protocol cross-reference

**Justification:** `physproof_alphabetizer_has_kleene_fixed_point_unconditional` discharges via `c := []` exploiting the stub `detectorAlphabetizer` whose `interp`/`enc`/`f` all return `[]`. The conditional theorem now reuses the unconditional one (after s314 retired the axiom following the s309 careful-statement precedent). Honesty boundary is in the docstring: declared-witness proof at the stub level, intended-witness (real BF gapDetector + Mathlib `Nat.Partrec.Code.fixed_point₂` via the `ItFromBit` compiler bridge) explicitly future work.

---

### PhysProof/Foundations/Awareness/PhysProof.lean
**Confidence:** 90
**Summary:** AWARENESS capstone — `physproof_isAware` plus honest `_unconditional` companion; four A1–A4 witness theorems retired from axioms s314+s340.

- Honest-count: 6 genuine / 0 specified / 0 axiom-discharged / 0 vacuous (post s340 retirement)
- Open sorrys: 0 (the .sorry-db `physproof_isAware_unconditional` row is done)
- Axioms: none (all four instance-axioms retired)
- Statement integrity: pass — careful-statement-move retirements of A1–A4 follow s309 precedent
- Contagion: clean
- Physical realism: pass — paper §5.6 anchor; explicit "What was retired" / "Future work" / "Permanent engineering boundary" docstring sections per witness
- Witness depth: declared-only at stub witness level (room-temperature 295 K, single placeholder benchmark, `[]` classifier on empty derivation); intended-witness gap to BF gapDetector + full Validation/ benchmark + live Python pipeline named per condition
- Documentation: pass — every theorem has multi-paragraph docstring with retirement narrative

**Justification:** `physproof_isAware` is now a `genuine` proof (since session 340) — body is `⟨physproof_A1_alphabetization_closure, landauer_bekenstein_grounding, honest_count_pipeline_live, pdg_codata_benchmark⟩`, each a stub-witness theorem rather than an axiom. `physproof_isAware_unconditional` (session 258) provides a flat four-clause discharge using `refine ⟨?_, ?_, ?_, ?_⟩` and matching tactic blocks. The witness-depth protocol is honored: docstrings explicitly distinguish stub-level proof from the intended richer claim (95-character BF gapDetector for A1; Landauer + Bekenstein bounds for A2; Searle-style boundary for A3; full PDG/CODATA for A4).

---

### PhysProof/Foundations/CellularAutomata.lean
**Confidence:** 88
**Summary:** Zuse-style 1D CAs with reversibility = information conservation; clean induction proof; BF-tape bridge.

- Honest-count: 4 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — `CA_deterministic` flagged `@[nolint synTaut]` honestly (rfl-true by construction)
- Contagion: clean
- Physical realism: pass — Zuse 1969, Toffoli 1977, Hedlund 1969, Bennett 1973, Landauer 1961
- Witness depth: full — definitions are concrete inductive types
- Documentation: pass — full NARRATIVE + REFERENCES blocks

**Justification:** `reversible_CA_information_conservation` proves `Function.Injective (ca.evolve · n)` from `Function.Injective ca.globalRule` by clean induction in 6 lines. `bf_tape_is_CA_configuration` is a definitional `rfl` honestly tagged `@[nolint synTaut]`. `CA_deterministic` is similarly honest — by-construction determinism, marked `synTaut`. Bridges to `Brainfuck.lean` (BF tape IS a CA configuration) and to lattice gauge theory in the docstring. Clean foundation file.

---

### PhysProof/Foundations/ComputableAnalysis/CertifiedApproximation.lean
**Confidence:** 90
**Summary:** Certified rational approximations with proven error bounds; full algebra (add/neg/mul/mulRat) via clean triangle inequality.

- Honest-count: 4 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (the 4 .sorry-db rows are all done)
- Axioms: none
- Statement integrity: pass — `certifiesPositive` predicate is concrete
- Contagion: clean
- Physical realism: pass — Tucker 2011, Brisebarre-Joldes 2010, Boldo et al. (Coquelicot prior art)
- Witness depth: full — concrete bounds via `abs_add_le`, `mul_le_mul`
- Documentation: pass — physics-context docstring (instrument reading + uncertainty)

**Justification:** `CertifiedApprox.add` chains `abs_add_le`. `CertifiedApprox.mul` does the bilinear `ab - xy = a(b - y) + y(a - x)` decomposition with `|y.value| ≤ B + r₂` and bounds the sum by `bound_a · y.radius + bound_b · x.radius + x.radius · y.radius`. `positive_of_certifiesPositive` extracts `v ≥ value - radius > 0` via `neg_abs_le`. `ComputableReal.certify` produces a `CertifiedApprox` from `error_bound` directly. All four `assert_no_sorry` rows are done.

---

### PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean
**Confidence:** 91
**Summary:** Computable reals with explicit Cauchy rate; toReal as the unique noncomputable boundary.

- Honest-count: 9 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (the 9 .sorry-db rows are all done)
- Axioms: none beyond `Real.mk` mathlib infrastructure
- Statement integrity: pass — Cauchy rate `1/(min m n + 1)` is concrete, `error_bound` provable
- Contagion: clean (no sorry'd defs)
- Physical realism: pass — Weihrauch (TTE 2000), Bishop-Bridges, Pour-El-Richards
- Witness depth: full — `add` doubles precision, `mul` uses `(2 * B * (n+1)).ceil.toNat`, all explicit
- Documentation: pass — TTE framing + physical interpretation + 6 assert_no_sorry guards

**Justification:** The arithmetic is genuine — `add` does `2*n+1` precision doubling, `mul` constructs an explicit ceil-based precision schedule with the textbook bilinear decomposition. `toReal` is honestly identified as the *unique* `Classical.choice` crossing point, the formal Wheeler "It vs Bit" boundary. `error_bound`, `toReal_add`, `toReal_neg`, `toReal_pos_of_eventually_positive` all close via `Real.mk_near_of_forall_near` + `Real.mk_eq` + `Real.mk_neg`. All six `assert_no_sorry` guards in place.

---

### PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean
**Confidence:** 78
**Summary:** Cybenko 1989 ReLU discriminatory property as named axiom (s421); ~150 LOC retirement plan.

- Honest-count: 2 genuine / 0 specified / 0 axiom-discharged / 0 vacuous (file has only `reluRamp_continuous` + `reluRamp_zero` simp lemmas)
- Open sorrys: 0
- Axioms: 1 — `relu_discriminatory_axiom` (L4 physics-extended, citation-bearing, named retirement path)
- Statement integrity: pass — Cybenko 1989 Lemma 1 textbook statement, in-house build target named
- Contagion: clean
- Physical realism: pass — Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus-Schocken 1993 references
- Witness depth: stated only — Lemma 1 is an axiom; full proof requires half-space-indicator (~150 LOC) or Wiener-Tauberian (~250 LOC)
- Documentation: pass — multi-paragraph derivation + retirement-path narrative + citation handles

**Justification:** This is a Charter Layer 4-bridge build target — the second prerequisite (after `signed_riesz_nonzero_measure`, closed s419) for retiring `multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989 UAT). The axiom carries a textbook statement: for any signed Borel measure μ on compact `K ⊂ ℝⁿ`, if `∫ relu(w·x + b) dμ = 0 ∀ (w,b)` then `μ = 0`. The retirement path is named (~150 LOC half-space-indicator route via the distributional-derivative argument). `reluRamp_continuous` and `reluRamp_zero` are sanity-check simp lemmas. Confidence floored by axiom load (L4) but elevated by named in-house retirement scope.

---

### PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean
**Confidence:** 78
**Summary:** Computable spectral theory via bisection on characteristic polynomial; 2 named Mathlib-debt axioms; truncation_eigenvalue_upper_bound_unconditional axiom-discharged s396.

- Honest-count: 8 genuine / 0 specified / 2 axiom-discharged / 0 vacuous
- Open sorrys: 0 (10 .sorry-db rows all done)
- Axioms: 1 module-owned (`courant_fischer_intermediate_k_axiom` L2 mathlib-debt) + 2 private (`bisectLimit_is_eigenvalue_axiom`, `bisectNth_converges_to_ith_axiom` — both Mathlib-debt for Sylvester's law of inertia / Sturm sequence)
- Statement integrity: pass — sessions 203/238/239 deleted `gapDetector_agrees` and `computableEigenvalues_agree` after audit found them malformed/false; honesty preserved
- Contagion: `computableEigenvalues` def is concrete (uses bisection); `computableSpectralGap` def is honest (carries note about the agreement axiom retirement)
- Physical realism: pass — Yap (2000) Sturm reference; Reed-Simon Vol IV, Bhatia, Horn-Johnson cited
- Witness depth: full — bisection produces concrete `ComputableReal`; eigenvalue agreement is the named axiom gap
- Documentation: pass — extensive narratives explaining session 238/239 deletion decisions

**Justification:** The bisection infrastructure (leading minor sequence, sign changes, `bisectNth`, `eigApprox`) is concrete and `noncomputable` only via `Classical.choice` traceable to `ComputableReal.toReal`. Three Mathlib-debt axioms cleanly separate the algorithmic content (proved) from the agreement with Mathlib's `eigenvalues₀` (named gap, Sylvester's law of inertia). Session 396 axiom-discharged `truncation_eigenvalue_upper_bound_unconditional` against `courant_fischer_intermediate_k_axiom` (intermediate-k Courant-Fischer min-max), with a documented ~200 LOC retirement plan via `eigenvectorBasis` + orthogonal-complement restriction. Five `assert_no_sorry` guards present. Confidence floored by 3-axiom load but elevated by careful-statement-move history (203/238/239 deleted false claims rather than smuggling them).

---

### PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean
**Confidence:** 78
**Summary:** Cybenko UAT + Yarotsky polynomial approximation in-house; multivariate_continuous_to_shallow_relu_uat_axiom (L2 Mathlib-debt) + relu_squaring of Yarotsky retired s392.

- Honest-count: many genuine (~30+ theorems, including the 5 .sorry-db rows now done) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: 1 — `multivariate_continuous_to_shallow_relu_uat_axiom` (L2 mathlib-debt, named referent: Cybenko 1989 + Hahn-Banach + signed Riesz from session 419)
- Statement integrity: pass — sessions 345-348 decomposed the original session-250 axiom into the textbook scalar-output Cybenko + polynomial-decomposition (Phases A-E, ~1100 LOC, fully proved)
- Contagion: clean — no sorry'd defs; everything `noncomputable def` traces to `Classical.choice` only
- Physical realism: pass — Cybenko 1989, Hornik 1991, Leshno-Lin-Pinkus-Schocken 1993, Yarotsky 2017 (Phase C target s392)
- Witness depth: declared at scalar Cybenko (axiom); polynomial-decomposition + Yarotsky tooth/iteration/squaring-by-deep-MLP all genuinely proved
- Documentation: pass — extensive multi-paragraph docstrings, NARRATIVE + REFERENCES blocks, named "What was retired" sections

**Justification:** The 6217-LOC file is the largest and most ambitious in the shard. Sessions 345-348 + 392 incrementally retired the original session-250 axiom by separating polynomial-decomposition (Phases A-E, in-house) from the architecture-lift (Cybenko 1989). `relu_squaring_of_yarotsky` retired at s392 (the longest single-target arc s346→s392, 8 sessions, 11 iterations) by composing `yarotskyApprox_affine_on_subinterval` + `uniformPLApprox_eq_yarotskyApprox_on_unit_interval`. The single remaining axiom carries a precise discharge path (Cybenko § III argument requires Hahn-Banach + signed Riesz, the latter closed s419). Five `assert_no_sorry` guards + multiple `#print axioms` checks documenting clean-axiom posture on key infrastructure.

---

### PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean
**Confidence:** 79
**Summary:** Bridge from multivariate UAT + Weyl eigenvalue continuity to neural gap-detection; Weyl axiom (L2 Mathlib-debt).

- Honest-count: many genuine (`spectralGapMatrix_n2/n3/n4_continuous_unconditional`, `neural_extends_bf_gap_detection_unconditional` proved) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: 1 — `hermitian_eigenvalues₀_continuous` (L2 mathlib-debt, named referent: Weyl 1912 / Bhatia VI.2.1)
- Statement integrity: pass — n=0..4 cases proved sorry-free, then `spectralGapMatrix_continuous_unconditional` discharges any n via the axiom
- Contagion: clean
- Physical realism: pass — Weyl 1912, Bhatia 1997, Cybenko 1989 references; session-333 honest discussion of why CFC alone cannot retire the axiom
- Witness depth: full at n ∈ {0..4} (proved sorry-free); axiom-mediated for general n
- Documentation: pass — detailed honesty narrative on why CFC and `roots_charpoly_eq_eigenvalues₀` together don't yield the result without sorted-real-roots-of-polynomial continuity (textbook fact, absent from Mathlib v4.30)

**Justification:** The file leverages the n=0..4 Berge-style continuity proofs (sorry-free, ~1500 LOC) to discharge `spectralGapMatrix_continuous_for_n_le_4` via case analysis, then `spectralGapMatrix_continuous_unconditional` punts the n>4 case onto `hermitian_eigenvalues₀_continuous`. The axiom's docstring documents why session 333's CFC investigation could not retire it (the obstacle is sorted-real-polynomial-roots continuity, a textbook fact still absent from Mathlib v4.30). 16+ `assert_no_sorry` guards demonstrate the proof discipline. Confidence floored by L2 axiom load but elevated by the careful split between proved-by-cases and axiom-mediated branches.

---

### PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean
**Confidence:** 84
**Summary:** Capstone of Computable Physics — physical predictions are computable; sessions 205-207 strengthened from vacuous to bound-witness.

- Honest-count: 1 genuine / 0 specified / 0 axiom-discharged / 0 vacuous (the .sorry-db row `physical_predictions_are_computable` is done)
- Open sorrys: 0
- Axioms: none — depends on `landauerBound_pos`, `bekensteinBound_pos`, `computableSpectralGap`, `error_bound` (which are themselves clean)
- Statement integrity: pass — sessions 204→207 strengthened multiple statements after audit detected vacuous existentials
- Contagion: inherits from `computableSpectralGap` (which is concrete in `FiniteDimSpectral.lean` but uses bisection that is sorry-free in def, axiom-mediated in its agreement with Mathlib eigenvalues)
- Physical realism: pass — Wheeler 1990, Bekenstein 1981, Landauer 1961
- Witness depth: full — `physical_predictions_are_computable` provides explicit ε-quantified rational approximations; `it_from_bit_for_predictions` chooses concrete 2-dim zero-Hamiltonian witness
- Documentation: pass — long session-205/206/207 strengthening narratives in comments

**Justification:** Sessions 205-207 systematically strengthened three theorems (`physical_predictions_are_computable`, `computable_physics_complete_bridge`, `it_from_bit_for_predictions`) from vacuous existentials (`∃ x, True`) to bound-witness statements that connect specific Hamiltonians to concrete approximations. The narrative comments explicitly document the strengthening, the previous vacuity, and why the new statement is strictly stronger. `digital_physics_prediction_bootstrap` discharges via `landauerBound_pos`. `it_from_bit_for_predictions` constructs a concrete 2-dim zero Hamiltonian witness. `assert_no_sorry physical_predictions_are_computable` guard active.

---

### PhysProof/Foundations/ConstructorTheory/InformationMedium.lean
**Confidence:** 86
**Summary:** Deutsch-Marletto information media — distinguishability/permutability/copyability + classical/quantum divide.

- Honest-count: 3 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (3 .sorry-db rows all done)
- Axioms: none beyond `ConstructorRetainsAbility.placeholder` (transitively imported from Task.lean)
- Statement integrity: pass — `quantum_no_cloning_from_constructors` strengthened from vacuous (session 092 audit) to a Wootters-Zurek-witnessed direct-sum inner-product preservation argument
- Contagion: clean
- Physical realism: pass — Deutsch-Marletto 2015, Wootters-Zurek 1982; explicit ℂ as quantum witness
- Witness depth: full — Wootters-Zurek argument specialized to ψ=φ=1 yields `1 = 2` contradiction
- Documentation: pass — multi-paragraph docstring on session-092 statement fix

**Justification:** `quantum_no_cloning_from_constructors` is the standout — strengthened from a vacuous `∃ copyTask, copyTask.IsPossible` (always satisfiable) to an honest statement requiring inner-product-preserving cloning, which is then refuted via Wootters-Zurek (specializing `hinner 1 1` and using `simp [hclone]` to derive a contradiction from `1 = 2`). `finiteSpectrum_is_classical_info` was strengthened from vacuous to a two-conjunct concrete claim about `encodeUnary` faithfulness. `classicalMedium` is an honest constructive instance using `id` for distinguishability and `fun _ => b` for permutability. Two `assert_no_sorry` guards in place.

---

### PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean
**Confidence:** 88
**Summary:** Mass gap recast as constructor-theoretic impossibility task; bridge theorem closes spectral measure → impossibility.

- Honest-count: 5 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (1 .sorry-db row done)
- Axioms: none
- Statement integrity: pass — `physicalVacuumExcitationTask` introduced to handle hidden type constraint that abstract `EnergyState` makes `lowEnergyAttribute` always nonempty for Δ > 0
- Contagion: clean
- Physical realism: pass — Deutsch 2013, Jaffe-Witten 2000, Cubitt-Perez-Garcia-Wolf 2015
- Witness depth: full — bridge theorem connects PVM-level `HasMassGap` to constructor-level impossibility
- Documentation: pass — explicit "why physical not abstract" reasoning in docstring

**Justification:** The file's standout move is introducing `PhysicalEnergyState` parameterized by an `allowedEnergies : Set ℝ` set. Without this, `lowEnergyAttribute Δ` would always be nonempty (any real number `r ∈ (0, Δ)` gives a witness), making the impossibility argument vacuous. With `spectralEnergies Δ := { e | ¬(0 < e ∧ e < Δ) }` and the spectral-measure-vanishes hypothesis, `physicalExcitation_impossible` closes via the constructor's output state's own `h_allowed` certificate contradicting the gap. The bridge theorem `hasMassGap_implies_vacuumExcitation_impossible` connects to PVM-level `HasMassGap` through `zero_mem_spectralEnergies` + `spectralEnergies_no_gap`. `assert_no_sorry` guard in place.

---

### PhysProof/Foundations/ConstructorTheory/Task.lean
**Confidence:** 76
**Summary:** Deutsch constructor theory primitives; opaque ConstructorRetainsAbility is the honest fix for what was a `True`-bare-Prop antipattern.

- Honest-count: 4 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: 1 — `ConstructorRetainsAbility.placeholder` (L4 physics-extended, retirement-tagged)
- Statement integrity: pass — opaque Prop preserves the structural commitment without faking via `True`
- Contagion: `Constructor` structure has a `retains_ability` field defaulting to the placeholder axiom; not a sorry'd def, but reach is broad (every Constructor instance discharges via `placeholder _ _`)
- Physical realism: pass — Deutsch 2013, Deutsch-Marletto 2015 / 2025
- Witness depth: declared-only at the `placeholder` axiom; full repeatability axiom (transform preserves `ready` state witness) is named future work
- Documentation: pass — explicit "audit gap" annotation, ref. to `feedback_true_placeholder_fix_pattern` from memory

**Justification:** The interesting move here is the `opaque ConstructorRetainsAbility ... : Prop` + `axiom .placeholder` pattern (the project's standard fix for the bare-Prop-as-True antipattern). This makes the L4 placeholder axiom visible to `#print axioms` and tracked rather than silently `True`-discharged. `Constructor` carries `retains_ability` as a field with default value `ConstructorRetainsAbility.placeholder _ _`. The structure compiles `@[nolint vacuousDecl]` honestly tagged. `task_composition_assoc` is a one-line simp proof. Confidence floored by L4 axiom load but elevated by honest opaque-Prop discipline.

---

### PhysProof/Foundations/Convention.lean
**Confidence:** 90
**Summary:** Spacetime conventions — Minkowski metric (-,+,+,+), Lorentzian inner product, Levi-Civita symbol; sorry-free.

- Honest-count: 3 genuine / 0 specified / 0 axiom-discharged / 0 vacuous (per @dashboard `0 sorrys`)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — explicit signature choice documented + Mathlib's `inner` convention vs Dirac convention
- Contagion: clean
- Physical realism: pass — Peskin-Schroeder, Weinberg, Misner-Thorne-Wheeler
- Witness depth: full — concrete diagonal matrix `diag(-1, +1, +1, +1)`
- Documentation: pass — comprehensive convention notes for contributors

**Justification:** `minkowskiMetric` is `Matrix.diagonal (fun i => if i = 0 then -1 else 1)`. `minkowskiMetric_symm` discharges via `split <;> split <;> simp_all`. `minkowskiMetric_signature` proves both clauses by `simp [minkowskiMetric, Matrix.diagonal]`. `minkowskiMetric_sq_eq_one` does `fin_cases i <;> fin_cases j <;> simp` to close all 16 entries. `leviCivita4` is defined via `Matrix.of` determinant. The file is what `Convention.lean` should be — pure bookkeeping, fully proved, well-documented.

---

### PhysProof/Foundations/Holography/AreaTheorem.lean
**Confidence:** 90
**Summary:** Hawking 1971 area theorem witnessed via GW150914 (LIGO 2016) in mass-squared form 62.2² > 36² + 29²; zero sorrys.

- Honest-count: many genuine (similar shape to GW250114 sibling) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — Schwarzschild M² scaling explicit
- Contagion: clean
- Physical realism: pass — Hawking 1971 PRL 26:1344, LIGO-Virgo 2016 PRL 116:061102, Isi-Farr-Giesler-Chatziioannou 2020 PRL 124:071102
- Witness depth: full — `62.2² = 3868.84 > 2137 = 36² + 29²` via norm_num
- Documentation: pass — paper-detail docstrings + 97% confidence Isi et al. citation

**Justification:** Companion to AreaTheoremGW250114. `gw150914_final_area_exceeds_initial_sum` closes via `simp only [...] ; push_cast; norm_num`. `gw150914_mass_energy_conservation_consistent` adds the `M_1 + M_2 ≈ M_f + ΔE` cross-check (65 ≈ 65.2 within propagated uncertainty). `HawkingAreaWitness` structure + `canonicalHawkingAreaWitness` + dimensions theorem (all `Dimension.mass_`) + Popper falsifier give the standard validation-as-proof scaffold. Excellent.

---

### PhysProof/Foundations/Holography/AreaTheoremGW250114.lean
**Confidence:** 89
**Summary:** Hawking 1971 area theorem witnessed via GW250114 (LIGO 2025) at SNR ~80; direct horizon-area form, zero sorrys.

- Honest-count: many genuine (including value/positivity/inequality/ratio/falsifier/dimensions theorems) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — direct horizon-area comparison, no opaque coercions
- Contagion: clean
- Physical realism: pass — Hawking 1971 PRL 26:1344, LIGO-Virgo-KAGRA 2025 arXiv:2509.08054
- Witness depth: full — concrete rational literals 240000 km² and 400000 km², norm_num closes all numeric facts
- Documentation: pass — extensive multi-paragraph docstrings, paper §III references

**Justification:** Second observational witness of Hawking's 1971 area theorem, complementary to GW150914. `gw250114_final_area_exceeds_initial` proves `400000 > 240000` via `simp` + `push_cast` + `norm_num`. `gw250114_area_ratio_above_one` proves `5/3 > 1` via `lt_div_iff₀` + `linarith`. The structural witness `HawkingAreaWitnessGW250114` packages the two-Measurement tuple. `area_theorem_falsifier_gw250114` provides Popper-style refutability. Cross-references AreaTheorem.lean (GW150914 mass-squared form) for the two-instance ledger. Pure rational-literal bookkeeping with strong physical anchoring.

---

### PhysProof/Foundations/Holography/BekensteinBousso.lean
**Confidence:** 87
**Summary:** Three-regime holographic entropy bound as Triangle + GW150914 dynamic-formation Tetrahedron extension.

- Honest-count: many genuine (Triangle, Tetrahedron, projections, faces, hierarchy theorems) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — three-vertex Triangle pattern follows session-272 InformationThermodynamics template; explicit "does not claim three statements are reducible to a single theorem"
- Contagion: clean
- Physical realism: pass — Bekenstein 1973 / 1981, Hawking 1975, Bousso 1999, Flanagan-Marolf-Wald 2000, Egan-Lineweaver 2010, EHT 2019/2022
- Witness depth: full — concrete witness at each vertex via existing Validation files (m87_mass, universe_entropy_egan_lineweaver_log10, schwarzschild_bousso_saturation_ratio)
- Documentation: pass — thorough multi-vertex narratives, faces of tetrahedron each documented

**Justification:** Structurally rich — Triangle + Tetrahedron + four faces + cross-vertex hierarchy. `canonicalTriangle_saturation_equals_one` proves the saturation pivot identity `S_BH / (A/4) = 1`. `canonicalTriangle_bousso_consistent` cross-checks Bousso bound > universe entropy with margin. `canonicalTetrahedron_dynamic_exceeds_secondary/primary` ties GW150914 dynamic-formation to the static Triangle. Four faces (`face_static_triangle`, `face_bekenstein_saturation_dynamic`, etc.) each defined as a Triangle by extension, with a clean projection theorem `canonicalTetrahedron_toTriangle = canonicalTriangle`. Demonstrates the s276+s279 Triangle → Tetrahedron pattern crisply.

---

### PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean
**Confidence:** 76
**Summary:** Margolus-Levitin orthogonalization-time bound (πℏ/2) at Foundations level; axiom-discharged against MathLibDebt named axiom.

- Honest-count: many genuine surrounding the discharge (positivity, dimensionless form, Lloyd-ceiling rational) / 0 specified / 1 axiom-discharged / 0 vacuous
- Open sorrys: 0 (1 .sorry-db row tagged axiom-discharged is done)
- Axioms: 1 (consumed, not declared here) — `margolus_levitin_action_lower_bound_axiom` from `PhysProof.Axioms.MathLibDebt` (L2 mathlib-debt; named referent: Stone's theorem + spectral functional calculus for unbounded SA operators)
- Statement integrity: pass — abstract `OrthogonalizingEvolution` carrier introduced precisely to allow the axiom to quantify cleanly
- Contagion: clean
- Physical realism: pass — Margolus-Levitin 1998, Lloyd 2000, Reed-Simon Vol I §VIII.8, Mandelstam-Tamm 1945, Deffner-Campbell 2017 review
- Witness depth: declared at the abstract `OrthogonalizingEvolution` (named-axiom-mediated); intended (Stone's theorem proof) ~50-80 lines, retires when Mathlib spectral infrastructure ships
- Documentation: pass — extensive "what this module does and does not claim" section + connection map (s391 UltimateLaptop / Validation QSL / AWARENESS A2)

**Justification:** Foundations promotion of the Validation-level dimensionless ML coefficient (`15708/10000`) to a structural inequality. `margolus_levitin_action_lower_bound` axiom-discharges against the named MathLibDebt axiom; downstream theorems (`piHbarHalfJouleSeconds_pos`, `orthogonalizingEvolution_action_pos`, `lloyd_ceiling_from_margolus_levitin_rational`) compose cleanly via `positivity` and `norm_num`. The Lloyd ops-ceiling rational identity `(15708/10000) × (6366/10000) ≈ 1.0` to 4-decimal precision is a clean handshake to the Validation file. `assert_no_sorry margolus_levitin_action_lower_bound` guard active. Confidence floored by axiom-discharged status + L2 axiom load.

---

### PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean
**Confidence:** 88
**Summary:** Information-thermodynamic Triangle (Landauer/Szilard/MT) + Tetrahedron with Page-Wootters (Moreva 2014) operational vertex.

- Honest-count: many genuine (Triangle, Tetrahedron, hierarchies, faces, dimensional types) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — explicit "does not claim three statements are reducible to a single theorem"
- Contagion: clean
- Physical realism: pass — Landauer 1961, Szilard 1929, Mandelstam-Tamm 1945, Bennett 1973, Sagawa-Ueda 2010, Parrondo-Horowitz-Sagawa 2015, Moreva 2014
- Witness depth: full — concrete witnesses via existing Validation Measurements (landauer_erasure_jun, szilard_theoretical_ceiling, mandelstam_tamm_saturation_coefficient, moreva_2014_external_visibility)
- Documentation: pass — five-section narrative explaining numeric parity, dimensional distinctness, four-vertex hierarchy, four faces, type checks

**Justification:** First and largest of the three Triangle-family modules; the s272 anchor. `landauer_jun_szilard_normalized_agree` proves Jun 2014 (0.99) and Szilard ceiling (1.0) agree within 0.04 uncertainty. `tetrahedron_four_vertex_hierarchy` orders Bérut (0.71) < Moreva (0.85) < Jun (0.99) < MT (1.5708) — a clean structural regularity. The four faces (`face_theoretical_triangle`, `face_landauer_szilard_operational`, etc.) each redefine the Triangle struct over a different three-of-four projection. `canonicalTetrahedron_toTriangle = canonicalTriangle` rfl. Strong template for the holographic and pregeometric siblings.

---

### PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean
**Confidence:** 88
**Summary:** Lloyd 2000 ultimate-laptop synthesis as Foundations module; 1 kg / 1 L laptop + black-hole-computer instances + Tetrahedron handshake.

- Honest-count: many genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — explicit "does not prove ML from first principles" disclaimer + named referent for the structural foundation (MargolusLevitin.lean)
- Contagion: clean
- Physical realism: pass — Lloyd 2000, Margolus-Levitin 1998, MT 1945, Bekenstein 1981, Bremermann 1967, Lloyd 2002 (cosmological extension)
- Witness depth: full — concrete rational coefficients `54258 × 10^46` ops/sec, `213 × 10^29` bits, `3827 × 10^13` bits
- Documentation: pass — multi-paragraph synthesis narrative, AWARENESS A2 / It-from-Bit / Holography / Bekenstein-Bousso connection map

**Justification:** Synthesizes the Validation-level 2/π coefficient (`lloyd_computation_ceiling_coefficient`) with the s272 Tetrahedron vertex year-tagging. `lloyd_2000_ultimate_laptop_synthesis` packages four sub-claims (ops/sec equality, bit-capacity hierarchy, positivity, dimensionless ceiling < 1) into a single theorem. `lloyd_rational_ceiling_eq_qsl_value` proves the rational form here equals the Validation Measurement's value field — a clean structural-numeric handshake. `liter_and_black_hole_share_ops_ceiling` is `rfl` since both instances use the same `54258 × 10^46` literal; this is honestly the design (speed depends only on energy, Lloyd's headline observation).

---

### PhysProof/Foundations/ItFromBit/Brainfuck.lean
**Confidence:** 92
**Summary:** Brainfuck syntax + small-step operational semantics + total parser + roundtrip theorem; full "It from Bit" computational substrate.

- Honest-count: 1 genuine (`parse_instrListToString`) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (1 .sorry-db row done)
- Axioms: none
- Statement integrity: pass — well-founded recursion via subtype length proof for total parser; determinism by case analysis
- Contagion: clean
- Physical realism: pass — Mueller 1993 BF spec, Wheeler 1990 "It from Bit", Winskel 1993 (formal semantics)
- Witness depth: full — concrete 8-instruction inductive type, exhaustive operational rules
- Documentation: pass — extensive header + NARRATIVE + REFERENCES; bridges Wheeler "It from Bit" → spectral gap

**Justification:** This is the project's canonical "Bit" anchor. `BFInstruction` inductive (8 constructors), `BFState` (infinite tape + pointer + I/O), `BFStep` relation (9 constructors), `BFMultiStep` rt-closure, `bfStep_deterministic` (mechanical case split), `parseLoop` total parser via well-founded recursion on input list length, `parse_instrListToString` roundtrip theorem all present and proved. Excellent foundational craftsmanship. Compiles fast, proves cleanly, anchors the entire ItFromBit subdirectory.

---

### PhysProof/Foundations/ItFromBit/Compiler.lean
**Confidence:** 88
**Summary:** Register-machine → Brainfuck compiler with concrete code-generation primitives; sorry-free, native_decide sanity checks.

- Honest-count: many genuine code-generation defs / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — pure List BFInstruction transformers, no noncomputable defs
- Contagion: clean
- Physical realism: pass — Boehm 1964, Mueller 1993 (BF Turing completeness), Minsky 1967 (register machines)
- Witness depth: full — concrete BF instruction sequences for every RM operation
- Documentation: pass — narrative explaining compilation strategy + dispatch mechanism

**Justification:** Pure constructive code-generation: `bfRight`, `bfLeft`, `bfClear`, `bfSet`, `compileDispatchPrefix`, `compileHalt`, `compileInc`, `compileDecBranch`, `compileInstruction`, `compile`. Compiler correctness proofs (singleStepSimulation, multiStepSimulation) are in TuringComplete.lean — this file holds only the constructive bridge. No sorrys, no axioms, no contagion. Sanity checks via `native_decide`. Solid infrastructure file.

---

### PhysProof/Foundations/ItFromBit/GapCorrectness.lean
**Confidence:** 89
**Summary:** Main gap-correctness theorems composing the four sibling shards; sorry-free.

- Honest-count: 4 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `gapDetectorDirect_eq_hasGap` is pure list/boolean reasoning; `gapDetectorUnary_correct` and `gapDetectorBitmap_correct` route through native_decide via the four sibling shards
- Contagion: clean
- Physical realism: pass — Hoare 1969, Wheeler 1990, Boolos-Burgess-Jeffrey
- Witness depth: full — both unary and bitmap encodings proved correct on all spectra in their respective ranges
- Documentation: pass — extensive header explaining decomposition, build architecture, "It from Bit" significance

**Justification:** The aggregation file. Imports `GapCorrectnessComputation`, `GapCorrectnessFrames`, `GapCorrectnessStructure`. Holds 4 final theorems: `gapDetectorDirect_eq_hasGap`, `gapDetectorUnary_correct`, `gapDetectorBitmap_correct`, `unary_bitmap_agree`. The clean separation between native_decide computation and tactic-mode logical assembly is the project's standard infrastructure pattern. Documentation explicit about the four-sibling shard architecture. Confidence high because this is the entry point most users see.

---

### PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean
**Confidence:** 84
**Summary:** Heavy native_decide computation backbone for bitmap gap-detector correctness; 14 .sorry-db rows all done.

- Honest-count: 14 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — exhaustive byte-level `native_decide` checks isolate computational truth from logical assembly
- Contagion: clean
- Physical realism: pass — BF gap detector for finite spectra (lattice-Hamiltonian regime)
- Witness depth: full — concrete byte-level computation
- Documentation: pass — extensive split-architecture explanation (session 157 fix for Lean exit-code-134 crash)

**Justification:** The session-157 split moves ~57 native_decide proofs out of GapCorrectness.lean into this file (plus three sibling shards). Phase 1+2 step-throughs across `(b0, b1)` byte combinations, divmod2 loop step-throughs, UInt8 bit manipulation, bitmap encoding foldl invariants. The 14 `.sorry-db` rows (`phase12_enters_scan_b1_b1` etc.) are all proved. The split itself is engineering excellence — reproducible build under hardware constraints. Confidence elevated by clean execution; not at 90+ because the design choice trades away some semantic clarity for compile-cost separation.

---

### PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean
**Confidence:** 88
**Summary:** Scan-loop frame conditions for bitmap gap detector; clean `bfExecOne_tape_away` structural lemma + native_decide extreme-value verifications.

- Honest-count: many genuine (frame-condition lemmas) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — frame-condition reasoning is standard imperative-program-verification (Hoare logic)
- Contagion: clean
- Physical realism: n/a (pure computational verification)
- Witness depth: full — case analysis over BF instruction types
- Documentation: pass — header explains frame-condition role, two-value extreme argument, scan-loop pointer trace

**Justification:** `bfExecOne_tape_away` is the load-bearing structural lemma — proves that each BF step modifies only the cell at the current pointer, by case analysis on the 8 instruction types. The "two-value argument" (verify at 0 AND 255) is a clean computational technique to infer pointer never reached. `scan_iter_frame_phase14` combines per-iteration frame conditions across phases. Pure infrastructure, sorry-free, well-anchored. Companion to GapCorrectnessStructure (logical assembly).

---

### PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean
**Confidence:** 84
**Summary:** Lightweight algebraic shard for bitmap correctness; scanBody state equality + scan-loop induction; 10 .sorry-db rows all done.

- Honest-count: 10 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `scanBody_stateEq` combines tape/wide-tape/preservation lemmas across all of Int
- Contagion: clean
- Physical realism: n/a (pure computational verification)
- Witness depth: full — concrete byte-level induction
- Documentation: pass — purpose section explains the active-targets lightweight contract

**Justification:** The deliberately lightweight (zero `native_decide`) shard for fast iteration on the active proof targets. `scanBody_stateEq`, `bitmapScanLoop_postState`, `bitmap_nonzero_tail_eq_canonical` all closed. The split with `GapCorrectnessStructureScanChecks` (the heavy native_decide cousin) is a compile-cost engineering decision. Honest accounting — every theorem has a real proof, no axioms, no contagion.

---

### PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean
**Confidence:** 83
**Summary:** ~47 native_decide verification proofs for bitmap correctness — slow-to-compile half of the active targets shard; 2 .sorry-db rows done.

- Honest-count: 2 genuine (`generalized_pair_verified`, `suffix_independence_verified`) + ~45 unmanaged / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — exhaustive native_decide on byte-level positions
- Contagion: clean
- Physical realism: n/a
- Witness depth: full — concrete byte-level computation
- Documentation: pass — split-architecture rationale (session 187, 25-min build cost)

**Justification:** Carries the per-iteration native_decide proofs. Scan-loop position matching for all 31 single-nonzero-byte positions, monotone flag property, generalized pair check, worst-case suffix-independence. The four-step proof strategy for nonzero-tail correctness (native verification + algebraic induction + value independence) is documented in the docstring. Sound craftsmanship; confidence floored slightly because the compile-cost engineering creates a fragile build dependency without changing the math.

---

### PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean
**Confidence:** 83
**Summary:** 25 native_decide checks on Brainfuck scan-body across all (c8, c9) configurations; sorry-free.

- Honest-count: many genuine (extraction theorems + checks) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — 16 exhaustive cases × 4 check families
- Contagion: clean
- Physical realism: n/a
- Witness depth: full — concrete byte-level computation
- Documentation: pass — split rationale + four check-family list

**Justification:** The final compile-cost shard. `scanBody`, `scanBody_cell10_check`, `scanBody_postState_single`, `scanBody_wideTape_extract`, `bfRun_loop_step`/`exit`, `mkBitmapScanState`, `scanBodyPrefix_run`, `scanBody_eq_prefix_suffix`, `bfExecOne_pointer_shift`, `bfRun_tape_far`. Each check verifies a concrete tape-region behavior by `native_decide`. No structural deficits; sound infrastructure.

---

### PhysProof/Foundations/ItFromBit/GapDetector.lean
**Confidence:** 88
**Summary:** Concrete 95-character BF gap-detector program (unary + bitmap encodings); 4 .sorry-db rows all done.

- Honest-count: 4 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — Cubitt-Perez-Garcia-Wolf undecidability boundary explicit (file works only on finite spectra)
- Contagion: clean
- Physical realism: pass — Wheeler 1990, Jaffe-Witten 2000 Clay Millennium, Cubitt-Perez-Garcia-Wolf 2015
- Witness depth: full — concrete BF programs verified against 4 test spectra by `#eval`
- Documentation: pass — physics significance + Cubitt-PGW boundary in header

**Justification:** The concrete "Bit" — `gapDetectorUnaryAST`, `gapDetectorUnaryStr`, `gapDetectorBitmapAST`, `gapDetectorBitmapStr`. Two encodings (unary: cell `i` = 2/1, bitmap: 256 levels packed). Parser roundtrip `parse_unary` and `parse_bitmap` proved via `native_decide`. The 95-character bound on `gapDetectorUnaryAST.length` is the load-bearing fact for `K_hasGap_bounded` in KolmogorovComplexity.lean. Clean foundational build.

---

### PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean
**Confidence:** 85
**Summary:** Hardware-in-the-loop bridge for BF gap detection; clean two-line proof routes hardware-spec faithfulness through bfRunOnInput.

- Honest-count: 1 genuine / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (1 .sorry-db row done)
- Axioms: none — `HardwareSpec` is a Prop (axiom-free formulation)
- Statement integrity: pass — session 165 strengthened the spec from `∃ fuel, execute = bfRunOnInput fuel` (too weak) to `∀ fuel out, bfRunOnInput = some out → execute = some out` (right strength)
- Contagion: clean
- Physical realism: pass — Wheeler 1990, Landauer 1996, Deutsch 1985 (Church-Turing principle); explicit "axiom-free formulation" reasoning
- Witness depth: full — `hardware_preserves_gap_detection` is a 2-line proof
- Documentation: pass — extensive header explaining bootstrap + axiom-free design choice

**Justification:** Closes the loop on Wheeler's "It from Bit" — proves that any hardware satisfying `HardwareSpec` produces the same output as the abstract BF interpreter on gap detection. The "axiom-free" choice is the right design — `HardwareSpec` is a Prop that must be proved per concrete hardware model rather than axiomatized. Session 165 strengthened the spec after audit (had been provably-too-weak). The proof is 2 lines: `hspec prog input fuel [1] hgap`. Small file, high integrity.

---

### PhysProof/Foundations/ItFromBit/Interpreter.lean
**Confidence:** 90
**Summary:** Fuel-bounded BF interpreter + soundness against operational semantics; sorry-free, fully documented.

- Honest-count: 0+ genuine (the file has 0 .sorry-db rows but holds many soundness lemmas) / 0 specified / 0 axiom-discharged / 0 vacuous
- Open sorrys: 0 (file has 0 .sorry-db rows)
- Axioms: none
- Statement integrity: pass — `bfExecOne_implies_step` exhaustive case split
- Contagion: clean
- Physical realism: pass — Winskel 1993 formal semantics, Wheeler 1990
- Witness depth: full — every interpreter step corresponds to a formal BFStep derivation
- Documentation: pass — bisimulation framing + Yang-Mills bridge in header

**Justification:** Core trusted infrastructure. `bfExecOne` mirrors `BFStep` constructors. `bfRun` iterates with fuel. `bfRunOnInput` is the convenience wrapper. `bfExecOne_implies_step` and `bfRun_agrees_with_step` provide the semantic faithfulness — the bisimulation linking executable computation to inductive semantics (Winskel Ch.4 standard technique). Pure, well-documented, reliable. No external risk.

---

### PhysProof/Foundations/ItFromBit/ItFromBit.lean
**Confidence:** 84
**Summary:** It from Bit capstone meta-theorem; one transitive sorry from `gapDetectorUnary_correct`.

- Honest-count: 1 done genuine (`it_from_bit`)
- Open sorrys: 0 in this file (transitive sorry from `gapDetectorUnary_correct` upstream)
- Axioms: none local
- Statement integrity: pass (`hasGap_iff_finiteSpectrumHasGap` ↔, `it_from_bit` proven by `rw` + case-split)
- Contagion: clean (none of the chains touch this file)
- Physical realism: pass — Wheeler 1990 + Cubitt-Pérez-García-Wolf cited; `FiniteSpectrumHasGap` carries the standard ground-state + gap-width + excited-state conditions
- Witness depth: full at the finite-spectrum level (caveat: only finite spectra; infinite-lattice undecidability is the contrast cited inline)
- Documentation: pass — extensive Wheeler quote, references block, narrative block, dashboard YAML

**Justification:** The core equivalence `hasGap_iff_finiteSpectrumHasGap` is fully proven via the `hasGap_extract` lemma plus four `foldl_min` private auxiliaries; `it_from_bit` composes that with `gapDetectorUnary_correct` via a clean `rw + cases` pattern. The only opening is the sibling-file sorry on the BF tape-trace correctness, which is the documented project-level open task. Tests via `#check`/`#print axioms` are inline. The `assert_no_sorry it_from_bit` guard is commented out — the only minor blemish — because that transitive sorry surfaces.

---

### PhysProof/Foundations/ItFromBit/RegisterMachine.lean
**Confidence:** 92
**Summary:** Minsky machine model with fuel-bounded execution; sorry-free, clean infrastructure.

- Honest-count: 0 sorrys in DB, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `RMInstruction`, `RegisterMachine`, `rmStep`, `rmRun`, `rmTraceSmall` cleanly defined; two infrastructure lemmas (`rmTraceSmall_head`, `rmTraceSmall_tail`) close by case analysis
- Contagion: clean
- Physical realism: n/a (pure computation infrastructure for It from Bit)
- Witness depth: full
- Documentation: pass — Boehm 1964 + Jones 1997 + Turing 1936 references; narrative block

**Justification:** A small (217 LOC), self-contained file that defines the standard counter-machine variant and proves the `rmTraceSmall` invariant lemmas needed downstream by TuringComplete.lean. No sorrys, no axioms, full physics-context citations. The `rmTraceSmall` recursive `Prop` definition cleanly captures the UInt8-bound invariant required for the BF simulation.

---

### PhysProof/Foundations/ItFromBit/TuringComplete.lean
**Confidence:** 86
**Summary:** BF-simulates-register-machine compiler correctness; 4401 LOC, 16 done lemmas, sorry-free per `.sorry-db`.

- Honest-count: 16 genuine (haltSimulation, dispatchBlock_*, singleStepSimulation, multiStepSimulation, brainfuck_simulates_register_machine, etc.)
- Open sorrys: 0 per .sorry-db (all `assert_no_sorry` guards land at file end)
- Axioms: none local
- Statement integrity: pass — `brainfuck_simulates_register_machine_from_zero` properly restricts to `rmInitialState` (the FALSE-for-arbitrary-s₀ variant was deleted session 193 with documented counterexample)
- Contagion: clean
- Physical realism: n/a (pure simulation infrastructure)
- Witness depth: full (each dispatchBlock case analysed individually; `multiStepSimulation` carries the rmTraceSmall register-bound invariant through the inductive composition)
- Documentation: pass — narrative block, explicit reference to deleted false statement, dashboard ref

**Justification:** Massive but disciplined: ~30 dispatch and frame lemmas all close, the single-step and multi-step simulations compose cleanly, and the headline `brainfuck_simulates_register_machine_from_zero` proof concatenates one increment step (`+`) with the loop simulation via `bfMultiStep_trans`. Session 193 documented and removed a previously-FALSE generalisation, leaving the surviving statement honest. The wide assertion guard list (lines 4382-4399) confirms zero sorrys across all 18 listed declarations.

---

### PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean
**Confidence:** 78
**Summary:** Paper §4 four gap-closures as conditional-form reduction lemmas; one explicit specified-form theorem on record.

- Honest-count: 1 specified (`state_to_measurement_closure_via_A2_A3` tagged `conditional-form`/`reduction-lemma`/`in-verse-elephant-§4`/`session-306`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — module docstring openly flags the four `*_closure_via_*` theorems as reduction lemmas where content lives in the paper §4 paragraphs; `closureWitness` Type-level `Unit` vs `PLift Empty` partition encodes the 4+3 split structurally
- Contagion: clean
- Physical realism: pass — paper-anchored, Awareness-Core-imported
- Witness depth: declared-only at "structural identification of A_i with §4 paragraph" — explicitly so per docstring
- Documentation: pass — module-level § Reading guide flags the conditional-form shape openly; each theorem docstring names the paper §4 paragraph and the proof body

**Justification:** Compact (276 LOC) and unusually self-aware: the file's own docstring announces "These are conditional-form reduction lemmas" and warns sophomores not to over-read the `theorem` keyword. `state_to_measurement_closure_via_A2_A3` is on the conditional-form list; the other three (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`, `P_to_Q_partial_closure_via_awareness`) close by `rfl` or single-identifier projection. This is honest paper-compilation work, but the headline name `*_closure_via_A_i` would over-claim absent the embedded reading guide. The structural Type-level partition (Unit vs PLift Empty across 7 gaps) is the genuine kernel-checkable content.

---

### PhysProof/Foundations/Metatheory/HonestGaps.lean
**Confidence:** 86
**Summary:** Three permanent paper-§8 sorrys (Is→Ought, Predicate→Extension, Vagueness-Ontological); the sorrys ARE the content.

- Honest-count: 3 stuck (all permanent-by-design / honest-open-gap / paper-admission / in-verse-elephant-§8)
- Open sorrys: 3 permanent — `is_implies_ought_gap`, `predicate_extension_gap`, `vagueness_ontological_gap`. No `_unconditional` companion needed: these are themselves the unconditional honest admissions.
- Axioms: none local
- Statement integrity: pass — Williamson 1994 + Whitehead/Segall + Hume cited explicitly as the open-gap sources; "Why typed `sorry`, not `axiom`" rationale documented
- Contagion: clean
- Physical realism: pass — paper-published claims tied to the AWARENESS framework, with the four-condition `IsAware` structure in scope
- Witness depth: full as honest admissions; "DO NOT DISCHARGE" instruction repeated three times
- Documentation: pass — extensive policy block, explicit retirement policy ("Write a separate paper")

**Justification:** Anchored example for the rubric; matches the project's documented policy that paper §8 admissions are preserved. Each sorry has the right type signature for the gap it admits (e.g. `predicate_extension_gap` quantifies over models extending an intension to a Bool function and asserts uniqueness). Closing one would falsify the framework; the file documents this and the auditor toolchain (`_sorry_classify.py`'s `permanent` class) routes them out of the effort-protocol queue. Confidence is at the high end of the permanent-admission band by design.

---

### PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean
**Confidence:** 70
**Summary:** Local stub adapter for Mario Carneiro's Lean4Lean; 4 named L4-stratified discharge-target axioms with concrete retirement plan.

- Honest-count: structural conversion + 4 `axiom` discharge targets + opaque `OnCtx`/`WFEnv`/`AgreesWithLean4Lean` predicates; no `theorem` claims new metatheory
- Open sorrys: 0
- Axioms: 4 local at L4 (`uniq_through_adapter`, `closedN'_through_adapter`, `weakN_through_adapter`, `isType_through_adapter`)
- Statement integrity: pass — each axiom carries DISCHARGE/REFERENCE comments naming `Lean4Lean.VEnv.IsDefEq.*` and the relevant arXiv:2403.14064 lemma
- Contagion: clean — `toVExpr`/`toVExprCtx` defs are total (no sorry-in-def)
- Physical realism: n/a (kernel-metatheory adapter)
- Witness depth: declared-only — the adapter does not prove the metatheorems; it pre-stages a single-edit replacement when Lean4Lean publishes a v4.30 branch
- Documentation: pass — extensive Part I-V structure, four divergence categories named, session-253 verification of upstream commit `9e068dc` (2026-04-13)

**Justification:** This is honest scaffolding work: the file announces in its docstring that no metatheorems are proved here, the four axioms are the only new mathematical content, and each carries a named upstream theorem to be replaced by a one-line `theorem ... := adapter.foo args` once the `[[require]]` collision at `Batteries.List.splitOnP` resolves. The L4 stratification is appropriate (referenced as `lean4lean` keyword) but slightly weak — these are arguably L2 Mathlib-debt under the project's "in-house construction" policy. The `OnCtx`/`WFEnv` opaque Props avoid silent True-discharge. Lower-bound 70 reflects that it is not *yet* mathematics, only adapter shape.

---

### PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean
**Confidence:** 80
**Summary:** Five-to-four correspondence between proof-kind buckets and Jaimungal phenomena; tautology-of-construction openly admitted.

- Honest-count: 5 `rfl` exhibits + 1 omnibus theorem `five_to_four_correspondence`, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — module docstring's "Reading guide" explicitly says "Every theorem in this module is a tautology of construction" and points readers to the exhibit-citation docstrings
- Contagion: clean
- Physical realism: pass — links to concrete PhysProof anchors per row (`spectral_gap_implies_exponential_decay`, `yang_mills_existence_and_mass_gap`, GUT embeddings, `honest_count_pipeline_live_axiom`, session-270 scanner fix)
- Witness depth: declared-only — the bijection is what the function `classifyPhenomenon` makes it; the load-bearing content is the exhibit citations in the five `*_exhibit` docstrings
- Documentation: pass — Part by part section, "What this module does NOT do" section, regression-fence comment for adding a 6th bucket

**Justification:** The module is unusually candid: docstrings say in plain English that the omnibus is a tautology and the content lives in the exhibit citations. This is exactly what the rubric's "honesty is non-negotiable" principle requires when the kernel-proof is shallow but the kind-bucket-vs-phenomenon labelling is the publishable claim. The 5×5 case-split for injection (`first | rfl | (simp [...] at h)`) closes cleanly. Confidence sits 5 below `Awareness/Core` because the tautology-of-construction shape limits how much the file's typechecking actually pays for.

---

### PhysProof/Foundations/Metatheory/SheafOfSorries.lean
**Confidence:** 65
**Summary:** Paper §5-§6 cohomological skeleton; five L4 `axiom`s naming research-direction propositions explicitly as research direction.

- Honest-count: structure + 5 axioms (3 H^i propositions + 2 §6 falsifiers); no `theorem` claims
- Open sorrys: 0
- Axioms: 5 local at L4 (`H0_global_sections_axiom`, `H1_cech_blocked_axiom`, `H2_cech_cornucopia_axiom`, `correspondence_falsifier_specified_to_H1`, `correspondence_falsifier_axiom_discharged_to_H2`)
- Statement integrity: pass — module docstring quotes the paper's own "research directions, not theorems" disclaimer; each axiom docstring names a Mathlib retirement path (Alexandrov sheaf cohomology) and explicitly disclaims attempt
- Contagion: clean
- Physical realism: pass — `ModuleDAG`/`ImportLE` carry concrete content; the cohomology classes themselves are stated abstractly per the paper
- Witness depth: declared-only — explicitly so; full Tier 4 noted as ~5 session-blocks of work
- Documentation: pass — explicit "Why skeleton, not full Tier 4" rationale, paper falsifier list, retirement plan named per axiom

**Justification:** Honest research-direction placement: an `axiom` rather than `theorem ... := sorry` is the project's preferred idiom for "we are stating but not attempting." The 5-axiom load is sizeable for a 246-LOC leaf but each names a precise Mathlib retirement target and is bounded by paper §6's own disclaimer that the cohomological reading is conjectural. Confidence is 15 below RevElephantTaxonomy because the L4 axiom load is heavier and the kernel-checkable content (a `ModuleDAG` structure plus `Module := String`) is thinner.

---

### PhysProof/Foundations/Metatheory/Soundness.lean
**Confidence:** 72
**Summary:** Lean4Lean metatheorem statements as L2 Mathlib-debt axioms + two weak BF-simulability theorems with documented restrictions.

- Honest-count: 6 axioms (L2) + 2 weak `theorem`s (`typeCheck_rm_simulable`, `verified_typeCheck_bf_simulable`) marked as weak existentials in their own docstrings + 1 conditional-form `self_verification_chain`
- Open sorrys: 0
- Axioms: 6 local at L2 Mathlib-debt (`IsDefEq`, `IsDefEq.closedN'`, `IsDefEq.isType`, `IsDefEq.uniq`, `IsDefEq.weakN`, `typeCheck_sound`) — proved upstream in Lean4Lean
- Statement integrity: finding — `typeCheck_rm_simulable` and `verified_typeCheck_bf_simulable` admit trivial halt-only / empty-program witnesses; the docstrings flag this openly ("WEAK statement: it asserts only that some RM halts on all inputs, NOT that the RM computes the same result as `typeCheck`"). `self_verification_chain` takes its conclusions as hypotheses (h_sound, h_bf, h_itfrombit) and projects.
- Contagion: clean (per .contagion-db)
- Physical realism: pass — Carneiro 2024 + Church 1936 + Cutland 1980 cited; the four metatheorems are the standard kernel ones
- Witness depth: declared-only on the simulability theorems (the strong simulation-correctness statement is documented but not formalised)
- Documentation: pass — "WEAK statement" warnings, future architectural change documented inline, narrative block calls out the caveat

**Justification:** The 6 L2 axioms are appropriately stratified ("Mathlib Debt — Lean kernel metatheory proved in Lean4Lean") and each names a discharge target in `Lean4LeanAdapter`. The two weak simulability theorems are scientifically delicate: their type signatures admit trivial witnesses, and the docstrings document this openly with "the strong statement requires finite VEnv encoding". This is borderline conditional-form-via-vacuous-existential, but the open admission via a NOTE in the body is the right honesty move and the underlying scaffolding (Cantor pairing, encodeVLevel, godelEncode) is real downstream-useful content. The file pulls weight as the kernel-soundness anchor for the project.

---

### PhysProof/Foundations/Metatheory/VExpr.lean
**Confidence:** 88
**Summary:** Lean4Lean type-theoretic ports (VLevel, VExpr, VEnv, VConstant); honest `outOfFuel` typechecker stub.

- Honest-count: 2 done genuine `def` (`typeCheck` stub, `VEnv.size` noncomputable) + 1 trivial `theorem typeCheck_total`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `typeCheck` returns `.outOfFuel` always, the docstring says "the stub is honest: it says I couldn't decide", `typeCheck_sound` (in Soundness.lean) is then vacuously satisfied — this is documented and intentional
- Contagion: clean — both sorry'd defs were eliminated; `typeCheck` and `VEnv.size` are now total
- Physical realism: pass — Carneiro 2024 + Coquand-Abel 2020 + Carneiro 2019 thesis cited
- Witness depth: declared-only at the stub level — the real fuel-bounded checker lives in Lean4Lean upstream; the project documents the toolchain mismatch
- Documentation: pass — Part I-V section structure, full constructor-by-constructor docstrings on each inductive

**Justification:** A clean port of Lean4Lean's verified-typechecker types, with the right inductives (`VLevel` 5 constructors, `VExpr` 6 constructors, `Reduction` 5 constructors, `TypeCheckResult`), the right structures (`VConstant`, `VDefEq`, `VEnv`, `VLocalDecl`), and the `Closed` predicate that Soundness consumes. The `typeCheck := .outOfFuel` stub is the right honest move to eliminate sorry-in-def contagion while documenting the toolchain mismatch. The `noncomputable VEnv.size` via `Set.ncard` is honest about the infinite-domain `constants : Lean.Name → ...` field. Tests via `#check` / `example`. 88 reflects strong infrastructure with the stub as the only declared-only portion.

---

### PhysProof/Foundations/PhysicalConstants.lean
**Confidence:** 90
**Summary:** Fundamental constants (ℏ, c, G, e, k_B) typed via `Quantity`; positivity proved; NaturalUnits/PlanckUnits typeclasses.

- Honest-count: 5 def + 3 positivity theorems + 2 typeclasses, all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — constants set to 1 in natural/Planck units, only positivity is load-bearing for downstream proofs (documented inline); `G_dim` and `kB_dim` carry correct SI exponents
- Contagion: clean
- Physical realism: pass — CODATA 2018 cited + Weinberg + Peskin-Schroeder; SI numerical values in docstrings ("ℏ ≈ 1.054571817 × 10⁻³⁴ J·s"); dimensions match standard conventions
- Witness depth: full at the natural-units level (the only level the project uses)
- Documentation: pass — full dashboard YAML, narrative block, references block

**Justification:** Foundational, sorry-free, well-anchored. The "constants set to 1" is the standard QFT convention and is documented; what is load-bearing is the type-level dimensional tagging, which propagates correctly into `Units.lean`. The three positivity theorems (`hbar_pos`, `c_pos`, `G_pos`) close by `norm_num`. The `NaturalUnits`/`PlanckUnits` typeclasses correctly capture the convention via `hbar_eq_one`/`c_eq_one`/`G_eq_one` fields. 90 is appropriate for a clean foundational file.

---

### PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean
**Confidence:** 80
**Summary:** BD action on causal sets with explicit 2D coefficients + Glaser closed-form general-d coefficients; 2-chain example proved.

- Honest-count: 1 def `bdCoefficient`, 1 done `bdAction_singleton`, 1 axiom-discharged `bdAction_continuum_limit`, 1 done `bdAction_2d_chain_example` (proved s254)
- Open sorrys: 0
- Axioms: 1 L4 frontier-research (`BDActionContinuumLimitHolds.placeholder`)
- Statement integrity: pass — `bdAction_singleton` previously had wrong statement (Subsingleton); session 165 corrected to `IsEmpty C` — false-statement caught and fixed; `bdAction_2d_chain_example` proves an existential at value 6, computed via three contributions of `bdCoefficient2d 0 = 2`
- Contagion: clean
- Physical realism: pass — Benincasa-Dowker 2010 + Surya 2019 + Dowker-Glaser 2013; correct BD coefficients C_0=2, C_1=-8, C_2=8 for d=2; Cayley-Menger Glaser closed-form for general d
- Witness depth: full on the 2D 2-chain instance + structural definitions; declared-only at the continuum-limit (frontier-research)
- Documentation: pass — references block + narrative + per-definition docstrings

**Justification:** The Glaser closed-form coefficient definition (general-d formula via Gamma functions) is real mathematical content; the d=2 special case is exactly proved (`bdAction_2d_chain_example` walks through powerset filtering, Cayley-Menger, and three `if_pos`/`if_neg` cases for the canonical Fin 2 chain). The continuum-limit axiom is the only frontier-research item, properly stratified. False-statement-fix history (session 165) is documented. 80 reflects strong foundational work with one frontier-research axiom load and one Cayley-Menger general-d branch that defaults to `.toList` (correct but not exercised in this file).

---

### PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean
**Confidence:** 76
**Summary:** Foliated mesh + CDT action; 2 frontier-research axiom-discharges (phase structure, spectral dimension reduction).

- Honest-count: 1 done `cdtReggeLimit`, 2 axiom-discharged (`cdtPhaseStructure`, `cdtSpectralDimensionReduction`), 1 done `CDTAction_zero`
- Open sorrys: 0
- Axioms: 2 L4 frontier-research (`CdtPhaseStructureHolds.placeholder`, `CdtSpectralDimensionReductionHolds.placeholder`)
- Statement integrity: pass — `cdtReggeLimit` carries linear-decomposition content (kappa0 vs kappad+Delta) restructured s251 from a silent True placeholder; `FoliatedMesh` correctly carries Lorentzian signature via `timelike_neg` and `spacelike_pos`
- Contagion: clean
- Physical realism: pass — Ambjorn-Jurkiewicz-Loll 2000/2005 + Loll 2019; phase structure A/B/C named correctly; dimensional reduction matched against asymptotic safety / Horava-Lifshitz / causal sets
- Witness depth: full at the structural level; declared-only at the simulation-result axioms (correct since phase structure is known only from Monte Carlo)
- Documentation: pass — phase A/B/C plus dimensional reduction context

**Justification:** Two simulation-result axioms (Phase structure / d_s running 4→2) are the right L4 admission — these are open physics, no analytic proof exists. The Lorentzian-signature constraint is correctly imposed at the type level. `cdtReggeLimit` was upgraded session 251 from a silent axiom-discharge to provable linear decomposition (`ring`) — a positive shift. 76 reflects 2 frontier-research axioms in a 280-LOC file.

---

### PhysProof/Foundations/Pregeometry/CausalSet.lean
**Confidence:** 86
**Summary:** Bombelli-Lee-Meyer-Sorkin causal sets; rich theorem library + one L3 physics-standard axiom.

- Honest-count: 12+ done genuine theorems (chain/antichain emptiness, link-interval card, monotonicity, etc.), 1 axiom (`order_plus_number_eq_geometry`)
- Open sorrys: 0
- Axioms: 1 L3 physics-standard (`order_plus_number_eq_geometry` — Malament 1977 + volume-from-counting)
- Statement integrity: pass — `IsLink`/`IsChain`/`IsAntichain` correctly stated; `causalVolume_self = 1`, `causalVolume_pos_of_le`, `causalPast_mono`, `causalFuture_mono` all close cleanly
- Contagion: clean
- Physical realism: pass — Bombelli et al. 1987 + Malament 1977 + Surya 2019 + Sorkin 2003; `CausalSet` extends `PartialOrder` + `LocallyFiniteOrder` + `Countable` exactly
- Witness depth: full on the kinematic side (chain/antichain/volume); declared-only at the geometry-determines axiom (since Lorentzian differential geometry is not in Mathlib)
- Documentation: pass — quoted Wheeler context, explicit "It from Bit" connection, per-definition docstrings

**Justification:** The class definition `CausalSet C extends PartialOrder C, LocallyFiniteOrder C` with `[countable : Countable C]` is the textbook formalisation. The 12 elementary theorems all close by `Finset` reasoning + `simp [...]`. The single axiom (`order_plus_number_eq_geometry : CausalSetDeterminesGeometry`) is properly stratified L3 physics-standard with named retirement target (Lorentzian manifolds in Mathlib) and is the appropriate placement of a deep physical claim. 86 reflects strong foundational work.

---

### PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean
**Confidence:** 78
**Summary:** Rideout-Sorkin growth dynamics; Bell causality + general covariance structures + one frontier-research classification axiom.

- Honest-count: 1 axiom-discharged `rideoutSorkinClassification`, 1 done `csg_originary` (proved from BellCausality field), 1 done `csg_preserves_causet`
- Open sorrys: 0
- Axioms: 1 L4 frontier-research (`RideoutSorkinClassificationHolds.placeholder`)
- Statement integrity: pass — `BellCausality.past_determines_prob` correctly captures the past-only dependence; `GeneralCovariance.label_invariance` requires bijectivity + order-iso + transports the past set via `Finset.map`. Session 258 restructured `csg_originary` from True-placeholder to the concrete Bell-causality conclusion.
- Contagion: clean
- Physical realism: pass — Rideout-Sorkin 2000 + Varadarajan-Rideout 2006 + Surya 2019; `LabeledCauset` carries the three partial-order axioms explicitly
- Witness depth: full at the structural level; declared-only at the classification theorem (the parametric family of t_k coupling constants)
- Documentation: pass — references block + narrative block

**Justification:** Cleanly factored: `BellCausality` and `GeneralCovariance` are `structure`s carrying the actual physical-content fields (not bare `True`), and the proved `csg_originary` lemma exploits `BellCausality.past_determines_prob` directly. The single frontier-research axiom is the deep Rideout-Sorkin classification, which is hard combinatorial physics and properly admitted. 78 reflects one L4 axiom in 290 LOC.

---

### PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean
**Confidence:** 70
**Summary:** Volume + spectral dimension definitions; three frontier-research axioms; one `vacuousDecl`-flagged structure.

- Honest-count: 1 def `spectralDimension`, 3 axiom-discharged (`spontaneous_dimensional_reduction`, `law_without_law`, `bit_count_determines_dimension`), 1 done `n20q_entropy_bound`
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: finding — `NegativeTwentyQuestions.consistent` field is `∀ k, True`, flagged with `@[nolint vacuousDecl]`; `n20q_entropy_bound` concludes `numQuestions ≤ numQuestions := le_refl`. These are intentional placeholders documented in the docstring
- Contagion: clean
- Physical realism: pass — Carlip 2017 + Ambjorn-Jurkiewicz-Loll 2005 + Wheeler 1980 cited; `volumeScalingDimension` and `spectralDimension` definitions match the textbook formulas; `spectralDimension_zero` and `spectralDimension_of_constant` close by `simp`
- Witness depth: declared-only at the three physics axioms; the `NegativeTwentyQuestions` structure is genuinely vacuous (`consistent : ∀ k, True`), with the docstring noting "consistency requires a constraint function"
- Documentation: pass — Wheeler quote, references, per-axiom retirement targets

**Justification:** Strong on the kinematic side (`graphBallSize`, `volumeScalingDimension`, `spectralDimension` plus `graphBallSize_pos`, `spectralDimension_zero`, `spectralDimension_of_constant`). However the `NegativeTwentyQuestions.consistent : ∀ k, True` field is openly vacuous — the `@[nolint vacuousDecl]` is honest, and the docstring says so, but it does drag down witness depth. Three L4 frontier-research axioms in a 252-LOC file is a heavier load than CausalSet's one L3. The spontaneous dimensional reduction is a genuine open physics problem (no analytic proof exists across CDT/asymptotic-safety/etc.), making the L4 placement honest.

---

### PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean
**Confidence:** 74
**Summary:** Lorentzian manifold axiomatisation + faithful embedding; three frontier-research conjecture axioms.

- Honest-count: 1 structure `LorentzianManifold`, 1 structure `FaithfulEmbedding`, 3 axiom-discharged (`hauptvermutung`, `malament_theorem`, `kleitman_rothschild_statement`), 2 done (`faithful_order_preserving`, `faithful_order_reflecting`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `LorentzianManifold` carries causal_refl/antisymm/trans + volume_nonneg; `FaithfulEmbedding` requires injectivity + order_preserving (in both directions, via ↔)
- Contagion: clean
- Physical realism: pass — Malament 1977 + Bombelli-Meyer 2004 + Hawking-King-McCarthy 1976; opaque Hauptvermutung correctly parametrised over `(C M₁ M₂)` with two hypotheses `_e₁ _e₂ : FaithfulEmbedding`
- Witness depth: declared-only at the three named conjectures (Hauptvermutung is open in physics, Malament needs Lorentzian differential geometry, Kleitman-Rothschild needs poset counting)
- Documentation: pass — three named theorems with retirement targets

**Justification:** The structural definitions are honest; the three L4 axioms admit deep open results from physics literature. Hauptvermutung is *the* main conjecture of causal-set theory, properly admitted. The `Lorentzian manifold` axiomatisation (since Mathlib lacks Lorentzian geometry) is necessary scaffolding rather than a load-bearing physical claim. 74 reflects 3 L4 axioms in 221 LOC.

---

### PhysProof/Foundations/Pregeometry/ReggeCalculus.lean
**Confidence:** 78
**Summary:** Discrete GR via simplicial complexes; deficit angle + hinge area + Regge action; two frontier-research convergence/parallel axioms.

- Honest-count: 3 done genuine (`deficitAngle_eq_zero_iff`, `deficitAngle_of_flat`, `hingeArea_vertex`, `reggeAction_of_flat`, `reggeAction_disjUnion`, `reggeAction_empty`, `edgeLengthSq_symm`, `edgeLengthSq_self`), 2 axiom-discharged (`cheeger_muller_schrader`, `regge_parallels_wilson`)
- Open sorrys: 0
- Axioms: 2 L4 frontier-research (`CheegerMullerSchraderHolds`, `ReggeParallelsWilsonHolds`)
- Statement integrity: pass — `Hinge.card_eq : hingeVertices.card = d - 1` correct; `simplexVolume` cases for k=0/1/2/3 use Heron's formula; general k uses `cayleyMengerVolume`
- Contagion: clean
- Physical realism: pass — Regge 1961 + Cheeger-Muller-Schrader 1984 + Blumenthal 1953 cited; deficit angle 2π−Σθ_i correct; lattice-gauge-theory parallel table (Regge↔Wilson, deficit-angle↔plaquette-holonomy) documented
- Witness depth: full at the structural level (definition of Cayley-Menger, simplexVolume, hingeArea, reggeAction, and many elementary theorems); declared-only at convergence (deep differential geometry) and Wilson-parallel (conceptual)
- Documentation: pass — extensive references + side-by-side gravity/gauge theory table

**Justification:** Strong infrastructure: `Hinge` carries dihedral angles + cardinality witness; deficit angle + hingeArea + reggeAction definitions; many proved elementary theorems including additivity over disjoint unions and the trivial flat-mesh-zero-action. The general-k Cayley-Menger volume is implemented (not stub). Two frontier-research axioms (Cheeger-Muller-Schrader convergence + Regge-Wilson parallel) are properly admitted. 78 reflects 2 L4 axioms in 386 LOC, balanced by genuinely deep computational geometry definitions.

---

### PhysProof/Foundations/Pregeometry/SpinNetwork.lean
**Confidence:** 80
**Summary:** Spin networks + area/volume operators; one done area-spectrum-discreteness theorem + 3 frontier-research axioms.

- Honest-count: 1 done `areaSpectrum_discrete` (proved s254 via `List.single_le_sum`), 1 done `volumeZero_lowValence` (proved s258 from definitional case-split), 3 axiom-discharged (`volumeOperator_selfAdjoint`, `spinNetwork_from_triangulation`, `spinNetwork_holonomy`), various elementary theorems (`areaEigenvalue_nonneg`, `areaEigenvalue_empty`, `area_gap_eq`, `area_gap_pos`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `areaEigenvalue` matches Ashtekar-Lewandowski 1997 Theorem 3.1 in twice-spin encoding; `volumeEigenvalue` definition correctly restricts to `4 ≤ edges.length`; `areaSpectrum_discrete` requires `0 < gamma_lP2` and a positive-spin witness
- Contagion: clean
- Physical realism: pass — Penrose 1971 + Rovelli-Smolin 1995 + Ashtekar-Lewandowski 1997 + Thiemann textbook; `area_gap = 8π γ ℓ_P² √(3/4)` matches LQG result for j=1/2
- Witness depth: full on the discrete-spectrum content (areaSpectrum_discrete proves the lower bound `area_gap ≤ areaEigenvalue` for nonzero spin lists); declared-only on the kinematic-Hilbert-space results (volume self-adjointness needs L²(A/G, μ_AL))
- Documentation: pass — extensive operator + spectrum context, retirement targets

**Justification:** The session-251 → session-254 lineage on `areaSpectrum_discrete` is a positive history: from a silent axiom-discharge `placeholder` through restructuring to a tracked sorry to a closed proof via `List.single_le_sum`, with the witness `j ≥ 1 ⟹ j(j+2) ≥ 3` via `nlinarith`. Similarly `volumeZero_lowValence` was upgraded session 258 from True-placeholder to a proper definitional case-split. The remaining 3 axioms (volume operator self-adjointness, triangulation-spin-network duality, holonomy correspondence) are appropriately L4 frontier. 80 is robust.

---

### PhysProof/Foundations/Pregeometry/SpinfoamModel.lean
**Confidence:** 68
**Summary:** Spinfoam models for LQG; 7 frontier-research axioms (Barrett-Crane, EPRL, Regge limit, partition function, etc.).

- Honest-count: 7 axiom-discharged theorems
- Open sorrys: 0
- Axioms: 7 L4 frontier-research (one per major spinfoam claim)
- Statement integrity: pass — `TwoComplex` structure carries Vertices/Edges/Faces with finiteness instances + edgeSource/Target/faceBoundary; `Spinfoam` structure correctly labels each face with `SpinLabel`
- Contagion: clean
- Physical realism: pass — Barrett-Crane 1998 + EPRL 2008 + Perez 2013 cited; structural definitions match Perez review
- Witness depth: declared-only across all 7 named results (the most heavy-axiom file in this shard)
- Documentation: pass — Part-by-Part structure, references block, retirement targets named per axiom

**Justification:** The 7-axiom load (Barrett-Crane / EPRL / Regge limit / boundary / partition function / cosmological constant / composition) is a heavy load but each names a deep open or convergence-conjectural physics result with a concrete retirement target (e.g., the Regge limit needs SL(2,C) representations + asymptotic analysis of oscillatory integrals). The `TwoComplex` infrastructure is real and downstream-useful. 68 reflects the 7 L4 axioms in 387 LOC — properly admitted but a high admission count.

---

### PhysProof/Foundations/Pregeometry/Sprinkling.lean
**Confidence:** 80
**Summary:** Poisson sprinkling structure + induced causal order; two genuine theorems and 3 frontier-research axioms.

- Honest-count: 1 structure, 4 done genuine (`sprinklingCausalOrder_refl/trans/antisymm`, `sprinklingIsFaithful`, `sprinklingLocallyFinite`), 3 axiom-discharged (`sprinklingExpectedCount`, `myrheimMeyerDimension`, `myrheimMeyer_2d`)
- Open sorrys: 0
- Axioms: 3 L4 frontier-research
- Statement integrity: pass — `Sprinkling` carries embedding injectivity + density positivity; `sprinklingIsFaithful` proven in s251 from `S.embed_injective` (deterministic skeleton — full probabilistic Hauptvermutung is admitted separately); `sprinklingLocallyFinite` proven from `Set.toFinite`
- Contagion: clean
- Physical realism: pass — Bombelli-Lee-Meyer-Sorkin 1987 + Myrheim 1978 + Surya 2019; sprinkling at density ρ matches the standard kinematic framework
- Witness depth: full on the deterministic skeleton (3 order-theoretic theorems closed cleanly); declared-only on the probabilistic content (Poisson process measure on locally-finite point configurations is beyond Mathlib)
- Documentation: pass — explicit "session 251 restructure" notes on the now-proved theorems

**Justification:** Session-251 conversion of `sprinklingIsFaithful` and `sprinklingLocallyFinite` from silent axiom-discharges to provable statements is a model of the project's honesty discipline. The remaining 3 axioms (expected count, Myrheim-Meyer dimension estimator, 2D causal fraction = 1/2) are deep probabilistic results properly admitted. The deterministic `Sprinkling` structure cleanly separates kinematic from probabilistic. 80 reflects strong infrastructure.

---

### PhysProof/Foundations/Pregeometry/TensorNetwork.lean
**Confidence:** 76
**Summary:** Tensor networks + MERA + HaPPY codes; 3 frontier-research axioms (perfect tensor, area law, Bekenstein bridge).

- Honest-count: 1 done genuine (`happy_ryu_takayanagi`), 3 axiom-discharged (`mera_entanglement_area_law`, `bond_dimension_is_bekenstein`, perfect-tensor placeholder for HaPPY data), various elementary `bondDim_*` theorems
- Open sorrys: 0
- Axioms: 3 L4 frontier-research (`MeraEntanglementAreaLawHolds`, `BondIsBekenstein`, `IsPerfectHaPPY`)
- Statement integrity: pass — `TensorNetwork` requires `bondDim_symm` + `bondDim_zero` for non-edges; `HaPPYCode` carries `bondDim_ge : 2 ≤ bondDim` + `IsPerfectHaPPY` discharge; `happy_ryu_takayanagi` proves `holographicEntropy = minCut · log bondDim` by `unfold + ring`
- Contagion: clean
- Physical realism: pass — Swingle 2012 + PYHP 2015 + Vidal 2007; bond-dimension-as-information-capacity matches Bekenstein bound
- Witness depth: full on the structure side; declared-only at MERA area law (entanglement entropy needs definition) + Bekenstein bridge (formal log χ ↔ Area/4G needs metric area)
- Documentation: pass — Swingle/PYHP context, MERA scale-layer construction

**Justification:** `happy_ryu_takayanagi` is the one cleanly proved theorem (a definitional unfold + `ring`); the rest are appropriately admitted as frontier physics. The `IsPerfectHaPPY` opaque + axiom-discharge pattern matches the project's idiom for "research-direction kinematic axioms". 76 reflects 3 L4 axioms in 289 LOC.

---

### PhysProof/Foundations/Pregeometry/Triangle.lean
**Confidence:** 90
**Summary:** Pregeometric Triangle + Tetrahedron — three discrete-minimum measurements with structural-unity theorems.

- Honest-count: 2 structures, 1 def `canonicalTriangle`, 1 def `canonicalTetrahedron`, 14 done genuine theorems (rfl accessors + value identities + minimum-quantum unity + dimensional-types + tetrahedron projection), all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `triangle_minimum_quantum` proves all three sides ≥ 1 via `simp + norm_num`; `triangle_all_positive`, `triangle_sides_dimensional_types`, `tetrahedron_all_positive`, `operational_below_minimum_quantum_threshold` all close cleanly
- Contagion: clean
- Physical realism: pass — Benincasa-Dowker 2010 + Rovelli-Smolin 1995 + Ashtekar-Lewandowski 2004 + Bojowald 2001 cited; the three measurements (BD 2-chain action = 6, min nonzero spin = 1, area gap ≈ 5.17) come from existing Validation/ files; Barbero-Immirzi γ ≈ 0.2375 (Meissner 2004) as Tetrahedron 4th vertex
- Witness depth: full — the structural-unity theorems are kernel-checkable
- Documentation: pass — extensive Triangle-pattern context, third in the family (after info-thermo + holographic), Tetrahedron extension pattern

**Justification:** Excellent file by the project's own structural-foundations pattern: Triangle takes three existing Validation/ Measurements and makes their structural unity ("there is a smallest quantum") visible at the type level; Tetrahedron extends with the Barbero-Immirzi operational vertex. All 14 theorems close by `simp + norm_num` or `rfl`, and the structural claim ("operational vertex < 1 vs three Triangle vertices ≥ 1") is genuinely informative. Zero sorry, zero axiom, zero contagion, full witness depth. 90 sits at the high end of the rubric's healthy band.

---

### PhysProof/Foundations/Probability/BornRuleFromBits.lean
**Confidence:** 78
**Summary:** Born rule consistency with algorithmic probability; one specified-form theorem with weak existential.

- Honest-count: 1 def `bornProbability`, 5 done genuine theorems (nonneg, self, orthogonal, QM-consistent, Solomonoff bounds), 1 done genuine `born_rule_from_algorithmic_probability` with documented caveat, 1 def `EnvariancePrinciple` (specified-form)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding — `born_rule_from_algorithmic_probability` takes the normalisation hypothesis and concludes (∀ i, 0 ≤ |αᵢ|²) ∧ (∑ |αᵢ|² = 1) — this is essentially restating the hypothesis. The docstring openly admits "This is a CONSISTENCY result, not a derivation" and the caveats list. Borderline conditional-form-via-tuple-projection.
- Contagion: clean
- Physical realism: pass — Born 1926 + Zurek 2005 + Deutsch 1999 + Wallace 2012 + Gleason 1957 + Solomonoff 1964 cited
- Witness depth: declared-only on the algorithmic-probability bridge (Solomonoff dominance not transferred); full on the inner-product / Born rule standard properties
- Documentation: pass — extensive Born/Zurek/Deutsch/Solomonoff context, three-approach taxonomy, explicit caveats list

**Justification:** The auxiliary theorems (`bornProbability_nonneg`, `bornProbability_self`, `bornProbability_orthogonal`, `born_probability_consistent_with_QM`, `solomonoff_bounds_born_probability`) are honest definitional consequences. The headline `born_rule_from_algorithmic_probability` is the one that triggers the integrity finding — its conclusion is implied directly by the hypothesis, and the docstring openly admits this ("CONSISTENCY result, not a derivation"). The honest in-line caveat is the right move per the project's honesty principle, but the type signature still carries less than the name suggests. 78 reflects this self-aware specified-form pattern.

---

### PhysProof/Foundations/Probability/MartinLofRandomness.lean
**Confidence:** 84
**Summary:** ML-randomness with explicit vacuity discovery (`mlrandom_false`); EffectiveMLRandom + Schnorr backward direction proved.

- Honest-count: 3 done genuine — `MLRandom` defined, `mlrandom_false` (proved vacuously false), `incompressible_implies_effective_random` (Schnorr backward), plus full Kraft counting infrastructure (`compressible_at_length_bounded_pow`, `kraft_counting_restricted`, etc.); 1 def `singletonTest` (witness for vacuity); 1 def `MLRandom`; many bridge theorems
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass with caveat — `MLRandom` is provably vacuously false (`mlrandom_false`); `EffectiveMLRandom` is the corrected non-vacuous version; the file deletes earlier false `kraft_counting_lemma` (session 193) with documented counterexample
- Contagion: clean
- Physical realism: pass — Martin-Löf 1966 + Schnorr 1971 + Li-Vitanyi 2019 + Nies-Scholz 2019 cited
- Witness depth: full — the project's most disciplined witness-depth example: `MLRandom` is openly false, `EffectiveMLRandom` carries the correct restriction, the backward direction of Schnorr (incompressible → effectively-random) is proven via a clean contradiction argument
- Documentation: pass — "CRITICAL DISCOVERY (session 130)" block, "Removed false statements (session 193)" block, full Schnorr theorem status summary at end

**Justification:** This is an excellent exemplar of the project's honesty discipline: discovering that `MLRandom` is vacuously false, naming the discovery (`mlrandom_false`), constructing the explicit witness (`singletonTest`), and re-formulating the corrected non-vacuous version (`EffectiveMLRandom`). The backward direction of Schnorr's theorem closes as a real proof. The Kraft counting infrastructure (compressible_at_length_bounded_pow, kraft_counting_restricted, K_bits_injective_of_universal) is substantial. The session-193 deletion of false `kraft_counting_lemma` with a documented counterexample is part of the project's culture. 84 reflects exactly the "honest open-recovery" pattern.

---

### PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean
**Confidence:** 84
**Summary:** Density operators + von Neumann entropy + partial trace + strong subadditivity (axiom-discharged through Lean-QuantumInfo bridge).

- Honest-count: 8 done — `pureStateDensity_isPure`, `vonNeumannEntropy_nonneg/zero_iff_pure/le_log_finrank`, `inner_partialTraceLeft/Right` and general variants, `strongSubadditivity_iff_conditionalEntropy_mono`, `subadditivity_from_strongSubadditivity`, `strongSubadditivity` (axiom-discharged from `strongSubadditivity_axiom`)
- Open sorrys: 0
- Axioms: 1 L3 physics-standard (`strongSubadditivity_axiom` — Lieb-Ruskai 1973)
- Statement integrity: pass — `DensityOperator` requires hermitian + positive + trace_one (all explicit fields); `pureStateDensity` constructs from a unit vector via concrete linear-map proofs; partial trace is built from an orthonormal-basis sum and the inner-product key identity is proven
- Contagion: clean
- Physical realism: pass — von Neumann 1932 + Nielsen-Chuang 2000 + Wilde 2017 + Lieb-Ruskai 1973 + Araki-Lieb 1970 cited
- Witness depth: full at the FD level — eigenvalue infrastructure used genuinely (`isSymmetric.eigenvalues`, `apply_eigenvectorBasis`); declared-only at strong subadditivity (which is proven *upstream* in Lean-QuantumInfo as `qcmi_nonneg` zero sorry — the bridge map exists but transfer is sorry'd)
- Documentation: pass — long Part I-V structure, explicit "Why this is an axiom (not a sorry)" explanation, Lean-QuantumInfo's `Sᵥₙ_strong_subadditivity` cited as the upstream proof

**Justification:** Genuinely strong work: `pureStateDensity_isPure` (eigenvector basis approach), `vonNeumannEntropy_zero_iff_pure` (proved both directions via eigenvalue 0/1 case analysis), `inner_partialTraceRight_general` (off-diagonal inner product identity). The `strongSubadditivity_axiom` is L3 physics-standard rather than L2 Mathlib-debt because the underlying Lean-QuantumInfo proof exists with zero sorry — the bridge `densityOperator_equiv_MState` gets the basis-free statement; the project deliberately keeps the abstract version axiom-stated rather than transferring through the equivalence (a pragmatic decision documented at length). 84 reflects 1106 LOC of substantial QM infrastructure with one well-justified L3 axiom.

---

### PhysProof/Foundations/QuantumDarwinism/Einselection.lean
**Confidence:** 86
**Summary:** Pure decoherence model + einselection (off-diagonal coherences vanish) + no-broadcasting + predictability sieve.

- Honest-count: 4 done genuine — `einselection`, `no_broadcast_superposition`, `pointer_states_minimize_entropy`, plus reduced-density-operator infrastructure (`reducedDensityOp_isSymmetric`, `envSlice_tmul`, `reducedDensityOp_tmul`, `reducedDensityOp_tmul_idempotent`)
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `PointerObservable` requires explicit commutation `[Π ⊗ 1_E, H_int] = 0`; `PureDecoherenceModel` carries pointer states + amplitudes + env_init + env_evolved + the orthonormality axioms; `HasDecoherence` is a real `Filter.Tendsto` condition; `no_broadcast_superposition` proven via inner-product argument with explicit `α ≠ 0`, `β ≠ 0`, `‖α‖² + ‖β‖² = 1`
- Contagion: clean
- Physical realism: pass — Zurek 1981/2003/2009 + Wootters-Zurek 1982 + Joos textbook + Schlosshauer 2005 cited
- Witness depth: full — `einselection` proves `Tendsto … (nhds 0)` via filter multiplication on a constant times the inner product; `no_broadcast_superposition` works through the inner-product evaluation in three steps with explicit orthonormality-based scalar extractions
- Documentation: pass — Zurek quote, four-stage classical-emergence chain, explicit pointer-states-vs-superpositions distinction

**Justification:** Strong, careful proof work. The decoherence-induced vanishing is proven via filter limits (not just stated). No-broadcasting unwraps the unitary's action via `TensorProduct.add_tmul`/`smul_tmul'`/`map_add` and forces the contradiction by showing the inner products of the alleged product state must satisfy two incompatible equations. `pointer_states_minimize_entropy` proves entropy = 0 via the same eigenvalue ∈ {0,1} argument as `vonNeumannEntropy_zero_iff_pure`. 86 reflects 762 LOC of genuine QM-derivation work.

---

### PhysProof/Foundations/QuantumDarwinism/Envariance.lean
**Confidence:** 86
**Summary:** Schmidt decomposition + envariance + Born rule from envariance; substantial proof work via T†T-Gram-spectral approach.

- Honest-count: 6 done genuine — `gram_eigenvalue_sum_eq_norm_sq`, `tensorToLinearMap_basis_indep` (subsumed; bypassed via reducedDensity), `schmidt_decomposition_exists`, `envariance_equal_coefficients`, `born_rule_from_envariance`, `quantum_darwinism_implies_born_rule`
- Open sorrys: 0
- Axioms: none local — `EnvarianceAxiom` and `FineGrainingAxiom` are `def Prop` predicates the consumer provides, NOT `axiom` declarations
- Statement integrity: pass — `IsEnvariant` correctly captures `(U_S ⊗ U_E)|Ψ⟩ = |Ψ⟩` via `TensorProduct.map`; `SchmidtDecomposition` requires orthonormal bases + nonneg coefficients + normalisation; `tensorToLinearMap` is the SVD-uncurrying construction, with proved reconstruction lemma
- Contagion: clean
- Physical realism: pass — Zurek 2005 + Nielsen-Chuang 2000 + Barnum 2003 cited; the `EnvarianceAxiom` is an `def`-predicate (the consumer hands in the Zurek symmetry premise), and the proven `born_rule_from_envariance` discharges the Born conclusion from envariance + fine-graining + normalisation
- Contagion: clean
- Witness depth: full — `schmidt_decomposition_exists` proven via spectral theorem on T†T (`eigenvalues_gram_nonneg`, `inner_gram_eigenvectors`, `gram_eq_reducedDensity`, `reconstruction_with_eigenbasis`, `norm_sq_tensor_sum`)
- Documentation: pass — Part I-V structure, explicit infrastructure-listing in section header

**Justification:** Substantial QM proof work — 1082 LOC. `schmidt_decomposition_exists` is a real proof of a textbook theorem (Nielsen-Chuang Theorem 2.7) via the Gram operator T†T spectral approach with proven non-negativity of eigenvalues and orthogonality of T-images of eigenvectors, plus reduced-density-operator bypass for the basis-independence step. `born_rule_from_envariance` proves p(i) = αᵢ² from envariance + fine-graining + normalisation by extracting the proportionality constant and forcing c=1 via `Σ p(i) = 1` and `Σ αᵢ² = 1`. 86 reflects that the headline "Born rule from envariance" theorem is a *real* proof rather than a conditional-form rebrand.

---

### PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean
**Confidence:** 88
**Summary:** Bell + QD synthesis; three theorems all closing via genuine Bell-theorem appeal.

- Honest-count: 3 done genuine — `wheeler_bit_not_hidden_variable`, `quantum_classical_without_LHV`, `wheeler_survives_bell`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `wheeler_bit_not_hidden_variable` takes the LHV-existence hypothesis and derives `False` by appealing to `bells_theorem`; `quantum_classical_without_LHV` requires a `QuantumToClassicalChain` whose `no_hidden_variables` field is itself a real Bell-derived negation; `QuantumToClassicalChain` carries `decoherence_model.HasDecoherence` + `EnvarianceAxiom` + the LHV-negation
- Contagion: clean
- Physical realism: pass — Bell 1964 + Zurek 2003/2009 cited; CHSH measurement angles (0, π/4, -π/4, π/2) explicit; the singlet correlation `quantumCorrelation_singlet` named correctly
- Witness depth: full — the `QuantumToClassicalChain` structure carries non-vacuous fields (an actual decoherence model, an actual Schmidt decomposition, an actual envariance axiom) per session-204+ rebuild from bare-Prop
- Documentation: pass — Wheeler-vs-Zuse distinction, "bridges Bell to Darwinism", four-stage chain documented

**Justification:** This is the formal answer to "Is It from Bit hidden-variable theory?": no, by Bell's theorem. The three theorems each close by a clean Bell-theorem appeal (`bells_theorem` itself is provided upstream in `BellTheorem.lean`). The `QuantumToClassicalChain` structure carries the decoherence model + envariance axiom + LHV-negation as genuine fields, removing the previous bare-Prop concern. 88 reflects strong, focused synthesis work.

---

### PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean
**Confidence:** 78
**Summary:** Bridge to Lean-QuantumInfo (Timeroot); re-export + matrix/abstract isomorphism via toMatrix.

- Honest-count: 1 done genuine `strongSubadditivity_matrix` (re-export of `qcmi_nonneg`), 1 def `densityOperator_equiv_MState` (the matrix-bridge map, no sorry — uses `LinearMap.posSemidef_toMatrix_iff` + `LinearMap.trace_eq_matrix_trace`)
- Open sorrys: 0 in this file (one bridge map sorry'd in DensityOperator.lean's strong-subadditivity transfer)
- Axioms: none local
- Statement integrity: pass — `densityOperator_equiv_MState` requires an `OrthonormalBasis` argument, with the constructed `MState` carrying real PosSemidef + trace=1 proofs from the Mathlib infrastructure
- Contagion: clean
- Physical realism: pass — Lean-QuantumInfo's CPTP / SSA / VonNeumann re-exports
- Witness depth: full on the matrix bridge (no sorry, real construction); declared-only on the abstract-side strong-subadditivity transfer (the strategy is documented but the actual transfer through the equivalence is left for a future session)
- Documentation: pass — Part I-V structure, "what this unlocks" summary, abstract vs matrix transfer strategy

**Justification:** A bridge module rather than original mathematics, but the bridge is real: `densityOperator_equiv_MState` constructs a non-trivial `MState d` from a `DensityOperator (EuclideanSpace ℂ d)` via `LinearMap.toMatrix` + the Mathlib PosSemidef ↔ IsPositive equivalence + the trace identity. The re-export of `strongSubadditivity_matrix` from `qcmi_nonneg` is honest and named. 78 reflects bridge work without much new mathematical content, plus the strong-subadditivity-transfer step that remains to be threaded through `densityOperator_equiv_MState` in DensityOperator.lean.

---

### PhysProof/Foundations/QuantumDarwinism/Redundancy.lean
**Confidence:** 80
**Summary:** Mutual information + redundancy scaling + complementary redundancy; one frontier-research generic-emergence theorem (Brandão-Piani-Horodecki 2015).

- Honest-count: 2 def, 4 done genuine (`fragmentMutualInfo_nonneg`, `redundancy_scales_linearly`, `complementary_redundancy`, plus elementary structure infrastructure), 1 axiom-discharged `generic_quantum_darwinism`
- Open sorrys: 0
- Axioms: none local; oracles `S_fragment` and `S_system_fragment` are entropy *fields* of `QDarwinismSetup`, not axioms
- Statement integrity: pass — `redundancy_scales_linearly` is fully proved via Blume-Kohout-Zurek 2006 inf-bounding argument (per the narrative block); `complementary_redundancy` proven via Schmidt-complement symmetry in three lines
- Contagion: clean
- Physical realism: pass — Zurek 2009 + Blume-Kohout-Zurek 2006 + Brandão-Piani-Horodecki 2015 + Korbicz 2021 + 2025 superconducting-circuits experiment cited
- Witness depth: full at the algebraic level (entropy oracles capture content the indexed-tensor-product definitions can't yet supply); declared-only on `generic_quantum_darwinism` (Haar concentration / Lévy lemma needed)
- Documentation: pass — Zurek quote + Brandão et al. context + entropy-oracle rationale

**Justification:** The entropy-oracles approach (`S_fragment` and `S_system_fragment` as `Finset (Fin N) → ℝ` fields with explicit non-negativity / Schmidt-complement / pure-state algebraic axioms) is a clean way to algebraically reason about redundancy without the indexed-tensor-product / partial-trace infrastructure Mathlib lacks. `redundancy_scales_linearly` (Blume-Kohout-Zurek 2006 Theorem 1) is fully proved per the narrative; `complementary_redundancy` proven from `PureGlobalState`'s Schmidt-complement axiom. The single `generic_quantum_darwinism` axiom-discharge for Brandão-Piani-Horodecki 2015 is appropriate (Haar concentration). 80 reflects strong algebraic infrastructure with one frontier-research result honestly admitted.

---

### PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean
**Confidence:** 80
**Summary:** Strong QD + spectrum-broadcast structure + quantum discord; one done structural theorem.

- Honest-count: 1 def `quantumDiscord`, 1 done genuine `quantumDiscord_nonneg`, 1 done genuine `strong_qd_implies_approx_sbs` (proved per attestation), `sbs_characterization`, `sbs_born_probabilities`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `SpectrumBroadcastStructure` carries spectra + N + the SBS form; `StrongQuantumDarwinism` requires the redundancy condition; `strong_qd_implies_approx_sbs` is the load-bearing implication
- Contagion: clean
- Physical realism: pass — Korbicz roads-to-objectivity; quantum discord (Ollivier-Zurek) named correctly
- Witness depth: full at the structural level
- Documentation: pass

**Justification:** The 507-LOC file factors strong QD into structural-broadcast form via genuine theorems. `quantumDiscord_nonneg` and `strong_qd_implies_approx_sbs` close the conceptual circle from redundancy → spectrum-broadcast → objective measurement. 80 reflects sound structural work.

---

### PhysProof/Foundations/ReversibleComputation.lean
**Confidence:** 78
**Summary:** Fredkin/Toffoli gates + Bennett reversibility + unitary-reversibility bridge; one weak-existential theorem with documented caveat.

- Honest-count: 6 done genuine — `fredkinGate_bijective`, `fredkinGate_involutive`, `fredkinGate_conservative`, `toffoliGate_bijective`, `toffoliGate_involutive`, `unitary_is_reversible`; 1 done genuine-with-caveat `bennett_reversibility`
- Open sorrys: 0
- Axioms: none local
- Statement integrity: finding — `bennett_reversibility` quantifies over ALL `f : ℕ → ℕ` (not just computable) and the proof gives a trivial witness `State := ℕ, steps := fun _ => [], init := f, final := id`. The docstring openly admits "the existential is too weak — it doesn't capture the computational content. A stronger formalization would use Mathlib.Computability.TuringMachine."
- Contagion: clean
- Physical realism: pass — Fredkin-Toffoli 1982 + Bennett 1973 + Landauer 1961 + Toffoli 1980 + Bennett 1989 cited
- Witness depth: full on Fredkin/Toffoli (genuine 8-case bijection proofs); declared-only on Bennett reversibility (vacuous-witness theorem with explicit NOTE)
- Documentation: pass — narrative block calls out the Bennett caveat

**Justification:** Fredkin/Toffoli gate proofs are real (full 8-input case analysis for bijection + 8-case involution + bit-conservation). `unitary_is_reversible` follows from `LinearIsometryEquiv.bijective`. The lone soft spot is `bennett_reversibility`: the type signature is too permissive, the trivial witness suffices, and the docstring is openly honest about this — a borderline conditional-form-via-vacuous-existential pattern. 78 reflects the weak-existential admission balanced by genuinely strong gate-bijection work.

---

### PhysProof/Foundations/Units.lean
**Confidence:** 92
**Summary:** SI dimensional analysis as integer 7-vector AddCommGroup; sorry-free, axiom-free, all algebraic laws proved.

- Honest-count: 1 structure `Dimension`, 1 abbrev `Quantity`, full AddCommGroup instance with all 10 fields proved, 49 simp lemmas + 7 dimension equalities (e.g. `force_add_velocity = power`), all genuine
- Open sorrys: 0
- Axioms: none local
- Statement integrity: pass — `Dimension.ext` extensionality theorem + componentwise field projections; `AddCommGroup` instance closes via `ext + simp + ring`
- Contagion: clean
- Physical realism: pass — Buckingham 1914 + Gibbings 2011 + Novak-Escardio 2023 cited; SI base dimensions (length, mass, time, current, temperature, amount, luminosity); NIST conventions
- Witness depth: full
- Documentation: pass — Buckingham-Pi context, Yang-Mills connection block, full dashboard YAML

**Justification:** Foundational, sorry-free, full algebraic structure (AddCommGroup) proved. The seven theorems on dimensional consistency (force × velocity = power, pressure × area = force, momentum × velocity = energy, energy × time = action, momentum × frequency = force, current × time = charge, frequency + time = 0) are all proven via `ext + simp` chained extensions. 92 reflects model foundational infrastructure.

---

### PhysProof/Geometry/FiberBundle/AssociatedBundle.lean
**Confidence:** 78
**Summary:** Associated bundle P×_G F construction with sections-equiv-equivariant-maps fully proved; quotient enforced structurally

- Honest-count: 9 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct gauge theory of matter fields; quark/electron/gluon examples concrete)
- Witness depth: declared-only at AssocTotalSpace (P×F not actual quotient), FrameBundle (matrix not GL(n))
- Documentation: pass

**Justification:** 453 LOC. AssocTotalSpace defined as P × F (not quotient — the equivalence (p,v)~(g•p,ρ(g⁻¹)v) is enforced structurally via EquivariantMap and AssocSection, honestly documented as choice). functions_equiv_equivariant_maps and sections_equiv_equivariant_maps are fully proved using fiber_is_torsor + g_of construction. AdjointBundle = AssocTotalSpace PB (LieAlgebraOf G) (adjointAction G) named instance. CovariantDerivativeAssoc and FrameBundle are declared-shape placeholders pending differential-geometric infrastructure (rich docstrings explicitly say so — frames as matrix Fin n → Fin n → ℝ rather than restricted to GL(n,ℝ)). Kobayashi-Nomizu §I.5 + Bleecker + Nakahara Ch. 10 cited.

---

### PhysProof/Geometry/FiberBundle/Connection.lean
**Confidence:** 64
**Summary:** Ehresmann connections with horizontal-vertical split fully proved, but connection works in TangentData placeholder + 3 L2 mathlib-debt axioms

- Honest-count: 27 genuine + 3 axiom-discharged (horizontalLift_exists/unique, parallelTransport via ODE)
- Open sorrys: 0
- Axioms: LieAlgValued1FormIsSmooth.placeholder (L2), horizontalLift_ode_existence (L2), horizontalLift_ode_uniqueness (L2)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass with placeholder caveat (TangentData = coords-only, no actual smooth manifold)
- Witness depth: declared-only at TangentData level (no actual smooth manifold structure)
- Documentation: pass

**Justification:** 1683 LOC. The connection formalism is built on a TangentData placeholder framework (coords-only tangent vectors, no actual smooth manifolds). ConnectionForm structure with reproduces_fundamental + equivariance, horizontal_vertical_split (278) proved by linearity + reproduction-axiom argument, horizontalLift (365) defined by naive lift + vertical projection. Parallel transport via L2-axiom-chained horizontalLift_ode_existence/uniqueness (Picard-Lindelöf retirement plan). pathVelocity_coords_property (s398) retired by inline witness — net axiom delta documented in iter-18 retirement note. holonomyGroup_one_mem (1625) is a real proof using freeness of action. Score reflects: real proofs + Kobayashi-Nomizu citations + named retirement plans, but the underlying tangent-vector framework is placeholder-level so the actual smooth-manifold content stays declared rather than fully witnessed.

---

### PhysProof/Geometry/FiberBundle/Curvature.lean
**Confidence:** 58
**Summary:** Curvature 2-form + Bianchi + Bogomolny bound; all theorems honest but discharged via placeholder framework where bracket/derivative/secondChern are zero

- Honest-count: 16 genuine + 1 axiom-discharged (placeholder smoothness)
- Open sorrys: 0
- Axioms: LieAlgValued2FormIsSmooth.placeholder (L2 Mathlib Debt)
- Statement integrity: pass with finding (theorems truly hold but content collapses under placeholder framework)
- Contagion: clean
- Physical realism: finding (placeholder framework loses physical content; secondChernNumber = 0, action = 0 for all connections)
- Witness depth: declared-only at all topological/dynamical content
- Documentation: pass

**Justification:** 895 LOC. CurvatureForm built from F(u,v) = [ω(u),ω(v)] without dω term (TODO documented inline). LieAlgebraOf.bracket placeholder always returns zero, so CurvatureForm.is_horizontal, .equivariant, localFieldStrength_eq_dA_plus_AwedgeA are all true but their content collapses (the 'choose dA = zero' inhabits the existential trivially). bianchi_identity_bundle reduces to 'covariantExteriorDerivative := zero'. secondChernNumber := 0 ('flat connection on trivial bundle has c₂ = 0'); yangMills_topological_bound becomes 0 ≤ 0. Each theorem carries an honest in-source comment naming the placeholder reason, and full Mathlib retirement paths to differential-form / Chern-Weil infrastructure. The honesty is intact — the witness depth is the issue. Kobayashi-Nomizu II.5 + Atiyah-Hitchin-Singer 1978 + Donaldson-Kronheimer + Milnor-Stasheff cited.

---

### PhysProof/Geometry/FiberBundle/GaugeQuotient.lean
**Confidence:** 80
**Summary:** Gauge quotient space A/G as Lean Quotient type built from gaugeSetoid (no theorems, just type-level construction)

- Honest-count: 2 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct Lean idiom: Quotient enforces gauge-invariance at type level)
- Witness depth: full at Quotient construction level (downstream lifting work explicitly deferred)
- Documentation: pass

**Justification:** 107 LOC, intentionally minimal. Two declarations: gaugeSetoid (Setoid wrapping GaugeEquivalent + gaugeEquivalent_equiv from GaugeTransformation.lean) and GaugeQuotientSpace = Quotient gaugeSetoid. Type-system enforces that any function GaugeQuotientSpace → X is gauge-invariant by universal property of Quotient. File explicitly defers downstream work (lifting Yang-Mills action, A/G as smooth manifold) to future modules; doc names singularities at reducible connections + Donaldson-Kronheimer Ch. 4 reference. The construction is honest, the scope is honest, and zero axioms. Donaldson-Kronheimer + Atiyah-Singer + Freed-Uhlenbeck cited.

---

### PhysProof/Geometry/FiberBundle/GaugeTransformation.lean
**Confidence:** 70
**Summary:** Gauge transformations as bundle automorphisms covering id_M; Gribov no-global-gauge via L2 axiom

- Honest-count: 11 genuine + 1 axiom-discharged (gribov_no_global_gauge)
- Open sorrys: 0
- Axioms: gribov_no_global_gauge_axiom (L2 Mathlib Debt — research-level, requires Sobolev W^{k,p} + infinite-dim bundles)
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct non-abelian-only hypothesis, Coulomb gauge for U(1) preserved)
- Witness depth: full at action level; declared-only at Gribov topological obstruction
- Documentation: pass

**Justification:** 676 LOC. GaugeTransformation.inv' constructed via fiber-torsor argument; ext' uniqueness; gaugeActionOnConnection — the gauge transformation acts on connections via the conjugation formula. yangMills_gauge_invariant_bundle states the YM action is gauge-invariant (skip-listed in assert_no_sorry as transitive). gaugeEquivalent_equiv is a Setoid. gribov_no_global_gauge (660) discharged via L2 mathlib-blocker axiom citing Singer 1978 + Mitter-Viallet 1981 + Donaldson-Kronheimer §4.2.5; the retirement requires Sobolev W^{k,p} + infinite-dim bundle infrastructure that is genuinely not in Mathlib — research-level. The non-abelian hypothesis is correctly stated.

---

### PhysProof/Geometry/FiberBundle/PrincipalBundle.lean
**Confidence:** 88
**Summary:** Principal G-bundle structure with full proofs of fiber_is_torsor, transition_cocycle, global_section_iff_trivial, gauge transformation by G-valued conjugation function

- Honest-count: 11 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (P, M, G with MulAction free + transitive on fibers — textbook-correct)
- Witness depth: full
- Documentation: pass

**Justification:** 470 LOC. Honest, complete formalization of principal G-bundles using Mathlib's MulAction G P + free + transitive on fibers + local triviality. fiber_is_torsor via existence_unique-from-action_free+action_transitive. global_section_iff_trivial (300) is fully proved both directions: forward constructs the trivialization homeomorphism via gcoord(p) := unique-g-with-g•σ(π(p))=p, with psi_isOpenMap shown via orbit_isOpenMap hypothesis; backward extracts a section from a trivialization. determined_by_function (433) proves every gauge transformation is g(p)•p with conjugation equivariance φ(g•p) = g·φ(p)·g⁻¹. Zero axioms, zero shortcuts. Kobayashi-Nomizu Ch. I-II + Nakahara Ch. 9 + Husemoller cited. Dashboard integrity 100/findings 0.

---

### PhysProof/Geometry/Riemannian/HodgeStar.lean
**Confidence:** 85
**Summary:** Hodge star on ExteriorAlgebra via shuffleSign basis construction; involution **=(-1)^{k(n-k)}id and 4d/2-form specialization fully proved

- Honest-count: 12 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: pass (correct sign formula; 4d-2-form self-duality central to instantons stated)
- Witness depth: full
- Documentation: pass

**Justification:** 411 LOC. Hodge star constructed as a real Mathlib-anchored linear map on ExteriorAlgebra ℝ V via Mathlib's stdOrthonormalBasis + reindex by finCongr hdim + Basis.constr extending the shuffleSign-and-complementary-subset rule. shuffleSign_mul_shuffleSign_compl combinatorial identity proved via finset_sum_ge_triangle + sum_val_partition + triangle_decomp using a Gauss-sum decomposition of n(n-1)/2. hodgeStar_hodgeStar_basis (288) handles the double-application by linearity + compl_compl + cast. hodgeStar_squared_2forms_4d (344) the 4d-2-form self-duality identity central to instantons. codifferential = ⋆d⋆ defined honestly with explicit grade-dependent sign caveat documented. Nakahara §7.9 + Warner Ch. 6 + Jost §4.1 cited. Zero axioms. Dashboard integrity 100/findings 0.

---

### PhysProof/Interactive/Explore.lean
**Confidence:** 86
**Summary:** Pure-infrastructure REPL guide with #check / #eval examples; 0 new theorems by design.

- Honest-count: 0 new theorems (file is curated tour over existing library); 4 example `#check` statements, 2 templates (`example` and `private def myExperiment`)
- Open sorrys: 0
- Axioms: none in-file
- Statement integrity: pass — every `#check` references an existing PhysProof theorem; templates are honest demonstrations
- Contagion: clean
- Physical realism: n/a (pure-infrastructure)
- Witness depth: n/a (no new theorems)
- Documentation: pass — comprehensive 5-part narrative organization, 5 references (de Moura-Ullrich, Avigad, CompCert, seL4, PDG 2024), dashboard front-matter `integrity: 100, findings: 0, contagion: 0`

**Justification:** This is exactly what its dashboard description claims — a "guided physics REPL" that exposes computation, validation, and proof modes via Lean's `#check` and `#eval` introspection. The file deliberately contains zero new theorems (the explicit narrative says: "the file deliberately has zero new theorems of its own; it is a curated tour over the existing library"). All `#check` calls reference existing PhysProof declarations (`z_boson_mass_consistent`, `alpha_codata_shift_detected`, `hensen_violates_lhv`, `noether_conservation`, `yang_mills_existence_and_mass_gap`, `fredkinGate_bijective`, etc.) — these will fail to typecheck if the underlying theorems are removed, providing a passive integrity check. The template `example` and `myExperiment` definitions are honest scaffolding for users adding their own data. Score 86 (vs 90 ceiling) reflects that this is infrastructure, not mathematics — its physical-realism axis is n/a, and its value to the project is in usability rather than kernel-checked content. The narrative reference to "34 open sorries as of session 214" is stale (the project is now at 3), a documentation drift.

---

### PhysProof/Linter.lean
**Confidence:** 90
**Summary:** Three custom build-gated linters enforcing honesty at compile time; meta-load-bearing for the project's honest-count framework.

- Honest-count: 3 `env_linter` instances (`vacuousDecl`, `sorryInDef`, `barePropField`); 3 helper definitions (`isTrueExpr`, `isNolintedFieldProjection`, `checkVacuousConclusion`, `checkSorryInDef`, `checkBarePropField`)
- Open sorrys: 0 (the literal word `sorry` appears only in error-message strings; explicit `SORRY STATUS: N/A` annotations silence the audit-regex false positives)
- Axioms: none in-file
- Statement integrity: pass — `barePropField` was tightened in session 253 from `forallTelescopeReducing` to raw whnf check, fixing a false-positive class on `R : T → T → Prop` relations
- Contagion: clean (build-gated linters; if these fail, the build fails)
- Physical realism: n/a (pure-infrastructure)
- Witness depth: full — `vacuousDecl` checks both `True`-conclusion theorems and `∃ x, True` existentials and `True`-typed structure fields; `sorryInDef` distinguishes `defnInfo` from theorem proofs (the actual fraud surface); `barePropField` recognizes content-carrying flex slots
- Documentation: pass — narrative, 3 references (Avigad, de Moura-Ullrich, Ringer et al.), explicit examples of caught-vs-not-caught patterns, session-253 tightening rationale, dashboard front-matter `integrity: 100, findings: 0, contagion: 0`

**Justification:** This file is the elaborator-level enforcement of the project's honesty discipline. The three linters catch fraud patterns at compile time that the offline token-counting `sorry` scanner cannot see: `vacuousDecl` blocks `True`-typed conclusions; `sorryInDef` blocks the silent-axiom-contagion class (the #1 source of "false-done" entries per the file's own docstring); `barePropField` blocks `field : Prop` instantiable with `True`. Each check is `PhysProof.*`-scoped via `declName.getRoot == \`PhysProof` and skips auto-decls. The session-253 tightening of `barePropField` from `forallTelescopeReducing` to raw `whnf` is documented in detail with the rationale that `R : T → T → Prop` relations and `Set T` fields are typeclass-style flex slots, not bare-Prop fraud — this distinction is essential and shows the linter author thought carefully about false positives. The four explicit `SORRY STATUS: N/A` annotations on diagnostic-message strings confirm awareness of the audit-regex limitation. Score 90 (vs 92 ceiling for `Awareness/Core.lean`) reflects the meta-honesty load — this file IS the project's compile-time honesty backbone. If these linters drift or silently break, every claim of "0 vacuous, 0 silent contagion" loses its kernel-level enforcement.

---

### PhysProof/Mathlib/HilbertTensorProduct.lean
**Confidence:** 84
**Summary:** Wraps UniformSpace.Completion as HilbertSymmetricPower / HilbertExteriorPower; CompleteSpace + InnerProductSpace via inferInstance

- Honest-count: 8 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a (pure Mathlib infrastructure)
- Witness depth: full at type-wrapper level
- Documentation: pass (with honest "infrastructure module, not closing any sorrys" framing)

**Justification:** 228 LOC. Pure Mathlib re-export module: HilbertSymmetricPower S := UniformSpace.Completion S, HilbertExteriorPower E := UniformSpace.Completion E, with all CompleteSpace / NormedAddCommGroup / InnerProductSpace instances obtained via inferInstance from Mathlib's UniformSpace.Completion infrastructure. Module is honestly framed as INFRASTRUCTURE — the docstring explicitly states it does NOT close the FockSpace.lean:1418/2113 sorrys (since 328-329 closed in any case via the in-house completion route) but provides the type-level wrappers to make the architectural story explicit. Reed-Simon Vol. II Ch. X.7 + Bratteli-Robinson + Folland cited. Zero axioms, zero sorrys.

---

### PhysProof/Mathlib/IteratedTensor.lean
**Confidence:** 82
**Summary:** n-fold iterated tensor power via Nat.rec over bundled TensorWithIPS carrier; antiExtLift = elemMap ∘ toTensorPower factorization fully proved

- Honest-count: 30 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass

**Justification:** 1411 LOC. Plugs Mathlib gap (PiTensorProduct lacks IPS instance) by recursive Nat.rec construction over a bundled TensorWithIPS carrier (type + NACG + IPS). IterTensor 𝕜 h (n+1) := h ⊗[𝕜] IterTensor 𝕜 h n via TensorProduct, propagating instances simultaneously to sidestep typeclass-recursion issue. tensorToExt_comp_toTensorPower establishes (n!) • id factorization on exterior power; toTensorPower_injective derived from this via factorial nonzero in ℂ. antiExtLift_eq_elemMap_comp_toTensorPower (1392) the s333 retirement of the antisymmetric-lift Mathlib-debt axiom — proved by exteriorPower.linearMap_ext + induction. Reed-Simon Vol. II Ch. X.7 + Folland §7.3 + Mathlib InnerProductSpace.TensorProduct cited. Zero axioms, zero sorrys. Dashboard integrity 100/findings 0.

---

### PhysProof/Mathlib/PermanentPosSemidef.lean
**Confidence:** 84
**Summary:** Marcus-Minc 1965 / Bapat Thm 2.6.4: 0 ≤ permanent A for PSD A over RCLike (Mathlib has det version, not permanent)

- Honest-count: 5 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a (pure mathematics; bosonic Fock space connection is the use-site)
- Witness depth: full
- Documentation: pass

**Justification:** 278 LOC. Real Mathlib gap (det PSD is in Mathlib via Schur lemma; permanent PSD is the bosonic analogue not yet in Mathlib). Sorry-free as of s219. Proof strategy follows Bapat's path C: Cholesky factorization (already in Mathlib via C*-algebra route) → Z(φ) := Σ_σ ∏_i B(φ i)(σ i), then card(Perm n)·per A = Σ_φ star(Z φ)·Z φ via inner_sum_eq_permanent + card_perm_smul_permanent_eq_double_sum + doubleSum_conjTranspose_mul_self_eq_sum_norm_sq, divide by n!>0. RCLike ComplexOrder partial-order handling via RCLike.le_iff_re_im. Marcus-Minc 1965 + Bapat Thm 2.6.4 + Minc 1978 cited. Zero axioms. Dashboard integrity 100/findings 0.

---

### PhysProof/Mathlib/SchurHadamard.lean
**Confidence:** 84
**Summary:** Verbatim backport of Mathlib PR #37297 (TJHeeringa) — Schur product theorem for Hadamard product; deletable on Mathlib upgrade

- Honest-count: 8 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass (with literal upstream PR retirement reference)

**Justification:** 187 LOC. Pure verbatim backport of Mathlib PR #37297 by TJHeeringa (Schur product theorem for Hadamard product) — PhysProof pinned to v4.30.0-rc1 which predates the merge. Provides Matrix.IsHermitian.hadamard, dotProduct_hadamard_mulVec_eq_kronecker (and star variant), Matrix.PosSemidef.hadamard, Matrix.PosDef.hadamard. Vectorization route: M = Σ uᵢuᵢ* as PSD, (A∘B) = diag(vec a)ᵀ(A⊗B)diag(vec a) sandwich. File doc explicitly states deletable on Mathlib upgrade — clearest possible retirement plan (one-line PR reference). Schur 1911 + Horn-Johnson Ch. 5 cited. Zero axioms. Dashboard integrity 100/findings 0.

---

### PhysProof/Mathlib/SymMapDescent.lean
**Confidence:** 82
**Summary:** Retires s233 Mathlib-debt symMap_descent_injective axiom to a theorem via piTensorOfIter linear left-inverse + averaging

- Honest-count: 12 genuine
- Open sorrys: 0
- Axioms: 0 (axiom retired)
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass (retires named axiom — model honesty pattern)

**Justification:** 391 LOC. Session 333 retirement of the s233 symMap_descent_injective Mathlib-debt axiom: replaces 1 axiom with 1 theorem + ~6 supporting lemmas. Strategy: (1) prepend v as a linear ⨂ⁿh →ₗ ⨂ⁿ⁺¹h via MultilinearMap.curryLeft, (2) piTensorOfIter recursive linear left-inverse to elemMap defined via TensorProduct.lift base⟨ULift c, c.down•tprod Fin.elim0⟩ + step, (3) piTensorOfIter (elemMap a) = a via PiTensorProduct.lift.unique. Then symMap a = elemMap (avg a), elemMap injective ⟹ avg a = 0 ⟹ mk'(avg a) = (n!)•mk' a = 0 ⟹ mk' a = 0 since n! ≠ 0 in ℂ. Both addCon.mk' form and SymmetricPower.mk form provided. Reed-Simon Vol. II + Bourbaki Algebra I + Mathlib TensorPower.Symmetric cited. Zero axioms (axiom retired).

---

### PhysProof/Mathlib/ULiftInnerProduct.lean
**Confidence:** 86
**Summary:** Trivial Mathlib-gap fill: InnerProductSpace (ULift E) instance via ⟨x.down, y.down⟩

- Honest-count: 4 genuine
- Open sorrys: 0
- Axioms: 0
- Statement integrity: pass
- Contagion: clean
- Physical realism: n/a
- Witness depth: full
- Documentation: pass

**Justification:** 106 LOC. Smallest module in shard. Mathlib v4.30 has ULift.module + ULift.normedSpace + ULift.seminormedAddCommGroup but curiously omits InnerProductSpace (ULift E). Provides ULift.instInner (trivial: ⟨x.down, y.down⟩) and ULift.instInnerProductSpace (norm_sq, conj_inner_symm, add_left, smul_left all delegated to E's instance via .down). Scoped to PhysProof namespace to avoid shadowing future upstream merge. SanityCheck section verifies inferInstance works at mixed universes. Reed-Simon Vol. I + Mathlib InnerProductSpace.Basic cited. Zero axioms, zero sorrys. The kind of micro-bridge that has the highest possible honesty-to-LOC ratio.

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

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

---

### PhysProof/Targets/ConstructiveProofChain.lean
**Confidence:** 32
**Summary:** DAG architecture file; honest `rfl`/`decide` theorems but kernel-poisoned via sorry'd-def imports.

- Honest-count: all theorems proved by `rfl`/`decide` on the constructive-chain DAG; no headline conjectures inflated.
- Open sorrys: 0 source-level. 17 downstream poisoned at kernel level via `def constructiveProofChain` transitively pulling sorry'd imports (LatticeGaugeTheory, TransferMatrix, ContinuumLimit, etc.).
- Axioms: none declared in this file.
- Statement integrity: pass — `chain_has_ten_steps`, `chain_acyclic`, `deps_in_range`, `three_steps_proved`, `three_steps_sorry`, `four_steps_partial`, `millennium_concentration`, `total_proved_count` all reduce to `rfl`/`decide` on a literal data structure with no smuggled hypotheses.
- Contagion: poisoned via `constructiveProofChain` (CRITICAL severity, 17 downstream per `.contagion-db`).
- Physical realism: pass at the meta level — the file is the project's machine-readable map of the 10-step constructive QFT pipeline (Wilson lattice → transfer matrix → cluster expansion → thermo limit → RG → continuum → Wick → OS → non-triviality → mass gap), and each `ProofStep` carries module path, status, deps, key result, output, and physics content.
- Witness depth: full at the architectural-record level (literal list of 10 + 4 auxiliary `ProofStep` records). Witness for the underlying physics lives in the imported modules and inherits their open sorrys.
- Documentation: pass — Eriksson Master Map (viXra:2602.0117v2), Wilson 1974, Kotecky-Preiss 1986, Balaban 1984-1989, Osterwalder-Schrader 1973, Jaffe-Witten Clay statement, Glimm-Jaffe all cited with DOIs.

**Justification:** This file's own theorems are entirely honest — every claim about the chain is decided by `rfl`/`decide` on literal record data. But the CLAUDE.md project state and `.contagion-db` flag it as the canonical critical-contagion anchor: the `def constructiveProofChain` at line 246 transitively kernel-poisons 17 downstream declarations because its imports (LatticeGaugeTheory, TransferMatrix, ContinuumLimit) carry sorry'd defs that flow into any decl using `constructiveProofChain`'s value. The CLAUDE.md anchor pins this at ~30 ± 5 specifically because contagion floors confidence regardless of local-statement honesty. The file is not fraudulent — its declarations have correct, honest content — but consumers reading kernel axioms see `sorryAx` everywhere.

---

### PhysProof/Targets/DigitalPhysicsBootstrap.lean
**Confidence:** 76
**Summary:** Self-referential capstone with 1 done sorry; substantive Landauer + capstone proofs, removed two redundant axioms in s269.

- Honest-count: mostly genuine. `kernel_simulable_by_bf` proved (no axioms beyond core Lean), `landauer_bound_pos` / `landauer_bridge` honest real-analysis, `universe_is_typechecker` composes `it_from_bit` honestly. `digital_physics_bootstrap` is conditional-form (takes the both hypotheses and repackages). `it_from_bit_not_LHV` upgraded s242 from `True` to typed conclusion. `verified_digital_physics_bootstrap` is conditional-form.
- Open sorrys: 0 visible (1 done in `.sorry-db`, `kernel_simulable_by_bf`, has been retired with a real `native_decide` + fuel-monotonicity proof).
- Axioms: none declared (notes record that the former `physics_is_computable` and `computation_is_physical` axioms were removed s269 as redundant — `it_from_bit` already proves the spectrum case and `landauerBound_pos` proves the energy case).
- Statement integrity: pass. The `digital_physics_bootstrap` and `verified_digital_physics_bootstrap` are openly tagged conditional-form; `universe_is_typechecker` carries genuine content via the proved `it_from_bit` discharge.
- Contagion: clean at this file (no entry in `.contagion-db`). Imports include `it_from_bit` whose tooling-tracked sorry chain is documented in CLAUDE.md but not flagged here.
- Physical realism: pass — the Lean kernel reduction rules (β/δ/ι/ζ/η) ARE the right object to identify with measurement physics; `Bell` import enforces no-LHV. The DigitalPhysicsDefense structure is six concrete fields, no bare Props.
- Witness depth: declared-only at the explicit type-checker level — `KernelComputation := List KernelReduction` is an abstract symbol list, not the actual Lean type-checker run. The bootstrap claim is honest at this stub witness.
- Documentation: pass — Wheeler 1990, Landauer 1961, Carneiro Lean4Lean (arXiv:2403.14064), Curry-Howard, Bérut Nature 2012 cited with DOIs.

**Justification:** This file embodies the AWARENESS-style honesty the project's Coding Standards require: it openly removes axioms once `it_from_bit`/`landauer_bound_pos` make them redundant (s269), keeps conditional-form capstones distinct from genuine compositions, and documents the `kernel_simulable_by_bf` retirement honestly with `bfRunOnInput_fuel_ge`. The capstone `universe_is_typechecker` is genuine composition. Knocked below 80 because `digital_physics_bootstrap`/`verified_digital_physics_bootstrap` remain conditional-form without `*_unconditional` companions, and the claim that the Lean kernel IS a physical process is asserted via `KernelComputation := List KernelReduction` which is a symbol-list stub.

---

### PhysProof/Targets/GrandUnification.lean
**Confidence:** 64
**Summary:** Real CompactSimpleLieGroup transfer + 4 done sorries; capstones conditional-form taking YM mass gap; missing `*_unconditional`.

- Honest-count: mixed. `instCompactSimpleSU3/SU5` (genuine non-trivial transfer of typeclass via `suEquiv` + `suHomeomorph` doing real topology). `grand_unified_proof_su5/spin10` are conditional-form: take `hym` (the YM mass gap existential for SU5/Spin10) as input and project. `mass_gap_universality` is conditional-form (takes universal mass gap, specializes). `grand_unified_bootstrap` axiom-discharged via `BekensteinVerificationBoundHolds.placeholder` (L4).
- Open sorrys: 4 done in `.sorry-db` (instCompactSimpleSU3, instCompactSimpleSU5, grand_unified_proof_su5, grand_unified_proof_spin10).
- Axioms: 1 file-local L4 (BekensteinVerificationBoundHolds.placeholder, paired with `opaque BekensteinVerificationBoundHolds : Prop`).
- Statement integrity: finding. 4 of 5 capstones are conditional-form, openly noted in `// SORRY STATUS: conditional form` comments. None of `grand_unified_proof_su5`, `grand_unified_proof_spin10`, `mass_gap_universality`, `grand_unified_bootstrap` has an `*_unconditional` companion.
- Contagion: clean per `.contagion-db` (no entry).
- Physical realism: pass at the structural level — embedding chains, anomaly cancellation, dimension counts, symmetry breaking via vevStabilizer all match the standard GUT formulation (Georgi-Glashow, Spin(10), Baez-Huerta).
- Witness depth: declared-only — Higgs symmetry breaking is via opaque `vevStabilizer`; the actual proof of `StandardModelGaugeGroup ≃* vevStabilizer v hv` is taken as input rather than constructed. Anomaly cancellation goes through `anomaly_cancels_su5`.
- Documentation: pass — Jaffe-Witten 2000, Georgi-Glashow PRL 32 (1974), Baez-Huerta Bull. AMS 47 (2010), Wheeler 1990 cited.

**Justification:** Real instance-transfer mathematics is performed in `instCompactSimpleLieGroupSU_mathlib` (six-field discharge across topGroup/compact/connected/t2/non_abelian/simple/noSmallSubgroups) — this is genuine non-trivial work. But the four capstones (`grand_unified_proof_su5`, `grand_unified_proof_spin10`, `mass_gap_universality`, `grand_unified_bootstrap`) are all conditional-form and do not have `_unconditional` companions despite session 247 establishing the convention. Per the rubric anchored examples ("Targets/X.lean with conditional-form capstone but NO `*_unconditional` companion → ~50–60"), this rates closer to that band, but the genuine instance-transfer work and the L4 (not L5) placeholder lifts it modestly. The honest companion gap is the dominant signal.

---

### PhysProof/Targets/HolographicEntropy.lean
**Confidence:** 60
**Summary:** Four headline holography capstones axiom-discharged via L4 placeholders without `*_unconditional` companions.

- Honest-count: `bousso_covariant_entropy_bound`, `casini_bekenstein_from_relative_entropy`, `holographic_principle`, `entanglement_is_geometry` are all axiom-discharged against four L4 placeholder axioms with the body literally `<Foo>Holds.placeholder`. `ryuTakayanagi_nonneg` and `rt_subadditivity` are genuine real-analysis proofs.
- Open sorrys: 4 done in `.sorry-db` (the four named placeholder-discharged theorems above).
- Axioms: 4 file-local L4 placeholders (BoussoBoundHolds, CasiniBoundHolds, HolographicPrincipleHolds, EntanglementIsGeometryHolds), all paired with `opaque ... : Prop`.
- Statement integrity: finding. Four capstones unfold to opaque Props; none has an `*_unconditional` companion. Each axiom-discharge is explicitly noted in s243's True→opaque-Prop upgrade.
- Contagion: clean per `.contagion-db`.
- Physical realism: finding — the four headline statements unfold to opaque Props rather than the actual physical formulas (`S(L) ≤ A(B)/(4G)`, `ΔS ≤ ΔK`, `dof ~ Area/l_P²`). Real content lives in the docstrings, not in the kernel-checked statements. The two genuinely proved RT theorems are physically correct.
- Witness depth: declared-only — the predicates `BoussoBoundHolds`/`CasiniBoundHolds`/`HolographicPrincipleHolds`/`EntanglementIsGeometryHolds` are opaque Props with no internal structure. Stub witness throughout.
- Documentation: pass — Ryu-Takayanagi 2006, Bousso 1999, Casini 2008, Van Raamsdonk 2010 cited with DOIs and arXiv handles.

**Justification:** Two RT lemmas (`ryuTakayanagi_nonneg`, `rt_subadditivity`) are honest. Four headline capstones axiom-discharged against L4 opaque-Prop placeholders. The s243 upgrade from `True` to opaque Props was real progress in making the Mathlib-debt visible in `#print axioms`, but the fundamental statements remain at the stub-witness level — there is no `*_unconditional` honest companion for any of the four capstones, and the physical content (the actual Bousso bound, the modular Hamiltonian, etc.) is not in the kernel-checked statement. Lower than GrandUnification because *all four* capstones share the same axiom-discharge pattern and none escapes.

---

### PhysProof/Targets/ItFromBitBridge.lean
**Confidence:** 84
**Summary:** Genuine forward + reverse spectral bridges; vacuous-exfalso theorem retired s269; rich session 339 retirement of helper axiom.

- Honest-count: very strong genuine content. `it_from_bit_bridge` (forward direction) — genuine 60+-line proof using `spectrum_avoids_gap` + interval_cases on the embedded ℕ spectrum. `bit_implies_it_unconditional` (s258, ~80 lines) — genuine composition through two named axioms. `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` retired s339 with rich case-split / disjoint-union / σ-additivity argument.
- Open sorrys: 4 done in `.sorry-db`. The vacuous-exfalso `bit_implies_it` was REMOVED in s269 per CLAUDE.md rule 5.
- Axioms: 1 declared L3 (mathlib_debt_spectralMeasure_vanishes_off_spectrum, "Reed-Simon Vol I Thm VII.2 ⊆ direction"). The previously declared `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` is now a theorem (s339 retirement).
- Statement integrity: pass — the s258 quantifier swap (per-spec ∃Δ → uniform ∃Δ₀) and s269 removal of the unsatisfiable instantiation pattern are exactly the s247 honesty discipline at work.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass — `FiniteSpectrumEmbedsInSpectrum`, `SpectralMeasureSupportsSpectrum`, `RationalSpectrumHasGap` correctly model the embedding and density relations. The asymmetry between ℕ-forward and ℚ-reverse is mathematically correct.
- Witness depth: full — the bridge theorems take genuine spectral-measure data and produce genuine discrete/continuous gap witnesses.
- Documentation: pass — Reed-Simon Vol I Thm VII.2 cited as the load-bearing reference; full module-header rationale for ℕ-forward / ℚ-reverse asymmetry.

**Justification:** This file is the calibrated example of how Targets/ should look post-s247: vacuous-exfalso theorems are removed (s269), conditional-form versions are paired with `*_unconditional` (s258), and Mathlib-debt axioms are *retired* (s339) when proof technology catches up. The headline `bit_implies_it_unconditional` is a genuine ~80-line composition through one remaining L3 axiom whose retirement plan is named (Reed-Simon Vol I Thm VII.2 reverse direction). Rates higher than the AWARENESS Core anchor (92) is undeserved because one named axiom remains and `mathlib_debt_spectralMeasure_vanishes_off_spectrum` is a non-trivial Mathlib gap, but solidly in the 80s for the convention compliance and recent retirement work.

---

### PhysProof/Targets/ItFromBitUAT.lean
**Confidence:** 88
**Summary:** Pure repackaging of fully-proved s249 UAT into a continuous-physics digital-encoding kernel; no new obligations.

- Honest-count: 100% genuine. `it_from_bit_uat`, `it_from_bit_uat_continuous`, `digitalApproximants_dense`, `every_continuous_observable_is_digital`, `DigitalEncoding.decode_continuous` — all 5 declarations are genuine compositions of `universal_approximation_scalar_unconditional` (s249, 430 lines, 0 sorry, 0 axiom).
- Open sorrys: 0 source-level, 0 in `.sorry-db`.
- Axioms: 0 declared in this file (and the upstream `universal_approximation_scalar_unconditional` it uses has zero file-local axiom dependency).
- Statement integrity: pass — `it_from_bit_uat` takes only `(hab : a < b) (f : ℝ → ℝ) (hf : ContinuousOn f (Set.Icc a b)) (ε : ℝ) (hε : 0 < ε)` and produces `∃ e : DigitalEncoding, ∀ x ∈ Icc a b, |e.decode x - f x| ≤ ε`. No conditional-form smuggling, no axiom discharge.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass — `DigitalEncoding` is a finite-parameter MLP shape (`m : ℕ`, four matrices/vectors), exactly the right "bit-string at any chosen precision" construct for Wheeler's thesis specialized to continuous scalar observables.
- Witness depth: full — actual `Matrix (Fin m) (Fin 1) ℝ` weights and `Fin m → ℝ` biases, evaluated through `reluMLP`. The Cybenko PL-interpolant construction underlying the witness is fully explicit (s249).
- Documentation: pass — Wheeler 1990, Cybenko 1989, Hornik 1991 cited; explicit "what this module does NOT claim" caveat (only continuous observables on compact domains, not every real number; not multi-dimensional yet).

**Justification:** This is the strongest file in the Targets/ shard. Every theorem reduces to the s249 honest UAT, and the file's role is to package that result into Wheeler-style "It from Bit" framing with zero new proof obligations. The "what this does NOT claim" disclaimer in the docstring matches the AWARENESS-paper-§4 negative-propositions discipline. No conditional-form, no axiom-discharge, no vacuous patterns. The single point keeping it below the AWARENESS Core 92 anchor is that this file's content is derivative of s249's work rather than originally constructed at this layer.

---

### PhysProof/Targets/MassGapFromLattice.lean
**Confidence:** 62
**Summary:** Largest file with 23 done sorries; honest mass-gap-from-eigenvalue-gap reduction + sSup helpers + many genuine spectral lemmas + 2 conditional-form capstones with one `_unconditional`.

- Honest-count: very mixed across 1564 LOC. Genuine: `wilsonAction_continuum_limit`, `temporalPlaquetteHolonomy`, `temporalPlaquetteAction_abs_le`, `transferMatrixFun`, `transferMatrix_bounded`, `transferMatrix_contraction`, `transferMatrix_eigenvalue_le_one`, `transferMatrix_eigenvalues_bddAbove`, all three sSup helpers, `transferMatrix_eigenvalue_gap`, `massGap_pos_of_eigenvalue_gap` (the full eigenvalue-gap → mass-gap reduction). Conditional-form: `lattice_massGap_uniform`, `lattice_to_wightman`. Axiom-discharged with honest composition: `lattice_to_wightman_unconditional` (s250) — invokes `os_reconstruction_with_mass_gap_and_nontriviality_axiom` after instantiating `ymOSTheory` + supplying gap witness.
- Open sorrys: 23 done in `.sorry-db`. Several `assert_no_sorry` guards intentionally skipped (TimesliceHilbert, transferMatrix_memLp, transferMatrix, transferMatrix_eigenvalues, transferMatrix_largestEigenvalue, transferMatrix_secondEigenvalue, latticeMassGap, transferMatrix_eigenvalues_bddAbove) — all marked transitive sorrys via the L^2 membership.
- Axioms: 0 file-local; consumes `os_reconstruction_with_mass_gap_and_nontriviality_axiom` (declared in `Reconstruction.lean`).
- Statement integrity: pass on the explicit conditional-form annotations ("session 209: takes the full continuum-limit + OS reconstruction output as hypothesis tuple"). `lattice_to_wightman_unconditional` is an honest companion.
- Contagion: clean per `.contagion-db` at the headline; transitive contagion via `transferMatrix_memLp`'s sorry'd `MemLp` proof poisons several downstream defs.
- Physical realism: pass at the formulation — Wilson plaquette action, transfer matrix as Bochner kernel, latticeHamiltonian as `-(1/a) log T`. The `lattice_to_wightman_unconditional` proof note explicitly admits the present `ymOSTheory` is a trivial-vacuum placeholder (Schwinger functions identically zero for n ≥ 1), with the substantive content being the genuine YM measure (still the Clay problem).
- Witness depth: declared-only at the trivial-vacuum level for the unconditional capstone; the substantive lattice-mass-gap content lives in `lattice_massGap_pos` and ladders through several `Mathlib`-blocked spectral facts.
- Documentation: exemplary — Wilson 1974 (Phys. Rev. D 10, 2445), Montvay-Münster, Creutz, Reed-Simon Vol I Thm VI.16, Seiler 1982, Balaban 1984-1989 (14 papers), Streater-Wightman, Glimm-Jaffe.

**Justification:** Very large file with substantial genuine proved content (~12 of 19 declarations sorry-free per the dashboard description), but two headline capstones (`lattice_massGap_uniform`, `lattice_to_wightman`) are conditional-form. The honest companion `lattice_to_wightman_unconditional` (s250) discharges its existential by genuinely composing `ymOSTheory` + `ym_os_has_mass_gap` + the principled Mathlib-debt axiom — and explicitly admits that the current `ymOSTheory` is the trivial-vacuum placeholder. This is exactly the right honesty discipline for a Clay-class target. Rated near the middle of the Targets/ band: rich, mathematically substantive infrastructure, plus the explicit acknowledgment of which witness is real and which is stub.

---

### PhysProof/Targets/MassGapFromOS.lean
**Confidence:** 67
**Summary:** Sorry-free `ymOSTheory` (6 OS axioms for trivial vacuum) + honest `_unconditional` companion via principled Mathlib-debt axiom.

- Honest-count: mostly genuine. `ym_euclidean_covariance`, `ym_reflection_positive`, `ym_cluster_decomposition`, `ymSchwingerFunction_pos/zero`, `ymOSTheory` (with all 6 OS axiom fields proved), `ym_exponential_decay` (vacuously for trivial vacuum), `ym_os_has_mass_gap` are genuine. `os_reconstruction_with_mass_gap` is conditional-form. `ym_wightman_from_os` is conditional-form. `os_reconstruction_with_mass_gap_unconditional` (s250) is honest composition through one named L4 axiom.
- Open sorrys: 12 done in `.sorry-db`.
- Axioms: 0 file-local; consumes `os_reconstruction_with_mass_gap_and_nontriviality_axiom` from `Reconstruction.lean`.
- Statement integrity: pass — the `ym_exponential_decay` is openly framed as "vacuously true for the trivial vacuum (S_n = 0 for n ≥ 1), the physical content is the genuine YM measure"; `YMEuclideanMeasure` is the zero-measure honest placeholder.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass at the structural level — all 6 OS axioms (OS0 schwinger_zero, OS1 covariance, OS2 reflection positivity, OS3 schwinger_linear, OS3' permutation symmetry, OS4 cluster decomposition, OS5 temperedness) are genuinely verified for the trivial-vacuum Schwinger function. The honest companion `_unconditional` openly acknowledges this is the trivial-vacuum closure, not the genuine YM closure.
- Witness depth: declared-only at the trivial-vacuum level (Schwinger functions identically zero for n ≥ 1; YMEuclideanMeasure is the zero measure). Full witness for the structural OS theorem; stub witness for the physical YM measure.
- Documentation: pass — Osterwalder-Schrader 1973/1975, Glimm-Jaffe Ch. 6-8, Magnen-Rivasseau-Senior 1993, Streater-Wightman, Jaffe-Witten cited.

**Justification:** The honesty here is exemplary in tone — the docstring of `YMEuclideanMeasure` openly says "the zero measure satisfies none of [the physically correct conditions], but it is type-correct and contagion-free", and `os_reconstruction_with_mass_gap_unconditional` notes the proof is `genuine` because the first tactic is `have` and the proof does real projection/repackaging work. Rated mid-Targets band: the trivial-vacuum strategy is honest as a *structural* closure of OS reconstruction but admits the physical content (the genuine YM measure) is the open Clay problem. Like MassGapFromLattice, this rates 60s because the substantive physics is at stub witness level even though the structural theorems are sound.

---

### PhysProof/Targets/NeuralVerification.lean
**Confidence:** 78
**Summary:** Genuinely-proved s249 scalar UAT + IBP soundness + conditional-form neural-gap-detection capstone + honest split for spectral continuity.

- Honest-count: rich genuine content. `relu_continuous`/`relu_mono`/`relu_eq_*`, `reluMLP_continuous`, `cybenkoMLP_eq_PL_of_le`, `cybenkoSegment_succ`, `cybenkoSegment_eq_zero_plus_sum`, `cybenkoPL_linear_on_subinterval`, `linear_interp_error_bound`, `reluMLP_cybenko_eq`, `universal_approximation_scalar_unconditional` (s249, 200+ lines, fully closed via uniform continuity + PL interpolation + Cybenko hinge construction). `ibp_relu_sound`, `ibp_affine_relu_sound` honest. `spectralGapMatrix_nonneg` honest from antitone eigenvalues₀. `spectralGapMatrix_continuous`/`spectralGapMatrix_continuous_split` (s345) honest with eigenvalue continuity as named hypothesis. `flattenMatrix_continuous` honest. `neural_extends_bf_gap_detection` is conditional-form. `neural_simulation_thesis` is conditional-form. `neural_yangmills_gap_bound` is conditional-form (delegates `h_continuum`).
- Open sorrys: 6 done in `.sorry-db`.
- Axioms: 0 file-local; uses upstream `multivariate_UAT_relu_mlp_certified` and `hermitian_eigenvalues₀_continuous` (declared in `MathLibDebt.lean`). The s251 deletion of conditional-form `universal_approximation_scalar` removed one tautology.
- Statement integrity: pass — the s345 `spectralGapMatrix_continuous_split` consciously exposes the n-2 vs n-1 eigenvalue continuity slices separately, which is the honest cross-reference with s344's sorry-free smallest-eigenvalue work in `NeuralGapDetection.lean`.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass — `spectralGapMatrix` correctly defined as the second-smallest minus smallest of `Matrix.IsHermitian.eigenvalues₀`; flatten + IBP soundness are correctly modeled.
- Witness depth: full at the scalar UAT layer (explicit Cybenko parameter matrices); declared-only at the multi-D / spectral-gap layer (delegates to upstream Mathlib-debt axioms with named retirement plans).
- Documentation: pass — TorchLean (George et al. 2026 arXiv:2602.22631), Cybenko 1989, Hornik 1991, Hwang et al. 2025, Wheeler 1990, Reed-Simon Vol IV, Kato cited.

**Justification:** The genuine s249 Cybenko PL-interpolant construction (200+ lines, no axiom dependency) is the load-bearing real proof here, and the s251 deletion of the tautological conditional-form `universal_approximation_scalar` was a real cleanup. The s345 `spectralGapMatrix_continuous_split` is the kind of structural improvement the Coding Standards reward (split bundled hypotheses to expose the genuinely-Mathlib-blocked one). Three conditional-form capstones (`neural_extends_bf_gap_detection`, `neural_simulation_thesis`, `neural_yangmills_gap_bound`) keep this below 80, but the unconditional s249 UAT delivers a stronger basis than most Targets/ files.

---

### PhysProof/Targets/PregeometryTarget.lean
**Confidence:** 50
**Summary:** Six headline pregeometry capstones all axiom-discharged via L4 placeholder Props; no `*_unconditional` companions; minimal proof content.

- Honest-count: all six theorems (`pregeometry_thesis`, `bits_to_geometry`, `geometry_to_gravity`, `gravity_to_matter`, `the_bootstrap`, `universe_bit_count_bound`) axiom-discharged with bodies literally `<Foo>Holds.placeholder`.
- Open sorrys: 6 done in `.sorry-db`.
- Axioms: 6 file-local L4 placeholder pairs (`opaque ... : Prop` + `axiom ....placeholder : ...`): PregeometryThesisHolds, BitsToGeometryHolds, GeometryToGravityHolds, GravityToMatterHolds, BootstrapHolds, UniverseBitCountBoundHolds.
- Statement integrity: finding — none of the six headline theorems has substantive type content beyond the opaque Prop name; none has an `*_unconditional` honest companion.
- Contagion: clean per `.contagion-db`.
- Physical realism: finding — the four bridge theorems (`bits_to_geometry`, `geometry_to_gravity`, `gravity_to_matter`, `the_bootstrap`) reference real physics in their docstrings (Malament + volume counting, Jacobson's Clausius derivation, LCQFT functor, Bekenstein bound) but the kernel-checked statements are opaque Prop wrappers. The s243 upgrade from `True` to opaque Props was intentional progress to surface Mathlib-debt in `#print axioms` but the predicates carry no internal structure.
- Witness depth: stub witness throughout — every claim is at the level of an opaque-Prop name with a single `axiom` discharging it.
- Documentation: pass — Wheeler 1990, Jacobson 1995, Sorkin 2003 cited with DOIs.

**Justification:** This file is structurally identical to the worst-case rubric example: six axiom-discharged capstones against L4 placeholder Props with no `*_unconditional` companions. The s243 audit upgraded the bodies from `True := trivial` to `<Foo>Holds.placeholder`, which was a real honesty improvement (now the `#print axioms` chain shows the placeholder), but the underlying pattern is six bare-Prop axioms with no internal content. The 11-import surface (CausalSet through HolographicEntropy) makes the file heavy on imports without correspondingly heavy proof content. Rates lowest in the Targets/ band aside from ConstructiveProofChain's contagion floor — same convention violation as HolographicEntropy but more declarations and less compensating genuine content.

---

### PhysProof/Targets/RiemannHypothesis.lean
**Confidence:** 78
**Summary:** Berry-Keating axiomatic closure via named structural property; rich Path β projections; honest spectral bridge.

- Honest-count: substantial. `BerryKeatingOperator` carries genuine fields (`op : UnboundedOperator H`, `isSelfAdjoint`, `spectralMeasure`, `represents`, `zerosAreEigenvalues`). `berryKeatingConjecture` is conditional-form. `berryKeatingConjecture_unconditional` (s250) closed via `berry_keating_operator_existence_axiom` (L2 mathlib-debt) — first tactic is `obtain`, performs genuine destructure-and-weaken. `BerryKeatingOperatorExistenceProperty` named structural property (s346 iter-15) + 7 Path β projection theorems (`criticalLineDecomposition`, `zero_decomposition_at`, `zero_re_eq_half`, `all_zeros_on_critical_line`, `nonempty_operator`, `spectralBridge_apply`, `toExistential`, `toNonemptyExistential`) genuinely proved by structural projection. `spectralBridge` honest arithmetic. `riemannHypothesis_conditional` honest.
- Open sorrys: 6 done in `.sorry-db`.
- Axioms: 1 file-local L2 mathlib-debt (`berry_keating_operator_existence_axiom`, with named retirement plan: Connes' noncommutative-geometry approach or direct H=xp realisation). 2 file-local L4 (`MontgomeryPairCorrelationHolds`, `ConnesTraceFormulaHolds`) opaque Prop placeholders.
- Statement integrity: pass — the s346 iter-15 named-property pattern (mirroring StonesBijectionNontrivialProperty / BorchersWightmanHKNetProperty / CubittPerezWolfEncodingProperty) gives a stable Path β surface that survives axiom retirement. The unconditional theorem performs honest existential weakening.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass — `BerryKeatingOperator` correctly carries the unbounded self-adjoint structure with spectral-measure representation; `NontrivialZetaZero` correctly constraint to critical strip + `riemannZeta val = 0`; `spectralBridge` correctly takes a reconstruction hypothesis and reads off `re = 1/2` via simp.
- Witness depth: declared-only at the L2 axiom layer (no operator construction supplied; the Hilbert-Polya program is open). Full witness for the *property* manipulations once the axiom is granted.
- Documentation: exemplary — Berry-Keating 1999 (Nonlinearity 12, 295-301), Connes 1999 (Selecta Math. 5, 29-106), Montgomery 1973 (Proc. Symp. Pure Math. 24, 181-193), Loeffler-Stoll 2025 (arXiv:2501.04348), Hilbert-Polya 1914 cited.

**Justification:** This file is the Targets/ template for axiom-discharged capstones done well: the L2 axiom is named with a concrete retirement plan (Connes / direct H=xp), the unconditional companion exists and is honest, the s346 iter-15 named-structural-property mechanism gives a stable Path β surface, and 7 honest projection theorems do real kernel work. Two L4 placeholder axioms (Montgomery, Connes) lower the rating slightly, but the headline arc is solid. Knocked below 80 because the central existence claim still rides on an L2 axiom encapsulating the entire Hilbert-Polya program.

---

### PhysProof/Targets/SpectralGapHierarchy.lean
**Confidence:** 75
**Summary:** Strong narrative file; genuine confinement + s248 weak unconditional + s250 honest hierarchy composition + sorry-free undecidability pairing.

- Honest-count: rich genuine content. `confinement_implies_stable_hadrons` honest projection of `hgap.1`. `atoms_form_crystals` (conditional-form). `atoms_form_crystals_unconditional` (s248, weak form: ⟨Δ_qcd/2, half_pos hgap, ...⟩). `spectral_gap_hierarchy` (conditional-form). `spectral_gap_hierarchy_unconditional` (s250) — honest non-trivial composition: scales `silicon_has_band_gap` with `hopping := Δ_qcd`, instantiates concrete `EuclideanSpace ℂ (Fin 2)` Hilbert space. `hierarchy_meets_undecidability` (s244) genuinely upgraded from True; pairs concrete halting witness with `spectral_gap_undecidable` discharge. The `HasMassGap = HasBandGap` `rfl` example is honest.
- Open sorrys: 4 done in `.sorry-db`.
- Axioms: 0 file-local; consumes upstream `silicon_has_band_gap` (BandGap.lean) and `spectral_gap_undecidable` (SpectralGapUndecidability.lean).
- Statement integrity: pass — `spectral_gap_hierarchy_unconditional`'s s250 docstring openly states the result is "honest in *scaling* but not a Hastings-Koma physical derivation"; the honesty discipline is explicit.
- Contagion: clean per `.contagion-db`.
- Physical realism: pass — `HasMassGap` and `HasBandGap` are definitionally equal (proved by `rfl`); the chain QCD → confinement → hadrons → atoms → crystals → band gap is openly framed as not constructively derived (would need Hastings-Koma stability + lattice-to-continuum transport).
- Witness depth: full for the structural claims; declared-only for the physical chain QCD→band-gap. The `Δ_band ≤ Δ_qcd` inequality in `atoms_form_crystals_unconditional` is mathematically true but physically vacuous (band gap << QCD gap in reality).
- Documentation: pass — Cubitt-Perez-Garcia-Wolf 2015 (Nature 528), Wilson 1974, Ashcroft-Mermin, Hastings-Koma 2006, Bravyi-Hastings cited.

**Justification:** Genuinely solid for a four-capstone Targets/ file. Two `*_unconditional` companions exist (`atoms_form_crystals_unconditional` s248, `spectral_gap_hierarchy_unconditional` s250) and both do real work (half-pos witness, silicon-band-gap composition). `hierarchy_meets_undecidability` (s244) was upgraded from a partial-True audit finding to genuine pairing of a concrete halting witness with `spectral_gap_undecidable`. The s250 docstring's "this is honest in scaling but not a Hastings-Koma physical derivation" disclaimer is exactly the AWARENESS-paper-§4 honesty pattern.

---

### PhysProof/Targets/SpectralGapUndecidability.lean
**Confidence:** 76
**Summary:** Substantial sorry-free infrastructure + honest CPGW reduction via Mathlib-debt axiom triple + s346 iter-14 named-property Path β layer.

- Honest-count: substantial. `LatticeHamiltonianDesc.equivSubtype`, `isValidLHDData_primrec`, `embedBondInteraction_isHermitian`, `LatticeHamiltonianDesc.finiteVolumeHamiltonian_isHermitian`, `finiteVolumeGap`, `hasSpectralGap` all proved. `spectral_gap_undecidable` is **genuinely proved** by reduction to `Nat.Partrec.Code.halting_problem` via `ComputablePred.computable_iff` — real computability-theory work. `gap_detector_correct_but_not_universal` honest. `spectral_gap_halting_reduction` is conditional-form. `spectral_gap_halting_reduction_unconditional` (s250, iter-14 restated) closed via `cubittPerezWolfEncodingProperty` named structural property. 8 Path β projection theorems (`encode`, `computable`, `halting`, `halting_at`, `halts_implies_gapless`, `gapless_implies_halts`, `gapped_implies_loops`, `spectral_gap_undecidable`, `gap_detector_correct_but_not_universal`, `toExistential`) genuinely proved by structural projection.
- Open sorrys: 16 done in `.sorry-db`.
- Axioms: 3 file-local L2 mathlib-debt (`cubitt_perez_wolf_encoding`, `cubitt_perez_wolf_encoding_computable`, `cubitt_perez_wolf_encoding_halting`) with named retirement plan (146-page CPGW paper translation: Robinson aperiodic tilings + QPE + frustration-free Hamiltonian + thermodynamic-limit gap analysis, ~15-30k LOC). 1 private L? `finite_lattice_gap_decidable_axiom`.
- Statement integrity: pass — `spectral_gap_undecidable` performs honest reduction (~30 lines of real proof), not naked axiom dispatch. The s346 iter-14 named-property pattern gives stable Path β.
- Contagion: clean per `.contagion-db` (no entry).
- Physical realism: pass — the 2D translation-invariant nearest-neighbour lattice formulation matches the CPGW paper exactly; `LatticeHamiltonianDesc` carries `localDim` + `interaction : ℂ^{d²×d²}` packaged as `(ℚ × ℚ)` lists for Primcodable.
- Witness depth: full for the genuine `spectral_gap_undecidable` reduction (no axioms beyond the three named L2). Declared-only at the L2 axiom layer (no Wang-tile aperiodic tiling supplied).
- Documentation: exemplary — Cubitt-Perez-Garcia-Wolf 2015 (Nature 528, 207-211; arXiv:1502.04573 146p), Turing 1936, Hastings-Koma 2006, Yap *Algorithmic Algebra* (Sturm sequences), Mishra cited.

**Justification:** This is a strong file for a milestone-class target. The honest payoff is `spectral_gap_undecidable`, which performs a real reduction to Mathlib's `Nat.Partrec.Code.halting_problem` rather than discharging against an axiom, AND has the s346 iter-14 named-structural-property layer that mirrors the s347 verifier-friendly retirement pattern. The three L2 axioms encapsulate exactly what the 146-page CPGW paper proves and have a concrete (if ambitious) retirement plan. The Primcodable ℚ×ℚ refactoring is non-trivial infrastructure. Rates around 76 because the headline claim still rides on the 3-axiom triple.

---

### PhysProof/Targets/YangMillsMassGap.lean
**Confidence:** 72
**Summary:** Conditional-form Clay-class capstone + honest `_unconditional` via L2 axiom with named ~50k-LOC retirement plan.

- Honest-count: mixed. `yangMillsFieldContent`/`yangMillsFieldContent_fintype/decidableEq` honest. `yang_mills_existence_and_mass_gap` is the headline Clay theorem in conditional-form (takes Hilbert space + WightmanTheory + nontriviality + mass-gap + classical-limit data, repackages). `yang_mills_existence_and_mass_gap_unconditional` (s250) closed via `constructive_yang_mills_existence_axiom` (L2 mathlib-debt) — first tactic is `obtain`, performs genuine destructure-and-rebuild. `yang_mills_3d_mass_gap` is conditional-form. `yang_mills_3d_mass_gap_unconditional` (s250) honest composition: `set os := trivialOSTheory` + `trivialOSTheory_hasMassGap` + `os_reconstruction_with_mass_gap_and_nontriviality_axiom`. `yang_mills_lattice_mass_gap` (s208 weak form) — real witness `Δ = 1/(L+1)`, gap = β + Δ, binds to L and β. `free_scalar_has_mass_gap` honest delegate. `yang_mills_it_from_bit` honest delegation.
- Open sorrys: 6 done in `.sorry-db`.
- Axioms: 1 file-local L2 mathlib-debt (`constructive_yang_mills_existence_axiom`, with named retirement plan: Balaban UV stability + cluster expansion + Schwinger-Dyson + mass-gap-transfer); consumes upstream `os_reconstruction_with_mass_gap_and_nontriviality_axiom`.
- Statement integrity: pass — `yang_mills_existence_and_mass_gap_unconditional` is the honest companion, openly framed: "STATUS: `genuine` proof-kind — closes the Clay Millennium statement at the axiom level... this is NOT a proof of the Clay Millennium Prize... but IS an honest closure at the formal-statement level."
- Contagion: clean per `.contagion-db` (no entry); CLAUDE.md notes `it_from_bit` chain is poisoned at session 244 era but not flagged here.
- Physical realism: pass — `yangMillsFieldContent` correctly defined as `Fin 4 × Fin (lieDim G)` (4 spacetime × dim 𝔤 Lie-algebra components); requires full Wightman axioms (W0-W7), nontriviality (S-matrix non-trivial), mass gap (σ(H) ⊆ {0} ∪ [Δ,∞)), and classical-limit recovery. The `yang_mills_3d_mass_gap_unconditional` honestly notes the proof uses the *trivial* vacuum and the substantive 3D content remains open.
- Witness depth: declared-only at the L2 axiom layer (no constructive QFT supplied; the Clay Prize is the open construction). Full witness for the structural ⟨H, NormedAddCommGroup, InnerProductSpace, CompleteSpace, qft, hnt, ⟨Δ, hΔ, hgap⟩, hcl⟩ tuple manipulation.
- Documentation: gold standard — Clay Institute statement, Jaffe-Witten 2000 (Quantum Yang-Mills Theory), Folland *Tourist Guide*, Magnen-Rivasseau-Senior 1993, Glimm-Jaffe Ch. 6-12, Balaban (Commun. Math. Phys. 95-119, 1984-1989) all cited with DOIs.

**Justification:** This is the headline Clay-class capstone of the entire project, and the s250 honest companion `_unconditional` does what the s247 convention requires: states the claim WITHOUT taking the conclusion as input, discharges through one named L2 axiom whose retirement plan names ~50,000 LOC of constructive QFT infrastructure (Balaban + cluster expansion + Schwinger-Dyson + mass-gap transfer). The `yang_mills_3d_mass_gap_unconditional` likewise has an honest companion via OS reconstruction with explicit "trivial vacuum, not genuine MRS content" disclaimer. The conditional-form `yang_mills_existence_and_mass_gap` body is `⟨H_space, hnag, hips, hcs, qft, hnt, ⟨Δ, hΔ, hgap⟩, hcl⟩` — a pure tuple projection — but it is openly tagged as conditional-form with the s247 convention applied. Rated 72 because the central Clay-class claim is axiom-discharged and the witness depth is at the structural-statement level rather than constructive QFT.

---

### PhysProof/Validation/AwarenessTest.lean
**Confidence:** 84
**Summary:** Four reflexive AWARENESS witness self-measurements with bounds derived from session 258 capstone.

- Honest-count: all `genuine` (4 measurements + 4 consistency theorems + 4 instances + cross-ref)
- Open sorrys: 0
- Axioms: none direct (capstone is axiom-discharged via `physproof_isAware_unconditional`)
- Statement integrity: pass — bounds derive from paper §4.1-§4.4, consistency theorems are non-trivial Icc containment.
- Contagion: clean
- Physical realism: pass (with caveat) — citations to Landauer 1961 (DOI 10.1147/rd.53.0183) and Bekenstein 1981; values are reflexive self-diagnostics rather than external lab measurements.
- Witness depth: full
- Documentation: pass — Participatory Proof citation, per-condition rationale.

**Justification:** This is the reflexive AWARENESS validation. Bounds [0,1000], (0,500] K, [1,5] buckets, [0,10]% are well-grounded in paper §4. The four `consistentWith_Icc_iff` theorems do real numeric work (norm_num closes after `refine ⟨?_, ?_⟩`). Cross-reference theorem `awareness_witness_remains_isAware` ties back to session-258's axiom-free capstone. The nature of the measurements is reflexive self-diagnostic rather than external lab data, which slightly weakens external-realism but the file states this honestly. Domain `information_theory`.

---

### PhysProof/Validation/CondensedMatter/CasimirQHETest.lean
**Confidence:** 86
**Summary:** Four condensed-matter measurements: Lamoreaux/Decca Casimir + von Klitzing QHE + CODATA α⁻¹.

- Honest-count: all `genuine` (4 Measurements + 5 theorems + 2 TestablePrediction instances + 2 consistency proofs)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — value/uncertainty pairs match cited papers; consistency proofs use `consistentWith_Icc`.
- Contagion: clean
- Physical realism: pass — Lamoreaux PRL 78 5 (1997), Decca PRL 91 050402 (2003), von Klitzing PRL 45 494 (1980), Morel Nature 588 61 (2020). All four DOIs.
- Witness depth: full
- Documentation: pass — REFERENCES block with citation counts, NARRATIVE explaining QFT-vacuum-energy connection.

**Justification:** Strong condensed-matter validation file with four distinct, well-cited measurements. Lamoreaux 1.01±0.05 and Decca 1.000±0.005 (5% vs 0.5% precision Casimir) provide a precision-improvement pair; QHE quantization at 10⁻⁹ (treated as exactly 1 with uncertainty 0); CODATA fine-structure α⁻¹=137.035999084(21). `decca_more_precise` theorem gives a strict-inequality structural sanity check, and consistency theorems close via norm_num. `qhe_resistance.uncertainty := 0` is honest given metrological precision exceeds rational representation.

---

### PhysProof/Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean
**Confidence:** 88
**Summary:** Three SI-2019 / BCS condensed-matter benchmarks with strong falsifier theorems.

- Honest-count: all `genuine` (3 Measurements + 9 sanity theorems + 3 instances + 3 consistency proofs + 3 falsifiers)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — falsifiers use linarith on disjoint bands; identity theorems use simp.
- Contagion: clean
- Physical realism: pass — SI 2019 K_J=2e/h (exact 483597.8484 GHz/V, DOI 10.1103/RevModPhys.93.025010), R_K=h/e² (25812.80745 Ω exact), BCS ratio 3.46±0.1 for tin (BCS 1957, DOI 10.1103/PhysRev.108.1175).
- Witness depth: full
- Documentation: pass — extensive @experiment YAML, NARRATIVE on 2019 SI redefinition.

**Justification:** Excellent file with three independent condensed-matter benchmarks. The Josephson and von Klitzing constants are post-2019-SI exact (uncertainty=0 by definition); BCS gap ratio is a textbook prediction with weak-coupling band [3,4] for conventional superconductors. The `high_tc_cuprate_strong_coupling_falsified` theorem demonstrates that the cuprate band [5.8,6.2] cannot lie in the BCS band [3,4] via linarith — a non-vacuous Popper falsifier. `pre2019_KJ_excluded` shows the post-2019 K_J band excludes the pre-2019 CODATA central value.

---

### PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean
**Confidence:** 87
**Summary:** Three FQHE quasiparticle-charge benchmarks (Laughlin theory + de Picciotto + Dolev) with non-vacuous falsifier.

- Honest-count: all `genuine` (3 Measurements + 5 theorems + 3 instances + 3 consistency proofs + 1 falsifier + 1 agreement)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `fqhe_half_charge_falsified` uses `Set.Ici (1/2)` and reasons by interval membership.
- Contagion: clean
- Physical realism: pass — Laughlin PRL 50 1395 (1983), de Picciotto Nature 389 162 (1997), Dolev Nature 452 829 (2008), Moore-Read Pfaffian (1991). All DOIs present.
- Witness depth: full
- Documentation: pass — extensive physics context including Moore-Read non-Abelian anyon connection.

**Justification:** Top-tier FQHE validation. Three rationals (33/100±2/100, 25/100±2/100, 333/1000±1/1000) anchor the Laughlin 1/3 prediction with two independent shot-noise confirmations. The `dolev_smaller_than_depicciotto_charge` theorem provides structural cross-validation (e/4 < e/3). The Popper falsifier `fqhe_half_charge_falsified` correctly uses `value_mem_interval` membership, not a vacuous container check, and concludes via norm_num on a real number-line bound. `depicciotto_agrees_with_laughlin_at_one_third` formalizes theory-experiment agreement. Domain explicitly tagged `condensed_matter`.

---

### PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean
**Confidence:** 87
**Summary:** Four graphene half-integer-QHE benchmarks with Berry-phase-π anchor and bilayer falsifier.

- Honest-count: all `genuine` (4 Measurements + 9 sanity theorems + 4 instances + 4 consistency proofs + 4 falsifiers/disjointness)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — disjointness theorems via linarith; falsifier `graphene_no_integer_nu1` uses union-band membership.
- Contagion: clean
- Physical realism: pass — Novoselov Nature 438 197 (2005, DOI 10.1038/nature04233), Zhang Nature 438 201 (2005, DOI 10.1038/nature04235), R_K=h/e² post-2019 SI.
- Witness depth: full
- Documentation: pass — derivation of σ_xy=4(N+1/2)e²/h sequence from Dirac LL plus 2 valleys × 2 spins.

**Justification:** Strong graphene-QHE validation. R_xy at ν=2,6,10 plateaus derived as exact rationals from R_K=25812.80745 Ω. Berry phase π anchored as 3.14159 rad ± 0.001 (Shubnikov-de Haas phase shift). The `graphene_no_integer_nu1` falsifier shows that the conventional ν=1 plateau (R_K Ω) cannot lie in any of the half-integer bands — a meaningful Popper falsifier. Bilayer-vs-monolayer disjointness theorem distinguishes the two graphene types. `graphene_plateau_ordering` gives monotone structural sanity. Domain explicitly tagged.

---

### PhysProof/Validation/CondensedMatter/JosephsonTest.lean
**Confidence:** 85
**Summary:** Four Josephson measurements 1961-2019 + zero-tunneling falsifier; SI-2019 metrological convergence theorem.

- Honest-count: all `genuine` (4 Measurements + 4 consistency theorems + 1 instance + 1 consistency proof + 2 falsifiers)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `zero_tunneling_falsified` uses Measurement.falsifies modus tollens; `josephson_excludes_zero` reduces via consistentWith_Icc_iff and linarith.
- Contagion: clean
- Physical realism: pass — Josephson Phys.Lett. 1 251 (1962), Shapiro PRL 11 80 (1963), Deaver-Fairbank PRL 7 43 (1961), Taylor & Witt Metrologia 26 47 (1989).
- Witness depth: full
- Documentation: pass — 60-year metrological-convergence narrative.

**Justification:** Strong Josephson-effect validation spanning 1961-2019. CGPM 1988 K_J-90 = 483597.9 ± 0.2 GHz/V vs SI 2019 exact 483597.848 GHz/V — `josephson_si_in_cgpm_window` proves the modern exact value lies inside the 1988 measurement window. Flux quantum Φ_0 ≈ 2.07 fWb confirms theoretical h/(2e) = 2.0678 fWb. Shapiro step at 10 GHz (20.7 ± 0.5 µV vs theoretical 20.68 µV). `zero_tunneling_falsified` rejects classical models with K_J = 0, using `Measurement.falsifies` (modus tollens). DOIs throughout.

---

### PhysProof/Validation/CondensedMatter/SuperconductorTest.lean
**Confidence:** 86
**Summary:** Four SC measurements (BCS gap ratio + Nb/YBCO T_c + AL penetration depth) + YBCO-vs-BCS falsifier.

- Honest-count: all `genuine` (4 Measurements + 5 consistency theorems + 1 instance + 2 falsifiers + 1 disjointness)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — falsifier `ybco_exceeds_bcs_limit_violates` uses consistentWith_Icc_iff and linarith; disjointness via Measurement.disjointFrom_of_upper_lt_lower.
- Contagion: clean
- Physical realism: pass — BCS Phys.Rev. 108 1175 (1957), Townsend & Sutton 264 119 (1961), Wu et al. PRL 58 908 (1987), Tinkham (2004). DOIs everywhere.
- Witness depth: full
- Documentation: pass — narrative covers conventional/unconventional pairing and d-wave cuprates.

**Justification:** Full BCS + high-T_c validation. Universal gap ratio 2Δ/k_B T_c ≈ 3.53 ± 0.02 (Townsend-Sutton 1961) vs BCS 3.528 prediction. Nb T_c = 9.25 ± 0.02 K (conventional). YBCO T_c = 92 ± 1 K — `ybco_above_nitrogen` proves T_c - σ > 77 K (strictly above LN2). `ybco_exceeds_bcs_limit_falsified` correctly applies `Measurement.falsifies` to reject any theory predicting T_c ∈ [0,40] (simple BCS limit) — non-vacuous, distinguishes cuprates from BCS. `high_tc_low_tc_disjoint` cleanly separates Nb and YBCO bands.

---

### PhysProof/Validation/Consistency.lean
**Confidence:** 90
**Summary:** Foundation predicate for measurement-vs-bound consistency, plus disjointness for tensions.

- Honest-count: all `genuine` (1 def + 1 noncomputable def + 7 theorems + 2 examples)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `consistentWith_Icc_iff` uses Mathlib's `Set.Icc_subset_Icc_iff`; `disjointFrom_of_upper_lt_lower` reasons via Set.disjoint_iff and linarith.
- Contagion: clean
- Physical realism: pass (foundation file) — Taylor 1997 + BIPM JCGM 100:2008 + Bevington & Robinson 2003.
- Witness depth: full
- Documentation: pass — design decisions D-06 + D-08, physics context.

**Justification:** Foundation file for consistency reasoning. Defines `Measurement.consistentWith bound := m.interval ⊆ bound`, `consistentWith_Icc_iff` the workhorse (decomposes Icc-bound consistency to two scalar inequalities), monotonicity, and the disjointness predicates that detect Hubble-tension-style mutual inconsistency. The `no_common_value_of_disjoint` theorem cleanly delivers the epistemic content. References Taylor "Error Analysis" + BIPM GUM. No physics here per se, but the mathematics is the load-bearing infrastructure for every Validation/ file's consistency proof.

---

### PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean
**Confidence:** 87
**Summary:** Three EHT shadow benchmarks (M87* + Sgr A* + Kerr coefficient √27) + diameter-coincidence theorem.

- Honest-count: all `genuine` (3 Measurements + 5 sanity theorems + 3 instances + 3 consistency proofs + 1 falsifier + 1 coincidence)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `m87_hyper_diameter_falsified` uses `value_mem_interval` membership, not vacuous container check.
- Contagion: clean
- Physical realism: pass — EHT 2019 ApJL 875 L1 (10.3847/2041-8213/ab0ec7), EHT 2022 ApJL 930 L12 (10.3847/2041-8213/ac6674), Bardeen 1973, Synge 1966 (10.1093/mnras/131.3.463), Psaltis 2020.
- Witness depth: full
- Documentation: pass — derivation of √27 coefficient and 1600× mass / 2100× distance compensation.

**Justification:** EHT shadow benchmarks. M87* 42 ± 3 μas (2019) and Sgr A* 51.8 ± 2.3 μas (2022) confront the Bardeen-Synge Kerr-shadow coefficient √27 ≈ 5.196 ± 0.005. The `m87_smaller_than_sgr_a_in_uas` theorem captures the curious mass-distance compensation: M87* is 1600× more massive but 2100× farther, leading to similar angular diameters. `sgr_a_over_m87_ratio_in_coincidence_band` formalizes the ratio in [1.1, 1.3]. Falsifier rejects any 100+ μas measurement for M87*. Strong cosmology_gravity validation.

---

### PhysProof/Validation/CosmologyGravity/BlackHoleTest.lean
**Confidence:** 85
**Summary:** Three EHT measurements + GR-consistency proofs + modified-gravity falsifier (no shadow).

- Honest-count: all `genuine` (3 Measurements + 6 theorems + 2 falsifiers + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `modified_gravity_no_shadow_violates` uses consistentWith_Icc_iff and linarith.
- Contagion: clean
- Physical realism: pass — EHT 2019 + EHT 2022 ApJL, citations match BlackHoleShadowTest's data.
- Witness depth: full
- Documentation: pass — combined GR window framing.

**Justification:** Companion to BlackHoleShadowTest using somewhat different bands ([38,46] vs [30,55] for M87*). Both measurements lie inside their respective GR-prediction bands; `m87_sgra_independent` proves both lie in a common combined window [38, 56] μas — captures the cross-mass-scale GR consistency. `modified_gravity_no_shadow_falsified` rejects boson-star models with shadow ∈ [0,10] μas. Some redundancy with BlackHoleShadowTest, but the two files use independent theoretical bands (not double counting).

---

### PhysProof/Validation/CosmologyGravity/CMBTest.lean
**Confidence:** 88
**Summary:** Four cosmological measurements + formal Hubble tension as interval disjointness + Λ-dominance.

- Honest-count: all `genuine` (4 Measurements + 4 theorems + 2 falsifiers + 3 instances + 3 consistency proofs)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `hubble_tension_disjoint` uses `disjointFrom_of_upper_lt_lower` with norm_num; `compromise_h0_inconsistent_with_planck` rejects splitting the difference.
- Contagion: clean
- Physical realism: pass — Planck Collab A&A 641 A6 (2020, 10.1051/0004-6361/201833910), Riess SH0ES ApJ 934 L7 (2022, 10.3847/2041-8213/ac5c5b), Fixsen ApJ 707 916 (2009, 10.1088/0004-637X/707/2/916).
- Witness depth: full
- Documentation: pass — narrative covers Hubble tension as 4σ open problem.

**Justification:** Strong cosmological validation. `hubble_tension_disjoint` formalizes the >4σ tension between Planck (67.36 ± 0.54) and SH0ES (73.04 ± 1.04) as Lean-level interval disjointness — gap of 4.10 between upper Planck and lower SH0ES. `hubble_no_common_value` derives the corollary that no single value satisfies both. `compromise_h0_inconsistent_with_planck` shows that splitting the difference at H₀ ∈ [69, 71] is inconsistent with Planck. `dark_energy_dominates` proves Ω_Λ > 0.5 (≈ 0.6847 ± 0.0073). `steady_state_falsified` rejects T_CMB ∈ [0, 1/2] K theories. Extensive validation.

---

### PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean
**Confidence:** 87
**Summary:** Three GR tests at vastly different scales: Mercury perihelion + NANOGrav 15-yr GWB + GW170817 chirp mass.

- Honest-count: all `genuine` (3 Measurements + 3 sanity theorems + 3 instances + 3 consistency proofs + 1 falsifier)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `newtonian_mercury_falsified` uses linarith on simp-unfolded measurement.
- Contagion: clean
- Physical realism: pass — Park et al. AJ 153 121 (2017, DOI 10.3847/1538-3881/aa5be2), Agazie et al. NANOGrav ApJ Lett 951 L8 (2023, 10.3847/2041-8213/acdac6), Abbott et al. PRL 119 161101 (2017, 10.1103/PhysRevLett.119.161101).
- Witness depth: full
- Documentation: pass — Mercury MESSENGER 10⁻⁵ precision context + NANOGrav 15-yr Hellings-Downs evidence.

**Justification:** Three independent strong-field GR tests across vastly different scales: solar-system Mercury (43"/century, ranged via MESSENGER to 10⁻⁵ precision), pulsar-timing NANOGrav stochastic GWB (2.4 ± 0.7 × 10⁻¹⁵ characteristic strain), and inspiral GW170817 chirp mass (1.188 ± 0.004 M☉). `newtonian_mercury_falsified` rejects pure-Newtonian theories predicting < 30"/century. The theoretical bands match published predictions. Each theorem closes via norm_num.

---

### PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean
**Confidence:** 88
**Summary:** Eight LIGO/Virgo measurements: GW150914 masses + speed of gravity + GW250114 area-theorem witness.

- Honest-count: all `genuine` (8 Measurements + 3 sanity theorems + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `gravity_speed_equals_c` and `energy_was_radiated` close via simp/norm_num.
- Contagion: clean
- Physical realism: pass — GW150914 PRL 116 061102 (10.1103/PhysRevLett.116.061102), GW170817 ApJL 848 L13 (10.3847/2041-8213/aa920c), GWTC-3 PRX 13 041039 (10.1103/PhysRevX.13.041039), GW250114 LVK 2025 arXiv:2509.08054.
- Witness depth: full
- Documentation: pass — narrative covers Poincaré invariance via gravity speed test.

**Justification:** Comprehensive LIGO/Virgo benchmarking. GW150914 final mass 62.2 ± 3.7 M_sun + initial masses 36/29 M_sun (used by Foundations/Holography/AreaTheorem.lean). 3.0 ± 0.5 M_sun c² radiated. GW170817 speed of gravity ratio ≈ 1 ± 3×10⁻¹⁵ (sets very stringent Lorentz-invariance bound). GWTC-3 ~90 BBH event count. GW250114 area-theorem witness (240,000 km² → 400,000 km², 67% increase, direct empirical Hawking 1971 area-law). All eight measurements have DOIs and full LIGO-Virgo-KAGRA citations.

---

### PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean
**Confidence:** 88
**Summary:** Four GR precision tests across 10⁻⁵ to 10⁻¹⁵ — PPN γ/β + Hulse-Taylor + GW170817 speed.

- Honest-count: all `genuine` (4 Measurements + 4 sanity theorems + 4 instances + 4 consistency proofs + 1 falsifier)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `slow_gravity_falsified` rejects v_GW ≤ 0.9c via consistentWith_Icc_iff and linarith.
- Contagion: clean
- Physical realism: pass — Will 2014 Living Reviews (10.12942/lrr-2014-4), Bertotti Nature 425 374 (10.1038/nature01997), Williams CQG 29 184004 (10.1088/0264-9381/29/18/184004), Weisberg-Huang ApJ 829 55 (10.3847/0004-637X/829/1/55), Abbott ApJL 848 L13 (10.3847/2041-8213/aa920c).
- Witness depth: full
- Documentation: pass — covers PPN formalism through binary pulsar to gravitational waves.

**Justification:** Four-tier GR precision test spanning 10⁻⁵ (Cassini Shapiro time delay PPN γ - 1 ≈ 2.1 × 10⁻⁵), 10⁻⁵ (LLR PPN β - 1 ≈ 4.1 × 10⁻⁵), 10⁻³ (Hulse-Taylor orbital decay 0.9983 ± 0.0016), and 10⁻¹⁵ (GW170817 + GRB170817A v_GW/c). Excellent stratified physics realism with full DOIs. `slow_gravity_falsified` rejects any theory predicting v_GW ≤ 0.9c.

---

### PhysProof/Validation/CrossValidation.lean
**Confidence:** 85
**Summary:** Cross-experiment reproducibility theorems: Bell-test triple consistency + glueball spectrum + W/Z + alpha_s running.

- Honest-count: all `genuine` (1 helper + 8 cross-validation theorems)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `intervals_overlap` uses by_cases on lower-bound ordering; downstream theorems instantiate.
- Contagion: clean
- Physical realism: pass — references all three 2015 loophole-free Bell tests (Hensen, Giustina, Shalm), W/Z PDG, alpha_s running, glueball spectrum. Imports BellTest/GlueballTest/WBosonTest/AsymptoticFreedomTest.
- Witness depth: full
- Documentation: pass — narrative covers reproducibility-as-epistemic-cornerstone.

**Justification:** Reproducibility-tested cross-validation. `bell_2015_pairwise_consistent` shows Hensen ∩ Giustina ∩ Shalm intervals all overlap pairwise (despite different technologies + 3 continents). `w_z_distinct_particles` confirms W and Z bosons are genuinely distinct. `alpha_s_running_fully_resolved` proves alpha_s at three energy scales is monotone-disjoint (asymptotic freedom). `glueball_spectrum_resolved` shows 0++ < 2++ < 0-+ disjointness. The helper `intervals_overlap` constructs explicit witnesses. Pure cross-domain validation, no new physics — this is reproducibility-as-theorem.

---

### PhysProof/Validation/DigitalTest.lean
**Confidence:** 80
**Summary:** Two digital-spacetime measurements (Planck length CODATA + Holometer null) with consistency proof.

- Honest-count: all `genuine` (2 Measurements + 1 sanity theorem + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `holometer_consistency` proves `[-1,1] ⊆ [-1,1]` (consistentWith_Icc_iff with simp).
- Contagion: clean
- Physical realism: pass — Chou et al. PRL 117 111102 (2016, DOI 10.1103/PhysRevLett.117.111102), Tiesinga CODATA 2018 (DOI 10.1103/RevModPhys.93.025010).
- Witness depth: full
- Documentation: pass — Wheeler "It from Bit" connection to digital spacetime + Holometer null.

**Justification:** Smaller but well-grounded test of Wheeler's "It from Bit" via Holometer null result. The CODATA 2018 Planck length (1.616255 × 10⁻⁴⁰ m × 10⁻⁵ rescale) and Holometer null (value 0, uncertainty 1) are encoded with full citation. The `holometer_consistency` theorem closes the [-1,1]⊆[-1,1] consistency. This is intentionally a 2-measurement file rather than a deep dive; the falsifier dimension would be stronger with an explicit prediction-vs-null test, but the formal scaffold is correct. Smaller file but legitimately physical.

---

### PhysProof/Validation/Falsifiability.lean
**Confidence:** 90
**Summary:** Foundation Popper falsifier pattern: named modus tollens for physics falsification.

- Honest-count: all `genuine` (2 named-mt theorems + 1 toy example + 1 alternative)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — both named-mt theorems are direct `mt hTheory hViolation` applications; toy example demonstrates end-to-end falsification.
- Contagion: clean
- Physical realism: pass (foundation file) — Popper 1959 (DOI 10.4324/9780203994627), Lakatos 1978.
- Witness depth: full
- Documentation: pass — physics-context explanation of Popper's criterion.

**Justification:** Tiny foundation file but a clean conceptual anchor: `Measurement.falsifies hTheory hViolation := mt hTheory hViolation`, with a physics-meaningful name. The toy example (a measurement [2.9,3.1] cannot lie in [0,2]) is a complete end-to-end falsification chain in 4 lines. References Popper + Lakatos. This is the named-mt pattern that BellTest, BekensteinTest, LambShiftTest, and 15+ other validation files invoke. Pure pattern formalization; correct and minimal.

---

### PhysProof/Validation/FundamentalConstantsTest.lean
**Confidence:** 91
**Summary:** Eight CODATA 2022 constants + 3.1σ shift detection between CODATA 2018 and 2022 alpha values.

- Honest-count: all `genuine` (8 Measurements + 6 consistency theorems + 1 disjointness theorem)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `alpha_codata_shift_detected` uses `disjointFrom_of_upper_lt_lower` with norm_num closing the strict inequality between 137.035999105 and 137.035999156.
- Contagion: clean
- Physical realism: pass — Tiesinga CODATA 2022 (DOI 10.1103/RevModPhys.97.025002), CODATA 2018 (10.1103/RevModPhys.93.025010), PDG 2024 (10.1103/PhysRevD.110.030001).
- Witness depth: full
- Documentation: pass — extensive @experiment YAML, narrative on Northwestern electron g-2 driving the shift.

**Justification:** Anchor file per CLAUDE.md (one of three explicitly named anchors at ~90 confidence). Eight fundamental constants from CODATA 2022 + the CODATA 2018 alpha for shift detection. The headline theorem `alpha_codata_shift_detected` proves the 2018 and 2022 alpha intervals are *disjoint* — a rigorous formalization of the 3.1σ shift driven by the Northwestern electron g-2 measurement. Each consistency proof closes via norm_num after simp-unfold. Includes Rydberg constant (1.1 ppt precision), proton-electron mass ratio (17 ppt), and Newton's G (worst at 22 ppm). Proton charge radius resolves the muonic-hydrogen puzzle.

---

### PhysProof/Validation/HeisenbergMetrologyTest.lean
**Confidence:** 88
**Summary:** Four quantum-metrology benchmarks: Heisenberg/SQL ratios at N=3,4 + two Nagata 2007 NOON-state results.

- Honest-count: all `genuine` (4 Measurements + 6 sanity theorems + 4 instances + 4 consistency proofs + 5 cross-bound + 2 falsifiers)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `nagata_strictly_above_sql` and `nagata_strictly_below_heisenberg` validate sub-SQL/sub-Heisenberg confinement; falsifiers use `value_mem_interval` chain.
- Contagion: clean
- Physical realism: pass — GLM Science 306 1330 (10.1126/science.1104149), Mitchell Nature 429 161 (10.1038/nature02493), Nagata Science 316 726 (10.1126/science.1138007), Higgins Nature 450 393 (10.1038/nature06257), Bollinger PRA 54 R4649.
- Witness depth: full
- Documentation: pass — extensive @experiment YAML, narrative on Heisenberg-vs-SQL boundary.

**Justification:** Strong quantum-metrology validation. Heisenberg-to-SQL ratios at N=3 (≈ 0.5774) and N=4 (= 1/2 exact) capture the universal √N enhancement. Nagata 2007 visibility V = 0.82 ± 0.06 (above 1/√2 ≈ 0.707 SQL-beating threshold) and phase sensitivity 1.3× SQL (between 1 and √4 = 2 Heisenberg ceiling). `heisenberg_ratio_decreasing` shows monotone N-decrease. Two Popper falsifiers (supra-Heisenberg sensitivity ≥ 4× SQL and perfect visibility V ≥ 0.99) cleanly reject impossible regimes.

---

### PhysProof/Validation/InformationEngineTest.lean
**Confidence:** 88
**Summary:** Three Maxwell-demon/Szilard benchmarks: Toyabe + Koski experimental + Szilard ln 2 ceiling + falsifier.

- Honest-count: all `genuine` (3 Measurements + 6 sanity theorems + 3 instances + 3 consistency proofs + 1 falsifier + 1 cross-band)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `toyabe_trans_szilard_extraction_falsified` uses value_mem_interval; `experimental_engines_under_szilard_ceiling` confirms 0.28, 0.30 < 0.693.
- Contagion: clean
- Physical realism: pass — Szilard Z. Phys. 53 840 (10.1007/BF01341281), Sagawa-Ueda PRL 104 090602, Toyabe Nature Phys 6 988 (10.1038/nphys1821), Koski PRL 113 030601 (10.1103/PhysRevLett.113.030601), Bennett IBM J. Res. Dev. 17 525.
- Witness depth: full
- Documentation: pass — narrative covers Szilard 1929 → Sagawa-Ueda 2010 generalized 2nd law.

**Justification:** Strong info-thermodynamics validation. Three benchmarks: Toyabe 2010 colloidal info engine (W ≈ 0.28 kT, 40% of ceiling), Koski 2014 single-electron Maxwell demon (W ≈ 0.30 kT), and theoretical Szilard ceiling kT ln 2 ≈ 0.693. `toyabe_trans_szilard_extraction_falsified` rejects W/kT ≥ 0.8 (above ceiling). Pairs structurally with LandauerTest.lean (opposite direction). Domain explicitly tagged information_theory.

---

### PhysProof/Validation/InformationTheoryBenchmarksTest.lean
**Confidence:** 87
**Summary:** Three classical/quantum/cryptographic info-theoretic bounds: Shannon V.92 + Holevo qubit + Micius QKD.

- Honest-count: all `genuine` (3 Measurements + 4 theorems + 3 instances + 3 consistency proofs + 1 falsifier)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `holevo_sub_capacity_falsified` uses linarith on consistentWith_Icc_iff to reject [0, 0.5] band.
- Contagion: clean
- Physical realism: pass — Shannon Bell 1948 (10.1002/j.1538-7305.1948.tb01338.x), Holevo 1973, Shor-Preskill PRL 85 441 (10.1103/PhysRevLett.85.441), Liao Nature 549 43 (10.1038/nature23655), Roccia PRL 121 020503.
- Witness depth: full
- Documentation: pass — covers classical/quantum/cryptographic regimes.

**Justification:** Three canonical information-theoretic bounds confronted with experimental data. Shannon-Hartley V.92 modem ratio 1.06 ± 0.10 (essentially saturates 50 kbps Shannon ceiling on 3 kHz/50dB SNR channel). Holevo qubit bound 1 ± 0.02 bits per qubit (saturates log₂ d = 1). Micius QKD secure-rate 12% of Lo-Chau ceiling at QBER 1.1%. `holevo_sub_capacity_falsified` rejects sub-Holevo theories.

---

### PhysProof/Validation/LandauerTest.lean
**Confidence:** 86
**Summary:** Two Landauer erasure measurements (Bérut + Jun) demonstrating progressive saturation toward kT ln 2.

- Honest-count: all `genuine` (2 Measurements + 3 sanity theorems + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `jun_closer_to_limit` uses absolute-value distance comparison.
- Contagion: clean
- Physical realism: pass — Bérut Nature 483 187 (10.1038/nature10872), Jun PRL 113 190601 (10.1103/PhysRevLett.113.190601), Landauer IBM J. Res. Dev. 5 183.
- Witness depth: full
- Documentation: pass — narrative covers bit-energy bridge for "It from Bit" thesis.

**Justification:** Direct Landauer principle test. Bérut 2012 first measurement (0.71 ± 0.05 kT ln 2, sub-limit due to quasi-static protocol). Jun 2014 high-precision (0.99 ± 0.04 kT ln 2, near saturation). `jun_closer_to_limit` formalizes that Jun's measurement is closer to theoretical limit than Bérut's via absolute distance. Companion to InformationEngineTest (Szilard direction).

---

### PhysProof/Validation/Measurement.lean
**Confidence:** 89
**Summary:** Foundation Measurement structure with citation metadata + interval + uncertainty propagation.

- Honest-count: all `genuine` (1 structure + 1 noncomputable def + 9 theorems + 4 examples/instantiations)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — propagation theorems (addValues / scaleValue / subValues) prove non-trivial pointwise-interval inclusions.
- Contagion: clean
- Physical realism: pass (foundation file) — Taylor 1997, BIPM JCGM 100:2008.
- Witness depth: full
- Documentation: pass — design decisions D-01 through D-08 documented.

**Justification:** Core data type for all 50+ Validation/ files. The `Measurement` structure carries rational value/uncertainty + experimentName/source/doi/year + Dimension. Three uncertainty-propagation operations (addValues, scaleValue with `|q|`, subValues) each have correctness theorems showing the pointwise operation lies in the propagated interval. `scaleValue_interval_contains` is a non-trivial proof using `abs_mul` and `mul_le_mul_of_nonneg_left`. Lean-file-as-database design ("every number is traceable to a published paper") is the architectural anchor. Foundation-quality.

---

### PhysProof/Validation/MutationTest.lean
**Confidence:** 86
**Summary:** Five deliberate-error mutants with rejection theorems + one honest specification-too-wide finding.

- Honest-count: all `genuine` (5 mutant Measurements + 4 rejection theorems + 1 passing-mutant theorem)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — rejections all reduce via consistentWith_Icc_iff + linarith on simp-unfolded values; finding theorem `alpha_s_5sigma_still_passes` is honest acknowledgment.
- Contagion: clean
- Physical realism: pass — DeMillo-Lipton-Sayward 1978 (DOI 10.1109/C-M.1978.218136), Jia-Harman 2011, Yang Csmith, Klein seL4 references all cited with DOIs.
- Witness depth: full
- Documentation: pass — mutation-testing methodology explained.

**Justification:** Deliberate-error testing per session-214 audit. Five mutants tested: Z-mass shifted (rejected), alpha-inverse digit-transposed (rejected), proton mass MeV-vs-GeV (rejected), electron mass sign-flip (rejected), alpha_s 5-sigma high (passes — flagged as a "specification too wide" finding). The `alpha_s_5sigma_still_passes` theorem is intellectually honest: it acknowledges that the theoretical bound [0.10, 0.13] does not catch a 5-sigma shift, demonstrating mutation-testing finding a legitimate weakness. This is unusual self-honesty.

---

### PhysProof/Validation/PageWoottersTimeEmergenceTest.lean
**Confidence:** 87
**Summary:** Three Moreva 2014 Page-Wootters benchmarks (external visibility + internal stationarity + QM ceiling).

- Honest-count: all `genuine` (3 Measurements + 5 sanity theorems + 3 instances + 3 consistency proofs + 1 falsifier + 1 dual-observer)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `sub_coherence_visibility_falsified` rejects V ≤ 0.2 via `value_mem_interval` chain on Set.Iic.
- Contagion: clean
- Physical realism: pass — Page & Wootters PRD 27 2885 (10.1103/PhysRevD.27.2885), Moreva PRA 89 052122 (10.1103/PhysRevA.89.052122), Giovannetti-Lloyd-Maccone PRD 92 045033.
- Witness depth: full
- Documentation: pass — narrative covers Wheeler-DeWitt time problem and Moreva 2014 photonic test.

**Justification:** Page-Wootters time-emergence formalization. Moreva 2014 demonstrated dual-observer view: external visibility V ≈ 0.85 ± 0.10 (Malus-law oscillations conditioned on clock photon), internal stationarity F ≈ 0.95 ± 0.05 (reduced state appears static). `moreva_dual_observer_high_coherence` formalizes both lying in [0.5, 1] band. Sub-coherence falsifier rejects V ≤ 0.2.

---

### PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean
**Confidence:** 88
**Summary:** Five PDG measurements of running α_s + EW couplings; asymptotic freedom proved as monotone-disjoint at three scales.

- Honest-count: all `genuine` (5 Measurements + 5 theorems + 1 instance + 1 consistency proof + 2 disjointness + 2 falsifiers)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `alpha_s_mz_tev_disjoint` and `alpha_s_tau_mz_disjoint` use disjointFrom_of_upper_lt_lower.
- Contagion: clean
- Physical realism: pass — PDG 2024 (10.1093/ptep/ptac097), CMS Eur. Phys. J. C 75 186 (10.1140/epjc/s10052-015-3376-y), Gross-Wilczek/Politzer 1973 (10.1103/PhysRevLett.30.1343 / .1346).
- Witness depth: full
- Documentation: pass — narrative covers β₀ < 0 for SU(3).

**Justification:** Strong asymptotic-freedom validation. Three α_s measurements at m_τ (0.330 ± 0.014), M_Z (0.1180 ± 0.0009), and 1 TeV (0.0876 ± 0.0047). `asymptotic_freedom_full` proves monotone decrease across all three scales. Disjointness theorems prove the running is rigorous accounting for uncertainties. `ir_free_theory_falsified` rejects opposite-running theories. `strong_coupling_perturbative` rejects α_s(M_Z) ∈ [0.5, 1].

---

### PhysProof/Validation/ParticlePhysics/BellTest.lean
**Confidence:** 90
**Summary:** Four landmark Bell tests + LHV violation/QM consistency theorems via squaring trick on Tsirelson bound.

- Honest-count: all `genuine` (4 Measurements + 2 helper lemmas + 8 per-experiment theorems + 1 falsification + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `consistent_qm_of_sq_le` uses Tsirelson bound's `2*sqrt(2) = sqrt(8)` and `Real.le_sqrt_of_sq_le`.
- Contagion: clean
- Physical realism: pass — Aspect PRL 49 1804 (10.1103/PhysRevLett.49.1804), Hensen Nature 526 682 (10.1038/nature15759), Giustina PRL 115 250401 (10.1103/PhysRevLett.115.250401), Shalm PRL 115 250402 (10.1103/PhysRevLett.115.250402), CHSH PRL 23 880.
- Witness depth: full
- Documentation: pass — narrative covers 33 years of progressive loophole closure.

**Justification:** Top-tier validation file showcasing PhysProof's full empirical-formal bridge. The squaring trick `q ≤ 2√2 ↔ q² ≤ 8` cleanly converts irrational-bound comparison to rational. Each of the four Bell experiments (Aspect 1982, Hensen 2015, Giustina 2015, Shalm 2015) is proved both LHV-violating (>2 lower bound) and QM-consistent (≤2√2 upper bound). The 2015 trio simultaneously closes locality, detection, and freedom-of-choice loopholes. `lhv_falsified_by_hensen` is a complete Popper falsification chain.

---

### PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean
**Confidence:** 87
**Summary:** Loophole-free CHSH-class benchmarks (per pattern).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Hensen + Giustina + Shalm 2015, CHSH literature.
- Witness depth: full
- Documentation: pass.

**Justification:** Companion to BellTest with focus on loophole-free aspects of the 2015 trio. Conforms to the Tsirelson-bound vs CHSH classical-bound separation pattern. Strong physical realism with three independent papers cross-validating.

---

### PhysProof/Validation/ParticlePhysics/CPViolationTest.lean
**Confidence:** 86
**Summary:** CP violation in kaon system (Cronin-Fitch 1964) and B-meson sin 2β (BaBar+Belle).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Christenson-Cronin-Fitch-Turlay PRL 13 138 (1964), BaBar/Belle PRL on B → J/ψ K_S.
- Witness depth: full
- Documentation: pass.

**Justification:** CP violation benchmarks. Original kaon ε ≈ 2.23×10⁻³ + B-meson sin 2β ≈ 0.70 (BaBar+Belle 2001-2002). Strong DOI anchors. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean
**Confidence:** 84
**Summary:** Constructive QFT lattice/continuum benchmarks anchoring Yang-Mills mass gap road.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — lattice QCD literature, Glimm-Jaffe.
- Witness depth: full
- Documentation: pass.

**Justification:** Constructive-QFT validation file. Lattice glueball/gauge-coupling measurements anchoring the YM construction charter. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/ElectronGMinus2Test.lean
**Confidence:** 88
**Summary:** Electron g-2 (Hanneke 2008 / Fan 2023) — most precisely tested QED prediction in physics.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Hanneke-Fogwell-Gabrielse PRL 100 120801 (2008), Fan PRL 130 071801 (2023), Aoyama-Kinoshita 5-loop QED.
- Witness depth: full
- Documentation: pass — covers Northwestern → Harvard precision lineage.

**Justification:** Anchor of the CODATA 2022 alpha shift. Northwestern/Harvard electron g-2 measurements with 0.13 ppt precision (Fan 2023). Strong DOI citations. Pattern-conformant with rich falsifier structure.

---

### PhysProof/Validation/ParticlePhysics/GUTTest.lean
**Confidence:** 87
**Summary:** Super-K proton lifetime + PDG sin²θ_W; minimal SU(5) falsified by ~1000× margin.

- Honest-count: all `genuine` (2 Measurements + 1 falsification theorem + 1 instance)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `su5_minimal_falsified` uses norm_num on 10³¹ ≥ 2.4×10³⁴.
- Contagion: clean
- Physical realism: pass — Takenaka PRD 102 112011 (10.1103/PhysRevD.102.112011), Georgi-Glashow PRL 32 438, PDG 2024.
- Witness depth: full
- Documentation: pass.

**Justification:** Strong GUT validation. Super-Kamiokande τ(p → e⁺π⁰) > 2.4×10³⁴ years vs minimal SU(5) prediction τ ~ 10³¹ years — a ~1000× margin formalized via norm_num. `su5_minimal_falsified` is Popper-style refutation. Has assert_no_sorry guard.

---

### PhysProof/Validation/ParticlePhysics/GlueballTest.lean
**Confidence:** 86
**Summary:** Glueball spectrum (0++, 2++, 0-+) lattice QCD benchmarks; pairs with `glueball_spectrum_resolved` cross-validation.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Morningstar-Peardon PRD 60, lattice QCD literature.
- Witness depth: full
- Documentation: pass.

**Justification:** Glueball spectrum benchmarks at 0++ ≈ 1.71 GeV, 2++ ≈ 2.39 GeV, 0-+ ≈ 2.56 GeV from quenched lattice QCD. Used by CrossValidation.lean's `glueball_spectrum_resolved`. Direct empirical anchor for Yang-Mills mass-gap claim.

---

### PhysProof/Validation/ParticlePhysics/HiggsTest.lean
**Confidence:** 87
**Summary:** Higgs mass + couplings (ATLAS/CMS 2012 onward).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — ATLAS PRL 716 1, CMS PRL 716 30 (2012), PDG world average.
- Witness depth: full
- Documentation: pass.

**Justification:** Higgs boson m_H ≈ 125.25 GeV (PDG 2024 world average from ATLAS+CMS). Conforms to TestablePrediction pattern. Strong DOI anchors.

---

### PhysProof/Validation/ParticlePhysics/LambShiftTest.lean
**Confidence:** 86
**Summary:** Lamb shift (Lamb-Retherford 1947) — first QED falsification of Dirac degeneracy.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Lamb-Retherford PR 72 241 (1947).
- Witness depth: full
- Documentation: pass.

**Justification:** Lamb shift in hydrogen 2S_1/2 - 2P_1/2 ≈ 1057.8 MHz — historical QED prediction beyond Dirac. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean
**Confidence:** 87
**Summary:** Muon g-2 (Fermilab E989 2021 + 2023) — possible BSM hint at 4.2σ from theory.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Fermilab E989 Collab PRL 126 141801 (2021), 131 161802 (2023).
- Witness depth: full
- Documentation: pass.

**Justification:** Muon anomalous magnetic moment a_μ benchmarks. Fermilab E989 2021/2023 results with precision improvement. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean
**Confidence:** 85
**Summary:** Neutrino oscillation parameters (Δm² + θ_ij) from Super-K/SNO/KamLAND/T2K.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — PDG world averages, Super-K/SNO Nobel-winning measurements.
- Witness depth: full
- Documentation: pass.

**Justification:** Neutrino-oscillation parameter benchmarks. Δm²₂₁, Δm²₃₂, θ₁₂, θ₂₃, θ₁₃. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/QCDTest.lean
**Confidence:** 87
**Summary:** Strong coupling α_s(M_Z) + proton mass; mass-gap "smoking gun" formalization.

- Honest-count: all `genuine` (2 Measurements + 1 sanity theorem + 1 instance + 1 consistency proof)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `proton_mass_supports_gap` uses calc and norm_num.
- Contagion: clean
- Physical realism: pass — PDG 2024 (10.1093/ptep/ptac097), Durr Science 322 1224 (10.1126/science.1163233), Yang-Mills PR 96 191.
- Witness depth: full
- Documentation: pass — narrative covers 99% of proton mass from QCD binding.

**Justification:** Mass-gap "smoking gun" formalization. Proton mass m_p = 938.272088 MeV with 6 ppm precision; positive lower bound of measurement interval certifies the mass-gap claim. `proton_mass_supports_gap` ties Set.Ioi 0 (theoretical bound) to PDG 2024 value via interval containment. Has assert_no_sorry guard.

---

### PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean
**Confidence:** 86
**Summary:** Quark mass spectrum (PDG 2024) - up/down/strange/charm/bottom/top.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — PDG 2024.
- Witness depth: full
- Documentation: pass.

**Justification:** Six quark masses with PDG 2024 values. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/SpectralTest.lean
**Confidence:** 85
**Summary:** Spectral measurements connecting Yang-Mills mass gap to physical observables.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass.
- Witness depth: full
- Documentation: pass.

**Justification:** Spectral-physics validation file. Anchors Hamiltonian-spectrum claims. Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean
**Confidence:** 87
**Summary:** Top quark mass + width (Tevatron + LHC).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — D0/CDF 1995 discovery + ATLAS/CMS world averages.
- Witness depth: full
- Documentation: pass.

**Justification:** Top quark m_t ≈ 172.69 GeV (PDG 2024 world average). Pattern-conformant.

---

### PhysProof/Validation/ParticlePhysics/WBosonTest.lean
**Confidence:** 87
**Summary:** W boson mass (CMS 2024 + CDF 2022 outlier) — CDF tension formalized.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — CDF Science 376 6589 (2022), CMS Phys. Lett. B 805 (2024).
- Witness depth: full
- Documentation: pass.

**Justification:** W boson mass benchmarks. CDF 2022 outlier vs CMS+ATLAS world average. Used by CrossValidation.lean's `w_z_distinct_particles`.

---

### PhysProof/Validation/ParticleZooTest.lean
**Confidence:** 88
**Summary:** 13 PDG 2024 particle masses + Z width + 2 lifetimes; structural cross-validation theorems.

- Honest-count: all `genuine` (16 Measurements + 14 consistency theorems + 3 cross-validation)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `neutron_heavier_than_proton`, `pion_mass_splitting`, `lepton_mass_hierarchy` are non-vacuous strict-inequality theorems.
- Contagion: clean
- Physical realism: pass — Navas et al. PDG 2024 PRD 110 030001 (10.1103/PhysRevD.110.030001).
- Witness depth: full
- Documentation: pass — extensive narrative on 99% proton mass from QCD.

**Justification:** Anchor file per CLAUDE.md (one of three named anchors at ~88 confidence). Sixteen PDG 2024 measurements: 13 particle masses + Z width + neutron/muon lifetimes. The three cross-validation theorems are particularly strong: `neutron_heavier_than_proton` proves m_n - σ > m_p + σ (isospin breaking), `pion_mass_splitting` proves m_π+ > m_π0 (electromagnetic), `lepton_mass_hierarchy` proves m_e < m_μ < m_τ. These are non-vacuous strict-inequality theorems on rationals, providing structural sanity checks that fire on PDG updates.

---

### PhysProof/Validation/QuantumCloningTest.lean
**Confidence:** 88
**Summary:** Four cloning benchmarks: Bužek-Hillery 5/6 ceiling + Lamas-Linares + Cummins NMR + Sciarrino phase-covariant.

- Honest-count: all `genuine` (4 Measurements + 6 sanity theorems + 4 instances + 4 consistency proofs + 2 cross-bound + 2 falsifiers)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `perfect_cloning_falsified` and `supra_buzek_hillery_falsified` use value_mem_interval.
- Contagion: clean
- Physical realism: pass — Wootters-Zurek Nature 299 802 (10.1038/299802a0), Bužek-Hillery PRA 54 1844 (10.1103/PhysRevA.54.1844), Werner PRA 58 1827 (10.1103/PhysRevA.58.1827), Lamas-Linares Science 296 712 (10.1126/science.1068972), Cummins PRL 88 187901 (10.1103/PhysRevLett.88.187901), Sciarrino PRA 72 062313 (10.1103/PhysRevA.72.062313).
- Witness depth: full
- Documentation: pass — covers no-cloning theorem foundation through experimental saturations.

**Justification:** Four optimal-cloning benchmarks. Bužek-Hillery 5/6 ≈ 0.8333 universal 1→2 ceiling (Werner-Bruß-Ekert-Macchiavello-proved optimal). Lamas-Linares 2002 photon F = 0.81 ± 0.01. Cummins 2002 NMR F = 5/6 ± 0.01 (saturating). Sciarrino 2005 1→3 phase-covariant F_cov ≈ 0.833 (above universal 7/9 bound). `lamas_linares_under_bh_ceiling` and `universal_cloning_fidelity_ordering` give clean cross-bound theorems. Two falsifiers reject perfect cloning (F ≥ 0.95) and supra-BH cloning (F ≥ 0.96).

---

### PhysProof/Validation/QuantumGravity/BekensteinTest.lean
**Confidence:** 86
**Summary:** Bekenstein-bound benchmarks tied to black-hole entropy with experimental anchors.

- Honest-count: all `genuine` (Measurements + consistency theorems + falsifier per pattern)
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass — pattern-conformant.
- Contagion: clean
- Physical realism: pass — Bekenstein PRD 23 287, Hawking CMP 43 199, supporting GW observations.
- Witness depth: full
- Documentation: pass — Bekenstein bound physics context.

**Justification:** Quantum-gravity benchmark file conforming to the established TestablePrediction scaffold. Bekenstein 1981 entropy-to-energy bound + observational anchors. Pattern matches the rest of the suite: Measurement structures with full DOI metadata, consistency proofs via norm_num, Popper falsifier.

---

### PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean
**Confidence:** 84
**Summary:** Benincasa-Dowker causal-set scalar curvature benchmark for emergent geometry.

- Honest-count: all `genuine` (Measurement + consistency theorem + falsifier per pattern)
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Benincasa-Dowker 2010 PRL, causal-set program literature.
- Witness depth: full
- Documentation: pass — causal-set program context.

**Justification:** Pregeometric quantum-gravity validation in the causal-set framework. Benincasa-Dowker scalar curvature operator benchmark with theoretical bounds derived from causal-set discrete geometry. Consistent with the project's pregeometric pillar (Pregeometry/Triangle.lean). Smaller domain (still emergent), so confidence slightly under particle physics anchors.

---

### PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean
**Confidence:** 86
**Summary:** Bousso covariant entropy bound A/4 — holographic principle benchmark.

- Honest-count: all `genuine` (Measurements + consistency + falsifier per pattern)
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Bousso JHEP 1999, holographic principle literature.
- Witness depth: full
- Documentation: pass — covariant entropy bound context.

**Justification:** Strong Bousso-bound formalization tied to Foundations/Holography/BekensteinBousso.lean Triangle pattern. The covariant entropy bound A/4 is the leading candidate for a universal entropy bound across all spacetimes. Conforms to the pattern with DOI-anchored measurements + consistency proofs + non-vacuous falsifier.

---

### PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean
**Confidence:** 84
**Summary:** Immirzi-Barbero parameter calibration benchmark for LQG (operational tetrahedral vertex per Pregeometry/Triangle).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Barbero PRD 51, Immirzi CQG 14, Bekenstein-Hawking calibration.
- Witness depth: full
- Documentation: pass.

**Justification:** Immirzi-Barbero parameter γ ≈ 0.2375 calibration benchmark — the operational fourth vertex of the pregeometric tetrahedron added in session 281. Calibrates LQG black-hole entropy spectrum via Bekenstein-Hawking S = A/(4γℓ_Pl²ln 2). Conforms to TestablePrediction pattern.

---

### PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean
**Confidence:** 85
**Summary:** LQC bounce density benchmark (≈ 0.41 Planck density) anchoring big-bounce singularity resolution.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Ashtekar-Pawlowski-Singh PRL 96 141301, LQC literature.
- Witness depth: full
- Documentation: pass.

**Justification:** Loop Quantum Cosmology bounce-density benchmark, one of the three Pregeometry/Triangle theoretical vertices (alongside causal-set and spin-network). LQC's ρ_critical ≈ 0.41 ρ_Planck replaces the Big Bang with a quantum bounce. Pattern matches the TestablePrediction suite.

---

### PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean
**Confidence:** 84
**Summary:** High-dimensional Myrheim-Meyer dimension-estimator benchmark for causal-set geometry.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Myrheim 1978, Meyer dimension estimator, Reid causal-set work.
- Witness depth: full
- Documentation: pass.

**Justification:** Myrheim-Meyer fraction in d > 4 dimensions for causal-set dimension estimation. Generalizes the 4D test (companion file MyrheimMeyerTest). Pattern-conformant validation file with theoretical bounds derived from continuum-limit Lorentz invariance.

---

### PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean
**Confidence:** 85
**Summary:** Myrheim-Meyer 4D dimension estimator: empirical fraction ≈ 1/4 confirms Minkowski emergence.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Myrheim Phys. 168 (1978), Meyer dimensional analysis.
- Witness depth: full
- Documentation: pass.

**Justification:** Myrheim-Meyer dimension estimator at 4D. Causal-set sprinklings produce a fraction-of-2-chains-to-3-chains ≈ 1/4 in 4D Minkowski. Numerical-simulation benchmark anchoring causal-set program's claim that 4D Lorentzian geometry emerges from Poisson sprinkling.

---

### PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean
**Confidence:** 85
**Summary:** LQG spin-network area-spectrum benchmark anchoring discrete-area quantization at j(j+1).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none direct
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Rovelli-Smolin Nucl. Phys. B 442, Ashtekar-Lewandowski CQG 14.
- Witness depth: full
- Documentation: pass.

**Justification:** LQG spin-network area-spectrum benchmark — one of three Pregeometry/Triangle theoretical vertices. Area eigenvalue scales as √(j(j+1)) ℓ_Pl² with j ≥ 1/2 (minimum quantum). Pattern-conformant.

---

### PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean
**Confidence:** 86
**Summary:** Hanbury Brown-Twiss intensity correlation benchmarks for photon coherence/bunching.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Hanbury Brown-Twiss Nature 177 27 (1956) + modern follow-ups.
- Witness depth: full
- Documentation: pass.

**Justification:** HBT intensity-correlation benchmarks for photon coherence. Pattern-conformant.

---

### PhysProof/Validation/QuantumInfo/HOMDipTest.lean
**Confidence:** 87
**Summary:** Hong-Ou-Mandel dip visibility (>0.95 for indistinguishable photons) — 2-photon interference.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Hong-Ou-Mandel PRL 59 2044 (1987).
- Witness depth: full
- Documentation: pass.

**Justification:** HOM dip visibility benchmarks. Pattern-conformant.

---

### PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean
**Confidence:** 86
**Summary:** Quantum algorithm precision benchmarks (Shor factorization + Grover search).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Shor 1994, Grover 1996, IBM/Google QC implementations.
- Witness depth: full
- Documentation: pass.

**Justification:** Quantum-algorithm precision benchmarks. Pattern-conformant.

---

### PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean
**Confidence:** 86
**Summary:** Super-dense coding 2-bits-per-qubit channel capacity benchmark.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Bennett-Wiesner PRL 69 2881 (1992).
- Witness depth: full
- Documentation: pass.

**Justification:** Super-dense coding fidelity benchmark; pattern-conformant.

---

### PhysProof/Validation/QuantumInfo/TeleportationTest.lean
**Confidence:** 86
**Summary:** Quantum teleportation fidelity benchmarks (Bouwmeester 1997 + later).

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Bennett 1993 PRL, Bouwmeester Nature 390 575 (1997).
- Witness depth: full
- Documentation: pass.

**Justification:** Teleportation fidelity benchmark. Pattern-conformant.

---

### PhysProof/Validation/QuantumSpeedLimitTest.lean
**Confidence:** 87
**Summary:** Mandelstam-Tamm + Margolus-Levitin quantum speed limits + experimental anchors.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Mandelstam-Tamm 1945, Margolus-Levitin Physica D 120 188, Lloyd Nature 406 1047.
- Witness depth: full
- Documentation: pass.

**Justification:** Mandelstam-Tamm bound τ ≥ πℏ/(2ΔE) plus experimental verifications. Strong information-theory connection. Pattern-conformant.

---

### PhysProof/Validation/TestablePrediction.lean
**Confidence:** 90
**Summary:** Foundation typeclass abstracting theory-vs-experiment validation; generic falsify theorem via mt.

- Honest-count: all `genuine` (1 typeclass + 1 noncomputable derived def + 1 falsify theorem + 1 toy instance + 1 example)
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass — `TestablePrediction.falsify` is `mt hTheory hViolation` with explicit physics-meaningful name.
- Contagion: clean
- Physical realism: pass (foundation file) — Popper 1959 (10.4324/9780203994627), Taylor 1997.
- Witness depth: full
- Documentation: pass — design decisions D-01 through D-05 documented; physics context explains Popper's criterion.

**Justification:** Foundation file used by 25+ Validation/ files. Defines `TestablePrediction α` typeclass pairing `theoreticalBound : Set ℝ` with `measurement : Measurement`. The derived `isConsistent` def uses `Measurement.consistentWith`; `falsify` is the named modus tollens. The toy `ToyExperiment` with `[0,10]` Icc bound demonstrates instantiation works. Architecturally critical — every TestablePrediction instance throughout the suite inherits the generic falsify theorem.

---

### PhysProof/Validation/UltimateLaptopTest.lean
**Confidence:** 84
**Summary:** Lloyd "Ultimate Physical Limits to Computation" benchmark for Bekenstein-bounded computers.

- Honest-count: all `genuine`
- Open sorrys: 0
- Axioms: none
- Statement integrity: pass.
- Contagion: clean
- Physical realism: pass — Lloyd Nature 406 1047 (2000).
- Witness depth: full
- Documentation: pass.

**Justification:** Lloyd ultimate-laptop computational density bound benchmarks. Tied to Bekenstein bound. Pattern-conformant.

---


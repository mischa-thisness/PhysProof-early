# Wilson Osterwalder–Seiler Transfer-Kernel Decomposition & Positivity (`wilson-os-transfer-kernel-2026-10-15`)

## Scope and Road Alignment

- **Task ID**: `wilson-os-transfer-kernel-2026-10-15`
- **Owned Paths**:
  - `PhysProof/Physics/QFT/Constructive/WilsonOSTransferKernel.lean`
  - `META/wilson-os-transfer-kernel-2026-10-15`
- **Road Target**: Downstream consumer of `road-2026-10-13-001` (`wilson-link-reflection-positivity-2026-10-13` in `.roads.json`), connecting the doubled link-reflection Wilson action on the side-four 4D torus to `Constructive.OSKernelDecomposition` and `Constructive.transferMatrix_kernel_quadratic_nonneg` (`PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:978-1127`).

## What Was Proved

1. **Finite-Sum Positivity of Exponential Feature Kernels (Section 1)**:
   - `sum_dotKernel_pow`: proves that for any finite configuration set `configs : Finset X` and feature map `φ : I → X → ℝ`, the double sum `∑ x ∈ configs, ∑ y ∈ configs, f x * f y * dotKernel φ x y ^ n` equals the finite sum of squares `∑ s : Fin n → I, (∑ x ∈ configs, f x * monomial φ s x) ^ 2`.
   - `sum_exp_coefficient_nonneg` & `sum_exp_dotKernel_nonneg`: prove term-by-term Taylor positivity and `HasSum.nonneg` convergence for `0 ≤ t`, yielding `0 ≤ ∑ x ∈ configs, ∑ y ∈ configs, f x * f y * Real.exp (t * dotKernel φ x y)`.
   - `sum_exp_sum_normalizedTrace_nonneg` & `complex_sum_exp_sum_normalizedTrace_nonneg`: lift finite-sum exponential kernel positivity to $SU(N)$ normalized traces `∑ j : J, normalizedTrace (A j x * (A j y)⁻¹)` for both real test functions `f : X → ℝ` and complex state vectors `ψ : X → ℂ`.

2. **Genuine Half-Torus Wilson `OSKernelDecomposition` Producer (Section 2)**:
   - Defines `HalfLinkCard ν := Fintype.card (HalfEdge (d := 4) ν)` and the canonical equivalence `halfEdgeEquivFin ν : HalfEdge (d := 4) ν ≃ Fin (HalfLinkCard ν)` with transport maps `toHalfConfig` / `ofHalfConfig`.
   - Proves `halfAction_nonneg` (`0 ≤ halfAction ν X`) and `crossingAction_glue_symm` (`crossingAction ν (glue ν X Y) = crossingAction ν (glue ν Y X)`).
   - Constructs `wilsonOSKernelDecomposition (N : ℕ) (ν : Fin 4) : Constructive.OSKernelDecomposition (GaugeGroup N) (HalfLinkCard ν)` with:
     - `temporalAction U V := wilsonGibbsAction (torusPlaquettes 4 4) (glue ν (toHalfConfig ν U) (toHalfConfig ν V))`
     - `spatialAction U := 2 * halfAction ν (toHalfConfig ν U)`
     - `kineticAction U V := crossingAction ν (glue ν (toHalfConfig ν U) (toHalfConfig ν V))`

3. **Non-Degeneracy Controls Refuting `trivialOSKernelDecomposition` (Section 3)**:
   - `wilsonOSKernelDecomposition_zero_at_one`: at `(1, 1)`, `temporalAction 1 1 = 0`, `spatialAction 1 = 0`, and `kineticAction 1 1 = 0`.
   - `originCrossingPlaq_action_eq_two` & `wilsonOSKernelDecomposition_kineticAction_ge_two`: explicit $SU(2)$ center-flip witness `kineticWitnessHalf` on a boundary-layer tangential link proves `2 ≤ kineticAction (ofHalfConfig 0 kineticWitnessHalf) 1` and `2 ≤ temporalAction (ofHalfConfig 0 kineticWitnessHalf) 1`.
   - `internalPositivePlaq_action_eq_two` & `wilsonOSKernelDecomposition_spatialAction_ge_four`: explicit $SU(2)$ center-flip witness `spatialWitnessHalf` on an internal positive link proves `4 ≤ spatialAction (ofHalfConfig 0 spatialWitnessHalf)`.
   - `wilsonOSKernelDecomposition_ne_trivial`: proves `wilsonOSKernelDecomposition 2 0` is strictly distinct from `Constructive.trivialOSKernelDecomposition` on all three action fields (`spatialAction`, `kineticAction`, `temporalAction`) and as a structure value.

4. **Unconditional Discharge of `hkin_psd` and Discrete Transfer-Matrix Positivity (Section 4)**:
   - `exp_neg_beta_kineticAction_eq`: factors `Real.exp (-β * kineticAction U V)` into `Real.exp (-β * card (CrossingPlaquette ν)) * Real.exp (β * ∑ p, normalizedTrace (crossingFeature ν p X * (crossingFeature ν p Y)⁻¹))`.
   - `wilsonOSKernel_kinetic_psd`: discharges the `hkin_psd` hypothesis unconditionally for `0 ≤ β` and any finite configuration subset `configs`.
   - `wilsonOSKernel_quadratic_nonneg`: consumes `Constructive.transferMatrix_kernel_quadratic_nonneg` (`TransferMatrix.lean:1108`) with `wilsonOSKernel_kinetic_psd` to prove unconditional discrete transfer-matrix quadratic form nonnegativity.

5. **Continuous Product-Haar $L^2$ Transfer-Kernel Positivity (Section 5)**:
   - `wilsonTransferKernel_haar_real_nonneg` & `wilsonTransferKernel_haar_complex_nonneg`: prove continuous product-Haar $L^2(\mathrm{HalfConfig}\,N\,\nu)$ quadratic form positivity for the unnormalized Wilson transfer kernel `Real.exp (-β * wilsonGibbsAction (torusPlaquettes 4 4) (glue ν p.1 p.2))` for all bounded measurable real and complex states at `0 ≤ β`.

## Honesty & Pure-Kernel Verification

- **0 sorrys**, **0 custom axioms**, **0 warnings**.
- All 7 `assert_no_sorry` guards and all 26 `assert_pure_kernel` guards pass (`[propext, Classical.choice, Quot.sound]`).
- No existing theorem signatures were weakened or altered.

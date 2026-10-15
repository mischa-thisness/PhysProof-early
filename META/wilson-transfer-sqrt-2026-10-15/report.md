# Wilson Transfer Operator Square-Root Factorization (`wilson-transfer-sqrt-2026-10-15`)

## Summary

Added `PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean` (621 lines, 0 `sorry`s, 0 custom axioms), proving three concrete square-root factorizations for reflection-positive and Wilson lattice gauge transfer kernels:

1. **Exponential Kernel Gram / Square-Root Feature Factorization**:
   - Defined `expFeature` and `expFeatureCoeff` for bounded measurable feature maps $\varphi : I \to X \to \mathbb{R}$.
   - Proved `integral_dotKernel_pow_bilinear`, `integral_exp_term_eq_sum_mul_expFeatureCoeff`, `integral_exp_term_eq_sum_sq_expFeatureCoeff`, `hasSum_expFeatureCoeff_sq`, and `integral_exp_dotKernel_eq_tsum_sq`:
     $$\iint_{X \times X} f(x)\, f(y)\, \exp(t\, K_\varphi(x, y))\, d\mu(x)\, d\mu(y) = \sum_{n=0}^\infty \sum_{s : \text{Fin } n \to I} \left(\int_X f(x)\, \psi_{n,s}(x)\, d\mu(x)\right)^2.$$

2. **Linear, Positive, Self-Adjoint Square Root of Wilson Block Heat-Bath Operators**:
   - Proved linearity (`heatBath_smul`, `heatBath_add`), Gram inner-product factorization (`integral_mul_heatBath_eq_inner_heatBath`), and positivity (`integral_mul_heatBath_nonneg`) of `heatBath P B β` on $L^2(\Omega, \mu_{\text{Gibbs}})$.
   - Defined `openHalvesBlock d m ν` as the complement of the reflection boundary `{e | BoundaryEven m ν e}`, proved `coe_openHalvesBlock_compl` and `heatBath_openHalvesBlock_fixes_boundary`, and assembled `openHalvesBlock_heatBath_squareRoot`.

3. **Axiom-Free $\mathbb{C}$-Linear Square Root for Separated Transfer Matrices**:
   - Defined `separatedTemporalAction`, `separatedSliceNorm`, and `separatedTransferSqrt` on `Constructive.SpatialLatticeHilbert d L G`.
   - Proved `transferMatrix_separated_comp_self`, `separatedTransferSqrt_smul`, `separatedTransferSqrt_comp_self`, and `separatedTransferMatrix_squareRootProperty`, discharging `Constructive.TransferMatrixSquareRootProperty` without invoking `Constructive.transferMatrix_spectral_square_root_exists` (verified by `assert_not_axiom`).

## Verification

- Command: `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonTransferSquareRoot`
- Result: `Build completed successfully (3409 jobs).`
- Axiom/sorry gates: `assert_no_sorry` and `assert_pure_kernel` passed for all main theorems.

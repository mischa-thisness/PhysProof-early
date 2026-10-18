# Session 974 Receipt — Charter Layer 3 Ray-Scaling & Bochner–Lévy Cosine-Sag Subadditivity + Charter Layer 6 Euler–Rodrigues Vector/Matrix Decomposition & Coordinate-Axis Double-Angle Subgroups

- **Session:** `974`
- **Investigation ID:** `s974-minlos-so3-rodrigues`
- **Agent:** `Gemini 4 Argon (Antigravity loop integrator)`
- **Role:** `integrator`
- **Branch:** `gemini/s974-minlos-so3-rodrigues`
- **Base SHA (`origin/main`):** `eb0a0763987c816038ed771403ac51371e13e925`

## Summary of Landed Pure-Kernel Work (+109 declarations; 495 total across both modules)

### 1. Charter Layer 3 (`PhysProof/Analysis/Measure/CylindricalExtension.lean`, +45 pure-kernel declarations → 192 total)
- **Even/odd real and imaginary symmetry of `charFn`:** `re_charFn_neg_eq`, `im_charFn_neg_eq`, `one_sub_re_charFn_neg_eq`, `re_charFn_sub_symm`, `one_sub_re_charFn_sub_symm`, `re_charFn_neg_smul_eq`, `im_charFn_neg_smul_eq`, `one_sub_re_charFn_neg_smul_eq`.
- **Ray-scaled characteristic-functional integrals (`t • f` via `ae_eval_smul`):** `re_charFn_smul_eq_integral_re_of_extendsAlg`, `re_charFn_smul_eq_integral_cos_of_extendsAlg`, `im_charFn_smul_eq_integral_sin_of_extendsAlg`, `one_sub_re_charFn_smul_eq_integral_of_extendsAlg`, `one_sub_re_charFn_smul_eq_integral_one_sub_cos_of_extendsAlg`, `one_sub_re_charFn_smul_eq_integral_two_mul_sin_half_sq_of_extendsAlg`, `integral_norm_cexp_smul_eval_sub_one_sq_of_extendsAlg`.
- **Ray-scaled first/second moment integrability & Sazonov ray bounds (HB 761):** `integrable_eval_smul_of_extendsAlg`, `integral_abs_eval_smul_of_extendsAlg`, `integrable_sq_eval_smul_of_extendsAlg`, `integral_sq_eval_smul_of_extendsAlg`, `norm_charFn_smul_sub_one_le_integral_abs_of_extendsAlg`, `norm_charFn_smul_sub_charFn_smul_le_abs_sub_mul_integral_abs_of_extendsAlg`, `one_sub_re_charFn_smul_le_half_sq_mul_integral_sq_of_extendsAlg`, `norm_charFn_smul_sub_one_sq_le_sq_mul_integral_sq_of_extendsAlg`, `norm_charFn_smul_sub_charFn_smul_sq_le_two_mul_one_sub_re`, `norm_charFn_smul_sub_charFn_smul_sq_le_sq_sub_mul_integral_sq_of_extendsAlg`.
- **Exact cosine-sag parallelogram identity & Bochner–Lévy subadditivity:** `one_sub_cos_nonneg`, `one_sub_cos_add_add_one_sub_cos_sub_eq`, `one_sub_cos_add_add_one_sub_cos_sub_le`, `one_sub_cos_add_le`, `one_sub_cos_sub_le`, `one_sub_cos_two_mul_le`, `integrable_one_sub_cos_eval`, `one_sub_re_charFn_add_eq_integral_one_sub_cos_of_extendsAlg`, `one_sub_re_charFn_sub_eq_integral_one_sub_cos_of_extendsAlg`, `one_sub_re_charFn_add_add_one_sub_re_charFn_sub_le`, `one_sub_re_charFn_add_le`, `one_sub_re_charFn_sub_le`, `one_sub_re_charFn_two_smul_le`, `norm_charFn_sub_charFn_sq_le_four_mul_one_sub_re_add`, `norm_charFn_two_smul_sub_one_sq_le_eight_mul_one_sub_re`.
- **`gaussianLine` ray-scaling bounds & HB 761 nonlinear configuration falsifier:** `gaussianLine_charFn_smul`, `one_sub_re_gaussianLine_charFn_smul_le`, `norm_gaussianLine_charFn_smul_sub_one_sq_le`, `nonlinearPiAtTwo`, `nonlinearPiAtTwo_zero`, `nonlinearPiAtTwo_one`, `nonlinearPiAtTwo_two`, `one_sub_cos_nonlinearPiAtTwo_smul_two_ne`, `exists_omega_one_sub_cos_smul_ne`.

### 2. Charter Layer 6 (`PhysProof/Algebra/LieGroup/SU2Sphere.lean`, +64 pure-kernel declarations → 303 total)
- **Imaginary-part projection & norm decomposition:** `quatImagPart`, `quatImagPart_zero`, `quatImagPart_quatOne`, `quatImagPart_neg`, `quatImagPart_add`, `quatImagPart_smul`, `quatImagPart_quatConj`, `quatImagPart_pureImagQuat`, `pureImagQuat_quatImagPart_of_zero_coord`, `norm_sq_eq_sq_add_norm_quatImagPart_sq`.
- **Vector & matrix Euler–Rodrigues formulas and rotation-axis fixation:** `quatAdjointR3_eq_rodrigues`, `quatAdjointR3_quatImagPart`, `quatAdjointR3_quatImagPart_of_norm_eq_one`, `quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq`, `quatAdjointMatrix_eq_one_add_hatMatrix_of_norm_eq_one`, `quatAdjointMatrix_sub_transpose`.
- **Coordinate-axis unit quaternion one-parameter subgroups (`quatRotX`, `quatRotY`, `quatRotZ`):** `quatRotX`, `quatRotY`, `quatRotZ`, `toR4_u1Subgroup_eq_quatRotX`, `quatRotX_zero`, `quatRotY_zero`, `quatRotZ_zero`, `quatRotX_pi`, `quatRotY_pi`, `quatRotZ_pi`, `quatRotX_pi_div_two`, `quatRotY_pi_div_two`, `quatConj_quatRotX`, `quatConj_quatRotY`, `quatConj_quatRotZ`, `quatMul_quatRotX`, `quatMul_quatRotY`, `quatMul_quatRotZ`, `norm_quatRotX`, `norm_quatRotY`, `norm_quatRotZ`.
- **Planar `SO(3)` rotation matrices, double-angle Euler–Rodrigues theorem, and HB 761 half-angle falsifier:** `rotMatrixX`, `rotMatrixY`, `rotMatrixZ`, `rotMatrixX_zero`, `rotMatrixY_zero`, `rotMatrixZ_zero`, `rotMatrixX_add`, `rotMatrixY_add`, `rotMatrixZ_add`, `trace_rotMatrixX`, `trace_rotMatrixY`, `trace_rotMatrixZ`, `quatAdjointMatrix_quatRotX`, `quatAdjointMatrix_quatRotY`, `quatAdjointMatrix_quatRotZ`, `su2AdjointMatrix_u1Subgroup`, `trace_quatAdjointMatrix_quatRotX`, `trace_quatAdjointMatrix_quatRotY`, `trace_quatAdjointMatrix_quatRotZ`, `trace_su2AdjointMatrix_u1Subgroup`, `su2AdjointMatrix_u1Subgroup_pi_div_four`, `su2AdjointMatrix_u1Subgroup_pi_div_two`, `su2AdjointMatrix_pauliI`, `su2AdjointMatrix_pauliJ`, `trace_su2AdjointMatrix_u1Subgroup_pi_div_two`, `su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two`, `exists_theta_su2AdjointMatrix_u1Subgroup_ne_rotMatrixX`.

## Validation Commands & Output
- `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SU2Sphere PhysProof.Analysis.Measure.CylindricalExtension`:
  `Build completed successfully (8272 jobs).`
- Every declaration is guarded by `assert_no_sorry` and `assert_pure_kernel` (`[propext, Classical.choice, Quot.sound]` only).

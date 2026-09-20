# B1_bilinear.lean — progress (session 907, road-001 U3a-iv-borel-grade)

All declarations pure kernel (`#print axioms` = [propext, Classical.choice, Quot.sound]).
Build: `timeout 300 lake env lean -DmaxHeartbeats=500000 META/borel-grade-s907/B1_bilinear.lean` → empty, EXIT=0.

| # | lemma | tactic / route |
|---|-------|----------------|
| 1 | scalarPVMMeasureB_neg | `ext S hS; simp only [scalarPVMMeasureB_apply, map_neg, norm_neg]` |
| 2 | scalarPVMMeasureB_I_smul | `ext S hS; simp only [..., map_smul, norm_smul, Complex.norm_I]` |
| 3 | scalarPVMMeasureB_hexagon | `ext S hS` + `ENNReal.ofReal_add` + `ProjectionValuedMeasure.norm_sq_polarization_add` (REUSED from all-sets file: it is a pure Hilbert-space identity, no PVM in it) |
| 4 | scalarPVMMeasureB_shift_add | `abel` rewrites + `scalarPVMMeasureB_neg` |
| 5 | integral_tripleB_of_measure_eq (private) | `integral_add_measure` twice |
| 6 | offDiagIntegralB_add_right_of_bounded | two triple-integrations + `linear_combination hre/4 + I*him/4` |
| 7 | offDiagIntegralB_add_left_of_bounded  **(TASK 1)** | same, hexagon in native shape |
| 8 | offDiagIntegralB_zero_right | `simp only [offDiagIntegralB, ...]; ring` |
| 9 | offDiagIntegralB_zero_left | `simp only [..., scalarPVMMeasureB_neg]; ring` |
| 10 | offDiagIntegralB_neg_right | `abel` rewrites; `ring` |
| 11 | offDiagIntegralB_neg_left | `abel` rewrites + evenness; `ring` |
| 12 | offDiagIntegralB_I_smul_right | `linear_combination (...) * Complex.I_sq` |
| 13 | offDiagIntegralB_I_smul_left | `scalarPVMMeasureB_I_smul` + `linear_combination (...) * Complex.I_sq` |
| 14 | scalarPVMMeasureB_real_univ | `measureReal_def` + `scalarPVMMeasureB_univ` |
| 15 | norm_integral_scalarPVMMeasureB_le | `norm_integral_le_of_norm_le_const` |
| 16 | norm_offDiagIntegralB_le | parallelogram twice + `gcongr` + `linarith` |
| 17 | offDiagRightHomB / _apply | `AddMonoidHom.mk'`, `rfl` |
| 18 | offDiagIntegralB_nsmul_right | `map_nsmul` |
| 19 | norm_offDiagIntegralB_le_of_norm_le_inv | rescale by `n`, `nlinarith`/`linarith` |
| 20 | continuous_offDiagIntegralB_right | `continuous_of_continuousAt_zero` + `exists_nat_gt` + `filter_upwards` |
| 21 | offDiagIntegralB_real_smul_right | `AddMonoidHom.toRealLinearMap` |
| 22 | offDiagIntegralB_smul_right_of_bounded **(TASK 3)** | `c = re + im*i` split; `linear_combination ... * Complex.re_add_im c` |
| 23 | norm_offDiagIntegralB_le_mul **(TASK 4)** | `t := ‖x‖/‖y‖` rescaling, `le_of_mul_le_mul_left` |
| 24 | offDiagLeftHomB | `AddMonoidHom.mk'` |
| 25 | norm_offDiagIntegralB_left_le_of_norm_le_inv | mirror of 19 |
| 26 | continuous_offDiagIntegralB_left | mirror of 20 |
| 27 | offDiagIntegralB_real_smul_left | mirror of 21 |
| 28 | offDiagIntegralB_conj_smul_left **(TASK 2)** | split + `offDiagIntegralB_I_smul_left`; `ring` |

## Controls (B1_controls.lean, EXIT=0)
- A positive/semantic: `offDiagIntegralB_conj_smul_left` + `dirac` + `1_univ` ⟹ `inner_smul_left`. Conjugation side CONFIRMED on the LEFT.
- B negative STATEMENT-FALSE: `conj_smul_left_flipped_is_false` (`-i = i`).
- C negative STATEMENT-FALSE: `add_left_with_sub_is_false` (`1 = -1`).
- D negative STATEMENT-FALSE: `norm_le_mul_without_hf_bdd_is_false` (`0 ≤ -2`).
- E calibration: `dirac_sharp_bound` shows `1*(‖x‖‖y‖)` holds at dirac ⟹ `2*C` not sharp; the `2*C ↦ C` mutation is a ROUTE LIMIT (fails to prove), not a false statement.

## Landing
`B1_minimal_imports.lean` compiles the whole body against `import PhysProof.Analysis.UnboundedOperator.BorelPVM` alone — zero new imports.

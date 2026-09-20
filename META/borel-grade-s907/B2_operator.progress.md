# B2 — the operator at BorelPVM grade

Build: `timeout 300 lake env lean -DmaxHeartbeats=500000 META/borel-grade-s907/B2_operator.lean`
-> empty output, EXIT=0.

B1 source (26 thms + 2 defs) pasted verbatim and RECOMPILED before anything was added:
clean. Everything below is new.

| # | declaration | tactic / term |
|---|-------------|---------------|
| 1 | `offDiagRightCLMB` (def) | `LinearMap.mkContinuous` at `2*C*‖x‖`; fields = B1 add_right/smul_right, bound = `norm_offDiagIntegralB_le_mul` + `ring` |
| 2 | `offDiagRightCLMB_apply` | `rfl` |
| 3 | `norm_offDiagRightCLMB_le` | `LinearMap.mkContinuous_norm_le _ (by positivity) _` |
| 4 | `offDiagSesqB` (def) | `LinearMap.mkContinuous` at `2*C`; map_add' = `ext y; exact` B1 add_left; map_smul' = `ext y; simpa [smul_eq_mul] using` B1 conj_smul_left; bound = `opNorm_le_bound` + `calc` |
| 5 | `offDiagSesqB_apply` | `rfl` |
| 6 | `norm_offDiagSesqB_le` | `LinearMap.mkContinuous_norm_le` |
| 7 | `offDiagOpB` (def) | `ContinuousLinearMap.adjoint (InnerProductSpace.continuousLinearMapOfBilin (offDiagSesqB ...))` — the `pvmBorelOp` route, NOT the `offDiagOp` route |
| 8 | `offDiagOpB_inner` (THE CHARACTERISATION) | `rw [offDiagOpB, adjoint_inner_right, continuousLinearMapOfBilin_apply]; rfl` — three rewrites, no symmetry lemma |
| 9 | `eq_offDiagOpB_of_inner` (UNIQUENESS) | `ext y; refine ext_inner_left ℂ fun x => ?_; rw [hT, offDiagOpB_inner]` |
| 10 | `offDiagOpB_bound_irrel` | term-mode, `eq_offDiagOpB_of_inner` applied to the other bound's operator |
| 11 | `norm_offDiagOpB_apply_le` | case split on `T y = 0`; `inner_self_eq_norm_sq_to_K` + `nlinarith` |
| 12 | `norm_offDiagOpB_le` | `ContinuousLinearMap.opNorm_le_bound` |
| 13 | `offDiagOpB_indicator` | `ext y; ext_inner_left; rw [offDiagOpB_inner]; exact offDiagIntegralB_indicator` |
| 14 | `indicatorB_one_measurable` | `measurable_const.indicator hS` |
| 15 | `indicatorB_one_bdd` | `norm_indicator_le_norm_self` + `norm_one` |
| 16 | `offDiagOpB_one` | indicator at `S = univ` + `E.proj_univ` + `rfl` |
| 17 | `scalarPVMMeasureB_unit_smul` | `rw [scalarPVMMeasureB_smul_measure, hc, mul_one, ENNReal.ofReal_one, one_smul]` |
| 18 | `offDiagIntegralB_conj_symm` (general symbol) | three unit-modulus rescalings + `integral_conj` + `simp only [map_*]` + `ring` |
| 19 | `offDiagOpB_inner_left` | `rw [← inner_conj_symm, offDiagOpB_inner, offDiagIntegralB_conj_symm, Complex.conj_conj]` |
| 20 | `bddB_conj` | `Complex.norm_conj` |
| 21 | `measurableB_conj_comp` | `Complex.continuous_conj.measurable.comp` |
| 22 | `offDiagOpB_adjoint` | `symm; rw [ContinuousLinearMap.eq_adjoint_iff]` + the two inner lemmas |
| 23 | `offDiagOpB_isSelfAdjoint` | `isSelfAdjoint_iff'` + `offDiagOpB_adjoint` + `ext_inner_left` |

Plus 3 anonymous `example`s (non-vacuity: characterisation instantiated; operator = projection;
uniqueness used in the s906 identification direction).

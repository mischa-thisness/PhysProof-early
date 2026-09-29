# mutate lens — kill table (landing 460a785f1; base = mutate_00_base.lean, rc=0, 13 `_m` copies pure kernel; control mutate_00_ctrl.lean rc=1 sorryAx)

Legend. rc: exit code of `lake env lean -DmaxHeartbeats=500000`. first error: line + enclosing `_m` declaration (every mutant's sorryAx is confined to that declaration). Falsity control: `yes (Rxx)` = the mutated statement is kernel-REFUTED by theorem Rxx (pure kernel, rc=0); `TRUE` = the mutated statement is kernel-PROVED true; `unsettled` = route-sensitivity kill only.

| mutant | edit | rc | first error (line, decl, message) | falsity control? | notes |
|---|---|---|---|---|---|
| m01_resolvent_swap | `‖x‖ ≤ C‖(T−z)x‖` → `C‖(T−z)x‖ ≤ ‖x‖` | 1 | L22 norm_le_of_mem_resolventSet_m: Type mismatch (le_opNorm) | **TRUE** (R01_swap_is_TRUE, C := 0) | bad mutant: vacuous under ∃C; replaced by m01b/m01c |
| m01b_resolvent_no_hz | drop `hz : z ∈ ρ(T)` | 1 | L16 norm_le_of_mem_resolventSet_m: rcases on missing hz | yes (R01b_no_hz_FALSE: idOp, z = 1) | hypothesis load-bearing |
| m01c_resolvent_C_one | `C * ‖…‖` → `‖…‖` | 1 | L22 norm_le_of_mem_resolventSet_m: Type mismatch | yes (R01c_C_one_FALSE: idOp, z = 1/2, via mem_resolventSet_idOp) | constant load-bearing |
| m02_band_half_delta | `δ * ‖…‖` → `δ / 2 * ‖…‖` | 1 | L198 norm_unbOpB_idℂ_sub_smul_le_of_band_m: hfinal type mismatch | yes (R02_half_delta_FALSE: δ_{3/4}, r=0, δ=1) | band estimate sharp in δ |
| m03_support_no_hyp | drop `hr : r ∈ ρ(∫λdE)` | 1 | L203 exists_band_proj_zero_of_mem_resolventSet_m: unknown `hr` | yes (R03_no_hyp_FALSE: δ_0, r = 0) | |
| m03b_support_whole_line | conclusion band → `E(univ) = 0` | 1 | L210 exists_band_proj_zero_of_mem_resolventSet_m: application type mismatch | yes (R03b_whole_line_FALSE: δ_1, 0 ∈ ρ(idOp)) | |
| m04_cover_Icc | conclusion `Ioo a b` → `Icc a b` | 1 | L246 proj_Ioo_eq_zero_of_forall_band_m: Type mismatch | yes (R04_Icc_FALSE: δ_0 on (0,1)) | |
| m05_domtie_no_htie | drop `htie` | 1 | L65 eq_unbOperatorB_of_dom_tie_m: unknown `htie` | yes (R05_no_htie_FALSE: ∫λdδ_{−1} vs δ_1) | tie load-bearing |
| m06_repBW_swap_tie | `⟪Tx,y⟫` → `⟪y,Tx⟫` in the iff | 1 | L122/124 representsBW_iff_dom_tie_m: application type mismatch | yes (R06_swap_tie_FALSE: idOp/δ_1, x=1, y=i) | |
| m06b_repBW_no_dom | drop domain clause from the iff's RHS | 1 | L120/121 representsBW_iff_dom_tie_m: anonymous-constructor / rcases | **unsettled** | no counter-model in dim 1; truth value open (see findings) |
| m07_bounded_doubled | RHS `offDiagOpB` → `2 • offDiagOpB` | 1 | L43/48 unbOperatorB_eq_ofContinuousLinearMap_m: `show` fails | yes (R07_doubled_FALSE: f ≡ 1 on δ_1, graph at 1) | |
| m08_diag_neg_lam | RHS `diagPVM b lam` → `diagPVM b (−lam)` | 1 | L274 diagGapOperator_eq_unbOperatorB_m: Type mismatch | yes (R08_neg_lam_FALSE: every b, lam ≡ 1) | control uses landed thm + spectral_correspondenceB injectivity |
| m09_diagOnBasis_conj | LHS symbol → `conj ∘ f` | 1 | L281 diagOnBasis_eq_offDiagOpB_m: rewrite fails | yes (R09_conj_FALSE: every b, f ≡ i) | |
| m10_step_succ | RHS `stepSymbol f n` → `stepSymbol f (n+1)` | 1 | L260 stepApprox_eq_offDiagOpB_m: `rfl` fails | yes (R10_step_succ_FALSE: δ_0, f ≡ 1, n = 0) | |
| m11_cfc_neg / m11b (named binder) | RHS symbol `g` → `−g` | 1 | L297/L298 cfcApply_eq_offDiagOpB_spectralBorelPVM_m: deterministic TIMEOUT at isDefEq (500000 hb) | yes (R11_cfc_neg_FALSE: T = 1 on ℂ, g ≡ 1) | M1 kill was a timeout, not a type error; M2 settles it |
| m12_stone_neg_t | RHS `expFun t` → `expFun (−t)` | 1 | L25 spectralUnitaryOp_eq_pvmBorelOp_MUTANT: unsolved goals (twin `_m` pure kernel) | yes (R12_stone_neg_t_FALSE: pointPVM (π/2), t = 1: i ≠ −i) | separate file (imports StonesTheorem) |
| m13_iId_to_id | `iIdℂ` → `idℂ` in the negative control | 1 | L94/96 unbOperatorB_dirac_iIdℂ_not_selfAdjoint_m: rewrite fails | yes — mutated statement FALSE (R13_idℂ_mutant_FALSE via unbOperatorB_isSelfAdjoint) | calibration |
| m14_bothslots_add_hy | add `y ∈ D_f` inside the negated ∀ | 1 | L134/130 inner_unbOpB_y_arbitrary_false_m: application type mismatch | yes — mutated statement FALSE (R14_calibration_mutant_FALSE via inner_unbOpB) | calibration |
| m15_retired_no_spec_hyp (extra) | headline theorem, drop `_hspec_empty` | 1 | L37 vanishes_off_spectrum_MUTANT: unknown `_hspec_empty` (twin `_m` pure kernel) | yes (R15_no_spec_hyp_FALSE: pointPVM (1/2), S = {1/2} ⊆ (0,1)) | spectrum-free hypothesis load-bearing |

Totals: 19 mutants, 19 die inside their own declaration; 17 genuine falsity controls (incl. 2 calibrations), 1 TRUE mutation (m01 swap), 1 unsettled (m06b). Refutation sources: R01_resolvent, R02_R03_R04_R05_dirac, R06_R07_R10_bounded, R08_R09_diagonal, R11_cfc, R12_stone, R13_R14_calibrations, R15_retired (all rc=0, all `#print axioms` = [propext, Classical.choice, Quot.sound]).

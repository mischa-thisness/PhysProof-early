# mutate lens — findings (appended as established)

## M0 instrument check
- [info] KERNEL-CHECKED: `mutate_00_base.lean` (13 `_m` copies of the new declarations with proofs copied verbatim, importing BorelGradeUnbounded) compiles rc=0, zero errors, every `#print axioms` = [propext, Classical.choice, Quot.sound]. Evidence: META/s913-land-verify/mutate/mutate_00_base.out.
- [info] KERNEL-CHECKED (negative): planted-false control `mutate_00_ctrl.lean` (`theorem deliberately_false : (1:ℕ) = 2 := rfl`) fails rc=1 with "Not a definitional equality" and `#print axioms` shows [sorryAx]. The compile measures something. Evidence: mutate_00_ctrl.out.

## M1 semantic mutants (single-edit copies of mutate_00_base.lean; gen_mutants.py)
All 17 mutants compiled rc=1; in every case the FIRST error lies inside the mutated `_m` declaration and `#print axioms` shows `sorryAx` for that declaration ONLY (all other 12 `_m` copies stay [propext, Classical.choice, Quot.sound]). Evidence: mNN_*.out, decl map computed from line numbers.
- [info] m01_resolvent_swap (≤ direction swapped): dies L22 `R.le_opNorm` type mismatch — route kill. NOTE: the swapped statement is TRUE (C := 0), see M2.
- [info] m01b_resolvent_no_hz (drop hz): dies L16 rcases on missing hz — route kill; falsity control in M2.
- [info] m01c_resolvent_C_one (C := 1): dies L22 — route kill; falsity control in M2.
- [info] m02_band_half_delta (δ → δ/2): dies L198 (hfinal : ... ≤ (δ‖x‖)²) — route kill; falsity control in M2.
- [info] m03_support_no_hyp (drop resolvent hyp): dies L203 unknown `hr` — route kill; falsity control in M2.
- [info] m03b_support_whole_line (Ioo band → univ): dies L210 — route kill; falsity control in M2.
- [info] m04_cover_Icc (Ioo → Icc conclusion): dies L246 — route kill; falsity control in M2.
- [info] m05_domtie_no_htie (drop htie): dies L65 unknown `htie` — route kill; falsity control in M2.
- [info] m06_repBW_swap_tie (⟪Tx,y⟫ → ⟪y,Tx⟫): dies L122/124 — route kill; falsity control in M2.
- [info] m06b_repBW_no_dom (drop domain clause of the iff): dies L120/121 — route kill; truth value of the mutant NOT settled here (see M2 note).
- [info] m07_bounded_doubled (2 • offDiagOpB): dies L43/48 `show` fails — route kill; falsity control in M2.
- [info] m08_diag_neg_lam (lam → −lam on the right): dies L274 type mismatch — route kill; falsity control in M2.
- [info] m09_diagOnBasis_conj (conj ∘ f on the left): dies L281 rewrite fails — route kill; falsity control in M2.
- [info] m10_step_succ (stepSymbol f n → f (n+1)): dies L260 `rfl` fails — route kill; falsity control in M2.
- [info] m11_cfc_neg (g → −g on the right): dies L297 by DETERMINISTIC TIMEOUT (500000 heartbeats at isDefEq), not a type error — re-probed as m11b below.
- [info] m13_iId_to_id (iIdℂ → idℂ): dies L94/96 — route kill; the mutated statement is FALSE (calibration in M2).
- [info] m14_bothslots_add_hy (add y ∈ D_f): dies L134/130 — route kill; the mutated statement is FALSE (calibration in M2).

## M2 falsity controls (each a kernel theorem refuting the MUTATED statement, or proving it TRUE)
- [medium] KERNEL-CHECKED: m01 (inequality direction swapped in norm_le_of_mem_resolventSet) is a TRUE mutation — `R01_swap_is_TRUE` proves it for every T, z with C := 0 (R01_resolvent.out, pure kernel). The swap mutant carries no information about the landed statement; the ∃C makes the reversed bound vacuous. Replaced by two informative mutants below. (Finding about the mutant design, not about the landing.)
- [info] KERNEL-CHECKED: m01b (resolvent hypothesis dropped) FALSE — `R01b_no_hz_FALSE`: idOp on ℂ at the eigenvalue z = 1 (‖1‖ ≤ C·0). Genuine falsity control: the hypothesis is load-bearing.
- [info] KERNEL-CHECKED: m01c (C := 1, i.e. ‖x‖ ≤ ‖(T−z)x‖) FALSE — `R01c_C_one_FALSE`: idOp at z = 1/2 ∈ ρ(idOp) (`mem_resolventSet_idOp`, inverse (1−z)⁻¹), ‖(T−z)1‖ = 1/2. Genuine falsity control: the constant C = ‖R‖ is load-bearing.
- [info] KERNEL-CHECKED: m02 (δ → δ/2 in the band estimate) FALSE — `R02_half_delta_FALSE`: δ_{3/4} on ℂ, r = 0, δ = 1, w = 1: ‖(T − 0)·1‖ = 3/4 > 1/2. Genuine falsity control: the band estimate is sharp up to the factor δ.
- [info] KERNEL-CHECKED: m03 (resolvent hypothesis dropped from the support lemma) FALSE — `R03_no_hyp_FALSE`: δ_0 at r = 0, every band is id ≠ 0.
- [info] KERNEL-CHECKED: m03b (Ioo band → whole line, hypothesis kept) FALSE — `R03b_whole_line_FALSE`: δ_1 with 0 ∈ ρ(∫λ dδ_1) = ρ(idOp), E(ℝ) = id ≠ 0.
- [info] KERNEL-CHECKED: m04 (Ioo → Icc in the cover lemma's conclusion) FALSE — `R04_Icc_FALSE`: δ_0 on (0,1): every interior point has a zero band (δ := r) but E([0,1]) = id.
- [info] KERNEL-CHECKED: m05 (htie dropped from eq_unbOperatorB_of_dom_tie) FALSE — `R05_no_htie_FALSE`: T = ∫λ dδ_{−1} satisfies the domain clause of δ_1 on ℂ (both sides True) but ≠ ∫λ dδ_1 = idOp (`idOp_ne_unbOperatorB_dirac_neg`). The tie is load-bearing.
- [info] KERNEL-CHECKED: m06 (tie slots swapped, ⟪y, Tx⟫) FALSE — `R06_swap_tie_FALSE`: idOp/δ_1 satisfies RepresentsBW but at x = 1, y = i the swapped tie reads −i = i.
- [info] KERNEL-CHECKED: m07 (2 • offDiagOpB on the right) FALSE — `R07_doubled_FALSE`: f ≡ 1 on δ_1: graph of the left sends 1 ↦ 1, right sends 1 ↦ 2.
- [info] KERNEL-CHECKED: m10 (stepSymbol f n → f (n+1)) FALSE — `R10_step_succ_FALSE`: δ_0, f ≡ 1, n = 0: stepApprox is the empty sum 0, the level-1 symbol reads 1 at 0.
- [info] KERNEL-CHECKED: m12 (expFun t → expFun (−t)) FALSE — `R12_stone_neg_t_FALSE`: SpectralMeasure.ofBorelCalculus (pointPVM (π/2)) on ℂ, t = 1: U(1) = i, ∫e^{−iλ} dδ_{π/2} = −i. Uses (pointPVM θ).toBorelPVM = dirac θ (`pointPVM_toBorelPVM`, new here).
- [info] KERNEL-CHECKED: m13 (iIdℂ → idℂ) mutated statement FALSE — `R13_idℂ_mutant_FALSE` via unbOperatorB_isSelfAdjoint _ idℂ _ idℂ_real. Calibration: hreal is what the negative control needs.
- [info] KERNEL-CHECKED: m14 (add y ∈ D_f) mutated statement FALSE — `R14_calibration_mutant_FALSE` via inner_unbOpB. Calibration: the both-slots control negates exactly the one-slot version.
- [info] KERNEL-CHECKED: m09 (conj ∘ f on the left of diagOnBasis_eq_offDiagOpB) FALSE for EVERY Hilbert basis b and every lam — `R09_conj_FALSE` (f ≡ i: −i·b i = i·b i forces b i = 0).
- [info] KERNEL-CHECKED: m08 (lam → −lam on the right of diagGapOperator_eq_unbOperatorB) FALSE for EVERY Hilbert basis b at lam ≡ 1 — `R08_neg_lam_FALSE`: via the landed identification + injectivity of E ↦ ∫λ dE (`spectral_correspondenceB`), the mutant forces (diagPVM b 1).toBorelPVM = (diagPVM b (−1)).toBorelPVM, which differ on {1} at b i (indSymbol 1 vs 0), forcing b i = 0. Note this control USES the landed theorem and spectral_correspondenceB; it is a consistency refutation, not an independent one.
- [info] KERNEL-CHECKED: m11 (g → −g on the right of the CFC identification) FALSE — `R11_cfc_neg_FALSE`: T = 1 on ℂ, g ≡ 1: g(T) = 1 (cfcApply_const) but ∫(−g) dE_T = −1 (offDiagOpB_const). The M1 kill of m11/m11b was by heartbeat timeout only; this control settles that the mutated statement is false, so m11 is a genuine falsity control after all.
- [low] REASONED (unsettled): m06b (drop the domain clause from the right side of representsBW_iff_dom_tie) died as a route kill only; its truth value is NOT determined here. On ℂ every Borel PVM is a point mass and every self-adjoint operator is bounded, so no counter-model exists in dimension 1; a counter-model would need an unbounded self-adjoint T whose form on D(T) is the first-moment form of a PVM E with D(T) ⊄ D_E. Whether the tie alone forces the domain clause is an open question about the landed characterisation (if TRUE, the domain clause in representsBW_iff_dom_tie is redundant and the theorem could be strengthened). Not a defect of the landing.
- [info] Overall: of 18 mutants (17 on the M1 list incl. two extra variants + m12 Stone), ALL die inside their own declaration; 15 are GENUINE FALSITY CONTROLS (mutated statement kernel-refuted: m01b, m01c, m02, m03, m03b, m04, m05, m06, m07, m08, m09, m10, m11, m12 + calibrations m13, m14 whose mutated negations are kernel-proved); 1 is a TRUE mutation (m01 swap, vacuous by C := 0); 1 is unsettled (m06b).
- [info] KERNEL-CHECKED (extra, headline theorem): m15 — mathlib_debt_spectralMeasure_vanishes_off_spectrum with `_hspec_empty` dropped dies in its own declaration (unknown identifier, L37; unmutated `_m` twin pure kernel in the same file), and the mutated statement is FALSE — `R15_no_spec_hyp_FALSE`: SpectralMeasure.ofBorelCalculus (pointPVM (1/2)) on ℂ, (a,b) = (0,1), S = {1/2}: E(S) = id ≠ 0. The spectrum-free hypothesis of the retired theorem is load-bearing; `_hab` remains unused by the proof (as the docstring says).

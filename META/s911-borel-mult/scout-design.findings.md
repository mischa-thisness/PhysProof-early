# scout-design findings (s911)

## F1 (step 4, bridge) — NO operator-level bridge exists
- No theorem relates `offDiagOpB (E.toBorelPVM) f` to `pvmBorelOp E f` anywhere in PhysProof/ (grep toBorelPVM + offDiag / pvmBorelOp_eq_offDiagOpB: zero hits).
- Only measure-level ANONYMOUS examples in BorelPVM.lean:1178-1197 (scalarPVMMeasureB / offDiagComplexMeasureB of a restriction agree on measurable S; stepApprox rfl).
- Such a bridge would be ~10 lines (eq_offDiagOpB_of_inner + inner_pvmBorelOp + Measure.ext of the scalar measures), and would transfer pvmBorelOp_mul ONLY to BorelPVMs of the form E.toBorelPVM. NOT a substitute: spectral_theoremB's BorelPVM is not known to be a restriction (and generally can't be: Banach-Kuratowski).

## F2 (step 1) — offDiagOpB has ZERO downstream Lean consumers
- grep offDiagOpB / BorelGradeCalculus over PhysProof/: only BorelGradeCalculus.lean itself + PhysProof.lean (root import). Also META/borel-grade-s907/*.lean (s907 probe files, not in the build).
- All-sets analogue: pvmBorelOp_mul consumers are (a) norm_pvmBorelOp_apply_le_sharp SpectralMeasure.lean:3590 (via T*T = T_{f conj f}); (b) norm_pvmBorelOp_apply_sq :3660 (‖T_f x‖² = ∫‖f‖² dμ_x) which feeds cauchySeq_pvmBorelOp_symTrunc :3822 -> pvmUnbOp / pvmUnbOperator (unbounded calculus); (c) CalculusIdentification.lean:104 offDiagOp_mul (transfer).
- At B-grade (a) is ALREADY done without mul (norm_offDiagOpB_le_sharp via simple-fn fibres). So the first real B-grade consumer is the B-grade analogue of (b): norm_offDiagOpB_apply_sq, which is what an unbounded B-grade calculus (symTrunc Cauchy) needs.

## F3 (step 1) — consumer census, B grade
- Road data (.roads.json): road-2026-08-26-001 is LANDED; U3a-iv-borel-grade (landed s907) verify = "SpectralMeasureB consumers can be restated over it". NO road/unit exists yet for B-grade multiplicativity (s910 journal Next Priority #2 is the only carrier; JOURNAL/session-910*.md:75,85).
- Existing Lean consumers of a B-grade mul law: NONE (no file imports BorelGradeCalculus except PhysProof.lean).
- Would-be consumers (MISSING, named by their all-sets twins):
  * norm_offDiagOpB_apply_sq: ‖T_f x‖² = ∫‖f‖² dμ_x — twin norm_pvmBorelOp_apply_sq SpectralMeasure.lean:3660; needs mul(conj f, f) + offDiagOpB_adjoint. THE load-bearing one: feeds the unbounded truncation calculus (twin cauchySeq_pvmBorelOp_symTrunc :3822 -> pvmUnbOp :3955 -> pvmUnbOperator :4220).
  * B-grade Stone / unitary group e^{itH} over SpectralMeasureB (WightmanAxioms.lean:612 spectralMeasureH : SpectralMeasureB ...): group law & unitarity (twins spectralUnitaryOp_inner_preserving StonesTheorem.lean:785, spectralUnitaryGroup_map_add :865 via integralBoundedContinuous_comp at all-sets grade). Nothing B-grade exists.
  * offDiagOpB_mul_indicator / proj-right (twin pvmBorelOp_mul_indicator :3164) — a CONSEQUENCE, not a consumer.
  * norm_offDiagOpB_le_sharp: ALREADY DONE without mul (s908-910 fibre route) — the all-sets consumer (a) is pre-empted at B grade.
- B-grade projection identities already present (BoundedBorelIntegration.lean, NOT imported by BorelGradeCalculus.lean which imports only BorelPVM): proj_subset :68, proj_commute :77, proj_subset_zero :86, offDiagComplexMeasureB_proj_right :1418 (μ_{x,E(S)y}(U)=μ_{x,y}(U∩S)), scalarPVMMeasureB_proj :1433 (μ_{E(S)w}=μ_w|_S), stepApprox_mul_apply :1604 (level-n mult.), offDiagIntegralB_id_proj_self :1683. BoundedBorelIntegration imports only BorelPVM + Mathlib, so BorelGradeCalculus (or a new sibling) CAN import it without a cycle — check before duplicating.
- Stale docstring: SpectralTheorem.lean:53 still lists `functionalCalculus_comp` under "Main results" though it was removed s194 (:1932).

## F4 (step 2) — proposed statement ELABORATES (probe probes/scout_design_stmt.lean, only warning = the one sorry on the main law)
```
theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp
```
Corollaries proved in the probe FROM the sorry'd law (real bodies, all green, each <15 lines):
- offDiagOpB_congr (symbol congruence, NEW prerequisite, 2 lines: subst + offDiagOpB_bound_irrel) — needed by every corollary.
- offDiagOpB_comm: T_f∘T_g = T_g∘T_f (only factor witnesses; product bounds derived Cg*Cf / Cf*Cg).
- offDiagOpB_adjoint_comp_self: (T_f)†∘T_f = T_{(‖f‖²:ℝ):ℂ} — via offDiagOpB_adjoint + mul + Complex.mul_conj + normSq_eq_norm_sq. Direct input to norm_offDiagOpB_apply_sq.
- offDiagOpB_indicator_mul: T_{1_S}∘T_{1_T} = E(S∩T) — consistency with proj_inter.

## F5 (step 3) — CONTROLS all green (probes/scout_design_controls.lean; only warning = sorry'd main law)
- helper offDiagOpB_const: T_{const c} = c • 1 (congr + const_smul + one), 6 lines.
- C1 complex symbol: T_i ∘ T_i = -1 on BorelPVM ℂ (conjugation slip would give +1).
- C2 MUTANT refuted: ¬(T_i∘T_i = T_{conj i · i}) — proved False via the law (-1 ≠ 1 at T 1).
- C3 MUTANT refuted: ¬(T_1∘T_0 = T_1) (dropped factor) — existing API only.
- C4 MUTANT refuted: ¬(T_1∘T_1 = T_{1+1}) (sum-for-product) — via the law.
- C5 zero output bound + cancellation, arbitrary H: T_{1_S}∘T_{1_Sᶜ} = 0 with Cp := 0 though Cf=Cg=1.
- C6 zero-dim space ⊥ : Submodule ℂ ℂ admitted.
- C7 ORDER mutant T_f∘T_g = T_{f·g} is TRUE (ℂ commutative) → order is NOT a detection mechanism; conjugation (C1/C2) is.
- Non-vacuity (probes/scout_design_nonvac.lean, green): Nonempty (BorelPVM ℂ) via (ProjectionValuedMeasure.pointPVM 0).toBorelPVM (DyadicAveragedSampling.lean:238, public). Genuinely non-restricted instance: RMKSpectral.spectralBorelPVM T [Nontrivial H] (RMKSpectralConstruction.lean:2494).

## F6 — route ingredients (for the prover scouts; statement-design view only)
- All-sets chain: sandwich (pvmBorelOp_proj_sandwich :2892, via offDiagIntegral_self :2670 + scalarPVMMeasure_proj :2863) -> proj_left/right -> mul_const_indicator -> mulThrough_all (SimpleFunc.induction) -> DCT limit (offDiagIntegral_tendsto_of_dominated :3216 / pvmBorelOp_tendsto_weak :3245).
- B-grade: scalarPVMMeasureB_proj EXISTS (BoundedBorelIntegration.lean:1433, same statement). MISSING by name: offDiagIntegralB_self (diagonal collapse ⟪x,T_f x⟫=∫f dμ_x; integral_scalarPVMMeasureB_smul exists BorelPVM.lean:633), a general-sequence DCT offDiagIntegralB_tendsto_of_dominated (only the approxBounded-specific tendsto_offDiagIntegralB_approxBounded exists; the RHS sequence s_n·f is NOT an approxBounded sequence so the general form is needed), offDiagOpB_congr, sandwich/proj_left/proj_right at B grade.
- Import: BorelGradeCalculus imports only BorelPVM; BoundedBorelIntegration imports only BorelPVM+Mathlib -> a new sibling (or BorelGradeCalculus) may import it without cycle. Decide before re-proving scalarPVMMeasureB_proj.

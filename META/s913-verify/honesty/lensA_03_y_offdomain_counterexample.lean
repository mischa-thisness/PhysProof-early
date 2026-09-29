/-
Honesty lens, s913 verify. Task item 4: KERNEL-CHECK the module header's design claim
(BorelGradeUnbounded.lean lines 64-69), "reasoned, not kernel-checked" there:

  `inner_unbOpB` is FALSE if the requirement `y ∈ D_f` is dropped.

Concrete witness:
  H  = ℓ²(ℕ, ℂ)  (`DiagH`)
  E  = restriction of the diagonal PVM with eigenvalues λ_k = 2^k  (`diagPVM stdHilbertBasis`)
  f  = t ↦ t²  (unbounded, real, measurable)
  x  = e₀  (μ_x = δ_1, so x ∈ D_f and T_f x = f(1) e₀ = e₀)
  y  = (2^{-k})_k ∈ ℓ²,  y ∉ D_f  (∫ t² dμ_y = Σ 4^k 4^{-k} = ∞ already)
Then ⟪y, T_f x⟫ = ⟪y, e₀⟫ = 1, while every polarisation state y + c x has infinite first
moment of f (Σ 2^{2k} · 4^{-k} = ∞), so all four Bochner integrals in `offDiagIntegralB`
are the junk `0` and `offDiagIntegralB E f y x = 0 ≠ 1`.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter PhysProof PhysProof.BorelPVM PhysProof.UnboundedOperator

/-- Eigenvalues `2^k`. -/
noncomputable def lamC : ℕ → ℝ := fun k => (2 : ℝ) ^ k

theorem lamC_zero : lamC 0 = 1 := pow_zero 2

/-- The Borel PVM: restriction of the diagonal PVM. -/
noncomputable abbrev EC : BorelPVM DiagH := (diagPVM stdHilbertBasis lamC).toBorelPVM

/-- The unbounded symbol `t ↦ t²`. -/
noncomputable def fsq : ℝ → ℂ := fun t => ((t : ℂ)) ^ 2

theorem fsq_measurable : Measurable fsq := (Complex.continuous_ofReal.pow 2).measurable

/-- `x = e₀`. -/
noncomputable def x0 : DiagH := lp.single 2 0 (1 : ℂ)

theorem x0_apply_zero : x0 0 = 1 := lp.single_apply_self 2 0 1
theorem x0_apply_ne {k : ℕ} (hk : k ≠ 0) : x0 k = 0 := lp.single_apply_ne 2 0 1 hk
theorem norm_x0 : ‖x0‖ = 1 := by
  rw [x0, lp.norm_single (by norm_num)]; simp

theorem y_memℓp : Memℓp (fun k : ℕ => ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ)) 2 := by
  rw [memℓp_gen_iff (by simp)]
  have h2 : ((2 : ENNReal).toReal) = (2 : ℝ) := by simp
  simp only [h2]
  have : (fun k : ℕ => ‖((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ)‖ ^ (2 : ℝ))
      = fun k : ℕ => (1 / 4 : ℝ) ^ k := by
    funext k
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity), Real.rpow_two,
      ← pow_mul, mul_comm, pow_mul]
    norm_num
  rw [this]
  exact summable_geometric_of_lt_one (by norm_num) (by norm_num)

/-- `y = (2^{-k})_k`. -/
noncomputable def yC : DiagH := ⟨fun k => ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ), y_memℓp⟩

@[simp] theorem yC_apply (k : ℕ) : yC k = ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ) := rfl

/-! ### The PVM on `e₀` -/

theorem EC_proj_apply (S : Set ℝ) (hS : MeasurableSet S) (v : DiagH) (k : ℕ) :
    ((EC.proj S hS).toClm v) k = indSymbol lamC S k * v k := by
  have h := diagProj_repr_apply stdHilbertBasis lamC S v k
  exact h

theorem EC_proj_x0 (S : Set ℝ) (hS : MeasurableSet S) :
    (EC.proj S hS).toClm x0 = indSymbol lamC S 0 • x0 := by
  apply lp.ext
  funext k
  rw [EC_proj_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  by_cases hk : k = 0
  · subst hk; rfl
  · rw [x0_apply_ne hk, mul_zero, mul_zero]

/-- `μ_{e₀} = δ_1`. -/
theorem scalarPVMMeasureB_EC_x0 : scalarPVMMeasureB EC x0 = Measure.dirac 1 := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasureB_apply EC x0 S hS, EC_proj_x0, norm_smul, norm_x0, mul_one,
    Measure.dirac_apply' 1 hS]
  by_cases h : (1 : ℝ) ∈ S
  · rw [indSymbol_apply_mem (by rw [lamC_zero]; exact h), Set.indicator_of_mem h]; simp
  · rw [indSymbol_apply_notMem (by rw [lamC_zero]; exact h), Set.indicator_of_notMem h]; simp

theorem x0_mem : x0 ∈ unbDomainB EC fsq := by
  rw [mem_unbDomainB, scalarPVMMeasureB_EC_x0]
  exact integrable_dirac (by simp)

/-- `T_f e₀ = f(1) e₀ = e₀`, via the Born rule + isometry at the point mass. -/
theorem unbOpB_EC_x0 : unbOpB EC fsq fsq_measurable x0 = x0 := by
  have h1 : @inner ℂ DiagH _ x0 (unbOpB EC fsq fsq_measurable x0) = 1 := by
    rw [inner_unbOpB_self EC fsq fsq_measurable x0_mem, scalarPVMMeasureB_EC_x0, integral_dirac]
    simp [fsq]
  have h2 : ‖unbOpB EC fsq fsq_measurable x0‖ ^ 2 = 1 := by
    rw [norm_unbOpB_sq EC fsq fsq_measurable x0_mem, scalarPVMMeasureB_EC_x0, integral_dirac]
    simp [fsq]
  have h3 : @inner ℂ DiagH _ (unbOpB EC fsq fsq_measurable x0) x0 = 1 := by
    rw [← inner_conj_symm, h1]; simp
  have h4 : ‖unbOpB EC fsq fsq_measurable x0 - x0‖ ^ 2 = 0 := by
    rw [norm_sub_sq (𝕜 := ℂ), h2, h3, norm_x0]; norm_num
  have h5 : ‖unbOpB EC fsq fsq_measurable x0 - x0‖ = 0 :=
    pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h4
  exact sub_eq_zero.mp (norm_eq_zero.mp h5)

/-! ### The left side -/

theorem inner_yC_x0 : @inner ℂ DiagH _ yC x0 = 1 := by
  rw [x0, lp.inner_single_right]
  simp

/-! ### The right side: every polarisation state has infinite first moment of `f` -/

theorem not_integrable_fsq (c : ℂ) :
    ¬ Integrable fsq (scalarPVMMeasureB EC (yC + c • x0)) := by
  intro hint
  have hsq : Integrable (fun t => ‖idℂ t‖ ^ 2) (scalarPVMMeasureB EC (yC + c • x0)) := by
    refine hint.norm.congr (Eventually.of_forall (fun t => ?_))
    simp [fsq, idℂ, norm_pow]
  have hmemB : yC + c • x0 ∈ unbDomainB EC idℂ := hsq
  have hdom : (diagOpMax lamC).domain = (unbOperatorB EC idℂ idℂ_measurable).domain :=
    congrArg UnboundedOperator.domain (diagOpMax_eq_unbOperatorB lamC)
  have hmax : yC + c • x0 ∈ maxDomain lamC := by
    show yC + c • x0 ∈ (diagOpMax lamC).domain
    rw [hdom]; exact hmemB
  rw [mem_maxDomain, memℓp_gen_iff (by simp)] at hmax
  have hshift := (summable_nat_add_iff 1).mpr hmax
  have hone : (fun n : ℕ => ‖(lamC (n + 1) : ℂ) * (yC + c • x0) (n + 1)‖ ^ (2 : ENNReal).toReal)
      = fun _ => (1 : ℝ) := by
    funext n
    rw [lp.coeFn_add, lp.coeFn_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, yC_apply,
      x0_apply_ne (Nat.succ_ne_zero n), mul_zero, add_zero]
    simp only [lamC]
    rw [← Complex.ofReal_mul, Complex.norm_real, Real.norm_eq_abs, ← mul_pow]
    norm_num
  rw [hone] at hshift
  have hlim := hshift.tendsto_atTop_zero
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique tendsto_const_nhds hlim
  exact one_ne_zero h10

theorem offDiagIntegralB_EC_yC_x0 : offDiagIntegralB EC fsq yC x0 = 0 := by
  have h : ∀ c : ℂ, ∫ t, fsq t ∂(scalarPVMMeasureB EC (yC + c • x0)) = 0 :=
    fun c => integral_undef (not_integrable_fsq c)
  have e1 : yC + x0 = yC + (1 : ℂ) • x0 := by rw [one_smul]
  have e2 : yC - x0 = yC + (-1 : ℂ) • x0 := by rw [neg_one_smul, sub_eq_add_neg]
  have e3 : yC - Complex.I • x0 = yC + (-Complex.I) • x0 := by rw [neg_smul, sub_eq_add_neg]
  simp only [offDiagIntegralB]
  rw [e1, e2, e3, h, h, h, h]
  simp

/-! ### The verdicts -/

/-- `y ∉ D_f` (sanity: otherwise `inner_unbOpB` would contradict the theorem below). -/
theorem yC_not_mem : yC ∉ unbDomainB EC fsq := by
  intro hy
  have hint := integrable_of_mem_unbDomainB EC fsq fsq_measurable hy
  have h0 : yC + (0 : ℂ) • x0 = yC := by simp
  exact not_integrable_fsq 0 (by rwa [h0])

/-- **KERNEL-CHECKED design point**: with `y` arbitrary, the defining property is FALSE. -/
theorem inner_unbOpB_y_arbitrary_false :
    ¬ (∀ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
        x ∈ unbDomainB E f →
        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) := by
  intro h
  have := h EC fsq fsq_measurable x0 yC x0_mem
  rw [unbOpB_EC_x0, inner_yC_x0, offDiagIntegralB_EC_yC_x0] at this
  exact one_ne_zero this

/-- The explicit witness, with both the domain facts and the value gap. -/
theorem inner_unbOpB_y_offdomain_witness :
    ∃ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
      x ∈ unbDomainB E f ∧ y ∉ unbDomainB E f ∧
      @inner ℂ DiagH _ y (unbOpB E f hf x) = 1 ∧ offDiagIntegralB E f y x = 0 :=
  ⟨EC, fsq, fsq_measurable, x0, yC, x0_mem, yC_not_mem,
    by rw [unbOpB_EC_x0, inner_yC_x0], offDiagIntegralB_EC_yC_x0⟩

#print axioms inner_unbOpB_y_arbitrary_false
#print axioms inner_unbOpB_y_offdomain_witness

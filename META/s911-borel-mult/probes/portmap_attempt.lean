import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration

/-! Port-map probe (s911, scout-portmap): the MISSING B-grade lemmas of the
multiplicativity chain, stated against the real B-grade API. ATTEMPT variant: every
body is now a verbatim port and the file is sorry-free (s911 scout-portmap). -/

open MeasureTheory

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### Diagonal layer -/

/-- `μ_0 = 0` at Borel grade. -/
theorem scalarPVMMeasureB_zero' (E : BorelPVM H) : scalarPVMMeasureB E 0 = 0 := by
  have h := scalarPVMMeasureB_smul_measure E 0 0
  simpa using h

/-- twin of `offDiagIntegral_self` -/
theorem offDiagIntegralB_self (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegralB E f x x = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  have e2 : x + x = (2 : ℂ) • x := by rw [two_smul]
  have e0 : x - x = (0 : ℂ) • x := by rw [sub_self, zero_smul]
  have em : x - Complex.I • x = ((1 : ℂ) - Complex.I) • x := by
    rw [sub_smul, one_smul]
  have ep : x + Complex.I • x = ((1 : ℂ) + Complex.I) • x := by
    rw [add_smul, one_smul]
  simp only [offDiagIntegralB, e2, e0, em, ep, integral_scalarPVMMeasureB_smul]
  have n2 : ‖(2 : ℂ)‖ = 2 := by norm_num
  have nmp : ‖(1 : ℂ) - Complex.I‖ = ‖(1 : ℂ) + Complex.I‖ := by
    have hc : (1 : ℂ) - Complex.I = (starRingEnd ℂ) ((1 : ℂ) + Complex.I) := by
      simp [sub_eq_add_neg]
    rw [hc, RCLike.norm_conj]
  rw [n2, nmp, norm_zero]
  simp only [Complex.real_smul]
  push_cast
  ring

/-- twin of `inner_pvmBorelOp_self` -/
theorem inner_offDiagOpB_self (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    @inner ℂ H _ x (offDiagOpB E f hm hb x) = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [offDiagOpB_inner, offDiagIntegralB_self]

/-! ### Bounded convergence (general symbol sequences) -/

/-- twin of `integral_scalarPVMMeasure_tendsto_of_dominated` -/
theorem integral_scalarPVMMeasureB_tendsto_of_dominated (E : BorelPVM H)
    (v : H) {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) :
    Filter.Tendsto (fun n => ∫ t, g n t ∂(scalarPVMMeasureB E v)) Filter.atTop
      (nhds (∫ t, G t ∂(scalarPVMMeasureB E v))) := by
  -- PROVED (verbatim port)
  exact tendsto_integral_of_dominated_convergence (fun _ => C)
    (fun n => (hmeas n).aestronglyMeasurable) (integrable_const C)
    (fun n => Filter.Eventually.of_forall (fun t => hbdd n t))
    (Filter.Eventually.of_forall hlim)

/-- twin of `offDiagIntegral_tendsto_of_dominated` -/
theorem offDiagIntegralB_tendsto_of_dominated (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto (fun n => offDiagIntegralB E (g n) x y) Filter.atTop
      (nhds (offDiagIntegralB E G x y)) := by
  -- PROVED (verbatim port)
  simp only [offDiagIntegralB]
  have h₁ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x + y) hmeas hbdd hlim
  have h₂ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x - y) hmeas hbdd hlim
  have h₃ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x - Complex.I • y)
    hmeas hbdd hlim
  have h₄ := integral_scalarPVMMeasureB_tendsto_of_dominated E (x + Complex.I • y)
    hmeas hbdd hlim
  exact (((h₁.sub h₂).add (((h₃.sub h₄)).mul tendsto_const_nhds)).div_const 4)

/-- twin of `pvmBorelOp_tendsto_weak` -/
theorem offDiagOpB_tendsto_weak (E : BorelPVM H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto
      (fun n => @inner ℂ H _ x ((offDiagOpB E (g n) (hmeas n) (fun t => hbdd n t)) y))
      Filter.atTop (nhds (@inner ℂ H _ x ((offDiagOpB E G hmG hbG) y))) := by
  -- PROVED (verbatim port)
  simp only [offDiagOpB_inner]
  exact offDiagIntegralB_tendsto_of_dominated E hmeas hbdd hlim x y

/-! ### Congruence -/

/-- twin of `pvmBorelOp_congr'` (different symbols, equal as functions, independent bounds) -/
theorem offDiagOpB_congr' (E : BorelPVM H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂)
    {C₁ C₂ : ℝ} (m₁ : Measurable f₁) (b₁ : ∀ t, ‖f₁ t‖ ≤ C₁)
    (m₂ : Measurable f₂) (b₂ : ∀ t, ‖f₂ t‖ ≤ C₂) :
    offDiagOpB E f₁ m₁ b₁ = offDiagOpB E f₂ m₂ b₂ := by
  subst h; exact offDiagOpB_bound_irrel E f₁ m₁ m₂ b₁ b₂

/-! ### Projection algebra at B grade -/

theorem proj_idemB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj S hS).toClm ((E.proj S hS).toClm v) = (E.proj S hS).toClm v :=
  (E.proj S hS).apply_apply v

theorem proj_mul_complB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj S hS).toClm ((E.proj Sᶜ hS.compl).toClm v) = 0 := by
  have h := E.proj_inter S Sᶜ hS hS.compl
  rw [E.proj_congr (Set.inter_compl_self S) _ MeasurableSet.empty, E.proj_empty] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  rw [← this]
  simp [OrthogonalProjection.zero]

theorem proj_compl_mulB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj Sᶜ hS.compl).toClm ((E.proj S hS).toClm v) = 0 := by
  have h := E.proj_inter Sᶜ S hS.compl hS
  rw [E.proj_congr (Set.compl_inter_self S) _ MeasurableSet.empty, E.proj_empty] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  rw [← this]
  simp [OrthogonalProjection.zero]

/-! ### Projections and the calculus -/

/-- twin of `pvmBorelOp_proj_sandwich` -/
theorem offDiagOpB_proj_sandwich (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S hS).toClm).comp ((offDiagOpB E g hm hb).comp ((E.proj S hS).toClm))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  set A : H →L[ℂ] H :=
    ((E.proj S hS).toClm).comp ((offDiagOpB E g hm hb).comp ((E.proj S hS).toClm)) with hA
  set B : H →L[ℂ] H :=
    offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs with hB
  have hzero : ∀ x : H, @inner ℂ H _ ((A - B) x) x = 0 := by
    intro x
    have hAx : @inner ℂ H _ (A x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasureB E x)) := by
      have h1 : @inner ℂ H _ (A x) x
          = @inner ℂ H _ ((offDiagOpB E g hm hb) ((E.proj S hS).toClm x))
              ((E.proj S hS).toClm x) := by
        rw [hA]
        simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
        rw [(E.proj S hS).self_adjoint]
      rw [h1, ← inner_conj_symm, inner_offDiagOpB_self,
          scalarPVMMeasureB_proj E x hS, ← integral_indicator hS]
    have hBx : @inner ℂ H _ (B x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasureB E x)) := by
      rw [hB, ← inner_conj_symm, inner_offDiagOpB_self,
        ProjectionValuedMeasure.indicator_mul_eq]
    rw [ContinuousLinearMap.sub_apply, inner_sub_left, hAx, hBx, sub_self]
  have hlin := (inner_map_self_eq_zero ((A - B).toLinearMap)).mp hzero
  have hv : ∀ v : H, (A - B) v = 0 := fun v => LinearMap.ext_iff.mp hlin v
  ext v
  have hvv := hv v
  rw [ContinuousLinearMap.sub_apply, sub_eq_zero] at hvv
  exact hvv

/-! ### Symbol helpers (B-grade copies of the PRIVATE all-sets helpers) -/

theorem indicator_mul_boundB {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C)
    (hb : ∀ t, ‖g t‖ ≤ C) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
  by_cases h : t ∈ S
  · rw [Set.indicator_of_mem h, one_mul]; exact hb t
  · rw [Set.indicator_of_notMem h, zero_mul, norm_zero]; exact hC

theorem indicator_mul_measB {S : Set ℝ} (hS : MeasurableSet S) {g : ℝ → ℂ}
    (hm : Measurable g) :
    Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) :=
  (measurable_const.indicator hS).mul hm

theorem indicator_splitB (S : Set ℝ) (g : ℝ → ℂ) :
    (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) = g := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

theorem indicator_const_eq_smulB (S : Set ℝ) (c : ℂ) :
    (fun t => S.indicator (fun _ => c) t)
      = fun t => c • (S.indicator (fun _ => (1 : ℂ)) t) := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

theorem simpleFunc_boundedB (s : SimpleFunc ℝ ℂ) :
    ∃ C : ℝ, ∀ t : ℝ, ‖s t‖ ≤ C := by
  obtain ⟨C, hC⟩ := (s.map (fun z : ℂ => ‖z‖)).exists_forall_le
  exact ⟨C, fun t => hC t⟩

theorem mul_boundB {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

/-- twin of `pvmBorelOp_proj_right_of` (complement witnesses derived) -/
theorem offDiagOpB_proj_right_of (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    (offDiagOpB E g hm hb).comp ((E.proj S hS).toClm)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  have hsplit := indicator_splitB S g
  have hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) :=
    indicator_mul_measB hS.compl hm
  have hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C :=
    indicator_mul_boundB hC hb
  have hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) := by rw [hsplit]; exact hm
  have hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
    intro t; rw [congrFun hsplit t]; exact hb t
  have hsS := offDiagOpB_proj_sandwich E g hm hb hS hms hbs
  have hsC := offDiagOpB_proj_sandwich E g hm hb hS.compl hmc hbc
  have hTsum : offDiagOpB E g hm hb
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        + offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc := by
    rw [offDiagOpB_congr' E hsplit.symm hm hb hmsum hbsum]
    exact offDiagOpB_add E _ _ hms hbs hmc hbc hmsum hbsum
  ext x
  have hAP : offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        ((E.proj S hS).toClm x)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x := by
    have h1 : ∀ v : H,
        offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs v
          = (E.proj S hS).toClm ((offDiagOpB E g hm hb) ((E.proj S hS).toClm v)) := by
      intro v
      conv_lhs => rw [← hsS]
      rfl
    rw [h1, h1 x, proj_idemB]
  have hBP : offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc
      ((E.proj S hS).toClm x) = 0 := by
    have h2 : ∀ v : H,
        offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc v
          = (E.proj Sᶜ hS.compl).toClm ((offDiagOpB E g hm hb)
              ((E.proj Sᶜ hS.compl).toClm v)) := by
      intro v
      conv_lhs => rw [← hsC]
      rfl
    rw [h2, proj_compl_mulB]
    simp
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [hTsum]
  simp only [ContinuousLinearMap.add_apply, hAP, hBP, add_zero]

/-- twin of `pvmBorelOp_mul_const_indicator` -/
theorem offDiagOpB_mul_const_indicator (E : BorelPVM H) (f : ℝ → ℂ)
    (c : ℂ) {S : Set ℝ} (hS : MeasurableSet S) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (fun t => S.indicator (fun _ => c) t))
    (hbg : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg)
    (hmp : Measurable (fun t => S.indicator (fun _ => c) t * f t))
    (hbp : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp
        (offDiagOpB E (fun t => S.indicator (fun _ => c) t) hmg hbg)
      = offDiagOpB E (fun t => S.indicator (fun _ => c) t * f t) hmp hbp := by
  have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
  have hm1 := indicatorB_one_measurable hS
  have hb1 := indicatorB_one_bdd S
  have hmsf : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) :=
    indicator_mul_measB hS hmf
  have hbsf : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ Cf :=
    indicator_mul_boundB hCf hbf
  have hmcsf : Measurable (fun t => c • (S.indicator (fun _ => (1 : ℂ)) t * f t)) :=
    hmsf.const_smul c
  have hbcsf : ∀ t, ‖c • (S.indicator (fun _ => (1 : ℂ)) t * f t)‖ ≤ ‖c‖ * Cf := by
    intro t
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_left (hbsf t) (norm_nonneg c)
  have hgc : offDiagOpB E (fun t => S.indicator (fun _ => c) t) hmg hbg
      = c • ((E.proj S hS).toClm) := by
    rw [offDiagOpB_congr' E (indicator_const_eq_smulB S c) hmg hbg
      (hm1.const_smul c) (fun t => by
        rw [← congrFun (indicator_const_eq_smulB S c) t]; exact hbg t)]
    rw [offDiagOpB_const_smul E c _ hm1 hb1, offDiagOpB_indicator E hS hm1 hb1]
  rw [hgc, ContinuousLinearMap.comp_smul, offDiagOpB_proj_right_of E f hmf hbf hS hmsf hbsf,
      ← offDiagOpB_const_smul E c _ hmsf hbsf hmcsf hbcsf]
  refine offDiagOpB_congr' E ?_ hmcsf hbcsf hmp hbp
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- twin of the private `MulThrough` -/
def MulThroughB (E : BorelPVM H) (s : SimpleFunc ℝ ℂ) : Prop :=
  ∀ (f : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (⇑s)) (hbg : ∀ t, ‖s t‖ ≤ Cg)
    (hmp : Measurable (fun t => s t * f t)) (hbp : ∀ t, ‖s t * f t‖ ≤ Cp),
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E (⇑s) hmg hbg)
      = offDiagOpB E (fun t => s t * f t) hmp hbp

/-- twin of the private `mulThrough_all` -/
theorem mulThroughB_all (E : BorelPVM H) (s : SimpleFunc ℝ ℂ) : MulThroughB E s := by
  induction s using MeasureTheory.SimpleFunc.induction with
  | @const c S hS =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      have hcoe : ⇑(MeasureTheory.SimpleFunc.piecewise S hS
          (MeasureTheory.SimpleFunc.const ℝ c) (MeasureTheory.SimpleFunc.const ℝ 0))
          = fun t => S.indicator (fun _ => c) t := by
        funext t
        by_cases h : t ∈ S <;>
          simp [MeasureTheory.SimpleFunc.coe_piecewise, Set.piecewise, h,
            Set.indicator_of_mem, Set.indicator_of_notMem]
      have hmg' : Measurable (fun t => S.indicator (fun _ => c) t) := hcoe ▸ hmg
      have hbg' : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg := by
        intro t; rw [← congrFun hcoe t]; exact hbg t
      have hmp' : Measurable (fun t => S.indicator (fun _ => c) t * f t) := hmg'.mul hmf
      have hbp' : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp := by
        intro t; rw [← congrFun hcoe t]; exact hbp t
      rw [offDiagOpB_congr' E hcoe hmg hbg hmg' hbg',
          offDiagOpB_congr' E (by rw [hcoe] :
            (fun t => (MeasureTheory.SimpleFunc.piecewise S hS
              (MeasureTheory.SimpleFunc.const ℝ c)
              (MeasureTheory.SimpleFunc.const ℝ 0)) t * f t)
              = fun t => S.indicator (fun _ => c) t * f t) hmp hbp hmp' hbp']
      exact offDiagOpB_mul_const_indicator E f c hS hmf hbf hmg' hbg' hmp' hbp'
  | @add s₁ s₂ _hdisj ih₁ ih₂ =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
      obtain ⟨C₁, hC₁⟩ := simpleFunc_boundedB s₁
      obtain ⟨C₂, hC₂⟩ := simpleFunc_boundedB s₂
      have hC₁0 : 0 ≤ C₁ := le_trans (norm_nonneg _) (hC₁ 0)
      have hC₂0 : 0 ≤ C₂ := le_trans (norm_nonneg _) (hC₂ 0)
      have hm₁ : Measurable (⇑s₁) := s₁.measurable
      have hm₂ : Measurable (⇑s₂) := s₂.measurable
      have hmp₁ : Measurable (fun t => s₁ t * f t) := hm₁.mul hmf
      have hmp₂ : Measurable (fun t => s₂ t * f t) := hm₂.mul hmf
      have hbp₁ : ∀ t, ‖s₁ t * f t‖ ≤ C₁ * Cf := mul_boundB hC₁0 hC₁ hbf
      have hbp₂ : ∀ t, ‖s₂ t * f t‖ ≤ C₂ * Cf := mul_boundB hC₂0 hC₂ hbf
      have hcoe : ⇑(s₁ + s₂) = fun t => s₁ t + s₂ t := by
        funext t; simp [MeasureTheory.SimpleFunc.coe_add]
      have hsplit : (fun t => (s₁ + s₂) t * f t)
          = fun t => s₁ t * f t + s₂ t * f t := by
        funext t; rw [congrFun hcoe t]; ring
      have hAdd : offDiagOpB E (⇑(s₁ + s₂)) hmg hbg
          = offDiagOpB E (⇑s₁) hm₁ hC₁ + offDiagOpB E (⇑s₂) hm₂ hC₂ := by
        rw [offDiagOpB_congr' E hcoe hmg hbg (hm₁.add hm₂)
          (fun t => by rw [← congrFun hcoe t]; exact hbg t)]
        exact offDiagOpB_add E _ _ hm₁ hC₁ hm₂ hC₂ _ _
      rw [hAdd, ContinuousLinearMap.comp_add,
          ih₁ f hmf hbf hm₁ hC₁ hmp₁ hbp₁, ih₂ f hmf hbf hm₂ hC₂ hmp₂ hbp₂,
          offDiagOpB_congr' E hsplit hmp hbp (hmp₁.add hmp₂)
            (fun t => by rw [← congrFun hsplit t]; exact hbp t)]
      exact (offDiagOpB_add E _ _ hmp₁ hbp₁ hmp₂ hbp₂ _ _).symm

/-- **The target**: twin of `pvmBorelOp_mul`, same statement shape, independent bounds. -/
theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: approxBounded (bound Cg, no factor 2)
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr' E rfl hmp hbp hmp hbp2, hadj, hlimeq]

/-! ### Non-vacuity of the target statement: hypotheses instantiate on a concrete
pair (f = 1, g = 1_S) for an arbitrary BorelPVM. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun _ => (1 : ℂ)) measurable_const (fun _ => by simp : ∀ _ : ℝ, ‖(1 : ℂ)‖ ≤ 1)).comp
        (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
          (indicatorB_one_measurable hS) (indicatorB_one_bdd S))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * 1)
          ((indicatorB_one_measurable hS).mul measurable_const)
          (C := 1) (fun t => by simpa using indicatorB_one_bdd S t) :=
  offDiagOpB_mul E _ _ _ _ _ _ _ _

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.offDiagOpB_mul

#print axioms PhysProof.BorelPVM.offDiagOpB_proj_right_of
#print axioms PhysProof.BorelPVM.mulThroughB_all
#print axioms PhysProof.BorelPVM.offDiagIntegralB_self

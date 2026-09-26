import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration

/-! Port-map probe (s911, scout-portmap): the MISSING B-grade lemmas of the
multiplicativity chain, stated against the real B-grade API. Bodies are `sorry`
unless a proof went through on the first try (marked PROVED). -/

open MeasureTheory

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### Diagonal layer -/

/-- `μ_0 = 0` at Borel grade. -/
theorem scalarPVMMeasureB_zero' (E : BorelPVM H) : scalarPVMMeasureB E 0 = 0 := by
  sorry

/-- twin of `offDiagIntegral_self` -/
theorem offDiagIntegralB_self (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegralB E f x x = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  sorry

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
  sorry

theorem proj_compl_mulB (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) (v : H) :
    (E.proj Sᶜ hS.compl).toClm ((E.proj S hS).toClm v) = 0 := by
  sorry

/-! ### Projections and the calculus -/

/-- twin of `pvmBorelOp_proj_sandwich` -/
theorem offDiagOpB_proj_sandwich (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S hS).toClm).comp ((offDiagOpB E g hm hb).comp ((E.proj S hS).toClm))
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  sorry

/-- twin of `pvmBorelOp_proj_right_of` (complement witnesses derived) -/
theorem offDiagOpB_proj_right_of (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    (offDiagOpB E g hm hb).comp ((E.proj S hS).toClm)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  sorry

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
  sorry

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
  sorry

/-- **The target**: twin of `pvmBorelOp_mul`, same statement shape, independent bounds. -/
theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  sorry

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

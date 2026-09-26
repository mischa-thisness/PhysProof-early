/-
s911 scout-design probe: the proposed B-grade multiplicativity statement, elaborated
against the real API with a `sorry` body, plus the cheap corollaries DERIVED from it
(their bodies are real proofs modulo the one sorry) and the controls.
NOT for the build: lives under META/.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open MeasureTheory

namespace PhysProof

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- PROPOSED MAIN LAW — mirrors `ProjectionValuedMeasure.pvmBorelOp_mul` token for token:
same composition order (`T_f ∘ T_g = T_{g·f}`), independent bounds `Cf Cg Cp`,
measurability witness for the product supplied by the caller. -/
theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  sorry -- NOTE: probe only; the proof is the unit.

/-- Symbol congruence (does not exist at B grade yet; `offDiagOpB_bound_irrel` is the
same-`f` special case). Needed by every corollary that rewrites the symbol. -/
theorem offDiagOpB_congr (E : BorelPVM H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂) {C₁ C₂ : ℝ}
    (hm₁ : Measurable f₁) (hb₁ : ∀ t, ‖f₁ t‖ ≤ C₁)
    (hm₂ : Measurable f₂) (hb₂ : ∀ t, ‖f₂ t‖ ≤ C₂) :
    offDiagOpB E f₁ hm₁ hb₁ = offDiagOpB E f₂ hm₂ hb₂ := by
  subst h
  exact offDiagOpB_bound_irrel E f₁ hm₁ hm₂ hb₁ hb₂

/-- COROLLARY 1 — commutation `T_f T_g = T_g T_f`. Bounds on the two products are
derived, so the caller supplies nothing beyond the two factors. -/
theorem offDiagOpB_comm (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = (offDiagOpB E g hmg hbg).comp (offDiagOpB E f hmf hbf) := by
  have hCf : 0 ≤ Cf := (norm_nonneg _).trans (hbf 0)
  have hbgf : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := fun t => by
    rw [norm_mul]; exact mul_le_mul (hbg t) (hbf t) (norm_nonneg _)
      ((norm_nonneg _).trans (hbg t))
  have hbfg : ∀ t, ‖f t * g t‖ ≤ Cf * Cg := fun t => by
    rw [norm_mul]; exact mul_le_mul (hbf t) (hbg t) (norm_nonneg _) hCf
  rw [offDiagOpB_mul E f g hmf hbf hmg hbg (hmg.mul hmf) hbgf,
    offDiagOpB_mul E g f hmg hbg hmf hbf (hmf.mul hmg) hbfg]
  exact offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) _ _ _ _

/-- COROLLARY 2 — the adjoint-product law `T_f† T_f = T_{|f|²}`, the input of the
isometry formula `‖T_f x‖² = ∫ ‖f‖² dμ_x` (twin `norm_pvmBorelOp_apply_sq`). -/
theorem offDiagOpB_adjoint_comp_self (E : BorelPVM H) (f : ℝ → ℂ) {C Cp : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hmp : Measurable fun t => (((‖f t‖ ^ 2 : ℝ)) : ℂ))
    (hbp : ∀ t, ‖(((‖f t‖ ^ 2 : ℝ)) : ℂ)‖ ≤ Cp) :
    (ContinuousLinearMap.adjoint (offDiagOpB E f hm hb)).comp (offDiagOpB E f hm hb)
      = offDiagOpB E (fun t => (((‖f t‖ ^ 2 : ℝ)) : ℂ)) hmp hbp := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hb 0)
  have hbfc : ∀ t, ‖f t * (starRingEnd ℂ) (f t)‖ ≤ C * C := fun t => by
    rw [norm_mul, Complex.norm_conj]; exact mul_le_mul (hb t) (hb t) (norm_nonneg _) hC
  rw [offDiagOpB_adjoint, offDiagOpB_mul E _ f _ _ hm hb
    (hm.mul (measurableB_conj_comp hm)) hbfc]
  refine offDiagOpB_congr E (funext fun t => ?_) _ _ _ _
  rw [Complex.mul_conj, Complex.normSq_eq_norm_sq]

/-- COROLLARY 3 — the indicator product computed THROUGH the calculus lands on the
PVM's own `proj_inter`: `T_{1_S} T_{1_T} = E(S ∩ T)`. A consistency control. -/
theorem offDiagOpB_indicator_mul (E : BorelPVM H) {S T : Set ℝ}
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS) (indicatorB_one_bdd S)).comp
      (offDiagOpB E (fun t => T.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hT) (indicatorB_one_bdd T))
      = (E.proj (S ∩ T) (hS.inter hT)).toClm := by
  have hfun : (fun t => T.indicator (fun _ => (1 : ℂ)) t * S.indicator (fun _ => (1 : ℂ)) t)
      = fun t => (S ∩ T).indicator (fun _ => (1 : ℂ)) t := by
    funext t
    by_cases hs : t ∈ S <;> by_cases ht : t ∈ T <;> simp [Set.indicator, hs, ht]
  rw [offDiagOpB_mul E _ _ _ _ _ _
      ((indicatorB_one_measurable hT).mul (indicatorB_one_measurable hS))
      (Cp := 1) (fun t => by rw [congrFun hfun t]; exact indicatorB_one_bdd _ t),
    offDiagOpB_congr E hfun _ _ (indicatorB_one_measurable (hS.inter hT))
      (indicatorB_one_bdd _),
    offDiagOpB_indicator]

#check @offDiagOpB_mul
#check @offDiagOpB_congr
#check @offDiagOpB_comm
#check @offDiagOpB_adjoint_comp_self
#check @offDiagOpB_indicator_mul

end BorelPVM

end PhysProof

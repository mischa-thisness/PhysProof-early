/- M2 falsity control for m11 (g → −g on the right of the CFC identification). -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory
namespace PhysProof
open BorelPVM

/-- m11 is FALSE: `T = 1` on `ℂ`, `g ≡ 1`: `g(T) = 1` but `∫ (−g) dE_T = −1`. -/
theorem R11_cfc_neg_FALSE :
    ¬ (∀ (T : BoundedSelfAdjoint ℂ) (g : C(ℝ, ℝ)) (C : ℝ)
        (hb' : ∀ t, ‖((-g t : ℝ) : ℂ)‖ ≤ C),
        (T.cfcApply ⇑g).toClm
          = offDiagOpB (RMKSpectral.spectralBorelPVM T) (fun t => ((-g t : ℝ) : ℂ))
              (Complex.continuous_ofReal.comp g.continuous.neg).measurable hb') := by
  intro h
  let T : BoundedSelfAdjoint ℂ := ⟨1, fun x y => by simp⟩
  let g : C(ℝ, ℝ) := ⟨fun _ => 1, continuous_const⟩
  have h1 := h T g (1 : ℝ) (fun t => by simp [g])
  have hL : (T.cfcApply ⇑g).toClm = 1 := by
    have hc := T.cfcApply_const 1
    rw [show (⇑g : ℝ → ℝ) = fun _ => 1 from rfl, hc]
    simp
  have hfun : (fun t : ℝ => ((-g t : ℝ) : ℂ)) = fun _ : ℝ => (-1 : ℂ) := by
    funext t
    simp [g]
  have hR : offDiagOpB (RMKSpectral.spectralBorelPVM T) (fun t => ((-g t : ℝ) : ℂ))
      (Complex.continuous_ofReal.comp g.continuous.neg).measurable (C := (1 : ℝ)) (fun t => by simp [g])
      = (-1 : ℂ) • (1 : ℂ →L[ℂ] ℂ) := by
    rw [offDiagOpB_congr _ hfun _ _ measurable_const (C₂ := (1 : ℝ)) (fun _ => by simp),
      offDiagOpB_const]
  rw [hL, hR] at h1
  have := congrArg (fun L : ℂ →L[ℂ] ℂ => L 1) h1
  simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply, smul_eq_mul,
    mul_one] at this
  norm_num at this

end PhysProof

#print axioms PhysProof.R11_cfc_neg_FALSE

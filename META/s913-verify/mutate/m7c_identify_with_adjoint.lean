import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open Finset MeasureTheory

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem inner_eq_offDiagIntegralB_of_diag_m (E : BorelPVM H) (f : ℝ → ℂ) (A : H →L[ℂ] H)
    (hdiag : ∀ v, @inner ℂ H _ v (A v) = ∫ t, f t ∂(scalarPVMMeasureB E v)) (x y : H) :
    @inner ℂ H _ x (A y) = offDiagIntegralB E f x y := by
  simp only [offDiagIntegralB, ← hdiag, map_add, map_sub, map_smul, inner_add_left,
    inner_add_right, inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right,
    Complex.conj_I]
  ring_nf
  rw [Complex.I_sq]
  ring

theorem inner_integralBoundedB_self_m (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) (x : H) :
    @inner ℂ H _ x (integralBoundedB E f C hC hf huc x)
      = ∫ t, f t ∂(scalarPVMMeasureB E x) :=
  tendsto_nhds_unique (inner_integralBoundedB_eq_lim E f C hC hf huc x x)
    (tendsto_pvmSumB_self_integral E f C hC hf huc x)

theorem integralBoundedB_eq_offDiagOpB_m (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) :
    integralBoundedB E f C hC hf huc = ContinuousLinearMap.adjoint (offDiagOpB E f huc.continuous.measurable hf) :=
  eq_offDiagOpB_of_inner E f _ hf _
    (inner_eq_offDiagIntegralB_of_diag_m E f _ (inner_integralBoundedB_self_m E f C hC hf huc))

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB_m

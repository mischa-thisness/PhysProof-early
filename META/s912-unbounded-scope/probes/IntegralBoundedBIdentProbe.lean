import PhysProof
open PhysProof MeasureTheory
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Identification probe: the two B-grade bounded calculi agree on uniformly continuous symbols. -/
theorem integralBoundedB_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (huc : UniformContinuous f) :
    integralBoundedB E f C hC hf huc = offDiagOpB E f huc.continuous.measurable hf := by
  have hdiag : ∀ x : H, @inner ℂ H _ x (integralBoundedB E f C hC hf huc x)
      = @inner ℂ H _ x (offDiagOpB E f huc.continuous.measurable hf x) := by
    intro x
    have h1 := inner_integralBoundedB_eq_lim E f C hC hf huc x x
    have h2 := tendsto_pvmSumB_self_integral E f C hC hf huc x
    rw [tendsto_nhds_unique h1 h2, offDiagOpB_inner, offDiagIntegralB_self]
  have hlin := (inner_map_self_eq_zero
    ((integralBoundedB E f C hC hf huc - offDiagOpB E f huc.continuous.measurable hf).toLinearMap)).mp
    (fun x => by
      show @inner ℂ H _ ((integralBoundedB E f C hC hf huc - offDiagOpB E f _ hf) x) x = 0
      rw [ContinuousLinearMap.sub_apply, inner_sub_left,
        ← inner_conj_symm ((integralBoundedB E f C hC hf huc) x) x,
        ← inner_conj_symm ((offDiagOpB E f _ hf) x) x, hdiag x, sub_self])
  ext y
  have := congrArg (fun L : H →ₗ[ℂ] H => L y) hlin
  simpa [sub_eq_zero] using this
end PhysProof.BorelPVM
#print axioms PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB

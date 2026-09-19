import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.OffDiagOperator

namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem pvmBorelOp_eq_offDiagOp_probe (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hf_meas hf_bdd = offDiagOp E f ⟨C, hf_bdd⟩ hf_meas :=
  eq_offDiagOp_of_inner E f ⟨C, hf_bdd⟩ hf_meas _ (inner_pvmBorelOp E f hf_meas hf_bdd)

/-- Probe 3: the continuous bridge for `offDiagOp`, via the identification. -/
theorem offDiagOp_eq_integralBoundedContinuous_probe (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) {C : ℝ} (hC : 0 ≤ C) (hb : ∀ t, ‖f t‖ ≤ C)
    (hfc : Continuous f) (hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) :
    offDiagOp E f hf_bdd hfc.measurable = integralBoundedContinuous E f hf_bdd hfc :=
  (pvmBorelOp_eq_offDiagOp_probe E f hfc.measurable hb).symm.trans
    (pvmBorelOp_eq_integralBoundedContinuous E f hC hb hfc hf_bdd)

#print axioms offDiagOp_eq_integralBoundedContinuous_probe

end ProjectionValuedMeasure
end PhysProof

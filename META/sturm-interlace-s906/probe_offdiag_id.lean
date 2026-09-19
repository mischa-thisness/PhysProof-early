import PhysProof.Analysis.UnboundedOperator.OffDiagOperator

namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Probe: the two independently-built bounded Borel calculi are the same operator. -/
theorem pvmBorelOp_eq_offDiagOp_probe (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hf_meas hf_bdd = offDiagOp E f ⟨C, hf_bdd⟩ hf_meas :=
  eq_offDiagOp_of_inner E f ⟨C, hf_bdd⟩ hf_meas _ (inner_pvmBorelOp E f hf_meas hf_bdd)

#print axioms pvmBorelOp_eq_offDiagOp_probe

end ProjectionValuedMeasure
end PhysProof

namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Probe 2: multiplicativity for `offDiagOp`, inherited through the identification. -/
theorem offDiagOp_mul_probe (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    (hbf : ∃ C, ∀ t, ‖f t‖ ≤ C) (hmf : Measurable f)
    (hbg : ∃ C, ∀ t, ‖g t‖ ≤ C) (hmg : Measurable g)
    (hbp : ∃ C, ∀ t, ‖g t * f t‖ ≤ C) (hmp : Measurable (fun t => g t * f t)) :
    (offDiagOp E f hbf hmf).comp (offDiagOp E g hbg hmg)
      = offDiagOp E (fun t => g t * f t) hbp hmp := by
  obtain ⟨Cf, hCf⟩ := id hbf
  obtain ⟨Cg, hCg⟩ := id hbg
  obtain ⟨Cp, hCp⟩ := id hbp
  rw [← pvmBorelOp_eq_offDiagOp_probe E f hmf hCf,
      ← pvmBorelOp_eq_offDiagOp_probe E g hmg hCg,
      ← pvmBorelOp_eq_offDiagOp_probe E (fun t => g t * f t) hmp hCp]
  exact pvmBorelOp_mul E f g hmf hCf hmg hCg hmp hCp

#print axioms offDiagOp_mul_probe

end ProjectionValuedMeasure
end PhysProof

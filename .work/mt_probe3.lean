import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem probe_orthogonal_norm (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖timeEvolution H_op t ψ.1 - (survivalAmplitude H_op ψ t) • ψ.1‖ ^ 2
      = 1 - ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
  have hiso : ‖timeEvolution H_op t ψ.1‖ = 1 := by rw [timeEvolution_isometry, ψ.2]
  have hcross_re : RCLike.re (inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (survivalAmplitude H_op ψ t • ψ.1)) = ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
    rw [inner_smul_right,
        show inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1) ψ.1
          = starRingEnd ℂ (survivalAmplitude H_op ψ t) from by
          rw [survivalAmplitude, ← inner_conj_symm],
        RCLike.mul_conj]
    norm_cast
  rw [@norm_sub_sq ℂ, hcross_re, hiso, norm_smul, ψ.2]
  ring

#print axioms probe_orthogonal_norm

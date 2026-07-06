import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- B3: mean-shifted velocity orthogonal to ψ
theorem probe_shifted_velocity_orthogonal (H_op : Observable H) (ψ : QuantumState H) :
    inner (𝕜 := ℂ) (H_op.op ψ.1 - (↑(expectationValue H_op ψ) : ℂ) • ψ.1) ψ.1 = 0 := by
  have hreal : inner (𝕜 := ℂ) ψ.1 (H_op.op ψ.1) = (↑(expectationValue H_op ψ) : ℂ) := by
    apply Complex.ext
    · simp [expectationValue]
    · simp [expectationValue_real H_op ψ]
  have h1 : inner (𝕜 := ℂ) (H_op.op ψ.1) ψ.1 = (↑(expectationValue H_op ψ) : ℂ) := by
    rw [← inner_conj_symm, hreal, Complex.conj_ofReal]
  have h2 : inner (𝕜 := ℂ) ψ.1 ψ.1 = (1 : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K, ψ.2]; norm_num
  rw [inner_sub_left, inner_smul_left, h1, h2, Complex.conj_ofReal]
  ring

-- B2: ‖U(t)ψ − A(t)•ψ‖² = 1 − ‖A(t)‖²
theorem probe_orthogonal_norm (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖timeEvolution H_op t ψ.1 - (survivalAmplitude H_op ψ t) • ψ.1‖ ^ 2
      = 1 - ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
  have hiso : ‖timeEvolution H_op t ψ.1‖ = 1 := by rw [timeEvolution_isometry, ψ.2]
  have hcross_re : (inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (survivalAmplitude H_op ψ t • ψ.1)).re = ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
    rw [inner_smul_right,
        show inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1) ψ.1
          = starRingEnd ℂ (survivalAmplitude H_op ψ t) from by
          rw [survivalAmplitude, ← inner_conj_symm],
        RCLike.mul_conj]
    simp
  rw [@norm_sub_sq ℂ, hcross_re, hiso, norm_smul, ψ.2]
  ring

#print axioms probe_shifted_velocity_orthogonal
#print axioms probe_orthogonal_norm

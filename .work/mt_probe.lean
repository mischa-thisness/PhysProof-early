import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- Candidate brick 1: |A(t)| ≤ 1
theorem probe_survivalAmplitude_norm_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖survivalAmplitude H_op ψ t‖ ≤ 1 := by
  unfold survivalAmplitude
  calc ‖inner (𝕜 := ℂ) ψ.1 (timeEvolution H_op t ψ.1)‖
      ≤ ‖ψ.1‖ * ‖timeEvolution H_op t ψ.1‖ := norm_inner_le_norm _ _
    _ = 1 := by rw [timeEvolution_isometry, ψ.2]; ring

-- Candidate brick 2: survival probability def + value at 0 + ≤ 1
noncomputable def probe_survivalProbability (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) : ℝ :=
  ‖survivalAmplitude H_op ψ t‖ ^ 2

theorem probe_survivalProbability_zero (H_op : Observable H) (ψ : QuantumState H) :
    probe_survivalProbability H_op ψ 0 = 1 := by
  unfold probe_survivalProbability
  rw [survivalAmplitude_zero]
  simp

theorem probe_survivalProbability_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    probe_survivalProbability H_op ψ t ≤ 1 := by
  unfold probe_survivalProbability
  exact pow_le_one₀ (norm_nonneg _) (probe_survivalAmplitude_norm_le_one H_op ψ t)

-- Candidate brick 3: phase-inclusive derivative bound ‖A'(t)‖ ≤ ‖Hψ‖
theorem probe_survivalAmplitude_deriv_norm_le (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖(-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))‖ ≤ ‖H_op.op ψ.1‖ := by
  rw [norm_mul, norm_neg, Complex.norm_I, one_mul]
  calc ‖inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))‖
      ≤ ‖ψ.1‖ * ‖H_op.op (timeEvolution H_op t ψ.1)‖ := norm_inner_le_norm _ _
    _ = ‖H_op.op (timeEvolution H_op t ψ.1)‖ := by rw [ψ.2]; ring
    _ = ‖H_op.op ψ.1‖ := by
        have h := timeEvolution_speed H_op ψ.1 t
        rw [norm_smul, norm_neg, Complex.norm_I, one_mul] at h
        exact h

#print axioms probe_survivalAmplitude_norm_le_one
#print axioms probe_survivalProbability_le_one
#print axioms probe_survivalAmplitude_deriv_norm_le

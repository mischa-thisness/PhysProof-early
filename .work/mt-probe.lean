import PhysProof.Physics.Quantum.HilbertSpaceQM

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- Candidate 2: |A(t)| ≤ 1
theorem survivalAmplitude_norm_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖survivalAmplitude H_op ψ t‖ ≤ 1 := by
  unfold survivalAmplitude
  calc ‖inner (𝕜 := ℂ) ψ.1 (timeEvolution H_op t ψ.1)‖
      ≤ ‖ψ.1‖ * ‖timeEvolution H_op t ψ.1‖ := norm_inner_le_norm (𝕜 := ℂ) _ _
    _ = 1 := by rw [timeEvolution_isometry, ψ.2]; norm_num

-- Candidate 1: survival probability def + boundary conditions
noncomputable def survivalProbability (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) : ℝ :=
  ‖survivalAmplitude H_op ψ t‖ ^ 2

theorem survivalProbability_zero (H_op : Observable H) (ψ : QuantumState H) :
    survivalProbability H_op ψ 0 = 1 := by
  unfold survivalProbability
  rw [survivalAmplitude_zero, norm_one, one_pow]

theorem survivalProbability_nonneg (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    0 ≤ survivalProbability H_op ψ t := by
  unfold survivalProbability
  positivity

theorem survivalProbability_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    survivalProbability H_op ψ t ≤ 1 := by
  unfold survivalProbability
  exact pow_le_one₀ (norm_nonneg _) (survivalAmplitude_norm_le_one H_op ψ t)

-- Candidate 3: phase-inclusive derivative bound ‖A'(t)‖ ≤ ‖Hψ‖
theorem survivalAmplitude_deriv_norm_le (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖(-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))‖
      ≤ ‖H_op.op ψ.1‖ := by
  have hcomm : H_op.op (timeEvolution H_op t ψ.1)
      = timeEvolution H_op t (H_op.op ψ.1) := by
    have hC : Commute (timeEvolution H_op t) H_op.op := by
      change Commute (NormedSpace.exp ((-Complex.I * (↑t : ℂ)) • H_op.op)) H_op.op
      exact ((Commute.refl H_op.op).smul_left (-Complex.I * (↑t : ℂ))).exp_left
    simpa [ContinuousLinearMap.mul_apply] using
      (congr_fun (congr_arg DFunLike.coe hC.eq) ψ.1).symm
  rw [norm_mul, norm_neg, Complex.norm_I, one_mul]
  calc ‖inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))‖
      ≤ ‖ψ.1‖ * ‖H_op.op (timeEvolution H_op t ψ.1)‖ := norm_inner_le_norm (𝕜 := ℂ) _ _
    _ = ‖H_op.op ψ.1‖ := by rw [hcomm, timeEvolution_isometry, ψ.2, one_mul]

assert_no_sorry survivalAmplitude_norm_le_one
assert_no_sorry survivalProbability_zero
assert_no_sorry survivalProbability_nonneg
assert_no_sorry survivalProbability_le_one
assert_no_sorry survivalAmplitude_deriv_norm_le

end PhysProof
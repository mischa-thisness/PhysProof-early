import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem probe_core (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    |inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))|
      ≤ stdDev H_op ψ * Real.sqrt (survivalProbability H_op ψ t * (1 - survivalProbability H_op ψ t)) := by
  set Ut := timeEvolution H_op t ψ.1 with hUt
  set A := survivalAmplitude H_op ψ t with hA
  set e := (↑(expectationValue H_op ψ) : ℂ) with he
  set s := H_op.op ψ.1 - e • ψ.1 with hs
  set r := Ut - A • ψ.1 with hr
  set P := survivalProbability H_op ψ t with hP
  have hPA : P = ‖A‖ ^ 2 := by rw [hP, hA]; rfl
  have hPnn : 0 ≤ P := by rw [hP]; exact survivalProbability_nonneg H_op ψ t
  have hsnorm : ‖s‖ = stdDev H_op ψ := (stdDev_eq_norm_shifted H_op ψ).symm
  have hrnorm : ‖r‖ = Real.sqrt (1 - P) := by
    have h := survivalAmplitude_orthogonal_norm H_op ψ t
    rw [hPA, ← h, Real.sqrt_sq (norm_nonneg _)]
  have hAnorm : ‖A‖ = Real.sqrt P := by rw [hPA, Real.sqrt_sq (norm_nonneg _)]
  have hsψ : inner (𝕜 := ℂ) s ψ.1 = 0 := by rw [hs]; exact shifted_velocity_orthogonal H_op ψ
  have hAeq : A = inner (𝕜 := ℂ) ψ.1 Ut := by rw [hA, hUt, survivalAmplitude]
  have hsUt : inner (𝕜 := ℂ) s Ut = inner (𝕜 := ℂ) s r := by
    rw [hr, inner_sub_right, inner_smul_right, hsψ, mul_zero, sub_zero]
  have hHUt : inner (𝕜 := ℂ) ψ.1 (H_op.op Ut) = inner (𝕜 := ℂ) s Ut + e * A := by
    have hadj : ContinuousLinearMap.adjoint H_op.op = H_op.op := by
      rw [← ContinuousLinearMap.star_eq_adjoint]; exact H_op.isSelfAdj
    have hHself : inner (𝕜 := ℂ) (H_op.op ψ.1) Ut = inner (𝕜 := ℂ) ψ.1 (H_op.op Ut) := by
      rw [← ContinuousLinearMap.adjoint_inner_left H_op.op Ut ψ.1, hadj]
    rw [hs, inner_sub_left, inner_smul_left, hHself, hAeq,
        show (starRingEnd ℂ) e = e from by rw [he]; exact Complex.conj_ofReal _]
    ring
  have hbridge : inner (𝕜 := ℝ) A (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut))
      = ((-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A).re := by
    rw [real_inner_eq_re_inner ℂ, RCLike.inner_apply]; rfl
  have hD : (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A
      = -Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A
        + (-Complex.I * e * (A * starRingEnd ℂ A)) := by
    rw [hHUt, hsUt]; ring
  have h2 : (-Complex.I * e * (A * starRingEnd ℂ A)).re = 0 := by
    rw [Complex.mul_conj, he]; simp
  have hreD : ((-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A).re
      = (-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A).re := by
    rw [hD, Complex.add_re, h2, add_zero]
  rw [hbridge, hreD]
  calc |(-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A).re|
      ≤ ‖-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A‖ := Complex.abs_re_le_norm _
    _ = ‖inner (𝕜 := ℂ) s r‖ * ‖A‖ := by
        rw [norm_mul, norm_mul, norm_neg, Complex.norm_I, one_mul, RCLike.norm_conj]
    _ ≤ (stdDev H_op ψ * Real.sqrt (1 - P)) * Real.sqrt P := by
        apply mul_le_mul _ (le_of_eq hAnorm) (norm_nonneg _)
          (by rw [← hsnorm, ← hrnorm]; positivity)
        rw [← hsnorm, ← hrnorm]; exact norm_inner_le_norm _ _
    _ = stdDev H_op ψ * Real.sqrt (P * (1 - P)) := by rw [Real.sqrt_mul hPnn]; ring

#print axioms probe_core

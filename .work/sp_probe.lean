import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- (a) does survivalProbability = ‖A·‖^2 close via HasDerivAt.norm_sq?
example (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt (survivalProbability H_op ψ)
      (2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))) t := by
  have h := (survivalAmplitude_hasDerivAt H_op ψ t).norm_sq
  simpa [survivalProbability] using h

-- (b) real inner product on ℂ in terms of re(conj z * w)?
example (z w : ℂ) : inner (𝕜 := ℝ) z w = (starRingEnd ℂ z * w).re := by
  rw [Complex.inner_def]
  simp [Complex.mul_re]

-- (b') simpler: is there RCLike.inner_apply or Complex.inner_def?
example (z w : ℂ) : inner (𝕜 := ℝ) z w = z.re * w.re + z.im * w.im := by
  rw [Complex.inner_def]; simp [Complex.mul_re]

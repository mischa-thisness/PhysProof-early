import PhysProof.Physics.Quantum.HilbertSpaceQM
open PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- (1) the derivative brick (confirmed via .norm_sq)
theorem probe_sp_hasDerivAt (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt (survivalProbability H_op ψ)
      (2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))) t := by
  have h := (survivalAmplitude_hasDerivAt H_op ψ t).norm_sq
  simpa [survivalProbability] using h

-- (2) probe the real-inner → re(conj) bridge on ℂ
example (z w : ℂ) : inner (𝕜 := ℝ) z w = (w * (starRingEnd ℂ) z).re := by
  rw [real_inner_eq_re_inner ℂ, RCLike.inner_apply]; rfl

-- (3) probe: re of (-I * ↑r) = 0 for real r  (the phase term vanishing)
example (r : ℝ) : (-Complex.I * (r : ℂ)).re = 0 := by simp

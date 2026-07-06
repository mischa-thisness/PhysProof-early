import PhysProof.Physics.Quantum.HilbertSpaceQM

open scoped InnerProductSpace
open Real

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- INTERIOR BRICK: on the open lobe `0 < P(t) < 1`, the Fubini–Study angle
`θ(t) = arccos √P(t)` is differentiable and its rate is bounded by the energy spread:
`|θ'(t)| ≤ ΔE`. -/
theorem survivalAngle_hasDerivAt_lobe (H_op : Observable H) (ψ : QuantumState H) (t : ℝ)
    (hpos : 0 < survivalProbability H_op ψ t) (hlt : survivalProbability H_op ψ t < 1) :
    ∃ d : ℝ, HasDerivAt (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) d t
      ∧ |d| ≤ stdDev H_op ψ := by
  set P := survivalProbability H_op ψ with hPdef
  set D := 2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))) with hDdef
  have hP : HasDerivAt P D t := survivalProbability_hasDerivAt H_op ψ t
  have hPt_ne : P t ≠ 0 := ne_of_gt hpos
  -- √ derivative
  have hsqrt : HasDerivAt (fun s => Real.sqrt (P s)) (D / (2 * Real.sqrt (P t))) t :=
    hP.sqrt hPt_ne
  -- arccos derivative at √(P t); need √(P t) ≠ ±1
  have hsPt_pos : 0 < Real.sqrt (P t) := Real.sqrt_pos.mpr hpos
  have hsPt_ne1 : Real.sqrt (P t) ≠ 1 := by
    intro h
    have : P t = 1 := by
      have := Real.sq_sqrt hpos.le
      rw [h] at this; simpa using this.symm
    linarith
  have hsPt_ne_neg1 : Real.sqrt (P t) ≠ -1 := by
    have := hsPt_pos; intro h; rw [h] at this; linarith
  have harccos : HasDerivAt Real.arccos
      (-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2))) (Real.sqrt (P t)) :=
    Real.hasDerivAt_arccos hsPt_ne_neg1 hsPt_ne1
  -- compose
  have hcomp := harccos.comp t hsqrt
  -- simplify the composed derivative.  (√(P t))² = P t.
  have hsq : (Real.sqrt (P t)) ^ 2 = P t := Real.sq_sqrt hpos.le
  have h1mP_pos : 0 < 1 - P t := by linarith
  have hs1mP_pos : 0 < Real.sqrt (1 - P t) := Real.sqrt_pos.mpr h1mP_pos
  -- d := θ'(t)
  refine ⟨-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2)) * (D / (2 * Real.sqrt (P t))), ?_, ?_⟩
  · -- HasDerivAt for the composed function
    simpa [Function.comp] using hcomp
  · -- the bound |d| ≤ ΔE
    rw [hsq]
    -- |d| = |D| / (2 √(P t) √(1-P t))
    have hbound : |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := by
      have := survivalProbability_deriv_abs_le H_op ψ t
      simpa [hDdef, hPdef] using this
    have hsplit : Real.sqrt (P t * (1 - P t)) = Real.sqrt (P t) * Real.sqrt (1 - P t) :=
      Real.sqrt_mul hpos.le _
    have habs : |(-(1 / Real.sqrt (1 - P t)) * (D / (2 * Real.sqrt (P t))))|
        = |D| / (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
      rw [abs_mul, abs_neg, abs_div, abs_div]
      rw [abs_of_pos hs1mP_pos, abs_of_pos (by positivity : (0:ℝ) < 2 * Real.sqrt (P t))]
      rw [abs_one]
      field_simp
    rw [habs]
    rw [div_le_iff₀ (by positivity)]
    calc |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := hbound
      _ = stdDev H_op ψ * (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
          rw [hsplit]; ring

end PhysProof

#print axioms PhysProof.survivalAngle_hasDerivAt_lobe

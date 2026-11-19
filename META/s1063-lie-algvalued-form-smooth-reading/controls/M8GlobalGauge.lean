import «META».«s1063-lie-algvalued-form-smooth-reading».LieFormContinuityReading

/-!
MUTANT M8 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Run the Part F argument in the GLOBAL constant gauge (`U = univ`) instead of the open patch
`(0, ∞)`. The coefficient is then `1_univ`, the constant `1`, and the only open goal is
`¬ IsClosed univ`, which is false. The main file proves the negation of this mutant
(`localGaugePotential_trivBundle_univ_coeff_continuous`): the jump of the in-tree local gauge
potential comes from the boundary of the patch, not from the connection or the gauge.
-/

open PhysProof PhysProof.S1063LieFormSmooth
open scoped PhysProof.CrossChartWitness

example :
    ¬ Continuous (fun x : ℝ => ((ConnectionForm.localGaugePotential
        (HorizontalLiftGap.canonicalConnection
          (CrossChartWitness.trivBundle (G := Multiplicative ℝ)))
        Set.univ (constSection (Multiplicative ℝ) Set.univ)).apply x
          ⟨x, fun _ => 1⟩).coords 0) := by
  simp only [localGaugePotential_trivBundle_coeff_eq]
  exact ind_not_continuous_of_not_isClosed _ (by simp)

import PhysProof.Physics.GUT.BetaCoefficientsFromContent

/-!
# Positive twins of the negative controls (MUST COMPILE)

Each mutant in `mutant_controls.lean` says what value its mutated formula actually gives. Each
`example` below proves that value with the same proof steps, so the mutant fails because its
claimed value is wrong, and the value quoted in its docstring is checked. Not part of the build.
-/

namespace PhysProof.BetaFromContent
open PhysProof.QFT.SU3ColorFactors

/-- M1 twin: the Dirac weight on Weyl sums gives `b₃ = 3`. -/
example : 11 / 3 * su3Factors.casimirAdj - 4 / 3 * (3 * ∑ f, su3Index (ofField f))
    - 1 / 3 * su3Index higgs = 3 := by
  rw [generation_traces.1]
  simp [su3Index, higgs, su3Factors]
  norm_num

/-- M2 twin: without the `3/5`, `b₁ = -41/6`. -/
example : nonAbelianB 0 (3 * ∑ f, ySq (ofField f)) (ySq higgs) = -41 / 6 := by
  rw [generation_traces.2.2.1]
  simp [nonAbelianB, ySq, higgs]
  norm_num

/-- M4 twin: nine generations give `b₃ = -1`. -/
example : (smBetaFromContent 9 1).b3 = -1 := by
  rw [(smBetaFromContent_formula 9 1).2.2]
  norm_num

/-- M5 twin: a Higgs with `Y = 1` gives `b₁ = -22/5`. -/
example : nonAbelianB 0 (gutNormalization * (3 * ∑ f, ySq (ofField f)))
    (gutNormalization * ySq ⟨1, 2, 1⟩) = -22 / 5 := by
  rw [generation_traces.2.2.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, ySq]
  norm_num

/-- M6 twin: `∑T₃²/∑Y² = 1` on the Higgs doublet alone. -/
example : su2Index higgs / ySq higgs = 1 := by
  simp [su2Index, ySq, higgs, su2Factors]
  norm_num

/-- M7 twin: the MSSM with one Higgs doublet gives `b₂ = -1/2`. -/
example : nonAbelianB su2Factors.casimirAdj
    (su2Factors.casimirAdj + (3 * ∑ f, su2Index (ofField f) + su2Index higgs))
    (3 * ∑ f, su2Index (ofField f) + su2Index higgs) = -1 / 2 := by
  rw [generation_traces.2.1]
  simp [nonAbelianB, su2Index, higgs, su2Factors]
  norm_num

/-- M8 twin: the real-scalar weight `1/6` on the complex Higgs gives `b₂ = 13/4`. -/
example : 11 / 3 * su2Factors.casimirAdj - 2 / 3 * (3 * ∑ f, su2Index (ofField f))
    - 1 / 6 * su2Index higgs = 13 / 4 := by
  rw [generation_traces.2.1]
  simp [su2Index, higgs, su2Factors]
  norm_num

/-- M9 twin: Martin's sign gives `(41/10, -19/6, -7)`. -/
example : (⟨-(smBetaFromContent 3 1).b1, -(smBetaFromContent 3 1).b2,
    -(smBetaFromContent 3 1).b3⟩ : BetaCoefficients) = ⟨41 / 10, -19 / 6, -7⟩ := by
  obtain ⟨h1, h2, h3⟩ := smBetaFromContent_formula 3 1
  rw [h1, h2, h3]
  norm_num

/-- M10 twin: the `3/5` on `b₂` gives `29/6`. -/
example : nonAbelianB su2Factors.casimirAdj
    (gutNormalization * (3 * ∑ f, su2Index (ofField f)))
    (gutNormalization * su2Index higgs) = 29 / 6 := by
  rw [generation_traces.2.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, su2Index, higgs, su2Factors]
  norm_num

/-- M11 twin: the `3/5` on `b₃` gives `43/5`. -/
example : nonAbelianB su3Factors.casimirAdj
    (gutNormalization * (3 * ∑ f, su3Index (ofField f)))
    (gutNormalization * su3Index higgs) = 43 / 5 := by
  rw [generation_traces.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, su3Index, higgs, su3Factors]
  norm_num

end PhysProof.BetaFromContent

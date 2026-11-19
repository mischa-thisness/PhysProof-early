import PhysProof.Physics.GUT.BetaCoefficientsFromContent

/-!
# Negative controls for `BetaCoefficientsFromContent` (MUST FAIL)

Each `example` below states a mutant of a claim in the module and must fail to elaborate.
Recorded run: all eleven fail with `unsolved goals ⊢ False` after the arithmetic is evaluated,
so each fails because the mutated claim is false, not on a type error. Not part of the build.
-/

namespace PhysProof.BetaFromContent
open PhysProof.QFT.SU3ColorFactors

/-- M1 Weyl/Dirac: Dirac weight 4/3 applied to Weyl sums. Must FAIL (gives 3, not 7). -/
def nonAbelianBDirac (C₂ S_W S_S : ℚ) : ℚ := 11 / 3 * C₂ - 4 / 3 * S_W - 1 / 3 * S_S
example : nonAbelianBDirac su3Factors.casimirAdj (3 * ∑ f, su3Index (ofField f))
    (su3Index higgs) = betaCoeff_SM.b3 := by
  rw [generation_traces.1]
  simp [nonAbelianBDirac, su3Index, higgs, su3Factors, betaCoeff_SM]
  norm_num

/-- M2 drop the 3/5: must FAIL (gives -41/6, not -41/10). -/
example : nonAbelianB 0 (3 * ∑ f, ySq (ofField f)) (ySq higgs) = betaCoeff_SM.b1 := by
  rw [generation_traces.2.2.1]
  simp [nonAbelianB, ySq, higgs, betaCoeff_SM]
  norm_num

/-- M3 wrong trace normalisation t = 1: must FAIL. -/
example : ∀ a b : Fin 8, (colorGen a * colorGen b).trace = if a = b then 1 else 0 := by
  intro a b
  rw [su3_trace_normalization]
  split_ifs <;> norm_num

/-- M4 AF threshold: nine generations claimed asymptotically free. Must FAIL. -/
example : 0 < (smBetaFromContent 9 1).b3 := by
  rw [(smBetaFromContent_formula 9 1).2.2]
  norm_num

/-- M5 Higgs in the Y = 2(Q - T3) convention (Y = 1) while fermions keep Q = T3 + Y.
    Must FAIL (gives -22/5). -/
example : nonAbelianB 0 (gutNormalization * (3 * ∑ f, ySq (ofField f)))
    (gutNormalization * ySq ⟨1, 2, 1⟩) = betaCoeff_SM.b1 := by
  rw [generation_traces.2.2.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, ySq, betaCoeff_SM]
  norm_num

/-- M6 3/5 claimed on the Higgs doublet alone. Must FAIL (ratio is 1). -/
example : su2Index higgs / ySq higgs = 3 / 5 := by
  simp [su2Index, ySq, higgs, su2Factors]
  norm_num

/-- M7 MSSM with ONE Higgs doublet (whose higgsino would be anomalous, cited): must FAIL to
    give b2 = -1. -/
example : nonAbelianB su2Factors.casimirAdj
    (su2Factors.casimirAdj + (3 * ∑ f, su2Index (ofField f) + su2Index higgs))
    (3 * ∑ f, su2Index (ofField f) + su2Index higgs) = betaCoeff_MSSM.b2 := by
  rw [generation_traces.2.1]
  simp [nonAbelianB, su2Index, higgs, su2Factors, betaCoeff_MSSM]
  norm_num

/-- M8 complex vs real scalars: the real-scalar weight 1/6 applied to the complex Higgs
    doublet's index. Must FAIL (gives b2 = 13/4, not 19/6). -/
def nonAbelianBRealScalar (C₂ S_W S_S : ℚ) : ℚ := 11 / 3 * C₂ - 2 / 3 * S_W - 1 / 6 * S_S
example : nonAbelianBRealScalar su2Factors.casimirAdj (3 * ∑ f, su2Index (ofField f))
    (su2Index higgs) = betaCoeff_SM.b2 := by
  rw [generation_traces.2.1]
  simp [nonAbelianBRealScalar, su2Index, higgs, su2Factors, betaCoeff_SM]
  norm_num

/-- M9 sign convention: Martin's sign (b_Martin = -b_tree) claimed to reproduce the tree's
    literal betaCoeff_SM. Must FAIL ((41/10, -19/6, -7) is not (-41/10, 19/6, 7)). -/
example : (⟨-(smBetaFromContent 3 1).b1, -(smBetaFromContent 3 1).b2,
    -(smBetaFromContent 3 1).b3⟩ : BetaCoefficients) = betaCoeff_SM := by
  obtain ⟨h1, h2, h3⟩ := smBetaFromContent_formula 3 1
  rw [h1, h2, h3, betaCoeff_SM]
  norm_num

/-- M10 the 3/5 put on b2: gutNormalization applied to the SU(2) index sums. Must FAIL
    (gives 29/6, not 19/6). -/
example : nonAbelianB su2Factors.casimirAdj
    (gutNormalization * (3 * ∑ f, su2Index (ofField f)))
    (gutNormalization * su2Index higgs) = betaCoeff_SM.b2 := by
  rw [generation_traces.2.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, su2Index, higgs, su2Factors, betaCoeff_SM]
  norm_num

/-- M11 the 3/5 put on b3: gutNormalization applied to the SU(3) index sums. Must FAIL
    (gives 43/5, not 7). -/
example : nonAbelianB su3Factors.casimirAdj
    (gutNormalization * (3 * ∑ f, su3Index (ofField f)))
    (gutNormalization * su3Index higgs) = betaCoeff_SM.b3 := by
  rw [generation_traces.1, gut_normalization_and_weinberg.1]
  simp [nonAbelianB, su3Index, higgs, su3Factors, betaCoeff_SM]
  norm_num

end PhysProof.BetaFromContent

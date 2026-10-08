import PhysProof.Analysis.ComplexAnalysis.Hadamard.HadamardSupport
import PhysProof.Analysis.ComplexAnalysis.Residues.ResidueCalcOnRectangles
import PhysProof.Util.AssertPureKernel

/-!
# Checks for the complex-analysis integration

The imported factorization is for nonzero entire functions with a stated growth
bound. The rectangle theorem assumes finitely many simple poles and no boundary
poles. Neither theorem locates zeta zeros or constructs a spectral operator.
The examples instantiate the actual analytic statements, not a weakened interface.
-/
namespace PhysProof.ComplexAnalysis

open HadamardSupport.Complex.Hadamard

/-- A nonconstant entire function satisfies the factorization's growth premise. -/
theorem identity_growth :
    ∃ C > (0 : ℝ), ∀ z : ℂ, Real.log (1 + ‖z‖) ≤ C * (1 + ‖z‖) ^ (1 : ℝ) := by
  refine ⟨1, by norm_num, fun z => ?_⟩
  simpa using (Real.log_le_sub_one_of_pos (by positivity : 0 < 1 + ‖z‖)).trans
    (by linarith : (1 + ‖z‖) - 1 ≤ 1 + ‖z‖)

/-- The general theorem applies to `z ↦ z`, including its zero at the origin. -/
theorem identity_factorization :
    ∃ P : Polynomial ℂ, P.degree ≤ (1 : ℕ) ∧ ∀ z : ℂ,
      z = Complex.exp (P.eval z) * z ^ (analyticOrderNatAt (fun w : ℂ => w) 0) *
        divisorCanonicalProduct 1 (fun w : ℂ => w) Set.univ z := by
  simpa using hadamard_factorization_of_growth (f := fun z : ℂ => z)
    (ρ := 1) (by norm_num) differentiable_id ⟨1, one_ne_zero⟩ identity_growth

/-- The normalized contour integral of `1/z` around the unit square is one. -/
example : RectangleResidues.RectangleIntegral' (fun z => 1 / z)
    (-1 - Complex.I) (1 + Complex.I) = 1 := RectangleResidues.ResidueTheoremAtOrigin

#check hadamard_factorization_of_growth
#check RectangleResidues.RectangleIntegral'_eq_sumResiduesIn
assert_pure_kernel hadamard_factorization_of_growth
assert_pure_kernel RectangleResidues.RectangleIntegral'_eq_sumResiduesIn
assert_pure_kernel RectangleResidues.ResidueTheoremAtOrigin
assert_pure_kernel identity_growth
assert_pure_kernel identity_factorization

end PhysProof.ComplexAnalysis

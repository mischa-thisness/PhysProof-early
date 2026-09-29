import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

/- Concrete controls and unchanged-signature check for spectral-support retirement.
The two target/consumer purity guards fail on the pre-retirement revision. -/
noncomputable section
open PhysProof PhysProof.UnboundedOperator

namespace SupportRetirementControls

/-- The original type, with arbitrary subsets and no Nontrivial assumption. -/
theorem unchanged_signature
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (hab : a < b)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hspec_empty

def numberMeasure : SpectralMeasure numberOperatorMax numberOperatorMax_isSelfAdjoint :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) numberOperatorMax_isSelfAdjoint

/-- A constructed unbounded model has a real, nonempty spectrum-free interval. -/
theorem number_gap_empty (r : ℝ) (hr : r ∈ Set.Ioo (0 : ℝ) 1) :
    (r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro hspec
  rcases numberOperatorMax_spectrum_gap hspec with hz | hz
  · have hrzero : r = 0 := by exact_mod_cast hz
    linarith [hr.1]
  · have hrge : 1 ≤ r := by simpa using hz.2
    linarith [hr.2]

/-- Positive: invoke the target at its exact grade, even for arbitrary S. -/
theorem number_gap_projection_zero (S : Set ℝ) (hS : S ⊆ Set.Ioo (0 : ℝ) 1) :
    numberMeasure.pvm.proj S = OrthogonalProjection.zero := by
  exact mathlib_debt_spectralMeasure_vanishes_off_spectrum
    numberOperatorMax numberOperatorMax_isSelfAdjoint numberMeasure 0 1
    (by norm_num) number_gap_empty S hS

/-- Negative/boundary: the omitted endpoint is genuinely spectral. -/
theorem one_mem_number_spectrum : (1 : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

/-- Negative/boundary: its singleton projection is nonzero, independently of
the retired target; the projection fixes the first excited basis vector. -/
theorem number_one_projection_nonzero :
    numberMeasure.pvm.proj ({1} : Set ℝ) ≠ OrthogonalProjection.zero := by
  classical
  change (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).proj {1} ≠ _
  intro hzero
  have hfix :
      ((diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).proj {1}).toClm
        (stdHilbertBasis 1) = stdHilbertBasis 1 := by
    refine eq_of_repr_eq stdHilbertBasis (fun i => ?_)
    rw [diagPVM_proj, diagProj_repr_apply]
    by_cases hi : i = 1
    · subst i
      rw [indSymbol_apply_mem (by norm_num : ((1 : ℕ) : ℝ) ∈ ({1} : Set ℝ)), one_mul]
    · have hcoord : (stdHilbertBasis.repr (stdHilbertBasis 1) : ℕ → ℂ) i = 0 := by
        rw [HilbertBasis.repr_self]
        exact lp.single_apply_ne 2 1 1 hi
      rw [hcoord, mul_zero]
  have hbzero : (stdHilbertBasis 1 : DiagH) = 0 := by
    rw [hzero] at hfix
    exact hfix.symm
  have hnorm := stdHilbertBasis.orthonormal.1 1
  rw [hbzero, norm_zero] at hnorm
  exact one_ne_zero hnorm.symm

end SupportRetirementControls

#print axioms SupportRetirementControls.number_gap_projection_zero
#print axioms SupportRetirementControls.number_one_projection_nonzero
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional

-- The negative control is independent of the target on both baseline/final.
assert_pure_kernel SupportRetirementControls.number_one_projection_nonzero
-- These two guards failed on the axiom-bearing baseline and now must pass.
assert_pure_kernel PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
assert_pure_kernel PhysProof.bit_implies_it_unconditional

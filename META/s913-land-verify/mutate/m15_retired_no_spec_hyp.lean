/- m15: the HEADLINE retired theorem mathlib_debt_spectralMeasure_vanishes_off_spectrum with its
   spectrum-free hypothesis dropped. The unmutated `_m` copy comes first (instrument). -/
import PhysProof.Targets.ItFromBitBridge

open MeasureTheory
namespace PhysProof

theorem vanishes_off_spectrum_m
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := _hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  have hIoo :=
    BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm.toBorelPVM a b hres
  exact fun S hS =>
    ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E.pvm a b hIoo S hS

theorem vanishes_off_spectrum_MUTANT
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := _hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  have hIoo :=
    BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm.toBorelPVM a b hres
  exact fun S hS =>
    ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E.pvm a b hIoo S hS

end PhysProof

#print axioms PhysProof.vanishes_off_spectrum_m
#print axioms PhysProof.vanishes_off_spectrum_MUTANT

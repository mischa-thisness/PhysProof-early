import DensitySkeleton
namespace PhysProof.DensityMut
open DensityProbe
theorem planted (m : ℝ) (hm : 0 < m) : OneParticleTubeDensity m hm := sorry
theorem end_to_end_on_planted :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ), ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  fun m hm => not_hasMassGap_of_oneParticleTubeDensity m hm (planted m hm)
#print axioms end_to_end_on_planted
end PhysProof.DensityMut

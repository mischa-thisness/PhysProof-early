import DensityEndToEnd
namespace PhysProof.DensityMut
-- Dropping the negation must be rejected.
theorem wrong_sign : ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ),
    (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  PhysProof.DensityRoute.free_scalar_not_hasMassGap
end PhysProof.DensityMut

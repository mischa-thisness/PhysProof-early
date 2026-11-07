import DensityEndToEnd
theorem PhysProof.mutPositive (m : ℝ) (hm : 0 < m) : (PhysProof.FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap (2 * Real.pi * m) :=
  PhysProof.DensityRoute.free_scalar_not_hasMassGap m hm _

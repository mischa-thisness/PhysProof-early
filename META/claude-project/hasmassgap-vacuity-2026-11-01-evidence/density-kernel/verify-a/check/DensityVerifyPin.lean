import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet
import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry

/-! Skeptic's pin. Imports only the repo. No Density module is visible here, so every name below
resolves to the repo's own constant. -/

namespace VerifyPin

/-- The target, typed with no Density module in the environment. -/
def EndToEndTarget : Prop :=
  ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ),
    ¬ PhysProof.HKTheory.hasMassGap (PhysProof.FreeScalarVacuumAlgebraNet.theory m hm) Δ

/-- The density target, typed with no Density module in the environment. -/
def DensityTarget (m : ℝ) (hm : 0 < m) : Prop :=
  ∀ n : ℕ,
    PhysProof.FreeScalarLocalAlgebras.localizedOneParticle m hm
        (WithLp.ofLp ⁻¹' PhysProof.FreeScalarSeparatedCovarianceNonzero.separatedBox) ⊆
      closure (PhysProof.FreeScalarLocalAlgebras.localizedOneParticle m hm
        (WithLp.ofLp ⁻¹' PhysProof.FreeScalarFiniteTubeGeometry.tubeSequence n))

end VerifyPin

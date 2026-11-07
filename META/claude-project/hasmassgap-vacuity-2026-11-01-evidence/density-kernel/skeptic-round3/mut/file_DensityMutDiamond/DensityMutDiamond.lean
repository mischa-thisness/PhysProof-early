import DensitySkeleton
import DensityLeafTransmutation
import DensityLeafDecay
import DensityLeafLerch
import DensityLeafExpMoments
import DensityLeafPieces

/-! The headline, proved from the five leaves. Everything in this file is a real proof. -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.DensityMut
open DensityRoute

open FreeScalarKleinGordonRegularization FreeScalarLocalRealKleinGordon
open FreeScalarFiniteTubeGeometry FreeScalarSeparatedCovarianceNonzero
open FreeScalarMassiveJointSupport DensityProbe

/-- The regularized coefficient vanishes on the whole diamond of the tube. -/
theorem mut_diamond (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    {T r : ℝ} (hr : r < 1 / 4)
    (hvan : ∀ g : SchwartzSpace4,
      Function.support g ⊆ WithLp.ofLp ⁻¹' tube T → realFunctional m hm v g = 0)
    (f : SchwartzSpace4) (hf : tsupport f ⊆ Metric.closedBall 0 r) :
    ∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T + 1 - r →
      regularizedCoefficient m hm v f (t, x) = 0 := by
  refine unique_continuation_of_transmutation (κ := Real.pi ^ 2 * m ^ 2)
    (u := fun t x => regularizedCoefficient m hm v f (t, x))
    (ε := 1 / 4 - r) (regularizedCoefficient_transmutation m hm v f) ?_
    (C := ‖v‖ * ‖massShellRestriction m hm f‖)
    (fun t x => regularizedCoefficient_bound m hm v f (t, x)) (by linarith) ?_
  · exact (contDiff_regularizedCoefficient m hm v f).continuous
  · intro t x ht hx
    apply regularizedCoefficient_eq_zero_on_cylinder m hm v hvan f hf
    have hi (i : Fin 3) : |x i - spatialPart (tubeCenter T) i| ≤ ‖x - spatialPart (tubeCenter T)‖ :=
      PiLp.norm_apply_le (x - spatialPart (tubeCenter T)) i
    have h0 := hi 0
    have h1 := hi 1
    have h2 := hi 2
    have e0 : spatialPart (tubeCenter T) 0 = T + 16 := rfl
    have e1 : spatialPart (tubeCenter T) 1 = 0 := rfl
    have e2 : spatialPart (tubeCenter T) 2 = 0 := rfl
    rw [e0] at h0
    rw [e1, sub_zero] at h1
    rw [e2, sub_zero] at h2
    exact ⟨ht, by linarith, by linarith, by linarith⟩


end PhysProof.DensityMut

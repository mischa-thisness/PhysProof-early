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

/-- **The tube uniqueness obligation of `finite_tube_closure_criterion`.** -/
theorem mut_propagates_box (m : ℝ) (hm : 0 < m) (n : ℕ) (v : OneParticleSpace m hm)
    (hv : ∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
      Function.support f ⊆ WithLp.ofLp ⁻¹' tubeSequence n → realFunctional m hm v f = 0)
    (g : SchwartzSpace4) (hgc : HasCompactSupport (g : PauliJordan.Position → ℝ))
    (hg : Function.support g ⊆ WithLp.ofLp ⁻¹' FreeScalarCompactLocalMode.box) :
    realFunctional m hm v g = 0 := by
  have hT : (8 : ℝ) ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  have hvan : ∀ f : SchwartzSpace4,
      Function.support f ⊆ WithLp.ofLp ⁻¹' tube ((n : ℝ) + 8) → realFunctional m hm v f = 0 :=
    (annihilates_iff_compact m hm (tubeSequence n) v).mpr hv
  have hr : (1 / 8 : ℝ) < 1 / 4 := by norm_num
  refine eq_zero_of_local (realFunctional m hm v)
    {y | |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ < (n : ℝ) + 8 - 1 / 8}
    (r := 1 / 8) (by norm_num) ?_ g hgc ?_
  · intro y hy f hf
    exact realFunctional_eq_zero_of_local m hm v hr hvan y hy f hf
  · intro y hy
    exact target_tsupport_margin hT hr g hg y hy


end PhysProof.DensityMut

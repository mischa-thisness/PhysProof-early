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

/-- **Unique continuation from the time axis, abstract form.** -/
theorem mut_uc_nobound {κ : ℝ} {u : ℝ → E3 → ℝ}
    (hT : GaussianTransmutation κ u)
    (hcont : Continuous fun z : ℝ × E3 => u z.1 z.2)
    {T' ε : ℝ} (hε : 0 < ε) {c₀ : E3}
    (hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0) :
    ∀ t x, |t| + ‖x - c₀‖ < T' → u t x = 0 := by
  intro t x hx
  have hn : 0 ≤ ‖x - c₀‖ := norm_nonneg _
  have ht : |t| < T' := by linarith
  set D := T' - |t| with hD
  obtain ⟨R, hR1, hR2⟩ := exists_between (show ‖x - c₀‖ < D by rw [hD]; linarith)
  have hR0 : 0 ≤ R := hn.trans hR1.le
  have hslice : Continuous fun y : E3 => u t (c₀ + y) :=
    hcont.comp (continuous_const.prodMk (continuous_const.add continuous_id))
  have hmom : ∀ a : E3,
      ∫ y in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a y) * u t (c₀ + y) = 0 := by
    intro a
    obtain ⟨K, l₀, hl₀, hdec⟩ := gaussian_decay_of_cylinder hT hC hε hvan ht a
    refine closedBall_integral_eq_zero_of_gaussian_decay (D := D) (K := K) (l₀ := l₀) ?_ ?_ hl₀
      hdec hR0 hR2
    · exact (Real.continuous_exp.comp (continuous_const.inner continuous_id)).mul hslice
    · intro l hl
      have hi := integrable_gaussian_tilt hl a
      have hb : Integrable (fun y : E3 =>
          (Real.exp (-l * ‖y‖ ^ 2) * Real.exp (inner ℝ a y)) * u t (c₀ + y)) := by
        refine hi.mul_bdd (c := C) ?_ ?_
        · exact hslice.aestronglyMeasurable
        · exact Eventually.of_forall fun y => by simpa using hC t (c₀ + y)
      refine hb.congr (Eventually.of_forall fun y => ?_)
      simp only
      ring
  have hzero := eq_zero_of_exp_moments hslice hmom (x - c₀) (by simpa using hR1)
  simpa using hzero


end PhysProof.DensityMut

/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Group.Integral

/-!
# Haar projection of actual finite-lattice Wilson observables

Average over the compact product of SU(N) site gauges, acting on the existing
finite-torus link configuration. For continuous real observables this gives a
continuous invariant projection and preserves expectation under the actual
Wilson Gibbs probability law. Integrability of the joint integrand is proved
before Fubini is used. The zero sector is the kernel of this projection;
noninvariance alone does not force zero expectation.

These are finite-volume results. The original opaque Elitzur interface,
continuum and thermodynamic-limit claims remain separate.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonGaugeAveraging

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs LatticeRectangle
open WilsonPlaquetteGraph WilsonTorusGauge WilsonTorusGaugeMeasure WilsonOpenPathSelection

variable {N d L : ℕ}

/-- Joint continuity in the actual site gauge and link configuration. -/
theorem continuous_siteGauge_joint :
    Continuous (fun p : (Site d L → GaugeGroup N) × ConfigSpace N (Edge d L) =>
      siteGauge p.1 p.2) := by
  apply continuous_pi
  intro e
  exact (((continuous_apply e.1).comp continuous_fst).mul
    ((continuous_apply e).comp continuous_snd)).mul
      (((continuous_apply (shift e.1 e.2)).comp continuous_fst).inv)

variable [NeZero L]

/-- Haar averaging is over site gauges, not over independent link configurations. -/
def gaugeAverage (F : ConfigSpace N (Edge d L) → ℝ)
    (U : ConfigSpace N (Edge d L)) : ℝ :=
  ∫ g : Site d L → GaugeGroup N, F (siteGauge g U) ∂configMeasure N (Site d L)

/-- Every continuous real function on this compact configuration space is integrable
under any finite Borel measure, in particular under the Wilson law. -/
theorem integrable_continuous {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsFiniteMeasure μ]
    {F : X → ℝ} (hF : Continuous F) : Integrable F μ := by
  exact integrableOn_univ.mp
    (ContinuousOn.integrableOn_compact' (μ := μ) isCompact_univ
      MeasurableSet.univ hF.continuousOn)

/-- Each gauge-orbit integral is genuine, including non-free gauge orbits. -/
theorem integrable_orbit {F : ConfigSpace N (Edge d L) → ℝ} (hF : Continuous F)
    (U : ConfigSpace N (Edge d L)) :
    Integrable (fun g : Site d L → GaugeGroup N => F (siteGauge g U))
      (configMeasure N (Site d L)) :=
  by
    apply integrable_continuous
    apply hF.comp
    apply continuous_pi
    intro e
    exact ((continuous_apply e.1).mul continuous_const).mul
      (continuous_apply (shift e.1 e.2)).inv

/-- Compact parameter integration preserves continuity of the observable. -/
theorem continuous_gaugeAverage {F : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) : Continuous (gaugeAverage F) := by
  have hc : Continuous (fun p : ConfigSpace N (Edge d L) ×
      (Site d L → GaugeGroup N) => F (siteGauge p.2 p.1)) :=
    by
      apply hF.comp
      apply continuous_pi
      intro e
      exact (((continuous_apply e.1).comp continuous_snd).mul
        ((continuous_apply e).comp continuous_fst)).mul
          (((continuous_apply (shift e.1 e.2)).comp continuous_snd).inv)
  simpa only [gaugeAverage, Measure.restrict_univ] using!
    (continuous_parametric_integral_of_continuous
      (μ := configMeasure N (Site d L)) hc isCompact_univ)

/-- Right Haar invariance on the finite product follows from that of each SU(N). -/
theorem siteHaar_right_invariant :
    (configMeasure N (Site d L)).IsMulRightInvariant := by
  letI := suHaar_right_invariant N
  infer_instance

/-- Orbit averaging is invariant under every actual site gauge transformation. -/
theorem gaugeAverage_siteGauge (F : ConfigSpace N (Edge d L) → ℝ)
    (h : Site d L → GaugeGroup N) (U : ConfigSpace N (Edge d L)) :
    gaugeAverage F (siteGauge h U) = gaugeAverage F U := by
  letI := siteHaar_right_invariant (N := N) (d := d) (L := L)
  unfold gaugeAverage
  simp_rw [← siteGauge_mul]
  exact integral_mul_right_eq_self (fun g => F (siteGauge g U)) h

/-- Invariant observables are fixed by the probability Haar average. -/
theorem gaugeAverage_eq_self (F : ConfigSpace N (Edge d L) → ℝ)
    (hF : ∀ (g : Site d L → GaugeGroup N) U, F (siteGauge g U) = F U) :
    gaugeAverage F = F := by
  funext U
  simp [gaugeAverage, hF]

/-- This is a projection onto the invariant observables. -/
theorem gaugeAverage_idempotent (F : ConfigSpace N (Edge d L) → ℝ) :
    gaugeAverage (gaugeAverage F) = gaugeAverage F :=
  gaugeAverage_eq_self _ (gaugeAverage_siteGauge F)

/-- The product integrand is integrable under Wilson law times site Haar.
This rules out using a totalized nonintegrable Bochner integral in Fubini. -/
theorem integrable_joint (β : ℝ) {F : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) :
    Integrable (fun p : ConfigSpace N (Edge d L) × (Site d L → GaugeGroup N) =>
      F (siteGauge p.2 p.1))
      ((wilsonGibbs (torusPlaquettes d L) β).prod (configMeasure N (Site d L))) := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d L) β
  apply integrable_continuous
  apply hF.comp
  apply continuous_pi
  intro e
  exact (((continuous_apply e.1).comp continuous_snd).mul
    ((continuous_apply e).comp continuous_fst)).mul
      (((continuous_apply (shift e.1 e.2)).comp continuous_snd).inv)

/-- Gauge averaging preserves the actual normalized Wilson expectation. -/
theorem integral_gaugeAverage (β : ℝ) {F : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) :
    (∫ U, gaugeAverage F U ∂wilsonGibbs (torusPlaquettes d L) β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d L) β
  unfold gaugeAverage
  rw [integral_integral_swap (integrable_joint β hF)]
  simp_rw [integral_siteGauge]
  simp

/-- Subtraction of the invariant component has genuinely zero Wilson expectation. -/
theorem integral_fluctuation_zero (β : ℝ) {F : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) :
    (∫ U, F U - gaugeAverage F U ∂wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d L) β
  rw [integral_sub (integrable_continuous hF)
    (integrable_continuous (continuous_gaugeAverage hF)), integral_gaugeAverage β hF]
  exact sub_self _

/-- A vanishing orbit average, rather than mere noninvariance, is a sufficient
selection rule for vanishing expectation. -/
theorem integral_zero_of_gaugeAverage_zero (β : ℝ)
    {F : ConfigSpace N (Edge d L) → ℝ} (hF : Continuous F)
    (hzero : ∀ U, gaugeAverage F U = 0) :
    (∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  rw [← integral_gaugeAverage β hF]
  simp_rw [hzero]
  simp

/-- Haar averaging respects sums of continuous observables. -/
theorem gaugeAverage_add {F G : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) (hG : Continuous G) :
    gaugeAverage (fun U => F U + G U) = fun U => gaugeAverage F U + gaugeAverage G U := by
  funext U
  exact integral_add (integrable_orbit hF U) (integrable_orbit hG U)

/-- Constants survive the normalized average. -/
theorem gaugeAverage_const (c : ℝ) :
    gaugeAverage (N := N) (d := d) (L := L) (fun _ => c) = fun _ => c := by
  funext U
  simp [gaugeAverage]

/-- Averaging respects real scalar multiplication. -/
theorem gaugeAverage_smul (c : ℝ) (F : ConfigSpace N (Edge d L) → ℝ) :
    gaugeAverage (fun U => c * F U) = fun U => c * gaugeAverage F U := by
  funext U
  exact integral_const_mul c _

/-- The range of the projection is exactly the actual gauge-invariant functions. -/
theorem gaugeAverage_fixed_iff (F : ConfigSpace N (Edge d L) → ℝ) :
    gaugeAverage F = F ↔ ∀ (g : Site d L → GaugeGroup N) U, F (siteGauge g U) = F U := by
  constructor
  · intro h g U
    rw [← h]
    exact gaugeAverage_siteGauge F g U
  · exact gaugeAverage_eq_self F

/-- The fluctuation itself belongs to the kernel of the projection. -/
theorem gaugeAverage_fluctuation_zero {F : ConfigSpace N (Edge d L) → ℝ}
    (hF : Continuous F) : gaugeAverage (fun U => F U - gaugeAverage F U) = 0 := by
  funext U
  rw [gaugeAverage, integral_sub (integrable_orbit hF U)
    (integrable_orbit (continuous_gaugeAverage hF) U)]
  change gaugeAverage F U - gaugeAverage (gaugeAverage F) U = 0
  rw [gaugeAverage_idempotent, sub_self]

/-- Any actual gauge transformation which negates an observable gives zero Haar projection. -/
theorem gaugeAverage_zero_of_negated (F : ConfigSpace N (Edge d L) → ℝ)
    (h : Site d L → GaugeGroup N) (hneg : ∀ U, F (siteGauge h U) = -F U) :
    gaugeAverage F = 0 := by
  funext U
  apply integral_eq_zero_of_mul_left_eq_neg (g := h)
  intro g
  rw [siteGauge_mul, hneg]

/-- Distinct-endpoint SU(2) path traces have zero invariant component pointwise. -/
theorem gaugeAverage_openPath (l : List (Edge d L × Bool)) {a b : Site d L}
    (hwalk : IsWalk l a b) (hab : a ≠ b) :
    gaugeAverage (loopObservable (N := 2) l) = 0 :=
  gaugeAverage_zero_of_negated _ (siteCenterGauge a)
    (loopObservable_siteCenterGauge l hwalk hab)

/-- Adding one changes the invariant component to one, while retaining gauge dependence. -/
theorem gaugeAverage_affine_openPath (l : List (Edge d L × Bool)) {a b : Site d L}
    (hwalk : IsWalk l a b) (hab : a ≠ b) :
    gaugeAverage (fun U : ConfigSpace 2 (Edge d L) => 1 + loopObservable l U) = 1 := by
  rw [gaugeAverage_add continuous_const (continuous_loopObservable l),
    gaugeAverage_const, gaugeAverage_openPath l hwalk hab]
  funext U
  simp

/-- Actual closed walks transform by conjugation, whose normalized real trace is invariant. -/
theorem gaugeAverage_closedPath (l : List (Edge d L × Bool)) {a : Site d L}
    (hwalk : IsWalk l a a) :
    gaugeAverage (loopObservable (N := N) l) = loopObservable l := by
  apply gaugeAverage_eq_self
  intro g U
  unfold loopObservable
  rw [loopHolonomy_siteGauge g U l hwalk, trace_gauge_conjugate]

/-- A four-dimensional open path with backtracking is projected to zero but retains
strictly positive Wilson variance. The mean is deduced from the new projection theorem. -/
theorem control_open_projection (β : ℝ) :
    gaugeAverage (loopObservable (N := 2) controlPath) = 0 ∧
      (∫ U, loopObservable (N := 2) controlPath U
        ∂wilsonGibbs (torusPlaquettes 4 4) β) = 0 ∧
      0 < variance (loopObservable (N := 2) controlPath)
        (wilsonGibbs (torusPlaquettes 4 4) β) := by
  have hp := gaugeAverage_openPath controlPath controlPath_isWalk control_endpoints_ne
  refine ⟨hp, integral_zero_of_gaugeAverage_zero β (continuous_loopObservable _) ?_,
    openPath_variance_pos β _ controlPath_isWalk control_endpoints_ne⟩
  intro U
  exact congrFun hp U

/-- Noninvariance alone does not imply zero mean: this actual continuous observable has
invariant component one and Wilson mean one at every real coupling. -/
theorem control_affine_noninvariant (β : ℝ) :
    gaugeAverage (fun U : ConfigSpace 2 (Edge 4 4) => 1 + loopObservable controlPath U) = 1 ∧
      ¬ (∀ (g : Site 4 4 → GaugeGroup 2) (U : ConfigSpace 2 (Edge 4 4)),
        1 + loopObservable controlPath (siteGauge g U) = 1 + loopObservable controlPath U) ∧
      (∫ U, (1 + loopObservable (N := 2) controlPath U)
        ∂wilsonGibbs (torusPlaquettes 4 4) β) = 1 := by
  refine ⟨gaugeAverage_affine_openPath _ controlPath_isWalk control_endpoints_ne,
    affine_openPath_not_gaugeInvariant _ controlPath_isWalk control_endpoints_ne, ?_⟩
  have hc : Continuous (fun U : ConfigSpace 2 (Edge 4 4) =>
      1 + loopObservable controlPath U) := continuous_const.add (continuous_loopObservable _)
  rw [← integral_gaugeAverage β hc,
    gaugeAverage_affine_openPath _ controlPath_isWalk control_endpoints_ne]
  letI := wilsonGibbs_isProbability (N := 2) (torusPlaquettes 4 4) β
  simp

/-- A genuine nonconstant invariant plaquette survives the projection and has positive
variance. The image of the projection is not limited to constants. -/
theorem control_invariant_plaquette (β : ℝ) :
    gaugeAverage WilsonTorusNondegenerate.fourOriginObservable =
      WilsonTorusNondegenerate.fourOriginObservable ∧
      0 < variance WilsonTorusNondegenerate.fourOriginObservable
        (wilsonGibbs (torusPlaquettes 4 4) β) :=
  ⟨gaugeAverage_eq_self _ WilsonTorusNondegenerate.fourOriginObservable_siteGauge,
    WilsonTorusNondegenerate.fourOriginObservable_variance_pos β⟩

/-- The empty path is invariant and has projected value one. -/
theorem control_empty_path :
    gaugeAverage (loopObservable (N := 2) ([] : List (Edge d L × Bool))) = 1 := by
  have h : loopObservable (N := 2) ([] : List (Edge d L × Bool)) = fun _ => (1 : ℝ) :=
    funext (loopObservable_nil (by decide))
  rw [h, gaugeAverage_const]
  rfl

#check @gaugeAverage
#check @integrable_joint
#check @integral_gaugeAverage

assert_pure_kernel continuous_siteGauge_joint
assert_pure_kernel gaugeAverage
assert_pure_kernel integrable_continuous
assert_pure_kernel integrable_orbit
assert_pure_kernel continuous_gaugeAverage
assert_pure_kernel siteHaar_right_invariant
assert_pure_kernel gaugeAverage_siteGauge
assert_pure_kernel gaugeAverage_eq_self
assert_pure_kernel gaugeAverage_idempotent
assert_pure_kernel integrable_joint
assert_pure_kernel integral_gaugeAverage
assert_pure_kernel integral_fluctuation_zero
assert_pure_kernel integral_zero_of_gaugeAverage_zero
assert_pure_kernel gaugeAverage_add
assert_pure_kernel gaugeAverage_const
assert_pure_kernel gaugeAverage_smul
assert_pure_kernel gaugeAverage_fixed_iff
assert_pure_kernel gaugeAverage_fluctuation_zero
assert_pure_kernel gaugeAverage_zero_of_negated
assert_pure_kernel gaugeAverage_openPath
assert_pure_kernel gaugeAverage_affine_openPath
assert_pure_kernel gaugeAverage_closedPath
assert_pure_kernel control_open_projection
assert_pure_kernel control_affine_noninvariant
assert_pure_kernel control_invariant_plaquette
assert_pure_kernel control_empty_path
#print axioms continuous_gaugeAverage
#print axioms integral_gaugeAverage
#print axioms integral_fluctuation_zero
#print axioms gaugeAverage_fluctuation_zero
#print axioms gaugeAverage_openPath
#print axioms gaugeAverage_closedPath
#print axioms control_open_projection
#print axioms control_affine_noninvariant
#print axioms control_invariant_plaquette
#print axioms control_empty_path
end PhysProof.WilsonGaugeAveraging

/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTorusGauge
import Mathlib.MeasureTheory.Measure.Haar.Unique

/-!
# Gauge invariance of the actual finite-torus Wilson law

The existing site gauge action is a measurable equivalence. Each link is
multiplied on the left and right by fixed SU(N) elements. Uniqueness of
probability Haar gives right invariance, so the coordinate action preserves
product Haar. The proved invariance of the full torus action then preserves
its actual normalized Gibbs measure at every real coupling.

Integral transport is accompanied by integrability transport and a bounded
measurable-observable instance. Side length one, where plaquette links repeat,
is included. A concrete nonconstant site gauge moves the identity configuration;
measure invariance does not assert that every configuration is fixed. These
finite-volume symmetry results assert no continuum limit or mass gap.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonTorusGaugeMeasure

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusGauge
open scoped ENNReal

variable {N d L : ℕ}

/-- Normalized SU(N) Haar is also right invariant, by probability Haar uniqueness. -/
theorem suHaar_right_invariant (N : ℕ) : (suHaar N).IsMulRightInvariant := by
  letI : (suHaar N).IsHaarMeasure := by unfold suHaar; infer_instance
  constructor
  intro g
  letI : IsProbabilityMeasure ((suHaar N).map (fun x => x * g)) :=
    Measure.isProbabilityMeasure_map (measurable_mul_const g).aemeasurable
  exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _

/-- The actual site gauge transformation, with inverse given by inverse site gauges. -/
def siteGaugeEquiv (g : Site d L → GaugeGroup N) :
    ConfigSpace N (Edge d L) ≃ᵐ ConfigSpace N (Edge d L) where
  toFun := siteGauge g
  invFun := siteGauge g⁻¹
  left_inv := siteGauge_inv g
  right_inv U := by simpa using siteGauge_inv g⁻¹ U
  measurable_toFun := measurable_siteGauge g
  measurable_invFun := measurable_siteGauge g⁻¹

@[simp] theorem siteGaugeEquiv_apply (g : Site d L → GaugeGroup N)
    (U : ConfigSpace N (Edge d L)) : siteGaugeEquiv g U = siteGauge g U := rfl

/-- Coordinatewise left and right Haar invariance preserve the genuine product law. -/
theorem measurePreserving_siteGauge_haar [NeZero L] (g : Site d L → GaugeGroup N) :
    MeasurePreserving (siteGauge g) (configMeasure N (Edge d L))
      (configMeasure N (Edge d L)) := by
  letI := suHaar_right_invariant N
  apply measurePreserving_pi (fun _ : Edge d L => suHaar N)
    (fun _ : Edge d L => suHaar N)
    (f := fun e x => g e.1 * x * (g (shift e.1 e.2))⁻¹)
  intro e
  exact (measurePreserving_mul_right (suHaar N) (g (shift e.1 e.2))⁻¹).comp
    (measurePreserving_mul_left (suHaar N) (g e.1))

/-- The full finite-torus Wilson probability law is gauge invariant at every real beta. -/
theorem measurePreserving_siteGauge_wilsonGibbs [NeZero L]
    (g : Site d L → GaugeGroup N) (β : ℝ) :
    MeasurePreserving (siteGauge g) (wilsonGibbs (torusPlaquettes d L) β)
      (wilsonGibbs (torusPlaquettes d L) β) := by
  let ρ : ConfigSpace N (Edge d L) → ℝ≥0∞ := fun U =>
    ENNReal.ofReal (Real.exp (-β * wilsonGibbsAction (torusPlaquettes d L) U))
  have hρ : Measurable ρ :=
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).ennreal_ofReal
  have hinv (U : ConfigSpace N (Edge d L)) : ρ (siteGauge g U) = ρ U := by
    dsimp [ρ]
    rw [wilsonGibbsAction_siteGauge]
  have hmap : ((configMeasure N (Edge d L)).withDensity ρ).map (siteGauge g) =
      (configMeasure N (Edge d L)).withDensity ρ := by
    apply Measure.ext
    intro s hs
    rw [Measure.map_apply (measurable_siteGauge g) hs,
      withDensity_apply _ (hs.preimage (measurable_siteGauge g)),
      withDensity_apply _ hs]
    simpa only [hinv] using
      (measurePreserving_siteGauge_haar g).setLIntegral_comp_preimage hs hρ
  refine ⟨measurable_siteGauge g, ?_⟩
  unfold wilsonGibbs gibbsMeasure
  rw [Measure.map_smul]
  exact congrArg (fun μ => (ENNReal.ofReal (partitionZ (configMeasure N (Edge d L))
    (wilsonGibbsAction (torusPlaquettes d L)) β))⁻¹ • μ) hmap

/-- Exact pushforward equality for the constructed Wilson law. -/
theorem map_siteGauge_wilsonGibbs [NeZero L] (g : Site d L → GaugeGroup N) (β : ℝ) :
    (wilsonGibbs (torusPlaquettes d L) β).map (siteGauge g) =
      wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_siteGauge_wilsonGibbs g β).map_eq

/-- Integration is unchanged by the actual gauge equivalence. -/
theorem integral_siteGauge [NeZero L] (g : Site d L → GaugeGroup N) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) :
    (∫ U, F (siteGauge g U) ∂wilsonGibbs (torusPlaquettes d L) β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_siteGauge_wilsonGibbs g β).integral_comp
    (siteGaugeEquiv g).measurableEmbedding F

/-- Integrability is preserved in both directions; transport is not a default-zero device. -/
theorem integrable_siteGauge_iff [NeZero L] (g : Site d L → GaugeGroup N) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) :
    Integrable (fun U => F (siteGauge g U)) (wilsonGibbs (torusPlaquettes d L) β) ↔
      Integrable F (wilsonGibbs (torusPlaquettes d L) β) :=
  (measurePreserving_siteGauge_wilsonGibbs g β).integrable_comp_emb
    (siteGaugeEquiv g).measurableEmbedding

/-- Bounded measurable observables have genuine integrals on both sides of transport. -/
theorem bounded_integral_siteGauge [NeZero L] (g : Site d L → GaugeGroup N) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) (hF : Measurable F) (M : ℝ)
    (hM : ∀ U, |F U| ≤ M) :
    Integrable F (wilsonGibbs (torusPlaquettes d L) β) ∧
      Integrable (fun U => F (siteGauge g U)) (wilsonGibbs (torusPlaquettes d L) β) ∧
      (∫ U, F (siteGauge g U) ∂wilsonGibbs (torusPlaquettes d L) β) =
        ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β := by
  letI := wilsonGibbs_isProbability (N := N) (torusPlaquettes d L) β
  have hi : Integrable F (wilsonGibbs (torusPlaquettes d L) β) :=
    Integrable.mono' (integrable_const M) hF.aestronglyMeasurable
      (Filter.Eventually.of_forall fun U => by simpa only [Real.norm_eq_abs] using hM U)
  exact ⟨hi, (integrable_siteGauge_iff g β F).mpr hi, integral_siteGauge g β F⟩

/-! ## Concrete controls -/

example [NeZero L] (β : ℝ) :
    (wilsonGibbs (N := N) (torusPlaquettes d L) β).map (siteGauge 1) =
      wilsonGibbs (torusPlaquettes d L) β := map_siteGauge_wilsonGibbs 1 β

example [NeZero L] (g h : Site d L → GaugeGroup N) (β : ℝ) :
    MeasurePreserving (fun U => siteGauge g (siteGauge h U))
      (wilsonGibbs (torusPlaquettes d L) β) (wilsonGibbs (torusPlaquettes d L) β) :=
  (measurePreserving_siteGauge_wilsonGibbs g β).comp
    (measurePreserving_siteGauge_wilsonGibbs h β)

example (g : Site d L → GaugeGroup N) (U : ConfigSpace N (Edge d L)) :
    (siteGaugeEquiv g).symm (siteGaugeEquiv g U) = U :=
  (siteGaugeEquiv g).symm_apply_apply U

/-- Side length one is included despite repeated links in each plaquette tuple. -/
theorem side_one_gauge_invariant (g : Site 2 1 → GaugeGroup 2) (β : ℝ) :
    (wilsonGibbs (torusPlaquettes 2 1) β).map (siteGauge g) =
      wilsonGibbs (torusPlaquettes 2 1) β := map_siteGauge_wilsonGibbs g β

/-- A site gauge supported at the origin of the genuine side-four torus. -/
def originCenterGauge : Site 2 4 → GaugeGroup 2 :=
  Function.update 1 (![0, 0] : Site 2 4) negOneSU2

theorem originCenterGauge_moves_link :
    siteGauge originCenterGauge 1 ((![0, 0] : Site 2 4), (0 : Fin 2)) = negOneSU2 := by
  have ht : shift (![0, 0] : Site 2 4) (0 : Fin 2) ≠ (![0, 0] : Site 2 4) := by decide
  simp [siteGauge, originCenterGauge, ht]

/-- Invariance of the measure does not require fixing configurations pointwise. -/
theorem originCenterGauge_moves_configuration : siteGauge originCenterGauge 1 ≠ 1 := by
  intro h
  have he := congrFun h ((![0, 0] : Site 2 4), (0 : Fin 2))
  rw [originCenterGauge_moves_link] at he
  have hm := congrArg (fun a : GaugeGroup 2 => (a : Matrix (Fin 2) (Fin 2) ℂ) 0 0) he
  norm_num [coe_negOneSU2] at hm

example : (wilsonGibbs (torusPlaquettes 2 4) (-1)).map (siteGauge originCenterGauge) =
    wilsonGibbs (torusPlaquettes 2 4) (-1) := map_siteGauge_wilsonGibbs _ _

example (g : Site 2 4 → GaugeGroup 2) :
    (∫ U, originObservable (siteGauge g U) ∂wilsonGibbs (torusPlaquettes 2 4) 0) =
      ∫ U, originObservable U ∂wilsonGibbs (torusPlaquettes 2 4) 0 :=
  integral_siteGauge _ _ _

#check @siteGaugeEquiv
#check @measurePreserving_siteGauge_haar
#check @measurePreserving_siteGauge_wilsonGibbs
#check @bounded_integral_siteGauge

assert_no_sorry measurePreserving_siteGauge_haar
assert_no_sorry measurePreserving_siteGauge_wilsonGibbs
assert_no_sorry integral_siteGauge
assert_no_sorry bounded_integral_siteGauge
assert_pure_kernel suHaar_right_invariant
assert_pure_kernel siteGaugeEquiv
assert_pure_kernel measurePreserving_siteGauge_haar
assert_pure_kernel measurePreserving_siteGauge_wilsonGibbs
assert_pure_kernel map_siteGauge_wilsonGibbs
assert_pure_kernel integral_siteGauge
assert_pure_kernel integrable_siteGauge_iff
assert_pure_kernel bounded_integral_siteGauge
assert_pure_kernel side_one_gauge_invariant
assert_pure_kernel originCenterGauge_moves_link
assert_pure_kernel originCenterGauge_moves_configuration
#print axioms measurePreserving_siteGauge_haar
#print axioms measurePreserving_siteGauge_wilsonGibbs
#print axioms bounded_integral_siteGauge

end PhysProof.WilsonTorusGaugeMeasure

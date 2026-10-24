/- @dashboard
id: poisson_minkowski_lorentz_law
label: Whole-Spacetime Poisson Lorentz Law
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_window_law
desc: The actual infinite random-measure law is invariant under restricted Lorentz transformations.
relevance: Establishes full Giry law equality from earned bounded-window covariance.
diffRationale: Recovers the Giry space using ENNReal bounded evaluations and exhaustion.
ref: Mathlib Giry measurable evaluations and projective-limit uniqueness
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/GiryMonad.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiWindowLaw

/-!
# Whole-spacetime Lorentz invariance of the actual Poisson measure law

Bounded measurable evaluations with values in `ℝ≥0∞` generate the actual Giry
sigma-algebra on all measures on spacetime. Exhaustion by closed balls recovers
every measurable evaluation, without any finite-mass or local-finiteness premise.
Finite joint evaluation laws, hence full bounded-restriction laws, determine a
probability law on measures. Applying this to the constructed infinite sample
and its transformed law proves restricted-Lorentz invariance on all spacetime.

The controls distinguish an infinite atom from zero despite identical real
valued evaluations, establish the full zero-density law, exhibit positive
one-event probability at positive density, and use a boost that actually moves
the unit cube. No total spacetime mass is assumed finite. Translation covariance,
partition independence, global simplicity and the old opaque sprinkling interface
are not changed or asserted here.
-/

/- PLAIN
The entire infinite random cloud has the same probability law after a restricted
Lorentz transformation. The proof uses the full laws in all bounded windows and
proves that these windows determine the whole law. Infinite masses remain visible:
converting them to real numbers would lose information and invalidate this step.
confidence: 95
breaks: The result concerns the constructed random counting measure and the existing
restricted Lorentz group. It does not retire the separate opaque sprinkling axiom.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiLorentzLaw
open PoissonMinkowskiLocallyFinite PoissonMinkowskiWindowLaw PoincareFourierAction
open Pregeometry.PoissonSpatial (finiteMeasure_map_measurable)
open PoissonMinkowskiCovariance (unitCube unitCube_measurable unitCube_volume
  rationalBoost_moves_unitCube)

abbrev BoundedRegion :=
  {A : Set Spacetime // MeasurableSet A ∧ Bornology.IsBounded A}

/-- Extended nonnegative evaluation retains infinite masses. -/
noncomputable def boundedEvaluations (ν : Measure Spacetime) (A : BoundedRegion) :
    ℝ≥0∞ := ν A.1

#check boundedEvaluations

/-- Countable bounded exhaustion works for every measure, including infinite atoms. -/
theorem measure_eq_iSup_bounded (ν : Measure Spacetime) (A : Set Spacetime) :
    ν A = ⨆ n : ℕ, ν (A ∩ Metric.closedBall 0 n) := by
  have hm : Monotone (fun n : ℕ => A ∩ Metric.closedBall (0 : Spacetime) n) := by
    intro m n hmn
    exact Set.inter_subset_inter_right _
      (Metric.closedBall_subset_closedBall (by exact_mod_cast hmn))
  rw [← hm.measure_iUnion, Metric.iUnion_inter_closedBall_nat]

theorem boundedEvaluations_measurable : Measurable boundedEvaluations :=
  measurable_pi_lambda _ (fun A => Measure.measurable_coe A.2.1)

/-- The comap is the actual Giry space, with no measurable-image shortcut. -/
theorem boundedEvaluations_comap :
    MeasurableSpace.comap boundedEvaluations inferInstance =
      (inferInstance : MeasurableSpace (Measure Spacetime)) := by
  apply le_antisymm boundedEvaluations_measurable.comap_le
  let m := MeasurableSpace.comap boundedEvaluations inferInstance
  have hE : @Measurable (Measure Spacetime) _ m _ boundedEvaluations :=
    Measurable.of_comap_le le_rfl
  have hi : @Measurable (Measure Spacetime) (Measure Spacetime) m
      Measure.instMeasurableSpace id := by
    apply Measure.measurable_of_measurable_coe
    intro A hA
    have hc (n : ℕ) : @Measurable (Measure Spacetime) ℝ≥0∞ m _
        (fun ν => ν (A ∩ Metric.closedBall 0 n)) :=
      (measurable_pi_apply (⟨A ∩ Metric.closedBall 0 n,
        hA.inter measurableSet_closedBall,
        Metric.isBounded_closedBall.subset Set.inter_subset_right⟩ : BoundedRegion)).comp hE
    convert Measurable.iSup hc using 1
    funext ν
    exact measure_eq_iSup_bounded ν A
  simpa only [MeasurableSpace.comap_id] using hi.comap_le

/-- Finite joint bounded evaluations determine probability laws on arbitrary measures. -/
theorem measureLaw_ext_bounded
    (P Q : Measure (Measure Spacetime)) [IsProbabilityMeasure P] [IsProbabilityMeasure Q]
    (h : ∀ (ι : Type) [Fintype ι] (A : ι → Set Spacetime),
      (∀ i, MeasurableSet (A i)) → (∀ i, Bornology.IsBounded (A i)) →
      P.map (fun (ν : Measure Spacetime) i => ν (A i)) =
        Q.map (fun (ν : Measure Spacetime) i => ν (A i))) : P = Q := by
  let E := boundedEvaluations
  have hm : Measurable E := boundedEvaluations_measurable
  have hp := isProjectiveLimit_map (P := P) hm.aemeasurable
  have hq : IsProjectiveLimit (Q.map E)
      (fun I => P.map (fun ν => I.restrict (E ν))) := by
    intro I
    rw [Measure.map_map (Finset.measurable_restrict I) hm]
    exact (h I (fun A => A.1.1) (fun A => A.1.2.1) (fun A => A.1.2.2)).symm
  have he : P.map E = Q.map E := hp.unique hq
  ext S hS
  have hS' := (le_of_eq boundedEvaluations_comap.symm) S hS
  obtain ⟨T, hT, rfl⟩ := hS'
  rw [← Measure.map_apply hm hT, ← Measure.map_apply hm hT, he]

/-- Full bounded restrictions determine the whole law, including all joint dependence. -/
theorem measureLaw_ext_of_bounded_restrictions
    (P Q : Measure (Measure Spacetime)) [IsProbabilityMeasure P] [IsProbabilityMeasure Q]
    (h : ∀ W, MeasurableSet W → Bornology.IsBounded W →
      P.map (fun ν : Measure Spacetime => ν.restrict W) =
        Q.map (fun ν : Measure Spacetime => ν.restrict W)) : P = Q := by
  apply measureLaw_ext_bounded P Q
  intro ι _ A hA hb
  let W := ⋃ i, A i
  have hW : MeasurableSet W := MeasurableSet.iUnion hA
  have hbW : Bornology.IsBounded W := Bornology.isBounded_iUnion.mpr hb
  let E := fun (ν : Measure Spacetime) i => ν (A i)
  have hm : Measurable E := measurable_pi_lambda _ (fun i => Measure.measurable_coe (hA i))
  have he : E ∘ (fun ν : Measure Spacetime => ν.restrict W) = E := by
    funext ν i
    exact (Measure.restrict_apply (hA i)).trans
      (congrArg ν (Set.inter_eq_left.mpr (Set.subset_iUnion A i)))
  change P.map E = Q.map E
  calc
    P.map E = (P.map (fun ν => ν.restrict W)).map E := by
      rw [Measure.map_map hm (measure_restrict_measurable W hW), he]
    _ = (Q.map (fun ν => ν.restrict W)).map E := congrArg (Measure.map E) (h W hW hbW)
    _ = Q.map E := by
      rw [Measure.map_map hm (measure_restrict_measurable W hW), he]

/-- Full actual random-measure invariance under the existing restricted Lorentz group. -/
theorem countingMeasureLaw_lorentz (ρ : ℝ≥0) (Λ : RestrictedLorentzGroup) :
    (countingMeasureLaw ρ).map
        (fun ν : Measure Spacetime => ν.map (lorentzEuclidean Λ)) =
      countingMeasureLaw ρ := by
  let T := lorentzEuclidean Λ
  have hT : Measurable T := (lorentzEuclidean_measurePreserving Λ).measurable
  have hmT : Measurable (fun ν : Measure Spacetime => ν.map T) :=
    Measure.measurable_map T hT
  letI : IsProbabilityMeasure ((countingMeasureLaw ρ).map (fun ν => ν.map T)) :=
    Measure.isProbabilityMeasure_map hmT.aemeasurable
  apply measureLaw_ext_of_bounded_restrictions
  intro W hW hbW
  let V := T ⁻¹' W
  have hV : MeasurableSet V := hT hW
  have hbV : Bornology.IsBounded V := by
    rw [show V = T.symm '' W from (T.image_symm_eq_preimage W).symm]
    exact T.symm.toContinuousLinearMap.lipschitz.isBounded_image hbW
  have himage : T '' V = W := Set.image_preimage_eq W T.surjective
  have hc : Measurable (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) :=
    measurable_subtype_coe
  have hfm := finiteMeasure_map_measurable T hT
  have hcov : (sampleWindowLaw ρ V hV hbV).map (fun ν => ν.map T) =
      sampleWindowLaw ρ W hW hbW := by
    have himage' : (lorentzEuclidean Λ) '' V = W := himage
    simpa only [himage'] using sampleWindowLaw_lorentz ρ Λ V hV hbV
  calc
    ((countingMeasureLaw ρ).map (fun ν => ν.map T)).map (fun ν => ν.restrict W) =
        ((countingMeasureLaw ρ).map (fun ν => ν.restrict V)).map (fun ν => ν.map T) := by
      rw [Measure.map_map (measure_restrict_measurable W hW) hmT,
        Measure.map_map hmT (measure_restrict_measurable V hV)]
      congr 1
      funext ν
      exact Measure.restrict_map hT hW
    _ = ((sampleWindowLaw ρ V hV hbV).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime))).map
          (fun ν => ν.map T) := by rw [countingMeasureLaw_restrict_bounded ρ V hV hbV]
    _ = ((sampleWindowLaw ρ V hV hbV).map (fun ν => ν.map T)).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) := by
      rw [Measure.map_map hmT hc, Measure.map_map hc hfm]
      rfl
    _ = (sampleWindowLaw ρ W hW hbW).map
        (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) := by rw [hcov]
    _ = (countingMeasureLaw ρ).map (fun ν => ν.restrict W) :=
      (countingMeasureLaw_restrict_bounded ρ W hW hbW).symm

/-- An infinite atom is a valid measure, and must remain distinct from zero. -/
noncomputable def infiniteAtom : Measure Spacetime := (∞ : ℝ≥0∞) • Measure.dirac 0

#check infiniteAtom

theorem infiniteAtom_singleton : infiniteAtom {0} = ∞ := by
  simp [infiniteAtom, Measure.smul_apply]

/-- Every real-valued evaluation loses this distinction, even on bounded regions. -/
theorem infiniteAtom_real_evaluations (A : Set Spacetime) :
    infiniteAtom.real A = (0 : Measure Spacetime).real A := by
  simp [infiniteAtom, measureReal_def, Measure.smul_apply, ENNReal.toReal_mul]

theorem infiniteAtom_ne_zero : infiniteAtom ≠ 0 := by
  intro h
  have h' := congrArg (fun ν : Measure Spacetime => ν {0}) h
  change infiniteAtom {0} = (0 : Measure Spacetime) {0} at h'
  rw [infiniteAtom_singleton] at h'
  simp at h'

example : boundedEvaluations infiniteAtom
    ⟨{0}, measurableSet_singleton _, Bornology.isBounded_singleton⟩ = ∞ :=
  infiniteAtom_singleton

/-- Zero intensity gives the zero measure on all spacetime, not just zero scalar marginals. -/
theorem countingMeasureLaw_zero :
    countingMeasureLaw 0 = Measure.dirac (0 : Measure Spacetime) := by
  have hc : Measurable (fun ν : FiniteMeasure Spacetime => (ν : Measure Spacetime)) :=
    measurable_subtype_coe
  apply measureLaw_ext_of_bounded_restrictions
  intro W hW hbW
  rw [countingMeasureLaw_restrict_bounded 0 W hW hbW, sampleWindowLaw_zero_density,
    Measure.map_dirac' hc, Measure.map_dirac' (measure_restrict_measurable W hW)]
  simp

/-- The positive-density whole-space law has positive probability of one point in the cube. -/
theorem countingMeasureLaw_one_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((countingMeasureLaw ρ).map
      (fun ν : Measure Spacetime => ν.real unitCube)).real {1} := by
  have hm : Measurable (fun ν : Measure Spacetime => ν.real unitCube) :=
    (Measure.measurable_coe unitCube_measurable).ennreal_toReal
  rw [countingMeasureLaw, Measure.map_map hm sampleMeasure_measurable]
  change 0 < ((samplingLaw ρ).map (fun ω => (sampleMeasure ω).real unitCube)).real {1}
  rw [PoissonMinkowskiBoundedLaw.bounded_count_law ρ unitCube unitCube_measurable
    unitCube_bounded, unitCube_volume, ENNReal.toNNReal_one, mul_one]
  rw [measureReal_def, Measure.map_apply (measurable_of_countable _) (measurableSet_singleton 1)]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' ({1} : Set ℝ) = {1} := by
    ext n
    simp
  rw [he]
  exact poissonMeasure_real_singleton_pos 1 hρ

theorem countingMeasureLaw_ne_dirac_zero (ρ : ℝ≥0) (hρ : 0 < ρ) :
    countingMeasureLaw ρ ≠ Measure.dirac (0 : Measure Spacetime) := by
  intro h
  have hp := countingMeasureLaw_one_pos ρ hρ
  have hm : Measurable (fun ν : Measure Spacetime => ν.real unitCube) :=
    (Measure.measurable_coe unitCube_measurable).ennreal_toReal
  rw [h, Measure.map_dirac' hm] at hp
  simp [measureReal_def] at hp

/-- The law is invariant under a boost that genuinely changes the cube. -/
theorem rationalBoost_law :
    (lorentzEuclidean rationalBoost) '' unitCube ≠ unitCube ∧
    (countingMeasureLaw 1).map
      (fun ν : Measure Spacetime => ν.map (lorentzEuclidean rationalBoost)) =
        countingMeasureLaw 1 :=
  ⟨rationalBoost_moves_unitCube, countingMeasureLaw_lorentz 1 rationalBoost⟩

example : countingMeasureLaw 1 ≠ Measure.dirac (0 : Measure Spacetime) :=
  countingMeasureLaw_ne_dirac_zero 1 (by norm_num)

assert_pure_kernel measure_eq_iSup_bounded
assert_pure_kernel boundedEvaluations_comap
assert_pure_kernel measureLaw_ext_bounded
assert_pure_kernel measureLaw_ext_of_bounded_restrictions
assert_pure_kernel countingMeasureLaw_lorentz
assert_pure_kernel infiniteAtom_singleton
assert_pure_kernel infiniteAtom_real_evaluations
assert_pure_kernel infiniteAtom_ne_zero
assert_pure_kernel countingMeasureLaw_zero
assert_pure_kernel countingMeasureLaw_one_pos
assert_pure_kernel countingMeasureLaw_ne_dirac_zero
assert_pure_kernel rationalBoost_law

#print axioms boundedEvaluations_comap
#print axioms measureLaw_ext_of_bounded_restrictions
#print axioms countingMeasureLaw_lorentz
#print axioms countingMeasureLaw_ne_dirac_zero

end PhysProof.PoissonMinkowskiLorentzLaw

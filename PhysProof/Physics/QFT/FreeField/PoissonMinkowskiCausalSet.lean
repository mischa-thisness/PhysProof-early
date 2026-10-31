/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiDistinctCount
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiPoincareLaw
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal
import PhysProof.Physics.QFT.FreeField.MassShellLorentz
import PhysProof.Foundations.Pregeometry.CausalSet

/- @dashboard
id: poisson_minkowski_causal_set
label: Actual retained Minkowski causal sets
phase: 6
difficulty: hard
blockedBy: poisson_minkowski_distinct_count
desc: Retained locations form a countable locally finite causal order with covariant intervals.
relevance: Connects the actual Poisson sample to the causal-set interface; fixed-diamond counts.
-/

/-! The carrier contains distinct retained locations, not retained indices. All samples
have finite bounded intersections; simplicity is needed only to identify their cardinality
with counting-measure mass. Fixed-endpoint expectations do not assert the same formula for
sample-dependent endpoints. No measurable space or probability law on abstract causal sets
is constructed here. -/

/- PLAIN
Every realized cloud of retained points has a causal order: signals can run forward
at or below light speed. Between any two events only finitely many retained points
occur, even when the whole cloud is infinite. Changing inertial frame gives an order
isomorphism onto the transformed cloud. For fixed spacetime endpoints, the expected
number in their diamond equals density times its actual four-volume.
confidence: 95
breaks: A diamond chosen from the sample is a different random region. Its expectation
is not obtained by substituting sampled endpoints into the fixed-diamond formula.
No probability law on abstract causal sets or identification with the old finite
sprinkling interface is asserted.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Set Matrix
open scoped NNReal ENNReal

namespace PhysProof.PoissonMinkowskiCausalSet
open PoissonMinkowskiLocallyFinite PoissonMinkowskiDistinctCount PoissonMinkowskiSimplicity
open PoissonMinkowskiPoincareLaw PoincareFourierAction

/-- The existing Minkowski relation on the actual Euclidean-topology spacetime. -/
def Precedes (x y : Spacetime) : Prop :=
  MinkowskiPrecedes (WithLp.ofLp x) (WithLp.ofLp y)

/-- Mutual causal precedence forces equality, including the null boundary. -/
theorem precedes_antisymm {x y : Spacetime} (hxy : Precedes x y)
    (hyx : Precedes y x) : x = y := by
  have ht : x 0 = y 0 := le_antisymm hxy.1 hyx.1
  have hq := hxy.2
  rw [lorentzInner_apply] at hq
  simp only [Pi.sub_apply] at hq
  change -((y 0 - x 0) * (y 0 - x 0)) + (y 1 - x 1) * (y 1 - x 1) +
    (y 2 - x 2) * (y 2 - x 2) + (y 3 - x 3) * (y 3 - x 3) ≤ 0 at hq
  ext i
  fin_cases i
  · exact ht
  · change x 1 = y 1
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
  · change x 2 = y 2
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]
  · change x 3 = y 3
    nlinarith [sq_nonneg (y 1 - x 1), sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

/-- A closed causal diamond; endpoints need not belong to a sample. -/
def diamond (x y : Spacetime) : Set Spacetime := {z | Precedes x z ∧ Precedes z y}

#check diamond

theorem diamond_closed (x y : Spacetime) : IsClosed (diamond x y) := by
  simp only [diamond, Precedes, MinkowskiPrecedes, lorentzInner_apply, Pi.sub_apply, Set.setOf_and]
  apply IsClosed.inter
  · apply IsClosed.inter
    · apply isClosed_le (α := ℝ) (β := Spacetime) <;> fun_prop
    · apply isClosed_le (α := ℝ) (β := Spacetime) <;> fun_prop
  · apply IsClosed.inter
    · apply isClosed_le (α := ℝ) (β := Spacetime) <;> fun_prop
    · apply isClosed_le (α := ℝ) (β := Spacetime) <;> fun_prop

/-- Every coordinate is bounded by the available time separation. -/
theorem diamond_coordinate_bound (x y z : Spacetime) (hz : z ∈ diamond x y)
    (i : Fin 4) : |z i - x i| ≤ |y 0 - x 0| := by
  have ht : 0 ≤ z 0 - x 0 := sub_nonneg.mpr hz.1.1
  have hu : z 0 - x 0 ≤ |y 0 - x 0| :=
    (sub_le_sub_right hz.2.1 _).trans (le_abs_self _)
  have hq := hz.1.2
  rw [lorentzInner_apply] at hq
  simp only [Pi.sub_apply] at hq
  change -((z 0 - x 0) * (z 0 - x 0)) + (z 1 - x 1) * (z 1 - x 1) +
    (z 2 - x 2) * (z 2 - x 2) + (z 3 - x 3) * (z 3 - x 3) ≤ 0 at hq
  have ht2 : (z 0 - x 0)^2 ≤ |y 0 - x 0|^2 := sq_le_sq₀ ht (abs_nonneg _) |>.2 hu
  apply abs_le_of_sq_le_sq _ (abs_nonneg _)
  fin_cases i
  · exact ht2
  · change (z 1 - x 1)^2 ≤ |y 0 - x 0|^2
    nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]
  · change (z 2 - x 2)^2 ≤ |y 0 - x 0|^2
    nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]
  · change (z 3 - x 3)^2 ≤ |y 0 - x 0|^2
    nlinarith [sq_nonneg (z 1 - x 1), sq_nonneg (z 2 - x 2), sq_nonneg (z 3 - x 3)]

theorem diamond_bounded (x y : Spacetime) : Bornology.IsBounded (diamond x y) := by
  let R := |y 0 - x 0|
  let K := Set.Icc (fun i : Fin 4 => x i - R) (fun i : Fin 4 => x i + R)
  have hK : IsCompact K := isCompact_Icc
  apply (hK.image (PiLp.continuous_toLp 2 _)).isBounded.subset
  intro z hz
  refine ⟨WithLp.ofLp z, ⟨?_, ?_⟩, rfl⟩
  · intro i
    have h := (abs_le.mp (diamond_coordinate_bound x y z hz i)).1
    change x i - R ≤ z i
    dsimp [R]
    linarith
  · intro i
    have h := (abs_le.mp (diamond_coordinate_bound x y z hz i)).2
    change z i ≤ x i + R
    dsimp [R]
    linarith

theorem diamond_compact (x y : Spacetime) : IsCompact (diamond x y) :=
  (Metric.isCompact_iff_isClosed_bounded).2 ⟨diamond_closed x y, diamond_bounded x y⟩

/-- A wrapper prevents use of the coordinatewise order on spacetime. -/
@[ext] structure CausalEvent (S : Set Spacetime) where
  point : Spacetime
  mem : point ∈ S

instance (S : Set Spacetime) : PartialOrder (CausalEvent S) where
  le x y := Precedes x.point y.point
  le_refl x := minkowskiPrecedes_refl _
  le_trans _ _ _ := minkowskiPrecedes_trans
  le_antisymm _ _ hxy hyx := CausalEvent.ext (precedes_antisymm hxy hyx)

theorem point_injective (S : Set Spacetime) :
    Function.Injective (CausalEvent.point (S := S)) := fun _ _ h => CausalEvent.ext h

instance (S : Set Spacetime) [Countable S] : Countable (CausalEvent S) :=
  Function.Injective.countable (f := fun x : CausalEvent S => (⟨x.point, x.mem⟩ : S))
    (fun _ _ h => CausalEvent.ext (congrArg Subtype.val h))

/-- Images of order intervals are precisely the retained portions of geometric diamonds. -/
theorem point_image_Icc (S : Set Spacetime) (x y : CausalEvent S) :
    CausalEvent.point '' Set.Icc x y = S ∩ diamond x.point y.point := by
  ext z
  constructor
  · rintro ⟨w, hw, rfl⟩
    exact ⟨w.mem, hw⟩
  · rintro ⟨hz, hxy⟩
    exact ⟨⟨z, hz⟩, hxy, rfl⟩

/-- The geometric construction supplies finite intervals for every realized sample. -/
theorem retained_Icc_finite (ω : Sample)
    (x y : CausalEvent (retainedLocations ω)) : (Set.Icc x y).Finite := by
  have hf := retainedLocations_inter_finite ω (diamond x.point y.point)
    (diamond_bounded x.point y.point)
  rw [← point_image_Icc] at hf
  exact (Set.finite_image_iff (point_injective _).injOn).mp hf

noncomputable instance retainedCausalSet (ω : Sample) :
    Pregeometry.CausalSet (CausalEvent (retainedLocations ω)) := by
  letI : Countable (retainedLocations ω) := (retainedLocations_countable ω).to_subtype
  exact { (inferInstance : PartialOrder (CausalEvent (retainedLocations ω))),
    LocallyFiniteOrder.ofFiniteIcc (retained_Icc_finite ω) with countable := inferInstance }

#check retainedCausalSet

/-- The legacy causal-volume definition now counts actual retained geometric events. -/
theorem causalVolume_eq_distinctCount (ω : Sample)
    (x y : CausalEvent (retainedLocations ω)) :
    Pregeometry.causalVolume x y = distinctCount (diamond x.point y.point) ω := by
  classical
  rw [distinctCount, ← point_image_Icc, Set.ncard_image_of_injective _ (point_injective _)]
  simp only [Pregeometry.causalVolume, Pregeometry.causalInterval]
  rw [← Finset.coe_Icc, Set.ncard_coe_finset]

/-- Multiplicity equals this order interval cardinality on the earned global certificate. -/
theorem causalVolume_eq_mass (ω : Sample) (hω : GoodSample ω)
    (x y : CausalEvent (retainedLocations ω)) :
    (Pregeometry.causalVolume x y : ℝ≥0∞) = sampleMeasure ω (diamond x.point y.point) := by
  rw [causalVolume_eq_distinctCount, sampleMeasure_eq_distinctCount ω hω _
    (diamond_bounded x.point y.point)]

/-- Integrability is established before the fixed-diamond expectation is evaluated. -/
theorem fixed_diamond_integrable (ρ : ℝ≥0) (x y : Spacetime) :
    Integrable (fun ω => (distinctCount (diamond x y) ω : ℝ)) (samplingLaw ρ) :=
  distinctCount_integrable ρ _ (diamond_closed x y).measurableSet (diamond_bounded x y)

/-- Endpoints are fixed before sampling; no sampled-endpoint expectation is asserted. -/
theorem expected_fixed_diamond_count (ρ : ℝ≥0) (x y : Spacetime) :
    (∫ ω, (distinctCount (diamond x y) ω : ℝ) ∂samplingLaw ρ) =
      (ρ : ℝ) * volume.real (diamond x y) :=
  expected_distinctCount ρ _ (diamond_closed x y).measurableSet (diamond_bounded x y)

/-- The actual matrix group preserves the Lorentz form on arbitrary vectors. -/
theorem restricted_isLorentzMap (Λ : RestrictedLorentzGroup) :
    IsLorentzMap (fun u => Λ.val *ᵥ u) where
  map_sub x y := Matrix.mulVec_sub _ _ _
  map_inner x y := by
    simpa only [lorentzInner, dotProduct_comm] using
      MassShellLorentz.preserves_metric_pair Λ y x

/-- The metric-dual first row is future timelike, so its Lorentz product with any
future causal vector is nonpositive. This also covers massless vectors. -/
theorem restricted_isOrthochronous (Λ : RestrictedLorentzGroup) :
    IsOrthochronous (fun u => Λ.val *ᵥ u) := by
  have hrow := congr_fun (congr_fun (MassShellLorentz.lorentz_transpose_metric Λ) 0) 0
  simp only [Matrix.mul_apply, transpose_apply, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four] at hrow
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false] at hrow
  have hv : FuturePointingCausal ![Λ.val 0 0, -Λ.val 0 1, -Λ.val 0 2, -Λ.val 0 3] := by
    constructor
    · exact Λ.property.2.2.le
    · rw [lorentzInner_apply]
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons]
      nlinarith
  intro u hu
  have h := lorentzInner_nonpos_of_futureCausal hv hu
  rw [lorentzInner_apply] at h
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons] at h
  change 0 ≤ ∑ j : Fin 4, Λ.val 0 j * u j
  rw [Fin.sum_univ_four]
  nlinarith

/-- Actual proper orthochronous Poincare transformations preserve causal precedence. -/
theorem poincare_precedes (g : PoincareGroup) {x y : Spacetime} (h : Precedes x y) :
    Precedes (poincarePoint g x) (poincarePoint g y) := by
  have hl := minkowskiPrecedes_lorentz_invariant (restricted_isLorentzMap g.2)
    (restricted_isOrthochronous g.2) h
  have ht := minkowskiPrecedes_translation_invariant g.1 hl
  simpa [Precedes, poincarePoint_apply, lorentzEuclidean_apply, add_comm] using ht

theorem poincare_precedes_iff (g : PoincareGroup) (x y : Spacetime) :
    Precedes (poincarePoint g x) (poincarePoint g y) ↔ Precedes x y := by
  constructor
  · intro h
    have hi := poincare_precedes g⁻¹ h
    simpa only [← poincarePoint_mul, inv_mul_cancel, poincarePoint_one] using hi
  · exact poincare_precedes g

/-- A deterministic order isomorphism onto the actual image configuration. It does not
reindex a sample into the fixed radial shell decomposition. -/
noncomputable def poincareOrderIso (g : PoincareGroup) (S : Set Spacetime) :
    CausalEvent S ≃o CausalEvent (poincarePoint g '' S) where
  toFun x := ⟨poincarePoint g x.point, ⟨x.point, x.mem, rfl⟩⟩
  invFun y := ⟨(poincarePoint g).symm y.point, by
    rcases y.mem with ⟨x, hx, he⟩
    rw [← he, Homeomorph.symm_apply_apply]
    exact hx⟩
  left_inv x := CausalEvent.ext ((poincarePoint g).symm_apply_apply x.point)
  right_inv y := CausalEvent.ext ((poincarePoint g).apply_symm_apply y.point)
  map_rel_iff' := poincare_precedes_iff g _ _


/-- Actual image configurations retain the same countable locally finite causal structure. -/
noncomputable instance imageCausalSet (g : PoincareGroup) (ω : Sample) :
    Pregeometry.CausalSet (CausalEvent (poincarePoint g '' retainedLocations ω)) := by
  let e := poincareOrderIso g (retainedLocations ω)
  letI : Countable (CausalEvent (poincarePoint g '' retainedLocations ω)) :=
    e.symm.injective.countable
  exact { (inferInstance : PartialOrder (CausalEvent (poincarePoint g '' retainedLocations ω))),
    LocallyFiniteOrder.ofOrderIsoClass e.symm with countable := inferInstance }

theorem causalVolume_poincare (g : PoincareGroup) (ω : Sample)
    (x y : CausalEvent (retainedLocations ω)) :
    Pregeometry.causalVolume (poincareOrderIso g _ x) (poincareOrderIso g _ y) =
      Pregeometry.causalVolume x y := by
  have h := Set.ncard_image_of_injective (Set.Icc x y)
    (poincareOrderIso g (retainedLocations ω)).injective
  rw [OrderIso.image_Icc] at h
  simpa only [Pregeometry.causalVolume, Pregeometry.causalInterval,
    ← Finset.coe_Icc, Set.ncard_coe_finset] using h

/-- The geometric diamond itself is transported, rather than a fixed box being invariant. -/
theorem diamond_poincare_image (g : PoincareGroup) (x y : Spacetime) :
    poincarePoint g '' diamond x y = diamond (poincarePoint g x) (poincarePoint g y) := by
  ext z
  constructor
  · rintro ⟨w, hw, rfl⟩
    exact ⟨poincare_precedes g hw.1, poincare_precedes g hw.2⟩
  · intro hz
    refine ⟨(poincarePoint g).symm z, ⟨?_, ?_⟩, (poincarePoint g).apply_symm_apply z⟩
    · apply (poincare_precedes_iff g _ _).mp
      simpa only [Homeomorph.apply_symm_apply] using hz.1
    · apply (poincare_precedes_iff g _ _).mp
      simpa only [Homeomorph.apply_symm_apply] using hz.2

theorem diamond_volume_poincare (g : PoincareGroup) (x y : Spacetime) :
    volume (diamond (poincarePoint g x) (poincarePoint g y)) = volume (diamond x y) := by
  rw [← diamond_poincare_image]
  exact window_image_volume _ (poincarePoint_measurePreserving g) _
    (diamond_closed x y).measurableSet

/-- Deterministic Poincare changes of the two fixed endpoints preserve the expectation. -/
theorem expected_fixed_diamond_poincare (ρ : ℝ≥0) (g : PoincareGroup) (x y : Spacetime) :
    (∫ ω, (distinctCount (diamond (poincarePoint g x) (poincarePoint g y)) ω : ℝ)
      ∂samplingLaw ρ) = ∫ ω, (distinctCount (diamond x y) ω : ℝ) ∂samplingLaw ρ := by
  rw [expected_fixed_diamond_count, expected_fixed_diamond_count, measureReal_def,
    measureReal_def, diamond_volume_poincare]

/-- Concrete events on the time axis. -/
def timeEvent (t : ℝ) : Spacetime := WithLp.toLp 2 ![t, 0, 0, 0]

theorem timeEvent_precedes (s t : ℝ) : Precedes (timeEvent s) (timeEvent t) ↔ s ≤ t := by
  constructor
  · exact fun h => h.1
  · intro h
    refine ⟨h, ?_⟩
    simp only [lorentzInner_apply, timeEvent, WithLp.ofLp_toLp, Pi.sub_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_three,
      Matrix.head_cons, Matrix.tail_cons]
    nlinarith [sq_nonneg (t - s)]

theorem norm_timeEvent (t : ℝ) : ‖timeEvent t‖ = |t| := by
  have h : ‖timeEvent t‖ ^ 2 = t ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [timeEvent, Fin.sum_univ_four, Real.norm_eq_abs, sq_abs]
  nlinarith [sq_abs t, norm_nonneg (timeEvent t), abs_nonneg t]

/-- Three distinct time-ordered placements genuinely belong to the first shell. -/
noncomputable def chainPoint (i : Fin 3) : shell 0 :=
  ⟨timeEvent ((i : ℝ) / 4), by
    simp only [shell, Set.mem_setOf_eq, Nat.cast_zero, zero_add]
    rw [norm_timeEvent, abs_of_nonneg (by positivity)]
    have hi : (i : ℝ) < 3 := by exact_mod_cast i.isLt
    constructor <;> linarith [show 0 ≤ (i : ℝ) by positivity]⟩

noncomputable def chainSample : Sample := fun n =>
  if h : n = 0 then h ▸ (3, fun i => chainPoint ⟨i % 3, Nat.mod_lt _ (by decide)⟩)
  else (0, fun _ => shellPoint n)

theorem chainPoint_injective : Function.Injective (fun i : Fin 3 => (chainPoint i).val) := by
  intro i j h
  have ht := congrArg (fun x : Spacetime => x 0) h
  change (i : ℝ) / 4 = (j : ℝ) / 4 at ht
  apply Fin.ext
  exact_mod_cast (show (i : ℝ) = (j : ℝ) by linarith)

theorem chainSample_locations : retainedLocations chainSample =
    Set.range (fun i : Fin 3 => (chainPoint i).val) := by
  ext x
  constructor
  · rintro ⟨⟨n, i⟩, rfl⟩
    have hn : n = 0 := by
      by_contra hn
      have hi := i.isLt
      simp [chainSample, hn] at hi
    subst n
    exact ⟨⟨i % 3, Nat.mod_lt _ (by decide)⟩, by simp [chainSample]⟩
  · rintro ⟨i, rfl⟩
    refine ⟨⟨0, ⟨i, by simp [chainSample]⟩⟩, ?_⟩
    simp [chainSample, Nat.mod_eq_of_lt i.isLt]

noncomputable def chainEvent (i : Fin 3) : CausalEvent (retainedLocations chainSample) :=
  ⟨(chainPoint i).val, by rw [chainSample_locations]; exact ⟨i, rfl⟩⟩

/-- The explicit causal interval contains three different retained points. -/
theorem chain_interval_three : Pregeometry.causalVolume (chainEvent 0) (chainEvent 2) = 3 := by
  rw [causalVolume_eq_distinctCount, distinctCount]
  simp only [chainEvent, chainPoint]
  rw [chainSample_locations]
  have hs : Set.range (fun i : Fin 3 => (chainPoint i).val) ⊆
      diamond (timeEvent (((0 : Fin 3) : ℝ) / 4))
        (timeEvent (((2 : Fin 3) : ℝ) / 4)) := by
    rintro x ⟨i, rfl⟩
    simp only [chainPoint, diamond, Set.mem_setOf_eq, timeEvent_precedes]
    have ht : (((2 : Fin 3) : ℕ) : ℝ) = 2 := by norm_num
    rw [ht]
    norm_num only [Fin.val_zero, Nat.cast_zero]
    have hi : (i : ℝ) ≤ 2 := by exact_mod_cast (show i.val ≤ 2 by omega)
    constructor <;> linarith [show 0 ≤ (i : ℝ) by positivity]
  rw [Set.inter_eq_left.mpr hs, Set.ncard_range_of_injective chainPoint_injective]
  simp

/-- A translated nontrivial rational boost preserves this actual three-event interval. -/
theorem boosted_chain_interval :
    let g : PoincareGroup := (![2, 0, 0, 0], PoincareFourierAction.rationalBoost)
    poincarePoint g 0 ≠ 0 ∧
      Pregeometry.causalVolume (poincareOrderIso g _ (chainEvent 0))
        (poincareOrderIso g _ (chainEvent 2)) = 3 := by
  intro g
  refine ⟨?_, ?_⟩
  · intro h
    have ht := congrArg (fun x : Spacetime => x 0) h
    rw [poincarePoint_apply] at ht
    norm_num [g, lorentzEuclidean_apply] at ht
  · rw [causalVolume_poincare, chain_interval_three]

/-- A timelike diamond contains the actual volume-one cube, not only a finite example. -/
theorem unitCube_subset_diamond : PoissonMinkowskiCovariance.unitCube ⊆
    diamond (timeEvent (-2)) (timeEvent 3) := by
  rintro z ⟨u, hu, rfl⟩
  change WithLp.toLp 2 u ∈ diamond (timeEvent (-2)) (timeEvent 3)
  have h0 := hu.1 (0 : Fin 4)
  have h1 := hu.1 (1 : Fin 4)
  have h2 := hu.1 (2 : Fin 4)
  have h3 := hu.1 (3 : Fin 4)
  have k0 := hu.2 (0 : Fin 4)
  have k1 := hu.2 (1 : Fin 4)
  have k2 := hu.2 (2 : Fin 4)
  have k3 := hu.2 (3 : Fin 4)
  change 0 ≤ u 0 at h0
  change 0 ≤ u 1 at h1
  change 0 ≤ u 2 at h2
  change 0 ≤ u 3 at h3
  change u 0 ≤ 1 at k0
  change u 1 ≤ 1 at k1
  change u 2 ≤ 1 at k2
  change u 3 ≤ 1 at k3
  have s1 : u 1 ^ 2 ≤ 1 := by nlinarith [mul_nonneg h1 (sub_nonneg.mpr k1)]
  have s2 : u 2 ^ 2 ≤ 1 := by nlinarith [mul_nonneg h2 (sub_nonneg.mpr k2)]
  have s3 : u 3 ^ 2 ≤ 1 := by nlinarith [mul_nonneg h3 (sub_nonneg.mpr k3)]
  simp only [diamond, Set.mem_setOf_eq, Precedes, MinkowskiPrecedes, lorentzInner_apply,
    timeEvent, WithLp.ofLp_toLp, Pi.sub_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_three,
    Matrix.head_cons, Matrix.tail_cons]
  constructor <;> constructor <;> nlinarith [sq_nonneg (u 0)]

theorem positive_diamond_volume :
    0 < volume (diamond (timeEvent (-2)) (timeEvent 3)) ∧
      volume (diamond (timeEvent (-2)) (timeEvent 3)) < ∞ := by
  constructor
  · have h := measure_mono (μ := (volume : Measure Spacetime)) unitCube_subset_diamond
    rw [PoissonMinkowskiCovariance.unitCube_volume] at h
    exact lt_of_lt_of_le (by norm_num) h
  · exact (diamond_compact _ _).measure_lt_top

/-- Positive density gives positive expectation in a diamond of positive four-volume. -/
theorem positive_fixed_diamond_expectation (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ∫ ω, (distinctCount (diamond (timeEvent (-2)) (timeEvent 3)) ω : ℝ)
      ∂samplingLaw ρ := by
  rw [expected_fixed_diamond_count, measureReal_def]
  exact mul_pos (by exact_mod_cast hρ)
    (ENNReal.toReal_pos positive_diamond_volume.1.ne' positive_diamond_volume.2.ne)

/-- Positive density gives positive probability of exactly three distinct events in
this fixed positive-volume diamond. -/
theorem fixed_diamond_three_pos (ρ : ℝ≥0) (hρ : 0 < ρ) :
    0 < ((samplingLaw ρ).map (fun ω =>
      (distinctCount (diamond (timeEvent (-2)) (timeEvent 3)) ω : ℝ))).real {3} := by
  rw [distinctCount_law ρ _ (diamond_closed _ _).measurableSet (diamond_bounded _ _)]
  rw [measureReal_def, Measure.map_apply (measurable_of_countable _)
    (measurableSet_singleton 3)]
  have he : (fun n : ℕ => (n : ℝ)) ⁻¹' ({3} : Set ℝ) = {3} := by
    ext n
    simp only [Set.mem_preimage, Set.mem_singleton_iff]
    norm_cast
  rw [he]
  exact poissonMeasure_real_singleton_pos 3 (mul_pos hρ
    (ENNReal.toNNReal_pos positive_diamond_volume.1.ne' positive_diamond_volume.2.ne))

/-- A genuinely null displacement remains future causal under the nontrivial boost. -/
theorem lightlike_boost_control :
    let x : Spacetime := WithLp.toLp 2 ![1, 1, 0, 0]
    Precedes 0 x ∧ lorentzInner (WithLp.ofLp x) (WithLp.ofLp x) = 0 ∧
      Precedes (poincarePoint (0, rationalBoost) 0) (poincarePoint (0, rationalBoost) x) := by
  dsimp only
  have h : Precedes (0 : Spacetime) (WithLp.toLp 2 ![1, 1, 0, 0]) := by
    norm_num [Precedes, MinkowskiPrecedes, lorentzInner_apply, Matrix.cons_val_two,
      Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons]
  refine ⟨h, ?_, poincare_precedes _ h⟩
  norm_num [lorentzInner_apply, Matrix.cons_val_two, Matrix.cons_val_three,
    Matrix.head_cons, Matrix.tail_cons]

/-- A null-volume fixed self-diamond is a singleton, by earned antisymmetry. -/
theorem diamond_self (x : Spacetime) : diamond x x = {x} := by
  ext z
  constructor
  · exact fun h => precedes_antisymm h.2 h.1
  · rintro rfl
    exact ⟨minkowskiPrecedes_refl _, minkowskiPrecedes_refl _⟩

theorem fixed_self_expectation_zero (ρ : ℝ≥0) (x : Spacetime) :
    (∫ ω, (distinctCount (diamond x x) ω : ℝ) ∂samplingLaw ρ) = 0 := by
  rw [expected_fixed_diamond_count, diamond_self, measureReal_def, measure_singleton]
  simp

/-- By contrast, a selected retained endpoint is in its own interval. This is a
pointwise cardinality statement, not an expectation over randomly selected endpoints. -/
theorem sampled_self_interval_one (ω : Sample) (x : CausalEvent (retainedLocations ω)) :
    Pregeometry.causalVolume x x = 1 := by
  simp [Pregeometry.causalVolume, Pregeometry.causalInterval]

/-- Simultaneous distinct spatial endpoints have an empty causal diamond. -/
theorem spacelike_diamond_empty :
    diamond (0 : Spacetime) (WithLp.toLp 2 ![0, 1, 0, 0]) = ∅ := by
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro z hz
  have h := minkowskiPrecedes_trans hz.1 hz.2
  have hq := h.2
  norm_num [lorentzInner_apply, Matrix.cons_val_two, Matrix.cons_val_three,
    Matrix.head_cons, Matrix.tail_cons] at hq

/-- Zero density empties the actual causal carrier almost surely. -/
theorem zero_density_empty_causal_set :
    ∀ᵐ ω ∂samplingLaw 0, IsEmpty (CausalEvent (retainedLocations ω)) :=
  zero_density_retainedLocations.mono fun ω hω => ⟨fun x => by
    have hx := x.mem
    simp only [hω, Set.mem_empty_iff_false] at hx⟩

noncomputable def duplicateEvent : CausalEvent (retainedLocations duplicateSample) :=
  ⟨(shellPoint 0).val, by rw [duplicate_retainedLocations]; rfl⟩

/-- Two equal retained inputs give one causal event but mass two. The distinction is real. -/
theorem duplicate_interval_distinction :
    Pregeometry.causalVolume duplicateEvent duplicateEvent = 1 ∧
      sampleMeasure duplicateSample (diamond duplicateEvent.point duplicateEvent.point) = 2 := by
  refine ⟨sampled_self_interval_one _ _, ?_⟩
  rw [diamond_self]
  exact duplicateSample_mass_two

/-- Infinite carriers are permitted by the actual CausalSet interface. All intervals remain
finite; no almost-sure infinite-total-count theorem is asserted. -/
theorem infinite_causal_carrier : Infinite (CausalEvent (retainedLocations onePerShell)) := by
  letI : Infinite (retainedLocations onePerShell) := onePerShell_locations_infinite.to_subtype
  exact Infinite.of_injective (fun x : retainedLocations onePerShell =>
    (⟨x.val, x.property⟩ : CausalEvent (retainedLocations onePerShell)))
    (fun x y h => Subtype.ext (congrArg CausalEvent.point h))

assert_pure_kernel precedes_antisymm
assert_pure_kernel diamond_compact
assert_pure_kernel retainedCausalSet
assert_pure_kernel causalVolume_eq_mass
assert_pure_kernel fixed_diamond_integrable
assert_pure_kernel expected_fixed_diamond_count
assert_pure_kernel restricted_isOrthochronous
assert_pure_kernel poincareOrderIso
assert_pure_kernel imageCausalSet
assert_pure_kernel causalVolume_poincare
assert_pure_kernel expected_fixed_diamond_poincare
assert_pure_kernel chain_interval_three
assert_pure_kernel boosted_chain_interval
assert_pure_kernel positive_fixed_diamond_expectation
assert_pure_kernel fixed_diamond_three_pos
assert_pure_kernel lightlike_boost_control
assert_pure_kernel fixed_self_expectation_zero
assert_pure_kernel sampled_self_interval_one
assert_pure_kernel spacelike_diamond_empty
assert_pure_kernel zero_density_empty_causal_set
assert_pure_kernel duplicate_interval_distinction
assert_pure_kernel infinite_causal_carrier

#print axioms retainedCausalSet
#print axioms expected_fixed_diamond_count
#print axioms poincareOrderIso
#print axioms boosted_chain_interval
#print axioms duplicate_interval_distinction

end PhysProof.PoissonMinkowskiCausalSet

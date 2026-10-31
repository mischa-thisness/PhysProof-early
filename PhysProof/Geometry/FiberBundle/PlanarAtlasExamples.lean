/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.PathReparameterization

/-!
# Inhabited multi-chart transport with quaternion coefficients

A family of smooth frames supplies a convenient class of examples for the
local atlas theorem. The theorem itself does not require this global presentation.
Two overlapping half-planes cover a parabola but neither contains the whole path.
-/
set_option autoImplicit false
noncomputable section
open Set
namespace PhysProof.UnitaryBundleLift
variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

namespace SmoothUnitaryFrame
/-- Left multiplication by a unitary frame is an equivalence of fibre coordinates. -/
def coordinates (u : SmoothUnitaryFrame 𝔸) (x : ℝ × ℝ) : unitary 𝔸 ≃ unitary 𝔸 where
  toFun := fun z => ⟨u.val x, u.mem_unitary x⟩ * z
  invFun := fun z => (⟨u.val x, u.mem_unitary x⟩ : unitary 𝔸)⁻¹ * z
  left_inv := fun z => by simp [← mul_assoc]
  right_inv := fun z => by simp [← mul_assoc]

/-- A constant identity frame. -/
def identity : SmoothUnitaryFrame 𝔸 where
  val := fun _ => 1
  mem_unitary := fun _ => (unitary 𝔸).one_mem
  smooth := contDiff_const
end SmoothUnitaryFrame

namespace PlanarTransportAtlas
/-- An inhabited family of atlases, useful for concrete regressions. -/
def ofFrames {ι : Type*} (P : SmoothPlanarConnection 𝔸)
    (u : ι → SmoothUnitaryFrame 𝔸) (U : ι → Set (ℝ × ℝ)) (hU : ∀ i, IsOpen (U i)) :
    PlanarTransportAtlas 𝔸 (fun _ => unitary 𝔸) ι where
  connection := fun i => ((u i).gauge P).onDomain (U i) (hU i)
  coord := fun i x => (u i).coordinates x
  change := fun i j => {
    val := ((u j).comp (u i).inv).val
    smooth := ((u j).comp (u i).inv).smooth.contDiffOn
    mem_unitary := fun x _ => ((u j).comp (u i).inv).mem_unitary x
    law := fun x _ v => by
      change ((u j).gauge P).baseForm x v = _
      have hid : ((u j).gauge ((u i).inv.gauge ((u i).gauge P))).baseForm x v =
          ((u j).gauge P).baseForm x v := by
        simp only [SmoothUnitaryFrame.gauge_baseForm, SmoothUnitaryFrame.gaugeForm_apply,
          (u i).gauge_inv_baseForm P]
      rw [← hid, ← SmoothUnitaryFrame.gauge_comp_baseForm,
        SmoothUnitaryFrame.gauge_baseForm, SmoothUnitaryFrame.gaugeForm_apply]
      rfl }
  coord_change := fun i j x _ z => by
    change (u j).val x * (z : 𝔸) =
      ((u j).val x * star ((u i).val x)) * ((u i).val x * (z : 𝔸))
    rw [mul_assoc, ← mul_assoc (star _) _, Unitary.star_mul_self_of_mem ((u i).mem_unitary x),
      one_mul]
end PlanarTransportAtlas

namespace PlanarAtlasExamples
/-- Lower and upper open half-planes overlap around y=1/2. -/
def domain : Bool → Set (ℝ × ℝ)
  | false => {x | x.2 < 3 / 4}
  | true => {x | 1 / 4 < x.2}

theorem domain_open (i : Bool) : IsOpen (domain i) := by
  cases i
  · exact isOpen_lt continuous_snd continuous_const
  · exact isOpen_lt continuous_const continuous_snd

/-- The upper chart rotates nontrivially; the lower chart uses the identity frame. -/
def frames : Bool → SmoothUnitaryFrame (Quaternion ℝ)
  | false => .identity
  | true => .rotating

def atlas : PlanarTransportAtlas (Quaternion ℝ) (fun _ => unitary (Quaternion ℝ)) Bool :=
  .ofFrames SmoothPlanarConnection.linear frames domain domain_open

def path : IntervalPath 0 1 := .ofC1Path (C1PathOn.parabola 1)

/-- The cover hypothesis is checked, rather than postulated. -/
theorem covers : atlas.Covers path := by
  intro t ht
  by_cases h : t < 3 / 4
  · exact ⟨false, h⟩
  · exact ⟨true, by change 1 / 4 < t; linarith⟩

/-- Both charts are necessary: each misses an endpoint of this path. -/
theorem no_single_chart (i : Bool) : ¬ (atlas.connection i).Contains path := by
  intro h
  cases i
  · have := h (show (1 : ℝ) ∈ Icc 0 1 by norm_num)
    norm_num [atlas, PlanarTransportAtlas.ofFrames, SmoothPlanarConnection.onDomain,
      path, IntervalPath.ofC1Path, C1PathOn.parabola, domain] at this
  · have := h (show (0 : ℝ) ∈ Icc 0 1 by norm_num)
    norm_num [atlas, PlanarTransportAtlas.ofFrames, SmoothPlanarConnection.onDomain,
      path, IntervalPath.ofC1Path, C1PathOn.parabola, domain] at this

/-- A concrete noncommutative, genuinely multi-chart instance of global existence
and uniqueness, with all geometric input provided above. -/
theorem unique_lift (z : unitary (Quaternion ℝ)) :
    ∃! f : (t : Icc (0 : ℝ) 1) → unitary (Quaternion ℝ),
      atlas.IsHorizontal path f ∧ f ⟨0, by norm_num⟩ = z :=
  atlas.existsUnique_horizontal path (by norm_num) covers z

example : Nonempty (atlas.Itinerary path 0 1) := atlas.exists_itinerary path (by norm_num) covers

/-- Reversing quaternion frame order changes the result; the multiplication order
used by transition covariance is mathematically observable. -/
theorem wrong_order : quatI * quatJ ≠ quatJ * quatI :=
  fun h => quatI_not_commute_quatJ ((commute_iff_eq _ _).mpr h)

/-- An explicit itinerary can switch anywhere in the overlap. -/
def itinerary (c : ℝ) (hc : 1 / 4 < c) (hc' : c < 3 / 4) : atlas.Itinerary path 0 1 :=
  .cons {
    lower := le_rfl
    upper := by linarith
    ordered := by linarith
    chart := false
    contains := by intro t ht; change t < 3 / 4; linarith [ht.2] }
  (.cons {
    lower := by linarith
    upper := le_rfl
    ordered := by linarith
    chart := true
    contains := by intro t ht; change 1 / 4 < t; linarith [ht.1] }
    (.nil _))

/-- Two different cut times really instantiate the independence theorem. -/
example (z : unitary (Quaternion ℝ)) :
    (itinerary (1 / 3) (by norm_num) (by norm_num)).eval z =
      (itinerary (2 / 3) (by norm_num) (by norm_num)).eval z :=
  atlas.transport_independent path _ _ z

/-- Reversibility is inhabited by the two-chart noncommutative example;
the return operation recovers every possible starting quaternion fibre value. -/
example : Function.Bijective (itinerary (1 / 2) (by norm_num) (by norm_num)).eval :=
  atlas.itinerary_bijective path _

/-- A genuine return itinerary exists and undoes the two-chart outward map,
with a new subdivision supplied by compactness of the reversed cover. -/
theorem return_journey (z : unitary (Quaternion ℝ)) :
    ∃ r : atlas.Itinerary path.reverse 0 1,
      r.eval ((itinerary (1 / 2) (by norm_num) (by norm_num)).eval z) = z := by
  let q := itinerary (1 / 2) (by norm_num) (by norm_num)
  obtain ⟨r⟩ := atlas.exists_itinerary path.reverse (by norm_num)
    (PlanarTransportAtlas.Covers.reverse atlas path covers)
  refine ⟨r, ?_⟩
  have h := eq_of_heq (atlas.gluedLift_reverse_final path q r z)
  have hstart : PlanarTransportAtlas.reverseLift (F := fun _ => unitary (Quaternion ℝ))
      path (atlas.gluedLift path q z)
      ⟨0, le_rfl, r.ordered⟩ = q.eval z := by
    exact (eq_of_heq (PlanarTransportAtlas.reverseLift_initial path r.ordered _)).trans
      (atlas.gluedLift_final path q z)
  rw [hstart, atlas.gluedLift_final] at h
  exact h

example : ∃ r : atlas.Itinerary path.reverse 0 1,
    r.eval ((itinerary (1 / 2) (by norm_num) (by norm_num)).eval 1) = 1 :=
  return_journey 1

/-- A nonlinear clock with zero speed at the interior time zero. -/
def cubicClock : IntervalClock (-1) 1 0 1 where
  time := fun t => (t ^ 3 + 1) / 2
  speed := fun t => 3 * t ^ 2 / 2
  maps := by
    intro t ht
    have hmono : Monotone (fun t : ℝ => t ^ 3) :=
      (show Odd 3 by decide).strictMono_pow.monotone
    have hlo := hmono ht.1
    have hhi := hmono ht.2
    constructor <;> norm_num at hlo hhi ⊢ <;> linarith
  deriv := fun t _ => by
    convert (((hasDerivWithinAt_id t (Icc (-1) 1)).pow 3).add_const 1).div_const 2 using 1 <;> try rfl
    norm_num
  cont_speed := by fun_prop

theorem cubicClock_monotone : MonotoneOn cubicClock.time (Icc (-1) 1) := by
  intro s _ t _ hst
  have h := (show Odd 3 by decide).strictMono_pow.monotone hst
  dsimp [cubicClock]
  linarith

example : cubicClock.speed 0 = 0 := by norm_num [cubicClock]
example : cubicClock.time 0 = 1 / 2 := by norm_num [cubicClock]

/-- Omitting the speed factor gives the wrong velocity at an interior point. -/
theorem clock_speed_matters :
    (path.reparam cubicClock).vel 0 ≠ path.vel (cubicClock.time 0) := by
  norm_num [IntervalPath.reparam, cubicClock, path, IntervalPath.ofC1Path, C1PathOn.parabola]

/-- An independently constructed itinerary under the nonlinear clock gives
the same endpoint map for every initial quaternion value. -/
theorem nonlinear_clock_journey (z : unitary (Quaternion ℝ)) :
    ∃ r : atlas.Itinerary (path.reparam cubicClock) (-1) 1,
      r.eval z = (itinerary (1 / 2) (by norm_num) (by norm_num)).eval z := by
  obtain ⟨r⟩ := atlas.exists_itinerary (path.reparam cubicClock) (by norm_num)
    (PlanarTransportAtlas.Covers.reparam atlas path cubicClock covers)
  exact ⟨r, eq_of_heq (atlas.itinerary_reparam path cubicClock cubicClock_monotone
    (by norm_num [cubicClock]) (by norm_num [cubicClock])
    (itinerary (1 / 2) (by norm_num) (by norm_num)) r z z (HEq.rfl))⟩

example : ∃ r : atlas.Itinerary (path.reparam cubicClock) (-1) 1,
    r.eval 1 = (itinerary (1 / 2) (by norm_num) (by norm_num)).eval 1 :=
  nonlinear_clock_journey 1

/-- A polynomial clock traverses the original interval outward, backward,
then outward again, staying within the original interval throughout. -/
def backtrackingClock : IntervalClock 0 1 0 1 where
  time := fun t => t * (4 * t - 3) ^ 2
  speed := fun t => 48 * t ^ 2 - 48 * t + 9
  maps := by
    intro t ht
    refine ⟨mul_nonneg ht.1 (sq_nonneg _), ?_⟩
    have h := mul_nonneg (sub_nonneg.mpr ht.2) (sq_nonneg (4 * t - 1))
    nlinarith
  deriv := fun t _ => by
    convert (hasDerivWithinAt_id t (Icc 0 1)).mul
      ((((hasDerivWithinAt_id t (Icc 0 1)).const_mul 4).sub_const 3).pow 2) using 1 <;> try rfl
    simp only [Pi.pow_apply, id_eq]
    ring
  cont_speed := by fun_prop

example : backtrackingClock.time (1 / 4) = 1 := by norm_num [backtrackingClock]
example : backtrackingClock.time (3 / 4) = 0 := by norm_num [backtrackingClock]
example : backtrackingClock.speed (1 / 2) = -3 := by norm_num [backtrackingClock]

/-- This regression cannot be discharged by the monotone-clock theorem. -/
theorem backtrackingClock_not_monotone :
    ¬ MonotoneOn backtrackingClock.time (Icc 0 1) := by
  intro h
  have hh := h (show (1 / 4 : ℝ) ∈ Icc 0 1 by norm_num)
    (show (3 / 4 : ℝ) ∈ Icc 0 1 by norm_num) (by norm_num)
  norm_num [backtrackingClock] at hh

/-- Actual backtracking along this path preserves its endpoint map, even
with a freshly chosen chart subdivision in the noncommutative model. -/
theorem backtracking_journey (z : unitary (Quaternion ℝ)) :
    ∃ r : atlas.Itinerary (path.reparam backtrackingClock) 0 1,
      r.eval z = (itinerary (1 / 2) (by norm_num) (by norm_num)).eval z := by
  obtain ⟨r⟩ := atlas.exists_itinerary (path.reparam backtrackingClock) (by norm_num)
    (PlanarTransportAtlas.Covers.reparam atlas path backtrackingClock covers)
  exact ⟨r, eq_of_heq (atlas.itinerary_clock path backtrackingClock
    (by norm_num [backtrackingClock]) (by norm_num [backtrackingClock])
    (itinerary (1 / 2) (by norm_num) (by norm_num)) r z z (HEq.rfl))⟩

example : ∃ r : atlas.Itinerary (path.reparam backtrackingClock) 0 1,
    r.eval 1 = (itinerary (1 / 2) (by norm_num) (by norm_num)).eval 1 :=
  backtracking_journey 1

/-- On an actual overlap point the rotating frame has a nonzero derivative. -/
theorem overlap_derivative :
    fderiv ℝ SmoothUnitaryFrame.rotating.val (0, 1 / 2) (1, 0) = quatI := by
  have hd : HasDerivAt (fun t : ℝ => (t, (1 / 2 : ℝ))) (1, 0) 0 :=
    (hasDerivAt_id 0).prodMk (hasDerivAt_const 0 (1 / 2))
  have h := (SmoothUnitaryFrame.rotating.hasFDerivAt (0, 1 / 2)).comp_hasDerivAt
    (f := fun t : ℝ => (t, 1 / 2)) 0 hd
  have h' : HasDerivAt (fun t : ℝ => SmoothUnitaryFrame.rotating.val (t, 1 / 2)) quatI 0 := by
    convert ((Real.hasDerivAt_cos 0).smul_const (1 : Quaternion ℝ)).add
      ((Real.hasDerivAt_sin 0).smul_const quatI) using 1 <;> try rfl
    simp
  exact h.unique h'

/-- Dropping the derivative correction gives a wrong form inside the overlap. -/
theorem conjugation_alone_wrong :
    (atlas.connection true).form (0, 1 / 2) (1, 0) ≠
      SmoothUnitaryFrame.rotating.val (0, 1 / 2) *
        (atlas.connection false).form (0, 1 / 2) (1, 0) *
          star (SmoothUnitaryFrame.rotating.val (0, 1 / 2)) := by
  simp only [atlas, PlanarTransportAtlas.ofFrames, SmoothPlanarConnection.onDomain, frames,
    SmoothUnitaryFrame.gauge_baseForm, SmoothUnitaryFrame.gaugeForm_apply,
    overlap_derivative, SmoothUnitaryFrame.identity]
  simp only [one_mul, star_one, mul_one]
  simp only [SmoothPlanarConnection.baseForm_apply, SmoothPlanarConnection.linear,
    linearConnection, one_smul, zero_smul, add_zero, mul_zero,
    zero_sub, SmoothUnitaryFrame.rotating, Real.cos_zero, Real.sin_zero, star_one, mul_one]
  intro h
  have hi := congrArg (fun q : Quaternion ℝ => q.imI) h
  norm_num [quatI, Quaternion.imI_zero] at hi

example : (0, (1 / 2 : ℝ)) ∈ domain false ∩ domain true := by
  constructor <;> norm_num [domain]

assert_pure_kernel PlanarTransportAtlas.ofFrames
assert_pure_kernel covers
assert_pure_kernel no_single_chart
assert_pure_kernel unique_lift
assert_pure_kernel return_journey
assert_pure_kernel cubicClock
assert_pure_kernel clock_speed_matters
assert_pure_kernel nonlinear_clock_journey
assert_pure_kernel backtrackingClock
assert_pure_kernel backtrackingClock_not_monotone
assert_pure_kernel backtracking_journey
assert_pure_kernel wrong_order
assert_pure_kernel conjugation_alone_wrong
end PlanarAtlasExamples
end PhysProof.UnitaryBundleLift

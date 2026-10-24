/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectivity
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteBounds
import PhysProof.Physics.QFT.Constructive.HaarPointExpectation
import Mathlib.Logic.Function.DependsOn

/-!
# Gauge transformations and local observables on the actual finite torus

A site gauge acts on the existing SU(N) links at their actual endpoints.
The four factors of `plaqTuple` telescope, using the commuting far-corner
shifts, to conjugation at the plaquette base site. The genuine matrix trace,
normalized plaquette observable, and Wilson action are consequently invariant.

Locality is stated as Mathlib's `DependsOn` on the actual `plaqEdges`.
Two SU(2) plaquette observables on the side-four two-dimensional torus have
disjoint supports and disjoint touching-plaquette sets. Each takes both 1 and
-1 at explicit configurations. These controls are pointwise; no positive
singleton Haar mass, covariance, or probability-law invariance is asserted.
-/

set_option autoImplicit false

noncomputable section
namespace PhysProof.WilsonTorusGauge

open WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonActivatedConnectivity
open scoped BigOperators

variable {N d L : ℕ}

/-- Act on a forward link by the gauge at its source and the inverse gauge
at its actual periodic target. -/
def siteGauge (g : Site d L → GaugeGroup N) (U : ConfigSpace N (Edge d L)) :
    ConfigSpace N (Edge d L) :=
  fun e => g e.1 * U e * (g (shift e.1 e.2))⁻¹

@[simp] theorem siteGauge_one (U : ConfigSpace N (Edge d L)) : siteGauge 1 U = U := by
  funext e
  simp [siteGauge]

/-- Pointwise multiplication of site gauges composes their link actions. -/
theorem siteGauge_mul (g h : Site d L → GaugeGroup N) (U : ConfigSpace N (Edge d L)) :
    siteGauge (g * h) U = siteGauge g (siteGauge h U) := by
  funext e
  simp only [siteGauge, Pi.mul_apply, mul_inv_rev]
  group

@[simp] theorem siteGauge_inv (g : Site d L → GaugeGroup N)
    (U : ConfigSpace N (Edge d L)) : siteGauge g⁻¹ (siteGauge g U) = U := by
  rw [← siteGauge_mul, inv_mul_cancel, siteGauge_one]

/-- A fixed gauge acts continuously on the actual link configuration space. -/
theorem continuous_siteGauge (g : Site d L → GaugeGroup N) : Continuous (siteGauge g) := by
  apply continuous_pi
  intro e
  exact (continuous_const.mul (continuous_apply e)).mul continuous_const

/-- Each coordinate of a fixed gauge action is a measurable link projection
multiplied by two fixed group elements. -/
theorem measurable_siteGauge (g : Site d L → GaugeGroup N) : Measurable (siteGauge g) := by
  apply measurable_pi_lambda
  intro e
  exact (measurable_const.mul (measurable_pi_apply e)).mul measurable_const

/-- The genuine plaquette tuple telescopes at its shared vertices. No
distinct-edge or minimum-volume premise is needed. -/
theorem plaqHolonomy_siteGauge (g : Site d L → GaugeGroup N)
    (p : TorusPlaq d L) (U : ConfigSpace N (Edge d L)) :
    plaqHolonomy (siteGauge g U) (plaqTuple p) =
      g p.1 * plaqHolonomy U (plaqTuple p) * (g p.1)⁻¹ := by
  have hcorner : shift (shift p.1 p.2.1.1) p.2.1.2 =
      shift (shift p.1 p.2.1.2) p.2.1.1 := shiftBy_comm p.1 p.2.1.1 p.2.1.2 1 1
  change
    (g p.1 * U (p.1, p.2.1.1) * (g (shift p.1 p.2.1.1))⁻¹) *
      (g (shift p.1 p.2.1.1) * U (shift p.1 p.2.1.1, p.2.1.2) *
        (g (shift (shift p.1 p.2.1.1) p.2.1.2))⁻¹) *
      (g (shift p.1 p.2.1.2) * U (shift p.1 p.2.1.2, p.2.1.1) *
        (g (shift (shift p.1 p.2.1.2) p.2.1.1))⁻¹)⁻¹ *
      (g p.1 * U (p.1, p.2.1.2) * (g (shift p.1 p.2.1.2))⁻¹)⁻¹ =
    g p.1 * (U (p.1, p.2.1.1) * U (shift p.1 p.2.1.1, p.2.1.2) *
      (U (shift p.1 p.2.1.2, p.2.1.1))⁻¹ * (U (p.1, p.2.1.2))⁻¹) * (g p.1)⁻¹
  rw [hcorner]
  group

/-- Conjugation preserves the genuine matrix trace of SU(N), including rank zero. -/
theorem trace_gauge_conjugate (g h : GaugeGroup N) :
    ((g * h * g⁻¹ : GaugeGroup N) : Matrix (Fin N) (Fin N) ℂ).trace =
      (h : Matrix (Fin N) (Fin N) ℂ).trace := by
  have hcancel : ((g⁻¹ : GaugeGroup N) : Matrix (Fin N) (Fin N) ℂ) *
      (g : Matrix (Fin N) (Fin N) ℂ) = 1 := by
    change ((g⁻¹ * g : GaugeGroup N) : Matrix (Fin N) (Fin N) ℂ) = 1
    simp
  simp only [Submonoid.coe_mul]
  rw [Matrix.trace_mul_cycle, hcancel, Matrix.one_mul]

/-- The normalized real plaquette trace is invariant under the actual site gauge. -/
theorem plaqObservable_siteGauge (g : Site d L → GaugeGroup N)
    (p : TorusPlaq d L) (U : ConfigSpace N (Edge d L)) :
    plaqObservable (plaqTuple p) (siteGauge g U) = plaqObservable (plaqTuple p) U := by
  unfold plaqObservable
  rw [plaqHolonomy_siteGauge, trace_gauge_conjugate]

/-- Every genuine plaquette action contribution is gauge invariant. -/
theorem plaqAction_siteGauge (g : Site d L → GaugeGroup N)
    (p : TorusPlaq d L) (U : ConfigSpace N (Edge d L)) :
    plaqAction (plaqTuple p) (siteGauge g U) = plaqAction (plaqTuple p) U := by
  unfold plaqAction
  rw [plaqObservable_siteGauge]

/-- The Wilson action summed over all actual torus plaquettes is gauge invariant. -/
theorem wilsonGibbsAction_siteGauge [NeZero L] (g : Site d L → GaugeGroup N)
    (U : ConfigSpace N (Edge d L)) :
    wilsonGibbsAction (torusPlaquettes d L) (siteGauge g U) =
      wilsonGibbsAction (torusPlaquettes d L) U := by
  unfold wilsonGibbsAction
  apply Finset.sum_congr rfl
  intro t ht
  obtain ⟨p, rfl⟩ := (mem_torusPlaquettes t).mp ht
  exact plaqAction_siteGauge g p U

/-- Holonomy reads only the actual, possibly repeated, links of the plaquette. -/
theorem plaqHolonomy_dependsOn (p : TorusPlaq d L) :
    DependsOn (fun U : ConfigSpace N (Edge d L) => plaqHolonomy U (plaqTuple p))
      (plaqEdges p : Set (Edge d L)) := by
  intro U V h
  change plaqHolonomy U (plaqTuple p) = plaqHolonomy V (plaqTuple p)
  have ht (i : Fin 4) : U (plaqTuple p i).1 = V (plaqTuple p i).1 := by
    apply h
    change (plaqTuple p i).1 ∈ plaqEdges p
    rw [plaqEdges_eq_image]
    exact Finset.mem_image.mpr ⟨i, Finset.mem_univ i, rfl⟩
  unfold plaqHolonomy edgeFactor
  rw [ht 0, ht 1, ht 2, ht 3]

/-- The normalized real trace depends on the actual plaquette support. -/
theorem plaqObservable_dependsOn (p : TorusPlaq d L) :
    DependsOn (plaqObservable (N := N) (plaqTuple p))
      (plaqEdges p : Set (Edge d L)) := by
  intro U V h
  have hh : plaqHolonomy U (plaqTuple p) = plaqHolonomy V (plaqTuple p) :=
    plaqHolonomy_dependsOn p h
  unfold plaqObservable
  rw [hh]

/-- The Wilson action contribution has the same actual finite support. -/
theorem plaqAction_dependsOn (p : TorusPlaq d L) :
    DependsOn (plaqAction (N := N) (plaqTuple p))
      (plaqEdges p : Set (Edge d L)) := by
  intro U V h
  unfold plaqAction
  rw [plaqObservable_dependsOn p h]

/-! ## Actual separated, nonconstant SU(2) observables -/

/-- The origin square of the side-four two-dimensional torus. -/
def originSquare : TorusPlaq 2 4 := (![0, 0], ⟨(0, 1), by decide⟩)

/-- A displaced square whose touching set is disjoint from the origin square's. -/
def displacedSquare : TorusPlaq 2 4 := (![2, 1], ⟨(0, 1), by decide⟩)

/-- The kernel checks by definitional reduction of the finite decision procedure that each
explicitly specified square has four distinct stored edges. -/
theorem square_supports_card : (plaqEdges originSquare).card = 4 ∧
    (plaqEdges displacedSquare).card = 4 := by decide

/-- The kernel checks by definitional reduction of the finite decision procedure that these
two explicit plaquette supports share no stored edge. -/
theorem square_supports_disjoint :
    Disjoint (plaqEdges originSquare) (plaqEdges displacedSquare) := by decide

theorem square_touching_card : (touching (plaqEdges originSquare)).card = 5 ∧
    (touching (plaqEdges displacedSquare)).card = 5 := by decide

/-- The full plaquette supports, not merely chosen links, have no common touching plaquette. -/
theorem square_touching_disjoint :
    Disjoint (touching (plaqEdges originSquare)) (touching (plaqEdges displacedSquare)) := by
  decide

/-- The actual normalized SU(2) trace of the origin square. -/
def originObservable : ConfigSpace 2 (Edge 2 4) → ℝ :=
  plaqObservable (plaqTuple originSquare)

/-- The actual normalized SU(2) trace of the displaced square. -/
def displacedObservable : ConfigSpace 2 (Edge 2 4) → ℝ :=
  plaqObservable (plaqTuple displacedSquare)

theorem continuous_originObservable : Continuous originObservable := continuous_plaqObservable _
theorem continuous_displacedObservable : Continuous displacedObservable :=
  continuous_plaqObservable _

theorem abs_originObservable_le_one (U : ConfigSpace 2 (Edge 2 4)) :
    |originObservable U| ≤ 1 := abs_plaqObservable_le_one_general _ U

theorem abs_displacedObservable_le_one (U : ConfigSpace 2 (Edge 2 4)) :
    |displacedObservable U| ≤ 1 := abs_plaqObservable_le_one_general _ U

theorem originObservable_dependsOn :
    DependsOn originObservable (plaqEdges originSquare : Set (Edge 2 4)) :=
  plaqObservable_dependsOn _

theorem displacedObservable_dependsOn :
    DependsOn displacedObservable (plaqEdges displacedSquare : Set (Edge 2 4)) :=
  plaqObservable_dependsOn _

theorem originObservable_one : originObservable 1 = 1 := plaqObservable_one (by decide) _
theorem displacedObservable_one : displacedObservable 1 = 1 := plaqObservable_one (by decide) _

/-- Flipping the first actual link changes the origin trace from 1 to -1. -/
theorem originObservable_centerFlip :
    originObservable (centerFlip (originSquare.1, (0 : Fin 2))) = -1 := by
  unfold originObservable
  have h := plaqObservable_centerFlip_mul (originSquare.1, (0 : Fin 2))
    (plaqTuple originSquare) rfl (by decide) (by decide) (by decide)
    (1 : ConfigSpace 2 (Edge 2 4))
  simpa only [mul_one, plaqObservable_one (N := 2) (by decide)] using h

/-- The displaced observable also attains -1 at an explicit configuration. -/
theorem displacedObservable_centerFlip :
    displacedObservable (centerFlip (displacedSquare.1, (0 : Fin 2))) = -1 := by
  unfold displacedObservable
  have h := plaqObservable_centerFlip_mul (displacedSquare.1, (0 : Fin 2))
    (plaqTuple displacedSquare) rfl (by decide) (by decide) (by decide)
    (1 : ConfigSpace 2 (Edge 2 4))
  simpa only [mul_one, plaqObservable_one (N := 2) (by decide)] using h

/-- Pointwise nonconstancy of both observables, with no measure claim. -/
theorem square_observables_nonconstant :
    (∃ U V, originObservable U ≠ originObservable V) ∧
      (∃ U V, displacedObservable U ≠ displacedObservable V) := by
  constructor
  · exact ⟨1, centerFlip (originSquare.1, (0 : Fin 2)), by
      rw [originObservable_one, originObservable_centerFlip]; norm_num⟩
  · exact ⟨1, centerFlip (displacedSquare.1, (0 : Fin 2)), by
      rw [displacedObservable_one, displacedObservable_centerFlip]; norm_num⟩

/-- Repeated links at side length one remain covered by the gauge theorem. -/
example (g : Site 2 1 → GaugeGroup 2) (U : ConfigSpace 2 (Edge 2 1)) :
    plaqObservable (plaqTuple ((![0, 0], ⟨(0, 1), by decide⟩) : TorusPlaq 2 1))
        (siteGauge g U) =
      plaqObservable (plaqTuple ((![0, 0], ⟨(0, 1), by decide⟩) : TorusPlaq 2 1)) U :=
  plaqObservable_siteGauge g _ U

#check @siteGauge
#check @plaqHolonomy_siteGauge
#check @plaqObservable_siteGauge
#check @wilsonGibbsAction_siteGauge
#check @plaqObservable_dependsOn

assert_no_sorry plaqHolonomy_siteGauge
assert_no_sorry trace_gauge_conjugate
assert_no_sorry plaqObservable_siteGauge
assert_no_sorry wilsonGibbsAction_siteGauge
assert_no_sorry plaqObservable_dependsOn
assert_no_sorry square_observables_nonconstant
assert_pure_kernel siteGauge_one
assert_pure_kernel siteGauge_mul
assert_pure_kernel siteGauge_inv
assert_pure_kernel continuous_siteGauge
assert_pure_kernel measurable_siteGauge
assert_pure_kernel plaqHolonomy_siteGauge
assert_pure_kernel trace_gauge_conjugate
assert_pure_kernel plaqObservable_siteGauge
assert_pure_kernel plaqAction_siteGauge
assert_pure_kernel wilsonGibbsAction_siteGauge
assert_pure_kernel plaqHolonomy_dependsOn
assert_pure_kernel plaqObservable_dependsOn
assert_pure_kernel plaqAction_dependsOn
assert_pure_kernel square_supports_card
assert_pure_kernel square_supports_disjoint
assert_pure_kernel square_touching_card
assert_pure_kernel square_touching_disjoint
assert_pure_kernel continuous_originObservable
assert_pure_kernel continuous_displacedObservable
assert_pure_kernel abs_originObservable_le_one
assert_pure_kernel abs_displacedObservable_le_one
assert_pure_kernel originObservable_dependsOn
assert_pure_kernel displacedObservable_dependsOn
assert_pure_kernel originObservable_one
assert_pure_kernel displacedObservable_one
assert_pure_kernel originObservable_centerFlip
assert_pure_kernel displacedObservable_centerFlip
assert_pure_kernel square_observables_nonconstant
#print axioms plaqHolonomy_siteGauge
#print axioms plaqObservable_siteGauge
#print axioms plaqObservable_dependsOn
#print axioms square_observables_nonconstant

end PhysProof.WilsonTorusGauge

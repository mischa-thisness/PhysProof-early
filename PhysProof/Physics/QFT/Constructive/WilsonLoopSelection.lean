/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.RectangleHaarPoint
import PhysProof.Physics.QFT.Constructive.GibbsDensityIntegral
import PhysProof.Physics.QFT.Constructive.PlaquettePositivity
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteGraph

/-!
# A center selection rule for the actual Wilson measure

If an SU(2) loop traverses an edge oddly and every plaquette in the action
misses that edge, its Wilson expectation is zero at every real coupling.
The center flip preserves the actual action, negates the loop observable,
and preserves product Haar. The exact normalized Gibbs integral therefore
vanishes. The existing `integrable_loopObservable` ensures these observables
have genuine integrals under the finite Wilson probability measure.

On the two-dimensional side-four torus, the singleton action of the origin
plaquette has a positive 1x1 loop expectation at positive beta, but its 2x1
rectangle has expectation zero. Single-plaquette positivity consequently does
not by itself supply a universal rectangle-positivity field. This is a sparse
action example. The chosen edge occurs in the full torus action, so the unused
edge premise does not apply to that action. No full-torus positivity claim,
interface redesign, area law or road closure is asserted here.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLoopSelection

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph

variable {E : Type*} [Fintype E] [DecidableEq E]

omit [Fintype E] in
/-- A plaquette that misses the flipped edge keeps its actual holonomy. -/
theorem plaqHolonomy_centerFlip_of_unused (e : E) (p : Fin 4 → E × Bool)
    (hunused : ∀ i, (p i).1 ≠ e) (U : ConfigSpace 2 E) :
    plaqHolonomy (centerFlip e * U) p = plaqHolonomy U p := by
  unfold plaqHolonomy
  rw [edgeFactor_centerFlip_miss e U (p 0) (hunused 0),
    edgeFactor_centerFlip_miss e U (p 1) (hunused 1),
    edgeFactor_centerFlip_miss e U (p 2) (hunused 2),
    edgeFactor_centerFlip_miss e U (p 3) (hunused 3)]

omit [Fintype E] in
/-- If every action plaquette misses the edge, the full specified Wilson
 action, and hence its Gibbs density at any real beta, is unchanged. -/
theorem wilsonGibbsAction_centerFlip_of_unused
    (P : Finset (Fin 4 → E × Bool)) (e : E)
    (hunused : ∀ p ∈ P, ∀ i, (p i).1 ≠ e) (U : ConfigSpace 2 E) :
    wilsonGibbsAction P (centerFlip e * U) = wilsonGibbsAction P U := by
  unfold wilsonGibbsAction
  apply Finset.sum_congr rfl
  intro p hp
  rw [plaqHolonomy_centerFlip_of_unused e p (hunused p hp) U]

/-- An odd traversal of an edge absent from the action forces the actual
SU(2) Wilson loop expectation to vanish at every real coupling. -/
theorem loopExpectation_eq_zero_of_unused_edge
    (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (e : E) (l : List (E × Bool))
    (hunused : ∀ p ∈ P, ∀ i, (p i).1 ≠ e) (hodd : Odd (hits l e)) :
    loopExpectation (N := 2) P β l = 0 := by
  unfold loopExpectation
  rw [integral_wilsonGibbs]
  have hz : (∫ U, Real.exp (-β * wilsonGibbsAction P U) *
      loopObservable (N := 2) l U ∂configMeasure 2 E) = 0 := by
    apply integral_eq_zero_of_mul_left_eq_neg (g := centerFlip e)
    intro U
    rw [wilsonGibbsAction_centerFlip_of_unused P e hunused U,
      loopObservable_centerFlip_mul e l hodd U, mul_neg]
  rw [hz, mul_zero]

omit [Fintype E] [DecidableEq E] in
/-- Even multiplicity is a real boundary: a forward traversal immediately
followed by its reverse has observable one, irrespective of the action. -/
theorem loopObservable_backtrack (e : E) (U : ConfigSpace 2 E) :
    loopObservable [(e, true), (e, false)] U = 1 := by
  have hh : loopHolonomy U [(e, true), (e, false)] = 1 := by
    simp [loopHolonomy, edgeFactor]
  have he : loopObservable [(e, true), (e, false)] U =
      loopObservable ([] : List (E × Bool)) U := by
    simp only [loopObservable, hh, loopHolonomy_nil]
  exact he.trans (loopObservable_nil (by decide) U)

omit [DecidableEq E] in
theorem loopExpectation_backtrack (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (e : E) :
    loopExpectation (N := 2) P β [(e, true), (e, false)] = 1 := by
  letI := wilsonGibbs_isProbability (N := 2) P β
  simp [loopExpectation, loopObservable_backtrack]

omit [Fintype E] in
theorem hits_backtrack (e : E) : hits [(e, true), (e, false)] e = 2 := by
  simp [hits]

/-! ## A sparse action on the actual side-four torus -/

def selectionSite : Site 2 4 := ![0, 0]

def selectionSquare : TorusPlaq 2 4 := (selectionSite, ⟨(0, 1), by decide⟩)

def selectionEdge : Edge 2 4 := (![1, 0], 0)

def selectionRectangle : List (Edge 2 4 × Bool) :=
  rectangleLoop selectionSite 0 1 2 1

/-- The second lower horizontal edge of the 2x1 rectangle is absent from
 the origin plaquette's four actual links. -/
theorem selectionEdge_unused : ∀ i, (plaqTuple selectionSquare i).1 ≠ selectionEdge := by
  decide

theorem selectionRectangle_hits : hits selectionRectangle selectionEdge = 1 := by
  decide

/-- This six-edge observable follows a genuinely closed lattice path. -/
theorem selectionRectangle_closed : IsWalk selectionRectangle selectionSite selectionSite :=
  rectangleLoop_isClosed selectionSite 0 1 2 1

/-- The actual singleton-plaquette action leaves this rectangle expectation
zero at every coupling, including strictly positive coupling. -/
theorem selection_rectangle_eq_zero (β : ℝ) :
    wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 2 1 = 0 := by
  apply loopExpectation_eq_zero_of_unused_edge _ β selectionEdge selectionRectangle
  · intro p hp i
    have hp' : p = plaqTuple selectionSquare := Finset.mem_singleton.mp hp
    subst p
    exact selectionEdge_unused i
  · rw [selectionRectangle_hits]
    exact odd_one

/-- Under the same action, the origin 1x1 loop has strictly positive
expectation at positive beta. The contrast concerns two genuine loops. -/
theorem selection_plaquette_pos {β : ℝ} (hβ : 0 < β) :
    0 < wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 1 1 := by
  rw [wilsonW_one_one]
  change 0 < plaqExpectation (N := 2) {plaqTuple selectionSquare} β
    (plaqTuple selectionSquare)
  exact plaqExpectation_pos (selectionSite, (0 : Fin 2)) (plaqTuple selectionSquare)
    rfl (by decide) (by decide) (by decide) hβ

/-- Positive beta does not turn single-plaquette positivity into positivity
for every rectangle against that singleton action. -/
theorem selection_positive_beta_contrast {β : ℝ} (hβ : 0 < β) :
    0 < wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 1 1 ∧
      wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 2 1 = 0 :=
  ⟨selection_plaquette_pos hβ, selection_rectangle_eq_zero β⟩

/-- The universal positivity field cannot be instantiated by this sparse
actual rectangle family. This does not assert inconsistency of an abstract type. -/
theorem selection_not_all_rectangle_pos (β : ℝ) :
    ¬ (∀ I J, 0 < wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 I J) := by
  intro h
  have hz := h 2 1
  rw [selection_rectangle_eq_zero] at hz
  exact lt_irrefl 0 hz

/-- The empty-loop normalization is retained under this same measure. -/
theorem selection_empty_loop (β : ℝ) :
    wilsonW (N := 2) {plaqTuple selectionSquare} β selectionSite 0 1 0 0 = 1 :=
  wilsonW_zero_zero (by decide) _ β _ _ _

/-- The even-hit control uses the very same unused edge and action. -/
theorem selection_even_control (β : ℝ) :
    hits [(selectionEdge, true), (selectionEdge, false)] selectionEdge = 2 ∧
      loopExpectation (N := 2) {plaqTuple selectionSquare} β
        [(selectionEdge, true), (selectionEdge, false)] = 1 :=
  ⟨hits_backtrack _, loopExpectation_backtrack _ β _⟩

/-- The unused-edge premise fails for the full torus action: the selected
edge is the first link of another actual plaquette in that family. -/
theorem selectionEdge_used_in_full_action :
    ∃ p ∈ torusPlaquettes 2 4, ∃ i : Fin 4, (p i).1 = selectionEdge := by
  let p : TorusPlaq 2 4 := (![1, 0], ⟨(0, 1), by decide⟩)
  refine ⟨plaqTuple p, (mem_torusPlaquettes _).mpr ⟨p, rfl⟩, 0, rfl⟩

/-- At beta zero the two nonempty rectangles both have expectation zero. -/
theorem selection_zero_coupling :
    wilsonW (N := 2) {plaqTuple selectionSquare} 0 selectionSite 0 1 1 1 = 0 ∧
      wilsonW (N := 2) {plaqTuple selectionSquare} 0 selectionSite 0 1 2 1 = 0 := by
  constructor
  · rw [wilsonW_one_one]
    change plaqExpectation (N := 2) {plaqTuple selectionSquare} 0
      (plaqTuple selectionSquare) = 0
    exact plaqExpectation_haar_zero _ (selectionSite, (0 : Fin 2))
      (plaqTuple selectionSquare) rfl (by decide) (by decide) (by decide)
  · exact selection_rectangle_eq_zero 0

#check @loopExpectation_eq_zero_of_unused_edge
#check @selection_positive_beta_contrast
#check @selection_not_all_rectangle_pos
#check @selectionEdge_used_in_full_action

example : 0 < wilsonW (N := 2) {plaqTuple selectionSquare} 1 selectionSite 0 1 1 1 ∧
    wilsonW (N := 2) {plaqTuple selectionSquare} 1 selectionSite 0 1 2 1 = 0 :=
  selection_positive_beta_contrast (by norm_num)

example : wilsonW (N := 2) {plaqTuple selectionSquare} (-1) selectionSite 0 1 2 1 = 0 :=
  selection_rectangle_eq_zero (-1)

example : Integrable (loopObservable (N := 2) selectionRectangle)
    (wilsonGibbs {plaqTuple selectionSquare} (1 : ℝ)) :=
  integrable_loopObservable _ _ _

assert_no_sorry loopExpectation_eq_zero_of_unused_edge
assert_no_sorry selection_rectangle_eq_zero
assert_no_sorry selection_plaquette_pos
assert_no_sorry selection_positive_beta_contrast
assert_no_sorry selection_not_all_rectangle_pos
assert_pure_kernel plaqHolonomy_centerFlip_of_unused
assert_pure_kernel wilsonGibbsAction_centerFlip_of_unused
assert_pure_kernel loopExpectation_eq_zero_of_unused_edge
assert_pure_kernel loopObservable_backtrack
assert_pure_kernel loopExpectation_backtrack
assert_pure_kernel hits_backtrack
assert_pure_kernel selectionEdge_unused
assert_pure_kernel selectionRectangle_hits
assert_pure_kernel selectionRectangle_closed
assert_pure_kernel selection_rectangle_eq_zero
assert_pure_kernel selection_plaquette_pos
assert_pure_kernel selection_positive_beta_contrast
assert_pure_kernel selection_not_all_rectangle_pos
assert_pure_kernel selection_empty_loop
assert_pure_kernel selection_even_control
assert_pure_kernel selectionEdge_used_in_full_action
assert_pure_kernel selection_zero_coupling
#print axioms loopExpectation_eq_zero_of_unused_edge
#print axioms selection_positive_beta_contrast
#print axioms selection_not_all_rectangle_pos

end PhysProof.WilsonLoopSelection

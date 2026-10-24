import PhysProof.Physics.QFT.Constructive.WilsonLinkAction
import PhysProof.Physics.QFT.Constructive.WilsonLinkHaar

/-!
# Exact crossing interaction in doubled half-link coordinates

On the side-four torus, every crossing plaquette is the normalized trace of
paired half-path transports. Both midpoint cuts and both canonical direction
orders are included. The resulting full Wilson action splits into two genuine
internal half-actions and a finite sum of crossing trace pairings.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkInteraction

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusReflection WilsonLinkReflection WilsonLinkHaar WilsonLinkAction
open WilsonTorusSymmetry
open scoped BigOperators

variable {N : ℕ}

/-- Tangential translation preserves the boundary layer. -/
def boundaryShift (ν : Fin 4) (p : BoundarySite ν) (μ : Fin 4) (hμ : μ ≠ ν) :
    BoundarySite ν :=
  ⟨shift p.1 μ, by simpa [shift, shiftBy, Ne.symm hμ] using p.2⟩

/-- A boundary-layer tangential edge is internal to the positive half. -/
def tangentEdge (ν : Fin 4) (p : BoundarySite ν) (μ : Fin 4) (hμ : μ ≠ ν) :
    InternalEdge ν :=
  ⟨(p.1, μ), by simpa [Internal, hμ] using p.2⟩

/-- A half transport joins two midpoint half-links through one tangential edge. -/
def halfTransport (ν : Fin 4) (p : BoundarySite ν) (μ : Fin 4) (hμ : μ ≠ ν)
    (X : HalfConfig N ν) : GaugeGroup N :=
  boundary X p * internal X (tangentEdge ν p μ hμ) *
    (boundary X (boundaryShift ν p μ hμ))⁻¹

/-- Every half transport is continuous in the actual half-link variables. -/
theorem continuous_halfTransport (ν : Fin 4) (p : BoundarySite ν)
    (μ : Fin 4) (hμ : μ ≠ ν) : Continuous (halfTransport (N := N) ν p μ hμ) := by
  unfold halfTransport boundary internal
  fun_prop

/-- At the upper cut, reflection sends a positive endpoint to its forward neighbour. -/
theorem linkReflectSite_plane_two (ν : Fin 4) (p : Site 4 4) (hp : p ν = 2) :
    linkReflectSite ν p = shift p ν := by
  funext j
  by_cases hj : j = ν
  · subst j
    simp [linkReflectSite, shift, shiftBy, hp, show (1 : ZMod 4) - 2 = 2 + 1 by decide]
  · simp [linkReflectSite, shift, shiftBy, hj]

/-- A lower-cut square is the exact trace pairing of its half transports. -/
theorem square_one (ν : Fin 4) (p : BoundarySite ν) (hp : p.1 ν = 1)
    (μ : Fin 4) (hμ : μ ≠ ν) (X Y : HalfConfig N ν) :
    normalizedTrace (squareHolonomy (glue ν X Y) (back p.1 ν) ν μ) =
      normalizedTrace (halfTransport ν p μ hμ X * (halfTransport ν p μ hμ Y)⁻¹) := by
  have hq : (boundaryShift ν p μ hμ).1 ν = 1 := by
    simpa [boundaryShift, shift, shiftBy, Ne.symm hμ] using hp
  have hnegative : glue ν X Y (back p.1 ν, μ) = internal Y (tangentEdge ν p μ hμ) := by
    have hg := glue_negative_internal ν X Y (tangentEdge ν p μ hμ)
    rw [if_neg (show (tangentEdge ν p μ hμ).1.2 ≠ ν from hμ)] at hg
    simpa only [tangentEdge, linkReflectEdge, if_neg hμ,
      linkReflectSite_plane_one ν p.1 hp] using hg
  unfold squareHolonomy
  rw [shift_back, glue_cross_one ν X Y p hp,
    ← back_shift_comm ν p.1 μ hμ]
  rw [show glue ν X Y (p.1, μ) = internal X (tangentEdge ν p μ hμ) from
    glue_internal ν X Y (tangentEdge ν p μ hμ)]
  rw [show glue ν X Y (back (shift p.1 μ) ν, ν) =
      (boundary Y (boundaryShift ν p μ hμ))⁻¹ * boundary X (boundaryShift ν p μ hμ) from
    glue_cross_one ν X Y (boundaryShift ν p μ hμ) hq, hnegative]
  exact crossing_trace _ _ _ _ _ _

/-- The upper cut reverses the two halves; trace symmetry restores the same pairing. -/
theorem square_two (ν : Fin 4) (p : BoundarySite ν) (hp : p.1 ν = 2)
    (μ : Fin 4) (hμ : μ ≠ ν) (X Y : HalfConfig N ν) :
    normalizedTrace (squareHolonomy (glue ν X Y) p.1 ν μ) =
      normalizedTrace (halfTransport ν p μ hμ X * (halfTransport ν p μ hμ Y)⁻¹) := by
  have hq : (boundaryShift ν p μ hμ).1 ν = 2 := by
    simpa [boundaryShift, shift, shiftBy, Ne.symm hμ] using hp
  have hnegative : glue ν X Y (shift p.1 ν, μ) = internal Y (tangentEdge ν p μ hμ) := by
    have hg := glue_negative_internal ν X Y (tangentEdge ν p μ hμ)
    rw [if_neg (show (tangentEdge ν p μ hμ).1.2 ≠ ν from hμ)] at hg
    simpa only [tangentEdge, linkReflectEdge, if_neg hμ,
      linkReflectSite_plane_two ν p.1 hp] using hg
  unfold squareHolonomy
  rw [glue_cross_two ν X Y p hp, hnegative]
  rw [show glue ν X Y (shift p.1 μ, ν) =
      (boundary X (boundaryShift ν p μ hμ))⁻¹ * boundary Y (boundaryShift ν p μ hμ) from
    glue_cross_two ν X Y (boundaryShift ν p μ hμ) hq]
  rw [show glue ν X Y (p.1, μ) = internal X (tangentEdge ν p μ hμ) from
    glue_internal ν X Y (tangentEdge ν p μ hμ)]
  rw [crossing_trace]
  exact trace_pair_symm _ _

/-- The crossing plaquette's exact group-valued half-path feature. -/
def crossingFeature (ν : Fin 4) (p : CrossingPlaquette ν)
    (X : HalfConfig N ν) : GaugeGroup N :=
  halfTransport ν ⟨crossingSite ν p, crossingSite_mem ν p⟩
    (crossingDirection ν p) (crossingDirection_ne ν p) X

theorem continuous_crossingFeature (ν : Fin 4) (p : CrossingPlaquette ν) :
    Continuous (crossingFeature (N := N) ν p) :=
  continuous_halfTransport _ _ _ _

theorem measurable_crossingFeature (ν : Fin 4) (p : CrossingPlaquette ν) :
    Measurable (crossingFeature (N := N) ν p) := (continuous_crossingFeature ν p).measurable

/-- Reorder a canonical crossing plaquette with the normal direction first. -/
theorem crossing_observable_normal_first (ν : Fin 4) (p : CrossingPlaquette ν)
    (U : ConfigSpace N (Edge 4 4)) :
    plaqObservable (plaqTuple p.1) U =
      normalizedTrace (squareHolonomy U p.1.1 ν (crossingDirection ν p)) := by
  rw [plaqObservable_tuple]
  by_cases h1 : p.1.2.1.1 = ν
  · simp [crossingDirection, h1]
  · have h2 : p.1.2.1.2 = ν := p.2.1.resolve_left h1
    simp only [crossingDirection, if_neg h1, h2]
    rw [squareHolonomy_swap, normalizedTrace_inv]

/-- Every actual crossing plaquette is a pairing of the two half-path features.
The proof includes both midpoint cuts and either canonical direction order. -/
theorem crossing_plaq_glue (ν : Fin 4) (p : CrossingPlaquette ν)
    (X Y : HalfConfig N ν) :
    plaqObservable (plaqTuple p.1) (glue ν X Y) =
      normalizedTrace (crossingFeature ν p X * (crossingFeature ν p Y)⁻¹) := by
  rw [crossing_observable_normal_first]
  unfold crossingFeature
  rcases p.2.2 with hp | hp
  · have hs : crossingSite ν p = shift p.1.1 ν := by simp [crossingSite, hp]
    have hn : crossingSite ν p ν = 1 := by simp [hs, shift, shiftBy, hp]
    have h := square_one ν ⟨crossingSite ν p, crossingSite_mem ν p⟩ hn
      (crossingDirection ν p) (crossingDirection_ne ν p) X Y
    simpa only [hs, back_shift] using h
  · have hs : crossingSite ν p = p.1.1 := by
      simp [crossingSite, hp, show (2 : ZMod 4) ≠ 0 by decide]
    have hn : crossingSite ν p ν = 2 := by simpa [hs] using hp
    have h := square_two ν ⟨crossingSite ν p, crossingSite_mem ν p⟩ hn
      (crossingDirection ν p) (crossingDirection_ne ν p) X Y
    simpa only [hs] using h

/-- The internal action of a half configuration, completed by unit unused links. -/
def halfAction (ν : Fin 4) (X : HalfConfig N ν) : ℝ :=
  positiveAction ν (completion ν X)

set_option maxRecDepth 10000 in
theorem continuous_halfAction (ν : Fin 4) : Continuous (halfAction (N := N) ν) := by
  unfold halfAction
  have h := (continuous_positiveAction (N := N) ν).comp (continuous_completion (N := N) ν)
  exact h

theorem measurable_halfAction (ν : Fin 4) : Measurable (halfAction (N := N) ν) :=
  (continuous_halfAction ν).measurable

/-- Positive plaquettes depend only on the genuine internal positive links. -/
theorem positiveAction_glue (ν : Fin 4) (X Y : HalfConfig N ν) :
    positiveAction ν (glue ν X Y) = halfAction ν X := by
  unfold halfAction positiveAction
  apply Finset.sum_congr rfl
  intro p _
  by_cases hp : PositivePlaq ν p
  · simp only [if_pos hp]
    apply plaqAction_congr_tuple
    intro i
    have hi : Internal ν (plaqTuple p i).1 := positivePlaq_support ν p hp i
    rw [show glue ν X Y (plaqTuple p i).1 = internal X ⟨(plaqTuple p i).1, hi⟩ from
      glue_internal ν X Y ⟨(plaqTuple p i).1, hi⟩]
    exact (completion_internal ν X ⟨(plaqTuple p i).1, hi⟩).symm
  · simp only [if_neg hp]

/-- The exact crossing action is its plaquette count minus the feature pairing sum. -/
theorem crossingAction_glue (ν : Fin 4) (X Y : HalfConfig N ν) :
    crossingAction ν (glue ν X Y) = (Fintype.card (CrossingPlaquette ν) : ℝ) -
      ∑ p : CrossingPlaquette ν,
        normalizedTrace (crossingFeature ν p X * (crossingFeature ν p Y)⁻¹) := by
  have hs : crossingAction ν (glue ν X Y) =
      ∑ p : CrossingPlaquette ν, plaqAction (plaqTuple p.1) (glue ν X Y) := by
    unfold crossingAction
    rw [← Finset.sum_filter]
    exact Finset.sum_subtype _ (by simp) _
  rw [hs]
  simp only [plaqAction, crossing_plaq_glue, Finset.sum_sub_distrib, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul, mul_one]

/-- Full Wilson-action factorization in actual doubled Haar coordinates. -/
theorem wilsonAction_glue (ν : Fin 4) (X Y : HalfConfig N ν) :
    wilsonGibbsAction (torusPlaquettes 4 4) (glue ν X Y) =
      (Fintype.card (CrossingPlaquette ν) : ℝ) + halfAction ν X + halfAction ν Y -
        ∑ p : CrossingPlaquette ν,
          normalizedTrace (crossingFeature ν p X * (crossingFeature ν p Y)⁻¹) := by
  rw [WilsonLinkAction.wilsonAction_split, crossingAction_glue, positiveAction_glue,
    linkReflectConfig_glue, positiveAction_glue]
  ring

/-- The unit half configuration gives the unit transport. -/
theorem halfTransport_one (ν : Fin 4) (p : BoundarySite ν) (μ : Fin 4) (hμ : μ ≠ ν) :
    halfTransport ν p μ hμ (1 : HalfConfig N ν) = 1 := by
  simp [halfTransport, boundary, internal]

/-- A genuine SU(2) center flip on the internal tangential edge changes the
half transport's normalized trace from one to minus one. -/
theorem halfTransport_centerFlip (ν : Fin 4) (p : BoundarySite ν)
    (μ : Fin 4) (hμ : μ ≠ ν) :
    normalizedTrace (halfTransport ν p μ hμ
      (centerFlip (Sum.inl (tangentEdge ν p μ hμ)) : HalfConfig 2 ν)) = -1 := by
  simp [halfTransport, boundary, internal, centerFlip, normalizedTrace,
    coe_negOneSU2, Matrix.trace, Matrix.diag]

example (ν : Fin 4) (p : BoundarySite ν) (μ : Fin 4) (hμ : μ ≠ ν) :
    halfTransport ν p μ hμ (1 : HalfConfig 2 ν) ≠
      halfTransport ν p μ hμ (centerFlip (Sum.inl (tangentEdge ν p μ hμ))) := by
  intro h
  have ht := congrArg normalizedTrace h
  rw [halfTransport_one, halfTransport_centerFlip] at ht
  norm_num [normalizedTrace, Matrix.trace, Matrix.diag, Fin.sum_univ_two] at ht

example : ∃ p : CrossingPlaquette (0 : Fin 4), p.1.1 0 = 0 := by
  refine ⟨⟨(0, ⟨(0, 1), by decide⟩), ?_⟩, rfl⟩
  simp [CrossingPlaq, Crosses]

example : ∃ p : CrossingPlaquette (0 : Fin 4), p.1.1 0 = 2 := by
  refine ⟨⟨(fun _ => 2, ⟨(0, 1), by decide⟩), ?_⟩, rfl⟩
  simp [CrossingPlaq, Crosses]

#check @crossing_plaq_glue
#check @continuous_crossingFeature
#check @continuous_halfAction
#check @wilsonAction_glue

-- Every named declaration has a strict pure-kernel axiom-closure guard.
assert_pure_kernel boundaryShift
assert_pure_kernel tangentEdge
assert_pure_kernel halfTransport
assert_pure_kernel continuous_halfTransport
assert_pure_kernel linkReflectSite_plane_two
assert_pure_kernel square_one
assert_pure_kernel square_two
assert_pure_kernel crossingFeature
assert_pure_kernel continuous_crossingFeature
assert_pure_kernel measurable_crossingFeature
assert_pure_kernel crossing_observable_normal_first
assert_pure_kernel crossing_plaq_glue
assert_pure_kernel halfAction
assert_pure_kernel continuous_halfAction
assert_pure_kernel measurable_halfAction
assert_pure_kernel positiveAction_glue
assert_pure_kernel crossingAction_glue
assert_pure_kernel wilsonAction_glue
assert_pure_kernel halfTransport_one
assert_pure_kernel halfTransport_centerFlip

#print axioms crossing_plaq_glue
#print axioms positiveAction_glue
#print axioms wilsonAction_glue
#print axioms halfTransport_centerFlip

end PhysProof.WilsonLinkInteraction

/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.OpenFrameChange
import PhysProof.Geometry.FiberBundle.FiniteTransport
import Mathlib.Topology.UnitInterval

/-!
# Chart-independent transport along a finite planar path

Fibres may vary with the base point. Each chart supplies fibre coordinates,
a smooth local connection form, and genuine smooth transition functions on
its overlaps. Their gauge law relates the forms. This is a planar atlas
interface, not a manifold structure on the unitary group or the legacy
principal-bundle API.
-/
set_option autoImplicit false
noncomputable section
open Set
namespace PhysProof.UnitaryBundleLift
universe u v
variable {𝔸 : Type u} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- A local smooth presentation of unitary fibres over the plane.
Coordinate representatives are total; their laws are required only on the
stated domains. No single chart or connection form need cover the path. -/
structure PlanarTransportAtlas (𝔸 : Type u) [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
    [StarRing 𝔸] (F : (ℝ × ℝ) → Type v) (ι : Type*) where
  connection : ι → OpenPlanarConnection 𝔸
  coord : ∀ (_i : ι), ∀ x, F x ≃ unitary 𝔸
  change : ∀ i j, OpenFrameChange (connection i) (connection j)
  coord_change : ∀ i j x, x ∈ (connection i).domain ∩ (connection j).domain →
    ∀ z : F x, (coord j x z : 𝔸) = (change i j).val x * (coord i x z : 𝔸)

namespace PlanarTransportAtlas
variable {F : (ℝ × ℝ) → Type v} {ι : Type*}
variable (B : PlanarTransportAtlas 𝔸 F ι) {a b : ℝ} (γ : IntervalPath a b)

/-- A chart valid on a chronological subwindow of the parent path. -/
structure Piece (c d : ℝ) where
  lower : a ≤ c
  upper : d ≤ b
  ordered : c ≤ d
  chart : ι
  contains : ∀ t ∈ Icc c d, γ.pos t ∈ (B.connection chart).domain

namespace Piece
variable {B γ} {c d e f : ℝ}

omit [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- The subwindow lies inside the parent derivative interval. -/
theorem subset (p : B.Piece γ c d) : Icc c d ⊆ Icc a b :=
  Icc_subset_Icc p.lower p.upper

/-- The same chart may be used on any smaller closed window. -/
def restrict (p : B.Piece γ c d) (hce : c ≤ e) (hfd : f ≤ d) (hef : e ≤ f) :
    B.Piece γ e f where
  lower := p.lower.trans hce
  upper := hfd.trans p.upper
  ordered := hef
  chart := p.chart
  contains := fun _ ht => p.contains _ (Icc_subset_Icc hce hfd ht)

/-- Solve in this chart, translating its initial and final coordinates to fibres. -/
def map [CompleteSpace 𝔸] (p : B.Piece γ c d) (z : F (γ.pos c)) : F (γ.pos d) :=
  (B.coord p.chart (γ.pos d)).symm
    ((B.connection p.chart).transport (γ.restrict p.subset) p.ordered p.contains
      (B.coord p.chart (γ.pos c) z))

/-- A chart piece is reversible: invert coordinates and retrace its local path. -/
def equiv [CompleteSpace 𝔸] (p : B.Piece γ c d) : F (γ.pos c) ≃ F (γ.pos d) :=
  ((B.coord p.chart (γ.pos c)).trans
    ((B.connection p.chart).transportEquiv (γ.restrict p.subset) p.ordered p.contains)).trans
      (B.coord p.chart (γ.pos d)).symm

@[simp] theorem equiv_apply [CompleteSpace 𝔸] (p : B.Piece γ c d) (z : F (γ.pos c)) :
    p.equiv z = p.map z := rfl

/-- Changing charts cannot lose or identify initial fibre values. -/
theorem map_bijective [CompleteSpace 𝔸] (p : B.Piece γ c d) : Function.Bijective p.map :=
  p.equiv.bijective

/-- A zero-length chart window is the identity on its actual fibre. -/
theorem map_refl [CompleteSpace 𝔸] (p : B.Piece γ c c) (z : F (γ.pos c)) : p.map z = z := by
  unfold map
  exact (congrArg (B.coord p.chart (γ.pos c)).symm
    (OpenPlanarConnection.transport_refl (B.connection p.chart)
      (γ.restrict p.subset) p.contains (B.coord p.chart (γ.pos c) z))).trans
    ((B.coord p.chart (γ.pos c)).symm_apply_apply z)

/-- On an overlap, separately solved chart ODEs give the same final fibre point.
This is the local law used by finite assembly, proved from actual derivatives. -/
theorem map_unique [CompleteSpace 𝔸] (p q : B.Piece γ c d) (z : F (γ.pos c)) :
    p.map z = q.map z := by
  apply (B.coord q.chart (γ.pos d)).injective
  apply Subtype.ext
  have hd : γ.pos d ∈ (B.connection p.chart).domain ∩ (B.connection q.chart).domain :=
    ⟨p.contains _ ⟨p.ordered, le_rfl⟩, q.contains _ ⟨q.ordered, le_rfl⟩⟩
  rw [B.coord_change p.chart q.chart _ hd]
  have hstart : (B.change p.chart q.chart).start (γ.restrict p.subset)
      p.ordered p.contains q.contains (B.coord p.chart (γ.pos c) z) =
      B.coord q.chart (γ.pos c) z := by
    apply Subtype.ext
    exact (B.coord_change p.chart q.chart _
      ⟨p.contains _ ⟨le_rfl, p.ordered⟩, q.contains _ ⟨le_rfl, q.ordered⟩⟩ z).symm
  have h := (B.change p.chart q.chart).transport (γ.restrict p.subset)
    p.ordered p.contains q.contains (B.coord p.chart (γ.pos c) z)
  rw [hstart] at h
  simpa only [map, Equiv.apply_symm_apply, IntervalPath.restrict] using h.symm

/-- Splitting inside one chart preserves the fibre map; intermediate coordinate
conversion cancels, and the ODE split theorem supplies the substantive equality. -/
theorem map_split [CompleteSpace 𝔸] (p : B.Piece γ c d)
    (hce : c ≤ e) (hed : e ≤ d) (z : F (γ.pos c)) :
    (p.restrict hce le_rfl hed).map ((p.restrict le_rfl hed hce).map z) = p.map z := by
  apply (B.coord p.chart (γ.pos d)).injective
  simp only [map, restrict, Equiv.apply_symm_apply]
  exact (B.connection p.chart).transport_split (γ.restrict p.subset) p.contains
    hce hed (B.coord p.chart (γ.pos c) z)
end Piece

/-- The analytic atlas satisfies the elementary laws of finite transport. -/
def system [CompleteSpace 𝔸] : IntervalTransportSystem (fun t => F (γ.pos t)) where
  Piece := B.Piece γ
  ordered := Piece.ordered
  map := Piece.map
  restrict := by
    intro c d p e f hce hfd hef
    exact p.restrict hce hfd hef
  map_refl := Piece.map_refl
  map_unique := Piece.map_unique
  map_split := by
    intro c d p e hce hed z
    exact p.map_split hce hed z

/-- Finite chart itineraries for the fixed base path. -/
abbrev Itinerary [CompleteSpace 𝔸] (c d : ℝ) := (B.system γ).Chain c d

/-- Every finite chart itinerary transports bijectively between its endpoint
fibres. Each inverse step is supplied by the reversed local ODE solution. -/
theorem itinerary_bijective [CompleteSpace 𝔸] {c d : ℝ} (q : B.Itinerary γ c d) :
    Function.Bijective q.eval := by
  induction q with
  | nil => exact Function.bijective_id
  | cons p q ih => exact ih.comp p.map_bijective

/-- Arbitrary finite subdivisions and chart choices yield identical transport.
The local overlap law is discharged above, not assumed for whole itineraries. -/
theorem transport_independent [CompleteSpace 𝔸] {c d : ℝ}
    (p q : B.Itinerary γ c d) (z : F (γ.pos c)) : p.eval z = q.eval z :=
  p.eval_eq q z

/-- Every point of the path has a chart. -/
def Covers : Prop := ∀ t ∈ Icc a b, ∃ i, γ.pos t ∈ (B.connection i).domain

/-- Retracing a covered path needs no additional chart. -/
theorem Covers.reverse (h : B.Covers γ) : B.Covers γ.reverse :=
  fun _ ht => h _ (IntervalPath.reverseTime_mapsTo a b ht)

/-- Compactness constructs a finite chart itinerary from an open cover.
The caller supplies neither a subdivision nor a global chart. -/
theorem exists_itinerary [CompleteSpace 𝔸] (hab : a ≤ b) (hcover : B.Covers γ) :
    Nonempty (B.Itinerary γ a b) := by
  let U : ι → Set (Icc a b) := fun i => {t | γ.pos t ∈ (B.connection i).domain}
  have hU : ∀ i, IsOpen (U i) := fun i =>
    (B.connection i).isOpen_domain.preimage γ.continuousOn.restrict
  have hcov : univ ⊆ ⋃ i, U i := by
    intro t _
    obtain ⟨i, hi⟩ := hcover t t.2
    exact mem_iUnion.mpr ⟨i, hi⟩
  obtain ⟨t, ht0, hmono, ⟨N, hN⟩, hi⟩ :=
    exists_monotone_Icc_subset_open_cover_Icc hab hU hcov
  choose idx hidx using hi
  let pieces : ∀ n, B.Piece γ (t n) (t (n + 1)) := fun n => {
    lower := (t n).2.1
    upper := (t (n + 1)).2.2
    ordered := hmono (Nat.le_succ n)
    chart := idx n
    contains := fun s hs => hidx n (show (⟨s, ⟨(t n).2.1.trans hs.1,
      hs.2.trans (t (n + 1)).2.2⟩⟩ : Icc a b) ∈ Icc (t n) (t (n+1)) from hs) }
  have build : ∀ n, Nonempty (B.Itinerary γ (t 0) (t n)) := by
    intro n
    induction n with
    | zero => exact ⟨.nil _⟩
    | succ n ih =>
      obtain ⟨q⟩ := ih
      exact ⟨q.append (.cons (pieces n) (.nil _))⟩
  simpa only [ht0, hN N le_rfl] using build N

#check transport_independent
#check exists_itinerary
#check Piece.equiv
#check itinerary_bijective
assert_pure_kernel Piece.map_unique
assert_pure_kernel Piece.map_bijective
assert_pure_kernel itinerary_bijective
assert_pure_kernel transport_independent
assert_pure_kernel exists_itinerary
end PlanarTransportAtlas
end PhysProof.UnitaryBundleLift

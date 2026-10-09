/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Geometry.FiberBundle.ChartedPathTransport

/-!
# A horizontal lift assembled from open charts

The lift takes values in the actual varying fibres. In every chart-contained
closed window its coordinates agree with a solution of the genuine derivative
ODE. This formulation needs no invented topology on the total space.
-/
set_option autoImplicit false
noncomputable section
open Set
namespace PhysProof.UnitaryBundleLift.PlanarTransportAtlas
universe u v
variable {𝔸 : Type u} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] [CompleteSpace 𝔸]
  {F : (ℝ × ℝ) → Type v} {ι : Type*}
  (B : PlanarTransportAtlas 𝔸 F ι) {a b : ℝ} (γ : IntervalPath a b)

/-- A lift is horizontal when its coordinates solve the ODE on every contained
window, including windows that cross the seams of a chosen itinerary. -/
def IsHorizontal (f : (t : Icc a b) → F (γ.pos t)) : Prop :=
  ∀ {c d : ℝ} (p : B.Piece γ c d), ∃ g : ℝ → 𝔸,
    (B.connection p.chart).Horizontal (γ.restrict p.subset) g ∧
    ∀ t (ht : t ∈ Icc c d),
      (B.coord p.chart (γ.pos t) (f ⟨t, p.subset ht⟩) : 𝔸) = g t

/-- Evaluate any available prefix. Finite-chain independence removes the choice. -/
def gluedLift (q : B.Itinerary γ a b) (z : F (γ.pos a))
    (t : Icc a b) : F (γ.pos t) :=
  (Classical.choice (q.exists_prefix t t.2.1 t.2.2)).eval z

theorem gluedLift_eq (q : B.Itinerary γ a b) (z : F (γ.pos a))
    (t : Icc a b) (r : B.Itinerary γ a t) : B.gluedLift γ q z t = r.eval z :=
  (Classical.choice (q.exists_prefix t t.2.1 t.2.2)).eval_eq r z

/-- The starting fibre point is retained exactly. -/
theorem gluedLift_initial (q : B.Itinerary γ a b) (z : F (γ.pos a)) :
    B.gluedLift γ q z ⟨a, le_rfl, q.ordered⟩ = z :=
  B.gluedLift_eq γ q z ⟨a, le_rfl, q.ordered⟩ (.nil a)

/-- Every local window sees the same analytic solution, regardless of seams. -/
theorem gluedLift_horizontal (q : B.Itinerary γ a b) (z : F (γ.pos a)) :
    B.IsHorizontal γ (B.gluedLift γ q z) := by
  intro c d p
  let r := Classical.choice (q.exists_prefix c p.lower (p.ordered.trans p.upper))
  let P := B.connection p.chart
  let w := B.coord p.chart (γ.pos c) (r.eval z)
  let g := P.lift (γ.restrict p.subset) p.ordered p.contains w
  have hg := P.lift_spec (γ.restrict p.subset) p.ordered p.contains w
  refine ⟨g, hg.2.1, ?_⟩
  intro t ht
  let s := p.restrict le_rfl ht.2 ht.1
  have heq := B.gluedLift_eq γ q z ⟨t, p.subset ht⟩
    (r.append (.cons s (.nil _)))
  rw [heq, IntervalTransportSystem.Chain.eval_append]
  change (B.coord p.chart (γ.pos t) (s.map (r.eval z)) : 𝔸) = g t
  simp only [Piece.map, s, Piece.restrict, Equiv.apply_symm_apply]
  exact P.transport_eq (γ.restrict s.subset) ht.1 s.contains w
    (hg.2.1.restrict (Icc_subset_Icc le_rfl ht.2)) hg.1

/-- A horizontal curve agrees with the local endpoint map. -/
theorem IsHorizontal.map_eq {f : (t : Icc a b) → F (γ.pos t)}
    (hf : B.IsHorizontal γ f) {c d : ℝ} (p : B.Piece γ c d) :
    p.map (f ⟨c, p.lower, p.ordered.trans p.upper⟩) =
      f ⟨d, p.lower.trans p.ordered, p.upper⟩ := by
  obtain ⟨g, hg, heq⟩ := hf p
  apply (B.coord p.chart (γ.pos d)).injective
  apply Subtype.ext
  simp only [Piece.map, Equiv.apply_symm_apply]
  exact ((B.connection p.chart).transport_eq (γ.restrict p.subset) p.ordered p.contains _ hg
    (heq c ⟨le_rfl, p.ordered⟩).symm).trans (heq d ⟨p.ordered, le_rfl⟩).symm

/-- The local derivative equations determine evaluation along every itinerary. -/
theorem IsHorizontal.eval_eq {f : (t : Icc a b) → F (γ.pos t)}
    (hf : B.IsHorizontal γ f) {c d : ℝ} (q : B.Itinerary γ c d) :
    ∀ (hc : c ∈ Icc a b) (hd : d ∈ Icc a b), q.eval (f ⟨c, hc⟩) = f ⟨d, hd⟩ := by
  induction q with
  | nil => intro _ _; rfl
  | @cons c e d p q ih =>
    intro hc hd
    change q.eval (p.map (f ⟨c, hc⟩)) = _
    rw [hf.map_eq B γ p]
    exact ih _ hd

/-- Global uniqueness follows from chartwise ODE uniqueness, with no prescribed
subdivision or seam values assumed of the competing curve. -/
theorem horizontal_unique (q : B.Itinerary γ a b) (z : F (γ.pos a))
    {f : (t : Icc a b) → F (γ.pos t)} (hf : B.IsHorizontal γ f)
    (h0 : f ⟨a, le_rfl, q.ordered⟩ = z) : f = B.gluedLift γ q z := by
  funext t
  let r := Classical.choice (q.exists_prefix t t.2.1 t.2.2)
  have h := hf.eval_eq B γ r ⟨le_rfl, q.ordered⟩ t.2
  rw [h0] at h
  exact h.symm

/-- An open cover gives one and only one horizontal lift from every fibre point. -/
theorem existsUnique_horizontal (hab : a ≤ b) (hcover : B.Covers γ)
    (z : F (γ.pos a)) : ∃! f : (t : Icc a b) → F (γ.pos t),
      B.IsHorizontal γ f ∧ f ⟨a, le_rfl, hab⟩ = z := by
  let q := Classical.choice (B.exists_itinerary γ hab hcover)
  exact ⟨B.gluedLift γ q z,
    ⟨B.gluedLift_horizontal γ q z, B.gluedLift_initial γ q z⟩,
    fun _ hf => B.horizontal_unique γ q z hf.1 hf.2⟩

#check existsUnique_horizontal
assert_pure_kernel gluedLift_horizontal
assert_pure_kernel existsUnique_horizontal
end PhysProof.UnitaryBundleLift.PlanarTransportAtlas

import Mathlib.Topology.Algebra.Group.Basic
import Mathlib.Topology.ContinuousMap.Basic
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Continuous sections give product charts

The elementary chart construction used in the induction for SU(n). A continuous
section chooses one group element over each base point. Dividing by that choice
leaves an element of the stabilizer. The construction below records both inverse
identities and continuity; its coset hypothesis is an explicit algebraic property
of the projection, not a topological or simple-connectivity assumption.
-/

namespace PhysProof.SpecialUnitarySphereCharts

open Set

section SectionChart

variable {G X : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
  [TopologicalSpace X]

/-- A continuous section of a coset projection trivializes its preimage. -/
noncomputable def sectionChart (p : G → X) (hp : Continuous p) (H : Subgroup G)
    (hcoset : ∀ a b, p a = p b ↔ a⁻¹ * b ∈ H) (U : Set X)
    (s : C(U, G)) (hs : ∀ x, p (s x) = x.1) :
    (p ⁻¹' U) ≃ₜ U × H where
  toFun g :=
    (⟨p g.1, g.2⟩, ⟨(s ⟨p g.1, g.2⟩)⁻¹ * g.1,
      (hcoset _ _).mp (hs ⟨p g.1, g.2⟩)⟩)
  invFun z := ⟨s z.1 * z.2.1, by
    have he : p (s z.1) = p (s z.1 * z.2.1) :=
      (hcoset _ _).mpr (by simpa using z.2.2)
    change p (s z.1 * z.2.1) ∈ U
    rw [← he, hs]
    exact z.1.2⟩
  left_inv g := by
    apply Subtype.ext
    simp
  right_inv z := by
    have he : p (s z.1 * z.2.1) = z.1.1 := by
      rw [← hs z.1]
      exact ((hcoset _ _).mpr (by simpa using z.2.2)).symm
    have hs' (hz : p (s z.1 * z.2.1) ∈ U) :
        s ⟨p (s z.1 * z.2.1), hz⟩ = s z.1 := congrArg s (Subtype.ext he)
    apply Prod.ext
    · exact Subtype.ext he
    · apply Subtype.ext
      change (s _)⁻¹ * (s z.1 * z.2.1) = z.2.1
      rw [hs']
      simp
  continuous_toFun := by
    have hb : Continuous (fun g : p ⁻¹' U => (⟨p g.1, g.2⟩ : U)) :=
      (hp.comp continuous_subtype_val).subtype_mk _
    exact hb.prodMk (((s.continuous.comp hb).inv.mul continuous_subtype_val).subtype_mk _)
  continuous_invFun :=
    ((s.continuous.comp continuous_fst).mul
      (continuous_subtype_val.comp continuous_snd)).subtype_mk _

@[simp] theorem sectionChart_fst (p : G → X) (hp : Continuous p) (H : Subgroup G)
    (hcoset : ∀ a b, p a = p b ↔ a⁻¹ * b ∈ H) (U : Set X)
    (s : C(U, G)) (hs : ∀ x, p (s x) = x.1) (g : p ⁻¹' U) :
    ((sectionChart p hp H hcoset U s hs g).1 : X) = p g.1 := rfl

#check sectionChart

end SectionChart

assert_pure_kernel sectionChart
assert_pure_kernel sectionChart_fst

end PhysProof.SpecialUnitarySphereCharts

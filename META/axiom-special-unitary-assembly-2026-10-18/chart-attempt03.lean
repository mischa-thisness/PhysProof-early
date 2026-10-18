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
    (p ⁻¹' U) ≃ₜ U × H := by
  classical
  let b : (p ⁻¹' U) → U := fun g => ⟨p g.1, g.2⟩
  have hb : Continuous b := (hp.comp continuous_subtype_val).subtype_mk _
  have hf (g : p ⁻¹' U) : (s (b g))⁻¹ * g.1 ∈ H :=
    (hcoset _ _).mp (hs (b g))
  have hi (z : U × H) : p (s z.1 * z.2.1) = z.1.1 := by
    calc
      p (s z.1 * z.2.1) = p (s z.1) :=
        ((hcoset _ _).mpr (by simpa using z.2.2)).symm
      _ = z.1.1 := hs z.1
  let f : (p ⁻¹' U) → U × H := fun g => (b g, ⟨_, hf g⟩)
  let q : U × H → (p ⁻¹' U) := fun z => ⟨s z.1 * z.2.1, by
    change p (s z.1 * z.2.1) ∈ U
    rw [hi z]
    exact z.1.2⟩
  have hbq (z : U × H) : b (q z) = z.1 := Subtype.ext (hi z)
  refine { toEquiv := { toFun := f, invFun := q, left_inv := ?_, right_inv := ?_ },
    continuous_toFun := ?_, continuous_invFun := ?_ }
  · intro g
    apply Subtype.ext
    change s (b g) * ((s (b g))⁻¹ * g.1) = g.1
    simp
  · intro z
    apply Prod.ext
    · exact hbq z
    · apply Subtype.ext
      change (s (b (q z)))⁻¹ * (s z.1 * z.2.1) = z.2.1
      rw [hbq]
      simp
  · exact hb.prodMk (((s.continuous.comp hb).inv.mul continuous_subtype_val).subtype_mk _)
  · exact ((s.continuous.comp continuous_fst).mul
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

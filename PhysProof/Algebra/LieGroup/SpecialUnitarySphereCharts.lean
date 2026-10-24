import Mathlib.Topology.Algebra.Group.Basic
import Mathlib.Topology.ContinuousMap.Basic
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel
import PhysProof.Algebra.LieGroup.UnitarySphereSection
import PhysProof.Algebra.LieGroup.SpecialUnitaryBlock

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
        ((hcoset _ _).mpr (by simpa only [inv_mul_cancel_left] using z.2.2)).symm
      _ = z.1.1 := hs z.1
  let f : (p ⁻¹' U) → U × H := fun g => (b g, ⟨_, hf g⟩)
  let q : U × H → (p ⁻¹' U) := fun z => ⟨s z.1 * z.2.1, by
    change p (s z.1 * z.2.1) ∈ U
    rw [hi z]
    exact z.1.2⟩
  have hbq (z : U × H) : b (q z) = z.1 := Subtype.ext (hi z)
  refine {
    toEquiv := {
      toFun := f
      invFun := q
      left_inv := ?_
      right_inv := ?_ }
    continuous_toFun := ?_
    continuous_invFun := ?_ }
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

open SpecialUnitarySphere

/-- Two special unitary matrices have the same first column exactly when their
quotient fixes the first basis vector. -/
theorem firstColumn_eq_iff (n : ℕ) (a b : SU (n + 1)) :
    firstColumn n a = firstColumn n b ↔
      a⁻¹ * b ∈ SpecialUnitaryBlock.stabilizerSubgroup n := by
  constructor
  · intro hab
    have hc (j : Fin (n + 1)) : a.val j 0 = b.val j 0 :=
      congrArg (fun v : Sphere (n + 1) => v.val j) hab
    change SpecialUnitaryBlock.FixesFirst (a⁻¹ * b)
    intro i
    change (star a.val * b.val) i 0 = _
    have hu := congrArg (fun M : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ => M i 0)
      a.prop.1.1
    simpa only [Matrix.mul_apply, hc, Matrix.one_apply] using hu
  · intro hab
    change SpecialUnitaryBlock.FixesFirst (a⁻¹ * b) at hab
    unfold SpecialUnitaryBlock.FixesFirst at hab
    apply Subtype.ext
    ext i
    have h := congrArg (fun g : SU (n + 1) => g.val i 0) (mul_inv_cancel_left a b)
    change (∑ j, a.val i j * (a⁻¹ * b).val j 0) = b.val i 0 at h
    change a.val i 0 = b.val i 0
    simpa only [hab, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq',
      Finset.mem_univ, if_true] using h

/-- The full northern matrix chart, with the remaining block in SU(n+1). -/
noncomputable def northChart (n : ℕ) :
    (firstColumn (n + 1) ⁻¹' northBase (n + 1)) ≃ₜ
      northBase (n + 1) × SU (n + 1) :=
  (sectionChart (firstColumn (n + 1)) (continuous_firstColumn (n + 1))
    (SpecialUnitaryBlock.stabilizerSubgroup (n + 1)) (firstColumn_eq_iff (n + 1))
    (northBase (n + 1)) (northSection n) (firstColumn_northSection n)).trans
    (Homeomorph.prodCongr (Homeomorph.refl _) (SpecialUnitaryBlock.equivStabilizer (n + 1)).symm)

/-- The full southern matrix chart, with the remaining block in SU(n+1). -/
noncomputable def southChart (n : ℕ) :
    (firstColumn (n + 1) ⁻¹' southBase (n + 1)) ≃ₜ
      southBase (n + 1) × SU (n + 1) :=
  (sectionChart (firstColumn (n + 1)) (continuous_firstColumn (n + 1))
    (SpecialUnitaryBlock.stabilizerSubgroup (n + 1)) (firstColumn_eq_iff (n + 1))
    (southBase (n + 1)) (southSection n) (firstColumn_southSection n)).trans
    (Homeomorph.prodCongr (Homeomorph.refl _) (SpecialUnitaryBlock.equivStabilizer (n + 1)).symm)

@[simp] theorem northChart_fst (n : ℕ)
    (g : firstColumn (n + 1) ⁻¹' northBase (n + 1)) :
    ((northChart n g).1 : Sphere (n + 2)) = firstColumn (n + 1) g.val := rfl

@[simp] theorem southChart_fst (n : ℕ)
    (g : firstColumn (n + 1) ⁻¹' southBase (n + 1)) :
    ((southChart n g).1 : Sphere (n + 2)) = firstColumn (n + 1) g.val := rfl

/-- A concrete rank-three chart control has the nontrivial SU(2) block -I. -/
example :
    (northChart 1 ((northChart 1).symm
      (⟨-pole 2, neg_pole_ne_pole 2⟩, SpecialUnitaryBlock.negativeIdentityTwo))).2 =
      SpecialUnitaryBlock.negativeIdentityTwo := by
  simp

#check northChart
#check southChart

assert_pure_kernel firstColumn_eq_iff
assert_pure_kernel northChart
assert_pure_kernel southChart
assert_pure_kernel northChart_fst
assert_pure_kernel southChart_fst

end PhysProof.SpecialUnitarySphereCharts

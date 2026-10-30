import PhysProof.Algebra.LieGroup.E8RootOrbitCertificate
import Mathlib.LinearAlgebra.RootSystem.Defs
import Mathlib.LinearAlgebra.RootSystem.Reduced
import Mathlib.LinearAlgebra.RootSystem.Irreducible
import Mathlib.LinearAlgebra.Matrix.DotProduct

/-!
# The concrete finite E8 root system

The checked orbit certificate earns membership for every enumerated root.
Orthogonal conjugation then promotes closure under the eight simple reflections
to closure under reflection in every root. The pairing below uses the actual
Euclidean dot product and the actual 240 real vectors.
-/

noncomputable section
namespace PhysProof.E8RootSystem
open Matrix E8FiniteRoots E8RootOrbitCertificate

theorem orbit_induction (P : (Fin 8 → ℤ) → Prop)
    (hzero : P (simple 0))
    (hstep : ∀ i x, P x → P (reflect i x)) (k : Fin 240) : P (node k) := by
  have aux : ∀ n : ℕ, ∀ k : Fin 240, k.val = n → P (node k) := by
    intro n
    induction n using Nat.strong_induction_on with
    | h n ih =>
      intro k hk
      by_cases h : k = 0
      · simpa only [h, node_zero] using hzero
      · rw [node_step k h]
        apply hstep
        exact ih (parent k).val (hk ▸ parent_lt k h) (parent k) rfl
  exact aux k.val k rfl

theorem node_mem (k : Fin 240) : node k ∈ doubledRoots :=
  orbit_induction (fun x => x ∈ doubledRoots) (simple_mem 0)
    (fun i x hx => reflection_closed i x hx) k

theorem nodes_eq_roots : Finset.univ.image node = doubledRoots := by
  apply Finset.eq_of_subset_of_card_le
  · intro x hx
    obtain ⟨k, _, rfl⟩ := Finset.mem_image.mp hx
    exact node_mem k
  · rw [Finset.card_image_of_injective _ node_injective, Finset.card_univ,
      Fintype.card_fin, root_count]

theorem root_has_node {x : Fin 8 → ℤ} (hx : x ∈ doubledRoots) :
    ∃ k : Fin 240, node k = x := by
  rw [← nodes_eq_roots] at hx
  simpa only [Finset.mem_image, Finset.mem_univ, true_and] using hx

/-- Reflection in a vector of squared length two, with the actual dot product. -/
def reflectRoot (x y : Fin 8 → ℝ) : Fin 8 → ℝ := y - (x ⬝ᵥ y) • x

theorem reflectRoot_simple (i : Fin 8) (y : Fin 8 → ℝ) :
    reflectRoot (E8SimpleRootGeometry.roots i) y = E8SimpleRootGeometry.reflection i y :=
  (E8SimpleRootGeometry.reflection_apply i y).symm

theorem reflectRoot_conjugate (i : Fin 8) (x y : Fin 8 → ℝ) :
    reflectRoot (E8SimpleRootGeometry.reflection i x) y =
      E8SimpleRootGeometry.reflection i
        (reflectRoot x (E8SimpleRootGeometry.reflection i y)) := by
  have hd := E8SimpleRootGeometry.reflection_dot i x (E8SimpleRootGeometry.reflection i y)
  rw [E8SimpleRootGeometry.reflection_involutive i y] at hd
  simp only [reflectRoot, map_sub, map_smul, E8SimpleRootGeometry.reflection_involutive i y, hd]

theorem node_reflection_closed (k : Fin 240) :
    ∀ y ∈ realRoots, reflectRoot (realize (node k)) y ∈ realRoots := by
  have h := orbit_induction
    (fun x => x ∈ doubledRoots ∧ ∀ y ∈ realRoots, reflectRoot (realize x) y ∈ realRoots)
    (by
      refine ⟨simple_mem 0, ?_⟩
      intro y hy
      rw [realize_simple, reflectRoot_simple]
      exact real_reflection_closed 0 hy)
    (by
      intro i x hx
      refine ⟨reflection_closed i x hx.1, ?_⟩
      intro y hy
      rw [realize_reflect i hx.1, reflectRoot_conjugate]
      exact real_reflection_closed i (hx.2 _ (real_reflection_closed i hy))) k
  exact h.2

theorem all_reflections_closed {x y : Fin 8 → ℝ}
    (hx : x ∈ realRoots) (hy : y ∈ realRoots) : reflectRoot x y ∈ realRoots := by
  obtain ⟨X, hX, rfl⟩ := Finset.mem_image.mp hx
  obtain ⟨k, rfl⟩ := root_has_node hX
  exact node_reflection_closed k y hy

def dotForm : (Fin 8 → ℝ) →ₗ[ℝ] (Fin 8 → ℝ) →ₗ[ℝ] ℝ :=
  { toFun := fun x =>
      { toFun := fun y => x ⬝ᵥ y
        map_add' := dotProduct_add x
        map_smul' := fun c y => dotProduct_smul c x y }
    map_add' := by intro x y; apply LinearMap.ext; intro z; exact add_dotProduct x y z
    map_smul' := by intro c x; apply LinearMap.ext; intro y; exact smul_dotProduct c x y }

instance dotForm_perfect : dotForm.IsPerfPair :=
  LinearMap.IsPerfPair.of_injective
    (by
      intro x y h
      apply dotProduct_eq
      intro z
      exact LinearMap.congr_fun h z)
    (by
      intro x y h
      apply dotProduct_eq
      intro z
      have hz := LinearMap.congr_fun h z
      change z ⬝ᵥ x = z ⬝ᵥ y at hz
      simpa only [dotProduct_comm] using hz)

abbrev Root := {x : Fin 8 → ℝ // x ∈ realRoots}

def rootReflection (x : Root) : (Fin 8 → ℝ) ≃ₗ[ℝ] (Fin 8 → ℝ) :=
  Module.reflection (show dotForm x.val x.val = 2 from real_root_square x.property)

theorem rootReflection_apply (x : Root) (y : Fin 8 → ℝ) :
    rootReflection x y = reflectRoot x.val y := rfl

def rootPermutation (x : Root) : Root ≃ Root where
  toFun y := ⟨rootReflection x y.val, all_reflections_closed x.property y.property⟩
  invFun y := ⟨rootReflection x y.val, all_reflections_closed x.property y.property⟩
  left_inv y := by
    apply Subtype.ext
    exact Module.involutive_reflection
      (show dotForm x.val x.val = 2 from real_root_square x.property) y.val
  right_inv y := by
    apply Subtype.ext
    exact Module.involutive_reflection
      (show dotForm x.val x.val = 2 from real_root_square x.property) y.val

/-- The root pairing is built on the concrete real roots, with identical coroots. -/
def pairing : RootPairing Root ℝ (Fin 8 → ℝ) (Fin 8 → ℝ) where
  toLinearMap := dotForm
  root := ⟨Subtype.val, Subtype.val_injective⟩
  coroot := ⟨Subtype.val, Subtype.val_injective⟩
  root_coroot_two x := real_root_square x.property
  reflectionPerm := rootPermutation
  reflectionPerm_root x y := by
    change y.val - (y.val ⬝ᵥ x.val) • x.val = reflectRoot x.val y.val
    rw [dotProduct_comm]
    rfl
  reflectionPerm_coroot x y := rfl

#check pairing

theorem range_roots : Set.range pairing.root = (realRoots : Set (Fin 8 → ℝ)) := by
  ext x
  constructor
  · rintro ⟨r, rfl⟩
    exact r.property
  · intro hx
    exact ⟨⟨x, hx⟩, rfl⟩

instance pairing_isRootSystem : pairing.IsRootSystem where
  span_root_eq_top := by rw [range_roots]; exact real_roots_span
  span_coroot_eq_top := by
    change Submodule.span ℝ (Set.range pairing.root) = ⊤
    rw [range_roots]
    exact real_roots_span

theorem root_type_card : Fintype.card Root = 240 := by
  classical
  simpa only [Fintype.card_coe] using real_root_count

theorem simple_pairing_integral (i : Fin 8) {y : Fin 8 → ℝ} (hy : y ∈ realRoots) :
    ∃ z : ℤ, (z : ℝ) = E8SimpleRootGeometry.roots i ⬝ᵥ y := by
  obtain ⟨Y, hY, rfl⟩ := Finset.mem_image.mp hy
  refine ⟨(simple i ⬝ᵥ Y) / 4, ?_⟩
  rw [← realize_simple, realize_dot]
  apply (eq_div_iff (by norm_num : (4 : ℝ) ≠ 0)).mpr
  exact_mod_cast Int.ediv_mul_cancel (reflection_integral i Y hY)

theorem node_pairing_integral (k : Fin 240) :
    ∀ y ∈ realRoots, ∃ z : ℤ, (z : ℝ) = realize (node k) ⬝ᵥ y := by
  have h := orbit_induction
    (fun x => x ∈ doubledRoots ∧ ∀ y ∈ realRoots, ∃ z : ℤ, (z : ℝ) = realize x ⬝ᵥ y)
    (by
      refine ⟨simple_mem 0, ?_⟩
      intro y hy
      rw [realize_simple]
      exact simple_pairing_integral 0 hy)
    (by
      intro i x hx
      refine ⟨reflection_closed i x hx.1, ?_⟩
      intro y hy
      rw [realize_reflect i hx.1]
      have hd := E8SimpleRootGeometry.reflection_dot i (realize x)
        (E8SimpleRootGeometry.reflection i y)
      rw [E8SimpleRootGeometry.reflection_involutive i y] at hd
      rw [hd]
      exact hx.2 _ (real_reflection_closed i hy)) k
  exact h.2

theorem all_pairings_integral {x y : Fin 8 → ℝ}
    (hx : x ∈ realRoots) (hy : y ∈ realRoots) : ∃ z : ℤ, (z : ℝ) = x ⬝ᵥ y := by
  obtain ⟨X, hX, rfl⟩ := Finset.mem_image.mp hx
  obtain ⟨k, rfl⟩ := root_has_node hX
  exact node_pairing_integral k y hy

instance pairing_crystallographic : pairing.IsCrystallographic where
  exists_value x y := by
    change ∃ z : ℤ, (z : ℝ) = x.val ⬝ᵥ y.val
    exact all_pairings_integral x.property y.property

instance pairing_reduced : pairing.IsReduced where
  eq_or_eq_neg x y h := by
    change ¬ LinearIndependent ℝ ![x.val, y.val] at h
    rw [LinearIndependent.pair_iff' (real_root_ne_zero x.property)] at h
    push Not at h
    obtain ⟨a, ha⟩ := h
    have hs := real_root_square y.property
    rw [← ha, smul_dotProduct, dotProduct_smul, real_root_square x.property] at hs
    change a * (a * 2) = 2 at hs
    have hz : (a - 1) * (a + 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp hz with hp | hn
    · have : a = 1 := by linarith
      left
      change x.val = y.val
      simpa only [this, one_smul] using ha
    · have : a = -1 := by linarith
      right
      have hy : -x.val = y.val := by simpa only [this, neg_one_smul] using ha
      change x.val = -y.val
      rw [← hy, neg_neg]

theorem simple_nonorthogonal {u : Fin 8 → ℝ} (hu : u ≠ 0) :
    ∃ i : Fin 8, E8SimpleRootGeometry.roots i ⬝ᵥ u ≠ 0 := by
  by_contra! h
  apply hu
  apply Matrix.mulVec_injective_of_isUnit E8SimpleRootGeometry.roots_isUnit
  ext i
  simp only [Matrix.mulVec, dotProduct_zero]
  exact h i

theorem invariant_root_membership (q : Submodule ℝ (Fin 8 → ℝ))
    (hq : ∀ i x, x ∈ q → E8SimpleRootGeometry.reflection i x ∈ q)
    {x : Fin 8 → ℝ} (hx : x ∈ realRoots) :
    x ∈ q ↔ E8SimpleRootGeometry.roots 0 ∈ q := by
  have hm (i : Fin 8) (x : Fin 8 → ℝ) :
      E8SimpleRootGeometry.reflection i x ∈ q ↔ x ∈ q := by
    constructor
    · intro h
      simpa only [E8SimpleRootGeometry.reflection_involutive i x] using hq i _ h
    · exact hq i x
  obtain ⟨X, hX, rfl⟩ := Finset.mem_image.mp hx
  obtain ⟨k, rfl⟩ := root_has_node hX
  have h := orbit_induction
    (fun X => X ∈ doubledRoots ∧
      (realize X ∈ q ↔ E8SimpleRootGeometry.roots 0 ∈ q))
    (by exact ⟨simple_mem 0, by rw [realize_simple]⟩)
    (by
      intro i X h
      refine ⟨reflection_closed i X h.1, ?_⟩
      rw [realize_reflect i h.1, hm]
      exact h.2) k
  exact h.2

instance pairing_irreducible : pairing.IsIrreducible := by
  apply RootPairing.IsIrreducible.mk'
  intro q hq hne
  have hsimple : ∀ i x, x ∈ q → E8SimpleRootGeometry.reflection i x ∈ q := by
    intro i x hx
    let r : Root := ⟨E8SimpleRootGeometry.roots i, simple_real_mem i⟩
    have h := (Module.End.mem_invtSubmodule_iff_forall_mem_of_mem _).mp (hq r) x hx
    change pairing.reflection r x ∈ q at h
    rw [RootPairing.reflection_apply] at h
    change x - (x ⬝ᵥ E8SimpleRootGeometry.roots i) • E8SimpleRootGeometry.roots i ∈ q at h
    rw [dotProduct_comm] at h
    simpa only [E8SimpleRootGeometry.reflection_apply] using h
  obtain ⟨u, hu, hnu⟩ := q.ne_bot_iff.mp hne
  obtain ⟨i, hi⟩ := simple_nonorthogonal hnu
  have hdiff := q.sub_mem hu (hsimple i u hu)
  rw [E8SimpleRootGeometry.reflection_apply, sub_sub_cancel] at hdiff
  have hroot : E8SimpleRootGeometry.roots i ∈ q := by
    have h := q.smul_mem (E8SimpleRootGeometry.roots i ⬝ᵥ u)⁻¹ hdiff
    simpa only [smul_smul, inv_mul_cancel₀ hi, one_smul] using h
  have hzero := (invariant_root_membership q hsimple (simple_real_mem i)).mp hroot
  apply top_unique
  rw [← real_roots_span]
  apply Submodule.span_le.mpr
  intro x hx
  exact (invariant_root_membership q hsimple hx).mpr hzero

example : pairing.IsRootSystem := inferInstance
example : Fintype.card Root = 240 := root_type_card

assert_pure_kernel orbit_induction
assert_pure_kernel node_mem
assert_pure_kernel nodes_eq_roots
assert_pure_kernel root_has_node
assert_pure_kernel reflectRoot_simple
assert_pure_kernel reflectRoot_conjugate
assert_pure_kernel node_reflection_closed
assert_pure_kernel all_reflections_closed
assert_pure_kernel dotForm_perfect
assert_pure_kernel rootReflection_apply
assert_pure_kernel range_roots
assert_pure_kernel pairing_isRootSystem
assert_pure_kernel root_type_card
assert_pure_kernel simple_pairing_integral
assert_pure_kernel node_pairing_integral
assert_pure_kernel all_pairings_integral
assert_pure_kernel pairing_crystallographic
assert_pure_kernel pairing_reduced
assert_pure_kernel simple_nonorthogonal
assert_pure_kernel invariant_root_membership
assert_pure_kernel pairing_irreducible
#print axioms all_reflections_closed
#print axioms pairing
#print axioms pairing_isRootSystem
#print axioms pairing_crystallographic
#print axioms pairing_reduced
#print axioms pairing_irreducible
end PhysProof.E8RootSystem

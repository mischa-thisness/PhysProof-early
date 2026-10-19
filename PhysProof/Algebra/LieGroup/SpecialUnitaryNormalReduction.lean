import PhysProof.Algebra.LieGroup.MatrixLieGroup
import Mathlib.GroupTheory.QuotientGroup.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Normal subgroup reductions for special unitary groups

The central lifting lemma separates a finite central obstruction from divisibility.
The quotient lemma records the exact passage from the normal-subgroup dichotomy
in a group to simplicity of its quotient by its center.
-/

namespace PhysProof.SpecialUnitaryNormalReduction

/-- A subgroup surjecting modulo the center contains every element if the center
has exponent dividing `k` and every element admits a `k`th root. -/
theorem eq_top_of_map_center_eq_top {G : Type*} [Group G]
    (N : Subgroup G) (k : ℕ)
    (hroots : ∀ g : G, ∃ x : G, x ^ k = g)
    (hcenter : ∀ z ∈ Subgroup.center G, z ^ k = 1)
    (hmap : N.map (QuotientGroup.mk' (Subgroup.center G)) = ⊤) : N = ⊤ := by
  apply top_unique
  intro g _
  obtain ⟨x, rfl⟩ := hroots g
  let π := QuotientGroup.mk' (Subgroup.center G)
  have hx : π x ∈ N.map π := by rw [hmap]; exact Subgroup.mem_top _
  obtain ⟨a, ha, heq⟩ := Subgroup.mem_map.mp hx
  have hz : a⁻¹ * x ∈ Subgroup.center G := by
    rw [← QuotientGroup.ker_mk' (Subgroup.center G), MonoidHom.mem_ker,
      map_mul, map_inv, heq, inv_mul_cancel]
  have hcomm : Commute a (a⁻¹ * x) :=
    (Subgroup.mem_center_iff.mp hz a)
  have hxpow : x ^ k = a ^ k := by
    calc
      x ^ k = (a * (a⁻¹ * x)) ^ k := by group
      _ = a ^ k * (a⁻¹ * x) ^ k := hcomm.mul_pow k
      _ = a ^ k := by rw [hcenter _ hz, mul_one]
  rw [hxpow]
  exact N.pow_mem ha k

/-- A group with no proper noncentral normal subgroups has simple quotient by
its center. This conclusion quantifies over all abstract normal subgroups. -/
theorem quotient_center_simple_of_normal_dichotomy {G : Type*} [Group G]
    (hdichotomy : ∀ N : Subgroup G, N.Normal →
      ¬ N ≤ Subgroup.center G → N = ⊤) :
    ∀ M : Subgroup (G ⧸ Subgroup.center G), M.Normal → M = ⊥ ∨ M = ⊤ := by
  intro M hM
  let π := QuotientGroup.mk' (Subgroup.center G)
  have hsurj : Function.Surjective π := QuotientGroup.mk'_surjective _
  have hmap : (M.comap π).map π = M :=
    Subgroup.map_comap_eq_self_of_surjective hsurj M
  by_cases hcentral : M.comap π ≤ Subgroup.center G
  · left
    rw [← hmap, Subgroup.map_eq_bot_iff, QuotientGroup.ker_mk']
    exact hcentral
  · right
    have htop := hdichotomy (M.comap π) (hM.comap π) hcentral
    rw [← hmap, htop]
    exact Subgroup.map_top_of_surjective π hsurj

#check @eq_top_of_map_center_eq_top
#check @quotient_center_simple_of_normal_dichotomy
assert_pure_kernel eq_top_of_map_center_eq_top
assert_pure_kernel quotient_center_simple_of_normal_dichotomy

end PhysProof.SpecialUnitaryNormalReduction

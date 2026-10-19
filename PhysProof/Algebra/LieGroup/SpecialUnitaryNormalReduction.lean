import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.SpecialUnitaryDiagonalReduction
import PhysProof.Algebra.LieGroup.SpecialUnitaryTwoPlane
import PhysProof.Algebra.LieGroup.SpecialUnitaryTwoPlaneGeneration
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

/-- A normal subgroup containing one coordinate SU(2) contains every coordinate
SU(2): a unitary permutation conjugates the coordinate embeddings, and every
unitary conjugation is implemented by a special-unitary conjugator. -/
theorem all_twoPlane_le_of_one {n : ℕ} (hn : 0 < n)
    (N : Subgroup (SpecialUnitaryGroup n)) [N.Normal]
    (e : Fin 2 ↪ Fin n) (he : (SpecialUnitaryTwoPlane.embed e).range ≤ N) :
    ∀ e' : Fin 2 ↪ Fin n, (SpecialUnitaryTwoPlane.embed e').range ≤ N := by
  intro e' A hA
  obtain ⟨a, rfl⟩ := MonoidHom.mem_range.mp hA
  obtain ⟨V, hV⟩ := SpecialUnitaryTwoPlane.exists_unitary_conjugating_embed e e'
  exact SpecialUnitaryDiagonalReduction.mem_of_unitary_conj hn N V
    (SpecialUnitaryTwoPlane.embed e a) (SpecialUnitaryTwoPlane.embed e' a)
    (he (MonoidHom.mem_range.mpr ⟨a, rfl⟩)) (hV a)

/-- Algebraic normal-subgroup simplicity modulo the center in all dimensions,
reduced to its dimension-two case. Spectral diagonalization finds two unequal
phases, their commutator generates one SU(2) block, and conjugation plus finite
phase factorization generates the full group. -/
theorem normal_noncentral_eq_top_of_su2
    (hSU2 : ∀ H : Subgroup (SpecialUnitaryGroup 2), H.Normal →
      ¬ H ≤ Subgroup.center (SpecialUnitaryGroup 2) → H = ⊤)
    {n : ℕ} (hn : 2 ≤ n) (N : Subgroup (SpecialUnitaryGroup n)) [N.Normal]
    (hN : ¬ N ≤ Subgroup.center (SpecialUnitaryGroup n)) : N = ⊤ := by
  obtain ⟨D, hDN, f, hDf, i, j, hij⟩ :=
    SpecialUnitaryDiagonalReduction.exists_diagonal_mem_of_noncentral (by omega) N hN
  have hij' : i ≠ j := fun h => hij (congrArg f h)
  let e : Fin 2 ↪ Fin n := Function.Embedding.embFinTwo hij'
  have he : ¬ N.comap (SpecialUnitaryTwoPlane.embed e) ≤
      Subgroup.center (SpecialUnitaryGroup 2) :=
    SpecialUnitaryTwoPlane.noncentral_comap_of_diagonal N D f hDf hDN e hij
  have htop : N.comap (SpecialUnitaryTwoPlane.embed e) = ⊤ :=
    hSU2 _ inferInstance he
  have hrange : (SpecialUnitaryTwoPlane.embed e).range ≤ N := by
    intro A hA
    obtain ⟨a, rfl⟩ := MonoidHom.mem_range.mp hA
    change a ∈ N.comap (SpecialUnitaryTwoPlane.embed e)
    rw [htop]
    exact Subgroup.mem_top _
  exact SpecialUnitaryTwoPlaneGeneration.normal_eq_top_of_all_twoPlane hn N
    (all_twoPlane_le_of_one (by omega) N e hrange)

#check @eq_top_of_map_center_eq_top
#check @quotient_center_simple_of_normal_dichotomy
assert_pure_kernel eq_top_of_map_center_eq_top
assert_pure_kernel quotient_center_simple_of_normal_dichotomy
assert_pure_kernel all_twoPlane_le_of_one
assert_pure_kernel normal_noncentral_eq_top_of_su2

end PhysProof.SpecialUnitaryNormalReduction

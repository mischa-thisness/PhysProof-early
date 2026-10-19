import Mathlib.LinearAlgebra.Center
import Mathlib.LinearAlgebra.Dimension.RankNullity
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.PiL2
import PhysProof.Util.AssertPureKernel

/-!
# Normal-subgroup reductions for special orthogonal groups

A line-preserving real linear map is scalar. In odd dimension a scalar
orientation-preserving isometry is the identity. Consequently every nonidentity
such isometry has a nontrivial line-reflection commutator supported on a plane.
These are the geometric reductions for the SO(3) normal-subgroup argument.
This module does not import SOConnectivity, whose SO(3) theorem supplies the
base case only when the eventual general-dimensional assembly is applied.
-/

noncomputable section

namespace PhysProof.SpecialOrthogonalNormal

open Module Submodule

section Linear

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

/-- An endomorphism preserving every real line is a scalar map. -/
theorem exists_scalar_of_preserves_lines (f : E →ₗ[ℝ] E)
    (h : ∀ x, f x ∈ ℝ ∙ x) : ∃ a : ℝ, f = a • 1 := by
  apply LinearMap.exists_eq_smul_id_of_forall_notLinearIndependent
  intro x hx
  obtain ⟨a, ha⟩ := Submodule.mem_span_singleton.mp (h x)
  have hc := hx.eq_zero_of_pair' (show a • x = (1 : ℝ) • f x by simpa using ha)
  exact one_ne_zero hc.2

/-- A nonscalar endomorphism moves a nonzero vector out of its own line. -/
theorem exists_moved_line (f : E →ₗ[ℝ] E) (h : ¬ ∃ a : ℝ, f = a • 1) :
    ∃ v, v ≠ 0 ∧ f v ∉ ℝ ∙ v := by
  have hex : ∃ v, f v ∉ ℝ ∙ v := by
    by_contra hn
    push Not at hn
    exact h (exists_scalar_of_preserves_lines f hn)
  obtain ⟨v, hv⟩ := hex
  refine ⟨v, ?_, hv⟩
  intro heq
  subst v
  exact hv (by simp)


/-- Enlarge a finite-dimensional subspace to any available intermediate dimension. -/
theorem exists_superspace_finrank [FiniteDimensional ℝ E]
    (K : Submodule ℝ E) (k : ℕ) (hK : finrank ℝ K ≤ k) (hk : k ≤ finrank ℝ E) :
    ∃ L : Submodule ℝ E, K ≤ L ∧ finrank ℝ L = k := by
  induction k generalizing K with
  | zero => exact ⟨K, le_rfl, Nat.eq_zero_of_le_zero hK⟩
  | succ k ih =>
    by_cases heq : finrank ℝ K = k + 1
    · exact ⟨K, le_rfl, heq⟩
    have hKk : finrank ℝ K ≤ k := by omega
    obtain ⟨L, hKL, hL⟩ := ih K hKk (by omega)
    obtain ⟨v, hv⟩ := L.exists_of_finrank_lt (by omega : finrank ℝ L < finrank ℝ E)
    have hvL : v ∉ L := by simpa using hv 1 one_ne_zero
    have hv0 : v ≠ 0 := by
      intro he
      exact hvL (he ▸ L.zero_mem)
    refine ⟨L ⊔ (ℝ ∙ v), hKL.trans le_sup_left, ?_⟩
    have hd := Submodule.finrank_sup_add_finrank_inf_eq L (ℝ ∙ v)
    rw [(Submodule.disjoint_span_singleton_of_notMem hvL).eq_bot,
      finrank_bot, add_zero, hL, finrank_span_singleton hv0] at hd
    exact hd

end Linear

section Isometry

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E]

/-- A reflection determines its fixed subspace. -/
theorem reflection_injective :
    Function.Injective (fun K : Submodule ℝ E => K.reflection) := by
  intro K L h
  change K.reflection = L.reflection at h
  ext x
  rw [← Submodule.reflection_eq_self_iff, ← Submodule.reflection_eq_self_iff, h]

/-- The commutator with the reflection fixing the line through `v`. -/
def lineCommutator (f : E ≃ₗᵢ[ℝ] E) (v : E) : E ≃ₗᵢ[ℝ] E :=
  f * (ℝ ∙ v).reflection * f⁻¹ * (ℝ ∙ v).reflection

omit [FiniteDimensional ℝ E] in
/-- Conjugation transports the fixed line, expressing the commutator as two reflections. -/
theorem lineCommutator_eq (f : E ≃ₗᵢ[ℝ] E) (v : E) :
    lineCommutator f v = (ℝ ∙ f v).reflection * (ℝ ∙ v).reflection := by
  have hm : (ℝ ∙ v).map f.toLinearMap = ℝ ∙ f v := by
    rw [Submodule.map_span]
    simp
  ext x
  have h := Submodule.reflection_map_apply f (ℝ ∙ v) ((ℝ ∙ v).reflection x)
  simpa only [hm] using h.symm

/-- Moving the line makes the line-reflection commutator nonidentity. -/
theorem lineCommutator_ne_one (f : E ≃ₗᵢ[ℝ] E) (v : E)
    (hv : f v ∉ ℝ ∙ v) : lineCommutator f v ≠ 1 := by
  intro he
  rw [lineCommutator_eq] at he
  have heq : (ℝ ∙ f v).reflection = (ℝ ∙ v).reflection := by
    simpa using mul_eq_one_iff_eq_inv.mp he
  have hs := reflection_injective heq
  exact hv (hs ▸ Submodule.mem_span_singleton_self (f v))

omit [FiniteDimensional ℝ E] in
/-- The commutator fixes the orthogonal complement of the two moved lines. -/
theorem lineCommutator_apply_orthogonal (f : E ≃ₗᵢ[ℝ] E) (v x : E)
    (hx : x ∈ ((ℝ ∙ v) ⊔ (ℝ ∙ f v))ᗮ) : lineCommutator f v x = x := by
  have hv : x ∈ (ℝ ∙ v)ᗮ := Submodule.orthogonal_le le_sup_left hx
  have hfv : x ∈ (ℝ ∙ f v)ᗮ := Submodule.orthogonal_le le_sup_right hx
  rw [lineCommutator_eq]
  change (ℝ ∙ f v).reflection ((ℝ ∙ v).reflection x) = x
  rw [Submodule.reflection_mem_subspace_orthogonalComplement_eq_neg hv, map_neg,
    Submodule.reflection_mem_subspace_orthogonalComplement_eq_neg hfv, neg_neg]

omit [FiniteDimensional ℝ E] in
/-- The support subspace has dimension at most two, including degenerate inputs. -/
theorem finrank_lineCommutator_support_le_two (f : E ≃ₗᵢ[ℝ] E) (v : E) :
    finrank ℝ ((ℝ ∙ v) ⊔ (ℝ ∙ f v) : Submodule ℝ E) ≤ 2 := by
  classical
  have h := finrank_span_finset_le_card (R := ℝ) ({v, f v} : Finset E)
  have he : Submodule.span ℝ (↑({v, f v} : Finset E) : Set E) =
      (ℝ ∙ v) ⊔ (ℝ ∙ f v) := by
    simp [Submodule.span_insert, Finset.coe_insert, Finset.coe_singleton]
  change finrank ℝ (Submodule.span ℝ (↑({v, f v} : Finset E) : Set E)) ≤ _ at h
  rw [he] at h
  exact h.trans (Finset.card_insert_le _ _ |>.trans (by simp))

omit [FiniteDimensional ℝ E] in
/-- A scalar isometry has scalar ratio one or minus one. -/
theorem scalar_isometry_ratio [Nontrivial E] (f : E ≃ₗᵢ[ℝ] E) (a : ℝ)
    (ha : f.toLinearMap = a • 1) : a = 1 ∨ a = -1 := by
  obtain ⟨x, hx⟩ := exists_ne (0 : E)
  have hn := f.norm_map x
  change ‖f.toLinearMap x‖ = ‖x‖ at hn
  rw [ha, LinearMap.smul_apply, Module.End.one_apply, norm_smul, Real.norm_eq_abs] at hn
  have habs : |a| = 1 := mul_right_cancel₀ (norm_ne_zero_iff.mpr hx) (by simpa using hn)
  exact (abs_eq (by norm_num : (0 : ℝ) ≤ 1)).mp habs

omit [FiniteDimensional ℝ E] in
/-- An orientation-preserving scalar isometry in odd dimension is the identity. -/
theorem scalar_isometry_eq_one_of_odd [Nontrivial E] (f : E ≃ₗᵢ[ℝ] E)
    (hodd : Odd (finrank ℝ E)) (hdet : LinearMap.det f.toLinearMap = 1)
    (hscalar : ∃ a : ℝ, f.toLinearMap = a • 1) : f = 1 := by
  obtain ⟨a, ha⟩ := hscalar
  rcases scalar_isometry_ratio f a ha with hpos | hneg
  · ext x
    change f.toLinearMap x = x
    simp [ha, hpos]
  · rw [ha, hneg, LinearMap.det_smul, map_one, mul_one, hodd.neg_one_pow] at hdet
    norm_num at hdet

omit [FiniteDimensional ℝ E] in
/-- Every nonidentity orientation-preserving isometry in odd dimension moves a line. -/
theorem exists_moved_line_of_odd [Nontrivial E] (f : E ≃ₗᵢ[ℝ] E)
    (hodd : Odd (finrank ℝ E)) (hdet : LinearMap.det f.toLinearMap = 1)
    (hne : f ≠ 1) : ∃ v, v ≠ 0 ∧ f v ∉ ℝ ∙ v := by
  exact exists_moved_line f.toLinearMap fun hs =>
    hne (scalar_isometry_eq_one_of_odd f hodd hdet hs)

/-- The line reflection has determinant one in odd dimension. -/
theorem det_lineReflection_of_odd (v : E) (hv : v ≠ 0)
    (hodd : Odd (finrank ℝ E)) : LinearMap.det (ℝ ∙ v).reflection.toLinearMap = 1 := by
  rw [Submodule.det_reflection]
  have hd := Submodule.finrank_add_finrank_orthogonal (ℝ ∙ v)
  rw [finrank_span_singleton hv] at hd
  have heven : Even (finrank ℝ (ℝ ∙ v)ᗮ) := by
    have hh := hodd.tsub_odd (by simp : Odd 1)
    have he : finrank ℝ E - 1 = finrank ℝ (ℝ ∙ v)ᗮ := by omega
    rwa [he] at hh
  exact heven.neg_one_pow


/-- Every nonidentity special isometry in odd dimension produces a nonidentity
special commutator supported on a subspace of dimension at most two. -/
theorem exists_nontrivial_plane_commutator [Nontrivial E] (f : E ≃ₗᵢ[ℝ] E)
    (hodd : Odd (finrank ℝ E)) (hdet : LinearMap.det f.toLinearMap = 1)
    (hne : f ≠ 1) :
    ∃ v, v ≠ 0 ∧ lineCommutator f v ≠ 1 ∧
      LinearMap.det (lineCommutator f v).toLinearMap = 1 ∧
      finrank ℝ ((ℝ ∙ v) ⊔ (ℝ ∙ f v) : Submodule ℝ E) ≤ 2 ∧
      ∀ x ∈ ((ℝ ∙ v) ⊔ (ℝ ∙ f v))ᗮ, lineCommutator f v x = x := by
  obtain ⟨v, hv, hmove⟩ := exists_moved_line_of_odd f hodd hdet hne
  refine ⟨v, hv, lineCommutator_ne_one f v hmove, ?_,
    finrank_lineCommutator_support_le_two f v, lineCommutator_apply_orthogonal f v⟩
  rw [lineCommutator_eq]
  change LinearMap.det ((ℝ ∙ f v).reflection.toLinearMap *
    (ℝ ∙ v).reflection.toLinearMap) = 1
  rw [map_mul, det_lineReflection_of_odd _ (by simpa using hv) hodd,
    det_lineReflection_of_odd _ hv hodd, one_mul]

#check exists_nontrivial_plane_commutator

-- A concrete half turn in three dimensions inhabits the nonidentity input.
example : ∃ f : EuclideanSpace ℝ (Fin 3) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 3),
    LinearMap.det f.toLinearMap = 1 ∧ f ≠ 1 := by
  let u : EuclideanSpace ℝ (Fin 3) := EuclideanSpace.single 0 1
  let w : EuclideanSpace ℝ (Fin 3) := EuclideanSpace.single 1 1
  have hu : u ≠ 0 := by
    intro he
    have h := congrArg (fun x : EuclideanSpace ℝ (Fin 3) => x 0) he
    norm_num [u, PiLp.single_apply] at h
  refine ⟨(ℝ ∙ u).reflection,
    det_lineReflection_of_odd u hu (by simpa using (show Odd 3 from ⟨1, rfl⟩)), ?_⟩
  have hw : w ∈ (ℝ ∙ u)ᗮ := by
    rw [Submodule.mem_orthogonal_singleton_iff_inner_right]
    simpa only [EuclideanSpace.basisFun_apply, u, w] using
      (EuclideanSpace.basisFun (Fin 3) ℝ).orthonormal.inner_eq_zero
        (by decide : (0 : Fin 3) ≠ 1)
  intro he
  have h := Submodule.reflection_mem_subspace_orthogonalComplement_eq_neg hw
  rw [he] at h
  have hc := congrArg (fun x : EuclideanSpace ℝ (Fin 3) => x 1) h
  norm_num [w, PiLp.single_apply] at hc

-- Oddness is necessary: minus identity in dimension two has determinant one,
-- preserves every line, and is not identity.
example : ∃ f : EuclideanSpace ℝ (Fin 2) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 2),
    LinearMap.det f.toLinearMap = 1 ∧ f ≠ 1 ∧
      ∀ x, f x ∈ ℝ ∙ x := by
  refine ⟨(⊥ : Submodule ℝ (EuclideanSpace ℝ (Fin 2))).reflection, ?_, ?_, ?_⟩
  · rw [Submodule.det_reflection, Submodule.bot_orthogonal_eq_top]
    norm_num
  · intro he
    have h := congrArg
      (fun f : EuclideanSpace ℝ (Fin 2) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 2) =>
        f (EuclideanSpace.single 0 1) 0) he
    norm_num [PiLp.single_apply] at h
  · intro x
    apply Submodule.mem_span_singleton.mpr
    exact ⟨-1, by simp⟩

assert_pure_kernel exists_scalar_of_preserves_lines
assert_pure_kernel exists_moved_line
assert_pure_kernel exists_superspace_finrank
assert_pure_kernel reflection_injective
assert_pure_kernel lineCommutator_eq
assert_pure_kernel lineCommutator_ne_one
assert_pure_kernel lineCommutator_apply_orthogonal
assert_pure_kernel finrank_lineCommutator_support_le_two
assert_pure_kernel scalar_isometry_ratio
assert_pure_kernel scalar_isometry_eq_one_of_odd
assert_pure_kernel exists_moved_line_of_odd
assert_pure_kernel det_lineReflection_of_odd
assert_pure_kernel exists_nontrivial_plane_commutator

end Isometry

end PhysProof.SpecialOrthogonalNormal

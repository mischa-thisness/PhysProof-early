import Mathlib.LinearAlgebra.Center
import Mathlib.LinearAlgebra.Dimension.RankNullity
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.PiL2
import PhysProof.Algebra.LieGroup.SpecialOrthogonalSubspace
import PhysProof.Algebra.LieGroup.SpecialOrthogonalStabilizer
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
  simp only [hm] at h
  convert h.symm using 1 <;> rfl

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

section NormalSubgroup

open SpecialOrthogonalReflections SpecialOrthogonalSubspace

/-- A nontrivial normal subgroup in odd dimension contains a nonidentity
rotation supported on some three-dimensional subspace. -/
theorem exists_supported_member_of_odd {n : ℕ} (hn : 3 ≤ n) (hodd : Odd n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal] (hne : N ≠ ⊥) :
    ∃ (K : Submodule ℝ (Vec n)) (C : SpecialOrthogonalGroup n),
      finrank ℝ K = 3 ∧ C ∈ N ∧ C ≠ 1 ∧
        ∀ x ∈ Kᗮ, isometryHom n C x = x := by
  letI : Nonempty (Fin n) := ⟨⟨0, by omega⟩⟩
  obtain ⟨A, hA, hAne⟩ := N.bot_or_exists_ne_one.resolve_left hne
  let f := isometryHom n A
  have hfne : f ≠ 1 := by
    intro h
    apply hAne
    apply isometryHom_injective n
    simpa only [map_one] using h
  have hodd' : Odd (finrank ℝ (Vec n)) := by simpa [Vec] using hodd
  obtain ⟨v, hv, hcne, _, hdim, hfix⟩ :=
    exists_nontrivial_plane_commutator f hodd' (isometryHom_det A) hfne
  let B := toSpecialOrthogonal (ℝ ∙ v).reflection
    (det_lineReflection_of_odd v hv hodd')
  let C := A * B * A⁻¹ * B⁻¹
  have hC : C ∈ N := by
    have hconj := (inferInstance : N.Normal).conj_mem A⁻¹ (N.inv_mem hA) B
    simpa only [C, mul_assoc] using N.mul_mem hA hconj
  have hCf : isometryHom n C = lineCommutator f v := by
    simp only [C, map_mul, map_inv, B, isometryHom_toSpecialOrthogonal,
      lineCommutator, Submodule.reflection_inv, f]
  obtain ⟨K, hK, hKdim⟩ := exists_superspace_finrank
    ((ℝ ∙ v) ⊔ (ℝ ∙ f v) : Submodule ℝ (Vec n)) 3 (by omega)
      (by simpa [Vec] using hn)
  refine ⟨K, C, hKdim, hC, ?_, ?_⟩
  · intro h
    apply hcne
    rw [← hCf, h, map_one]
  · intro x hx
    rw [hCf]
    exact hfix x (Submodule.orthogonal_le hK hx)

/-- SO(3) simplicity turns one nonidentity supported element of a normal
subgroup into an entire embedded SO(3). The premise is discharged by the
independent three-dimensional theorem at the final assembly site. -/
theorem exists_threePlane_range_le_of_odd
    (hSO3 : ∀ M : Subgroup (SpecialOrthogonalGroup 3), M.Normal → M ≠ ⊥ → M = ⊤)
    {n : ℕ} (hn : 3 ≤ n) (hodd : Odd n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal] (hne : N ≠ ⊥) :
    ∃ (K : Submodule ℝ (Vec n)) (b : OrthonormalBasis (Fin 3) ℝ K),
      (embed b).range ≤ N := by
  obtain ⟨K, C, hKdim, hC, hCne, hfix⟩ := exists_supported_member_of_odd hn hodd N hne
  let b : OrthonormalBasis (Fin 3) ℝ K :=
    (stdOrthonormalBasis ℝ K).reindex (finCongr hKdim)
  have hCrange : C ∈ (embed b).range := (mem_range_embed_iff b C).mpr hfix
  obtain ⟨D, hDC⟩ := hCrange
  have hD : D ∈ N.comap (embed b) := by
    change embed b D ∈ N
    rwa [hDC]
  have hcomap : N.comap (embed b) ≠ ⊥ := by
    intro he
    have hd1 : D = 1 := by simpa [he] using hD
    apply hCne
    rw [← hDC, hd1, map_one]
  have htop := hSO3 (N.comap (embed b)) inferInstance hcomap
  refine ⟨K, b, ?_⟩
  rintro x ⟨D, rfl⟩
  change D ∈ N.comap (embed b)
  rw [htop]
  trivial

/-- All k-dimensional rotation subgroups generate SO(n) for k ≥ 2, because every pair
of hyperplane reflections is supported on a subspace of dimension at most two. -/
theorem eq_top_of_all_range_le {n k : ℕ} (hk : 2 ≤ k) (hkn : k ≤ n)
    (N : Subgroup (SpecialOrthogonalGroup n))
    (hplanes : ∀ (K : Submodule ℝ (Vec n)) (b : OrthonormalBasis (Fin k) ℝ K),
      (embed b).range ≤ N) : N = ⊤ := by
  classical
  apply eq_top_of_reflectionPair_mem N
  intro v w hv hw
  have hdim : finrank ℝ ((ℝ ∙ v) ⊔ (ℝ ∙ w) : Submodule ℝ (Vec n)) ≤ 2 := by
    have h := finrank_span_finset_le_card (R := ℝ) ({v, w} : Finset (Vec n))
    have he : Submodule.span ℝ (↑({v, w} : Finset (Vec n)) : Set (Vec n)) =
        (ℝ ∙ v) ⊔ (ℝ ∙ w) := by
      simp [Submodule.span_insert, Finset.coe_insert, Finset.coe_singleton]
    change finrank ℝ (Submodule.span ℝ (↑({v, w} : Finset (Vec n)) : Set (Vec n))) ≤ _ at h
    rw [he] at h
    exact h.trans (Finset.card_insert_le _ _ |>.trans (by simp))
  obtain ⟨K, hK, hKdim⟩ := exists_superspace_finrank
    ((ℝ ∙ v) ⊔ (ℝ ∙ w) : Submodule ℝ (Vec n)) k (by omega)
      (by simpa [Vec] using hkn)
  let b : OrthonormalBasis (Fin k) ℝ K :=
    (stdOrthonormalBasis ℝ K).reindex (finCongr hKdim)
  apply hplanes K b
  apply (mem_range_embed_iff b _).mpr
  intro x hx
  have hvx : x ∈ (ℝ ∙ v)ᗮ := Submodule.orthogonal_le (le_sup_left.trans hK) hx
  have hwx : x ∈ (ℝ ∙ w)ᗮ := Submodule.orthogonal_le (le_sup_right.trans hK) hx
  have he : isometryHom n (reflectionPair v w hv hw) =
      (ℝ ∙ v)ᗮ.reflection * (ℝ ∙ w)ᗮ.reflection := by
    apply matrixHom_injective n
    rw [matrixHom_isometryHom, map_mul]
    rfl
  rw [he]
  change (ℝ ∙ v)ᗮ.reflection ((ℝ ∙ w)ᗮ.reflection x) = x
  rw [Submodule.reflection_mem_subspace_eq_self hwx,
    Submodule.reflection_mem_subspace_eq_self hvx]

/-- Specialization of generation to three-dimensional subspaces. -/
theorem eq_top_of_all_threePlane_range_le {n : ℕ} (hn : 3 ≤ n)
    (N : Subgroup (SpecialOrthogonalGroup n))
    (hplanes : ∀ (K : Submodule ℝ (Vec n)) (b : OrthonormalBasis (Fin 3) ℝ K),
      (embed b).range ≤ N) : N = ⊤ :=
  eq_top_of_all_range_le (by decide) hn N hplanes

/-- A normal subgroup containing all rotations on one subspace of dimension
at least two is the whole special orthogonal group. -/
theorem eq_top_of_range_le {n k : ℕ} {K : Submodule ℝ (Vec n)} (hk : 2 ≤ k)
    (b : OrthonormalBasis (Fin k) ℝ K)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal]
    (hK : (embed b).range ≤ N) : N = ⊤ := by
  have hdim : finrank ℝ K = k := by
    simpa using Module.finrank_eq_card_basis b.toBasis
  have hkn : k ≤ n := by
    have h := K.finrank_le
    simpa [Vec, hdim] using h
  apply eq_top_of_all_range_le hk hkn N
  intro L bL
  exact range_le_of_normal b bL N hK

/-- Every nontrivial normal subgroup of SO(n) is all of SO(n) for odd n ≥ 3,
using the independent simplicity theorem for SO(3) as the base case. -/
theorem normal_eq_top_of_odd
    (hSO3 : ∀ M : Subgroup (SpecialOrthogonalGroup 3), M.Normal → M ≠ ⊥ → M = ⊤)
    {n : ℕ} (hn : 3 ≤ n) (hodd : Odd n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal] (hne : N ≠ ⊥) : N = ⊤ := by
  obtain ⟨K, b, hK⟩ := exists_threePlane_range_le_of_odd hSO3 hn hodd N hne
  exact eq_top_of_range_le (by decide : 2 ≤ 3) b N hK

/-- In even dimension, a noncommuting pair with the second map fixing both
`v` and `A⁻¹ v` produces a nonidentity normal-subgroup element in an odd-dimensional
vector stabilizer. Odd simplicity and range generation then give the whole group. -/
theorem eq_top_of_noncommuting_fixed_pair
    (hSO3 : ∀ M : Subgroup (SpecialOrthogonalGroup 3), M.Normal → M ≠ ⊥ → M = ⊤)
    {n : ℕ} (hn : 6 ≤ n) (heven : Even n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal]
    (A : SpecialOrthogonalGroup n) (hA : A ∈ N)
    (v : Vec n) (hv : v ≠ 0) (B : SpecialOrthogonalGroup n)
    (hBv : isometryHom n B v = v)
    (hBAv : isometryHom n B ((isometryHom n A).symm v) = (isometryHom n A).symm v)
    (hne : A * B ≠ B * A) : N = ⊤ := by
  let C := A * B * A⁻¹ * B⁻¹
  have hC : C ∈ N := by
    have hconj := (inferInstance : N.Normal).conj_mem A⁻¹ (N.inv_mem hA) B
    simpa only [C, mul_assoc] using N.mul_mem hA hconj
  have hCne : C ≠ 1 := by
    intro h
    exact hne (mul_inv_eq_iff_eq_mul.mp (mul_inv_eq_one.mp h))
  have hCv : isometryHom n C v = v := by
    have hBinv : (isometryHom n B).symm v = v := by
      apply (isometryHom n B).injective
      simp only [LinearIsometryEquiv.apply_symm_apply, hBv]
    have hmap : isometryHom n C =
        isometryHom n A * isometryHom n B * (isometryHom n A)⁻¹ *
          (isometryHom n B)⁻¹ := by simp only [C, map_mul, map_inv]
    rw [hmap]
    change isometryHom n A (isometryHom n B
      ((isometryHom n A).symm ((isometryHom n B).symm v))) = v
    rw [hBinv, hBAv, LinearIsometryEquiv.apply_symm_apply]
  have hdim : finrank ℝ (ℝ ∙ v)ᗮ = n - 1 := by
    have hd := Submodule.finrank_add_finrank_orthogonal (ℝ ∙ v)
    rw [finrank_span_singleton hv] at hd
    have he : finrank ℝ (Vec n) = n := by simp [Vec]
    rw [he] at hd
    omega
  let b : OrthonormalBasis (Fin (n - 1)) ℝ (ℝ ∙ v)ᗮ :=
    (stdOrthonormalBasis ℝ (ℝ ∙ v)ᗮ).reindex (finCongr hdim)
  obtain ⟨D, hDC⟩ := (mem_range_embed_orthogonal_singleton_iff v b C).mpr hCv
  have hD : D ∈ N.comap (embed b) := by
    change embed b D ∈ N
    rwa [hDC]
  have hcomap : N.comap (embed b) ≠ ⊥ := by
    intro h
    have hd1 : D = 1 := by simpa [h] using hD
    apply hCne
    rw [← hDC, hd1, map_one]
  have hodd : Odd (n - 1) := by
    obtain ⟨q, hq⟩ := heven
    exact ⟨q - 1, by omega⟩
  have htop := normal_eq_top_of_odd hSO3 (by omega : 3 ≤ n - 1) hodd
    (N.comap (embed b)) hcomap
  apply eq_top_of_range_le (by omega : 2 ≤ n - 1) b N
  rintro x ⟨D, rfl⟩
  change D ∈ N.comap (embed b)
  rw [htop]
  trivial

/-- Every normal subgroup of SO(n), n ≥ 5, is central or is the whole group.
This is an abstract subgroup result; no closedness or connectedness is assumed. -/
theorem normal_le_center_or_eq_top
    (hSO3 : ∀ M : Subgroup (SpecialOrthogonalGroup 3), M.Normal → M ≠ ⊥ → M = ⊤)
    {n : ℕ} (hn : 5 ≤ n) (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal] :
    N ≤ Subgroup.center (SpecialOrthogonalGroup n) ∨ N = ⊤ := by
  by_cases hcentral : N ≤ Subgroup.center (SpecialOrthogonalGroup n)
  · exact Or.inl hcentral
  right
  rcases Nat.even_or_odd n with heven | hodd
  · have hn6 : 6 ≤ n := by
      obtain ⟨q, hq⟩ := heven
      omega
    have hex : ∃ A, A ∈ N ∧ A ∉ Subgroup.center (SpecialOrthogonalGroup n) := by
      by_contra h
      apply hcentral
      intro A hA
      by_contra hnot
      exact h ⟨A, hA, hnot⟩
    obtain ⟨A, hA, hnot⟩ := hex
    have hscalar : ¬ ∃ μ : ℝ, A.val = μ • (1 : Matrix (Fin n) (Fin n) ℝ) := by
      intro hs
      exact hnot ((SpecialOrthogonalCenter.mem_center_iff_scalar (by omega) A).mpr hs)
    obtain ⟨v, hv, B, hBv, hBAv, hcomm⟩ :=
      SpecialOrthogonalStabilizer.exists_noncommuting_fixed_pair hn6 heven A hscalar
    exact eq_top_of_noncommuting_fixed_pair hSO3 hn6 heven N A hA v hv B hBv hBAv hcomm
  · apply normal_eq_top_of_odd hSO3 (by omega) hodd N
    intro hbot
    apply hcentral
    simp only [hbot, bot_le]

/-- Connected normal subgroups of SO(n), n ≥ 5, are trivial or the whole group.
The finite central case is removed by connectedness; the SO(3) base theorem is
supplied independently at the original statement's assembly site. -/
theorem connected_normal_eq_bot_or_top
    (hSO3 : ∀ M : Subgroup (SpecialOrthogonalGroup 3), M.Normal → M ≠ ⊥ → M = ⊤)
    {n : ℕ} (hn : 5 ≤ n) (N : Subgroup (SpecialOrthogonalGroup n))
    [N.Normal] [ConnectedSpace N] : N = ⊥ ∨ N = ⊤ := by
  rcases normal_le_center_or_eq_top hSO3 hn N with hc | ht
  · exact Or.inl (SpecialOrthogonalCenter.connected_eq_bot_of_le_center (by omega) N hc)
  · exact Or.inr ht

#check connected_normal_eq_bot_or_top

assert_pure_kernel exists_supported_member_of_odd
assert_pure_kernel normal_le_center_or_eq_top
assert_pure_kernel connected_normal_eq_bot_or_top
assert_pure_kernel eq_top_of_range_le
assert_pure_kernel normal_eq_top_of_odd
assert_pure_kernel eq_top_of_noncommuting_fixed_pair
assert_pure_kernel eq_top_of_all_threePlane_range_le
assert_pure_kernel eq_top_of_all_range_le
assert_pure_kernel exists_threePlane_range_le_of_odd

end NormalSubgroup

end PhysProof.SpecialOrthogonalNormal

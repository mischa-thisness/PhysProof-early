/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.

Extension by identity of orthogonal maps on a subspace, including the
faithful embedding, determinant, and image characterization.
-/

import PhysProof.Algebra.LieGroup.SpecialOrthogonalReflections
import Mathlib.Analysis.InnerProductSpace.ProdL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof.SpecialOrthogonalSubspace

open Module Submodule

section Extension

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

/-- Extend an orthogonal map on `K` by identity on its orthogonal complement.
This is the faithful subgroup embedding underlying rotations supported on K. -/
def extend (K : Submodule ℝ E) : (K ≃ₗᵢ[ℝ] K) →* (E ≃ₗᵢ[ℝ] E) where
  toFun f := (K.orthogonalDecomposition.trans
    (LinearIsometryEquiv.withLpProdCongr 2 f (LinearIsometryEquiv.refl ℝ Kᗮ))).trans
    K.orthogonalDecomposition.symm
  map_one' := by
    ext x
    simp [LinearIsometryEquiv.withLpProdCongr_apply]
  map_mul' f g := by
    ext x
    simp only [LinearIsometryEquiv.trans_apply, LinearIsometryEquiv.coe_mul,
      Function.comp_apply, LinearIsometryEquiv.apply_symm_apply]
    rfl

/-- Explicit action of extension by identity in the orthogonal decomposition. -/
theorem extend_apply (K : Submodule ℝ E) (f : K ≃ₗᵢ[ℝ] K) (x : E) :
    extend K f x = (f (K.orthogonalProjection x) : E) +
      (Kᗮ.orthogonalProjection x : E) := by
  simp [extend, Submodule.orthogonalDecomposition_apply,
    LinearIsometryEquiv.withLpProdCongr_apply]

/-- The extension agrees with the original map on its subspace. -/
@[simp] theorem extend_apply_mem (K : Submodule ℝ E) (f : K ≃ₗᵢ[ℝ] K) (x : K) :
    extend K f x = (f x : E) := by
  rw [extend_apply]
  simp [Submodule.orthogonalProjection_mem_subspace_eq_self,
    Submodule.orthogonalProjection_mem_subspace_orthogonalComplement_eq_zero]

/-- The extension fixes the orthogonal complement pointwise. -/
theorem extend_apply_orthogonal (K : Submodule ℝ E) (f : K ≃ₗᵢ[ℝ] K)
    (x : E) (hx : x ∈ Kᗮ) : extend K f x = x := by
  rw [extend_apply]
  have hk : K.orthogonalProjection x = 0 :=
    Submodule.orthogonalProjection_mem_subspace_orthogonalComplement_eq_zero hx
  have ho : Kᗮ.orthogonalProjection x = ⟨x, hx⟩ :=
    Submodule.orthogonalProjection_mem_subspace_eq_self ⟨x, hx⟩
  rw [hk, ho]
  simp

/-- Extension by identity is faithful. -/
theorem extend_injective (K : Submodule ℝ E) : Function.Injective (extend K) := by
  intro f g h
  ext x
  simpa using congr_arg (fun e : E ≃ₗᵢ[ℝ] E => e (x : E)) h

/-- Orthogonal maps agreeing on a subspace and its orthogonal complement agree everywhere. -/
theorem ext_of_subspace_orthogonal (K : Submodule ℝ E) (f g : E ≃ₗᵢ[ℝ] E)
    (hK : ∀ x ∈ K, f x = g x) (hKo : ∀ x ∈ Kᗮ, f x = g x) : f = g := by
  ext x
  obtain ⟨y, hy, z, hz, rfl⟩ := K.exists_add_mem_mem_orthogonal x
  rw [map_add, map_add, hK y hy, hKo z hz]

/-- Fixing K⊥ forces preservation of K, since inner products are preserved. -/
theorem map_mem_of_fix_orthogonal (K : Submodule ℝ E) (g : E ≃ₗᵢ[ℝ] E)
    (hg : ∀ x ∈ Kᗮ, g x = x) (x : E) (hx : x ∈ K) : g x ∈ K := by
  rw [← K.orthogonal_orthogonal]
  intro y hy
  rw [← hg y hy, g.inner_map_map]
  simpa only [real_inner_comm] using (K.mem_orthogonal y).mp hy x hx

omit [FiniteDimensional ℝ E] in
/-- The inverse also fixes the same orthogonal complement. -/
theorem symm_fix_orthogonal (K : Submodule ℝ E) (g : E ≃ₗᵢ[ℝ] E)
    (hg : ∀ x ∈ Kᗮ, g x = x) : ∀ x ∈ Kᗮ, g.symm x = x := by
  intro x hx
  calc
    g.symm x = g.symm (g x) := congr_arg g.symm (hg x hx).symm
    _ = x := g.symm_apply_apply x

/-- Restrict an ambient orthogonal map fixing K⊥ to an orthogonal map on K. -/
def restrict (K : Submodule ℝ E) (g : E ≃ₗᵢ[ℝ] E)
    (hg : ∀ x ∈ Kᗮ, g x = x) : K ≃ₗᵢ[ℝ] K where
  toFun x := ⟨g x, map_mem_of_fix_orthogonal K g hg x x.prop⟩
  invFun x := ⟨g.symm x, map_mem_of_fix_orthogonal K g.symm
    (symm_fix_orthogonal K g hg) x x.prop⟩
  left_inv x := by ext; exact g.symm_apply_apply x
  right_inv x := by ext; exact g.apply_symm_apply x
  map_add' x y := by ext; exact g.map_add x y
  map_smul' r x := by ext; exact g.map_smul r x
  norm_map' x := g.norm_map x

/-- Extending a restricted map recovers the original map exactly. -/
@[simp] theorem extend_restrict (K : Submodule ℝ E) (g : E ≃ₗᵢ[ℝ] E)
    (hg : ∀ x ∈ Kᗮ, g x = x) : extend K (restrict K g hg) = g := by
  apply ext_of_subspace_orthogonal K
  · intro x hx
    exact extend_apply_mem K (restrict K g hg) ⟨x, hx⟩
  · intro x hx
    rw [extend_apply_orthogonal K _ x hx, hg x hx]

/-- The image of extension is exactly the pointwise stabilizer of K⊥. -/
theorem exists_extend_iff (K : Submodule ℝ E) (g : E ≃ₗᵢ[ℝ] E) :
    (∃ f : K ≃ₗᵢ[ℝ] K, extend K f = g) ↔ ∀ x ∈ Kᗮ, g x = x := by
  constructor
  · rintro ⟨f, rfl⟩
    exact extend_apply_orthogonal K f
  · intro hg
    exact ⟨restrict K g hg, extend_restrict K g hg⟩

/-- Extending by identity does not change the determinant. -/
theorem det_extend (K : Submodule ℝ E) (f : K ≃ₗᵢ[ℝ] K) :
    LinearMap.det (extend K f).toLinearMap = LinearMap.det f.toLinearMap := by
  let e := K.prodEquivOfIsCompl Kᗮ K.isCompl_orthogonal_of_hasOrthogonalProjection
  have hmap : (extend K f).toLinearMap =
      e.toLinearMap ∘ₗ (f.toLinearMap.prodMap (LinearMap.id : Kᗮ →ₗ[ℝ] Kᗮ)) ∘ₗ
        e.symm.toLinearMap := by
    ext x
    rfl
  rw [hmap, LinearMap.det_conj, LinearMap.det_prodMap]
  simp

end Extension

section Transport

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NormedAddCommGroup F] [InnerProductSpace ℝ F]
  [FiniteDimensional ℝ F]

/-- Extension by identity commutes with orthogonal change of ambient coordinates.
The subspace map transports the original action, while the ambient map transports
its pointwise-fixed orthogonal complement. -/
theorem extend_conjugate (K : Submodule ℝ E) (e : E ≃ₗᵢ[ℝ] F)
    (f : K ≃ₗᵢ[ℝ] K) :
    extend (K.map e.toLinearMap)
      (((LinearIsometryEquiv.submoduleMap K e).symm.trans f).trans
        (LinearIsometryEquiv.submoduleMap K e)) =
      (e.symm.trans (extend K f)).trans e := by
  let eK := LinearIsometryEquiv.submoduleMap K e
  apply ext_of_subspace_orthogonal (K.map e.toLinearMap)
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := Submodule.mem_map.mp hx
    have h := extend_apply_mem (K.map e.toLinearMap)
      ((eK.symm.trans f).trans eK) (eK ⟨y, hy⟩)
    change extend (K.map e.toLinearMap) _ (e y) =
      e (f (eK.symm (eK ⟨y, hy⟩))) at h
    rw [eK.symm_apply_apply] at h
    change extend (K.map e.toLinearMap) _ (e y) = e (extend K f (e.symm (e y)))
    rw [e.symm_apply_apply]
    exact h.trans (congr_arg e (extend_apply_mem K f ⟨y, hy⟩).symm)
  · intro x hx
    refine (extend_apply_orthogonal (K.map e.toLinearMap)
      ((eK.symm.trans f).trans eK) x hx).trans ?_
    rw [← K.map_orthogonal_equiv e] at hx
    obtain ⟨y, hy, rfl⟩ := Submodule.mem_map.mp hx
    simp [LinearIsometryEquiv.trans_apply, extend_apply_orthogonal K f y hy]

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] in
/-- Conjugation transports the pointwise stabilizer of an orthogonal complement. -/
theorem fix_orthogonal_conjugate_iff (K : Submodule ℝ E) (L : Submodule ℝ F)
    (e : E ≃ₗᵢ[ℝ] F) (he : K.map e.toLinearMap = L) (g : E ≃ₗᵢ[ℝ] E) :
    (∀ x ∈ Lᗮ, ((e.symm.trans g).trans e) x = x) ↔
      ∀ x ∈ Kᗮ, g x = x := by
  constructor
  · intro h x hx
    have hex : e x ∈ Lᗮ := by
      rw [← he, ← K.map_orthogonal_equiv e]
      exact ⟨x, hx, rfl⟩
    have hg := h (e x) hex
    apply e.injective
    simpa only [LinearIsometryEquiv.trans_apply, e.symm_apply_apply] using hg
  · intro h x hx
    rw [← he, ← K.map_orthogonal_equiv e] at hx
    obtain ⟨y, hy, rfl⟩ := Submodule.mem_map.mp hx
    change e (g (e.symm (e y))) = e y
    rw [e.symm_apply_apply, h y hy]

end Transport

section SubspaceTransport

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

/-- Equal-dimensional Euclidean subspaces are carried to each other by an
ambient orthogonal map. The orientation can subsequently be corrected while
preserving the source subspace. -/
theorem exists_isometry_map (K L : Submodule ℝ E)
    (h : finrank ℝ K = finrank ℝ L) :
    ∃ e : E ≃ₗᵢ[ℝ] E, K.map e.toLinearMap = L := by
  let eKL : K ≃ₗᵢ[ℝ] L := (stdOrthonormalBasis ℝ K).repr.trans
    ((stdOrthonormalBasis ℝ L).reindex (finCongr h.symm)).repr.symm
  let f : K →ₗᵢ[ℝ] E := L.subtypeₗᵢ.comp eKL.toLinearIsometry
  let e : E ≃ₗᵢ[ℝ] E := f.extend.toLinearIsometryEquiv rfl
  refine ⟨e, ?_⟩
  ext x
  constructor
  · rintro ⟨y, hy, rfl⟩
    change f.extend y ∈ L
    rw [show f.extend y = f ⟨y, hy⟩ from f.extend_apply ⟨y, hy⟩]
    exact (eKL ⟨y, hy⟩).prop
  · intro hx
    refine ⟨eKL.symm ⟨x, hx⟩, (eKL.symm ⟨x, hx⟩).prop, ?_⟩
    change f.extend (eKL.symm ⟨x, hx⟩) = x
    rw [f.extend_apply]
    change (eKL (eKL.symm ⟨x, hx⟩) : E) = x
    rw [eKL.apply_symm_apply]

omit [FiniteDimensional ℝ E] in
/-- A hyperplane reflection with normal in K preserves K as a subspace.
This corrects orientation without changing the transported subspace. -/
theorem map_reflection_eq_self_of_mem (K : Submodule ℝ E) (v : E) (hv : v ∈ K) :
    K.map ((ℝ ∙ v)ᗮ.reflection.toLinearMap) = K := by
  have hpres (x : E) (hx : x ∈ K) : (ℝ ∙ v)ᗮ.reflection x ∈ K := by
    rw [Submodule.reflection_orthogonal_apply, Submodule.reflection_singleton_apply]
    exact K.neg_mem (K.sub_mem (K.toAddSubgroup.nsmul_mem (K.smul_mem _ hv) 2) hx)
  ext x
  constructor
  · rintro ⟨y, hy, rfl⟩
    exact hpres y hy
  · intro hx
    exact ⟨(ℝ ∙ v)ᗮ.reflection x, hpres x hx,
      Submodule.reflection_reflection _ x⟩

end SubspaceTransport

section Orientation

open SpecialOrthogonalReflections

/-- Equal-dimensional Euclidean subspaces admit an orientation-preserving
ambient orthogonal transporter. This concerns subgroup ranges, and does not
claim every orthogonal conjugation is an inner SO(n) automorphism. -/
theorem exists_special_isometry_map {n : ℕ} (K L : Submodule ℝ (Vec n))
    (h : finrank ℝ K = finrank ℝ L) :
    ∃ e : Vec n ≃ₗᵢ[ℝ] Vec n,
      K.map e.toLinearMap = L ∧ LinearMap.det e.toLinearMap = 1 := by
  by_cases hK : K = ⊥
  · have hLdim : finrank ℝ L = 0 := h.symm.trans (by rw [hK, finrank_bot])
    have hL : L = ⊥ := Submodule.finrank_eq_zero.mp hLdim
    refine ⟨LinearIsometryEquiv.refl ℝ _, ?_, ?_⟩
    · simp [hK, hL]
    · exact LinearMap.det_id
  obtain ⟨e, he⟩ := exists_isometry_map K L h
  have hd : LinearMap.det e.toLinearMap = 1 ∨ LinearMap.det e.toLinearMap = -1 := by
    have ht := congr_arg Matrix.det (matrixHom_orthogonal e)
    simp only [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one, matrixHom_det] at ht
    exact sq_eq_one_iff.mp (by simpa only [pow_two] using ht)
  rcases hd with hd | hd
  · exact ⟨e, he, hd⟩
  obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hK
  let q := (ℝ ∙ v)ᗮ.reflection
  have hq : K.map q.toLinearMap = K := map_reflection_eq_self_of_mem K v hv
  have hqd : LinearMap.det q.toLinearMap = -1 := by
    rw [← matrixHom_det]
    exact reflectionMatrix_det hv0
  refine ⟨q.trans e, ?_, ?_⟩
  · change K.map (e.toLinearMap ∘ₗ q.toLinearMap) = L
    rw [Submodule.map_comp, hq, he]
  · change LinearMap.det (e.toLinearMap ∘ₗ q.toLinearMap) = 1
    rw [LinearMap.det_comp, hd, hqd]
    norm_num

end Orientation

section ConcreteEmbedding

open SpecialOrthogonalReflections

variable {n k : ℕ} {K : Submodule ℝ (Vec n)}

/-- Change coordinates from Euclidean space to a subspace orthonormal basis. -/
def inBasis (b : OrthonormalBasis (Fin k) ℝ K) :
    (Vec k ≃ₗᵢ[ℝ] Vec k) →* (K ≃ₗᵢ[ℝ] K) where
  toFun e := (b.repr.trans e).trans b.repr.symm
  map_one' := by
    apply LinearIsometryEquiv.ext
    intro x
    exact b.repr.symm_apply_apply x
  map_mul' e f := by
    ext x
    simp only [LinearIsometryEquiv.trans_apply, LinearIsometryEquiv.coe_mul,
      Function.comp_apply, LinearIsometryEquiv.apply_symm_apply]

theorem inBasis_injective (b : OrthonormalBasis (Fin k) ℝ K) :
    Function.Injective (inBasis b) := by
  intro e f h
  apply LinearIsometryEquiv.ext
  intro x
  have hx := congrArg (fun g : K ≃ₗᵢ[ℝ] K => b.repr (g (b.repr.symm x))) h
  simpa [inBasis] using hx

/-- Orthonormal change of basis preserves determinant. -/
theorem det_inBasis (b : OrthonormalBasis (Fin k) ℝ K) (e : Vec k ≃ₗᵢ[ℝ] Vec k) :
    LinearMap.det (inBasis b e).toLinearMap = LinearMap.det e.toLinearMap := by
  change LinearMap.det (b.repr.symm.toLinearEquiv.toLinearMap ∘ₗ e.toLinearMap ∘ₗ
    b.repr.symm.toLinearEquiv.symm.toLinearMap) = _
  exact LinearMap.det_conj _ _

/-- Faithful inclusion of SO(k) acting on K and fixing K⊥ pointwise. -/
def embed (b : OrthonormalBasis (Fin k) ℝ K) :
    SpecialOrthogonalGroup k →* SpecialOrthogonalGroup n where
  toFun A := toSpecialOrthogonal (extend K (inBasis b (isometryHom k A))) (by
    rw [det_extend, det_inBasis, isometryHom_det])
  map_one' := by
    apply isometryHom_injective n
    simp only [isometryHom_toSpecialOrthogonal, map_one]
  map_mul' A B := by
    apply isometryHom_injective n
    simp only [isometryHom_toSpecialOrthogonal, map_mul]

@[simp] theorem isometryHom_embed (b : OrthonormalBasis (Fin k) ℝ K)
    (A : SpecialOrthogonalGroup k) :
    isometryHom n (embed b A) = extend K (inBasis b (isometryHom k A)) := by
  simp only [embed, MonoidHom.coe_mk, OneHom.coe_mk, isometryHom_toSpecialOrthogonal]

/-- The concrete inclusion has trivial kernel. -/
theorem embed_injective (b : OrthonormalBasis (Fin k) ℝ K) :
    Function.Injective (embed b) := by
  intro A B h
  apply isometryHom_injective k
  apply inBasis_injective b
  apply extend_injective K
  simpa only [isometryHom_embed] using congrArg (isometryHom n) h

/-- Exact range of the concrete inclusion: no orientation condition is lost
on restriction, since the map is identity on the orthogonal complement. -/
theorem mem_range_embed_iff (b : OrthonormalBasis (Fin k) ℝ K)
    (A : SpecialOrthogonalGroup n) :
    A ∈ (embed b).range ↔ ∀ x ∈ Kᗮ, isometryHom n A x = x := by
  constructor
  · rintro ⟨B, rfl⟩
    rw [isometryHom_embed]
    exact extend_apply_orthogonal K _
  · intro hA
    let f := restrict K (isometryHom n A) hA
    have hf : LinearMap.det f.toLinearMap = 1 := by
      rw [← det_extend K f, show extend K f = isometryHom n A from extend_restrict K _ hA]
      exact isometryHom_det A
    let g : Vec k ≃ₗᵢ[ℝ] Vec k := (b.repr.symm.trans f).trans b.repr
    have hg : LinearMap.det g.toLinearMap = 1 := by
      change LinearMap.det (b.repr.toLinearEquiv.toLinearMap ∘ₗ f.toLinearMap ∘ₗ
        b.repr.toLinearEquiv.symm.toLinearMap) = 1
      rw [LinearMap.det_conj, hf]
    refine ⟨toSpecialOrthogonal g hg, ?_⟩
    apply isometryHom_injective n
    rw [isometryHom_embed, isometryHom_toSpecialOrthogonal]
    have hgf : inBasis b g = f := by
      ext x
      simp [inBasis, g]
    rw [hgf]
    exact extend_restrict K _ hA

/-- Concrete conjugation transports the embedded subgroup exactly. -/
theorem conjugate_mem_range_embed_iff {L : Submodule ℝ (Vec n)}
    (bK : OrthonormalBasis (Fin k) ℝ K) (bL : OrthonormalBasis (Fin k) ℝ L)
    (V : SpecialOrthogonalGroup n)
    (hV : K.map (isometryHom n V).toLinearMap = L) (A : SpecialOrthogonalGroup n) :
    V * A * V⁻¹ ∈ (embed bL).range ↔ A ∈ (embed bK).range := by
  rw [mem_range_embed_iff, mem_range_embed_iff]
  simp only [map_mul, map_inv]
  exact fix_orthogonal_conjugate_iff K L (isometryHom n V) hV (isometryHom n A)

/-- Equal-dimensional rotation subgroups are conjugate inside SO(n), with an
orientation-corrected transporter, independently of the chosen subspace bases. -/
theorem exists_conjugating_ranges {L : Submodule ℝ (Vec n)}
    (bK : OrthonormalBasis (Fin k) ℝ K) (bL : OrthonormalBasis (Fin k) ℝ L) :
    ∃ V : SpecialOrthogonalGroup n, ∀ A : SpecialOrthogonalGroup n,
      V * A * V⁻¹ ∈ (embed bL).range ↔ A ∈ (embed bK).range := by
  have hdim : finrank ℝ K = finrank ℝ L := by
    rw [Module.finrank_eq_card_basis bK.toBasis, Module.finrank_eq_card_basis bL.toBasis]
  obtain ⟨e, he, hd⟩ := exists_special_isometry_map K L hdim
  refine ⟨toSpecialOrthogonal e hd, ?_⟩
  intro A
  apply conjugate_mem_range_embed_iff bK bL
  simpa only [isometryHom_toSpecialOrthogonal] using he

/-- A normal subgroup containing the rotations of one k-plane contains
those of every k-plane. The transporter lies in SO(n), not merely O(n). -/
theorem range_le_of_normal {L : Submodule ℝ (Vec n)}
    (bK : OrthonormalBasis (Fin k) ℝ K) (bL : OrthonormalBasis (Fin k) ℝ L)
    (N : Subgroup (SpecialOrthogonalGroup n)) [hN : N.Normal]
    (hK : (embed bK).range ≤ N) : (embed bL).range ≤ N := by
  obtain ⟨V, hV⟩ := exists_conjugating_ranges bK bL
  intro A hA
  have hc : V⁻¹ * A * V ∈ (embed bK).range := (hV _).mp (by
    simpa only [mul_assoc, mul_inv_cancel_left, mul_inv_cancel, mul_one] using hA)
  have hn := hN.conj_mem _ (hK hc) V
  simpa only [mul_assoc, mul_inv_cancel_left, mul_inv_cancel, mul_one] using hn

/-- For a hyperplane, the image is precisely the stabilizer of its normal vector. -/
theorem mem_range_embed_orthogonal_singleton_iff (v : Vec n)
    (b : OrthonormalBasis (Fin k) ℝ (ℝ ∙ v)ᗮ) (A : SpecialOrthogonalGroup n) :
    A ∈ (embed b).range ↔ isometryHom n A v = v := by
  rw [mem_range_embed_iff, Submodule.orthogonal_orthogonal]
  constructor
  · intro h
    exact h v (Submodule.mem_span_singleton_self v)
  · intro h x hx
    obtain ⟨r, rfl⟩ := Submodule.mem_span_singleton.mp hx
    rw [map_smul, h]

/-- The vector stabilizer is nontrivial already in SO(3): embed the actual
half-turn -I₂, whose determinant is one and whose matrix is not identity. -/
theorem exists_nontrivial_stabilizer_three (v : Vec 3) (hv : v ≠ 0) :
    ∃ A : SpecialOrthogonalGroup 3, A ≠ 1 ∧ isometryHom 3 A v = v := by
  letI : Fact (finrank ℝ (Vec 3) = 2 + 1) := ⟨by simp [Vec]⟩
  let b : OrthonormalBasis (Fin 2) ℝ (ℝ ∙ v)ᗮ :=
    OrthonormalBasis.fromOrthogonalSpanSingleton 2 hv
  let A : SpecialOrthogonalGroup 2 := ⟨-1, by
    constructor
    · rw [Matrix.transpose_neg, Matrix.transpose_one, neg_mul_neg, one_mul]
    · simp [Matrix.det_neg]⟩
  have hA : A ≠ 1 := by
    intro h
    have h00 := congrArg (fun B : SpecialOrthogonalGroup 2 => B.val 0 0) h
    change (-1 : Matrix (Fin 2) (Fin 2) ℝ) 0 0 = (1 : Matrix (Fin 2) (Fin 2) ℝ) 0 0 at h00
    norm_num at h00
  refine ⟨embed b A, ?_, ?_⟩
  · intro h
    apply hA
    apply embed_injective b
    simpa only [map_one] using h
  · exact (mem_range_embed_orthogonal_singleton_iff v b (embed b A)).mp ⟨A, rfl⟩

example : ∃ A : SpecialOrthogonalGroup 3, A ≠ 1 ∧
    isometryHom 3 A (EuclideanSpace.single (0 : Fin 3) (1 : ℝ)) =
      EuclideanSpace.single (0 : Fin 3) (1 : ℝ) := by
  apply exists_nontrivial_stabilizer_three
  intro h
  have h0 := congrArg (fun v : Vec 3 => v 0) h
  norm_num [PiLp.single_apply] at h0

end ConcreteEmbedding

#check extend
#check exists_extend_iff
#check det_extend
assert_pure_kernel extend
assert_pure_kernel extend_injective
assert_pure_kernel exists_extend_iff
assert_pure_kernel det_extend
assert_pure_kernel extend_conjugate
assert_pure_kernel exists_isometry_map
assert_pure_kernel map_reflection_eq_self_of_mem
assert_pure_kernel exists_special_isometry_map
assert_pure_kernel inBasis
assert_pure_kernel det_inBasis
assert_pure_kernel embed
assert_pure_kernel embed_injective
assert_pure_kernel mem_range_embed_iff
assert_pure_kernel fix_orthogonal_conjugate_iff
assert_pure_kernel conjugate_mem_range_embed_iff
assert_pure_kernel exists_conjugating_ranges
assert_pure_kernel range_le_of_normal
assert_pure_kernel mem_range_embed_orthogonal_singleton_iff
assert_pure_kernel exists_nontrivial_stabilizer_three

end PhysProof.SpecialOrthogonalSubspace

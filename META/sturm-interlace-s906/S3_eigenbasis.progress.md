# S3 — the Hermitian quadratic form in the eigenbasis (probe progress)

- `toEuclideanLin_eigenvectorBasis` (helper) — closed by
  `rw [Matrix.toLpLin_apply, hM.mulVec_eigenvectorBasis i]; apply WithLp.ofLp_injective; ext j;
  exact Complex.real_smul.symm`.
  (`Matrix.toEuclideanLin` is an `abbrev` for `Matrix.toLpLin 2 2`, so the NON-deprecated
  `Matrix.toLpLin_apply` fires on it; every `*_toEuclideanLin_*` rewrite lemma is deprecated
  and emits output, which would break the empty-output success criterion.)
- `inner_eigenvectorBasis_toEuclideanLin` (helper) — closed by
  `rw [← hsym (v i) x, toEuclideanLin_eigenvectorBasis, inner_smul_left]; simp`
  with `hsym := Matrix.isSymmetric_toEuclideanLin_iff.mpr hM`.
- (1) `re_inner_toEuclideanLin_self_eq_sum` — closed by
  `rw [← OrthonormalBasis.sum_inner_mul_inner .., map_sum]; Finset.sum_congr; rw [.., ←
  inner_conj_symm x (v i), mul_left_comm, RCLike.conj_mul]; simp [← Complex.ofReal_pow]`.
- (2) `norm_sq_eq_sum_eigenvectorBasis` — closed by
  `(hM.eigenvectorBasis.sum_sq_norm_inner_right x).symm` (Mathlib had it exactly).
- (3) `finrank_span_eigenvectorBasis_subset` — closed by
  `Set.image_eq_range` + `finrank_span_eq_card (Orthonormal.comp .. |>.linearIndependent)` + `simp`.
- (4) `inner_eq_zero_of_mem_span` — closed by `Submodule.span_le` into
  `LinearMap.ker (innerSL ℂ (v j))` + `OrthonormalBasis.inner_eq_zero`.

USE PROBES (in `S3_use_probe.lean`, all green): the next stage's termwise comparison
(`re⟪x,Mx⟫ < t‖x‖² → ∃ i, λ i < t`, from (1)+(2)) and the support restriction
(`x ∈ span {vᵢ | i ∈ s} → ‖x‖² = ∑_{i∈s} |cᵢ|²`, from (2)+(4)).

import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral

open Finset Matrix Submodule Module

namespace SturmInterlaceS906

/-!
# S3 — the Hermitian quadratic form in the eigenbasis

Four facts about `Matrix.IsHermitian.eigenvectorBasis` that together let the next stage
run the dimension-count half of Cauchy interlacing:

* `re_inner_toEuclideanLin_self_eq_sum` — the Rayleigh expansion `⟪x, Mx⟫ = ∑ λᵢ |cᵢ|²`;
* `norm_sq_eq_sum_eigenvectorBasis` — Parseval `‖x‖² = ∑ |cᵢ|²`;
* `finrank_span_eigenvectorBasis_subset` — `finrank (span {vᵢ | i ∈ s}) = s.card`;
* `inner_eq_zero_of_mem_span` — vectors in that span are orthogonal to `v j` for `j ∉ s`.

Convention note: Mathlib's `inner 𝕜 x y` is CONJUGATE-linear in the FIRST argument
(`EuclideanSpace.inner_eq_star_dotProduct : inner 𝕜 x y = y.ofLp ⬝ᵥ star x.ofLp`), so the
coefficient of `x` along the eigenvector `vᵢ` is `inner ℂ (vᵢ) x`, i.e. the eigenvector goes
on the LEFT.  That is the order used throughout below.
-/

variable {m : ℕ} {M : Matrix (Fin m) (Fin m) ℂ}

/-- `Matrix.toEuclideanLin M` acts on the `i`-th eigenvector by the `i`-th eigenvalue.
This is `Matrix.IsHermitian.mulVec_eigenvectorBasis` transported through `WithLp.toLp`,
with the scalar presented in `ℂ` rather than `ℝ`. -/
theorem toEuclideanLin_eigenvectorBasis (hM : M.IsHermitian) (i : Fin m) :
    Matrix.toEuclideanLin M (hM.eigenvectorBasis i)
      = (hM.eigenvalues i : ℂ) • (hM.eigenvectorBasis i) := by
  rw [Matrix.toLpLin_apply, hM.mulVec_eigenvectorBasis i]
  apply WithLp.ofLp_injective
  ext j
  exact Complex.real_smul.symm

/-- Pulling `M` across the inner product onto an eigenvector scales by the (real) eigenvalue.
Uses symmetry of `toEuclideanLin M`, which is exactly hermiticity of `M`. -/
theorem inner_eigenvectorBasis_toEuclideanLin (hM : M.IsHermitian)
    (x : EuclideanSpace ℂ (Fin m)) (i : Fin m) :
    inner ℂ (hM.eigenvectorBasis i) (Matrix.toEuclideanLin M x)
      = (hM.eigenvalues i : ℂ) * inner ℂ (hM.eigenvectorBasis i) x := by
  have hsym : (Matrix.toEuclideanLin M).IsSymmetric :=
    Matrix.isSymmetric_toEuclideanLin_iff.mpr hM
  rw [← hsym (hM.eigenvectorBasis i) x, toEuclideanLin_eigenvectorBasis hM i, inner_smul_left]
  simp

/-- (1) **Rayleigh expansion.**  The Hermitian quadratic form of `M` at `x`, expanded in the
eigenbasis: a nonnegative-weight combination of the eigenvalues, the weights being the squared
moduli of the eigen-coefficients of `x`. -/
theorem re_inner_toEuclideanLin_self_eq_sum (hM : M.IsHermitian)
    (x : EuclideanSpace ℂ (Fin m)) :
    RCLike.re (inner ℂ x (Matrix.toEuclideanLin M x))
      = ∑ i, hM.eigenvalues i * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := by
  rw [← hM.eigenvectorBasis.sum_inner_mul_inner x (Matrix.toEuclideanLin M x), map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [inner_eigenvectorBasis_toEuclideanLin hM x i, ← inner_conj_symm x (hM.eigenvectorBasis i),
    mul_left_comm, RCLike.conj_mul]
  simp [← Complex.ofReal_pow]

/-- (2) **Parseval** for the eigenvector orthonormal basis: the same weights as in (1) sum to
`‖x‖ ^ 2`.  A wrapper around `OrthonormalBasis.sum_sq_norm_inner_right`. -/
theorem norm_sq_eq_sum_eigenvectorBasis (hM : M.IsHermitian) (x : EuclideanSpace ℂ (Fin m)) :
    ‖x‖ ^ 2 = ∑ i, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
  (hM.eigenvectorBasis.sum_sq_norm_inner_right x).symm

/-- (3) The span of the subfamily `{ vᵢ | i ∈ s }` of the eigenvector basis has
`finrank` exactly `s.card`, because an orthonormal family is linearly independent. -/
theorem finrank_span_eigenvectorBasis_subset (hM : M.IsHermitian) (s : Finset (Fin m)) :
    Module.finrank ℂ (Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m))))
      = s.card := by
  have hli : LinearIndependent ℂ
      (fun i : ((s : Set (Fin m))) =>
        (hM.eigenvectorBasis (i : Fin m) : EuclideanSpace ℂ (Fin m))) :=
    (hM.eigenvectorBasis.orthonormal.comp (Subtype.val) Subtype.val_injective).linearIndependent
  have hr : ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))
      = Set.range (fun i : ((s : Set (Fin m))) =>
        (hM.eigenvectorBasis (i : Fin m) : EuclideanSpace ℂ (Fin m))) :=
    Set.image_eq_range _ _
  rw [hr, finrank_span_eq_card hli]
  simp

/-- (4) A vector in the span of `{ vᵢ | i ∈ s }` has vanishing eigen-coefficient at every
index outside `s`. -/
theorem inner_eq_zero_of_mem_span (hM : M.IsHermitian) {s : Finset (Fin m)} {j : Fin m}
    (hj : j ∉ s) {x : EuclideanSpace ℂ (Fin m)}
    (hx : x ∈ Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))) :
    inner ℂ (hM.eigenvectorBasis j) x = 0 := by
  have hle : Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))
      ≤ LinearMap.ker ((innerSL ℂ (hM.eigenvectorBasis j)) : _ →L[ℂ] ℂ).toLinearMap := by
    rw [Submodule.span_le]
    rintro y ⟨i, hi, rfl⟩
    have hne : j ≠ i := by rintro rfl; exact hj (by simpa using hi)
    simpa using hM.eigenvectorBasis.inner_eq_zero hne
  simpa using hle hx


-- USE PROBE: the next stage's termwise comparison, run against (1)+(2).
example (hM : M.IsHermitian) (t : ℝ) (x : EuclideanSpace ℂ (Fin m))
    (h : RCLike.re (inner ℂ x (Matrix.toEuclideanLin M x)) < t * ‖x‖ ^ 2) :
    ∃ i, hM.eigenvalues i < t := by
  by_contra hc
  push_neg at hc
  rw [re_inner_toEuclideanLin_self_eq_sum hM x, norm_sq_eq_sum_eigenvectorBasis hM x,
    Finset.mul_sum] at h
  have hterm : ∀ i ∈ (Finset.univ : Finset (Fin m)),
      t * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2
        ≤ hM.eigenvalues i * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
    fun i _ => mul_le_mul_of_nonneg_right (hc i) (by positivity)
  exact absurd (Finset.sum_le_sum hterm) (not_le.mpr h)

-- USE PROBE: (3)+(4) — a vector of the span has support inside `s`.
example (hM : M.IsHermitian) (s : Finset (Fin m)) (x : EuclideanSpace ℂ (Fin m))
    (hx : x ∈ Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))) :
    ‖x‖ ^ 2 = ∑ i ∈ s, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := by
  rw [norm_sq_eq_sum_eigenvectorBasis hM x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_span hM hj hx]
  simp

example (hM : M.IsHermitian) (s : Finset (Fin m)) :
    Module.finrank ℂ (Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m))))
      = s.card := finrank_span_eigenvectorBasis_subset hM s

end SturmInterlaceS906

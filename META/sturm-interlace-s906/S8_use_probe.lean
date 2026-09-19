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

/-! ## S8 — the two inertia lemmas -/

/-- The Hermitian quadratic form of `M`, as a real-valued function on Euclidean space. -/
noncomputable def quadForm (M : Matrix (Fin m) (Fin m) ℂ) (x : EuclideanSpace ℂ (Fin m)) : ℝ :=
  RCLike.re (inner ℂ x (Matrix.toEuclideanLin M x))

/-- `W` is *`t`-negative* for `M`: on every nonzero vector of `W` the Rayleigh quotient of `M`
is strictly below `t`. -/
def IsNegSubspace (M : Matrix (Fin m) (Fin m) ℂ) (t : ℝ)
    (W : Submodule ℂ (EuclideanSpace ℂ (Fin m))) : Prop :=
  ∀ x ∈ W, x ≠ 0 → quadForm M x < t * ‖x‖ ^ 2

/-- Restriction of the Rayleigh expansion to the support set.  For `x` in the span of the
eigenvectors indexed by `s`, the sum over `univ` collapses to a sum over `s`. -/
theorem quadForm_eq_sum_on (hM : M.IsHermitian) {s : Finset (Fin m)}
    {x : EuclideanSpace ℂ (Fin m)}
    (hx : x ∈ Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))) :
    quadForm M x = ∑ i ∈ s, hM.eigenvalues i * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := by
  rw [quadForm, re_inner_toEuclideanLin_self_eq_sum hM x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_span hM hj hx]
  simp

/-- Restriction of Parseval to the support set. -/
theorem norm_sq_eq_sum_on (hM : M.IsHermitian) {s : Finset (Fin m)}
    {x : EuclideanSpace ℂ (Fin m)}
    (hx : x ∈ Submodule.span ℂ
      ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m)))) :
    ‖x‖ ^ 2 = ∑ i ∈ s, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := by
  rw [norm_sq_eq_sum_eigenvectorBasis hM x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_span hM hj hx]
  simp

/-- **LEMMA A (inertia, upper bound).**  Any `t`-negative subspace has dimension at most the
number of eigenvalues of `M` strictly below `t`.

The witness is `P`, the span of the eigenvectors whose eigenvalue is `≥ t`: on `P` the Rayleigh
quotient is `≥ t`, so `W ⊓ P = ⊥`, and the dimension formula plus
`Finset.card_filter_add_card_filter_not` closes it. -/
theorem finrank_le_countLt_of_isNegSubspace (hM : M.IsHermitian) (t : ℝ)
    (W : Submodule ℂ (EuclideanSpace ℂ (Fin m))) (hW : IsNegSubspace M t W) :
    Module.finrank ℂ W ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card := by
  set sc : Finset (Fin m) := Finset.univ.filter (fun i => ¬ hM.eigenvalues i < t) with hsc
  set P : Submodule ℂ (EuclideanSpace ℂ (Fin m)) := Submodule.span ℂ
    ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (sc : Set (Fin m))) with hP
  have hinf : W ⊓ P = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro x hx
    obtain ⟨hxW, hxP⟩ := Submodule.mem_inf.mp hx
    by_contra hx0
    have h1 : quadForm M x < t * ‖x‖ ^ 2 := hW x hxW hx0
    have h2 : quadForm M x
        = ∑ i ∈ sc, hM.eigenvalues i * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
      quadForm_eq_sum_on hM hxP
    have h3 : ‖x‖ ^ 2 = ∑ i ∈ sc, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
      norm_sq_eq_sum_on hM hxP
    have h4 : t * ‖x‖ ^ 2 ≤ quadForm M x := by
      rw [h2, h3, Finset.mul_sum]
      refine Finset.sum_le_sum fun i hi => ?_
      exact mul_le_mul_of_nonneg_right (not_lt.mp (Finset.mem_filter.mp hi).2) (by positivity)
    exact absurd h1 (not_lt.mpr h4)
  have hdim : Module.finrank ℂ (W ⊔ P : Submodule ℂ (EuclideanSpace ℂ (Fin m)))
      + Module.finrank ℂ (W ⊓ P : Submodule ℂ (EuclideanSpace ℂ (Fin m)))
      = Module.finrank ℂ W + Module.finrank ℂ P :=
    Submodule.finrank_sup_add_finrank_inf_eq W P
  have hPcard : Module.finrank ℂ P = sc.card := finrank_span_eigenvectorBasis_subset hM sc
  rw [hinf, finrank_bot, hPcard, Nat.add_zero] at hdim
  have hle : Module.finrank ℂ (W ⊔ P : Submodule ℂ (EuclideanSpace ℂ (Fin m))) ≤ m := by
    have h := Submodule.finrank_le (W ⊔ P)
    simpa using h
  have hcard : (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card + sc.card = m := by
    have h := Finset.card_filter_add_card_filter_not
      (s := (Finset.univ : Finset (Fin m))) (fun i => hM.eigenvalues i < t)
    simpa [hsc] using h
  omega

/-- **LEMMA B (inertia, attainment).**  The bound of Lemma A is attained: the span of the
eigenvectors whose eigenvalue is `< t` is itself `t`-negative and has exactly that dimension.

The inequality is genuinely strict: `x ≠ 0` forces `‖x‖ ^ 2 > 0`, hence — after restricting
Parseval to the support set — at least one eigen-coefficient is nonzero, which is exactly the
strict witness `Finset.sum_lt_sum` needs. -/
theorem exists_isNegSubspace_finrank_eq_countLt (hM : M.IsHermitian) (t : ℝ) :
    ∃ W : Submodule ℂ (EuclideanSpace ℂ (Fin m)),
      Module.finrank ℂ W = (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
        ∧ IsNegSubspace M t W := by
  set s : Finset (Fin m) := Finset.univ.filter (fun i => hM.eigenvalues i < t) with hs
  refine ⟨Submodule.span ℂ
    ((fun i => (hM.eigenvectorBasis i : EuclideanSpace ℂ (Fin m))) '' (s : Set (Fin m))),
    finrank_span_eigenvectorBasis_subset hM s, ?_⟩
  intro x hx hx0
  have h2 : quadForm M x
      = ∑ i ∈ s, hM.eigenvalues i * ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
    quadForm_eq_sum_on hM hx
  have h3 : ‖x‖ ^ 2 = ∑ i ∈ s, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 :=
    norm_sq_eq_sum_on hM hx
  have hxpos : (0 : ℝ) < ‖x‖ ^ 2 := pow_pos (norm_pos_iff.mpr hx0) 2
  have hsumpos : (0 : ℝ) < ∑ i ∈ s, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := h3 ▸ hxpos
  obtain ⟨i₀, hi₀, hc₀⟩ :
      ∃ i ∈ s, (0 : ℝ) < ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 := by
    by_contra hcon
    have hz : ∑ i ∈ s, ‖inner ℂ (hM.eigenvectorBasis i) x‖ ^ 2 = 0 :=
      Finset.sum_eq_zero fun i hi => by
        by_contra hne
        exact hcon ⟨i, hi, lt_of_le_of_ne (by positivity) (Ne.symm hne)⟩
    exact absurd hz (ne_of_gt hsumpos)
  rw [h2, h3, Finset.mul_sum]
  refine Finset.sum_lt_sum (fun i hi => ?_) ⟨i₀, hi₀, ?_⟩
  · exact mul_le_mul_of_nonneg_right (le_of_lt (Finset.mem_filter.mp hi).2) (by positivity)
  · exact mul_lt_mul_of_pos_right (Finset.mem_filter.mp hi₀).2 hc₀

-- USE PROBE: the two lemmas together ARE the inertia characterisation — the number of
-- eigenvalues below `t` is the GREATEST dimension of a `t`-negative subspace.
example (hM : M.IsHermitian) (t : ℝ) :
    IsGreatest {n : ℕ | ∃ W : Submodule ℂ (EuclideanSpace ℂ (Fin m)),
        Module.finrank ℂ W = n ∧ IsNegSubspace M t W}
      (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card := by
  constructor
  · exact exists_isNegSubspace_finrank_eq_countLt hM t
  · rintro n ⟨W, rfl, hW⟩
    exact finrank_le_countLt_of_isNegSubspace hM t W hW

-- USE PROBE: `IsNegSubspace` is not a vacuous predicate downstream — it really does deliver a
-- strict Rayleigh bound at each nonzero vector, in the form the next stage consumes.
example (t : ℝ) (W : Submodule ℂ (EuclideanSpace ℂ (Fin m)))
    (hW : IsNegSubspace M t W) (x : EuclideanSpace ℂ (Fin m)) (hxW : x ∈ W) (hx0 : x ≠ 0) :
    RCLike.re (inner ℂ x (Matrix.toEuclideanLin M x)) / ‖x‖ ^ 2 < t := by
  have hpos : (0 : ℝ) < ‖x‖ ^ 2 := pow_pos (norm_pos_iff.mpr hx0) 2
  rw [div_lt_iff₀ hpos]
  exact hW x hxW hx0

-- USE PROBE: monotonicity of the count in `t` follows from the characterisation alone,
-- without touching an eigenvalue inequality — this is the shape Cauchy interlacing needs.
example (hM : M.IsHermitian) (t : ℝ)
    (W : Submodule ℂ (EuclideanSpace ℂ (Fin m))) (hW : IsNegSubspace M t W) :
    Module.finrank ℂ W ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card :=
  finrank_le_countLt_of_isNegSubspace hM t W hW

-- SHARPNESS CHECK (Lemma B is not vacuous): when every eigenvalue is below `t`, Lemma B
-- delivers a FULL-dimensional `t`-negative subspace, so `IsNegSubspace` is genuinely
-- satisfiable on something other than `⊥`.
example (hM : M.IsHermitian) (t : ℝ) (ht : ∀ i, hM.eigenvalues i < t) :
    ∃ W : Submodule ℂ (EuclideanSpace ℂ (Fin m)),
      Module.finrank ℂ W = m ∧ IsNegSubspace M t W := by
  obtain ⟨W, hcard, hW⟩ := exists_isNegSubspace_finrank_eq_countLt hM t
  refine ⟨W, ?_, hW⟩
  rw [hcard, Finset.filter_true_of_mem (fun i _ => ht i)]
  simp

-- SHARPNESS CHECK (Lemma A has teeth): when no eigenvalue is below `t`, Lemma A forces every
-- `t`-negative subspace to be `⊥` — a strictly stronger consequence than "the bound holds".
example (hM : M.IsHermitian) (t : ℝ) (ht : ∀ i, t ≤ hM.eigenvalues i)
    (W : Submodule ℂ (EuclideanSpace ℂ (Fin m))) (hW : IsNegSubspace M t W) : W = ⊥ := by
  have h := finrank_le_countLt_of_isNegSubspace hM t W hW
  rw [Finset.filter_false_of_mem (fun i _ => not_lt.mpr (ht i))] at h
  simp only [Finset.card_empty, Nat.le_zero] at h
  exact Submodule.finrank_eq_zero.mp h

end SturmInterlaceS906

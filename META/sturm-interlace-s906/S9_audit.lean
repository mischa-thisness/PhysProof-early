import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral

open Finset Matrix Submodule Module

namespace SturmInterlaceS906


/-! ## (1) Zero-padding as a linear map -/

/-- Append a zero last coordinate: `EuclideanSpace ℂ (Fin k) → EuclideanSpace ℂ (Fin (k+1))`. -/
noncomputable def padLin (k : ℕ) :
    EuclideanSpace ℂ (Fin k) →ₗ[ℂ] EuclideanSpace ℂ (Fin (k + 1)) where
  toFun x := WithLp.toLp 2 (Fin.snoc (fun i => x i) 0 : Fin (k + 1) → ℂ)
  map_add' x y := by
    ext j
    refine Fin.lastCases ?_ ?_ j <;> simp
  map_smul' c x := by
    ext j
    refine Fin.lastCases ?_ ?_ j <;> simp

@[simp]
theorem padLin_apply_castSucc (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) (i : Fin k) :
    (padLin k x) (Fin.castSucc i) = x i := by
  simp [padLin, Fin.snoc_castSucc]

@[simp]
theorem padLin_apply_last (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) :
    (padLin k x) (Fin.last k) = 0 := by
  simp [padLin]

theorem padLin_injective (k : ℕ) : Function.Injective (padLin k) := by
  intro x y h
  ext i
  have := congrArg (fun z => z (Fin.castSucc i)) h
  simpa using this

@[simp]
theorem norm_padLin (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) : ‖padLin k x‖ = ‖x‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq, Fin.sum_univ_castSucc]
  simp

/-! ## (3) The last-coordinate functional -/

/-- The last-coordinate functional on `EuclideanSpace ℂ (Fin (k+1))`. -/
noncomputable def lastCoord (k : ℕ) : EuclideanSpace ℂ (Fin (k + 1)) →ₗ[ℂ] ℂ :=
  EuclideanSpace.projₗ (Fin.last k)

@[simp]
theorem lastCoord_apply (k : ℕ) (y : EuclideanSpace ℂ (Fin (k + 1))) :
    lastCoord k y = y (Fin.last k) := rfl

/-! ## (2) The quadratic form of the padded vector is that of the principal submatrix -/

theorem inner_padLin_toEuclideanLin (k : ℕ) (M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ)
    (x : EuclideanSpace ℂ (Fin k)) :
    inner ℂ (padLin k x) (Matrix.toEuclideanLin M (padLin k x))
      = inner ℂ x (Matrix.toEuclideanLin (M.submatrix Fin.castSucc Fin.castSucc) x) := by
  simp only [PiLp.inner_apply, RCLike.inner_apply', Matrix.toLpLin_apply,
    Matrix.mulVec, dotProduct, Matrix.submatrix_apply]
  rw [Fin.sum_univ_castSucc]
  simp only [padLin_apply_last, padLin_apply_castSucc, map_zero, zero_mul, add_zero]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Fin.sum_univ_castSucc]
  simp

/-- The image of the zero-padding is exactly the hyperplane `last coordinate = 0`. -/
theorem range_padLin (k : ℕ) :
    LinearMap.range (padLin k) = LinearMap.ker (lastCoord k) := by
  ext y
  constructor
  · rintro ⟨x, rfl⟩
    simp [LinearMap.mem_ker]
  · intro hy
    have hy0 : y (Fin.last k) = 0 := by simpa using LinearMap.mem_ker.mp hy
    refine ⟨WithLp.toLp 2 (fun i : Fin k => y (Fin.castSucc i)), ?_⟩
    ext j
    refine Fin.lastCases ?_ ?_ j
    · simpa using hy0.symm
    · intro i
      simp

/-! ## (5) Zero-padding preserves dimension -/

theorem finrank_map_padLin (k : ℕ) (W : Submodule ℂ (EuclideanSpace ℂ (Fin k))) :
    Module.finrank ℂ ↥(W.map (padLin k)) = Module.finrank ℂ W :=
  (Submodule.equivMapOfInjective (padLin k) (padLin_injective k) W).finrank_eq.symm

/-! ## (4) Intersecting with the hyperplane drops dimension by at most one -/

theorem finrank_inf_ker_last (k : ℕ) (W : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1)))) :
    Module.finrank ℂ W ≤ Module.finrank ℂ ↥(W ⊓ LinearMap.ker (lastCoord k)) + 1 := by
  set K := LinearMap.ker (lastCoord k) with hK
  set f : W →ₗ[ℂ] ℂ := (lastCoord k).comp W.subtype with hf
  have hker : LinearMap.ker f = Submodule.comap W.subtype (W ⊓ K) := by
    ext v
    simp [hf, hK, LinearMap.mem_ker]
  have h1 : Module.finrank ℂ ↥(LinearMap.ker f) = Module.finrank ℂ ↥(W ⊓ K) := by
    rw [hker]
    exact (Submodule.comapSubtypeEquivOfLe (inf_le_left : W ⊓ K ≤ W)).finrank_eq
  have h2 : Module.finrank ℂ ↥(LinearMap.range f) ≤ 1 := by
    simpa using Submodule.finrank_le (LinearMap.range f)
  have h3 := LinearMap.finrank_range_add_finrank_ker f
  omega

/-! ## (6) A subspace inside the hyperplane pulls back isomorphically -/

theorem finrank_comap_padLin (k : ℕ) (W' : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1))))
    (hW' : ∀ y ∈ W', y (Fin.last k) = 0) :
    Module.finrank ℂ ↥(W'.comap (padLin k)) = Module.finrank ℂ W' := by
  have hle : W' ≤ LinearMap.ker (lastCoord k) := fun y hy => by
    simpa [LinearMap.mem_ker] using hW' y hy
  have hmap : (W'.comap (padLin k)).map (padLin k) = W' := by
    rw [Submodule.map_comap_eq, range_padLin]
    exact inf_eq_right.mpr hle
  calc Module.finrank ℂ ↥(W'.comap (padLin k))
      = Module.finrank ℂ ↥((W'.comap (padLin k)).map (padLin k)) :=
        (finrank_map_padLin k _).symm
    _ = Module.finrank ℂ W' := by rw [hmap]

/-- Non-degeneracy check for (4): the hyperplane really has codimension one. -/
theorem finrank_ker_lastCoord (k : ℕ) :
    Module.finrank ℂ ↥(LinearMap.ker (lastCoord k)) = k := by
  rw [← range_padLin, ← Submodule.map_top, finrank_map_padLin, finrank_top,
    finrank_euclideanSpace_fin]

/-- Sanity instantiation: zero-padding a nonzero vector gives a nonzero vector. -/
example (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) (hx : x ≠ 0) : padLin k x ≠ 0 := fun h =>
  hx (padLin_injective k (by simpa using h))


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

/-!
## S9 — weak Cauchy interlacing, count form

The number of eigenvalues below a threshold `t` changes by at most one when a Hermitian
matrix is replaced by its leading principal submatrix of one smaller size.

Both halves are pure inertia arguments: no two eigenvalues are ever compared directly.
The bridge between the two sizes is the zero-padding `padLin` of S6, which preserves the
quadratic form (`inner_padLin_toEuclideanLin`) and the norm (`norm_padLin`), hence carries
`t`-negative subspaces in both directions.
-/

/-- Zero-padding preserves the Hermitian quadratic form: the form of `M` at the padded vector
is the form of the leading principal submatrix at the original vector. -/
theorem quadForm_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ)
    (x : EuclideanSpace ℂ (Fin k)) :
    quadForm A (padLin k x) = quadForm (A.submatrix Fin.castSucc Fin.castSucc) x := by
  unfold quadForm
  rw [inner_padLin_toEuclideanLin]

/-- **Push-forward.** A `t`-negative subspace for the leading principal submatrix maps, under
zero-padding, to a `t`-negative subspace for the full matrix. -/
theorem isNegSubspace_map_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ) (t : ℝ)
    {W : Submodule ℂ (EuclideanSpace ℂ (Fin k))}
    (hW : IsNegSubspace (A.submatrix Fin.castSucc Fin.castSucc) t W) :
    IsNegSubspace A t (W.map (padLin k)) := by
  rintro y hy hy0
  obtain ⟨x, hxW, rfl⟩ := Submodule.mem_map.mp hy
  have hx0 : x ≠ 0 := fun h => hy0 (by rw [h]; simp)
  rw [quadForm_padLin, norm_padLin]
  exact hW x hxW hx0

/-- **Pull-back.** A subspace of the big space that is `t`-negative for the full matrix and lies
inside the hyperplane `last coordinate = 0` pulls back along zero-padding to a `t`-negative
subspace for the leading principal submatrix. -/
theorem isNegSubspace_comap_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ) (t : ℝ)
    {V : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1)))} (hV : IsNegSubspace A t V) :
    IsNegSubspace (A.submatrix Fin.castSucc Fin.castSucc) t (V.comap (padLin k)) := by
  intro x hx hx0
  have hxV : padLin k x ∈ V := Submodule.mem_comap.mp hx
  have hxne : padLin k x ≠ 0 := fun h => hx0 (padLin_injective k (by simpa using h))
  have h := hV _ hxV hxne
  rwa [quadForm_padLin, norm_padLin] at h

/-- **Weak Cauchy interlacing, left half.**  Passing to the leading principal submatrix cannot
increase the number of eigenvalues below a threshold. -/
theorem countLt_interlace_le {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card := by
  obtain ⟨W, hWdim, hWneg⟩ :=
    exists_isNegSubspace_finrank_eq_countLt (hM.submatrix Fin.castSucc) t
  have h1 : Module.finrank ℂ ↥(W.map (padLin k)) = Module.finrank ℂ ↥W :=
    finrank_map_padLin k W
  have h2 : Module.finrank ℂ ↥(W.map (padLin k))
      ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card :=
    finrank_le_countLt_of_isNegSubspace hM t _ (isNegSubspace_map_padLin k M t hWneg)
  omega

/-- **Weak Cauchy interlacing, right half.**  Passing to the leading principal submatrix loses at
most one eigenvalue below any threshold. -/
theorem countLt_interlace_le_succ {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 := by
  obtain ⟨W, hWdim, hWneg⟩ := exists_isNegSubspace_finrank_eq_countLt hM t
  set V : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1))) := W ⊓ LinearMap.ker (lastCoord k) with hVdef
  have hVlast : ∀ y ∈ V, y (Fin.last k) = 0 := by
    intro y hy
    have hy2 : y ∈ LinearMap.ker (lastCoord k) := (Submodule.mem_inf.mp hy).2
    simpa [LinearMap.mem_ker] using hy2
  have hVneg : IsNegSubspace M t V := fun y hy hy0 => hWneg y (Submodule.mem_inf.mp hy).1 hy0
  have h1 : Module.finrank ℂ ↥W ≤ Module.finrank ℂ ↥V + 1 := finrank_inf_ker_last k W
  have h2 : Module.finrank ℂ ↥(V.comap (padLin k)) = Module.finrank ℂ ↥V :=
    finrank_comap_padLin k V hVlast
  have h3 : Module.finrank ℂ ↥(V.comap (padLin k))
      ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card :=
    finrank_le_countLt_of_isNegSubspace (hM.submatrix Fin.castSucc) t _
      (isNegSubspace_comap_padLin k M t hVneg)
  omega

/-- **Weak Cauchy interlacing, count form.**  For a Hermitian matrix `M` of size `k+1` and any
real threshold `t`, the number of eigenvalues of the leading principal `k × k` submatrix below
`t` and the number of eigenvalues of `M` below `t` differ by at most one, the submatrix count
never exceeding the parent count. -/
theorem countLt_interlace {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
        ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
    ∧ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
        ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 :=
  ⟨countLt_interlace_le hM t, countLt_interlace_le_succ hM t⟩


/-!
# AUDIT BLOCK — s906 adversarial verification agent

Everything below was written by the verifying agent, not by the building agents.
-/

#print axioms SturmInterlaceS906.countLt_interlace
#print axioms SturmInterlaceS906.countLt_interlace_le
#print axioms SturmInterlaceS906.countLt_interlace_le_succ
#print axioms SturmInterlaceS906.finrank_le_countLt_of_isNegSubspace
#print axioms SturmInterlaceS906.exists_isNegSubspace_finrank_eq_countLt

/-! ## (A) The two counts really are over DIFFERENT index types and DIFFERENT matrices.
A fully explicit restatement; if the two filters were secretly the same `Finset`, this
would not typecheck with the annotations below. -/

example {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ} (hM : M.IsHermitian) (t : ℝ) :
    ((Finset.univ : Finset (Fin k)).filter
        (fun i => ((hM.submatrix Fin.castSucc :
          (M.submatrix Fin.castSucc Fin.castSucc).IsHermitian)).eigenvalues i < t)).card
      ≤ ((Finset.univ : Finset (Fin (k + 1))).filter (fun i => hM.eigenvalues i < t)).card
    ∧ ((Finset.univ : Finset (Fin (k + 1))).filter (fun i => hM.eigenvalues i < t)).card
      ≤ ((Finset.univ : Finset (Fin k)).filter
        (fun i => ((hM.submatrix Fin.castSucc :
          (M.submatrix Fin.castSucc Fin.castSucc).IsHermitian)).eigenvalues i < t)).card + 1 :=
  countLt_interlace hM t

/-! ## (B) Hypotheses are satisfiable and both inequalities are extractable. -/

example {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ} (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card :=
  (countLt_interlace hM t).1

example {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ} (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 :=
  (countLt_interlace hM t).2

/-! ## (C) DECISIVE NON-VACUITY TEST — a concrete matrix with both counts computed.

Take `M = 1` of size `2 × 2`.  Every eigenvalue of the identity equals `1`
(via `spectrum.one_eq` and `spectrum_real_eq_range_eigenvalues` — an independent route that
touches none of the machinery above).  Its leading principal `1 × 1` submatrix is again `1`.
At threshold `t = 2` the two counts are therefore `2` and `1`: genuinely different numbers. -/

/-- Any Hermitian matrix equal to `1` has all eigenvalues equal to `1`. -/
theorem eigenvalues_of_eq_one {n : Type*} [Fintype n] [DecidableEq n] [Nonempty n]
    {A : Matrix n n ℂ} (hA : A.IsHermitian) (h : A = 1) (i : n) : hA.eigenvalues i = 1 := by
  subst h
  have hs := hA.spectrum_real_eq_range_eigenvalues
  rw [spectrum.one_eq] at hs
  have hmem : hA.eigenvalues i ∈ Set.range hA.eigenvalues := ⟨i, rfl⟩
  rw [← hs] at hmem
  simpa using hmem

/-- The leading principal `k × k` submatrix of the `(k+1) × (k+1)` identity is the identity. -/
theorem submatrix_one_castSucc (k : ℕ) :
    (1 : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ).submatrix Fin.castSucc Fin.castSucc
      = (1 : Matrix (Fin k) (Fin k) ℂ) :=
  Matrix.submatrix_one Fin.castSucc (Fin.castSucc_injective k)

/-- The parent count: the `2 × 2` identity has `2` eigenvalues below `2`. -/
theorem parent_count_two :
    ((Finset.univ : Finset (Fin (1 + 1))).filter
      (fun i => (Matrix.isHermitian_one (α := ℂ) (n := Fin (1 + 1))).eigenvalues i < (2 : ℝ))).card
      = 2 := by
  rw [Finset.filter_true_of_mem (fun i _ => by
    rw [eigenvalues_of_eq_one _ rfl i]; norm_num)]
  simp

/-- The submatrix count: the `1 × 1` leading block has `1` eigenvalue below `2`. -/
theorem sub_count_one :
    ((Finset.univ : Finset (Fin 1)).filter
      (fun i => ((Matrix.isHermitian_one (α := ℂ) (n := Fin (1 + 1))).submatrix
        Fin.castSucc).eigenvalues i < (2 : ℝ))).card = 1 := by
  rw [Finset.filter_true_of_mem (fun i _ => by
    rw [eigenvalues_of_eq_one _ (submatrix_one_castSucc 1) i]; norm_num)]
  simp

/-- **The decisive instantiation.**  Feeding the concrete `2 × 2` identity and `t = 2` into
`countLt_interlace`, and rewriting BOTH counts by their independently computed values,
yields exactly `1 ≤ 2 ∧ 2 ≤ 1 + 1`.

Two things follow.  First, the two counts are different numbers (`1` and `2`), so the theorem
is not comparing a matrix with itself.  Second, the right-hand inequality is attained with
EQUALITY here, so the `+ 1` cannot be reduced: the statement is sharp, not padded. -/
theorem decisive_instantiation : (1 : ℕ) ≤ 2 ∧ (2 : ℕ) ≤ 1 + 1 := by
  have h := countLt_interlace
    (M := (1 : Matrix (Fin (1 + 1)) (Fin (1 + 1)) ℂ)) Matrix.isHermitian_one 2
  rwa [parent_count_two, sub_count_one] at h

/-- The other sharpness regime, same concrete matrix: at `t = 0` both counts are `0`, so the
left inequality is attained with equality and the gap is `0`.  Both regimes occur, so neither
inequality is a tautology of the shape of the statement. -/
theorem decisive_instantiation_gap_zero : (0 : ℕ) ≤ 0 ∧ (0 : ℕ) ≤ 0 + 1 := by
  have h := countLt_interlace
    (M := (1 : Matrix (Fin (1 + 1)) (Fin (1 + 1)) ℂ)) Matrix.isHermitian_one 0
  have hp : ((Finset.univ : Finset (Fin (1 + 1))).filter
      (fun i => (Matrix.isHermitian_one (α := ℂ) (n := Fin (1 + 1))).eigenvalues i < (0 : ℝ))).card
      = 0 := by
    rw [Finset.filter_false_of_mem (fun i _ => by
      rw [eigenvalues_of_eq_one _ rfl i]; norm_num)]
    simp
  have hs : ((Finset.univ : Finset (Fin 1)).filter
      (fun i => ((Matrix.isHermitian_one (α := ℂ) (n := Fin (1 + 1))).submatrix
        Fin.castSucc).eigenvalues i < (0 : ℝ))).card = 0 := by
    rw [Finset.filter_false_of_mem (fun i _ => by
      rw [eigenvalues_of_eq_one _ (submatrix_one_castSucc 1) i]; norm_num)]
    simp
  rwa [hp, hs] at h

#print axioms SturmInterlaceS906.decisive_instantiation

end SturmInterlaceS906

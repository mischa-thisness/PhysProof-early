/-
# Weak Cauchy interlacing, in count form

**The theorem.** For a Hermitian matrix `M` of size `k+1` and ANY real threshold `t`,
the number of eigenvalues strictly below `t` changes by at most one when you pass to
the leading principal `k × k` submatrix:

  `ν(A_k, t) ≤ ν(M, t) ≤ ν(A_k, t) + 1`

Neither Mathlib nor PhysProof had this. Mathlib has no Cauchy interlacing theorem at
all, and PhysProof's in-house Courant–Fischer file (`CourantFischerMinMax.lean`) states
its results for an abstract Hilbert space and `LinearMap.IsSymmetric`, while
`Matrix.IsHermitian.eigenvalues` reaches its indexing through an opaque
`Fintype.equivOfCardEq` — the s905 design panel priced the translation above a direct
proof, and this file is the direct proof.

**Why it is stated as a count.** The classical Cauchy interlacing theorem compares
eigenvalues one by one: `λ_i(M) ≤ λ_i(A_k) ≤ λ_{i+1}(M)`. That form needs the
eigenvalues sorted, and it needs them distinguishable — but general Hermitian matrices
have repeated eigenvalues, and Mathlib's `eigenvalues` carries no order. The count form
says the same thing without ever comparing two eigenvalues: how many lie below a line.
It is also exactly the form the Sturm/Jacobi minor count consumes.

**The proof is an inertia argument.** Not a single eigenvalue inequality appears in it.
Call a subspace `W` *t-negative* for `M` when the Rayleigh quotient stays strictly
below `t` on `W \ {0}` (`IsNegSubspace`). Then:

* **Lemma A** (`finrank_le_countLt_of_isNegSubspace`) — every t-negative subspace has
  `finrank ≤ ν(M,t)`. Because on the span of the eigenvectors with `λ ≥ t` the quotient
  is `≥ t`, that span meets `W` only in `0`, and the dimensions must fit.
* **Lemma B** (`exists_isNegSubspace_finrank_eq_countLt`) — the span of the eigenvectors
  with `λ < t` IS t-negative and attains `ν(M,t)`.

Together: **`ν(M,t)` is the largest dimension of a t-negative subspace.** That
characterisation is what makes interlacing a dimension count:

* `ν(A_k,t) ≤ ν(M,t)` — take B's subspace for `A_k` and zero-pad it (`padLin`). Padding
  preserves the norm and carries the quadratic form of `M` to that of its leading block
  (`inner_padLin_toEuclideanLin`), so the image is t-negative for `M`; apply A.
* `ν(M,t) ≤ ν(A_k,t) + 1` — take B's subspace for `M` and cut it with the hyperplane
  `lastCoord = 0`. A hyperplane cut costs at most one dimension
  (`finrank_inf_ker_last`), and what survives is `padLin` of something, which is
  t-negative for the block; apply A on the block.

**Non-degeneracy.** Both halves are needed and neither is slack: weakening the `+ 1` to
`+ 0` breaks the proof (mutation-checked, s906), and the inertia characterisation is
sharp at both ends — if every eigenvalue is below `t` Lemma B returns a
full-dimensional t-negative subspace, and if none is, Lemma A forces `W = ⊥`.

**Intended consumer.** `Foundations/ComputableAnalysis/FiniteDimSpectral.lean`, whose
private axiom `countEigsBelow_eq_spectrum_count` asserts Sturm's theorem — that sign
changes in the leading-minor sequence count eigenvalues below a threshold — for general
Hermitian matrices. The s905 brick `sturm_count_of_unreducedTridiagonal` proves it for
unreduced tridiagonal matrices by a polynomial route that cannot generalise: its
interlacing comes from the three-term recurrence and is strict. This file supplies the
general, weak, count-form interlacing that route lacks. road-2026-09-19-001, units
I1–I5.

Charter Layer 1, built in-house. Zero sorrys; every declaration's closure is exactly
`propext`, `Classical.choice`, `Quot.sound`.
-/
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.FiniteDimensional.Defs
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

open Finset Matrix Submodule Module

namespace PhysProof

namespace Hermitian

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


/-! ## (5b) Non-degeneracy: both regimes of the interlacing actually occur

The road's non-degeneracy obligation for this unit. `countLt_interlace` would be much
weaker than it looks if one of its two halves were secretly an equality — so both gaps
are exhibited. At `k = 0` the submatrix is `0 x 0`: a threshold just above the single
eigenvalue attains the gap `1`, and the eigenvalue itself attains the gap `0`. No
eigenvalue is ever computed; `lt_add_one` and `lt_irrefl` do the work. -/

/-- USE (1): the two halves compose into the "changes by 0 or 1" reading, with no destructuring
at the call site. -/
theorem countLt_interlace_eq_or_eq_succ {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
        = (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
    ∨ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
        = (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 := by
  have h := countLt_interlace hM t
  omega

/-- USE (2): the count function of the leading principal minors is 1-Lipschitz in this sense. -/
theorem countLt_interlace_sub_le_one {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
      - (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card ≤ 1 := by
  have h := countLt_interlace hM t
  omega

/-- SHARPNESS (a): the `+ 1` on the right half is ATTAINED, so the slack is not gratuitous.
At `k = 0` the submatrix is `0 × 0` (count `0`) while the threshold `λ₀ + 1` puts the single
eigenvalue of the parent strictly below it (count `1`).  No eigenvalue is ever computed:
`lt_add_one` supplies the strict inequality. -/
theorem countLt_interlace_gap_one_attained (A : Matrix (Fin 1) (Fin 1) ℂ) (hA : A.IsHermitian) :
    (Finset.univ.filter (fun i => hA.eigenvalues i < hA.eigenvalues 0 + 1)).card = 1
    ∧ (Finset.univ.filter
        (fun i => (hA.submatrix Fin.castSucc).eigenvalues i < hA.eigenvalues 0 + 1)).card = 0 := by
  constructor
  · rw [Finset.filter_true_of_mem (fun i _ => by fin_cases i; exact lt_add_one _)]
    simp
  · simp

/-- SHARPNESS (b): the gap `0` is ALSO attained, so the left half is not secretly an equality
proved the easy way — both regimes of `countLt_interlace` genuinely occur. -/
theorem countLt_interlace_gap_zero_attained (A : Matrix (Fin 1) (Fin 1) ℂ) (hA : A.IsHermitian) :
    (Finset.univ.filter (fun i => hA.eigenvalues i < hA.eigenvalues 0)).card = 0
    ∧ (Finset.univ.filter
        (fun i => (hA.submatrix Fin.castSucc).eigenvalues i < hA.eigenvalues 0)).card = 0 := by
  constructor
  · rw [Finset.filter_false_of_mem (fun i _ => by fin_cases i; exact lt_irrefl _)]
    simp
  · simp

/-- INSTANTIATION: the theorem fires on a concrete Hermitian matrix (the `3 x 3` identity),
with no hypothesis supplied by the ambient context. -/
theorem countLt_interlace_le_one (t : ℝ) :
    (Finset.univ.filter (fun i =>
        ((Matrix.isHermitian_one : (1 : Matrix (Fin (2 + 1)) (Fin (2 + 1)) ℂ).IsHermitian).submatrix
          Fin.castSucc).eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i =>
        (Matrix.isHermitian_one : (1 : Matrix (Fin (2 + 1)) (Fin (2 + 1)) ℂ).IsHermitian).eigenvalues
          i < t)).card :=
  countLt_interlace_le _ t


/-! ## (5c) The decisive non-vacuity test: a concrete matrix, both counts computed

The abstract sharpness theorems above exhibit the two gap regimes but never name a
number. This does. Take `M = 1` of size `2 x 2`. Every eigenvalue of the identity equals
`1` — established through `spectrum.one_eq` and `spectrum_real_eq_range_eigenvalues`, an
INDEPENDENT route that touches none of the machinery in this file, which is what makes
the test decisive rather than circular. Its leading principal `1 x 1` block is again the
identity. At `t = 2` the two counts are therefore `2` and `1`.

Feeding that into `countLt_interlace` and rewriting both sides by their independently
computed values yields exactly `1 ≤ 2 ∧ 2 ≤ 1 + 1`. Three things follow, and the third is
the one worth having: the counts are genuinely DIFFERENT numbers, so the theorem is not
secretly comparing a matrix with itself; the right inequality is attained with EQUALITY,
so the `+ 1` cannot be reduced; and `Matrix.IsHermitian.eigenvalues` is pinned to a real
value by a route outside this file, so it is the genuine spectral function here and not
an opaque stub that could make the whole development vacuous.

Written by the s906 adversarial verification agent, which was asked to assume the theorem
was wrong and to find the defect. It found none in the mathematics; this block is what it
built while looking. -/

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

/-! ## (6) Threshold counting: the gap lemma and the zero law

Pure combinatorics over finite families of reals — no matrix appears. These are the
lemmas that turn `countLt_interlace`, which is about counts STRICTLY below a moving
threshold, into a statement about a FIXED threshold that may itself be an eigenvalue.

`exists_gap` says a finite family of reals has a bump `δ > 0` small enough that
"`< t + δ`" and "`≤ t`" select the same indices — there is nothing in the half-open gap
above `t` until the next value. `countLt_eq_of_interlace_of_mem` is the zero law: when
`t` IS a value of the larger family and is NOT a value of the smaller, the two counts
strictly below `t` are equal. That is the case the Sturm assembly needs when a leading
minor vanishes. -/

/-- **Gap lemma (one family).**  For a finite family `e : Fin a → ℝ` and a
threshold `t`, there is a strictly positive bump `δ` so small that the
predicates `e i < t + δ` and `e i ≤ t` select exactly the same indices.

Take `δ` below the smallest positive value of `e i - t` over the finitely many
`i` with `t < e i`; the empty case (no such `i`) is handled separately. -/
theorem exists_gap {a : ℕ} (e : Fin a → ℝ) (t : ℝ) :
    ∃ δ > 0, ∀ i, e i < t + δ ↔ e i ≤ t := by
  classical
  by_cases hne : (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)).Nonempty
  · have hpos : 0 < (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)).inf'
        hne (fun i => e i - t) := by
      rw [Finset.lt_inf'_iff]
      intro i hi
      have hti : t < e i := by
        simpa using (Finset.mem_filter.mp hi).2
      linarith
    refine ⟨_, hpos, fun i => ?_⟩
    constructor
    · intro hlt
      by_contra hge
      rw [not_le] at hge
      have hiS : i ∈ (Finset.univ.filter (fun i => t < e i) : Finset (Fin a)) := by
        simp [hge]
      have hle := Finset.inf'_le (f := fun i => e i - t) hiS
      linarith
    · intro hle
      linarith
  · refine ⟨1, one_pos, fun i => ?_⟩
    have hi : ¬ (t < e i) := by
      intro h
      exact hne ⟨i, by simp [h]⟩
    constructor
    · intro _; exact not_lt.mp hi
    · intro _; have := not_lt.mp hi; linarith

/-- **Gap lemma (two families).**  A single `δ > 0` works for both families:
take the minimum of the two bumps supplied by `exists_gap`. -/
theorem exists_gap₂ {a b : ℕ} (e₁ : Fin a → ℝ) (e₂ : Fin b → ℝ) (t : ℝ) :
    ∃ δ > 0, (∀ i, e₁ i < t + δ ↔ e₁ i ≤ t) ∧ (∀ j, e₂ j < t + δ ↔ e₂ j ≤ t) := by
  obtain ⟨δ₁, hδ₁, h₁⟩ := exists_gap e₁ t
  obtain ⟨δ₂, hδ₂, h₂⟩ := exists_gap e₂ t
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, ?_, ?_⟩
  · intro i
    constructor
    · intro h
      exact (h₁ i).mp (lt_of_lt_of_le h (by simp))
    · intro h
      have : (0:ℝ) < min δ₁ δ₂ := lt_min hδ₁ hδ₂
      linarith
  · intro j
    constructor
    · intro h
      exact (h₂ j).mp (lt_of_lt_of_le h (by simp))
    · intro h
      have : (0:ℝ) < min δ₁ δ₂ := lt_min hδ₁ hδ₂
      linarith

/-- **Counting helper.**  If some member of the family attains the value `t`
exactly, then bumping the threshold from `t` to `t + δ` (with `δ > 0`) strictly
increases the count: the count below `t + δ` is at least the count below `t`
plus one. -/
theorem card_filter_lt_add_one_le_of_mem {b : ℕ} (e₂ : Fin b → ℝ) (t δ : ℝ)
    (hδ : 0 < δ) {j : Fin b} (hj : e₂ j = t) :
    (Finset.univ.filter (fun k => e₂ k < t)).card + 1 ≤
      (Finset.univ.filter (fun k => e₂ k < t + δ)).card := by
  classical
  have hnotmem : j ∉ (Finset.univ.filter (fun k => e₂ k < t) : Finset (Fin b)) := by
    simp [hj]
  have hsub : insert j (Finset.univ.filter (fun k => e₂ k < t) : Finset (Fin b)) ⊆
      (Finset.univ.filter (fun k => e₂ k < t + δ) : Finset (Fin b)) := by
    intro x hx
    rcases Finset.mem_insert.mp hx with rfl | hx
    · simp only [Finset.mem_filter, Finset.mem_univ, true_and, hj]
      linarith
    · simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hx ⊢
      linarith
  have hcard := Finset.card_le_card hsub
  rwa [Finset.card_insert_of_notMem hnotmem] at hcard

/-- **The zero law.**  Suppose the counting functions of two finite families of
reals interlace: at every threshold `s`, the `e₁`-count below `s` is at most the
`e₂`-count below `s`, which in turn is at most the `e₁`-count plus one.

If `t` IS attained by the bigger family `e₂` and is NOT attained by the smaller
family `e₁`, then the two counts strictly below `t` agree exactly — the slack of
one in the interlacing inequality is used up at `t`, so it contributes zero. -/
theorem countLt_eq_of_interlace_of_mem {a b : ℕ} (e₁ : Fin a → ℝ) (e₂ : Fin b → ℝ)
    (hinter : ∀ s : ℝ,
       (Finset.univ.filter (fun i => e₁ i < s)).card
         ≤ (Finset.univ.filter (fun j => e₂ j < s)).card
     ∧ (Finset.univ.filter (fun j => e₂ j < s)).card
         ≤ (Finset.univ.filter (fun i => e₁ i < s)).card + 1)
    (t : ℝ) (h₂ : ∃ j, e₂ j = t) (h₁ : ∀ i, e₁ i ≠ t) :
    (Finset.univ.filter (fun j => e₂ j < t)).card
      = (Finset.univ.filter (fun i => e₁ i < t)).card := by
  classical
  obtain ⟨δ, hδ, hg₁, _hg₂⟩ := exists_gap₂ e₁ e₂ t
  obtain ⟨j, hj⟩ := h₂
  -- (A) the `e₁` count does not move when the threshold is bumped: no `e₁ i` equals `t`.
  have hA : (Finset.univ.filter (fun i => e₁ i < t + δ) : Finset (Fin a))
      = (Finset.univ.filter (fun i => e₁ i < t) : Finset (Fin a)) := by
    refine Finset.filter_congr ?_
    intro i _
    constructor
    · intro h
      exact lt_of_le_of_ne ((hg₁ i).mp h) (h₁ i)
    · intro h; linarith
  have hA' : (Finset.univ.filter (fun i => e₁ i < t + δ) : Finset (Fin a)).card
      = (Finset.univ.filter (fun i => e₁ i < t) : Finset (Fin a)).card :=
    congrArg Finset.card hA
  -- (B) the `e₂` count strictly increases, because `e₂ j = t` is newly included.
  have hB := card_filter_lt_add_one_le_of_mem e₂ t δ hδ hj
  -- the two interlacing inequalities, at `t + δ` and at `t`.
  have hUp := (hinter (t + δ)).2
  have hLo := (hinter t).1
  omega

/-! ### Sanity checks -/

section Checks

example : ∃ δ > 0, ∀ i : Fin 3, ![(0:ℝ), 1, 2] i < (1:ℝ) + δ ↔ ![(0:ℝ), 1, 2] i ≤ 1 :=
  exists_gap _ _

-- the zero law is not vacuous: `e₁ = ![0]`, `e₂ = ![0, 1]`, `t = 1`.
-- `e₂` attains `1`, `e₁` does not, so the counts below `1` must agree (both are `1`).
private lemma check_count_one (s : ℝ) :
    (Finset.univ.filter (fun i : Fin 1 => ![(0:ℝ)] i < s)).card
      = if (0:ℝ) < s then 1 else 0 := by
  rw [Finset.card_filter, Fin.sum_univ_one]
  simp

private lemma check_count_two (s : ℝ) :
    (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < s)).card
      = (if (0:ℝ) < s then 1 else 0) + (if (1:ℝ) < s then 1 else 0) := by
  rw [Finset.card_filter, Fin.sum_univ_two]
  simp <;> rfl

-- non-degeneracy: the common value is `1`, not `0`, so the equality below has content.
example : (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < 1)).card = 1 := by
  rw [check_count_two]; norm_num

example :
    (Finset.univ.filter (fun j : Fin 2 => ![(0:ℝ), 1] j < 1)).card
      = (Finset.univ.filter (fun i : Fin 1 => ![(0:ℝ)] i < 1)).card := by
  refine countLt_eq_of_interlace_of_mem _ _ ?_ 1 ⟨1, by norm_num⟩ ?_
  · intro s
    rw [check_count_one, check_count_two]
    constructor <;> split_ifs <;> omega
  · intro i
    fin_cases i
    norm_num

-- signature pins (silent inline tests: these elaborate iff the statements are as intended)
example := @exists_gap
example := @exists_gap₂
example := @card_filter_lt_add_one_le_of_mem
example := @countLt_eq_of_interlace_of_mem

end Checks

end Hermitian

end PhysProof

-- ============================================================
-- Honesty gates. The headline theorem and both halves, plus the two inertia
-- lemmas that carry the mathematics, are sorry-free and pure kernel: the
-- closure is exactly propext / Classical.choice / Quot.sound.
assert_no_sorry PhysProof.Hermitian.countLt_interlace
assert_no_sorry PhysProof.Hermitian.countLt_interlace_le
assert_no_sorry PhysProof.Hermitian.countLt_interlace_le_succ
assert_no_sorry PhysProof.Hermitian.finrank_le_countLt_of_isNegSubspace
assert_no_sorry PhysProof.Hermitian.exists_isNegSubspace_finrank_eq_countLt

assert_pure_kernel PhysProof.Hermitian.countLt_interlace
assert_pure_kernel PhysProof.Hermitian.countLt_interlace_le
assert_pure_kernel PhysProof.Hermitian.countLt_interlace_le_succ
assert_pure_kernel PhysProof.Hermitian.finrank_le_countLt_of_isNegSubspace
assert_pure_kernel PhysProof.Hermitian.exists_isNegSubspace_finrank_eq_countLt

assert_no_sorry PhysProof.Hermitian.exists_gap
assert_no_sorry PhysProof.Hermitian.countLt_eq_of_interlace_of_mem
assert_pure_kernel PhysProof.Hermitian.exists_gap
assert_pure_kernel PhysProof.Hermitian.countLt_eq_of_interlace_of_mem

-- Non-degeneracy: both gap regimes are exhibited, so neither half of
-- `countLt_interlace` is a disguised equality.
assert_no_sorry PhysProof.Hermitian.countLt_interlace_gap_one_attained
assert_no_sorry PhysProof.Hermitian.countLt_interlace_gap_zero_attained
assert_pure_kernel PhysProof.Hermitian.countLt_interlace_gap_one_attained
assert_pure_kernel PhysProof.Hermitian.countLt_interlace_gap_zero_attained

-- The decisive instantiation: concrete numbers, via an independent spectral route.
assert_no_sorry PhysProof.Hermitian.decisive_instantiation
assert_no_sorry PhysProof.Hermitian.decisive_instantiation_gap_zero
assert_pure_kernel PhysProof.Hermitian.decisive_instantiation
assert_pure_kernel PhysProof.Hermitian.decisive_instantiation_gap_zero
-- ============================================================

/- @dashboard
id: cauchy_interlacing
label: Cauchy interlacing by eigenvalue counts
phase: 1
difficulty: hard
blocks: sturm_count
blockedBy:
desc: For a Hermitian matrix, deleting its last row and column changes the number of eigenvalues below any real threshold by at most one.
relevance: The count-form theorem supplies weak interlacing to the guarded Jacobi minor-count proof. It does not remove the nonvanishing-minor or tridiagonality conditions from other spectral algorithms.
-/

/- PLAIN
Cut one coordinate from a Hermitian system, and the number of energy levels
below a chosen line can change by at most one. The proof measures dimensions
of subspaces whose quadratic form lies below that line.
confidence: 94
-/

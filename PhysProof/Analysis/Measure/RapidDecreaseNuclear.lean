/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1061).
-/

import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.Analysis.PSeries
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.Minlos
import PhysProof.Util.AssertPureKernel

/-!
# The rapidly decreasing sequence space `s` is a separable countably-Hilbert nuclear space

Charter Layer 3 (`docs/YANG-MILLS-CONSTRUCTION.md` §1). The in-tree Minlos
theorem `minlos_extension` (`Minlos.lean`) consumes a separable
countably-Hilbert nuclear space (`IsHilbertNuclear`, `CylindricalBasic.lean`).
Before this module the only instance in the tree was the real line
(`isHilbertNuclear_real`, `MinlosSupport.lean`). This module supplies the first
infinite-dimensional one: the Köthe sequence space

  `s = { a : ℕ → ℝ | ∀ k, ∑ₙ (n+1)^(2k) aₙ² < ∞ }`

with the Hilbertian seminorms `pₖ(a) = (∑ₙ (n+1)^(2k) aₙ²)^(1/2)`.

## Construction

* `rapidDecreaseSubmodule` is the carrier, a submodule of `ℕ → ℝ`: `a` is in it
  iff every weighted sequence `n ↦ (n+1)^k aₙ` lies in Mathlib's `ℓ²`
  (`Memℓp _ 2`).
* `RapidDecrease` is a `def` over that submodule, so it does NOT inherit the
  product (pointwise) topology of `ℕ → ℝ`. Its topology is defined as the
  topology of the seminorm family `rapidSeminorm`
  (`SeminormFamily.moduleFilterBasis`), so `WithSeminorms rapidSeminorm` holds
  by `rfl` (`withSeminorms_rapidSeminorm`). The topological additive group and
  continuous scalar multiplication instances come from Mathlib's
  `WithSeminorms.isTopologicalAddGroup` and `WithSeminorms.continuousSMul`.
* `RapidDecrease.weightLp k : RapidDecrease →ₗ[ℝ] ℓ²(ℕ)` is `a ↦ ((n+1)^k aₙ)ₙ`
  and `rapidSeminorm k = ‖·‖ ∘ weightLp k`. The triangle inequality and
  homogeneity are therefore inherited from the norm of `ℓ²`.

## Main results

* `rapidSeminorm_isHilbertian`: each `pₖ` satisfies the parallelogram law
  (that of `ℓ²`), and `rapidSeminorm_innerProd` identifies its polarization
  form with the `ℓ²` inner product of the weighted sequences.
* `rapidSeminorm_isHilbertSchmidtEmbedding`: `p_{k+1} → pₖ` is Hilbert–Schmidt
  in the in-tree sense. For `p_{k+1}`-orthonormal `e₁, …, eₘ` the vectors
  `weightLp (k+1) eᵢ` are orthonormal in `ℓ²`, and
  `pₖ(eᵢ)² = ∑ₙ (n+1)⁻² ⟨weightLp (k+1) eᵢ, δₙ⟩²`. Mathlib's finite Bessel
  inequality (`Orthonormal.sum_inner_products_le`) at each `δₙ` bounds
  `∑ᵢ pₖ(eᵢ)²` by `∑ₙ (n+1)⁻²`, independent of `m`.
* `isHilbertNuclear_rapidDecrease` (also an instance).
* `separableSpace_rapidDecrease` (also an instance): the finitely supported
  rational sequences (`RapidDecrease.ratSeq`, indexed by `Σ N, Fin N → ℚ`) are
  dense. A basic neighbourhood is a ball of a finite supremum of seminorms, and
  the family is monotone (`rapidSeminorm_monotone`), so it contains a ball of a
  single `p_K`. Truncation at a large `N` controls the weighted tail and
  rational rounding controls the first `N` coordinates
  (`RapidDecrease.exists_ratSeq_near`).
* `T2Space RapidDecrease`: `p₀` is a norm (`rapidSeminorm_zero_eq_zero_iff`).
* `minlos_rapidDecrease`: the in-tree Minlos theorem specialised to `s`. Every
  cylindrical measure on `s` with continuous characteristic functional is the
  cylindrical trace of a probability measure on `WeakDual ℝ RapidDecrease`
  (cylinder σ-algebra).

## Controls

* `RapidDecrease.not_finiteDimensional`: the unit sequences
  `RapidDecrease.unitSeq n` are linearly independent, so the instance is
  genuinely infinite-dimensional.
* `not_isHilbertSchmidtEmbedding_self` (negative control for the index shift):
  the identity `pₖ → pₖ` is NOT Hilbert–Schmidt. The `pₖ`-orthonormal vectors
  `(n+1)^(-k) δₙ`, `n < m`, give `∑ pₖ(eᵢ)² = m` for every `m`. So the
  nuclearity proof genuinely uses the extra weight `(n+1)`.
* `not_isHilbertSchmidtEmbedding_reverse`: `p_{k+1} ≤ pₖ` fails at `δ₁`, so the
  embedding cannot be taken in the other direction.
* `minlos_rankOneGaussian` (positive instantiation): `minlos_rapidDecrease`
  applied to `rankOneGaussian`, the pull-back of the in-tree `gaussianLine`
  along the coordinate `a ↦ a₀` (`CylindricalMeasure.comapLinear`). The
  extension is a probability measure on `WeakDual ℝ RapidDecrease` different
  from `δ₀`. It is a degenerate, rank-one Gaussian (all its randomness sits on
  one coordinate); it is a non-vacuity control, not white noise.

## White noise: what is and is not here

`ell2Cov f g = ∑ₙ fₙ gₙ` is the `ℓ²` covariance on `s`. `ell2Cov_symm`,
`ell2Cov_nonneg` and `continuous_ell2Cov_self` are exactly the three hypotheses
of `minlos_gaussian` in `GaussianCylindrical.lean`. That module was written in
parallel in session 1061, so this one does not import it and does not state the
white-noise corollary on `s'`. The corollary is
`RapidDecreaseWhiteNoise.whiteNoise_exists` (with uniqueness
`whiteNoise_unique`) in `Analysis/Measure/RapidDecreaseWhiteNoise.lean`, the
term `minlos_gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg continuous_ell2Cov_self`.

## Scope and what is not proved

* Not proved: Schwartz-space nuclearity, or the Hermite isomorphism
  `𝓢(ℝ) ≅ s`. Mathlib has no Hermite-function basis of `L²(ℝ)`. Under that
  isomorphism (not in the tree) `ell2Cov` would become the `L²(ℝ)` inner
  product and the Gaussian above would be white noise on `ℝ`. No claim about
  `𝓢(ℝ)`, the free field or Yang–Mills is made.
* Not proved: completeness of `s` (it is a Fréchet space classically).
  `IsHilbertNuclear` and the in-tree Minlos theorem do not require it.
* The measures live on `WeakDual ℝ RapidDecrease` with the cylinder σ-algebra of
  `CylindricalBasic.lean`; no Borel or Radon statement is made, and the dual is
  not identified with the slowly increasing sequences.
* The seminorms are the Hilbertian (`ℓ²`-weighted) ones. The classical
  sup-weighted seminorms define the same space and topology, but that
  equivalence is not proved here.
-/

noncomputable section

open Filter Topology
open scoped BigOperators InnerProductSpace ENNReal

namespace PhysProof

/-! ### Weights and the carrier submodule -/

/-- The polynomial weight `(n+1)^k` of the `k`-th seminorm of `s`. -/
def rapidWeight (k n : ℕ) : ℝ := ((n : ℝ) + 1) ^ k

theorem rapidWeight_pos (k n : ℕ) : 0 < rapidWeight k n := by
  unfold rapidWeight; positivity

theorem rapidWeight_succ (k n : ℕ) :
    rapidWeight (k + 1) n = ((n : ℝ) + 1) * rapidWeight k n := by
  unfold rapidWeight; ring

/-- The weight is monotone in the position: `(n+1)^k ≤ (N+1)^k` for `n ≤ N`. -/
theorem rapidWeight_le (k : ℕ) {n N : ℕ} (h : n ≤ N) : rapidWeight k n ≤ rapidWeight k N := by
  unfold rapidWeight
  have : (n : ℝ) + 1 ≤ (N : ℝ) + 1 := by exact_mod_cast Nat.succ_le_succ h
  exact pow_le_pow_left₀ (by positivity) this k

/-- The carrier of `s`: real sequences `a` such that `n ↦ (n+1)^k aₙ` is in `ℓ²` for
every `k`. -/
def rapidDecreaseSubmodule : Submodule ℝ (ℕ → ℝ) where
  carrier := {a | ∀ k : ℕ, Memℓp (fun n => rapidWeight k n * a n) 2}
  add_mem' := by
    intro a b ha hb k
    have := (ha k).add (hb k)
    convert this using 1
    funext n; simp [mul_add]
  zero_mem' := by
    intro k
    convert (zero_memℓp : Memℓp (0 : ℕ → ℝ) 2) using 1
    funext n; simp
  smul_mem' := by
    intro c a ha k
    have := (ha k).const_mul c
    convert this using 1
    funext n; simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- A sequence that vanishes from some index on lies in `s`. -/
theorem mem_rapidDecreaseSubmodule_of_eventually_zero {a : ℕ → ℝ} {N : ℕ}
    (ha : ∀ n, N ≤ n → a n = 0) : a ∈ rapidDecreaseSubmodule := by
  intro k
  refine Memℓp.of_exponent_ge (q := 0) ?_ (by simp)
  refine memℓp_zero ((Set.finite_lt_nat N).subset ?_)
  intro n hn
  change rapidWeight k n * a n ≠ 0 at hn
  change n < N
  by_contra h
  exact hn (by rw [ha n (not_lt.1 h), mul_zero])

/-- **The rapidly decreasing sequence space `s`.** A type synonym (a `def`, so no
instance of `ℕ → ℝ` or of the subtype leaks through) for `rapidDecreaseSubmodule`.
Its topology is the seminorm topology of `rapidSeminorm`, defined below. -/
def RapidDecrease : Type := ↥rapidDecreaseSubmodule

namespace RapidDecrease

instance : AddCommGroup RapidDecrease := inferInstanceAs (AddCommGroup rapidDecreaseSubmodule)
instance : Module ℝ RapidDecrease := inferInstanceAs (Module ℝ rapidDecreaseSubmodule)

/-- The underlying real sequence. -/
def seq (a : RapidDecrease) : ℕ → ℝ := (a : rapidDecreaseSubmodule).1

theorem memℓp_weight (a : RapidDecrease) (k : ℕ) :
    Memℓp (fun n => rapidWeight k n * a.seq n) 2 := (a : rapidDecreaseSubmodule).2 k

/-- Build an element of `s` from a sequence and its membership proof. -/
def mk (a : ℕ → ℝ) (ha : ∀ k : ℕ, Memℓp (fun n => rapidWeight k n * a n) 2) :
    RapidDecrease :=
  (⟨a, ha⟩ : rapidDecreaseSubmodule)

@[simp] theorem seq_mk (a : ℕ → ℝ) (ha) : (mk a ha).seq = a := rfl
@[simp] theorem seq_add (a b : RapidDecrease) : (a + b).seq = a.seq + b.seq := rfl
@[simp] theorem seq_sub (a b : RapidDecrease) : (a - b).seq = a.seq - b.seq := rfl
@[simp] theorem seq_neg (a : RapidDecrease) : (-a).seq = -a.seq := rfl
@[simp] theorem seq_zero : (0 : RapidDecrease).seq = 0 := rfl
@[simp] theorem seq_smul (c : ℝ) (a : RapidDecrease) : (c • a).seq = c • a.seq := rfl

theorem ext {a b : RapidDecrease} (h : a.seq = b.seq) : a = b :=
  Subtype.ext (p := fun x => x ∈ rapidDecreaseSubmodule) h

/-- `seq` as a linear map into `ℕ → ℝ` (injective; used for linear independence). -/
def seqLinear : RapidDecrease →ₗ[ℝ] (ℕ → ℝ) where
  toFun := seq
  map_add' := seq_add
  map_smul' := seq_smul

/-- The weighted embedding `a ↦ ((n+1)^k aₙ)ₙ` into Mathlib's `ℓ²(ℕ)`. -/
def weightLp (k : ℕ) : RapidDecrease →ₗ[ℝ] lp (fun _ : ℕ => ℝ) 2 where
  toFun a := ⟨fun n => rapidWeight k n * a.seq n, a.memℓp_weight k⟩
  map_add' a b := lp.ext (by funext n; simp [mul_add]; rfl)
  map_smul' c a := lp.ext (by funext n; simp [smul_eq_mul]; ring)

@[simp] theorem weightLp_apply (k : ℕ) (a : RapidDecrease) (n : ℕ) :
    weightLp k a n = rapidWeight k n * a.seq n := rfl

/-! ### `ℓ²` bookkeeping -/

theorem lp_norm_sq_eq_tsum (f : lp (fun _ : ℕ => ℝ) 2) : ‖f‖ ^ 2 = ∑' n, f n ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, lp.inner_eq_tsum]
  congr 1; funext n
  rw [real_inner_self_eq_norm_sq, Real.norm_eq_abs, sq_abs]

theorem lp_summable_sq (f : lp (fun _ : ℕ => ℝ) 2) : Summable (fun n => f n ^ 2) := by
  have h := (lp.memℓp f).summable (by norm_num : (0:ℝ) < (2:ℝ≥0∞).toReal)
  simpa [Real.norm_eq_abs, sq_abs] using h

/-- `⟨δᵢ, δⱼ⟩ = δᵢⱼ` in `ℓ²(ℕ)`. -/
theorem inner_single_single (i j : ℕ) :
    ⟪lp.single (E := fun _ : ℕ => ℝ) 2 i 1, lp.single (E := fun _ : ℕ => ℝ) 2 j 1⟫_ℝ =
      if i = j then 1 else 0 := by
  rw [lp.inner_single_left, lp.single_apply, Pi.single_apply]
  split_ifs <;> simp

/-- Trading one power of `(n+1)`: `((n+1)^k t)² = (n+1)⁻² ((n+1)^(k+1) t)²`. -/
theorem weight_sq_shift (k n : ℕ) (t : ℝ) :
    (rapidWeight k n * t) ^ 2 = (((n : ℝ) + 1) ^ 2)⁻¹ * (rapidWeight (k + 1) n * t) ^ 2 := by
  have hn : ((n : ℝ) + 1) ≠ 0 := by positivity
  rw [rapidWeight_succ]; field_simp

/-- The Basel weights `(n+1)⁻²` are summable (p-series with `p = 2`). -/
theorem summable_inv_succ_sq : Summable (fun n : ℕ => (((n : ℝ) + 1) ^ 2)⁻¹) := by
  have h := (summable_nat_add_iff 1).2 (Real.summable_nat_pow_inv.2 (by norm_num : 1 < 2))
  simpa [Nat.cast_add, Nat.cast_one] using h

end RapidDecrease

open RapidDecrease

/-! ### The seminorms and the topology -/

/-- **The `k`-th Hilbertian seminorm of `s`:** `pₖ(a) = ‖((n+1)^k aₙ)ₙ‖_{ℓ²}`. -/
def rapidSeminorm (k : ℕ) : Seminorm ℝ RapidDecrease :=
  (normSeminorm ℝ (lp (fun _ : ℕ => ℝ) 2)).comp (weightLp k)

theorem rapidSeminorm_apply (k : ℕ) (a : RapidDecrease) :
    rapidSeminorm k a = ‖weightLp k a‖ := rfl

theorem rapidSeminorm_sq_eq_tsum (k : ℕ) (x : RapidDecrease) :
    rapidSeminorm k x ^ 2 = ∑' n, (rapidWeight k n * x.seq n) ^ 2 := by
  rw [rapidSeminorm_apply, lp_norm_sq_eq_tsum]; rfl

/-- The topology of `s`: the one generated by the seminorms `rapidSeminorm k`. -/
instance RapidDecrease.instTopologicalSpace : TopologicalSpace RapidDecrease :=
  (SeminormFamily.moduleFilterBasis (𝕜 := ℝ) rapidSeminorm).topology

/-- `WithSeminorms` holds by construction of the topology. -/
theorem withSeminorms_rapidSeminorm : WithSeminorms rapidSeminorm := ⟨rfl⟩

instance : IsTopologicalAddGroup RapidDecrease :=
  withSeminorms_rapidSeminorm.isTopologicalAddGroup

instance : ContinuousSMul ℝ RapidDecrease := withSeminorms_rapidSeminorm.continuousSMul

/-- Each weighted embedding into `ℓ²` is continuous (bounded by `pₖ`). -/
theorem continuous_weightLp (k : ℕ) : Continuous (weightLp k) :=
  withSeminorms_rapidSeminorm.continuous_normedSpace_rng _ (weightLp k)
    ⟨{k}, 1, by rw [Finset.sup_singleton, one_smul]; exact le_rfl⟩

/-! ### Hilbertian seminorms -/

/-- Each `pₖ` satisfies the parallelogram law (that of `ℓ²`). -/
theorem rapidSeminorm_isHilbertian (k : ℕ) : (rapidSeminorm k).IsHilbertian := by
  intro x y
  simp only [rapidSeminorm_apply, map_add, map_sub]
  have := parallelogram_law_with_norm ℝ (weightLp k x) (weightLp k y)
  nlinarith [this]

/-- The polarization form of `pₖ` is the `ℓ²` inner product of the weighted
sequences. -/
theorem rapidSeminorm_innerProd (k : ℕ) (x y : RapidDecrease) :
    (rapidSeminorm k).innerProd x y = ⟪weightLp k x, weightLp k y⟫_ℝ := by
  simp only [Seminorm.innerProd, rapidSeminorm_apply, map_add, map_sub]
  rw [norm_add_sq_real, norm_sub_sq_real]; ring

/-- A `pₖ`-orthonormal family is carried by `weightLp k` to an orthonormal family
of `ℓ²`. -/
theorem orthonormal_weightLp {k m : ℕ} {e : Fin m → RapidDecrease}
    (he : (rapidSeminorm k).IsOrthonormalSeq e) :
    Orthonormal ℝ (fun i => weightLp k (e i)) := by
  rw [orthonormal_iff_ite]
  intro i j
  rw [← rapidSeminorm_innerProd]
  exact he i j

/-- The seminorms increase: `pₖ ≤ p_{k+1}`. -/
theorem rapidSeminorm_mono (k : ℕ) : rapidSeminorm k ≤ rapidSeminorm (k + 1) := by
  intro x
  show ‖weightLp k x‖ ≤ ‖weightLp (k + 1) x‖
  have h1 := lp_norm_sq_eq_tsum (weightLp k x)
  have h2 := lp_norm_sq_eq_tsum (weightLp (k + 1) x)
  have hle : ‖weightLp k x‖ ^ 2 ≤ ‖weightLp (k + 1) x‖ ^ 2 := by
    rw [h1, h2]
    refine (lp_summable_sq _).tsum_le_tsum (fun n => ?_) (lp_summable_sq _)
    simp only [weightLp_apply, rapidWeight_succ, mul_pow]
    have hw : (1 : ℝ) ≤ ((n : ℝ) + 1) ^ 2 := by
      have : (1 : ℝ) ≤ (n : ℝ) + 1 := by linarith [n.cast_nonneg (α := ℝ)]
      nlinarith
    have hnn : 0 ≤ rapidWeight k n ^ 2 * x.seq n ^ 2 := by positivity
    nlinarith
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (norm_nonneg _) (by norm_num)).1 hle

theorem rapidSeminorm_monotone : Monotone rapidSeminorm :=
  monotone_nat_of_le_succ rapidSeminorm_mono

/-! ### Hilbert–Schmidt embeddings -/

/-- **`p_{k+1} → pₖ` is Hilbert–Schmidt.** For every finite `p_{k+1}`-orthonormal
family `e`, `∑ᵢ pₖ(eᵢ)² ≤ ∑ₙ (n+1)⁻²`. Proof: `pₖ(eᵢ)² = ∑ₙ (n+1)⁻² vᵢ(n)²` with
`vᵢ = weightLp (k+1) eᵢ` orthonormal in `ℓ²`; exchange the finite sum with the
series; at each `n`, `∑ᵢ vᵢ(n)² = ∑ᵢ ⟨vᵢ, δₙ⟩² ≤ ‖δₙ‖² = 1` by Bessel. -/
theorem rapidSeminorm_isHilbertSchmidtEmbedding (k : ℕ) :
    (rapidSeminorm (k + 1)).IsHilbertSchmidtEmbedding (rapidSeminorm k) := by
  refine ⟨rapidSeminorm_mono k, ∑' n : ℕ, (((n : ℝ) + 1) ^ 2)⁻¹, ?_⟩
  intro m e he
  have hon := orthonormal_weightLp he
  have hb : ∀ n : ℕ, ∑ i, (weightLp (k + 1) (e i) n) ^ 2 ≤ 1 := by
    intro n
    have h := hon.sum_inner_products_le (x := lp.single (E := fun _ : ℕ => ℝ) 2 n 1)
      (s := Finset.univ)
    have hδ : ‖lp.single (E := fun _ : ℕ => ℝ) 2 n 1‖ = 1 := by
      rw [lp.norm_single (by norm_num)]; simp
    have hi : ∀ i, ‖⟪weightLp (k + 1) (e i), lp.single (E := fun _ : ℕ => ℝ) 2 n 1⟫_ℝ‖ ^ 2 =
        (weightLp (k + 1) (e i) n) ^ 2 := by
      intro i
      rw [lp.inner_single_right, Real.norm_eq_abs, sq_abs]
      simp
    rw [hδ, one_pow] at h
    simpa only [hi] using h
  have hterm : ∀ i : Fin m, ∀ n : ℕ,
      (((n : ℝ) + 1) ^ 2)⁻¹ * (weightLp (k + 1) (e i) n) ^ 2 = (weightLp k (e i) n) ^ 2 := by
    intro i n
    rw [weightLp_apply, weightLp_apply, weight_sq_shift k n]
  have hsum : ∀ i ∈ (Finset.univ : Finset (Fin m)),
      Summable (fun n : ℕ => (((n : ℝ) + 1) ^ 2)⁻¹ * (weightLp (k + 1) (e i) n) ^ 2) := by
    intro i _
    simp_rw [hterm i]
    exact lp_summable_sq _
  calc ∑ i, rapidSeminorm k (e i) ^ 2
      = ∑ i, ∑' n : ℕ, (((n : ℝ) + 1) ^ 2)⁻¹ * (weightLp (k + 1) (e i) n) ^ 2 := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [rapidSeminorm_apply, lp_norm_sq_eq_tsum]
        simp_rw [hterm i]
    _ = ∑' n : ℕ, ∑ i, (((n : ℝ) + 1) ^ 2)⁻¹ * (weightLp (k + 1) (e i) n) ^ 2 :=
        (Summable.tsum_finsetSum hsum).symm
    _ ≤ ∑' n : ℕ, (((n : ℝ) + 1) ^ 2)⁻¹ := by
        refine Summable.tsum_le_tsum (fun n => ?_) (summable_sum hsum) summable_inv_succ_sq
        rw [← Finset.mul_sum]
        have hc : 0 ≤ (((n : ℝ) + 1) ^ 2)⁻¹ := by positivity
        exact mul_le_of_le_one_right hc (hb n)

/-- **`s` is a countably-Hilbert nuclear space** in the in-tree sense
(`IsHilbertNuclear`, `CylindricalBasic.lean`): the Hilbertian seminorms
`rapidSeminorm` generate the topology and each `p_{k+1} → pₖ` is Hilbert–Schmidt. -/
theorem isHilbertNuclear_rapidDecrease : IsHilbertNuclear RapidDecrease :=
  ⟨⟨rapidSeminorm, rapidSeminorm_isHilbertian, withSeminorms_rapidSeminorm,
    rapidSeminorm_isHilbertSchmidtEmbedding⟩⟩

instance : IsHilbertNuclear RapidDecrease := isHilbertNuclear_rapidDecrease

/-! ### Separability -/

namespace RapidDecrease

/-- The finitely supported real sequence with entries `q 0, …, q (N-1)` (rational). -/
def truncSeq (N : ℕ) (q : Fin N → ℚ) : ℕ → ℝ :=
  fun n => if h : n < N then (q ⟨n, h⟩ : ℝ) else 0

/-- The countable family of finitely supported rational sequences, as elements
of `s`. -/
def ratSeq (p : Σ N : ℕ, Fin N → ℚ) : RapidDecrease :=
  mk (truncSeq p.1 p.2) (mem_rapidDecreaseSubmodule_of_eventually_zero (N := p.1) fun n hn => by
    simp [truncSeq, not_lt.2 hn])

@[simp] theorem ratSeq_seq (p : Σ N : ℕ, Fin N → ℚ) : (ratSeq p).seq = truncSeq p.1 p.2 := rfl

/-- **Approximation in one seminorm.** Every `x ∈ s` is within `ε` of a
finitely supported rational sequence in `p_K`. Choose `N` with weighted tail
`∑_{n ≥ N} (n+1)^(2K) xₙ² < ε²/2`, then round `x₀, …, x_{N-1}` to rationals
within `ε / (2 (N+1) (N+1)^K)`. -/
theorem exists_ratSeq_near (x : RapidDecrease) (K : ℕ) {ε : ℝ} (hε : 0 < ε) :
    ∃ p : (Σ N : ℕ, Fin N → ℚ), rapidSeminorm K (ratSeq p - x) < ε := by
  set g : ℕ → ℝ := fun n => (rapidWeight K n * x.seq n) ^ 2 with hg
  have hε2 : 0 < ε ^ 2 / 2 := by positivity
  obtain ⟨N, hN⟩ := ((tendsto_sum_nat_add g).eventually (gt_mem_nhds hε2)).exists
  set W := rapidWeight K N with hWdef
  have hW : 0 < W := rapidWeight_pos K N
  set η : ℝ := ε / (2 * ((N : ℝ) + 1) * W) with hηdef
  have hη : 0 < η := by positivity
  have hq : ∀ n : Fin N, ∃ q : ℚ, |(q : ℝ) - x.seq n| < η := by
    intro n
    obtain ⟨q, h1, h2⟩ := exists_rat_btwn (show x.seq n - η < x.seq n + η by linarith)
    exact ⟨q, by rw [abs_lt]; constructor <;> linarith⟩
  choose q hq using hq
  refine ⟨⟨N, q⟩, ?_⟩
  set y := ratSeq ⟨N, q⟩ - x with hy
  set h : ℕ → ℝ := fun n => (rapidWeight K n * y.seq n) ^ 2 with hh
  have hsum : Summable h := lp_summable_sq (weightLp K y)
  have hsq : rapidSeminorm K y ^ 2 = ∑ n ∈ Finset.range N, h n + ∑' k, h (k + N) := by
    rw [rapidSeminorm_sq_eq_tsum, hsum.sum_add_tsum_nat_add N]
  have htail : ∑' k, h (k + N) = ∑' k, g (k + N) := by
    congr 1; funext k
    have hk : ¬ (k + N < N) := by omega
    simp only [hh, hg, hy, seq_sub, Pi.sub_apply, ratSeq_seq, truncSeq, hk, ↓reduceDIte]
    ring
  have hhead : ∑ n ∈ Finset.range N, h n ≤ ∑ n ∈ Finset.range N, (W * η) ^ 2 := by
    apply Finset.sum_le_sum
    intro n hn
    have hnN : n < N := Finset.mem_range.1 hn
    simp only [hh, hy, seq_sub, Pi.sub_apply, ratSeq_seq, truncSeq, hnN, ↓reduceDIte]
    have hwle : rapidWeight K n ≤ W := rapidWeight_le K hnN.le
    have hd := hq ⟨n, hnN⟩
    have habs : |rapidWeight K n * ((q ⟨n, hnN⟩ : ℝ) - x.seq n)| ≤ W * η := by
      rw [abs_mul, abs_of_pos (rapidWeight_pos K n)]
      exact mul_le_mul hwle hd.le (abs_nonneg _) hW.le
    calc (rapidWeight K n * ((q ⟨n, hnN⟩ : ℝ) - x.seq n)) ^ 2
        = |rapidWeight K n * ((q ⟨n, hnN⟩ : ℝ) - x.seq n)| ^ 2 := (sq_abs _).symm
      _ ≤ (W * η) ^ 2 := pow_le_pow_left₀ (abs_nonneg _) habs 2
  have hheadval : ∑ n ∈ Finset.range N, (W * η) ^ 2 ≤ ε ^ 2 / 2 := by
    rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    have hWη : W * η = ε / (2 * ((N : ℝ) + 1)) := by
      rw [hηdef]; field_simp
    rw [hWη, div_pow]
    have hN1 : (0 : ℝ) < (N : ℝ) + 1 := by positivity
    rw [mul_div_assoc', div_le_div_iff₀ (by positivity) (by norm_num)]
    have hε0 : 0 ≤ ε ^ 2 := by positivity
    have hN2 : (N : ℝ) * 2 ≤ (2 * ((N : ℝ) + 1)) ^ 2 := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_left hN2 hε0]
  have hlt : rapidSeminorm K y ^ 2 < ε ^ 2 := by
    rw [hsq, htail]
    linarith
  exact lt_of_pow_lt_pow_left₀ 2 hε.le hlt

end RapidDecrease

/-- **`s` is separable.** The finitely supported rational sequences
(`RapidDecrease.ratSeq`, a countable family) are dense for the seminorm
topology. -/
theorem separableSpace_rapidDecrease : TopologicalSpace.SeparableSpace RapidDecrease := by
  refine ⟨⟨Set.range ratSeq, Set.countable_range _, fun x => ?_⟩⟩
  rw [mem_closure_iff_nhds]
  intro t ht
  obtain ⟨s, r, hr, hsub⟩ := (withSeminorms_rapidSeminorm.mem_nhds_iff x t).1 ht
  obtain ⟨p, hp⟩ := exists_ratSeq_near x (s.sup id) hr
  refine ⟨ratSeq p, hsub ?_, p, rfl⟩
  rw [Seminorm.mem_ball]
  have hle : s.sup rapidSeminorm ≤ rapidSeminorm (s.sup id) :=
    Finset.sup_le fun j hj => rapidSeminorm_monotone (Finset.le_sup (f := id) hj)
  exact lt_of_le_of_lt (Seminorm.le_def.1 hle _) hp

instance : TopologicalSpace.SeparableSpace RapidDecrease := separableSpace_rapidDecrease

/-! ### Hausdorff -/

/-- `p₀` is a norm: it vanishes only at `0`. -/
theorem rapidSeminorm_zero_eq_zero_iff (x : RapidDecrease) :
    rapidSeminorm 0 x = 0 ↔ x = 0 := by
  constructor
  · intro h
    rw [rapidSeminorm_apply, norm_eq_zero] at h
    apply RapidDecrease.ext
    funext n
    have := congrArg (fun f : lp (fun _ : ℕ => ℝ) 2 => f n) h
    simpa [rapidWeight] using this
  · rintro rfl
    simp

instance : T2Space RapidDecrease := by
  rw [IsTopologicalAddGroup.t2Space_iff_zero_closed]
  have : ({0} : Set RapidDecrease) = rapidSeminorm 0 ⁻¹' {0} := by
    ext x
    simp only [Set.mem_singleton_iff, Set.mem_preimage, rapidSeminorm_zero_eq_zero_iff]
  rw [this]
  exact isClosed_singleton.preimage (withSeminorms_rapidSeminorm.continuous_seminorm 0)

/-! ### Minlos's theorem on `s` -/

/-- **Minlos's theorem on the rapidly decreasing sequences.** The in-tree
`minlos_extension` specialised to `s`: a cylindrical measure on `s` whose
characteristic functional is continuous for the seminorm topology is the
cylindrical trace of a probability measure on `WeakDual ℝ RapidDecrease`
(cylinder σ-algebra). The nuclearity and separability hypotheses of
`minlos_extension` are discharged by `isHilbertNuclear_rapidDecrease` and
`separableSpace_rapidDecrease`. -/
theorem minlos_rapidDecrease (μ : CylindricalMeasure RapidDecrease)
    (hcont : Continuous μ.charFn) :
    ∃ ν : MeasureTheory.Measure (WeakDual ℝ RapidDecrease),
      MeasureTheory.IsProbabilityMeasure ν ∧ CylindricalMeasure.Extends ν μ :=
  minlos_extension μ hcont

/-! ### Controls: infinite dimension and the index shift -/

namespace RapidDecrease

/-- The unit sequence `δₙ`. -/
def unitSeq (n : ℕ) : RapidDecrease :=
  mk (Pi.single n 1) (mem_rapidDecreaseSubmodule_of_eventually_zero (N := n + 1) fun m hm => by
    rw [Pi.single_apply]; split_ifs with h
    · omega
    · rfl)

@[simp] theorem unitSeq_seq (n : ℕ) : (unitSeq n).seq = Pi.single n 1 := rfl

theorem weightLp_unitSeq (k n : ℕ) :
    weightLp k (unitSeq n) = rapidWeight k n • lp.single (E := fun _ : ℕ => ℝ) 2 n 1 := by
  apply lp.ext; funext m
  rw [lp.coeFn_smul, Pi.smul_apply, lp.single_apply, weightLp_apply, unitSeq_seq,
    Pi.single_apply, smul_eq_mul]
  split_ifs with h
  · subst h; rfl
  · simp

theorem weightLp_normalized_unitSeq (k n : ℕ) :
    weightLp k ((rapidWeight k n)⁻¹ • unitSeq n) = lp.single (E := fun _ : ℕ => ℝ) 2 n 1 := by
  rw [map_smul, weightLp_unitSeq, smul_smul, inv_mul_cancel₀ (rapidWeight_pos k n).ne',
    one_smul]

theorem rapidSeminorm_unitSeq (k n : ℕ) : rapidSeminorm k (unitSeq n) = rapidWeight k n := by
  rw [rapidSeminorm_apply, weightLp_unitSeq, norm_smul, lp.norm_single (by norm_num),
    Real.norm_eq_abs, abs_of_pos (rapidWeight_pos k n)]
  simp

/-- The unit sequences are linearly independent in `s`. -/
theorem linearIndependent_unitSeq : LinearIndependent ℝ unitSeq := by
  apply LinearIndependent.of_comp seqLinear
  have h : (seqLinear ∘ unitSeq) = fun n : ℕ => (Pi.single n (1 : ℝ) : ℕ → ℝ) := rfl
  rw [h]
  exact Pi.linearIndependent_single_one ℕ ℝ

/-- **`s` is infinite-dimensional**, so `isHilbertNuclear_rapidDecrease` is not a
finite-dimensional instance in disguise. -/
theorem not_finiteDimensional : ¬ FiniteDimensional ℝ RapidDecrease := fun _ =>
  Module.Finite.not_linearIndependent_of_infinite unitSeq linearIndependent_unitSeq

end RapidDecrease

/-- **Negative control: the identity `pₖ → pₖ` is not Hilbert–Schmidt.** The
normalized unit sequences `(n+1)^(-k) δₙ`, `n < m`, are `pₖ`-orthonormal and give
`∑ pₖ(eᵢ)² = m`, unbounded in `m`. So `rapidSeminorm_isHilbertSchmidtEmbedding`
genuinely needs the index shift `k + 1 → k`. -/
theorem not_isHilbertSchmidtEmbedding_self (k : ℕ) :
    ¬ (rapidSeminorm k).IsHilbertSchmidtEmbedding (rapidSeminorm k) := by
  rintro ⟨-, C, hC⟩
  set m := ⌈C⌉₊ + 1 with hm
  let u : Fin m → RapidDecrease := fun i => (rapidWeight k i)⁻¹ • unitSeq i
  have hon : (rapidSeminorm k).IsOrthonormalSeq u := by
    intro i j
    rw [rapidSeminorm_innerProd, weightLp_normalized_unitSeq, weightLp_normalized_unitSeq,
      inner_single_single]
    simp [Fin.val_inj]
  have hnorm : ∀ i, rapidSeminorm k (u i) = 1 := by
    intro i
    rw [rapidSeminorm_apply, weightLp_normalized_unitSeq, lp.norm_single (by norm_num)]
    simp
  have hbound := hC m u hon
  simp only [hnorm, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_one] at hbound
  have hlt : C < (m : ℝ) := by
    rw [hm]; push_cast
    linarith [Nat.le_ceil C]
  linarith

/-- `p_{k+1} ≤ pₖ` fails (at `δ₁`, `2^(k+1) > 2^k`). -/
theorem not_rapidSeminorm_succ_le (k : ℕ) : ¬ rapidSeminorm (k + 1) ≤ rapidSeminorm k := by
  intro h
  have h1 := Seminorm.le_def.1 h (unitSeq 1)
  rw [rapidSeminorm_unitSeq, rapidSeminorm_unitSeq, rapidWeight_succ] at h1
  have hp := rapidWeight_pos k 1
  norm_num at h1
  linarith

/-- **Negative control: the embedding cannot be reversed.** `pₖ → p_{k+1}` is not a
Hilbert–Schmidt embedding, because `p_{k+1} ≤ pₖ` already fails. -/
theorem not_isHilbertSchmidtEmbedding_reverse (k : ℕ) :
    ¬ (rapidSeminorm k).IsHilbertSchmidtEmbedding (rapidSeminorm (k + 1)) :=
  fun h => not_rapidSeminorm_succ_le k h.1

/-! ### The `ℓ²` covariance (white-noise ingredient) -/

/-- **The `ℓ²` covariance on `s`:** `ell2Cov f g = ∑ₙ fₙ gₙ` (`ell2Cov_eq_tsum`),
built as the `ℓ²` inner product of `weightLp 0 f` and `weightLp 0 g`. Under the
Hermite isomorphism `𝓢(ℝ) ≅ s` (NOT in the tree) it would be the `L²(ℝ)` inner
product, i.e. the white-noise covariance. -/
def ell2Cov : LinearMap.BilinForm ℝ RapidDecrease :=
  LinearMap.mk₂ ℝ (fun f g => ⟪weightLp 0 f, weightLp 0 g⟫_ℝ)
    (fun f f' g => by rw [map_add, inner_add_left])
    (fun c f g => by rw [map_smul, real_inner_smul_left, smul_eq_mul])
    (fun f g g' => by rw [map_add, inner_add_right])
    (fun c f g => by rw [map_smul, real_inner_smul_right, smul_eq_mul])

theorem ell2Cov_apply (f g : RapidDecrease) :
    ell2Cov f g = ⟪weightLp 0 f, weightLp 0 g⟫_ℝ := rfl

theorem ell2Cov_eq_tsum (f g : RapidDecrease) : ell2Cov f g = ∑' n, f.seq n * g.seq n := by
  rw [ell2Cov_apply, lp.inner_eq_tsum]
  congr 1; funext n
  simp [rapidWeight, mul_comm]

/-- Symmetry: the `hsymm` hypothesis of `minlos_gaussian`. -/
theorem ell2Cov_symm (f g : RapidDecrease) : ell2Cov f g = ell2Cov g f := by
  rw [ell2Cov_apply, ell2Cov_apply]; exact real_inner_comm _ _

theorem ell2Cov_self (f : RapidDecrease) : ell2Cov f f = rapidSeminorm 0 f ^ 2 := by
  rw [ell2Cov_apply, rapidSeminorm_apply]; exact real_inner_self_eq_norm_sq _

/-- Positivity: the `hpos` hypothesis of `minlos_gaussian`. -/
theorem ell2Cov_nonneg (f : RapidDecrease) : 0 ≤ ell2Cov f f := by
  rw [ell2Cov_self]; positivity

/-- Continuity of the quadratic form for the topology of `s`: the `hcont`
hypothesis of `minlos_gaussian`. -/
theorem continuous_ell2Cov_self : Continuous fun f : RapidDecrease => ell2Cov f f := by
  simp_rw [ell2Cov_self]
  exact (withSeminorms_rapidSeminorm.continuous_seminorm 0).pow 2

/-! ### Positive instantiation: a rank-one Gaussian on `s'` -/

namespace RapidDecrease

/-- The `n`-th coordinate `a ↦ aₙ` as a linear functional on `s`. -/
def coord (n : ℕ) : RapidDecrease →ₗ[ℝ] ℝ := (LinearMap.proj n) ∘ₗ seqLinear

@[simp] theorem coord_apply (n : ℕ) (a : RapidDecrease) : coord n a = a.seq n := rfl

/-- Each coordinate is continuous on `s` (`|aₙ| ≤ p₀(a)`). -/
theorem continuous_coord (n : ℕ) : Continuous (coord n) := by
  refine withSeminorms_rapidSeminorm.continuous_real_rng (coord n) ⟨{0}, 1, fun x => ?_⟩
  rw [Finset.sup_singleton, one_smul, rapidSeminorm_apply]
  have h := lp.norm_apply_le_norm (by norm_num) (weightLp 0 x) n
  rw [weightLp_apply, Real.norm_eq_abs] at h
  simp only [rapidWeight, pow_zero, one_mul] at h
  exact (le_abs_self _).trans h

end RapidDecrease

/-- **Pull-back of a cylindrical measure along a linear map** `L : E →ₗ F`: the
marginal of `f : Fin n → E` is the marginal of `L ∘ f`. Linear consistency is
that of `μ` after `L (∑ᵢ Mⱼᵢ • fᵢ) = ∑ᵢ Mⱼᵢ • L fᵢ`. -/
def CylindricalMeasure.comapLinear {E F : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup F] [Module ℝ F] (L : E →ₗ[ℝ] F) (μ : CylindricalMeasure F) :
    CylindricalMeasure E where
  marginal n f := μ.marginal n (fun i => L (f i))
  isProbabilityMeasure n f := μ.isProbabilityMeasure n _
  consistent f M := by
    have h := μ.consistent (fun i => L (f i)) M
    have hL : (fun j => L (∑ i, M j i • f i)) = fun j => ∑ i, M j i • L (f i) := by
      funext j; rw [map_sum]; simp only [map_smul]
    rw [hL]
    exact h

theorem CylindricalMeasure.charFn_comapLinear {E F : Type*} [AddCommGroup E] [Module ℝ E]
    [AddCommGroup F] [Module ℝ F] (L : E →ₗ[ℝ] F) (μ : CylindricalMeasure F) (f : E) :
    (μ.comapLinear L).charFn f = μ.charFn (L f) := rfl

/-- **A rank-one Gaussian cylindrical measure on `s`**: the pull-back of the
in-tree standard Gaussian `gaussianLine` on `ℝ` along `a ↦ a₀`. Its
characteristic functional is `exp (-(f₀)² / 2)`. It is degenerate (it only
sees the coordinate `f₀`); it is a non-vacuity control for
`minlos_rapidDecrease`, not white noise. -/
def rankOneGaussian : CylindricalMeasure RapidDecrease :=
  CylindricalMeasure.gaussianLine.comapLinear (RapidDecrease.coord 0)

theorem rankOneGaussian_charFn (f : RapidDecrease) :
    rankOneGaussian.charFn f = Complex.exp (-(((f.seq 0 : ℝ) : ℂ) ^ 2) / 2) :=
  CylindricalMeasure.gaussianLine_charFn _

theorem continuous_rankOneGaussian_charFn : Continuous rankOneGaussian.charFn :=
  CylindricalMeasure.continuous_gaussianLine_charFn.comp (RapidDecrease.continuous_coord 0)

/-- **Positive control for `minlos_rapidDecrease`.** Minlos on `s` produces a
probability measure on `WeakDual ℝ RapidDecrease` extending `rankOneGaussian`,
and it is not the Dirac mass at the zero functional (its characteristic
functional at `δ₀` is `exp (-1/2) ≠ 1`). -/
theorem minlos_rankOneGaussian :
    ∃ ν : MeasureTheory.Measure (WeakDual ℝ RapidDecrease),
      MeasureTheory.IsProbabilityMeasure ν ∧
      CylindricalMeasure.Extends ν rankOneGaussian ∧ ν ≠ MeasureTheory.Measure.dirac 0 := by
  obtain ⟨ν, hprob, hν⟩ := minlos_rapidDecrease rankOneGaussian continuous_rankOneGaussian_charFn
  refine ⟨ν, hprob, hν, ?_⟩
  intro hzero
  have hchar := CylindricalMeasure.charFn_eq_charFunctional_of_extends ν rankOneGaussian hν
    (RapidDecrease.unitSeq 0)
  apply CylindricalMeasure.gaussianLine_charFn_one_ne_one
  have h1 : rankOneGaussian.charFn (RapidDecrease.unitSeq 0) =
      CylindricalMeasure.gaussianLine.charFn 1 := by
    rw [rankOneGaussian, CylindricalMeasure.charFn_comapLinear]
    congr 1
  rw [← h1, hchar, CylindricalMeasure.charFunctional, hzero]
  have hf : MeasureTheory.StronglyMeasurable
      (fun ω : WeakDual ℝ RapidDecrease =>
        Complex.exp (Complex.I * (ω (RapidDecrease.unitSeq 0) : ℂ))) :=
    (((Complex.measurable_ofReal.comp
      (WeakDual.measurable_eval (RapidDecrease.unitSeq 0))).const_mul
      Complex.I).cexp.stronglyMeasurable)
  rw [MeasureTheory.integral_dirac' _ (0 : WeakDual ℝ RapidDecrease) hf]
  change Complex.exp (Complex.I * (0 : ℂ)) = 1
  simp

/-! ### Checks -/

-- The topology instance is the seminorm topology, by `rfl`.
example : (inferInstance : TopologicalSpace RapidDecrease) =
    (SeminormFamily.moduleFilterBasis (𝕜 := ℝ) rapidSeminorm).topology := rfl

-- Concrete values: `p₂(δ₃) = 4² = 16`, `p₀(δ₅) = 1`, `⟨δ₁, δ₁⟩_{ℓ²} = 1`, `⟨δ₁, δ₂⟩ = 0`.
example : rapidSeminorm 2 (RapidDecrease.unitSeq 3) = 16 := by
  rw [RapidDecrease.rapidSeminorm_unitSeq]; norm_num [rapidWeight]

example : rapidSeminorm 0 (RapidDecrease.unitSeq 5) = 1 := by
  rw [RapidDecrease.rapidSeminorm_unitSeq]; norm_num [rapidWeight]

example : ell2Cov (RapidDecrease.unitSeq 1) (RapidDecrease.unitSeq 1) = 1 := by
  rw [ell2Cov_self, RapidDecrease.rapidSeminorm_unitSeq]; norm_num [rapidWeight]

example : ell2Cov (RapidDecrease.unitSeq 1) (RapidDecrease.unitSeq 2) = 0 := by
  rw [ell2Cov_apply, RapidDecrease.weightLp_unitSeq, RapidDecrease.weightLp_unitSeq,
    real_inner_smul_left, real_inner_smul_right, RapidDecrease.inner_single_single]
  norm_num

-- The four instances `minlos_extension` asks for are found by type-class search.
example : IsHilbertNuclear RapidDecrease := inferInstance
example : TopologicalSpace.SeparableSpace RapidDecrease := inferInstance
example : IsTopologicalAddGroup RapidDecrease := inferInstance
example : ContinuousSMul ℝ RapidDecrease := inferInstance

#check @isHilbertNuclear_rapidDecrease
#check @separableSpace_rapidDecrease
#check @rapidSeminorm_isHilbertSchmidtEmbedding
#check @minlos_rapidDecrease
#check @minlos_rankOneGaussian
#check @not_isHilbertSchmidtEmbedding_self
#check @RapidDecrease.not_finiteDimensional
#check @continuous_ell2Cov_self

assert_no_sorry isHilbertNuclear_rapidDecrease
assert_no_sorry separableSpace_rapidDecrease
assert_no_sorry minlos_rapidDecrease
assert_no_sorry minlos_rankOneGaussian

assert_pure_kernel rapidSeminorm_isHilbertian
assert_pure_kernel rapidSeminorm_innerProd
assert_pure_kernel rapidSeminorm_mono
assert_pure_kernel rapidSeminorm_isHilbertSchmidtEmbedding
assert_pure_kernel isHilbertNuclear_rapidDecrease
assert_pure_kernel RapidDecrease.exists_ratSeq_near
assert_pure_kernel separableSpace_rapidDecrease
assert_pure_kernel rapidSeminorm_zero_eq_zero_iff
assert_pure_kernel continuous_weightLp
assert_pure_kernel minlos_rapidDecrease
assert_pure_kernel RapidDecrease.linearIndependent_unitSeq
assert_pure_kernel RapidDecrease.not_finiteDimensional
assert_pure_kernel not_isHilbertSchmidtEmbedding_self
assert_pure_kernel not_isHilbertSchmidtEmbedding_reverse
assert_pure_kernel ell2Cov_eq_tsum
assert_pure_kernel ell2Cov_symm
assert_pure_kernel ell2Cov_nonneg
assert_pure_kernel continuous_ell2Cov_self
assert_pure_kernel RapidDecrease.continuous_coord
assert_pure_kernel CylindricalMeasure.charFn_comapLinear
assert_pure_kernel rankOneGaussian_charFn
assert_pure_kernel continuous_rankOneGaussian_charFn
assert_pure_kernel minlos_rankOneGaussian

#print axioms isHilbertNuclear_rapidDecrease
#print axioms separableSpace_rapidDecrease
#print axioms minlos_rapidDecrease
#print axioms minlos_rankOneGaussian
#print axioms not_isHilbertSchmidtEmbedding_self
#print axioms RapidDecrease.not_finiteDimensional
#print axioms continuous_ell2Cov_self

end PhysProof

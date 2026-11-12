/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: smooth_horizontal_lift
label: Smooth Matrix Horizontal Lift & Domain-Typed Semigroup
phase: 2
difficulty: medium
blocks:
blockedBy: connection, matrix_horizontal_lift
desc: Choice-free uniqueness of differentiable (pointwise HasDerivAt) matrix horizontal lifts, and a domain-typed NonnegSemigroup.
relevance: Replaces Classical.choose path-velocity collapse and junk ℝ-totalized semigroups.
diffRationale: Pure-kernel matrix calculus and monoid algebra. 0 sorrys, 0 custom axioms.
ref: Kobayashi & Nomizu Vol. I §II.3; Glimm & Jaffe Ch. 6
---
# Smooth Matrix Horizontal Lift & Domain-Typed Euclidean Semigroups

Pure-kernel $C^1$ matrix horizontal-lift uniqueness and `{τ : ℝ // 0 ≤ τ}` semigroup typing.
-/

/- NARRATIVE
Two structural anti-patterns independently caused specification collapse in earlier drafts
of gauge theory and Euclidean QFT:

1. **Choice-fabricated tangent velocities (`Connection.lean` / `HorizontalLiftChoice.lean`).**
   Defining `pathVelocity` via `Classical.choose` on a bare topological space decoupled a
   curve's "velocity" from the curve itself, turning parallel transport into an unconstrained
   lookup. Replacing `TangentData` with genuine `HasDerivAt` / `HasDerivWithinAt` calculus
   for a matrix-Lie-algebra connection pullback `A : ℝ → Matrix (Fin n) (Fin n) ℂ` makes
   horizontality `γ'(t) = -A(t) γ(t)` an exact analytic equation. Here we prove global and
   interval horizontal-lift uniqueness in pure kernel by two complementary routes:
   (a) pairing with a dual right-invariant solution `η'(t) = η(t) A(t)` so `(η γ)' = 0`, and
   (b) for skew-Hermitian (`u(n)` / `su(n)`) connections `A(t) + (A(t))ᴴ = 0`, proving exact
   Gram-matrix and Frobenius-norm conservation `((γ₁ - γ₂)ᴴ (γ₁ - γ₂))' = 0` without
   requiring any inverse witness or global Lipschitz bound on `A`.

2. **Totalizing `{τ ≥ 0}` semigroups on all of `ℝ` by `if 0 ≤ t then T(t) else id`.**
   Extending a genuine contraction semigroup `T(τ) = e^{-τ H}` (`τ ≥ 0`) to negative times by
   the identity operator seems harmless pointwise, yet asserting `S(t + s) = S(t) S(s)` for
   all `t, s : ℝ` immediately forces `T(1) = id` (at `t = 1, s = -1`) and `T(1)² = T(1)`
   (at `t = 2, s = -1`), collapsing every gapped Hamiltonian (`m > 0`) to the trivial vacuum!
   Typing the semigroup directly on `NonnegTime := {τ : ℝ // 0 ≤ τ}` preserves genuine
   exponential decay `e^{-m τ}` without contradiction.
-/

import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Star
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.LinearAlgebra.Complex.FiniteDimensional
import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.Topology.Algebra.Star
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Choice-Free $C^1$ Matrix Horizontal-Lift Uniqueness and Non-Negative Semigroup Typing

1. Choice-free $C^1$ (`HasDerivAt`) matrix horizontal-lift specification on
   `Matrix (Fin n) (Fin n) ℂ`.
2. Uniqueness Route I: product-rule pairing with a left-invertible dual frame `η' = η A`.
3. Uniqueness Route II: Gram-matrix and Frobenius-norm conservation for skew-Hermitian `A`.
4. Non-constant `SU(2)` horizontal-lift witness (`su2RotationLift`).
5. Domain-typed `NonnegSemigroup` on `{τ : ℝ // 0 ≤ τ}` and refutations of `ℝ`-totalization.
-/

set_option autoImplicit false

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* "Smooth" and "C¹" in this module mean pointwise `HasDerivAt`. Continuity of the
  derivative is neither assumed nor proved (the connection `A` is not assumed continuous).
-/

namespace PhysProof.Geometry.FiberBundle

open Set Matrix
open scoped NNReal Matrix.Norms.Operator

section MatrixInstances

variable {n : ℕ}

/-- Local `FiniteDimensional ℝ` instance crossing the `Matrix` `def` barrier so
`Matrix (Fin n) (Fin n) ℂ` inherits `CompleteSpace` under `Matrix.Norms.Operator`. -/
local instance instFiniteDimensionalMatrixFin :
    FiniteDimensional ℝ (Matrix (Fin n) (Fin n) ℂ) :=
  inferInstanceAs (Module.Finite ℝ (Fin n → Fin n → ℂ))

/-- Local `ContinuousStar` instance for conjugate transpose under the row-sum operator norm. -/
local instance instContinuousStarMatrixFin :
    @ContinuousStar (Matrix (Fin n) (Fin n) ℂ)
      ((Matrix.linftyOpNormedRing (n := Fin n) (α := ℂ)
        ).toMetricSpace.toPseudoMetricSpace.toUniformSpace).toTopologicalSpace _ :=
  ⟨continuous_id.matrix_conjTranspose⟩

/-! ## 1. Choice-Free $C^1$ Matrix Horizontal-Lift Specification -/

/-- Every entry of `M` is bounded in `nnnorm` by its row-sum operator norm `‖M‖₊`. -/
theorem matrix_entry_nnnorm_le (M : Matrix (Fin n) (Fin n) ℂ) (i j : Fin n) :
    ‖M i j‖₊ ≤ ‖M‖₊ := by
  rw [Matrix.linfty_opNNNorm_def]
  refine le_trans ?_ (Finset.le_sup (f := fun r => ∑ c, ‖M r c‖₊) (Finset.mem_univ i))
  exact Finset.single_le_sum (f := fun c => ‖M i c‖₊) (fun _ _ => zero_le)
    (Finset.mem_univ j)

/-- Coordinate evaluation `(i, j)` on `Matrix (Fin n) (Fin n) ℂ` as a continuous `ℝ`-linear map. -/
noncomputable def matrixEntryCLM (i j : Fin n) : Matrix (Fin n) (Fin n) ℂ →L[ℝ] ℂ :=
  LinearMap.mkContinuous (Matrix.entryLinearMap ℝ ℂ i j) 1 (fun M => by
    rw [one_mul]
    exact NNReal.coe_le_coe.mpr (matrix_entry_nnnorm_le M i j))

@[simp]
theorem matrixEntryCLM_apply (i j : Fin n) (M : Matrix (Fin n) (Fin n) ℂ) :
    matrixEntryCLM i j M = M i j := rfl

/-- Entrywise differentiation of a `HasDerivAt` matrix curve. -/
theorem hasDerivAt_matrix_entry {γ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    {G : Matrix (Fin n) (Fin n) ℂ} {t : ℝ}
    (hγ : HasDerivAt γ G t) (i j : Fin n) :
    HasDerivAt (fun τ => γ τ i j) (G i j) t :=
  (matrixEntryCLM i j).hasFDerivAt.comp_hasDerivAt t hγ

/-- Choice-free global $C^1$ horizontal-lift predicate along a pulled-back matrix
connection 1-form `A : ℝ → Matrix (Fin n) (Fin n) ℂ`:
`γ'(t) = - A(t) * γ(t)` for every `t : ℝ`. -/
def IsSmoothMatrixHorizontalLift (A : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (γ : ℝ → Matrix (Fin n) (Fin n) ℂ) : Prop :=
  ∀ t : ℝ, HasDerivAt γ (-(A t * γ t)) t

/-- Choice-free interval $C^1$ horizontal-lift predicate on `[a, b]`:
`γ` is continuous on `[a, b]` and satisfies the right-hand ODE on `[a, b)`. -/
def IsIntervalMatrixHorizontalLift (A : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (a b : ℝ) (γ : ℝ → Matrix (Fin n) (Fin n) ℂ) : Prop :=
  ContinuousOn γ (Icc a b) ∧
    ∀ t ∈ Ico a b, HasDerivWithinAt γ (-(A t * γ t)) (Ici t) t

/-- Dual right-invariant horizontal-lift equation `η'(t) = η(t) * A(t)` satisfied by
left-inverses / parallel-transport dual frames. -/
def IsDualMatrixHorizontalLift (A : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (η : ℝ → Matrix (Fin n) (Fin n) ℂ) : Prop :=
  ∀ t : ℝ, HasDerivAt η (η t * A t) t

/-- Difference of two horizontal lifts for the same connection `A` is again a
horizontal lift for `A` (linearity of the horizontal-lift ODE). -/
theorem isSmoothMatrixHorizontalLift_sub {A γ₁ γ₂ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (h₁ : IsSmoothMatrixHorizontalLift A γ₁)
    (h₂ : IsSmoothMatrixHorizontalLift A γ₂) :
    IsSmoothMatrixHorizontalLift A (fun t => γ₁ t - γ₂ t) := by
  intro t
  have hsub : HasDerivAt (fun τ => γ₁ τ - γ₂ τ) (-(A t * γ₁ t) - -(A t * γ₂ t)) t :=
    (h₁ t).sub (h₂ t)
  have halg : -(A t * γ₁ t) - -(A t * γ₂ t) = -(A t * (γ₁ t - γ₂ t)) := by
    noncomm_ring
  rw [← halg]
  exact hsub

/-! ## 2. Pure-Kernel Uniqueness Route I: Dual Left-Inverse Pairing -/

/-- Product-rule cancellation between a dual lift `η' = η A` and a horizontal lift
`γ' = - A γ`: their matrix product `t ↦ η(t) * γ(t)` has derivative `0` everywhere. -/
theorem hasDerivAt_dual_mul_horizontalLift
    {A η γ : ℝ → Matrix (Fin n) (Fin n) ℂ} {t : ℝ}
    (hη : HasDerivAt η (η t * A t) t)
    (hγ : HasDerivAt γ (-(A t * γ t)) t) :
    HasDerivAt (fun τ => η τ * γ τ) 0 t := by
  have hprod : HasDerivAt (fun τ => η τ * γ τ)
      ((η t * A t) * γ t + η t * -(A t * γ t)) t := hη.mul hγ
  have hzero : (η t * A t) * γ t + η t * -(A t * γ t) = 0 := by
    noncomm_ring
  rw [← hzero]
  exact hprod

/-- Any pairing `η(t) * γ(t)` between a global dual lift `η` and a global horizontal
lift `γ` is constant across all `t : ℝ`. -/
theorem dual_mul_horizontalLift_const
    {A η γ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hη : IsDualMatrixHorizontalLift A η)
    (hγ : IsSmoothMatrixHorizontalLift A γ)
    (t t₀ : ℝ) :
    η t * γ t = η t₀ * γ t₀ := by
  refine is_const_of_deriv_eq_zero
    (fun τ => (hasDerivAt_dual_mul_horizontalLift (hη τ) (hγ τ)).differentiableAt)
    (fun τ => (hasDerivAt_dual_mul_horizontalLift (hη τ) (hγ τ)).deriv)
    t t₀

/-- **Global Horizontal-Lift Uniqueness via Left-Invertible Dual Frame:**
If `γ₁, γ₂` both satisfy `HasDerivAt γᵢ (-(A t * γᵢ t)) t`, agree at `t₀`, and `A` admits
a dual frame `η` (`HasDerivAt η (η t * A t) t`) that is pointwise left-invertible
(`∀ t, ∃ μ, μ * η t = 1` — in particular whenever `η t = (γ₁ t)⁻¹`), then `γ₁ = γ₂`
everywhere on `ℝ`. -/
theorem horizontalLift_unique_of_dualLeftInverse
    {A η γ₁ γ₂ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hη : IsDualMatrixHorizontalLift A η)
    (hinv : ∀ t : ℝ, ∃ μ : Matrix (Fin n) (Fin n) ℂ, μ * η t = 1)
    (h₁ : IsSmoothMatrixHorizontalLift A γ₁)
    (h₂ : IsSmoothMatrixHorizontalLift A γ₂)
    {t₀ : ℝ} (h₀ : γ₁ t₀ = γ₂ t₀) :
    ∀ t : ℝ, γ₁ t = γ₂ t := by
  intro t
  have hconst := dual_mul_horizontalLift_const hη
    (isSmoothMatrixHorizontalLift_sub h₁ h₂) t t₀
  rw [h₀, sub_self, mul_zero] at hconst
  obtain ⟨μ, hμ⟩ := hinv t
  have hdiff : γ₁ t - γ₂ t = 0 := by
    calc γ₁ t - γ₂ t
        = 1 * (γ₁ t - γ₂ t) := (one_mul _).symm
      _ = (μ * η t) * (γ₁ t - γ₂ t) := by rw [← hμ]
      _ = μ * (η t * (γ₁ t - γ₂ t)) := Matrix.mul_assoc _ _ _
      _ = μ * 0 := by rw [hconst]
      _ = 0 := mul_zero _
  exact sub_eq_zero.mp hdiff

/-- Specialization when `η` is the explicit two-sided inverse of `γ₁`
(`∀ t, γ₁ t * η t = 1`): `γ₂` necessarily equals `γ₁` everywhere. -/
theorem horizontalLift_unique_of_fundamentalInverse
    {A η γ₁ γ₂ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hη : IsDualMatrixHorizontalLift A η)
    (h_right_inv : ∀ t : ℝ, γ₁ t * η t = 1)
    (h₁ : IsSmoothMatrixHorizontalLift A γ₁)
    (h₂ : IsSmoothMatrixHorizontalLift A γ₂)
    {t₀ : ℝ} (h₀ : γ₁ t₀ = γ₂ t₀) :
    ∀ t : ℝ, γ₁ t = γ₂ t :=
  horizontalLift_unique_of_dualLeftInverse hη (fun t => ⟨γ₁ t, h_right_inv t⟩) h₁ h₂ h₀

/-! ## 3. Pure-Kernel Uniqueness Route II: Skew-Hermitian Unitary Conservation -/

/-- A connection 1-form pullback `A` is skew-Hermitian (`u(n)`-valued) if
`A t + (A t)ᴴ = 0` for every `t : ℝ`. -/
def IsSkewHermitianConnection (A : ℝ → Matrix (Fin n) (Fin n) ℂ) : Prop :=
  ∀ t : ℝ, A t + (A t)ᴴ = 0

/-- Equivalent conjugate-transpose form `(A t)ᴴ = - A t` of a skew-Hermitian connection. -/
theorem conjTranspose_eq_neg_of_skewHermitian {A : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hA : IsSkewHermitianConnection A) (t : ℝ) :
    (A t)ᴴ = -(A t) :=
  eq_neg_of_add_eq_zero_right (hA t)

/-- **Skew-Hermitian Gram-Matrix Conservation Law (`HasDerivAt` form):**
For any horizontal lift `γ` of a skew-Hermitian connection `A` (`A t + (A t)ᴴ = 0`),
the Gram matrix `t ↦ (γ t)ᴴ * γ t` has time derivative identically `0`. -/
theorem hasDerivAt_conjTranspose_mul_self_zero
    {A γ : ℝ → Matrix (Fin n) (Fin n) ℂ} {t : ℝ}
    (hskew : A t + (A t)ᴴ = 0)
    (hγ : HasDerivAt γ (-(A t * γ t)) t) :
    HasDerivAt (fun τ => (γ τ)ᴴ * γ τ) 0 t := by
  have hprod : HasDerivAt (fun τ => star (γ τ) * γ τ)
      (star (-(A t * γ t)) * γ t + star (γ t) * -(A t * γ t)) t :=
    hγ.star.mul hγ
  have hA_neg : star (A t) = -(A t) :=
    eq_neg_of_add_eq_zero_right hskew
  have hzero : star (-(A t * γ t)) * γ t + star (γ t) * -(A t * γ t) = 0 := by
    rw [star_neg, star_mul, hA_neg]
    noncomm_ring
  change HasDerivAt (fun τ => star (γ τ) * γ τ) 0 t
  rw [← hzero]
  exact hprod

/-- Along any global horizontal lift `γ` of a skew-Hermitian connection `A`,
the Gram matrix `(γ t)ᴴ * γ t` is conserved for all `t, t₀ : ℝ`. -/
theorem conjTranspose_mul_self_const_of_skewHermitian
    {A γ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hA : IsSkewHermitianConnection A)
    (hγ : IsSmoothMatrixHorizontalLift A γ)
    (t t₀ : ℝ) :
    (γ t)ᴴ * γ t = (γ t₀)ᴴ * γ t₀ := by
  refine is_const_of_deriv_eq_zero
    (fun τ => (hasDerivAt_conjTranspose_mul_self_zero (hA τ) (hγ τ)).differentiableAt)
    (fun τ => (hasDerivAt_conjTranspose_mul_self_zero (hA τ) (hγ τ)).deriv)
    t t₀

/-- Frobenius norm squared `∑ i, ∑ j, ‖M i j‖ ^ 2` of an `n × n` complex matrix. -/
noncomputable def frobeniusNormSq (M : Matrix (Fin n) (Fin n) ℂ) : ℝ :=
  ∑ i : Fin n, ∑ j : Fin n, ‖M i j‖ ^ 2

/-- Helper scalar identity `‖z‖ ^ 2 = (star z * z).re` on `ℂ`. -/
private lemma complex_norm_sq_eq_star_mul_re (z : ℂ) :
    ‖z‖ ^ 2 = (star z * z).re := by
  rw [Complex.star_def, mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq,
    Complex.ofReal_re]

/-- Algebraic tie: `frobeniusNormSq M` equals the real trace of `Mᴴ * M`. -/
theorem frobeniusNormSq_eq_re_trace_conjTranspose_mul
    (M : Matrix (Fin n) (Fin n) ℂ) :
    frobeniusNormSq M = ∑ j : Fin n, ((Mᴴ * M) j j).re := by
  unfold frobeniusNormSq
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  have hdiag : (Mᴴ * M) j j = ∑ i : Fin n, star (M i j) * M i j := by
    simp [Matrix.mul_apply, Matrix.conjTranspose_apply]
  rw [hdiag, Complex.re_sum]
  exact Finset.sum_congr rfl fun i _ => complex_norm_sq_eq_star_mul_re (M i j)

/-- Exact vanishing criterion: `Mᴴ * M = 0` implies every entry of `M` is `0`. -/
theorem eq_zero_of_conjTranspose_mul_self_eq_zero
    {M : Matrix (Fin n) (Fin n) ℂ} (h : Mᴴ * M = 0) :
    M = 0 := by
  have hnorm : frobeniusNormSq M = 0 := by
    rw [frobeniusNormSq_eq_re_trace_conjTranspose_mul, h]
    simp
  ext i j
  have hsum_i : ∑ c : Fin n, ‖M i c‖ ^ 2 = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun r _ =>
      Finset.sum_nonneg (fun c _ => sq_nonneg ‖M r c‖))).mp hnorm i (Finset.mem_univ i)
  have hij_sq : ‖M i j‖ ^ 2 = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun c _ => sq_nonneg ‖M i c‖)).mp
      hsum_i j (Finset.mem_univ j)
  exact norm_eq_zero.mp (sq_eq_zero_iff.mp hij_sq)

/-- Frobenius norm squared is conserved along every horizontal lift of a
skew-Hermitian connection. -/
theorem frobeniusNormSq_const_of_skewHermitian
    {A γ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hA : IsSkewHermitianConnection A)
    (hγ : IsSmoothMatrixHorizontalLift A γ)
    (t t₀ : ℝ) :
    frobeniusNormSq (γ t) = frobeniusNormSq (γ t₀) := by
  rw [frobeniusNormSq_eq_re_trace_conjTranspose_mul,
    frobeniusNormSq_eq_re_trace_conjTranspose_mul,
    conjTranspose_mul_self_const_of_skewHermitian hA hγ t t₀]

/-- **Unconditional Global Horizontal-Lift Uniqueness for Skew-Hermitian Connections:**
For ANY `u(n)`-valued connection pullback `A` (`∀ t, A t + (A t)ᴴ = 0` — without
assuming continuity bounds on `A` or existence of a fundamental inverse!), any two
global $C^1$ horizontal lifts `γ₁, γ₂` agreeing at `t₀` are equal everywhere on `ℝ`. -/
theorem horizontalLift_unique_of_skewHermitian
    {A γ₁ γ₂ : ℝ → Matrix (Fin n) (Fin n) ℂ}
    (hA : IsSkewHermitianConnection A)
    (h₁ : IsSmoothMatrixHorizontalLift A γ₁)
    (h₂ : IsSmoothMatrixHorizontalLift A γ₂)
    {t₀ : ℝ} (h₀ : γ₁ t₀ = γ₂ t₀) :
    ∀ t : ℝ, γ₁ t = γ₂ t := by
  intro t
  have hgram := conjTranspose_mul_self_const_of_skewHermitian hA
    (isSmoothMatrixHorizontalLift_sub h₁ h₂) t t₀
  rw [h₀, sub_self, conjTranspose_zero, zero_mul] at hgram
  exact sub_eq_zero.mp (eq_zero_of_conjTranspose_mul_self_eq_zero hgram)

/-- **Interval Horizontal-Lift Uniqueness on `[a, b]` for Skew-Hermitian Connections:**
Any two interval horizontal lifts `γ₁, γ₂` on `[a, b]` agreeing at the initial endpoint `a`
agree at every `t ∈ [a, b]`. -/
theorem intervalHorizontalLift_unique_of_skewHermitian
    {A γ₁ γ₂ : ℝ → Matrix (Fin n) (Fin n) ℂ} {a b : ℝ}
    (hA : ∀ t ∈ Ico a b, A t + (A t)ᴴ = 0)
    (h₁ : IsIntervalMatrixHorizontalLift A a b γ₁)
    (h₂ : IsIntervalMatrixHorizontalLift A a b γ₂)
    (ha : γ₁ a = γ₂ a) :
    EqOn γ₁ γ₂ (Icc a b) := by
  intro t ht
  let δ : ℝ → Matrix (Fin n) (Fin n) ℂ := fun τ => γ₁ τ - γ₂ τ
  have hδ_cont : ContinuousOn δ (Icc a b) := h₁.1.sub h₂.1
  have hgram_const : ∀ τ ∈ Icc a b, star (δ τ) * δ τ = star (δ a) * δ a := by
    refine constant_of_has_deriv_right_zero (hδ_cont.star.mul hδ_cont) ?_
    intro τ hτ
    have hd : HasDerivWithinAt δ (-(A τ * δ τ)) (Ici τ) τ := by
      have hsub : HasDerivWithinAt δ (-(A τ * γ₁ τ) - -(A τ * γ₂ τ)) (Ici τ) τ :=
        (h₁.2 τ hτ).sub (h₂.2 τ hτ)
      have halg : -(A τ * γ₁ τ) - -(A τ * γ₂ τ) = -(A τ * δ τ) := by
        dsimp only [δ]; noncomm_ring
      rw [← halg]
      exact hsub
    have hprod : HasDerivWithinAt (fun x => star (δ x) * δ x)
        (star (-(A τ * δ τ)) * δ τ + star (δ τ) * -(A τ * δ τ)) (Ici τ) τ :=
      (hd.star).mul hd
    have hA_neg : star (A τ) = -(A τ) :=
      eq_neg_of_add_eq_zero_right (hA τ hτ)
    have hzero : star (-(A τ * δ τ)) * δ τ + star (δ τ) * -(A τ * δ τ) = 0 := by
      rw [star_neg, star_mul, hA_neg]
      noncomm_ring
    change HasDerivWithinAt (fun x => star (δ x) * δ x) 0 (Ici τ) τ
    rw [← hzero]
    exact hprod
  have hgram_t : (δ t)ᴴ * δ t = 0 := by
    change star (δ t) * δ t = 0
    rw [hgram_const t ht]
    simp [δ, ha]
  exact sub_eq_zero.mp (eq_zero_of_conjTranspose_mul_self_eq_zero hgram_t)

end MatrixInstances

/-! ## 4. Non-Trivial Concrete $SU(2)$ Horizontal-Lift Positive Control -/

/-- Constant non-diagonal `su(2)` connection matrix
`A_ω = !![0, ω; -ω, 0]` (real anti-symmetric, hence skew-Hermitian and traceless). -/
def su2ConstConnection (ω : ℝ) : ℝ → Matrix (Fin 2) (Fin 2) ℂ :=
  fun _ => !![0, (ω : ℂ); -(ω : ℂ), 0]

/-- Explicit smooth `SU(2)` horizontal-lift curve
`γ_ω(t) = !![cos(ω t), -sin(ω t); sin(ω t), cos(ω t)]` solving `γ_ω' = - A_ω * γ_ω`. -/
noncomputable def su2RotationLift (ω : ℝ) (t : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![(Real.cos (ω * t) : ℂ), -(Real.sin (ω * t) : ℂ);
     (Real.sin (ω * t) : ℂ),  (Real.cos (ω * t) : ℂ)]

/-- `su2ConstConnection ω` is skew-Hermitian everywhere. -/
theorem isSkewHermitian_su2ConstConnection (ω : ℝ) :
    IsSkewHermitianConnection (su2ConstConnection ω) := by
  intro t
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [su2ConstConnection, Matrix.conjTranspose_apply]

/-- **Positive Control:** `su2RotationLift ω` is a genuine global $C^1$ horizontal lift
of `su2ConstConnection ω` under the row-sum operator norm, with non-constant holonomy. -/
theorem isSmoothMatrixHorizontalLift_su2RotationLift (ω : ℝ) :
    IsSmoothMatrixHorizontalLift (su2ConstConnection ω) (su2RotationLift ω) := by
  have : FiniteDimensional ℝ (Matrix (Fin 2) (Fin 2) ℂ) :=
    inferInstanceAs (Module.Finite ℝ (Fin 2 → Fin 2 → ℂ))
  intro t
  let I₂ : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, 1]
  let J₂ : Matrix (Fin 2) (Fin 2) ℂ := !![0, -1; 1, 0]
  have hdecompR : su2RotationLift ω =
      fun τ : ℝ => Real.cos (ω * τ) • I₂ + Real.sin (ω * τ) • J₂ := by
    funext τ
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [su2RotationLift, I₂, J₂, Complex.real_smul]
  have hlin : HasDerivAt (fun τ : ℝ => ω * τ) ω t := by
    simpa using (hasDerivAt_id t).const_mul ω
  have hcos : HasDerivAt (fun τ : ℝ => Real.cos (ω * τ)) (-Real.sin (ω * t) * ω) t :=
    (Real.hasDerivAt_cos (ω * t)).comp t hlin
  have hsin : HasDerivAt (fun τ : ℝ => Real.sin (ω * τ)) (Real.cos (ω * t) * ω) t :=
    (Real.hasDerivAt_sin (ω * t)).comp t hlin
  have hcomb : HasDerivAt (fun τ : ℝ => Real.cos (ω * τ) • I₂ + Real.sin (ω * τ) • J₂)
      ((-Real.sin (ω * t) * ω) • I₂ + (Real.cos (ω * t) * ω) • J₂) t :=
    (hcos.smul_const I₂).add (hsin.smul_const J₂)
  have hrhs : -(su2ConstConnection ω t * su2RotationLift ω t) =
      (-Real.sin (ω * t) * ω) • I₂ + (Real.cos (ω * t) * ω) • J₂ := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [su2ConstConnection, su2RotationLift, I₂, J₂, Complex.real_smul] <;> ring
  rw [← hrhs] at hcomb
  rw [← hdecompR] at hcomb
  exact hcomb

/-- Non-triviality witness: at `ω = 1`, `su2RotationLift 1` moves `(1, 0; 0, 1)` at `t = 0`
to `(0, -1; 1, 0) ≠ 1` at `t = π / 2`. -/
theorem su2RotationLift_nontrivial :
    su2RotationLift 1 0 = 1 ∧ su2RotationLift 1 (Real.pi / 2) ≠ su2RotationLift 1 0 := by
  refine ⟨?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [su2RotationLift]
  · intro heq
    have h00 := congr_fun (congr_fun heq 0) 0
    simp [su2RotationLift, Real.cos_pi_div_two] at h00

/-! ## 5. Domain-Typed Euclidean Semigroups on `{τ : ℝ // 0 ≤ τ}` -/

/-- Non-negative Euclidean time domain `{τ : ℝ // 0 ≤ τ}`. -/
abbrev NonnegTime : Type := {τ : ℝ // 0 ≤ τ}

namespace NonnegTime

/-- Zero in `NonnegTime`. -/
def zero : NonnegTime := ⟨0, le_refl 0⟩

/-- Addition on `NonnegTime`. -/
def add (s t : NonnegTime) : NonnegTime := ⟨s.1 + t.1, add_nonneg s.2 t.2⟩

/-- Unit step `1 ∈ NonnegTime`. -/
def one : NonnegTime := ⟨1, zero_le_one⟩

/-- Step `2 ∈ NonnegTime`. -/
def two : NonnegTime := ⟨2, by norm_num⟩

theorem one_add_one : add one one = two := by
  ext; norm_num [add, one, two]

end NonnegTime

/-- Domain-typed one-parameter semigroup on `NonnegTime = {τ : ℝ // 0 ≤ τ}` taking values
in a monoid `M` (for instance `M = (H →L[ℂ] H)` on a Hilbert space `H`).
Typing the parameter on `{τ : ℝ // 0 ≤ τ}` states the Euclidean semigroup law
`T(s + t) = T(s) T(t)` honestly where `e^{-τ H}` is bounded, without fabricating values
at negative times. -/
structure NonnegSemigroup (M : Type*) [Monoid M] where
  /-- Semigroup operator at non-negative Euclidean time `τ ≥ 0`. -/
  op : NonnegTime → M
  /-- Identity at `τ = 0`. -/
  map_zero : op NonnegTime.zero = 1
  /-- Genuine semigroup law on `{τ : ℝ // 0 ≤ τ}`. -/
  map_add : ∀ s t : NonnegTime, op (NonnegTime.add s t) = op s * op t

/-- Hilbert-space specialization: a domain-typed contractive self-adjoint Euclidean
semigroup on `H →L[ℂ] H`. -/
structure ContractiveEuclideanSemigroup (H : Type*)
    [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    extends NonnegSemigroup (H →L[ℂ] H) where
  /-- Each `T(τ)` (`τ ≥ 0`) is self-adjoint (`⟨T(τ) x, y⟩ = ⟨x, T(τ) y⟩`). -/
  isSelfAdjoint : ∀ τ : NonnegTime, ContinuousLinearMap.adjoint (op τ) = op τ
  /-- Each `T(τ)` (`τ ≥ 0`) is a contraction (`‖T(τ)‖ ≤ 1`). -/
  norm_le_one : ∀ τ : NonnegTime, ‖op τ‖ ≤ 1

/-- Naive totalization of a `NonnegSemigroup M` to all of `ℝ` by returning `1` (`id`)
for `t < 0` — the exact junk-extension anti-pattern audited in `OSTheory`. -/
noncomputable def totalizeWithId {M : Type*} [Monoid M]
    (T : NonnegSemigroup M) (t : ℝ) : M :=
  if h : 0 ≤ t then T.op ⟨t, h⟩ else 1

/-- **Refutation of Global `ℝ`-Additivity at `(t = 1, s = -1)`:**
If `T(1) ≠ 1`, extending `T` to `ℝ` via `if 0 ≤ t then T(t) else 1` VIOLATES
`S(1 + (-1)) = S(1) * S(-1)` because `S(0) = 1` whereas `S(1) * S(-1) = T(1) * 1 = T(1)`. -/
theorem totalizeWithId_ne_at_one_neg_one {M : Type*} [Monoid M]
    (T : NonnegSemigroup M) (hne : T.op NonnegTime.one ≠ 1) :
    totalizeWithId T (1 + (-1 : ℝ)) ≠
      totalizeWithId T 1 * totalizeWithId T (-1) := by
  have h0 : totalizeWithId T (1 + (-1 : ℝ)) = 1 := by
    have hz : (1 : ℝ) + (-1 : ℝ) = 0 := by ring
    have hle0 : (0 : ℝ) ≤ 0 := le_rfl
    rw [hz]
    simp only [totalizeWithId, hle0, ↓reduceDIte]
    exact T.map_zero
  have h1 : totalizeWithId T 1 = T.op NonnegTime.one := by
    have hpos1 : (0 : ℝ) ≤ 1 := zero_le_one
    simp only [totalizeWithId, hpos1, ↓reduceDIte, NonnegTime.one]
  have hm1 : totalizeWithId T (-1) = 1 := by
    have hneg : ¬ (0 : ℝ) ≤ -1 := by norm_num
    simp only [totalizeWithId, hneg, ↓reduceDIte]
  rw [h0, h1, hm1, mul_one]
  exact hne.symm

/-- Corollary: global additivity `∀ t s : ℝ, S(t + s) = S(t) * S(s)` of `totalizeWithId T`
is **refuted** whenever `T(1) ≠ 1`. -/
theorem not_forall_add_totalizeWithId {M : Type*} [Monoid M]
    (T : NonnegSemigroup M) (hne : T.op NonnegTime.one ≠ 1) :
    ¬ (∀ t s : ℝ, totalizeWithId T (t + s) = totalizeWithId T t * totalizeWithId T s) :=
  fun hall => totalizeWithId_ne_at_one_neg_one T hne (hall 1 (-1))

/-- **Second Refutation Witness at `(t = 2, s = -1)`:**
Whenever `T(1) * T(1) ≠ T(1)` (any non-idempotent decay such as `e^{-m}` with `m > 0`),
evaluating at `t = 2, s = -1` independently refutes `S(2 + (-1)) = S(2) * S(-1)`, since
`S(1) = T(1)` whereas `S(2) * S(-1) = T(2) * 1 = T(1) * T(1)`. -/
theorem totalizeWithId_ne_at_two_neg_one {M : Type*} [Monoid M]
    (T : NonnegSemigroup M)
    (hsq : T.op NonnegTime.one * T.op NonnegTime.one ≠ T.op NonnegTime.one) :
    totalizeWithId T (2 + (-1 : ℝ)) ≠
      totalizeWithId T 2 * totalizeWithId T (-1) := by
  have h2m1 : (2 : ℝ) + (-1 : ℝ) = 1 := by ring
  have h1 : totalizeWithId T 1 = T.op NonnegTime.one := by
    have hpos1 : (0 : ℝ) ≤ 1 := zero_le_one
    simp only [totalizeWithId, hpos1, ↓reduceDIte, NonnegTime.one]
  have h2 : totalizeWithId T 2 = T.op NonnegTime.one * T.op NonnegTime.one := by
    have hpos2 : (0 : ℝ) ≤ 2 := by norm_num
    simp only [totalizeWithId, hpos2, ↓reduceDIte]
    change T.op NonnegTime.two = _
    rw [← NonnegTime.one_add_one, T.map_add]
  have hm1 : totalizeWithId T (-1) = 1 := by
    have hneg : ¬ (0 : ℝ) ≤ -1 := by norm_num
    simp only [totalizeWithId, hneg, ↓reduceDIte]
  rw [h2m1, h1, h2, hm1, mul_one]
  exact hsq.symm

/-- Concrete inhabited positive-mass Euclidean semigroup on `ℂ`: `τ ↦ e^{-m τ} • id`
for `m ≥ 0`. -/
noncomputable def scalarMassSemigroup (m : ℝ) (hm : 0 ≤ m) :
    ContractiveEuclideanSemigroup ℂ where
  op τ := (Real.exp (-m * τ.1) : ℝ) • ContinuousLinearMap.id ℂ ℂ
  map_zero := by
    simp [NonnegTime.zero]
    rfl
  map_add s t := by
    ext
    simp [NonnegTime.add, mul_add, Real.exp_add, Complex.real_smul]
    ring
  isSelfAdjoint τ := by
    change ContinuousLinearMap.adjoint
        (((Real.exp (-m * τ.1) : ℝ) : ℂ) • ContinuousLinearMap.id ℂ ℂ) =
      ((Real.exp (-m * τ.1) : ℝ) : ℂ) • ContinuousLinearMap.id ℂ ℂ
    rw [map_smulₛₗ ContinuousLinearMap.adjoint, ContinuousLinearMap.adjoint_id,
      Complex.conj_ofReal]
  norm_le_one τ := by
    have hexp_pos : 0 ≤ Real.exp (-m * τ.1) := (Real.exp_pos _).le
    have hexp_le : Real.exp (-m * τ.1) ≤ 1 := by
      apply Real.exp_le_one_iff.mpr
      nlinarith [τ.2]
    calc ‖(Real.exp (-m * τ.1) : ℝ) • ContinuousLinearMap.id ℂ ℂ‖
        = ‖Real.exp (-m * τ.1)‖ * ‖ContinuousLinearMap.id ℂ ℂ‖ := norm_smul _ _
      _ ≤ 1 * 1 := by
          rw [Real.norm_of_nonneg hexp_pos]
          exact mul_le_mul hexp_le ContinuousLinearMap.norm_id_le
            (norm_nonneg _) zero_le_one
      _ = 1 := one_mul 1

/-- For every strictly positive mass `m > 0`, `scalarMassSemigroup m` has `T(1) ≠ 1`
and therefore concretely refutes global `ℝ`-additivity of `totalizeWithId`. -/
theorem scalarMassSemigroup_refutes_totalization {m : ℝ} (hm : 0 < m) :
    ¬ (∀ t s : ℝ,
      totalizeWithId (scalarMassSemigroup m hm.le).toNonnegSemigroup (t + s) =
        totalizeWithId (scalarMassSemigroup m hm.le).toNonnegSemigroup t *
          totalizeWithId (scalarMassSemigroup m hm.le).toNonnegSemigroup s) := by
  apply not_forall_add_totalizeWithId
  intro heq
  have h1 : ((scalarMassSemigroup m hm.le).op NonnegTime.one 1).re =
      ((1 : ℂ →L[ℂ] ℂ) 1).re :=
    congr_arg (fun L : ℂ →L[ℂ] ℂ => (L 1).re) heq
  change (Real.exp (-m * (1 : ℝ)) • (1 : ℂ)).re = (1 : ℂ).re at h1
  simp only [Complex.real_smul, mul_one, Complex.ofReal_re, Complex.one_re] at h1
  have hlt : Real.exp (-m) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  linarith

/-! ## 6. Inline Type-Checks & Concrete Instantiations -/

#check @IsSmoothMatrixHorizontalLift
#check @horizontalLift_unique_of_dualLeftInverse
#check @horizontalLift_unique_of_fundamentalInverse
#check @hasDerivAt_conjTranspose_mul_self_zero
#check @horizontalLift_unique_of_skewHermitian
#check @intervalHorizontalLift_unique_of_skewHermitian
#check @isSmoothMatrixHorizontalLift_su2RotationLift
#check @NonnegSemigroup
#check @ContractiveEuclideanSemigroup
#check @not_forall_add_totalizeWithId
#check @totalizeWithId_ne_at_two_neg_one
#check @scalarMassSemigroup_refutes_totalization

-- Concrete instantiation: any global horizontal lift of `su2ConstConnection ω`
-- starting at `1` at `t = 0` equals `su2RotationLift ω` everywhere!
example (ω : ℝ) (γ : ℝ → Matrix (Fin 2) (Fin 2) ℂ)
    (hγ : IsSmoothMatrixHorizontalLift (su2ConstConnection ω) γ)
    (h0 : γ 0 = su2RotationLift ω 0) (t : ℝ) :
    γ t = su2RotationLift ω t :=
  horizontalLift_unique_of_skewHermitian
    (isSkewHermitian_su2ConstConnection ω) hγ
    (isSmoothMatrixHorizontalLift_su2RotationLift ω) h0 t

-- Concrete instantiation: `m = 1` Euclidean semigroup refutes ℝ-totalization.
example :
    ¬ (∀ t s : ℝ,
      totalizeWithId (scalarMassSemigroup 1 zero_le_one).toNonnegSemigroup (t + s) =
        totalizeWithId (scalarMassSemigroup 1 zero_le_one).toNonnegSemigroup t *
          totalizeWithId (scalarMassSemigroup 1 zero_le_one).toNonnegSemigroup s) :=
  scalarMassSemigroup_refutes_totalization zero_lt_one

end PhysProof.Geometry.FiberBundle

-- ============================================================
-- Mechanical honesty guards: 0 sorrys, 0 custom axioms.
namespace PhysProof.Geometry.FiberBundle
assert_no_sorry matrix_entry_nnnorm_le
assert_no_sorry hasDerivAt_matrix_entry
assert_no_sorry isSmoothMatrixHorizontalLift_sub
assert_no_sorry hasDerivAt_dual_mul_horizontalLift
assert_no_sorry dual_mul_horizontalLift_const
assert_no_sorry horizontalLift_unique_of_dualLeftInverse
assert_no_sorry horizontalLift_unique_of_fundamentalInverse
assert_no_sorry hasDerivAt_conjTranspose_mul_self_zero
assert_no_sorry conjTranspose_mul_self_const_of_skewHermitian
assert_no_sorry frobeniusNormSq_eq_re_trace_conjTranspose_mul
assert_no_sorry eq_zero_of_conjTranspose_mul_self_eq_zero
assert_no_sorry frobeniusNormSq_const_of_skewHermitian
assert_no_sorry horizontalLift_unique_of_skewHermitian
assert_no_sorry intervalHorizontalLift_unique_of_skewHermitian
assert_no_sorry isSkewHermitian_su2ConstConnection
assert_no_sorry isSmoothMatrixHorizontalLift_su2RotationLift
assert_no_sorry su2RotationLift_nontrivial
assert_no_sorry totalizeWithId_ne_at_one_neg_one
assert_no_sorry not_forall_add_totalizeWithId
assert_no_sorry totalizeWithId_ne_at_two_neg_one
assert_no_sorry scalarMassSemigroup
assert_no_sorry scalarMassSemigroup_refutes_totalization

assert_pure_kernel matrix_entry_nnnorm_le
assert_pure_kernel hasDerivAt_matrix_entry
assert_pure_kernel isSmoothMatrixHorizontalLift_sub
assert_pure_kernel hasDerivAt_dual_mul_horizontalLift
assert_pure_kernel dual_mul_horizontalLift_const
assert_pure_kernel horizontalLift_unique_of_dualLeftInverse
assert_pure_kernel horizontalLift_unique_of_fundamentalInverse
assert_pure_kernel hasDerivAt_conjTranspose_mul_self_zero
assert_pure_kernel conjTranspose_mul_self_const_of_skewHermitian
assert_pure_kernel frobeniusNormSq_eq_re_trace_conjTranspose_mul
assert_pure_kernel eq_zero_of_conjTranspose_mul_self_eq_zero
assert_pure_kernel frobeniusNormSq_const_of_skewHermitian
assert_pure_kernel horizontalLift_unique_of_skewHermitian
assert_pure_kernel intervalHorizontalLift_unique_of_skewHermitian
assert_pure_kernel isSkewHermitian_su2ConstConnection
assert_pure_kernel isSmoothMatrixHorizontalLift_su2RotationLift
assert_pure_kernel su2RotationLift_nontrivial
assert_pure_kernel totalizeWithId_ne_at_one_neg_one
assert_pure_kernel not_forall_add_totalizeWithId
assert_pure_kernel totalizeWithId_ne_at_two_neg_one
assert_pure_kernel scalarMassSemigroup
assert_pure_kernel scalarMassSemigroup_refutes_totalization
end PhysProof.Geometry.FiberBundle

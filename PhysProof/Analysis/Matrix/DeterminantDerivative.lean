/- @dashboard
id: matrix_determinant_derivative
label: Determinant Derivative (Jacobi / Liouville)
phase: 1
difficulty: medium
blockedBy:
desc: Jacobi's formula in row form -- the derivative of `t -> det (g t)` along a differentiable matrix curve is the sum over rows `j` of the determinant of `g t` with row `j` replaced by the corresponding row of the velocity. Built in-house per the Yang-Mills charter: Mathlib carries neither the formula nor any differentiability instance for `Matrix.det`, and lists the companion identity `det (exp A) = exp (trace A)` as an open TODO (`Analysis/Normed/Algebra/MatrixExponential.lean`). The specialisation this file exists for is Liouville's theorem -- when the velocity is `X * g t`, the derivative collapses to `trace X * det (g t)`, so a traceless coefficient conserves the determinant exactly.
relevance: The determinant is the one invariant separating SU(n) from U(n), and every route to it runs through the derivative of `det` along a curve. With this file the matrix-grade horizontal-lift road reaches the SPECIAL unitary group -- the actual Yang-Mills structure group -- rather than stopping at U(n). It is stated for a general normed commutative algebra and a general parameter field, so it serves any later flow argument (one-parameter subgroups, Wronskians, volume-preserving flows) rather than only this one.
diffRationale: Medium. The analytic half is a product rule over the permutation sum (`HasDerivWithinAt.fun_finset_prod` applied per permutation, then summed); the algebraic half is Mathlib's `det_updateRow_sum`. The work is the index bookkeeping that identifies the resulting double sum with a sum of row-replaced determinants.
ref: Jacobi (1841); Bellman, Introduction to Matrix Analysis, Ch. 10; Hartman, Ordinary Differential Equations, Thm IV.1.2 (Liouville)
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Determinant/Basic.html
links:
  - Mathlib det_updateRow_sum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Determinant/Basic.html | docs
  - Mathlib HasDerivWithinAt.finset_prod | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/Deriv/Mul.html | docs
  - Hartman ODE | https://doi.org/10.1137/1.9780898719222 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-18
---
# Jacobi's formula, in house

`Matrix.det` is a polynomial in the entries, so a curve of matrices that is
differentiable entrywise has a differentiable determinant. Mathlib does not
say so anywhere: there is no `Differentiable`/`ContDiff` instance for
`Matrix.det`, no Jacobi formula, and the closest companion result
(`det (exp A) = exp (trace A)`) sits in the TODO list at the head of
`Mathlib/Analysis/Normed/Algebra/MatrixExponential.lean`. Both facts were
measured before this file was written; so was the absence of any
det-derivative machinery in PhysProof itself.

## The two halves

**Analytic.** Write `det M = sum over permutations of (sign) * prod over
rows i of M i (sigma i)`. Each summand is a finite product of
differentiable scalar functions, so `HasDerivWithinAt.fun_finset_prod`
differentiates it: the derivative of the product is the sum, over the
factor `j` being differentiated, of the velocity entry `g' j (sigma j)`
times the product of the remaining factors. Summing over permutations and
exchanging the two sums gives exactly the permutation expansion of the
determinant of `g t` with row `j` replaced by row `j` of `g'`.

**Algebraic.** For the linear field `g' = X * g`, row `j` of `X * g` is
`sum over k of X j k` times row `k` of `g` -- a linear combination of the
rows of `g` itself. Mathlib's `det_updateRow_sum` says that replacing a row
by a combination of rows multiplies the determinant by the coefficient of
that same row, so every off-diagonal `X j k` dies and only `X j j`
survives. Summing over `j` leaves `trace X * det (g t)`.

## What this is not

The formula here is the *row* form. The column form is its transpose and
is not stated separately. Nothing in this file mentions unitarity, anti-
Hermiticity, or a gauge group: it is a statement about a differentiable
curve in a matrix algebra over a normed commutative ring. The application
that motivated it -- SU(n) staying-in-the-group along the horizontal-lift
ODE -- lives in `Geometry/FiberBundle/MatrixHorizontalLift.lean` and
imports this file rather than duplicating it.
-/

/- NARRATIVE
This module proves Jacobi's formula: how the determinant of a moving matrix
changes as the matrix moves. The determinant is a single number squeezed out
of n^2 entries, and the question is what its rate of change is when every
entry is moving at once. The answer has a clean shape -- freeze all rows but
one, let that single row move, take the determinant, and add up the n answers
you get by choosing which row moves. The proof runs the product rule through
the permutation expansion of the determinant and then recognises the resulting
double sum as exactly that list of row-replaced determinants.

The specialisation is Liouville's theorem, and it is the reason the file
exists. When the velocity of the curve is a fixed matrix X acting on the left,
each moving row becomes a combination of the frozen rows -- and a determinant
cannot see a row's own copy inside another row, so only the diagonal
coefficient X j j survives each term. Adding those up gives the trace. A
traceless X therefore leaves the determinant exactly constant, which is the
difference between a flow that stays in the unitary group and one that stays
in the SPECIAL unitary group.

Neither half was available upstream. Mathlib has no derivative for
Matrix.det at all and marks the closely related det-of-exponential identity
as an open TODO; PhysProof had nothing. What Mathlib did supply, and what
made this cheap rather than expensive, is det_updateRow_sum -- the algebraic
statement that replacing a row by a linear combination of rows scales the
determinant by that row's own coefficient.
-/

/- PLAIN
A determinant is the signed volume of the box spanned by a matrix's rows.
Ask how fast that volume grows while every edge of the box is moving at
once, and the answer is simpler than it sounds: move one edge at a time,
holding the others still, measure how fast the volume changes, and add up
those n answers. That is the whole formula.

The case that matters here is a box whose edges are each being dragged by
the same fixed rule -- every edge's velocity is some mixture of the current
edges. A volume cannot notice an edge being nudged along a direction it
already contains (that motion slides the box sideways without changing its
size), so only the part of each edge's velocity pointing along ITSELF
counts. Add up those self-components and you get the trace. If the trace is
zero, the box shears and spins but its volume never changes at all.
confidence: 84
breaks: "volume" is signed and complex-valued here, not a positive real
measure, so the picture of a box growing or shrinking is only faithful over
the reals; "moving one edge at a time" is the product rule and reads as a
physical procedure rather than an algebraic identity; and the shearing image
suggests continuity in time is enough, when the theorem needs each entry to
be genuinely differentiable at the point in question.
-/

import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace MatrixDeterminantDerivative

open Matrix Finset

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜]
variable {𝔸 : Type*} [NormedCommRing 𝔸] [NormedAlgebra 𝕜 𝔸]
variable {n : Type*} [Fintype n] [DecidableEq n]

/-! ## The row-indexed permutation expansion

Mathlib's `Matrix.det_apply'` expands the determinant with the permutation
acting on the ROW index (`∏ i, M (σ i) i`). Differentiating along a curve is
more natural with the permutation acting on the COLUMN index, because then
the factor indexed by `j` is exactly "row `j` of the matrix". The two are
transposes of each other. -/

/-- The determinant expanded with the permutation on the column index:
`det M = ∑_σ sign σ · ∏_i M i (σ i)`. This is `Matrix.det_apply'` applied to
the transpose. -/
theorem det_eq_sum_perm_row (M : Matrix n n 𝔸) :
    M.det = ∑ σ : Equiv.Perm n, ((Equiv.Perm.sign σ : ℤ) : 𝔸) * ∏ i, M i (σ i) := by
  rw [← Matrix.det_transpose, Matrix.det_apply']
  rfl

/-- The permutation expansion of a determinant with one row replaced: the
replaced row contributes the single factor `v (σ j)`, and the remaining
factors run over the other rows of `M`. -/
theorem det_updateRow_eq_sum_perm (M : Matrix n n 𝔸) (j : n) (v : n → 𝔸) :
    (M.updateRow j v).det
      = ∑ σ : Equiv.Perm n, ((Equiv.Perm.sign σ : ℤ) : 𝔸) *
          ((∏ i ∈ Finset.univ.erase j, M i (σ i)) * v (σ j)) := by
  rw [det_eq_sum_perm_row]
  refine Finset.sum_congr rfl fun σ _ => ?_
  congr 1
  rw [← Finset.mul_prod_erase Finset.univ (fun i => (M.updateRow j v) i (σ i))
    (Finset.mem_univ j), mul_comm]
  congr 1
  · refine Finset.prod_congr rfl fun i hi => ?_
    rw [Matrix.updateRow_ne (Finset.ne_of_mem_erase hi)]
  · rw [Matrix.updateRow_self]

/-- Entrywise continuity lifts to the determinant: `det` is a polynomial in
the entries, so a matrix-valued map whose entries are continuous on `s` has a
determinant continuous on `s`. Convenience companion to the derivative
formula — the mean-value constancy arguments that consume Jacobi's formula
need exactly this hypothesis. -/
theorem continuousOn_det {X : Type*} [TopologicalSpace X]
    (g : X → Matrix n n 𝔸) (s : Set X)
    (hg : ∀ i j, ContinuousOn (fun x => g x i j) s) :
    ContinuousOn (fun x => (g x).det) s := by
  have hrw : (fun x => (g x).det)
      = fun x => ∑ σ : Equiv.Perm n, ((Equiv.Perm.sign σ : ℤ) : 𝔸) * ∏ i, g x i (σ i) := by
    funext x
    exact det_eq_sum_perm_row (g x)
  rw [hrw]
  exact continuousOn_finset_sum _ fun σ _ =>
    continuousOn_const.mul (continuousOn_finset_prod _ fun i _ => hg i (σ i))

/-! ## Jacobi's formula -/

/-- **Jacobi's formula (row form), within a set.** If every entry of the
matrix curve `g` has a derivative-within-`s` at `t`, then so does
`t ↦ det (g t)`, and its value is the sum over rows `j` of the determinant of
`g t` with row `j` replaced by row `j` of the velocity.

This is the in-house build of a result Mathlib does not carry in any form
(charter Layer 1 adjacency; `docs/YANG-MILLS-CONSTRUCTION.md`). -/
theorem hasDerivWithinAt_det
    (g : 𝕜 → Matrix n n 𝔸) (g' : Matrix n n 𝔸) (s : Set 𝕜) (t : 𝕜)
    (hg : ∀ i j, HasDerivWithinAt (fun τ => g τ i j) (g' i j) s t) :
    HasDerivWithinAt (fun τ => (g τ).det)
      (∑ j, ((g t).updateRow j (g' j)).det) s t := by
  -- Per permutation: the product rule over the `n` factors.
  have hperm : ∀ σ : Equiv.Perm n,
      HasDerivWithinAt
        (fun τ => ((Equiv.Perm.sign σ : ℤ) : 𝔸) * ∏ i, g τ i (σ i))
        (((Equiv.Perm.sign σ : ℤ) : 𝔸) *
          ∑ j, (∏ i ∈ Finset.univ.erase j, g t i (σ i)) • g' j (σ j)) s t := by
    intro σ
    exact HasDerivWithinAt.const_mul _
      (HasDerivWithinAt.fun_finset_prod (u := Finset.univ)
        (f := fun i τ => g τ i (σ i)) (f' := fun i => g' i (σ i))
        (fun i _ => hg i (σ i)))
  -- Sum over permutations.
  have hsum := HasDerivWithinAt.sum (u := (Finset.univ : Finset (Equiv.Perm n)))
    (fun σ _ => hperm σ)
  -- Identify both the function and the derivative value with the target.
  have hval : (∑ σ : Equiv.Perm n, ((Equiv.Perm.sign σ : ℤ) : 𝔸) *
      ∑ j, (∏ i ∈ Finset.univ.erase j, g t i (σ i)) • g' j (σ j))
      = ∑ j, ((g t).updateRow j (g' j)).det := by
    simp only [smul_eq_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [det_updateRow_eq_sum_perm]
  rw [hval] at hsum
  -- `HasDerivWithinAt.sum` states the function as a Pi-sum `∑ σ, Aσ`; unfold the
  -- application before matching it against the determinant expansion.
  refine hsum.congr (fun y _ => ?_) ?_
  · simp only [Finset.sum_apply]
    exact det_eq_sum_perm_row (g y)
  · simp only [Finset.sum_apply]
    exact det_eq_sum_perm_row (g t)

/-- **Jacobi's formula (row form), at a point.** The `HasDerivAt` corollary
of `hasDerivWithinAt_det`. -/
theorem hasDerivAt_det
    (g : 𝕜 → Matrix n n 𝔸) (g' : Matrix n n 𝔸) (t : 𝕜)
    (hg : ∀ i j, HasDerivAt (fun τ => g τ i j) (g' i j) t) :
    HasDerivAt (fun τ => (g τ).det)
      (∑ j, ((g t).updateRow j (g' j)).det) t := by
  rw [← hasDerivWithinAt_univ]
  exact hasDerivWithinAt_det g g' Set.univ t
    (fun i j => (hg i j).hasDerivWithinAt)

/-! ## The Liouville specialisation

Replacing row `j` of `M` by row `j` of `X * M` replaces it by a linear
combination of the rows of `M` itself, so `Matrix.det_updateRow_sum` applies:
only the coefficient `X j j` survives. -/

omit [DecidableEq n] in
/-- Row `j` of `X * M` is the combination `∑_k X j k • (row k of M)`. -/
theorem row_mul_eq_sum_smul (M X : Matrix n n 𝔸) (j : n) :
    (X * M) j = ∑ k, X j k • M k := by
  funext c
  simp [Matrix.mul_apply, Finset.sum_apply]

/-- **The Liouville collapse.** Summing the row-replaced determinants of
`X * M` over all rows leaves `trace X · det M`: replacing a row by a
combination of rows scales the determinant by that row's own coefficient
(`Matrix.det_updateRow_sum`), and the diagonal coefficients sum to the
trace. -/
theorem sum_det_updateRow_mul (M X : Matrix n n 𝔸) :
    (∑ j, (M.updateRow j ((X * M) j)).det) = Matrix.trace X * M.det := by
  have h : ∀ j : n, (M.updateRow j ((X * M) j)).det = X j j * M.det := by
    intro j
    rw [row_mul_eq_sum_smul M X j, Matrix.det_updateRow_sum M j (fun k => X j k),
      smul_eq_mul]
  calc (∑ j, (M.updateRow j ((X * M) j)).det)
      = ∑ j, X j j * M.det := Finset.sum_congr rfl fun j _ => h j
    _ = (∑ j, X j j) * M.det := by rw [Finset.sum_mul]
    _ = Matrix.trace X * M.det := by simp [Matrix.trace, Matrix.diag]

/-- **Liouville's formula.** Along a curve solving the linear matrix ODE
`g' = X · g` (with `X` the velocity coefficient at the point `t`), the
determinant satisfies the scalar linear ODE `(det g)' = trace X · det g`.

This is the theorem the SU(n) conservation law is a corollary of: a traceless
coefficient gives derivative zero, hence a constant determinant. -/
theorem hasDerivWithinAt_det_of_mulLeft
    (g : 𝕜 → Matrix n n 𝔸) (X : Matrix n n 𝔸) (s : Set 𝕜) (t : 𝕜)
    (hg : ∀ i j, HasDerivWithinAt (fun τ => g τ i j) ((X * g t) i j) s t) :
    HasDerivWithinAt (fun τ => (g τ).det) (Matrix.trace X * (g t).det) s t := by
  have h := hasDerivWithinAt_det g (X * g t) s t hg
  rwa [sum_det_updateRow_mul] at h

/-- **Liouville's formula at a point.** -/
theorem hasDerivAt_det_of_mulLeft
    (g : 𝕜 → Matrix n n 𝔸) (X : Matrix n n 𝔸) (t : 𝕜)
    (hg : ∀ i j, HasDerivAt (fun τ => g τ i j) ((X * g t) i j) t) :
    HasDerivAt (fun τ => (g τ).det) (Matrix.trace X * (g t).det) t := by
  have h := hasDerivAt_det g (X * g t) t hg
  rwa [sum_det_updateRow_mul] at h

-- Type-check verification (Core Principle 6)
#check @det_eq_sum_perm_row
#check @det_updateRow_eq_sum_perm
#check @continuousOn_det
#check @hasDerivWithinAt_det
#check @hasDerivAt_det
#check @sum_det_updateRow_mul
#check @hasDerivWithinAt_det_of_mulLeft

/-! ## Inline probes (Core Principle 6)

The hypothesis sets are satisfiable and the conclusions are nondegenerate. -/

-- The Liouville collapse on a concrete 2x2 instance: X = diag(a, b) against
-- the identity gives trace X = a + b.
example (a b : ℂ) :
    (∑ j, ((1 : Matrix (Fin 2) (Fin 2) ℂ).updateRow j
      ((!![a, 0; 0, b] * (1 : Matrix (Fin 2) (Fin 2) ℂ)) j)).det)
      = a + b := by
  rw [sum_det_updateRow_mul]
  simp [Matrix.trace_fin_two_of]

-- The formula is NOT vacuous on a moving curve: t ↦ diag(t, 1) over ℝ has
-- determinant t, derivative 1, and the row-replacement sum reproduces it.
example :
    HasDerivAt (fun t : ℝ => (!![(t : ℝ), 0; 0, 1] : Matrix (Fin 2) (Fin 2) ℝ).det)
      (∑ j, ((!![(2 : ℝ), 0; 0, 1] : Matrix (Fin 2) (Fin 2) ℝ).updateRow j
        ((!![1, 0; 0, 0] : Matrix (Fin 2) (Fin 2) ℝ) j)).det) 2 := by
  refine hasDerivAt_det (𝕜 := ℝ) (𝔸 := ℝ)
    (fun t => !![(t : ℝ), 0; 0, 1]) (!![1, 0; 0, 0]) 2 ?_
  intro i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.cons_val_zero, Matrix.cons_val_one] <;>
    first
      | exact hasDerivAt_id 2
      | exact hasDerivAt_const 2 _

end MatrixDeterminantDerivative

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry MatrixDeterminantDerivative.det_eq_sum_perm_row
assert_no_sorry MatrixDeterminantDerivative.det_updateRow_eq_sum_perm
assert_no_sorry MatrixDeterminantDerivative.continuousOn_det
assert_no_sorry MatrixDeterminantDerivative.hasDerivWithinAt_det
assert_no_sorry MatrixDeterminantDerivative.hasDerivAt_det
assert_no_sorry MatrixDeterminantDerivative.sum_det_updateRow_mul
assert_no_sorry MatrixDeterminantDerivative.hasDerivWithinAt_det_of_mulLeft
assert_no_sorry MatrixDeterminantDerivative.hasDerivAt_det_of_mulLeft
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards. These are the load-bearing statements downstream
-- SU(n) work cites, so their axiom closure is pinned in the build rather
-- than asserted in a docstring.
namespace PhysProof.MatrixDeterminantDerivative
assert_pure_kernel det_eq_sum_perm_row
assert_pure_kernel det_updateRow_eq_sum_perm
assert_pure_kernel continuousOn_det
assert_pure_kernel hasDerivWithinAt_det
assert_pure_kernel hasDerivAt_det
assert_pure_kernel sum_det_updateRow_mul
assert_pure_kernel hasDerivWithinAt_det_of_mulLeft
assert_pure_kernel hasDerivAt_det_of_mulLeft
end PhysProof.MatrixDeterminantDerivative
-- ============================================================

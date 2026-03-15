/- @dashboard
id: convention
label: Conventions
phase: 1
difficulty: easy
blocks:
blockedBy:
desc: Metric signature, index conventions, and Levi-Civita symbol for spacetime
relevance: Consistent conventions (mostly-minus vs mostly-plus metric) affect every formula. The Yang-Mills action requires a specific metric signature choice.
diffRationale: Pure bookkeeping — matrix definitions and sign conventions. No deep mathematics required.
ref: Peskin & Schroeder, Appendix
url: https://en.wikipedia.org/wiki/Sign_convention
links:
  - Sign convention (Wikipedia) | https://en.wikipedia.org/wiki/Sign_convention | wiki
-/

import Mathlib

/-!
# Conventions

This file fixes global conventions used throughout PhysProof:

- **Metric signature** : (−, +, +, +) — the "mostly-plus" or
  "particle-physics" convention.
- **Index conventions** : Greek letters μ, ν, … run over {0,1,2,3};
  Latin letters i, j, … run over spatial {1,2,3}.
- **Inner product** : Mathlib's `inner` is linear in the *first* slot
  (mathematicians' convention).  Physics bra-ket notation ⟨φ|ψ⟩ is
  linear in |ψ⟩ (second slot).  We use Mathlib's convention and
  document the physics convention with comments.
- **Natural units** : Unless otherwise stated, formulas are written
  with ℏ and c explicit.  Use `NaturalUnits` instance to specialise.

## Main definitions

- `SpacetimeIndex` : `Fin 4` with `0` = time, `1,2,3` = space
- `SpatialIndex`   : `Fin 3`
- `minkowskiMetric` : the (−,+,+,+) metric tensor as a bilinear form on ℝ⁴
- `lorentzInner`   : the Lorentzian inner product on ℝ⁴
- `leviCivita4`    : the totally antisymmetric 4D Levi-Civita symbol
-/

namespace PhysProof

-- ============================================================
-- Index types
-- ============================================================

/-- Spacetime indices μ, ν ∈ {0, 1, 2, 3}.
    Convention: 0 = time; 1, 2, 3 = spatial. -/
abbrev SpacetimeIndex := Fin 4

/-- Spatial indices i, j ∈ {1, 2, 3} embedded into SpacetimeIndex
    by the canonical inclusion Fin 3 → Fin 4. -/
abbrev SpatialIndex := Fin 3

-- ============================================================
-- Minkowski metric
-- ============================================================

/-- The Minkowski metric tensor η_μν in the (−, +, +, +) signature.

    η = diag(−1, +1, +1, +1).

    This is a non-degenerate symmetric bilinear form on ℝ⁴ of
    signature (1, 3).  It is *not* an inner product in Mathlib's
    sense because it is not positive-definite. -/
def minkowskiMetric : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.diagonal (fun i =>
    if i = 0 then -1 else 1)

/-- The Minkowski metric is symmetric. -/
theorem minkowskiMetric_symm (μ ν : Fin 4) :
    minkowskiMetric μ ν = minkowskiMetric ν μ := by
  simp only [minkowskiMetric, Matrix.diagonal_apply]
  split <;> split <;> simp_all

/-- The signature of the Minkowski metric is (1, 3):
    one negative eigenvalue (time) and three positive (space). -/
theorem minkowskiMetric_signature :
    (minkowskiMetric 0 0 = -1) ∧
    (∀ i : Fin 3, minkowskiMetric i.succ i.succ = 1) := by
  constructor
  · simp [minkowskiMetric, Matrix.diagonal]
  · intro i
    simp [minkowskiMetric, Matrix.diagonal]

/-- The Lorentzian inner product on ℝ⁴:
    ⟪x, y⟫_L = −x₀y₀ + x₁y₁ + x₂y₂ + x₃y₃. -/
def lorentzInner (x y : Fin 4 → ℝ) : ℝ :=
  dotProduct (minkowskiMetric.mulVec x) y

/-- Raising and lowering indices via the metric.

    For a covariant tensor T_μ, the contravariant version is
    T^μ = η^{μν} T_ν where η^{μν} = (η_{μν})^{-1} = η_{μν}
    (the Minkowski metric is its own inverse). -/
def raiseIndex (T : Fin 4 → ℝ) : Fin 4 → ℝ :=
  minkowskiMetric.mulVec T

def lowerIndex (T : Fin 4 → ℝ) : Fin 4 → ℝ :=
  minkowskiMetric.mulVec T

/-- The Minkowski metric squares to the identity:
    η^{μρ} η_{ρν} = δ^μ_ν. -/
theorem minkowskiMetric_sq_eq_one :
    minkowskiMetric * minkowskiMetric = 1 := by
  ext i j
  simp only [minkowskiMetric, Matrix.mul_apply,
    Matrix.diagonal_apply, Matrix.one_apply]
  fin_cases i <;> fin_cases j <;> simp

-- ============================================================
-- Levi-Civita symbol
-- ============================================================

/-- The totally antisymmetric Levi-Civita symbol ε_μνρσ in 4D.

    ε_{0123} = +1; sign changes under any transposition of indices.

    Defined as the determinant of the matrix whose rows are standard
    basis vectors e_μ, e_ν, e_ρ, e_σ. Gives +1 for even permutations
    of (0,1,2,3), −1 for odd, 0 if any indices repeat. -/
def leviCivita4 :
    Fin 4 → Fin 4 → Fin 4 → Fin 4 → ℝ :=
  fun μ ν ρ σ =>
    let row : Fin 4 → Fin 4 := ![μ, ν, ρ, σ]
    (Matrix.of fun (i : Fin 4) (j : Fin 4) =>
      if row i = j then (1 : ℝ) else 0).det

-- ============================================================
-- Notation reminders (comments only, no macros yet)
-- ============================================================

/-
Convention notes for PhysProof contributors:

1.  INNER PRODUCT
    In all Lean code, ⟪x, y⟫ means Mathlib's `inner x y`, which is
    conjugate-linear in x (first arg) and linear in y (second arg).
    In physics docstrings we write ⟨φ|ψ⟩ (Dirac) which is linear in
    |ψ⟩; the translation is ⟪φ, ψ⟫ = ⟨φ|ψ⟩.

2.  METRIC SIGNATURE
    We use (−, +, +, +).  The alternative (+, −, −, −) appears in
    general-relativity literature; if you need it, apply an overall
    sign flip.

3.  LORENTZ INDICES
    Greek μ, ν ∈ {0,1,2,3}; Latin i,j ∈ {1,2,3}.
    Einstein summation is explicit via `Finset.sum` or matrix products.

4.  ℏ AND c
    Keep them explicit unless inside a `NaturalUnits` section.
-/

end PhysProof

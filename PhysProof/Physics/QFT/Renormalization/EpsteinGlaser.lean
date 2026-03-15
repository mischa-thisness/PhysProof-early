/- @dashboard
id: epstein_glaser
label: Epstein-Glaser
phase: 3
difficulty: very-hard
blocks:
blockedBy:
desc: Causal perturbation theory: renormalization as extension of distributions, no cutoffs needed
relevance: Provides a mathematically rigorous framework for renormalization avoiding ill-defined manipulations. For Yang-Mills, it offers a rigorous perturbative expansion respecting causality and Lorentz covariance.
diffRationale: Core construction requires extending distributions defined away from diagonals to all of spacetime. Demands tempered distributions, wavefront set analysis, and inductive Bogoliubov construction.
ref: Epstein & Glaser (1973)
url: https://en.wikipedia.org/wiki/Causal_perturbation_theory
links:
  - Causal perturbation theory (Wikipedia) | https://en.wikipedia.org/wiki/Causal_perturbation_theory | wiki
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Topology.Algebra.Module.Basic

/-!
# Epstein-Glaser Renormalization

Causal perturbation theory (Epstein-Glaser) provides a mathematically
rigorous approach to renormalization in quantum field theory.

The key idea: instead of introducing UV cutoffs and taking limits,
define time-ordered products inductively using causality and Lorentz
covariance, with renormalization arising as the ambiguity in extending
distributions from the complement of diagonals to all of spacetime.

## Main definitions

* `PhysProof.causallyPrecedes` — causal ordering on Minkowski spacetime
* `PhysProof.spacelikeSeparated` — spacelike separation of points
* `PhysProof.scalingDegree` — Steinmann scaling degree of a distribution
* `PhysProof.distribution_extension_exists` — extension of distributions across diagonals
* `PhysProof.timeOrderedProduct` — inductively defined T-products

## References

* Epstein & Glaser, Ann. Inst. Henri Poincaré A 19 (1973)
* Scharf, *Finite Quantum Electrodynamics*
-/

noncomputable section

namespace PhysProof

/-- Two spacetime points are causally ordered if x - y is in the
    closed forward light cone. -/
def causallyPrecedes (x y : Fin 4 → ℝ) : Prop :=
  let diff := x - y
  diff 0 ≥ 0 ∧ diff 0 ^ 2 ≥ ∑ i : Fin 3, diff i.succ ^ 2

/-- Two spacetime points are spacelike separated if (x-y)² < 0
    in the Minkowski metric. -/
def spacelikeSeparated (x y : Fin 4 → ℝ) : Prop :=
  let diff := x - y
  diff 0 ^ 2 < ∑ i : Fin 3, diff i.succ ^ 2

/-- The Steinmann scaling degree of a distribution at the origin.
    This controls the ambiguity in distributional extensions. -/
def scalingDegree (T : (Fin 4 → ℝ) → ℝ) : ℕ := by
  sorry
  -- SORRY STATUS: Scaling degree definition
  -- DIFFICULTY: Hard
  -- STRATEGY: sd(T) = inf {ω | lim_{λ→0} λ^ω T(λ·) = 0 in S'}.
  -- REFERENCE: Epstein & Glaser (1973), Def. 4

/-- Extension of a distribution defined on ℝⁿ \ {0} to all of ℝⁿ.
    The extension exists and is unique up to distributions supported
    at the origin of order ≤ sd(T) - n.

    This is the mathematical heart of Epstein-Glaser renormalization.

    Stated as: for any distribution T on ℝ⁴ \ {0} with finite scaling
    degree, there exists a distribution T̃ on all of ℝ⁴ that agrees
    with T away from the origin. -/
theorem distribution_extension_exists
    (T : (Fin 4 → ℝ) → ℝ) (sd : ℕ) :
    ∃ (T' : (Fin 4 → ℝ) → ℝ), ∀ x : Fin 4 → ℝ, x ≠ 0 → T' x = T x := by
  sorry
  -- SORRY STATUS: Distribution extension theorem
  -- DIFFICULTY: Very hard (core of EG renormalization)
  -- STRATEGY: Use Hormander's scaling degree to control the singularity,
  --   then subtract Taylor polynomial terms to define the extension.
  -- REFERENCE: Epstein & Glaser (1973), Thm 5

/-- The time-ordered product of n field operators, defined inductively
    using causality. -/
def timeOrderedProduct (n : ℕ) : sorry := by
  sorry
  -- SORRY STATUS: Inductive construction of T-products
  -- DIFFICULTY: Very hard
  -- STRATEGY: Bogoliubov's inductive definition using causal factorization:
  --   T(x₁,...,xₙ) = T(xᵢ∈I) · T(xⱼ∈J) when I ≻ J (causal ordering).
  --   Renormalization = extending to coincident points.
  -- REFERENCE: Scharf, Finite QED, Ch. 3

end PhysProof

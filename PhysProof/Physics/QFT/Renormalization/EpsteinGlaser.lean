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
  - Causal perturbation theory (nLab) | https://ncatlab.org/nlab/show/causal+perturbation+theory | wiki
  - Renormalization (Wikipedia) | https://en.wikipedia.org/wiki/Renormalization | wiki
  - Distribution (mathematics) (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics) | wiki
  - Bogoliubov's edge-of-the-wedge theorem (Wikipedia) | https://en.wikipedia.org/wiki/Edge-of-the-wedge_theorem | wiki
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Bogolubov et al., General Principles of QFT | https://doi.org/10.1007/978-94-009-0491-0 | paper
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
  - Schwartz space deriv (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Deriv.html | mathlib
  - Günter Scharf, *Finite Quantum Electrodynamics: The Causal Approach* | https://link.springer.com/book/10.1007/978-3-642-63345-4 | textbook
---
# Epstein-Glaser Renormalization (Causal Perturbation Theory)

## Research by Gemini

**What it is:** Traditional physics renormalization relies on inserting infinities to cancel infinities, which is mathematically abhorrent. Epstein-Glaser rigorously formulates perturbative QFT by treating renormalization as the careful mathematical extension of time-ordered distributions to diagonals in coordinate space.

**Role in PhysProof:** Provides the robust blueprint for defining interacting quantum fields without running into mathematical paradoxes inside the Lean typechecker.

The Epstein-Glaser approach (1973) provides a mathematically rigorous framework
for perturbative renormalization in quantum field theory. Unlike traditional
methods that introduce UV cutoffs and perform dubious subtractions of
infinities, the EG method constructs the renormalized theory directly:

**Core idea:** Time-ordered products T_n(x_1,...,x_n) of field operators are
defined inductively using causality. When all arguments are causally ordered
(no two points spacelike-separated), the T-product is uniquely determined.
The non-trivial step is extending T_n to coincident points (the diagonals
x_i = x_j), where the traditional approach encounters UV divergences.

**Renormalization = distribution extension:** The T-products away from
diagonals are well-defined distributions on R^{4n} \ diagonals. Extending
them to all of R^{4n} is a mathematically well-posed problem in distribution
theory. The extension exists (by a theorem of Hormander) but is not unique --
the ambiguity is precisely the renormalization freedom, parameterized by
finitely many constants at each order (the renormalization conditions).

The Steinmann scaling degree sd(T) controls the singularity: if sd(T) < 4n,
the extension is unique; otherwise there is an ambiguity of order
sd(T) - 4n + 1 derivatives of delta functions at the diagonal.

## Main definitions

* `causallyPrecedes` -- causal ordering on Minkowski spacetime
* `spacelikeSeparated` -- spacelike separation of spacetime points
* `scalingDegree` -- Steinmann scaling degree of a distribution
* `distribution_extension_exists` -- extension of distributions across diagonals
* `timeOrderedProduct` -- inductively defined T-products (Bogoliubov construction)
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Topology.Algebra.Module.Basic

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
  -- DIFFICULTY: hard
  -- STRATEGY: sd(T) = inf {omega | lim_{lambda -> 0} lambda^omega T(lambda *) = 0 in S'}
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
  -- SORRY STATUS: Distribution extension theorem (core of EG renormalization)
  -- DIFFICULTY: very-hard
  -- STRATEGY: Use Hormander's scaling degree to control the singularity,
  --   then subtract Taylor polynomial terms to define the extension
  -- REFERENCE: Epstein & Glaser (1973), Thm 5

/-- The time-ordered product of n field operators, defined inductively
    using causality. -/
def timeOrderedProduct (n : ℕ) : True := by -- TODO: should return the n-fold time-ordered product type
  trivial
  -- SORRY STATUS: Inductive construction of T-products
  -- DIFFICULTY: very-hard
  -- STRATEGY: Bogoliubov's inductive definition using causal factorization:
  --   T(x_1,...,x_n) = T(x_i in I) * T(x_j in J) when I causally precedes J.
  --   Renormalization = extending to coincident points via distribution extension.
  -- REFERENCE: Scharf, Finite Quantum Electrodynamics, Ch. 3

end PhysProof

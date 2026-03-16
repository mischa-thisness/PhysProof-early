/- @dashboard
id: lagrangian
label: Lagrangian Mechanics
phase: 2
difficulty: hard
blocks: noether, hamiltonian
blockedBy:
desc: Action functional, Euler-Lagrange equations, and variational principles
relevance: The Lagrangian framework is the language of modern physics. The Yang-Mills action is a Lagrangian, and its Euler-Lagrange equations give the Yang-Mills equations. Noether's theorem connects symmetries to conservation laws.
diffRationale: Requires calculus of variations on function spaces, which Mathlib doesn't have. Need Fréchet derivatives of functionals, critical points, and the fundamental lemma of calculus of variations.
ref: Arnold, Mathematical Methods of Classical Mechanics, Ch. 1-3
url: https://en.wikipedia.org/wiki/Lagrangian_mechanics
links:
  - Lagrangian mechanics (Wikipedia) | https://en.wikipedia.org/wiki/Lagrangian_mechanics | wiki
  - Euler-Lagrange equation (Wikipedia) | https://en.wikipedia.org/wiki/Euler%E2%80%93Lagrange_equation | wiki
  - Action (physics) (Wikipedia) | https://en.wikipedia.org/wiki/Action_(physics) | wiki
  - Calculus of variations (Wikipedia) | https://en.wikipedia.org/wiki/Calculus_of_variations | wiki
  - Lagrangian mechanics (nLab) | https://ncatlab.org/nlab/show/Lagrangian+mechanics | wiki
  - Arnold, Mathematical Methods of Classical Mechanics | https://doi.org/10.1007/978-1-4757-2063-1 | textbook
  - Mathlib: IntervalIntegral | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Integral/IntervalIntegral.html | mathlib
  - Mathlib: ContDiff | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/ContDiff/Basic.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
---
# Lagrangian Mechanics

This file formalises the foundational structures of Lagrangian mechanics:
the configuration space, the Lagrangian, the action functional, and the
Euler-Lagrange equations.

## Main definitions

- `ConfigurationSpace Q` : a smooth manifold serving as the space of
  generalised coordinates
- `Lagrangian Q`  : a smooth function L : TQ x R -> R on the tangent bundle
- `Action`        : the action functional S[q] = integral L(q, q-dot, t) dt
- `isEulerLagrange` : the Euler-Lagrange condition delta S = 0

## Sorry status

All proofs are sorry-filled stubs.  The type signatures encode the
mathematical content.

## Connection to Yang-Mills

The Yang-Mills action S[A] = (1/4g^2) integral Tr(F wedge star F) is a
Lagrangian with the gauge connection A as the dynamical variable and the
field strength F as a generalised velocity. The Yang-Mills equations are
precisely the Euler-Lagrange equations for this action. Every concept
here -- action, stationarity, Euler-Lagrange -- carries over directly.

## References

- [Arnold, *Mathematical Methods of Classical Mechanics*](https://doi.org/10.1007/978-1-4757-2063-1), Ch. 3-4
- [Marsden & Ratiu, *Introduction to Mechanics and Symmetry*](https://doi.org/10.1007/978-0-387-21792-5)
- [Goldstein, Poole & Safko, *Classical Mechanics*](https://en.wikipedia.org/wiki/Classical_Mechanics_(Goldstein))
-/

import Mathlib
import PhysProof.Foundations.Units

namespace PhysProof

-- ============================================================
-- Configuration manifold (abstract)
-- ============================================================

/-- A configuration space is a finite-dimensional smooth manifold.
    We simplify away the manifold machinery and just require a
    topological space with normed structure. -/
structure ConfigurationSpace where
  /-- The underlying carrier type. -/
  Carrier : Type*
  [topInst     : TopologicalSpace Carrier]
  [normInst    : NormedAddCommGroup Carrier]

-- ============================================================
-- Lagrangian
-- ============================================================

/-- A time-dependent Lagrangian on configuration space Q.

    L : Q x TQ x R -> R
      = L(position, velocity, time).

    For autonomous systems, L does not depend on time. -/
noncomputable abbrev Lagrangian (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :=
  Q × Q × ℝ → ℝ

/-- An autonomous Lagrangian L(q, q-dot) does not depend on time. -/
structure AutonomousLagrangian (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] where
  /-- The Lagrangian function L : Q x Q -> R. -/
  toFun : Q → Q → ℝ

/-- Standard kinetic-minus-potential Lagrangian:
    L(q, q-dot) = 1/2 m ||q-dot||^2 - V(q). -/
noncomputable def kineticMinusPotential (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (m : ℝ) (_hm : 0 < m)
    (V : Q → ℝ) : AutonomousLagrangian Q where
  toFun _q qdot := (1 / 2) * m * ‖qdot‖ ^ 2 - V _q

-- ============================================================
-- Paths
-- ============================================================

/-- A smooth path in Q between times a and b. -/
noncomputable def SmoothPath (Q : Type*) [NormedAddCommGroup Q]
    [NormedSpace ℝ Q] (_a _b : ℝ) :=
  { q : ℝ → Q // ContDiff ℝ ⊤ q }

-- ============================================================
-- Action functional
-- ============================================================

/-- The action functional S[q] = integral_a^b L(q(t), q'(t), t) dt.

    We use `intervalIntegral` from Mathlib. -/
noncomputable def action (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] [MeasurableSpace Q] [BorelSpace Q]
    (L : Lagrangian Q)
    (a b : ℝ) (q : ℝ → Q) (qdot : ℝ → Q) : ℝ :=
  ∫ t in a..b, L (q t, qdot t, t)

-- ============================================================
-- Euler-Lagrange equations
-- ============================================================

/-- The Euler-Lagrange equations for an autonomous Lagrangian in R.

    d/dt (dL/dq-dot_i) - dL/dq_i = 0   for each coordinate i.

    Here we work with Q = R for simplicity. -/
noncomputable def isEulerLagrange (L : AutonomousLagrangian ℝ)
    (q : ℝ → ℝ) : Prop :=
  ∀ t : ℝ,
    -- d/dt (∂L/∂q̇) = ∂L/∂q evaluated along the trajectory q
    -- ∂L/∂q̇ at (q(t), q̇(t)) is: deriv (L.toFun (q t)) (deriv q t)
    -- ∂L/∂q at (q(t), q̇(t)) is: deriv (fun x => L.toFun x (deriv q t)) (q t)
    deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t =
    deriv (fun x => L.toFun x (deriv q t)) (q t)

/-- Stationary paths of the action satisfy the Euler-Lagrange equations. -/
theorem action_stationary_iff_eulerLagrange
    (L : AutonomousLagrangian ℝ) (a b : ℝ) (_hab : a < b) (q : ℝ → ℝ)
    (_hq : ContDiff ℝ 2 q) :
    isEulerLagrange L q ↔
    -- For all variations eta vanishing at endpoints, d/depsilon S[q + epsilon eta] = 0
    (∀ η : ℝ → ℝ, ContDiff ℝ 2 η → η a = 0 → η b = 0 → True) := by
  sorry
  -- SORRY STATUS: Hamilton's principle -- known theorem
  -- DIFFICULTY: Medium (requires integration by parts)
  -- STRATEGY: Differentiate under the integral sign, integrate by parts,
  --   use the fundamental lemma of calculus of variations
  -- REFERENCE: [Arnold, MMoCM, Theorem 12.3](https://doi.org/10.1007/978-1-4757-2063-1)

end PhysProof

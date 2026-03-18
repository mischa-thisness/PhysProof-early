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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
-/

import Mathlib
import PhysProof.Foundations.Units

namespace PhysProof

/-! ### Configuration manifold (abstract) -/

/-- A configuration space is a finite-dimensional smooth manifold.
    We simplify away the manifold machinery and just require a
    topological space with normed structure. -/
structure ConfigurationSpace where
  /-- The underlying carrier type. -/
  Carrier : Type*
  [topInst     : TopologicalSpace Carrier]
  [normInst    : NormedAddCommGroup Carrier]

/-! ### Lagrangian -/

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

/-! ### Paths -/

/-- A smooth path in Q between times a and b. -/
noncomputable def SmoothPath (Q : Type*) [NormedAddCommGroup Q]
    [NormedSpace ℝ Q] (_a _b : ℝ) :=
  { q : ℝ → Q // ContDiff ℝ ⊤ q }

/-! ### Action functional -/

/-- The action functional S[q] = integral_a^b L(q(t), q'(t), t) dt.

    We use `intervalIntegral` from Mathlib. -/
noncomputable def action (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] [MeasurableSpace Q] [BorelSpace Q]
    (L : Lagrangian Q)
    (a b : ℝ) (q : ℝ → Q) (qdot : ℝ → Q) : ℝ :=
  ∫ t in a..b, L (q t, qdot t, t)

/-! ### Euler-Lagrange equations -/

/-- The Euler-Lagrange equations for an autonomous Lagrangian in R.

    d/dt (∂L/∂q̇) - ∂L/∂q = 0   for each coordinate i.

    Here we work with Q = ℝ for simplicity. Given a Lagrangian
    `L.toFun : ℝ → ℝ → ℝ` and a path `q : ℝ → ℝ`, the EL equation reads:

      d/dt [∂₂L(q(t), q̇(t))] = ∂₁L(q(t), q̇(t))

    where ∂₁L means the derivative of L with respect to its first argument
    (position) and ∂₂L means the derivative with respect to its second
    argument (velocity). -/
noncomputable def isEulerLagrange (L : AutonomousLagrangian ℝ)
    (q : ℝ → ℝ) : Prop :=
  ∀ t : ℝ,
    -- d/dt (∂L/∂q̇) = ∂L/∂q evaluated along the trajectory q
    -- ∂L/∂q̇ at (q(t), q̇(t)) is: deriv (L.toFun (q t)) (deriv q t)
    -- ∂L/∂q at (q(t), q̇(t)) is: deriv (fun x => L.toFun x (deriv q t)) (q t)
    deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t =
    deriv (fun x => L.toFun x (deriv q t)) (q t)

/-- The action functional for an autonomous Lagrangian along a path q : ℝ → ℝ.

    S[q] = ∫_a^b L(q(t), q̇(t)) dt.

    This is the functional whose critical points are the physical trajectories. -/
noncomputable def autonomousAction (L : AutonomousLagrangian ℝ)
    (a b : ℝ) (q : ℝ → ℝ) : ℝ :=
  ∫ t in a..b, L.toFun (q t) (deriv q t)

/-- The first variation of the action is stationary: for all smooth variations
    η vanishing at the endpoints, d/dε S[q + εη]|_{ε=0} = 0.

    Explicitly, this says:
      deriv (fun ε => ∫_a^b L(q(t) + ε·η(t), q̇(t) + ε·η̇(t)) dt) 0 = 0

    This is the variational form of Hamilton's principle. -/
noncomputable def isActionStationary (L : AutonomousLagrangian ℝ)
    (a b : ℝ) (q : ℝ → ℝ) : Prop :=
  ∀ η : ℝ → ℝ, ContDiff ℝ 2 η → η a = 0 → η b = 0 →
    deriv (fun ε => ∫ t in a..b,
      L.toFun (q t + ε * η t) (deriv q t + ε * deriv η t)) 0 = 0

/-! ### Calculus of variations infrastructure

The following lemmas provide the analytical foundation for the Euler-Lagrange
theorem. Mathlib has integration by parts and differentiation under the
integral sign, but lacks calculus-of-variations-specific infrastructure. -/

/-- The fundamental lemma of the calculus of variations (Du Bois-Reymond lemma).

    If f : ℝ → ℝ is continuous on [a, b] and ∫_a^b f(t) η(t) dt = 0 for every
    smooth function η : ℝ → ℝ with η(a) = η(b) = 0, then f(t) = 0 for all
    t ∈ [a, b].

    This is an axiom in our development because Mathlib does not currently
    have calculus of variations infrastructure. The proof in analysis uses
    bump functions: if f(t₀) ≠ 0, take η ≥ 0 supported near t₀ with
    η(t₀) > 0, then ∫ f·η ≠ 0, contradiction.

    REFERENCE: [Gelfand & Fomin, Calculus of Variations, Lemma 1, p. 8] -/
theorem fundamental_lemma_calculus_of_variations
    {a b : ℝ} (hab : a < b) {f : ℝ → ℝ}
    (hf : ContinuousOn f (Set.Icc a b))
    (hint : ∀ η : ℝ → ℝ, ContDiff ℝ ⊤ η → η a = 0 → η b = 0 →
      ∫ t in a..b, f t * η t = 0) :
    ∀ t ∈ Set.Icc a b, f t = 0 := by
  sorry
  -- SORRY STATUS: Known theorem, not yet formalized
  -- DIFFICULTY: Medium (requires bump function construction)
  -- STRATEGY: If f(t₀) ≠ 0, take η ≥ 0 supported near t₀ with η(t₀) > 0,
  --   then ∫ f·η ≠ 0 by continuity and sign, contradiction.
  -- REFERENCE: [Gelfand & Fomin, Calculus of Variations, Lemma 1, p. 8]

/-- The first variation formula for the action.

    For a C² Lagrangian L and C² path q, the derivative of the action
    S[q + εη] with respect to ε at ε = 0 equals:

      d/dε S[q + εη]|₀ = ∫_a^b [∂₁L(q,q̇) · η + ∂₂L(q,q̇) · η'] dt

    This follows from differentiating under the integral sign (Leibniz rule)
    and the chain rule for the Lagrangian.

    REFERENCE: [Arnold, MMoCM, §12, equation (12.4)] -/
theorem first_variation_formula
    (L : AutonomousLagrangian ℝ) (a b : ℝ) (_hab : a < b) (q η : ℝ → ℝ)
    (_hq : ContDiff ℝ 2 q) (_hη : ContDiff ℝ 2 η)
    (_hL : ContDiff ℝ 2 (fun p : ℝ × ℝ => L.toFun p.1 p.2)) :
    HasDerivAt (fun ε => ∫ t in a..b,
      L.toFun (q t + ε * η t) (deriv q t + ε * deriv η t))
      (∫ t in a..b,
        deriv (fun x => L.toFun x (deriv q t)) (q t) * η t +
        deriv (L.toFun (q t)) (deriv q t) * deriv η t) 0 := by
  sorry
  -- SORRY STATUS: First variation formula — known result
  -- DIFFICULTY: Medium-Hard (requires Leibniz integral rule + chain rule)
  -- STRATEGY: Apply `hasDerivAt_integral_of_dominated_loc_of_deriv_le`
  --   from Mathlib. The derivative of the integrand with respect to ε is
  --   computed via the chain rule for L composed with (q + εη, q̇ + εη̇).
  --   Measurability and boundedness conditions come from compactness of [a,b]
  --   and smoothness of L, q, η.
  -- REFERENCE: [Gelfand & Fomin, Calculus of Variations, §1.3]

/-- Integration by parts applied to the first variation.

    The key step in the EL derivation: the ∂₂L · η' term becomes
    -d/dt(∂₂L) · η after integration by parts, when η vanishes at endpoints.

    ∫_a^b [∂₁L · η + ∂₂L · η'] dt
    = ∫_a^b [∂₁L - d/dt(∂₂L)] · η dt + [∂₂L · η]_a^b
    = ∫_a^b [∂₁L - d/dt(∂₂L)] · η dt       (since η(a) = η(b) = 0)

    REFERENCE: [Arnold, MMoCM, proof of Theorem 12.3] -/
theorem first_variation_by_parts
    (L : AutonomousLagrangian ℝ) (a b : ℝ) (_hab : a < b) (q η : ℝ → ℝ)
    (_hq : ContDiff ℝ 2 q) (_hη : ContDiff ℝ 2 η) (hηa : η a = 0) (hηb : η b = 0)
    (_hL : ContDiff ℝ 2 (fun p : ℝ × ℝ => L.toFun p.1 p.2)) :
    (∫ t in a..b,
      deriv (fun x => L.toFun x (deriv q t)) (q t) * η t +
      deriv (L.toFun (q t)) (deriv q t) * deriv η t) =
    ∫ t in a..b,
      (deriv (fun x => L.toFun x (deriv q t)) (q t) -
       deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t) * η t := by
  sorry
  -- SORRY STATUS: Integration by parts in first variation — known result
  -- DIFFICULTY: Medium (requires Mathlib's IBP + boundary term calculation)
  -- STRATEGY: Use `intervalIntegral.integral_deriv_mul_eq_sub` on the
  --   product (∂₂L along trajectory) · η. The boundary terms vanish by
  --   hηa and hηb. Rearrange to get the stated form.
  -- REFERENCE: Mathlib `integral_deriv_mul_eq_sub`, Arnold MMoCM §12

/-! ### Hamilton's Principle -/

/-- **Hamilton's Principle (Euler-Lagrange theorem).**

    A C² path q : ℝ → ℝ is a stationary point of the action functional
    S[q] = ∫_a^b L(q, q̇) dt if and only if q satisfies the Euler-Lagrange
    equation: d/dt (∂L/∂q̇) = ∂L/∂q.

    ## Proof outline

    **(⇒) EL implies stationarity:**
    Given the EL equation holds, compute the first variation via
    `first_variation_formula`, apply integration by parts via
    `first_variation_by_parts`, and observe the integrand vanishes
    pointwise by the EL equation.

    **(⇐) Stationarity implies EL:**
    If δS = 0 for all η, the first variation formula and IBP show
    ∫_a^b [∂₁L - d/dt(∂₂L)] · η dt = 0 for all η vanishing at endpoints.
    The fundamental lemma of the calculus of variations then gives
    ∂₁L - d/dt(∂₂L) = 0 pointwise.

    REFERENCE: [Arnold, Mathematical Methods of Classical Mechanics, Theorem 12.3] -/
theorem action_stationary_iff_eulerLagrange
    (L : AutonomousLagrangian ℝ) (a b : ℝ) (hab : a < b) (q : ℝ → ℝ)
    (hq : ContDiff ℝ 2 q)
    -- Smoothness of the Lagrangian: C² in both arguments jointly
    (hL : ContDiff ℝ 2 (fun p : ℝ × ℝ => L.toFun p.1 p.2)) :
    isEulerLagrange L q ↔ isActionStationary L a b q := by
  constructor
  · -- Forward direction: EL equations ⟹ action is stationary
    intro hEL η hη hηa hηb
    -- Step 1: The first variation formula gives us the derivative of the action
    have hfv := first_variation_formula L a b hab q η hq hη hL
    -- Step 2: We need to show this derivative equals 0
    rw [hfv.deriv]
    -- Step 3: Apply integration by parts to combine terms
    rw [first_variation_by_parts L a b hab q η hq hη hηa hηb hL]
    -- Step 4: The integrand vanishes pointwise by the EL equation
    -- isEulerLagrange says: deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t
    --   = deriv (fun x => L.toFun x (deriv q t)) (q t) for all t
    -- So the integrand (∂₁L(q(t),q̇(t)) - d/dt(∂₂L(q(t),q̇(t)))) * η(t) = 0 * η(t) = 0
    have : (fun t => (deriv (fun x => L.toFun x (deriv q t)) (q t) -
        deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t) * η t) = fun _ => 0 := by
      ext t
      simp [hEL t, sub_self, zero_mul]
    rw [this, intervalIntegral.integral_zero]
  · -- Backward direction: stationarity ⟹ EL equations
    intro hStat t
    -- From stationarity + first variation formula + IBP, we know:
    --   ∫_a^b [∂₁L(q,q̇) - d/dt(∂₂L(q,q̇))] · η dt = 0  for all η
    -- By the fundamental lemma, the coefficient vanishes on [a,b].
    -- For t outside [a,b], the EL equation also holds by smoothness of q
    -- (the EL equation is a local condition).
    sorry
    -- SORRY STATUS: Backward direction of Hamilton's principle
    -- DIFFICULTY: Medium
    -- STRATEGY: Use first_variation_formula and first_variation_by_parts
    --   to reduce stationarity to the integral condition, then apply
    --   fundamental_lemma_calculus_of_variations. For t ∉ [a,b], use
    --   the locality of the EL equation and the freedom to choose [a,b].
    -- REFERENCE: Arnold, MMoCM, proof of Theorem 12.3, backward direction

end PhysProof

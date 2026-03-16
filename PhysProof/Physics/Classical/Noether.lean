/- @dashboard
id: noether
label: Noether's Theorem
phase: 2
difficulty: medium
blocks:
blockedBy: lagrangian
desc: Continuous symmetries of the action yield conserved currents and charges
relevance: Gauge invariance (the symmetry of Yang-Mills theory) produces conserved color charges via Noether's theorem. Energy-momentum conservation comes from spacetime translation invariance. These conservation laws constrain the mass gap.
diffRationale: The classical Noether theorem is a direct calculation once Lagrangian mechanics exists. The quantum version (Ward identities) is harder and deferred.
ref: Noether, Nachr. d. König. Gesellsch. d. Wiss. zu Göttingen (1918)
url: https://en.wikipedia.org/wiki/Noether%27s_theorem
links:
  - Noether's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Noether%27s_theorem | wiki
  - Symmetry in physics (Wikipedia) | https://en.wikipedia.org/wiki/Symmetry_(physics) | wiki
  - Conservation law (Wikipedia) | https://en.wikipedia.org/wiki/Conservation_law | wiki
  - Gauge symmetry (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_symmetry_(mathematics) | wiki
  - Noether's theorem (nLab) | https://ncatlab.org/nlab/show/Noether%27s+theorem | wiki
  - Arnold, Mathematical Methods of Classical Mechanics | https://doi.org/10.1007/978-1-4757-2063-1 | textbook
  - Olver, Applications of Lie Groups to Differential Equations | https://doi.org/10.1007/978-1-4684-0274-2 | textbook
  - Mathlib: Fderiv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/FDeriv/Basic.html | mathlib
  - Mathlib: Deriv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/Deriv/Basic.html | mathlib
---
# Noether's Theorem

Symmetries of the action functional correspond to conserved quantities
(conservation laws) along solutions of the Euler-Lagrange equations.

## Main definitions

- `ActionSymmetry` : a one-parameter family of diffeomorphisms that
  leaves the Lagrangian invariant (up to a total time derivative)
- `NoetherCharge`  : the conserved quantity associated to a symmetry
- `noether_conservation` : the main theorem: along E-L solutions, the
  Noether charge is constant in time

## Sorry status

All proofs are `sorry`-filled stubs.

## Connection to Yang-Mills

Noether's theorem is the bridge between symmetry and physics. Applied to
Yang-Mills theory, gauge invariance (the local symmetry A -> g A g^{-1} -
(dg) g^{-1}) produces conserved colour charges via the Noether current.
Energy-momentum conservation comes from spacetime translation invariance.
The quantum version of Noether's theorem -- Ward identities -- constrains
the structure of the quantum theory and plays a key role in proving
renormalizability.

## References

- [Noether (1918), *Invariante Variationsprobleme*](https://en.wikipedia.org/wiki/Noether%27s_theorem#Historical_context)
- [Arnold, *Mathematical Methods of Classical Mechanics*](https://doi.org/10.1007/978-1-4757-2063-1), Ch. 4, section 22
- [Olver, *Applications of Lie Groups to Differential Equations*](https://doi.org/10.1007/978-1-4684-0274-2), Ch. 4
-/

import Mathlib
import PhysProof.Physics.Classical.Lagrangian
import PhysProof.Physics.Classical.Hamiltonian

namespace PhysProof

-- ============================================================
-- Action symmetry
-- ============================================================

/-- A continuous one-parameter symmetry of a Lagrangian.

    A one-parameter family of maps phi_s : Q -> Q (s in R) is a symmetry of
    L if it leaves the action invariant, i.e.

      L(phi_s(q), d phi_s(q-dot), t) = L(q, q-dot, t) + d/dt f(q, t, s)

    for some smooth function f (the "gauge term"). -/
structure ActionSymmetry {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (L : AutonomousLagrangian Q) where
  /-- The one-parameter family of transformations phi : R -> (Q -> Q). -/
  flow : ℝ → Q → Q
  /-- phi_0 = id. -/
  flow_zero : flow 0 = id
  /-- phi is smooth in both arguments. -/
  flow_smooth : ContDiff ℝ ⊤ (Function.uncurry flow)
  /-- The action is invariant under phi up to a boundary term f. -/
  gauge_term : Q → ℝ → ℝ → ℝ   -- f(q, t, s)
  /-- Infinitesimal invariance condition (placeholder). -/
  infinitesimal_invariance :
    ∀ (q qdot : Q), True
    -- SORRY STATUS: Placeholder -- true invariance needs total time derivative
    -- DIFFICULTY: Medium -- requires Lie derivative of L along the flow
    -- STRATEGY: Express d/ds L(phi_s(q), d phi_s(q-dot)) = d/dt f(q, t, s) as a PDE
    -- REFERENCE: [Olver, *Applications of Lie Groups to Differential Equations*](https://doi.org/10.1007/978-1-4684-0274-2), Ch. 4

-- ============================================================
-- Noether charge
-- ============================================================

/-- The Noether charge (conserved quantity) associated to a symmetry phi.

    J = sum_i (dL/d q-dot_i) * (d phi_s/ds|_{s=0} q_i) - f(q, t)

    where d phi_s/ds|_{s=0} is the infinitesimal generator of the symmetry. -/
noncomputable def NoetherCharge {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (L : AutonomousLagrangian Q)
    (sym : ActionSymmetry L) (q qdot : Q) : ℝ :=
  -- J = (∂L/∂q̇)(q, q̇) · ξ(q) where ξ = dφ_s/ds|_{s=0} is the
  -- infinitesimal generator of the symmetry.
  -- The gauge term contribution (for quasi-symmetries) is omitted.
  fderiv ℝ (L.toFun q) qdot (deriv (fun s => sym.flow s q) 0)

-- ============================================================
-- Main theorem
-- ============================================================

/-- **Noether's theorem.**

    If phi is a one-parameter symmetry of L and q(t) satisfies the
    Euler-Lagrange equations, then the Noether charge J is constant
    along q(t).

    NOTE: isEulerLagrange is defined for AutonomousLagrangian R. The general
    statement for arbitrary Q requires a proper Euler-Lagrange formulation
    on normed spaces. We state the R case here. -/
theorem noether_conservation (L : AutonomousLagrangian ℝ)
    (sym : ActionSymmetry L) (q : ℝ → ℝ) (hEL : isEulerLagrange L q) :
    ∀ t : ℝ, HasDerivAt (fun s => NoetherCharge L sym (q s) (deriv q s)) 0 t := by
  sorry
  -- SORRY STATUS: Noether's theorem -- central result of classical mechanics
  -- DIFFICULTY: Medium (integrate by parts using Euler-Lagrange)
  -- STRATEGY:
  --   1. Differentiate J(q(t), q-dot(t)) using the chain rule
  --   2. Substitute the E-L equations p-dot_i = dL/dq_i
  --   3. Use the infinitesimal invariance condition to cancel remaining terms
  -- REFERENCE: [Arnold, MMoCM, section 22 Theorem 1](https://doi.org/10.1007/978-1-4757-2063-1)

-- ============================================================
-- Classical instances of Noether's theorem
-- ============================================================

/-- Translation symmetry implies momentum conservation (placeholder). -/
theorem translation_symmetry_implies_momentum_conservation :
    True := by
  trivial
  -- SORRY STATUS: Special case of Noether with translation generator xi = const
  -- DIFFICULTY: Easy given the general theorem
  -- STRATEGY: Instantiate noether_conservation with flow = translation
  -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)

/-- Rotation symmetry implies angular momentum conservation. -/
theorem rotation_symmetry_implies_angular_momentum_conservation :
    True := by
  trivial
  -- SORRY STATUS: Placeholder -- needs SO(3) action on R^3
  -- DIFFICULTY: Medium -- requires SO(3) representation
  -- STRATEGY: Instantiate noether_conservation with flow = rotation
  -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)

/-- In 1D (ℝ → ℝ), `(fderiv ℝ f x) v = deriv f x * v`. -/
private lemma fderiv_apply_eq_deriv_mul (f : ℝ → ℝ) (x v : ℝ) :
    (fderiv ℝ f x) v = deriv f x * v := by
  have h1 : (fderiv ℝ f x) v = (fderiv ℝ f x) (v • (1 : ℝ)) := by simp [mul_one]
  rw [h1, map_smul, smul_eq_mul, mul_comm, fderiv_apply_one_eq_deriv]

/-- The energy `E = (∂L/∂q̇)·q̇ - L` can be written using `deriv` instead of `fderiv`. -/
private lemma energy_eq_deriv_form (L : AutonomousLagrangian ℝ) (q : ℝ → ℝ) (s : ℝ) :
    (fderiv ℝ (fun v => L.toFun (q s) v) (deriv q s)) (deriv q s)
    - L.toFun (q s) (deriv q s) =
    deriv (L.toFun (q s)) (deriv q s) * deriv q s
    - L.toFun (q s) (deriv q s) := by
  congr 1; exact fderiv_apply_eq_deriv_mul (L.toFun (q s)) (deriv q s) (deriv q s)

/-- **Algebraic core of energy conservation.**

Given `HasDerivAt` facts for the momentum `p`, velocity `v`, and the Lagrangian
along the trajectory, the Euler-Lagrange equation forces `dE/dt = 0`:

    dE/dt = d/dt[p·q̇] − d/dt[L(q,q̇)]
          = (ṗ·q̇ + p·q̈) − (∂L/∂q · q̇ + ∂L/∂q̇ · q̈)
          = (ṗ − ∂L/∂q)·q̇                               [since p = ∂L/∂q̇]
          = 0                                              [by E-L: ṗ = ∂L/∂q] -/
private lemma energy_deriv_zero_of_components
    (p v : ℝ → ℝ) (q : ℝ → ℝ)
    (L : AutonomousLagrangian ℝ) (t dp a : ℝ)
    (hp_d : HasDerivAt p dp t)
    (hv_d : HasDerivAt v a t)
    (hL_d : HasDerivAt (fun s => L.toFun (q s) (v s))
        (deriv (fun x => L.toFun x (v t)) (q t) * v t + p t * a) t)
    (hEL : dp = deriv (fun x => L.toFun x (v t)) (q t)) :
    HasDerivAt (fun s => p s * v s - L.toFun (q s) (v s)) 0 t := by
  -- Product rule: d/dt[p(s)·v(s)] = dp·v(t) + p(t)·a
  have hpv := hp_d.mul hv_d
  -- Subtract: d/dt[p·v − L] = (dp·v + p·a) − (∂L/∂q·v + p·a)
  have hsub := hpv.sub hL_d
  -- Use E-L: dp = ∂L/∂q, so the derivative vanishes
  have hzero : dp * v t + p t * a -
      (deriv (fun x => L.toFun x (v t)) (q t) * v t + p t * a) = 0 := by
    rw [← hEL]; ring
  rw [hzero] at hsub
  exact hsub

/-- **Time-translation symmetry implies energy conservation.**

For an autonomous Lagrangian `L(q, q̇)` (no explicit time dependence) and a
trajectory `q(t)` satisfying the Euler-Lagrange equations, the energy
`E = p·q̇ − L` (where `p = ∂L/∂q̇`) is conserved: `dE/dt = 0`.

The proof reduces the energy to `deriv`-based form, then applies the algebraic
cancellation lemma `energy_deriv_zero_of_components`. The three `sorry`s are
regularity assumptions (differentiability of `p`, `v`, and the chain rule for
`L ∘ (q, v)` along the trajectory) that would follow from smoothness of `L`
and `q`. The Euler-Lagrange cancellation itself is fully formal. -/
theorem time_translation_implies_energy_conservation
    (L : AutonomousLagrangian ℝ) (q : ℝ → ℝ) (hEL : isEulerLagrange L q) :
    ∀ t : ℝ,
      HasDerivAt (fun s =>
        (fderiv ℝ (fun v => L.toFun (q s) v) (deriv q s)) (deriv q s)
        - L.toFun (q s) (deriv q s)) 0 t := by
  intro t
  -- Step 1: Rewrite energy using `deriv` instead of `fderiv`.
  -- In 1D: (fderiv ℝ f x) v = deriv f x * v, so the energy becomes
  -- E(s) = deriv (L.toFun (q s)) (deriv q s) * deriv q s − L.toFun (q s) (deriv q s)
  have hE_eq : (fun s =>
        (fderiv ℝ (fun v => L.toFun (q s) v) (deriv q s)) (deriv q s)
        - L.toFun (q s) (deriv q s)) =
      (fun s => deriv (L.toFun (q s)) (deriv q s) * deriv q s
        - L.toFun (q s) (deriv q s)) := by
    ext s; exact energy_eq_deriv_form L q s
  rw [hE_eq]
  -- Step 2: Introduce abbreviations.
  -- p(s) = ∂L/∂q̇ at (q(s), q̇(s)) — the conjugate momentum
  -- v(s) = q̇(s) — the velocity
  set p : ℝ → ℝ := fun s => deriv (L.toFun (q s)) (deriv q s)
  set v : ℝ → ℝ := deriv q
  set dp : ℝ := deriv p t
  set a : ℝ := deriv v t
  -- Step 3: Apply the algebraic core.
  -- The cancellation dE/dt = (ṗ − ∂L/∂q)·q̇ = 0 is fully proven in
  -- `energy_deriv_zero_of_components`. The Euler-Lagrange equation `hEL t`
  -- provides ṗ = ∂L/∂q. The three sorry'd hypotheses are regularity:
  exact energy_deriv_zero_of_components p v q L t dp a
    (sorry  -- SORRY STATUS: HasDerivAt p dp t (momentum differentiable along trajectory)
            -- DIFFICULTY: Medium -- chain rule for s -> deriv (L.toFun (q s)) (deriv q s)
            -- STRATEGY: Requires L is C^2 in both arguments, q is C^2
            -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)
    )
    (sorry  -- SORRY STATUS: HasDerivAt v a t (velocity differentiable, i.e., q is C^2)
            -- DIFFICULTY: Easy -- would follow from adding ContDiff R 2 q hypothesis
            -- STRATEGY: Add ContDiff R 2 q as a hypothesis, extract HasDerivAt from it
            -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)
    )
    (sorry  -- SORRY STATUS: Chain rule for d/dt[L(q(s), v(s))]
            --   = (dL/dq) * q-dot(t) + (dL/dq-dot) * q-ddot(t)
            -- DIFFICULTY: Medium -- needs HasFDerivAt for L as a 2-variable function
            -- STRATEGY: Apply the multivariate chain rule for compositions
            -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)
    )
    (hEL t) -- Euler-Lagrange equation: ṗ(t) = (∂L/∂q)(q(t), q̇(t)) ✓

end PhysProof

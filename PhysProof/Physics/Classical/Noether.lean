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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Noether's Theorem

## Research by Gemini

**What it is:** Every continuous, differentiable symmetry of the action of a physical system generates a corresponding conservation law. For example, time translation invariance yields energy conservation; global gauge phase invariance yields charge conservation.

**Role in PhysProof:** Serves as the classical precursor for understanding conserved currents and charges before they are quantized into operators.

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
-/

import Mathlib
import PhysProof.Physics.Classical.Lagrangian
import PhysProof.Physics.Classical.Hamiltonian
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### Action symmetry -/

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
  /-- Infinitesimal invariance: the derivative of L along the flow vanishes.

      d/ds L(φ_s(q), (dφ_s/dq)(q) · v)|_{s=0} = 0

      Expanded using the chain rule, this reads:
        ∂L/∂q(q, v) · ξ(q) + ∂L/∂v(q, v) · (dξ/dq(q) · v) = 0
      where ξ(q) = dφ_s/ds|_{s=0}(q) is the infinitesimal generator.

      For Q = ℝ, this becomes the scalar condition:
        deriv (· ↦ L(·, v)) q * ξ(q) + deriv (L(q, ·)) v * (deriv ξ q * v) = 0

      REFERENCE: [Olver, *Applications of Lie Groups to Differential Equations*,
        Ch. 4](https://doi.org/10.1007/978-1-4684-0274-2) -/
  infinitesimal_invariance :
    ∀ (q v : Q),
      fderiv ℝ (fun q' => L.toFun q' v) q (deriv (fun s => flow s q) 0) +
      fderiv ℝ (L.toFun q) v (fderiv ℝ (fun q' => deriv (fun s => flow s q') 0) q v) = 0

/-- In 1D (ℝ → ℝ), `(fderiv ℝ f x) v = deriv f x * v`. -/
private lemma fderiv_apply_eq_deriv_mul (f : ℝ → ℝ) (x v : ℝ) :
    (fderiv ℝ f x) v = deriv f x * v := by
  have h1 : (fderiv ℝ f x) v = (fderiv ℝ f x) (v • (1 : ℝ)) := by simp [mul_one]
  rw [h1, map_smul, smul_eq_mul, mul_comm, fderiv_apply_one_eq_deriv]

/-! ### Noether charge -/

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

/-! ### Main theorem -/

/-- **Noether's theorem.**

    If phi is a one-parameter symmetry of L and q(t) satisfies the
    Euler-Lagrange equations, then the Noether charge J is constant
    along q(t).

    NOTE: isEulerLagrange is defined for AutonomousLagrangian R. The general
    statement for arbitrary Q requires a proper Euler-Lagrange formulation
    on normed spaces. We state the R case here. -/
theorem noether_conservation (L : AutonomousLagrangian ℝ)
    (sym : ActionSymmetry L) (q : ℝ → ℝ) (hEL : isEulerLagrange L q)
    (hq : ContDiff ℝ 2 q)
    (hL : ContDiff ℝ 2 (Function.uncurry L.toFun)) :
    ∀ t : ℝ, HasDerivAt (fun s => NoetherCharge L sym (q s) (deriv q s)) 0 t := by
  -- Noether's theorem: J = p · ξ is conserved along E-L solutions.
  -- In 1D: J(t) = deriv (L.toFun (q t)) (deriv q t) * ξ(q t)
  -- where ξ(x) = deriv (fun s => sym.flow s x) 0 is the infinitesimal generator.
  -- dJ/dt = ṗ·ξ + p·(ξ'·q̇) = ∂L/∂q·ξ + p·ξ'·q̇ = 0 by infinitesimal invariance.
  intro t
  -- Step 0: Define ξ (infinitesimal generator) and p (conjugate momentum)
  set ξ : ℝ → ℝ := fun x => deriv (fun s => sym.flow s x) 0 with hξ_def
  set v : ℝ → ℝ := deriv q with hv_def
  set p : ℝ → ℝ := fun s => deriv (L.toFun (q s)) (v s) with hp_def
  -- Step 1: Rewrite J in scalar form: J(s) = p(s) * ξ(q(s))
  -- NoetherCharge L sym (q s) (v s) = fderiv ℝ (L.toFun (q s)) (v s) (ξ (q s))
  --   = deriv (L.toFun (q s)) (v s) * ξ (q s)   [by fderiv_apply_eq_deriv_mul]
  --   = p s * ξ (q s)
  have hJ_eq : (fun s => NoetherCharge L sym (q s) (v s)) =
      (fun s => p s * ξ (q s)) := by
    ext s
    simp only [NoetherCharge, hp_def, hξ_def]
    exact fderiv_apply_eq_deriv_mul (L.toFun (q s)) (v s) (deriv (fun s_1 => sym.flow s_1 (q s)) 0)
  rw [hJ_eq]
  -- Step 2: Differentiability of p and ξ ∘ q
  -- p is differentiable (same proof as in energy conservation)
  have hp_diff : DifferentiableAt ℝ p t := by
    set Φ := Function.uncurry L.toFun with hΦ_def
    have hΦ_diff : Differentiable ℝ Φ := hL.differentiable (NeZero.ne 2)
    have hp_eq : ∀ s, p s = fderiv ℝ Φ (q s, v s) (0, 1) := by
      intro s
      show deriv (L.toFun (q s)) (v s) = fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))
      rw [← fderiv_apply_one_eq_deriv (𝕜 := ℝ)]
      have hright : HasFDerivAt (fun y' => Φ (q s, y'))
          ((fderiv ℝ Φ (q s, v s)).comp (ContinuousLinearMap.inr ℝ ℝ ℝ)) (v s) :=
        HasFDerivAt.comp (v s) (hΦ_diff.differentiableAt.hasFDerivAt)
          (hasFDerivAt_prodMk_right (𝕜 := ℝ) (q s) (v s))
      rw [show (fun y' => Φ (q s, y')) = L.toFun (q s) from rfl] at hright
      rw [hright.fderiv]
      simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply]
    have hfderiv_diff : Differentiable ℝ (fun p => fderiv ℝ Φ p ((0 : ℝ), (1 : ℝ))) :=
      ((contDiff_succ_iff_fderiv_apply.mp hL).2.2 ((0 : ℝ), (1 : ℝ))).differentiable
        one_ne_zero
    have hqv_diff : DifferentiableAt ℝ (fun s => ((q s, v s) : ℝ × ℝ)) t :=
      DifferentiableAt.prodMk
        ((hq.differentiable (NeZero.ne 2)).differentiableAt)
        ((contDiff_succ_iff_deriv (𝕜 := ℝ) (n := 1) (f := q)).mp hq
          |>.2.2.differentiable one_ne_zero t)
    have h_comp : DifferentiableAt ℝ
        (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) t :=
      hfderiv_diff.differentiableAt.comp t hqv_diff
    rwa [show (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) = p from
      funext (fun s => (hp_eq s).symm)] at h_comp
  -- ξ is differentiable (from flow_smooth)
  have hξ_diff : Differentiable ℝ ξ := by
    -- ξ(x) = deriv (fun s => sym.flow s x) 0
    -- flow is C^∞ in both arguments, so ξ is smooth
    have hflow := sym.flow_smooth
    -- ξ(x) = fderiv ℝ (uncurry flow) (0, x) (1, 0)  (partial deriv in s direction)
    have hξ_eq : ξ = fun x => fderiv ℝ (Function.uncurry sym.flow) (0, x) (1, 0) := by
      ext x
      simp only [hξ_def]
      rw [← fderiv_apply_one_eq_deriv]
      have hcomp : HasFDerivAt (fun s => Function.uncurry sym.flow (s, x))
          ((fderiv ℝ (Function.uncurry sym.flow) (0, x)).comp (ContinuousLinearMap.inl ℝ ℝ ℝ)) 0 :=
        HasFDerivAt.comp 0
          (hflow.differentiable WithTop.top_ne_zero).differentiableAt.hasFDerivAt
          (hasFDerivAt_prodMk_left (𝕜 := ℝ) 0 x)
      rw [show (fun s => Function.uncurry sym.flow (s, x)) = (fun s => sym.flow s x) from rfl] at hcomp
      rw [hcomp.fderiv]
      simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inl_apply]
    rw [hξ_eq]
    -- p ↦ fderiv ℝ (uncurry flow) p (1, 0) is C^∞ because uncurry flow is C^∞
    have hfderiv_smooth : ContDiff ℝ ⊤ (fun p : ℝ × ℝ =>
        fderiv ℝ (Function.uncurry sym.flow) p ((1 : ℝ), (0 : ℝ))) := by
      have h := hflow.contDiff_fderiv_apply (m := ⊤) le_top
      exact h.comp (contDiff_id.prodMk contDiff_const)
    exact (hfderiv_smooth.comp (contDiff_const.prodMk contDiff_id)).differentiable
      WithTop.top_ne_zero
  -- ξ ∘ q is differentiable
  have hξq_diff : DifferentiableAt ℝ (fun s => ξ (q s)) t :=
    hξ_diff.differentiableAt.comp t (hq.differentiable (NeZero.ne 2)).differentiableAt
  -- Step 3: Product rule gives dJ/dt = dp/dt * ξ(q(t)) + p(t) * d/dt[ξ(q(t))]
  have hprod := hp_diff.hasDerivAt.mul hξq_diff.hasDerivAt
  -- We need to show dp/dt * ξ(q(t)) + p(t) * deriv (ξ ∘ q) t = 0
  -- Step 4: Compute dp/dt using E-L equation
  -- By E-L: dp/dt = deriv (fun s => deriv (L.toFun (q s)) (v s)) t
  --               = deriv (fun x => L.toFun x (v t)) (q t)
  -- Step 5: Compute d/dt[ξ(q(t))] by chain rule
  -- d/dt[ξ(q(t))] = deriv ξ (q t) * deriv q t = deriv ξ (q t) * v t
  have hchain_ξ : HasDerivAt (fun s => ξ (q s)) (deriv ξ (q t) * v t) t := by
    have := (hξ_diff.differentiableAt (x := q t)).hasDerivAt.comp t
      ((hq.differentiable (NeZero.ne 2)).differentiableAt (x := t)).hasDerivAt
    exact this
  -- Step 6: Use infinitesimal invariance to conclude dJ/dt = 0
  -- The invariance says (in 1D scalar form):
  --   deriv (fun x => L.toFun x w) q₀ * ξ q₀ + deriv (L.toFun q₀) w * (deriv ξ q₀ * w) = 0
  -- Instantiate with q₀ = q t, w = v t:
  have hinv := sym.infinitesimal_invariance (q t) (v t)
  -- Convert fderiv to deriv form
  have hinv_scalar : deriv (fun x => L.toFun x (v t)) (q t) * ξ (q t) +
      deriv (L.toFun (q t)) (v t) * (deriv ξ (q t) * (v t)) = 0 := by
    -- hinv : fderiv ℝ (fun q' => L.toFun q' (v t)) (q t) (ξ (q t)) +
    --        fderiv ℝ (L.toFun (q t)) (v t) (fderiv ℝ ξ (q t) (v t)) = 0
    -- fderiv ℝ f x y = deriv f x * y in 1D
    rw [fderiv_apply_eq_deriv_mul (fun q' => L.toFun q' (v t)) (q t) (ξ (q t))] at hinv
    rw [fderiv_apply_eq_deriv_mul (L.toFun (q t)) (v t)] at hinv
    -- Need to simplify fderiv ℝ ξ (q t) (v t) = deriv ξ (q t) * v t
    rw [fderiv_apply_eq_deriv_mul ξ (q t) (v t)] at hinv
    linarith
  -- E-L equation at t:
  -- deriv p t = deriv (fun x => L.toFun x (v t)) (q t)
  have hEL_t := hEL t
  -- hEL_t : deriv (fun s => deriv (L.toFun (q s)) (v s)) t = deriv (fun x => L.toFun x (v t)) (q t)
  -- i.e., deriv p t = deriv (fun x => L.toFun x (v t)) (q t)
  -- Now: dJ/dt = deriv p t * ξ (q t) + p t * (deriv ξ (q t) * v t)
  --           = ∂L/∂q · ξ + p · ξ' · v    [by E-L]
  --           = 0                            [by invariance]
  -- We need to show HasDerivAt (fun s => p s * ξ (q s)) 0 t
  -- The product rule gives HasDerivAt ... (deriv p t * ξ (q t) + p t * deriv (ξ ∘ q) t) t
  -- Use hchain_ξ to replace deriv (ξ ∘ q) t = deriv ξ (q t) * v t
  have hderiv_ξq : deriv (fun s => ξ (q s)) t = deriv ξ (q t) * v t :=
    hchain_ξ.deriv
  -- So dJ/dt = deriv p t * ξ (q t) + p t * (deriv ξ (q t) * v t)
  have hJ_deriv : deriv (fun s => p s * ξ (q s)) t =
      deriv p t * ξ (q t) + p t * (deriv ξ (q t) * v t) := by
    have hprod_deriv := (hp_diff.hasDerivAt.mul hξq_diff.hasDerivAt).deriv
    rw [hderiv_ξq] at hprod_deriv
    exact hprod_deriv
  -- Substitute E-L: deriv p t = ∂L/∂q(q t, v t)
  have hJ_zero : deriv (fun s => p s * ξ (q s)) t = 0 := by
    rw [hJ_deriv, hEL_t]
    exact hinv_scalar
  -- Convert from deriv = 0 to HasDerivAt ... 0 t
  rw [← hJ_zero]
  exact (hp_diff.mul hξq_diff).hasDerivAt

/-! ### Classical instances of Noether's theorem -/

/-- Translation symmetry implies momentum conservation (placeholder). -/
theorem translation_symmetry_implies_momentum_conservation
    (L : AutonomousLagrangian ℝ) (q : ℝ → ℝ) (hEL : isEulerLagrange L q)
    (hq : ContDiff ℝ 2 q) (hL : ContDiff ℝ 2 (Function.uncurry L.toFun))
    (hInvar : ∀ a : ℝ, ∀ x v : ℝ, L.toFun (x + a) v = L.toFun x v) :
    ∀ t : ℝ, HasDerivAt (fun s => deriv (L.toFun (q s)) (deriv q s)) 0 t := by
  -- Translation invariance ∀ a x v, L(x+a, v) = L(x, v) implies ∂L/∂q = 0:
  -- for any fixed v, the map x ↦ L(x, v) is constant.
  -- By Euler-Lagrange, dp/dt = ∂L/∂q = 0, so momentum p = ∂L/∂q̇ is conserved.
  intro t
  set p : ℝ → ℝ := fun s => deriv (L.toFun (q s)) (deriv q s) with hp_def
  -- Step 1: p is differentiable (same regularity argument as energy conservation).
  have hp_diff : DifferentiableAt ℝ p t := by
    set Φ := Function.uncurry L.toFun with hΦ_def
    have hΦ_diff : Differentiable ℝ Φ := hL.differentiable (NeZero.ne 2)
    set v : ℝ → ℝ := deriv q
    have hp_eq : ∀ s, p s = fderiv ℝ Φ (q s, v s) (0, 1) := by
      intro s
      show deriv (L.toFun (q s)) (v s) = fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))
      rw [← fderiv_apply_one_eq_deriv (𝕜 := ℝ)]
      have hright : HasFDerivAt (fun y' => Φ (q s, y'))
          ((fderiv ℝ Φ (q s, v s)).comp (ContinuousLinearMap.inr ℝ ℝ ℝ)) (v s) :=
        HasFDerivAt.comp (v s) (hΦ_diff.differentiableAt.hasFDerivAt)
          (hasFDerivAt_prodMk_right (𝕜 := ℝ) (q s) (v s))
      rw [show (fun y' => Φ (q s, y')) = L.toFun (q s) from rfl] at hright
      rw [hright.fderiv]
      simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply]
    have hfderiv_diff : Differentiable ℝ (fun p => fderiv ℝ Φ p ((0 : ℝ), (1 : ℝ))) :=
      ((contDiff_succ_iff_fderiv_apply.mp hL).2.2 ((0 : ℝ), (1 : ℝ))).differentiable
        one_ne_zero
    have hqv_diff : DifferentiableAt ℝ (fun s => ((q s, v s) : ℝ × ℝ)) t :=
      DifferentiableAt.prodMk
        ((hq.differentiable (NeZero.ne 2)).differentiableAt)
        ((contDiff_succ_iff_deriv (𝕜 := ℝ) (n := 1) (f := q)).mp hq
          |>.2.2.differentiable one_ne_zero t)
    have h_comp : DifferentiableAt ℝ
        (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) t :=
      hfderiv_diff.differentiableAt.comp t hqv_diff
    rwa [show (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) = p from
      funext (fun s => (hp_eq s).symm)] at h_comp
  -- Step 2: Translation invariance implies ∂L/∂q ≡ 0.
  -- From hInvar: L(x + a, v) = L(x, v) for all a, so x ↦ L(x, v) is constant.
  have hL_const : ∀ (x v : ℝ), deriv (fun x' => L.toFun x' v) x = 0 := by
    intro x v
    -- L.toFun (·) v is constant: L.toFun x' v = L.toFun 0 v for all x'
    have hconst : (fun x' => L.toFun x' v) = fun _ => L.toFun 0 v := by
      ext x'
      have := hInvar x' 0 v
      simp at this
      exact this
    rw [hconst]
    exact deriv_const x (L.toFun 0 v)
  -- Step 3: By the Euler-Lagrange equation, dp/dt = ∂L/∂q = 0.
  have hEL_t := hEL t
  -- hEL_t : deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t
  --        = deriv (fun x => L.toFun x (deriv q t)) (q t)
  -- The RHS is 0 by translation invariance:
  have hRHS_zero : deriv (fun x => L.toFun x (deriv q t)) (q t) = 0 :=
    hL_const (q t) (deriv q t)
  -- So dp/dt = 0, meaning HasDerivAt p 0 t
  have hderiv_zero : deriv p t = 0 := by
    show deriv (fun s => deriv (L.toFun (q s)) (deriv q s)) t = 0
    rw [hEL_t, hRHS_zero]
  rw [← hderiv_zero]
  exact hp_diff.hasDerivAt
  -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)

/-- Rotational symmetry of the Lagrangian implies conservation of angular momentum.

For a Lagrangian L on ℝ³ that is invariant under rotations (SO(3) action),
Noether's theorem yields a conserved angular momentum vector. Specifically,
for any fixed axis of rotation (unit vector n), the component of angular
momentum along n is conserved: d/dt ⟨n, q × p⟩ = 0.

We state this for an autonomous Lagrangian on the inner product space
EuclideanSpace ℝ (Fin 3), using the cross product from Mathlib.

Reference: Arnold, Mathematical Methods of Classical Mechanics, section 22. -/
theorem rotation_symmetry_implies_angular_momentum_conservation
    {n : ℕ} (L : AutonomousLagrangian (EuclideanSpace ℝ (Fin n)))
    (q : ℝ → EuclideanSpace ℝ (Fin n))
    -- L is invariant under all orthogonal transformations R with det R = 1:
    -- L(R·q, R·v) = L(q, v)
    (_hInvar : ∀ (R : Matrix (Fin n) (Fin n) ℝ),
      R * R.transpose = 1 → R.det = 1 →
      ∀ (x v : EuclideanSpace ℝ (Fin n)),
        L.toFun ((EuclideanSpace.equiv (Fin n) ℝ).symm (R.mulVec (EuclideanSpace.equiv (Fin n) ℝ x)))
          ((EuclideanSpace.equiv (Fin n) ℝ).symm (R.mulVec (EuclideanSpace.equiv (Fin n) ℝ v)))
        = L.toFun x v) :
    -- Then for any skew-symmetric matrix ξ ∈ 𝔰𝔬(n) (infinitesimal rotation),
    -- the Noether charge J_ξ(t) = (∂L/∂v)(q(t), q̇(t)) · (ξ·q(t)) is conserved.
    ∀ (ξ : Matrix (Fin n) (Fin n) ℝ),
      ξ.transpose = -ξ →  -- ξ ∈ 𝔰𝔬(n)
      ∀ t : ℝ,
        HasDerivAt
          (fun s =>
            let qCoord := EuclideanSpace.equiv (Fin n) ℝ (q s)
            let vCoord := EuclideanSpace.equiv (Fin n) ℝ (deriv q s)
            -- Noether charge: p · (ξ · q) where p = ∂L/∂v
            fderiv ℝ (L.toFun (q s)) (deriv q s)
              ((EuclideanSpace.equiv (Fin n) ℝ).symm (ξ.mulVec qCoord)))
          0 t := by
  sorry
  -- SORRY STATUS: Angular momentum conservation from rotational invariance
  -- DIFFICULTY: Medium
  -- STRATEGY: For each axis generator ξ ∈ 𝔰𝔬(3), define the Noether charge
  --   J_ξ = p · (ξ × q) where ξ × q is the infinitesimal rotation.
  --   Show d/dt J_ξ = 0 by instantiating noether_conservation.
  --   The cross product q × p emerges from the 3 generators.
  -- REFERENCE: [Arnold, MMoCM, section 22](https://doi.org/10.1007/978-1-4757-2063-1)

/-- Partial derivative decomposition for the Fréchet derivative on ℝ × ℝ.

    For a differentiable function F : ℝ × ℝ → ℝ, the total derivative decomposes
    into partial derivatives: fderiv F (x,y) (h,k) = ∂₁F(x,y)·h + ∂₂F(x,y)·k. -/
private lemma fderiv_pair_apply {F : ℝ × ℝ → ℝ} {x y h k : ℝ}
    (hF : DifferentiableAt ℝ F (x, y)) :
    fderiv ℝ F (x, y) (h, k) =
      deriv (fun x' => F (x', y)) x * h + deriv (fun y' => F (x, y')) y * k := by
  -- Decompose (h, k) = (h, 0) + (0, k) and use linearity
  have hsplit : (h, k) = (h, (0 : ℝ)) + ((0 : ℝ), k) := by simp
  rw [hsplit, map_add]
  -- Chain rule gives fderiv of partial applications
  have hFd := hF.hasFDerivAt
  have hleft : HasFDerivAt (fun x' => F (x', y))
      ((fderiv ℝ F (x, y)).comp (ContinuousLinearMap.inl ℝ ℝ ℝ)) x :=
    HasFDerivAt.comp x hFd (hasFDerivAt_prodMk_left (𝕜 := ℝ) x y)
  have hright : HasFDerivAt (fun y' => F (x, y'))
      ((fderiv ℝ F (x, y)).comp (ContinuousLinearMap.inr ℝ ℝ ℝ)) y :=
    HasFDerivAt.comp y hFd (hasFDerivAt_prodMk_right (𝕜 := ℝ) x y)
  congr 1
  · -- fderiv F (x,y) (h, 0) = deriv (· , y) x * h
    have : fderiv ℝ F (x, y) (h, (0 : ℝ)) =
        ((fderiv ℝ F (x, y)).comp (ContinuousLinearMap.inl ℝ ℝ ℝ)) h := by
      simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inl_apply]
    rw [this, ← hleft.fderiv, fderiv_apply_eq_deriv_mul]
  · -- fderiv F (x,y) (0, k) = deriv (x, ·) y * k
    have : fderiv ℝ F (x, y) ((0 : ℝ), k) =
        ((fderiv ℝ F (x, y)).comp (ContinuousLinearMap.inr ℝ ℝ ℝ)) k := by
      simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply]
    rw [this, ← hright.fderiv, fderiv_apply_eq_deriv_mul]

/-- Chain rule for a differentiable function of two real variables along a curve.

    If F : ℝ × ℝ → ℝ is differentiable at (f(t), g(t)) and f, g have derivatives
    f'(t), g'(t), then d/dt F(f(t), g(t)) = ∂₁F · f'(t) + ∂₂F · g'(t). -/
private lemma hasDerivAt_pair_comp {F : ℝ × ℝ → ℝ} {f g : ℝ → ℝ} {f' g' : ℝ} {t : ℝ}
    (hF : DifferentiableAt ℝ F (f t, g t))
    (hf : HasDerivAt f f' t) (hg : HasDerivAt g g' t) :
    HasDerivAt (fun s => F (f s, g s))
      (deriv (fun x => F (x, g t)) (f t) * f' + deriv (fun y => F (f t, y)) (g t) * g') t := by
  let fg : ℝ → ℝ × ℝ := fun s => (f s, g s)
  have hpair : HasDerivAt fg (f', g') t := hf.prodMk hg
  have hFat : HasFDerivAt F (fderiv ℝ F (fg t)) (fg t) := hF.hasFDerivAt
  have hchain := HasFDerivAt.comp_hasDerivAt (f := fg) (x := t) hFat hpair
  simp only [fg] at hchain
  rw [fderiv_pair_apply hF] at hchain
  exact hchain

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
cancellation lemma `energy_deriv_zero_of_components`. The smoothness hypothesis
`hL` on the Lagrangian provides the regularity needed for the chain rule along
the trajectory. The Euler-Lagrange cancellation itself is fully formal. -/
theorem time_translation_implies_energy_conservation
    (L : AutonomousLagrangian ℝ) (q : ℝ → ℝ) (hEL : isEulerLagrange L q)
    (hq : ContDiff ℝ 2 q)
    (hL : ContDiff ℝ 2 (Function.uncurry L.toFun)) :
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
    (by -- HasDerivAt p dp t: momentum is differentiable along the trajectory
      -- It suffices to show p is differentiable at t
      suffices h : DifferentiableAt ℝ p t from h.hasDerivAt
      -- p s = deriv (L.toFun (q s)) (v s) = fderiv ℝ Φ (q s, v s) (0, 1)
      -- where Φ = Function.uncurry L.toFun
      set Φ := Function.uncurry L.toFun with hΦ_def
      have hΦ_diff : Differentiable ℝ Φ := hL.differentiable (NeZero.ne 2)
      -- Step 1: p s = fderiv ℝ Φ (q s, v s) (0, 1) for all s
      have hp_eq : ∀ s, p s = fderiv ℝ Φ (q s, v s) (0, 1) := by
        intro s
        show deriv (L.toFun (q s)) (v s) = fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))
        rw [← fderiv_apply_one_eq_deriv (𝕜 := ℝ)]
        -- fderiv (L.toFun (q s)) (v s) = (fderiv Φ (q s, v s)).comp (inr)
        have hright : HasFDerivAt (fun y' => Φ (q s, y'))
            ((fderiv ℝ Φ (q s, v s)).comp (ContinuousLinearMap.inr ℝ ℝ ℝ)) (v s) :=
          HasFDerivAt.comp (v s) (hΦ_diff.differentiableAt.hasFDerivAt)
            (hasFDerivAt_prodMk_right (𝕜 := ℝ) (q s) (v s))
        rw [show (fun y' => Φ (q s, y')) = L.toFun (q s) from rfl] at hright
        rw [hright.fderiv]
        simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply]
      -- Step 2: The directional derivative map is differentiable (Φ is C²)
      have hfderiv_diff : Differentiable ℝ (fun p => fderiv ℝ Φ p ((0 : ℝ), (1 : ℝ))) :=
        ((contDiff_succ_iff_fderiv_apply.mp hL).2.2 ((0 : ℝ), (1 : ℝ))).differentiable
          one_ne_zero
      -- Step 3: The curve s ↦ (q s, v s) is differentiable at t
      have hqv_diff : DifferentiableAt ℝ (fun s => ((q s, v s) : ℝ × ℝ)) t :=
        DifferentiableAt.prodMk
          ((hq.differentiable (NeZero.ne 2)).differentiableAt)
          ((contDiff_succ_iff_deriv (𝕜 := ℝ) (n := 1) (f := q)).mp hq
            |>.2.2.differentiable one_ne_zero t)
      -- Step 4: p is differentiable as composition, using the equation from Step 1
      have h_comp : DifferentiableAt ℝ
          (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) t :=
        hfderiv_diff.differentiableAt.comp t hqv_diff
      rwa [show (fun s => fderiv ℝ Φ (q s, v s) ((0 : ℝ), (1 : ℝ))) = p from
        funext (fun s => (hp_eq s).symm)] at h_comp
    )
    (by -- HasDerivAt v a t: velocity is differentiable since q is C²
      show HasDerivAt (deriv q) (deriv (deriv q) t) t
      have : Differentiable ℝ (deriv q) := by
        have h := (contDiff_succ_iff_deriv (𝕜 := ℝ) (n := 1) (f := q)).mp
        exact (h hq).2.2.differentiable one_ne_zero
      exact (this t).hasDerivAt
    )
    (by -- Chain rule: d/dt[L(q(t), v(t))] = ∂L/∂q · v(t) + ∂L/∂v · a(t)
      have hΦ : DifferentiableAt ℝ (Function.uncurry L.toFun) (q t, v t) :=
        (hL.differentiable (NeZero.ne 2)).differentiableAt
      have hq_d : HasDerivAt q (v t) t :=
        ((hq.differentiable (NeZero.ne 2)).differentiableAt).hasDerivAt
      have hv_d' : HasDerivAt v a t := by
        show HasDerivAt (deriv q) (deriv (deriv q) t) t
        exact ((contDiff_succ_iff_deriv.mp hq).2.2.differentiable one_ne_zero t).hasDerivAt
      exact hasDerivAt_pair_comp hΦ hq_d hv_d'
    )
    (hEL t) -- Euler-Lagrange equation: ṗ(t) = (∂L/∂q)(q(t), q̇(t)) ✓

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry NoetherCharge
assert_no_sorry noether_conservation
assert_no_sorry time_translation_implies_energy_conservation
assert_no_sorry translation_symmetry_implies_momentum_conservation
end PhysProof
-- ============================================================

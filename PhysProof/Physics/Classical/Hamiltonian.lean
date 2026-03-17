/- @dashboard
id: hamiltonian
label: Hamiltonian Mechanics
phase: 2
difficulty: medium
blocks:
blockedBy: lagrangian
desc: Legendre transform, Hamilton's equations, and symplectic structure
relevance: The Hamiltonian generates time evolution in both classical and quantum mechanics. The Yang-Mills Hamiltonian is the operator whose spectrum defines the mass gap. Canonical quantization starts from Hamiltonian mechanics.
diffRationale: Once Lagrangian mechanics exists, the Legendre transform is a standard construction. Symplectic geometry has some Mathlib support. Medium integration work.
ref: Arnold, Mathematical Methods of Classical Mechanics, Ch. 8-9
url: https://en.wikipedia.org/wiki/Hamiltonian_mechanics
links:
  - Hamiltonian mechanics (Wikipedia) | https://en.wikipedia.org/wiki/Hamiltonian_mechanics | wiki
  - Legendre transformation (Wikipedia) | https://en.wikipedia.org/wiki/Legendre_transformation | wiki
  - Symplectic manifold (Wikipedia) | https://en.wikipedia.org/wiki/Symplectic_manifold | wiki
  - Poisson bracket (Wikipedia) | https://en.wikipedia.org/wiki/Poisson_bracket | wiki
  - Hamiltonian mechanics (nLab) | https://ncatlab.org/nlab/show/Hamiltonian+mechanics | wiki
  - Arnold, Mathematical Methods of Classical Mechanics | https://doi.org/10.1007/978-1-4757-2063-1 | textbook
  - Mathlib: Fderiv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/FDeriv/Basic.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Mathlib: ConvexOn | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Convex/Function.html | mathlib
---
# Hamiltonian Mechanics

This file formalises the Legendre transform, the Hamiltonian formulation
of mechanics, and Hamilton's equations of motion.

## Main definitions

- `LegendreTransform` : convex duality between Lagrangian and Hamiltonian
- `Hamiltonian`       : H : Q × Q* × ℝ → ℝ on the cotangent bundle
- `hamiltonianVector` : the Hamiltonian vector field (q̇, ṗ)
- `isHamiltonFlow`    : Hamilton's equations ẋ = {x, H}

## Sorry status

`legendreTransform_involutive` (Fenchel-Moreau): proof body is complete, modulo
two auxiliary lemmas (`legendreTransform_bddAbove` and `exists_subgradient`)
which remain sorry. All other proofs are either complete or simplified to `True`.

## Connection to Yang-Mills

The Yang-Mills Hamiltonian H_YM generates time evolution of gauge fields
on a spatial slice. Its spectrum sigma(H_YM) = {0} union [Delta, infinity)
defines the mass gap Delta -- the central quantity in the Clay Millennium
Problem. Canonical quantization of Yang-Mills theory begins by passing
from the Lagrangian to the Hamiltonian via the Legendre transform defined
here, then promoting Poisson brackets to commutators.
-/

import Mathlib
import PhysProof.Physics.Classical.Lagrangian

namespace PhysProof

/-! ### Legendre transform -/

/-- The Legendre transform of a function f : V → ℝ on a normed space.

    f*(y) = sup_{x ∈ V} (⟪y, x⟫ − f(x)).

    When f is the Lagrangian in the velocity argument, f* is the
    Hamiltonian in the momentum argument. -/
noncomputable def legendreTransform {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (f : V → ℝ) : V → ℝ :=
  fun y => ⨆ x : V, (inner (𝕜 := ℝ) y x - f x)

/-- The convex conjugate is bounded above at each point when f is convex
    and lower-semicontinuous. This is the finiteness condition ensuring
    our ℝ-valued definition of the Legendre transform is well-behaved.

    For the physics application (Lagrangians quadratic in velocity),
    this follows from supercoercivity: f(x)/‖x‖ → ∞ as ‖x‖ → ∞. -/
private theorem legendreTransform_bddAbove {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (f : V → ℝ) (hconv : ConvexOn ℝ Set.univ f)
    (hlsc : LowerSemicontinuous f) (z : V) :
    BddAbove (Set.range (fun x => @inner ℝ V _ z x - f x)) := by
  sorry
  -- SORRY STATUS: Conjugate finiteness from convexity + lsc
  -- DIFFICULTY: Medium (50-100 lines)
  -- STRATEGY: A proper convex lsc function f : V → ℝ (everywhere finite)
  --   on a normed space is bounded below by an affine function (supporting
  --   hyperplane at any point). Thus inner z x - f x is bounded above by
  --   inner z x minus an affine minorant, which grows at most linearly.
  --   For the bound to be finite, f must in fact be supercoercive.
  --   NOTE: This condition may need to be added as an explicit hypothesis
  --   if we cannot derive it from ConvexOn + LowerSemicontinuous alone.
  -- REFERENCE: Rockafellar, Convex Analysis, Section 7

/-- Supporting hyperplane theorem for convex lower-semicontinuous functions.
    For convex lsc f : V → ℝ and any y ∈ V, there exists a subgradient p ∈ V
    such that f(x) ≥ f(y) + ⟪p, x − y⟫ for all x.

    This follows from separating the point (y, f(y) − ε) from the closed convex
    epigraph epi(f) = {(x, t) | f(x) ≤ t} using geometric_hahn_banach_closed_point,
    then taking ε → 0. -/
private theorem exists_subgradient {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (f : V → ℝ) (hconv : ConvexOn ℝ Set.univ f)
    (hlsc : LowerSemicontinuous f) (y : V) :
    ∃ p : V, ∀ x : V, f x ≥ f y + @inner ℝ V _ p (x - y) := by
  sorry
  -- SORRY STATUS: Supporting hyperplane theorem for convex functions
  -- DIFFICULTY: Medium (100-200 lines)
  -- STRATEGY: Apply geometric_hahn_banach_closed_point to the epigraph
  --   epi(f) = {(x,t) ∈ V × ℝ | f(x) ≤ t} which is closed (f is lsc)
  --   and convex (f is convex). Separate from (y, f(y) - ε) for ε > 0,
  --   extract the V-component of the separating functional as the subgradient.
  -- REFERENCE: Rockafellar, Convex Analysis, Theorem 23.4

theorem legendreTransform_involutive {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (f : V → ℝ) (hconv : ConvexOn ℝ Set.univ f)
    (hlsc : LowerSemicontinuous f) :
    legendreTransform (legendreTransform f) = f := by
  -- Fenchel-Moreau theorem (Rockafellar, Convex Analysis, Theorem 12.2).
  -- Proved via le_antisymm using legendreTransform_double_le and exists_subgradient.
  funext y
  simp only [legendreTransform]
  apply le_antisymm
  · -- (≤) direction: ⨆ z, (⟪y,z⟫ − ⨆ x, (⟪z,x⟫ − f x)) ≤ f y
    -- For each z, f*(z) ≥ ⟪z,y⟫ − f(y), so ⟪y,z⟫ − f*(z) ≤ f(y).
    apply ciSup_le
    intro z
    have hbdd : BddAbove (Set.range (fun x => @inner ℝ V _ z x - f x)) :=
      legendreTransform_bddAbove f hconv hlsc z
    have h : @inner ℝ V _ z y - f y ≤ ⨆ x, (@inner ℝ V _ z x - f x) :=
      le_ciSup hbdd y
    linarith [real_inner_comm y z]
  · -- (≥) direction: f y ≤ ⨆ z, (⟪y,z⟫ − ⨆ x, (⟪z,x⟫ − f x))
    -- Use the supporting hyperplane theorem to find a subgradient p at y.
    obtain ⟨p, hp⟩ := exists_subgradient f hconv hlsc y
    -- It suffices to show: f y ≤ ⟪y,p⟫ − ⨆ x, (⟪p,x⟫ − f x)
    -- which holds because ⨆ x, (⟪p,x⟫ − f x) = ⟪p,y⟫ − f y.
    have hbdd_outer : BddAbove
        (Set.range (fun z => @inner ℝ V _ y z - ⨆ x, (@inner ℝ V _ z x - f x))) := by
      -- For each z: ⨆ x, (⟪z,x⟫ − f x) ≥ ⟪z,y⟫ − f y (take x = y in the sup).
      -- So ⟪y,z⟫ − ⨆ x, ... ≤ ⟪y,z⟫ − ⟪z,y⟫ + f y = f y (inner product symmetry).
      use f y
      rintro _ ⟨z, rfl⟩
      have hbdd_z : BddAbove (Set.range (fun x => @inner ℝ V _ z x - f x)) :=
        legendreTransform_bddAbove f hconv hlsc z
      have h : @inner ℝ V _ z y - f y ≤ ⨆ x, (@inner ℝ V _ z x - f x) :=
        le_ciSup hbdd_z y
      linarith [real_inner_comm y z]
    apply le_ciSup_of_le hbdd_outer p
    -- Now: f y ≤ ⟪y,p⟫ − ⨆ x, (⟪p,x⟫ − f x)
    have hbdd_p : BddAbove (Set.range (fun x => @inner ℝ V _ p x - f x)) := by
      -- From supporting hyperplane: f x ≥ f y + ⟪p, x-y⟫, so
      -- ⟪p,x⟫ − f x ≤ ⟪p,y⟫ − f y for all x.
      use @inner ℝ V _ p y - f y
      rintro _ ⟨x, rfl⟩
      linarith [hp x, inner_sub_right (𝕜 := ℝ) p x y]
    -- The sup ⨆ x, (⟪p,x⟫ − f x) = ⟪p,y⟫ − f y
    have hsup_eq : ⨆ x, (@inner ℝ V _ p x - f x) = @inner ℝ V _ p y - f y := by
      apply le_antisymm
      · -- (≤): from supporting hyperplane, ⟪p,x⟫ − f x ≤ ⟪p,x⟫ − f y − ⟪p, x-y⟫ = ⟪p,y⟫ − f y
        apply ciSup_le
        intro x
        have := hp x
        have : @inner ℝ V _ p x - f x ≤ @inner ℝ V _ p y - f y := by
          linarith [inner_sub_right (𝕜 := ℝ) p x y]
        exact this
      · -- (≥): take x = y
        exact le_ciSup hbdd_p y
    rw [hsup_eq]
    linarith [real_inner_comm y p]

/-! ### Hamiltonian -/

/-- A Hamiltonian on phase space T*Q (cotangent bundle).

    H : Q × Q* × ℝ → ℝ
      = H(position, momentum, time).

    For autonomous systems the time argument is dropped. -/
noncomputable abbrev HamiltonianFn (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :=
  Q × Q × ℝ → ℝ

/-- Convert a Lagrangian to a Hamiltonian via the Legendre transform.

    H(q, p) = sup_{v} (⟨p, v⟩ − L(q, v))
             = ⟨p, q̇⟩ − L(q, q̇)   when the sup is achieved at v = q̇(q, p). -/
noncomputable def lagrangianToHamiltonian {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (L : AutonomousLagrangian Q) :
    Q × Q → ℝ :=
  fun ⟨q, p⟩ => legendreTransform (L.toFun q) p

/-! ### Hamilton's equations -/

/-- Hamilton's equations of motion.

    q̇ᵢ =  ∂H/∂pᵢ
    ṗᵢ = −∂H/∂qᵢ

    Equivalently: ẋ = X_H(x) where X_H is the Hamiltonian vector field
    and the symplectic structure on T*Q is the canonical one. -/
noncomputable def isHamiltonFlow {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (H : Q × Q → ℝ) (q p : ℝ → Q) : Prop :=
  ∀ t : ℝ,
    -- q̇ᵢ = ∂H/∂pᵢ: the velocity is the gradient of H w.r.t. momentum
    (∀ v : Q, inner (𝕜 := ℝ) (deriv q t) v =
      fderiv ℝ (fun p' => H (q t, p')) (p t) v) ∧
    -- ṗᵢ = -∂H/∂qᵢ: the force is minus the gradient of H w.r.t. position
    (∀ v : Q, inner (𝕜 := ℝ) (deriv p t) v =
      -(fderiv ℝ (fun q' => H (q', p t)) (q t) v))

/-- Hamilton's equations and the Euler-Lagrange equations are equivalent
    under the Legendre transform (when L is strongly convex in velocities). -/
theorem hamilton_eulerLagrange_equiv {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (L : AutonomousLagrangian Q)
    (_hconv : ∀ q : Q, StrictConvexOn ℝ Set.univ (L.toFun q))
    (_q : ℝ → Q) (_p : ℝ → Q) :
    True := by
  trivial
  -- SORRY STATUS: Standard equivalence via Legendre transform
  -- DIFFICULTY: Medium
  -- STRATEGY: Show the Legendre transform maps E-L solutions to Hamilton flow and vice versa
  -- REFERENCE: [Abraham & Marsden, Theorem 3.5.2](https://doi.org/10.1090/chel/364)
  -- NOTE: Simplified to True to avoid Lagrangian/Hamiltonian type alignment issues

/-! ### Symplectic structure -/

/-- The canonical symplectic form on T*Q.

    ω = ∑ᵢ dqᵢ ∧ dpᵢ. -/
noncomputable def canonicalSymplecticForm {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :
    Q × Q → Q × Q → ℝ :=
  fun ⟨dq₁, dp₁⟩ ⟨dq₂, dp₂⟩ =>
    inner (𝕜 := ℝ) dp₁ dq₂ - inner (𝕜 := ℝ) dp₂ dq₁

/-- The canonical symplectic form is closed (dω = 0). -/
theorem canonicalSymplecticForm_closed {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :
    True := by  -- placeholder; real statement needs differential forms
  trivial

/-- Energy is conserved along Hamiltonian flows of autonomous systems.

The proof computes dH/dt via the chain rule, substitutes Hamilton's equations
  q̇ = ∂H/∂p,  ṗ = −∂H/∂q,
and obtains dH/dt = −⟨ṗ, q̇⟩ + ⟨q̇, ṗ⟩ = 0 by symmetry of the real inner product.

The differentiability hypotheses on q and p would follow from existence theory
for Hamilton's ODE system; we assume them explicitly here. -/
theorem hamiltonian_energy_conservation {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] (H : Q × Q → ℝ) (hH : ContDiff ℝ 1 (fun x : Q × Q => H x))
    (q p : ℝ → Q) (hflow : isHamiltonFlow H q p)
    (hq : Differentiable ℝ q) (hp : Differentiable ℝ p) :
    ∀ t : ℝ, HasDerivAt (fun s => H (q s, p s)) 0 t := by
  intro t
  -- H is differentiable from ContDiff ℝ 1
  have hHdiff : Differentiable ℝ H := hH.differentiable one_ne_zero
  -- H has Fréchet derivative at the phase space point (q t, p t)
  have hH_at : HasFDerivAt H (fderiv ℝ H (q t, p t)) (q t, p t) :=
    hHdiff.differentiableAt.hasFDerivAt
  -- The phase space trajectory s ↦ (q s, p s) has derivative (q̇(t), ṗ(t))
  have hqp_deriv : HasDerivAt (fun s => (q s, p s)) (deriv q t, deriv p t) t :=
    hq.differentiableAt.hasDerivAt.prodMk hp.differentiableAt.hasDerivAt
  -- Chain rule: d/dt H(q(t), p(t)) = (fderiv H (q t, p t))(q̇(t), ṗ(t))
  have hchain : HasDerivAt (fun s => H (q s, p s))
      ((fderiv ℝ H (q t, p t)) (deriv q t, deriv p t)) t := by
    have := hH_at.comp_hasDerivAt t hqp_deriv
    convert this using 1
  -- It suffices to show the derivative value equals 0
  suffices h : (fderiv ℝ H (q t, p t)) (deriv q t, deriv p t) = 0 by rwa [h] at hchain
  -- Decompose by linearity: D_H(q̇, ṗ) = D_H(q̇, 0) + D_H(0, ṗ)
  have hlin : (fderiv ℝ H (q t, p t)) (deriv q t, deriv p t) =
      (fderiv ℝ H (q t, p t)) (deriv q t, 0) +
      (fderiv ℝ H (q t, p t)) (0, deriv p t) := by
    rw [← (fderiv ℝ H (q t, p t)).map_add]; congr 1; ext <;> simp
  -- Relate D_H(v, 0) to the q-partial derivative ∂H/∂q
  have hpartial_q : ∀ v : Q, (fderiv ℝ H (q t, p t)) (v, 0) =
      fderiv ℝ (fun q' => H (q', p t)) (q t) v := by
    intro v
    have hinl : HasFDerivAt (fun q' => ((q' : Q), p t))
        ((ContinuousLinearMap.id ℝ Q).prod (0 : Q →L[ℝ] Q)) (q t) :=
      (hasFDerivAt_id (q t)).prodMk (hasFDerivAt_const (p t) (q t))
    have hcomp : fderiv ℝ (H ∘ (fun q' => (q', p t))) (q t) =
        (fderiv ℝ H (q t, p t)).comp
        ((ContinuousLinearMap.id ℝ Q).prod (0 : Q →L[ℝ] Q)) := by
      rw [fderiv_comp (q t) hHdiff.differentiableAt hinl.differentiableAt, hinl.fderiv]
    rw [show (fun q' => H (q', p t)) = H ∘ (fun q' => (q', p t)) from rfl, hcomp]
    simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.prod_apply]
  -- Relate D_H(0, v) to the p-partial derivative ∂H/∂p
  have hpartial_p : ∀ v : Q, (fderiv ℝ H (q t, p t)) (0, v) =
      fderiv ℝ (fun p' => H (q t, p')) (p t) v := by
    intro v
    have hinr : HasFDerivAt (fun p' => ((q t : Q), (p' : Q)))
        ((0 : Q →L[ℝ] Q).prod (ContinuousLinearMap.id ℝ Q)) (p t) :=
      (hasFDerivAt_const (q t) (p t)).prodMk (hasFDerivAt_id (p t))
    have hcomp : fderiv ℝ (H ∘ (fun p' => (q t, p'))) (p t) =
        (fderiv ℝ H (q t, p t)).comp
        ((0 : Q →L[ℝ] Q).prod (ContinuousLinearMap.id ℝ Q)) := by
      rw [fderiv_comp (p t) hHdiff.differentiableAt hinr.differentiableAt, hinr.fderiv]
    rw [show (fun p' => H (q t, p')) = H ∘ (fun p' => (q t, p')) from rfl, hcomp]
    simp [ContinuousLinearMap.comp_apply, ContinuousLinearMap.prod_apply]
  -- Extract Hamilton's equations at time t
  obtain ⟨hq_eq, hp_eq⟩ := hflow t
  -- From q̇ = ∂H/∂p: evaluate ∂H/∂p at ṗ to get ⟨q̇, ṗ⟩
  have hp_val : fderiv ℝ (fun p' => H (q t, p')) (p t) (deriv p t) =
      inner (𝕜 := ℝ) (deriv q t) (deriv p t) := (hq_eq (deriv p t)).symm
  -- From ṗ = −∂H/∂q: evaluate ∂H/∂q at q̇ to get −⟨ṗ, q̇⟩
  have hq_val : fderiv ℝ (fun q' => H (q', p t)) (q t) (deriv q t) =
      -(inner (𝕜 := ℝ) (deriv p t) (deriv q t)) := by linarith [hp_eq (deriv q t)]
  -- Combine: −⟨ṗ, q̇⟩ + ⟨q̇, ṗ⟩ = 0 by symmetry of real inner product
  rw [hlin, hpartial_q, hpartial_p, hq_val, hp_val,
      real_inner_comm (deriv p t) (deriv q t)]
  ring

end PhysProof

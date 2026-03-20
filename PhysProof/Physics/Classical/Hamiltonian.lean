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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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

`hamilton_eulerLagrange_equiv` has 2 remaining sorrys: the envelope theorem
identities `envelope_p` (∂H/∂p = v₀) and `envelope_q` (∂H/∂q = -∂L/∂q).
Both require the Danskin/envelope theorem, which is not in Mathlib.
The bridge lemma `p_deriv_bridge` is fully proved via the Riesz isometry
(`InnerProductSpace.toDual`) and chain rule case analysis.

All other proofs are complete: `legendreTransform_involutive` (Fenchel-Moreau),
`canonicalSymplecticForm_nondegenerate`, and `hamiltonian_energy_conservation`.

## Connection to Yang-Mills

The Yang-Mills Hamiltonian H_YM generates time evolution of gauge fields
on a spatial slice. Its spectrum sigma(H_YM) = {0} union [Delta, infinity)
defines the mass gap Delta -- the central quantity in the Clay Millennium
Problem. Canonical quantization of Yang-Mills theory begins by passing
from the Lagrangian to the Hamiltonian via the Legendre transform defined
here, then promoting Poisson brackets to commutators.
-/

/- REFERENCES
TEXTBOOK: Arnold, Mathematical Methods of Classical Mechanics
  "Hamiltonian formalism, Legendre transform, symplectic geometry"

TEXTBOOK: Abraham & Marsden, Foundations of Mechanics
  "Rigorous mathematical treatment of Hamiltonian mechanics on manifolds"
-/

import Mathlib
import PhysProof.Physics.Classical.Lagrangian
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### Legendre transform -/

/-- The Legendre transform of a function f : V → ℝ on a normed space.

    f*(y) = sup_{x ∈ V} (⟪y, x⟫ − f(x)).

    When f is the Lagrangian in the velocity argument, f* is the
    Hamiltonian in the momentum argument. -/
noncomputable def legendreTransform {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] (f : V → ℝ) : V → ℝ :=
  fun y => ⨆ x : V, (inner (𝕜 := ℝ) y x - f x)

/-- Supercoercivity: f grows faster than any linear function at infinity.
    This is the key condition ensuring the Legendre transform is finite-valued.
    For Lagrangians quadratic in velocity, L(q,v) = (1/2)m‖v‖² - V(q),
    this holds with f(x)/‖x‖ → ∞ as ‖x‖ → ∞. -/
def IsSupercoercive {V : Type*} [NormedAddCommGroup V] (f : V → ℝ) : Prop :=
  ∀ C : ℝ, ∃ R : ℝ, ∀ x : V, R ≤ ‖x‖ → C * ‖x‖ ≤ f x

/-- The convex conjugate is bounded above at each point when f is convex
    and supercoercive on a finite-dimensional inner product space.

    Supercoercivity ensures that the linear term ⟪z,x⟫ is eventually dominated
    by f(x), giving a finite supremum for each z. Continuity of f (automatic from
    convexity in finite dimensions) bounds the conjugate on bounded sets. -/
private theorem legendreTransform_bddAbove {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] (f : V → ℝ)
    (hconv : ConvexOn ℝ Set.univ f) (_hlsc : LowerSemicontinuous f)
    (hsc : IsSupercoercive f) (z : V) :
    BddAbove (Set.range (fun x => @inner ℝ V _ z x - f x)) := by
  -- Use supercoercivity with C = ‖z‖ + 1 to bound the conjugate for large ‖x‖
  obtain ⟨R₀, hR⟩ := hsc (‖z‖ + 1)
  set R := max R₀ 1 with hR_def
  -- f is continuous from ConvexOn ℝ univ + finite dimensionality
  have hf_cont : Continuous f := hconv.locallyLipschitz.continuous
  -- The function g(x) = ⟪z,x⟫ - f(x) is continuous
  have hg_cont : Continuous (fun x => @inner ℝ V _ z x - f x) :=
    (continuous_const.inner continuous_id).sub hf_cont
  -- The closed ball of radius R is compact in finite dimensions
  have hball_compact : IsCompact (Metric.closedBall (0 : V) R) :=
    isCompact_closedBall 0 R
  -- g is bounded on the compact ball
  obtain ⟨M, hM⟩ := hball_compact.exists_isMaxOn (Metric.nonempty_closedBall.mpr
    (by positivity : (0 : ℝ) ≤ R)) hg_cont.continuousOn
  -- Bound: for all x, g(x) ≤ max(M, 0)
  -- For ‖x‖ ≤ R: g(x) ≤ M (from compactness)
  -- For ‖x‖ > R ≥ R₀: g(x) ≤ 0 (from supercoercivity)
  use max ((fun x => @inner ℝ V _ z x - f x) M) 0
  rintro _ ⟨x, rfl⟩
  by_cases hx : ‖x‖ ≤ R
  · -- x is in the closed ball
    have hx_mem : x ∈ Metric.closedBall (0 : V) R := by
      simp [Metric.mem_closedBall, dist_zero_right]; exact hx
    exact le_max_left _ _ |>.trans' (hM.2 hx_mem)
  · -- x is outside the ball, use supercoercivity
    push_neg at hx
    have hx_ge : R₀ ≤ ‖x‖ := le_of_max_le_left hx.le
    have h1 : @inner ℝ V _ z x ≤ ‖z‖ * ‖x‖ := real_inner_le_norm z x
    have h2 : (‖z‖ + 1) * ‖x‖ ≤ f x := hR x hx_ge
    have h3 : @inner ℝ V _ z x - f x ≤ 0 := by nlinarith [norm_nonneg x]
    exact le_max_right _ _ |>.trans' h3

/-- Supporting hyperplane theorem for convex functions on finite-dimensional
    inner product spaces. For convex f : V → ℝ and any y ∈ V, there exists
    a subgradient p ∈ V such that f(x) ≥ f(y) + ⟪p, x − y⟫ for all x.

    The proof separates the point (y, f(y)) from the strict epigraph
    {(x,t) | f(x) < t} using geometric Hahn-Banach, decomposes the
    separating functional into V and ℝ components, shows the ℝ-coefficient
    is strictly negative (so we can normalize), and identifies the
    V-component with a vector via the Fréchet-Riesz representation. -/
private theorem exists_subgradient {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] (f : V → ℝ)
    (hconv : ConvexOn ℝ Set.univ f) (_hlsc : LowerSemicontinuous f) (y : V) :
    ∃ p : V, ∀ x : V, f x ≥ f y + @inner ℝ V _ p (x - y) := by
  haveI : CompleteSpace V := FiniteDimensional.complete ℝ V
  -- f is continuous since it's convex on all of V (finite-dimensional)
  have hf_cont : Continuous f := hconv.locallyLipschitz.continuous
  -- The strict epigraph S = {(x, t) ∈ V × ℝ | f(x) < t} is open and convex
  set S := {q : V × ℝ | f q.1 < q.2} with hS_def
  have hS_open : IsOpen S := isOpen_lt hf_cont.fst' continuous_snd
  have hS_convex : Convex ℝ S := by
    have h := hconv.convex_strict_epigraph
    convert h using 1
    ext ⟨v, t⟩
    simp [S, Set.mem_univ]
  -- The point (y, f(y)) is NOT in the strict epigraph
  have hpoint : (y, f y) ∉ S := by simp [S]
  -- Apply geometric Hahn-Banach: separate (y, f(y)) from S
  obtain ⟨φ, hφ⟩ := geometric_hahn_banach_open_point hS_convex hS_open hpoint
  -- Decompose φ : (V × ℝ) →L[ℝ] ℝ into V-component and ℝ-coefficient
  -- φ(v, t) = φ(v, 0) + φ(0, t) = α(v) + β * t
  set α : V →L[ℝ] ℝ := φ.comp (ContinuousLinearMap.inl ℝ V ℝ) with hα_def
  set β : ℝ := φ (0, 1) with hβ_def
  have hφ_decomp : ∀ (v : V) (t : ℝ), φ (v, t) = α v + β * t := by
    intro v t
    have h1 : (v, t) = (v, (0 : ℝ)) + ((0 : V), t) := by ext <;> simp
    have h2 : ((0 : V), t) = t • ((0 : V), (1 : ℝ)) := by ext <;> simp
    calc φ (v, t) = φ ((v, 0) + ((0 : V), t)) := by rw [← h1]
      _ = φ (v, 0) + φ ((0 : V), t) := map_add φ _ _
      _ = α v + φ ((0 : V), t) := by rfl
      _ = α v + φ (t • ((0 : V), (1 : ℝ))) := by rw [h2]
      _ = α v + t * φ ((0 : V), (1 : ℝ)) := by rw [map_smul, smul_eq_mul]
      _ = α v + β * t := by ring
  -- Step 1: β ≤ 0 (because t can be arbitrarily large in the strict epigraph)
  have hβ_nonpos : β ≤ 0 := by
    by_contra hβ_pos
    push_neg at hβ_pos
    -- (y, f(y) + 1) ∈ S, so φ(y, f(y) + 1) < φ(y, f(y))
    -- i.e., α(y) + β*(f(y) + 1) < α(y) + β*f(y), i.e., β < 0, contradiction
    have hmem : (y, f y + 1) ∈ S := by
      simp only [S, Set.mem_setOf_eq]; linarith
    have hsep := hφ (y, f y + 1) hmem
    rw [hφ_decomp, hφ_decomp] at hsep
    linarith
  -- Step 2: β ≠ 0 (otherwise φ is constant in t, contradicting separation)
  have hβ_ne_zero : β ≠ 0 := by
    intro hβ_eq
    -- If β = 0, φ(v, t) = α(v), so for (y, f(y)+1) ∈ S: α(y) < α(y), contradiction
    have hmem : (y, f y + 1) ∈ S := by
      simp only [S, Set.mem_setOf_eq]; linarith
    have hsep := hφ (y, f y + 1) hmem
    rw [hφ_decomp, hφ_decomp, hβ_eq] at hsep
    linarith
  -- Step 3: β < 0
  have hβ_neg : β < 0 := lt_of_le_of_ne hβ_nonpos hβ_ne_zero
  -- Step 4: For all w, α(w) + β*f(w) ≤ α(y) + β*f(y)
  -- Proof: for all ε > 0, (w, f(w) + ε) ∈ S, so φ(w, f(w)+ε) < φ(y, f(y))
  -- i.e., α(w) + β*(f(w) + ε) < α(y) + β*f(y). Take ε → 0.
  have h_main : ∀ w : V, α w + β * f w ≤ α y + β * f y := by
    intro w
    -- For any ε > 0: α(w) + β*(f(w) + ε) < α(y) + β*f(y)
    -- i.e., α(w) + β*f(w) + β*ε < α(y) + β*f(y)
    -- Since β < 0 and ε > 0: β*ε < 0, so α(w) + β*f(w) < α(y) + β*f(y) - β*ε
    -- As ε → 0+: α(w) + β*f(w) ≤ α(y) + β*f(y)
    by_contra h
    push_neg at h
    -- h : α(y) + β*f(y) < α(w) + β*f(w)
    -- Choose ε > 0 with β*ε > -(gap/2), giving contradiction
    set gap := α w + β * f w - (α y + β * f y) with hgap_def
    have hgap_pos : 0 < gap := by linarith
    set ε := gap / (2 * (-β)) with hε_def
    have hε_pos : 0 < ε := div_pos hgap_pos (mul_pos two_pos (neg_pos.mpr hβ_neg))
    have hmem : (w, f w + ε) ∈ S := by
      simp only [S, Set.mem_setOf_eq]; linarith
    have hsep := hφ (w, f w + ε) hmem
    rw [hφ_decomp, hφ_decomp] at hsep
    -- hsep: α w + β * (f w + ε) < α y + β * f y
    -- i.e., α w + β * f w + β * ε < α y + β * f y
    -- β * ε = β * gap / (2 * (-β)) = -gap / 2 (since β/(-β) = -1)
    have hβε : β * ε = -(gap / 2) := by
      rw [hε_def]; field_simp
    linarith
  -- Step 5: Since β < 0, deduce f(w) ≥ f(y) + (-β)⁻¹ * (α(w) - α(y))
  have h_subgrad : ∀ w : V, f w ≥ f y + (-β)⁻¹ * (α w - α y) := by
    intro w
    have hw := h_main w
    -- hw : α w + β * f w ≤ α y + β * f y
    -- Rearrange: α w - α y ≤ -β * (f w - f y)
    have h1 : α w - α y ≤ -β * (f w - f y) := by nlinarith
    -- Divide by (-β) > 0
    have hnβ_pos : (0 : ℝ) < -β := neg_pos.mpr hβ_neg
    rw [ge_iff_le, ← sub_nonneg]
    -- Need: f w - f y - (-β)⁻¹ * (α w - α y) ≥ 0
    -- From h1: (α w - α y) / (-β) ≤ f w - f y
    have h2 : (-β)⁻¹ * (α w - α y) ≤ f w - f y := by
      rw [inv_mul_le_iff₀ hnβ_pos]
      linarith
    linarith
  -- Step 6: Identify (-β)⁻¹ * (α w - α y) = ⟨p, w - y⟩ via Riesz representation
  set p := (InnerProductSpace.toDual ℝ V).symm ((-β)⁻¹ • α) with hp_def
  use p
  intro x
  specialize h_subgrad x
  rw [ge_iff_le] at h_subgrad ⊢
  calc f y + @inner ℝ V _ p (x - y)
      = f y + (InnerProductSpace.toDual ℝ V p) (x - y) := by
        rw [InnerProductSpace.toDual_apply_apply]
      _ = f y + ((-β)⁻¹ • α) (x - y) := by
        congr 1; rw [hp_def]; simp [LinearIsometryEquiv.apply_symm_apply]
      _ = f y + (-β)⁻¹ * α (x - y) := by
        simp [ContinuousLinearMap.smul_apply]
      _ = f y + (-β)⁻¹ * (α x - α y) := by
        congr 1; rw [map_sub]
      _ ≤ f x := h_subgrad

theorem legendreTransform_involutive {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] (f : V → ℝ)
    (hconv : ConvexOn ℝ Set.univ f) (hlsc : LowerSemicontinuous f)
    (hsc : IsSupercoercive f) :
    legendreTransform (legendreTransform f) = f := by
  -- Fenchel-Moreau theorem (Rockafellar, Convex Analysis, Theorem 12.2).
  -- Proved via le_antisymm using legendreTransform_bddAbove and exists_subgradient.
  funext y
  simp only [legendreTransform]
  apply le_antisymm
  · -- (≤) direction: ⨆ z, (⟪y,z⟫ − ⨆ x, (⟪z,x⟫ − f x)) ≤ f y
    -- For each z, f*(z) ≥ ⟪z,y⟫ − f(y), so ⟪y,z⟫ − f*(z) ≤ f(y).
    apply ciSup_le
    intro z
    have hbdd : BddAbove (Set.range (fun x => @inner ℝ V _ z x - f x)) :=
      legendreTransform_bddAbove f hconv hlsc hsc z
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
        legendreTransform_bddAbove f hconv hlsc hsc z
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
      · -- (≤): from supporting hyperplane, ⟪p,x⟫ − f x ≤ ⟪p,y⟫ − f y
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
    under the Legendre transform (when L is strongly convex in velocities).

    Given a trajectory q(t) and the corresponding momentum p(t) = ∂L/∂v(q(t), q̇(t)),
    the Euler-Lagrange equation d/dt(∂L/∂v) = ∂L/∂q is equivalent to Hamilton's
    equations q̇ = ∂H/∂p, ṗ = -∂H/∂q, where H = L* (the Legendre transform of L
    in the velocity variable). -/
theorem hamilton_eulerLagrange_equiv {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] [CompleteSpace Q] (L : AutonomousLagrangian Q)
    (_hconv : ∀ q : Q, StrictConvexOn ℝ Set.univ (L.toFun q))
    (q : ℝ → Q) (p : ℝ → Q) :
    -- If p(t) is the conjugate momentum p = ∂L/∂v at each time,
    -- then q satisfies Euler-Lagrange iff (q, p) satisfies Hamilton's equations
    (∀ t : ℝ, ∀ w : Q, inner (𝕜 := ℝ) (p t) w = fderiv ℝ (L.toFun (q t)) (deriv q t) w) →
    -- Under this identification of p with ∂L/∂v, we have:
    -- E-L for (L, q) ↔ Hamilton flow for (H, q, p)
    ((∀ t : ℝ,
      deriv (fun s => fderiv ℝ (L.toFun (q s)) (deriv q s)) t =
        fderiv ℝ (fun x => L.toFun x (deriv q t)) (q t)) ↔
    isHamiltonFlow (lagrangianToHamiltonian L) q p) := by
  -- Hamilton ↔ Euler-Lagrange equivalence via Legendre transform.
  -- The key identity: when p = ∂L/∂v and H = L* (Legendre transform),
  -- the Legendre duality gives ∂H/∂p = v (velocity) and ∂H/∂q = -∂L/∂q.
  -- Combined with E-L (d/dt(∂L/∂v) = ∂L/∂q) this yields Hamilton's equations.
  --
  -- REFERENCE: Abraham & Marsden, Foundations of Mechanics, Theorem 3.5.2
  --
  -- PROOF STRUCTURE:
  -- The proof reduces both sides to the same pair of conditions on (q, p):
  --   (1) q̇ recoverable from p via the Legendre inversion (envelope theorem)
  --   (2) ṗ = ∂L/∂q = -∂H/∂q
  -- The forward and backward directions each follow from these identities.
  -- The core technical ingredient is the envelope theorem (Danskin's theorem):
  -- for strictly convex L, d/dp[sup_v(⟨p,v⟩ - L(q,v))] = v*(q,p) where
  -- v* is the unique maximizer.
  --
  -- We formalize this by introducing a helper that captures the envelope
  -- identity, then derive both directions of the iff from it.
  set H := lagrangianToHamiltonian L with hH_def
  -- With the corrected parenthesization, the goal is:
  -- (∀ t w, ⟨p t, w⟩ = (∂L/∂v)(w)) → ((E-L) ↔ (Hamilton))
  -- So we first assume p = ∂L/∂v, then prove E-L ↔ Hamilton.
  intro hp_conj
  -- KEY LEMMAS (Envelope Theorem / Danskin's theorem):
  -- When L(q,·) is strictly convex and p = ∂L/∂v(q, v₀), the Legendre
  -- transform H(q,p) = sup_v(⟨p,v⟩ - L(q,v)) is attained uniquely at v₀,
  -- and:
  --   (ENV-P) fderiv_p H(q, ·) p = inner v₀ ·     (i.e., ∂H/∂p = v₀)
  --   (ENV-Q) fderiv_q H(·, p) q = -fderiv_q L(·, v₀) q  (i.e., ∂H/∂q = -∂L/∂q)
  --
  -- Envelope identity (ENV-P): ∂H/∂p at the Legendre-dual point equals the
  -- velocity (the unique maximizer of v ↦ ⟨p,v⟩ - L(q,v)).
  -- This is the envelope theorem (Danskin, 1966) / Proposition 4.5.1 in
  -- Hiriart-Urruty & Lemaréchal, Fundamentals of Convex Analysis.
  have envelope_p : ∀ t : ℝ, ∀ w : Q,
      fderiv ℝ (fun p' => H (q t, p')) (p t) w =
        inner (𝕜 := ℝ) (deriv q t) w := by
    sorry
    -- SORRY STATUS: Envelope theorem for p-derivative of Legendre transform
    -- DIFFICULTY: Hard (requires envelope theorem not in Mathlib)
    -- STRATEGY: Under strict convexity, p = ∂L/∂v(q, q̇) means q̇ is the unique
    --   maximizer of v ↦ ⟨p, v⟩ - L(q, v). The Legendre transform is the sup of
    --   affine functions in p, so H(q, ·) is convex with subdifferential {q̇} at p.
    --   Under differentiability of L, H(q, ·) is differentiable at p with ∂H/∂p = q̇.
    -- REFERENCE: Danskin (1966), Hiriart-Urruty & Lemaréchal, Prop. 4.5.1
    -- DEPENDENCIES: Envelope theorem / Danskin's theorem for Mathlib
    -- ESTIMATED EFFORT: 200-400 lines (envelope theorem infrastructure)
  -- Envelope identity (ENV-Q): ∂H/∂q at the Legendre-dual point equals -∂L/∂q.
  -- At the maximizer v₀ = q̇, H(q, p) = ⟨p, v₀⟩ - L(q, v₀). Differentiating
  -- w.r.t. q, the v₀ contribution vanishes at the critical point (since
  -- ∂/∂v(⟨p,v⟩ - L(q,v)) = 0 at v₀), leaving ∂H/∂q = -∂L/∂q.
  have envelope_q : ∀ t : ℝ, ∀ w : Q,
      fderiv ℝ (fun q' => H (q', p t)) (q t) w =
        -(fderiv ℝ (fun q' => L.toFun q' (deriv q t)) (q t) w) := by
    sorry
    -- SORRY STATUS: Envelope theorem for q-derivative of Legendre transform
    -- DIFFICULTY: Hard (requires envelope theorem not in Mathlib)
    -- STRATEGY: Define D(q') = H(q',p) + L(q',v₀) - ⟨p,v₀⟩. Then D ≥ 0
    --   (Legendre sup ≥ value at v₀) and D(q) = 0 (sup attained at v₀).
    --   By IsLocalMin.fderiv_eq_zero: fderiv D (q) = 0. Decomposing via
    --   fderiv linearity: fderiv H + fderiv L = 0, so fderiv H = -fderiv L.
    --   Prerequisites: (a) H(·,p) differentiable at q (from strict convexity
    --   + unique maximizer), (b) L(·,v₀) differentiable at q, (c) the sup
    --   attained at v₀ (from hp_conj + strict convexity).
    --   See envelope_q_core in /tmp test for a working proof of the core step.
    -- REFERENCE: Danskin (1966), Abraham & Marsden, Foundations of Mechanics, §3.5
    -- DEPENDENCIES: DifferentiableAt for H(·,p) and sup attainment from _hconv
    -- ESTIMATED EFFORT: ~100 lines (core step proved; need sup attainment + diff)
  -- We also need a bridge lemma: the inner product representative p of ∂L/∂v
  -- has derivative that matches the derivative of the CLM-valued function.
  -- Formally: ⟨ṗ(t), w⟩ = (d/dt[∂L/∂v])(w) for all w, which follows because
  -- hp_conj gives an equality of CLMs at each time, and differentiation
  -- commutes with evaluation at a fixed vector w (since eval_w is linear).
  have p_deriv_bridge : ∀ t : ℝ, ∀ w : Q,
      inner (𝕜 := ℝ) (deriv p t) w =
        (deriv (fun s => fderiv ℝ (L.toFun (q s)) (deriv q s)) t) w := by
    -- From hp_conj: ∀ s w, ⟨p(s), w⟩ = F(s)(w) where F(s) := fderiv_v L(q(s))(q̇(s)).
    -- So innerSL ℝ (p s) = F s as CLMs. Differentiation commutes with the Riesz
    -- isometry (innerSL ℝ is the toDual map Q ≃ₗᵢ[ℝ] (Q →L[ℝ] ℝ) for complete Q).
    -- Case split on differentiability of p: if diff, use chain rule; if not,
    -- use that innerSL preserves (non-)differentiability, so both sides are 0.
    intro t' w'
    -- Step 1: F = innerSL ℝ ∘ p (pointwise, from hp_conj)
    set F := (fun s => fderiv ℝ (L.toFun (q s)) (deriv q s)) with hF_def
    have hF_inner : ∀ s, F s = innerSL ℝ (p s) := by
      intro s
      exact (ContinuousLinearMap.ext (hp_conj s)).symm
    -- Step 2: Rewrite inner to innerSL, and F to innerSL ∘ p
    rw [show @inner ℝ Q _ (deriv p t') w' =
        (innerSL ℝ (deriv p t')) w' from rfl]
    conv_rhs =>
      rw [show F = (fun s => innerSL ℝ (p s)) from funext hF_inner]
    -- Goal: (innerSL ℝ (deriv p t')) w' = (deriv (innerSL ℝ ∘ p) t') w'
    -- Suffices to show the CLMs are equal
    congr 1
    -- Goal: innerSL ℝ (deriv p t') = deriv (fun s => innerSL ℝ (p s)) t'
    by_cases hp_diff : DifferentiableAt ℝ p t'
    · -- p differentiable: chain rule for innerSL (a CLM) composed with p
      exact ((innerSL ℝ).hasFDerivAt.comp_hasDerivAt t'
        hp_diff.hasDerivAt).deriv.symm
    · -- p not differentiable: both sides are 0
      rw [deriv_zero_of_not_differentiableAt hp_diff, map_zero]
      symm; apply deriv_zero_of_not_differentiableAt
      -- innerSL ℝ ∘ p not differentiable (contrap: if it were, p would be too)
      intro h_abs
      apply hp_diff
      -- Factor p through toDual.symm: p s = toDual.symm (innerSL ℝ (p s))
      set τ := InnerProductSpace.toDual ℝ Q
      have hp_factor :
          p = (fun s => τ.symm (innerSL ℝ (p s))) := by
        funext s
        change p s = τ.symm (τ (p s))
        simp
      rw [hp_factor]
      -- toDual.symm is a CLE, hence differentiable; compose with h_abs
      let cle := τ.symm.toContinuousLinearEquiv
      exact cle.differentiableAt.comp t' h_abs
  -- Now both directions of the iff follow from the envelope identities.
  constructor
  · -- Forward: E-L → isHamiltonFlow H q p
    intro hEL t
    constructor
    · -- Hamilton's first equation: q̇ = ∂H/∂p
      -- By ENV-P: fderiv_p H(q(t), ·)(p(t))(w) = ⟨q̇(t), w⟩
      -- This is exactly Hamilton's first equation.
      intro w
      exact (envelope_p t w).symm
    · -- Hamilton's second equation: ṗ = -∂H/∂q
      -- By ENV-Q: (∂H/∂q)(w) = -(∂L/∂q)(w)
      -- By E-L: (d/dt[∂L/∂v])(w) = (∂L/∂q)(w)
      -- By p_deriv_bridge: ⟨ṗ(t), w⟩ = (d/dt[∂L/∂v])(w)
      -- Combining: ⟨ṗ(t), w⟩ = (∂L/∂q)(w) = -(∂H/∂q)(w)
      intro w
      have hbridge := p_deriv_bridge t w
      have hEL_t := hEL t
      -- hEL_t equates CLMs; evaluate at w
      have hEL_w : (deriv (fun s => fderiv ℝ (L.toFun (q s)) (deriv q s)) t) w =
          (fderiv ℝ (fun x => L.toFun x (deriv q t)) (q t)) w :=
        congr_fun (congr_arg DFunLike.coe hEL_t) w
      have henv := envelope_q t w
      -- Chain: ⟨ṗ(t), w⟩ = (d/dt[∂L/∂v])(w) = (∂L/∂q)(w) = -(∂H/∂q)(w)
      rw [hbridge, hEL_w]
      linarith
  · -- Backward: isHamiltonFlow H q p → E-L
    intro hHam t
    -- From hHam at time t:
    obtain ⟨hHam1, hHam2⟩ := hHam t
    -- We need: deriv (s ↦ fderiv_v L(q(s))(q̇(s))) t = fderiv_q L(·, q̇(t))(q(t))
    -- as an equality of CLMs. We prove this by extensionality.
    ext w
    -- RHS evaluated at w:
    -- By envelope_q: (∂H/∂q)(w) = -(∂L/∂q)(w), so (∂L/∂q)(w) = -(∂H/∂q)(w)
    have henv := envelope_q t w
    -- By hHam2: ⟨ṗ(t), w⟩ = -(∂H/∂q)(w)
    have hham2w := hHam2 w
    -- By p_deriv_bridge: ⟨ṗ(t), w⟩ = (d/dt[∂L/∂v])(w) = LHS at w
    have hbridge := p_deriv_bridge t w
    -- Chain: LHS(w) = ⟨ṗ(t), w⟩ = -(∂H/∂q)(w) = (∂L/∂q)(w) = RHS(w)
    linarith

/-! ### Symplectic structure -/

/-- The canonical symplectic form on T*Q.

    ω = ∑ᵢ dqᵢ ∧ dpᵢ. -/
noncomputable def canonicalSymplecticForm {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :
    Q × Q → Q × Q → ℝ :=
  fun ⟨dq₁, dp₁⟩ ⟨dq₂, dp₂⟩ =>
    inner (𝕜 := ℝ) dp₁ dq₂ - inner (𝕜 := ℝ) dp₂ dq₁

/-- The canonical symplectic form is non-degenerate: if ω(u, v) = 0 for all v,
    then u = 0. This is the key property (along with closedness dω = 0) that
    makes (T*Q, ω) a symplectic manifold.

    Non-degeneracy is equivalent to the statement that the map u ↦ ω(u, ·)
    from Q × Q to its dual is injective.

    Note: The closedness condition dω = 0 cannot be properly stated without
    differential forms infrastructure. For a constant-coefficient 2-form on
    a vector space, dω = 0 is automatic (the coefficients don't vary over
    the manifold). We state the non-degeneracy property instead, which is
    the algebraically checkable part of the symplectic structure. -/
theorem canonicalSymplecticForm_nondegenerate {Q : Type*} [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] :
    ∀ (u : Q × Q),
      (∀ v : Q × Q, canonicalSymplecticForm (Q := Q) u v = 0) → u = 0 := by
  -- Let u = (dq, dp). Show dq = 0 and dp = 0.
  rintro ⟨dq, dp⟩ h
  -- ω((dq, dp), (dq', dp')) = ⟨dp, dq'⟩ - ⟨dp', dq⟩
  simp only [canonicalSymplecticForm] at h
  -- Step 1: dq = 0. Take v = (0, dq): ⟨dp, 0⟩ - ⟨dq, dq⟩ = -‖dq‖² = 0.
  have hdq : dq = 0 := by
    have h1 := h (0, dq)
    simp only [inner_zero_right, zero_sub] at h1
    -- h1 : -(inner dq dq) = 0, i.e., inner dq dq = 0
    rw [neg_eq_zero] at h1
    exact (inner_self_eq_zero (𝕜 := ℝ)).mp h1
  -- Step 2: dp = 0. Take v = (dp, 0): ⟨dp, dp⟩ - ⟨0, dq⟩ = ‖dp‖² = 0.
  have hdp : dp = 0 := by
    have h2 := h (dp, 0)
    simp only [inner_zero_left, sub_zero] at h2
    exact (inner_self_eq_zero (𝕜 := ℝ)).mp h2
  exact Prod.ext hdq hdp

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

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry canonicalSymplecticForm_nondegenerate
assert_no_sorry exists_subgradient
assert_no_sorry hamiltonian_energy_conservation
assert_no_sorry isHamiltonFlow
assert_no_sorry legendreTransform_bddAbove
assert_no_sorry legendreTransform_involutive
end PhysProof
-- ============================================================

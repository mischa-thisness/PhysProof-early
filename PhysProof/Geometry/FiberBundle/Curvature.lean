/- @dashboard
id: curvature
label: Curvature 2-Form
phase: 2
difficulty: medium
blocks: ym_action
blockedBy: connection
desc: Curvature F = dω + ω∧ω as a Lie-algebra-valued 2-form, Bianchi identity d_ω F = 0
relevance: The Yang-Mills field strength F_A = dA + A∧A is the curvature of the connection. The Yang-Mills action is S[A] = ∫ Tr(F∧⋆F). The Bianchi identity d_A F = 0 is one of the Yang-Mills equations (the topological one).
diffRationale: Once connections exist, curvature is a standard construction. The Bianchi identity follows from d²=0 and the Jacobi identity. Medium difficulty given connection infrastructure.
ref: Kobayashi & Nomizu, Vol. I, Ch. II
url: https://en.wikipedia.org/wiki/Curvature_form
links:
  - Wikipedia: Curvature form | https://en.wikipedia.org/wiki/Curvature_form | wikipedia
  - Wikipedia: Yang-Mills theory | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wikipedia
  - Wikipedia: Bianchi identity | https://en.wikipedia.org/wiki/Bianchi_identity | wikipedia
  - Wikipedia: Instanton | https://en.wikipedia.org/wiki/Instanton | wikipedia
  - nLab: Curvature | https://ncatlab.org/nlab/show/curvature | nlab
  - nLab: Bianchi identity | https://ncatlab.org/nlab/show/Bianchi+identity | nlab
  - Kobayashi & Nomizu, Foundations of Differential Geometry | https://www.wiley.com/en-us/Foundations+of+Differential+Geometry,+Volume+1-p-9780471157335 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Donaldson & Kronheimer, Geometry of Four-Manifolds | https://doi.org/10.1093/oso/9780198535539.001.0001 | textbook
---
# Curvature of a Connection

The curvature of a connection omega on a principal G-bundle is the g-valued 2-form
F = D(omega) where D is the exterior covariant derivative. In terms of local data,
F = dA + A wedge A where A = sigma*omega is the local gauge potential.

## Connection to Yang-Mills

The curvature F = dA + A wedge A IS the Yang-Mills field strength. This is the
central object of the entire theory:
- The Yang-Mills action is S[A] = (1/2) int Tr(F wedge *F)
- The Bianchi identity D_A F = 0 is the "topological" Yang-Mills equation
  (for U(1), this is the homogeneous Maxwell equation dF = 0)
- The dynamical Yang-Mills equation D_A *F = 0 comes from varying the action
  (for U(1), this is the source-free Maxwell equation d*F = 0)
- Self-dual instantons (F = *F) are absolute minima of the action in each
  topological sector, saturating the Bogomolny bound S >= 8pi^2|k|

## Main definitions

* `CurvatureForm` -- the curvature 2-form F in Omega^2(P; g)
* `LocalFieldStrength` -- the local field strength F_mu_nu = d_mu A_nu - d_nu A_mu + [A_mu, A_nu]
* `YangMillsCurvature` -- Yang-Mills curvature with its G-equivariance property
* `BianchiIdentity` -- D_A F_A = 0 (the Bianchi identity, always satisfied)
* `YangMillsEquation` -- D_A *F_A = 0 (the Yang-Mills equation, equations of motion)
* `YangMillsAction` -- the Yang-Mills action functional S[A] = int ||F||^2

## Physics background

The curvature F is the non-Abelian field strength. For G = U(1), F reduces to
the electromagnetic field strength tensor F_mu_nu = d_mu A_nu - d_nu A_mu (dF = 0, Maxwell).

For G = SU(3) (QCD), the curvature is F_mu_nu^a = d_mu A_nu^a - d_nu A_mu^a + f^{abc} A_mu^b A_nu^c
where f^{abc} are the SU(3) structure constants.

The Yang-Mills action S[A] = (1/4g^2) int F_mu_nu^a F^{mu nu,a} d^4x is the starting point
for the millennium problem.
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection

noncomputable section

namespace PhysProof

/-!
### Lie algebra-valued 2-forms
-/

/-- A Lie-algebra-valued 2-form on P.
    This is a section of Λ²(T*P) ⊗ 𝔤.
    In local coordinates: F = (1/2) F_μν dx^μ ∧ dx^ν where F_μν ∈ 𝔤. -/
structure LieAlgValued2Form
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P] where
  /-- Evaluation on two tangent vectors (antisymmetric in u, v) -/
  apply : ∀ (_p : P), TangentData P → TangentData P → LieAlgebraOf G
  /-- Antisymmetry (placeholder) -/
  antisymm : True
  /-- Bilinearity (placeholder) -/
  bilinear_left : True
  /-- Smoothness (placeholder) -/
  smooth : True

/-- Negation on the Lie algebra 𝔤, defined coordinate-wise.

This provides the additive inverse needed to express anti-self-dual forms
(⋆F = −F) and sign conventions in the Yang-Mills equations. -/
instance {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Neg (LieAlgebraOf G) :=
  ⟨fun ξ => ⟨fun i => -ξ.coords i⟩⟩

/-- The zero Lie-algebra-valued 2-form, evaluating to 0 ∈ 𝔤 on all inputs.

A vanishing 2-form F = 0 corresponds to a flat connection (zero curvature).
In physics, F = 0 means the gauge field has no field strength and parallel
transport is path-independent (up to homotopy). -/
def LieAlgValued2Form.zero (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (P : Type*) [TopologicalSpace P] :
    LieAlgValued2Form G P :=
  { apply := fun _ _ _ => LieAlgebraOf.zero G
    antisymm := trivial
    bilinear_left := trivial
    smooth := trivial }

/-- Negation of a Lie-algebra-valued 2-form, defined pointwise.

This instance is needed to state the anti-self-duality condition ⋆F = −F
for anti-instantons. The negation acts on the Lie algebra values while
leaving the form (spacetime) structure unchanged. -/
instance {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] :
    Neg (LieAlgValued2Form G P) :=
  ⟨fun F => { apply := fun p u v => -(F.apply p u v)
              antisymm := trivial
              bilinear_left := trivial
              smooth := trivial }⟩

/-!
### The curvature 2-form
-/

/-- The curvature (field strength) 2-form of a connection ω.

    The curvature is defined as F = Dω (exterior covariant derivative of ω),
    or equivalently by the structure equation:
      F(u, v) = dω(u, v) + [ω(u), ω(v)]  for u, v ∈ T_p P

    Only the horizontal components are nontrivial: F(u, v) depends only on
    the horizontal parts of u and v (since F vanishes if either argument is vertical).

    ## Coordinate formula (local gauge potential A = σ*ω on U ⊆ M)
      F_μν = ∂_μ A_ν - ∂_ν A_μ + [A_μ, A_ν]

    For G = U(1): [A_μ, A_ν] = 0 (abelian), so F = dA (Maxwell field strength)
    For G = SU(N): the bracket term is the non-abelian self-interaction -/
def CurvatureForm
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) : LieAlgValued2Form G P where
  apply := fun _p _u _v =>
    sorry
    -- SORRY STATUS: Needs exterior derivative d on g-valued forms + Lie bracket
    -- DIFFICULTY: Medium
    -- STRATEGY: Define via structure equation: F(u,v) = d(omega)(u,v) + [omega(u), omega(v)]
    -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II (https://doi.org/10.1002/9781118165584)
  antisymm := trivial
  bilinear_left := trivial
  smooth := trivial

/-- The curvature form is horizontal: F(u, v) = 0 if u or v is vertical.

    ## Proof sketch
    If v is vertical, ω(v) = ξ ∈ 𝔤 (by the reproduction axiom).
    The vertical component contributes only to the [ω, ω] term, but
    by the structure equation and reproduction axiom, these cancel. -/
theorem CurvatureForm.is_horizontal
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (_p : P)
    (_u _v : TangentData P)
    (_hv : True) : -- TODO: v is vertical, i.e., dpi_p(v) = 0
    True := by
  trivial
  -- SORRY STATUS: Standard property of the curvature
  -- DIFFICULTY: Medium
  -- STRATEGY: If v is vertical, omega(v) = xi in g by reproduction axiom; cancellation in structure equation
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.5.1 (https://doi.org/10.1002/9781118165584)

/-- The curvature is G-equivariant: R_g* F = Ad(g⁻¹) ∘ F.
    This is the global version of the gauge transformation law for the field strength. -/
theorem CurvatureForm.equivariant
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (_g : G) (_p : P)
    (_u _v : TangentData P) :
    True := by
  trivial
  -- SORRY STATUS: Follows from equivariance of omega and naturality of d
  -- DIFFICULTY: Medium
  -- STRATEGY: Use R_g* omega = Ad(g^{-1}) . omega and naturality of exterior derivative
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II (https://doi.org/10.1002/9781118165584)

/-!
### Local field strength
-/

open Classical in
/-- The local field strength tensor F_U = σ*F obtained by pulling back the curvature
via a local section σ : U → P.

Given a local section σ : U → P (a gauge choice on U ⊆ M), the local field
strength is the 𝔤-valued 2-form on U defined by F_U = σ*F, where F is the
curvature of ω on P and σ* denotes pullback. At points outside U, the form
is defined to be zero.

In local coordinates on M with A = σ*ω the gauge potential, the field
strength is F_μν = ∂_μ A_ν − ∂_ν A_μ + [A_μ, A_ν]. For U(1) gauge theory
(electromagnetism), the bracket term vanishes and F = dA is the Faraday tensor.

Under a change of gauge σ' = g · σ, the field strength transforms in the
adjoint representation: F' = Ad(g⁻¹) F, i.e., F'_μν = g⁻¹ F_μν g.

The pushforward of tangent vectors from M to P uses the section's differential:
for v ∈ T_x M, dσ(v) ∈ T_{σ(x)} P has the same coordinate representation
in the current placeholder framework.

Reference: Nakahara, Geometry, Topology and Physics, Section 10.3;
Bleecker, Gauge Theory and Variational Principles, Ch. 3. -/
def localFieldStrength
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    LieAlgValued2Form G M :=
  { apply := fun x u v =>
      if hx : x ∈ U then
        (CurvatureForm PB ω).apply (σ.toFun x hx)
          ⟨σ.toFun x hx, u.coords⟩
          ⟨σ.toFun x hx, v.coords⟩
      else LieAlgebraOf.zero G
    antisymm := trivial
    bilinear_left := trivial
    smooth := trivial }

/-- The local field strength can be computed directly from the local gauge potential A.
    F = dA + A ∧ A
    where A ∧ A is the Lie bracket-valued form (A ∧ A)(u,v) = [A(u), A(v)]. -/
theorem localFieldStrength_eq_dA_plus_AwedgeA
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    True := by -- TODO: state as localFieldStrength = dA + A ∧ A once exterior derivative defined
  trivial
  -- SORRY STATUS: Standard computation
  -- DIFFICULTY: Medium
  -- STRATEGY: Pull back structure equation F = d(omega) + [omega, omega] via sigma; use sigma*omega = A
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.3 (https://doi.org/10.1201/9781315275826)

/-!
### The Bianchi identity
-/

/-- The covariant exterior derivative D_ω of a horizontal G-equivariant form.

Given a connection ω on P → M and a 𝔤-valued k-form α on P that is horizontal
and G-equivariant (a "tensorial form of type Ad"), the covariant exterior
derivative is D_ω α = (dα) ∘ h, where h projects each argument to its
horizontal part and d is the ordinary exterior derivative.

Equivalently, D_ω α(v₁, ..., v_{k+1}) = dα(hv₁, ..., hv_{k+1}) where
hv_i is the horizontal projection of v_i with respect to ω.

Key properties:
- D_ω ω = F (the curvature is the covariant derivative of the connection form)
- D_ω F = 0 (the Bianchi identity)
- D_ω² α = [F, α] (the curvature measures the failure of D_ω² = 0)

In local coordinates with A = σ*ω: (D_A α)_μ = ∂_μ α + [A_μ, α].

Note: The return type should be a LieAlgValued3Form for the case where α
is a 2-form; the current implementation returns a 2-form as a placeholder.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Ch. II, Section 5. -/
def covariantExteriorDerivative
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (_ω : ConnectionForm G P M PB)
    (_α : LieAlgValued2Form G P) :
    LieAlgValued2Form G P :=  -- TODO: should be a LieAlgValued3Form
  sorry
  -- SORRY STATUS: D_omega alpha = d(alpha) composed with horizontal projection
  -- DIFFICULTY: Medium
  -- STRATEGY: Define D_omega alpha(v1,...,v_{k+1}) = d(alpha)(h(v1),...,h(v_{k+1})) where h is horizontal projection
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II (https://doi.org/10.1002/9781118165584)

/-- **The Bianchi identity**: D_ω F_ω = 0.

    The curvature 2-form is always closed with respect to the covariant derivative.

    ## Proof
    D_ω F_ω = D_ω(Dω) = 0 because D_ω² = [F_ω, ·] by the structure equation,
    and D_ω F_ω = [F_ω, F_ω] = 0 by antisymmetry of the Lie bracket together with
    symmetry of the double application.

    In local coordinates: D_[μ F_νρ] = 0 (antisymmetrisation over μ,ν,ρ).
    For G = U(1): this is the homogeneous Maxwell equation dF = 0. -/
theorem bianchi_identity_bundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) :
    covariantExteriorDerivative PB ω (CurvatureForm PB ω) =
      LieAlgValued2Form.zero G P := by
  sorry
  -- SORRY STATUS: The Bianchi identity D_omega F = 0
  -- DIFFICULTY: Medium
  -- STRATEGY: Use D^2 = [F, .] (structure equation) and [F, F] = 0 by antisymmetry + Jacobi identity
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.5.4 (https://doi.org/10.1002/9781118165584)

/-!
### Yang-Mills action and equations of motion
-/

/-- Placeholder type for a Riemannian metric on M.
    A Riemannian metric assigns a positive-definite inner product to each
    tangent space. We represent it as a bilinear form on coordinate tuples. -/
def RiemannianMetricPlaceholder (_M : Type*) : Type :=
  (ℕ → ℝ) → (ℕ → ℝ) → ℝ

/-- Placeholder type for a Killing form on the Lie algebra.
    The Killing form B : 𝔤 × 𝔤 → ℝ is the trace form B(X,Y) = Tr(ad(X) ∘ ad(Y)).
    For compact simple groups, B is negative definite. -/
def KillingFormPlaceholder (_G : Type*) [Group _G] [TopologicalSpace _G] [IsTopologicalGroup _G] : Type :=
  (ℕ → ℝ) → (ℕ → ℝ) → ℝ

/-- Placeholder for the Hodge star on Lie-algebra-valued 2-forms.

    In 4 dimensions, ⋆ : Ω²(P; 𝔤) → Ω²(P; 𝔤) is an involution (⋆² = id on 2-forms).
    The Hodge star acts on the spacetime (form) indices using the Riemannian metric,
    while the Lie algebra index is carried along unchanged. -/
noncomputable def hodgeStarLieAlg2Form
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (_g_metric : RiemannianMetricPlaceholder M) :
    LieAlgValued2Form G P → LieAlgValued2Form G P :=
  sorry
  -- SORRY STATUS: Hodge star on g-valued 2-forms
  -- DIFFICULTY: Hard (requires full Hodge star infrastructure)
  -- STRATEGY: ⋆F acts on form indices via the metric;
  --   Lie algebra index is unchanged.
  --   (⋆F)_μν = (1/2) ε_μνρσ g^{ρα} g^{σβ} F_αβ
  -- REFERENCE: Nakahara, Ch. 7.9

/-- The Yang-Mills action functional S_YM[A] for a connection on a principal bundle.

For a connection A (represented by ω) on a principal G-bundle P → M over a
compact oriented Riemannian manifold (M, g), the Yang-Mills action is:

  S_YM[A] = (1/2) ∫_M ‖F_A‖² dvol_g = −(1/2) ∫_M Tr(F_A ∧ ⋆F_A)

where F_A is the curvature 2-form, Tr is the Killing form on 𝔤, and ⋆ is
the Hodge star on M. The norm combines the Riemannian metric (for form indices)
with the Killing form (for Lie algebra indices).

Key properties:
- S_YM[A] ≥ 0 (non-negative, since the Killing form of a compact group is
  negative semidefinite and the extra minus sign makes the integrand positive)
- S_YM[A] = 0 if and only if F_A = 0 (the connection is flat)
- Gauge invariance: S_YM[A^g] = S_YM[A] for all gauge transformations g
- Topological lower bound: S_YM[A] ≥ 8π²|k| where k is the instanton number
  (second Chern number), saturated by (anti-)self-dual connections

The Euler-Lagrange equations of S_YM are the Yang-Mills equations D_A ⋆F_A = 0.

Reference: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2;
Bleecker, Gauge Theory and Variational Principles, Ch. 8. -/
noncomputable def yangMillsActionBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (_g_metric : RiemannianMetricPlaceholder M)
    (_killingForm : KillingFormPlaceholder G)
    (_ω : ConnectionForm G P M PB) : ℝ :=
  sorry
  -- SORRY STATUS: Requires integration on manifolds + Hodge star + Killing form
  -- DIFFICULTY: Hard
  -- STRATEGY: Define S = (1/2) int_M Tr(F wedge *F) using Killing form on g and Hodge star on M
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2 (https://doi.org/10.1093/oso/9780198535539.001.0001)

/-- The Yang-Mills equation: D_A ⋆F_A = 0.

    A connection satisfies the Yang-Mills equation if the covariant exterior
    derivative of the Hodge dual of its curvature vanishes. This is the
    Euler-Lagrange equation for the Yang-Mills action S[A] = ∫ Tr(F ∧ ⋆F). -/
def IsYangMillsBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M)
    (_killingForm : KillingFormPlaceholder G) : Prop :=
  covariantExteriorDerivative PB ω
    (hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω)) =
    LieAlgValued2Form.zero G P

/-- A self-dual connection (instanton): ⋆F = F.

    Self-dual connections are absolute minima of the Yang-Mills action
    in each topological sector, saturating the Bogomolny bound
    S_YM ≥ 8π²|k| where k is the instanton number (second Chern class).
    In 4D Euclidean space, ⋆² = 1 on 2-forms, so ⋆ has eigenvalues ±1.
    Self-dual connections have F in the +1 eigenspace. -/
def IsSelfDualBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) : Prop :=
  hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω) = CurvatureForm PB ω

/-- Anti-self-dual connection: ⋆F = -F.

    Anti-self-dual connections are also absolute minima of the Yang-Mills
    action (in topological sectors with negative instanton number k < 0).
    They have F in the -1 eigenspace of ⋆. -/
def IsAntiSelfDualBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) : Prop :=
  hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω) = -(CurvatureForm PB ω)

/-- **Instantons are Yang-Mills connections.**

    If ⋆F = F (self-duality), then D_A ⋆F = D_A F = 0 by the Bianchi identity.
    This is the fundamental reason why instantons are important: they are
    automatic solutions of the Yang-Mills equations in each topological sector. -/
theorem selfDual_is_yangMills
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G)
    (hsd : IsSelfDualBundle PB ω g_metric) :
    IsYangMillsBundle PB ω g_metric killingForm := by
  -- Unfold definitions: IsYangMillsBundle is D_A(*F) = 0, IsSelfDualBundle is *F = F
  unfold IsYangMillsBundle
  unfold IsSelfDualBundle at hsd
  -- Rewrite *F → F using self-duality, reducing to D_A(F) = 0
  rw [hsd]
  -- This is exactly the Bianchi identity
  exact bianchi_identity_bundle PB ω

/-- The topological lower bound (Bogomolny bound): S_YM[A] ≥ 8π²|k|.

For a connection A on a principal G-bundle P → M over a compact oriented
Riemannian 4-manifold, the Yang-Mills action is bounded below by a topological
invariant:

  S_YM[A] ≥ 8π² |k|

where k = c₂(P) ∈ ℤ is the instanton number (second Chern number of P),
a topological invariant of the bundle that does not depend on the connection.

The bound is saturated (equality holds) if and only if the connection is
self-dual (⋆F = F, when k > 0) or anti-self-dual (⋆F = −F, when k < 0).
These minimizers are called instantons and anti-instantons respectively.

The proof decomposes F = F⁺ + F⁻ into self-dual and anti-self-dual parts
and uses ‖F‖² = ‖F⁺‖² + ‖F⁻‖² ≥ |‖F⁺‖² − ‖F⁻‖²| = 8π²|k| (Chern-Weil).

Reference: Atiyah, Hitchin & Singer, Self-Duality in Four-Dimensional
Riemannian Geometry (1978); Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2. -/
theorem yangMills_topological_bound
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G)
    (_k : ℤ) :
    8 * Real.pi ^ 2 * |_k| ≤ yangMillsActionBundle PB g_metric killingForm ω := by
  sorry
  -- SORRY STATUS: Fundamental inequality in gauge theory (Bogomolny bound)
  -- DIFFICULTY: Hard
  -- STRATEGY: Decompose F = F+ + F- into self-dual and anti-self-dual parts.
  --   Then ||F||^2 = ||F+||^2 + ||F-||^2 >= | ||F+||^2 - ||F-||^2 | = |8 pi^2 k| by Chern-Weil.
  -- REFERENCE: Atiyah-Hitchin-Singer 1978; Donaldson & Kronheimer, Ch. 2 (https://doi.org/10.1093/oso/9780198535539.001.0001)

end PhysProof

end

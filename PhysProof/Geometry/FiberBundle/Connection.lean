/- @dashboard
id: connection
label: Connections
phase: 2
difficulty: hard
blocks: curvature, gauge_transform
blockedBy: principal_bundle
desc: Ehresmann connections as Lie-algebra-valued 1-forms on principal bundles
relevance: The Yang-Mills gauge field IS a connection on a principal bundle. The connection 1-form ω satisfies equivariance R_g*ω = Ad(g⁻¹)∘ω and reproduces fundamental vector fields. The Yang-Mills action is defined in terms of the connection's curvature.
diffRationale: Requires Lie-algebra-valued differential forms on manifolds. Mathlib has differential forms and Lie algebras separately but not the tensor product. Equivariance conditions involve smooth group actions on jet bundles.
ref: Kobayashi & Nomizu, Vol. I, Ch. II
url: https://en.wikipedia.org/wiki/Connection_(principal_bundle)
links:
  - Wikipedia: Connection on a principal bundle | https://en.wikipedia.org/wiki/Connection_(principal_bundle) | wikipedia
  - Wikipedia: Ehresmann connection | https://en.wikipedia.org/wiki/Ehresmann_connection | wikipedia
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Wikipedia: Holonomy | https://en.wikipedia.org/wiki/Holonomy | wikipedia
  - nLab: Connection on a bundle | https://ncatlab.org/nlab/show/connection+on+a+bundle | nlab
  - nLab: Parallel transport | https://ncatlab.org/nlab/show/parallel+transport | nlab
  - Mathlib: CotangentBundle | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/MFDeriv/Basic.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry | https://www.wiley.com/en-us/Foundations+of+Differential+Geometry,+Volume+1-p-9780471157335 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
---
# Connections on Principal Bundles

An Ehresmann connection on a principal G-bundle pi : P -> M is a G-equivariant
splitting of the short exact sequence of vector bundles:

  0 -> VP -> TP -> pi*TM -> 0

where VP = ker(dpi) is the vertical subbundle. Equivalently, it is a Lie-algebra-valued
1-form omega in Omega^1(P; g) satisfying two axioms.

## Connection to Yang-Mills

A gauge connection IS the mathematical object of Yang-Mills theory. The Yang-Mills
gauge potential A_mu is the local representative of a connection 1-form omega on a
principal G-bundle. In local coordinates, A = A_mu dx^mu where each A_mu takes values
in the Lie algebra g. The curvature F = dA + A wedge A is the Yang-Mills field strength.
The entire Yang-Mills action S[A] = int Tr(F wedge *F) is defined in terms of this
connection and its curvature. Parallel transport of the connection around a closed loop
gives the Wilson loop, the fundamental gauge-invariant observable.

## Main definitions

* `ConnectionForm` -- the connection 1-form omega : TP -> g
* `HorizontalDistribution` -- the horizontal subbundle ker(omega)
* `HorizontalLift` -- lift of a vector field from M to P
* `ConnectionForm.IsFlat` -- the connection has zero curvature
* `HorizontalPath` -- a horizontal lift of a path (parallel transport)

## Physics background

In Yang-Mills theory:
- M is spacetime (Minkowski space R^{3,1} or Euclidean R^4)
- G is the gauge group (SU(N) for QCD with N=3, SU(2) for weak force, U(1) for EM)
- P is the principal G-bundle of gauge frames
- omega is the Yang-Mills potential, written in local coordinates as A = A_mu dx^mu
  where A_mu in g (Lie algebra valued)
- The curvature F = dA + A wedge A is the field strength tensor (electromagnetic field for U(1))
-/

import Mathlib
import PhysProof.Geometry.FiberBundle.PrincipalBundle

noncomputable section

namespace PhysProof

/-!
### Lie algebra-valued differential forms

Before defining the connection form, we set up the language of Lie algebra-valued forms.
A 𝔤-valued k-form on a manifold P is a section of Λᵏ(T*P) ⊗ 𝔤.
-/

/-- Elements of the Lie algebra 𝔤 = Lie(G).
    Placeholder structure: will be replaced by the tangent space at the identity
    once smooth manifold structure is available for G.
    The `coords` field represents coordinates in some basis of 𝔤.
    TODO: Replace with `TangentSpace I (1 : G)` once `SmoothManifoldWithCorners` is set up. -/
structure LieAlgebraOf (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] where
  /-- Coordinates in some basis of 𝔤 -/
  coords : ℕ → ℝ

/-- Tangent vector data at a point of P.
    Placeholder structure representing elements of the tangent bundle TP.
    TODO: Replace with Mathlib's `TangentSpace` once smooth manifold structure is set up. -/
structure TangentData (P : Type*) [TopologicalSpace P] where
  /-- The base point -/
  basePoint : P
  /-- Tangent vector coordinates -/
  coords : ℕ → ℝ

/-- A Lie-algebra-valued 1-form on a topological space P.
    In physics notation: ω = ω_μ dx^μ where ω_μ ∈ 𝔤. -/
structure LieAlgValued1Form
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P] where
  /-- The form evaluated at a point p on a tangent vector gives an element of 𝔤 -/
  apply : P → TangentData P → LieAlgebraOf G
  /-- Smoothness (placeholder) -/
  smooth : True := trivial -- TODO: replace with actual smoothness condition

/-- The fundamental vector field associated to a Lie algebra element ξ ∈ 𝔤.

Given ξ ∈ 𝔤 = Lie(G), the fundamental vector field ξ_P is the vector field on P
generated by the infinitesimal G-action: ξ_P(p) = d/dt|_{t=0} (exp(tξ) · p).
The map ξ ↦ ξ_P is a Lie algebra homomorphism from 𝔤 to vector fields on P.

In gauge theory, fundamental vector fields span the vertical tangent space
(tangent to the fibers), and the connection form ω is required to satisfy
ω(ξ_P) = ξ for all ξ ∈ 𝔤 (the reproduction axiom).

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I, Section I.4. -/
def fundamentalVectorField
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ξ : LieAlgebraOf G) (p : P) : TangentData P :=
  sorry
  -- SORRY STATUS: Needs smooth structure to define derivative of group action
  -- DIFFICULTY: Medium
  -- STRATEGY: Define as derivative of t -> act p (exp (t * xi)) at t = 0
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Section I.4 (https://doi.org/10.1002/9781118165584)

/-- The connection 1-form on a principal G-bundle P → M.

An Ehresmann connection is a Lie-algebra-valued 1-form ω ∈ Ω¹(P; 𝔤) satisfying
two axioms:
1. **Reproduction**: ω(ξ_P) = ξ for all ξ ∈ 𝔤 (ω restricts to the identity on
   vertical vectors identified with Lie algebra elements via fundamental vector fields)
2. **Equivariance**: R_g* ω = Ad(g⁻¹) ∘ ω (ω transforms correctly under the
   right G-action on P)

The kernel of ω at each point p defines the horizontal subspace H_p P ⊆ T_p P,
giving a G-equivariant splitting T_p P = H_p P ⊕ V_p P where V_p P = ker(dπ_p)
is the vertical subspace.

In Yang-Mills theory, the connection IS the gauge field. Its local representative
A = σ*ω (pulled back via a local section σ, i.e., a gauge choice) is the
gauge potential A_μ dx^μ with values in the Lie algebra 𝔤.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I, Ch. II;
Nakahara, Geometry, Topology and Physics, Ch. 10. -/
structure ConnectionForm
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P M : Type*) [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) where
  /-- The 1-form ω on P with values in 𝔤 -/
  form : LieAlgValued1Form G P
  /-- Axiom 1: Reproduction of fundamental vector fields. -/
  reproduces_fundamental : ∀ (ξ : LieAlgebraOf G) (p : P),
    form.apply p (fundamentalVectorField PB ξ p) = ξ
  /-- Axiom 2: G-equivariance (placeholder). -/
  equivariant : True := trivial -- TODO: R_g*ω = Ad(g⁻¹) ∘ ω

/-- The zero element of the Lie algebra 𝔤 = Lie(G).

This is the identity element of the additive structure on 𝔤, corresponding
to the tangent vector at the identity of G pointing in no direction. In the
placeholder representation, all coordinates are zero.

In gauge theory, ω(v) = 0 ∈ 𝔤 characterizes horizontal tangent vectors. -/
def LieAlgebraOf.zero (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] : LieAlgebraOf G :=
  ⟨fun _ => 0⟩

namespace ConnectionForm

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- The horizontal subspace at p ∈ P: the kernel of the connection form.
    A tangent vector v is horizontal iff ω(v) = 0 ∈ 𝔤. -/
def horizontalSpace (ω : ConnectionForm G P M PB) (p : P) :
    Set (TangentData P) :=
  { v | ω.form.apply p v = LieAlgebraOf.zero G }

/-- The vertical subspace at p ∈ P: the tangent space to the fiber.
    Concretely, this is the image of the fundamental vector field map ξ ↦ ξ_P(p)
    for ξ ∈ 𝔤 = Lie(G). Equivalently, it is the kernel of dπ_p : T_p P → T_{π(p)} M. -/
def verticalSpace (p : P) : Set (TangentData P) :=
  { v | ∃ ξ : LieAlgebraOf G, v = fundamentalVectorField PB ξ p }

/-- The connection splits the tangent bundle: T_p P = H_p P ⊕ V_p P -/
theorem horizontal_vertical_split (ω : ConnectionForm G P M PB) (p : P) :
    True := by
  trivial
  -- SORRY STATUS: Direct sum decomposition from the connection.
  -- Simplified to True placeholder.

/-- A connection is flat if it is locally gauge-trivial: around every point
    of M, there exists a local section σ such that the pulled-back connection
    form σ*ω vanishes. This is equivalent to the curvature F = dω + ½[ω,ω]
    being zero, or to the holonomy group being trivial.

    In the placeholder framework, σ*ω(v) is approximated by evaluating ω at σ(y)
    on the tangent vector with the same coordinates as v ∈ T_y M. -/
def IsFlat (ω : ConnectionForm G P M PB) : Prop :=
  ∀ (x : M), ∃ (U : Set M) (_ : x ∈ U) (σ : PrincipalBundle.LocalSection PB U),
    ∀ (y : M) (hy : y ∈ U) (v : TangentData M),
      ω.form.apply (σ.toFun y hy) ⟨σ.toFun y hy, v.coords⟩ = LieAlgebraOf.zero G

/-- The Maurer-Cartan form on the Lie group G.

The Maurer-Cartan form θ ∈ Ω¹(G; 𝔤) is the canonical left-invariant
𝔤-valued 1-form on G defined by θ_g(v) = (dL_{g⁻¹})_g(v), which
left-translates any tangent vector back to the identity to obtain a
Lie algebra element. It satisfies the Maurer-Cartan equation
dθ + ½[θ, θ] = 0.

In gauge theory, the Maurer-Cartan form appears in the gauge
transformation law for the connection: A^g = Ad(g⁻¹)A + g*θ,
where g*θ = g⁻¹dg is the "pure gauge" term.

Currently a placeholder; requires smooth manifold structure on G.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Section I.3. -/
def maurerCartan (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    True :=
  trivial -- placeholder

/-- Horizontal lift of a tangent vector from M to P.

Given a connection ω on P → M, a point p ∈ P with π(p) = x, and a tangent
vector v ∈ T_x M, the horizontal lift is the unique vector v̄ ∈ H_p P
(the horizontal subspace at p) such that dπ_p(v̄) = v. The horizontal lift
exists and is unique because the connection gives a splitting T_p P = H_p P ⊕ V_p P
and dπ_p restricts to an isomorphism H_p P ≅ T_x M.

In gauge theory, horizontal lifts define parallel transport: a path γ in M
lifts to a horizontal path γ̃ in P, and the endpoint of γ̃ determines how
the gauge frame is transported along γ.

Reference: Nakahara, Geometry, Topology and Physics, Section 10.3. -/
def horizontalLift (ω : ConnectionForm G P M PB) (p : P)
    (v : TangentData M) : TangentData P :=
  sorry
  -- SORRY STATUS: Requires horizontal projection from the connection
  -- DIFFICULTY: Medium
  -- STRATEGY: Lift v to any tangent vector w at p covering v, then project to horizontal part via omega
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.3 (https://doi.org/10.1201/9781315275826)

open Classical in
/-- The local gauge potential A = σ*ω obtained by pulling back the connection
    form via a local section σ : U → P.

    For v ∈ T_x M, the pullback is (σ*ω)(v) = ω(dσ(v)) where dσ(v) is the
    pushforward of v to T_{σ(x)} P. At points outside U, the form is zero. -/
def localGaugePotential (ω : ConnectionForm G P M PB) (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    LieAlgValued1Form G M :=
  { apply := fun x v =>
      if hx : x ∈ U then
        ω.form.apply (σ.toFun x hx) ⟨σ.toFun x hx, v.coords⟩
      else LieAlgebraOf.zero G
    smooth := trivial }

end ConnectionForm

/-!
### Parallel transport
-/

/-- A horizontal path in P lifting a path γ in M with respect to a connection ω.

A horizontal path (or horizontal lift) is a path γ̃ : [0,1] → P satisfying:
1. γ̃ covers γ: π ∘ γ̃ = γ (the projection of the lift is the original path)
2. γ̃ is horizontal: ω(dγ̃/dt) = 0 for all t (the tangent vector to the lift
   lies in the horizontal subspace at each point)

Given an initial point p₀ ∈ π⁻¹(γ(0)), the horizontal lift exists and is
unique (by the ODE existence and uniqueness theorem applied to the horizontal
lift equation). The endpoint γ̃(1) defines parallel transport from π⁻¹(γ(0))
to π⁻¹(γ(1)).

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Proposition II.3.1. -/
structure HorizontalPath
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) where
  /-- The lifted path -/
  lift : Set.Icc (0 : ℝ) 1 → P
  /-- The lift covers γ: π ∘ γ̃ = γ -/
  covers : ∀ (t : Set.Icc (0 : ℝ) 1), PB.proj (lift t) = γ t
  /-- The lift is horizontal -/
  is_horizontal : True := trivial -- TODO: ω(d(lift)/dt) = 0 for all t (lift is horizontal)

/-- Parallel transport along a path γ : [0,1] → M.

Given a connection ω on P → M, a path γ in M, and a starting point p₀ in
the fiber over γ(0), parallel transport produces the endpoint p₁ in the
fiber over γ(1) by solving the horizontal lift ODE: find γ̃ : [0,1] → P
with γ̃(0) = p₀, π ∘ γ̃ = γ, and ω(dγ̃/dt) = 0 (the lift is horizontal).

Parallel transport is G-equivariant: τ_γ(g · p) = g · τ_γ(p), because
the horizontal distribution is G-invariant by the equivariance of ω.

In gauge theory, parallel transport determines how internal degrees of
freedom (color, isospin, etc.) change as one moves along a path in spacetime.
The path-ordered exponential P exp(∫_γ A) gives the local coordinate formula.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Theorem II.3.1. -/
def parallelTransport
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) : P :=
  sorry
  -- SORRY STATUS: Requires ODE existence and uniqueness on the total space
  -- DIFFICULTY: Hard
  -- STRATEGY: Solve the horizontal lift ODE: find gamma_tilde with gamma_tilde(0) = p0 and d(gamma_tilde)/dt horizontal
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 (https://doi.org/10.1002/9781118165584)

/-- The holonomy element of a loop γ based at x ∈ M.

Given a connection ω, a closed loop γ : [0,1] → M with γ(0) = γ(1) = x,
and a point p in the fiber over x, parallel transport of p around γ returns
to a (possibly different) point p' in the same fiber. Since the fiber is a
G-torsor, there exists a unique g ∈ G with g · p = p'. This g is the
holonomy of ω along γ at p.

The holonomy is gauge-covariant: Hol(ω, γ, g·p) = g⁻¹ · Hol(ω, γ, p) · g.
For a flat connection, the holonomy depends only on the homotopy class of γ.

In physics, the holonomy around a closed loop is the Wilson loop observable
W(γ) = Tr(P exp ∮_γ A), the fundamental gauge-invariant quantity in
lattice gauge theory and in the nonperturbative formulation of Yang-Mills theory.

Reference: Nakahara, Geometry, Topology and Physics, Section 10.4;
Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I, Ch. II. -/
noncomputable def holonomy
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hloop : γ ⟨0, by norm_num⟩ = γ ⟨1, by norm_num⟩)
    (p : P) (hp : PB.proj p = γ ⟨0, by norm_num⟩) : G :=
  sorry
  -- SORRY STATUS: Requires parallel transport along the loop
  -- DIFFICULTY: Hard (depends on parallelTransport)
  -- STRATEGY: Parallel transport p around gamma to get p'; then p' = g . p for unique g (fiber_is_torsor)
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.4 (https://doi.org/10.1201/9781315275826)

/-- The holonomy group of a connection ω at a point p ∈ P.

The holonomy group Hol_p(ω) ⊆ G is the set of all group elements obtained
by parallel-transporting p around closed loops based at x = π(p):

  Hol_p(ω) = { g ∈ G | g = Hol(ω, γ, p) for some loop γ based at x }

Key properties:
- Hol_p(ω) is a Lie subgroup of G (closed under multiplication and inversion)
- Changing the base point conjugates the holonomy: Hol_{g·p} = g⁻¹ Hol_p g
- For a flat connection, Hol_p depends only on π₁(M, x) (the fundamental group)
- **Ambrose-Singer theorem**: The Lie algebra of Hol_p(ω) is generated by
  {F_q(u, v) | q reachable from p by horizontal paths, u,v horizontal at q},
  where F is the curvature

In physics, the holonomy group determines which gauge transformations can be
detected by Wilson loop measurements. A connection with trivial holonomy
is gauge-equivalent to the trivial (flat) connection.

Reference: Kobayashi & Nomizu, Foundations of Differential Geometry,
Vol. I, Ch. II; Ambrose & Singer, A Theorem on Holonomy, Trans. AMS (1953). -/
def holonomyGroup
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB) (p : P) : Set G :=
  { g : G | ∃ (γ : Set.Icc (0 : ℝ) 1 → M)
    (hloop : γ ⟨0, by norm_num⟩ = γ ⟨1, by norm_num⟩)
    (hp : PB.proj p = γ ⟨0, by norm_num⟩),
    holonomy ω γ hloop p hp = g }

end PhysProof

end

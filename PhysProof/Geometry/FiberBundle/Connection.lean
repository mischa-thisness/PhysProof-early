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
integrity: 85
findings: 1
contagion: 0
auditDate: 2026-03-17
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
  /-- Smoothness of the 1-form.
      Currently `True` because the placeholder TangentData/LieAlgebraOf types lack
      manifold structure needed to state smoothness. Once SmoothManifoldWithCorners
      is set up on P and 𝔤, replace with: Smooth I I' (uncurry apply).
      This is a known limitation of the placeholder infrastructure, not a fake proof. -/
  -- @audit severity:MEDIUM type:true-placeholder fix:add_smooth_1form_condition reason:smooth field is True -- smoothness of 1-form not enforced (placeholder TangentData lacks manifold structure)
  smooth : True := trivial

/-- The adjoint action Ad : G → Aut(𝔤) as a placeholder function.

    Mathematically, the adjoint action is Ad(g)(X) = d/dt|_{t=0} (g · exp(tX) · g⁻¹),
    the derivative of conjugation at the identity. Since `LieAlgebraOf G` is currently a
    placeholder structure (awaiting smooth manifold infrastructure for the tangent space
    at the identity), we define Ad as the identity action. This is consistent with the
    abelian case and will be replaced once Lie group smooth structure is available.

    TODO: Replace with the genuine adjoint action once `LieAlgebraOf G` is upgraded to
    `TangentSpace I (1 : G)` and smooth structure is available. -/
noncomputable def adjointAction
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    G → LieAlgebraOf G → LieAlgebraOf G :=
  fun _g X => X

/-- The fundamental vector field associated to ξ ∈ 𝔤. -/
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

/-- The connection 1-form on a principal bundle. -/
structure ConnectionForm
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P M : Type*) [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M) where
  /-- The 1-form ω on P with values in 𝔤 -/
  form : LieAlgValued1Form G P
  /-- Axiom 1: Reproduction of fundamental vector fields. -/
  reproduces_fundamental : ∀ (ξ : LieAlgebraOf G) (p : P),
    form.apply p (fundamentalVectorField PB ξ p) = ξ
  /-- Axiom 2: G-equivariance R_g*ω = Ad(g⁻¹) ∘ ω.
      For any tangent vector v at p, evaluating ω at g • p on the
      pushforward of v under R_g equals Ad(g⁻¹)(ω(v) at p).
      In the placeholder framework, the pushforward of v at p under
      the right action by g is represented as a tangent vector at g • p
      with the same coordinates (since we lack actual pushforward maps). -/
  equivariant : ∀ (g : G) (p : P) (v : TangentData P),
    form.apply (g • p) ⟨g • p, v.coords⟩ = adjointAction G g⁻¹ (form.apply p v)

/-- The zero element of the Lie algebra (the origin of 𝔤). -/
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

/-- The connection splits the tangent space: every tangent vector v at p decomposes
    as v_H + v_V where v_H is horizontal (ω(v_H) = 0) and v_V is vertical
    (v_V = ξ_P(p) for some ξ ∈ 𝔤). This is the fundamental property of an
    Ehresmann connection. -/
theorem horizontal_vertical_split (ω : ConnectionForm G P M PB) (p : P)
    (v : TangentData P) :
    ∃ (v_H : TangentData P) (v_V : TangentData P),
      v_H ∈ ω.horizontalSpace p
      ∧ v_V ∈ verticalSpace (PB := PB) p
      ∧ v.coords = fun n => v_H.coords n + v_V.coords n := by
  sorry
  -- SORRY STATUS: Requires showing the connection form provides a splitting
  -- DIFFICULTY: Medium
  -- STRATEGY: Decompose v = (v - ξ_P(p)) + ξ_P(p) where ξ = ω(v).
  --   The first term is horizontal by reproduces_fundamental, the second is vertical by definition.
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.1.1 (https://doi.org/10.1002/9781118165584)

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

/-- The Maurer-Cartan form θ on G: the canonical left-invariant 𝔤-valued 1-form.
    At a point g ∈ G, θ_g(v) = dL_{g⁻¹}(v) ∈ T_e G ≅ 𝔤.
    This is the prototype of all connection forms: the trivial bundle M × G
    has connection form pr₂*θ. -/
def maurerCartan (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    LieAlgValued1Form G G :=
  { apply := fun _g v => ⟨v.coords⟩
    -- Placeholder: in the real definition, this would be dL_{g⁻¹}(v)
    smooth := trivial }

/-- Horizontal lift of a tangent vector from M to P. -/
def horizontalLift (ω : ConnectionForm G P M PB) (p : P)
    (v : TangentData M) : TangentData P :=
  sorry
  -- SORRY STATUS: Requires horizontal projection from the connection
  -- DIFFICULTY: Medium
  -- STRATEGY: Lift v to any tangent vector w at p covering v,
  --   then project to horizontal part via omega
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

/-- A horizontal path in P is a smooth path that lifts a path in M horizontally. -/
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
  /-- The lift is horizontal: the connection form vanishes on the tangent vectors
      of the lifted path. For all t, ω(d(lift)/dt) = 0 ∈ 𝔤.
      In the placeholder framework, we express this as: for any tangent vector v
      at lift(t) representing the velocity of the lift, ω(v) = 0. -/
  is_horizontal : ∀ (t : Set.Icc (0 : ℝ) 1) (v : TangentData P),
    v.basePoint = lift t → v ∈ ω.horizontalSpace (lift t)

/-- Parallel transport along a path. -/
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
  -- STRATEGY: Solve the horizontal lift ODE: find gamma_tilde with
  --   gamma_tilde(0) = p0 and d(gamma_tilde)/dt horizontal
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 (https://doi.org/10.1002/9781118165584)

/-- The holonomy element of a loop γ based at x. -/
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
  -- STRATEGY: Parallel transport p around gamma to get p';
  --   then p' = g . p for unique g (fiber_is_torsor)
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.4 (https://doi.org/10.1201/9781315275826)

/-- The holonomy group of a connection at a point p ∈ P.
    This is the set of all group elements obtained by parallel-transporting
    around closed loops based at π(p). The holonomy group is a subgroup
    of G; its Lie algebra equals the curvature Lie algebra (Ambrose-Singer). -/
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

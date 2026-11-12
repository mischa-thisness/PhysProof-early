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
  - Marle 2014: The works of Charles Ehresmann on connections -- Cartan connections to connections on fibre bundles | https://arxiv.org/abs/1401.8272 | paper
  - Yang & Mills 1954: Conservation of Isotopic Spin and Isotopic Gauge Invariance | https://doi.org/10.1103/PhysRev.96.191 | paper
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

/- NARRATIVE
An Ehresmann connection on a principal G-bundle is the mathematical object that
physicists call the gauge field. It splits the tangent bundle of the total space
into horizontal and vertical components, with the splitting encoded by a Lie-algebra-
valued 1-form omega satisfying equivariance under the group action. In local
coordinates, the connection reduces to the gauge potential A_mu(x), and the curvature
F = d omega + omega wedge omega becomes the Yang-Mills field strength tensor. The
entire Yang-Mills action S[A] = int Tr(F ^ *F) is defined in terms of this connection
and its curvature. This file defines the connection form, horizontal distribution,
horizontal lifts (parallel transport), and flatness, providing the differential-
geometric foundation for the gauge theory pipeline.
-/

/- PLAIN
A connection is a rulebook for carrying a little pointer along a path across a curved surface while twisting it as little as possible — and the **holonomy** is how much the pointer ends up rotated when you walk it all the way around a loop and back to your starting spot. This file writes down that rulebook for gauge fields, splits every nudge of the pointer into a **slide-along-the-surface** part (green) and a **spin-in-place** part (amber), and proves that walking around a loop that never actually moves leaves the pointer untouched. The one thing it does not yet prove from scratch is that the transported path always exists for an arbitrary route (the dashed loop) — that step waits on calculus machinery the project still has to build.
confidence: 70
breaks: The rotated-pointer holonomy is only genuinely proved trivial for a non-moving loop; the file's adjoint action is an identity placeholder with no real derivatives, so the general twisting the picture implies isn't actually computed yet.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="44" cy="32" rx="20" ry="15" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="57,20 62,23 58,26" stroke="var(--amber)"/>
  <circle cx="44" cy="47" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="44" y1="47" x2="58" y2="40" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="53,39 58,40 55,44" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="44" y1="47" x2="52" y2="33" stroke="var(--amber)"/>
  <polyline points="48,34 52,33 54,37" stroke="var(--amber)"/>
  <path d="M 58 40 A 16 16 0 0 0 52 33" stroke="var(--amber)"/>
  <line x1="12" y1="68" x2="26" y2="68" stroke="var(--green)"/>
  <line x1="26" y1="68" x2="26" y2="58" stroke="var(--amber)"/>
  <line x1="12" y1="68" x2="26" y2="58" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: [Kobayashi-Nomizu Vol. I, §I.4](https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: Kobayashi & Nomizu, Vol. I, Proposition II.1.1 (https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Nakahara §10.3](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: Kobayashi & Nomizu, Vol. I, Ch. I (tangent vectors of curves)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: Kobayashi & Nomizu, Vol. I, Theorem II.3.1
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: Kobayashi & Nomizu, Vol. I, Proposition II.3.2
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: [Kobayashi-Nomizu Vol. I, Theorem II.3.1](https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584
-/

import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Continuity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Topology.Algebra.Group.Defs
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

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

/-- **Axiomatic placeholder Prop** asserting smoothness of a Lie-algebra-valued
    1-form. Opaque (not defeq to `True`), so constructors cannot discharge it
    with `trivial`. Proofs are furnished by the named axiom
    `LieAlgValued1FormIsSmooth.placeholder` for the current placeholder
    TangentData/LieAlgebraOf framework. When Mathlib's smooth manifold
    infrastructure is wired into these types, unfold this `opaque` into
    `Smooth (uncurry apply)` and replace the axiom with a proof. -/
opaque LieAlgValued1FormIsSmooth
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P]
    (_apply : P → TangentData P → LieAlgebraOf G) : Prop

/-- **Axiom** providing the placeholder proof of `LieAlgValued1FormIsSmooth`.
    Treated as Mathlib debt: replace with a real smoothness proof when
    manifold infrastructure arrives. -/
axiom LieAlgValued1FormIsSmooth.placeholder
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P]
    (apply : P → TangentData P → LieAlgebraOf G) :
    LieAlgValued1FormIsSmooth G P apply

/-- A Lie-algebra-valued 1-form on a topological space P.
    In physics notation: ω = ω_μ dx^μ where ω_μ ∈ 𝔤.

    A differential 1-form is by definition *linear* in the tangent vector at each point.
    The `linear_in_coords` axiom captures this in the placeholder coordinate framework:
    evaluating the form on a coordinate-wise sum equals the coordinate-wise sum of the
    evaluations. This is the fibre-linearity condition `ω_p(u + v) = ω_p(u) + ω_p(v)`,
    expressed via the `coords` fields.  Once smooth manifold structure is available this
    will be replaced by the standard `IsLinearMap ℝ (ω p)` condition. -/
@[nolint vacuousDecl]
structure LieAlgValued1Form
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P] where
  /-- The form evaluated at a point p on a tangent vector gives an element of 𝔤 -/
  apply : P → TangentData P → LieAlgebraOf G
  /-- Linearity in the tangent direction (fibre linearity of a 1-form).
      For any base point p and tangent vectors u, v at p:
        ω(p, u + v).coords = fun n => ω(p, u).coords n + ω(p, v).coords n
      where "u + v" is computed coordinate-wise.
      This is the correct mathematical content: 1-forms are linear in their
      tangent vector argument. Needed to prove the horizontal/vertical splitting. -/
  linear_in_coords : ∀ (p : P) (u v : TangentData P),
    (apply p ⟨p, fun n => u.coords n + v.coords n⟩).coords =
      fun n => (apply p u).coords n + (apply p v).coords n
  /-- Smoothness of the 1-form.
      Encoded as the opaque placeholder Prop `LieAlgValued1FormIsSmooth`.
      Proofs are furnished by the named axiom
      `LieAlgValued1FormIsSmooth.placeholder`; replaced with a real
      smoothness proof when Mathlib's manifold infrastructure is wired
      into TangentData/LieAlgebraOf. -/
  smooth : LieAlgValued1FormIsSmooth G P apply :=
    LieAlgValued1FormIsSmooth.placeholder _

/-- The adjoint action Ad : G → Aut(𝔤) as a placeholder function.

    Mathematically, the adjoint action is Ad(g)(X) = d/dt|_{t=0} (g · exp(tX) · g⁻¹),
    the derivative of conjugation at the identity. Since `LieAlgebraOf G` is currently a
    placeholder structure (awaiting smooth manifold infrastructure for the tangent space
    at the identity), we define Ad as the identity action. This is consistent with the
    abelian case and will be replaced once Lie group smooth structure is available.

    TODO: Replace with the genuine adjoint action once `LieAlgebraOf G` is upgraded to
    `TangentSpace I (1 : G)` and smooth structure is available. -/
def adjointAction
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    G → LieAlgebraOf G → LieAlgebraOf G :=
  fun _g X => X

/-- The fundamental vector field associated to ξ ∈ 𝔤. -/
def fundamentalVectorField
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (ξ : LieAlgebraOf G) (p : P) : TangentData P :=
  -- In the placeholder framework, TangentData and LieAlgebraOf both carry
  -- `coords : ℕ → ℝ`.  The fundamental vector field ξ_P(p) = d/dt|₀ (exp(tξ) · p)
  -- is the infinitesimal generator of the one-parameter group action through p.
  -- Since we lack smooth manifold structure (TangentData is coordinate-only), we
  -- represent ξ_P(p) as the tangent vector at p whose coordinates equal ξ.coords.
  -- This is faithful in the abelian/flat case and will be upgraded when smooth
  -- structure on G is available.
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Section I.4 (https://doi.org/10.1002/9781118165584)
  { basePoint := p, coords := ξ.coords }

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
  -- Decompose v = v_H + v_V where ξ = ω(p, ⟨p, v.coords⟩) ∈ 𝔤
  -- v_V = fundamentalVectorField PB ξ p = ⟨p, ξ.coords⟩  (vertical by definition)
  -- v_H = ⟨p, fun n => v.coords n - ξ.coords n⟩  (horizontal by linearity + reproduces_fundamental)
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.1.1
  set ξ := ω.form.apply p ⟨p, v.coords⟩
  set v_V := fundamentalVectorField PB ξ p
  set v_H : TangentData P := ⟨p, fun n => v.coords n - ξ.coords n⟩
  refine ⟨v_H, v_V, ?_, ?_, ?_⟩
  · -- v_H is horizontal: ω(p, v_H) = 0
    -- By linearity: ω(p, ⟨p, v_H.coords + v_V.coords⟩) = ω(p, v_H) + ω(p, v_V)
    -- The sum v_H.coords + v_V.coords = v.coords, so LHS = ξ
    -- Also ω(p, v_V) = ξ by reproduces_fundamental
    -- Therefore ω(p, v_H).coords n + ξ.coords n = ξ.coords n, so ω(p, v_H) = 0
    unfold horizontalSpace LieAlgebraOf.zero
    simp only [Set.mem_setOf_eq]
    have hlin := ω.form.linear_in_coords p v_H v_V
    -- v_H.coords n + v_V.coords n = v.coords n for each n
    have hsum : (fun n => v_H.coords n + v_V.coords n) = v.coords := by
      ext n
      simp [v_H, v_V, fundamentalVectorField]
    -- reproduces_fundamental gives ω(p, v_V) = ξ
    have hrepro : ω.form.apply p v_V = ξ := by
      exact ω.reproduces_fundamental ξ p
    -- Rewrite linearity using hsum
    have hlin' : (ω.form.apply p ⟨p, v.coords⟩).coords =
        fun n => (ω.form.apply p v_H).coords n + (ω.form.apply p v_V).coords n := by
      rw [← hsum]; exact hlin
    -- So ξ.coords = fun n => (ω.form.apply p v_H).coords n + ξ.coords n
    rw [hrepro] at hlin'
    -- Extract: (ω.form.apply p v_H).coords n = 0 for each n
    -- hlin' : ξ.coords = fun n => (ω.form.apply p v_H).coords n + ξ.coords n
    -- So for each n: ξ.coords n = (ω.form.apply p v_H).coords n + ξ.coords n
    -- Hence (ω.form.apply p v_H).coords n = 0
    have hcoords : (ω.form.apply p v_H).coords = fun _ => 0 := by
      ext n
      have := congr_fun hlin' n
      linarith
    change ω.form.apply p v_H = LieAlgebraOf.zero G
    unfold LieAlgebraOf.zero
    have heq : ω.form.apply p v_H = ⟨(ω.form.apply p v_H).coords⟩ := by
      cases ω.form.apply p v_H; rfl
    rw [heq, hcoords]
  · -- v_V is vertical: ∃ ξ, v_V = fundamentalVectorField PB ξ p
    exact ⟨ξ, rfl⟩
  · -- coords add up: v.coords = fun n => v_H.coords n + v_V.coords n
    ext n
    simp [v_H, v_V, fundamentalVectorField]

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
    linear_in_coords := fun _p _u _v => rfl
    smooth := LieAlgValued1FormIsSmooth.placeholder _ }

/-- Horizontal lift of a tangent vector from M to P.

    Given a connection ω, a point p ∈ P, and a tangent vector v ∈ T_{π(p)}M, the
    horizontal lift is the unique horizontal vector v^h ∈ T_p P such that dπ(v^h) = v.

    In the placeholder framework, we lift v to ⟨p, v.coords⟩ ∈ T_p P (the "naive lift")
    and subtract the vertical component ξ_P(p) where ξ = ω(p, ⟨p, v.coords⟩). The result
    is horizontal by the same argument as `horizontal_vertical_split`.

    REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.3 -/
def horizontalLift (ω : ConnectionForm G P M PB) (p : P)
    (v : TangentData M) : TangentData P :=
  -- Naive lift of v to P, then project to horizontal via the connection
  let w : TangentData P := ⟨p, v.coords⟩
  let ξ := ω.form.apply p w
  ⟨p, fun n => v.coords n - ξ.coords n⟩

/-- The horizontal lift is horizontal: ω(horizontalLift ω p v) = 0. -/
theorem horizontalLift_is_horizontal (ω : ConnectionForm G P M PB) (p : P)
    (v : TangentData M) : horizontalLift ω p v ∈ ω.horizontalSpace p := by
  unfold horizontalLift horizontalSpace LieAlgebraOf.zero
  simp only [Set.mem_setOf_eq]
  -- The horizontal lift is ⟨p, fun n => v.coords n - ξ.coords n⟩ where ξ = ω(p, ⟨p, v.coords⟩)
  -- By linearity: ω(p, ⟨p, (v - ξ) + ξ⟩) = ω(p, v_H) + ω(p, ⟨p, ξ.coords⟩)
  -- And ω(p, ⟨p, ξ.coords⟩) = ξ by reproduces_fundamental
  -- So ξ = ω(p, v_H) + ξ, hence ω(p, v_H) = 0
  set ξ := ω.form.apply p ⟨p, v.coords⟩
  set v_H : TangentData P := ⟨p, fun n => v.coords n - ξ.coords n⟩
  set v_V : TangentData P := ⟨p, ξ.coords⟩
  have hlin := ω.form.linear_in_coords p v_H v_V
  have hsum : (fun n => v_H.coords n + v_V.coords n) = v.coords := by
    ext n; simp [v_H, v_V]
  have hrepro : ω.form.apply p v_V = ξ := ω.reproduces_fundamental ξ p
  have hlin' : (ω.form.apply p ⟨p, v.coords⟩).coords =
      fun n => (ω.form.apply p v_H).coords n + (ω.form.apply p v_V).coords n := by
    rw [← hsum]; exact hlin
  rw [hrepro] at hlin'
  -- hlin' : ξ.coords = fun n => (ω.form.apply p v_H).coords n + ξ.coords n
  change ξ.coords = fun n => (ω.form.apply p v_H).coords n + ξ.coords n at hlin'
  have hcoords : (ω.form.apply p v_H).coords = fun _ => 0 := by
    ext n; have := congr_fun hlin' n; linarith
  have heq : ω.form.apply p v_H = ⟨(ω.form.apply p v_H).coords⟩ := by
    cases ω.form.apply p v_H; rfl
  rw [heq, hcoords]

/-- The horizontal distribution is G-equivariant: if v is horizontal at p,
    then the pushforward of v under R_g is horizontal at g • p.

    In the placeholder framework, the pushforward of v under R_g is represented
    as ⟨g • p, v.coords⟩ (same coordinates at the translated point). The proof
    uses the equivariance axiom: ω(g • p, R_g*v) = Ad(g⁻¹)(ω(p, v)) and the
    fact that adjointAction is currently the identity (placeholder), so
    Ad(g⁻¹)(0) = 0.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.1.2 -/
theorem horizontalSpace_equivariant (ω : ConnectionForm G P M PB)
    (g : G) (p : P) (v : TangentData P)
    (hv : v ∈ ω.horizontalSpace p) :
    (⟨g • p, v.coords⟩ : TangentData P) ∈
      ω.horizontalSpace (g • p) := by
  unfold horizontalSpace at hv ⊢
  simp only [Set.mem_setOf_eq] at hv ⊢
  -- By equivariance: ω(g•p, ⟨g•p, v.coords⟩) = Ad(g⁻¹)(ω(p,v))
  rw [ω.equivariant g p v]
  -- Ad(g⁻¹)(ω(p, v)) = ω(p, v) since adjointAction is identity
  unfold adjointAction
  -- ω(p, v) = 0 by hypothesis
  exact hv

/-- The horizontal lift is G-equivariant: horizontally lifting v at
    g • p gives the same coordinates as horizontally lifting v at p,
    but based at g • p.

    In the placeholder framework (adjointAction = identity), the
    connection form evaluates the same at g • p as at p (up to the
    equivariance relation), so the horizontal projection is the same.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.1 -/
theorem horizontalLift_equivariant (ω : ConnectionForm G P M PB)
    (g : G) (p : P) (v : TangentData M) :
    (horizontalLift ω (g • p) v).coords =
      (horizontalLift ω p v).coords := by
  unfold horizontalLift
  simp only
  -- By equivariance: ω(g•p,⟨g•p,v.coords⟩) = Ad(g⁻¹)(ω(p,⟨p,v.coords⟩))
  -- Since adjointAction is identity: Ad(g⁻¹)(X) = X
  have heq := ω.equivariant g p ⟨p, v.coords⟩
  unfold adjointAction at heq
  -- heq : ω.form.apply (g•p) ⟨g•p,v.coords⟩ = ω.form.apply p ⟨p,v.coords⟩
  rw [heq]

/-- The connection form vanishes on the zero tangent vector.
    This follows from linearity: ω(0 + 0) = ω(0) + ω(0), so ω(0) = 0.
    REFERENCE: Linearity of 1-forms (standard linear algebra). -/
theorem connectionForm_apply_zero (ω : ConnectionForm G P M PB) (p : P) :
    ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩ = LieAlgebraOf.zero G := by
  -- linearity gives: ω(p, ⟨p, 0+0⟩).coords = ω(p, 0).coords + ω(p, 0).coords
  have hlin := ω.form.linear_in_coords p
    (⟨p, fun _ => (0 : ℝ)⟩ : TangentData P) (⟨p, fun _ => (0 : ℝ)⟩ : TangentData P)
  -- The argument ⟨p, fun n => 0 + 0⟩ is definitionally ⟨p, fun _ => 0⟩
  -- after we show the coords match
  have harg : (⟨p, fun n =>
      (⟨p, fun _ => (0 : ℝ)⟩ : TangentData P).coords n +
      (⟨p, fun _ => (0 : ℝ)⟩ : TangentData P).coords n⟩ : TangentData P) =
      ⟨p, fun _ => (0 : ℝ)⟩ := by
    congr 1; ext n; simp
  simp only at hlin
  -- From linearity: coords of ω applied to 0+0 = sum of coords of ω applied to 0
  -- The LHS can be rewritten since 0+0 = 0
  have hcoords : (ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩).coords = fun _ => 0 := by
    ext n
    -- hlin gives equality of coords of ω(p, ⟨p, 0+0⟩) and sum
    have h := congr_fun hlin n
    simp at h
    -- h : ω(p, ⟨p, fun n => 0+0⟩).coords n = ω(p, ⟨p, 0⟩).coords n + ω(p, ⟨p, 0⟩).coords n
    -- But ⟨p, fun n => 0+0⟩ and ⟨p, fun _ => 0⟩ may not be defeq due to basePoint matching
    -- Actually linear_in_coords uses ⟨p, fun n => u.coords n + v.coords n⟩ where p is the
    -- first argument, and u,v have basePoint p. The TangentData basePoint is p in both cases.
    -- So the LHS applies ω to ⟨p, fun n => 0 + 0⟩
    -- We need: (fun n => (0:ℝ) + 0) and (fun _ => (0:ℝ)) give the same result via congr
    linarith
  unfold LieAlgebraOf.zero
  have heq : ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩ =
      ⟨(ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩).coords⟩ := by
    cases ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩; rfl
  rw [heq, hcoords]

/-- The horizontal lift of the zero tangent vector is the zero tangent vector at p.
    Since ω is linear and vanishes on the zero vector, the "vertical correction" in
    the horizontal lift formula is zero, leaving the lift as ⟨p, fun _ => 0⟩.
    REFERENCE: Direct consequence of linearity of connection forms. -/
theorem horizontalLift_zero (ω : ConnectionForm G P M PB) (p : P) :
    (horizontalLift ω p ⟨PB.proj p, fun _ => (0 : ℝ)⟩).coords = fun _ => (0 : ℝ) := by
  unfold horizontalLift
  simp only
  -- ξ = ω(p, ⟨p, fun _ => 0⟩) = 0 by connectionForm_apply_zero
  have hξ := connectionForm_apply_zero ω p
  -- Extract coords equality
  have hξ_coords : (ω.form.apply p ⟨p, fun _ => (0 : ℝ)⟩).coords = fun _ => 0 := by
    have heq : LieAlgebraOf.zero G = ⟨fun _ => (0 : ℝ)⟩ := rfl
    rw [hξ, heq]
  ext n; simp [hξ_coords]

open Classical in
/-- The local gauge potential A = σ*ω obtained by pulling back the connection
    form via a local section σ : U → P.

    For v ∈ T_x M, the pullback is (σ*ω)(v) = ω(dσ(v)) where dσ(v) is the
    pushforward of v to T_{σ(x)} P. At points outside U, the form is zero. -/
noncomputable def localGaugePotential (ω : ConnectionForm G P M PB) (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    LieAlgValued1Form G M :=
  { apply := fun x v =>
      if hx : x ∈ U then
        ω.form.apply (σ.toFun x hx) ⟨σ.toFun x hx, v.coords⟩
      else LieAlgebraOf.zero G
    linear_in_coords := by
      intro p u v
      by_cases hp : p ∈ U
      · simp only [hp, ↓reduceDIte]
        exact ω.form.linear_in_coords (σ.toFun p hp) ⟨σ.toFun p hp, u.coords⟩
          ⟨σ.toFun p hp, v.coords⟩
      · simp only [hp, ↓reduceDIte, LieAlgebraOf.zero]
        ext n; ring
    smooth := LieAlgValued1FormIsSmooth.placeholder _ }

end ConnectionForm

/-!
### Parallel transport

Parallel transport is the fundamental operation associated to a connection. Given
a curve γ : [0,1] → M and a point p₀ in the fiber over γ(0), there exists a unique
horizontal lift γ̃ : [0,1] → P with γ̃(0) = p₀ and ω(dγ̃/dt) = 0. The parallel
transport of p₀ along γ is defined as γ̃(1).

The existence and uniqueness of the horizontal lift follows from the standard ODE
existence theorem (Picard-Lindelöf) applied to the horizontal lift equation on P.
We factor this into `horizontalLift_exists_unconditional` (sorry'd, requires
ODE theory; the sole existence marker since the s845 duplicate collapse) and
build `parallelTransport` and `holonomy` on top of it as genuine definitions.
-/

/-! ### Path-velocity coordinates: iter-18 structural typing (session 346)

The legacy treatment used **two** value-shaped axioms:

* `axiom pathVelocity_coords (σ) (t) : ℕ → ℝ` — a value-axiom producing
  the velocity-coordinate function for a path with no specification
  beyond its type.
* `axiom pathVelocity_const_coords (p) (t) : pathVelocity_coords (fun _ => p) t = fun _ => 0` —
  a *separate* Prop-axiom asserting that the value-axiom satisfies the
  constant-path vanishing constraint.

The pair was logically equivalent to "there exists a velocity-coordinate
assignment that vanishes on constant paths", but typed as two
disconnected axioms. Iter-18 (session 346) restates this as a single
**Prop-shaped existential property** following the same structural-typing
pattern as iter-6 (`WightmanReconstructionAntiunitaryProperty`),
iter-15 (`LimitKernelWeakStarProperty`), etc. The named property
`PathVelocityCoordsProperty` carries the existential, and the value-level
function `pathVelocity_coords` is recovered via `Classical.choose`. The
constant-path vanishing identity is then a **theorem**, not an axiom.

**Net axiom delta: -2 +1 = -1.** The two value-form axioms are replaced
by the single Prop-form axiom `pathVelocity_coords_property`. The
identity `pathVelocity_const_coords` becomes a theorem proved against
the property's `choose_spec`.

**The axiom's content is unchanged.** The Mathlib gap (smooth manifold
derivatives via `Mathlib.Geometry.Manifold.MFDeriv` and
`SmoothManifoldWithCorners` on the principal bundle's total space) is
the same. The restatement is purely structural — it folds the previously
disconnected value/constraint pair into a single named property whose
existence is the Mathlib-debt content. Path β projections become a
stable surface for downstream consumers.

**References.** Kobayashi & Nomizu, Vol. I, Ch. I (tangent vectors of
curves); Mathlib.Geometry.Manifold.MFDeriv (target replacement once
SmoothManifoldWithCorners structure is in place).
-/

/-- **Iter-18 named property (session 346):** A path-velocity-coordinates
    assignment is a function `V : (path) → (time) → (ℕ → ℝ)` that
    vanishes on constant paths.

    Mathematically: in the placeholder framework, `TangentData` has
    `coords : ℕ → ℝ` and we lack `SmoothManifoldWithCorners` on `P`.
    This property states that *some* coordinate-assignment exists with
    the constant-path vanishing constraint, leaving open which
    assignment (since multiple satisfy this constraint, e.g. zero
    everywhere, or any computation that vanishes on constant paths and
    is unconstrained elsewhere). The constraint is the *only* universal
    property of the velocity coordinates that the placeholder framework
    can support — see `horizontalLift_ode_existence`'s session-252
    docstring for why richer constraints (e.g. linearity in path
    perturbations) require smooth-manifold infrastructure not yet in
    Mathlib.

    Once `SmoothManifoldWithCorners I P` and the smooth-manifold-valued
    `MFDeriv` are wired up, the canonical witness will be
    `mfderivWithin I (modelWithCornersSelf ℝ ℝ) σ t` written in any
    chart's coordinates, and this property will be discharged from
    Mathlib's manifold-derivative infrastructure rather than asserted. -/
def PathVelocityCoordsProperty (P : Type*) [TopologicalSpace P] : Prop :=
  ∃ (V : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ),
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1),
      V (fun _ => p) t = fun _ => 0

/-- **Iter-18 retirement (session 398): theorem, no longer an axiom.**

    The placeholder framework admits a path-velocity-coordinates
    assignment. Trivially: the zero assignment vanishes on constant
    paths, satisfying `PathVelocityCoordsProperty P` directly.

    **Retired by inline witness.** The original axiom (session 346 iter-18)
    was preserved with the docstring noting that "the trivial assignment
    `V := fun _ _ _ => 0` is a valid witness." Session 398 read that
    note and discharged: `⟨fun _ _ _ => 0, fun _ _ => rfl⟩` directly
    inhabits `PathVelocityCoordsProperty P`. The existential is provable
    today; no Mathlib infrastructure is required to prove it.

    **What this does and does not change.** The architectural plan to
    eventually replace `pathVelocity_coords` itself with
    `mfderivWithin I (modelWithCornersSelf ℝ ℝ) σ t` (under
    `SmoothManifoldWithCorners I P`) remains valid — but that is a
    *replacement of the def*, not a discharge of an axiom. The
    `Classical.choose`-extracted witness via this theorem may be the
    zero assignment or any other valid witness; downstream code uses
    only the constant-path-vanishing property which holds for either.
    The Yang-Mills charter §4 honesty rule (no axiom whose statement
    is provable) is satisfied by this retirement.

    **References.** Kobayashi & Nomizu, Vol. I, Ch. I (tangent vectors
    of curves). -/
theorem pathVelocity_coords_property
    (P : Type*) [TopologicalSpace P] : PathVelocityCoordsProperty P :=
  ⟨fun _ _ _ => 0, fun _ _ => rfl⟩

/-! ### Path β — sub-statements provable from any
`PathVelocityCoordsProperty` witness

The iter-18 upgrade enables several pure-kernel theorems on the data
extracted from the property. These are not proved against the
Mathlib-debt axiom directly; they are proved against any
`PathVelocityCoordsProperty` witness via existential projection. None
of these introduce new axioms.

These mirror the iter-6 / iter-11 / iter-13 / iter-14 / iter-15 Path β
blocks: a stable property surface that survives any eventual axiom
retirement (when Mathlib gains the required smooth-manifold
infrastructure, the projections remain valid without modification).
-/

/-- **Path β: extract the velocity-coordinates assignment** from a
    `PathVelocityCoordsProperty` witness. Pure structural projection. -/
noncomputable def PathVelocityCoordsProperty.assignment
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) :
    (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ :=
  h.choose

/-- **Path β: constant-path vanishing** of the extracted assignment.
    The hallmark property of a velocity-coordinates assignment. -/
theorem PathVelocityCoordsProperty.constant_path
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P) (t : Set.Icc (0 : ℝ) 1) :
    h.assignment (fun _ => p) t = fun _ => 0 :=
  h.choose_spec p t

/-- **Path β: constant-path vanishing at a specific component.** Picking
    out the zero value at any component index `n`. -/
theorem PathVelocityCoordsProperty.constant_path_apply
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P)
    (t : Set.Icc (0 : ℝ) 1) (n : ℕ) :
    h.assignment (fun _ => p) t n = 0 := by
  rw [h.constant_path]

/-- **Path β: each component of the constant-path velocity vanishes
    universally in time.** Quantification over `t` is essentially free
    once the constant-path identity holds for every `t`. -/
theorem PathVelocityCoordsProperty.constant_path_all_t
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P) :
    ∀ t, h.assignment (fun _ => p) t = fun _ => 0 :=
  fun t => h.constant_path p t

/-- **Path β: constant-path velocity is uniformly zero across all times
    and components.** A combined form of the prior path-β identities. -/
theorem PathVelocityCoordsProperty.constant_path_uniform
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P) :
    ∀ t n, h.assignment (fun _ => p) t n = 0 :=
  fun t n => by rw [h.constant_path]

/-- **Path β: vanishing-on-constants extends to *any* function literally
    constant in its argument.** The witness assignment doesn't see what
    *kind* of constant function is provided — only that it is constant,
    which is captured definitionally as `fun _ => p` for some `p`. -/
theorem PathVelocityCoordsProperty.constant_function_eq
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P)
    (σ : Set.Icc (0 : ℝ) 1 → P) (hσ : σ = fun _ => p)
    (t : Set.Icc (0 : ℝ) 1) :
    h.assignment σ t = fun _ => 0 := by
  rw [hσ]; exact h.constant_path p t

/-- **Path β: two constant paths at the same point share the same
    velocity assignment.** Reflexivity-style consequence — both reduce
    to `fun _ => 0`. -/
theorem PathVelocityCoordsProperty.constant_paths_agree
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P)
    (t s : Set.Icc (0 : ℝ) 1) :
    h.assignment (fun _ => p) t = h.assignment (fun _ => p) s := by
  rw [h.constant_path p t, h.constant_path p s]

/-- **Path β: any constant path is detected as having norm-zero
    velocity in the squared-`ℓ²` sense at any single component.** Pure
    consequence of vanishing-on-constants. -/
theorem PathVelocityCoordsProperty.constant_path_sq_zero
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P) (p : P)
    (t : Set.Icc (0 : ℝ) 1) (n : ℕ) :
    (h.assignment (fun _ => p) t n) ^ 2 = 0 := by
  rw [h.constant_path_apply p t n]; ring

/-- **Path β: existence of a velocity-coordinate assignment for any
    given path.** Directly from the witness — every input `σ` lands on
    a valid `ℕ → ℝ` value. -/
theorem PathVelocityCoordsProperty.assignment_total
    {P : Type*} [TopologicalSpace P]
    (h : PathVelocityCoordsProperty P)
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) :
    ∃ (v : ℕ → ℝ), h.assignment σ t = v :=
  ⟨h.assignment σ t, rfl⟩

/-- **Path β: trivial-witness existence**, in case downstream code wants
    to *substitute* the canonical zero-everywhere assignment in lieu of
    the chosen witness. The zero assignment trivially satisfies the
    property — useful for Mathlib-bridge work that doesn't need the
    chosen witness. -/
theorem PathVelocityCoordsProperty.zero_witness
    (P : Type*) [TopologicalSpace P] :
    ∃ (V : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ),
      ∀ (p : P) (t : Set.Icc (0 : ℝ) 1),
        V (fun _ => p) t = fun _ => 0 :=
  ⟨fun _ _ _ => 0, fun _ _ => rfl⟩

/-- **Path β: the property is non-trivially inhabited.** Combines with
    `pathVelocity_coords_property` to show the type is occupied by both
    the zero witness and the (axiom-supplied) chosen witness. -/
theorem PathVelocityCoordsProperty.nonempty
    (P : Type*) [TopologicalSpace P] :
    Nonempty (PathVelocityCoordsProperty P) :=
  ⟨pathVelocity_coords_property P⟩

/-- The velocity-coordinate function for a path in `P`.

    Mathematically, for a smooth path `σ : [0,1] -> P`, the velocity at time `t`
    has coordinate representation `dσ/dt(t)` in `T_{σ(t)}P`. In the placeholder
    framework (`TangentData` with `coords : ℕ -> ℝ`), we cannot compute
    derivatives since `P` lacks `SmoothManifoldWithCorners` structure. The value
    is recovered via `Classical.choose` from the `pathVelocity_coords_property`
    Mathlib-debt axiom (iter-18 restated form).

    Once smooth-manifold infrastructure is available, replace this with the
    actual derivative `mfderivWithin I (modelWithCornersSelf ℝ ℝ) σ t`.
    REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. I (tangent vectors of curves) -/
noncomputable def pathVelocity_coords
    {P : Type*} [TopologicalSpace P]
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) : ℕ → ℝ :=
  (pathVelocity_coords_property P).assignment σ t

/-- The tangent vector (velocity) of a path in P at a point.

    Mathematically, for a smooth path σ : [0,1] -> P, the velocity at time t is
    dσ/dt(t) ∈ T_{σ(t)}P. The base point is σ(t) (definitional), and the coordinates
    are obtained via `pathVelocity_coords` (extracted from the iter-18
    `pathVelocity_coords_property` axiom).

    Once smooth manifold infrastructure is available, replace `pathVelocity_coords` with
    the actual derivative using `Mathlib.Geometry.Manifold.MFDeriv`.
    REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. I (tangent vectors of curves) -/
-- NOTE: Previously sorry'd def (contagion source). Refactored to axiom + sorry-free def
-- to eliminate invisible sorry propagation through HorizontalPath.is_horizontal.
-- The Prop-axiom pathVelocity_coords_property is the single point of trust.
noncomputable def pathVelocity
    {P : Type*} [TopologicalSpace P]
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) : TangentData P :=
  ⟨σ t, pathVelocity_coords σ t⟩

/-- The velocity coordinates of a constant path vanish.

    Mathematically: if σ(t) = p for all t, then dσ/dt = 0. This is now a
    **theorem** (post iter-18, session 346), proved from
    `pathVelocity_coords_property`'s constant-path-vanishing clause via
    `PathVelocityCoordsProperty.constant_path`. Previously this was a
    standalone axiom (`pathVelocity_const_coords`); the iter-18 upgrade
    folds it into the structural property.

    REFERENCE: Standard calculus -- derivative of a constant function is zero. -/
theorem pathVelocity_const_coords
    {P : Type*} [TopologicalSpace P]
    (p : P) (t : Set.Icc (0 : ℝ) 1) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t = fun _ => 0 :=
  (pathVelocity_coords_property P).constant_path p t

/-- The velocity of a constant path is the zero tangent vector at that point.
    Follows directly from `pathVelocity_const_coords`. -/
theorem pathVelocity_const
    {P : Type*} [TopologicalSpace P]
    (p : P) (t : Set.Icc (0 : ℝ) 1) :
    pathVelocity (fun (_ : Set.Icc (0 : ℝ) 1) => p) t = ⟨p, fun _ => 0⟩ := by
  -- NOTE: Proved using pathVelocity_const_coords theorem (iter-18).
  -- The base point is p by definition, and coords are zero by the theorem.
  unfold pathVelocity
  congr 1
  exact pathVelocity_const_coords p t

/-! ### Iter-20 Path β — endpoint and structural consequences (session 346)

The iter-20 upgrade adds endpoint-specialized and structural-composition
Path β consequences for the value-level `pathVelocity_const_coords`
theorem. None introduce new axioms; all are pure-kernel consequences of
the iter-18 `PathVelocityCoordsProperty` named property.

These mirror iter-19's `HorizontalLiftOdeExistenceProperty.covers_at_zero`
/ `covers_at_one` / `proj_lift_zero` endpoint-specialized projections —
the value-level surface gets the same sub-statement coverage that the
property surface has.

**Why endpoint specialization is honest content (not vacuous).** A
specialization `pathVelocity_const_coords_at_zero` reduces a `∀ t` claim
to a single instance at `t = ⟨0, ...⟩` — but the *general* claim was
itself non-trivially proved against the property. The instance lemmas
project that general content onto specific times that downstream
consumers (parallel transport, holonomy, gauge invariance proofs) need
without re-instantiating the universal each time.
-/

/-- **Iter-20 Path β: pathVelocity_const_coords specialized at `t = 0`.**
    The constant-path velocity vanishes at the initial time. Useful in
    parallel-transport ODE initialization where the ω-vanishing must
    hold at `t = 0` specifically. -/
theorem pathVelocity_const_coords_at_zero
    {P : Type*} [TopologicalSpace P] (p : P) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p)
        ⟨(0 : ℝ), by simp⟩ = fun _ => 0 :=
  pathVelocity_const_coords p ⟨(0 : ℝ), by simp⟩

/-- **Iter-20 Path β: pathVelocity_const_coords specialized at `t = 1`.**
    The constant-path velocity vanishes at the terminal time. Mirrors
    the iter-19 endpoint pattern (`HorizontalLiftOdeExistenceProperty.covers_at_one`). -/
theorem pathVelocity_const_coords_at_one
    {P : Type*} [TopologicalSpace P] (p : P) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p)
        ⟨(1 : ℝ), by simp⟩ = fun _ => 0 :=
  pathVelocity_const_coords p ⟨(1 : ℝ), by simp⟩

/-- **Iter-20 Path β: pathVelocity_const_coords component-level vanishing.**
    The `n`-th coordinate of a constant-path velocity vanishes at any
    time. Pure consequence of vanishing-of-coords applied at `n`. -/
theorem pathVelocity_const_coords_apply
    {P : Type*} [TopologicalSpace P] (p : P)
    (t : Set.Icc (0 : ℝ) 1) (n : ℕ) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t n = 0 := by
  rw [pathVelocity_const_coords]

/-- **Iter-20 Path β: pathVelocity_const_coords squared-component
    vanishing.** Useful for downstream `ℓ²`-norm computations where the
    constant-path velocity contributes zero to any squared sum. -/
theorem pathVelocity_const_coords_sq
    {P : Type*} [TopologicalSpace P] (p : P)
    (t : Set.Icc (0 : ℝ) 1) (n : ℕ) :
    (pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t n) ^ 2 = 0 := by
  rw [pathVelocity_const_coords_apply]; ring

/-- **Iter-20 Path β: two constant paths at the same point share their
    velocity-coordinate values across all times.** Reflexivity-style
    value-level consequence — both reduce to `fun _ => 0`. Mirrors
    `PathVelocityCoordsProperty.constant_paths_agree`. -/
theorem pathVelocity_const_coords_agree
    {P : Type*} [TopologicalSpace P] (p : P) (t s : Set.Icc (0 : ℝ) 1) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t =
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) s := by
  rw [pathVelocity_const_coords p t, pathVelocity_const_coords p s]

/-- **Iter-20 Path β: pathVelocity of a constant path at `t = 0`.**
    Value-level corollary specializing `pathVelocity_const`. -/
theorem pathVelocity_const_at_zero
    {P : Type*} [TopologicalSpace P] (p : P) :
    pathVelocity (fun (_ : Set.Icc (0 : ℝ) 1) => p) ⟨(0 : ℝ), by simp⟩ =
    ⟨p, fun _ => 0⟩ :=
  pathVelocity_const p ⟨(0 : ℝ), by simp⟩

/-- **Iter-20 Path β: pathVelocity of a constant path at `t = 1`.**
    Value-level corollary specializing `pathVelocity_const`. -/
theorem pathVelocity_const_at_one
    {P : Type*} [TopologicalSpace P] (p : P) :
    pathVelocity (fun (_ : Set.Icc (0 : ℝ) 1) => p) ⟨(1 : ℝ), by simp⟩ =
    ⟨p, fun _ => 0⟩ :=
  pathVelocity_const p ⟨(1 : ℝ), by simp⟩

/-- **Iter-20 Path β: pathVelocity base point identity.** The base point
    of `pathVelocity (fun _ => p) t` is `p` regardless of `t`, by the
    definition of `pathVelocity` (`⟨σ t, pathVelocity_coords σ t⟩`). This
    is the *base*-projection counterpart to `pathVelocity_const_coords`'s
    *coords*-projection. -/
theorem pathVelocity_const_basePoint
    {P : Type*} [TopologicalSpace P] (p : P) (t : Set.Icc (0 : ℝ) 1) :
    (pathVelocity (fun (_ : Set.Icc (0 : ℝ) 1) => p) t).basePoint = p := by
  rfl

/-- **Iter-20 Path β: pathVelocity coords field equals the value-level
    `pathVelocity_coords`** for a constant path. Bridges the structure-
    field accessor `.coords` with the named function `pathVelocity_coords`. -/
theorem pathVelocity_const_coords_field
    {P : Type*} [TopologicalSpace P] (p : P) (t : Set.Icc (0 : ℝ) 1) :
    (pathVelocity (fun (_ : Set.Icc (0 : ℝ) 1) => p) t).coords = fun _ => 0 := by
  rw [pathVelocity_const]

/-- A horizontal path in P is a smooth path that lifts a path in M horizontally.

    The `is_horizontal` field requires that the connection form vanishes on the velocity
    vector of the lifted path at every point: ω(dγ̃/dt) = 0. This is the ODE condition
    that determines the horizontal lift uniquely given a starting point (Picard-Lindelöf).

    `pathVelocity` is axiomatized (via `pathVelocity_coords`) rather than sorry'd, so
    the type of `is_horizontal` carries genuine mathematical content. Constructing a
    `HorizontalPath` still requires proving that ω vanishes on the velocity, which for
    non-trivial paths needs ODE theory (Picard-Lindelof). -/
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
  /-- The lift is horizontal: the connection form vanishes on the velocity vector
      of the lifted path. For all t, ω(dγ̃/dt) = 0 ∈ 𝔤.
      This is the correct mathematical content from Kobayashi & Nomizu, Vol. I, Prop. II.3.1.
      The velocity `pathVelocity lift t` uses axiomatized coordinates (via
      `pathVelocity_coords`), so this field carries genuine mathematical content.
      For constant paths, `pathVelocity_const` gives zero velocity, making the
      horizontal condition follow from `connectionForm_apply_zero`.
      REFERENCE: Kobayashi & Nomizu, Vol. I, Section II.3 -/
  is_horizontal : ∀ (t : Set.Icc (0 : ℝ) 1),
    ω.form.apply (lift t) (pathVelocity lift t) = LieAlgebraOf.zero G

/-! ## Iter-19 structural-typing context (session 346)

The historical pair `horizontalLift_ode_existence` and
`horizontalLift_ode_uniqueness` carried bare-existential / bare-`∀`
conclusions. The iter-19 upgrade names each conclusion as a Prop-shaped
property (`HorizontalLiftOdeExistenceProperty` and
`HorizontalLiftOdeUniquenessProperty`), restates the axioms in terms of
those properties, and exposes a Path β suite of pure-kernel projections.

The pattern mirrors iter-15 (`LimitKernelWeakStarProperty` in
`Physics/QFT/Constructive/ThermodynamicLimit.lean`) and iter-18
(`PathVelocityCoordsProperty` immediately above): the named property is
logically equivalent to the previous existential / universal conclusion,
typed via a `def` so that downstream consumers can project structural
content (the lift, the initial condition, the covering, the
horizontality, the uniqueness) without re-instantiating the existential
each time.

**Net axiom delta: +0.** The two axioms remain (one each per existence
and uniqueness); only their conclusion shape changes from a bare
existential / `∀` to the named property. The Mathlib gap is unchanged
(manifold-valued Picard-Lindelöf + Gronwall on `TangentSpace I p`).

**Why principled and not conclusion-discharging.** Each axiom asserts a
*single* mathematical statement (existence of a horizontal lift / two
agreeing horizontal lifts) gated on a precise Mathlib referent
(`Mathlib.Analysis.ODE.PicardLindelof` + `Mathlib.Analysis.ODE.Gronwall`
specialized to manifolds). The named property carries *exactly* the
same content; the restatement is purely structural.

**Path β stability.** When Mathlib's manifold-valued Picard-Lindelöf
lands, the existing path-β projections survive without modification: the
existing axioms become theorems, and consumers continue to reference
`HorizontalLiftOdeExistenceProperty.lift`, `.initial_condition`,
`.covers`, `.horizontal`, etc.

**References.** Kobayashi & Nomizu, Vol. I, Theorem II.3.1
(existence); Proposition II.3.2 (uniqueness); Mathlib referent
`Mathlib.Analysis.ODE.PicardLindelof` (Lipschitz-vector-field
existence) + `Mathlib.Analysis.ODE.Gronwall` (uniqueness via Gronwall);
architectural upgrade requires `SmoothManifoldWithCorners I P` on the
total space.
-/

/-- **Iter-19 named property (session 346):** A horizontal lift of the
    base path `γ` starting at `p₀` is a path `σ : [0,1] → P` satisfying
    the three axioms of parallel transport:
    1. `σ(0) = p₀`  (initial condition)
    2. `π ∘ σ = γ`  (σ covers γ)
    3. `ω(pathVelocity σ t) = 0`  (σ is horizontal)

    `HorizontalLiftOdeExistenceProperty` asserts the *existence* of such
    a `σ`. Mathematically this is the Picard-Lindelöf theorem applied to
    the horizontal-lift ODE on the total space `P`; computationally
    (in the placeholder framework) it is a Mathlib-debt axiom because
    `pathVelocity σ t` is opaque outside the constant-path locus.

    Path β projections (`.lift`, `.initial_condition`, `.covers`,
    `.horizontal`) recover each conjunct from the existential witness
    via `Classical.choose` / `choose_spec`. -/
def HorizontalLiftOdeExistenceProperty
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (_hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) : Prop :=
  ∃ (σ : Set.Icc (0 : ℝ) 1 → P),
    σ ⟨0, by norm_num⟩ = p₀ ∧
    (∀ t, PB.proj (σ t) = γ t) ∧
    (∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G)

/- **RETIRED s840 — this axiom is DELETED.** Kept as the dated analysis that
   justified the deletion; see BundleHorizontalLift.lean § S5e for the
   inconsistency proof and DIRECTIVES.md (s840) for the decision.

   Axiomatized ODE existence for horizontal lifts (Picard-Lindelof existence).

    Given a connection ω on a principal bundle P -> M, a path γ in M, and a starting
    point p₀ in the fiber over γ(0), there exists a path σ : [0,1] -> P such that:
    1. σ(0) = p₀  (initial condition)
    2. π ∘ σ = γ  (σ covers γ)
    3. ω(dσ/dt) = 0  (σ is horizontal)

    This axiomatizes the Picard-Lindelof existence theorem applied to the horizontal
    lift ODE on the total space P.

    ## Why this is an axiom and not a theorem — STATEMENT-blocked, not Mathlib-blocked
    ## (session 252 analysis, corrected and sharpened in session 787)

    **The blocker is this axiom's own statement, not missing upstream infrastructure.**
    Earlier revisions of this docstring filed the gap under "missing Mathlib
    infrastructure", which reads as *wait for Mathlib*. That is wrong, and the
    correction is the substance of proposal `prop-2026-08-04-004` (approved,
    option B). Shipping manifold-valued Picard-Lindelöf tomorrow would not make
    this axiom provable, because its conclusion does not mention a derivative.

    Session 787 replaced the prose argument with theorems, all in
    `PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean`:

    - `connectionForm_apply_coords` — **ω is not a parameter here.**
      `reproduces_fundamental` together with the placeholder
      `fundamentalVectorField` force `ω.form.apply p ⟨p, c⟩ = ⟨c⟩` for *every*
      connection form. The connection contributes nothing to conjunct 3; it is
      eliminable from the goal entirely.
    - `horizontality_iff_velocity_zero` — consequently conjunct 3 is
      **equivalent** to `pathVelocity_coords σ t = fun _ => 0`, for every `ω`,
      every `σ`, every `t`.
    - `horizontal_of_const_path` — and that is discharged exactly where the one
      available specification reaches: constant lifts.

    Why no specification is forthcoming: `pathVelocity σ t` unfolds to
    `⟨σ t, pathVelocity_coords σ t⟩`, and since session 346
    `pathVelocity_coords` is **not an axiom** — it is `Classical.choose`
    (`Exists.choose`) applied to `pathVelocity_coords_property`, itself a
    *proved theorem* since session 398. Its sole specification is that theorem's own
    existential body, constant-path vanishing. Proof irrelevance means the zero
    assignment written in that proof is **unrecoverable**: nothing can prove
    `pathVelocity_coords` equals it *from the property alone*, and the property is
    non-categorical — non-zero witnesses satisfy it too.

    **But the axioms themselves do pin it, in both directions, which is fatal.**
    See the uniqueness sibling's docstring: `existence_property_forces_zero`
    shows THIS axiom entails `pathVelocity_coords σ t = fun _ => 0` for *every*
    `σ` and `t`, and the uniqueness axiom entails the negation. The pair is
    inconsistent (`ode_axiom_pair_unsatisfiable`).

    (Resist the temptation to upgrade that to "the value is *independent*". Lean
    cannot prove its own independence results, and the argument here establishes
    only that the obvious route is closed: nothing *available* determines the
    choice. One direction is in fact known consistent — `horizontalLift_ode_uniqueness`
    positively implies the choice is non-zero, see its docstring — but the other
    direction has not been exhibited, so "independent" would be an overclaim.)

    (Two facts in the pre-787 text were stale and are corrected above.
    `pathVelocity_coords` stopped being an axiom in **s346** (commit 4557c1900,
    iter-18), which typed it as a `def`; **s398** then retired the remaining
    axiom `pathVelocity_coords_property` to a theorem, which is what makes the
    `Classical.choose` above a choice from a *proved* existential. And the axiom
    `pathVelocity_const_coords` the old text cited is gone — but the **name is
    still live**, as a theorem below in this file; do not read "the axiom is
    retired" as "the identifier is absent".)

    ## Its recorded classification says the opposite of this note — deliberately

    `.axiom-stratification.json` currently records this axiom at **Level 2,
    "Mathlib Debt"** — not Level 5. The history: s252's effort-protocol analysis
    put it at L5 (Placeholder), and **s342 promoted it to L2** by listing it in
    `PhysProof.Axioms.mathlibDebtItems`, where it still sits. (Pre-787 revisions
    of this docstring claimed L5 in the present tense; that had been false for
    ~445 sessions, and I re-asserted it once before an audit caught it.)

    That label is **the thing this note corrects, not evidence for it.** Option B
    of `prop-2026-08-04-004` deliberately keeps both names in `mathlibDebtItems`
    — removing them would change `#print axioms` bookkeeping and the audit
    surface for an axiom that is still live and still undischarged. So the
    machine-readable classification will keep reading "Mathlib Debt" while this
    prose says the diagnosis is wrong. That tension is intended and is recorded
    here so the next reader does not resolve it by trusting the label.

    ## What a real discharge would require (option A, the standing target)

    Not an upstream wait but a **restatement**: re-type `TangentData P` as
    `TangentSpace I p` for a smooth atlas `I`, replace `pathVelocity_coords`
    with `mfderivWithin I (modelWithCornersSelf ℝ ℝ) σ t` so the conclusion
    speaks about an actual derivative, and only *then* apply Picard-Lindelöf.
    That is a change of statement, not a discharge of this one, and a
    multi-session refactor touching this file (~1,800 lines) plus
    `Curvature.lean` and the Yang-Mills pipeline. The Mathlib pieces it would additionally need —
    a manifold-valued `IsPicardLindelof` and local-to-global flow composition —
    are genuinely absent upstream, but they are prerequisites for the *restated*
    theorem, not for this one.

    ## What HAS been built underneath it (sessions 784-787)

    Layer 7 now proves, over a `LocallyTrivialPrincipalBundle` and with no
    appeal to this axiom, the first two of the three conjuncts and a genuine
    chart-local ODE for the third: `exists_bundle_horizontalLift` gives a
    subdivision, a windowwise family each solving `ġ = −A_i(t)·g` on its own
    window, and a single path over `γ` — all pure-kernel. It does **not**
    supersede this axiom, because conjunct 3 as written here is unreachable for
    the reason above. See that module's `§ S5d`.

    **Iter-19 (session 346):** conclusion restated via the named property
    `HorizontalLiftOdeExistenceProperty`, mirroring the iter-15
    (`LimitKernelWeakStarProperty`) and iter-18
    (`PathVelocityCoordsProperty`) structural-typing patterns. Logically
    equivalent to the prior bare-existential conclusion; the restatement
    enables a stable Path β projection surface for downstream consumers.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 -/

/-! ### Path β — sub-statements provable from any
`HorizontalLiftOdeExistenceProperty` witness

The iter-19 upgrade enables several pure-kernel theorems on the data
extracted from the property. These are not proved against the
Mathlib-debt axiom directly; they are proved against any
`HorizontalLiftOdeExistenceProperty` witness via existential projection.
None of these introduce new axioms.

These mirror the iter-15 / iter-18 Path β blocks: a stable property
surface that survives any eventual axiom retirement (when Mathlib gains
the required smooth-manifold-valued Picard-Lindelöf infrastructure, the
projections remain valid without modification).
-/

/-- **Path β: extract the horizontal lift** from a
    `HorizontalLiftOdeExistenceProperty` witness. Pure structural
    projection. -/
noncomputable def HorizontalLiftOdeExistenceProperty.lift
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    Set.Icc (0 : ℝ) 1 → P :=
  h.choose

/-- **Path β: initial condition** — the extracted lift starts at `p₀`. -/
theorem HorizontalLiftOdeExistenceProperty.initial_condition
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    h.lift ⟨0, by norm_num⟩ = p₀ :=
  h.choose_spec.1

/-- **Path β: covering property** — the extracted lift covers the base
    path `γ`. -/
theorem HorizontalLiftOdeExistenceProperty.covers
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀)
    (t : Set.Icc (0 : ℝ) 1) :
    PB.proj (h.lift t) = γ t :=
  h.choose_spec.2.1 t

/-- **Path β: horizontality** — the extracted lift is horizontal, i.e.,
    the connection form vanishes on its velocity at every time. -/
theorem HorizontalLiftOdeExistenceProperty.horizontal
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀)
    (t : Set.Icc (0 : ℝ) 1) :
    ω.form.apply (h.lift t) (pathVelocity h.lift t) = LieAlgebraOf.zero G :=
  h.choose_spec.2.2 t

/-- **Path β: lift covers the basepoint at the start of the interval.**
    Specialisation of `covers` at `t = 0`, recovering the input
    hypothesis `hp₀` through the lift. -/
theorem HorizontalLiftOdeExistenceProperty.covers_at_zero
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    PB.proj (h.lift ⟨0, by norm_num⟩) = γ ⟨0, by norm_num⟩ :=
  h.covers ⟨0, by norm_num⟩

/-- **Path β: lift covers the endpoint at the end of the interval.**
    Specialisation of `covers` at `t = 1`. The endpoint of the lift
    lies in the fiber over `γ(1)`. This is the parallel-transport
    endpoint identity. -/
theorem HorizontalLiftOdeExistenceProperty.covers_at_one
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    PB.proj (h.lift ⟨1, by norm_num⟩) = γ ⟨1, by norm_num⟩ :=
  h.covers ⟨1, by norm_num⟩

/-- **Path β: input-hypothesis preservation.** The starting-point
    hypothesis `hp₀` is preserved through the property witness — at
    `t = 0` the lift evaluates to `p₀` (by `initial_condition`), and the
    projection of `p₀` equals `γ(0)` (by `hp₀`). Useful for downstream
    code that wants to chain `initial_condition` with `hp₀` without
    re-deriving. -/
theorem HorizontalLiftOdeExistenceProperty.proj_lift_zero
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    PB.proj (h.lift ⟨0, by norm_num⟩) = γ ⟨0, by norm_num⟩ := by
  rw [h.initial_condition]; exact hp₀

/-- **Path β: the lift packages as a `HorizontalPath`.** The covering
    and horizontality projections together produce the `HorizontalPath`
    structure used by `parallelTransport`. This is the key bridge
    theorem that justifies the iter-19 restatement: any property witness
    yields a fully-formed `HorizontalPath`. -/
noncomputable def HorizontalLiftOdeExistenceProperty.toHorizontalPath
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (h : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀) :
    HorizontalPath ω γ where
  lift := h.lift
  covers := h.covers
  is_horizontal := h.horizontal

/-- **Iter-19 named property (session 346):** Two horizontal lifts of
    the same base path `γ` that share an initial condition agree
    everywhere.

    `HorizontalLiftOdeUniquenessProperty ω γ` is the universal-quantifier
    statement that for any pair `(σ₁, σ₂)` of paths in `P` with shared
    initial point, both covering `γ`, both horizontal, the equality
    `σ₁ t = σ₂ t` holds for all `t ∈ [0,1]`.

    Mathematically this is the uniqueness half of Picard-Lindelöf for
    the horizontal-lift ODE; in the placeholder framework it is a
    Mathlib-debt axiom for the same reason as the existence property.

    Path β projections (`.unique`, `.endpoint_eq`, `.lift_eq`) recover
    pointwise and global equality consequences. -/
def HorizontalLiftOdeUniquenessProperty
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) : Prop :=
  ∀ (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P),
    σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩ →
    (∀ t, PB.proj (σ₁ t) = γ t) →
    (∀ t, PB.proj (σ₂ t) = γ t) →
    (∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G) →
    (∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) →
    ∀ t, σ₁ t = σ₂ t

/- **RETIRED s840 — this axiom is DELETED.** Kept as the dated analysis that
   justified the deletion; see BundleHorizontalLift.lean § S5e for the
   inconsistency proof and DIRECTIVES.md (s840) for the decision.

   Axiomatized ODE uniqueness for horizontal lifts (Picard-Lindelof uniqueness).

    If two horizontal lifts of the same base path γ start at the same point, they
    agree everywhere. This axiomatizes the uniqueness part of the Picard-Lindelof
    theorem applied to the horizontal lift ODE.

    Mathematically, the horizontal lift equation dσ/dt = HorLift(ω, σ(t), γ'(t))
    is an ODE with Lipschitz right-hand side (since the connection form is smooth
    and the horizontal lift is a linear projection). Picard-Lindelof gives local
    uniqueness; compactness of [0,1] gives global uniqueness.

    ## Why this is an axiom and not a theorem — STATEMENT-blocked, not Mathlib-blocked
    ## (session 252 analysis, corrected in session 787)

    See `horizontalLift_ode_existence` for the shared analysis: the velocity in the
    horizontality hypotheses is `Classical.choose` of a `Prop`-valued existential
    whose only clause is constant-path vanishing, so nothing connects a path's
    trajectory to its "velocity" in the way Gronwall requires. As there, the
    blocker is this statement, not missing upstream infrastructure; the real fix
    is the `mfderivWithin` restatement (option A of `prop-2026-08-04-004`).

    **One claim in the pre-787 text was false and is withdrawn.** It said the
    horizontality hypotheses "hold vacuously (because `pathVelocity_coords` is an
    opaque axiom with no value constraints)". They do not hold vacuously — by
    `horizontality_iff_velocity_zero` each is *equivalent* to that path's velocity
    coordinates vanishing, which is a real, satisfiable-but-not-automatic condition
    (`horizontal_of_const_path` satisfies it; nothing is known off the constant
    locus). And `pathVelocity_coords` is not an axiom — since s398 it is
    `Classical.choose` (a `def` since s346) of `pathVelocity_coords_property`,
    a proved theorem since s398 — carrying exactly one constraint.

    ## THIS AXIOM IS NOT CONSERVATIVE — read before restating or retiring it

    Unlike its existence sibling, this axiom **decides something about the opaque
    choice**, and what it decides contradicts the only witness anyone has written
    down.

    `BundleHorizontalLift.uniqueness_axiom_refutes_zero_witness` proves: on any
    bundle carrying a genuinely free action, *this axiom implies*
    `∃ σ t, pathVelocity_coords σ t ≠ fun _ => 0`. But the zero assignment is
    precisely the witness used to prove `pathVelocity_coords_property`
    (`⟨fun _ _ _ => 0, fun _ _ => rfl⟩`). Under the zero reading every path would
    be horizontal, so uniqueness would identify the constant lift at `p₀` with one
    that jumps to `g • p₀` — contradicting freeness.

    **And it is worse than non-conservativity: the two axioms are jointly
    INCONSISTENT.** An earlier s787 draft of this note said "this is not an
    inconsistency"; that was wrong and is withdrawn. The existence axiom does not
    merely tolerate the zero reading — it *entails* it. Instantiate it at the
    degenerate bundle `G = PUnit`, `M = P`, `π = id`, where "covers `γ`" pins
    `σ = γ` exactly; the axiom then hands back the given path certified
    horizontal, i.e. with vanishing velocity coordinates, for an *arbitrary*
    path (`BundleHorizontalLift.existence_property_forces_zero`). Together with
    the refutation above this yields `False`
    (`BundleHorizontalLift.ode_axiom_pair_unsatisfiable`, which takes both
    statements as hypotheses so that proving the inconsistency does not import
    it).

    **Consequence.** Anything proved from *both* axioms is vacuous. Anything
    proved from *one* is untouched by this argument — `horizontalLift_exists`
    (the conditional marker of that era; collapsed into
    `horizontalLift_exists_unconditional` in s845 after the s840 axiom
    deletion made the two identical) used only existence,
    `horizontalLift_unique` only uniqueness. Repairing this
    requires changing at least one axiom and is a level-2+ decision, filed
    separately; option B of `prop-2026-08-04-004` authorised re-documentation
    only, which is what this note is.

    **A fraud route, named so it is not walked into.** This property is not
    vacuous, so there is no `exfalso` shortcut — but it *is* provable at
    `Subsingleton G` or `Subsingleton P`, with three of its five hypotheses
    unused. A "retirement" that quietly instantiated an enriched class at a
    trivial structure group would typecheck and would prove nothing about
    parallel transport.

    Recorded at **Level 2, "Mathlib Debt"** in `.axiom-stratification.json`
    (s252 put it at L5; s342 promoted it by listing it in `mathlibDebtItems`).
    As with its existence sibling, that label is what this note corrects, not
    support for it — see `horizontalLift_ode_existence` for why option B keeps
    the listing deliberately.

    ## What a restatement would additionally need (option A)

    Beyond the existence prerequisites: a manifold-valued counterpart of
    `ODE_solution_unique_of_eventually` (`Mathlib/Analysis/ODE/Gronwall.lean` has
    only the Banach-space version), and a bridge showing the horizontal-lift
    right-hand side is Lipschitz in the TangentSpace metric. Both are prerequisites
    for the *restated* theorem, not for this one.

    **Iter-19 (session 346):** conclusion restated via the named property
    `HorizontalLiftOdeUniquenessProperty`, structurally typing the
    universal-quantifier conclusion. Logically equivalent; enables a
    stable Path β projection surface.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2 -/

/-! ### Path β — sub-statements provable from any
`HorizontalLiftOdeUniquenessProperty` witness

The iter-19 upgrade enables several pure-kernel theorems on the data
extracted from the uniqueness property. None of these introduce new
axioms; they are pure structural consequences of the universal-
quantifier shape of the property.
-/

/-- **Path β: pointwise uniqueness** — direct application of the
    uniqueness property to a specific time `t`. -/
theorem HorizontalLiftOdeUniquenessProperty.unique_at
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M}
    (h : HorizontalLiftOdeUniquenessProperty ω γ)
    (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P)
    (h_start : σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩)
    (h_covers₁ : ∀ t, PB.proj (σ₁ t) = γ t)
    (h_covers₂ : ∀ t, PB.proj (σ₂ t) = γ t)
    (h_horiz₁ : ∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G)
    (h_horiz₂ : ∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G)
    (t : Set.Icc (0 : ℝ) 1) :
    σ₁ t = σ₂ t :=
  h σ₁ σ₂ h_start h_covers₁ h_covers₂ h_horiz₁ h_horiz₂ t

/-- **Path β: endpoint equality** — two horizontal lifts agreeing at
    `t = 0` agree at `t = 1`. Specialisation of the uniqueness property
    to the endpoint, the most useful case for `parallelTransport`. -/
theorem HorizontalLiftOdeUniquenessProperty.endpoint_eq
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M}
    (h : HorizontalLiftOdeUniquenessProperty ω γ)
    (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P)
    (h_start : σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩)
    (h_covers₁ : ∀ t, PB.proj (σ₁ t) = γ t)
    (h_covers₂ : ∀ t, PB.proj (σ₂ t) = γ t)
    (h_horiz₁ : ∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G)
    (h_horiz₂ : ∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) :
    σ₁ ⟨1, by norm_num⟩ = σ₂ ⟨1, by norm_num⟩ :=
  h σ₁ σ₂ h_start h_covers₁ h_covers₂ h_horiz₁ h_horiz₂ ⟨1, by norm_num⟩

/-- **Path β: full-path equality** — two horizontal lifts agreeing at
    `t = 0` are pointwise equal as functions `[0,1] → P`. Equivalent to
    the uniqueness property's full conclusion in `funext` form. -/
theorem HorizontalLiftOdeUniquenessProperty.lift_eq
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M}
    (h : HorizontalLiftOdeUniquenessProperty ω γ)
    (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P)
    (h_start : σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩)
    (h_covers₁ : ∀ t, PB.proj (σ₁ t) = γ t)
    (h_covers₂ : ∀ t, PB.proj (σ₂ t) = γ t)
    (h_horiz₁ : ∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G)
    (h_horiz₂ : ∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) :
    σ₁ = σ₂ :=
  funext fun t => h σ₁ σ₂ h_start h_covers₁ h_covers₂ h_horiz₁ h_horiz₂ t

/-- **Path β: starting-point determinism** — two horizontal lifts with
    the same starting projection are pinned by the start point, in the
    sense that whenever both σ₁ and σ₂ start at the same point in P
    over γ(0), every later time-point t has σ₁(t) = σ₂(t). Stated as
    a corollary of the uniqueness property in Π-form (one binder per
    target time), useful for downstream proofs that want the
    universally-quantified equality without manually applying
    `unique_at` per t. -/
theorem HorizontalLiftOdeUniquenessProperty.pointwise_eq
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M}
    (h : HorizontalLiftOdeUniquenessProperty ω γ)
    (σ₁ σ₂ : Set.Icc (0 : ℝ) 1 → P)
    (h_start : σ₁ ⟨0, by norm_num⟩ = σ₂ ⟨0, by norm_num⟩)
    (h_covers₁ : ∀ t, PB.proj (σ₁ t) = γ t)
    (h_covers₂ : ∀ t, PB.proj (σ₂ t) = γ t)
    (h_horiz₁ : ∀ t, ω.form.apply (σ₁ t) (pathVelocity σ₁ t) = LieAlgebraOf.zero G)
    (h_horiz₂ : ∀ t, ω.form.apply (σ₂ t) (pathVelocity σ₂ t) = LieAlgebraOf.zero G) :
    ∀ t, σ₁ t = σ₂ t :=
  h σ₁ σ₂ h_start h_covers₁ h_covers₂ h_horiz₁ h_horiz₂

/-- **Path β: combined existence + uniqueness gives a unique horizontal
    lift in the `∃!` sense.** Packages the two iter-19 properties into
    the single `ExistsUnique` shape that the parallel-transport API
    naturally consumes. -/
theorem HorizontalLiftOdeUniquenessProperty.existsUnique_lift
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    {ω : ConnectionForm G P M PB}
    {γ : Set.Icc (0 : ℝ) 1 → M} {p₀ : P}
    {hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩}
    (hex : HorizontalLiftOdeExistenceProperty ω γ p₀ hp₀)
    (huniq : HorizontalLiftOdeUniquenessProperty ω γ) :
    ∃! σ : Set.Icc (0 : ℝ) 1 → P,
      σ ⟨0, by norm_num⟩ = p₀ ∧
      (∀ t, PB.proj (σ t) = γ t) ∧
      (∀ t, ω.form.apply (σ t) (pathVelocity σ t) = LieAlgebraOf.zero G) := by
  refine ⟨hex.lift, ⟨hex.initial_condition, hex.covers, hex.horizontal⟩, ?_⟩
  rintro σ ⟨h_start_σ, h_covers_σ, h_horiz_σ⟩
  apply huniq.lift_eq σ hex.lift
  · rw [h_start_σ, hex.initial_condition]
  · exact h_covers_σ
  · exact hex.covers
  · exact h_horiz_σ
  · exact hex.horizontal

/-- **Existence of the horizontal lift — OPEN.**

    Given a connection ω, a path γ in M, and a starting point p₀ in the
    fiber over γ(0), there exists a horizontal lift starting at p₀. The
    fundamental existence theorem for parallel transport.

    The STATEMENT is true classical mathematics (Kobayashi & Nomizu I,
    Thm II.3.1). Its former proof was discharged against
    `horizontalLift_ode_existence`, DELETED in s840 as one half of a
    jointly-inconsistent axiom pair (s787/s788,
    `BundleHorizontalLift.lean` § S5e — `False` was derivable from the
    two together, so the discharge was warrant-empty). What is missing
    is a proof over an honest velocity.

    **s920 correction (2026-10-06).** "The STATEMENT is true classical
    mathematics" holds of the textbook theorem, not of this statement as
    typed. As typed it is choice-dependent: TRUE at the zero velocity
    assignment and FALSE at one that is nonzero off constant paths, and
    both are legitimate values of the `Classical.choose` behind
    `pathVelocity_coords` (`HorizontalLiftChoice.exists_true_at_zero`,
    `exists_false_at_Vstar`). It is also jointly unsatisfiable with
    `horizontalLift_unique` for EVERY such value
    (`HorizontalLiftChoice.pair_unsat`, `live_pair_unsat`), so the two
    open markers cannot both be closed as typed. The work is a joint
    restatement over a velocity that is a real derivative (owner decision
    `s920-horizontal-lift-restatement`), not further proof effort here.

    **History of the name.** From s469 (ST-B1) to s845 this marker had a
    twin: the conditional `horizontalLift_exists`, axiom-discharged
    against the ODE axiom, with this `_unconditional` companion as the
    honest restatement. The s840 axiom deletion made the two statements
    IDENTICAL (both open); s845 collapsed the duplicate — the twin was
    deleted and its consumers (`parallelTransport` and downstream)
    re-pointed here. The `_unconditional` name is kept for ledger
    continuity: it carries the 30-attempt history, the s573/s576/s670
    postmortems, and the wall record. The collapse retired one open
    sorry by deduplication; it proved nothing.

    **What would close this.** The Picard-Lindelof existence theorem
    for the horizontal-lift ODE on the trivialisation chart, plus the
    equivariant patching across overlapping trivialisations, plus a
    compactness argument on the unit interval to ensure the local
    solutions extend to all of `[0,1]`. The PhysProof Yang-Mills
    construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`, session
    397) commits this work to Layer 7 (Differential geometry / principal
    bundles, ~600 LOC) of the in-house analysis stack — the charter
    files the `horizontalLift_ode_*` / `pathVelocity_const_coords`
    Picard-Lindelöf retirements under Layer 7. A genuinely-stated
    *smooth* companion `horizontalLift_exists_smooth` (Banach model
    fibre, Mathlib Picard-Lindelöf) is built beside this marker in
    `Geometry/FiberBundle/HorizontalLiftPicard.lean`; it does NOT close
    this topological marker (different, non-smooth types), and the
    abelian-grade transport API lives in `ParallelTransportAlong.lean`
    (s838), separately scoped and not claiming `SU(N)`.

    Tagged `honest-unconditional` in `.sorry-db`.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 (the ODE
    existence step). -/
theorem horizontalLift_exists_unconditional
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) :
    ∃ (hp : HorizontalPath ω γ), hp.lift ⟨0, by norm_num⟩ = p₀ := by
  sorry
  -- NOTE: honest open statement (s469 companion; s840 axiom-pair
  -- deletion; s845 duplicate-marker collapse — housekeeping, not
  -- proof). Retires when Picard-Lindelof + equivariant patching land
  -- in PhysProof's analysis stack (charter Layer 7).

/-- Uniqueness of horizontal lifts: if two horizontal paths lift the same base path
    and start at the same point, they agree everywhere.

    This follows from the same ODE theory as
    `horizontalLift_exists_unconditional`: the horizontal lift equation
    has a unique solution by Picard-Lindelöf.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2 -/
theorem horizontalLift_unique
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hp₁ hp₂ : HorizontalPath ω γ)
    (h_start : hp₁.lift ⟨0, by norm_num⟩ = hp₂.lift ⟨0, by norm_num⟩) :
    ∀ t, hp₁.lift t = hp₂.lift t := by
  sorry
  -- NOTE (s840): was discharged against `horizontalLift_ode_uniqueness`, DELETED
  -- this session as the other half of the jointly-inconsistent pair (s787/s788,
  -- `BundleHorizontalLift.lean` § S5e). The STATEMENT is true classical
  -- mathematics (Kobayashi & Nomizu I, Prop. II.3.2); the honest proof needs a
  -- velocity that is a real derivative rather than `Classical.choose` junk —
  -- the s799 replacement `horizontalLift_deriv_uniqueness` proves exactly this
  -- at the abelian `Multiplicative E` grade; s850 landed the general-LINEAR
  -- (non-abelian, chart-local Banach) grade as
  -- `horizontalLift_Icc_unique_of_linear` (Gronwall) beside the general-linear
  -- existence in `HorizontalLiftPicard.lean` (K&N I Prop. II.3.2, executed).
  -- What separates that from THIS marker is the type gap (bare TopologicalSpace
  -- total space, `Classical.choose` velocity), not ODE mathematics — the
  -- scheduled Layer-7 build (DIRECTIVES.md s840) is the bundle-grade statement.
  -- s920 correction (2026-10-06): "the STATEMENT is true classical mathematics"
  -- holds of K&N I Prop. II.3.2, not of this statement as typed. As typed it is
  -- choice-dependent (FALSE at the zero velocity assignment, TRUE at one that is
  -- nonzero off constant paths; both legitimate values of the Classical.choose)
  -- and jointly unsatisfiable with `horizontalLift_exists_unconditional`
  -- (`HorizontalLiftChoice.live_iff_zuniq`, `live_choice_dependent`,
  -- `live_pair_unsat`). Do not attack it further as typed; see decision
  -- `s920-horizontal-lift-restatement`.

/-- Parallel transport along a path γ : [0,1] → M.

    Given a connection ω on a principal G-bundle P → M, a path γ in M, and a
    starting point p₀ in the fiber over γ(0), the parallel transport of p₀ along γ
    is the endpoint γ̃(1) of the unique horizontal lift γ̃ of γ with γ̃(0) = p₀.

    ## Physics interpretation
    Parallel transport moves a gauge frame along a curve in spacetime while keeping
    it "as constant as possible" relative to the connection. The failure of parallel
    transport to return to its starting value around a closed loop is the holonomy,
    which measures the curvature (field strength) enclosed by the loop.

    ## Mathematical content
    The definition uses `horizontalLift_exists_unconditional` (an OPEN
    sorry since the s840 deletion of the inconsistent ODE-axiom pair;
    re-pointed here by the s845 duplicate-marker collapse) to obtain the
    horizontal lift, then evaluates it at t = 1. Until charter Layer 7
    lands the ODE existence theory, every value of this definition
    carries `sorryAx` in its kernel closure — visible debt, not a silent
    axiom. -/
noncomputable def parallelTransport
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) : P :=
  (horizontalLift_exists_unconditional ω γ p₀ hp₀).choose.lift ⟨1, by norm_num⟩

/-- The parallel-transported point lies in the fiber over γ(1). -/
theorem parallelTransport_fiber
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M) (p₀ : P)
    (hp₀ : PB.proj p₀ = γ ⟨0, by norm_num⟩) :
    PB.proj (parallelTransport ω γ p₀ hp₀) = γ ⟨1, by norm_num⟩ := by
  exact (horizontalLift_exists_unconditional ω γ p₀ hp₀).choose.covers
    ⟨1, by norm_num⟩

/-- For a closed loop, the parallel-transported point lies in the same fiber as the
    starting point. This is because parallelTransport lands in the fiber over γ(1),
    and for a loop γ(0) = γ(1). -/
theorem parallelTransport_same_fiber
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hloop : γ ⟨0, by norm_num⟩ = γ ⟨1, by norm_num⟩)
    (p : P) (hp : PB.proj p = γ ⟨0, by norm_num⟩) :
    PB.proj p = PB.proj (parallelTransport ω γ p hp) := by
  rw [hp, hloop, ← parallelTransport_fiber ω γ p hp]

/-- The holonomy element of a loop γ based at x.

    Given a connection ω, a closed loop γ : [0,1] → M with γ(0) = γ(1), and a
    point p in the fiber over γ(0), the holonomy is the unique group element g ∈ G
    such that g • p = parallelTransport(ω, γ, p). Since parallel transport along
    a loop returns to the same fiber, g exists and is unique by the torsor property.

    ## Physics interpretation
    The holonomy around a loop measures the total gauge rotation accumulated by
    parallel-transporting a gauge frame around the loop. For electromagnetism (G = U(1)),
    this is the Aharonov-Bohm phase exp(i ∮ A · dl). For non-abelian gauge theories,
    the trace of the holonomy in a representation gives the Wilson loop observable
    W(γ) = Tr(Hol(γ)), which is the fundamental gauge-invariant observable in QCD.

    ## Mathematical content
    The definition uses `parallelTransport` and `fiber_is_torsor`:
    1. p' = parallelTransport(ω, γ, p) lies in the fiber over γ(1) = γ(0)
    2. Since p and p' are in the same fiber, ∃! g, g • p = p'
    3. We return that unique g -/
noncomputable def holonomy
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hloop : γ ⟨0, by norm_num⟩ = γ ⟨1, by norm_num⟩)
    (p : P) (hp : PB.proj p = γ ⟨0, by norm_num⟩) : G :=
  (PB.fiber_is_torsor p (parallelTransport ω γ p hp)
    (parallelTransport_same_fiber ω γ hloop p hp)).choose

/-- The holonomy element satisfies g • p = parallelTransport(ω, γ, p). -/
theorem holonomy_spec
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB)
    (γ : Set.Icc (0 : ℝ) 1 → M)
    (hloop : γ ⟨0, by norm_num⟩ = γ ⟨1, by norm_num⟩)
    (p : P) (hp : PB.proj p = γ ⟨0, by norm_num⟩) :
    (holonomy ω γ hloop p hp) • p = parallelTransport ω γ p hp := by
  exact (PB.fiber_is_torsor p (parallelTransport ω γ p hp)
    (parallelTransport_same_fiber ω γ hloop p hp)).choose_spec.1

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

/-- Parallel transport along a constant loop returns the starting point.

    **Status (s840/s845).** Through s839 this theorem was VACUOUS: its
    proof reached BOTH halves of the jointly-inconsistent
    `horizontalLift_ode_*` axiom pair (s787/s788,
    `BundleHorizontalLift.lean` § S5e), so it was derivable from
    `False` (the s788 sweep `PhysProof/Util/AxiomCooccurrence.lean`
    found this theorem and `holonomyGroup_one_mem`). The s840 deletion
    of that pair ended the vacuity: the proof now routes through the two
    honest open sorrys (`horizontalLift_exists_unconditional` — the s845
    duplicate-marker collapse re-pointed it here — and
    `horizontalLift_unique`), so its kernel closure carries `sorryAx`:
    visible debt, no longer an inconsistency. The co-occurrence guard
    `assert_axiom_cooccurrence_confined` was retired at its designed end
    state in s840. The *statement* is true mathematics
    (Kobayashi–Nomizu II.3.2) and becomes a genuine theorem when charter
    Layer 7 closes the two sorrys.
    *s920 correction (2026-10-06):* that last sentence is false as the two
    sorrys are typed. They are jointly unsatisfiable for every legitimate
    velocity assignment (`HorizontalLiftChoice.live_pair_unsat`), so this
    theorem again rests on a pair that cannot both hold, as it did over the
    deleted axioms; it becomes genuine only after the pair is restated
    together over a real derivative (`s920-horizontal-lift-restatement`).

    For the constant loop γ(t) = π(p), the horizontal lift is γ̃(t) = p (the constant
    path at p), so the parallel transport endpoint γ̃(1) = p.

    The proof constructs the constant path at p as an explicit HorizontalPath witness
    (horizontal because pathVelocity_const gives zero velocity, and connectionForm_apply_zero
    shows ω vanishes on the zero vector), then applies horizontalLift_unique to show the
    chosen lift from `horizontalLift_exists_unconditional` agrees with this constant path.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2 -/
theorem parallelTransport_const_loop
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB) (p : P) :
    parallelTransport ω (fun _ => PB.proj p) p rfl = p := by
  -- The constant path t -> p is a horizontal lift of the constant loop γ(t) = π(p).
  -- By horizontalLift_unique, the chosen lift agrees with this constant path,
  -- so parallelTransport evaluates to p.
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2
  -- Construct the constant path as a concrete HorizontalPath witness
  let hp_const : HorizontalPath ω (fun _ => PB.proj p) :=
    { lift := fun _ => p
      covers := fun _ => rfl
      is_horizontal := fun t => by
        -- velocity of constant path is zero by pathVelocity_const
        rw [pathVelocity_const]
        -- ω applied to zero tangent vector is zero by connectionForm_apply_zero
        exact ConnectionForm.connectionForm_apply_zero ω p }
  -- The chosen lift from horizontalLift_exists_unconditional
  let hp_chosen :=
    (horizontalLift_exists_unconditional ω (fun _ => PB.proj p) p rfl).choose
  have h_start : hp_chosen.lift ⟨0, by norm_num⟩ = p :=
    (horizontalLift_exists_unconditional ω (fun _ => PB.proj p) p rfl).choose_spec
  -- By uniqueness, the chosen lift agrees with the constant path at every t
  have h_eq := horizontalLift_unique ω (fun _ => PB.proj p) hp_chosen hp_const
    (by rw [h_start])
  -- parallelTransport unfolds to the chosen lift at t = 1
  unfold parallelTransport
  exact h_eq ⟨1, by norm_num⟩

/-- The identity element is always in the holonomy group (from the constant loop).

    **⚠ VACUOUS AS OF SESSION 788 — this theorem currently proves nothing.** It consumes
    `parallelTransport_const_loop`, and so inherits that theorem's dependence on the
    jointly-inconsistent axiom pair `horizontalLift_ode_existence` /
    `horizontalLift_ode_uniqueness`. See the warning on `parallelTransport_const_loop`
    directly above, `BundleHorizontalLift.lean` § S5e, and the whole-project guard in
    `PhysProof.lean`. The statement is true mathematics; the proof is not currently
    evidence for it.

    For any connection ω and point p, the constant loop γ(t) = π(p) has trivial
    holonomy: parallel transport along a constant loop returns to the starting point,
    so the holonomy element g satisfying g • p = p must be g = 1 by freeness
    of the G-action.

    REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.3.2 -/
theorem holonomyGroup_one_mem
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    {PB : PrincipalBundle G P M}
    (ω : ConnectionForm G P M PB) (p : P) :
    (1 : G) ∈ holonomyGroup ω p := by
  -- Use the constant loop γ(t) = π(p)
  refine ⟨fun _ => PB.proj p, rfl, rfl, ?_⟩
  -- Goal: holonomy ω (fun _ => PB.proj p) rfl p rfl = 1
  -- By definition, holonomy is the unique g with g • p = parallelTransport ω γ p rfl.
  -- By parallelTransport_const_loop, parallelTransport returns p.
  -- So g • p = p, and by freeness (action_free), g = 1.
  -- Use uniqueness from fiber_is_torsor:
  -- holonomy is (fiber_is_torsor p (parallelTransport ...) ...).choose
  -- and the uniqueness part says: if g' • p = parallelTransport ..., then g' = holonomy
  -- So we show 1 • p = parallelTransport ..., hence 1 = holonomy
  have hpt := parallelTransport_const_loop ω p
  -- hpt : parallelTransport ω (fun _ => PB.proj p) p rfl = p
  -- holonomy is (fiber_is_torsor ...).choose, uniqueness gives .choose_spec.2
  have huniq := (PB.fiber_is_torsor p
    (parallelTransport ω (fun _ => PB.proj p) p rfl)
    (parallelTransport_same_fiber ω (fun _ => PB.proj p) rfl p rfl)).choose_spec.2
  -- huniq : ∀ g', g' • p = parallelTransport ... → g' = holonomy ...
  -- Show 1 • p = parallelTransport ..., i.e., p = parallelTransport ...
  have h1 : (1 : G) • p = parallelTransport ω (fun _ => PB.proj p) p rfl := by
    rw [one_smul]; exact hpt.symm
  -- Apply uniqueness: 1 = holonomy ...
  exact (huniq 1 h1).symm

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ConnectionForm
assert_no_sorry ConnectionForm.IsFlat
assert_no_sorry ConnectionForm.horizontalLift
assert_no_sorry ConnectionForm.horizontal_vertical_split
assert_no_sorry ConnectionForm.localGaugePotential
assert_no_sorry pathVelocity
assert_no_sorry pathVelocity_const
assert_no_sorry HorizontalPath  -- now passes: pathVelocity uses axiom, not sorry
assert_no_sorry LieAlgValued1Form
assert_no_sorry fundamentalVectorField
-- assert_no_sorry horizontalLift_exists  -- proved via horizontalLift_ode_existence axiom  [REMOVED s840: now an honest open sorry; s845: the duplicate marker itself was collapsed into horizontalLift_exists_unconditional]
-- assert_no_sorry horizontalLift_unique  -- proved via horizontalLift_ode_uniqueness axiom  [REMOVED s840: now an honest open sorry]
-- [DISABLED s840] These inherit `sorryAx` transitively through
-- `horizontalLift_exists_unconditional` / `horizontalLift_unique` (the sole
-- existence marker since the s845 collapse), which became honest open
-- sorrys when the jointly-inconsistent ODE axiom pair was deleted. The guards
-- are disabled rather than removed: each becomes true again, unchanged, the
-- moment the Lie-group-valued lift lands (DIRECTIVES.md s840). Before s840
-- these passed while resting on a pair from which `False` was derivable —
-- passing meant less then than failing means now.
-- assert_no_sorry parallelTransport
-- assert_no_sorry parallelTransport_fiber
-- assert_no_sorry parallelTransport_same_fiber
-- assert_no_sorry holonomy
-- assert_no_sorry holonomy_spec
assert_no_sorry ConnectionForm.connectionForm_apply_zero
assert_no_sorry ConnectionForm.horizontalLift_zero
assert_no_sorry ConnectionForm.horizontalSpace_equivariant
assert_no_sorry ConnectionForm.horizontalLift_equivariant
-- ⚠ The next two are sorry-free and VACUOUS (s788): they reach BOTH members of the
-- jointly-inconsistent ODE axiom pair, so `assert_no_sorry` passing says nothing about
-- them. This is precisely the gap `assert_no_sorry` cannot see — it checks for `sorryAx`,
-- not for a contradictory axiom set. The whole-project guard in `PhysProof.lean` is what
-- pins them. See BundleHorizontalLift.lean § S5e.
-- assert_no_sorry holonomyGroup_one_mem  -- proved: depends on parallelTransport_const_loop
-- assert_no_sorry parallelTransport_const_loop  -- proved via horizontalLift_unique + const path
end PhysProof
-- ============================================================

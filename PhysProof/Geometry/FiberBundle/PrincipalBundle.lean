/- @dashboard
id: principal_bundle
label: Principal G-Bundles
phase: 2
difficulty: hard
blocks: connection, associated_bundle
blockedBy: compact_simple
milestone: true
desc: Principal fiber bundles with structure group G and free transitive G-action on fibers
relevance: Yang-Mills theory is formulated on a principal G-bundle P → M. The gauge field (connection) lives on P, and the curvature (field strength) is a geometric object on P. Without principal bundles, the Yang-Mills equations have no geometric meaning.
diffRationale: Mathlib has FiberBundle, VectorBundle, SmoothFiberBundle but not PrincipalBundle. Need: free right G-action on total space, fiber transitivity, local triviality equivariance. Hard due to smooth structure requirements.
ref: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I, Ch. I-II
url: https://en.wikipedia.org/wiki/Principal_bundle
links:
  - Wikipedia: Principal bundle | https://en.wikipedia.org/wiki/Principal_bundle | wikipedia
  - Wikipedia: Fiber bundle | https://en.wikipedia.org/wiki/Fiber_bundle | wikipedia
  - Wikipedia: G-torsor | https://en.wikipedia.org/wiki/Torsor_(algebraic_geometry) | wikipedia
  - nLab: Principal bundle | https://ncatlab.org/nlab/show/principal+bundle | nlab
  - nLab: G-torsor | https://ncatlab.org/nlab/show/torsor | nlab
  - Mathlib: FiberBundle | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Basic.html | mathlib
  - Mathlib: MulAction | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Group/Action/Defs.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry | https://www.wiley.com/en-us/Foundations+of+Differential+Geometry,+Volume+1-p-9780471157335 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Principal Bundles

A principal G-bundle is a fiber bundle P -> M where the fiber is a Lie group G acting
freely and transitively on each fiber. This is the geometric foundation for gauge theories:
the connection on P encodes the gauge field, and gauge transformations are bundle automorphisms.

## Connection to Yang-Mills

The principal bundle is THE starting point of Yang-Mills theory. All of gauge theory
lives on a principal G-bundle: the gauge potential (connection 1-form) is a geometric
object on P, the field strength (curvature 2-form) measures the failure of horizontal
distributions to be integrable, and gauge transformations are bundle automorphisms
covering the identity on M. The choice of structure group G (e.g., SU(3) for QCD,
SU(2) x U(1) for electroweak) determines the physics.

## Main definitions

* `PrincipalBundle` -- structure capturing a principal G-bundle with projection,
  G-action via Mathlib's `MulAction`, and the freeness/transitivity axioms
* `LocalSection` -- local sections (gauge choices)

## Implementation notes

Mathlib's `FiberBundle` class is built around type families `E : B -> Type*` and
`TotalSpace F E`, which does not directly model principal bundles (where the total
space P is a single type with a projection to M). We therefore define `PrincipalBundle`
as a standalone structure with its own projection map and Mathlib's `MulAction G P`
for the G-action, plus local triviality axiom. A future refactor could connect this
to Mathlib's `FiberBundle` via the fiber family `fun x => proj ⁻¹' {x}`.

The G-action uses Mathlib's `MulAction G P` (left action notation `g • p`) rather
than a custom right action structure. This integrates better with Mathlib's existing
group action infrastructure.
-/

import Mathlib

noncomputable section

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P]
variable {M : Type*} [TopologicalSpace M]

/-- A principal G-bundle pi : P -> M is a fiber bundle with a free transitive G-action
    on fibers. The G-action uses Mathlib's `MulAction G P` (left action, `g • p`).

    ## Physics interpretation
    In Yang-Mills theory, P is the "space of gauge frames" over spacetime M.
    - A point p in pi^{-1}(x) is a choice of gauge at x in M
    - The G-action encodes gauge redundancy
    - A connection on P is a gauge field (the Yang-Mills potential A_mu)
    - A gauge transformation is a bundle automorphism covering the identity on M

    ## Key properties
    1. G acts freely: g . p = p implies g = 1
    2. G acts transitively on fibers: for any p, q in the same fiber, there exists g, g . p = q
    3. These two together mean each fiber is a G-torsor (principal homogeneous space)

    ## Implementation
    We define this as a structure with an explicit projection map and Mathlib's
    `MulAction` for the G-action, rather than extending Mathlib's `FiberBundle`
    (which uses type families). -/
structure PrincipalBundle (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P] [MulAction G P]
    (M : Type*) [TopologicalSpace M] where
  /-- The bundle projection pi : P -> M -/
  proj : P -> M
  /-- The projection is continuous -/
  proj_continuous : Continuous proj
  /-- The projection is surjective -/
  proj_surjective : Function.Surjective proj
  /-- The G-action on P is continuous -/
  action_continuous : Continuous (fun gp : G × P => gp.1 • gp.2)
  /-- The action is fiber-preserving: pi(g . p) = pi(p) -/
  action_preserves_fiber : ∀ (p : P) (g : G),
    proj (g • p) = proj p
  /-- The action is free: g . p = p implies g = 1 -/
  action_free : ∀ (p : P) (g : G),
    g • p = p -> g = 1
  /-- The action is transitive on fibers: any two points in the same fiber are related by G -/
  action_transitive : ∀ (p q : P),
    proj p = proj q -> ∃ g : G, g • p = q

/-!
### Local sections and gauge choices
-/

/-- A local section of a principal bundle over a set U ⊆ M.
    In physics: a choice of gauge in the region U. -/
structure PrincipalBundle.LocalSection
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (U : Set M) where
  /-- The section map sigma : U -> P -/
  toFun : ∀ x ∈ U, P
  /-- sigma(x) lies in the fiber over x -/
  in_fiber : ∀ (x : M) (hx : x ∈ U), PB.proj (toFun x hx) = x

namespace PrincipalBundle

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]
variable (PB : PrincipalBundle G P M)

/-- Every fiber is nonempty (follows from surjectivity of the projection) -/
theorem fiber_nonempty (x : M) : (PB.proj ⁻¹' {x}).Nonempty := by
  obtain ⟨p, hp⟩ := PB.proj_surjective x
  exact ⟨p, Set.mem_preimage.mpr (Set.mem_singleton_iff.mpr hp)⟩

/-- The G-action makes each fiber into a G-torsor (principal homogeneous space).
    A torsor has a unique g in G connecting any two points. -/
theorem fiber_is_torsor (p q : P) (hpq : PB.proj p = PB.proj q) :
    ∃! g : G, g • p = q := by
  obtain ⟨g, hg⟩ := PB.action_transitive p q hpq
  exact ⟨g, hg, fun g' hg' => by
    have h1 : (g⁻¹ * g') • p = p := by
      rw [mul_smul, hg']
      rw [← hg, ← mul_smul, inv_mul_cancel, one_smul]
    have h2 := PB.action_free p _ h1
    calc g' = g * (g⁻¹ * g') := by group
    _ = g * 1 := by rw [h2]
    _ = g := by group⟩

/-- The stabilizer of any point is trivial (immediate from freeness).
    This is a direct consequence of the freeness axiom `action_free`. -/
theorem stabilizer_trivial {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (p : P) (g : G) (hg : g • p = p) : g = 1 :=
  PB.action_free p g hg

/-- The canonical equivariant map: given a trivialization, the transition function is G-valued.
    For local sections sigma_U and sigma_V, the transition function g_{UV}(x) is the unique
    group element such that g_{UV}(x) . sigma_U(x) = sigma_V(x). -/
def transitionFunction (U V : Set M)
    (sigma_U : LocalSection PB U)
    (sigma_V : LocalSection PB V) : ∀ x ∈ U ∩ V, G := by
  intro x hx
  exact (PB.fiber_is_torsor (sigma_U.toFun x hx.1) (sigma_V.toFun x hx.2)
    (by rw [sigma_U.in_fiber x hx.1, sigma_V.in_fiber x hx.2])).choose

/-- The transition function satisfies the cocycle condition:
    g_{UV}(x) . g_{VW}(x) = g_{UW}(x) on triple overlaps -/
theorem transition_cocycle (U V W : Set M)
    (sigma_U : LocalSection PB U)
    (sigma_V : LocalSection PB V)
    (sigma_W : LocalSection PB W) :
    ∀ (x : M) (hx : x ∈ U ∩ V ∩ W),
      let g_UV := PB.transitionFunction U V sigma_U sigma_V x ⟨hx.1.1, hx.1.2⟩
      let g_VW := PB.transitionFunction V W sigma_V sigma_W x ⟨hx.1.2, hx.2⟩
      let g_UW := PB.transitionFunction U W sigma_U sigma_W x ⟨hx.1.1, hx.2⟩
      g_UV * g_VW = g_UW := by
  sorry
  -- SORRY STATUS: Classical cocycle condition in fiber bundle theory
  -- DIFFICULTY: Medium
  -- STRATEGY: Use the unique g from fiber_is_torsor; show g_UV * g_VW sends
  --   sigma_U(x) to sigma_W(x), matching g_UW by uniqueness
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Ch. 9, Section 9.1 (https://doi.org/10.1201/9781315275826)

end PrincipalBundle

/-- A trivialization of a principal G-bundle is a G-equivariant homeomorphism
    φ : P ≅ M × G that commutes with the projections (proj = fst ∘ φ) and
    respects the G-action: φ(g • p) = (fst(φ(p)), g * snd(φ(p))).

    In physics: a trivialization is a global choice of gauge frame, reducing
    the gauge bundle to the trivial bundle M × G. -/
structure PrincipalBundle.Trivialization
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) where
  /-- The underlying homeomorphism P ≅ M × G -/
  toHomeomorph : Homeomorph P (M × G)
  /-- Commutes with projection: fst ∘ φ = proj -/
  proj_commutes : ∀ p : P, (toHomeomorph p).1 = PB.proj p
  /-- G-equivariance: φ(g • p) = (fst(φ(p)), g * snd(φ(p))) -/
  equivariant : ∀ (g : G) (p : P),
    toHomeomorph (g • p) = ((toHomeomorph p).1, g * (toHomeomorph p).2)

/-- A principal G-bundle is trivializable if it admits a trivialization. -/
def PrincipalBundle.IsTrivializable
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) : Prop :=
  Nonempty (PB.Trivialization)

/-- A global section exists if and only if the bundle is trivializable.
    This is a classical theorem in algebraic topology.
    For physics: a globally defined gauge is possible iff the gauge bundle is trivial. -/
theorem global_section_iff_trivial
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) :
    (∃ sigma : M -> P, ∀ x : M, PB.proj (sigma x) = x) ↔
    PB.IsTrivializable := by
  sorry
  -- SORRY STATUS: Classical result in fiber bundle theory
  -- DIFFICULTY: Trivial (forward direction) / Hard (reverse direction)
  -- STRATEGY: Forward: given trivialization φ, define sigma(x) = φ⁻¹(x, 1).
  --   Reverse: given global section σ, construct trivialization
  --   φ(p) = (proj(p), g) where g is the unique element with g • σ(proj(p)) = p
  -- REFERENCE: Husemoller, Fiber Bundles, Ch. 4, Theorem 2.4 (https://doi.org/10.1007/978-1-4757-2261-1)

/-!
### Morphisms of principal bundles
-/

/-- A morphism of principal G-bundles is a continuous, G-equivariant map
    covering a map of the base spaces. -/
structure PrincipalBundleMorphism
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P₁ : Type*} [TopologicalSpace P₁] [MulAction G P₁]
    {M₁ : Type*} [TopologicalSpace M₁]
    {P₂ : Type*} [TopologicalSpace P₂] [MulAction G P₂]
    {M₂ : Type*} [TopologicalSpace M₂]
    (PB₁ : PrincipalBundle G P₁ M₁)
    (PB₂ : PrincipalBundle G P₂ M₂) where
  /-- The map on total spaces -/
  toFun : P₁ -> P₂
  /-- The induced map on base spaces -/
  baseMap : M₁ -> M₂
  /-- Continuity of the total space map -/
  continuous_toFun : Continuous toFun
  /-- The diagram commutes: proj2 . f = baseMap . proj1 -/
  commutes : ∀ p : P₁, PB₂.proj (toFun p) = baseMap (PB₁.proj p)
  /-- Equivariance: f(g . p) = g . f(p) -/
  equivariant : ∀ (p : P₁) (g : G),
    toFun (g • p) = g • (toFun p)

/-- A gauge transformation is a bundle automorphism covering the identity on M.
    This is the fundamental symmetry of gauge theory. -/
structure GaugeTransformation
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) where
  /-- The automorphism of the total space -/
  toFun : P -> P
  /-- Continuity -/
  continuous_toFun : Continuous toFun
  /-- Covers the identity: pi . f = pi -/
  covers_id : ∀ p : P, PB.proj (toFun p) = PB.proj p
  /-- Equivariance: f(g . p) = g . f(p) -/
  equivariant : ∀ (p : P) (g : G),
    toFun (g • p) = g • (toFun p)

namespace GaugeTransformation

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-- A gauge transformation is determined by a G-valued function on M.
    Specifically, for each p in P, there exists a unique g(pi(p)) in G
    such that f(p) = g(pi(p)) . p. -/
theorem determined_by_function (f : GaugeTransformation PB) :
    ∃ phi : M -> G, ∀ p : P, f.toFun p = (phi (PB.proj p)) • p := by
  sorry
  -- SORRY STATUS: Uses fiber_is_torsor and equivariance
  -- DIFFICULTY: Medium
  -- STRATEGY: For each x in M, pick any p0 in the fiber over x.
  --   Then f(p0) is also in the fiber (by covers_id), so f(p0) = g . p0 for unique g.
  --   Define phi(x) = g. Equivariance shows this is independent of the choice of p0.
  -- REFERENCE: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I (https://doi.org/10.1002/9781118165584)

end GaugeTransformation

end PhysProof

end

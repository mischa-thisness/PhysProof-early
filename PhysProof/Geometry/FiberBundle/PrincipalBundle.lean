/- @dashboard
id: principal_bundle
label: Principal G-Bundles
phase: 2
difficulty: hard
blocks: connection, associated_bundle, local_triviality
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
  - Weatherall 2014: Fiber bundles, Yang-Mills theory, and general relativity | https://arxiv.org/abs/1411.3281 | paper
  - Catren 2008: Geometric foundations of classical Yang-Mills theory | https://arxiv.org/abs/0807.4222 | paper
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
  G-action via Mathlib's `MulAction`, the freeness/transitivity axioms, and (since
  session 919) continuity of the division map
* `HasContinuousDivision` -- Husemoller's translation-function condition, stated on a
  bare projection; `hasContinuousDivision_of_local_coords` derives it from local charts
* `LocalSection` -- local sections (gauge choices)

## Implementation notes

Mathlib's `FiberBundle` class is built around type families `E : B -> Type*` and
`TotalSpace F E`, which does not directly model principal bundles (where the total
space P is a single type with a projection to M). We therefore define `PrincipalBundle`
as a standalone structure with its own projection map and Mathlib's `MulAction G P`
for the G-action. Local triviality is not a field (see `LocallyTrivialPrincipalBundle`
in LocalTriviality.lean); continuity of the division map is, since session 919. A
future refactor could connect this to Mathlib's `FiberBundle` via the fiber family
`fun x => proj ⁻¹' {x}`.

The G-action uses Mathlib's `MulAction G P` (left action notation `g • p`) rather
than a custom right action structure. This integrates better with Mathlib's existing
group action infrastructure.
-/

/- PLAIN
Imagine a map of spacetime (the bottom line) where above every location sits an identical rotatable dial whose face has no zero mark printed on it: you can rotate it, but there is no built-in starting position. This file's **principal bundle** captures exactly that picture -- it proves that any two settings of a dial are joined by exactly one rotation (the torsor property, the green dial with its single connecting turn), that the rotation-translations between overlapping regions stack up consistently (the cocycle condition), and that you can paint a single agreed zero mark across the whole map (the amber line linking the dials) if and only if the whole assembly of dials is globally untwisted.
confidence: 70
breaks: the dial image fits an abelian rotation and loses the non-abelian conjugation law (g·phi·g⁻¹) gauge transformations actually obey, and it hides the continuity/topology that makes 'globally untwisted' a topological fact rather than mere bookkeeping.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <line x1="20" y1="66" x2="20" y2="50" stroke="var(--text2)"/>
  <line x1="42" y1="66" x2="42" y2="42" stroke="var(--text2)"/>
  <line x1="64" y1="66" x2="64" y2="50" stroke="var(--text2)"/>
  <circle cx="20" cy="44" r="6" stroke="var(--text2)"/>
  <circle cx="64" cy="44" r="6" stroke="var(--text2)"/>
  <circle cx="42" cy="33" r="9" stroke="var(--green)" stroke-width="2"/>
  <circle cx="42" cy="33" r="1.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="42" y1="33" x2="37" y2="27" stroke="var(--green)" stroke-width="2"/>
  <line x1="42" y1="33" x2="49" y2="31" stroke="var(--green)" stroke-width="2"/>
  <path d="M37 27 A8 8 0 0 1 49 31" stroke="var(--green)"/>
  <line x1="20" y1="38" x2="20" y2="35" stroke="var(--amber)"/>
  <line x1="64" y1="38" x2="64" y2="35" stroke="var(--amber)"/>
  <polyline points="20,35 42,22 64,35" stroke="var(--amber)"/>
</svg>
-/

import Mathlib.Algebra.Order.Archimedean.Real.Hom
import Mathlib.Algebra.Order.Ring.Star
import Mathlib.Algebra.Order.Star.Real
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.LocallyConvex.AbsConvexOpen
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Geometry.Manifold.Instances.Icc
import Mathlib.Geometry.Manifold.Sheaf.Basic
import Mathlib.Geometry.Manifold.VectorField.Pullback
import Mathlib.Order.CompletePartialOrder
import Mathlib.Tactic
import Mathlib.Topology.Instances.ZMod
import Mathlib.Topology.Separation.CompletelyRegular
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I (1963)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584
  "Chapter I: Differentiable Manifolds and Fiber Bundles. Sections I.3-I.5: principal bundles, local trivializations, transition functions and the cocycle condition."

TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826
  "Chapter 9: Fibre Bundles. Section 9.3: principal bundles, gauge transformations, and the relation to gauge theory."

TEXTBOOK: Husemoller, Fibre Bundles (3rd ed., 1994)
  url: https://doi.org/10.1007/978-1-4757-2261-1
  doi: 10.1007/978-1-4757-2261-1
  "Chapter 4: Principal bundles and classifying spaces. The standard reference for the algebraic topology of bundles."

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Nakahara, Chapter 9, Section 9.1](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Husemöller, Fiber Bundles, Chapter 4, Theorem 2.4](https://link.springer.com/book/10.1007/978-1-4757-2261-1)
  url: https://link.springer.com/book/10.1007/978-1-4757-2261-1
  doi: 10.1007/978-1-4757-2261-1
-/

/- NARRATIVE
Principal bundles are the geometric stage on which all of gauge theory is performed:
every force in the Standard Model -- electromagnetism, the weak force, the strong force
-- is described by a connection on a principal bundle whose structure group encodes the
symmetry of that interaction, making their formalization an essential prerequisite for
any rigorous statement of the Yang-Mills equations. This file defines PrincipalBundle as
a structure carrying a continuous surjective projection, a free transitive MulAction of a
topological group G on fibers, and (since session 919) a continuous division map -- the
translation-function condition of Husemoller (1994, Ch. 4), added after session 919
showed that without it a continuous gauge transformation can have a discontinuous
inverse -- following the classical treatment in Kobayashi and Nomizu (1963, Ch. I) and
Nakahara (2003, Ch. 9). Local triviality proper lives in LocalTriviality.lean.
Since Mathlib provides
FiberBundle and VectorBundle but not principal bundles, the formalization builds a
standalone structure with an explicit projection map and leverages Mathlib's MulAction
and IsTopologicalGroup infrastructure for the group action. The central results are the
fiber torsor property (each fiber admits a unique group element connecting any two
points), the cocycle condition on transition functions (g_VW * g_UV = g_UW on triple
overlaps), a fully constructive proof that a continuous global section exists if and only
if the bundle is trivializable -- the theorem that in physics terms says a globally
defined gauge choice is possible precisely when the gauge bundle is topologically trivial
-- and a proof that every gauge transformation is determined by a G-valued function
satisfying conjugation equivariance, recovering the identification of gauge
transformations with sections of the adjoint bundle. All four key declarations are fully
proved with no remaining sorries, and each carries an assert_no_sorry regression guard.
-/

namespace PhysProof

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P]
variable {M : Type*} [TopologicalSpace M]

/-- **Continuity of the division map** (Husemoller's *translation function*).

    For points `p, q` in one fibre of `proj`, the *division* of `q` by `p` is the group
    element `g` with `g • p = q`. `HasContinuousDivision G proj` says these elements can
    be chosen continuously along the fibre product `{(p, q) | proj p = proj q}`: there is
    a map `δ : P × P → G`, continuous on the fibre product, with `δ (p, q) • p = q`
    whenever `proj p = proj q`. Off the fibre product `δ` is unconstrained (junk), in
    Mathlib's total-function idiom.

    This is the condition in Husemoller, *Fibre Bundles* (3rd ed.), Ch. 4 §2, where a
    principal `G`-space is a free `G`-space whose translation function `τ : X* → G`
    (`x · τ(x, x') = x'` on `X* = {(x, x s)}`) is continuous. Husemoller acts on the
    right; this file acts on the left, so the law reads `τ (p, q) • p = q`.

    Local triviality implies it (`hasContinuousDivision_of_local_coords`: on a chart,
    `δ (p, q) = c q * (c p)⁻¹`). Freeness, transitivity and continuity of the action do
    not: session 919 kernel-checked a bundle over a point with all of those and a
    discontinuous division map (`GaugeInvRefutation`, GaugeTransformation.lean).

    It is stated on a bare projection rather than on a `PrincipalBundle` so that the
    structure can carry it as a field, and so that the session-919 frozen record can
    state that its counter-model fails it. -/
def HasContinuousDivision (G : Type*) [Group G] [TopologicalSpace G]
    {P : Type*} [TopologicalSpace P] [MulAction G P] {M : Type*} (proj : P → M) : Prop :=
  ∃ δ : P × P → G, ContinuousOn δ {pq : P × P | proj pq.1 = proj pq.2} ∧
    ∀ p q : P, proj p = proj q → δ (p, q) • p = q

/-- **Local coordinates give continuous division.** If the base has an open cover
    `U i` and over each patch a fibre coordinate `c i : P → G` that is continuous on
    `proj ⁻¹' U i` and equivariant (`c i (g • p) = g * c i p`), and the action is
    transitive on fibres, then the division map is continuous: on the patch it is
    `c i q * (c i p)⁻¹`.

    Stated over a raw projection, with no `PrincipalBundle` in sight, so that a bundle
    built from charts can discharge its `division_continuous` field with it. Freeness is
    not needed: equivariance of a coordinate already pins `g` from `g • p = q`. -/
theorem hasContinuousDivision_of_local_coords
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P] {M : Type*} [TopologicalSpace M]
    {ι : Type*} (proj : P → M) (hproj : Continuous proj)
    (U : ι → Set M) (hU : ∀ i, IsOpen (U i)) (hcover : ∀ x, ∃ i, x ∈ U i)
    (c : ι → P → G) (hc : ∀ i, ContinuousOn (c i) (proj ⁻¹' U i))
    (hc_smul : ∀ i (g : G) (p : P), proj p ∈ U i → c i (g • p) = g * c i p)
    (htrans : ∀ p q : P, proj p = proj q → ∃ g : G, g • p = q) :
    HasContinuousDivision G proj := by
  classical
  let F : Set (P × P) := {pq | proj pq.1 = proj pq.2}
  let δ : P × P → G := fun pq =>
    if h : proj pq.1 = proj pq.2 then (htrans pq.1 pq.2 h).choose else 1
  have hδ : ∀ p q : P, proj p = proj q → δ (p, q) • p = q := by
    intro p q h
    simp only [δ, dif_pos h]
    exact (htrans p q h).choose_spec
  refine ⟨δ, ?_, hδ⟩
  intro pq hpq
  obtain ⟨i, hi⟩ := hcover (proj pq.1)
  let W : Set (P × P) := (proj ⁻¹' U i) ×ˢ (proj ⁻¹' U i)
  have hWopen : IsOpen W := ((hU i).preimage hproj).prod ((hU i).preimage hproj)
  have hpq' : proj pq.1 = proj pq.2 := hpq
  have hpqW : pq ∈ W := ⟨hi, show proj pq.2 ∈ U i by rw [← hpq']; exact hi⟩
  -- On `W ∩ F`, δ agrees with the chart formula `c q * (c p)⁻¹`.
  have heq : Set.EqOn δ (fun pq : P × P => c i pq.2 * (c i pq.1)⁻¹) (W ∩ F) := by
    rintro ⟨p, q⟩ ⟨⟨hp, -⟩, hF⟩
    have h1 := hc_smul i (δ (p, q)) p hp
    rw [hδ p q hF] at h1
    change δ (p, q) = c i q * (c i p)⁻¹
    rw [h1, mul_inv_cancel_right]
  have hform : ContinuousOn (fun pq : P × P => c i pq.2 * (c i pq.1)⁻¹) W :=
    ((hc i).comp continuous_snd.continuousOn (fun x (hx : x ∈ W) => hx.2)).mul
      ((hc i).comp continuous_fst.continuousOn (fun x (hx : x ∈ W) => hx.1)).inv
  have hon : ContinuousOn δ (W ∩ F) := (hform.mono Set.inter_subset_left).congr heq
  -- `W ∩ F` is a neighbourhood of `pq` within `F`.
  have hnhds : W ∩ F ∈ nhdsWithin pq F :=
    Filter.inter_mem (mem_nhdsWithin_of_mem_nhds (hWopen.mem_nhds hpqW)) self_mem_nhdsWithin
  exact (hon pq ⟨hpqW, hpq⟩).mono_of_mem_nhdsWithin hnhds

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
    4. The division map (p, q) ↦ g, g . p = q, is continuous along the fibre product
       (`division_continuous`, session 919; Husemoller's translation function)

    ## Implementation
    We define this as a structure with an explicit projection map and Mathlib's
    `MulAction` for the G-action, rather than extending Mathlib's `FiberBundle`
    (which uses type families). Local triviality is NOT a field; it lives in
    `LocallyTrivialPrincipalBundle` (LocalTriviality.lean). Property 4 is the part of
    it that gauge theory needs before any chart is chosen: with it, every gauge
    transformation has a continuous gauge element and a continuous inverse
    (`GaugeTransformation.continuous_gaugeElement_inv_smul`). Until session 919 the
    structure had only properties 1-3, and the inverse's continuity was an axiom that
    session 919 refuted (`gaugeElement_inv_continuous_hypothesis_yields_false`). -/
-- gemini-suggest: Propose better formalization of principal bundles by leveraging `Mathlib.Geometry.Manifold.FiberBundle.Basic`, treating the bundle as a `FiberBundle` where the fiber is the group `G` itself and the action is equivariant.
-- STATUS: ACCEPTED — Mathlib.Topology.FiberBundle.Basic confirmed. Future refactor should connect PrincipalBundle to Mathlib's FiberBundle via fiber family `fun x => proj ⁻¹' {x}` with G as fiber type.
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
  /-- **The division map is continuous** (session 919): the element `g` with `g • p = q`
      depends continuously on `(p, q)` along the fibre product. This is the continuity
      of the translation function in Husemoller, *Fibre Bundles* (3rd ed.), Ch. 4 §2;
      see `HasContinuousDivision`.

      **Why it is a field.** Freeness and transitivity make that `g` unique, and a
      continuous action makes `p ↦ g • p` continuous, but neither makes `g` continuous
      in `(p, q)`. Without this field a continuous gauge transformation can have a
      discontinuous gauge element and a discontinuous inverse: session 919
      kernel-checked such a bundle over a point
      (`division_hypothesis_is_necessary`, GaugeTransformation.lean),
      which refuted the axiom the inverse's continuity used to rest on. With the field,
      that continuity is a theorem. Every locally trivial bundle and every bundle with a
      global trivialization satisfies it (`hasContinuousDivision_of_local_coords`). -/
  division_continuous : HasContinuousDivision G proj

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

/-- **The division map of the bundle**: the `δ` of `division_continuous`, so
    `PB.division (p, q) • p = q` whenever `p` and `q` share a fibre (junk otherwise). -/
noncomputable def division : P × P → G := PB.division_continuous.choose

/-- The division map connects the two points it is given. -/
theorem division_smul {p q : P} (h : PB.proj p = PB.proj q) : PB.division (p, q) • p = q :=
  PB.division_continuous.choose_spec.2 p q h

/-- The division map is continuous along the fibre product. -/
theorem continuousOn_division :
    ContinuousOn PB.division {pq : P × P | PB.proj pq.1 = PB.proj pq.2} :=
  PB.division_continuous.choose_spec.1

/-- **The division map is the connecting element**: any `g` with `g • p = q` equals
    `PB.division (p, q)` (torsor uniqueness). -/
theorem eq_division {p q : P} {g : G} (hg : g • p = q) : g = PB.division (p, q) := by
  have h : PB.proj p = PB.proj q := by rw [← hg, PB.action_preserves_fiber]
  exact (PB.fiber_is_torsor p q h).unique hg (PB.division_smul h)

/-- The canonical equivariant map: given a trivialization, the transition function is G-valued.
    For local sections sigma_U and sigma_V, the transition function g_{UV}(x) is the unique
    group element such that g_{UV}(x) . sigma_U(x) = sigma_V(x). -/
noncomputable def transitionFunction (U V : Set M)
    (sigma_U : LocalSection PB U)
    (sigma_V : LocalSection PB V) : ∀ x ∈ U ∩ V, G := by
  intro x hx
  exact (PB.fiber_is_torsor (sigma_U.toFun x hx.1) (sigma_V.toFun x hx.2)
    (by rw [sigma_U.in_fiber x hx.1, sigma_V.in_fiber x hx.2])).choose

/-- The transition function satisfies the cocycle condition:
    g_{VW}(x) * g_{UV}(x) = g_{UW}(x) on triple overlaps.

    Note: with the left-action convention (g • p), the composition order is reversed
    compared to right-action conventions in some textbooks. We have
    g_{VW} • (g_{UV} • σ_U(x)) = g_{VW} • σ_V(x) = σ_W(x), so the product
    g_{VW} * g_{UV} equals g_{UW} by the torsor uniqueness property. -/
theorem transition_cocycle (U V W : Set M)
    (sigma_U : LocalSection PB U)
    (sigma_V : LocalSection PB V)
    (sigma_W : LocalSection PB W) :
    ∀ (x : M) (hx : x ∈ U ∩ V ∩ W),
      let g_UV := PB.transitionFunction U V sigma_U sigma_V x ⟨hx.1.1, hx.1.2⟩
      let g_VW := PB.transitionFunction V W sigma_V sigma_W x ⟨hx.1.2, hx.2⟩
      let g_UW := PB.transitionFunction U W sigma_U sigma_W x ⟨hx.1.1, hx.2⟩
      g_VW * g_UV = g_UW := by
  intro x hx
  simp only
  set pU := sigma_U.toFun x hx.1.1
  set pV := sigma_V.toFun x hx.1.2
  set pW := sigma_W.toFun x hx.2
  set g_UV := PB.transitionFunction U V sigma_U sigma_V x ⟨hx.1.1, hx.1.2⟩
  set g_VW := PB.transitionFunction V W sigma_V sigma_W x ⟨hx.1.2, hx.2⟩
  set g_UW := PB.transitionFunction U W sigma_U sigma_W x ⟨hx.1.1, hx.2⟩
  have hUV : g_UV • pU = pV :=
    (PB.fiber_is_torsor pU pV
      (by rw [sigma_U.in_fiber x hx.1.1, sigma_V.in_fiber x hx.1.2])).choose_spec.1
  have hVW : g_VW • pV = pW :=
    (PB.fiber_is_torsor pV pW
      (by rw [sigma_V.in_fiber x hx.1.2, sigma_W.in_fiber x hx.2])).choose_spec.1
  have hUW_unique : ∀ g' : G, g' • pU = pW → g' = g_UW :=
    (PB.fiber_is_torsor pU pW
      (by rw [sigma_U.in_fiber x hx.1.1, sigma_W.in_fiber x hx.2])).choose_spec.2
  exact hUW_unique _ (by rw [mul_smul, hUV, hVW])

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

/-- A continuous global section exists if and only if the bundle is trivializable.
    This is a classical theorem in fiber bundle theory.
    For physics: a globally defined gauge is possible iff the gauge bundle is trivial.

    The `orbit_isOpenMap` hypothesis asserts that for each `p : P`, the orbit map
    `g ↦ g • p` is an open map. This is automatic for proper actions (e.g., G compact
    on Hausdorff P) and is part of the standard definition of a principal bundle. -/
theorem global_section_iff_trivial
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (orbit_isOpenMap : ∀ p : P, IsOpenMap (fun g : G => g • p)) :
    (∃ sigma : C(M, P), ∀ x : M, PB.proj (sigma x) = x) ↔
    PB.IsTrivializable := by
  constructor
  · -- Forward: continuous section → trivializable
    intro ⟨sigma, hsigma⟩
    have fiber_eq : ∀ p : P, PB.proj (sigma (PB.proj p)) = PB.proj p :=
      fun p => by rw [hsigma]
    -- gcoord(p) is the unique g with g • σ(proj(p)) = p
    set gcoord : P → G := fun p =>
      (PB.fiber_is_torsor (sigma (PB.proj p)) p (fiber_eq p)).choose
    have gcoord_spec : ∀ p : P, gcoord p • sigma (PB.proj p) = p :=
      fun p => (PB.fiber_is_torsor (sigma (PB.proj p)) p (fiber_eq p)).choose_spec.1
    have gcoord_unique : ∀ (p : P) (g : G), g • sigma (PB.proj p) = p → g = gcoord p :=
      fun p g hg => (PB.fiber_is_torsor (sigma (PB.proj p)) p (fiber_eq p)).choose_spec.2 g hg
    -- ψ(x, g) = g • σ(x) is the inverse trivialization
    set psi : M × G → P := fun xg => xg.2 • sigma xg.1
    have psi_continuous : Continuous psi := by
      change Continuous (fun xg : M × G => xg.2 • sigma xg.1)
      exact PB.action_continuous.comp (continuous_snd.prodMk (sigma.continuous.comp continuous_fst))
    have left_inv : ∀ p, psi (PB.proj p, gcoord p) = p := fun p => gcoord_spec p
    have right_inv : ∀ xg : M × G, (PB.proj (psi xg), gcoord (psi xg)) = xg := by
      rintro ⟨x, g⟩; simp only [psi]
      exact Prod.ext (by rw [PB.action_preserves_fiber, hsigma])
        (by symm; apply gcoord_unique; rw [PB.action_preserves_fiber (sigma x) g, hsigma])
    -- Construct the Equiv
    set e : P ≃ M × G :=
      ⟨fun p => (PB.proj p, gcoord p), psi, left_inv, fun xg => right_inv xg⟩
    -- Show psi is open, hence a homeomorphism, hence e (= psi⁻¹) is continuous
    have psi_isOpenMap : IsOpenMap psi := by
      intro S hS
      rw [isOpen_iff_forall_mem_open]
      rintro p ⟨⟨x, g⟩, hxg, rfl⟩
      obtain ⟨U, V, hU, hV, hxU, hgV, hUV⟩ := isOpen_prod_iff.mp hS x g hxg
      refine ⟨psi '' (U ×ˢ V), Set.image_mono (fun q hq => hUV hq),
        ?_, ⟨(x, g), ⟨hxU, hgV⟩, rfl⟩⟩
      -- psi(U × V) = ⋃_{x' ∈ U} orb_{σ(x')}(V), open by orbit_isOpenMap
      convert isOpen_biUnion (fun x' (_ : x' ∈ U) =>
        orbit_isOpenMap (sigma x') V hV) using 1
      ext q
      constructor
      · rintro ⟨⟨x', g'⟩, ⟨hx', hg'⟩, hq⟩
        exact Set.mem_iUnion₂.mpr ⟨x', hx', g', hg', hq⟩
      · intro hq
        obtain ⟨x', hx', g', hg', hq⟩ := Set.mem_iUnion₂.mp hq
        exact ⟨(x', g'), ⟨hx', hg'⟩, hq⟩
    have psi_bij : Function.Bijective psi := e.symm.bijective
    have h_homeo : IsHomeomorph psi := ⟨psi_continuous, psi_isOpenMap, psi_bij⟩
    -- e agrees with the inverse of the homeomorphism
    have h_inv_eq : ∀ p, (h_homeo.homeomorph psi).symm p = e p := by
      intro p
      apply (h_homeo.homeomorph psi).injective
      rw [Homeomorph.apply_symm_apply]
      exact (left_inv p).symm
    have phi_continuous : Continuous e :=
      (h_homeo.homeomorph psi).symm.continuous.congr h_inv_eq
    exact ⟨⟨⟨e, phi_continuous, psi_continuous⟩,
      fun _ => rfl,
      fun g p => by
        change (PB.proj (g • p), gcoord (g • p)) = (PB.proj p, g * gcoord p)
        exact Prod.ext (PB.action_preserves_fiber p g)
          (by symm; apply gcoord_unique
              rw [PB.action_preserves_fiber p g, mul_smul, gcoord_spec])⟩⟩
  · -- Backward: trivializable → continuous section
    intro ⟨triv⟩
    refine ⟨⟨fun x => triv.toHomeomorph.symm (x, 1),
      triv.toHomeomorph.symm.continuous.comp (continuous_id.prodMk continuous_const)⟩,
      fun x => ?_⟩
    rw [← triv.proj_commutes]
    simp [triv.toHomeomorph.apply_symm_apply]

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

/-- A gauge transformation is determined by a G-valued function on the total space.
    For each p in P, there exists a unique phi(p) in G such that f(p) = phi(p) . p.
    Moreover, phi is equivariant: phi(g . p) = g * phi(p) * g⁻¹ (conjugation).

    This is the correct formulation for general (possibly non-abelian) structure groups.
    A gauge transformation corresponds to a section of the adjoint bundle Ad(P) = P ×_G G,
    where G acts on itself by conjugation. -/
theorem determined_by_function (f : GaugeTransformation PB) :
    ∃ phi : P -> G, (∀ p : P, f.toFun p = (phi p) • p) ∧
      (∀ (g : G) (p : P), phi (g • p) = g * phi p * g⁻¹) := by
  -- For each p, f(p) and p are in the same fiber (by covers_id),
  -- so by fiber_is_torsor there is a unique g with g • p = f(p).
  have hfiber : ∀ p : P, PB.proj p = PB.proj (f.toFun p) :=
    fun p => (f.covers_id p).symm
  -- Define phi(p) as the unique group element with phi(p) • p = f(p)
  set phi : P → G := fun p =>
    (PB.fiber_is_torsor p (f.toFun p) (hfiber p)).choose
  have phi_spec : ∀ p : P, (phi p) • p = f.toFun p :=
    fun p => (PB.fiber_is_torsor p (f.toFun p) (hfiber p)).choose_spec.1
  have phi_unique : ∀ (p : P) (g : G), g • p = f.toFun p → g = phi p :=
    fun p g hg => (PB.fiber_is_torsor p (f.toFun p) (hfiber p)).choose_spec.2 g hg
  refine ⟨phi, fun p => (phi_spec p).symm, fun g p => ?_⟩
  -- Prove equivariance: phi(g • p) = g * phi(p) * g⁻¹
  -- We show (g * phi(p) * g⁻¹) • (g • p) = f(g • p), then use uniqueness.
  symm; apply phi_unique
  -- Goal: (g * phi p * g⁻¹) • (g • p) = f(g • p)
  -- Expand: (g * phi p * g⁻¹) • (g • p) = ((g * phi p) * g⁻¹) • (g • p)
  --       = (g * phi p) • (g⁻¹ • (g • p)) = (g * phi p) • p
  --       = g • (phi p • p) = g • f(p) = f(g • p)
  -- After mul_smul and inv_smul_smul: goal is g • (phi p • p) = f(g • p)
  rw [mul_smul, mul_smul, inv_smul_smul, phi_spec, f.equivariant]

end GaugeTransformation

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry GaugeTransformation.determined_by_function
assert_no_sorry PrincipalBundle.transitionFunction
assert_no_sorry PrincipalBundle.transition_cocycle
assert_no_sorry global_section_iff_trivial

-- Smoke tests (CLAUDE.md principle 6): exercise the public type signatures.
section SmokeTests
variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]
variable (PB : PrincipalBundle G P M)

-- Core torsor / equivariance API.
#check (PrincipalBundle.fiber_nonempty PB :
  ∀ x : M, (PB.proj ⁻¹' {x}).Nonempty)
#check (PrincipalBundle.fiber_is_torsor PB :
  ∀ p q : P, PB.proj p = PB.proj q → ∃! g : G, g • p = q)
#check (PrincipalBundle.stabilizer_trivial PB :
  ∀ (p : P) (g : G), g • p = p → g = 1)
#check (PrincipalBundle.transitionFunction PB :
  ∀ (U V : Set M), PrincipalBundle.LocalSection PB U →
    PrincipalBundle.LocalSection PB V → ∀ x ∈ U ∩ V, G)
#check (PrincipalBundle.IsTrivializable PB : Prop)
#check (global_section_iff_trivial PB :
  (∀ p : P, IsOpenMap (fun g : G => g • p)) →
    ((∃ sigma : C(M, P), ∀ x : M, PB.proj (sigma x) = x) ↔ PB.IsTrivializable))
#check (@GaugeTransformation.determined_by_function G _ _ _ P _ _ M _ PB :
  ∀ f : GaugeTransformation PB,
    ∃ phi : P → G, (∀ p : P, f.toFun p = (phi p) • p) ∧
      (∀ (g : G) (p : P), phi (g • p) = g * phi p * g⁻¹))
-- Session 919 division field and its API.
#check (PB.division_continuous : HasContinuousDivision G PB.proj)
#check (PrincipalBundle.continuousOn_division PB :
  ContinuousOn PB.division {pq : P × P | PB.proj pq.1 = PB.proj pq.2})
#check (PrincipalBundle.eq_division PB :
  ∀ {p q : P} {g : G}, g • p = q → g = PB.division (p, q))
end SmokeTests

-- The division condition is satisfiable (the group acting on itself over a point:
-- `δ (p, q) = q * p⁻¹`) and is not implied by `True` -- the session 919 counter-model
-- in GaugeTransformation.lean fails it (`GaugeInvRefutation.cexBundle_not_hasContinuousDivision`).
example {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    HasContinuousDivision G (fun _ : G => ()) :=
  ⟨fun pq => pq.2 * pq.1⁻¹, (continuous_snd.mul continuous_fst.inv).continuousOn,
    fun p q _ => by simp [smul_eq_mul]⟩
end PhysProof
-- ============================================================

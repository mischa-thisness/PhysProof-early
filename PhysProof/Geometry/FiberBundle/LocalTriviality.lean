/- @dashboard
id: local_triviality
label: Local Triviality (principal bundle charts)
phase: 2
difficulty: hard
blocks:
blockedBy: principal_bundle
desc: Local trivializations of a principal G-bundle, indexed open cover, chart transitions and the cocycle law
relevance: The horizontal-lift ODE is stateable only inside a trivialization chart; PrincipalBundle carries no charts at all, so this is the missing door frame between the bundle and Picard-Lindelof
diffRationale: New structure layer; total-function (Mathlib Trivialization-shaped) charts with junk outside the source, plus the equivariance and cocycle algebra for a LEFT action
ref: Kobayashi & Nomizu, Vol. I, Sections I.3-I.5; Nakahara Section 9.3
url: https://en.wikipedia.org/wiki/Fiber_bundle
links:
  - Wikipedia: Fiber bundle | https://en.wikipedia.org/wiki/Fiber_bundle | wikipedia
  - Wikipedia: Principal bundle | https://en.wikipedia.org/wiki/Principal_bundle | wikipedia
  - Wikipedia: Lebesgue number lemma | https://en.wikipedia.org/wiki/Lebesgue%27s_number_lemma | wikipedia
  - nLab: Local trivialization | https://ncatlab.org/nlab/show/local+trivialization | nlab
  - Mathlib: Bundle.Trivialization | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Trivialization.html | mathlib
  - Mathlib: FiberBundle | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Basic.html | mathlib
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-02
---
# Local triviality for principal G-bundles

`PrincipalBundle` (`Geometry/FiberBundle/PrincipalBundle.lean`) carries **no charts
at all**: seven fields, a continuous surjective projection and a free transitive
action, and the only `Trivialization` it knows is a *global* `Homeomorph P (M x G)`
that need not exist. `LocalSection` is a bare structure with no inhabitation
theorem. That is the reason the topological horizontal-lift marker
`horizontalLift_exists_unconditional` (`Connection.lean`) is unclosable as stated:
"Picard-Lindelof on the trivialization chart" is not even *expressible* against a
type with no trivialization charts.

This file builds the missing layer.

## Main definitions

* `PrincipalBundle.LocalTrivialization PB U` -- an equivariant fibrewise chart over
  an open `U : Set M`, in the Mathlib `Bundle.Trivialization` FIELD SHAPE (total
  `toFun : P -> M x G` with junk outside `proj ⁻¹' U`, `ContinuousOn` on the source
  and target) but as an INDEPENDENT structure (see "Independence from Mathlib").
* `PrincipalBundle.LocalTrivialization.coord` / `.sect` -- the fibre coordinate
  `P -> G` and the canonical local section `M -> P` extracted from a chart.
* `PrincipalBundle.LocalTrivialization.transition` -- the `G`-valued chart
  transition, with the cocycle law.
* `LocallyTrivialPrincipalBundle G P M ι` -- `PrincipalBundle` plus an *indexed*
  open cover `baseSet : ι -> Set M` with `⋃ i, baseSet i = univ` and a chart over
  each patch.
* `LocallyTrivialPrincipalBundle.exists_subdivision_along_path` -- Stage 4's
  opening move, landed here: any continuous base path is cut into finitely many
  closed windows each of which lands in ONE patch.

## THE CONSUMER DECIDES: what Stage 4 will demand of these fields

*(Written before a single field was fixed; the project rule that has caught nine
statement-class defects. Stage 4 is equivariant cross-chart patching.)*

**D1. Subdivide the path against the pulled-back cover.** Stage 4 forms
`c i := γ ⁻¹' (U i)` for `γ : [0,1] -> M` and applies a Lebesgue-number lemma
against `IsCompact [0,1]`. Mathlib's ready-made engine is
`exists_monotone_Icc_subset_open_cover_unitInterval` (root namespace,
`Topology/UnitInterval.lean`), built on `lebesgue_number_lemma_of_metric`.
**Both are INDEXED** (`{c : ι -> Set _}`). The `sUnion` siblings
(`lebesgue_number_lemma_sUnion`, `..._of_metric_sUnion`) return `∃ s ∈ S`, a
set-MEMBER; Stage 4 would then have to look up the chart of that member through a
dependent function `Π U ∈ 𝒰, LocalTrivialization PB U`, dragging a membership
proof into every window. The indexed form returns an INDEX, and `choose` turns
`∀ n, ∃ i, ...` into a clean `idx : ℕ -> ι`. **Decision: indexed cover**
(`baseSet : ι -> Set M` + `⋃ i, baseSet i = univ`), `ι` a structure PARAMETER (so
it slots directly into the Lebesgue lemma's `{ι : Sort*}` and inflates no
universe).

**D2. The cover is primitive, not read off the charts.** The Lebesgue step
consumes openness and the union ALONE; it never touches a trivialization. So
`baseSet` is a first-class field and `LocalTrivialization PB U` takes `U` as a
PARAMETER -- unlike Mathlib's `Bundle.Trivialization`, which carries `baseSet` as a
field. This also lets the two-chart statements (`transition`, the cocycle) name
their patches in the type.

**D3. Solve in one patch, reassemble a path in `P`.** Stage 3 returns a
*fibre-coordinate* solution; the path in `P` is `p(t) = c_i(t) • σ_i(γ t)`. So the
layer must expose `coord : P -> G` and `sect : M -> P` as **total** functions with
`ContinuousOn`, plus `proj (sect x) = x`, `coord (sect x) = 1`,
`coord p • sect (proj p) = p`, `coord (g • p) = g * coord p`.
**Decision: total functions with junk outside the source (Mathlib's shape), NOT a
subtype homeomorphism `↥(π ⁻¹' U) ≃ₜ ↥U x G`.** The subtype form makes `sect` a
*dependent* function `∀ x ∈ U, P` -- exactly the shape of the existing
`PrincipalBundle.LocalSection`, which does not compose with `γ` without
`Set.MapsTo` surgery and forces a proof term into every Stage-4 term. The total
form is also the literal localisation of the GLOBAL `Trivialization`, whose
`toFun : P -> M x G` is already total, which makes the bridge below near-definitional.

**D4. Transport the endpoint through the transition at the seam.** With a LEFT
action (`coord (g • p) = g * coord p`, matching the global `Trivialization`'s
convention) the well-defined transition is `c_i(p)⁻¹ * c_j(p)`; the
left-multiplied `c_j(p) * c_i(p)⁻¹` is NOT well defined -- it conjugates under
`p ↦ h • p`. The choice-free formula is `g_ij(x) = coord_j (sect_i x)`, and its
cocycle law is `g_ij * g_jk = g_ik` (RIGHT order). This is the MIRROR of the
existing section-based `PrincipalBundle.transition_cocycle`, which composes on the
LEFT (`g_VW * g_UV = g_UW`) because it is defined by `g • σ_U = σ_V`. The two are
mutually inverse (`transition_eq_transitionFunction` below pins the relation);
they are different transitions and this file says so rather than conflating them.

**D5. Discharge Stage 1's seam hypothesis.** `hasDerivWithinAt_Icc_glue` /
`abelianHorizontalLift_concat` (`HorizontalLiftPicard.lean`) require the two
windows' lift fields to AGREE at the seam -- the s784 corner finding showed this
cannot be dropped. Across two *base* patches the chart fields do NOT agree: they
differ by the gauge law `A_j = g⁻¹ A_i g + g⁻¹ dg`. So Stage 4 may not splice raw
chart solutions; it must splice the TRANSPORTED solution, and the seam agreement
becomes a statement about `g_ij` and its derivative. This layer therefore exposes
`transition` as a base-point function with `ContinuousOn` on the overlap.
**Named non-deliverable:** differentiability of `g_ij` (the `g⁻¹ dg` term) is a
*smooth*-grade fact and is NOT available here. This module is purely topological;
Stage 3/4 must supply the smooth structure. It is not smuggled in.

**D6. Restriction.** Stage 4 restricts a patch chart to an overlap `U_i ∩ U_j` (and
to a window's image). `restrict` below does that, and it is free ONLY in the total
shape of D3 -- in the subtype shape the carrier `↥(π ⁻¹' U)` itself changes.

**D7. Seams live in overlaps for free.** Because the Lebesgue lemma subdivides
into CLOSED windows, `γ(t_{n+1})` lies in both `U_{idx n}` and `U_{idx (n+1)}`
(`seam_mem_overlap`). No extra hypothesis is needed.

**Mechanical check.** `exists_subdivision_along_path` is landed as a THEOREM, not a
probe: it runs D1 end-to-end against the real field shape and hands Stage 4
`t : ℕ -> ℝ`, `idx : ℕ -> ι` and `∀ n, ∀ s ∈ Icc (t n) (t (n+1)), γ s ∈ baseSet (idx n)`.
If any decision above were wrong it would not compile.

## Independence from Mathlib (Stage-2 open question, decided here)

`Bundle.Trivialization` extends `OpenPartialHomeomorph Z (B x F)` and is written
for the type-family total space `Bundle.TotalSpace F E`. PhysProof's
`PrincipalBundle` deliberately does not use that encoding (see the implementation
note in `PrincipalBundle.lean`). **Decision: steal the field LAYOUT, extend
nothing.** `LocalTrivialization` reuses Mathlib's field names -- `open_baseSet`,
`proj_toFun`, `left_inv`/`right_inv`, `continuousOn_toFun`/`continuousOn_invFun` --
so a future refactor onto `PartialHomeomorph` is a rename, but the structure has no
Mathlib parent. Reasons: (i) `PartialEquiv` bookkeeping (`source`, `target`,
`map_source`, `map_target`) would have to be carried and re-proved on every
construction, for no theorem we need; (ii) the equivariance field has no Mathlib
counterpart and is the whole point; (iii) the honest-count discipline prefers a
structure whose every field is used by a downstream theorem in this repository.

## Honest scope

Topological grade only. No smooth structure, no manifold, no differentiability of
the transition functions. This file does **not** close
`horizontalLift_exists_unconditional` (`Connection.lean`) and does not claim to:
it builds the door frame that makes the enriched statement expressible at all.
Charter Layer 7 (`docs/YANG-MILLS-CONSTRUCTION.md`).

REFERENCE: Kobayashi & Nomizu, Vol. I, Sections I.3-I.5; Nakahara Section 9.3.
-/

/- PLAIN
The bundle we already had was a map with dials standing over every town, but no
atlas: you could say "there is a dial here" and never open a page showing a whole
region's dials at once. This file draws the atlas pages -- over each patch of the
map, a chart that reads every dial in that patch as a plain (place, angle) pair,
turning consistently when you turn the dial (the green boxed patch with its grid).
It proves the pages overlap consistently (the amber transition arrow: on a shared
patch, page two's reading is page one's reading times one fixed rotation, and
three pages chain), that each page comes with a painted zero mark (a local
section, which the chart-free bundle could never guarantee), and -- the reason the
atlas exists -- that any journey across the map can be cut into finitely many legs
each of which stays inside a single page.
confidence: 78
breaks: the "one fixed rotation" picture is only right because the transition is
multiplied on the RIGHT of the fibre coordinate; with a left action the naive
left-multiplied version is not even well defined, and the atlas here is purely
topological -- the pages have no notion of smoothness, which is exactly what the
next stage needs and this one refuses to pretend it has.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="66" x2="74" y2="66" stroke="var(--text2)"/>
  <rect x="10" y="58" width="30" height="8" stroke="var(--green)" stroke-width="2"/>
  <rect x="32" y="58" width="34" height="8" stroke="var(--text2)"/>
  <rect x="10" y="24" width="30" height="26" stroke="var(--green)" stroke-width="2"/>
  <line x1="20" y1="24" x2="20" y2="50" stroke="var(--green)"/>
  <line x1="30" y1="24" x2="30" y2="50" stroke="var(--green)"/>
  <line x1="10" y1="33" x2="40" y2="33" stroke="var(--green)"/>
  <line x1="10" y1="42" x2="40" y2="42" stroke="var(--green)"/>
  <line x1="14" y1="58" x2="14" y2="50" stroke="var(--green)" stroke-dasharray="2 2"/>
  <rect x="46" y="24" width="20" height="26" stroke="var(--text2)"/>
  <path d="M41 30 C 44 26 44 26 45 30" stroke="var(--amber)" stroke-width="2"/>
  <path d="M45 30 l -2.6 -1 l 0.4 2.8 z" fill="var(--amber)" stroke="var(--amber)"/>
  <circle cx="36" cy="62" r="2.2" stroke="var(--amber)" stroke-width="2"/>
</svg>
-/

import PhysProof.Geometry.FiberBundle.PrincipalBundle
import Mathlib.Topology.UnitInterval
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I (1963)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584
  cited_by: 1
  "Chapter I, Sections 3-5: principal bundles, local trivializations, transition functions and the cocycle condition. Proposition I.5.2 (a bundle is trivial over U iff it admits a section over U) is the pattern re-graded here from the global to the local statement."

TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781420056945
  cited_by: 338
  "Section 9.3: local trivializations of a principal bundle, the transition functions g_ij and the cocycle condition on triple overlaps."

TEXTBOOK: Husemoller, Fibre Bundles (3rd ed., 1994)
  url: https://doi.org/10.1007/978-1-4757-2261-1
  doi: 10.1007/978-1-4757-2261-1_4
  cited_by: 2
  "Chapter 4: principal bundles; local cross-sections and the equivalence between charts and sections."

PAPER: [Mathlib, Bundle.Trivialization](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Trivialization.html)
  url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Trivialization.html
  "Field layout stolen (baseSet / open_baseSet / source_eq / target_eq / proj_toFun); no structural dependency taken."

PAPER: [Lebesgue number lemma](https://en.wikipedia.org/wiki/Lebesgue%27s_number_lemma)
  url: https://en.wikipedia.org/wiki/Lebesgue%27s_number_lemma
  "The compactness input that makes the path subdivision finite; used here through Mathlib's exists_monotone_Icc_subset_open_cover_unitInterval."
-/

/- NARRATIVE
A principal bundle without charts is a stage with no coordinates: every statement
of gauge theory that begins "in a local trivialization" is, against such a type,
not false but unstateable -- which is precisely why PhysProof's topological
horizontal-lift marker has resisted twenty-six attempts across five sessions. This
module supplies the missing layer. A LocalTrivialization over an open patch U is an
equivariant fibrewise chart written in Mathlib's Bundle.Trivialization field layout
-- a total map P -> M x G that is junk outside the source, continuous on the source,
inverted on U x G, commuting with the projection and intertwining the G-action --
but declared independently of Mathlib's PartialHomeomorph tower, because the
equivariance field that carries the whole content has no Mathlib counterpart. From
that single structure the file extracts the two functions every downstream
construction actually uses: the fibre coordinate coord : P -> G and the canonical
local section sect : M -> P, with continuity, with coord (g . p) = g * coord p, and
with the reconstruction identity coord p . sect (proj p) = p that lets a
group-valued solution be pushed back into the total space. Local sections are
therefore proved to EXIST over every patch, with continuity -- a guarantee the bare
PrincipalBundle could not give, since its LocalSection is a structure with no
inhabitation theorem and no continuity field. On overlaps the charts are compared by
a transition function g_ij(x) = coord_j (sect_i x) which, because the action is on
the left, multiplies the fibre coordinate on the RIGHT and satisfies the cocycle law
g_ij * g_jk = g_ik -- the mirror image of the section-based cocycle already in the
repository, whose composition order is reversed; the two are pinned to each other by
an explicit theorem rather than silently identified. The bundle-level structure
LocallyTrivialPrincipalBundle extends PrincipalBundle by an indexed open cover and a
chart over each patch, the indexing chosen because the Lebesgue-number machinery
that consumes it -- Mathlib's exists_monotone_Icc_subset_open_cover_unitInterval and
the lebesgue_number_lemma_of_metric beneath it -- is indexed rather than set-based,
and returns an index that names the chart. That consumer is served immediately: the
file proves that any continuous base path is cut into finitely many closed windows,
each contained in a single patch, with the seam automatically lying in the overlap
of consecutive patches. Every declaration is proved with no sorries; the global
trivialization already in the repository is shown to yield an instance over a
one-point index, so the new structure generalizes the old rather than replacing it.
-/

namespace PhysProof

open scoped unitInterval

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P : Type*} [TopologicalSpace P] [MulAction G P]
variable {M : Type*} [TopologicalSpace M]

/-!
### S2a. Local trivializations (equivariant fibrewise charts)
-/

/-- **A local trivialization of a principal `G`-bundle over an open `U ⊆ M`.**

    An equivariant fibrewise identification `π⁻¹(U) ≅ U × G`, written in the
    *total-function* shape of Mathlib's `Bundle.Trivialization`: `toFun` and
    `invFun` are defined everywhere and take junk values outside
    `PB.proj ⁻¹' U` and `U ×ˢ univ` respectively, with continuity asserted as
    `ContinuousOn` on those sets and every algebraic law guarded by a membership
    hypothesis.

    **Why total functions and not `↥(π⁻¹ U) ≃ₜ ↥U × G`** (see the module docstring,
    D3): the subtype shape makes the induced local section a *dependent* function
    `∀ x ∈ U, P` — the shape of `PrincipalBundle.LocalSection`, which does not
    compose with a path `γ : ℝ → M` without `Set.MapsTo` surgery and forces a proof
    term into every downstream term. The total shape is also the literal
    localisation of the global `PrincipalBundle.Trivialization`, whose underlying
    `Homeomorph P (M × G)` is already a total map.

    **Convention.** `equivariant` matches the global `Trivialization.equivariant`
    exactly: the action is on the LEFT and the fibre coordinate is multiplied on
    the LEFT, `φ (g • p) = (proj p, g * (φ p).2)`.

    **Independence.** This does not extend `PartialHomeomorph`,
    `OpenPartialHomeomorph` or `Bundle.Trivialization`; only the field names are
    borrowed. -/
structure PrincipalBundle.LocalTrivialization
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] [MulAction G P]
    {M : Type*} [TopologicalSpace M]
    (PB : PrincipalBundle G P M) (U : Set M) where
  /-- The chart map `φ : P → M × G` (junk outside `π⁻¹(U)`). -/
  toFun : P → M × G
  /-- The inverse chart map `ψ : M × G → P` (junk outside `U ×ˢ univ`). -/
  invFun : M × G → P
  /-- The base patch is open. -/
  open_baseSet : IsOpen U
  /-- The first component of the chart is the projection (on the source). -/
  proj_toFun : ∀ p : P, PB.proj p ∈ U → (toFun p).1 = PB.proj p
  /-- The inverse chart lands in the fibre it is told to (`map_target`). -/
  proj_invFun : ∀ x ∈ U, ∀ g : G, PB.proj (invFun (x, g)) = x
  /-- `ψ ∘ φ = id` on the source. -/
  left_inv : ∀ p : P, PB.proj p ∈ U → invFun (toFun p) = p
  /-- `φ ∘ ψ = id` on the target. -/
  right_inv : ∀ x ∈ U, ∀ g : G, toFun (invFun (x, g)) = (x, g)
  /-- The chart is continuous on the source. -/
  continuousOn_toFun : ContinuousOn toFun (PB.proj ⁻¹' U)
  /-- The inverse chart is continuous on the target. -/
  continuousOn_invFun : ContinuousOn invFun (U ×ˢ (Set.univ : Set G))
  /-- `G`-equivariance, in the LEFT-action convention of
      `PrincipalBundle.Trivialization.equivariant`. -/
  equivariant : ∀ (g : G) (p : P), PB.proj p ∈ U →
    toFun (g • p) = ((toFun p).1, g * (toFun p).2)

namespace PrincipalBundle.LocalTrivialization

variable {PB : PrincipalBundle G P M} {U U₁ U₂ U₃ V : Set M}

/-- **The fibre coordinate of a chart**, `c(p) = (φ p).2 : G`. Total (junk outside
    `π⁻¹(U)`); this is the function Stage 3's ODE solution actually lives in. -/
def coord (e : PB.LocalTrivialization U) (p : P) : G := (e.toFun p).2

/-- **The canonical local section of a chart**, `σ(x) = ψ(x, 1)`. Total (junk
    outside `U`); this is the function that pushes a group-valued solution back
    into the total space, via `smul_sect`. -/
def sect (e : PB.LocalTrivialization U) (x : M) : P := e.invFun (x, 1)

@[simp]
theorem coord_def (e : PB.LocalTrivialization U) (p : P) : e.coord p = (e.toFun p).2 := rfl

@[simp]
theorem sect_def (e : PB.LocalTrivialization U) (x : M) : e.sect x = e.invFun (x, 1) := rfl

/-- The canonical section lands in the fibre it names. -/
theorem proj_sect (e : PB.LocalTrivialization U) {x : M} (hx : x ∈ U) :
    PB.proj (e.sect x) = x :=
  e.proj_invFun x hx 1

/-- The canonical section is the chart's origin: its fibre coordinate is `1`. -/
theorem coord_sect (e : PB.LocalTrivialization U) {x : M} (hx : x ∈ U) :
    e.coord (e.sect x) = 1 := by
  simp only [coord, sect]
  rw [e.right_inv x hx 1]

/-- **Equivariance of the fibre coordinate**: `c(g • p) = g * c(p)`. This is the
    `.2` component of the `equivariant` field and the workhorse of every
    transition-function computation below. -/
theorem coord_smul (e : PB.LocalTrivialization U) (g : G) {p : P} (hp : PB.proj p ∈ U) :
    e.coord (g • p) = g * e.coord p := by
  simp only [coord]
  rw [e.equivariant g p hp]

/-- **Reconstruction**: every point of the source is its own fibre coordinate acting
    on the canonical section, `p = c(p) • σ(π p)`. This is what converts a
    `G`-valued (chart-local) solution back into a path in the total space `P`, and
    it is proved from the torsor property (`PrincipalBundle.fiber_is_torsor`), not
    assumed. -/
theorem smul_sect (e : PB.LocalTrivialization U) {p : P} (hp : PB.proj p ∈ U) :
    e.coord p • e.sect (PB.proj p) = p := by
  have hproj : PB.proj (e.sect (PB.proj p)) = PB.proj p := e.proj_sect hp
  obtain ⟨h, hh, -⟩ := PB.fiber_is_torsor (e.sect (PB.proj p)) p hproj
  have hcoord : e.coord (h • e.sect (PB.proj p)) = h * e.coord (e.sect (PB.proj p)) :=
    e.coord_smul h (by rw [hproj]; exact hp)
  rw [hh, e.coord_sect hp, mul_one] at hcoord
  rw [hcoord]
  exact hh

/-- **On a chart, the bundle's division map is the chart formula** `c q * (c p)⁻¹`
    (session 919). This pins the `division_continuous` field of `PrincipalBundle` to the
    translation function every chart computes, so the field is not an extra choice on a
    locally trivial bundle. -/
theorem division_eq_coord (e : PB.LocalTrivialization U) {p q : P} (hp : PB.proj p ∈ U)
    (hpq : PB.proj p = PB.proj q) : PB.division (p, q) = e.coord q * (e.coord p)⁻¹ := by
  have h := e.coord_smul (PB.division (p, q)) hp
  rw [PB.division_smul hpq] at h
  rw [h, mul_inv_cancel_right]

/-- The chart separates points of a fibre: same base point, same fibre coordinate,
    same point. -/
theorem eq_of_coord_eq (e : PB.LocalTrivialization U) {p q : P} (hp : PB.proj p ∈ U)
    (hpq : PB.proj p = PB.proj q) (hc : e.coord p = e.coord q) : p = q := by
  have hq : PB.proj q ∈ U := hpq ▸ hp
  rw [← e.smul_sect hp, ← e.smul_sect hq, hc, hpq]

/-- The fibre coordinate is continuous on the source. -/
theorem continuousOn_coord (e : PB.LocalTrivialization U) :
    ContinuousOn e.coord (PB.proj ⁻¹' U) :=
  continuous_snd.comp_continuousOn e.continuousOn_toFun

/-- The canonical section is continuous on its patch. **This is the guarantee the
    bare `PrincipalBundle` cannot give**: `PrincipalBundle.LocalSection` is a
    structure with no inhabitation theorem and no continuity field. -/
theorem continuousOn_sect (e : PB.LocalTrivialization U) : ContinuousOn e.sect U := by
  have h : ContinuousOn (fun x : M => (x, (1 : G))) U :=
    (continuous_id.prodMk continuous_const).continuousOn
  exact e.continuousOn_invFun.comp h (fun x hx => ⟨hx, Set.mem_univ _⟩)

/-- The canonical section of a chart, as a `PrincipalBundle.LocalSection` record
    (the pre-existing, continuity-free API of `PrincipalBundle.lean`). -/
def toLocalSection (e : PB.LocalTrivialization U) : PB.LocalSection U where
  toFun := fun x _ => e.sect x
  in_fiber := fun _ hx => e.proj_sect hx

/-- **S2b (patchwise): local sections EXIST over any trivialized patch, with
    continuity.** The strong form — an honest `∃ σ : M → P` with the fibre law and
    `ContinuousOn`, rather than the continuity-free `LocalSection` record. -/
theorem localSection_exists (e : PB.LocalTrivialization U) :
    ∃ sigma : M → P, (∀ x ∈ U, PB.proj (sigma x) = x) ∧ ContinuousOn sigma U :=
  ⟨e.sect, fun _ hx => e.proj_sect hx, e.continuousOn_sect⟩

/-- **Restriction of a chart to a smaller open patch** (module docstring, D6):
    Stage 4 restricts patch charts to overlaps `U ∩ U'` and to window images. Every
    field is monotone in the patch, so this costs nothing — *in the total-function
    shape*; in a subtype shape the carrier type itself would change. -/
def restrict (e : PB.LocalTrivialization U) (V : Set M) (hV : IsOpen V) (hVU : V ⊆ U) :
    PB.LocalTrivialization V where
  toFun := e.toFun
  invFun := e.invFun
  open_baseSet := hV
  proj_toFun := fun p hp => e.proj_toFun p (hVU hp)
  proj_invFun := fun x hx g => e.proj_invFun x (hVU hx) g
  left_inv := fun p hp => e.left_inv p (hVU hp)
  right_inv := fun x hx g => e.right_inv x (hVU hx) g
  continuousOn_toFun := e.continuousOn_toFun.mono (Set.preimage_mono hVU)
  continuousOn_invFun := e.continuousOn_invFun.mono (Set.prod_mono hVU (subset_refl _))
  equivariant := fun g p hp => e.equivariant g p (hVU hp)

@[simp]
theorem restrict_coord (e : PB.LocalTrivialization U) (V : Set M) (hV : IsOpen V)
    (hVU : V ⊆ U) (p : P) : (e.restrict V hV hVU).coord p = e.coord p := rfl

@[simp]
theorem restrict_sect (e : PB.LocalTrivialization U) (V : Set M) (hV : IsOpen V)
    (hVU : V ⊆ U) (x : M) : (e.restrict V hV hVU).sect x = e.sect x := rfl

/-!
### S2c. Transition functions at the new grade
-/

/-- **The chart transition function** `g_{ij}(x) = c_j(σ_i(x))`.

    **Why this formula, and why it multiplies on the RIGHT** (module docstring, D4).
    With a LEFT action the fibre coordinates satisfy `c(h • p) = h * c(p)`, so the
    combination `c_i(p)⁻¹ * c_j(p)` is independent of the choice of `p` in the fibre
    while `c_j(p) * c_i(p)⁻¹` is *not* (it conjugates). Evaluating the well-defined
    combination at the choice-free point `p = σ_i(x)` gives exactly
    `1⁻¹ * c_j(σ_i x) = c_j(σ_i x)` — no `Classical.choose`, no well-definedness
    obligation. The resulting law is `c_j(p) = c_i(p) * g_{ij}(π p)`
    (`coord_eq_coord_mul_transition`) with cocycle `g_{ij} * g_{jk} = g_{ik}`. -/
def transition (e₁ : PB.LocalTrivialization U₁) (e₂ : PB.LocalTrivialization U₂)
    (x : M) : G :=
  e₂.coord (e₁.sect x)

/-- **The transport law**: on the overlap, the second chart's fibre coordinate is
    the first chart's, multiplied on the right by the transition. This is the exact
    statement Stage 4 uses to carry a lift endpoint from one patch into the next. -/
theorem coord_eq_coord_mul_transition (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) {p : P} (h₁ : PB.proj p ∈ U₁) (h₂ : PB.proj p ∈ U₂) :
    e₂.coord p = e₁.coord p * transition e₁ e₂ (PB.proj p) := by
  have hs : PB.proj (e₁.sect (PB.proj p)) ∈ U₂ := by rw [e₁.proj_sect h₁]; exact h₂
  calc e₂.coord p
      = e₂.coord (e₁.coord p • e₁.sect (PB.proj p)) := by rw [e₁.smul_sect h₁]
    _ = e₁.coord p * e₂.coord (e₁.sect (PB.proj p)) := e₂.coord_smul _ hs
    _ = e₁.coord p * transition e₁ e₂ (PB.proj p) := rfl

/-- The transition of a chart with itself is the identity. -/
@[simp]
theorem transition_self (e : PB.LocalTrivialization U) {x : M} (hx : x ∈ U) :
    transition e e x = 1 :=
  e.coord_sect hx

/-- **The cocycle law on triple overlaps**, `g_{ij} · g_{jk} = g_{ik}`.

    Proved afresh from the fibre-coordinate transport law rather than re-graded from
    `PrincipalBundle.transition_cocycle` (:260), because the composition order is
    the *opposite* one: the section-based transition of `PrincipalBundle.lean` is
    defined by `g • σ_U = σ_V` and composes on the LEFT (`g_VW * g_UV = g_UW`),
    while this chart-based transition multiplies fibre coordinates on the right and
    composes on the RIGHT. `transition_eq_transitionFunction` below pins the exact
    relation between the two (they are mutually inverse), so nothing is conflated. -/
theorem transition_cocycle (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) (e₃ : PB.LocalTrivialization U₃)
    {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) (h₃ : x ∈ U₃) :
    transition e₁ e₂ x * transition e₂ e₃ x = transition e₁ e₃ x := by
  have hproj : PB.proj (e₁.sect x) = x := e₁.proj_sect h₁
  have h := coord_eq_coord_mul_transition e₂ e₃ (p := e₁.sect x)
    (by rw [hproj]; exact h₂) (by rw [hproj]; exact h₃)
  rw [hproj] at h
  exact h.symm

/-- Transitions in opposite directions are inverse to each other. -/
theorem transition_mul_transition_symm (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) :
    transition e₁ e₂ x * transition e₂ e₁ x = 1 := by
  rw [transition_cocycle e₁ e₂ e₁ h₁ h₂ h₁]
  exact transition_self e₁ h₁

/-- The transition is continuous on the overlap. (`transition = coord₂ ∘ sect₁`.)
    Stage 4 needs at least this; *differentiability* of the transition is a
    smooth-grade fact this topological layer deliberately does not provide. -/
theorem continuousOn_transition (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) :
    ContinuousOn (transition e₁ e₂) (U₁ ∩ U₂) := by
  have h1 : ContinuousOn e₁.sect (U₁ ∩ U₂) :=
    e₁.continuousOn_sect.mono Set.inter_subset_left
  have hmaps : Set.MapsTo e₁.sect (U₁ ∩ U₂) (PB.proj ⁻¹' U₂) := by
    intro x hx
    simp only [Set.mem_preimage, e₁.proj_sect hx.1]
    exact hx.2
  exact e₂.continuousOn_coord.comp h1 hmaps

/-- The transition relates the two canonical sections: `σ_i(x) = g_{ij}(x) • σ_j(x)`. -/
theorem sect_eq_transition_smul (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) :
    e₁.sect x = transition e₁ e₂ x • e₂.sect x := by
  have hproj : PB.proj (e₁.sect x) = x := e₁.proj_sect h₁
  have h := e₂.smul_sect (p := e₁.sect x) (by rw [hproj]; exact h₂)
  rw [hproj] at h
  exact h.symm

/-- **The bridge to the pre-existing section-based transition** (`PrincipalBundle.
    transitionFunction`, :246): the chart transition `g_{ij}` is the *section*
    transition taken in the OPPOSITE order, `g_{ij}(x) = h_{ji}(x)` where
    `h_{ji} • σ_j = σ_i`. Combined with `PrincipalBundle.transition_cocycle`'s
    left-composition law `h_VW * h_UV = h_UW`, this is exactly the order reversal
    recorded in the docstring of `transition_cocycle` above. Proved by torsor
    uniqueness. -/
theorem transition_eq_transitionFunction (e₁ : PB.LocalTrivialization U₁)
    (e₂ : PB.LocalTrivialization U₂) {x : M} (h₁ : x ∈ U₁) (h₂ : x ∈ U₂) :
    transition e₁ e₂ x
      = PB.transitionFunction U₂ U₁ e₂.toLocalSection e₁.toLocalSection x ⟨h₂, h₁⟩ := by
  have hfib : PB.proj (e₂.sect x) = PB.proj (e₁.sect x) := by
    rw [e₂.proj_sect h₂, e₁.proj_sect h₁]
  have huniq := (PB.fiber_is_torsor (e₂.sect x) (e₁.sect x) hfib).choose_spec.2
  exact huniq _ (sect_eq_transition_smul e₁ e₂ h₁ h₂).symm

end PrincipalBundle.LocalTrivialization

/-!
### S2d (first half). The global trivialization is a local one over `univ`
-/

/-- **A global trivialization is a local trivialization over `Set.univ`.** The
    total-function field shape (module docstring, D3) makes this near-definitional:
    the underlying `Homeomorph P (M × G)` already *is* the chart map. -/
def PrincipalBundle.Trivialization.toLocalTrivialization {PB : PrincipalBundle G P M}
    (t : PB.Trivialization) : PB.LocalTrivialization (Set.univ : Set M) where
  toFun := t.toHomeomorph
  invFun := t.toHomeomorph.symm
  open_baseSet := isOpen_univ
  proj_toFun := fun p _ => t.proj_commutes p
  proj_invFun := fun x _ g => by
    rw [← t.proj_commutes, t.toHomeomorph.apply_symm_apply]
  left_inv := fun p _ => t.toHomeomorph.symm_apply_apply p
  right_inv := fun x _ g => t.toHomeomorph.apply_symm_apply (x, g)
  continuousOn_toFun := t.toHomeomorph.continuous.continuousOn
  continuousOn_invFun := t.toHomeomorph.symm.continuous.continuousOn
  equivariant := fun g p _ => t.equivariant g p

/-!
### S2b. Locally trivial principal bundles
-/

/-- **A locally trivial principal `G`-bundle**: a `PrincipalBundle` together with an
    *indexed* open cover of the base and an equivariant chart over each patch.

    **Why the cover is indexed and why `ι` is a parameter** (module docstring, D1/D2).
    The consumer is Stage 4's Lebesgue-number subdivision of `[0,1]` against the
    pulled-back cover `{γ⁻¹(U i)}`; Mathlib's engine for that
    (`exists_monotone_Icc_subset_open_cover_unitInterval`, and
    `lebesgue_number_lemma_of_metric` beneath it) takes an *indexed* family and
    returns an *index*, which then names the chart to solve in. A `Set (Set M)`
    cover would return a set member and force a dependent lookup
    `Π U ∈ 𝒰, LocalTrivialization PB U` into every window. `ι` is a structure
    parameter rather than a field so that it slots into the Lebesgue lemma's
    `{ι : Sort*}` without inflating the structure's universe.

    The cover is a field of the *bundle*, not something read off the trivializations
    (Mathlib's `Bundle.Trivialization` carries its `baseSet` internally): the
    subdivision step consumes openness and the union alone and never touches a
    chart. -/
structure LocallyTrivialPrincipalBundle (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (P : Type*) [TopologicalSpace P] [MulAction G P]
    (M : Type*) [TopologicalSpace M] (ι : Type*)
    extends PrincipalBundle G P M where
  /-- The patches of the trivializing cover. -/
  baseSet : ι → Set M
  /-- Each patch is open. -/
  open_baseSet : ∀ i, IsOpen (baseSet i)
  /-- The patches cover the base. -/
  cover : ⋃ i, baseSet i = Set.univ
  /-- An equivariant chart over each patch. -/
  triv : ∀ i, toPrincipalBundle.LocalTrivialization (baseSet i)

namespace LocallyTrivialPrincipalBundle

variable {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι)

/-- **Every point lies in some patch.** -/
theorem exists_mem_baseSet (x : M) : ∃ i, x ∈ LTB.baseSet i := by
  have hx : x ∈ (Set.univ : Set M) := Set.mem_univ x
  rw [← LTB.cover] at hx
  simpa using hx

/-- **S2b: local sections EXIST over every patch, with continuity.** This is the
    guarantee `PrincipalBundle` alone cannot supply — `LocalSection` there is a
    structure with no inhabitation theorem and no continuity field, which is exactly
    why the topological horizontal-lift marker has no chart to be solved in. -/
theorem localSection_exists (i : ι) :
    ∃ sigma : M → P, (∀ x ∈ LTB.baseSet i, LTB.proj (sigma x) = x) ∧
      ContinuousOn sigma (LTB.baseSet i) :=
  (LTB.triv i).localSection_exists

/-- The `LocalSection`-record form of `localSection_exists`, for the pre-existing
    `PrincipalBundle` API (`transitionFunction` and friends consume this shape). -/
theorem localSection_nonempty (i : ι) :
    Nonempty (LTB.toPrincipalBundle.LocalSection (LTB.baseSet i)) :=
  ⟨(LTB.triv i).toLocalSection⟩

/-- **A global section through any prescribed point of any patch** — the concrete
    consequence: over a patch the bundle looks like a product, so points of the
    fibre are named by group elements. -/
theorem exists_mem_fiber_with_coord (i : ι) {x : M} (hx : x ∈ LTB.baseSet i) (g : G) :
    ∃ p : P, LTB.proj p = x ∧ (LTB.triv i).coord p = g :=
  ⟨g • (LTB.triv i).sect x, by
      rw [LTB.action_preserves_fiber, (LTB.triv i).proj_sect hx], by
      rw [(LTB.triv i).coord_smul g (by rw [(LTB.triv i).proj_sect hx]; exact hx),
        (LTB.triv i).coord_sect hx, mul_one]⟩

/-- The bundle-level transition function between two patches. -/
def transition (i j : ι) (x : M) : G :=
  PrincipalBundle.LocalTrivialization.transition (LTB.triv i) (LTB.triv j) x

/-- **The cocycle law at the bundle grade** (S2c): `g_{ij} · g_{jk} = g_{ik}` on
    triple overlaps. -/
theorem transition_cocycle {i j k : ι} {x : M} (hi : x ∈ LTB.baseSet i)
    (hj : x ∈ LTB.baseSet j) (hk : x ∈ LTB.baseSet k) :
    LTB.transition i j x * LTB.transition j k x = LTB.transition i k x :=
  PrincipalBundle.LocalTrivialization.transition_cocycle _ _ _ hi hj hk

/-- The bundle-grade transport law: the chart-`j` coordinate of a point is the
    chart-`i` coordinate times the transition. -/
theorem coord_eq_coord_mul_transition {i j : ι} {p : P} (hi : LTB.proj p ∈ LTB.baseSet i)
    (hj : LTB.proj p ∈ LTB.baseSet j) :
    (LTB.triv j).coord p = (LTB.triv i).coord p * LTB.transition i j (LTB.proj p) :=
  PrincipalBundle.LocalTrivialization.coord_eq_coord_mul_transition _ _ hi hj

/-- The bundle-grade transition is continuous on the overlap. -/
theorem continuousOn_transition (i j : ι) :
    ContinuousOn (LTB.transition i j) (LTB.baseSet i ∩ LTB.baseSet j) :=
  PrincipalBundle.LocalTrivialization.continuousOn_transition _ _

/-!
#### Stage 4's opening move, landed: subdivision of a path against the cover
-/

/-- **Any continuous base path is cut into finitely many closed windows, each
    inside a single patch.**

    This is Stage 4's first step (module docstring, D1) proved here, against the
    real field shape, as the mechanical check that the shape is right: the cover is
    pulled back along `γ`, Mathlib's
    `exists_monotone_Icc_subset_open_cover_unitInterval` (Lebesgue number for the
    compact `[0,1]`) produces the monotone eventually-`1` subdivision `t`, and
    because the family is *indexed* the per-window patch comes back as an honest
    index `idx : ℕ → ι` rather than a set member.

    The subdivision is delivered in REAL coordinates (`t : ℕ → ℝ` with
    `t n ∈ [0,1]`), not in the `↥unitInterval` subtype Mathlib works in, because the
    consumers — `hasDerivWithinAt_Icc_glue`, `abelianHorizontalLift_concat`
    (`HorizontalLiftPicard.lean`) — state their windows as `Set.Icc (0:ℝ) t*` and
    `Set.Icc t* (1:ℝ)`.

    Note what is NOT claimed: the windows are handed over, not solved on. Splicing
    the chart solutions is Stage 4 proper, and it must transport the solution
    through `transition` first — the two patches' lift fields do not agree at a
    seam (the s784 corner finding). -/
theorem exists_subdivision_along_path (γ : ℝ → M) (hγ : Continuous γ) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      (∀ n, t n ∈ Set.Icc (0 : ℝ) 1) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) := by
  classical
  have hcont : Continuous (fun s : I => γ (s : ℝ)) := hγ.comp continuous_subtype_val
  have hopen : ∀ i, IsOpen ((fun s : I => γ (s : ℝ)) ⁻¹' LTB.baseSet i) :=
    fun i => (LTB.open_baseSet i).preimage hcont
  have hcover : (Set.univ : Set I) ⊆ ⋃ i, (fun s : I => γ (s : ℝ)) ⁻¹' LTB.baseSet i := by
    intro s _
    obtain ⟨i, hi⟩ := LTB.exists_mem_baseSet (γ (s : ℝ))
    exact Set.mem_iUnion.mpr ⟨i, hi⟩
  obtain ⟨t, ht0, htmono, ⟨N, hN⟩, hsub⟩ :=
    exists_monotone_Icc_subset_open_cover_unitInterval hopen hcover
  choose idx hidx using hsub
  refine ⟨fun n => (t n : ℝ), idx, ?_, ?_, ⟨N, ?_⟩, ?_, ?_⟩
  · show ((t 0 : I) : ℝ) = 0
    rw [ht0]
    exact Set.Icc.coe_zero
  · exact fun a b hab => htmono hab
  · intro m hm
    show ((t m : I) : ℝ) = 1
    rw [hN m hm]
    exact Set.Icc.coe_one
  · exact fun n => (t n).2
  · intro n s hs
    have hs0 : (0 : ℝ) ≤ s := le_trans (t n).2.1 hs.1
    have hs1 : s ≤ 1 := le_trans hs.2 (t (n + 1)).2.2
    exact hidx n (show (⟨s, ⟨hs0, hs1⟩⟩ : I) ∈ Set.Icc (t n) (t (n + 1)) from ⟨hs.1, hs.2⟩)

/-- **Seams live in overlaps for free** (module docstring, D7). Because the
    subdivision windows are CLOSED intervals sharing their endpoints, the handover
    point of two consecutive windows lies in both patches — no extra hypothesis, and
    exactly the hinge Stage 4 needs to apply the transport law at the seam.

    Stated over abstract subdivision data so that it applies verbatim to the output
    of `exists_subdivision_along_path`. -/
theorem seam_mem_overlap {t : ℕ → ℝ} {idx : ℕ → ι} {γ : ℝ → M} (htmono : Monotone t)
    (hwin : ∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) (n : ℕ) :
    γ (t (n + 1)) ∈ LTB.baseSet (idx n) ∩ LTB.baseSet (idx (n + 1)) :=
  ⟨hwin n _ ⟨htmono (Nat.le_succ n), le_refl _⟩,
    hwin (n + 1) _ ⟨le_refl _, htmono (Nat.le_succ (n + 1))⟩⟩

end LocallyTrivialPrincipalBundle

/-!
### S2d. The bridge: a global trivialization yields a locally trivial bundle
-/

/-- **S2d: the new structure generalizes the old.** A bundle with a *global*
    trivialization is locally trivial over the one-patch cover `U = univ` indexed by
    `Unit`. Together with the probes below this makes `LocallyTrivialPrincipalBundle`
    demonstrably inhabited — the structure is not a vacuous interface. -/
def PrincipalBundle.Trivialization.toLocallyTrivial {PB : PrincipalBundle G P M}
    (t : PB.Trivialization) : LocallyTrivialPrincipalBundle G P M Unit where
  toPrincipalBundle := PB
  baseSet := fun _ => Set.univ
  open_baseSet := fun _ => isOpen_univ
  cover := Set.iUnion_const _
  triv := fun _ => t.toLocalTrivialization

/-- A trivializable bundle is locally trivial — and the local-triviality structure
    obtained sits over *that very bundle*, not merely over some bundle with the same
    carriers (the `toPrincipalBundle = PB` conjunct is what makes this a
    generalization statement rather than a bare inhabitation claim). -/
theorem PrincipalBundle.IsTrivializable.locallyTrivial {PB : PrincipalBundle G P M}
    (h : PB.IsTrivializable) :
    ∃ LTB : LocallyTrivialPrincipalBundle G P M Unit, LTB.toPrincipalBundle = PB :=
  h.elim fun t => ⟨t.toLocallyTrivial, rfl⟩

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry PrincipalBundle.LocalTrivialization.proj_sect
assert_no_sorry PrincipalBundle.LocalTrivialization.coord_sect
assert_no_sorry PrincipalBundle.LocalTrivialization.coord_smul
assert_no_sorry PrincipalBundle.LocalTrivialization.smul_sect
assert_no_sorry PrincipalBundle.LocalTrivialization.division_eq_coord
assert_no_sorry PrincipalBundle.LocalTrivialization.eq_of_coord_eq
assert_no_sorry PrincipalBundle.LocalTrivialization.continuousOn_coord
assert_no_sorry PrincipalBundle.LocalTrivialization.continuousOn_sect
assert_no_sorry PrincipalBundle.LocalTrivialization.toLocalSection
assert_no_sorry PrincipalBundle.LocalTrivialization.localSection_exists
assert_no_sorry PrincipalBundle.LocalTrivialization.restrict
assert_no_sorry PrincipalBundle.LocalTrivialization.transition
assert_no_sorry PrincipalBundle.LocalTrivialization.coord_eq_coord_mul_transition
assert_no_sorry PrincipalBundle.LocalTrivialization.transition_self
assert_no_sorry PrincipalBundle.LocalTrivialization.transition_cocycle
assert_no_sorry PrincipalBundle.LocalTrivialization.transition_mul_transition_symm
assert_no_sorry PrincipalBundle.LocalTrivialization.continuousOn_transition
assert_no_sorry PrincipalBundle.LocalTrivialization.sect_eq_transition_smul
assert_no_sorry PrincipalBundle.LocalTrivialization.transition_eq_transitionFunction
assert_no_sorry PrincipalBundle.Trivialization.toLocalTrivialization
assert_no_sorry LocallyTrivialPrincipalBundle.exists_mem_baseSet
assert_no_sorry LocallyTrivialPrincipalBundle.localSection_exists
assert_no_sorry LocallyTrivialPrincipalBundle.localSection_nonempty
assert_no_sorry LocallyTrivialPrincipalBundle.exists_mem_fiber_with_coord
assert_no_sorry LocallyTrivialPrincipalBundle.transition_cocycle
assert_no_sorry LocallyTrivialPrincipalBundle.coord_eq_coord_mul_transition
assert_no_sorry LocallyTrivialPrincipalBundle.continuousOn_transition
assert_no_sorry LocallyTrivialPrincipalBundle.exists_subdivision_along_path
assert_no_sorry LocallyTrivialPrincipalBundle.seam_mem_overlap
assert_no_sorry PrincipalBundle.Trivialization.toLocallyTrivial
assert_no_sorry PrincipalBundle.IsTrivializable.locallyTrivial

/-! ## Inline tests (`#check` / `example`) -/

#check @PrincipalBundle.LocalTrivialization
#check @LocallyTrivialPrincipalBundle
#check @LocallyTrivialPrincipalBundle.exists_subdivision_along_path

section Probes

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]

/-- **PROBE 1 (inhabitation, base case).** The group over a point, `G → Unit`, is a
    principal `G`-bundle: `G` acts on itself by left multiplication, freely and
    transitively, and the projection is constant. -/
def probeUnitBundle : PrincipalBundle G G Unit where
  proj := fun _ => ()
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨1, rfl⟩
  action_continuous := continuous_mul
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g h => by
    have h' : g * p = 1 * p := by rw [one_mul]; simpa [smul_eq_mul] using h
    exact mul_right_cancel h'
  action_transitive := fun p q _ => ⟨q * p⁻¹, by simp [smul_eq_mul]⟩
  -- The group acting on itself: division `(p, q) ↦ q * p⁻¹`, continuous everywhere.
  division_continuous := ⟨fun pq => pq.2 * pq.1⁻¹,
    (continuous_snd.mul continuous_fst.inv).continuousOn, fun p q _ => by simp [smul_eq_mul]⟩

/-- **PROBE 1 (continued).** It carries a global trivialization `G ≅ Unit × G`. -/
def probeUnitTrivialization : (probeUnitBundle (G := G)).Trivialization where
  toHomeomorph :=
    { toFun := fun g => ((), g)
      invFun := Prod.snd
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl
      continuous_toFun := continuous_const.prodMk continuous_id
      continuous_invFun := continuous_snd }
  proj_commutes := fun _ => rfl
  equivariant := fun _ _ => rfl

-- **PROBE 1 (payoff).** Hence `LocallyTrivialPrincipalBundle` is INHABITED: the new
-- structure is not a vacuous interface, and the bridge from the pre-existing global
-- `Trivialization` really does construct one.
example : LocallyTrivialPrincipalBundle G G Unit Unit :=
  (probeUnitTrivialization (G := G)).toLocallyTrivial

-- **PROBE 2 (the fields do what the docstring says).** In the one-patch bundle the
-- fibre coordinate is the identity, the canonical section is `1`, and the transition
-- between the (unique) patch and itself is trivial — the cocycle law instantiates.
example (g : G) :
    ((probeUnitTrivialization (G := G)).toLocallyTrivial.triv ()).coord g = g := rfl

example :
    (probeUnitTrivialization (G := G)).toLocallyTrivial.transition () () () = 1 :=
  PrincipalBundle.LocalTrivialization.transition_self _ (Set.mem_univ _)

-- **PROBE 3 (the money probe — the consumer really is served).** Stage 4's
-- subdivision runs against a genuine instance: any continuous path in the base of
-- the probe bundle is cut into closed windows, each inside a single patch, and the
-- seam of consecutive windows lies in the overlap.
example (γ : ℝ → Unit) (hγ : Continuous γ) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → Unit),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      (∀ n, t n ∈ Set.Icc (0 : ℝ) 1) ∧
      (∀ n, ∀ s ∈ Set.Icc (t n) (t (n + 1)),
        γ s ∈ (probeUnitTrivialization (G := G)).toLocallyTrivial.baseSet (idx n)) :=
  (probeUnitTrivialization (G := G)).toLocallyTrivial.exists_subdivision_along_path γ hγ

-- **PROBE 4 (restriction).** A chart restricts to any open subpatch, and the
-- restriction has the same fibre coordinate — the identity Stage 4 relies on when it
-- restricts a patch chart to an overlap.
example {P : Type*} [TopologicalSpace P] [MulAction G P] {M : Type*} [TopologicalSpace M]
    {PB : PrincipalBundle G P M} {U V : Set M} (e : PB.LocalTrivialization U)
    (hV : IsOpen V) (hVU : V ⊆ U) (p : P) :
    (e.restrict V hV hVU).coord p = e.coord p := rfl

-- **PROBE 5 (session 919: charts give the division field).** The chart coordinates of
-- any locally trivial bundle satisfy every hypothesis of
-- `hasContinuousDivision_of_local_coords`, so `division_continuous` is derivable from the
-- trivializations; the lemma's hypotheses are met by real chart data, not vacuous.
example {P : Type*} [TopologicalSpace P] [MulAction G P] {M : Type*} [TopologicalSpace M]
    {ι : Type*} (LTB : LocallyTrivialPrincipalBundle G P M ι) :
    HasContinuousDivision G LTB.proj :=
  hasContinuousDivision_of_local_coords LTB.proj LTB.proj_continuous LTB.baseSet
    LTB.open_baseSet LTB.exists_mem_baseSet (fun i => (LTB.triv i).coord)
    (fun i => (LTB.triv i).continuousOn_coord) (fun i g _ hp => (LTB.triv i).coord_smul g hp)
    LTB.action_transitive

end Probes
end PhysProof
-- ============================================================

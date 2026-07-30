import Mathlib.Logic.Equiv.Basic
import Mathlib.Data.Fin.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.ExponentialBounds

/- @dashboard
id: triangle_pattern_meta
label: Triangle Pattern — meta-theoretic abstraction (TriangleFamily)
domain: information_theory
phase: 11
difficulty: medium
blocks:
blockedBy: information_thermodynamic_triangle, bekenstein_bousso_triangle, pregeometry_discrete_minimum_triangle, constructor_impossibility_triangle
desc: Meta-theoretical scaffold abstracting the Triangle pattern that crystallised across sessions 272 (InformationThermodynamics/Triangle), 276 (Holography/BekensteinBousso), 280 (Pregeometry/Triangle), and 469 (ConstructorTheory/ImpossibilityTriangle). Defines the `TriangleFamily` structure: three vertex types + one shared-role type + three projection functions + a unity predicate. ST-B5 of the OTS H1 horizon (session 498). Session 573 honesty-corrected this slot: the prior vacuous `∃σ,True` companion sorry was replaced by the proven value-level fact `triangleFamily_sameRole_commonRole_heq`; the full vertex-permutation iso uniqueness remains an OPEN prose research question (not cleanly statable without CategoryTheory).
relevance: The Triangle pattern was first noticed (s272) as a coincidence — three Validation measurements at `kT ln 2`. By s469 it had become a proper template across four families, with three positive-numerical-through-line variants and one negative-type-membership variant. The pattern compresses ~1200 LOC of Foundations code into one mental shape; making that shape type-explicit lets future Triangle extractions instantiate the typeclass and inherit a uniform set of unity theorems instead of re-deriving them per family.
diffRationale: Adds `PhysProof/Foundations/TrianglePattern.lean` defining the `TriangleFamily` structure with three vertex types and a Role type, one concrete `exampleSumTriangle` (numerical, sum-to-6), three projection lemmas, and (session 573) the proven value-level fact `triangleFamily_sameRole_commonRole_heq` — which replaced a prior vacuous `∃σ,True` companion sorry per core principle #5.
ref: Mac Lane, *Categories for the Working Mathematician*, Ch. III (cospans); docs/TRIANGLE-PATTERN.md (project memo, s469); CLAUDE.md § "Emerging shape — three Triangle families across the Foundations subdirectory"
url: https://en.wikipedia.org/wiki/Cospan
links:
  - Mac Lane, Categories for the Working Mathematician | https://link.springer.com/book/10.1007/978-1-4757-4721-8 | book
  - Deutsch, Constructor Theory (2013) | https://arxiv.org/abs/1210.7439 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
This file gives a type-level name to a recurring shape the project kept stumbling on: across four corners of physics, three different measurements turn out to converge on one shared number, like three roads meeting at a single town. It abstracts that "Triangle" pattern into a Lean record, TriangleFamily, carrying three vertex types, a shared Role type, three projection functions, and a unity predicate forcing all three canonical witnesses to project to the same value. Following the cospan idiom of Mac Lane's Categories for the Working Mathematician and the project's TRIANGLE-PATTERN memo, it derives commonRole and the projection lemmas rho1/2/3_eq_commonRole, bundled as all_projections_eq_commonRole. Three concrete instances tie the scaffold to real physics: infoThermoFamilyAbstract pins the Landauer/Szilard fixed point Real.log 2, holographicFamilyAbstract pins the Bekenstein-Bousso entropy constant 1/4, and pregeometricFamilyAbstractAtMin pins the minimum quantum 1; infoThermo_holographic_pregeometric_throughlines_distinct proves these three through-lines are genuinely separate reals using Mathlib's Real.log_two_gt_d9/lt_d9 bounds. The file is fully proved with zero real sorrys and zero axioms — the five textual "sorry" mentions all describe a vacuous placeholder that session 573 deliberately removed, replacing it with the honestly statable triangleFamily_sameRole_commonRole_heq. The stronger uniqueness-up-to-permutation claim is openly declared an OPEN prose research question, not a Lean theorem, because it is not cleanly statable without category-theoretic cospan machinery the structure does not yet carry.
-/

/- PLAIN
Picture three different recipes — one measured in cups, one in grams, one in spoonfuls — that, once converted, all make exactly the same number of muffins; like three roads meeting at one town, this file builds a reusable label, a **TriangleFamily**, for "three separate ingredients that always add up to one shared answer." It then files three real examples under that label (their shared answers being roughly 0.69, a quarter, and one) and proves those three answers really are different numbers, so the label can tell its examples apart. Whether two such triangles count as the same once you reorder their corners is left an honest open question. An earlier empty-promise version of one statement was thrown out and replaced with a smaller claim the file can actually back up.
confidence: 80
breaks: the muffin image reads the three shared numbers as literal counts rather than physics fixed points (Landauer log 2, Bekenstein 1/4), and the single drawn triangle shows the converge-to-one shape but not the proof that the three families' answers differ.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="12" r="3.4" stroke="var(--text2)"/>
  <circle cx="14" cy="60" r="3.4" stroke="var(--text2)"/>
  <circle cx="66" cy="60" r="3.4" stroke="var(--text2)"/>
  <line x1="40" y1="15.4" x2="40" y2="37.3" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="16.8" y1="58" x2="36.3" y2="44.6" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="63.2" y1="58" x2="43.7" y2="44.6" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="42" r="4.5" fill="var(--green)" stroke="var(--green)"/>
  <path d="M 17 63 Q 40 78 63 63" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="21,60 16.5,63 21,66" stroke="var(--amber)"/>
  <polyline points="59,60 63.5,63 59,66" stroke="var(--amber)"/>
</svg>
-/
/-!
# Triangle Pattern — Meta-theoretic Abstraction

A `TriangleFamily` is a Lean record carrying three vertex types
plus one shared `Role` type plus three projection functions, along
with a predicate asserting that the three projections all hit the
same Role value (the *through-line*). This is the type-level
abstraction of the pattern that crystallised across sessions
272–469 in `PhysProof/Foundations/`.

## What is being abstracted

Four Triangle families currently exist in the project:

1. **InformationThermodynamics/Triangle.lean** (s272) — Landauer /
   Szilard / Mandelstam-Tamm. Role = `ℝ`, value = `kT ln 2`.
2. **Holography/BekensteinBousso.lean** (s276) — three holographic
   bounds. Role = `ℚ`, value = `1/4`.
3. **Pregeometry/Triangle.lean** (s280) — three quantum-gravity
   minimum-quanta. Role = `ℝ`, value `≥ 1`.
4. **ConstructorTheory/ImpossibilityTriangle.lean** (s469) — three
   no-go theorems. Role = `FundamentalImpossibility` (enum type),
   value = type-membership.

The first three pin a *positive numerical value*. The fourth pins
*type membership* in an enum. Both variants are captured by the
same `TriangleFamily` shape: three vertices, one Role, three
projections, one unity predicate.

## The uniqueness question (ST-B5 main result, OPEN)

> Given a fixed `Role` type `R` and a fixed value `target : R`, the
> `TriangleFamily` instances `T` with `T.Role = R` and
> `T.ρᵢ T.vᵢ = target` for `i = 1,2,3` are unique up to permutation
> of the vertex indices.

This is *non-trivial* because the three vertex types `V₁, V₂, V₃`
can differ across two instances. The "uniqueness up to permutation"
is a claim about the *category* of TriangleFamily instances. A
clean Mathlib formalisation requires a category-theoretic setup
(`CategoryTheory.Limits.Cospans` or similar) that the four current
families do not depend on.

This question is **OPEN as a prose research question**, not a Lean
theorem: it is not cleanly statable over the universe-polymorphic
`TriangleFamily` (the three vertex types inhabit independent universes
`u₁, u₂, u₃`, and `unity` collapses the three projection *values* to a
single `commonRole`, leaving any vertex permutation value-level
decorative), so a faithful statement awaits the category-theoretic
cospan setup. Session 573 *removed* the prior vacuous placeholder
`triangleFamily_isomorphic_via_role_unconditional` (conclusion
`∃ σ, True`, body `sorry` — a core-principle-#5 violation) and proves
instead the honestly-statable value-level fact
`triangleFamily_sameRole_commonRole_heq` below. -/

namespace TrianglePattern

universe u₁ u₂ u₃ u₄

/-- A `TriangleFamily` packs three vertices and one shared-role
type, with three projection functions and a unity predicate
asserting the three vertices project to the same Role value.

This is the type-level abstraction of the Triangle pattern that
crystallised across sessions 272–469 in `Foundations/`.

`@[nolint checkUnivs]` (s573): the four universe parameters (three
heterogeneous vertex types + the shared Role type) legitimately only
co-occur — the bundle is heterogeneous by design and is used with
explicit universe arguments. This is the false-positive case the
`checkUnivs` linter documents. Surfaced when the module was wired into
the root build (it had been orphaned). -/
@[nolint checkUnivs]
structure TriangleFamily where
  /-- The first vertex's type. -/
  V₁ : Type u₁
  /-- The second vertex's type. -/
  V₂ : Type u₂
  /-- The third vertex's type. -/
  V₃ : Type u₃
  /-- The shared through-line type. All three vertices project here. -/
  Role : Type u₄
  /-- Projection of the first vertex into the Role. -/
  ρ₁ : V₁ → Role
  /-- Projection of the second vertex into the Role. -/
  ρ₂ : V₂ → Role
  /-- Projection of the third vertex into the Role. -/
  ρ₃ : V₃ → Role
  /-- Canonical first-vertex witness. -/
  v₁ : V₁
  /-- Canonical second-vertex witness. -/
  v₂ : V₂
  /-- Canonical third-vertex witness. -/
  v₃ : V₃
  /-- The through-line: all three projections of the canonical
  witnesses hit the same Role value. -/
  unity : ρ₁ v₁ = ρ₂ v₂ ∧ ρ₂ v₂ = ρ₃ v₃

namespace TriangleFamily

variable (T : TriangleFamily.{u₁, u₂, u₃, u₄})

/-- The common Role value pinned by all three sides — extracted
from `unity`. -/
@[simp]
def commonRole : T.Role := T.ρ₁ T.v₁

/-- `ρ₁ v₁ = commonRole` definitionally. -/
@[simp]
theorem rho1_eq_commonRole : T.ρ₁ T.v₁ = T.commonRole := rfl

/-- `ρ₂ v₂ = commonRole` via `unity.1`. -/
@[simp]
theorem rho2_eq_commonRole : T.ρ₂ T.v₂ = T.commonRole := T.unity.1.symm

/-- `ρ₃ v₃ = commonRole` via `unity.1 + unity.2`. -/
@[simp]
theorem rho3_eq_commonRole : T.ρ₃ T.v₃ = T.commonRole := by
  show T.ρ₃ T.v₃ = T.ρ₁ T.v₁
  rw [T.unity.1, T.unity.2]

/-- **All three projections hit `commonRole`** (s498, ST-B5 Artifact 6).
    Convenience packaging of `rho1/2/3_eq_commonRole` as a single
    tuple. Useful for case-analysis on the through-line: any inhabitant
    of the proof produces all three projection equalities at once. -/
theorem all_projections_eq_commonRole :
    T.ρ₁ T.v₁ = T.commonRole
  ∧ T.ρ₂ T.v₂ = T.commonRole
  ∧ T.ρ₃ T.v₃ = T.commonRole :=
  ⟨T.rho1_eq_commonRole, T.rho2_eq_commonRole, T.rho3_eq_commonRole⟩

end TriangleFamily

/-- A small numerical-through-line example: three pairs of natural
numbers all summing to 6. Demonstrates the typeclass shape without
introducing any cross-file dependency. The four real Triangle
families live in `Foundations/InformationThermodynamics/Triangle.lean`,
`Foundations/Holography/BekensteinBousso.lean`,
`Foundations/Pregeometry/Triangle.lean`, and
`Foundations/ConstructorTheory/ImpossibilityTriangle.lean`. -/
def exampleSumTriangle : TriangleFamily.{0, 0, 0, 0} where
  V₁ := ℕ × ℕ
  V₂ := ℕ × ℕ
  V₃ := ℕ × ℕ
  Role := ℕ
  ρ₁ := fun p => p.1 + p.2
  ρ₂ := fun p => p.1 + p.2
  ρ₃ := fun p => p.1 + p.2
  v₁ := (1, 5)
  v₂ := (2, 4)
  v₃ := (3, 3)
  unity := ⟨rfl, rfl⟩

example : exampleSumTriangle.commonRole = (6 : ℕ) := rfl

/-- **Info-thermodynamic through-line witnessed at the meta-level**
    (session 498, ST-B5 Artifact 2).

    The information-thermodynamic Triangle (s272,
    `Foundations/InformationThermodynamics/ThermoTriangle.lean`)
    witnesses three measurements at the fixed point `kT ln 2`. In
    natural units (k_B = T = 1), the through-line collapses to
    `Real.log 2`. This `TriangleFamily` records the bare structural
    claim without depending on the heavy measurement-and-validation
    machinery of the real Triangle file — three identity functions
    on `Real.log 2`.

    **Why a meta-instance, not an actual instance of the s272
    Triangle.** The s272 `InformationThermodynamics.Triangle` has
    `Measurement` fields whose projection-to-ℝ requires the
    Validation file's full conversion machinery (units, error bars,
    rational normalisation against `kT ln 2`). Importing all of
    that here would invert the dependency: `TrianglePattern.lean`
    would become downstream of the four Triangle files instead of
    upstream of them, which defeats the purpose of having a
    standalone meta-structure.

    Instead, this instance captures the *abstract claim* the s272
    Triangle makes — that there exist three vertex-types projecting
    into ℝ at the same value `Real.log 2` — as a self-contained
    witness. The richer Validation-anchored instance lives in a
    future `TrianglePatternInstances.lean` that imports the four
    families and provides their full `TriangleFamily` rendering.

    Charter Layer 1, structural-foundations meta-theorem. -/
noncomputable def infoThermoFamilyAbstract : TriangleFamily.{0, 0, 0, 0} where
  V₁ := Unit
  V₂ := Unit
  V₃ := Unit
  Role := ℝ
  ρ₁ := fun _ => Real.log 2
  ρ₂ := fun _ => Real.log 2
  ρ₃ := fun _ => Real.log 2
  v₁ := ()
  v₂ := ()
  v₃ := ()
  unity := ⟨rfl, rfl⟩

@[simp]
theorem infoThermoFamilyAbstract_commonRole :
    infoThermoFamilyAbstract.commonRole = Real.log 2 := rfl

/-- **Holographic through-line witnessed at the meta-level**
    (session 498, ST-B5 Artifact 3).

    The holographic Triangle (s276,
    `Foundations/Holography/BekensteinBousso.lean`) witnesses three
    holographic bounds at the geometric constant `1/4`:
    - Weak-gravity bound (Bekenstein 1973)
    - Covariant Bousso bound (Bousso 1999)
    - Horizon-saturation ratio (Bekenstein-Hawking 1975)

    All three normalise to the same dimensionless `1/4` (entropy per
    unit area in natural units). This `TriangleFamily` records the
    bare structural claim without depending on the heavy
    BekensteinBousso module — three identity functions on `(1 : ℝ) / 4`.

    Pairs with `infoThermoFamilyAbstract` (s498 Artifact 2) to show
    the `TriangleFamily` shape captures positive-numerical-through-line
    Triangle families in general. The pregeometric Triangle's
    minimum-quantum (`≥ 1`) and the constructor-impossibility
    Triangle's type-membership variants are deferred — the latter
    needs a generalised `unity` predicate the current structure
    doesn't yet support (see TrianglePattern.lean docstring §
    "Design").

    Charter Layer 1, structural-foundations meta-theorem. -/
noncomputable def holographicFamilyAbstract : TriangleFamily.{0, 0, 0, 0} where
  V₁ := Unit
  V₂ := Unit
  V₃ := Unit
  Role := ℝ
  ρ₁ := fun _ => (1 : ℝ) / 4
  ρ₂ := fun _ => (1 : ℝ) / 4
  ρ₃ := fun _ => (1 : ℝ) / 4
  v₁ := ()
  v₂ := ()
  v₃ := ()
  unity := ⟨rfl, rfl⟩

@[simp]
theorem holographicFamilyAbstract_commonRole :
    holographicFamilyAbstract.commonRole = (1 : ℝ) / 4 := rfl

/-- **Pregeometric through-line at its minimum** (session 498,
    ST-B5 Artifact 4).

    The pregeometric Triangle (s280,
    `Foundations/Pregeometry/Triangle.lean`) witnesses three quantum-
    gravity minimum-quanta:
    - Causal-set element count (minimum 1 element per Planck volume)
    - Spin-network quantum (minimum 1 quantum of area)
    - LQC bounce minimum (minimum 1 area-quantum at the bounce)

    The shared through-line is `≥ 1` (in their natural minimum-
    quantum units). The current `TriangleFamily.unity` predicate
    requires equality, not inequality, so this instance captures
    only the EQUALITY-AT-THE-LOWER-BOUND degenerate case:
    `ρᵢ vᵢ = 1` for all three. The full inequality variant requires
    a generalised `unity` predicate (a `Role → Prop` instead of a
    single value), which is open structural work — see the
    TrianglePattern.lean docstring § "Design".

    Pairs with the s498 Artifact 2 (infoThermo) and Artifact 3
    (holographic) abstract instances. Together the three instances
    exhibit three distinct positive-numerical-through-line points
    in ℝ: `Real.log 2 ≈ 0.693`, `0.25`, `1`. The constructor-
    impossibility Triangle's type-membership variant requires
    extending Role beyond ℝ and is out of scope for this artifact
    sequence.

    Charter Layer 1, structural-foundations meta-theorem. -/
def pregeometricFamilyAbstractAtMin : TriangleFamily.{0, 0, 0, 0} where
  V₁ := Unit
  V₂ := Unit
  V₃ := Unit
  Role := ℝ
  ρ₁ := fun _ => (1 : ℝ)
  ρ₂ := fun _ => (1 : ℝ)
  ρ₃ := fun _ => (1 : ℝ)
  v₁ := ()
  v₂ := ()
  v₃ := ()
  unity := ⟨rfl, rfl⟩

@[simp]
theorem pregeometricFamilyAbstractAtMin_commonRole :
    pregeometricFamilyAbstractAtMin.commonRole = (1 : ℝ) := rfl

/-- **The three abstract Triangle through-lines are pairwise distinct**
    (session 498, ST-B5 Artifact 5).

    `Real.log 2 ≈ 0.693`, `1/4 = 0.25`, and `1` are three distinct
    points of ℝ. The proof uses `Real.log_two_gt_d9`
    (`0.6931471803 < Real.log 2`) from
    `Mathlib.Analysis.Complex.ExponentialBounds` to separate the
    info-thermo through-line from the holographic and pregeometric
    ones.

    **Significance.** Together with the three abstract instances
    (Artifacts 2-4), this confirms that the `TriangleFamily` shape
    DISTINGUISHES Triangle families by their through-line value at
    the same Role type (ℝ), not just by their vertex types. A peer-
    review-ready statement of the abstraction's discriminating
    power. -/
theorem infoThermo_holographic_pregeometric_throughlines_distinct :
    infoThermoFamilyAbstract.commonRole ≠ holographicFamilyAbstract.commonRole ∧
    infoThermoFamilyAbstract.commonRole ≠ pregeometricFamilyAbstractAtMin.commonRole ∧
    holographicFamilyAbstract.commonRole ≠ pregeometricFamilyAbstractAtMin.commonRole := by
  refine ⟨?_, ?_, ?_⟩
  · -- log 2 ≠ 1/4
    show Real.log 2 ≠ (1 : ℝ) / 4
    have h := Real.log_two_gt_d9
    intro heq
    linarith
  · -- log 2 ≠ 1
    show Real.log 2 ≠ (1 : ℝ)
    have hlt := Real.log_two_lt_d9
    intro heq
    linarith
  · -- 1/4 ≠ 1
    show (1 : ℝ) / 4 ≠ (1 : ℝ)
    norm_num

/-- **Same Role + same through-line ⟹ equal through-line values**
    (session 573 — honesty correction; replaces a vacuous placeholder).

    If two `TriangleFamily` instances share a Role type `R` and both pin
    the through-line value `target : R`, their `commonRole` values
    coincide — heterogeneously, since each `commonRole` lives in its own
    `T.Role` before the `Role = R` identification. This is the
    value-level content of "two families agree on their shared role."

    **What this replaces, and why (core principle #5).** Through session
    498 this slot held `triangleFamily_isomorphic_via_role_unconditional`
    with conclusion `∃ _σ : Equiv (Fin 3) (Fin 3), True` and a `sorry`.
    That conclusion is **vacuous** — `⟨Equiv.refl _, trivial⟩` inhabits
    it — so the `sorry` masked a statement with no content, and any
    future "closure" would have registered as a genuine proof while
    proving nothing. CLAUDE.md core principle #5 forbids `∃ x, True`
    weakenings; session 573 removed the vacuity and proves instead the
    strongest fact honestly statable over this structure.

    **The ST-B5 aspiration remains OPEN — now a prose research question,
    not a vacuous theorem.** *Two families with the same Role and
    through-line are equal up to a permutation of the three vertex
    indices* is **not cleanly statable** here: the vertex types
    `V₁ : Type u₁`, `V₂ : Type u₂`, `V₃ : Type u₃` inhabit three
    independent universes (so no `Fin 3`-indexed vertex-type vector can
    be formed), and `unity` collapses the three projection *values* to a
    single `commonRole`, making any vertex permutation value-level
    decorative. A faithful statement needs the category-theoretic cospan
    setup deferred per the file docstring and docs/TRIANGLE-PATTERN.md
    §"Open questions" #4. -/
theorem triangleFamily_sameRole_commonRole_heq
    (R : Type u₄) (target : R)
    (T₁ T₂ : TriangleFamily.{u₁, u₂, u₃, u₄})
    (_hR₁ : T₁.Role = R) (_hR₂ : T₂.Role = R)
    (ht₁ : HEq T₁.commonRole target)
    (ht₂ : HEq T₂.commonRole target) :
    HEq T₁.commonRole T₂.commonRole :=
  ht₁.trans ht₂.symm

end TrianglePattern

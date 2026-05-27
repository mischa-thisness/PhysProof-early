# ST-B5 Progress Memo — Session 498

ST-B5 of the OTS H1 horizon is the **Triangle meta-theorem**:
abstracting the Triangle pattern that crystallised across sessions
272 / 276 / 280 / 469 into a `TriangleFamily` typeclass, plus a
non-isomorphism uniqueness theorem stating that any two `TriangleFamily`
instances with the same through-line are equal up to vertex
permutation.

This memo documents the state at end-of-session-498. **The structure
is established and exercised across three positive-numerical
through-lines**; the uniqueness theorem itself is open and the
constructor-impossibility variant needs structural generalisation
of the `unity` predicate.

## Six artifacts shipped in session 498

| # | Lean declaration | Significance |
|---|---|---|
| 1 | `TriangleFamily` structure + `commonRole` + three `rho_i_eq_commonRole` projection lemmas + `triangleFamily_isomorphic_via_role_unconditional` (sorry'd uniqueness theorem) | The abstract structure + the honest open theorem statement |
| 2 | `infoThermoFamilyAbstract` (Role = ℝ, through-line = `Real.log 2`) | First physics-anchored instance (s272 family) |
| 3 | `holographicFamilyAbstract` (Role = ℝ, through-line = `1/4`) | Second instance (s276 family) |
| 4 | `pregeometricFamilyAbstractAtMin` (Role = ℝ, through-line = `1`, degenerate-at-lower-bound) | Third instance (s280 family) — captures only the lower-bound equality case of the actual `≥ 1` through-line |
| 5 | `infoThermo_holographic_pregeometric_throughlines_distinct` | Confirms the abstraction discriminates Triangle families by their through-line value, not just by vertex types |
| 6 | `TriangleFamily.all_projections_eq_commonRole` | Convenience tuple combining the three pre-existing projection lemmas |

All six live in `PhysProof/Foundations/TrianglePattern.lean`.

## What this does and doesn't accomplish

**Does:**

- Type-level abstraction of the Triangle pattern that
  `docs/TRIANGLE-PATTERN.md` documents in prose.
- Three concrete instances at ℝ-valued Role, each pinning a
  numerical through-line (`Real.log 2`, `1/4`, `1`).
- Pairwise-distinctness proof confirming the abstraction
  discriminates.
- An honest open companion theorem (`*_isomorphic_via_role_unconditional`)
  stating non-iso uniqueness, with a named retirement plan
  (CategoryTheory.Limits.Cospans) in the docstring.

**Does NOT:**

- Prove the non-iso uniqueness theorem itself — that's the s247
  honest companion sorry, scheduled for retirement when the
  categorical setup is attached.
- Capture the *full* pregeometric through-line (`≥ 1`, not `= 1`).
  The current `unity` predicate requires equality; the inequality
  variant requires a generalised `unity` (e.g., `Role → Prop`
  instead of a single value).
- Capture the *constructor-impossibility* Triangle (s469). Its
  through-line is type-membership in the `FundamentalImpossibility`
  enum, not a numerical value. Capturing it requires Role being
  free to be a general Type AND `unity` being a Role-level
  predicate.

## Future shape (named referents)

1. **ST-B5 Artifact N: generalised unity predicate.** Refactor
   `TriangleFamily.unity` from
   `unity : ρ₁ v₁ = ρ₂ v₂ ∧ ρ₂ v₂ = ρ₃ v₃`
   to something like
   `unity : Role → Prop` plus `unityHolds : unity (ρ₁ v₁) ∧ ...`
   or
   `unity : Set Role` plus three membership proofs.
   This captures the s280 inequality and s469 type-membership
   variants without breaking the existing three abstract instances
   (which would just instantiate `unity` to the singleton set
   `{Real.log 2}`, `{1/4}`, `{1}`).

2. **ST-B5 Artifact M: TrianglePatternInstances.lean.** Separate
   file that imports the four real Triangle modules
   (`InformationThermodynamics/ThermoTriangle.lean`,
   `Holography/BekensteinBousso.lean`,
   `Pregeometry/Triangle.lean`,
   `ConstructorTheory/ImpossibilityTriangle.lean`) and provides
   instances of `TriangleFamily` whose vertex projections are the
   actual `Measurement`-typed fields of the s272/276/280 Triangles
   (not the abstract Unit-vertex placeholders shipped this
   session). This requires (a) the generalised unity predicate
   from Artifact N to handle the negative variant, and (b) the
   downstream-dependency reshape: `TrianglePattern.lean` stays
   upstream, new `TrianglePatternInstances.lean` lives downstream
   of it AND the four families.

3. **ST-B5 Artifact P: non-iso uniqueness theorem.** Discharge
   the sorry'd `triangleFamily_isomorphic_via_role_unconditional`
   theorem via the categorical setup outlined in its docstring.
   Requires importing `Mathlib.CategoryTheory.Limits.Cospans` (or
   similar) into the project's Foundations layer. Likely a
   significant build-cost increase; deferred until the cost is
   worth paying.

## Cross-reference

- `docs/TRIANGLE-PATTERN.md` — the prose design memo, established
  s469 as EW-6. Item 4 in "Open questions" names this theorem as
  ST-B5's main result.
- `CLAUDE.md` § "Emerging shape — three Triangle families across
  the Foundations subdirectory" — the project-level summary of
  the four existing families.
- The six Lean declarations all live in
  `PhysProof/Foundations/TrianglePattern.lean` with
  `(s498, ST-B5 Artifact N)` annotations in their docstrings.

---

*Established 2026-05-26 (session 498) as the ST-B5 status memo.
Update at every session that ships further abstract instances
or generalises the unity predicate.*

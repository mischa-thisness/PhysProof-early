# Phase 1: Lean Core Infrastructure - Context

**Gathered:** 2026-03-26
**Status:** Ready for planning

<domain>
## Phase Boundary

Define the core Lean4 infrastructure for experimental physics validation: a `Measurement` structure with rational values, uncertainties, type-safe units, and full citation metadata; consistency predicates for proving measurement intervals fall within theoretical bounds; uncertainty propagation for compound measurements; and named falsifiability patterns (contrapositives).

This phase creates the infrastructure only — no actual experimental data is encoded (that's Phase 2+).

</domain>

<decisions>
## Implementation Decisions

### Measurement Structure Design
- **D-01:** Use `ℚ` (rationals) for measurement values and uncertainties, with automatic coercion to `ℝ` for comparison against real-valued theoretical bounds. This gives exact computation via `norm_num` plus natural integration with Mathlib's real analysis.
- **D-02:** Include full citation metadata as fields in the Measurement structure: `experimentName : String`, `source : String` (full author/journal/year citation), `doi : String`, `year : ℕ`. The Lean file IS the database — every number is traceable to a published paper.
- **D-03:** Connect units to the existing `PhysProof.Foundations.Units` type system via `Quantity` types. Measurements carry dimensionally-typed values, not raw numbers. This integrates with `PhysicalConstants.lean`.

### File Organization
- **D-04:** Top-level directory: `PhysProof/Validation/` alongside `Analysis/`, `Physics/`, `Geometry/`. This is a first-class module.
- **D-05:** Per-experiment file split:
  - `Measurement.lean` — Core structure, uncertainty, intervals, ℚ→ℝ coercion
  - `Consistency.lean` — `consistentWith` predicate, interval containment lemmas
  - `Falsifiability.lean` — Named contrapositive patterns
  - Future files (Phase 2+): `BellTest.lean`, `BekensteinTest.lean`, `SpectralTest.lean`

### Consistency Pattern
- **D-06:** `consistentWith` is a `Prop` predicate: `def Measurement.consistentWith (m : Measurement) (bound : Set ℝ) : Prop := m.interval ⊆ bound`. Clean, composable, proved by `linarith`/`norm_num`.
- **D-07:** `falsifies` is a named wrapper around `mt` (modus tollens): the definition IS the contrapositive, but with a physics-meaningful name discoverable by non-Lean readers. Both the abstract pattern and the named definition exist.

### Connection to Existing Code
- **D-08:** Extend `CertifiedApproximation.lean` rather than creating a parallel system. `Measurement` builds directly on the existing ℚ-based error propagation infrastructure (add, sub, scalar mul lemmas already proved and sorry-free).
- **D-09:** Phase 1 stays independent from `BellTheorem.lean`. Phase 2 (`BellTest.lean`) will import BOTH `Measurement.lean` AND `BellTheorem.lean` to connect them. Clean build dependency graph.

### Claude's Discretion
- Internal lemma naming (follow Mathlib conventions)
- Exact `@dashboard` YAML metadata for the new files
- Whether to use `abbrev` vs `def` for the interval construction
- `#check` and `example` test patterns

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Existing Lean Infrastructure
- `PhysProof/Foundations/ComputableAnalysis/CertifiedApproximation.lean` — Sorry-free error propagation for ℚ-based approximations. Measurement extends this.
- `PhysProof/Physics/Quantum/BellTheorem.lean` — Sorry-free CHSH + Tsirelson. The template for what validation proofs look like (Phase 2 will connect to this).
- `PhysProof/Foundations/PhysicalConstants.lean` — Type-safe constants with `Quantity` types and natural units.
- `PhysProof/Foundations/Units.lean` — Dimensional analysis type system that Measurement units connect to.

### Codebase Conventions
- `.planning/codebase/CONVENTIONS.md` — File header format, naming conventions, `@dashboard` YAML structure
- `CLAUDE.md` §Coding Standards — Mathlib naming, sorry documentation, testing patterns

### Research
- `.planning/research/lean-validation-patterns.md` — Comprehensive technical deep-dive on interval containment, squaring trick, Mathlib lemmas
- `.planning/research/FEATURES.md` — Table stakes vs differentiators, anti-features to avoid

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `CertifiedApproximation.lean` (sorry-free): `CertifiedApprox` structure with ℚ center + error, add/sub/scalar mul propagation lemmas. Measurement can extend or wrap this.
- `BellTheorem.lean` (sorry-free): `chsh_inequality`, `tsirelson_bound`, `bells_theorem` — the bounds that Phase 2 will validate against.
- `PhysicalConstants.lean`: `Quantity` type with dimensional analysis, `hbar`, `c`, `G` as typed values.

### Established Patterns
- Every file starts with `@dashboard` YAML block (parsed by `sorry-scan.sh`)
- `set_option autoImplicit false` / `relaxedAutoImplicit false` in every file
- `noncomputable` prefix for anything touching `ℝ` analysis
- Extensive docstrings with physics context, references, and `## Connection to Yang-Mills`

### Integration Points
- New files register in `PhysProof.lean` (root import file)
- `@dashboard` block connects to `sorry-db` and the live dashboard at physproof.thisness.us
- `Measurement` will be imported by Phase 2's `BellTest.lean`, Phase 3's `BekensteinTest.lean`

</code_context>

<specifics>
## Specific Ideas

- **Real-world values from real-world references:** Every measurement definition must include the actual published value, the actual uncertainty, the actual DOI, and the actual author citation. The Lean file is the authoritative database.
- The `Measurement` structure should feel like a physics paper's data table rendered in Lean — not an abstract mathematical exercise.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-lean-core-infrastructure*
*Context gathered: 2026-03-26*

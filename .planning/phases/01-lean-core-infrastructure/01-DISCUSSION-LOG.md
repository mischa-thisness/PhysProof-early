# Phase 1: Lean Core Infrastructure - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-26
**Phase:** 01-lean-core-infrastructure
**Areas discussed:** Measurement design, File organization, Consistency pattern, Connection to existing code

---

## Measurement Design

### Number Type

| Option | Description | Selected |
|--------|-------------|----------|
| ℚ (rationals) | Experimental values ARE rational. norm_num closes goals. Research recommends. | |
| ℝ (reals) | More natural mathematically but no Decidable, proofs harder. | |
| Both — ℚ stored, ℝ coerced | Store as ℚ, auto-coerce to ℝ for comparison against real-valued bounds. | ✓ |

**User's choice:** Both — ℚ stored, ℝ coerced
**Notes:** Best of both worlds: exact computation + real analysis integration.

### Metadata

| Option | Description | Selected |
|--------|-------------|----------|
| Pure math only | Just value/uncertainty/nonneg. Source in docstrings. | |
| Include source fields | experimentName, year, source, DOI as fields. | ✓ |
| Separate data layer | Measurement pure math, ExperimentalData wraps with metadata. | |

**User's choice:** Include source fields
**Notes:** User emphasized "realworld values from realworld references" — the Lean file IS the database.

### Reference Richness

| Option | Description | Selected |
|--------|-------------|----------|
| Full citation | DOI, authors, journal, year, experiment name. | ✓ |
| DOI + name + year | Compact but traceable. | |
| Free-form String | Maximum flexibility, minimum structure. | |

**User's choice:** Full citation
**Notes:** Every number must be traceable to a published paper.

### Units

| Option | Description | Selected |
|--------|-------------|----------|
| String field | unit : String = "GeV". Human-readable, not type-checked. | |
| Use PhysicalConstants.lean units | Connect to existing Quantity type with dimensional analysis. | ✓ |
| Docstrings only | Units in comments only. | |

**User's choice:** Use PhysicalConstants.lean units
**Notes:** Type-safe dimensional analysis via existing infrastructure.

---

## File Organization

### Location

| Option | Description | Selected |
|--------|-------------|----------|
| PhysProof/Validation/ | Top-level alongside Analysis/, Physics/. First-class module. | ✓ |
| PhysProof/Foundations/Validation/ | Under Foundations/. | |
| PhysProof/Physics/Validation/ | Under Physics/. | |

**User's choice:** PhysProof/Validation/ (top-level)

### File Split

| Option | Description | Selected |
|--------|-------------|----------|
| 4 files | Measurement + Consistency + Falsifiability + ExperimentalData. | |
| 2 files | Measurement + ExperimentalData. | |
| Per-experiment files | Measurement + BellTest + BekensteinTest + SpectralTest. | ✓ |

**User's choice:** Per-experiment files
**Notes:** Scales well. One file per experiment domain.

---

## Consistency Pattern

### Expression

| Option | Description | Selected |
|--------|-------------|----------|
| Prop predicate | def consistentWith ... : Prop := interval ⊆ bound | ✓ |
| Structure with proof | Bundles measurement + bound + proof. | |
| Typeclass | Enables instance resolution. Premature for Phase 1. | |

**User's choice:** Prop predicate

### Falsifiability

| Option | Description | Selected |
|--------|-------------|----------|
| Dedicated definition | Named, discoverable, reusable. | |
| Just the contrapositive | Use mt directly. Minimal. | |
| Both | Named wrapper around mt. Physics name + math core. | ✓ |

**User's choice:** Both

---

## Connection to Existing Code

### CertifiedApproximation

| Option | Description | Selected |
|--------|-------------|----------|
| Import and reuse | Import for error propagation lemmas. | |
| Independent, bridge later | Phase 1 own propagation, Phase 4 bridges. | |
| Extend CertifiedApprox | Add Measurement as new structure IN CertifiedApprox. | ✓ |

**User's choice:** Extend CertifiedApprox
**Notes:** Build directly on existing sorry-free infrastructure.

### BellTheorem Import

| Option | Description | Selected |
|--------|-------------|----------|
| Stay independent | Phase 1 infra only. Phase 2 connects. | ✓ |
| Import BellTheorem | Use CHSH/Tsirelson as test cases now. | |
| Reference only | #check examples without build dependency. | |

**User's choice:** Stay independent

---

## Claude's Discretion

- Internal lemma naming conventions
- `@dashboard` YAML metadata for new files
- `abbrev` vs `def` for interval construction
- `#check` and `example` test patterns

## Deferred Ideas

None — discussion stayed within phase scope.

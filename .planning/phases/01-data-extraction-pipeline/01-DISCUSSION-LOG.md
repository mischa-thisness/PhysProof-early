# Phase 1: Data Extraction Pipeline - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-03
**Phase:** 01-data-extraction-pipeline
**Areas discussed:** Trust classification, Validation parsing, Coverage logic, Output schema

---

## Trust Classification

### How should declarations map to trust levels?

| Option | Description | Selected |
|--------|-------------|----------|
| File-path based | L0=kernel, L1=Mathlib, L2=axiom files, L3=theorems, L4=data defs, L5=validation proofs | |
| Kind + status based | Use kind+status+downstream TestablePrediction | |
| Hybrid | File path for broad level, kind+status for refinement within level | ✓ |

**User's choice:** Hybrid
**Notes:** Combines structural context (file path) with health detail (status)

### L0 and L1 representation

| Option | Description | Selected |
|--------|-------------|----------|
| Static counts | Hardcode known facts (3 kernel axioms, manual Mathlib count) | |
| Computed counts | Script runs Lean to count actual kernel axioms and Mathlib declarations | ✓ |
| Narrative only | Explained in text, no drill-down data | |

**User's choice:** Computed counts
**Notes:** Accurate, shows the actual foundation size

### Primary sort within L2-L5

| Option | Description | Selected |
|--------|-------------|----------|
| By phase | Group by dashboard phase 0-10 | |
| By file/module | Group by Lean module path | |
| By status | Split into proved/open/poisoned | |
| Phase + status | Primary by phase, secondary by status | ✓ |

**User's choice:** Phase + status

### Detail level per declaration

| Option | Description | Selected |
|--------|-------------|----------|
| Name + status | ~50 bytes each | |
| Name + status + desc | ~200 bytes each | |
| Full sorry-db entry | ~500 bytes each | |
| Tiered | Summary view name+status+desc, full entry on deep drill-down | ✓ |

**User's choice:** Tiered

---

## Validation Parsing

### How to extract experiment data

| Option | Description | Selected |
|--------|-------------|----------|
| YAML headers only | Parse @dashboard YAML, no numerical values | |
| YAML + Lean grep | YAML for metadata, regex for Lean Measurement defs | |
| YAML + structured comments | Add @experiment YAML blocks to validation files | ✓ |

**User's choice:** YAML + structured comments
**Notes:** Clean parsing, no fragile regex. Requires adding @experiment blocks to 20+ files.

### @experiment YAML schema

| Option | Description | Selected |
|--------|-------------|----------|
| Minimal | name, value, uncertainty, unit, pass | |
| Full metadata | name, value, uncertainty, unit, pass, theory_bound, reference, year, lab | ✓ |
| You decide | Claude designs the schema | |

**User's choice:** Full metadata

---

## Coverage Logic

### What makes a node empirically grounded

| Option | Description | Selected |
|--------|-------------|----------|
| Direct connection | Only nodes in Validation/*.lean dependencies | |
| Transitive | Any node with downstream TestablePrediction path | |
| Layered | Three tiers: directly validated, transitively grounded, ungrounded | ✓ |

**User's choice:** Layered

### Path computation

| Option | Description | Selected |
|--------|-------------|----------|
| Pre-computed | All paths stored in JSON | |
| Client-computed | Ship edges, trace on click | |
| Hybrid | Pre-compute for directly validated, client-trace for transitive | ✓ |

**User's choice:** Hybrid

---

## Output Schema

### Top-level structure

| Option | Description | Selected |
|--------|-------------|----------|
| Section-based | Separate objects per page section | |
| Graph-centric | Single nodes[]+edges[] array | |
| Both | Section summaries + nodes[] array | ✓ |

**User's choice:** Both

### Size budget

| Option | Description | Selected |
|--------|-------------|----------|
| Strict (80KB) | Truncate drill-down lists | |
| Flexible (150KB) | All 637 declarations with summary fields | ✓ |
| Two-tier fetch | Core ~50KB + detail ~100KB on drill-down | |

**User's choice:** Flexible (150KB)

---

## Claude's Discretion

- Script naming and internal code organization
- Error handling strategy
- Lean command for L0/L1 counts

## Deferred Ideas

None — discussion stayed within phase scope

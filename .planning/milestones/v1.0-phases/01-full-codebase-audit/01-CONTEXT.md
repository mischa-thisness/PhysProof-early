# Phase 1: Full Codebase Audit - Context

**Gathered:** 2026-03-17
**Status:** Ready for planning

<domain>
## Phase Boundary

Scan every .lean file in the PhysProof codebase. Classify all integrity issues by severity. Trace sorry dependency chains. Produce a prioritized, machine-readable audit embedded in the Lean source itself and visible through the dashboard. This phase produces the findings — fixing them is Phase 2-3.

</domain>

<decisions>
## Implementation Decisions

### Severity Classification Criteria
- **CRITICAL**: Anything actively misleading — sorry'd types (`def Foo : Type := sorry`), sorry'd Props (`def MyProp : Prop := sorry`), sorry'd instances, poisoned morphisms, `True` structure fields that auto-satisfy axioms, anything that appears proved but isn't
- **HIGH**: Vacuous — proves literally nothing (`exists! E, True`, `exists Phi, True`, `0 < Delta /\ True`)
- **MEDIUM**: Wrong/missing sorry documentation (must use full template: STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES, EFFORT), weak conditions where docs don't explain the weakness
- **WEAK** (new category): Technically proves something but weaker than the physics requires (e.g., P_0 >= 0 instead of full forward light cone) — tracked separately from vacuous
- **LOW**: Style issues, documentation polish, well-documented sorrys that just need minor fixes
- **Contagion**: Tracked as a separate numeric dimension (how many downstream theorems a sorry affects), NOT mixed into severity
- **Milestone zero-tolerance list**: `yang_mills_mass_gap`, `spectral_theorem`, `stones_theorem`, `freeScalarField_isWightman` — these must NEVER be vacuous regardless of difficulty

### Legitimate Sorry Policy
- A sorry is legitimate if and only if: (1) the type signature captures real mathematical content AND (2) the sorry comment uses the full template from CLAUDE.md
- sorry'd Types and sorry'd Props are CRITICAL — both create phantom inhabitants/truth
- Missing or wrong sorry documentation is MEDIUM severity
- All 162 "done" sorrys must be re-audited too — some may have been marked done but prove trivial things

### Vacuity Definition (Broad Net)
- `True` conclusions in existentials (`exists! E, True`, `exists Phi, True`)
- `True` fields in structures (`covariance : True := trivial`)
- sorry in Prop definitions (`def ContinuumMassGap : Prop := sorry`)
- Weak conditions that capture less than the name implies (→ WEAK category)
- Automated check: run `trivial` / `simp` / `decide` on every theorem — if it closes, flag for review
- Trivially-true mathematical facts (e.g., `zeroOperator_selfAdjoint`) are NOT findings unless misleadingly named

### Report Structure
- **Source is truth** — no standalone AUDIT.md report file
- **Inline audit tags**: Machine-readable `-- @audit severity:CRITICAL type:vacuous fix:strengthen_predicate` comments at each finding site
- **@dashboard block**: Extended with audit fields: `integrity`, `findings`, `contagion`, `auditDate`
- **Axiom traces**: Both inline (`-- @audit type:axiom-trace axioms:propext,sorryAx`) near key theorems AND in `@dashboard` block (`axioms` field)
- **New script**: `audit-scan.sh` (separate from `sorry-scan.sh`) parses `@audit` tags and aggregates findings
- **Dashboard rendering**: Severity badges on graph node cards + distinctive border shapes by severity (spiky=CRITICAL, wavy=HIGH, etc.) + integrity gauge in node inspect frame + expandable finding list

### Claude's Discretion
- Exact `@audit` tag field names and format (must be parseable by audit-scan.sh)
- Border shape design for each severity level
- Integrity score formula (how to compute N/M)
- How to handle findings that span multiple categories
- Automated trivial/simp/decide check implementation details

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Audit Infrastructure
- `scripts/sorry-scan.sh` — Existing sorry scanner; audit-scan.sh should follow similar patterns but stay independent
- `scripts/update-sorry.py` — Sorry database management; audit may need similar CLI for batch operations
- `.sorry-db` — JSON database of 285 sorry entries; audit tags are a parallel data source

### Dashboard
- `dashboard/src/index.js` — Single Cloudflare Worker; node inspection UI must be extended for audit data
- Existing node rendering logic — must be understood before adding severity badges and border shapes

### Existing Audit Findings
- `.planning/codebase/CONCERNS.md` — Pre-identified ~15 integrity issues from codebase mapping (CRITICAL vacuous theorems, True placeholders, sl2c_to_lorentz poisoning)

### Research
- `.planning/research/STACK.md` — Lean4 audit tools: #print axioms, #print sorries, assert_no_sorry, @[env_linter] framework
- `.planning/research/FEATURES.md` — 8 issue patterns identified, MVP ordering
- `.planning/research/PITFALLS.md` — 14 pitfalls including #print axioms blind spot for sorry'd types

### Project Standards
- `CLAUDE.md` §Sorry Documentation — Full sorry template (STATUS, DIFFICULTY, STRATEGY, REFERENCE, DEPENDENCIES, EFFORT)
- `CLAUDE.md` §Session Audit Protocol — 6-dimension audit checklist

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scripts/sorry-scan.sh` — Groups sorrys by parent declaration; audit-scan.sh can follow same file-walking pattern
- `scripts/update-sorry.py` — CLI for sorry DB manipulation; model for audit tag manipulation
- `.sorry-db` — JSON schema for 285 declarations; audit data could extend or parallel this
- `dashboard/src/index.js` — Node inspection already shows sorry details inline; audit findings plug into same UI

### Established Patterns
- `@dashboard` metadata blocks in every .lean file — standard for file-level metadata
- `sorry-scan.sh` → `.sorry-db` → `push-dashboard.sh` → dashboard pipeline — audit data follows same flow
- Node graph with click-to-inspect — audit findings display in this existing interaction model

### Integration Points
- `@dashboard` block in each .lean file — add integrity/findings/contagion/auditDate fields
- `dashboard/src/index.js` node rendering — add severity badges, border shapes, integrity gauge
- `Makefile` — add `make audit` target that runs audit-scan.sh
- `push-dashboard.sh` — extend to sync audit data alongside sorry data

</code_context>

<specifics>
## Specific Ideas

- Severity badges should appear directly on graph node cards, not hidden behind click
- Border shapes should be visually distinctive per severity: spiky (CRITICAL), wavy (HIGH), etc. — so integrity issues are unmistakable at a glance
- Integrity gauge in the node inspect frame gives a quick "how healthy is this file" indicator
- Source is the single source of truth — no separate report files that can get out of sync
- Re-audit all 162 "done" sorrys — trust nothing

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-full-codebase-audit*
*Context gathered: 2026-03-17*

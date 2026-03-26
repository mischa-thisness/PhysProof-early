# Phase 4: Regression Prevention - Context

**Gathered:** 2026-03-18
**Status:** Ready for planning

<domain>
## Phase Boundary

Automated tooling prevents new dishonest proofs from entering the codebase. Three layers of defense: (1) Lean-native env_linter that catches vacuous patterns at build time, (2) assert_no_sorry guards on all 211 resolved theorems, (3) make end pipeline warns on new True conclusions. This phase adds guards — it does not fix or prove anything.

</domain>

<decisions>
## Implementation Decisions

### Lean env_linter (PREV-01)
- **Separate PhysProof/Linter.lean file:** Dedicated file imported in root PhysProof.lean. Standard Mathlib pattern for custom linters.
- **Match detect-vacuous.py patterns:** Same 3 patterns — True conclusions, exists/exists! with True body, True structure fields. Lean-native coverage of what the Python script catches.
- **Automatic during build:** Linter registered so `lake build` fails if vacuous patterns are detected. Not just on-demand — build-time enforcement.

### assert_no_sorry Guards (PREV-02)
- **Inline in each .lean file:** `assert_no_sorry` placed next to each theorem it guards, not in a separate test file. More visible and directly co-located with the code.
- **Script-generated from .sorry-db:** Parse .sorry-db for status:done entries, generate assert_no_sorry lines. One-time generation script, can be re-run when new proofs are completed.
- **Coverage: all 211 resolved theorems** in .sorry-db with status:done.

### make end / CI Integration (PREV-03)
- **Run detect-vacuous.py with diff:** Compare vacuous count before/after session. If new vacuous declarations appeared, print a WARNING with details but don't block the commit.
- **No pre-commit hook:** Keep the check in make end only. Pre-commit hooks on every commit is too aggressive for WIP work.
- **Integrate into end-session.sh pipeline:** Add as a new step after sorry scan, before git commit.

### Guard Maintenance Workflow
- **make end auto-generates new guards:** When make end detects new done entries in .sorry-db, it auto-inserts assert_no_sorry inline in the corresponding .lean file. Fully automatic.
- **make guard-check target:** Compares .sorry-db done entries against assert_no_sorry in source. Reports any resolved theorems without guards. Quick sanity check.

### Claude's Discretion
- Exact Lean4 env_linter API usage (how to register, how to inspect declaration types)
- How to detect True in conclusion vs True in hypothesis (only conclusions matter)
- assert_no_sorry insertion script implementation details (Python or bash, parsing .sorry-db)
- Where in end-session.sh to insert the vacuous diff check (before or after sorry scan)
- How to handle assert_no_sorry for declarations that are in noncomputable sections
- Error message formatting for the env_linter

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Existing Audit/Linter Infrastructure
- `scripts/detect-vacuous.py` — Python vacuous detector (3 pattern types: CONCLUSION_TRUE, EXISTS_TRUE, FIELD_TRUE). Supports --update-db, --json, --summary flags
- `scripts/audit-scan.sh` — Parses @audit tags from Lean source files
- `scripts/sorry-scan.sh` — Groups sorrys by parent declaration, updates .sorry-db
- `scripts/end-session.sh` — Full session-end pipeline (sorry scan → commit → push → dashboard)
- `.sorry-db` — JSON database of 211 done + 138 open sorry entries
- `Makefile` — Has `make end`, `make audit`, `make vacuous` targets

### Lean4 Linter Framework
- `.lake/packages/mathlib/Mathlib/Tactic/Linter/` — Mathlib's custom linter examples (env_linter usage patterns)
- `CLAUDE.md` §Session Audit Protocol — 6-dimension audit checklist (defines what the linter should catch)
- `CLAUDE.md` §Sorry Documentation — Sorry template that assert_no_sorry protects against regression

### Phase 1 Audit Decisions
- `.planning/phases/01-full-codebase-audit/01-CONTEXT.md` — Severity classification, vacuity definition, legitimate sorry policy

### Project Root
- `PhysProof.lean` — Root import file where Linter.lean would be imported

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `detect-vacuous.py`: Already detects 3 vacuous patterns with regex. The env_linter needs to replicate this logic in Lean4's metaprogramming layer (Expr inspection).
- `.sorry-db`: JSON with `name`, `file`, `line`, `status` fields. The guard generation script reads this to find all `status: "done"` entries.
- `end-session.sh`: Pipeline with numbered steps. The vacuous diff check inserts as a new numbered step.
- `Makefile`: Already has `make vacuous` target. Add `make lint`, `make guard-check`.

### Established Patterns
- `@dashboard` metadata blocks in every .lean file — assert_no_sorry goes near #check and #print axioms lines
- `scripts/` directory for Python/bash tooling — generation script goes here
- `make` targets for common operations — new targets follow existing naming

### Integration Points
- `PhysProof.lean` root import — add `import PhysProof.Linter`
- `end-session.sh` step numbering — insert vacuous check as new step
- `Makefile` — add `make lint`, `make guard-check` targets
- Each .lean file with resolved theorems — inline assert_no_sorry lines

</code_context>

<specifics>
## Specific Ideas

- The env_linter should have clear error messages like: "Declaration `foo` has conclusion `True` — this proves nothing. Use a real mathematical statement or mark as `sorry`."
- assert_no_sorry guards should be grouped near the bottom of each file, near the existing `#check` and `#print axioms` lines
- The guard generation script should be idempotent — running it twice doesn't duplicate guards
- make guard-check output should show: "211 resolved, 211 guarded, 0 missing" or list specific missing guards

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 04-regression-prevention*
*Context gathered: 2026-03-18*

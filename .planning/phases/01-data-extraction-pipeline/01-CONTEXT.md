# Phase 1: Data Extraction Pipeline - Context

**Gathered:** 2026-04-03
**Status:** Ready for planning

<domain>
## Phase Boundary

A single Python script (`scripts/extract-paradigm-data.py`) that reads the PhysProof codebase's integrity databases and validation files, computes all data needed for the /paradigm dashboard page, and writes a `paradigm-data.json` file. No dashboard code, no Worker code, no rendering — just the data extraction.

</domain>

<decisions>
## Implementation Decisions

### Trust Classification
- **D-01:** Hybrid approach — file path determines broad trust level (L2-L5), then kind+status refines within each level
- **D-02:** L0 (Lean kernel) and L1 (Mathlib) counts are computed, not hardcoded. Script runs Lean to count actual kernel axioms and Mathlib declarations used by PhysProof
- **D-03:** Within L2-L5, declarations are grouped primary by phase (0-10), secondary by status (proved/open/contagion-poisoned)
- **D-04:** Tiered detail: summary view includes name+status+description, full sorry-db entry (difficulty, strategy, reference, blocks/blockedBy) available for deep drill-down

### Validation Parsing
- **D-05:** Add structured `@experiment` YAML blocks to each Validation/*.lean file (new convention alongside existing `@dashboard` YAML)
- **D-06:** @experiment blocks include full metadata: name, value, uncertainty, unit, pass/fail, theory_bound, reference, year, lab
- **D-07:** Extraction script parses both @dashboard YAML (file-level metadata) and @experiment YAML (per-experiment data) from validation files

### Coverage Logic
- **D-08:** Three-tier grounding: (1) directly validated — in a Validation/*.lean file, (2) transitively grounded — downstream of a validated node in dependency chain, (3) ungrounded — no path to any TestablePrediction
- **D-09:** Coverage percentage computed as (directly + transitively grounded) / total physics nodes
- **D-10:** Paths are hybrid: pre-computed for directly validated nodes (stored in JSON), client-computed for transitively grounded nodes (edges shipped in JSON)

### Output Schema
- **D-11:** Both section-based AND graph-centric: section summaries (trust_hierarchy, validation, coverage, axiom_health, sparkline, meta) for direct rendering, plus nodes[] array for coverage map and contagion explorer
- **D-12:** Flexible size budget — let JSON grow to ~150KB if needed. All 637 declarations with summary fields. Completeness over speed.
- **D-13:** JSON includes `generated_at` timestamp and `git_hash` for freshness tracking

### Claude's Discretion
- Script naming and internal code organization
- Error handling strategy (fail fast vs. graceful degradation for missing data)
- Which Lean command to use for L0/L1 counts (lake env lean --run with a metaprogram, or parse .olean files)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Data Sources
- `.sorry-db` — Main database. JSON with `sorrys[]` (637 entries, fields: file, line, name, kind, status, difficulty, description, strategy, reference, sorry_count, blocks, blockedBy), `nodes[]` (150 entries, fields: id, label, phase, difficulty, blocks, blockedBy, status, sorry_count, contagion, integrity), `stats{}`
- `.contagion-db` — Axiom contagion. JSON with `chains[]`, `milestones[]`, `stats{sorry_definitions, total_downstream_poisoned, critical, high, medium}`
- `.signature-registry` — Type signature drift tracking
- `PhysProof/Validation/*.lean` — 20+ validation files with `@dashboard` YAML headers. See `PhysProof/Validation/BellTest.lean` for the existing pattern

### Existing Extraction Scripts (patterns to follow)
- `scripts/axiom-contagion.py` — Reads .lean files, builds contagion graph, writes .contagion-db
- `scripts/instance-sorry-audit.py` — Reads .lean files for sorry'd instances
- `scripts/structure-field-audit.py` — Reads .lean files for True placeholder fields
- `scripts/sorry-scan.sh` — Main sorry scanner, produces .sorry-db
- `scripts/push-dashboard.sh` — Existing KV sync pipeline (this is where paradigm-data.json will eventually be added in Phase 2)

### Session Journals
- `JOURNAL/session-*.md` — 141 session journals. Each has a `## Sorry status changes` section with sorry counts. Used for sparkline data extraction.

### Research
- `.planning/research/ARCHITECTURE.md` — Data flow and component boundaries
- `.planning/research/PITFALLS.md` — sorry-db is 1.4MB raw, must be slimmed

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scripts/axiom-contagion.py` — Pattern for reading .lean files and building dependency graphs in Python
- `.sorry-db` JSON structure — Already has `nodes[]` with dependency graph (blocks/blockedBy fields)
- `@dashboard` YAML parser — Already parsed by sorry-scan.sh, pattern can be extended for @experiment blocks

### Established Patterns
- All Python scripts write JSON databases to dotfiles (`.sorry-db`, `.contagion-db`, `.signature-registry`)
- Scripts are invoked via Makefile targets (`make scan`, `make contagion`, etc.)
- Scripts accept `--fix` or `--update` flags for idempotent operation

### Integration Points
- Output file: `.paradigm-data.json` (dotfile, same pattern as .sorry-db)
- Makefile target: `make paradigm-data` (will be added in Phase 10, but script should be callable standalone)
- push-dashboard.sh: Will sync paradigm-data.json to KV in Phase 2

</code_context>

<specifics>
## Specific Ideas

- The @experiment YAML block convention should mirror the @dashboard convention (comment block at top of relevant section in each validation file)
- L0 kernel axioms are exactly: propositional extensionality, quotient type, axiom of choice (3 axioms)
- L1 Mathlib count should be "Mathlib declarations transitively imported by PhysProof" — a meaningful number showing the foundation size
- The sparkline data should be extracted from the `## Sorry status changes` section of each journal, not from git history (journals are the canonical source)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-data-extraction-pipeline*
*Context gathered: 2026-04-03*

# Session Protocol

Reference document for session lifecycle, close-out protocol, journal requirements, and workflow automation.
Read at session start and end.

## Environment Setup

### lakefile.toml

Current config: Mathlib v4.29.0-rc6, [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) (local fork bumped to v4.29.0-rc6), `autoImplicit = false`, `relaxedAutoImplicit = false`.

```bash
lake update
lake exe cache get   # download Mathlib oleans (critical — compiling from source takes hours)
lake build           # verify everything links
```

### Workflow Commands

```bash
# Build everything
lake build

# Build a single file (fast iteration)
lake build PhysProof.Analysis.UnboundedOperator.Basic

# Check a single file without building dependencies
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean

# Search Mathlib for a lemma
lake env lean --run Mathlib/Tactic/Find.lean  # or use LeanSearch web tool

# Run all tests
lake build PhysProof.Test

# Session lifecycle
make session               # prepare new Claude Code session (build + scan + integrity + briefing)
make end                   # wrap up session (scan + commit + push)
make superend              # EVERYTHING: end + full 22-dim integrity + calibrate + regen + deploy + verify
make parallel              # parallel session (default: 12 agents; AGENTS=6 to override)
make quick                 # quick session: build + scan + commit + push (no full audit)
make status                # project status at a glance (~2 seconds)
make backfill              # backfill sorry-db strategy/attempts from journal history

# Build & query
make build                 # build + error analysis
make check F=...           # build single module
make scan                  # update .sorry-db + scan references
make targets               # show top proof targets (runs scan first)
make stats                 # project statistics
make sorry                 # list ready sorrys (ALL=1 for all)

# Integrity (22 dimensions: 17 Wave 1 + 4 Wave 2 + 1 Wave 3)
make integrity             # run ALL standalone checks
make vacuous               # detect vacuous declarations (UPDATE=1 to tag DB)
make lint                  # run env_linters + compile custom linter

# Continuous learning
make calibrate             # show deadends + apply difficulty calibrations from journals
make guards                # generate assert_no_sorry guards (CHECK=1 for report only)

# Dashboard & publishing
make regenerate            # refresh all: references + narratives + metrics + diagrams + sync
make research              # enrich Lean /- REFERENCES -/ blocks via scholarly APIs (Crossref, S2, arXiv)
make deploy                # deploy dashboard to physproof.thisness.us
make blueprints            # generate HTML blueprints (FORMAT=latex for LaTeX)
make docs                  # fetch Hypothesis annotations + push reports
make emit                  # emit stats (STREAM=1 for continuous monitoring)
make sync-srht             # sync to SourceHut

# Attempt history (script-level)
python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..." --key-error "..."
python3 scripts/attempt-log.py <name> --show        # show attempt history
python3 scripts/attempt-log.py <name> --suggest     # show what NOT to try

# Continuous learning (per-target knowledge)
python3 scripts/target-knowledge.py --top 9          # knowledge bundles for top targets
python3 scripts/target-knowledge.py --name <name>    # knowledge for a specific sorry
python3 scripts/target-knowledge.py --all --summary   # coverage summary

# Research (on-demand internet search queries)
python3 scripts/research-target.py <name>             # full research plan for a sorry
python3 scripts/research-target.py --top 3 --queries-only  # compact query list
python3 scripts/research-target.py <name> --mathlib   # focus on Mathlib availability
python3 scripts/research-target.py <name> --arxiv     # focus on arXiv/papers

# Error extraction (auto-runs in make end)
python3 scripts/extract-session-errors.py --from-journals --summary   # dry-run
python3 scripts/extract-session-errors.py --from-journals --apply     # populate sorry-db
```

## Session Lifecycle

### `make session`

Prepares a session briefing (`.session-briefing.md`). Pipeline:

1. **Build** — `lake build` with caching (skips if no `.lean` files changed)
2. **Sorry scan** — updates `.sorry-db` with dependency-aware `blocks/blocked_by` fields
3. **Stats** — sorry counts from `.sorry-db`
4. **22 integrity checks** — run in parallel waves:
   - Wave 1 (17 checks, parallel): audit scan, vacuous, contagion, deps, sig-drift, sorry-docs, csimp, imports, noncomputable, struct-fields, tautologies, instance-sorrys, vacuous-axioms, citation-lint, dashboard-yaml-lint, proof-chain-lint, nolint-audit
   - Wave 2 (4 checks, parallel, build-dependent): axiom trace, axiom audit, envcheck, proof metrics
   - Wave 3 (overlapped): #lint
   - Steps 5-8 (targets, git context, hypothesis, history) run concurrently with Wave 1
5. **Per-target knowledge** — `target-knowledge.py` cross-references journals, activity log, and sorry-db to surface prior knowledge for each target: dead-end strategies, activity events, proof patterns, open questions, error patterns, Mathlib blockers
6. **Research queries** — `research-target.py` generates targeted search queries (Mathlib docs, arXiv, prior formalizations) for the top 3 targets
7. **Lean file index** — compact table of all `.lean` files with line counts and open sorry counts (Claude reads file contents on-demand via Read/Grep/Glob)
8. **Integrity summary** — `integrity-summary.py` classifies each check as PASS/WARNING/CRITICAL, only expanding detail for findings
9. **History synthesis** — last 5 sessions' context + activity log highlights (no full archive)
10. **Briefing assembly** — compact `.session-briefing.md` (~200-400KB vs previous ~5.6MB)

**Post-briefing protocol:**
- Read the full briefing — it's now compact enough to ingest entirely. Key sections: build status, sorry progress, integrity summary, top proof targets, changes since last session, Hypothesis annotations, recent session context (last 5).
- Restate intent before non-trivial changes. Wait for confirmation.
- Validate before marking tasks complete (show `lake build` output).
- After parallel sessions, explicitly run sync pipeline and confirm dashboard is updated.

### `make end MSG="session NNN: what was done"`

Pipeline:
- **Phase A (11 parallel integrity jobs + error extraction):** sorry scan, reference scan, vacuous regression, sig-drift snapshot, contagion check, journal bridge, struct-field audit, instance sorry audit, tautology/false-done audit, vacuous axiom audit, @[nolint] suppression audit, then `extract-session-errors.py` (mines build log + journals → populates `known_elaborator_errors`, `missing_typeclasses`, `required_mathlib_imports` in sorry-db). Read-only checks skip if no `.lean` files changed since `make session` (via `.session-scan-stamp`)
- **Phase B (parallel artifacts):** sorry regression guards, CLAUDE.md + README.md update, journal completeness validation, sorry documentation coverage
- **Phase C (cleanup):** stale worktree removal + orphan branch cleanup
- **Phase D (commit):** `git add` + `git commit` + `git push origin main`
- **Phase E (parallel sync + emit):** dashboard sync, SourceHut sync, session recap emit, proved events

Integrity gates in Phase A catch regressions BEFORE commit:
- `!! VACUOUS REGRESSION` — new True-typed declarations
- `!! SIGNATURE DRIFT DETECTED` — type signatures weakened
- `!! NEW CONTAGION` — sorry'd definitions poisoning milestone theorems
- `!! FALSE-DONE` — tautological proofs marked 'done' in sorry-db
- `!! TRUE PLACEHOLDER FIELDS` — structure fields weakened to `True`

Core integrity steps increment a `PHASE_FAILURES` counter on failure. If any core step fails, `make end` exits with code 1 after completing all phases.

### `make superend MSG="session NNN: what was done"`

Everything `make end` does plus full integrity, calibration, regeneration, and deployment. 9 phases (0 through I). Use for high-stakes sessions or end-of-milestone close-outs.

### Autonomous Close-Out Protocol

The session close-out runs autonomously with retry up to 2 times on failure:

| Step | Command | Verify | On failure |
|------|---------|--------|------------|
| 1. Integrity audit | `make audit` | Exit 0, no CRITICAL findings | Fix issues, re-run |
| 2. Build verification | `lake build` | Zero errors | Read errors, fix, rebuild |
| 3. Journal generation | Write `JOURNAL/session-NNN.md` | File exists, all required sections, no placeholder text | Regenerate missing sections |
| 4. Run `make end` | `make end MSG="session NNN: ..."` | Exit 0 | Read error, fix, retry |
| 5. Dashboard stats | `emit-stats.sh` + `push-dashboard.sh` | HTTP 200 | Retry sync |
| 6. Push origin | `git push origin main` | Exit 0 | Retry |
| 7. Push sr.ht mirror | `make sync-srht` | Exit 0 | If SSH auth fails, **log and continue** (non-blocking) |
| 8. Deploy + verify | `make deploy` then `curl -sf https://physproof.thisness.us/` | HTTP 200 + non-empty body | Retry deploy |
| 9. Final checklist | Print results | All steps accounted for | N/A |

Steps 1-3 must complete BEFORE step 4. Step 7 is non-blocking. Step 8 checks both HTTP status AND body content.

**Final checklist format:**
```
Session NNN Close-Out:
  1. Integrity audit     ✅ (0 critical, 2 medium)
  2. Build verification  ✅ (0 errors, 1571 declarations)
  3. Session journal     ✅ (JOURNAL/session-NNN.md, all sections filled)
  4. make end            ✅ (committed + pushed)
  5. Dashboard stats     ✅ (synced, 18KB payload)
  6. Push origin         ✅
  7. Push sr.ht          ❌ (SSH auth failed — logged, non-blocking)
  8. Deploy + verify     ✅ (HTTP 200, 42KB body)
  Proofs: 5 merged | Sorrys: 107 open, 398 done | Build: clean
```

## Session Journal Requirements

Every session MUST produce `JOURNAL/session-NNN.md`. Full template: `JOURNAL/TEMPLATE.md`.

Sections are organized in three acts plus a reference appendix. The validator checks for required sections AND detects unfilled placeholder text.

**Act 1 — What happened:**
1. **Goal** — what was targeted, why, and **Outcome:** verdict (N/M proved, K false, J restructured)
2. **What we proved** — per agent for parallel sessions, with key insight + approach + line count
3. **What we advanced but didn't complete** — partial progress with SPECIFIC blockers

**Act 2 — What it means:**
4. **What worked / what didn't** — approaches that succeeded vs failed, rejected alternatives and WHY
5. **Proof patterns discovered** — reusable strategies, name + when to apply + key lemma
6. **Difficulty calibration** — expected vs actual for each sorry touched
7. **Literature** — citations for each theorem proved/attempted. Use WebSearch.
8. **Formalization insights** — what Lean forced precision on AND what was surprising/revealing
9. **How this connects to the mass gap** — draw the line from today's proofs to Yang-Mills

**Act 3 — What's next:**
10. **What should happen next** — prioritized targets with strategies, previous prediction calibration, new predictions
11. **Open questions** — genuine unresolved questions (optional — skip if none arose)

**Reference (auto-extractable):**
12. **Sorry status changes** — with scanner count (open/done)
13. **Session audit (22 dimensions)** — integrity check results
14. **Files modified** — git diff stat for .lean files
15. **Activity log highlights** — highlight events from activity log

## Workflow Automation

### Hooks (`.claude/settings.json`)

| Event | Hook | What it does |
|-------|------|-------------|
| `SessionStart` | `gsd-check-update.js` | Check for GSD framework updates |
| `SessionStart` | `prune-worktrees.sh` | Remove worktrees >24h old, clean orphan branches |
| `SessionStart` | `enforce-briefing-ingestion.js` | Verify session briefing was read |
| `PostToolUse` (Write\|Edit) | HTML validator | Validate `.html` files aren't corrupted |
| `PostToolUse` (Write\|Edit) | Lean env check | Verify Lean toolchain is accessible after `.lean` edits |
| `PreToolUse` (Bash) | `sorry-db-guard.sh` | Block `update-sorry.py --status done` if no recent `lake build` (>10m) |
| `Stop` | `mid-session-checkpoint.sh` | Warn if 2+ hours elapsed with 0 commits/0 emits |

### Quick Commands

- **`make status`** — 2-second project overview
- **`make quick MSG="..."`** — Minimal session cycle for small fixes (~30 seconds)
- **`make backfill`** — Parse journals and backfill `.sorry-db` with strategy data (idempotent)

### Sorry-db Enrichment Pipeline

```bash
make backfill                    # parse journals → enrich .sorry-db
make calibrate                   # adjust difficulty ratings from evidence
python3 scripts/attempt-log.py --deadends  # flag repeatedly-failed strategies
python3 scripts/extract-session-errors.py --from-journals --apply  # populate elaborator errors + Mathlib blockers
```

### Per-Target Knowledge System

Three scripts form the "continuous learning" layer — linking accumulated knowledge to specific targets:

| Script | Purpose | When |
|--------|---------|------|
| `target-knowledge.py` | Cross-reference journals + activity log → per-sorry knowledge bundles (dead ends, patterns, questions, errors) | Auto in `make session` briefing |
| `extract-session-errors.py` | Mine build logs + journals → populate `known_elaborator_errors`, `missing_typeclasses`, `required_mathlib_imports` | Auto in `make end` |
| `research-target.py` | Generate targeted search queries (Mathlib docs, arXiv, prior formalizations) | On-demand during session |

**Knowledge bundle contents per sorry:**
- Dead-end strategies (from `attempt_history` — DO NOT retry these)
- Activity log events (proved, stuck, pivot, discovery, pattern, etc.)
- Open questions from prior sessions (with resolution checking)
- Proof patterns matched by name or file/module proximity
- Mathlib lemmas discovered in related contexts
- Error patterns (false statements, Mathlib blockers, circular strategies)
- Elaborator errors, missing typeclasses, required imports (from sorry-db)

**Attempt logging discipline:** When a proof attempt fails, log it:
```bash
python3 scripts/attempt-log.py <name> --session N --strategy "bounded transform" \
  --result fail --reason "T not densely defined" --key-error "failed to synthesize DenselyDefined"
```
The `--key-error` flag captures the Lean error message. Future sessions see this as a dead end.

### Reference Enrichment Pipeline

```bash
make research                    # enrich Lean /- REFERENCES -/ blocks via scholarly APIs
make research-stats              # show enrichment coverage
make scan-references             # regenerate .references-db from Lean source
```

Three sources consolidated into Lean `/- REFERENCES -/` blocks:
1. `@dashboard ref:` + `url:` — node-level citations
2. `/- REFERENCES -/` blocks — file-level structured citations with DOIs, abstracts, citation counts
3. `.sorry-db` `reference` field — sorry-level citations

`enrich-references.py` researches each citation via Crossref, Semantic Scholar, and arXiv APIs, then writes enriched data (DOI, abstract, citation count, open access URL) back into Lean source files.

### Source-Embedded Metadata

Lean source files contain three types of structured metadata:
- **`/- REFERENCES -/`** — Academic citations enriched with DOIs, abstracts (108 files)
- **`/- NARRATIVE -/`** — AI-generated module descriptions (71 files)
- **`/- @dashboard -/`** — Dashboard node metadata (id, label, phase, difficulty)

### Database Persistence

| Database | Persistence | Updated by |
|----------|-------------|-----------|
| `.sorry-db` | Committed | `make session` / `make end` (sorry-scan.sh) |
| `.audit-db` | Committed | `make session` (audit-scan.sh) |
| `.contagion-db` | Committed | `make session` / `make end` (axiom-contagion.py) |
| `.signature-registry` | Committed | `make session` / `make end` (signature-registry.py) |
| `.proof-metrics-db` | Committed | `make session` (proof-metrics.sh) |
| `.papers-db` | Committed | `make regenerate` (generate-papers.py) |
| `.references-db` | **Ephemeral** | `make session` (scan-references.py) |
| `.narratives-db` | **Ephemeral** | `make regenerate` (generate-narratives.py) |
| `.session-scan-stamp` | **Ephemeral** | `make session` (dedup for `make end`) |

Ephemeral databases are gitignored and regenerated from source on each session.

## Related Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** — Directory tree, conceptual architecture, 8 parallel tracks, phase descriptions, knowledge architecture, dashboard architecture
- **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** — 22-dimension integrity system, script descriptions, linter details, known findings
- **[DASHBOARD-GUIDE.md](DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol
- **[PARALLEL-SESSIONS.md](PARALLEL-SESSIONS.md)** — Multi-agent session architecture, journal format, constraints
- **[GOTCHAS.md](GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps

### Proof-Time Tracking

Sub-agents emit timestamps with `strategy` and `proved`/`stuck` events. Format: `"${ELAPSED}s — N lines, approach + key insight"`. Used for difficulty calibration.

# Session Protocol

Reference document for session lifecycle, close-out protocol, journal requirements, and workflow automation.
Read at session start and end for lifecycle work. The named integrator alone
runs the global lifecycle and publication procedures below. Workers use
[COORDINATION.md](COORDINATION.md), their own worktree/path claim and assigned
session, then submit verified branches. A planner or proof worker does not
acquire the integrator role by invoking a skill or observing a loop process.
Unassigned investigations keep local receipts and use `LAKE_NO_EMIT=1`; they
do not invoke emitter fallback or reserve a session independently.

Catch up the canonical checkout using fast-forward-only updates. Preserve
foreign dirty work and diverged history for review. Integrate accepted exact
commits on an integration branch, run the required build/smoke checks, and
advance `main` only as its named owner. Publication uses landed `origin/main`
from the canonical checkout. Universal lifecycle/publish gates remain pending;
these role rules are cooperative policy, not a claim that every command is fenced.

## Connected record contract (session 916 onward)

All agents, including Claude Fable and Codex, read
[SESSION-CONTINUITY.md](SESSION-CONTINUITY.md) before work. Startup checks prior
records advisory; briefing consumes explicit decision outcomes; closeout runs
`python3 scripts/session-record.py check --session N` and the journal content
gate before commit/publication. Missing authored capsules, evidence conflicts,
placeholders and invalid glosses remain visible. No quantity score gates work.

The automatic journal is an unreviewed draft; it cannot author a successful
outcome or capsule. Journal, heartbeat and live activity have distinct purposes.
Later outcomes append attributed records rather than rewriting history.

## Environment Setup

### lakefile.toml

The exact Lean version is pinned in `lean-toolchain`; Mathlib and the [Lean-QuantumInfo](https://git.sr.ht/~thisness-us/Lean-QuantumInfo) fork (upstream: [Timeroot/Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo)) are pinned in `lakefile.toml` and resolved in `lake-manifest.json`. Keep these files aligned when upgrading. The package uses `autoImplicit = false` and `relaxedAutoImplicit = false`.

```bash
lake update
lake exe cache get   # download Mathlib oleans (critical — compiling from source takes hours)
bash scripts/lake-build.sh           # verify everything links
```

### Workflow Commands

```bash
# Build everything
bash scripts/lake-build.sh

# Build a single file (fast iteration)
bash scripts/lake-build.sh PhysProof.Analysis.UnboundedOperator.Basic

# Check a single file without building dependencies, with lakefile.toml's
# [leanOptions] applied (bare `lake env lean` applies none of them). Valid only
# for a change confined to this one file: its imports are read from disk as built.
bash scripts/lean-check-file.sh PhysProof/Analysis/UnboundedOperator/Basic.lean

# Search Mathlib for a lemma
lake env lean --run Mathlib/Tactic/Find.lean  # or use LeanSearch web tool

# Run all tests
bash scripts/lake-build.sh PhysProof.Test

# Session lifecycle — named integrator only
make session               # prepare new Claude Code session (build + scan + integrity + briefing)
make audit-session         # read-only syntax and reference inventory of scripts/
make test-session          # isolated lifecycle, briefing and governance regressions
make end                   # wrap up session (scan + commit + push)
make superend              # EVERYTHING: end + full integrity suite + calibrate + regen + deploy + verify
make parallel              # canonical startup plus advisory worker assignments (AGENTS=N)
make quick                 # quick session: build + scan + commit + push (no full audit)
make status                # project status at a glance (~2 seconds)
make backfill              # backfill sorry-db strategy/attempts from journal history

# Autonomous proof loop
make loop-start            # cold start autonomous loop (writes protocol + briefing)
make loop-start-bg         # same, detached + logged to .loop-start.log (use from an agent)
make loop-end MSG="..."    # clean teardown of loop state
# Mid-loop (called by Claude, not by human):
# bash scripts/session-loop.sh resume "summary"   # warm end→start; LAND redirects to charter work
# bash scripts/session-loop.sh budget              # report 5h reset countdown (informational)

# Build & query
make build                 # build + error analysis
make check F=...           # build single module
make scan                  # update .sorry-db + scan references
make targets               # show top proof targets (runs scan first)
make stats                 # project statistics
make sorry                 # list ready sorrys (ALL=1 for all)

# Integrity (3 waves; dimension list in docs/AUDIT-PROTOCOL.md)
make integrity             # run ALL standalone checks
make vacuous               # detect vacuous declarations (UPDATE=1 to tag DB)
make lint                  # run env_linters + compile custom linter

# Continuous learning, innovation & intelligence (full script tables below)
make calibrate             # show deadends + apply difficulty calibrations from journals + auto-calibrate
make guards                # generate assert_no_sorry guards (CHECK=1 for report only)
make knowledge-query ARGS="--target X"  # unified query across all 6 data stores (see also make knowledge, make query-history, make reclassify, make strategies)
make triage                # 6-dim sorry triage (see also make sketches, make priority, make obligations, make axiom-debt, make prove, make watch)
make compliance            # emission quality report (see also make freshness, make analytics, make journal-quality, make retro)

# Empirical alignment (full table in OPERATIONS.md § Empirical Alignment Tooling)
make axiom-matrix          # axiom-to-experiment dependency matrix
make stratification        # classify axioms by epistemic level, compute per-node trust scores
make conditional-form      # detect conditional-form theorems inflating done count
make benchmark             # extract all @experiment benchmarks to data/experiment-benchmark.json (see also make omnibus / make omnibus-check)

# Dashboard & publishing — named integrator only
make regenerate            # refresh all: references + narratives + metrics + diagrams + sync
make research              # enrich Lean /- REFERENCES -/ blocks via scholarly APIs (Crossref, S2, arXiv)
make deploy                # deploy dashboard to physproof.thisness.us
make docs                  # fetch Hypothesis annotations + push reports
make emit                  # emit stats (STREAM=1 for continuous monitoring)
make sync-srht             # sync to SourceHut

# Attempt history (script-level)
python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."
python3 scripts/attempt-log.py <name> --show        # show attempt history
python3 scripts/attempt-log.py <name> --suggest     # show what NOT to try
```

## Session Lifecycle

### `make session`

Prepares a session briefing (`.session-briefing.md`) using the v2 composer
(`scripts/compose-briefing.py`, shipped session 267). Pipeline:

0. **Freshness check** — `freshness-watchdog.py --repair` auto-repairs stale strategy index, dead daemons, oversized activity log
0c. **Governance opening** — Step 0c refreshes temporal state, proposal and heartbeat signals before the aggregate governance snapshot. Command failures are retained in per-run logs and surfaced in the briefing; they cannot silently become a clean capsule. Manual form: `make governance-full`, which orders the directive audit before meta-review and waits for producers before writing governance state.
1. **Build** — `bash scripts/lake-build.sh`; Lake checks source dependencies. A recent wrapper timestamp/exit code alone is not source-bound verification.
2. **Sorry scan** — updates `.sorry-db` with dependency-aware `blocks/blocked_by` fields
3. **Stats** — sorry counts from `.sorry-db`
4. **Integrity checks** run in parallel waves (Wave 1 read-only, Wave 2 build-dependent, Wave 3 lint), all writing to `$TMPDIR_SESSION/*.out` / `*.md`; per-check inventory + dimension count in **[docs/AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)**.
   - Steps 5-8 (targets, target knowledge bundles, reclassify unblocked, triage, sketches, priority, **axiom stratification**, **conditional-form detection**, **axiom-experiment matrix**, **experiment benchmark**, git context, hypothesis, history) run concurrently with Wave 1
   - **Steps 5k-5n (session 247)**: `detect-unused-hypothesis.py`, `detect-axiom-discharge.py`, `detect-exfalso-vacuous.py`, `classify-proof-kind.py` (produces `.proof-kind-summary.json`)
5. **Lean file index** — `session_helpers.py file-index`
6. **Briefing composition (v2)** — `start-session.sh` exports scanner state as env vars (`SESSION_ID`, `ERRORS`, `TOTAL`, `DONE`, ...) + `TMPDIR_SESSION`, then invokes `scripts/compose-briefing.py`. The composer:
   - Reads the scanner outputs from `$TMPDIR_SESSION`
   - Runs synthesis helpers (`extract-carryforward.py`, `strategy-card.py`, `mathlib-blocker-inventory.py`, `budget-capsule.py`, `cross-session-digest.py`, `axiom-target-deps.py`, `docs-excerpts.py`, `briefing-self-audit.py`, `plausible-plays.py`). Since s581 the heartbeat digest is **not** inlined — the composer emits a pointer to `heartbeats.md` / `Claude.Nature.md` (the heartbeat source of truth) instead.
   - Preserves the previous briefing to `.session-briefing.prev.md` for next-run diffing
   - Renders sections in attention-economics order (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT) with SHA1 fingerprints per section; see **[docs/BRIEFING-SYSTEM.md](BRIEFING-SYSTEM.md)** for the live section inventory.
   - Emits a minimal-fallback briefing if the composer crashes

See **[docs/BRIEFING-SYSTEM.md](BRIEFING-SYSTEM.md)** for the full section inventory, helper contracts, and extension protocol.

**Post-briefing protocol:**

The v2 briefing's first 10KB (the BRIEF layer) contains the load-bearing signal — read it before anything else:

1. Heartbeat pointer (orientation into `heartbeats.md` / `Claude.Nature.md` — the heartbeat source of truth since s581)
2. Authored open/conflicting decisions plus legacy journal suggestions with unknown disposition
3. Today's plausible plays (3-4 synthesized from budget + state + heartbeat)
4. Per-target strategy cards (win/loss + blocker + verdict per open sorry)
5. Top proof targets + effort audit

Then skim build/sorry stats to confirm reality, then drop into whichever investigative section is relevant for the play you pick. You do not need to read all ~80KB every session, but all of it is there if you need long-chain reasoning across the last 20 sessions.

- State goal, approach and files before non-trivial changes. Existing user authorization of that scope satisfies confirmation.
- Validate before marking tasks complete (show `bash scripts/lake-build.sh` output).
- After parallel sessions, workers submit exact commits and receipts; the integrator performs canonical sync/publication and verifies live readback.

### `make end MSG="session NNN: what was done"`

Pipeline:
- **Phase A** runs, in sequence, several parallel sub-blocks (individual scripts are tabulated in the Learning / Intelligence tables below and in **[docs/AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)**):
  - **Integrity jobs** (11 parallel): sorry scan, reference scan, vacuous regression, sig-drift snapshot, contagion check, journal bridge, struct-field audit, instance sorry audit, tautology/false-done audit, vacuous axiom audit, @[nolint] suppression audit.
  - **Learning loop**: backfill attempt history, reclassify unblocked sorrys, extract session errors, rebuild strategy index, triage, sketches, priority ranking, axiom debt.
  - **Empirical alignment**: regenerate axiom stratification, conditional-form report, axiom-experiment dependency matrix, experiment benchmark.
  - **Honesty audit (session 247)**: axiom-discharge, exfalso-vacuous, unused-hypothesis detectors (parallel), then the proof-kind classifier consuming them → `.proof-kind-summary.json`.
  - **Intelligence loop**: auto-calibrate difficulty, auto-emit thinking events, emission analytics update.
  - **Truth audit (session 311)**: `validate-statements.py` (catches vacuous/false statements per CLAUDE.md's 12 % rate) + mathlib-gaps / glossary / doc-freshness checks; emits a `stuck` event on any `LIKELY_BUG` finding.
  - **Governance closing**: refresh temporal state, audit directives, run meta-review, then write the aggregate state. A failed command stops closeout before commit/publication; reported directive findings and meta-review drift retain their existing advisory policy.

  Core scanner failures stop closeout before later learning and publication phases. Read-only checks may skip only when Lean/build inputs, including the root module, are unchanged since the scan stamp; `--warm` alone does not authorize skipping changed inputs.
- **Phase B (parallel artifacts):** sorry regression guards, CLAUDE.md + README.md update, journal completeness validation, sorry documentation coverage, **named journal diagnostics** (placeholders, author review, plain-language gloss), **emission compliance recording** (tracks activity/thinking/SVG event counts vs protocol targets)
- **Phase C (preservation):** retain worktrees and branches for explicit owner-reviewed cleanup after handoff; activity log rotation. Age alone does not authorize deletion.
- **Phase D (commit):** `git add` + `git commit` + `git push origin main`. **Phantom-session guard (session 247)**: if the journal is a fresh auto-stub and `NEW_PROOFS == 0`, Phase D is SKIPPED (no commit, no push) so the next start-session reuses the session number. Override with `ALLOW_PHANTOM_COMMIT=1`.
- **Phase E (parallel sync + emit):** dashboard sync, SourceHut sync, session recap emit, proved events, **retrospective recording** (target prediction accuracy, difficulty calibration accuracy)

Integrity gates in Phase A catch regressions BEFORE commit:
- `!! VACUOUS REGRESSION` — new True-typed declarations
- `!! SIGNATURE DRIFT DETECTED` — type signatures weakened
- `!! NEW CONTAGION` — sorry'd definitions poisoning milestone theorems
- `!! FALSE-DONE` — tautological proofs marked 'done' in sorry-db
- `!! TRUE PLACEHOLDER FIELDS` — structure fields weakened to `True`

Honesty-audit outputs in Phase A (session 247+) are reported but do not gate
the commit. They feed `.proof-kind-summary.json` → `/api/intelligence` →
dashboard proof-kind modal for transparency about the genuine vs specified
vs axiom-discharged vs vacuous split.

Core integrity steps increment a `PHASE_FAILURES` counter on failure. If any core step fails, `make end` exits with code 1 after completing all phases.

### `make superend MSG="session NNN: what was done"`

Everything `make end` does plus full integrity, calibration, regeneration, and deployment. 9 phases (0 through I). Use for high-stakes sessions or end-of-milestone close-outs.

Additionally runs the **structural audits block** (session 311-wired, session 308-309 tooling) in Phase B after the honesty audit: `audit-scripts.py` (script-inventory classifier), `audit-state-paths.py` (dotfile-migration surface), `check-orphans.py` (multi-source orphan detector), `export-module-import-graph.py` (Lean topology snapshot). All parallel, non-fatal — they surface findings for review but don't block the commit.

### Autonomous Close-Out Protocol

The named integrator runs session closeout from the canonical checkout after
reviewed integration. Workers end at an evidence-backed submission and do not
execute this table. Confirm ownership, source revision, clean/owned inputs and
current remote history before any global mutation. Retry up to two times only
when a failure is transient and retry preserves those conditions; stop and
report ownership, divergence or verification failures rather than escalating
to force-push, autostash or deletion.

| Step | Command | Verify | On failure |
|------|---------|--------|------------|
| 1. Integrity audit | `make audit` | Exit 0, no CRITICAL findings | Fix issues, re-run |
| 2. Build verification | `bash scripts/lake-build.sh` | Zero errors | Read errors, fix, rebuild |
| 3. Journal generation | Write `JOURNAL/session-NNN.md` | Authored outcome capsule, evidence, real journal and valid gloss; no placeholders | Author the missing evidence or content |
| 4. Run `make end` | `make end MSG="session NNN: ..."` | Exit 0 | Read error, fix, retry |
| 5. Dashboard stats | Canonical regeneration + `push-dashboard.sh` | Fresh inputs match live readback | Inspect mismatch, repair and retry |
| 6. Push origin | `git push origin main` | Exact reviewed revision reachable | Fetch and review divergence; no forced retry |
| 7. Push sr.ht mirror | `make sync-srht` | Exit 0 | If SSH auth fails, **log and continue** (non-blocking) |
| 8. Deploy + verify | `make deploy` from landed main, then live readback | Intended code revision, data and affected route verified | Inspect mismatch before retry |
| 9. Final checklist | Print results | All steps accounted for | N/A |

Steps 1–3 complete before step 4. Step 7 failure remains an explicit missing mirror receipt. Step 8 verifies intended code/data, not merely an HTTP response. Transport success does not establish exact-source publication.

**Final checklist format:**
```
Session NNN Close-Out:
  1. Integrity audit     ✅ (0 critical, 2 medium)
  2. Build verification  ✅ (0 errors, 1571 declarations)
  3. Session journal     ✅ (JOURNAL/session-NNN.md, authored content and capsule checked)
  4. make end            ✅ (committed + pushed)
  5. Dashboard stats     ✅ (synced, 18KB payload)
  6. Push origin         ✅
  7. Push sr.ht          ❌ (SSH auth failed — logged, non-blocking)
  8. Deploy + verify     ✅ (intended revision and affected live data read back)
  Proofs: 5 merged | Sorrys: 107 open, 398 done | Build: clean
```

## Autonomous Proof Loop (`make loop-start`)

For unattended proving over multiple 5-hour rate-limit windows. No human in the loop.

The 5-hour window's "remaining minutes" is a *reset countdown* (when it
elapses, the token allowance refreshes to 100%) — informational telemetry,
separate from capacity gating. Under the session-397 charter, LAND and an
empty attackable pool redirect work to the construction queue. The loop stops
on a genuine rate limit, a failed lifecycle step, `regime_error`, the SVG
smoke gate, or an explicit `make loop-end`. A failed startup or closeout is
incomplete work, not a successful iteration.

### How it works

```
Human: make loop-start          # one command, walk away
Claude: [reads protocol + briefing, picks targets, proves, emits meaningful updates]
Claude: session-loop.sh resume  # warm end→start cycle after verified closeout
Claude: [reads new briefing, picks next targets, proves, emits]
Claude: session-loop.sh resume  # LAND → continue with charter construction work
```

### Pipeline per iteration

| Phase | Script | Time | Events |
|-------|--------|------|--------|
| Warm end | `end-session.sh --warm` | ~18s | 12 pipeline events |
| Learning loop | backfill + reclassify + strategy rebuild | ~5s | 1 learning event |
| Intelligence loop | auto-calibrate + auto-emit thinking + analytics | ~2s | 0-3 thinking events |
| Phase B intelligence | journal quality + compliance recording | ~1s | (parallel with guards) |
| Auto-journal | `generate-auto-journal.py` | ~2s | (writes enriched journal) |
| Git commit+push | Phase D+E | ~10s | 2 events (commit, sync) |
| Phase E intelligence | retrospective recording | ~1s | (parallel with dashboard sync) |
| Universe metrics | `compute-universe-metrics.py` | ~2s | (graph spectra for the dashboard) |
| Warm start | `start-session.sh --warm` | ~12s | 6 pipeline events |
| Freshness check | `freshness-watchdog.py --repair` | ~2s | (auto-repairs stale indexes/daemons) |
| Proof work | Claude autonomous | ~20-40min | 25-40 events |
| Budget check | `session-loop.sh budget` | <1s | 1 event |

### Budget management

The loop reads the `limits` event from `JOURNAL/activity.log` (format:
`5h:USED/CAP/SECS`) for telemetry. Neither a usage-percentage threshold nor
minutes until reset stops the loop. A stale or missing sample remains unknown.
`check_regime` calls `scripts/regime-detect.py --loop-gate`: PROOF,
HOUSEKEEPING and LAND are valid classifications; detector failure remains a
fail-closed error. LAND is logged as `regime_land_informational` and sends the
next iteration to `make build-queue`. These rules supersede the historical
85-percent, ten-minute and LAND stop rules.

Check manually: `bash scripts/session-loop.sh budget` · `python3 scripts/regime-detect.py`

**A row missing from this table is a cost nobody can see.** `compute-universe-metrics.py`
was absent from it until s860, and had been spending **~14 minutes** of every
cycle that added a dashboard node — a pure-Python Jacobi eigendecomposition of
the 397×397 dependency Laplacian whose content-keyed cache (s750) had gone
sixteen consecutive sessions without a hit, because a new node changes the
matrix size and therefore the key. The measured per-iteration figures above were
cache-hit numbers, i.e. measured on the cycles that changed nothing. Fixed s860
(optional numpy, Jacobi fallback under `--no-numpy`, cache hit/miss printed on
every run): 1.7 s on a forced miss. When adding a lifecycle step, add its row.

### Regime classification (session 308)

Every session opens in one of three regimes, written to `.regime.json`:

| Regime | Trigger | Loop behaviour |
|--------|---------|----------------|
| **PROOF** | ≥ 1 attackable sorry | Continue normally |
| **HOUSEKEEPING** | 0 attackable, ≥ 1 non-proof signal (doc drift, benchmark gap, SVG warnings) | Continue — expected arc is smaller |
| **LAND** | 0 attackable and no housekeeping signal, with the remaining pool permanent/fatigued or a three-iteration zero-commit streak | Continue with charter construction work |

See `docs/LAND-CRITERIA.md` for the full rule. The briefing composer surfaces the classification in a BRIEF-tier section above the heartbeat digest, so Claude sees "what kind of session is this?" before any tactical detail.

### Auto-journal generation

In loop mode, `generate-auto-journal.py` produces unreviewed drafts from:
1. `.session-start-sorry-db` vs `.sorry-db` → sorry status changes
2. `JOURNAL/activity.log` → proved/stuck/insight events from this session
3. `git log` → files modified, commit messages
4. `.strategy-index.json` → proof patterns and what worked

For session 916 onward, records observed event claims without inferring success or actual difficulty. The author supplies the real journal, gloss, evidence and immutable capsule before closeout; a draft is not publication readiness.

### Key files

| File | Purpose |
|------|---------|
| `.session-loop-protocol.md` | Autonomous instructions Claude follows (written by `session-loop.sh start`) |
| `.session-loop-state.json` | Loop iteration, last session ID, build status (warm-start optimization) |
| `.session-start-sorry-db` | Sorry-db snapshot for auto-journal diffing |
| `scripts/session-loop.sh` | Loop orchestrator (start/resume/end/budget) |
| `scripts/generate-auto-journal.py` | Auto-journal generator |
| `scripts/_session-lib.sh` | Shared functions (daemon mgmt, git staging, emissions, loop state) |
| `scripts/session_helpers.py` | Extracted inline Python (file index, batch targets, journal validation) |

### Learning scripts (wired into make end automatically)

| Script | Purpose | Makefile target |
|--------|---------|----------------|
| `reclassify-unblocked.py` | Auto-promote blocked→ready when blockers proved | `make reclassify` |
| `query-history.py` | Query activity log + attempt history | `make query-history` |
| `strategy-index.py` | Cross-session strategy memory with effectiveness scoring | `make strategies` |
| `target-knowledge.py` | Per-target knowledge bundles | `make knowledge` |
| `backfill-sorry-from-journals.py` | Populate attempt_history from journals | `make backfill` |

### Innovation tooling (session 192+, wired into session lifecycle)

| Script | Purpose | Runs at | Makefile target |
|--------|---------|---------|----------------|
| `triage-statements.py` | 6-dim sorry triage: vacuity, circularity, contagion, fatigue, false patterns, types | `make session` Step 5d, `make end` Phase A | `make triage` |
| `extract-sketches.py` | Detect near-complete partial proofs (implicit sketch progress) | `make session` Step 5e, `make end` Phase A | `make sketches` |
| `contagion-priority.py` | Contagion-aware target ranking (frontier boost, poison penalty, sketch bonus) | `make session` Step 5f, `make end` Phase A | `make priority` |
| `proof-obligations.py` | Unified obligation extraction across 6 data stores | (manual) | `make obligations TARGET=X` |
| `axiom-debt.py` | Track Mathlib axiom debt (principled axioms vs sorry'd defs) | `make end` Phase A | `make axiom-debt` |
| `parallel-prove.sh` | Multi-strategy parallel proof search (3 agents, first-wins) | (manual) | `make prove TARGET=X` |
| `watch-build.sh` | File watcher + incremental build + heartbeat monitoring | (manual) | `make watch F=Module` |

### Intelligence scripts (wired into session lifecycle automatically)

| Script | Purpose | Runs at | Makefile target |
|--------|---------|---------|----------------|
| `freshness-watchdog.py` | Detect/repair stale indexes, dead daemons, log growth | `make session` Step 0 | `make freshness` |
| `calibrate-difficulty.py --auto` | Auto-calibrate difficulty from attempt signals | `make end` Phase A | `make auto-calibrate` |
| `auto-emit-thinking.py` | Auto-generate pivot/stuck/calibration events | `make end` Phase A | (inline) |
| `emission-analytics.py` | Track proved/session trends, anomaly detection | `make end` Phase A | `make analytics` |
| `journal-quality.py` | Report named editorial diagnostics; quantities are historical only | `make end` Phase B | `make journal-quality` |
| `emission-compliance.py` | Track activity/thinking/SVG counts vs protocol | `make end` Phase B | `make compliance` |
| `retrospective.py` | Meta-learning: target accuracy, difficulty accuracy | `make end` Phase E | `make retro` |
| `knowledge-query.py` | Unified query across all 6 data stores | (manual) | `make knowledge-query` |
| `emission-schema.py` | Event payload validation (36 event schemas defined) | (manual) | (inline) |

### Intelligence databases (git-committed via `_session-lib.sh`)

| File | Purpose | Updated by |
|------|---------|-----------|
| `.emission-compliance.json` | Emission quality scores per session (last 50) | `emission-compliance.py --record N` |
| `.emission-analytics.json` | Proved/session trends, stuck-to-proved rates | `emission-analytics.py` |
| `.retrospective.json` | Target prediction accuracy, difficulty accuracy | `retrospective.py --session N` |
| `.daemon-registry.json` | Daemon PID, heartbeat, interval tracking | `start-daemons.sh` |
| `.auto-emit-state.json` | Dedup keys for auto-emitted thinking events | `auto-emit-thinking.py` |

## Session Journal Requirements

Every session MUST produce `JOURNAL/session-NNN.md`. Full template: `JOURNAL/TEMPLATE.md`.

The three-act arrangement below is a useful reading structure, not a mandatory heading or quantity checklist. From session 916 use SESSION-CONTINUITY.md and the flexible template. The validator checks genuine placeholders and the plain-language gloss; the capsule checker validates authored fields and evidence. Include only applicable sections, and keep a one-target calibration to that target.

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
13. **Session audit** — integrity check results (dimension list in docs/AUDIT-PROTOCOL.md)
14. **Files modified** — git diff stat for .lean files
15. **Activity log highlights** — highlight events from activity log

## Workflow Automation

### Hooks (`.claude/settings.json`)

The tracked project settings hold only guard hooks that read state and allow
or block a tool call. They start no process and write no live-feed state.
`.codex/hooks.json` carries the same guards for Codex except
`plg-emit-guard.sh`.

| Event | Hook | What it does |
|-------|------|-------------|
| `SessionStart` | `prune-worktrees.sh` | Read-only worktree inventory; cleanup requires owner review |
| `PreToolUse` (Task\|Agent) | `enforce-briefing-ingestion.js` | Block subagent launches until briefing ingested + stats emitted |
| `PreToolUse` (Bash) | `secret-file-guard.sh` | Block a command that names `.env`, `deploy.env` or `.credentials.json` (Claude Code and Codex; Claude Code's Read tool is covered by `permissions.deny` in `.claude/settings.json`) |
| `PreToolUse` (Bash) | `sorry-db-guard.sh` | Block `update-sorry.py --status done` unless last `scripts/lake-build.sh` run succeeded recently (≤10m) |
| `PreToolUse` (Bash) | `plg-emit-guard.sh` | Block a gloss-required `emit.sh` call that carries no `--plg-conf` |

Telemetry and daemon hooks are opt-in per machine. Copy
`.claude/settings.local.example.json` to `.claude/settings.local.json`
(gitignored) on the loop host to enable them:

| Event | Hook | What it does |
|-------|------|-------------|
| `PostToolUse` (Write\|Edit) | `cognitive-nudge.sh` | Nudge one live-feed emit when a `.lean` file changes and the feed is quiet |
| `Stop` | `mid-session-checkpoint.sh` | Warn when the live feed has been cognitively quiet |
| `Stop` | `ensure-daemons.sh` | Restart the metrics daemons through `daemon-watchdog.sh` |

### Git hooks

Inspect `git config --show-origin --get core.hooksPath` in the actual checkout;
tracked `.githooks` and legacy `.git/hooks` installations may differ. A branch
containing a fix does not establish that a running seat uses it. Preserve normal
hooks/signing and report hook adoption separately from test success.

| Guard | Trigger | Behaviour |
|-------|---------|-----------|
| gitleaks | every commit | block on secrets |
| `check-bound-widening.py` | every commit | block if a `Validation/` bound is widened (`SKIP_BOUND_CHECK=1` bypass) |
| `sorry-db-guard.sh` | staged `.lean` | warn (BLOCK with `STRICT=1`) if `.sorry-db` would go stale |
| `check-dashboard-build.sh` | staged `dashboard/src/` | really build the bundle; block on failure (`SKIP_DASHBOARD_CHECK=1`) |
| `doc-freshness-guard.sh` (s646) | staged `JOURNAL/session-NNN.md` | self-heal `AUTO-STATE` + regenerate CLAUDE.md/README from the build-clean stamp, then **block** if always-loaded docs are still stale (`SKIP_DOC_FRESHNESS=1`) — catches close-out commits that bypass `make end` (the s614–645 33-session drift) |

### Quick Commands

- **`make status`** — 2-second project overview
- **`make quick MSG="..."`** — Minimal session cycle for small fixes (~30 seconds)
- **`make backfill`** — Parse journals and backfill `.sorry-db` with strategy data (idempotent)

### Sorry-db Enrichment Pipeline

```bash
make backfill                    # parse journals → enrich .sorry-db
make calibrate                   # adjust difficulty ratings from evidence
python3 scripts/attempt-log.py --deadends  # flag repeatedly-failed strategies
```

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
- **`/- REFERENCES -/`** — Academic citations enriched with DOIs, abstracts
- **`/- NARRATIVE -/`** — AI-generated module descriptions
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
| `.references-db` | **Ephemeral** | `make end` / `make loop-end` / `make scan` (scan-references.py). **Not** `make session`: neither the `session:` target nor `start-session.sh` invokes the scanner. Corrected 2026-09-07. |
| `.narratives-db` | **Ephemeral** | `make regenerate` (generate-narratives.py) |
| `.session-scan-stamp` | **Ephemeral** | `make session` (dedup for `make end`) |
| `.triage-report.json` | **Ephemeral** | `make session` / `make end` (triage-statements.py) |
| `.sketch-db.json` | **Ephemeral** | `make session` / `make end` (extract-sketches.py) |
| `.priority-ranking.json` | **Ephemeral** | `make session` / `make end` (contagion-priority.py) |
| `.contagion-heatmap.json` | **Ephemeral** | `make end` (contagion-priority.py --heatmap) |

Ephemeral databases are gitignored and regenerated from source on each session.

## Related Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** — Directory tree, conceptual architecture, 8 parallel tracks, phase descriptions, knowledge architecture, dashboard architecture
- **[AUDIT-PROTOCOL.md](AUDIT-PROTOCOL.md)** — integrity system, script descriptions, linter details, known findings
- **[DASHBOARD-GUIDE.md](DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol
- **[PARALLEL-SESSIONS.md](PARALLEL-SESSIONS.md)** — Multi-agent session architecture, journal format, constraints
- **[GOTCHAS.md](GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps

### Proof-Time Tracking

Sub-agents emit timestamps with `strategy` and `proved`/`stuck` events. Format: `"${ELAPSED}s — N lines, approach + key insight"`. Used for difficulty calibration.

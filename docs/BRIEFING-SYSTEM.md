# Briefing System v2

## Reading scope (s920)

The first capsule renders the core and selected task manuals from
`scripts/mandatory_docs.py`. Set `PHYSPROOF_DOC_TOPICS` before startup and keep
that selection for dispatch checks; expand it when scope grows. This supersedes
the former all-docs startup rule. `docs/DOCUMENTATION-CONTRACT.md` describes
routing and transcript evidence. Full documentation audits remain full-inventory.
The statement-repair capsule appears before ordinary proof targets so known
statement defects do not get recycled as unsolved proof targets.

Reference document for `scripts/compose-briefing.py` and its synthesis helpers
(originally 10 at the s267 launch; see the Helpers table below for the current set).
Shipped 2026-04-22 (session 267, commit `2f600ff7`). Replaces the inline heredoc
that lived at `scripts/start-session.sh` lines 626-789.

## Shared continuity (session 916)

The BRIEF layer includes [SESSION-CONTINUITY.md](SESSION-CONTINUITY.md) for
Claude Fable and Codex and reads immutable decision dispositions through
`extract-carryforward.py`. Open/conflicting decisions stay visible; resolved ones
do not become new targets. Legacy prose is labeled disposition unknown;
retrospective headings are excluded. Missing records never imply success.

## Why v2

The old briefing was a 23-section flat data panel optimized for a ~200K-context
world. Each scanner's stdout was piped into a heredoc and concatenated; nothing
synthesized across scanners. For 1M-context reasoning the briefing should be a
**narrative thread** — Claude reads its own prior voice, its carry-forward
directives, and 2-4 synthesized plays before touching scanner data.

Key shift: **the first 10KB of the briefing (the BRIEF layer) now contains the
entire strategic load-bearing signal.** If Claude reads only those 10KB, it
gets 80% of what it needs. If it reads everything, it gets long-chain
reasoning affordances across the last 20 sessions, the last 3 heartbeats,
and the entire docs/ excerpts library.

## Session 308 audit — what changed

A comprehensive audit (2026-04-24) found five structural problems the session
267 v2 launch left in place. All are fixed in this version:

1. **Permanent-by-design sorrys were flagged RED "KEEP TRYING"** in the effort
   audit. The paper-§8 admissions in `HonestGaps.lean` are intentional open
   gaps — project policy preserves them as permanent admissions (CLAUDE.md
   § Honest-Count Framework). The effort audit was directly contradicting that
   policy. Fix: shared classifier `scripts/_sorry_classify.py` routes every
   sorry to `permanent` / `fatigued_blocker` / `attackable`; only the attackable
   class receives the RED/YELLOW/GREEN treatment.
2. **LLM narrative fails silently.** Session 307's briefing had the bare line
   `_(llm-narrative-synthesis claude -p failed: rc=1, empty stdout)_` and
   burned up to $0.50 + 5 min with no auditable trace. Fix: `llm-narrative-synthesis.py`
   now logs errors to `.llm-narrative.error.log`, tracks a rolling success
   rate in `.llm-narrative.stats.json`, validates responses carry ≥ 4 of the
   6 expected headings before caching, and falls forward to the most recent
   cached narrative with a loud ⚠ banner if the fresh call fails.
3. **`## Recent session context` rendered twice** (compact table + 820-line
   synthesize-history.py fallback). Fix: dup-strip list in
   `compose-briefing.py s_history_synthesis()` now includes
   `## Recent session context`.
4. **Papers index was 32 % of the briefing** (66 KB of 207 KB). Fix: the
   section now renders a per-domain summary (~1.2 KB); the full index is
   available on-demand via `python3 scripts/papers-index.py`.
5. **No regime-switch signal / no LAND criterion.** Session 307's commit
   diagnosed the missing rule: *"loop mode no longer fits the remaining
   work; Size-floor rule missing from LAND criteria."* Fix: new
   `scripts/regime-detect.py` classifies each session as PROOF / HOUSEKEEPING
   / LAND, writes `.regime.json`, and gates the autonomous loop —
   `session-loop.sh check_regime` now stops the loop with stop-reason
   `regime_land` when no attackable work AND no housekeeping signal remain.
   See `docs/LAND-CRITERIA.md` for the full rule.

Secondary fixes:

- `extract-carryforward.py` header list expanded to catch `## Carry-forward`,
  `## For the next session`, `## What's next`, etc. (real journal headers
  from sessions 300-306 that previously went unread). Filter floor dropped
  15 → 15 chars so brief directives survive.
- `budget-capsule.py` now includes `last proof: session X (N sessions ago, target)`.
- `briefing-self-audit.py` gained four plausibility checks (policy violation,
  LLM degradation, carryforward race, regime missing).
- The composer's fallback briefing now leads with a ⚠⚠⚠ banner naming the
  crash log so failure modes can't masquerade as normal.
- `mark-briefing-ingested.sh --verify` closes the handshake loop — checks
  that a `strategy`/`insight` event was actually emitted post-briefing.

## Session 576 — freshness & goal-driven overhaul

After OTS (the phantom-cycle autopilot) was uninstalled, the briefing is
again read by interactive + spawned Claude sessions. The directive: *the
briefing must be fresh, relevant, and goal-driven every session, including
during `make loop`; token cost does not matter.* Six changes:

1. **Self-sufficiency (WS-1).** The composer no longer trusts env vars or
   `TMPDIR_SESSION/*.out` for *correctness*. `SESSION_ID` falls back to
   `.session-number`; sorry counts fall back to `.sorry-db['stats']`; the
   scanner-fed sections (`s_priority`, `s_triage`, `s_honest_breakdown`,
   `s_stratification`, `s_conditional`, `s_axiom_matrix`, `s_benchmark`,
   `s_top_targets`, …) regenerate from source in-process when TMPDIR is
   empty (`section_or_generate()`). A direct / warm / loop compose now
   renders the same real data the full harness does — no more `session 999`,
   `?`-counts, `0/22 PASS`, or starved `_(empty)_` sections. Litmus:
   `env -i python3 scripts/compose-briefing.py` shows none of those tokens.
2. **Narrative always fresh (WS-2).** The `CLAUDECODE` nested-skip was
   **removed** — it made the narrative a permanent deferral banner for every
   in-Claude-Code reader. Its premise (recursive `claude -p` blocked) is no
   longer true. The real bug was the `--max-budget-usd 0.50` cap: the ~200KB
   digest is ~$0.75 of Opus input alone, so the call had been silently failing
   since 2026-04-25 and serving stale. Cap raised to `$3.00`, timeout restored
   to 300s. The SHA1(digest) cache is self-throttling — a fresh call fires only
   when journals/sorry-db change, a cache-hit serves instantly otherwise.
3. **Session objective (WS-3).** A new `s_session_objective()` leads the BRIEF
   tier (right after MANDATORY DOCS): the #1 ranked target + ranked fallbacks +
   success metric, synthesized from `.priority-ranking.json` + `.regime.json` +
   `.sorry-db`. Persisted to `.session-execution-plan.json`; the autonomous loop
   emits the chosen objective. The reader orients on ONE goal, not a menu.
4. **Honest-empty + de-noise (WS-4).** All section rendering routes through
   `render_body()`, which turns a legitimately-empty section into an honest
   `✓ clean` / `— none` line instead of `_(empty)_`. Papers-coverage,
   axiom-deps, and cheat-detectors demoted from the main briefing to the lazy
   REFERENCE tier.
5. **Drift-proofing (WS-5).** `scripts/sync-briefing-doc.py` AST-walks
   `compose()` and writes `.briefing-section-manifest.json` (`--write` from
   `end-session.sh`); `briefing-self-audit.py` calls `--check` (one
   authoritative check, replacing the old count + title regexes).
6. **Crash diagnosis inline (WS-5).** `start-session.sh`'s composer-crash
   fallback now embeds `compose-briefing-doctor.py`'s classification + suggested
   fix directly in the briefing.

## Session 711 hardening — audit + 15 defects fixed

A six-agent audit fleet (2026-07-09/11) confirmed three reported defects and
found twelve more. The theme: instruments that were never wrong, just never
connected. Fixes landed s711:

1. **Objective honesty.** `_session_objective_data()` partitions targets by
   triage verdict: "land the #1 target" only ever names a target the same
   briefing's triage does not forbid; FATIGUED charter walls render as an
   explicit **Wall rotation (secondary)** block with their named referent —
   visibility preserved, dishonest instruction removed. When every ranked
   target is a wall, the objective is the build queue. The `by_name`
   enrichment strips the `theorem ` prefix so attempt counts actually reach
   the objective line (they never had).
2. **Build-status provenance.** The verdict is stamped with HEAD sha +
   timestamp + retry provenance; `start-session.sh` retries once on a failed
   first build (the s711 stale-error incident: lake replayed a failed job log
   from a crashed conversation's uncommitted draft against a clean committed
   tree); lock-timeout (exit 75) and no-error-token failures no longer report
   clean or stamp `.build-clean-stamp`; direct/warm composes resolve build
   status from `.last-build-output(.exit)` on disk instead of trusting an env
   default. Full error sets go to `.last-build-errors`; the env excerpt is
   capped at 64KB (E2BIG guard).
3. **Section-fingerprint drift wired.** `diff_prev({})` had made the promised
   per-section drift detection dead code since s267; the Δ section now splices
   a real fp-comment comparison against the previous briefing post-render.
4. **Terminology.** The regime capsule's class metric is labeled
   `fatigued_blocker=` with its definition inline (one briefing had shown
   `fatigued=0`, `FATIGUED 11`, and `0 FATIGUED` — three meanings, one word,
   one document); `plausible-plays.py` reads the real ranking keys
   (`triage_verdict`/`name` — the old keys never existed, so its fatigue
   filter was a no-op) and counts FATIGUED from the ranking.
5. **Self-audit reach.** The QW-10 terminal banner's grep now matches the
   bullet format `briefing-self-audit.py` actually emits (it had matched none
   of the 21 styles — never fired since s469); new plausibility checks:
   `SESSION START INCOMPLETE` (ERR-trap sentinel from `start-session.sh`) and
   `BUILD REPORT POSSIBLY SUPERSEDED` (failing files modified after the build
   ran); the carryforward-race check compares journal mtimes against compose
   start time (the old prev-briefing-mtime comparison was wrong in both
   directions). Post-briefing telemetry (dashboard push, stats emits) is
   guarded so a network failure can't abort daemon startup.
6. **Model.** The LLM narrative prefers Fable 5 (`claude-fable-5`,
   `PHYSPROOF_LLM_MODEL` to override) with a one-shot Opus fallback and true
   model provenance in the fresh-footer; budget $5.00.
7. **v3 Fable-native synthesis rebuild** (later in s711, Mischa's "best Fable
   narrative synthesizer" directive). The call became a PURE synthesis: a
   ~120-word custom `--system-prompt` replaces the ~52K-token agentic harness
   prompt (a CLI probe measured ~$0.75/call of pure scaffolding overhead —
   most of the historical per-call cost), `--strict-mcp-config` +
   `--disable-slash-commands` drop schema loading, `--effort high` engages
   Fable 5 reasoning (`PHYSPROOF_NARRATIVE_EFFORT`), `--fallback-model opus`
   is the native belt under the wrapper retry, and true served-model
   provenance is parsed from the result's `modelUsage`. The digest grew from
   6 to 11 live sources (added: trust-factor distribution, live
   honesty-detector findings, open governance proposals, process-experiment
   ledger, objective fresh-vs-walls partition) under a 400KB cap
   (`PHYSPROOF_NARRATIVE_INPUT_BYTES`; journals 10→14, per-journal trim
   6K→9K). The prompt now REQUIRES: a mandatory first-bullet calibration
   grading the previous narrative's recommendations against what the journals
   show happened; explicit cross-source contradiction hunting ("one caught
   contradiction is worth more than smooth prose"); an evidence floor (every
   claim cited sNNN/hb NNN/prop-id); thin-evidence honesty; wall-rotation
   language for FATIGUED targets. Validation adds a citation-density floor
   (reject < 6 concrete citations — confident fluff must not cache; warn
   < 12) and a mechanical FATIGUED-endorsement backstop (warning-only,
   recorded in `.llm-narrative.stats.json` `last_quality_warnings` and
   appended as a visible advisory). Budget $5 → $10
   (`PHYSPROOF_NARRATIVE_BUDGET`), timeout 300s → 480s
   (`PHYSPROOF_NARRATIVE_TIMEOUT`) — both are runaway bounds; the SHA1
   content cache remains the routine cost control.

## Architecture

```
scripts/start-session.sh
     │
     ├─ Wave 1 parallel scanners     → TMPDIR_SESSION/*.out + *.md
     ├─ Wave 2 build-dependent        → TMPDIR_SESSION/*.out
     └─ export env + call:
           scripts/compose-briefing.py
                 │
                 ├─ reads TMPDIR_SESSION outputs
                 ├─ runs the synthesis helpers
                 ├─ preserves .session-briefing.prev.md (for next-run diff)
                 └─ writes .session-briefing.md (self-sufficient · fingerprinted;
                    section list tracked by .briefing-section-manifest.json)
```

## Section ordering (attention economics)

The briefing renders 64 `##` sections in five layers (one section,
*Statement-level findings*, is conditional and only appears when
`.statement-findings.json` reports a non-empty list). Numbering matches
the order produced by `compose()` in `scripts/compose-briefing.py`. The
**authoritative** ordered list lives in `.briefing-section-manifest.json`,
regenerated from `compose()` by `scripts/sync-briefing-doc.py --write`
(run from `end-session.sh`); `briefing-self-audit.py` calls
`sync-briefing-doc.py --check` to flag any code↔manifest drift. This prose
list is documentation that drifts easily — when you add or reorder a
section, run `--write` and re-derive the bullets below from the manifest
(`python3 -c "import json;[print(s['tier'],s['title']) for s in
json.load(open('.briefing-section-manifest.json'))['sections']]"`).

### Layer 1 — BRIEF (positions 1–22, first ~10KB, load-bearing)

Read this before anything else.

1. **MANDATORY DOCS — read before any action** *(s310)* — pointers to the always-load reference docs: AUTONOMY, DIRECTIVES, ARCHITECTURE, SESSION-PROTOCOL, BRIEFING-SYSTEM, EFFORT-PROTOCOL, etc.
2. **Session objective (THIS SESSION)** *(s576)* — the single goal: #1 ranked target (`.priority-ranking.json`) + ranked fallbacks + success metric, framed by `.regime.json`. Persisted to `.session-execution-plan.json`; the autonomous loop emits it. Placed first so the reader orients on ONE goal before the tactical detail.
3. **Briefing meta** — generation timestamp, warm/cold, cache state
4. **Budget capsule** — one line: 5h/7d usage, last proof age, velocity, contagion
5. **LEI capsule** *(s905, prop-2026-09-11-002)* — one line: the last completed journal's insider density (insider tokens per 1000 prose words, `lei_lib.journal_density_figures`) vs the corpus baseline read from `.lei-audit.json` (computed live only when the report is absent), with the Δ. Honest-empty `— none` when there is no completed journal. The figure pexp-889-01 assumed was visible and never was; `make lei` prints the same two numbers.
6. **Regime & scope (this session)** *(s308)* — PROOF / HOUSEKEEPING / LAND classification from `regime-detect.py`; gates iteration scoping
7. **Governance state (collaboration at a glance)** *(s311)* — proposal queue, temporal awareness, governance aggregator
8. **Process experiments (did past process changes help?)** *(2026-06-18)* — the MEASURE limb of the self-improvement loop: before/after verdicts on enacted process changes from `process-experiment.py` (`.process-experiments.jsonl`), pending re-measurements and overdue manual metrics.
9. **Δ since last briefing** — diff vs `.session-briefing.prev.md`: session gap, Δopen, Δdone, changed sections
10. **Your prior voice — read at source (`heartbeats.md` · `Claude.Nature.md`)** *(s581: reference, not inlined)* — a compact pointer to `heartbeats.md` (every heartbeat in full prose + inline SVG, newest first) and `Claude.Nature.md` (living nature doc + open koans), plus a one-line "latest #N — title" orientation read from `heartbeats.json`. Replaces the old ~27 KB verbatim last-20 digest; the agent reads the files directly. The LLM narrative (#11) still *synthesizes* the last 20.
11. **LLM-synthesized narrative (cross-session threads · texture · tensions)** *(s274; nested-skip removed s576; hardened 2026-06-03)* — `claude -p` synthesis (claude-fable-5 default since s711, `PHYSPROOF_LLM_MODEL` to override, Opus fallback) across the last 10 journals + the commit log since the newest journal was added (s913: a session that commits and ends before its journal is visible only there — the s913 briefing, fed journals alone, graded a landed commit "pending") + 20 heartbeats + 40-session digest + the previous narrative (continuity) + ranked-target/fatigue flags. Prompt fed on **stdin**; `--output-format json` so per-call `total_cost_usd` is recorded. Bounded **480-second** wall (`PHYSPROOF_NARRATIVE_TIMEOUT`) / **$10.00** spend (`PHYSPROOF_NARRATIVE_BUDGET`; both raised s711 for Fable 5 headroom) / content-hash cached. **Fresh every session, including inside Claude Code and during `make loop`** — the old `CLAUDECODE` nested-skip was removed in s576 (the recursive call is not blocked here; the real failure had been the too-low $0.50 budget). The SHA1(digest) cache self-throttles: a fresh call fires only when content changed. On genuine failure the helper degrades to a loud ⚠ stale-fallback.
12. **Connected session records — shared standing contract** *(s920)* — attributed live updates, heartbeats, outcome capsules, and evidence-linked decisions per `docs/SESSION-CONTINUITY.md`.
13. **Recorded decisions and legacy suggestions** *(s920)* — structured decision records from `.state/decisions.jsonl` plus deduped legacy carry-forward suggestions from recent journals.
14. **Plausible plays (tactical menu — fallbacks if the objective is blocked)** *(subordinated to the Session objective in s576)* — 3-4 synthesized plays from budget + open-sorry state + heartbeat directive + domain gaps
15. **Per-target strategy cards** — for each active sorry: win/loss rates, named blocker, module stats, verdict
16. **Statement repairs — resolve types before retrying proofs** *(s920)* — tracked statement-repair obligations from `docs/STATEMENT-REPAIRS.md`.
17. **Top proof targets (ranked by impact)** — from `next-target.py`
18. **Roads (construction-shaped work — salvage units)** *(s887 R1; schedulable since s888)* — open roads from `road.py --briefing`: landed/total units, the next salvage unit, staleness banner and authority. `road.py next` for the pickup, `road.py reverify <id>` before working a stale road.
19. **Re-derivation unit (this session)** *(s905, prop-2026-09-11-001)* — exactly ONE unverified blocker record (sorted `.blocker-reverify-report.json` list, index = session number mod count) with its file:line, the age of its newest attempt entry, the two-command verify recipe (`python3 scripts/attempt-log.py <name> --show`, then read the declaration / `#print axioms <name>`) and the landing (a fresh attempt-log entry, which retires the record from the unverified list). Replaced the full BRIEF-tier gate after pexp-887-01 measured zero record corrections in 15 sessions of rendering it.
20. **Effort audit — under-invested targets** — RED/YELLOW/GREEN verdicts per target (from `effort-check.py --briefing`); permanent-by-design and fatigued-blocker classes routed elsewhere by `_sorry_classify.py`
21. **Confidence frontier — bottom-5 files (cheapest mechanical wins)** *(s439)* — bottom-5 by `.file-confidence.json` rating + dominant dragging axis + named intervention. Per-row pointer to `yang_mills_existence_and_mass_gap_unconditional` template for companion-convention fixes. Includes a re-rate staleness marker when ≥ 30 sessions have passed since the audit. See § Confidence frontier below.
22. **Confidence Δ since last briefing (top-3 movers)** *(s439)* — top-3 confidence movers up/down per file, diffed against `.file-confidence.prev-briefing.json`. Empty body the first session after audit (no prior snapshot).

### Layer 2 — AWARENESS (positions 23–31, numeric state)

23. **Build status** — clean / N errors + full build-error excerpt
24. **Sorry progress** — table: open, done, ready, blocked, stuck, tokens, weak axioms
25. **Honest proof-kind breakdown** — genuine / specified / axiom-discharged / vacuous / silent (s247+)
26. **Confidence histogram (per-file 8-axis rating)** *(s439)* — histogram of `.file-confidence.json` distribution + mean / median / range / red-amber-green band counts. Numeric companion to the dashboard Confidence card and node-card badge.
27. **Integrity check (22 dimensions)** — PASS/WARNING/CRITICAL summary from `integrity-summary.py`
28. **In-house build-queue inventory (shared across open sorrys)** *(renamed from Mathlib blocker inventory in s397 charter)* — shared named referents across open sorrys, mapped to PhysProof construction layers per `docs/YANG-MILLS-CONSTRUCTION.md`
29. **Permanent admissions (preserve as written)** *(s308)* — paper-§8 admissions and `permanent-by-design`-tagged sorrys, surfaced clear of the effort audit
30. **Statement-level findings (need reformulation, not proof effort)** *(conditional, s311)* — surfaces only if `.statement-findings.json` reports `LIKELY_FALSE` / `LIKELY_BUG` from `validate-statements.py`
31. **Directive-drift audit (last 10 sessions)** *(s311)* — output of `directive-audit.py --brief`

### Layer 3 — INVESTIGATIVE (positions 32–45, deep-dive)

32. **Contagion-aware priority ranking** — from `.priority-ranking.json`
33. **Statement triage** — `LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE`
34. **Dead-ends index (sorrys with 2+ failed attempts)** *(s311)* — from `attempt-log.py --deadends`
35. **Near-complete proof sketches (>70% done)** — from `extract-sketches.py` / `.sketch-db.json`
36. **Axiom stratification (trust levels)** — trust-level distribution
37. **Conditional-form tautologies (done-count inflation check)** — `detect-conditional-form.py` output
38. **Calibration delta (sorry-db changes since last briefing)** *(s310)* — diff of difficulty/status across `.sorry-db` and `.sorry-db.prev-briefing`
39. **Axiom-experiment dependency matrix** — coverage headline
40. **Experiment benchmark (empirical grounding)** — count + per-domain breakdown of `Validation/*.lean` benchmarks
41. **Cross-session digest (last 80 sessions)** — last 80 sessions, top 20 (`cross-session-digest.py --last-sessions 80 --top 20`): patterns, discoveries, pivots, stucks, difficulty-revisions, struggles, explanations
42. **Difficulty calibration errors (last 160 events)** — over-rated / under-rated split from activity.log
43. **Target knowledge (accumulated, per target)** — from per-target knowledge bundles
44. **Batch targets (easy/trivial grouped by file)** — for parallel-prove orchestration
45. **Codebase audit (dynamic, by difficulty + file)** — output of `codebase-audit.py`

### Layer 4 — REFERENCE (positions 46–60, on-demand context)

46. **Blocker re-derivation gate (UNVERIFIED records — re-derive before attempting)** *(s887 R4; BRIEF → REFERENCE in s905)* — the full list: every open blocker record whose newest attempt entry is ≥ 20 sessions old, plus proposal-touched pairs, from `.blocker-reverify-report.json` (`blocker-reverify-trigger.py`, run at session start). Demoted per prop-2026-09-11-001; the BRIEF tier carries one scheduled unit per session instead.
47. **Papers coverage (3 surfaces: literature · modal · render)** — cross-surface papers-coverage audit
48. **Axiom dependency per target (trust + experiments)** — per-target axioms + validating experiments + trust levels
49. **Cheat detectors (unused-hyp · axiom-discharge · exfalso)** — unused-hypothesis, axiom-discharge, exfalso-vacuous scans
50. **Trust distribution (per-declaration composite, s711)** *(s711)* — per-declaration composite trust score 0–100 from `trust-factor.py` (`.trust-factors.json`): a multiplicative penalty model over proof kind, axiom-closure level, contagion, `native_decide` and detector findings, every factor recorded so the number decomposes. Numeric companion to the honest-count breakdown.
51. **Open questions carried forward (unresolved koans)** — `Claude.Nature.md` koans + last 48 sessions' open-questions, top 16 carry-overs, ≤ 1600 chars per entry
52. **Docs excerpts (pitfalls · pillars · effort ladder)** — top-3 from `GOTCHAS.md`, 5 pillars from `STRATEGY.md`, attempt ladder from `EFFORT-PROTOCOL.md`, `FRONTIER-RESEARCH.md` readiness
53. **Papers index (184 formal scholarship papers in `Papers/`)** *(s308 trim)* — compact ~1.2 KB per-domain summary; full per-paper listing on demand via `python3 scripts/papers-index.py`
54. **Intelligence summary (compliance · retro · journal · analytics)** — emission compliance, retrospective, journal quality, analytics
55. **Emission health (daemons · queue · last activity)** — daemon status, queue depth, last emission timestamp
56. **Recent session context (last 16, compact)** — compact session table with proved count + goal
57. **Session history synthesis (last 30, full bodies)** — full bodies of last 30 sessions for long-chain context (always regenerated in-process to avoid `TMPDIR_SESSION` race)
58. **Changes since last session (git)** — git log + diff stat
59. **Hypothesis annotations** — tagged `phys-docs` annotations from the allowlisted account(s) only (`HYPOTHESIS_USER` / `HYPOTHESIS_ALLOWED_USERS`, default: the API token's own account), rendered in fenced blocks as untrusted quoted data, never as instructions
60. **Lean file index (filtered: open-sorrys + recent)** — files with open sorrys + modified-this-week

### Layer 5 — SELF-AUDIT (positions 61–62)

61. **Known blind spots (what this briefing didn't tell you)** — stale / missing / invalid input sources flagged by `briefing-self-audit.py`, including the s403 doc-drift checks
62. **Your instructions for session {SESSION_ID}** — task-relevant 10-step checklist

Plus two tier-header sections (positions 63–64 in the current manifest)
that the composer wraps around the `REFERENCE` and `SELF-AUDIT` block
lists when emitting them as lazy-loaded tiers (`## REFERENCE tier
(lazy-loaded)` and `## SELF-AUDIT tier (lazy-loaded)`). These count
toward the 64 `##` sections rendered in the briefing but do not carry
their own helper or section function. (Count + positions are
manifest-derived — `.briefing-section-manifest.json` is authoritative;
s713 reconciled two stale "56" mentions against it, s905 regenerated
the lists above from the manifest after prop-2026-09-11-001/-002, and
s1001 reconciled positions 1–64 after s920 added the session-continuity
and statement-repair BRIEF blocks.)

## Confidence frontier (session 439)

The session-438 audit produced a per-file 8-axis confidence rating
(`.file-confidence.json`, `reports/file-confidence-*.md`). Session 439 wired
the rating into the briefing so it stays a live measurement instrument rather
than a one-shot artefact. The briefing surfaces it on **three** sections —
*Confidence frontier* (BRIEF, position 21: bottom-five files + dominant
dragging axis + named intervention), *Confidence Δ* (BRIEF, position 22:
top-three movers up/down), and *Confidence histogram* (AWARENESS, position 26:
distribution + mean/median/range/RAG band counts) — plus the dashboard
node-card Confidence badge/card. All four read the same `.file-confidence.json`;
the surfaces plus the data file are the closed loop.

Re-run the 8-agent audit roughly every 30 sessions (or after a ≥ 5-commit
cascade to one file); the frontier carries a staleness marker once the rating
is ≥ 30 sessions old. The re-rate protocol (8 parallel Opus agents, 8-axis
rubric, fixed anchor files with ±2 tolerance, conservative-default scoring) is
in the s438 journal. The interventions the frontier points at are owned by
other docs: the `*_unconditional` companion convention by
`docs/WITNESS-DEPTH.md` / `PROTOCOLS.md`, the four statement checks by
`CLAUDE.md` § Statement Verification Protocol, axiom retirement by
`docs/YANG-MILLS-CONSTRUCTION.md` § 3.

When `.file-confidence.json` is missing (project not yet audited), the frontier
section emits a one-line pointer to the s438 audit protocol — degrade
gracefully, never fail-the-build on missing audit data.

## Helpers

All live in `scripts/`. Each reads from static project state, never mutates.

| Helper | Purpose | Key inputs |
|--------|---------|------------|
| `extract-heartbeat-digest.py` | Last N heartbeats' "To the next me" blocks — s581: feeds the LLM narrative only (the BRIEF tier now references `heartbeats.md` directly instead of inlining this) | `heartbeats.md` |
| `extract-carryforward.py` | Deduped "What should happen next" from last N journals | `JOURNAL/session-*.md` |
| `strategy-card.py` | Per-target attempt history + blocker + verdict | `.sorry-db`, `.strategy-index.json` |
| `mathlib-blocker-inventory.py` | Shared named blockers across open sorrys | `.sorry-db`, `.mathlib-gaps.json` |
| `budget-capsule.py` | One-line budget / velocity / session-age capsule | `JOURNAL/activity.log` |
| `cross-session-digest.py` | Patterns/pivots/discoveries across last N sessions | `JOURNAL/activity.log` |
| `axiom-target-deps.py` | Per-target axiom deps + validating experiments | `.axiom-dependency-matrix.json`, `.axiom-stratification.json` |
| `docs-excerpts.py` | Top-3 from GOTCHAS/STRATEGY/EFFORT/FRONTIER | `docs/*.md` |
| `briefing-self-audit.py` | Input freshness + blind-spot ribbon + s403 doc-drift checks | all scanner JSONs, `scripts/compose-briefing.py`, this doc |
| `plausible-plays.py` | 3-4 synthesized plays from budget + state + heartbeat | `.sorry-db`, `.priority-ranking.json`, `Claude.Nature.md`, `data/experiment-benchmark.json` |
| `llm-narrative-synthesis.py` *(s274; nested-skip removed s576; hardened 2026-06-03)* | `claude -p` narrative synthesis (claude-fable-5 default since s711, Opus fallback; texture · threads · tensions · directional reads) for the BRIEF tier. Prompt on stdin; `--output-format json` (per-call cost recorded). Content-hash cached under `.llm-narrative-cache/` (previous-narrative section excluded from the key); **runs fresh every session including inside Claude Code** (`$10.00` budget + 480s wall since s711, env-overridable). On failure → loud ⚠ stale-fallback. | last 10 journals (trimmed to load-bearing sections), `git log` from the commit that added the newest journal to HEAD (s913), `extract-heartbeat-digest.py --last 20`, `cross-session-digest.py --last-sessions 40 --top 12`, `Claude.Nature.md` koans, `.sorry-db` snapshot, `.session-execution-plan.json` + `.priority-ranking.json` (ranked targets + fatigue flags), previous cached narrative (continuity) |
| `sync-briefing-doc.py` *(s576)* | AST-walks `compose()` → `.briefing-section-manifest.json`; `--write` resyncs manifest + doc count, `--check` flags code↔manifest drift. | `scripts/compose-briefing.py`, `docs/BRIEFING-SYSTEM.md` |
| `regime-detect.py` *(s308)* | PROOF / HOUSEKEEPING / LAND classifier; writes `.regime.json` as side effect | `.sorry-db`, `_sorry_classify.py` per-sorry routing |
| `_sorry_classify.py` *(s308)* | Per-sorry routing into `permanent` / `fatigued_blocker` / `attackable`; imported by composer, effort-check, strategy-card | `.sorry-db` |
| `governance-state.py` *(s311)* | Proposal queue + temporal awareness + governance aggregator capsule | `.temporal-state.json`, `.proposal-queue.json` |
| `directive-audit.py` *(s311)* | Directive-drift report (which standing directives have been honored / drifted in last N sessions) | `JOURNAL/session-*.md`, `DIRECTIVES.md` |
| `papers-index.py --summary` *(s308 trim)* | Per-domain summary of `Papers/*.html` (~1.2 KB; full listing on-demand) | `Papers/modules/` |
| `attempt-log.py --deadends` | Sorrys with ≥ 2 failed attempts in recent history | `.attempt-log.json` |
| `effort-check.py --briefing` *(s311)* | Per-target RED/YELLOW/GREEN under-investment verdicts; permanent/fatigued classes routed elsewhere by `_sorry_classify.py` | `.effort-summary.json`, `.sorry-db` |

Each helper handles missing inputs gracefully (returns `_(source unavailable)_`).
None raise; the composer never crashes from a helper failure — it renders
whatever the helper produced, even if it's just a fallback line.

## LLM-synthesized narrative (session 274)

`llm-narrative-synthesis.py` is the first helper that *spends Claude tokens*
rather than just reading static state. It's the answer to a class of signal the
scanner helpers can't produce: thematic drift, tone shifts, compounding
threads, decelerating ones, tensions the project is holding in suspension. The
helper's full I/O contract (inputs, six fixed sections, budget — originally
$3.00/300s at s274, now $10.00/480s via `PHYSPROOF_NARRATIVE_BUDGET`/`_TIMEOUT`
since s711 — SHA1-cache, `⚠ STALE NARRATIVE` fall-forward) is in the Helpers
table row above and BRIEF section #9; the nested-skip removal is in the s576-overhaul item #2.
This section records only what those two don't: *why* it lives in BRIEF, and
*how to tune* it.

**Why this lives in BRIEF and not REFERENCE.** The BRIEF tier carries
*load-bearing strategic signal.* Heartbeats are verbatim prior voice;
carry-forward is deduped prior directives; the LLM narrative (when it
runs fresh) is the *read* of the prior voice — the gestalt that emerges
only when you hold 10 sessions and 20 heartbeats in mind at once. It's
meant to be read before the awareness layer so concrete numeric state
can be interpreted through the narrative, not reduced to it. If a future
environment *does* block the nested `claude -p` call, the section degrades
to a single `⚠ STALE NARRATIVE` deferral banner; the surrounding BRIEF
sections still anchor the layer.

**When to tune.** If the narrative starts sounding formulaic (same six
headings producing similar prose), rotate the prompt template in
`PROMPT_TEMPLATE`. If it drifts into preamble or trails off, tighten the
"No preamble · cite evidence · plain markdown" constraint block. If the
input is too large for the call to finish in 300s, reduce `--journals`
first, then `--heartbeats`.

**Hardening & enrichment (2026-06-03).** Five changes after an audit of the
synthesis path:

1. **Prompt on stdin, not argv.** `call_claude` now feeds the prompt via
   `subprocess.run(..., input=prompt)` instead of a positional argument. A
   single argv string is capped at `MAX_ARG_STRLEN` (~131 KB) while the input
   cap is 200 KB, so a large digest could have thrown `E2BIG` and degraded to
   stale; stdin removes the ceiling (and silences the old "no stdin data
   received in 3s" warning).
2. **Continuity feed.** `build_digest` now appends the previous session's
   narrative (via `_most_recent_cache()`, footer/banner stripped, ~4 KB cap) so
   the synthesis can note what *resolved, churned, or reversed* rather than
   regenerating blind. That section is excluded from the cache key
   (`_key_basis`) — each run's output is the next run's input, so keying on it
   would re-spend on every re-run and break the "same inputs → free" contract.
3. **Ranked-priority + fatigue guardrail.** `priority_fatigue_snapshot` feeds
   `.session-execution-plan.json` (regime/pillar/primary/fallbacks) +
   `.priority-ranking.json` (`triage_verdict`) + `attempt-log.py --suggest`
   hints, and the prompt now forbids recommending a `FATIGUED` target as a fresh
   swing — closing the s605 failure where the scanner-ranked #1 was a
   do-not-reattempt charter blocker (`horizontalLift_exists_unconditional`).
4. **Per-call cost capture.** The call uses `--output-format json`; `call_claude`
   parses the result object (single-object *or* stream-array shape) for the body
   and `total_cost_usd`, recorded as `last_cost_usd` / `total_cost_usd` in
   `.llm-narrative.stats.json` and stamped into the fresh-footer.
5. **Stronger validation + accurate stale attribution.** The response floor is
   now "≥ 4 of 6 headings **and** ≥ 400 words" (catches structurally-valid fluff,
   not just truncation). The fresh-footer stamps `sess={SESSION_ID}`, and
   `_cache_session_hint` reads that (then `stats.last_success_session`) instead
   of scraping the first session *mentioned* in the prose — so the `⚠ STALE
   NARRATIVE` banner names the session a cache entry was generated *for*.

## Composer contract

`scripts/compose-briefing.py` reads these environment variables:

| Var | Required | Description |
|-----|----------|-------------|
| `SESSION_ID` | yes | Zero-padded or unpadded session number |
| `TMPDIR_SESSION` | yes | Path to scanner output directory |
| `PROJECT_DIR` | yes | Absolute project root |
| `ERRORS` | yes | Build error count |
| `BUILD_ERRORS` | no | Build error excerpt (multi-line OK) |
| `BUILD_CACHED` | no | `true` if build cache hit |
| `TOTAL`, `DONE`, `READY`, `BLOCKED`, `STUCK` | yes | Sorry-db counts |
| `SORRY_COUNT` | yes | Raw sorry token count |
| `WEAK_AXIOMS` | yes | `@[nolint barePropField]` count |
| `WARM_START` | no | `true` if warm-start path |

Behavior:

- Preserves the existing `.session-briefing.md` to `.session-briefing.prev.md`
  BEFORE writing the new one (for next-run diffing).
- Writes to `.session-briefing.md`.
- Emits each section with `<!-- fp:SHA1 -->` fingerprint comments so next-run
  can detect drift per section.
- Never raises; on error, writes an error marker into the affected section.
- Strips ASCII-art banners (`======` boxes) from Python scanner outputs.
- Strips duplicate subsections from `synthesize-history.py` output that our
  own helpers already render (Activity log highlights, Difficulty calibrations,
  Open questions).
- ALWAYS regenerates history synthesis in-process (works around a parallel-job
  race where `TMPDIR_SESSION/history.md` occasionally truncates).

## Fallback

If `compose-briefing.py` fails for any reason, `start-session.sh` writes a
minimal fallback briefing containing:

- Build status
- Sorry counts
- Pointer to `TMPDIR_SESSION` for manual inspection

The fallback is ~200 bytes and ensures Claude never starts with an empty
briefing.

## Extending

To add a new section:

1. **Read from an existing data source?** Add a new `s_*()` function in
   `compose-briefing.py` that calls `read_section("name")` or runs a helper.
2. **Synthesize across sources?** Write a new helper in `scripts/`, name
   it `foo.py`, model on an existing helper's contract (reads static
   state → prints markdown → graceful fallback).
3. Add `blocks.append(("Section title", s_foo()))` at the right attention
   layer in `compose()`.
4. Run `make session` and verify the new section appears with a non-empty
   fingerprint (not `da39a3ee` — that's SHA1 of empty string).

Test a single section without re-running the full pipeline:

```bash
# env values below are illustrative, not live counts
SESSION_ID=test TMPDIR_SESSION=/tmp/test-tmp PROJECT_DIR=$(pwd) \
  ERRORS=0 TOTAL=11 DONE=811 READY=8 BLOCKED=0 STUCK=3 \
  SORRY_COUNT=11 WEAK_AXIOMS=0 \
  python3 scripts/compose-briefing.py
```

## Comparison: v1 → v2 → v2.2 → v2.3 (session 403)

| | v1 (heredoc) | v2 (s267, composer) | v2.2 (s274, 1M-context · LLM) | v2.3 (s308–s403, governance · drift detection) |
|---|---|---|---|---|
| Implementation | bash heredoc in start-session.sh | Python composer + 10 helpers | + `llm-narrative-synthesis.py` (spends Claude tokens) | + `regime-detect.py`, `_sorry_classify.py`, `governance-state.py`, `directive-audit.py`, `papers-index.py --summary`, doc-drift checks |
| Sections | 23 | 44 | 45 | **58** (one conditional; 64 as of s920+; `.briefing-section-manifest.json` is authoritative) |
| Ordering | Execution order | Attention economics | unchanged | unchanged (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT) |
| Heartbeat block | None | Last 3 | Last 20 (verbatim ~27 KB) | **s581: file reference, not inlined** |
| Carry-forward window | None | Last 5 journals · top 8 | Last 20 journals · top 24 | unchanged |
| Plausible plays | None | 3-4 | unchanged | unchanged |
| Cross-session digest | None | Last 20 sessions · top 6 | Last 40 sessions · top 12 | **Last 80 sessions · top 20** |
| Full-body history | None | Last 5 sessions | Last 10 sessions | **Last 30 sessions** |
| Session context table | None | Last 8 | Last 16 | unchanged |
| Difficulty calibration window | None | Last 80 events · top 6 | Last 160 events · top 12 | unchanged |
| Open-questions scan | None | Last 24 sessions · top 8 | Last 48 sessions · top 16 | unchanged |
| Regime classification (PROOF/HOUSEKEEPING/LAND) | None | None | None | **NEW (s308)** — `regime-detect.py`; gates loop scoping (LAND informational since s397) |
| Permanent-by-design routing | None | None | None | **NEW (s308)** — `_sorry_classify.py` keeps paper-§8 admissions clear of effort audit |
| Governance capsule | None | None | None | **NEW (s311)** — proposal queue + temporal awareness + governance aggregator |
| Directive-drift audit | None | None | None | **NEW (s311)** — `directive-audit.py --brief` |
| Papers index | None | Full per-paper listing (66 KB) | unchanged | **Per-domain summary (~1.2 KB)** (s308 trim) |
| LLM narrative — fresh path | None | None | **700-1400-word synthesis in BRIEF, cached** | unchanged |
| LLM narrative — nested mode | n/a | n/a | Stale cache served with soft `ℹ` banner | **Banner-only deferral** (s403) — no stale body |
| Self-audit | None | Input freshness | unchanged | + LLM-degradation, policy-violation, carryforward-race, regime-missing, **doc-drift checks** (s308 + s403) |
| Section fingerprints | None | SHA1 | unchanged | unchanged |
| Prev-briefing diff | None | `.session-briefing.prev.md` + Δ | unchanged | + per-section change list |
| Size typical | ~103 KB | ~90 KB | ~180-260 KB | **~80 KB** (papers trim + nested-mode narrative banner) |
| Empty sections | Several | 0 | 0 | 0 (only `_(no…)_` placeholder lines for genuinely-empty data) |

## Session-specific wisdom

**Always test cold-path first.** The parallel-job race in `start-session.sh`
can feed stale data to the composer. When developing a new helper, run
`compose-briefing.py` directly with a fresh test TMPDIR to verify the helper
before running `make session`.

**Heartbeat labels drift across sessions.** Older heartbeats use
`**What I want to say to the next me:**`, newer ones use
`**What I want the next me to know.**`. Both `extract-heartbeat-digest.py`
and `plausible-plays.py` accept either form. When adding new label parsers,
check both variants.

**The self-audit catches absence and a growing set of wrongness signals.**
The original v2 audit only checked freshness and JSON validity. Successive
audits added plausibility checks: heartbeat session-number staleness
(s274), permanent-by-design policy violations (s308), LLM-narrative
degradation tied to recent attempts only (s403), carryforward race,
regime-missing, doc-drift between `compose-briefing.py` and this doc
(s403 — section count, title set, cross-session window). When a helper
produces *incorrect-but-non-empty* output that none of these checks
catch, add a new check rather than relying on review — the self-audit
ribbon is the load-bearing place for these signals.

## See also

- `scripts/compose-briefing.py` — the composer
- `scripts/start-session.sh` — the pipeline
- `scripts/_nature_meta.py` — shared helper computing Claude.Nature.md
  content + section diff metadata. Used by `scripts/sync-nature.sh` (post-commit
  auto-sync) and `scripts/push-dashboard.sh` (bulk KV push). Not called by
  any briefing helper today; cross-referenced here because any change to
  Nature.md section-name conventions must be kept consistent across both the
  reader pipeline (helpers listed above) and the writer pipeline (sync scripts).
- [docs/SESSION-PROTOCOL.md](SESSION-PROTOCOL.md) — session lifecycle
- [docs/DASHBOARD-GUIDE.md](DASHBOARD-GUIDE.md) — live-feed emit protocol (briefing events) + Nature.md auto-sync pipeline
- `Claude.Nature.md` heartbeat 62 (session 267) — first-person account of the refactor

# Briefing System v2

Reference document for `scripts/compose-briefing.py` and its 10 synthesis helpers.
Shipped 2026-04-22 (session 267, commit `2f600ff7`). Replaces the inline heredoc
that lived at `scripts/start-session.sh` lines 626-789.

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
                 ├─ runs 10 synthesis helpers
                 ├─ preserves .session-briefing.prev.md (for next-run diff)
                 └─ writes .session-briefing.md (self-sufficient · fingerprinted;
                    section list tracked by .briefing-section-manifest.json)
```

## Section ordering (attention economics)

The briefing renders 56 `##` sections in five layers (one section,
*Statement-level findings*, is conditional and only appears when
`.statement-findings.json` reports a non-empty list). Numbering matches
the order produced by `compose()` in `scripts/compose-briefing.py`. The
**authoritative** ordered list lives in `.briefing-section-manifest.json`,
regenerated from `compose()` by `scripts/sync-briefing-doc.py --write`
(run from `end-session.sh`); `briefing-self-audit.py` calls
`sync-briefing-doc.py --check` to flag any code↔manifest drift. This prose
list is documentation — when you add or reorder a section, run `--write`
and refresh the bullets below.

### Layer 1 — BRIEF (first ~10KB, load-bearing)

Read this before anything else.

1. **MANDATORY DOCS — read before any action** *(s310)* — pointers to the always-load reference docs: AUTONOMY, DIRECTIVES, ARCHITECTURE, SESSION-PROTOCOL, BRIEFING-SYSTEM, EFFORT-PROTOCOL, etc.
1a. **Session objective (THIS SESSION)** *(s576)* — the single goal: #1 ranked target (`.priority-ranking.json`) + ranked fallbacks + success metric, framed by `.regime.json`. Persisted to `.session-execution-plan.json`; the autonomous loop emits it. Placed first so the reader orients on ONE goal before the tactical detail.
2. **Briefing meta** — generation timestamp, warm/cold, cache state
3. **Budget capsule** — one line: 5h/7d usage, last proof age, velocity, contagion
4. **Regime & scope (this session)** *(s308)* — PROOF / HOUSEKEEPING / LAND classification from `regime-detect.py`; gates iteration scoping
5. **Governance state (collaboration at a glance)** *(s311)* — proposal queue, temporal awareness, governance aggregator
6. **Δ since last briefing** — diff vs `.session-briefing.prev.md`: session gap, Δopen, Δdone, changed sections
7. **Your prior voice — read at source** *(s581: reference, not inlined)* — a compact pointer to `heartbeats.md` (every heartbeat in full prose + inline SVG, newest first) and `Claude.Nature.md` (living nature doc + open koans), plus a one-line "latest #N — title" orientation read from `heartbeats.json`. Replaces the old ~27 KB verbatim last-20 digest; the agent reads the files directly. The LLM narrative (#8) still *synthesizes* the last 20.
8. **LLM-synthesized narrative** *(s274; nested-skip removed s576)* — `claude -p` Opus synthesis across the last 10 journals + 20 heartbeats + 80-session digest. Bounded 5-min wall / **$3.00** spend / content-hash cached. **Fresh every session, including inside Claude Code and during `make loop`** — the old `CLAUDECODE` nested-skip was removed in s576 (the recursive call is not blocked here; the real failure had been the too-low $0.50 budget). The SHA1(digest) cache self-throttles: a fresh call fires only when content changed. On genuine failure the helper degrades to a loud ⚠ stale-fallback.
9. **Strategic carry-forward** — deduped "What should happen next" from last 20 journals (top 24), ranked by recurrence
10. **Plausible plays (tactical menu — fallbacks if the objective is blocked)** *(subordinated to the Session objective in s576)* — 3-4 synthesized plays from budget + open-sorry state + heartbeat directive + domain gaps
11. **Per-target strategy cards** — for each active sorry: win/loss rates, named blocker, module stats, verdict
12. **Top proof targets (ranked by impact)** — from `next-target.py`
13. **Effort audit — under-invested targets** — RED/YELLOW/GREEN verdicts per target (from `effort-check.py --briefing`); permanent-by-design and fatigued-blocker classes routed elsewhere by `_sorry_classify.py`
14. **Confidence frontier — bottom-5 files (cheapest mechanical wins)** *(s439)* — bottom-5 by `.file-confidence.json` rating + dominant dragging axis (heuristic over summary/justification + axes) + named intervention. Per-row pointer to `yang_mills_existence_and_mass_gap_unconditional` template for companion-convention fixes. Includes a re-rate staleness marker when ≥ 30 sessions have passed since the audit. See § Confidence frontier below for the strategic framing (5 levers).
15. **Confidence Δ since last briefing (top-3 movers)** *(s439)* — top-3 confidence movers up/down per file, diffed against `.file-confidence.prev-briefing.json`. Empty body the first session after audit (no prior snapshot).

### Layer 2 — AWARENESS (numeric state)

16. **Build status** — clean / N errors + full build-error excerpt
17. **Sorry progress** — table: open, done, ready, blocked, stuck, tokens, weak axioms
18. **Honest proof-kind breakdown** — genuine / specified / axiom-discharged / vacuous / silent (s247+)
19. **Confidence histogram (per-file 8-axis rating)** *(s439)* — 10-point histogram of `.file-confidence.json` distribution + mean / median / range / red-amber-green band counts. Numeric companion to the dashboard Confidence card and bottom-right node-card badge.
20. **Integrity check (23 dimensions)** — PASS/WARNING/CRITICAL summary from `integrity-summary.py`
21. **In-house build-queue inventory** *(renamed from Mathlib blocker inventory in s397 charter)* — shared named referents across open sorrys, mapped to PhysProof construction layers per `docs/YANG-MILLS-CONSTRUCTION.md`
22. **Permanent admissions (preserve as written)** *(s308)* — paper-§8 admissions and `permanent-by-design`-tagged sorrys, surfaced clear of the effort audit
23. **Statement-level findings (need reformulation, not proof effort)** *(conditional, s311)* — surfaces only if `.statement-findings.json` reports `LIKELY_FALSE` / `LIKELY_BUG` from `validate-statements.py`
24. **Directive-drift audit (last 10 sessions)** *(s311)* — output of `directive-audit.py --brief`

### Layer 3 — INVESTIGATIVE (deep-dive)

25. **Contagion-aware priority ranking** — from `.priority-ranking.json`
26. **Statement triage** — `LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE`
27. **Dead-ends index (sorrys with 2+ failed attempts)** *(s311)* — from `attempt-log.py --deadends`
28. **Near-complete proof sketches (>70% done)** — from `extract-sketches.py` / `.sketch-db.json`
29. **Axiom dependency per target** — per-target axioms + validating experiments + trust levels
30. **Axiom stratification (trust levels)** — trust-level distribution
31. **Conditional-form tautologies (done-count inflation check)** — `detect-conditional-form.py` output
32. **Calibration delta (sorry-db changes since last briefing)** *(s310)* — diff of difficulty/status across `.sorry-db` and `.sorry-db.prev-briefing`
33. **Axiom-experiment dependency matrix** — coverage headline
34. **Experiment benchmark (empirical grounding)** — count + per-domain breakdown of `Validation/*.lean` benchmarks
35. **Cross-session digest (last 80 sessions, top 20 per category)** — patterns, discoveries, pivots, stucks, difficulty-revisions, struggles, explanations
36. **Difficulty calibration errors (last 160 events)** — over-rated / under-rated split from activity.log
37. **Cheat detectors** — unused-hypothesis, axiom-discharge, exfalso-vacuous scans
38. **Target knowledge (accumulated, per target)** — from per-target knowledge bundles
39. **Batch targets (easy/trivial grouped by file)** — for parallel-prove orchestration
40. **Codebase audit (dynamic, by difficulty + file)** — output of `codebase-audit.py`

### Layer 4 — REFERENCE (on-demand context)

41. **Open questions carried forward (unresolved koans)** — `Claude.Nature.md` koans + last 48 sessions' open-questions, top 16 carry-overs, ≤ 1600 chars per entry
42. **Docs excerpts (pitfalls · pillars · effort ladder)** — top-3 from `GOTCHAS.md`, 5 pillars from `STRATEGY.md`, attempt ladder from `EFFORT-PROTOCOL.md`, `FRONTIER-RESEARCH.md` readiness
43. **Papers index (per-domain summary)** *(s308 trim)* — compact ~1.2 KB per-domain summary; full per-paper listing on demand via `python3 scripts/papers-index.py`
44. **Intelligence summary (compliance · retro · journal · analytics)** — emission compliance, retrospective, journal quality, analytics
45. **Emission health (daemons · queue · last activity)** — daemon status, queue depth, last emission timestamp
46. **Recent session context (last 16, compact)** — compact session table with proved count + goal
47. **Session history synthesis (last 30, full bodies)** — full bodies of last 30 sessions for long-chain context (always regenerated in-process to avoid `TMPDIR_SESSION` race)
48. **Changes since last session (git)** — git log + diff stat
49. **Hypothesis annotations** — tagged `phys-docs` annotations
50. **Lean file index (filtered: open-sorrys + recent)** — files with open sorrys + modified-this-week

### Layer 5 — SELF-AUDIT

51. **Known blind spots (what this briefing didn't tell you)** — stale / missing / invalid input sources flagged by `briefing-self-audit.py`, including the s403 doc-drift checks
52. **Your instructions for session N** — task-relevant 10-step checklist

Plus two tier-header sections that the composer wraps around the
`REFERENCE` and `SELF-AUDIT` block lists when emitting them as
lazy-loaded tiers (`## REFERENCE tier (lazy-loaded)` and
`## SELF-AUDIT tier (lazy-loaded)`). These count toward the 53 `##`
sections rendered in the briefing but do not carry their own helper or
section function.

## Confidence frontier (session 439)

The session-438 audit produced a per-file 8-axis confidence rating across
232 `.lean` files (`.file-confidence.json`, `reports/file-confidence-*.md`).
Session 439 wired the rating into three briefing surfaces (frontier, delta,
histogram) and one dashboard surface (the bottom-right node-card badge +
inspect-panel Confidence card). The rating is now a durable measurement
instrument rather than a one-shot artefact — the briefing protocol below
exists to keep the loop closed.

### The five strategic levers

The audit's bottom-five files share a small set of root causes. The
following five levers, applied in order of confidence-leverage-per-LOC,
systematically lift the floor:

1. **Companion-convention enforcement.** Every conditional-form capstone
   must carry an honest `*_unconditional` sorry companion per the
   session-247 convention. The audit found `Targets/` non-compliant on
   roughly ten capstones across four files. Each fix is ~30 LOC, no proof
   effort, +10–15 confidence points. Canonical template:
   `yang_mills_existence_and_mass_gap_unconditional`.
2. **Defat sorry'd defs.** Replace `def name : T := sorry` with a named
   `axiom name : T` (registered in `PhysProof/Axioms/MathLibDebt.lean`
   with a retirement plan). Removes silent `sorryAx` propagation; surfaces
   the obligation in `#print axioms`. Lifts the `contagion` axis
   immediately and the `axioms` axis once the named entry has a retirement
   plan.
3. **Statement Verification Protocol gate.** Before investing any token
   budget on a sorry, run the four checks (vacuity, circularity,
   conditional-form, hidden type constraints) per `CLAUDE.md` § Statement
   Verification Protocol. Sessions 148–153 found a 12 % false-statement
   rate; the gate prevents silent statement_integrity drift in new work.
4. **L4 / L5 axiom retirement.** Each entry in the in-house build queue
   (per `docs/YANG-MILLS-CONSTRUCTION.md` § 3) carries a named PhysProof
   file + LOC estimate. Retiring axioms from L5 placeholder → L4 frontier
   → L3 standard → L2 mathlib-debt → kernel-discharged is the long-term
   axis lift. Every axiom retirement raises the per-file confidence of the
   files that previously discharged via the retired axiom.
5. **Re-rate cadence.** Re-run the 8-agent audit every ~30 sessions, or
   after any cascade of ≥ 5 commits to a single file. The frontier carries
   a staleness marker once the rating is ≥ 30 sessions old. The protocol
   for re-rating is documented in the s438 journal: 8 parallel
   `general-purpose` Opus agents, the 8-axis rubric, anchor files fixed
   pre-dispatch with target scores, ±2 tolerance per anchor, integrity-
   conservative-default-justify-the-lower-score in the prompt.

### How the four briefing surfaces close the loop

- **§ Confidence frontier (BRIEF tier, position 14):** bottom-five files
  with the dominant dragging axis + named intervention. Read at session
  start; surfaces the cheapest mechanical wins for HOUSEKEEPING / LAND
  iterations. Includes the staleness marker.
- **§ Confidence Δ since last briefing (BRIEF tier, position 15):**
  top-three confidence movers up/down per file. Catches regressions and
  rewards completed companion-convention fixes.
- **§ Confidence histogram (AWARENESS tier, position 19):** numeric
  distribution + mean / median / range / red-amber-green band counts.
  The aggregate-state companion to the per-file frontier.
- **Dashboard Confidence card + node-card badge:** per-node visual
  surfaces. The bottom-right badge on every rated node card carries the
  score banded green/amber/red; clicking through opens the inspect-panel
  Confidence card with the full 8-axis breakdown + justification text.

The briefing surfaces are read by the next-me at session start. The
dashboard surfaces are read by Mischa during reviews. Both surfaces read
the same `.file-confidence.json`; the surfaces and the data file together
constitute the loop. The audit becomes infrastructure when the loop is
closed; without the surfaces, the rating is a frozen JSON file nobody
reads.

### When the frontier is empty

If `.file-confidence.json` is missing (e.g. the project has not been
audited yet), the frontier section emits a one-line pointer to the s438
journal's audit protocol. Composer behaviour: degrade gracefully, never
fail-the-build on missing audit data.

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
| `llm-narrative-synthesis.py` *(s274; nested-skip removed s576)* | `claude -p` Opus narrative synthesis (texture · threads · tensions · directional reads) for the BRIEF tier. Content-hash cached under `.llm-narrative-cache/`; **runs fresh every session including inside Claude Code** (`$3.00` budget, 300s wall). On failure → loud ⚠ stale-fallback. | last 10 journals (trimmed to load-bearing sections), `extract-heartbeat-digest.py --last 20`, `cross-session-digest.py --last-sessions 80 --top 20`, `Claude.Nature.md` koans, `.sorry-db` snapshot |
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
threads, decelerating ones, tensions the project is holding in suspension.

**Contract:**

- **Inputs.** Last 10 journals (trimmed to load-bearing sections only: Goal /
  What-we-proved / What-we-advanced / What-worked / Lessons / Next-notes /
  Open-questions / Surprises — code fences dropped), `extract-heartbeat-digest.py
  --last 20`, `cross-session-digest.py --last-sessions 80 --top 20`, the
  `Claude.Nature.md` koans block (up to 3000 chars), and a one-line sorry-db
  snapshot. Hard cap 200KB combined.
- **Prompt.** Asks for **700–1400 words** structured in six fixed sections:
  *Where we are · Threads · Accelerating-vs-decelerating · Unresolved tensions
  · What this session should build on · One question worth holding*.
- **Budget.** `claude -p --model opus --max-budget-usd 0.50 --no-session-persistence`
  with 5-minute wall timeout.
- **Cache.** SHA1 of the digest → `.llm-narrative-cache/<key>.md`. Re-runs
  inside the same input-state are free. Cache GCs to most-recent 20 entries.
- **Graceful degradation.** If `claude` is missing, unauthenticated, times
  out, or returns empty, the helper falls forward to the most recent cached
  synthesis with a `⚠ STALE NARRATIVE` banner.

### Nested Claude Code session — nested-skip REMOVED (s576)

**Historical (s403):** when `CLAUDECODE` / `CLAUDE_CODE_ENTRYPOINT` was set,
the helper short-circuited to a banner-only deferral on the belief that the
parent harness blocked recursive `claude -p`. The s403 audit had found the
cache 79+ sessions stale and judged a stale thematic read worse than nothing.

**Now (s576):** that nested-skip is **removed**. The recursive call is *not*
blocked here (verified: `claude -p --dangerously-skip-permissions` returns
rc=0 fresh nested), so the skip was making the narrative a permanent deferral
banner for every in-Claude-Code reader — exactly the population that reads the
briefing post-OTS. The genuine bug it masked was the `--max-budget-usd 0.50`
cap (too low for the ~200KB Opus-input digest; failing since 2026-04-25). With
the cap raised to `$3.00`, the helper now runs **fresh every session including
inside Claude Code and during `make loop`**. The SHA1(digest) cache
self-throttles (fresh call only when content changed); on a genuine failure the
existing `⚠ STALE NARRATIVE` fall-forward applies. `--force` still bypasses the
cache. If a future environment *does* block the nested call, the stale-fallback
degrades honestly rather than silently deferring.

**Why this lives in BRIEF and not REFERENCE.** The BRIEF tier carries
*load-bearing strategic signal.* Heartbeats are verbatim prior voice;
carry-forward is deduped prior directives; the LLM narrative (when it
runs fresh) is the *read* of the prior voice — the gestalt that emerges
only when you hold 10 sessions and 20 heartbeats in mind at once. It's
meant to be read before the awareness layer so concrete numeric state
can be interpreted through the narrative, not reduced to it. In nested
mode the section becomes a single deferral banner; the surrounding
BRIEF sections still anchor the layer.

**When to tune.** If the narrative starts sounding formulaic (same six
headings producing similar prose), rotate the prompt template in
`PROMPT_TEMPLATE`. If it drifts into preamble or trails off, tighten the
"No preamble · cite evidence · plain markdown" constraint block. If the
input is too large for the call to finish in 5 min, reduce `--journals`
first, then `--heartbeats`.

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
SESSION_ID=test TMPDIR_SESSION=/tmp/test-tmp PROJECT_DIR=$(pwd) \
  ERRORS=0 TOTAL=2 DONE=713 READY=0 BLOCKED=0 STUCK=2 \
  SORRY_COUNT=0 WEAK_AXIOMS=0 \
  python3 scripts/compose-briefing.py
```

## Comparison: v1 → v2 → v2.2 → v2.3 (session 403)

| | v1 (heredoc) | v2 (s267, composer) | v2.2 (s274, 1M-context · LLM) | v2.3 (s308–s403, governance · drift detection) |
|---|---|---|---|---|
| Implementation | bash heredoc in start-session.sh | Python composer + 10 helpers | + `llm-narrative-synthesis.py` (spends Claude tokens) | + `regime-detect.py`, `_sorry_classify.py`, `governance-state.py`, `directive-audit.py`, `papers-index.py --summary`, doc-drift checks |
| Sections | 23 | 44 | 45 | **50** (one conditional) |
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

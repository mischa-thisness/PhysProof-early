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
                 └─ writes .session-briefing.md (44 sections, fingerprinted)
```

## Section ordering (attention economics)

The briefing renders 45 `##` sections in five layers:

### Layer 1 — BRIEF (first 10KB, load-bearing)

Read this before anything else.

1. **Header + creative banner** — distinctive v2 signature, session ID
2. **Briefing meta** — generation timestamp, warm/cold, cache state
3. **Budget capsule** — one line: 5h/7d usage, last proof age, velocity, contagion
4. **Δ since last briefing** — diff vs `.session-briefing.prev.md`: session gap, Δopen, Δdone, changed sections
5. **Heartbeat digest** — last 20 heartbeats' "To the next me" + "Open wondering" + "Orientation" (verbatim). *Expanded from 3 → 6 → 20 across sessions 267–274 as briefing became 1M-context-aware; session 274 also doubles it and introduces the LLM synthesis below.*
6. **LLM-synthesized narrative** *(session 274, new)* — `claude -p` synthesis across the last 10 journals + 20 heartbeats + 40-session event digest. Produces a thematic read (where-we-are · threads · accelerating-vs-decelerating · tensions · what-to-build-on · single koan). Bounded 5-min wall / $0.50 spend / content-hash cached. See `scripts/llm-narrative-synthesis.py`.
7. **Strategic carry-forward** — deduped "What should happen next" from last 20 journals (top 24), ranked by recurrence. *Doubled from 5/8 → 10/16 → 20/24.*
8. **Today's plausible plays** — 3-4 synthesized plays from budget + open-sorry state + heartbeat directive + domain gaps
9. **Per-target strategy cards** — for each active sorry: win/loss rates, named blocker, module stats, verdict
10. **Top proof targets (ranked by impact)** — from `next-target.py`
11. **Effort audit** — RED/YELLOW/GREEN verdicts per target (from `effort-check.py --briefing`)

### Layer 2 — AWARENESS (numeric state)

11. **Build status** — clean / N errors + full build-error excerpt
12. **Sorry progress** — table: open, done, ready, blocked, stuck, tokens, weak axioms
13. **Honest proof-kind breakdown** — genuine / specified / axiom-discharged / vacuous / silent (session 247+)
14. **Integrity check (23 dimensions)** — PASS/WARNING/CRITICAL summary from `integrity-summary.py`
15. **Mathlib blocker inventory** — shared named referents (e.g. `CompleteSpace (E ⊗[𝕜] F)`) across open sorrys

### Layer 3 — INVESTIGATIVE (deep-dive)

17. **Contagion-aware priority ranking** — from `.priority-ranking.json`
18. **Statement triage** — `LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE`
19. **Near-complete proof sketches** (>70% done)
20. **Axiom dependency per target** — per-target axioms + validating experiments + trust levels
21. **Axiom stratification** — trust-level distribution
22. **Conditional-form tautologies** — done-count inflation check
23. **Axiom-experiment dependency matrix** — coverage headline
24. **Experiment benchmark** — empirical grounding stats
25. **Cross-session digest** (last 40 sessions, top 12 per category) — patterns, discoveries, pivots, stucks, difficulty-revisions, struggles, explanations. *Doubled from 20/6 → 40/12 in session 274.*
26. **Difficulty calibration errors** — over-rated / under-rated split from activity.log, last 160 events (doubled from 80 in session 274)
27. **Cheat detectors** — unused-hypothesis, axiom-discharge, exfalso-vacuous scans
28. **Target knowledge** — accumulated per-target learning
29. **Batch targets** — easy/trivial sorrys grouped by file
30. **Codebase audit** (dynamic, by difficulty + file)

### Layer 4 — REFERENCE (on-demand context)

31. **Open questions carried forward** — Claude.Nature.md core koans + per-session unresolved (window doubled: 24 → 48 sessions scanned; top 8 → top 16 carry-overs; per-entry cap 800 → 1600 chars in session 274)
32. **Docs excerpts** — top-3 from `GOTCHAS.md`, 5 pillars from `STRATEGY.md`, attempt ladder from `EFFORT-PROTOCOL.md`, `FRONTIER-RESEARCH.md` readiness
33. **Intelligence summary** — emission compliance, retrospective, journal quality, analytics
34. **Emission health** — daemon status, queue depth, last emission timestamp
35. **Recent session context** — compact 16-session table with proved count + goal (doubled from 8 in session 274)
36. **Session history synthesis** — full bodies of last 10 sessions (doubled from 5 in session 274) for long-chain context
37. **Changes since last session** — git log + diff stat
38. **Hypothesis annotations** — tagged `phys-docs` annotations
39. **Lean file index** — filtered to files with open sorrys + modified-this-week

### Layer 5 — SELF-AUDIT

40. **Known blind spots** — stale/missing/invalid input sources flagged by `briefing-self-audit.py`
41. **Your instructions for session N** — task-relevant 10-step checklist

## Helpers

All live in `scripts/`. Each reads from static project state, never mutates.

| Helper | Purpose | Key inputs |
|--------|---------|------------|
| `extract-heartbeat-digest.py` | Last N heartbeats' "To the next me" blocks | `Claude.Nature.md` |
| `extract-carryforward.py` | Deduped "What should happen next" from last N journals | `JOURNAL/session-*.md` |
| `strategy-card.py` | Per-target attempt history + blocker + verdict | `.sorry-db`, `.strategy-index.json` |
| `mathlib-blocker-inventory.py` | Shared named blockers across open sorrys | `.sorry-db`, `.mathlib-gaps.json` |
| `budget-capsule.py` | One-line budget / velocity / session-age capsule | `JOURNAL/activity.log` |
| `cross-session-digest.py` | Patterns/pivots/discoveries across last N sessions | `JOURNAL/activity.log` |
| `axiom-target-deps.py` | Per-target axiom deps + validating experiments | `.axiom-dependency-matrix.json`, `.axiom-stratification.json` |
| `docs-excerpts.py` | Top-3 from GOTCHAS/STRATEGY/EFFORT/FRONTIER | `docs/*.md` |
| `briefing-self-audit.py` | Input freshness + blind-spot ribbon | all scanner JSONs |
| `plausible-plays.py` | 3-4 synthesized plays from budget + state + heartbeat | `.sorry-db`, `.priority-ranking.json`, `Claude.Nature.md`, `data/experiment-benchmark.json` |
| `llm-narrative-synthesis.py` *(session 274)* | `claude -p` one-shot narrative synthesis (texture · threads · tensions · directional reads) for the BRIEF tier. Content-hash cached under `.llm-narrative-cache/`. | last 10 journals (trimmed to load-bearing sections), `extract-heartbeat-digest.py --last 20`, `cross-session-digest.py --last-sessions 40 --top 12`, `Claude.Nature.md` koans, `.sorry-db` snapshot |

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
  --last 20`, `cross-session-digest.py --last-sessions 40 --top 12`, the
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
  out, or returns empty, the composer's `s_llm_narrative()` renders the
  fallback stub without failing the rest of the briefing.

**Why this lives in BRIEF and not REFERENCE.** The BRIEF tier carries
*load-bearing strategic signal.* Heartbeats are verbatim prior voice;
carry-forward is deduped prior directives; the LLM narrative is the *read*
of the prior voice — the gestalt that emerges only when you hold 10 sessions
and 20 heartbeats in mind at once. It's meant to be read before the awareness
layer so concrete numeric state (build status, sorry counts, priority
ranking) can be interpreted through the narrative, not reduced to it.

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

## Comparison: v1 vs v2 vs v2.2 (session 274)

| | v1 (heredoc) | v2 (267, composer) | v2.2 (274, 1M-context · LLM synthesis) |
|---|---|---|---|
| Implementation | bash heredoc in start-session.sh | Python composer + 10 helpers | + 11th helper `llm-narrative-synthesis.py` (spends Claude tokens) |
| Sections | 23 | 44 | 45 |
| Ordering | Execution order of scanners | Attention economics | unchanged (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT) |
| Heartbeat digest | None | Last 3 | Last 20 |
| Carry-forward window | None | Last 5 journals · top 8 | Last 20 journals · top 24 |
| Plausible plays | None | 3-4 | unchanged |
| Cross-session digest | None | Last 20 sessions · top 6 | Last 40 sessions · top 12 |
| Full-body history | None | Last 5 sessions | Last 10 sessions |
| Session context table | None | Last 8 | Last 16 |
| Difficulty calibration window | None | Last 80 events · top 6 | Last 160 events · top 12 |
| Open-questions scan | None | Last 24 sessions · top 8 | Last 48 sessions · top 16 |
| LLM-synthesized narrative | None | None | **NEW** — 700-1400-word thematic synthesis in BRIEF tier, content-hash cached |
| Self-audit | None | Input freshness | unchanged |
| Section fingerprints | None | SHA1 | unchanged |
| Prev-briefing diff | None | `.session-briefing.prev.md` + Δ | unchanged |
| Size typical | ~103KB | ~90KB | ~180-260KB (wider windows + LLM section) |
| Empty sections | Several | 0 | 0 |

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

**The self-audit catches absence, not wrongness.** If a helper produces
incorrect-but-non-empty output, the self-audit won't flag it. Future work:
plausibility checks per section (e.g., "does the heartbeat digest contain
a session number within 5 of the latest journal?").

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

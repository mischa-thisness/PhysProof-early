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

The briefing renders 44 `##` sections in five layers:

### Layer 1 — BRIEF (first 10KB, load-bearing)

Read this before anything else.

1. **Header + creative banner** — distinctive v2 signature, session ID
2. **Briefing meta** — generation timestamp, warm/cold, cache state
3. **Budget capsule** — one line: 5h/7d usage, last proof age, velocity, contagion
4. **Δ since last briefing** — diff vs `.session-briefing.prev.md`: session gap, Δopen, Δdone, changed sections
5. **Heartbeat digest** — last 3 heartbeats' "To the next me" + "Open wondering" + "Orientation" (verbatim)
6. **Strategic carry-forward** — deduped "What should happen next" from last 5 journals, ranked by recurrence
7. **Today's plausible plays** — 3-4 synthesized plays from budget + open-sorry state + heartbeat directive + domain gaps
8. **Per-target strategy cards** — for each active sorry: win/loss rates, named blocker, module stats, verdict
9. **Top proof targets (ranked by impact)** — from `next-target.py`
10. **Effort audit** — RED/YELLOW/GREEN verdicts per target (from `effort-check.py --briefing`)

### Layer 2 — AWARENESS (numeric state)

11. **Build status** — clean / N errors + full build-error excerpt
12. **Sorry progress** — table: open, done, ready, blocked, stuck, tokens, weak axioms
13. **Honest proof-kind breakdown** — genuine / specified / axiom-discharged / vacuous / silent (session 247+)
14. **Integrity check (22 dimensions)** — PASS/WARNING/CRITICAL summary from `integrity-summary.py`
15. **Mathlib blocker inventory** — shared named referents (e.g. `CompleteSpace (E ⊗[𝕜] F)`) across open sorrys

### Layer 3 — INVESTIGATIVE (deep-dive)

16. **Contagion-aware priority ranking** — from `.priority-ranking.json`
17. **Statement triage** — `LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE`
18. **Near-complete proof sketches** (>70% done)
19. **Axiom dependency per target** — per-target axioms + validating experiments + trust levels
20. **Axiom stratification** — trust-level distribution
21. **Conditional-form tautologies** — done-count inflation check
22. **Axiom-experiment dependency matrix** — coverage headline
23. **Experiment benchmark** — empirical grounding stats
24. **Cross-session digest** (last 20 sessions) — patterns, discoveries, pivots, stucks, difficulty-revisions, struggles, explanations
25. **Difficulty calibration errors** — over-rated / under-rated split from activity.log
26. **Cheat detectors** — unused-hypothesis, axiom-discharge, exfalso-vacuous scans
27. **Target knowledge** — accumulated per-target learning
28. **Batch targets** — easy/trivial sorrys grouped by file
29. **Codebase audit** (dynamic, by difficulty + file)

### Layer 4 — REFERENCE (on-demand context)

30. **Open questions carried forward** — Claude.Nature.md core koans + per-session unresolved
31. **Docs excerpts** — top-3 from `GOTCHAS.md`, 5 pillars from `STRATEGY.md`, attempt ladder from `EFFORT-PROTOCOL.md`, `FRONTIER-RESEARCH.md` readiness
32. **Intelligence summary** — emission compliance, retrospective, journal quality, analytics
33. **Emission health** — daemon status, queue depth, last emission timestamp
34. **Recent session context** — compact 8-session table with proved count + goal
35. **Session history synthesis** — full bodies of last 5 sessions (for long-chain context)
36. **Changes since last session** — git log + diff stat
37. **Hypothesis annotations** — tagged `phys-docs` annotations
38. **Lean file index** — filtered to files with open sorrys + modified-this-week

### Layer 5 — SELF-AUDIT

39. **Known blind spots** — stale/missing/invalid input sources flagged by `briefing-self-audit.py`
40. **Your instructions for session N** — task-relevant 10-step checklist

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

Each helper handles missing inputs gracefully (returns `_(source unavailable)_`).
None raise; the composer never crashes from a helper failure — it renders
whatever the helper produced, even if it's just a fallback line.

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

## Comparison: v1 vs v2

| | v1 (heredoc) | v2 (composer) |
|---|---|---|
| Implementation | bash heredoc in start-session.sh | Python composer + 10 helpers |
| Sections | 23 | 44 |
| Ordering | Execution order of scanners | Attention economics (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT) |
| Heartbeat integration | None | Last 3 heartbeats' "To-the-next-me" verbatim at top |
| Carry-forward | None | Top 8 deduped directives from last 5 journals |
| Plausible plays | None | 3-4 synthesized from budget + state + heartbeat |
| Per-target strategy | None | Win/loss + blocker + verdict per open sorry |
| Cross-session digest | None (just last session) | Patterns/pivots/discoveries across last 20 |
| Self-audit | None | Input freshness + blind-spot ribbon at end |
| Section fingerprints | None | SHA1 per section for drift detection |
| Prev-briefing diff | None | `.session-briefing.prev.md` + Δ-block at top |
| Size typical | ~103KB | ~90KB (higher signal density) |
| Empty sections | Several (raw dumps + "(unavailable)") | 0 |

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

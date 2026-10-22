# Workflow Map

One page. What `make session` / `make end` / `make loop-*` / `make superend`
actually run, what each phase produces, where outputs land, and which
gates can stop the pipeline. Written to replace the
"rebuild-this-mental-model-from-800-lines-of-CLAUDE.md" tax.

For the deep reference, read `docs/SESSION-PROTOCOL.md`. This doc is the
overview; the protocol doc is the fine print.

---

## Lifecycle at a glance

```
     ┌──────────────────┐
     │  make session    │   cold start, full briefing
     │  (start-session) │   OR
     │                  │   make loop-start (same, writes protocol doc)
     └────────┬─────────┘
              │
              ▼
     ┌──────────────────┐
     │   PROOF WORK     │   Claude's real work happens here
     │   (interactive)  │   journals, emits, commits
     └────────┬─────────┘
              │
              ▼
     ┌──────────────────┐      ┌──────────────────┐
     │    make end      │  OR  │  session-loop.sh │  OR  make superend
     │  (end-session)   │      │     resume       │      (full deploy + verify)
     │                  │      │  (warm end→start)│
     └────────┬─────────┘      └────────┬─────────┘
              │                         │
              │                         │ regime gate (s397 charter):
              │                         │   LAND → informational, redirect to
              │                         │   make build-queue; next iteration.
              │                         │   Stops ONLY on regime_error /
              │                         │   SVG smoke gate / rate-limit /
              ▼                         ▼   failed lifecycle step / loop-end.
          commit + push           commit + push, back to PROOF WORK
```

---

## `make session` — what it actually runs

Driver: `scripts/start-session.sh`. Roughly 780 lines. Wall-clock
≈ 60–120 s cold; ≈ 20–40 s warm.

```
Step 0a  Freshness watchdog (REPAIR=1 by default; ~1 s)
Step 0c  Governance opening (session 311; parallel, ~5 s)
         temporal-check.sh · proposal-queue · heartbeat-signals
         → governance-state.py (after temporal)
         → .temporal-state.json consumed by compose-briefing
Step 1   Lake build via scripts/lake-build.sh (flock-protected)
         → .build-clean-stamp · .last-build-output
Step 2   Sorry scan → .sorry-db
Step 3   Stats extraction

PARALLEL fan-out (Steps 4–8)
  Wave 1 (read-only, ~17 parallel)
    audit-scan · vacuous · contagion · deps · sig-drift · sorry-docs
    csimp · imports · noncomputable · struct-fields · tautologies
    instance-sorrys · vacuous-axioms · citation-lint · dashboard-yaml-lint
    proof-chain-lint · glossary-semantic · doc-freshness · nolint-audit
  Wave 2 (build-dependent, 4 parallel, after build clean)
    axioms · axiom-trace · envcheck · proof-metrics
  Wave 3 (heavy, started early, joined late)
    lint (compiles Linter.lean)

  Data gathering (runs alongside integrity waves)
    next-target · target-knowledge · reclassify-unblocked
    triage-statements · extract-sketches · contagion-priority
    axiom-stratification · conditional-form · axiom-dependency-matrix
    benchmark · unused-hypothesis · axiom-discharge · exfalso
    proof-kind classifier · git context · hypothesis fetch
    history synthesis · regime-detect

Step 9   Lean file index (compact)
Step 10  Compose briefing  ← SINGLE POINT OF FAILURE (python)
         → .session-briefing.md
         Fallback: .session-briefing.prev.md + STALE banner
                   (C3 planned; today: minimal 8-line shell)

Post-briefing
  Dashboard sync (background; SKIP_BUILD=1 SKIP_BRIDGE=1)
  Start daemons: emit-sysmetrics.py · push-inverter.sh
  Emit stats + recap
```

Outputs:
- `.session-briefing.md` — the one Claude reads first
- `.session-briefing.prev.md` — the previous session's (for diff)
- `.session-number` · `.session-loop-state.json`
- `.regime.json` — PROOF / HOUSEKEEPING / LAND verdict
- `.proof-kind-summary.json` · `.axiom-stratification.json`
- Fresh entries in `JOURNAL/activity.log`

Gates:
- **Phantom-session guard** (start-session.sh:47–65). If the previous
  journal is a fresh auto-stub with no new `proved` events, reuses the
  session number. Prevents the 237/245-style counter inflation.
- **Warm-start caching**. If no `.lean` changes since last clean build,
  skip the build step.

---

## `make end` — what it actually runs

Driver: `scripts/end-session.sh`. Roughly 1022 lines. Wall-clock
≈ 40–90 s cold; ≈ 15–30 s warm.

```
Phase A  Scan + integrity (11 parallel, may be warm-skipped)
         Sorry scan (always) · reference scan (always) · vacuous
         sig-drift · contagion · struct-fields · instance-sorrys
         tautology · vacuous-axioms · nolint · journal bridge
         Then: learning loop (backfill · reclassify · strategy-index)
         Then: intelligence tools (triage · sketches · priority)
         Then: honesty audit (3 parallel detectors + classifier)
         Then: auto-calibrate + auto-emit thinking + analytics
         Then: Truth audit (session 311; parallel)
           validate-statements · mathlib-gaps
           check-glossary-semantic · check-doc-freshness
           → `stuck` event on LIKELY_BUG
         Then: Integrity gate (halts on CRITICAL regressions)
         Then: Effort Protocol gate
         Then: Governance closing (session 311; parallel)
           governance-state · directive-audit · meta-review
           → `stuck` on directive violations · `insight` on drift

Phase B  Documentation + artifacts
         Sorry regression guards · CLAUDE.md + README.md update
         Journal completeness validation (assigned SESSION_NUM journal) · sorry docs coverage
         Journal quality scoring · compliance recording

Phase C  Cleanup
         Activity log rotation (>5000 lines)
         Worktrees and branches retained for owner-reviewed cleanup (no automatic pruning)
         Journal stub generation (age >2h)

Phase D  Commit + push
         git add tracked · git commit · git push
         Phantom-stub guard can skip commit if journal is auto-stub
         and NEW_PROOFS=0

Phase E  Sync + emit (if commit OK)
         Dashboard sync (SKIP_BUILD=1 SKIP_BRIDGE=1)
         SourceHut mirror · session recap
         Universe metrics · individual proved events
         Retrospective learning
```

Gates:
- **Effort audit** (lines 472–502). Blocks commit if touched-but-unlogged
  targets detected. Override with `EFFORT_AUDIT_SKIP=1`.
- **Integrity gate** (`PHASE_FAILURES`). Core integrity regressions and
  editorial/evidence gates increment `PHASE_FAILURES` and cause `end-session.sh`
  to exit `1` after completing diagnostics; non-blocking checks report warnings.
- **Phantom-stub guard** (lines 797–822). Skips commit+push if journal
  is auto-stub + no proofs since start.

---

## `make superend` — what it actually runs

Driver: `scripts/superend-session.sh`. Like `make end` but with 9
phases and hard gates (validating the highest-numbered `JOURNAL/session-*.md` on disk). Wall-clock 3–8 minutes.

```
Phase 0  Build gate (hard gate, retries 2×)
Phase A  Full integrity (2 waves)
Phase B  Calibration + learning (with honesty audit
         + Structural audits, session 311; parallel:
           audit-scripts · audit-state-paths
           check-orphans · export-module-import-graph)
Phase C  Documentation + artifacts
Phase D  Cleanup (worktrees and branches retained for owner-reviewed cleanup)
Phase E  Commit + push (with sr.ht mirror)
Phase F  Full regeneration (narratives · diagrams · search-index)
Phase G  Deploy + verify (health-check curl, retries 2×)
Phase H  Emit (recap · proved events · metrics)
Phase I  Final checklist (pass/fail matrix)
```

Use when you want a commit to be maximally vetted before it lands. Not
part of the autonomous loop.

---

## Autonomous loop

Driver: `scripts/session-loop.sh`. Three actions:

- `bash scripts/session-loop.sh start` — cold init (like `make session`
  plus writes `.session-loop-protocol.md`).
- `bash scripts/session-loop.sh resume "<summary>"` — warm `end → start`
  for the next iteration. **Stops on** (s397 charter — see
  `docs/LAND-CRITERIA.md` § Loop-stop conditions; the old "budget ≥ 85 %"
  and "regime = LAND" stops are retired, s320/s397):
  - `regime_error` — `regime-detect.py` produced no JSON (fail-closed)
  - SVG smoke-gate failure on the latest session SVG
  - A failed end/start lifecycle step (fail-closed)
  - Genuine rate-limit (429/529) or explicit `make loop-end`
  - Regime = LAND is **informational**: the iteration redirects to
    `make build-queue` (charter §3) and the loop continues
    (stop-reason log shows `regime_land_informational`)
- `bash scripts/session-loop.sh end "<summary>"` — cold teardown (like
  `make end`, removes `.session-loop-state.json`).

Wall-clock: warm iteration ≈ 20–40 s end-to-end overhead; the 5-hour
budget is what actually bounds runs.

Stop reasons are logged to `.session-loop-stops.log` with a pipeline
event emitted. Answers "why did the loop stop?" without log diving.

---

## Where outputs land

| File / dir | Written by | Read by |
|------------|------------|---------|
| `.sorry-db` | sorry-scan.sh | briefing, triage, priority, effort |
| `.proof-kind-summary.json` | classify-proof-kind.py | briefing, dashboard |
| `.regime.json` | regime-detect.py | session-loop.sh, briefing |
| `.session-briefing.md` | compose-briefing.py | Claude (you) |
| `.session-briefing.prev.md` | compose-briefing.py | diff in next briefing |
| `.session-number` | start-session.sh | everything |
| `.session-loop-state.json` | session-loop.sh | session-loop.sh (resume) |
| `.session-loop-stops.log` | session-loop.sh log_stop_reason | audit |
| `.composer-crash.log` | start-session.sh | audit |
| `.audit-db` | audit-scan.sh | briefing |
| `.contagion-db` · `.kernel-sorry-db` | axiom-contagion.py | priority |
| `.strategy-index.json` | strategy-index.py | briefing, knowledge |
| `.emission-analytics.json` | emission-analytics.py | dashboard, `make compliance` |
| `JOURNAL/session-NNN.md` | you (hand-written; stub auto-generated) | next session briefing |
| `JOURNAL/session-NNN.svg` | you (hand-composed) | dashboard gallery |
| `JOURNAL/activity.log` | all emit.sh calls | everything |

---

## Gates summary

| Gate | Where | What it does |
|------|-------|--------------|
| Build | lake-build.sh (flock) | Serializes builds; prevents stampede |
| Freshness watchdog | start-session.sh step 0a | Auto-repairs stale indices |
| Phantom-session | start-session.sh:47 | Reuses session# on empty prior journal |
| Warm-start cache | start-session.sh:103 | Skips build if no .lean changes |
| Effort audit | end-session.sh:472 | Blocks commit on under-invested targets |
| Phantom-stub | end-session.sh:797 | Skips commit on empty auto-journal |
| Reset countdown | session-loop.sh budget | Reports 5h until allowance refresh (informational; never stops loop) |
| Regime | session-loop.sh check_regime | LAND = informational redirect to build queue (s397); stops only on regime_error (fail-closed) |
| SVG smoke | session-loop.sh resume → smoke-session-svg.py --strict | Blocks the cycle on a broken/overlapping session SVG |
| Integrity check | 22 reported dimensions (`integrity-summary.py`) / <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone `INTEGRITY_CHECKS` | Core regressions fail closeout (`PHASE_FAILURES`); advisory waves report warnings |

---

## Quick mental model

- **Cold entry** = `make session` = full briefing, full integrity, ~90 s.
- **Warm entry** = `session-loop.sh resume` = just what changed, ~30 s.
- **Ceremony** = `make superend` = full regen + deploy + verify, minutes.
- **Stop signals** = `regime_error`, SVG smoke-gate failure, failed lifecycle step, rate-limit (429/529), or `make loop-end` — all write to `.session-loop-stops.log` before returning non-zero (`regime_land_informational` and the 5h reset countdown log informationally without stopping).
- **Never edit CLAUDE.md auto-section by hand.** `update-claude-context.sh`
  owns the "Current Project State" block at the bottom.

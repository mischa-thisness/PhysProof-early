# Autonomous-loop robustness audit + remediation — 2026-06-18

A 7-agent read-only fragility audit of the autonomous session loop
(`session-loop.sh` + `_session-lib.sh` + `start-session.sh` +
`end-session.sh` + the gates + the daemons + journal bookkeeping),
followed by inline remediation of every actionable finding. All edits
are shell/Python; validated with `bash -n` + `py_compile` + functional
smoke tests (see bottom).

## Throughline

The loop's stop-condition contract *reads* as fail-closed, but many
guarantees were actually **advisory** — loud banners / feed events that
depend on a human (or a non-compacted agent) reading them in real time.
For an *unattended* loop ("no human available") that is the weakest
possible mitigation. The remediation principle: **convert advisory
signals into exit codes the existing `if ! end/start-session` guards
already check, or sticky sentinels the next briefing surfaces** — so
robustness never depends on anyone noticing a banner.

## Fixes (by file)

| # | Area | File(s) | What changed |
|---|------|---------|--------------|
| F1 | fail-closed exit | `end-session.sh` | `INTEGRITY_BLOCK` / `SVG_MISSING_BLOCK` now `exit 1` (were exit-0 while skipping the commit → loop published a stale HEAD as "clean"). VACUOUS/PHANTOM stay exit-0 (benign). |
| F2 | briefing degraded | `start-session.sh`, `session-loop.sh`, exec-plan JSON | composer crash drops `.briefing-degraded` + stamps `.session-execution-plan.json degraded:true`; resume branch stops fail-closed instead of cycling on a stale briefing. |
| F3 | regime gate | `session-loop.sh` | `.get('regime')` (no `'PROOF'` default) + explicit `regime_error` stop — a valid-JSON-missing-key or fail-closed verdict no longer reads as healthy PROOF. |
| F4 | SVG parse | `smoke-session-svg.py` | `PARSE-ERROR` added to the always-blocking tally (unparseable SVG shipped as clean before). |
| F5 | anti-spin | `_session-lib.sh`, `session-loop.sh` | `consecutive_zero_commit_iters` is now written (regime-detect's LAND-redirect branch was dead — nothing wrote the field). Owned once-per-iteration by the resume branch; `write_loop_state` only preserves it (it is called ~twice/cycle with different iteration numbers → computing there would double-count). |
| F6 | liveness | `daemon-watchdog.sh` | `.session-loop-yield` (previously write-only) now has a consumer: if loop state is active but the sentinel is untouched for `DORMANT_S` (1h), emit a one-shot `loop_dormant` alert. |
| F7 | atomic writes | `_session-lib.sh`, `compose-briefing.py`, `start-daemons.sh` | tmp+`os.replace` for `.session-loop-state.json` and `.session-briefing.md`; validated cp+mv for `.session-start-sorry-db`; reaper for orphaned `.daemon-registry.*.tmp`. Read-parse-failure is now fail-loud (`.session-loop-state.corrupt`) vs silently zeroing the counters. |
| F8 | briefing write | `compose-briefing.py` | atomic write + **deferred** prev.md snapshot (was clobbering the last-good briefing at the top of main(), which the start-session fallback reuses). |
| F11 | durability | `session-loop.sh` | `loop_publish`: `git rev-list @{u}..HEAD` divergence check → sticky `stuck` after ≥2 unpushed iterations + forced `backup-offsite --full`; deploy gated on push success (provenance-lag guard). |
| F12 | honest obs. | `end-session.sh` | `session_end` payload carries `PUSHED ✓ / ⚠ UNPUSHED` (was firing on local commit, implying durability a failed push didn't deliver). |
| F13 | honest obs. | `emit.sh` | `.emit-stats-done` advances only on a reachable dashboard (2xx) — was advancing unconditionally, so a push-broken daemon read GREEN while the live header went stale. |
| F10 | concurrency | `session-loop.sh` | non-blocking `flock .session-loop.lock` around resume/end/start (fd 8, closed on daemon spawns to avoid the start-daemons inherited-lock trap). |
| F15 | journal | `end-session.sh` | journal-existence check uses `.session-number`/MAX, not `wc -l` (the 469/470 count-vs-max bug, still present here after s470 fixed it elsewhere). |
| F16 | journal | `session-loop.sh`, `generate-auto-journal.py` | re-check journal after auto-gen; force `--allow-empty` stub if the no-work heuristic skipped (number was advancing with no record); narrowed `housekeeping_re` (`state` → `state (sync\|update\|...)`). |
| F18 | phantom guard | `start-session.sh` | exact `.session-head-sha` sha-range boundary replaces the 1s-granularity mtime-vs-commit-ct race. |
| F19 | SVG wedge | `session-loop.sh` | block-or-degrade: gives the agent `SVG_DEGRADE_AFTER` (3) resume attempts, then degrades (honest placeholder + `svg_degraded` emit) and **continues proof work** rather than wedging an unattended loop forever on a cosmetic defect. |

## Deliberately NOT done

- **F17 (extend stub guard to catch auto-journals)** — REFUTED on
  inspection. The recon worked from `end-session.sh:1196` (the
  `(Edit with the session` stub guard) in isolation. The separate
  **phantom guard at `end-session.sh:1244`** already catches
  `Auto-generated: yes` journals via three independent signals
  (age/proofs, template placeholders, size) and skips the commit. Adding
  a second guard would be redundant and risk false-positive blocks. Left
  as-is.

## Validation

- `bash -n` clean on all 7 shell scripts; `py_compile` clean on all 3 python.
- `regime-detect.py --json` still emits a `regime` key; `_loop_consecutive_zero_commits()` reads the newly-written field (returns 5 from a seeded state → **F5 wiring live**).
- `smoke-session-svg.py`: clean SVG → exit 0; unparseable SVG → exit 1 (**F4**).
- `_session-lib.sh` round-trip: streak 0→1→2→reset 0; `write_loop_state` preserves the streak; `snapshot_sorry_db` validates; **0 leftover `.tmp` files** (atomic rename).

## New tunables / sentinels

- `SVG_DEGRADE_AFTER` (default 3), `ALLOW_DEGRADED_BRIEFING=1`,
  `PHYSPROOF_LOOP_DORMANT_S` (default 3600).
- New dotfiles: `.briefing-degraded`, `.session-head-sha`,
  `.session-loop.lock`, `.svg-gate-fail-count`, `.push-divergence-count`,
  `.loop-dormant-alerted`, `.session-loop-state.corrupt` (on corruption).

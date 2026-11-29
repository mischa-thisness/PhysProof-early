---
name: feedback_budget_paced_loop
description: Budget-paced 24h autonomous loop protocol + the reliable budget/governance scripting chain (s614)
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 448b2d61-eb19-4ade-9e49-a756caed247e
---

**s614** — Mischa: run continuous for 24h, pause near token exhaustion, resume on reset; ensure governance + budget scripting is reliable.

**Why:** unattended long runs must not act on stale/missing budget data, and must gracefully pause/resume across the 5h rate-limit windows rather than crash.

**How to apply — the reliable budget chain (single source of truth = activity.log `limits` line):**
- `emit-sysmetrics.py` daemon → `emit.sh --stats` → `usage-stats.sh` (real Anthropic API via cookie) → writes `[HH:MM:SS] limits | | 5h:U/100/SECS,7d:U/100/SECS` to `JOURNAL/activity.log` every ~60s.
- **`scripts/budget-guard.py`** is the GATE (not `session-loop.sh budget`, which is only an informational reset countdown that never gates). States: ok / warn (5h<20%) / cost_aware (7d<30%) / proof_only (7d<10%) / window_wait (5h<5%) / critical (7d<2%). `--check-pause` exits 1 on window_wait|critical. `--json` for full report.
- **s614 hardening (committed):** budget-guard.py now flags STALE data (`age_seconds`>600s ⇒ daemon likely dead, don't trust numbers); governance-state.py now reads the LIVE limits line, not the `.temporal-state.json` session-open cache (was reporting 215m/19% vs real 135m/35%).

**My operating loop:** after each work iteration call `budget-guard.py --json`. ok/warn=full speed; cost_aware=reduce Opus fan-out/parallelism; proof_only=solo focused math only; window_wait=`ScheduleWakeup(min(5h_reset,3600))` and end turn, resume on wake; critical=pause for 7d (note 7d reset may be after the 24h window). If STALE: refresh via `emit.sh --stats` / restart daemon before trusting.

**Binding cap for a 24h run:** the 7d window. At s614 start it was 35% remaining, resetting in ~45h (AFTER the 24h window) — so the whole run draws on that one 35% pool; pace accordingly, no wasteful fan-outs. The 5h window resets ~every 2.2h (the natural pause/resume rhythm). See [[feedback_window_time_is_reset_countdown]], [[feedback_loop_never_stop_early]].

## Former index line (preserved verbatim at the s646 trim)

- [feedback_budget_paced_loop.md](feedback_budget_paced_loop.md) — **s614** — 24h budget-paced loop: budget-guard.py is the GATE (states ok→critical, `--check-pause`); single source of truth = activity.log `limits` line (60s daemon). s614 hardened budget-guard staleness (>600s) + governance-state live-read. 7d window is the binding cap for a 24h run; 5h resets ~2.2h = pause/resume rhythm

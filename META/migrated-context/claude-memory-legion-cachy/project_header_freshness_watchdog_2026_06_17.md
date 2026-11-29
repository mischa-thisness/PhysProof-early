---
name: project_header_freshness_watchdog_2026_06_17
description: Live-header freshness pipeline + the daemon-watchdog/Stop-hook/systemd-timer that keeps it always up to date; start-daemons.sh orphan-kill churn gotcha; no cron on this box
metadata: 
  node_type: memory
  type: project
  originSessionId: a2e8e164-cd50-4ec5-b928-151d0cd1ca9f
---

**2026-06-17** — Mischa asked to audit "the process that keeps [the live header] up to date, ensure it's always up to date" and remove the Colony-context + Hottest-agent chips. Done + shipped.

**The freshness pipeline (whole header strip + left budget bars):**
`session-vitals.py` / `usage-stats.sh` → `emit.sh --stats` (= `--context`+`--limits`+`--vitals`) → `POST /api/event` → Cloudflare KV (`session-vitals`, `context-usage`, `usage-limits`) → `routes.js /api/state` → `shell.js` renders chips.
- **The ONLY periodic refresher is the sysmetrics daemon** (`emit-sysmetrics.py`), which runs `emit.sh --stats` **every 60s** (`stats_interval=60`). Otherwise `--stats` runs only at session start/end + `make stats`. The autonomous loop emits `pipeline_step`, NOT `--stats`.
- `shell.js` **hides** stale data: vitals >30min (`vAge>1800000`), context >5min. So when the daemon dies the chips silently vanish, not show stale numbers.

**What I changed (in `shell.js`, swept into commit `73d16d2b3` by a concurrent session; verified live):** removed the Colony-context (`ctxBar`) + Hottest-agent (`max_agent_ctx_pct`) header chips; made the surviving **Session** chip tick live = `session_elapsed_min + Math.floor(vAge/60000)` (it was a frozen snapshot). The removed data (`contextUsage`) is still served, just not rendered.

**The durability fix (commit `10d2fa526`):** the daemon dies between sessions and nothing restarted it mid-session (audit found it dead ~8h despite 5 active sessions). Added:
- `scripts/daemon-watchdog.sh` — restart daemons ONLY when `.emit-stats-done` is stale (>5min, `PHYSPROOF_DAEMON_STALE_S`) OR no sysmetrics process. A fast no-op when healthy.
- `.claude/hooks/ensure-daemons.sh` — Stop hook (throttled 120s via `.daemon-watchdog-stamp`) calling the watchdog → heals mid-session.
- systemd **--user** timer `physproof-daemons.timer` (every 3min, `~/.config/systemd/user/`) → heals when no session active.

**GOTCHAS (load-bearing):**
- **This machine has NO cron daemon** (`crontab` absent; cronie/cron inactive). Use **systemd --user** timers, not crontab. A `| crontab -` silently no-ops.
- **`start-daemons.sh` HARDENED (commit `aae72b541`, 2026-06-17)**: was "kill everything first, then start" → every call churned the daemon, and concurrent callers killed each other's fresh daemon as an out-of-registry "orphan". Now: a dedicated `flock` (`.start-daemons.lock`) serializes invocations; health = registry **heartbeat** freshness (each daemon self-reports), NOT the bookkeeping PID (drift → re-sync, never kill); dedup keeps the oldest; restart ONLY when dead or wedged. It's now a true no-op when healthy. **GOTCHA in the fix**: the launch must close the lock fd (`9>&-`) or the spawned daemon inherits it and holds the lock for its lifetime → next call blocks 30s. daemon-watchdog still gates on `.emit-stats-done` (cheap; avoids spawning the script needlessly).
- **push-inverter.sh exits ~15s after launch** (count=0 after 15s) — separate, pre-existing, likely Home Assistant unreachable. start-daemons restarts it correctly but can't keep a self-exiting daemon up; the systemd timer/Stop-hook watchdog key on sysmetrics only, so a dead inverter stays dead until session-start/sysmetrics-stale. It's the solar/battery widget, NOT the header. If the inverter widget matters, fix push-inverter's resilience (retry on HA failure instead of exiting) — needs Mischa's HA context.
- `.claude/` is **gitignored** (`.gitignore:50`) but existing hooks are force-tracked; new hooks need `git add -f`. See [[feedback_start_metric_daemons]].
- **Concurrency**: 5 `claude --dangerously-skip-permissions` sessions share ONE checkout + git index on `main`. `shell.js` churned hundreds of lines between my reads — edit by **content not line number** (atomic Python read-modify-write), and commit with `git commit -m "msg" -- <paths>` (`--` AFTER `-m`; `-- <paths>` before `-m` makes git parse the message as a pathspec). See [[project_concurrent_committer_main]].

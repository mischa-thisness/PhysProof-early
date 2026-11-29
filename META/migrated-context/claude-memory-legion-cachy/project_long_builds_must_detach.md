---
name: long_builds_must_detach
description: s787 — Lean builds over ~10 min must be launched detached (nohup setsid); the Bash tool caps at 600s and harness background tasks get KILLED mid-build
metadata: 
  node_type: memory
  type: project
  originSessionId: 7fdd4ec3-f2df-4052-9545-1a6e4ae3f9f0
  modified: 2026-08-04T01:46:04.119Z
---

**Any `lake build` that may exceed ~10 minutes must be launched detached.**
Three routes were tried in s787 and only the third survives:

| route | outcome |
|---|---|
| foreground `Bash` | hard cap — `timeout` param max is 600000 ms (10 min) |
| `Bash` with `run_in_background: true` | **killed mid-build**, twice, status `killed`, with 50 GB RAM free and no OOM — the harness stops long background tasks |
| `nohup setsid bash driver.sh >/dev/null 2>&1 </dev/null &` | survives; poll its own log file |

Two things make this survivable rather than merely annoying:

1. **Lake caches per module.** A killed build loses only the in-flight module,
   so re-running resumes. Drive a list of modules in a loop and append
   `PASS <secs> <module>` / `FAILMOD` lines to a log; a `Monitor` tailing that
   log gives per-module notifications.
2. **Killing the build does NOT kill the compiler.** `pkill -f "lake build"`
   leaves the actual worker alive, because its command line is
   `.../bin/lean <file>.lean -o ... .olean` — no "lake" in it. That orphan keeps
   the flock, so the next build blocks. **Kill by the lean pattern too:**
   `pkill -f "elan/toolchains/.*/bin/lean "`. In s787 an orphan spent 30+ minutes
   compiling a file I had already reverted, and silently blocked two relaunches.

3. **A killed build can leave the flock held.** `scripts/lake-build.sh` waits
   `LAKE_LOCK_WAIT` (default **600s**) and then exits 75. The signature is a
   wrapper that burns the full wait with `0.00s user 0.00s system` — zero CPU
   means *blocked on the lock*, not a slow build. Set `LAKE_LOCK_WAIT=20` when
   probing so it fails fast instead of eating ten minutes. A run that reports
   failure at *exactly* the LAKE_LOCK_WAIT value is a lock timeout, not a build
   error — check `fuser .lake-build.lock` and for orphan `lean` processes before
   believing it. Cf.
   [[loop_lock_fd_leak]], which is the same failure with a different owner.

**How to apply:** for a sweep over N modules, write the driver to a scratchpad
`.sh`, launch it with `nohup setsid` in its own Bash call, then `Monitor` the log
in a separate call. Do not put the launch and the wait in one invocation — see
[[loop_resume_detached]], which is the same rule for `session-loop.sh resume`.

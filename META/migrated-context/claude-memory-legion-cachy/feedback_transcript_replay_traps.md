---
name: feedback_transcript_replay_traps
description: "2026-11-07 — rebuilding lost tmpfs probes by replaying transcript commands: stubbed tools forge logs, cwd leaks into main, order needs inherited timestamps, a stray replay can outlive its shell"
metadata:
  type: feedback
---

A reboot wiped the RAM scratch disk holding a week of probes. Replaying the agents' recorded Bash
and Write calls rebuilt the sources, but with four traps:

1. **Stubbed tools forge evidence.** Replaying with `lean`/`lake`/`leanchecker` shimmed to `exit 0` regenerates every log as a pass (rc=0 in 0 s). Delete every replay-made log and recompile the committed sources fresh.
2. **cwd leaks.** A replayed command whose agent had `cd`'d into the main checkout wrote two files there. Run the replay with HOME and cwd fenced, and check main's untracked files afterwards.
3. **Order.** Assistant lines can lack timestamps; inherit the last seen one per transcript or later `mv`s scramble earlier writes.
4. **Strays.** `pkill -f <pattern>` killed my own shell (pattern in its cmdline), and an orphaned replay kept rewriting files for 36 minutes. Kill by PID and list `ps` before trusting a tree.

**Why:** fake passes in committed evidence are worse than missing logs.
**How to apply:** first, copy verified probes off tmpfs to disk the same day ([[feedback_verified_probe_must_leave_tmpfs]]). If you must replay, verify by hashes where they exist and by a fresh compile of what you commit.

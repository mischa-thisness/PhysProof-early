---
name: pgrep_matches_itself
description: s899 — `while pgrep -f "session-loop.sh"` never exits, because the waiter's OWN command line contains the pattern; wait on the PID instead
metadata:
  type: feedback
---

Waiting for the autonomous loop with

    while pgrep -f "session-loop.sh" >/dev/null; do sleep 5; done

hangs forever. The waiting shell's own `-c` command line contains the literal
string `session-loop.sh`, so `pgrep -f` matches the waiter itself and the
condition is permanently true. In s899 this left two background waiters alive
after the thing they were waiting for had moved on, and made the loop look
stuck when it was not.

**Why:** `pgrep -f` matches the FULL command line of every process, including
the one that invoked it. Any wait-loop whose pattern appears in its own
invocation is self-satisfying. The same trap hits `ps | grep` without `[b]rack`
tricks.

**How to apply:** capture the PID when launching (`nohup … & echo $!`) and wait
on it — `while kill -0 <pid> 2>/dev/null; do sleep 5; done`. That form worked
correctly in the same session where the `pgrep` form hung. If a pattern must be
used, exclude self with `pgrep -f pat | grep -v $$`, or match the script's
basename via `pgrep -x`. See [[avoid_until_file_polls]], [[loop_resume_detached]].

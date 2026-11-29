---
name: feedback_loop_resume_detached
description: "**s747/s756** — launch session-loop.sh resume DETACHED (nohup setsid) *in its own Bash call*, and wait in a SEPARATE call; detaching alone is not enough if launch and wait share one invocation"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 8c886c31-f862-48d7-908a-b17e87004a5a
  modified: 2026-07-29T05:19:56.517Z
---

**Launch `scripts/session-loop.sh resume` detached, not harness-tracked — and
put nothing else in that Bash call.**

```bash
# Call 1 — nothing else in this invocation.
nohup setsid bash scripts/session-loop.sh resume "summary" > "$LOG" 2>&1 &
disown
```

```bash
# Call 2 — separate invocation. NOT `pgrep -f "session-loop.sh resume"`,
# which matches the shell running the pgrep and always reports alive.
ps -eo args | grep -q "[b]ash scripts/session-loop.sh" && echo RUNNING || echo EXITED
```

**Why.**

- **s740/s747** — harness-tracked background tasks (`run_in_background: true`,
  or a foreground call auto-moved to background at the 600 s cap) get reaped
  around ~10 minutes. A full `resume` (warm-end + learning loop + auto-journal
  + commit + `loop_publish` push + `make deploy` + warm-start) routinely
  exceeds that. `nohup setsid … &` is not tracked and survives.
- **s756** — detaching is **necessary and not sufficient**. I launched the
  resume and ran the wait loop *in the same Bash call*; when the harness killed
  that call, `end-session.sh` died with it, at the same second. The s755→s756
  cycle had survived an identical kill because launch and wait were separate
  calls. Detaching the child does not save it if the launch shares an
  invocation the harness later stops.

**How to apply.** Commit (and push) before launching — a killed cycle leaves
local commits unpushed, as s756 did (three commits stranded ahead of origin).
After any kill notification, do NOT blindly re-run: follow the
s714/s724/s727 checkpoint-first discipline — check `.session-number`,
`.session-loop-state.json`, `git log` + ahead/behind, orphan processes, JSON
validity. Then:

- died **during** end-session data gathering → nothing durable was written
  (loop state untouched, no commit); re-run `resume` from the top.
- died **after** Phase D (commit landed, loop state written) → re-run only
  `bash scripts/start-session.sh --warm`. It is idempotent: it derives its
  session number from `ls JOURNAL/session-*.md`, not from `.session-number`
  (which it writes).

**Note the tension with [[feedback_avoid_until_file_polls]]**, which says to
prefer `run_in_background` + notifications over file polling. That rule is
right in general and wrong for this one script, because the script's runtime
exceeds the reap window. I re-violated it at s747 having already corrected it
at s740 the same day — the general rule was more available to me than the
specific exception. When a memory says "always use X", check whether a
recorded exception applies before reaching for it.

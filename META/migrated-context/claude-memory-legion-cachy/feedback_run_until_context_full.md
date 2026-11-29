---
name: run_until_context_full
description: s815 — run the autonomous loop until context is full; do not hand back between iterations
metadata:
  type: feedback
---

Mischa, s815: "you should be automated to keep going until session context is full."

Do not return a status report between loop iterations. Keep cycling — orient,
prove, emit, journal, SVG, close out, `session-loop.sh resume` — until the
conversation context is genuinely exhausted, a rate limit hits, a fail-closed
gate fires, or a level-3/4 decision is reached.

**Why:** sessions 809–814 each ended with a report and a wait, and the wait was
the only thing stopping the next iteration — work was queued, gates green. A
loop that needs a "keep going" every iteration is manually cranked, not autonomous.

**How to apply:** report ONCE at the end of the run. Surface blocking decisions
as proposals and move to the next item rather than idling on the answer. A long
unbroken run is the intended shape. See [[loop_never_stop_early]] and
[[budget_paced_loop]]; recorded in DIRECTIVES.md § Session lifecycle.

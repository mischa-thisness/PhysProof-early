---
name: guards_measure_proxies
description: "s826 — three lifecycle guards found broken in one close-out, all the same shape: the guard measures a PROXY that has quietly decoupled from the thing it is meant to measure. Found by executing the guard's own printed instruction."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f083237-1403-4f48-87bc-5d6a83a796f5
  modified: 2026-08-12T16:40:31.058Z
---

One close-out, three defects, one shape. Each was found not by reading the
script but by **doing what it told me to do and watching nothing happen.**

**1. `closeout-build-guard.sh` — the remedy was a no-op.** It warns "this
close-out ships a build that was not re-verified" and prints
*"To ship a verified-clean close-out: `bash scripts/lake-build.sh`"*. Running
exactly that (full build, clean, 8680 jobs) left the warning standing:
`.build-clean-stamp` had **exactly one writer in the tree**,
`start-session.sh:325`. `lake-build.sh` had never touched it. So the printed
remedy could not work for anyone who ever followed it, and every close-out
since the guard landed reported "build not verified" regardless of what ran.
**Fixed s826:** `lake-build.sh` refreshes the stamp on a clean **full** build
(no module argument); a **targeted** build deliberately does not, since it
verifies one module rather than the tree. Second payoff: `end-session.sh`'s
`derive_build_status` now reports the honest `clean` into CLAUDE.md and the
dashboard.

**2. `envcheck.sh` — the comment named the requirement, the code didn't do it.**
See [[project_loop_lock_fd_leak]]. `8>&-` missing under a comment citing the
s786 wedge by name.

**3. `loop_cycle_is_meaningful` — measured COMMITTED work only.** Its two
signals are "HEAD moved" and "sorry-db done count rose". Neither can move when
a close-out's commit is **blocked by another gate**, so a session whose work
was gated reads as a session that did nothing — and the loop then declines to
retry the very commit that needs retrying. Measured s826: the tree held 289
lines of new Lean, a hand-written journal, two SVGs and three script fixes, and
the next resume skipped as an "empty cycle". **Fixed s826** with a third,
deliberately NARROW signal: uncommitted tracked changes to `*.lean` or
`JOURNAL/session-*.md`. A blanket `git status --porcelain` would fire on every
tick (the regenerated `.json` state is dirty almost always) and would disable
the guard rather than repair it — which is the padding the guard exists to
prevent. Verified: 4 work files matched, 0 of the 58 dirty state files did.

**The generalisation, stated as a claim with a denominator this time.** All
three guards were *correct about their proxy* and wrong about the world:
stamp-freshness ≠ build-verified, fd-hygiene-comment ≠ fd hygiene, HEAD-moved ≠
work-happened. None was detectable by reading — each needed the instruction
executed. This is [[stated_reasons_are_the_target]] applied to **instructions
rather than justifications**: a printed remedy is a claim that following it
changes something, and nothing in the build checks that claim.

**The reflex.** When a guard prints a remedy, run it and confirm the guard's
verdict flips. If it does not, the remedy is the bug.

Related: [[stated_reasons_are_the_target]], [[project_loop_lock_fd_leak]],
[[guards_green_because_blind]], [[new_detector_first_run]],
[[red_gate_asks_which_side_is_wrong]].

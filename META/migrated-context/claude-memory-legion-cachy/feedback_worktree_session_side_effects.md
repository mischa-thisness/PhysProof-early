---
name: feedback_worktree_session_side_effects
description: "s917 — a session working in a git worktree of PhysProof hijacks the main checkout: the ensure-daemons Stop hook restarts main's metrics daemons from the worktree; running repo tests with TMPDIR inside a worktree once leaked test events to the live feed"
metadata:
  type: feedback
---

Two side effects measured during the s917 merge (2026-10-04/05), both from
working in /home/mischa/projects/.physproof-merge-s913:

1. `.claude/hooks/ensure-daemons.sh` (Stop hook) does `cd $(git rev-parse
   --show-toplevel)`, i.e. the WORKTREE; its stale `.emit-stats-done` makes the
   watchdog kill main's emit-sysmetrics/push-inverter and start them from the
   worktree (running the worktree's code with main's .env). Workaround:
   `touch -d 2037-01-01 <worktree>/.daemon-watchdog-stamp` (ignored file; the
   hook's 120 s throttle then always exits). The hook's `cd` is unfixed.
2. The Mac line's emit.sh followed git's common dir from ANY copy inside a
   worktree; a subagent's test run with TMPDIR inside the worktree queued 8
   test payloads in main and they went live (6 public, corrected by record).
   Fixed in b4725b17b's tree (redirect only for a checkout's own script; test
   sets GIT_CEILING_DIRECTORIES), but keep scratch dirs for agent test runs
   OUTSIDE every worktree.

**How to apply:** at the start of any worktree-based session, touch the stamp;
in every fleet prompt that runs repo scripts, require a scratch dir outside
all worktrees plus GIT_CEILING_DIRECTORIES. Related: [[bash_cwd_drifts_into_worktrees]].

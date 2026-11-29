---
name: agent_death_is_cheap_when_committed
description: "**s784** — a worktree agent dying to an API/credit error costs nothing IF the prompt said commit-early: uncommitted worktrees auto-clean, so checkpoint (worktree gone? main tree untouched?) then re-dispatch; never assume partial state"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 569d4830-9996-4a87-bbcf-688a534083b7
  modified: 2026-08-02T15:16:47.485Z
---

**A sub-agent death from infrastructure (API error, credit exhaustion,
harness kill) is a thirty-second event — but only because of two rules
written after earlier incidents.**

s784: the Layer-7 Stage-1 agent died to "out of usage credits" mid-shift.
Recovery in full: `ls` the worktree (GONE — auto-cleaned, because the
agent had committed nothing), `grep -c ""` the target file in the main
tree (unchanged, 647 lines), re-dispatch the same prompt. No state
reconciliation, no diagnosis, no lost work.

**Why it was free:**
- **`isolation: "worktree"`** — a dying agent cannot leave the main tree
  half-edited. Its blast radius is a directory nobody depends on.
- **"commit in the worktree early and after each piece compiles"** in
  every agent prompt — when an agent HAS committed, its worktree
  survives with recoverable commits (the s779/s780 shifts left 4–6 each);
  when it has not, the worktree is auto-removed as unchanged and there is
  nothing to salvage. Either way the state is unambiguous.

**How to apply.** On any agent-failure notification: (1) `ls -d` the
worktree path from the notification; (2) if present, `git log --oneline`
inside it and diff against main to see what landed; (3) if absent,
nothing was committed — the task simply did not start; (4) re-dispatch
with the same spec, noting in the prompt that a prior attempt died to
infrastructure so the agent does not hunt for phantom partial work.
Never re-dispatch blind, and never assume a dead agent left the main
tree dirty — check both.

Related: [[agent_worktree_isolation]], [[worktree_apply_via_diff]],
[[loop_resume_detached]]

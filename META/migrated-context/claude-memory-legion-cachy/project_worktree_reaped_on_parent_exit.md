---
name: worktree_reaped_on_parent_exit
description: "Agent worktrees die two ways: harness reaps on parent exit (s798), and ANY seat's make end swept ALL of .claude/worktrees/ (s858, fixed 64ae66459 with in-use/dirty/too-young guards). Rich agent reports + JSONL transcripts are the durable recovery sources"
metadata: 
  node_type: memory
  type: project
  originSessionId: 053eedce-c291-4622-9f94-1b427f9b38a1
  modified: 2026-08-20T15:14:14.075Z
---

**s858 second trigger (2026-08-20).** `end-session.sh`'s cleanup removed
EVERY worktree under `.claude/worktrees/` (`git worktree remove --force`
falling back to `rm -rf`) and printed "No stale worktrees" — no
staleness, ownership, or dirty test existed. In a multi-seat tree, one
seat's `make end` ate the other seat's two LIVE Workflow worktrees
mid-task. Fixed in `64ae66459`: three guards (in-use via /proc/*/cwd,
dirty kept-and-reported, mtime younger than
PHYSPROOF_WORKTREE_MIN_AGE_MIN default 30m), every skip printed;
`make worktree-reaper-selftest` runs a four-armed fixture extracting the
shipped loop body. Salvage lesson from the incident: dispatch prompts
that require a validated targeted build + exact closing proofs in the
agent's REPORT make replay deterministic even when the filesystem dies
([[measure_the_subject_not_the_neighbour]] is the same multi-seat class:
a shared resource swept by whoever acts, with no subject-identity test).

**s798 (2026-08-07).** A prior conversation (s797) was still alive in the
background hours after its visible activity stopped. When it finally exited
(~18:48), the harness reaped its three agent worktrees — deleting the
uncommitted Borel-migration, Stone-DCT, and prose-sweep work while a fresh
session was mid-integration on those very directories. `git worktree list`
kept stale registrations for minutes afterward, masking the deletion.

**Why:** worktree lifetime is tied to the parent conversation, not to the
work's integration status. "Nothing committed = nothing safe" applies even
when the worktree looks stable for hours ([[agent_death_is_cheap_when_committed]]
covers the clean-death case; this is the dirty-death case).

**How to apply:**
1. The moment another session's agent worktree holds work you intend to
   integrate, commit it in-worktree to its branch (objects survive worktree
   deletion) or copy the diff to a durable path — BEFORE reading docs or
   waiting on builds.
2. Recovery source when a worktree dies dirty:
   `~/.claude/projects/<project>/<parent-session-id>/subagents/agent-*.jsonl`
   — every Write/Edit with full content, plus the agent's final message.
   Replay in order onto the base commit (script pattern: s798's
   `replay_agent.py`). Transcripts may be COMPACTED — expect a few
   no-match edits and reconcile against any disk reads you captured.
3. `~/.claude/file-history/<session>/` only holds files EDITED IN THAT
   conversation — your own edits, not the agents'.
4. Check whether the dying session integrated its own work before assuming
   loss: s797's parent committed the Borel migration itself (02fca950f)
   minutes before exiting.

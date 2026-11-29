---
name: project_listagents_before_editing
description: "**s804** — `ListAgents` names live peer sessions in one call; run it BEFORE editing shared files, not after forensics. Two sessions drove the same objective on one working tree."
metadata:
  node_type: memory
  type: project
  originSessionId: 2f0ff484-4dc3-40fb-8d00-66247bc5ec35
  modified: 2026-08-12T02:25:29.100Z
---

**`ListAgents` is the cheapest collision check in the toolkit, and s804 ran it
last instead of first.**

s804 opened after a `/clear`, ingested the briefing, and took objective #1
("land the `indicatorBdd` refutation in-tree"). It then spent three tool calls
on forensics — `git show HEAD | grep -c`, file mtimes, `.jsonl` byte-growth
sampling — to work out who had written 325 uncommitted lines into
`PVMIntegration.lean` at 20:18:34. One `ListAgents` call answered it
immediately:

```
Make loop-start [557d19]  ·  bg  ·  busy  ·  started 1h ago
```

A live peer session was driving the *same* loop objective on the *same* working
tree: it authored the refutation, launched the builds this session was waiting
on (its job dir is `~/.claude/jobs/<their-session>/tmp/`), and was mid-repair of
`PhysProof.lean` after its own carrier gate caught 2 NEW carriers.

**How to spot it without ListAgents** (all true here, all slower):
- `pgrep -af claude` shows a second `--session-id … --fork-session --resume`.
- The build/job dir under `~/.claude/jobs/` is keyed by *their* session id, not
  yours — if you inherited a background task whose output path carries a
  different id than your own scratchpad, you are not alone.
- Their `~/.claude/projects/<proj>/<id>.jsonl` keeps growing; sample `stat -c %s`
  twice, eight seconds apart.

**Why it matters more than an ordinary merge conflict.** `end-session.sh`
blanket-stages tracked files ([[concurrent_committer_main]]), so a close-out
from the second session commits the first session's half-verified work under the
wrong message — and here the first session's build was *failing* at the time
(the gate had caught it). Committing would have landed a red tree attributed to
someone else's sentence.

**How to apply.** Run `ListAgents` at session start, and again before the first
edit to any shared file. If a peer is `busy` on your objective: do not edit the
files it owns, do not commit, do not run `make end` / `session-loop.sh resume` —
each of those sweeps the tree. Yield and pick disjoint work, or stop and say so.
A `/clear` does not stop the loop machinery a prior context started, so
"my context is empty" is not evidence that nobody is driving.

Related: [[loop_two_terminal_hazards]] (interloper/ghost-session shapes),
[[worktree_reaped_on_parent_exit]], [[agent_death_is_cheap_when_committed]].

**s904 recurrence (2026-09-17).** Ran `ListAgents` only AFTER dispatching four
worktree units and a 43-row probe fleet. A peer interactive session
(`physproof-7f`, started five minutes after mine, same session number 904) was
already running `witness-census-s904` — worktree agents landing named witnesses
for the SAME census rows my read-only fleet was probing. No collision (my fleet
edits nothing), but the overlap was avoidable and the close-out now needs a
negotiated single owner. The tell was in `git worktree list`: four locked
`.claude/worktrees/wf_<id>-N` whose `<id>` matched neither of my run IDs. Rule
sharpened: `ListAgents` goes BEFORE the first `Workflow`/`Agent` dispatch, not
just before the first edit — a dispatch is a claim on the tree.

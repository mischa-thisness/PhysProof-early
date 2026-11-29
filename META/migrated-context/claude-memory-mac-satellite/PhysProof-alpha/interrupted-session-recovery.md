---
name: interrupted-session-recovery
description: "How to find and resume Claude Code sessions killed by a Mac shutdown (transcript locations, boot-time test, task-list files) and what a reboot destroys (the /private/tmp scratch dirs)"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 487227fe-44c1-4e3a-bffc-731f44fcadaa
  modified: 2026-09-12T01:14:22.550Z
---

Recipe used 2026-09-11 after a forced Mac shutdown killed sessions mid-work.

- **Find the victims:** `sysctl kern.boottime` gives the reboot instant; transcripts are `~/.claude/projects/<cwd-slug>/<session-id>.jsonl` (timestamps inside are UTC). A session whose last entry is a `user` tool_result with no assistant turn after it, just before boot time, was cut mid-task. `~/.claude/history.jsonl` maps prompts to session ids across projects.
- **Reconstruct its state:** the compaction summary is the `user` entry starting "This session is being continued"; the todo list survives as `~/.claude/tasks/<session-id>/<n>.json`; sub-agent transcripts are `~/.claude/projects/<slug>/<session-id>/subagents/agent-*.jsonl` (their final assistant text is the report the orchestrator never received); the session's own job logs live under `~/.claude/jobs/<session-id-prefix>/tmp/`.
- **Resume:** `cd <cwd> && claude --resume <session-id>` (Claude Code 2.1.x). Background Bash tasks, Monitors and pending agent notifications from before the reboot never fire again; the resumed session must be told so.
- **What a reboot destroys:** `/private/tmp/claude-501/<slug>/<session-id>/` (scratchpad + tasks output files) is wiped. Anything built only in scratch (s904 lost its paper assembly sources: part HTML files, figs.js, assemble.py, render.cjs, pins.json) is gone; only what was copied into the repo survives.

**Why:** the P vs NP session (924ef9b6, PhysProof s904) was 3 minutes from its gates when the machine went down; the repo copy of every deliverable survived but the off-repo build pipeline did not.

**Close-out traps a recovery session hits.** `make end` Phase D's concurrent-session guard unstages anything outside its session-output dirs, so root dotfiles a session created (`.sat-hardness.json`, `.name-existence-allowlist.json`) and force-tracked gitignored paths (`.claude/skills/*`) drop out of the commit silently — check `git status` after and commit them yourself, or pass `ALLOW_PRESTAGED_COMMIT=1`. And `emit.sh`'s BSD-mktemp bug (s904, now fixed) means a failed dashboard sync in Phase E may be tooling, not the network.

**How to apply:** copy deliverables into the repo (or `~/.claude/plans/`) as soon as they exist rather than at close-out; when resuming a killed session, hand it a status note first. Related: [[mac-satellite-session-gotchas]], [[mac-satellite-integrity]].

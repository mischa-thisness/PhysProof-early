---
name: project_scratchpad_is_tmpfs
description: "s797/2026-08-07 — /tmp is tmpfs on this machine: agent reports written to the session scratchpad die on reboot; only the exec summary in the parent transcript survives"
metadata: 
  node_type: memory
  type: project
  originSessionId: 54722f17-7a8e-42b1-8af3-2176c89a694c
  modified: 2026-08-07T18:40:20.828Z
---

`/tmp` on legion-cachy is **tmpfs** (RAM-backed). Everything under
`/tmp/claude-1000/<project>/<session-id>/` — the session scratchpad, agent
`tasks/*.output` transcripts, worktree staging — is **erased by a reboot**.

A 2026-08-06 thirteen-agent full-tree audit (251,636 lines of Lean + 278
scripts) had every agent write its full long-form report to the scratchpad.
A hard freeze that night destroyed all thirteen. What survived was only the
executive summary each agent returned as its final message, because that is
stored in the parent transcript JSONL under `~/.claude/projects/` — which is
on disk. Recovered to `META/audit-2026-08-06-{synthesis,agent-summaries}.md`.

**Why:** the scratchpad reads like a working directory, so it attracts the
deliverable. It is a RAM disk with a session-scoped name; the resemblance is
the trap. The parent transcript is the only durable channel out of a
subagent, and it is capped at whatever the agent chose to say in its final
message.

**How to apply:** when an agent's *report is the deliverable* — audits,
surveys, anything expensive to regenerate — instruct it to write to a
persistent path (`META/`, `reports/`, `docs/audit-archive/`), not the
scratchpad. Reserve the scratchpad for genuinely intermediate state. When
dispatching agents whose findings matter, also require a self-contained
executive summary in the final message, since that is the only part
guaranteed to outlive the machine. Recovering a crashed session: the
transcript at `~/.claude/projects/-home-mischa-projects-PhysProof/<id>.jsonl`
is intact and `claude --resume <id>` works; pre-edit file backups live in
`~/.claude/file-history/<session-id>/`. See
[[feedback_agent_death_is_cheap_when_committed]] for the worktree half of
the same question and [[project_long_builds_must_detach]] for the other
harness-lifetime trap.

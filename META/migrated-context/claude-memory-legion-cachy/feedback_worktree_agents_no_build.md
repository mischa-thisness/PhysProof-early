---
name: feedback_worktree_agents_no_build
description: s649 — background worktree Agents are sandboxed WITHOUT lake build + no .lake cache; cannot typecheck. Do Lean proofs inline in main.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: fc27b2de-9be9-4107-8a8e-f15bc68cb64b
---

**s649** — In this harness, background `Agent(isolation:"worktree")` tasks
run in a Bash sandbox where `lake build` (both `scripts/lake-build.sh` and
direct) is **hard-denied**, AND the fresh worktree carries **no `.lake`
directory** (no oleans). So a worktree proof-agent literally cannot
typecheck a single line — any proof it returns is unverified guesswork,
and the honest ones correctly refuse to commit (verify-before-commit gate).

**Why:** worktree isolation (the s187 build-stampede fix) gives each agent
its own tree with no shared `.lake`; combined with the background-task Bash
sandbox denying `lake`, builds are impossible. This is NEW vs the s576-era
"worktree proof-builder ground the lemma against its own isolated build"
pattern — that no longer holds in the current sandboxed-Agent harness.

**How to apply:** for Lean PROOF work, do it **inline in main** (the main
session has working build access via `bash scripts/lake-build.sh` — the
session build was clean). Use worktree agents only for **recon/design**
(Mathlib API mapping, proof-skeleton authoring, statement forensics —
read-only analysis they CAN do well), then execute + build + verify the
proof yourself inline. Harvest a stopped agent's worktree file via
`git -C .claude/worktrees/agent-<id> diff` to capture its designed proof,
then apply + iterate against the real build. See [[feedback_agent_worktree_isolation]],
[[feedback_worktree_apply_via_diff]], [[feedback_lake_build_wrapper]].

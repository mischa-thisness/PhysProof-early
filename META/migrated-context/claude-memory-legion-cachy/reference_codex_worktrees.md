---
name: codex-worktrees
description: "\"Codex\" = the OpenAI Codex desktop app; it works PhysProof in ~/.codex/worktrees/<task>/PhysProof on codex/* branches and publishes from there"
metadata:
  node_type: memory
  type: reference
  originSessionId: 04b05d15-250a-409a-806c-586d759f7208
  modified: 2026-10-11T00:11:26.851Z
---

When Mischa says "Codex" he means the OpenAI Codex desktop app (`/usr/lib/chatgpt`, config `~/.codex/`), a cooperating author under the shared AGENTS.md / SESSION-CONTINUITY contract.

- Worktrees: `~/.codex/worktrees/<task>/PhysProof`, branches `codex/<task>`, pushed to Forgejo and often SourceHut. They appear in `git worktree list` from the primary checkout. Origin's fetch refspec only maps `main`; fetch codex branches with `git fetch origin 'refs/heads/codex/*:refs/remotes/origin/codex/*'`.
- Codex deploys the dashboard from its own worktrees (`make deploy`), so the live site can sit on an unmerged codex branch, and its publication evidence and session journal often stay untracked in that worktree until a later "Record …" commit.
- Session transcripts: `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`. The `task_complete` event carries errors such as `usage_limit_exceeded`. Read the last assistant messages and calls there to learn what a stopped Codex thread was in the middle of doing.
- 2026-10-10: both Codex threads hit the usage limit at 19:37 UTC, partway through the hydrogen and glossary rollout (locked out until 2026-10-16). Claude finished the merge and publication in the glossary worktree. Pre-sync backups of the three dirty trees are in `~/projects/.physproof-sync-backups/2026-10-10/`.

- **Every Codex thread and subagent starts with cwd = the main checkout** (57 of 70 October rollouts; danger-full-access, approval never) and reaches worktrees only via per-command `workdir`. `create_worktree` with ref `main`/`HEAD` resolves the shared local refs (stale, or carrying unpushed commits). Codex ran sessions 920 and 922-936 itself, with `PHYSPROOF_WORKTREE_MIN_AGE_MIN=5256000`.
- Codex has uploaded the Worker directly to the Cloudflare API from `/tmp/physproof-*-deploy/publish.py` (five times on 2026-10-10), outside deploy-dashboard.sh and the ordering guard.
- Archiving a Codex worktree stores leftovers in local-only `refs/codex/snapshots/*` (17 on 2026-10-11, one holding a GridCircuitSupport.lean not on main); `~/.codex/verification` holds 12-14 GB clones.
- No evidence Codex runs `.codex/hooks.json` (its tools are `exec` etc., not Bash/Edit). Its private safety skill `~/.codex/memories/skills/physproof-shared-checkout-safety` detects other authors with `pgrep -af codex`, which never sees Claude.
- The 10-16 lockout below turned out wrong: the window was replaced early on 2026-10-11.

Related: [[lifecycle_not_concurrent_safe]], [[claude-codex-coordination]], [[worktree_session_side_effects]].

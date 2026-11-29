---
name: bash_cwd_drifts_into_worktrees
description: "**s785** — the Bash tool's cwd PERSISTS across calls: one `cd` into an agent worktree to check progress silently redirected a later integration (`cp` became a no-op 'same file', the verify build ran in the wrong tree, and HEAD read as the agent's branch). Always integrate with absolute paths"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 569d4830-9996-4a87-bbcf-688a534083b7
  modified: 2026-08-02T16:08:52.467Z
---

**The Bash tool's working directory persists between calls. A single
`cd` into an agent worktree to peek at progress will silently redirect
everything you do afterwards.**

s785, caught before damage: I ran `cd <worktree> && git log` to check a
running agent's commits. Two calls later, integrating that agent's work:

- `cp $WT/file ./file` reported **"are the same file"** (the relative
  destination resolved inside the worktree) — the tell that saved it;
- `scripts/lake-build.sh` built **the worktree**, not main, and reported
  green — a verification of the wrong tree;
- `git rev-parse --abbrev-ref HEAD` read **the agent's branch**, and
  `git branch -f main` then failed with "cannot force update the branch
  'main' used by worktree at /home/mischa/projects/PhysProof" — which is
  the message that finally explained the geometry (`git worktree list`
  confirms: main repo on `main`, agent dir on its own branch).

Nothing was lost, but for two calls I believed a file was integrated and
build-verified when the main tree had never seen it.

**How to apply.**
- Peek at agent progress with `git -C <worktree> log --oneline -3` —
  never `cd`.
- Integrate with **absolute paths on both sides**, and lead the call with
  `cd /home/mischa/projects/PhysProof && pwd && git rev-parse
  --abbrev-ref HEAD` so the tree and branch are printed before anything
  is written.
- Treat `cp: 'X' and 'Y' are the same file` and any unexpected
  branch-name output as **cwd drift until proven otherwise**.
- After integrating, confirm with `git status --short <paths>` in the
  main tree: a new file must show `??`, edits `M`. Silence means you are
  standing somewhere else.

Related: [[worktree_apply_via_diff]], [[agent_worktree_isolation]],
[[agent_death_is_cheap_when_committed]], [[always_use_main]]

---
name: lake-mathlib-treeless-clone
description: "**2026-10-29** — Lake's .lake/packages/mathlib clones are treeless partial clones; path-limited git log/diff lazily fetches from GitHub and WRITES packs into that checkout"
metadata:
  node_type: memory
  type: feedback
  originSessionId: f36144d9-7b2b-4558-af2c-ae485c9601a9
  modified: 2026-10-30T03:04:40.926Z
---

`.lake/packages/mathlib` in Codex's RC2 worktrees (and likely every Lake checkout here) is a
partial clone with `partialclonefilter = tree:0`. A path-limited `git log A..B -- path` there
downloads trees on demand: in 2 minutes it wrote 117 promisor packs (41 MiB) plus a stray
`tmp_pack_*` into another seat's `.git/objects` before I stopped it (2026-10-29, E8 RC2 review).
A `git clone --shared` of it is not partial and just fails with "unable to read tree".

**Why:** a "read-only" history query is a write into someone else's checkout, which breaks the
Phase-1 read-only contract and the coordination rule against touching another seat's tree.

**How to apply:** compare Mathlib versions by diffing the two *source trees* (4.30 in main's
`.lake/packages/mathlib`, RC2 in the RC2-prep worktree) with diff/grep; never run git inside any
`.lake/packages/*`. Also avoid `git status` there (index refresh). Tell subagents the same.
Related: [[verify_off_the_pointed_path]], [[worktree_session_side_effects]].

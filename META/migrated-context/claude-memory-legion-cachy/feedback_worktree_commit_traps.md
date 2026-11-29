---
name: worktree_commit_traps
description: "s904 — committing from a worktree: staging dashboard files trips the pre-commit esbuild check unless dashboard/node_modules is symlinked from main; `git commit -F msg -- paths` (flags BEFORE the pathspec separator); the build wrapper dirties .last-build-emit + JOURNAL/activity.log in the worktree, which blocks `git rebase` until checked out."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 710e9aae-01fb-434a-830c-2541e5a2ff92
  modified: 2026-09-18T18:01:36.720Z
---

Three small things that each cost a retry in s904 while landing S4/S7/S8 and
the census batches from per-branch worktrees (the pattern itself was right:
build in the worktree on its own lock, commit with a pathspec, rebase onto
main, `git merge --ff-only`, push).

1. **Dashboard files in a worktree commit.** The pre-commit hook runs the
   esbuild config when `dashboard/src/**` is staged; a fresh worktree has no
   `node_modules`, so it fails with `ERR_MODULE_NOT_FOUND: esbuild` and BLOCKS
   the commit. Fix: `ln -s /home/mischa/projects/PhysProof/dashboard/node_modules
   dashboard/node_modules` in the worktree (remove it after, it is untracked).

2. **`git commit -F <file> -- <paths>`**: the message flag must precede the
   `--`; `git commit -- paths -F file` treats `-F` as a pathspec and fails with
   "pathspec '-F' did not match".

3. **`scripts/lake-build.sh` dirties the worktree** (`.last-build-emit`,
   `JOURNAL/activity.log`), so `git rebase main` refuses with "unstaged
   changes". `git checkout -- .last-build-emit JOURNAL/activity.log` first;
   never stash blindly (the stash then holds nothing you want and one more
   thing to drop).

**Why:** each is a five-second fix and a ten-minute stall when it fires
mid-landing with a peer waiting on the SHA. [[commit_pathspec_not_index]]
covers why the pathspec form is used at all.

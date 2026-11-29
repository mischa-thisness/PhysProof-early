---
name: apply-worktree-proof-builder-output-via-diff-and-cp-not-git-merge
description: "When a worktree-isolated agent develops a verified Lean proof, apply it by diffing worktree-vs-main and cp'ing the file (clean single add-hunk), never git-merge. Sidesteps the merge code-loss risk."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ed1a2797-5ae8-4027-bd8b-84fd43442cf3
---

**s576** — A worktree-isolated Opus agent built the analytic-orbit group law
(2-D summability + assembly) and returned a build-verified file. The safe way
to bring its work into the main tree is NOT `git merge` (see
[[feedback_worktree_merge_code_loss]]) but:

1. `diff MAIN WORKTREE_FILE` — confirm it is a **single add-hunk with 0
   deletions** (`diff ... | grep -c "^<"` → 0). That proves the worktree
   only ADDED content; nothing in main was changed/lost.
2. `cp WORKTREE_FILE MAIN` (or apply just the hunk). Byte-exact verified text,
   no transcription/HTML-unescape errors from copy-pasting the agent's prose.
3. Rebuild in main (`bash scripts/lake-build.sh <Module>`) + add `assert_no_sorry`
   guards; the agent's `#print axioms` claim is confirmed by the fail-closed guards.

**Why:** the worktree branches from HEAD-at-spawn, which may predate THIS
session's uncommitted edits. So **commit your own in-session work first**, then
the agent's worktree includes it and the diff isolates exactly the new lemmas.
If the agent had to sync prior-session commits into its worktree to build, the
diff still cleanly isolates the new content (0 deletions is the litmus).

**How to apply:** for any worktree proof-builder, instruct it to return the
verified file + confirm its module builds + `#print axioms` is clean; then
diff-and-cp rather than merge. Clean up with `git worktree remove --force` +
`git branch -D` afterward.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_worktree_apply_via_diff.md](feedback_worktree_apply_via_diff.md) — **s576** — Apply a worktree proof-builder's verified Lean output by diff-and-cp (confirm 0 deletions = clean add-hunk), NOT git-merge. Commit your own in-session work first so the worktree includes it.

---
name: feedback_index_can_go_backwards
description: "s894 + s895 — the git INDEX can hold AUTO-STATE blobs older than HEAD; check `git diff --cached` before any close-out or the commit publishes a regression"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0aeff275-f962-4433-9ee9-d7d9abb06d6b
  modified: 2026-08-31T18:13:19.120Z
---

**s894, and again s895.** Near close-out, `git status` showed `MM README.md`
and `MM ROADMAP.md`. The staged blobs were **behind HEAD**:

```
index        session 894 · heartbeats 632 · lean-files 405
HEAD         session 895 · heartbeats 634 · lean-files 408
working tree session 895 · heartbeats 637 · lean-files 412
```

A close-out that commits the index would have **published a regression** —
counts going backwards on the public README — while `git status` showed only an
unremarkable `MM`.

**Why:** the pre-commit hook refreshes `AUTO-STATE` markers and stages them.
When several commits land in a session, a blob computed early can sit in the
index while HEAD moves past it. The working tree is refreshed by later hooks;
the index is not. Nothing in the pipeline compares the two.

**How to apply:** before `make end` (or any close-out), run

```
git diff --cached --stat          # what is staged
git show :README.md | grep AUTO-STATE   # and is it BEHIND HEAD?
```

If the index is behind, `git restore --staged README.md ROADMAP.md
docs/QUICKSTART.md` — the working tree is correct and `make end` regenerates
these anyway. Twice in two sessions, so treat it as routine rather than
exceptional. Related: [[feedback_closeout_guard_drops_new_files]],
[[feedback_commit_pathspec_not_index]], [[project_doc_count_traps]].

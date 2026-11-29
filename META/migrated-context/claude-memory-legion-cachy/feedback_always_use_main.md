---
name: feedback_always_use_main
description: "Work directly on main — do NOT create feature branches; this overrides the \"branch first\" git default"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ca271a08-8aa2-41ad-8649-46d266edd87a
---

**s614 (2026-06-09)** — Mischa: **always use `main`.** Commit and push directly to
`main`; do NOT create or work on feature branches.

**Why:** the long-lived `s614-emission-feed-overhaul` feature branch had drifted 78
commits ahead of `main` (the sourcehut/forgejo log defaults to `main`, so a whole
session's work was invisible there — Mischa asked why). He wants `main` to always be
the live, visible branch.

**How to apply:**
- This **overrides** the CLAUDE.md / harness git default "If on the default branch,
  branch first." Do NOT branch off main. Stay on main.
- Commit to main when asked; push to BOTH remotes (`origin`/forgejo +
  `sourcehut`) so the mirrors stay in sync (sourcehut had drifted behind).
- Merging a feature branch → main: it was a clean fast-forward
  (`git branch -f main HEAD` then `git checkout main`, no working-tree change since
  same commit), then `git push origin main` + `git push sourcehut main` (both ff).
- Caveat that still applies ([[project_concurrent_committer_main]]): a concurrent
  loop/session shares this working tree + HEAD + index. On main this means concurrent
  commits land on main too (the desired end state). Still `git diff --cached` before
  every commit and never amend/rebase/reset shared history.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_always_use_main.md](feedback_always_use_main.md) — **s614 (2026-06-09)** — ALWAYS use `main`; do NOT create feature branches (overrides the "branch first" git default). Push to BOTH origin+sourcehut. s614 branch was merged to main via clean ff when it had drifted 78 commits ahead (invisible in the main-default log).

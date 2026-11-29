---
name: worktree-merge-hooks-and-shared-refs
description: "2026-10-31 — merging main into a worker branch: dashboard commit gate fails without node_modules (use SKIP_DASHBOARD_CHECK=1 only when dashboard changes come from main); hooks take minutes; origin/main is shared across worktrees, so pin SHAs"
metadata:
  node_type: memory
  type: feedback
  originSessionId: d9b50abe-61da-4f0e-9dbc-361e8579a13e
  modified: 2026-10-31T23:35:32.169Z
---

Three traps hit while merging rc2 main into a worker branch (2026-10-31, honesty loose ends):

1. **Dashboard gate.** A merge commit stages main's `dashboard/src/` changes, so `.githooks/pre-commit` runs `check-dashboard-build.sh`, which fails in a worktree with no `dashboard/node_modules` ("dashboard esbuild build failed"). When every staged dashboard change comes from main (check `git diff --cached --name-only origin/main`), commit with `SKIP_DASHBOARD_CHECK=1` and keep the other hooks. Don't symlink node_modules (see [[worktree_commit_traps]]).
2. **Slow hooks.** `sorry-db-guard.sh` and gitleaks over a 200-commit merge take several minutes; run the commit in the background and wait on the PID, not with sleep.
3. **Shared refs.** `refs/remotes/origin/main` is shared by every worktree of the common git dir; another seat's fetch moved it mid-check (f3f5a99fc → 8662eb646), so a diff "vs origin/main" suddenly included main's newer files. Pin the full SHA in every comparison and receipt.

Also: a line-wrapping helper must keep `-- ` on continuation lines of `--` comments; a code-token identity check caught the two places where a wrapped comment tail became code.

**Why:** each cost a failed or misleading step.
**How to apply:** before a merge commit in a worker worktree, check staged dashboard paths, background the commit, and pin base SHAs in scripts.

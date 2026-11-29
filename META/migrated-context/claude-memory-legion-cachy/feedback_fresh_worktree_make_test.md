---
name: fresh_worktree_make_test
description: "2026-10-11 — `make test` in a fresh .claude/worktrees worker fails on environment gaps, not the diff; four known causes"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 366a3609-f701-43d3-bd47-bae88dec57ea
  modified: 2026-10-11T22:28:16.390Z
---

`make test` (fail-fast umbrella) is not green in a fresh worker worktree, even
for a one-line Lean change. Measured 2026-10-11 at base b7ed9788c (task
hydrogen-all-z-2026-10-11, receipts in `META/hydrogen-all-z-2026-10-11/`):

1. `check-doc-freshness.py --self-test` fixture `heartbeats-stale` needs the
   gitignored `heartbeats.json`; generate it locally with
   `python3 scripts/extract-heartbeats.py` (writes only that file).
2. `docs-gate-selftest` fails its met-contract case under a
   `.claude/worktrees/...` path. Reproducing it needs a synthetic transcript,
   which the auto-mode classifier blocks as transcript tampering; don't retry.
3. Three node tests need `puppeteer`; worktrees have no `dashboard/node_modules`.
4. `tests/header-stats-regression.mjs` C3 fails with `refreshLiveActivity is
   not defined` at that base: a real stale test, not environment.

**Why:** the umbrella stops at the first red step, so later steps never run.
**How to apply:** run the steps after the first failure one by one and record
pass/fail per step. Report the env failures as outside the diff, and leave
the deciding run to the integrator's canonical checkout. Related:
[[worktree_agents_need_warm_cache]], [[worktree_commit_traps]].

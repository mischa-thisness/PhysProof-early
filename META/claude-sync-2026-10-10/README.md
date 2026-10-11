# Cross-surface sync after the Codex usage-limit stop (2026-10-10/11 UTC)

Author: Claude (Claude Code thread in the PhysProof Project), at Mischa's request
("do it to it, codex has unfinished branches, investigate accordingly").

## What was out of sync

At 2026-10-10 23:45 UTC:

- Forgejo `main` and SourceHut `main` were both at `b549aedc1`.
- The primary checkout's `main` was 14 commits behind, at `48ee95d0d`.
- The live site served `e32458f17`. That is the head of
  `codex/experimental-validation-2026-10-09`, which was not merged into main.
  See `pre-sync-freshness-fidelity.json`.
- Both Codex threads had stopped at 19:37 UTC with `usage_limit_exceeded`,
  according to the `~/.codex/sessions` rollouts. The glossary coordinator's
  last message said it was about to merge that published hydrogen revision
  into `codex/glossary-audit-tooltips` before rolling out the glossary. The
  hydrogen deploy's final full-tier freshness check had reported one STALE
  value (`census_current`).

## What was done

1. Merged `e32458f17` into `codex/glossary-audit-tooltips` at `3854b6dcb`.
   The merge was clean. Result: `008b8269f`.
2. Committed, byte for byte, 227 files that existed only as untracked copies
   in the experimental-validation worktree, the primary checkout and the
   glossary worktree (`868324ce8`). JOURNAL/session-936.md takes the copy
   that contains every line of the other three copies.
3. Ran `bash scripts/lake-build.sh`: 9000 jobs, exit 0 (`full-build.log.gz`).
   The `make conditional-form`, `axiom-discharge`, `exfalso` and
   `unused-hyp` reports changed only in their timestamps. Ran
   `make axiom-carriers` to refresh the census.
4. Dashboard smoke: every hard assertion passed. The one soft warning is the
   existing D3 fallback warning (`dashboard-smoke.log`).
5. Pushed `868324ce8` to `main` and to `codex/glossary-audit-tooltips` on
   Forgejo and SourceHut.
6. Ran `make deploy` from the glossary worktree (`deploy.log`). Layers 1–5
   all passed, and Layer 5 header freshness reported 0 STALE, 0 FIDELITY and
   0 REGRESSED. The live `/api/state` reports `git_hash 868324ce8`, synced
   at 2026-10-11T00:21:07Z.

## Left as found

- `~/.codex/worktrees/compassionate-intelligence-paper` holds uncommitted
  Lean work that has not been built: `CompassionateDecision.lean`,
  `CompassionateDecisionAudit.lean`, a `PhysProof.lean` import, continuity
  record `4009fed8…` and paper build outputs. Nothing from it was merged.
- The other merged Codex worktrees contain only generated noise and `output/`
  browser receipts.
- `python3 scripts/session-record.py check --session 936` still reports the
  existing aggregate conflict flag. Session 936 has not been closed out.

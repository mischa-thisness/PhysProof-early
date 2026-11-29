---
name: physproof-s954-parallel-programmes
description: Two owner-approved remediation programmes ran on the same tree on 2026-10-13 — my s954 audit remediation (integrator, Mac seat) and a peer Claude session's "optimization audit" (claude/opt-* branches, 13 packages) — with the partition and integration order agreed between them
metadata:
  type: project
---

On 2026-10-13 Mischa said "do all of this" twice: to my session (the s953 Mac-seat audit report → session 954 remediation, I am the named integrator; fleet branches `claude/s954-{A1,A2,B,C,D1,D2,E,F,G,H,I1,I2}` in `.claude/worktrees/s954-*`) and to a peer Claude Code session `89f58068…` ("physproof-alpha-a5", socket `uds:/tmp/cc-socks/5368.sock`) whose read-only optimization audit lives on branch `claude/opt-audit-record` (`META/optimization-audit-2026-10-13/{README,report}.md`, 13 packages `claude/opt-*`, unassigned investigation `optimization-2026-10-13`, worktrees under `~/projects/PhysProof-alpha-wt/<task>`).

- **Agreed partition (my message 2026-10-13 ~10:00 MDT):** the peer holds opt-hooks-daemons, opt-loop-efficiency, opt-instrument-fixes, opt-tests-ci, opt-docs-context, opt-governance, opt-dashboard, opt-lean-build-tooling until my fleet lands on main, then rebases and submits only the deltas; it may proceed now with opt-evidence-receipts and opt-lean-hygiene (avoiding H's modules); opt-toolchain-v4.34.1 (Level 3; the approved proposal on file is prop-2026-08-02-006 for v4.32.2) and opt-mathlib-imports go last, after a full build.
- **Case collision:** peer renames `META/s912-unbounded-scope/plan.md` → `plan.progress.md` (submitted first, task opt-audit-record at 5369257d7); my D1 renames to `plan-log.md` — at integration take the peer's name and drop D1's rename.
- **AUTONOMY.md:** my F package takes v1.7 under approved `prop-2026-10-13-002`; the peer's docs package must use v1.8 with its own proposal record.
- The spurious live build event `8572b455…` was caused by the PEER's grep (their disclosure), not my agents; correction event emitted under s954 at 09:58 MDT.
- The peer already did local housekeeping on this Mac: deleted the three patch-equivalent branches, removed the `build-vitals-evidence` and `session-replay` Codex worktrees (untracked logs preserved under `~/projects/PhysProof-alpha-preserved/`), expired packs (.git 1.24 GiB → 741 MiB); kept stash@{0}.
- Integration rule I committed to: submitted SHAs only, after review + full build, closed with `coordination.py integrate`; one lean process at a time on this 18 GB machine; message the peer before the full build and when main moves.

**How to apply:** before integrating anything, `python3 scripts/coordination.py status`; check both programmes' receipts; never merge a branch that is not submitted. Related: [[physproof-audit-2026-10-12]], [[physproof-sync-architecture]].

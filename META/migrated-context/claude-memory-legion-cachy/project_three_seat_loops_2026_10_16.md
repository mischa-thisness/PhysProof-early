---
name: three-seat-loops-2026-10-16
description: "2026-10-16/17 — Gemini 4 Argon (Antigravity) runs the autonomous loop in the MAIN checkout as integrator (session 957, cold start 02:54Z); Codex runs 'repeated isolated worker tasks' (claims + LAKE_NO_EMIT=1, unassigned); Claude runs the same worker loop; never make loop-start in main"
metadata:
  node_type: memory
  type: project
  originSessionId: e11c73c8-be28-464d-ad5c-5daf7decc356
  modified: 2026-10-17T17:17:16.480Z
---

**State on 2026-10-17 ~04:00Z.** Mischa asked Claude to "make session-loop" concurrently with
Codex and Gemini, both already looping. Measured: `.session-number` 957 claimed by
"Gemini 4 Argon (Antigravity loop integrator)" via `make loop-start` in
`/home/mischa/projects/PhysProof` (events in `JOURNAL/events/957/`, journal 957 written,
commit b1b15403c unpushed on top of origin/main 09ba3f42d). Per COORDINATION.md the running
loop's main checkout IS the integrator, so a second `session-loop.sh start/resume` in main would
hijack s957 (`require_canonical_lifecycle` refuses it from any worktree anyway).
Codex's mode (META/concurrent-loop-2026-10-16/coordination-start.json in
`~/.codex/worktrees/concurrent-loop-review/PhysProof`): "Repeated isolated worker tasks alongside
Gemini canonical loop", no session assignment, investigation receipts, `LAKE_NO_EMIT=1`.
Codex active claims that night: wilson-transfer-l2-2026-10-16 (WilsonTransferL2.lean, L2 transfer
operator on the 4^4 torus = RQ-4 ingredient), wilson-block-operator-2026-10-16, and
concurrent-loop-review (docs/GOTCHAS.md inner-product note). Gemini's stated next step:
spectral-gap bounds on TorusPlaq d (2m) joining WilsonOSTransferKernel/SpectralCorrelationDecay/
WilsonTransferSquareRoot — treat as taken.

**Decision (Mischa, project thread, 2026-10-17 14:30Z): "Yes" — keep the Gemini loop as integrator;
Claude and Codex are workers submitting fixed SHAs through the registry.** Re-measured then: loop runs
`session-loop.sh resume` in main (parent Antigravity language_server, holds `.session-loop.lock`),
s957–966 signed "Gemini 4 Argon". Review follow-ups: [[gemini-wilson-review-2026-10-17]].

**Why:** the loop lifecycle is single-owner shared state (see [[lifecycle-not-concurrent-safe]]);
"make session-loop" for a non-integrator seat means a WORKER loop: fetch origin/main → worktree
under `.worktrees/claude-<task>` (never /tmp) → `scripts/setup-worktree.sh` (reflink .lake) →
`coordination.py claim` from inside the worktree with `PHYSPROOF_AGENT` set, token kept in the
session scratchpad → prove with `LAKE_NO_EMIT=1 bash scripts/lake-build.sh Module` → META/<task>/
receipt → commit owned paths → push `claude/<task>` → `coordination.py submit --evidence` →
next target. No emit.sh (unassigned session), no `make end`, no deploy; PhysProof.lean root
wiring is requested in the submission.
**How to apply:** at the start of any PhysProof session run `python3 scripts/seats.py --fetch
--live` and `coordination.py status`; if a loop is active in main, work as a worker.
Ultracode scouting of all 258 declaration-level axioms ran 2026-10-17 (workflow
physproof-worker-scout); its chosen streams are recorded in the s957-era registry tasks
named `claude-*-2026-10-16`. Related: [[claude-codex-coordination]], [[codex-worktrees]],
[[worktree-session-side-effects]].

---
name: project_never_give_up_rebuild_2026_06_18
description: 2026-06-18 effort/attempt procedure audit + full R1-R7 never-give-up enforcement rebuild
metadata: 
  node_type: memory
  type: project
  originSessionId: 74a98f42-12f2-49ab-82a5-e7dc4de5b72e
---

**2026-06-18** — Audited effort/attempt procedures (54-agent workflow), then did
the full **R1–R7 never-give-up rebuild** Mischa approved ("keep trying the hard
problems, never give up, brute force if need be").

**Audit verdict:** the effort system was *descriptive, not prescriptive* — RED
"keep trying" was computed and **nothing acted on it**. 5 confirmed anti-persistence
mechanisms: RED discarded at make end (`end-session.sh:351` `>/dev/null`); no rot
detector; priority ranker penalized attempts+difficulty (`-attempts*2 -diff*3`
"diminishing returns"); exhausted-gate one-way-excluded after 3 dispatches
(`meta-orchestrator.py:295`); `make prove` launched nothing yet logged fake
ladder-5 credit. ALL 12 attackable targets had **0 genuine proof attempts**
(every logged "attempt" was a `verification:`/POSTMORTEM bail = "surrender dressed
as diligence"). Refuted: LAND regime is NOT a giving-up hatch; token bail-table
doesn't override the 5-attempt floor. Report: workflow output; plan +
checklist in `META/never-give-up-rebuild-plan.md`.

**What shipped (all tested, working tree was dirty at session end):**
- **R6** honest open count **23→12** — 11 `permanent-by-design` admissions
  reclassified `stuck`→new `permanent` status (scanner PRESERVES status, so it
  sticks); excluded from `total`; effort raw_verdict N/A. Touched: `_sorry_stats.py`,
  `sorry-scan.sh` (stats + node-derivation), `update-sorry.py`, `effort-check.py`.
- **R3** NEW `scripts/_persistence_score.py` = ONE canonical base score (under-floor
  boost + staleness boost + difficulty-positive; NO attempt penalty). Imported by
  `next-target.py` + `contagion-priority.py`. Frozen-12 now rank to the TOP.
- **R2** `scripts/effort-rot.py` rot detector + `last_attempt_session`/`last_real_attempt_session`
  in `attempt-log.py`. "Real attempt" = NOT `verification:`/POSTMORTEM (the bail
  markers). Wired into briefing (`compose-briefing.py`) + PROOF-regime action
  (`regime-detect.py`) — both name the most-neglected target.
- **R1** `effort-session-audit.py` RED-rot gate: make end FAILS if session touched
  proof work but advanced 0 RED targets with a genuine attempt. `EFFORT_AUDIT_SKIP=1`
  bypass (shell). Pure non-proof sessions exempt.
- **R4** `meta-orchestrator.py` exhausted → ESCALATE (switch engine), never exclude.
- **R5b** `scripts/brute-prove.py` = REAL in-process tactic sweep (rfl/simp/decide/
  omega/aesop/nlinarith/… each its own `lake build`, early-exit, ALWAYS reverts unless
  `--apply`) + AXLE (`axle.py` sorry2lemma/disprove) + parallel. `make brute`/`make rot`.
  Live-tested: edit→build(1-3s warm)→detect→byte-identical revert confirmed.
  R5a: removed `parallel-prove.sh` fake dispatch credit.
- **R7** `effort-check.py` tracks `real_attempts` (PROOF_FAMILIES: mathlib-lookup/direct/
  decomposition/alt/parallel/brute/axle) — **0 real attempts ⇒ forced RED** (closes the
  "log verification bails to clear the floor" hole). `is_statement_finding` now requires
  EVIDENCE (counterexample/false-statement tag), not a bare `STATEMENT:` reason.
  Binding-rules section added to `docs/EFFORT-PROTOCOL.md`.

**Gotchas:** brute-prove sorry-locator must be block-comment-aware AND terminate the
decl span on `axiom`/`inductive` (the H0 bug: span over-ran into the next decl's
docstring, found a 2nd "sorry" in a `/-- -/` comment). Scanner preserves any truthy
`status`, so new statuses persist across `make scan`. SheafOfSorries builds in ~1s
warm. See [[feedback_closeout_via_make_end]] — close out via `make end` (will
propagate 23→12 to CLAUDE.md/README/dashboard). [[feedback_effort_protocol]] superseded
in spirit: the floor is now GENUINE attempts, enforced not advisory.

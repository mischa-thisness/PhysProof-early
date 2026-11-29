---
name: output_scan_fails_open
description: "s901 — an engine that decides 'did it work?' by string-matching build output fails OPEN on a missed match; brute-prove.py reported a 33-attempt wall CLOSED because its sorry-guard used straight quotes and Lean emits backticks"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 270779d3-a3c2-4121-a95a-7092f777c252
  modified: 2026-09-01T02:35:58.874Z
---

**s901.** `brute-prove.py` reported `horizontalLift_exists_unconditional`
CLOSED by `hint`. It was not closed. `hint` **admits** the goal with `sorryAx`
when none of its candidates closes it, and the engine's cleanliness guard
spelled the warning `declaration uses 'sorry'` with STRAIGHT quotes while Lean
4.30 emits BACKTICKS: ``declaration uses `sorry` ``. Neither of its two guards
ever matched, so an admitted goal read as a clean build. Pointed at *any*
target it would always have "won" on `hint`; with `APPLY=1` it would have
written the `hint` into the tree and recorded a `sorry` as a proof. It had
exactly one recorded success in the project's history and that was it.

**Why:** a missed string match fails in the *flattering* direction. The guard's
job is to say "no", so failing to fire means "yes" — success. Every other bug
class here (a wrong regex in a detector, a stale path) makes a check noisier or
blinder; this one makes it *congratulatory*, which is the direction nobody
audits.

**How to apply:** when a check decides an outcome by scanning tool output, pin
the exact bytes the tool emits in a fixture and mutate it — copy the script,
restore the old predicate, and require the fixture to flip. Prefer a predicate
split out as a pure function (`_output_is_clean(rc, out)`) so the fixture needs
no build. And prefer *positive* evidence of success (the declaration's axiom
closure) over *absence* of a failure string, wherever it is available.

**Sibling found the same hour**, and it is the live-state variant of
[[validate_the_control_negated]]: `docs-gate-selftest`'s negative control ran
the hook against the REAL session transcript, asserting that the running
session had not read its docs. It inverts — a compliant session makes the
control FAIL — so it had been passing *because* sessions were skipping the
docs, i.e. because of the failure it exists to catch. A control must read a
fixture, never the state it is embedded in.

Related: [[a_gate_audits_its_scanner]], [[mutation_beats_coverage]],
[[fixture_must_reach_the_branch]], [[new_detector_first_run]],
[[gates_that_cannot_fail]].

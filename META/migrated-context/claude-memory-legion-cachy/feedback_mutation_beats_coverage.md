---
name: feedback_mutation_beats_coverage
description: s861 — prove a new fixture entry is load-bearing by planting the bug it exists for; coverage cannot tell an entry that asserts from one that merely executes
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2cd22df8-121b-4c95-a15a-5171fd344499
  modified: 2026-08-20T21:31:52.935Z
---

**s861** — A coverage number moves the same whether a new fixture entry
**asserts** anything or merely **executes** a branch. Adding the `Set.Iic` cases
moved `detect-empirical-slack` from 83 % to 84 %; that delta would have read
identically if the entries asserted nothing.

What settles it costs one `cp`, one edit and two runs: copy the detector,
introduce the exact defect the entry exists to catch, and require `--self-test`
to flip **PASS → FAIL naming that entry**.

    # plant the transposition: Iic/Iio read as LOWER bounds
    - if head in ("Set.Ici", "Set.Ioi"):
    + if head in ("Set.Ici", "Set.Ioi", "Set.Iic", "Set.Iio"):

    broken.py  --self-test  ->  FAIL, naming both new entries by CLASS
    good.py    --self-test  ->  PASS

**s906 refinement — not every red mutation is the same evidence.** An
adversarial verifier reviewing six mutation tests on a Lean build split them in
two: four failed at `omega`, and two failed because the mutated file would not
ELABORATE (a `le_rfl` type mismatch, a stuck typeclass instance). Only the four
are genuine mathematical negative controls. **A mutation that fails to
elaborate shows the proof SCRIPT is load-bearing; it does not show the mutated
STATEMENT is false** — which is the thing a control is supposed to establish.
When a mutation goes red, check WHERE: an elaboration error is a weaker result
than "it elaborated and then could not be proved". The same review caught a
duplicate: a control I ran from the orchestrator seat was the identical
one-character mutation the building agent had already run, byte-identical
error. An independent re-run is still a check, but it is one control, not two —
diff your mutants before counting them.

**Why:** it is the only evidence that separates a test from a line of coverage,
and it is the same move `Validation/MutationTest.lean` already makes on the
physics side — applied to the detectors that audit it. Pairs with
[[fixture_must_reach_the_branch]]: reaching the branch is necessary, asserting
on it is what makes the reaching count.

**How to apply:** assert the *output that the plausible mutant would change* —
here the discrimination **class**, not merely that the bound parsed. When no
plausible mutant is obvious (a lexical detector like `detect-unrealized-clause`),
treat that as a signal the detector is under-specified rather than as an
exemption. Logged as `pexp-861-01`, rechecks s865. Related:
[[new_detector_first_run]], [[validate_the_control_negated]],
[[a_gate_audits_its_scanner]].

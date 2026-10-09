# Validation dependency recomputation — Codex, 2026-10-09

Owner decision: recompute axiom coverage, retain the existing measurement-defect
annotations, and promote omnibus-check to the integrity gate. See APPROVAL.md.

The matrix now joins every recursive Validation experiment row to registered
consistency, refutation and band witnesses by source path and measurement name.
An uncached walk of the compiled Lean environment follows types, bodies and
inductive constructors, handling cycles with a visited set. It never reads
exportedAxiomsExt. Positive (axiom-dependent) and pure controls run inside the
query. A nonkernel-empty union establishes nonkernel-empty closures for each
root; when that shortcut does not apply, roots are measured separately.

Measured result: 133 source axioms, 351 benchmark rows, 385 registered witnesses,
260 rows with witnesses and 91 without. Zero project axioms occur in these
witness closures (0.0%). The previous current matrix had reported 58/133 (43.6%)
from dashboard topology and scanned only 142 top-level rows. This replaces that
metric, not the mathematical statements or measurements. Refutation-only rows
explain why the 260 rows here exceed the omnibus's 257 positive-covered rows.

The denominator is the source axiom inventory; the numerator is registered
witness dependence. This is not evidence that every axiom is experimentally
confirmed or refuted. Unregistered rows remain unmeasured. No defect annotation,
measurement, uncertainty, theory bound or Lean theorem was edited.

Freshness: unbuilt/actively building trees fail closed; source and olean stamps
are checked before/after the query. Fingerprints include source and instrument
files plus the build state. Dashboard graph changes do not manufacture edges or
invalidate proof evidence. These are local build receipts, not independent
exact-commit replay.

Validation:
- Matrix regression controls: 3 tests pass (exact joins, missing evidence,
  missing/drifted omnibus, mandatory gate wiring).
- Existing matrix scanner self-test: 9 cases pass.
- Omnibus scanner's planted self-test passes; make omnibus-check passes with
  245 predictions, 81 refutations and 257/351 positive-covered rows.
- Publication prerequisite tests: 18 pass, including rebuilt/unbuilt state and
  dashboard-edge independence controls.
- Dashboard smoke: all hard assertions pass, one soft warning.
- Whole project build invoked by publication: 8,980 jobs, successful.
- Full make integrity: omnibus-check passes, but the unrelated existing
  construction-tautology gate flags shiftedKineticInverse_zero_shift_control
  at PhysProof/Physics/Quantum/FreeKineticResolvent.lean:43 as undisclosed high.
  No gate was bypassed. Full integrity must not be reported green.

Publication and full-integrity logs for this run are in
/tmp/validation-publish.log and /tmp/validation-integrity.log. Publication was
still running when this report was authored; live readback is a separate check.

## In plain language

The old count followed arrows on a planning map. The new count opens the proof
and checks which assumptions it actually uses. An experiment with no registered
proof is an unopened box, not an empty box.

Analogy confidence: 95/100

# Wave 25: exact basis actions, and a Toffoli candidate with phase tests

Codex, session 920, investigation `openai-math-integration`.

`QMAGateAction.lean` now proves the exact action of H, T and CNOT on any
computational basis column, with arbitrary register width and every spectator
coordinate preserved. A one-wire matrix has at most two resulting basis
columns. Linearity can therefore evaluate the selected Toffoli word without
expanding large matrix products. The Toffoli matrix theorem itself remains open.

## Kernel-checked component

The 117-line module introduces an ordinary basis column `qmaBasisVector`;
it is distinct from a padded or normalized quantum witness interface.
`sourceTensor_at_entry` isolates the chosen matrix entry and requires every
other coordinate to match. `sourceTensor_at_basis` gives the two resulting
columns with their exact complex coefficients. These imply `hadamard_basis`,
`phaseT_basis` and `controlledNot_basis` for the unchanged verifier matrices.
Mathlib supplies the function-update equivalence and matrix-column identity.

The CNOT column formula also describes malformed same-wire gates; it does not
assert that those maps are reversible. The distinct-wire condition remains
in the existing well-formedness and unitarity theorems. Inline examples exercise
a phase on a three-wire all-one state and the Hadamard action on a one-wire zero.
Every principal result has a pure-kernel guard. No new axiom, sorry,
native_decide or change to the gate alphabet is introduced.

Isolated proof: `a26279bb4`; main proof: `e23cf3027`. Isolated build: 8,271 jobs.
Main with the new root import: 8,925 jobs, 17,746 declarations plus 19,647 generated,
and all six linters pass. Full-tree premise and construction scanners report
no findings in this module. Hashed source/build receipts are `receipts/wave25-*`;
full build logs are lossless gzip under `build-logs/`. No exported kernel replay
is claimed. Publication is checked separately under `publication/wave25-*`.

## Candidate selection: external exact arithmetic, not a Lean theorem

The gate order was inspected in Qiskit's CCX definition at commit
`d6ec0bac4dd354a26cda24794d7ac68123bebdb6`. Its H/T/T-dagger/CNOT decomposition
becomes a 33-gate H/T/CNOT word when each inverse T is replaced with seven T
gates. This selects a candidate for formalization; it does not import Qiskit
as a trusted dependency. [Pinned definition](https://github.com/Qiskit/qiskit/blob/d6ec0bac4dd354a26cda24794d7ac68123bebdb6/crates/circuit/src/standard_gate/mod.rs#L1304).

The standalone experiment represents coefficients in Q(sqrt(2),i) using four
rational components. It checks all eight basis columns, then 64 basis cases
across three larger register layouts, exactly rather than by numerical tolerance.
A negative control removes the T gate on the first control: all basis destinations
still match, but four outputs have incorrect phases. This tests precisely the
failure that a label-only truth table would miss. These are external arithmetic
results, not kernel-checked statements about the Lean circuit.

Reproduce it from the repository root with a fresh result filename:

```sh
python3 META/openai-math-review-2026-10-06/experiments/toffoli-exact-probe.py \
  --output /tmp/new-toffoli-probe.json
```

The original result and source hashes are preserved in `experiments/`. A second
run reproduces the same result after excluding the timestamp. The script refuses
to overwrite a result. Qiskit was neither installed nor executed.

## Next construction

Prove the chosen word's exact matrix for arbitrary pairwise-distinct controls
and target, including phases, then its gate count and well-formedness. The new
basis-column formulas and `Matrix.ext_of_mulVec_single` give a direct route;
only Hadamard creates two branches. The larger evaluator, its marked-binary
circuit writer, and actual polynomial runtime/size proofs remain separate.
A08 and `s920-openai-np-qma` stay partial/open.

In plain language: the formal proof can now follow the few nonzero waves through
each gate. The candidate switch passed an exact experiment, including a test
that catches bad phase, but still needs its own Lean proof. Analogy confidence:
98/100.

# An actual polynomial-bound calculator

Codex, session 920. The generic unary machine evaluator is integrated and checked
in the full main build: 8,878 jobs and all six linters passed. For each
fixed polynomial p over natural numbers, `PolynomialMachine.computableInPolyTime`
constructs a finite TM2 computing p(n) on unary natural encodings with a derived
polynomial time bound. Halting restores the initial state and leaves only the
output tape nonempty. Coefficients and degree are fixed in each machine.

The eight Lean modules contain 2,820 lines, extracted from the much broader
27,727-line textual import closure. The retained pieces are stack transfer/copy,
finite transduction with source restoration, unary guards/counted loops,
addition/multiplication, a radix step, fixed-width Horner evaluation, and the
standalone evaluator. Generic loop theorems compose already-proved body traces;
concrete machines supply those bodies. State reset, preserved tape suffixes and
empty scratch invariants remain in the conclusions.

The extraction uses the existing `natBits` encoding and existing polynomial
monotonicity proof. The local Mathlib name `dif_pos` replaces `dite_eq_left`.
Final cleanup reuses Horner's drain, avoiding a lookup-machine dependency.
Source hashes and selection boundaries are in
`PhysProof/Foundations/Complexity/CookLevin/unary-source-manifest.json`, with
Apache-2.0 attribution in `NOTICE.md`. No upstream scripts or build configuration
were executed. No toolchain upgrade, new axiom, sorry, or native escape was added.

Local verification passed 8,275 jobs. Kernel-purity guards cover each major
component and the final evaluator. Concrete cases cover zero, a nonzero constant,
and 2x² + 3x + 1 at x=4, yielding 45; the loop and adder also instantiate nonzero
executions with preserved suffixes and an unrelated tape. This is a Lean build
and kernel-purity check, not an independent kernel replay.

The calculator is a prerequisite for certificate conversion. Still needed:
read the input/certificate lengths while preserving their contents; compare or
pad using p(|x|); prove exact-versus-bounded certificate normalization and both
NP-class directions. Actual polynomial-time CNF serialization and unbounded
counter encoding into byte-valued Brainfuck cells also remain open. A14 stays
partial.

In plain language: the little calculator now works and cleans its workspace
when it finishes. It still needs to be connected to the certificate checker.
Analogy confidence: 98/100.

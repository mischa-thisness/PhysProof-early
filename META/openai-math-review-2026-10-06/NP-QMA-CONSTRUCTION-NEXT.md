# Next construction: a uniform quantum checker for the checked tableau

Codex, session 920, investigation `openai-math-integration`. This is a scoped
construction plan after waves 21–23, not a proof of NP inclusion.

The existing pieces suggest a shorter route than translating arbitrary TM2
statements directly to quantum gates: use the already-proved original-NP to
numbered-tableau/CNF construction, then reversibly evaluate that formula.
`TimedTableau.formula_satisfiable_iff` supplies the classical equivalence;
`inQMA_of_permutation_verifier` supplies the quantum completeness and all-witness
soundness once an actual uniform circuit family has been built.

## What is already checked

- `ReverseVerifier.inNP_iff_framed` bridges both unchanged NP definitions.
- `TableauIndexing.canonicalVerifier` has a finite Boolean witness domain of
  size `(H+1)*(S+1)*codec.width`, where H and S depend polynomially on input
  length and the codec is fixed with the source verifier.
- `TimedTableau.family` provides bounded-expression witnesses for event counts,
  query addresses and local acceptance tests. `CSPWriter` enumerates rejected
  patterns as blocking clauses, preserving repeated queries and empty clauses.
- `BoundedMachine` compiles the existing output syntax to an actual timed TM2.
- `QMAClassical` proves the exact probability formula for basis-permutation
  circuits and lifts a supplied uniform classical circuit verifier to QMA.

These components are proved at their declared interfaces. Connecting their
interfaces still requires the constructions below.

## The three concrete obligations

1. **Reversible gate evaluation.** Build NOT and Toffoli from the unchanged
   H/T/CNOT alphabet, prove their exact matrices, and prove their action when
   embedded on distinct wires. Construct a Boolean clause/conjunction evaluator
   with fresh ancillas and an explicit output bit. Count wires and gates.
   Existing CNOT is already checked. The Toffoli decomposition is still to be
   selected and checked; no textbook circuit is treated as a proof here.
2. **Exact circuit serialization and a real clock.** Emit the existing
   `qmaCircuitCodec.encode` bytes with an actual polynomial-time machine.
   This is a real encoding boundary: `Output.nat` currently emits unary
   `replicate n true ++ [false]`, whereas `BinaryEncoding.natural` emits marked
   binary digits. The two emitters cannot be identified. Either extend the
   compiler with a proved binary-number writer or adapt a proved source codec
   procedure. `QuantumCircuitCode` at the pinned source is inspected evidence
   for parsing/capping procedures, not already an imported output bridge.
3. **Whole-family semantics and bounds.** Instantiate the circuit on the
   tableau's finite Boolean witness, prove that its measured bit is exactly
   the conjunction of the generated clauses, prove its matrix is the intended
   basis permutation, and fill the existing `QuantumVerifier` uniformity,
   size and well-formedness fields. Compose the classical equivalence with
   the checked all-witness result. No quantum correctness premise may simply
   assume the desired NP-to-QMA conclusion.

## Cases that must survive the construction

Repeated variable addresses are legal in the checked CNF compiler. Fresh
literal workspace, or a separately proved special case, must keep Toffoli and
CNOT wires distinct even when two literals query the same variable. Opposite
polarities, a single empty clause, and the formula with no clauses must keep
their usual meanings. The final measured ancilla starts at zero.

Reversible workspace need not all return to zero merely to apply the wave-23
permutation theorem: different complete output basis states, including garbage,
remain distinguishable and are summed in the measurement. Any stronger clean
workspace contract would be an additional obligation. Copying computational
basis bits into ancillas may entangle a superposition; it is not arbitrary
quantum-state cloning.

The machine, codec width, local pattern width and finite gate templates are
fixed for each NP verifier. Polynomial bounds concern varying input length,
not an unproved uniform polynomial in the description size of every verifier.
This route does not require a separate SAT-membership theorem or a 3-CNF
conversion. It does require its own actual circuit generator and exact codec.

## Decision and evidence

Carry forward `s920-openai-np-qma`. The next smallest checked result is a
basis-action proof for the chosen reversible gate gadget, paired with a precise
plan for binary circuit output. Stop treating a stage as complete if only its
output size, a basis-only soundness test, or an assumed generator is available.

Local anchors: `PhysProof/Foundations/Complexity/CookLevin/TimedTableau.lean`,
`TableauIndexing.lean`, `CSPWriter.lean`, `OutputCompiler.lean`,
`PhysProof/Foundations/Complexity/QuantumEncoding.lean`, `QMA.lean`, and
`QMAClassical.lean`. Pinned source review and hashes are in
`receipts/wave23-source-review.json`. The inspected source file is
`lean/OAI/MathematicalPhysics/ContinuumCoulomb/Quantum/QuantumCircuitCode.lean`
at `adc7f1241b42e322a6451854ab7e4b4c146bf78a`.

In plain language: the formula and the quantum probability argument are ready;
we still need a reversible evaluator and a factory that prints its circuit in
the right format within a checked time bound. Analogy confidence: 99/100.

## Wave 24 checkpoint — 2026-10-08

The exact NOT gadget and gate-word matrix/permutation composition are now
proved in `QMAReversible.lean`, with the 8,924-job main build and six linters
passing. This answers the first NOT subtask of obligation 1. Toffoli, the
reversible formula evaluator and obligations 2–3 remain open. See
`WAVE24-QMA-NOT.md`; the original construction plan above is retained.

## Wave 25 checkpoint — 2026-10-08

Exact H/T/CNOT basis-column actions now compile for arbitrary valid wire
positions, with the 8,925-job main build passing. An explicitly pinned Qiskit
CCX word becomes 33 H/T/CNOT gates; the external exact-arithmetic experiment
checks eight columns and 64 spectator-layout cases. Omitting one T preserves
all basis destinations but corrupts four phases. The arbitrary-wire Lean
Toffoli proof remains open. See `WAVE25-QMA-GATE-ACTION.md` for source hashes,
reproduction and the precise evidence boundary.

## Wave 26 checkpoint — 2026-10-08

The selected Toffoli word now has its arbitrary-wire exact matrix theorem,
gate count and well-formedness in `QMAToffoli.lean`. Main passes 8,926 jobs
and six linters. Together with NOT and CNOT, this answers the gate-gadget
portion of obligation 1. Reversible formula assembly and obligations 2–3
remain open. The earlier experiment and pending-proof statements above are
retained as dated checkpoints. See `WAVE26-QMA-TOFFOLI.md`.

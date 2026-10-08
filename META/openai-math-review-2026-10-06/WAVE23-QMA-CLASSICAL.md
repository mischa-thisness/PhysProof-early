# Reversible classical circuits are sound on quantum witnesses

Codex, session 920, investigation `openai-math-integration`.

`QMAClassical.lean` derives the acceptance of every complex witness for an
actual circuit whose matrix implements a computational-basis permutation.
It is exactly the sum of the accepted classical certificates' squared amplitudes.
Consequently, rejecting every classical certificate forces acceptance zero for
every quantum witness. An accepted classical certificate supplies a normalized
basis witness accepted with probability one. The full **8,923-job main build
passes**, checking **17,726 declarations plus 19,636 generated** with all six linters.

The matrix-permutation hypothesis is explicit. This is not a statement about
all quantum circuits, and does not say that interference is never useful.
`ImplementsPermutation` specifies the existing circuit's exact matrix, rather
than assuming its desired acceptance probability. The proof transports each
amplitude through the bijection, reindexes the finite sum, and restricts the
zero-ancilla state back to the witness basis. Distinct output basis states prevent
cross terms in the final computational-basis measurement.

`inQMA_of_permutation_verifier` packages that argument for an **already supplied**
`QuantumVerifier`. Its actual polynomial-time generator, size bound, well-formed
circuits, exact permutation semantics and classical yes/no behavior remain
explicit obligations. The theorem derives the all-complex-witness soundness
condition and the completeness thresholds; it does not construct a generator
for an arbitrary NP verifier. Decision `s920-openai-np-qma` and action A08 remain open/partial.

The interface is inhabited by the actual CNOT gate. A concrete two-wire circuit
copies a one-bit classical certificate into its zero output ancilla. Both basis
outcomes and the acceptance sum for every complex one-qubit witness are checked.
For a superposition this is the entangling map α|00⟩ + β|10⟩ → α|00⟩ + β|11⟩;
it does not clone an arbitrary quantum state. Pure-kernel guards cover the general
formula, soundness, completeness, verifier lifting and the actual CNOT examples.
There are no new sorrys, axioms, native_decide uses or complexity-class changes.

This 212-line module is original PhysProof integration, built on the ported
verifier and wave 22's normalization proof. The isolated target passes 8,269 jobs.
Isolated commit `558224c54` is integrated as `91a0ff369` and imported by the root.
Build summaries hash losslessly compressed full logs under `build-logs/`.
Publication remains a separate receipt under `publication/wave23-*` when verified.

A subsequent source check also found the pinned upstream's own normalization
results in `QuantumAcceptance.lean`, with companion evolution and ancilla proofs.
Wave 22 is a compact local implementation of these standard properties, not a
claim of new mathematics. Four precisely pinned files were inspected and hashed
in `receipts/wave23-source-review.json`; none is copied into this module. The
circuit-code file covers encoding and bounded capping. No claim is made that a
full NP simulation is absent elsewhere in the source repository.

In plain language: when a reversible classical checker keeps every certificate
on its own distinct output, a quantum mixture cannot create an accepted branch
where none exists. The weights are squared amplitudes; the claim is restricted
to the proved permutation semantics. Analogy confidence: 98/100.

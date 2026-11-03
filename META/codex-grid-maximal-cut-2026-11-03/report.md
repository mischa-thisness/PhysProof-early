# Maximal entanglement across an equal-size grid cut

A grid region with as many sites as its complement now has an explicit normalized pure state whose actual reduced density matrix is uniform. Its entropy is exactly `A.card * log q`, for every positive on-site dimension `q`. The construction proves that the existing volume upper bound is attained on balanced cuts.

The new leaf is `PhysProof/Physics/Quantum/GridMaximalCut.lean`, in namespace `PhysProof.GridQuantumState`. It embeds `Ket.MES` through the existing `configurationEquiv` and a finite basis-label bijection. The new `traceRight_pure_reindexKet` lemma transports the actual partial trace through those relabelings. `reducedMState_maximalCutState` identifies the reduced state with `MState.uniform`; `vonNeumannEntropy_maximalCutState` then computes its entropy.

The consumer interface is:

```lean
exists_maximalCut_state (hq : 0 < q) (A : Finset (Vertex L))
    (hA : A.card = Aᶜ.card) :
  ∃ Ω : State L q, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω A = (A.card : ℝ) * Real.log q
```

The hypotheses compare finite site counts; they do not assume an entropy bound, an entangled state, or the desired conclusion. The two-by-two qubit example instantiates the premises and proves strictly positive entropy `2 log 2`. The empty-grid, one-dimensional-site example checks the zero-entropy boundary case.

## Evidence

- Base: `28f1b8a6dd4d8b0b1b074a8269609b6b80112d4a`, fetched `origin/main` when the worker was created.
- Final targeted wrapper command: `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridMaximalCut`.
- Final result: exit 0, `Build completed successfully (18304 jobs).` The leaf compiled in 11 seconds, with no leaf warning or error.
- Eight `assert_pure_kernel` guards passed, covering the construction, normalization, partial trace, uniform reduction, entropy, and existential statement. These guards permit only `propext`, `Classical.choice`, and `Quot.sound` in each declaration's transitive axiom closure.
- The first compile passed with two style warnings. Its log is preserved in `first-build.log`; the corrected final source and positive example passed in `final-build.log`. There were no failed compilation attempts.
- `validation.json` binds source/dependency identities, exact source SHA-256, cache provenance, commands, logs, and evidence limits. The build used a private copy-on-write cache seeded under the canonical build lock; it is incremental local evidence, not independent clean replay.

Independent source review by the Codex `loop_review` agent found the theorem substantive and noncircular. It caught an over-specific example docstring claiming two sitewise Bell pairs: the arbitrary finite bijection proves maximal entanglement across the balanced cut, but no sitewise factorization. The final wording now states exactly that. The reviewer then inspected final source SHA-256 `a456452d398853b79f9c9d2243a3820c2a16827c297cb5df8698ff2e4cda3f31` and its build log and returned PASS with no remaining actionable findings.

Inherited QuantumInfo warnings remain in the complete build log, including admissions outside the new declarations' guarded closures. Successful elaboration is not whole-environment axiom purity, and no clean replay or external-kernel acceptance is claimed here.

## Physical scope and handoff

This is a kinematic construction over the actual finite grid state space. It assumes no Hamiltonian, ground state, spectral gap, or local preparation circuit, and it asserts none. It does not prove or refute `uniform_area_law_unconditional`. Combined with a separate even-grid half-cut count, it can supply an explicit all-state obstruction to a lattice-uniform linear boundary law.

Owned paths are this new Lean leaf and this META directory. Existing definitions, theorem statements, canonical reports, root imports, journals, and permanent admissions were preserved. The integrator should add `import PhysProof.Physics.Quantum.GridMaximalCut` to the root library and perform the combined build and publication gates. Worker validation, submission, integration, and publication remain separate stages.

## Reflection in plain language

The cut is like two equally large address books. Each address on one side is paired coherently with one address on the other. Reading only one book leaves every address equally likely, even though the two-book state is pure. The verified entropy counts all those unresolved addresses, not the length of the line dividing the books.

Analogy confidence: 90/100. The analogy captures the uniform marginal and correlated labels, but an address book is classical: it omits coherent amplitudes and does not identify a local process preparing the quantum state.

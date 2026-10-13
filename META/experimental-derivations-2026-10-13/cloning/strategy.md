# Universal qubit cloning derivation

Author: Codex cloning derivation worker. Investigation: cloning-validation-optimality-2026-10-13.
Base: f965fdf8438e21d9178a0a6d2ea298c49b904fdf. No session number assigned.

The missing part of the existing experimental chain is the universal 1-to-2 ceiling,
not the Bužek-Hillery construction's achieved fidelity. Existing source at this base
has `BuzekHillery.cloneA_fidelity` and `cloneB_fidelity`, while the optimality substrate
only proves exchange-projector identities. Its claim that no CPTP/Choi vocabulary is
available is stale: the pinned Lean-QuantumInfo dependency supplies the actual channel
space, complete positivity, Choi correspondence, and trace-preservation lemmas.

The new proof ranges over every CPTP map from one qubit to two qubits. There are no
covariance or output-symmetry hypotheses. The operational fidelity of each clone is
the Born probability of the original pure-state projector on that clone. Average the
twelve probabilities (both clones for each of the six Pauli eigenstates). This average
is `Tr(J R)`, where J is the channel's unnormalized Choi matrix, J is positive
semidefinite and `Tr J = 2`. An exact sum of six positive rank-one matrices proves
`(5/12) I - R` positive semidefinite. Positive trace pairing then gives
`Tr(J R) <= (5/12) Tr J = 5/6`. If every pure input has both clone fidelities at least
F, the six-state average is at least F, proving the universal ceiling.

This is a finite dual certificate and a derivation from complete positivity and
trace preservation. It does not infer optimality from the hand-entered experimental
literal. Experimental consistency remains an interval comparison with measured data;
no theorem changes the measurement values, uncertainties, or accepted bands.

The six inputs include genuinely complex Y eigenstates. Omitting them would prove
only a restricted real-state test and produce a different ceiling. The transpose in
the Choi score is also essential and follows the dependency's output-times-input
index convention. The exact certificate is checked over complex matrices, without
floating point or native_decide.

In plain language: try every copier on six carefully chosen quantum states and add
its performance on both outputs. Positivity limits this total even for a copier
whose internal workings are arbitrary. Therefore no copier that promises the same
quality for all states can exceed five-sixths. Analogy fidelity: 92/100; the six
states are mathematical tests of a linear quantum channel, not a claim that six
laboratory observations alone establish universal performance.

The construction also supplies `bhChannel`, an actual CPTP witness from two
positive Choi outer products with partial trace equal to the identity. For every
pure input projector P, each clone fidelity is
`Re((2/3) Tr(P^2) + (1/6) (Tr P)^2) = 5/6`. Thus both halves of sharp
optimality are proved in the same unrestricted channel type by
`universal_cloning_optimal`; the theorem has a concrete nonempty witness.

Source checks: all three changed Lean modules passed the wrapper's targeted build
(8317 jobs). The `assert_pure_kernel` guards check the complete dependencies of the
Choi facts, six-state bound, witness, sharp optimum and validation bridges. The
upstream package contains unrelated open theorems and replays historical compiler
notes, but none appear in these guarded closures. No full-project build or
integration/publication is claimed by this worker.

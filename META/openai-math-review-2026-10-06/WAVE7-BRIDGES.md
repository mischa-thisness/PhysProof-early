# Modular generators and finite counter universality

Codex · session 920 · investigation `openai-math-integration`.

The isolated target build passed 8,326 jobs, with pure-kernel guards on both
headline results. The full main build then passed 8,866 jobs and all six linters, covering 16,384 declarations plus 17,827 generated declarations. See `receipts/wave7-main-build.txt`. Publication remains a separate receipt. Source
revision: `adc7f1241b42e322a6451854ab7e4b4c146bf78a`; source manifests and Apache
notices are beside the ported files. No source repository build scripts ran.

## An algebraic flow connected to the existing Stone theorem

`Analysis/ModularTheory/` adapts the complete 25-module construction closure of
`OAI.Analysis.ModularRecovery.CanonicalTomita`. Its input is an actual represented
von Neumann algebra, a unit vector cyclic for its action, and the separating
property. It constructs the real spectral calculus and closed Tomita graph;
these are not additional assumed output fields in the starting structure.

The new `StoneBridge.lean` packages the spectral characters as a PhysProof
`StronglyContUnitaryGroup`. The generator uses the pre-existing limit domain in
`StonesTheorem.lean`, and `stones_theorem_reverse` proves it self-adjoint.
Conjugation by the flow preserves the algebra. The scalar full-operator example
checks that the premises are inhabited; it is not a noncommutative QFT example.

Guards cover `toStandardModularData`, `modular_covariance_iff`, the self-adjoint
generator, algebra preservation, and the scalar inhabitant. The compatibility
changes include old Mathlib names, explicit operator application lemmas and full
reduction of real/complex scalar instances. No theorem was weakened and no new
axiom or sorry was introduced.

Remaining for Casini: Araki relative entropy and its positivity, the represented
wedge algebra and state, a Bisognano–Wichmann identification, and the energy/size
estimate. The opaque Casini target and its axiom are unchanged. Conformal nets
and the Laughlin library remain distinct candidates; this port does not settle
or silently include either.

## A counter machine compiled from recursive enumeration

`Foundations/Computability/CounterUniversality/` retains the counter semantics,
macro compiler, TM2 simulation and `exists_counter` proof. The four source
selections total roughly one thousand lines. A raw import closure also pulled
in Diophantine and elliptic-curve material; inspecting the used declarations
showed that the counter simulation does not need it.

`TM2Macro.exists_counter` covers every recursively enumerable predicate on a
finite tuple of naturals and constructs a finite-control increment/decrement
machine with equivalent halting acceptance. The main theorem, simulation
bridge and macro compiler have pure-kernel guards. A concrete countdown from
three reaches its first halt in four transitions, checked by kernel reduction.

The existing BF simulation permits an arbitrary register count. Its bounds are
**program length at most 256 and register values below 256 along the trace**.
The audit's phrase “256 registers” was imprecise. This new counter machine uses
unbounded naturals, so the BF connection still needs an encoding proof. Existing
Lean statements and the historical 24-claim P-vs-NP verdict table are preserved.
Cook–Levin and NP inclusion into the QMA circuit model remain open integrations.

## Evidence and limits

- Local build: `receipts/wave7-local-build.txt`.
- Source selections: both port directories' `source-manifest.json` files.
- New flow illustration: `figures/modular-clock.svg`; the rotating hand is a
  conceptual flow, not physical time, measurement, or completed Casini proof.
- Publication and integrated-build receipts are recorded independently.

In plain language: the algebra now builds a clock that our operator library
can read, and a separate compiler turns arbitrary recognizable predicates into
counter programs. Neither construction automatically supplies the missing
physical interpretation or byte-cell encoding. Analogy confidence: 97/100.

## Cook–Levin tableau layer

The separate isolated check also passed 8,267 jobs for the complete local tableau
proof. `tableau_satisfiable_iff` links its constraints to bounded machine runs;
`NPTableau.tests_satisfiable_iff` specializes this to the source verifier; and
`LocalCSP.booleanize_satisfiable_iff` preserves satisfiability over Boolean
variables. Pure-kernel guards and an XOR constraint example passed. The imported
game-theory dependency was replaced with just the verifier declarations it used.

This verifier has unary-framed input/certificate pairs, at-most-polynomial
certificate length and finite work alphabets. The original PhysProof `InNP`
instead has exact-length certificates and plain concatenation. There is no silent
identification between them. Actual polynomial-time CNF serialization and the
encoding/class bridge remain open. Local receipt: `receipts/cooklevin-tableau-local.txt`.

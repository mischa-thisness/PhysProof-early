# Modular theory source notice

The 25 named upstream modules in this directory are adapted from
[OpenAI math](https://github.com/openai/math/tree/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/OAI/Analysis/ModularRecovery),
commit `adc7f1241b42e322a6451854ab7e4b4c146bf78a`, under Apache-2.0.
See `LICENSES/Apache-2.0.txt`. Source notices remain in each file.
`StoneBridge.lean` is new PhysProof integration code.

Changes: imports and namespaces; compatibility with PhysProof's existing Lean
and Mathlib versions; explicit bounded-operator application lemmas and real/complex
scalar-instance reduction; the same original mathematical hypotheses and conclusions.
No upstream build scripts or lakefile were executed. The source manifest records
the downloaded bytes, not a claim of independent replay.

The canonical construction starts with an actual represented von Neumann algebra
and a cyclic separating unit vector. It constructs the spectral calculus and Tomita
graph, rather than accepting those as extra hypotheses. The Stone bridge connects
its unitary flow to PhysProof's unbounded generator. The scalar example checks that
the starting assumptions are inhabited; it is not a noncommutative QFT example.

This layer does not supply Araki relative entropy, a wedge representation,
Bisognano–Wichmann, Casini's bound, or a physical Hamiltonian identification.
The existing opaque Casini target remains open. The conformal-net and Laughlin
libraries have separate scope and are not included by this port.

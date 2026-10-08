# Cook–Levin tableau source notice

Adapted from OpenAI math commit `adc7f1241b42e322a6451854ab7e4b4c146bf78a`
under Apache-2.0. See `LICENSES/Apache-2.0.txt` and `source-manifest.json`.
`Model.lean` selects the verifier declarations from the DirectedFeedback
challenge; `NPTableau.lean` retains the complete tableau proof. The game-theory
import is unnecessary for those declarations and is omitted. `PortChecks.lean`
is new PhysProof integration code. Changes include namespaces and the local
Mathlib name `dif_neg` for the newer source name `dite_eq_right`.

`tableau_satisfiable_iff` proves equivalence between local constraints and a
bounded machine run with a bounded certificate. `tests_satisfiable_iff` derives
acceptance equivalence for the source verifier model, and Booleanization
preserves satisfiability. This is not yet an actual polynomial-time TM2
serialization into CNF, nor NP-completeness for PhysProof's existing class.

The source verifier frames pairs with unary input length, allows certificates
of at most polynomial length, and requires finite work alphabets. PhysProof's
original `InNP` uses exact certificate length and plain concatenation. An
explicit encoding/simulation theorem must bridge those definitions; no class
was silently identified or weakened here. The pure-kernel guards and small
satisfying/rejected assignment examples check the local layer only.

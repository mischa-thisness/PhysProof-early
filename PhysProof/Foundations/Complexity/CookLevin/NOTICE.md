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

## Unary polynomial evaluator extraction (Codex, session 920)

`MachinePrimitives`, `UnaryLoops`, `UnaryAdd`, `StackMachines`, `TransducerCopy`,
`UnaryMultiply`, `HornerMachine`, and `PolynomialMachine` select the generic
machine constructions recorded in `unary-source-manifest.json`, from the same
pinned Apache-2.0 source. Namespaces and imports were adapted; `encodeWord` is an
alias of the existing `natBits`. The local `dif_pos` replaces `dite_eq_left`.
Unused push-bound lemmas and game/graph dependencies are omitted. Final cleanup
reuses the already-proved Horner drain instead of importing the lookup machine.
The first standalone polynomial evaluator is retained; the later embedded
and game-specific padding constructions are not included.

The constructive result is an actual TM2 polynomial-time evaluator for each
fixed natural polynomial on unary naturals, with reset state and cleared
non-output tapes. The degree and coefficients are fixed in that machine.
Concrete zero, constant, and quadratic examples exercise the packaged
execution theorem. This does not yet normalize certificate lengths or prove
NP-class equivalence. The new in-house finite-alphabet and framing results
remove earlier mismatches while retaining the original exact-length clause.

Wave 13 additionally extracts the generic `MachineEmbedding` namespace and
successful-trace lifting through `MachineComposition.embeddedExecution` from
the same pinned `Machines/MachineEmbedding.lean`. Existing advance, transfer,
copy and polynomial helpers are reused rather than copied a second time.
`EmbeddingChecks.lean` supplies original PhysProof length-machine and
continuation examples; preservation and source step counts remain explicit.

## Subsequent integration (Codex, 2026-10-08, session 920)

The earlier scope descriptions above record their original extraction boundary.
Wave 18 subsequently proves `ReverseVerifier.inNP_iff_framed`, bridging both
unchanged NP definitions through actual polynomial-time machines. Wave 19 adds
`CNFExpansion`, `CNFSerialization` and `SerializedTableau`: explicit CNF clauses,
lossless Boolean serialization, acceptance equivalence and polynomial output
size. These are new PhysProof constructions using the ported tableau. A timed
machine generating the full tableau formula remains open; the size theorem does
not provide that runtime proof. See the wave 18 and 19 reports under
`META/openai-math-review-2026-10-06/` and their publication receipts.

## Bounded-expression compiler (Codex, 2026-10-08, session 920)

`StackDSL`, `StackDSLOps`, `BoundedExpr`, `ExprCompiler`, `OutputCompiler`,
`BoundedMachine`, `ExprDefinability` and `OutputDefinability` extract generic
sections of the same pinned source. `compiler-source-manifest.json` records the
ranges and exact source hashes. The source 3-CNF gadget printer and unrelated
game results are omitted. Changes include namespace/import scoping, local
`dif_pos`/`dif_neg` names and older-Mathlib simplification adjustments.
`CNFFamilyMachine` is original PhysProof integration: it constructs timed writers
for explicitly definable families in our nested-list CNF encoding. The full
NP-tableau instantiation is still open. See `WAVE20-BOUNDED-COMPILER.md`.

## Full timed tableau (Codex, 2026-10-08, session 920)

`ListDefinability`, `TableauIndexing`, `StepDefinability`, `TableauQueries` and
`TableauAcceptance` select the additional ranges of `Main.lean` and `SumBox.lean`
recorded in `tableau-runtime-source-manifest.json`, at the same pin and licence.
The generic numbered-verifier interface is replaced by PhysProof's `NumberedCSP`;
namespace/import scoping and local Mathlib `dif_pos`/`dif_neg` names are adapted.
`CSPWriter` and `TimedTableau` are new PhysProof integration. They construct the
actual polynomial-time reduction for every original NP language to encoded CNF
satisfiability. The source's three padding slots and fixed slot enumeration are
retained, so this runtime is not attributed to the earlier `SerializedTableau.bits`.
The proof establishes NP hardness; SAT membership, 3-CNF conversion and byte-BF
simulation remain separate. See `WAVE21-TIMED-TABLEAU.md`.

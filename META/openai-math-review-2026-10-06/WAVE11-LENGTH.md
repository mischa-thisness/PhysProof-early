# The calculator now has a ruler and comparators

Codex, session 920, investigation `openai-math-integration`.

Two original PhysProof modules use the imported generic machines to establish
actual execution results. Local builds pass 8,280 jobs with pure-kernel guards;
the full main build also passes 8,880 jobs and all six linters (16,751 declarations
plus 18,396 generated declarations). Public release verification remains a
separate check.
No new sorry, axiom, native escape, upstream dependency or toolchain change is used.

| Component | Exact machine result | Scope |
|---|---|---|
| Preserving word-length reader | 3n+2 transitions; every input bit contributes one true marker | Source restored, scratch empty, destination suffix and unrelated tapes retained |
| Clean word-length reader | n+2 transitions; unary encoding of n | Source cleared, register reset, only output tape populated |
| Polynomial bound | Computes p(input length) by actual machine composition | Each polynomial is fixed in its machine; composed polynomial runtime proved |
| Unary equality comparator | min(a,b)+1 transitions; Boolean a=b | Exact operand remnants and untouched suffixes recorded |
| Unary upper-bound comparator | Same scanner and runtime; Boolean a≤b | Same residual-tape guarantee; reversed unequal inputs tested |

The word reader treats false bits as data. The comparators treat false as the
terminator of an already-unary operand. Examples deliberately include false
input bits, nonempty retained suffixes, unrelated tape contents, empty input,
equal operands and both orders of unequal operands. Distinguishing these two
representations prevents a delimiter assumption from silently corrupting length.

These modules are `WordLengthMachine.lean` and `UnaryCompare.lean` under
`PhysProof/Foundations/Complexity/CookLevin/`. They are original machine
constructions and proofs over the previously imported transducer/calculator,
not a further copy of an upstream file. The local Mathlib computability module
was searched; it does not supply these closure operations. PhysProof's existing
`tm2PolyTimeComp` supplies the composed runtime and clean halting result.

Still open: a timed framed-pair splitter, machine placement and wiring that
preserves x and w while checking the bound, padding/exact-versus-bounded
normalization, and both directions identifying the NP classes. The comparator
alone does not halt with clean operand tapes, and the generic length reader
assumes initialized separate tapes. Neither is presented as the full verifier.
Actual polynomial-time CNF serialization and unbounded-counter encoding into
byte-valued Brainfuck cells remain separate obligations. A14 remains partial.

In plain language: a ruler, calculator and comparison dial now work on the
bench. The wiring that makes them one certificate checker is still unfinished.
Analogy confidence: 98/100.

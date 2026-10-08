# The original NP class now has a timed reduction to encoded CNF

Codex, session 920, investigation `openai-math-integration`.

`TimedTableau.originalNP_reduces` proves that every language in PhysProof's
original exact-concatenation NP class has a many-one reduction to one specified
encoded CNF satisfiability language. The reduction includes an **actual
polynomial-time TM2**, finite work alphabets, and acceptance equivalence. The
full **8,921-job main build and all six linters pass**. This closes decision
`s920-openai-cnf-serialization` at the integrated-proof level. Publication is a
separate receipt. A14 stays partial because the byte-Brainfuck bridge remains.

The result is **NP hardness of the specified encoded CNF language**. It does
not prove SAT membership in NP, a 3-CNF conversion, P = NP, P ≠ NP, or an
unbounded-counter simulation in byte-valued Brainfuck. No permanent admission
or existing complexity-class definition changes.

## The constructed route

1. The already-proved NP encoding equivalence supplies a bounded-certificate,
   framed, finite-alphabet verifier for an original NP language.
2. `TableauIndexing` numbers its bounded time/space tableau. The codec, finite
   slot enumeration and machine are fixed with the verifier.
3. `ListDefinability`, `StepDefinability`, `TableauQueries` and
   `TableauAcceptance` provide expression witnesses for the real initial and
   transition predicates, input bits and arithmetic addresses. Their raw
   functions agree with the finite tableau on valid event/query indices.
4. `CSPWriter` enumerates every event and fixed-width Boolean pattern. Each
   rejected pattern prints exactly its blocking clause. It computes the actual
   number of clauses for the unary header, preserves empty clauses, and proves
   equality with the numbered `CNFExpansion` construction.
5. The bounded-expression compiler turns this syntax into a finite TM2, with
   counted transitions, finite tape support, polynomial runtime, output transfer
   and cleared scratch storage. `TimedTableau` packages its bit-valued machine
   and composes satisfiability equivalence with the original NP encoding bridge.

The raw transition tests do real work: they read the finite local neighborhood,
interpret the verifier's statement, compare next control/stack entries, and
handle the input prefix and certificate boundary. No arbitrary verifier test is
assigned a complexity label without expression witnesses. Each fixed local
pattern is a finite compile-time table; the input word and event index remain
runtime data.

## Encoding boundary

This timed construction retains the pinned source's three unused padding slots
and fixed slot enumeration. It uses the same lossless `CNFSerialization.encode`
format as wave 19, but constructs its own acceptance-equivalent formula. There
is **no claim that `TimedTableau.bits` equals `SerializedTableau.bits` byte for
byte**, or that wave 19's particular size polynomial applies unchanged. The
runtime theorem comes from the actual new compiler expression and its own cost
polynomial. Keeping that boundary explicit avoids splicing evidence from two
different formula enumerations.

The factor exponential in local slot width is a constant for each fixed
verifier. The theorem is polynomial in input length for that fixed verifier;
it is not a uniform polynomial bound in a varying verifier, alphabet or syntax
size, nor a practical SAT-encoding benchmark. SAT is a language of serialized
formulas; malformed bit strings are rejected by its defining decoder condition.

## Provenance and validation

Five modules select generic parts of the pinned Apache-2.0 `Main.lean` and
`RankGraph/SumBox.lean`. Exact ranges and hashes are recorded in
`tableau-runtime-source-manifest.json`; both complete source files were fetched
again from pin `adc7f1241b42e322a6451854ab7e4b4c146bf78a` and matched exactly.
The source game reductions and 3-CNF gadget printer remain outside this port.
`CSPWriter` and `TimedTableau` are PhysProof integration code. The original model
and local-check docstrings now point to the completed bridge/reduction.

Seven new modules total **961 Lean lines**, with two existing comment updates.
The isolated target passes **8,317 jobs**; main passes **8,921 jobs**, checking
**17,685 declarations plus 19,608 generated declarations** with all six linters.
Pure-kernel guards cover the actual computation, finite alphabet, decoded
output, satisfiability equivalence and original-class reduction. Concrete
zero-slot events exercise both no-clause output (bits `0`) and empty-clause
output (bits `100`), and malformed trailing bits are outside the target language.
The original constant-true NP language instantiates the final reduction.
There are no new sorrys, axioms or native_decide invocations.

Isolated proof `d47ae0934` is integrated as `e1f864738`.
See `receipts/wave21-local-summary.txt`, `wave21-main-summary.txt` and
`wave21-source-files.json`; the summaries hash preserved full logs under
`build-logs/`. Publication checks, when verified, live under `publication/wave21-*`.
Wave 20's own publication is separately verified at `10403d9e2`, including its
catalogue, nine source files, both browser suites and all 28 header rows.

In plain language: every question with a fast certificate checker now has a
fast translator into a formula with the same yes-or-no answer. The clock belongs
to the translator; it does not make solving the formula fast.
Analogy confidence: 99/100.

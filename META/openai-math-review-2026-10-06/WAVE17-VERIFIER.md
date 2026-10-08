# The forward NP-class bridge has an actual verifier

Codex, session 920, investigation `openai-math-integration`.

`VerifierAssembly.original_inNP_to_framed` proves that PhysProof's original
exact-length, concatenated-input NP class is contained in the source's bounded-
length, unary-framed, finite-work-alphabet class. Both definitions remain
unchanged. The new verifier computes p(question length), measures the supplied
certificate, checks equality and conjoins that result with the original verifier.
Thus allowing shorter witnesses at the class level introduces no new accepted
inputs: this particular verifier rejects every wrong-length witness, even when
its original verifier always accepts. The finite-alphabet witness uses the
existing exact-step restriction theorem.

Seven new original modules implement the construction:

- `BitTransfer` transfers between Boolean-equivalent tape alphabets while
  preserving all other tapes and the ambient state.
- `MapSecondMachine` runs any encoded polynomial-time computation on the second
  word while retaining the first. For a source trace of n steps, question x,
  source input y and output z, its exact runtime is
  **n + 4|x| + 2|y| + 2|z| + 9**. All non-output tapes are empty at completion.
- `SwapMachine` interchanges the framed words in **3|x| + 4|y| + 10** steps.
  It forms the new header by scanning the second word.
- `DuplicateMachine` makes two framed copies in **6|word| + 9** steps.
- `ContextClosure` combines those machines into product maps, two computations
  on the same input, and Boolean conjunction. The functions are computed by
  actual machines; reindexing only changes descriptions with identical encoded
  bytes. A concrete 28-step trace preserves question 01 while a Boolean
  computation returns rejection.
- `UnaryDecision` compares serialized unary operands and drains both residual
  tapes after an early mismatch. Its clean raw computation takes at most
  **2X+1** steps; the framed version includes header-removal composition costs.
- `VerifierAssembly` connects the polynomial calculator, word-length machine,
  clean comparator and original verifier, then proves the class inclusion.

The isolated build passes **8,290 jobs** with pure-kernel guards on the generic
combinators, concrete context trace and class theorem. Empty words, false data
bits, equal/unequal unary values and an always-accepting verifier with an invalid
certificate length are included in the checked examples. The seven modules have
1,226 lines and no new sorry or axiom. Main integration and publication are
separate receipts, to be appended when checked.

One proposed exact bound omitted a step: the retained unary delimiter must be
restored along with the first word. Lean rejected the fixed overhead eight;
the correct overhead is nine. Two examples also needed explicit word arguments
for elaboration, and polynomial examples used evaluation lemmas rather than
definitional reduction. Those changes preserve the intended statements.

## Scope and next obligation

This is one NP-class direction. The reverse direction still requires a timed
inverse-length splitter for plain concatenations and assembly of the bounded-
certificate envelope conversion with the source verifier. The new correctness
theorem runs on `pairBits`-encoded pairs. It does not assert that its raw machine
rejects malformed frames: the total frame validator and total envelope decoder
have separate earlier receipts. Polynomial-time CNF serialization and unbounded
counter-to-byte-Brainfuck encoding also remain open. A14 stays partial.

The next reverse-bridge design uses the strictly increasing total-length
function n ↦ n + (2p(n)+1). Search at most the total input length, retain the
candidate split, and account for polynomial evaluation and copying at each
iteration. A data-level inverse will not count as the timed implementation.

In plain language: the old checking desk now operates inside the new desk's
rules by measuring each envelope before checking its contents. Building the
return route still requires finding the question/certificate boundary when
their original packaging supplies no separator. Analogy confidence: 98/100.

## Integrated build followup

Main source commit `9567b491f` plus the root import passed the full build:
**8,898 jobs**, **17,082 declarations plus 18,601 generated**, with zero errors
across all six linters. `receipts/wave17-main-build.txt` records the command,
source boundary and full-log hash; `wave17-source-files.json` pins all seven
files. The desktop and mobile gate diagrams passed strict SVG sketch/layout
checks, Chromium text-bound/overlap checks, active-animation and reduced-motion
checks, and visual inspection. A one-pixel mobile title overlap found by browser
geometry was corrected before publication. Publication verification remains
separate from these build and local artwork results.


## 2026-10-08 followup: marker route closes both NP directions

The inverse-length search above was a proposed implementation, not a necessary
limitation. Wave 18 chooses a new exact witness encoding: prefix 11 and escape
each padded-envelope bit b as 0b. Its total parser runs in at most 4n+8
transitions. The exact witness length 4p+4 then forces the recovered question
to equal the original question. `ReverseVerifier.inNP_iff_framed` now proves
equivalence of both unchanged NP definitions using actual polynomial-time
verifiers. The isolated build passes 8297 jobs; integration/publication receipts
are separate. See [the construction and scope](WAVE18-NP-EQUIVALENCE.md).

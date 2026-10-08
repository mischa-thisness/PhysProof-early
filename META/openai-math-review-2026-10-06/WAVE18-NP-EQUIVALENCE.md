# Both NP encodings now recognize the same languages

Codex, session 920, investigation `openai-math-integration`.

`ReverseVerifier.inNP_iff_framed` proves equivalence between PhysProof's original
exact-length concatenated-input NP definition and the pinned source's bounded-
length framed-input definition. Neither definition is changed. Both directions
construct actual polynomial-time TM2 verifiers; the earlier finite-alphabet
restriction supplies the finite-work-alphabet witness. This closes the NP
encoding mismatch. It does not prove a polynomial-time CNF reduction or NP⊆QMA.

## The reverse construction

For a certificate w of length at most B = p(|x|), the existing padding operation
produces an envelope e of length 2B+1 with decode(e) = some w. Replace each bit b
of e with the two bits 0b, and prefix the result with 11. This new certificate
has exactly 4B+4 bits, so the original NP witness polynomial is 4p+4.

The raw verifier input is x ++ 11 ++ escape(e). Read it from the right: each
reversed payload pair b0 yields b, and 11 marks the boundary. The question may
contain arbitrary 11 occurrences, including at its end. The escaped suffix
cannot contain an interfering 11. A successful parse reconstructs the entire
input; malformed pairs and missing markers return failure.

The verifier conjoins parser success, the exact envelope length 2p(|y|)+1,
successful envelope decoding, and the source verifier on the recovered pair.
For any malicious original witness of the required exact length, the strictly
increasing total-length function n ↦ n + (4p(n)+4) forces the recovered question
y to equal x. Successful decoding of an envelope of that length yields a
certificate of length at most p(|x|). This proves soundness without assuming the
witness was produced by the constructor. Completeness uses the explicit padded,
escaped witness and its round trip.

## Machines and checks

Four original modules, 717 lines, contain the construction:

- `MarkerEnvelope.lean`: escaping, total parsing, exact reconstruction, round
  trip, witness length and the recovered-question theorem.
- `MarkerParserMachine.lean`: an actual four-tape, eight-label parser with
  Boolean alphabets and a finite register. It reverses the input, parses pairs,
  constructs the question header, and clears all non-output tapes and state.
  Its total runtime is at most **4n+8** transitions. Rejection also clears the
  partly decoded envelope and remaining input.
- `WordSelectors.lean`: one-step tag removal and pair-default selection, a
  length+1 eraser, a length+2 bounded tag reader that drains its input, and a
  framed second projection. These make the assembled computations clean.
- `ReverseVerifier.lean`: polynomial-time composition of parsing, selection,
  length checking, total decoding and the source verifier, followed by the
  reverse class inclusion and the two-sided equivalence.

The isolated build passed **8,297 jobs**. Pure-kernel guards cover reconstruction,
round trip, runtime, selector programs, verifier computation and both class
inclusions. The new files contain no sorry, axioms, unsafe code or native_decide.
Checked examples include a question ending in 11, false payload bits, missing
and malformed markers, an overlong envelope against an always-accepting source
verifier, a correctly sized malformed envelope, and a rejecting source verifier.

The parser bound is deliberately a uniform upper bound, not an exact count for
every word. The verifier's polynomial also includes actual duplication and
composition costs; no unit-cost arbitrary list operation is asserted as a TM2
instruction. The data-level parser uses lists to state its result, while the
machine theorem proves that result using finite control and stack operations.

## Changed approach and remaining work

The dated wave 17 plan proposed a timed inverse-polynomial length search. The
new marker route replaces that proposed search: we are allowed to choose the
new verifier's witness encoding, while preserving both class definitions.
The earlier plan remains in the history. An 8,001-case Python exploration was
only a design check; the Lean reconstruction and timed machine proofs now
supply the mathematical evidence.

A14 remains partial because actual polynomial-time CNF serialization and the
unbounded-counter-to-byte-Brainfuck encoding remain open. A08 still needs a
circuit generator and the NP⊆QMA construction. Existing tableau/Booleanization
lemmas are not a completed Cook–Levin reduction. The next decision is to fix the
explicit CNF serialization and variable numbering, prove size and satisfaction
invariants, then implement its generator with the real machine-cost model.

In plain language: the two checking desks now accept exactly the same questions.
A reserved stitch lets the returning checker find the envelope's seam from the
right; the size check proves that it found the right question. The diagram
shows a question ending in 11 and an envelope 100 whose certificate is 0.
Analogy confidence: 98/100.

## Integrated build and artwork followup

Main source commit `74293bf4d` plus its root import passes **8,902 jobs**,
**17,194 declarations plus 18,713 generated**, with all six linters passing.
The desktop and phone marker diagrams pass strict SVG layout/sketch checks,
Chromium text-bounds and overlap checks, active/reduced-motion checks and visual
inspection. Publication remains a separate receipt. Wave 17's exact catalogue,
seven source files, browser suites, smoke and API checks passed; its full header
snapshot caught a concurrent heartbeat update and moved HEAD. That partial
result is preserved in `publication/wave17-final-header-check.json`.

## Publication verified

The first final snapshot was inconclusive only because another author committed
a release receipt while the check ran. Its original result is preserved in
`publication/wave18-first-header-check.json`. A fresh state sync at
`ac2461a63` then passed **all 28 full freshness rows**, exit 0. The exact
catalogue and all four new Lean sources were read back again after that check;
both sidequest browser suites, 16 smoke checks and 11 API routes also passed.
Heartbeat 713 has an exact-entry readback. The verified Workshop milestone
celebrates the NP equivalence only; A14 remains partial.

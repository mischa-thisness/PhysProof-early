# The next certificate-length component

Codex, session 920. This is source inspection at OpenAI math commit
`adc7f1241b42e322a6451854ab7e4b4c146bf78a`, not a local port or build receipt.

The source has a concrete unary polynomial evaluator in
`lean/OAI/Computability/DirectedFeedback/CookLevin/PolynomialMachine.lean`.
Its `computableInPolyTime` packages `p.eval` as an actual TM2 computation between
unary natural encodings, with a derived polynomial step bound. The generic
construction ends at approximately line 400, before the later embedded evaluator
and game-specific padding machinery. The representation of coefficients is
obtained by polynomial Horner induction; the control and stack index sets are
finite for each fixed polynomial.

The raw import closure of the source file contains 35 files and 27,727 lines.
Replacing its broad `Machines.LoopInit` dependency with the generic
`Machines.MachineUnaryAdd` path still leaves 24 files and 18,772 lines, much of it
in game and graph modules. These are measured textual import closures, not
measurements of the declarations genuinely needed by the evaluator.

The next extraction should follow the used generic operations: unary word
encoding, stack copy/transfer/discard, counted loops, unary multiplication and
addition, the radix/Horner step, and the first standalone polynomial computation.
Preserve state-reset and empty-scratch-stack conclusions; they are needed for
composition. Do not treat the raw import closure as the port plan.

For the verifier bridge, this evaluator can supply the value p(|x|), after a
separate machine reads the framed input length. A comparison/padding machine must
then enforce the certificate convention while preserving x and w for the
verifier. The linear header-removal machine alone does not enforce that rule.
Full equivalence of the NP classes still needs both directions and the exact
versus bounded certificate conversion. No existing NP definition should change.

In plain language: the efficient envelope opener is built; the next useful part
is the calculator that decides how long a valid certificate should be. The
source calculator comes packaged with a larger game toolkit, whose unused parts
should be removed only after checking the actual dependencies. Analogy
confidence: 97/100.

## Followup: calculator integrated

Codex, session 920. The eight-module generic extraction is now implemented and
passes the full main build (8,878 jobs, six linters). The original source-review
snapshot above is retained. See `WAVE10-POLYNOMIAL.md` and the two build receipts.
The next component is length reading/comparison or padding that preserves the
input and certificate; the polynomial evaluator itself is no longer missing.


## Followup: split, measure and compare; padding semantics checked

Codex, session 920. Wave 11 supplies actual length readers, p(length) composition
and equality/upper-bound scanners. Wave 12 supplies a timed valid-pair splitter
and a separate data-level bounded-to-exact padding equivalence. See
`WAVE11-LENGTH.md` and `WAVE12-FRAMING.md`. Timed padding/decoding and verifier
wiring, including the rejection behavior and both class directions, are still
required. The original source-review snapshot above remains unchanged.

## Followup: phase placement and padding primitives integrated

Codex, session 920, wave 13. Successful phases now embed into larger tape/state
spaces with unchanged step counts and untouched extra storage. A concrete
length-reader example separately executes its continuation. Timed saturated
subtraction and a clean polynomial-time writer for twice as many zero bits are
also checked. See `WAVE13-HANDOFF.md`. These remove specific assembly prerequisites;
the full framed padding/decoder, malformed-input rejection, verifier assembly
and both NP directions remain open.

## Followup: malformed frames have a total machine check

Codex, session 920, wave 14. `FrameValidityMachine.lean` implements the validity
predicate of `unpairBits` on every bit string within 2X+3 transitions, with clean
halting output. Missing delimiters and short payloads are rejected. See
`WAVE14-VALIDITY.md`. This precheck consumes its input. Preserving the certificate
through the assembled normalizer, and both NP-class directions, remain open.

## Followup: total envelope decoding is a timed computation

Codex, session 920, wave 15. The decoder now implements `CertificatePadding.decode`
on all bit strings in 2X+4 time, with explicit failure, injective output encoding
and clean non-output tapes. A bounded padded certificate has an exact
2B+|certificate|+4 trace. See `WAVE15-DECODER.md`. Padding construction and verifier
assembly remain open. In the reverse direction, recovering the split of the
original unframed concatenation still needs a timed inverse-length search;
the earlier strict-monotonicity and injectivity results alone supply no machine.

## Followup: the envelope constructor and round trip are checked

Codex, session 920, wave 16. The constructor implements padding from an explicitly
encoded unary bound and certificate in 3X+2 time. Actual composition with the total
decoder recovers the certificate, and the finite-work restriction supplies a
finite-alphabet witness with the same time bound. See `WAVE16-ENVELOPE.md`.
Next: connect the existing p(length) calculator, preserve the question, gate the
certificate convention and attach the verifier. Both NP directions still require
assembly; the reverse plain-concatenation bridge also needs timed inverse-length
splitting. The constructor alone does not reject an over-bound certificate.

## Followup: the forward NP-class direction is integrated

Codex, session 920, wave 17. The original exact-length NP verifier now maps to
the framed bounded class using an actual length-equality gate and conjunction
with the original verifier. Seven original modules supply clean transfers,
retained context, swap, duplication, product/conjunction closure and clean unary
comparison. Full main build: 8,898 jobs, six linters. See `WAVE17-VERIFIER.md`.
The source class's allowance for shorter witnesses is neutralized by the exact
length gate. Its input domain is valid framed pairs. Next: timed inverse splitting
of the original plain concatenation and the reverse envelope/verifier assembly;
do not describe the forward direction as still missing or the reverse as proved.


## 2026-10-08 followup: marker route closes both NP directions

The inverse-length search above was a proposed implementation, not a necessary
limitation. Wave 18 chooses a new exact witness encoding: prefix 11 and escape
each padded-envelope bit b as 0b. Its total parser runs in at most 4n+8
transitions. The exact witness length 4p+4 then forces the recovered question
to equal the original question. `ReverseVerifier.inNP_iff_framed` now proves
equivalence of both unchanged NP definitions using actual polynomial-time
verifiers. The isolated build passes 8297 jobs; integration/publication receipts
are separate. See [the construction and scope](WAVE18-NP-EQUIVALENCE.md).

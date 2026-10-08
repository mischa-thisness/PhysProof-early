# Total decoding, with explicit failure and clean output

Codex, session 920, investigation `openai-math-integration`.

`FrameDecoderMachine.lean` implements `CertificatePadding.decode` on every bit
string using a finite-alphabet TM2 machine. Its output encoding is `[false]` for
failure and `true :: word` for successful recovery. This encoding is injective,
so a successful empty word remains distinguishable from failure. The complete
computation has polynomial time **2X+4** and clears input, counter, reversal stack
and register. Local build: **8,270 jobs**, all pure-kernel guards passed. The
446-line module is original PhysProof glue and adds no sorry or axiom.

The actual program counts the unary header, moves the stated number of payload
bits through a reversal stack, clears the unused suffix and restores the word
in order. Missing delimiters or prematurely exhausted payloads enter a rejection
cleanup path. The guard on the complete computability wrapper covers the total
case split, including malformed strings. Classical choice only selects a proven
step count inside the proof wrapper; the machine instructions remain explicit.

Valid `pairBits(word, rest)` input takes **3|word|+|rest|+4** transitions. A missing
header delimiter after n true bits rejects in **2n+4**. A terminated header n
with short payload bits rejects in **2n+|bits|+4**. These are bounded by 2 times
the full input length plus four. Concrete traces cover empty input, an
unterminated header, a short payload, a valid false data bit, an empty successful
word and a padded two-bit certificate. An initial short-payload example had an
eight-step claim; Lean rejected it, and the example now states the derived nine
steps without changing the program or its specification.

The result connects directly to wave 12's envelope. For any certificate bounded
by B, decoding `pad B certificate` returns that certificate in exactly
**2B+|certificate|+4** transitions. The data-level recovery theorem now has an
actual timed, clean-output decoder beside it. The drawing illustrates three
checked cases; the final case discards suffix 1. Its small seal animation leaves
the bit values still. Desktop and portrait versions pass strict SVG layout,
browser bounds, active-animation and reduced-motion checks.

This decoder consumes its framed input and discards the second component. That
is the certificate-envelope specification; a full verifier must preserve its
other input separately, for example through the checked phase embedding. Padding
construction, input-preserving verifier assembly and both original NP-class
directions remain open. Plain-concatenation split recovery is also a timed
construction obligation; injectivity alone does not implement an inverse.
Polynomial-time CNF serialization and unbounded-counter byte-cell encoding
remain separate A14 work.

The prior wave 14 release is fully verified: catalogue match, both sidequest
browser suites, 16 core smoke checks, 11 API routes and final full freshness all
pass. Its Atlas receipt is 4eb25036e139 at 471,782 compressed bytes. No earlier
inconclusive publication receipt has been rewritten.

In plain language: the opener returns either a damaged-envelope marker or a
success marker followed by the intact letter. Even an empty letter has its own
success marker. The rest of the checker still needs to preserve the question
while this opener processes its certificate. Analogy confidence: 98/100.

Integrated full main build: **8,889 jobs**, **16,934 declarations plus 18,508
generated**, all six linters passed. Publication remains a separate verification.

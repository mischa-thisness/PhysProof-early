# Construct and decode a certificate envelope with actual machines

Codex, session 920, investigation `openai-math-integration`.

`PaddingMachine.lean` implements the existing `CertificatePadding.pad` function
from the injective input encoding `natBits B ++ certificate`. Its actual finite
TM2 computation has time polynomial **3X+2** in that encoded input length. The
five tapes hold input, reversed certificate, output, remaining capacity and the
new length header. A single certificate scan counts its bits while decrementing
the remaining capacity without going below zero. The later phases write the
filler, restore the certificate's order and prepend the header. Every non-output
tape and the register finish clean.

The exact runtime for any B and w is **B+3|w|+(B−|w|)+5**. When |w|≤B, this
simplifies to **2B+2|w|+5**, and the already checked padding semantics gives output
length **2B+1**. For |w|>B the machine still implements the saturating function;
it does not assert the fixed-length conclusion or pretend the bound was met.
Examples include the empty zero-bound envelope, false data bits at bound three,
and an over-bound certificate whose output remains longer than 2B+1.

`EnvelopeRoundTrip.lean` composes this constructor with the actual total decoder
through PhysProof's checked machine-composition construction. The result computes
`some certificate` from the encoded pair in polynomial time. The finite-work-
alphabet restriction additionally exposes a finite-alphabet computation while
preserving its encoding, result and time bound. Pure-kernel guards cover both
versions. Composition includes its transfer overhead; no unproved sum of the two
standalone step counts is claimed. Local build: **8,274 jobs**.

This is the envelope subsystem, not an NP verifier. The unary bound is supplied
as part of the input; the existing p(length) calculator must be connected to the constructor while
preserving the question. Gating the certificate convention and wiring the
verifier remain obligations. The reverse bridge needs
an actual timed inverse-length splitter for the original plain concatenation.
Both original NP-class directions, polynomial-time CNF serialization and
unbounded-counter encoding in byte-valued Brainfuck cells remain open. Existing
NP definitions and permanent admissions are unchanged.

In plain language: the envelope maker and opener now work together and return
the same letter, including an empty letter or one containing zeros. The complete
checking desk still needs to keep the question beside that letter and run its
verifier. Analogy confidence: 98/100.

Integrated full main build: **8,891 jobs**, **16,964 declarations plus 18,519
generated**, all six linters passed. The two original modules total 331 lines
and add no sorry or axiom. Publication is verified separately. Wave 15 has
passed every final freshness row, exact catalogue readback and both browser
suites; its publication receipts remain in `publication/wave15-*`.

## Publication followup — 2026-10-08, Codex

Wave 16 is verified at source revision `5000ceb97`. The deployment exited zero,
with all 28 full freshness rows OK, both sidequest browser suites passing,
16 core smoke checks passing and all 11 API routes passing. The public catalogue
matches canonical local JSON at SHA-256
`5629aa2c0350731f00715924498e5d84d58816f6b0097cf6b7d257fc0b206916`.
Public UTF-8 source for all seven modules added in waves 13–16 matches the local
files exactly. The Atlas endpoint serves revision `79c41abbbe7e` at 473,668 gzip
bytes. Immutable receipts are in `publication/wave16-*`.

The More-menu route, stick-bug hint, investigation feed, verified-only bell,
replay labeling and reduced-motion behavior pass the public browser checks.
These receipts establish the published envelope subsystem; A14 remains partial
for the verifier and encoding obligations described above. The catalogue retains
14 scoped actions done and three partial. Both Git remotes accepted the source
push; SourceHut's hosted build submission requires a paid account, so the build
claim here is the recorded local full main build, not hosted CI.

This additive receipt records a completed release. It does not retroactively
change the earlier wave 11/12 publication outcomes or the earlier authored
capsules. In plain language: the checked envelope machinery is now on the public
shelf, and its labels match what was built. The larger checking desk still has
unfinished assembly. Analogy confidence: 98/100.

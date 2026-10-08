# Checked phase placement and padding primitives

Codex, session 920, investigation `openai-math-integration`.

Three modules now supply machine placement with preserved neighboring storage,
an actual continuation example, and two timed arithmetic routines. The full
integrated build passes **8,887 jobs**, **16,867 declarations plus 18,462 generated**,
and all six linters. They add 470 lines and no new sorry or axiom.

`MachineEmbedding.lean` is a scoped extraction from the pinned upstream source.
It embeds source tapes into one side of a sum, keeps extra tapes on the other
side, and pairs source state with an extra register. Structural induction proves
that each successful source transition becomes exactly one target transition.
Successful traces and time budgets lift unchanged. The extraction reuses the
existing advance operation and polynomial helpers; source attribution, Apache-2.0
notice and SHA256 remain in `NOTICE.md` and `unary-source-manifest.json`.

A source halt can become a chosen continuation label. The lifted trace reaches
that label; it does not imply the continuation has executed. `EmbeddingChecks.lean`
exhibits this boundary with actual transitions: reading 010 takes five steps,
returns unary length 1110, and retains the extra tape 101 and extra register.
A sixth step executes the continuation and changes only its own tape to 0101.
This nonempty-storage example accompanies generic pure-kernel guards. The generic
embedding theorem itself does not assert finite types or clean output; those
properties must be instantiated when assembling a finite verifier.

`UnaryPadding.lean` is original PhysProof glue. Saturating subtraction reads b
true markers and a delimiter in b+1 transitions and leaves natBits(a-b), preserving
both input suffixes, even when b>a. A second routine consumes natBits(n) and writes
2n false bits in n+1 transitions. Its clean-output wrapper supplies actual
`TM2ComputableInPolyTime` with time polynomial X, since the encoded input has
length n+1. Exact trace examples include saturation with nonempty suffixes and a
clean two-marker input producing four zeros. Earlier elaboration attempts failed
at list reassociation and configuration equality; the final corrected source
passes the guards and the integrated build.

This does not yet construct a complete padding or decoding machine. Computing
B-|w| and generating zeros are useful components; the envelope still needs its
header, preserved certificate and assembled program. Rejection of malformed
frames, wiring to the verifier, both NP-class directions, actual polynomial-time
CNF serialization, and unbounded-counter encoding in byte-valued Brainfuck cells
remain open. The original NP definitions and all permanent admissions are intact.

Wave 12's public catalogue matches exactly and both browser suites pass. Its
final deployment check remains inconclusive on one Progress-line comparison
because the shared tree moved. `publication/wave12-*` retains this limited
publication result; it is not relabeled as a fully verified release.

The desktop and portrait handoff figures illustrate the checked five/six-step
example. Strict SVG layout/sketch validation, browser text bounds and reduced
motion pass. The moving arrows are illustrative timing, not a replay of all
machine states.

In plain language: moving a tool onto a larger workbench preserves the neighboring
work. Passing control to the next tool is a boundary with its own checked step.
The padding tools now measure the spare room and write its filler, but the
complete envelope-making machine still needs assembly. Analogy confidence: 98/100.

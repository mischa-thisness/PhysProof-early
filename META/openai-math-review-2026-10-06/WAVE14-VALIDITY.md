# A total validity check for framed pairs

Codex, session 920, investigation `openai-math-integration`.

`FrameValidityMachine.lean` decides whether `unpairBits` succeeds on every input
bit string. It supplies an actual finite-alphabet TM2 computation, with time
polynomial **2X+3**, and returns a single Boolean after clearing input, counter
and register. Valid frames take exactly input length plus three transitions.
Missing delimiters and short first words are rejected rather than interpreted as
implicit false bits. The module is original PhysProof code, with no new sorry or
axiom; local build and pure-kernel guards pass 8,269 jobs.

There are three cases. A header of n true bits without a false delimiter rejects
in 2n+3 steps. A terminated header declaring n bits, followed by fewer than n
bits, also rejects in 2n+3. A valid `pairBits(word, rest)` accepts in exactly its
encoded length plus three. These cover arbitrary input using the existing
`readHeader_sound` theorem and a new characterization of missing headers. The
machine is finite and explicit; classical choice selects a proven step count
only inside the noncomputable proof wrapper, not the machine's instructions.

Checked examples include the empty input, an all-true unterminated header, a
terminated header with a short payload, and a valid word containing false data.
The pure-kernel guard covers the complete polynomial-time computation. No
native-decide certificate or external oracle is used.

This is a consuming Boolean precheck. It does not return the split words or
preserve its input, so the eventual verifier must retain a copy or combine this
rejection logic with its parser. It discharges total frame validity and its
runtime, not the entire padding/decoder assembly or either NP-class direction.
The existing splitter's valid-input theorem remains unchanged.

In plain language: an envelope inspector checks that a separator exists and the
page is as long as the label promises. This inspector consumes its copy; the
complete checker still has to keep the original pages for verification. Analogy
confidence: 98/100.

Integrated full main build: **8,888 jobs**, **16,895 declarations plus 18,479
generated**, all six linters passed. Publication is checked separately. The prior
wave 13 release passed every final freshness row and both browser suites; its
exact catalogue and heartbeat readbacks are retained in `publication/wave13-*`
and `publication/heartbeat-707-readback.json`.

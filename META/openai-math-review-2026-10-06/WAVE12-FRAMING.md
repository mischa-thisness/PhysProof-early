# Separate the two words and normalize certificate size

Codex, session 920, investigation `openai-math-integration`.

Two original modules close different prerequisites. `PairSplitMachine.lean`
is an actual finite machine: on the valid source framing of (x,w), it returns
x and w on separate tapes in their original order, clearing the counter,
reversal stack and register. Its exact runtime is 3|x|+4, independent of the
certificate length; this is bounded by twice the framed input length plus two.
The certificate suffix is never scanned. Local build: 8,270 jobs, pure-kernel
guards and examples with false data bits and empty x pass.

`CertificatePadding.lean` establishes the representation rule. Frame a
certificate w as a unary length header followed by its bits, then append
2(B−|w|) false bits. If |w|≤B, the result has exactly 2B+1 bits. Decoding
recovers w, and the padding map is injective. Conversely, any successfully
decoded frame of length 2B+1 contains a certificate of length at most B.
The resulting bounded-versus-exact-envelope equivalence holds for any acceptance
predicate. Local build: 8,268 jobs and pure-kernel guards pass.

These are distinct evidence levels: splitting has an actual TM2 transition
trace; padding has data-level length, recovery and equivalence theorems. The
padding theorem does not establish a runtime for padding, decoding, or an
arbitrary acceptance predicate. The splitter is proved on valid framed pairs;
it is not a malformed-input rejection theorem. Its two output tapes do not
satisfy the generic single-output computation wrapper.

The splitter's mixed-bit example separates word 01 and certificate 001 in ten
transitions; empty-word input takes four. The padding example packs 01 at bound
three into seven bits and recovers it. A short malformed frame is rejected by
the data decoder. No existing NP definition, permanent admission, toolchain,
upstream dependency or axiom was changed. These two modules total 280 lines.

Both modules are integrated. The full main build passes 8,884 jobs and all six
linters (16,823 declarations plus 18,431 generated declarations); public release
verification remains a separate check. Remaining A14 work:
place and wire the machines with initialized, preserved tapes; construct timed
padding/decoding with the required rejection behavior; prove both NP-class
directions; establish actual polynomial-time CNF serialization and the separate
unbounded-counter encoding into byte-valued Brainfuck cells. A14 remains partial.

In plain language: the sorter now keeps both pages intact. The envelope rule
shows how a shorter certificate fits a fixed-size packet without losing its
length. Building the whole fast checker still requires the envelope machinery
and connections to the verifier. Analogy confidence: 98/100.

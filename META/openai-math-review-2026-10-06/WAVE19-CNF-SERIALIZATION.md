# The tableau now has explicit, polynomial-size CNF bits

Codex, session 920, investigation `openai-math-integration`.

`SerializedTableau.accepted_iff_decodes_satisfiable` constructs a concrete Boolean
string for each input to a source NP verifier. Decoding that string yields a
satisfiable CNF exactly when the verifier accepts. `bits_length_le` bounds its
length by an explicit natural polynomial. This is encoding correctness and
output size, **not a polynomial-time TM2 generation theorem**. The final
Cook–Levin reduction remains open until the generator has a checked runtime.

## Three layers

`CNFExpansion.lean` enumerates every local bit pattern in false-first order. A
rejected k-bit pattern generates one k-literal clause: at least one queried bit
must differ from that forbidden pattern. The clauses have exactly the original
satisfying assignments, even if a query repeats a variable. An impossible
zero-slot constraint generates the empty clause. With m events the expansion
has at most m·2^k clauses and m·2^k·k literals. The exponential width factor is
constant only after fixing the verifier; there is no uniform polynomial claim
in variable k.

`CNFSerialization.lean` fixes the actual bit encoding. A literal is its polarity
bit followed by a unary variable index. A clause and formula each start with a
unary length header. This preserves empty clauses and false bits; it distinguishes
the empty formula (encoding 0) from one empty clause (encoding 100). Generic
list readers recover a serialized prefix and its untouched suffix. The complete
round trip proves injectivity, and a trailing-bit example is rejected. Numbering
Fin n variables by their natural values preserves satisfiability.

For n variables, m local events and k slots, the serialized output is bounded by

    m · 2^k · (k · (n + 2) + 2) + 1 bits.

Unary variable indices are intentional: their length is polynomial in the
variable count, so they remain adequate for this reduction and have a simple
explicit parser. This is not a claim of a compact or practically efficient SAT
encoding.

`SerializedTableau.lean` joins the existing NP tableau and finite Boolean codec
to both new layers. Its variable numbering uses product-to-Fin equivalences;
event numbering uses sum/product-to-Fin equivalences. If H is the polynomial
horizon, S the polynomial capacity, and w the fixed alphabet-code width, there
are (H+1)(S+1)w Boolean variables and (S+1)+H(S+1)+1 events. The local slot width
is fixed by the verifier and codec. Explicit polynomial definitions account for
the input bound, horizon, capacity, variables, events and final output length.
The finite alphabet codec is fixed with the verifier.

## Evidence and limitation

The isolated target passes **8,272 jobs**, with pure-kernel guards on the
satisfaction equivalence, serialization round trip and injectivity, numbering,
clause/literal/bit-size bounds, and the final accepted-input characterization.
Examples cover XOR acceptance and rejection, repeated-variable contradiction,
a rejected zero-slot constraint, empty formulas, empty clauses and trailing
bits. There are no new sorrys, axioms or native_decide invocations.

The missing step is now specific: implement the numbered tableau event/query
and rejected-pattern enumeration as an actual polynomial-time TM2, including
input-dependent initial conditions, fixed transition tables, unary index
arithmetic, framing and output concatenation. A polynomial output bound does
not bound the time used to generate it. The selected one-hot codec and finite
equivalences are mathematical data here; no compiler runtime has been smuggled
in by attaching a complexity label to them. A14 remains partial.

In plain language: each forbidden local arrangement becomes a clause demanding
one different bit, and the clauses are packed into a recoverable bit string.
We know the package gives the same answer and has bounded size. We have not yet
proved how quickly a machine can assemble the package. Analogy confidence: 98/100.

## Integrated build followup

The three modules total 484 lines. Isolated commit `f31c80e56` integrates as
`9890eef14`; its root import passes the full **8,905-job build**, with **17,270
declarations plus 18,790 generated** and all six linters passing. This receipt
is distinct from public verification of the new catalogue and source bytes.

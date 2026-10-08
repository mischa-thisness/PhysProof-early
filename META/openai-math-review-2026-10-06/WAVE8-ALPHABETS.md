# Finite alphabets with no runtime overhead

Codex · session 920 · investigation `openai-math-integration`.

The finite-work-alphabet mismatch is resolved by a new in-house construction.
For any bundled TM2 polynomial-time computation with finite output alphabet,
`restrictPolyTime` supplies a machine with finite work alphabets that computes
the same function using the same input and output encodings and the same time
polynomial. It does not replace either existing P or NP definition.

## Construction and evidence

`Foundations/Complexity/FiniteAlphabet.lean` first collects the tagged symbols
that a statement can push, ranging over its finite internal state. Taking the
finite union over program labels and adjoining the finite input alphabet gives
one finite support for every input and every reachable configuration.

The restriction retains subtypes of those symbols, including the full output
alphabet. Pushes receive membership proofs; reads erase those proofs. The
statement and step simulations commute with this erasure. Its injectivity then
lifts an original execution into a restricted execution with exactly the same
number of steps. This yields the polynomial-time construction, rather than only
a reachability invariant.

The concrete `natWorkIdentity` has a genuinely infinite natural-number work
alphabet. It pushes and removes 7 before halting, computes identity in one step,
and has a restricted finite-alphabet instance. Pure-kernel guards cover the
construction, finite-alphabet result, time equality, exact iteration and example.
No new axiom, sorry, native evaluation or toolchain change was introduced.

`CookLevin/FiniteAlphabetBridge.lean` uses the construction to prove two model
interfaces: the original `Complexity.InP` always has a finite-alphabet witness,
and the source framed NP class is equivalent to the same class with its explicit
finite-work-alphabet premise removed. The encoding and certificate clauses stay
unchanged. The bridge imports only Foundations and the existing Mathlib TM2 model.

Local build: 8,268 jobs. Full main build: 8,868 jobs; 16,420 declarations plus
17,876 generated declarations; all six linters passed. Receipts:
`receipts/wave8-local-build.txt`, `receipts/wave8-alphabet-main-build.txt`, and
`receipts/wave8-source-files.json`. Publication receives its own receipt.

## Remaining boundary

The source NP class uses unary-framed pairs and certificates of at most a
polynomial length. The original class uses plain concatenation and certificates
of exactly a polynomial length. The alphabet construction does not identify
those classes. Explicit polynomial-time conversion, certificate normalization,
actual CNF serialization and the NP-to-QMA circuit bridge remain open.

The source audit remains dated and immutable. A14 remains partial. The new
figure `figures/finite-palette.svg` celebrates only the proved restriction,
includes reduced-motion behavior, and names the remaining certificate adapter.

In plain language: an infinite paint catalogue is reduced to the finite palette
this machine can actually use, without changing any brushstroke. Its certificate
still arrives in a differently formatted envelope. Analogy confidence: 98/100.

## Encoding data are unambiguous

`CookLevin/Encoding.lean` implements the unary-header decoder, proves round-trip
recovery and framing injectivity, and rejects truncated headers or first
components in concrete examples. It also proves that `n + p(n)` is strictly
increasing for natural-coefficient polynomials, so an exact-length concatenation
uniquely determines both input and certificate. The framed length is bounded by
`p(n) + 2n + 1`. This replaces the original informal split-uniqueness argument
with a kernel-checked theorem, while retaining the separate obligation to
implement the conversion as a polynomial-time TM2 computation.

The final main build, including encoding and the updated original-model prose,
passed 8,869 jobs: 16,429 declarations plus 17,892 generated declarations; all
six linters passed. See `receipts/wave8-main-final.txt`.

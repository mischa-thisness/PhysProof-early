# Concrete octonions and the G₂ automorphism carrier

This worker replaces three data axioms with the actual real octonion
automorphism construction: `G₂`, `instGroupG₂`, and
`instTopologicalSpaceG₂`. The separate `instCompactSimpleLieGroupG₂` axiom
remains. This is a construction of the intended carrier and its basic structure,
not a completed proof of G₂ simplicity, connectedness, or dimension 14.

The branch starts at fetched `origin/main`
`85c4d81a79765e098c7f06a4ebec0b32e4982553`. Its shared claim owns only
`PhysProof/Algebra/LieGroup/OctonionAutomorphism.lean`,
`PhysProof/Algebra/LieGroup/SOConnectivity.lean`, and this evidence directory.
The source census changes from 124 to 121 actual axiom declarations, with
exactly those three removals and no additions. Existing declarations retain
their names and types.

## Mathematical construction

The octonion vector space is a pair of real quaternions. The explicit product is

`(a,b) ⋅ (c,d) = (ac − conjugate(d)b, da + b conjugate(c))`.

This is the Cayley–Dickson convention obtained from the formula in
[Baez, The Octonions, section 2.2](https://math.ucr.edu/home/baez/octonions/node5.html)
by conjugating the second quaternion coordinate. The module proves that the
space has real dimension eight, that the positive quadratic norm is
multiplicative, that nonzero elements have the explicit two-sided inverse, and
that the product is alternative but not associative. The product is deliberately
named rather than confused with the componentwise multiplication already
installed on quaternion pairs.

The group consists of every invertible continuous real linear endomorphism
preserving this product. Closure under composition and inversion is proved.
Finite dimensionality ensures that every real linear algebra automorphism is
included; preservation of the unit follows from multiplicativity and
surjectivity. This is the defining automorphism description of G₂ in
[Baez, section 4.1](https://math.ucr.edu/home/baez/octonions/node14.html).

The topology is inherited from the units of the continuous endomorphism algebra.
Its group operations are continuous and it is Hausdorff. An explicit grading
involution `(a,b) ↦ (a,−b)` supplies a nonidentity element. These controls and the
three replacement definitions pass strict transitive axiom guards permitting
only `propext`, `Classical.choice`, and `Quot.sound`.

The preexisting Hausdorff instance is also proved from the concrete topology,
removing its dependence on the remaining compact-simple axiom. It was already
a theorem and is not counted as a fourth retirement. The remaining G₂ axiom and
all E₈ declarations retain their original statements.

## Validation and handoff

The source-bound `validation.json` identifies the source commit, commands, log
hashes, source hashes, actual targeted-build outcome, and scoped scan results.
Failed iteration logs are retained losslessly as gzip files. The census in
`source-census.json` uses the repository's code-and-prose-aware scanner without
changing its counting rule. Combined full-project and dashboard checks belong
to the batch validation submission and are not inferred from this targeted build.

All builds use `bash scripts/lake-build.sh` in this worker's private copy-on-write
`.lake`, explicit worker identity, and `LAKE_NO_EMIT=1`. No session number was
borrowed. Gemini's session989 experimental validation reservations and Claude's
Lean4.35 assessment were observed and preserved. This branch does not modify
Validation, main, canonical reports, publication state, or the Lean toolchain.

The durable lesson from this attempt is that an opaque data declaration can
sometimes be retired by constructing its intended mathematical object, even
when the deeper property theorem remains open. Here the product, topology and
automorphism semantics are all inspectable, and the surviving compact-simple
obligation is now a statement about that concrete object.

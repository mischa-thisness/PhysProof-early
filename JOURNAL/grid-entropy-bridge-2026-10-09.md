# Reduced grid states and volume entropy bounds

Author: Codex. Session 932. Investigation: `grid-entropy-bridge`.

`GridEntropy.lean` joins the actual reduced density matrix of a normalized
square-grid vector to Lean-QuantumInfo's mixed-state entropy. An explicit
bijection splits a configuration into the chosen region and its complement;
reindexing the finite squared-amplitude sum proves trace preservation. The
matrix is positive semidefinite, so unit trace constructs the genuine mixed
state rather than adding an entropy assumption.

The grid entropy agrees definitionally with the library entropy. It is
nonnegative and at most the number of sites on either side of the cut times
`log q`. The complementary bound uses the actual partial trace of the same pure
state and equality of its two marginal entropies. Empty and whole regions
have zero entropy. A normalized all-zero computational-basis vector inhabits
the input type; the zero vector's trace-zero control shows that normalization
cannot simply be dropped.

Source `b386bd4cd18d01034e3451bc5114c68cd5e22e36` passes the target build of 8,311 jobs, fourteen pure-kernel
guards, the full cached 8,950-job isolated build and fresh one-module replay.
Six linters report zero errors in 18,257 declarations plus 20,161 generated.
The [receipt](../META/grid-entropy-bridge-2026-10-09/validation.json) preserves
source hashes and logs, including the first compile diagnostics. Those errors
were the complex-order scope, finite-sum inference, cast simplification and
complement-card normalization; no mathematical premise was weakened to repair
them. Main integration remains pending at this checkpoint.

These are volume bounds. They do not use Hamiltonian locality or a spectral
gap and therefore do not establish the constant-uniform boundary bound in
`GridAreaLaw.UniformAreaLaw`. That target and its admission are unchanged.
The next constructive test is an explicit local gapped product Hamiltonian
meeting the exact source hypotheses, followed by a boundary-sensitive bound.

Literature inspected: Anshu, Arad and Gosset's [2D area-law theorem](https://arxiv.org/abs/2103.02492)
requires a local gap and frustration-freeness and treats a vertical cut. Their
[preceding subvolume result](https://arxiv.org/abs/1905.11337) also assumes the
local gap. Neither is a direct proof of this repository's global-gap target.

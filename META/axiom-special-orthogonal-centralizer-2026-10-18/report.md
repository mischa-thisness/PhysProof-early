# SO(n) centralizer support completed

The new `SpecialOrthogonalCentralizer.lean` proves that a real matrix
commuting with every SO(n) matrix is scalar when n ≥3. Its stronger block
theorem proves that a matrix commuting with every `diag(I_a,B)`, B∈SO(b),
b≥3, is `diag(C,μI_b)`: both mixed blocks vanish. No orthogonality,
invertibility, closedness or connectedness premise is imposed on the matrix.
An orthogonal centralizer element is then identity or negative identity.

The proof uses existing, fully proved `CompactSimple.givensRotationSO`
witnesses. Half turns on two axes force off-diagonal and mixed entries to
zero; quarter turns identify diagonal entries. The block theorem is a
new complete intermediate result for the SO(n) simplicity construction,
not a retirement of `son_simple_axiom` by itself.

## Interfaces

All declarations are public in `PhysProof.SpecialOrthogonalCentralizer`:

- `eq_scalar_of_commute`: centralizer matrices are `μ • 1` for n≥3.
- `eq_fromBlocks_of_commute`: centralizer of the second-summand SO(b)
  is precisely of block shape `fromBlocks C 0 0 (μ • 1)`.
- `eq_one_or_neg_one_of_orthogonal_of_commute`: orthogonal centralizer
  matrices are `1` or `-1`.
- `eq_zero_of_mul_eq_self`, `eq_zero_of_eq_mul_self`: rectangular matrices
  invariant under all right/left SO(n) multiplication vanish for n≥2.
- `off_diagonal_eq_zero_of_commute`, `diagonal_eq_of_commute`,
  `givens_pi_eq_diagonal`: reusable coordinate lemmas.
- `two_dimensional_counterexample`: an actual non-scalar matrix commuting
  with every SO(2) matrix, so the dimension bound cannot be removed.

No existing declaration, axiom or signature changed. The only imports are
the existing `CompactSimple` module and `AssertPureKernel`; this creates no
SOConnectivity import cycle. No external package or toolchain changed.

## Validation and controls

`build-05.log` records the final targeted wrapper build:
`Build completed successfully (8272 jobs).` All nine `assert_pure_kernel`
guards passed; the printed block theorem closure consists exactly of
`propext`, `Classical.choice`, and `Quot.sound`. The new file has no build
warnings. Existing imported CompactSimple warnings remain visible.

Inline controls instantiate scalar 7 in dimension three, exhibit negative
identity distinct from identity in dimension four, apply the orthogonal
theorem to negative identity, and recover distinct values 7 and 2 from a
concrete 1+3 block matrix. The SO(2) counterexample is the quarter-turn
matrix, with commutation derived from orthogonality and determinant 1 via
the explicit two-by-two adjugate.

Scoped conditional-form, axiom-discharge, exfalso-vacuous and unused-hypothesis
scans found zero findings in the new module. Full scoped JSON is preserved;
findings in older neighboring sources are outside this task. Early scans
highlighted tactic-hidden dimension uses and a redundant distinct-axis
hypothesis on the matrix formula. Dimension uses are now explicit, and
the formula is proved for all axes, including coincident ones; only its
use as an SO(n) witness still correctly requires distinct axes.

All five build logs are retained. Build 01 failed on local simplification
and inequality syntax. Build 02 passed the complete centralizer proof but
failed on a recursive simplifier invocation in the SO(2) control. Build 03
passed; build 04 added the block control and passed; build 05 generalized
the half-turn formula and made dimension uses explicit, and passed.

The cache is private, created by copy-on-write using the standard setup
script. Builds used explicit worker identity and investigation ID,
`LAKE_NO_EMIT=1`, and no borrowed session ID. Normal hooks and commit signing
are required for the handoff. No canonical source/report, lifecycle or
publication operation was performed.

## Remaining work

The full odd/even route is recorded in `so-simplicity-plan.md`, with
the geometric centralizer argument and primary Mathlib source references.
Matrix/isometry transport, extension-by-identity embeddings, reflection-pair
generation and subgroup assembly remain outside this completed file.
Integration should add the new module to the root import when its consumers
are ready, run the combined full build, and retain the distinction between
this support theorem and the eventual exact axiom retirement.

In plain language: a linear device that commutes with every rotation in a
space of at least three dimensions must stretch every direction by the
same amount. If rotations act only on one part of the space, the device
cannot mix that part with the rest. Analogy confidence: 95/100; "device"
means a real linear map, and need not preserve distances.

# Actual orthogonal Spin block product and its diagonal-sign kernel

The new `EuclideanSpinBlockInclusion.lean` constructs the continuous homomorphism

```lean
blockSpin (m n : ℕ) : Spin m × Spin n →* Spin (m + n)
```

Its value is the product of the actual left and right Clifford algebra maps.
The complete vector action sends `Fin.append v w` to
`Fin.append (vectorAction m g v) (vectorAction n h w)`. No image-membership,
commutation, injectivity or kernel premise is assumed.

The uniform identity-fiber theorem is

```lean
blockSpin m n (g, h) = 1 ↔
  (g = 1 ∧ h = 1) ∨ (g.val = -1 ∧ h.val = -1)
```

For actual coordinates `i : Fin m` and `j : Fin n`, this becomes the exact kernel
set `{(1,1), (minusOne i, minusOne j)}`. If either factor has dimension zero,
the identity-fiber condition reduces to identity in the other factor. Thus the
zero-dimensional convention does not manufacture a nonexistent negative sign.

## Proof and meaningful controls

Orthogonality of the two coordinate blocks follows directly from the finite
sum defining the quadratic form. Mathlib's
`CliffordAlgebra.ι_mul_ι_comm_of_isOrtho` proves anticommutation for their odd
vectors. Two-step induction on an even word cancels two signs at a time.
The earned `spin_even_unit_word` characterization then proves that every left
Spin value commutes with every right vector. `Commute.list_prod_right` extends
this to an entire right Spin word. This supplies the multiplication law of the
actual product homomorphism.

Commutation with complementary vectors and Spin unitarity make each block fix
the other's vectors. Combined with the existing embedding intertwining theorem,
this gives the full block action. If the product is identity, both original
vector actions are identity. The proved `vectorAction_kernel_iff` reduces their
Clifford values to scalar signs; scalar preservation rules out the two mixed
sign pairs. Continuity uses the existing subtype and product topology and the
existing continuous multiplication.

The controls use actual constructed elements:

- `gut_block_kernel_control` specializes the exact kernel to Spin(6)×Spin(4).
- `gut_block_sign_controls` proves that the diagonal minus signs disappear,
  while either individual minus sign remains nonidentity in Spin(10).
- `gut_block_halfTurn_action` computes both coordinate half-turn actions;
  `gut_block_halfTurn_ne_one` proves that their product is nonidentity.
- `leftSpin_fixes_right` and `rightSpin_fixes_left` prove complementary-block
  fixation for every element, including those half-turns.
- `blockSpin_zero_left` and `blockSpin_zero_right` prove the dimension-zero
  boundary cases with no positivity premise.
- `block_odd_axes_not_commute` proves that actual odd coordinate unit vectors
  fail to commute. Its proof uses the real module equation `2 • x = 0` and
  invertibility of the unit-vector pair; it assumes no false no-zero-divisors
  instance for the Clifford algebra.

Pinned Mathlib locations are `LinearAlgebra/CliffordAlgebra/Basic.lean:278`
(orthogonal anticommutation), `Algebra/BigOperators/Group/List/Basic.lean:134`
(commutation with a product), and `QuadraticForm/Basic.lean:1047`
(the orthogonality equation). Local predecessor APIs supply actual even words,
unitarity, faithful quadratic-isometry embeddings and the vector-action kernel.
A search of source, proposals and attempt history found no existing target with
these names; the unrelated renormalization `BlockSpinTransformation` is not used.

## Scope and what remains

This earns the diagonal Clifford block inclusion needed on the Pati–Salam road.
It is not a homomorphism from an ordinary tensor product of the full Clifford
algebras: the odd-vector control explicitly distinguishes that claim.
The native SU(4)/Spin(6) and SU(2)×SU(2)/Spin(4) constructions, their precise
central-sign correspondence, and compatibility with the faithful SU(5) lift
remain separate obligations. The original Pati–Salam maps and all retained
axioms are unchanged. This leaf retires no axiom and does not complete the GUT
commuting diagram.

## Fixed input and validation

Task `euclidean-spin-block-inclusion-2026-10-25` retains its coordinator-assigned
worker session **1015**. The explicitly reviewed dependency is
`625419bb00f01127e8f303a6502b30333a8bc33b`, task
`euclidean-spin-isometric-embedding-2026-10-25`. The new leaf imports that fixed
construction; its 19-module PhysProof import closure contains no GUT module.

Exactly one managed worktree creation was requested. Its pending operation
`3e005c42-5989-43f2-bf19-ee6382256145` completed with successful registration at
`/home/mischa/.codex/worktrees/euclidean-spin-block-inclusion/PhysProof`.
The branch is `codex/euclidean-spin-block-inclusion-2026-10-25`. Fresh seats and
registry inspection found no overlapping scope. The atomic two-path claim
preceded source writes. No fallback or duplicate checkout was created.
A private writable reflink cache was copied from the fixed predecessor, with
its directory and distinct artifact inode verified.

All **2,282** pre-existing tracked Lean files, including **969** under
`PhysProof/`, preserve their baseline hashes. These are dependency-snapshot
counts. The new 316-line source has SHA-256
`d6f2d4c789c2a52bfed2e14d733b1b9fb769eb56311be36c2d88d7b34259278a`.

With `LAKE_NO_EMIT=1`, two Lean threads and explicit worker identity/session:

```text
bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.EuclideanSpinBlockInclusion
Built PhysProof.Algebra.LieGroup.EuclideanSpinBlockInclusion (6.0s)
Build completed successfully (8282 jobs).
```

All **22** strict guards pass. Four complete actual axiom prints contain only
`propext`, `Classical.choice`, and `Quot.sound`. Final diagnostics have zero
compiler PANIC occurrences and zero leaf warnings; dependencies replayed 184
inherited warnings. Eight scoped scanners return zero findings. This is a
single-file scanner corpus: the degenerate-witness registry is absent and four
external binder-head symbols are reported as skipped.

Three attempted sources and full logs are retained privately and hashed in
`validation.json`. Attempt one already proved the homomorphism and complete
block action; remaining errors concerned subtype simplification, both directions
of an iff, numeric dimension matching and the too-strong domain lemma described
above. Attempt two passed all original endpoints and 15 guards. Attempt three
checked the final added concrete controls and seven additional guards. No failed
attempt is overwritten or represented as successful.

This is targeted local validation. No full integration build, independent kernel
replay, canonical landing or publication is claimed.

Plain-language gloss: two rotations acting on separate coordinate blocks can be
combined. At the Spin level each carries a sign that ordinary vector rotation
cannot see; the combined map forgets exactly a simultaneous reversal of both
signs. Confidence 95/100: this reflects the proved product and kernel, while
omitting the Clifford algebra and zero-dimensional convention explained above.

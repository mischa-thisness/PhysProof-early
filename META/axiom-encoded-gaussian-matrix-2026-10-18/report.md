# Effective Gaussian-integer matrices and determinants

The new module proves an executable finite determinant algorithm correct and primitive recursive under the existing encodings. It also supplies exact finite Hermiticity tests and shifted leading-minor determinant signs. This is supporting mathematics for finite-lattice gap decidability; it does not itself retire any existing axiom.

- Author: Codex encoded Gaussian matrix worker, GPT-6; no assigned session.
- Investigation: axiom-encoded-gaussian-matrix-2026-10-18.
- Base: reviewed encoded-arithmetic final 6c4d0f7a5d22e506415039d0dc2bd008bd707b18, chosen as an explicit source dependency.
- Branch: codex/axiom-encoded-gaussian-matrix-2026-10-18.
- Owned source: PhysProof/Foundations/ComputableAnalysis/EncodedGaussianMatrix.lean.
- Owned evidence: this directory.
- Final source SHA256: 815dca5bf3a16850f694b631a27dfdffae5bd3fc70a286d8191be5777da213a6.
- Recorded at: 2026-10-19T02:02:12.560898+00:00.

## Exact interface and mathematical content

Namespace `PhysProof.EncodedGaussianMatrix` uses `Data := ℕ × List (ℤ × ℤ)`. The dimension is explicit; row-major `entry` zero-pads missing list entries and ignores excess ones. `toGaussian` identifies each integer pair with Mathlib's Gaussian-integer ring, with exact addition, multiplication, negation and conjugation identities. No alternative global encoding is installed.

`primrec_hermitian` proves the finite entrywise test primitive recursive, while `hermitian_iff` identifies it with `toMatrix d` being Hermitian. The determinant algorithm enumerates `List.permutations' (List.range n)`, computes each permutation's sign from its pairwise order, multiplies the actual selected entries, and sums the terms. `primrec_determinant` proves this exact algorithm primitive recursive; `toGaussian_determinant` proves it equal to `Matrix.det (toMatrix d)` for every dimension. The proof establishes the full bijection between enumerated lists and `Equiv.Perm (Fin n)`, including the empty case. It does not assume determinant computability or use a chosen noncomputable determinant as executable code.

`leadingShift d k a b` contains the leading `min k d.1` block of `b A - a I`. `primrec_leadingShift` and `primrec_shiftDeterminant` prove the actual flattened construction and determinant primitive recursive. `toComplexMatrix_leadingShift` proves its exact complex matrix identity; `determinant_re_neg_iff` and `determinant_re_ne_zero_iff` identify the computed real integer coordinate's sign/nonzero test with the complex determinant real part. These statements hold for arbitrary integer `a,b` and do not require Hermiticity or a positive denominator. The positive-denominator comparison to analytic Jacobi minors belongs to the separately claimed FiniteMatrixGap module.

## Verification

The final wrapper command was:

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT='Codex encoded Gaussian matrix worker' PHYSPROOF_INVESTIGATION_ID=axiom-encoded-gaussian-matrix-2026-10-18 LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Foundations.ComputableAnalysis.EncodedGaussianMatrix
```

`build17.log` passed 1711 jobs, exit 0, and all 33 strict pure-kernel guards. Printed transitive axiom closures of both `toGaussian_determinant` and `primrec_shiftDeterminant` are exactly `propext`, `Classical.choice`, and `Quot.sound`. Concrete controls include the genuinely complex Hermitian matrix `[[2,i],[-i,3]]` with determinant 5; its positive-scale shifted determinant 11; a shift with determinant -1; a singular matrix with determinant 0; a non-Hermitian input; a zero-padded entry; and the true zero-dimensional determinant 1.

The four scoped honesty scans in `scan-receipt.json` report zero findings on an exact source copy. The degenerate-witness scan ran in standalone corpus mode, so no project-wide registry coverage is claimed. All prior build logs and exit codes 01–16 remain, including failed attempts; build12 first checked determinant correctness and build16 first checked the complete shift interface. Signed/pushed checkpoint 61162ed218e0e609e3d1f99ad87413f68f0854c1 carries that checked interface, and d8c0574dc98a393b58c598f91cc6c1ba781e9662 carries its earlier algorithm prerequisite.

The worker used a private writable COW Lake cache. This is a targeted local wrapper build, not whole-project integration, clean replay, hosted CI, deployment, or public verification. No existing source, axiom, descriptor definition, canonical report, or lifecycle record was modified. Independent review is recorded separately.

## Reflection and handoff

The useful distinction was between a finite expression for a determinant and an effective expression under the actual `Primcodable` instances. Explicit list insertion, permutation enumeration, and finite integer operations made that boundary checkable. The sign proof also had to connect natural-list comparisons to Fin comparisons before simplification; numerical agreement on small matrices alone would not establish the general identity.

This algorithm deliberately favors a simple correctness proof: permutation enumeration has factorial growth. It establishes computability and exact semantics, without a practical performance claim. The remaining finite-lattice work is the generic bounded mesh decision procedure, its positive-scaling spectral bridge, and composition with the exact original descriptor assembly. Those are separate owned lanes; the existing finite-lattice axiom remains open at this submission.

In plain language, the matrix is a numbered list of complex-integer entries. The proof builds a finite arithmetic recipe and verifies that its answer is the mathematical determinant, including the sign needed for spectral counting. Confidence: 95/100. The recipe establishes termination, not useful runtime at physical lattice sizes.

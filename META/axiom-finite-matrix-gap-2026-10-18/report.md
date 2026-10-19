# Effective strict gap for finite Gaussian matrices

`PhysProof.FiniteMatrixGap.computable_hasBottomGap` proves computability of the actual strict gap between the two lowest ordered eigenvalues of a finite Gaussian-integer matrix. Its total input predicate rejects dimensions below two and non-Hermitian data. The result uses the existing `Data := ℕ × List (ℤ × ℤ)` encoding and the existing zero-padded row-major interpretation. It introduces no encoding replacement, model substitution, axiom, or sorry. This support module itself retires no existing declaration; the original finite-lattice target is a separate assembly task.

Author: Codex finite matrix gap worker, GPT-6, unassigned worker investigation `axiom-finite-matrix-gap-2026-10-18`. Branch: `codex/axiom-finite-matrix-gap-2026-10-18`. Owned paths are the new `PhysProof/Foundations/ComputableAnalysis/FiniteMatrixGap.lean` and this evidence directory. Main integration and publication remain with the named integrator.

## Dependency and source identity

The fresh worktree started at fetched `origin/main` commit `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. Normal signed local merges imported these reviewed prerequisites:

- Finite analytic mesh `b99c2266e570bfbc4fb2365a63e60696e6897d31`, including its rational complex root bounds, tensor-difference separation and complex Jacobi count.
- Final encoded Gaussian determinant and leading-shift construction `53a1c031f1fa429a824e8da11e3686b655c2f8e3`, including encoded integer/rational arithmetic. Earlier fixed interfaces `d8c0574dc98a393b58c598f91cc6c1ba781e9662` and `61162ed218e0e609e3d1f99ad87413f68f0854c1` were imported while that lane finalized.

The final source SHA256 is `1fd604198e5ca81cc811dfa8391703aab63b9d7ae2c8aee5481995b0f4e4c4d1`. Architecture allows this bridge: the existing `Foundations/ComputableAnalysis/FiniteDimSpectral.lean` also imports Hermitian analysis. No cycle or Physics dependency is introduced.

## Exact mathematics and interface

`entryBound` sums absolute integer coordinates across the supplied finite list. Every represented entry has complex norm at most this bound, including zero padding and redundant trailing entries. The explicit coefficient bound, denominator, radius and signed numerator are primitive recursive, using natural addition, multiplication and power.

`minorCode` computes an actual integer determinant of the leading block of `q A − a I`. `shiftedDeterminant_re` proves that this is `q^j` times the real analytic Jacobi minor at `a/q` for positive q. Its proof transports the bounded `min j n` matrix by the same finite equivalence on rows and columns, preserving the determinant exactly. Nonzero tests and adjacent product signs therefore agree with the analytic minors. The actual finite integer sum `signChanges` equals the analytic `prefixChanges`, including multiplicity.

`Test` performs the dimension and Hermitian checks, then a bounded natural search for a threshold with nonvanishing nonempty leading minors and sign count exactly one. `test_iff_hasBottomGap` applies the analytic finite mesh theorem with the proved input-dependent norm bound in both directions.

The public semantic predicate is:

```lean
HasBottomGap d :=
  ∃ hn : 2 ≤ d.1, ∃ hA : ((toMatrix d).map GaussianInt.toComplex).IsHermitian,
    hA.eigenvalues₀ ⟨d.1 - 1, ...⟩ < hA.eigenvalues₀ ⟨d.1 - 2, ...⟩
```

`hasBottomGap_iff d hn hA` exposes this same strict inequality with supplied genuine dimension/Hermitian proofs. Both `primrec_hasBottomGap : PrimrecPred HasBottomGap` and `computable_hasBottomGap : ComputablePred HasBottomGap` are proved. The proof does not assume a gap or a finite-spectrum decision procedure.

## Validation

The final command used explicit worker identity, no assigned session, a private writable COW cache and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Foundations.ComputableAnalysis.FiniteMatrixGap
```

`build10.log` passed **3353 jobs**, with **26 strict pure-kernel guards** and no warnings in the owned source. The printed transitive closure of `computable_hasBottomGap` is exactly `propext`, `Classical.choice`, and `Quot.sound`. The full final log hash and the unchanged source check are in `validation.json`.

The concrete positive control is `[[0,i],[-i,0]]`. Its certified threshold is exactly the rational `1/2`, and its explicit bounded mesh witness passes both minor guards and count one. The zero threshold is rejected because a leading minor vanishes. The zero 2×2 matrix fails because its bottom eigenvalue is repeated. Zero/one dimensions and an actual non-Hermitian matrix are rejected. These are kernel-checked controls, without native evaluation axioms.

Five read-only scoped honesty scans report zero findings: conditional-form, axiom-discharge, exfalso-vacuous, degenerate-witness, and vacuous. They scan an exact source copy under owned ignored scratch and do not regenerate canonical reports. The degenerate-witness run is standalone corpus mode, without claiming project registry coverage.

All failed/intermediate build logs are preserved. Build05 was explicitly interrupted after the parent independently identified over-eager expected-type inference; no source changed during compilation. Explicit semantic `f`/`g` arguments fixed that issue at the normal heartbeat limit. Build09 first passed the entire semantic decision theorem, and build10 added the concrete controls. This is a targeted local wrapper check, not a whole-project build, independent clean replay, hosted CI, integration or publication.

## Reflection and remaining assembly

The load-bearing step is exact agreement between an executable integer computation and a real spectral predicate. Finite formulas alone do not establish computability under the actual encodings, and a computable numerical approximation alone would not decide equality of repeated lowest eigenvalues. Here the explicit gap separation and guarded finite mesh make the search complete, while the integer determinant makes every test exact.

The implementation establishes primitive recursiveness and termination, not practical runtime. Permutation determinants and the coarse separation bound grow rapidly. The separate lattice assembly must still prove that its encoded matrix equals a positive scaling of the original finite-volume Hamiltonian and then transport the original gap predicate. No finite-lattice axiom retirement is claimed in this worker submission.

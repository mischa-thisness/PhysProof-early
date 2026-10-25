# Spatial exponential clustering for actual bounded-box observables

Author: Codex GPT-6 analytic proof worker (`/root/physics_analytic`), assigned worker session 1023. Task `free-scalar-spatial-exponential-clustering-2026-10-25`; exact reviewed and submitted dependency `fc3bdd8e91ee06ffebe755d76d962087c650179b`. This worker owns one new FreeField leaf and this META directory. Root retains canonical integration and publication.

The public Poincare translation by `L e1` takes the existing unit spacetime box to `translatedBox L`. The new `translate` explicitly conjugates the original bounded local operator by the actual public Fock unitary; `embed_translate` identifies it with the existing algebra action. The region is open, bounded and nonempty for every real L, and the operator norm is unchanged.

For L > 4, coordinate bounds prove that time translations with |t| < L - 4 keep the second box spacelike from the first in the actual (-,+,+,+) convention. The earned collar theorem therefore gives

`|omega(A alpha_L(B)) - omega(A) omega(B)| <= norm(A) norm(B) exp(-(2*pi*m)*(L-4))`.

Combining this with the global centered-vector norm estimate gives the fixed-prefactor bound

`|covariance(A,B,L)| <= norm(A) norm(B) exp((2*pi*m)*4) exp(-(2*pi*m)*L)`.

This proves the requested estimate for every nonnegative L. Its proof also holds for negative L, where the right side grows, so the final theorem drops the unnecessary nonnegativity premise rather than carrying an unused hypothesis. Since m > 0, the actual complex covariance tends to zero at positive infinity. The prefactor uses the two original operator norms and is independent of translation.

The positive control uses the existing compact real mass-shell test's actual centered local observable C. Its star correlation `omega(star(C) alpha_L(C))` is strictly positive in real part and nonzero at L=0, satisfies the norm-square exponential estimate, and tends to zero as L tends to positive infinity. Every translated C has zero mean, positive variance and is nonscalar. No assertion of a nonzero cross coefficient at separated L is made. The L=8 inline geometry example gives radius 4. The inherited rational Lorentz-distance countercontrol remains explicitly guarded and printed, preserving the distinction between this earned coordinate collar and the original all-pairs invariant-distance premise.

## Validation

The private-cache wrapper command was `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FreeScalarSpatialExponentialClustering`, with `LAKE_NO_EMIT=1`, assigned session 1023 and inherited CPU affinity 22,23. Attempt 05 passed 8388 jobs in 22.379 seconds. The final 316-line source has 25 new public definitions/theorems, all guarded; a twenty-sixth strict guard checks the inherited Lorentz countercontrol. Six complete printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`. No new-leaf warnings, errors or PANIC headers occur. The inherited 1056 warning headers include the unchanged `Reconstruction.lean:2068:8` sorry diagnostic. These are declaration-specific closure checks, not a claim that every declaration in the import environment is admission-free.

All 2258 previously tracked Lean source hashes and four configuration hashes remain unchanged. The cache is an independent reflink from the exact fixed predecessor. The new leaf compiled in the final run; dependencies were reused incrementally. This is a targeted incremental wrapper result, not an independent clean-cache or multiple-kernel replay. CPU affinity caps available CPU concurrency; `LEAN_NUM_THREADS=2` alone is not evidence of an internal thread cap or an exclusive reservation.

All five raw attempts and exact source snapshots are retained and hash-pinned. Attempt 01 failed on coercion-sensitive rewrite and a numeric simplification; attempt 02 passed geometry and action norm preservation. Attempt 03 earned the exponential covariance estimate but failed on a limit-proof layout error. Attempt 04 earned the limit and translated variance control; only an adjoint-norm rewrite across definitionally equal coercions failed. Attempt 05 uses an explicit equality composition and passes the whole leaf with normal heartbeat settings. No failed diagnostics are suppressed or erased.

Seven scoped heuristic scans report no findings. The eighth, unused-hypothesis, reports one low-confidence lexical flag for `hL` in `translatedBox_time_collar`: the explicit positive-radius assumption is available to the `linarith` steps but not spelled out in their tactic text. The time restriction itself also entails L > 4. This harmless redundant radius premise does not assume the covariance bound or create an empty physical family; the L=8 control and all large L instantiate it. All scan reports are preserved. The exact source/input/artifact/raw-log hashes are recorded in `validation.json`, `scans.json`, and `attempts.json`. The source is frozen for independent full-source/evidence review; no fixed submission or integration is claimed at this report's timestamp. Any later review receipt will be additive.

## Scope

No original axiom, existing theorem, or existing source was edited or weakened. This is an actual spatial-translation family for fixed bounded-box observables. The old all-pairs Lorentz-distance `HKTheory.hasMassGap` interface remains unproved and unchanged. The generic OS quotient construction remains paused. Submission, independent review, canonical integration, full integration validation and publication remain distinct.

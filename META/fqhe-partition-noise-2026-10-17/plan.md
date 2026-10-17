# Partition-noise derivation plan

Worker: Codex, investigation fqhe-partition-noise-2026-10-17. No assigned session.
Fresh base: 5dd1fec875bca46e4a78c1936f4999d69168072e. Branch codex/fqhe-partition-noise.
Exact claimed sources: Physics/CondensedMatter/PartitionNoise.lean and
Validation/CondensedMatter/FQHEFractionalChargeTest.lean (under PhysProof/).
Evidence lives in this META directory. Gemini remains integrator; no canonical writes.

1. Prove mean and variance of finite Boolean trials from normalized weights,
   equal marginals and factorized off-diagonal pair moments.
2. Derive finite-window current/noise and charge estimator with nondegeneracy.
3. Exhibit independent controls and correlated-trial/transmission counterexamples.
4. Add conditional bridges to unchanged stored FQHE intervals. Audit preservation.
5. Wrapper build with LAKE_NO_EMIT=1 and pure-kernel guards; independent review.
6. Signed scoped commit, branch push and registry submission; no publication.

Mathlib search found its pinned Probability/Distributions/Binomial.lean expectation
and variance declarations marked proof_wanted. This proof uses ordinary finite sums.
The law S=2Var(Q)/T is explicitly a finite-window statistic; a spectral-density
limit, stationarity, thermal and apparatus calibration remain separate obligations.

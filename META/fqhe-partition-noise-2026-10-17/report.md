# Finite-window partition-noise inference

The new `PartitionNoise.lean` derives charge inference from finite Boolean
transmission statistics. It fills the missing statistical step behind the FQHE
validation file's quoted partition-noise formula. Existing data, types and proofs
are preserved exactly; this does not certify those measurements or their errors.

Worker: Codex (`codex-fqhe-partition-noise`), investigation
`fqhe-partition-noise-2026-10-17`. No assigned session. Gemini remains the named
integrator. Fresh base: `5dd1fec875bca46e4a78c1936f4999d69168072e`.
Branch: `codex/fqhe-partition-noise`.

## Derivation and controls

For `N` Boolean trials on a normalized finite nonnegative ensemble, assume common
transmission probability `p` and off-diagonal joint moment `p²`. These assumptions
are pairwise independence for Bernoulli variables; no variance/noise formula is
among the premises. Finite-sum covariance cancellation proves

- `E[count] = N p` and `Var(count) = N p (1-p)`;
- `Q = q count`, hence `E[Q] = q N p` and `Var(Q) = q² N p (1-p)`;
- `I = E[Q]/T`, `S_T = 2 Var(Q)/T`, hence `S_T = 2 q I (1-p)`;
- `S_T / (2 I (1-p)) = q` when `N>0`, `q>0`, `T>0`, `0<p<1`.

Here `I` is transmitted current and `p` is transmission probability. It is not the
backscattered-current convention. An explicit two-coin product distribution proves
the assumptions inhabited at every `p∈[0,1]`; controls reconstruct charges 1,
1/3 and 1/4 in elementary-charge units. The endpoints fail inference, as expected.

Two concrete falsifiers demonstrate the inference assumptions' force:

- Perfectly correlated trials retain marginal probability 1/2 but fake twice the
  actual charge under the partition estimator: actual 1/3 yields inferred 2/3.
- Independent whole-charge carriers at `p=3/4`, `T=3/2` and one-third-charge
  carriers at `p=1/4`, `T=1/6` both produce `(I,S_T)=(1,1/2)` with two trials.
  Unknown transmission and incident trial rate therefore leave charge ambiguous.

Three additive validation bridges put reconstructed one-third/one-quarter charge
inside the stored de Picciotto/Dolev intervals and whole charge outside the stored
one-third interval. These are conditional interval memberships/exclusion, not
new experiments, microscopic derivations, uncertainty estimates or stronger
`TestablePrediction` statements.

## Source and calibration boundary

Primary full text read: [de Picciotto et al., arXiv cond-mat/9707289](https://arxiv.org/pdf/cond-mat/9707289),
especially p.2 Eq.(2). [Nature's record](https://www.nature.com/articles/38241)
and the bundled scholarly lookup confirm DOI `10.1038/38241` and bibliographic
identity. The paper treats finite-temperature interpolation, weak backscattering,
transmission calibration, gain/background noise and nonlinear-current limits.

`S_T` is a finite-window variance statistic. Identifying it with measured one-sided
zero-frequency spectral density needs a stationary time-process model, long-time
limit, bandwidth response and experimental calibration. Thermal and amplifier
noise are not modeled. The carrier charges 1/3 and 1/4 are model inputs, not
consequences of a Hamiltonian or filling factor. In particular, matching quarter
charge does not determine a Pfaffian order. The stored ±0.02 uncertainties were
not re-audited or replaced in this task. These limits are explicit in source.

## Verification and preservation

- Target module: wrapper build-03 passes with all model/control pure-kernel guards.
- Validation target: wrapper build-04 passes, 8271 jobs.
- Full wrapper build: 9080 jobs, root lint reports zero errors in 21894 declarations
  and 22290 automatically generated declarations. Existing lint warnings remain.
- Every build used `LAKE_NO_EMIT=1`, worker role and explicit investigation identity.
- `check-preservation.py` removes exactly one added import and one appended section,
  then compares remaining bytes with the exact base. All 24 existing `def`/`theorem`
  declarations plus data, comments, proofs, citations and guards remain byte-identical.
- `build-receipt.json` records final source hashes and the observed build commands.
  `source-checkpoint.json` matches the final files. Full logs, including the initial
  failed proof iteration, are preserved losslessly as `.log.gz`, with hashes and
  readable excerpts. Logs replay some old cache traces; the newly built modules
  and root use this worker's private paths.
- Independent review: parent Codex reviewed the module and additive bridge on
  2026-10-17 and returned PASS for mathematical correctness, nondegeneracy,
  counterexamples and scientific scope. See `review.json` for source hashes.
- Scholarly self-tests: six suites pass. Reference-enrichment self-test: 20/20.
  The offline untitled-citation audit reports 56 existing probable mis-grafts;
  this is not a clean whole-repository source audit. Its generated report was
  copied into this META scope, then the tool's own checkout-side tracked report
  was restored byte-for-byte to HEAD. No canonical store was regenerated.

The new module is reachable through the existing FQHE root import, so no shared
root import change is needed. No new dependency or toolchain pin is introduced.
The private `.lake` was reflink-copied under the completed HOM lane's build lock;
it is a separate writable cache. The system Python 3.14 scholarly CLI fails on
an existing argparse `%PDF-` help-string bug; bundled Python succeeded without
editing that unrelated script.

Local elaboration, pure-kernel closure checks and full-root linting are established.
A fresh external kernel replay, hosted CI, merged integration and public readback
are separate, unclaimed stages. The designated integrator must review the exact
submitted commit, run combined integration gates and publish landed code.

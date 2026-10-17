# Finite bidirectional thermal transport

The new model derives signed transfer probabilities and the thermal-plus-partition
variance from a normalized microscopic probability law. It then constructs a
finite independent product of possibly different channels and derives the mean
and variance of total transferred charge. The independent thermal toy shows a
specific limitation of the prior charge estimator: applying its directed,
zero-temperature formula can return twice the supplied charge.

Author: Codex thermal partition noise worker. No coordinator-assigned session.
Branch: `codex/thermal-partition-noise`.
Base/dependency: `75afc2f4b4f125f24a91e1e3decd0d0d66684e9d`, reviewed submitted
`fqhe-partition-noise-2026-10-17`. That dependency supplies the finite Ensemble
interface. It must be integrated before this child, or landed together with its
exact reviewed history.

## Derivation

One opportunity has independent Boolean left occupation L, right occupation R,
and transmission B. The real-valued signed transfer is X=B(L−R), with positive
sign for left-to-right transport. The model constructs all eight microscopic
weights as a product of Bernoulli weights and proves normalization/nonnegativity.
Summing the fibers of X derives the probabilities of +1, −1 and 0:

- P(+1)=t fL(1−fR)
- P(−1)=t fR(1−fL)
- P(0)=1−t[fL(1−fR)+fR(1−fL)]

The central second moment is computed from the law itself:
E[X]=t(fL−fR) and
Var(X)=t[fL(1−fL)+fR(1−fR)]+t(1−t)(fL−fR)².
No mean, variance or current/noise formula is an assumption.

The arbitrary finite channel theorem constructs product weights, proves
expectation factorization and the vanishing off-diagonal centered moments, and
then sums the diagonal variances. Channel occupations and transmission may differ.
Charge is q times the sum; current is E[Q]/duration and the finite-window noise
statistic is 2 Var(Q)/duration. Positive duration is required for that physical
interpretation; the algebraic equalities use Lean's total real division.

## Controls and validation bridge

The normalized half-filled equilibrium law has zero mean and variance t/2.
At full transmission its variance is 1/2. Directed full/empty occupation recovers
mean t and variance t(1−t). A heterogeneous two-channel instance has mean 1/2
and variance 3/4, exercising the actual product construction.

Two failure controls distinguish independent marginals from joint independence.
Identical left/right half-filled occupations yield zero transfer/noise although
the independent law predicts variance 1/2 at full transmission. Reusing one
channel outcome twice gives variance 2, whereas two independent copies give 1.

The nondegenerate thermal toy fL=3/4, fR=1/4, t=1/2 has I=q/4 and S=q²/2 for
unit duration. For q>0, both observables are positive, and the prior estimator
S/[2I(1−t)] returns 2q. The new validation bridge uses q=1/6, outside the unchanged
stored one-third interval, yet obtains apparent charge 1/3 inside it. This is a
synthetic counterexample to unqualified estimator use. It is not a historical
apparatus fit, evidence for e/6 carriers, or an accusation that the experiment
omitted thermal calibration.

## Sources and physical scope

[Levitov, Lee and Lesovik (1996)](https://arxiv.org/html/cond-mat/9607137),
DOI 10.1063/1.531672, section VI Eq. (49), supplies the microscopic counting
factors motivating this finite realization. The authors neglect switching
effects for their periodic-time product; their Eq. (51) subsequently passes to
an energy integral in a large-time regime. The local full TeX was read at lines
668–700; its SHA256 and identifier-resolution evidence are recorded in
`source-audit.json` and `levitov-lookup.json`. Semantic Scholar returned HTTP 429;
arXiv and OpenAlex resolved the identifier. The full text is retained locally,
excluded from the submitted artifact.

The theorem treats occupation probabilities as inputs. It does not derive
Fermi distributions, scattering amplitudes, energy-mode density, time-process
independence, a continuum integral, coth interpolation, zero-point fluctuations,
or stationary spectral density. Fractional carrier charge is an input. There
is no unrestricted interacting-FQHE claim or new audit of old numerical
uncertainties, temperature, gain, backgrounds or transmission calibration.

## Preservation and evidence

Only two new Lean files and this META directory are owned. The predecessor's
PartitionNoise.lean and FQHEFractionalChargeTest.lean remain bytewise unchanged,
including every old value, signature and provenance admission. PhysProof.lean,
toolchain and package pins are also unchanged. Reproduce the preservation
check with `python3 META/thermal-partition-noise-2026-10-17/check-preservation.py`.

The final combined target build passed 8273 jobs, with strict pure-kernel guards
on the moment, product, control and bridge declarations. Earlier failed logs
are retained; failures were proof elaboration/simplification and one leading
module-comment/import ordering error. The first core-only success was build03;
build05 is the final two-target success. Private .lake was reflink-copied under
the stable dependency worktree's build lock. Cached replay traces can contain
the original cache paths; the new modules were compiled in this worker's tree.

Scholarly-tool self-tests passed all 6 suites; reference-tool tests passed 20/20.
The offline untitled-source audit has 56 preexisting suspects and zero owned-path
suspects. Conditional-form, axiom-discharge and vacuous-exfalso checks found zero
owned-source findings. These scanners supplement the strict dependency guards.

The root agent independently reviewed the frozen sources and returned PASS
with no changes requested. See `independent-review.json` for exact hashes and
scope. The full-root plus both new targets wrapper build passed 9082 jobs, with
all lint checks passing. The source hashes were verified before and after this
build. This is local incremental compilation and kernel-guard evidence.
No clean replay, hosted CI, integration or publication is claimed.

## Reflection

Equal forward and backward averages can hide substantial fluctuations. More
surprisingly, independence alone does not justify the directed partition charge
estimator: independent thermal occupations can double its answer. The useful
next operational bridge must identify occupation/temperature and the measured
noise convention, not merely verify that a fitted number lies in an interval.

A plain-language picture is two independently occupied platforms exchanging
travelers through one gate. Opposing flows can cancel in the average while
their day-to-day count varies. This picture explains the finite probability
model only; it does not reconstruct quantum scattering or a calibrated detector.

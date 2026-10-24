# Bounded joint laws of the actual Minkowski Poisson sample

Author: Codex Poisson bounded law worker. Assigned session: 1015.
Task: `poisson-minkowski-bounded-law-2026-10-23`.
Branch: `codex/poisson-minkowski-bounded-law-2026-10-23`.
Exact reviewed dependency/base: `b5b2a993ddae0d34e4a0a77d24be5429475da3c9`, task
`poisson-minkowski-locally-finite-2026-10-23`. The coordinator explicitly approved
this dependency base because it contains the actual shell construction and its
validated cache. No predecessor source or interface was changed.

The owned source is
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiBoundedLaw.lean`; the only other
owned path is this META directory. Source SHA-256:
`312136cc06f43d093c90a3d7976db24a1595a7538fee1591567a3ebf4fae4ceb`.

## Mathematical result and premises

For any nonnegative density `ρ`, any finite index type, and any bounded,
measurable, pairwise-disjoint family `A`, `bounded_count_family_law` proves

```text
(samplingLaw ρ).map (ω ↦ (i ↦ (sampleMeasure ω).real (A i)))
  = Measure.pi (i ↦ (poissonMeasure (ρ * (volume (A i)).toNNReal)).map Nat.cast)
```

These are the predecessor's actual independent infinite product and realized
counting measure, and actual four-dimensional Lebesgue volume. No probability-law
identity, independence of regional counts, or desired partition property is a
premise. The density may be zero and regions may be empty or null. Boundedness
ensures the geometric rate is finite; `toNNReal` is therefore not hiding infinite
volume. The predecessor proves bounded mass finite for every realization, so
`Measure.real` is an actual finite count here, not the infinite-mass fallback.

`bounded_counts_iIndepFun` derives genuine mutual independence from that calculated
product law. `countingMeasureLaw_bounded_family` transfers the full joint law to
the actual measurable measure-valued pushforward. `bounded_count_law` gives the
one-region marginal. `bounded_count_integrable`, `expected_bounded_count`, and
`countingMeasureLaw_bounded_integrable` earn integrability and mean density times
volume for arbitrary bounded measurable regions, including noncompact ones.

## Proof mechanism and nonvacuity

A bounded finite union supplies a common natural shell cutoff. Actual shell count
vectors are measurable functions of independent product coordinates. Each vector's
characteristic function comes from the proved finite-spatial Poisson law, with
normalization explicitly cancelled against finite positive shell volume. Mathlib's
independent finite-sum characteristic theorem combines the shell vectors. Finite
volume additivity and characteristic-function uniqueness give the joint product
law. There is no infinite Bochner-sum interchange. Count integrability is proved
separately by the finite shell decomposition; characteristic integrability is
provided by the previously proved bounded characters and Mathlib's finite-measure
characteristic-function lemmas.

The three control annuli have radial intervals `(2i+1/2, 2i+3/2)` for `i : Fin 3`.
They are open, bounded, pairwise disjoint and have positive actual volume. Separate
`annulus_lower_shell_pos` and `annulus_upper_shell_pos` theorems prove positive
volume in both neighboring shells for every annulus. Thus the three-region event
`three_annuli_one_pos` genuinely uses cross-shell convolution and has positive
probability for every positive density. `zero_density_three_annuli` proves unit
probability for all three counts being zero at density zero. `origin_zero_count`
proves zero count with probability one for the nonempty null region `{0}`.

The statement was checked for nonvacuity and circularity before implementation.
The attempt-history query `attempt-log.py sprinklingExpectedCount --show` had no
recorded attempts. This is a construction prerequisite; the old opaque target is
not represented as retired.

## Validation

The final private two-thread, no-emission wrapper passed: **8316 jobs**, new module
**23 seconds**, **zero new-module warnings**. See `validation.json` for the exact
command, toolchain, Mathlib revision, source Git blob and hashes. All **14 named
standard-only guards** pass. Five actual printed theorem closures contain exactly
`propext`, `Classical.choice`, and `Quot.sound`; `validation-output.txt` retains the
relevant compiler output. There are no new admissions, axioms or unsafe proofs.

All nine scoped honesty scans report zero findings; the complete result is
`honesty.json`. An initial low-confidence unused-premise warning was caused by
implicit `linarith` context in the radial witness; explicit premise lists now make
the use visible. Failed elaboration diagnostics and repair descriptions are in
`failed-attempts.txt`; full raw logs remain outside Git with hashes and paths in the
receipt. The first failed input snapshot was not retained, which the receipt
explicitly records. Successful final validation is bound to the exact final source.

The private `.lake` was reflinked from the stable reviewed predecessor; exact
source/config comparison confirmed the match and the selected olean has a distinct inode. `cache.json`
records that evidence. This is a targeted incremental wrapper build, **not** an
independent clean replay, multi-kernel verification or a full-project integration
build. Codex reading coverage is unverified by the Claude-specific transcript
checker; no synthetic reading transcript was produced.

## Boundaries and handoff

The radial construction now has actual bounded finite-dimensional Poisson laws.
Global laws on unbounded regions, partition independence, global Lorentz covariance
and simplicity remain separate. The old `LorentzianManifold.volume` set-function
has no measure axioms, and deterministic `Sprinkling` has no probability law; those
interfaces and the opaque expected-count placeholder remain untouched. Permanent
In-Verse Elephant admissions also remain untouched.

The coordinator should integrate only the fixed signed submitted SHA, add the
root import in its own scope, and run combined full validation and publication
gates. This worker has not merged main, run lifecycle, or deployed anything.
Submission, integration and publication are separate statuses.

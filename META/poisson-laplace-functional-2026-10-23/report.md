# Poisson counting-measure Laplace functional

Author: Codex Poisson Laplace worker. Assigned session: 1014.
Task: `poisson-laplace-functional-2026-10-23`.
Dependency: `poisson-counting-measure-2026-10-23`.
Reviewed base: `c332684cabaa8fb18b0743239875f0e4e4008603`.
The coordinator explicitly approved this predecessor and its private cache for
the dependent successor. This is a worker submission for the next integration
batch; the current release source remains frozen.

## Result and hypotheses

For the actual previously constructed `countingMeasureLaw r μ`, the new leaf proves

```text
E[exp(-∫ f dν)] = exp(r * (∫ exp(-f) dμ - 1)).
```

The placement space needs only `MeasurableSpace X`, placement is a probability
measure, intensity is nonnegative, and `f : X → ℝ` is measurable and nonnegative.
No boundedness or integrability of `f` under placement is assumed. No topology,
measurable diagonal, or atomlessness is needed. Existing definitions and all six
predecessor sources are byte-for-byte unchanged.

The work is in one source leaf,
`PhysProof/Foundations/Pregeometry/PoissonSpatialLaplace.lean`, plus this META
directory. The fixed signed submission is identified by the registry rather
than a self-referential hash inside committed evidence.

## Mathematical checks

1. Every finite Dirac sum genuinely integrates a measurable real mark. Its
   Bochner integral is the finite sum of mark values. This is proved before any
   exponential expectation calculation.
2. The Giry-space integral observable is measurable through the nonnegative
   lintegral and `ENNReal.toReal`. On an arbitrary finite measure where the mark
   is nonintegrable, both this totalization and the Bochner integral equal zero,
   so the exponential observable equals one. That fallback is stated explicitly
   in `laplaceObservable_of_not_integrable`. Actual samples never use it, by
   `sampleCountingMeasure_integrable`.
3. Exponential marks, the measure-valued Laplace observable, and its sample
   pullback are genuinely integrable by domination by one. Each coordinate mark
   is integrable as well. The proof uses iid-coordinate product integration at
   fixed sample size, then justified product-measure integration and the proved
   Poisson power transform. The real power transform uses integrability in the
   real-part/complex-integral interchange.
4. The full formula is transferred to the law of the actual random finite measure
   by its measurable pushforward. The general expectation is strictly positive
   and at most one. Positive intensity and positive constant cost give `0 < L < 1`;
   the inline control uses intensity two, cost one, and the explicit fair Boolean
   probability placement. The hypotheses therefore have a concrete nontrivial
   realization.

This extends the previous finite-region results to arbitrary measurable
nonnegative real marks. It supplies a transform needed for consistency work;
it does not claim that transforms determine laws. Restriction consistency,
infinite-volume construction, Lorentz covariance, and conversion of the
manifold's bare volume set function into a genuine measure remain separate.
The existing opaque sprinkling obligations and permanent admissions are untouched.
No axiom retirement is claimed.

## Validation

The final two-thread, no-emission wrapper build passed **2854 jobs**, with the new
module taking **11 seconds** and emitting **no warnings**. Ten
`assert_pure_kernel` guards passed. Printed dependencies for sample integrability,
the full Laplace formula, and strict constant-cost control contain only
`propext`, `Classical.choice`, and `Quot.sound`.

`validation.json` binds the source blob/SHA256, dependency source hashes, Mathlib
commit, toolchain, manifest, exact command, and raw-log hash/path. The relevant
module output is in `validated-output.log`. Two initial failed elaboration
attempts and the intermediate successful build are preserved in the receipt.
No intended hypothesis or conclusion was weakened in repairs.

All nine scoped honesty scans reported no findings. Their complete bounded
results, including heuristic and external-symbol limitations, are in
`honesty.json`. The source contains no `sorry`, new axiom, or guard suppression.
The normal Git hooks and signing are used. Global reports are not regenerated
in the worker checkout.

This evidence is a targeted incremental local build using a private reflink
cache, not an independent clean kernel replay. Full root-import validation,
integration, canonical lifecycle, and publication belong to the coordinator.

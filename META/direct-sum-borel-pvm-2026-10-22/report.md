# Direct sums of Borel joint spectral measures

Constructed `BorelPVM4 (lp H 2)` from an arbitrary family of sector Borel
spectral measures. The resulting projection acts coordinatewise on every
square-summable state. Strong countable additivity follows from dominated
convergence of squared coordinate errors, with the actual state providing
the summable bound; no finite-support restriction is imposed.

The construction preserves measurable spectral exclusions and gives the exact
coordinate marginal action. Its scalar marginal measure is the infinite sum
of sector scalar measures. Single-sector states are preserved by the expected
sector projection, and nonzero sector projections remain nonzero in the sum.

This is a new proved construction lemma, not yet retirement of a ScalarField
axiom. Identifying each concrete field-sector spectral measure and tying its
marginal calculus to the physical unitary group remain separate work.

Validation: targeted wrapper build07 passed 2,929 jobs with all 893 input
hashes and genuine mtimes unchanged across the build. Nine strict kernel
guards passed. The four scoped honesty scanners found no conditional-form,
axiom-discharge, vacuous-exfalso or unused-hypothesis findings. See
`validation.json`, `build07-inputs-before.json`, `build07.log`, and the
`*-build07.json` scan files. These are local incremental checks, not a full
integration build, independent kernel replay, or hosted CI.

Independent whole-file mathematical review by the foundations worker passed
for source SHA-256
`c85072b9ae56696f7389c151eb0e0b8eaca493f193118ad9060584c33faa1938`.
It checked the full `lp` domain, the summable `4 * ‖x i‖²` domination,
finite spectral partial-sum contraction, the scalar-measure sum, and the
single-sector controls. This was a source review, not another compiler run.

No existing production statement was modified. The worker has no assigned
lifecycle session; builds use `LAKE_NO_EMIT=1`. Gemini's experimental work,
canonical reports and public dashboard were not edited by this lane.

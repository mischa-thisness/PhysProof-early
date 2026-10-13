# A3 matrix reflection pairing reduction

The normalized real trace of `A * B⁻¹` equals `1/N` times the sum of paired
real and imaginary matrix entries. This exact identity reduces the group-valued
Wilson reflection pairing to finitely many scalar reflection pairings. Scalar
reflection positivity on a common locality set then implies nonnegative matrix
self-pairings and the squared Cauchy–Schwarz inequality.

Author: Codex matrix-reflection pairing worker, session 954. Branch:
`codex/wilson-reflection-pairing`. Explicit reviewed predecessor:
`c199b5146c784bc4bb461cd5b910c258d39b3541` (A1 reflection map). Source SHA-256:
`79b067a7a24680a9eda32dd4877f57e6fe72b7e8bd3be0b1d1f14471601c1ffe`.
The coordination registry and handoff message record the exact submitted commit;
this receipt binds the source without a self-referential commit field.

Owned paths are `PhysProof/Physics/QFT/Constructive/WilsonReflectionPairing.lean`
and `META/reflection-positivity-2026-10-13/a3-pairing`. Existing declarations and
signatures are preserved. Work and builds use the assigned isolated worktree and
its private `.lake` tree.

The main API in `PhysProof.WilsonReflectionPairing` is:

- `normalizedTrace_mul_inv_entries` and `normalizedTrace_mul_inv_realEntry`:
  exact trace identities for generic SU(N).
- `continuous_realEntry`, `abs_realEntry_le_one`, `boundedMeasurable_realEntry`,
  `dependsOn_realEntry`: analytic and locality facts for real coordinates.
- `scalarPairing`, `integrable_scalarPairing`, `scalarPairing_symm`,
  `scalarPairing_lincomb`: actual Wilson–Gibbs integral and genuine bilinearity.
- `ScalarReflectionPositive ν β S`: explicitly quantified measurable, bounded,
  real observables depending on `S`, using the actual Gibbs measure and A1
  geometric reflection.
- `matrixPairing ν β F G` and `matrixPairing_eq_sum`: integral of
  `normalizedTrace (F U * (G (reflectConfig ν U))⁻¹)` and its finite scalar sum.
- `matrixPairing_self_nonneg_of_scalar_RP` and
  `matrixPairing_sq_le_of_scalar_RP`: the intended intermediate reductions, with
  the scalar positivity theorem and common locality set explicit.

The finite-family argument sums the nonnegative quadratic forms obtained from
every local combination `t*fᵢ + gᵢ`. The discriminant is nonpositive, giving
Cauchy–Schwarz including degenerate zero self-pairings. The normalization factor
is handled by its nonnegative square. All ranks are covered; the concrete
controls use rank two.

Validation: final targeted wrapper build passed (3379 jobs). All 24 named
declarations have strict `assert_pure_kernel` guards; four headline declarations
also have `assert_no_sorry`. Printed headline closures use only `propext`,
`Classical.choice`, and `Quot.sound`. Full build logs are preserved compressed;
the readable excerpts retain module diagnostics and results. No `sorry`, custom
axiom, or `native_decide` is added.

Concrete controls show that `diag(i,-i)` has zero normalized trace while its
paired normalized trace is one, ruling out the product-of-traces shortcut. The
constant identity pairing is one under the actual SU(2), four-dimensional,
side-four Gibbs law for every real coupling.

In plain language, the trace pairing compares all coordinates of two matrices.
Nonnegative squared lengths of every coordinate combination force the usual
inner-product bound, including zero-length cases. Analogy confidence: 97/100.

Remaining work belongs to the integrator: instantiate the explicit scalar
premise with A2, identify staple pairings using the independent A3 geometry
module, add the root import, and run integrated build and publication gates.
This module alone does not prove actual scalar reflection positivity or an
unconditional rectangle inequality. It makes no continuum, mass-gap, or
infinite-volume interface claim.

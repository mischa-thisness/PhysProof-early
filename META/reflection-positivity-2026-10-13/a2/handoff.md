# A2: actual Wilson reflection positivity

Source: `PhysProof/Physics/QFT/Constructive/WilsonReflectionPositivity.lean`.

This additive module proves scalar reflection positivity for the full Wilson Gibbs law on the four-dimensional side-four torus, with generic SU(N) and every real coupling. The observable is any bounded measurable real function that depends only on the closed positive-half links. There is no reflection-positivity hypothesis, new axiom or sorry. Existing declarations and signatures are unchanged.

The proof constructs a link-index equivalence, then a measurable configuration equivalence from the full link family to boundary data and two identically distributed half-configurations. Inverting reflected normal links uses the A1 normalized-Haar inversion theorem. The full action is split into boundary, positive and reflected-positive contributions using exact plaquette support. The supplied analytic kernel turns the weighted reflected pairing into an integral of squares; the partition function is strictly positive.

The nonconstant control is the normalized trace of a single positive normal link. It takes +1 on the identity and -1 on an explicit SU(2) center flip; the actual reflection-positivity theorem applies to it at every real coupling. A separate theorem establishes integrability of the actual-law reflected product for every bounded measurable observable.

Validation: targeted wrapper build PASS (3383 jobs), no module warnings, every named declaration guarded by `assert_pure_kernel`; printed headline closures contain only propext, Classical.choice and Quot.sound. See validation.json and the frozen source hash. The local elaborator needs a scoped maxRecDepth of 10000 for the explicit measurable equivalence; this changes no mathematics or kernel trust.

Dependencies: the coordinator-supplied merge base 8050d32ac509964e0cd944c03601b8082705c476 combines reviewed A1 c199b5146c784bc4bb461cd5b910c258d39b3541 and kernel 2dceab01e56f172fee579839e37df21d5371ca92. Root import, full integration build, main and publication remain integrator work. No strict rectangle positivity is claimed here.

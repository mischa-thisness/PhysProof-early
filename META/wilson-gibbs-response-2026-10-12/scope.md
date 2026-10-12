# Actual finite Wilson Gibbs response

Assigned by the loop integrator under the standing construction charter. Author:
Codex Wilson Gibbs response proof worker; investigation
`wilson-gibbs-response-2026-10-12`; current assigned session 944.

Owned paths are the new `PhysProof/Physics/QFT/Constructive/WilsonGibbsResponse.lean`
and this metadata directory. Existing source definitions, theorem signatures,
root imports, road records, and the M1 interface are preserved.

The fresh managed worktree and branch `codex/wilson-gibbs-response` use the exact
reviewed predecessor `16759614285ae07d57cebde17e5ee43b9292b48b`, explicitly authorized
by the integrator. The observed fetched origin/main was
`22549f07ded01abd4e0f393649f27897a908adbb`; the predecessor supplies the reviewed
actual nondegeneracy result needed for the strict response control. Its unchanged
WilsonTorusNondegenerate source SHA256 is
`1dd7b0f360d3affbd9ddd7d1edc130c1d3c9a98a4e0938bdf2593cb963393fa0`.

The main proposed conclusion is a HasDerivAt theorem for the expectation of a
fixed bounded measurable real observable under the constructed Wilson law, with
derivative minus its covariance with the actual action, at every real coupling.
Its proof must establish dominated parameter differentiation, actual normalizer
positivity and the integrability conditions of the covariance identity. The
continuous corollary uses compactness. Constant observables and the empty action
have zero response. A genuine full-action SU(2), dimension-four, side-four
control uses a one-link center flip to prove action nonconstancy and hence a
strictly negative energy response, including zero and negative coupling.

The one-link flip is not a site gauge transformation. No singleton is claimed to
have positive Haar mass. No arbitrary cross-covariance sign, volume-uniform
susceptibility, thermodynamic limit, continuum result, or M1 road closure is
claimed. The observable does not depend on the coupling.

Source preparation is initially uncompiled, with no cache operation or compiler
until the integrator releases the heavy-job slot. Future builds must use the
wrapper with explicit session 944, SESSION_ID unset and LAKE_NO_EMIT=1; retain
each exact source snapshot, full log, command environment and exit code.

Read-only design assistance from `/root/next_unit_scout` supplied the short
full-action nonconstancy proof using the origin plaquette contribution and
Finset.single_le_sum. Authorship and compilation remain with this worker.

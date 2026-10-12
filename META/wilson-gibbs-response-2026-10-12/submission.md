# Submission: response of the actual finite Wilson probability law

The normalized Wilson expectation now has a proved coupling derivative:
for each fixed bounded measurable real observable F, its derivative at every
real beta is minus its covariance with the actual Wilson action under the same
constructed Wilson law. The partition function and numerator are differentiated
against fixed product Haar before taking their quotient. The denominator is
strictly positive by the existing construction, and the covariance expansion's
integrability hypotheses are derived from bounds, not assumed conclusions.

The generic proof bounds a continuous compact-space action by MS using
`exists_abs_le`. On the unit ball around beta its derivative integrand is bounded
by the integrable constant `exp((abs beta + 1) * MS) * (MF * MS)`. The
implementation does not use `2 * P.card` as this generic bound.

The continuous-observable corollary obtains its observable bound by compactness.
The action's own mean has derivative minus its variance. A genuine SU(2)
dimension-four, side-four example proves this derivative strictly negative at
every real beta, including zero and negative beta: the full action is zero at
the identity and at least two after flipping one origin link. The positive
variance theorem supplies the measure-level conclusion. This independent link
flip is not a site gauge transformation, and no positive singleton mass is used.

Constants and empty actions give zero derivatives. The unrestricted empty-action
identity is an equality of defined integrals for arbitrary F; it does not itself
claim integrability of an arbitrary function. The main bounded-observable
response has genuine integrability. Zero coupling specializes to Haar covariance
and does not imply zero response in general.

## Exact source and ownership

- Author: Codex Wilson Gibbs response proof worker.
- Investigation: `wilson-gibbs-response-2026-10-12`.
- Branch: `codex/wilson-gibbs-response`.
- Reviewed predecessor: `16759614285ae07d57cebde17e5ee43b9292b48b`, explicitly
  authorized while canonical M2 publication was pending; see scope.md.
- Owned source: `PhysProof/Physics/QFT/Constructive/WilsonGibbsResponse.lean`.
- Source SHA256: `328233af953d22544d6ce793736c4907615a51778f33b833801364d857d12fbe`.
- Owned evidence: `META/wilson-gibbs-response-2026-10-12/`.
- Claim, source preparation and both builds were assigned session 944. Any
  later submission assignment is recorded separately rather than relabeling
  completed attempts. The registry submission binds the eventual fixed commit.

## Validation

Both attempts used `bash scripts/lake-build.sh
PhysProof.Physics.QFT.Constructive.WilsonGibbsResponse`, explicit
`PHYSPROOF_SESSION_ID=944`, `SESSION_ID` unset, and `LAKE_NO_EMIT=1`.
Private writable cache was reflinked from the stable reviewed M2 integration
worktree after the integrator explicitly granted the heavy-job slot.

Attempt 01 failed on elaborator recursion depth in the concrete four-dimensional
plaquette-membership proof, with two tactic-style warnings. Its complete log and
source are preserved. The analytic and covariance proof already passed then.
Attempt 02 makes the actual tuple argument explicit, applies a local recursion
limit only to that concrete control, and fixes the warnings; no statement changes.

Attempt 02 passed 3,366 jobs and actually compiled the new module in 19 seconds,
with no module warnings or errors. All 5 no-sorry and 17 pure-kernel guards
passed, and all 4 printed closures contain only propext, Classical.choice, and
Quot.sound. Exact snapshots, command environments, exit records, and complete
compressed logs are bound by validation.json. build-summary.log is only a
labeled excerpt. Original uncompressed logs and console outputs remain in
private Git worktree administrative storage as well.

Independent source review before compilation: `/root/next_unit_scout` and the
integrator found no mathematical or scope blocker. Final source, complete build evidence and submission prose were independently
reviewed PASS by `/root/joint_measure` at the final source hash. The detailed
verdict is recorded in validation.json.

## Integration and limits

The integrator should import the new module in PhysProof.lean, run the full
wrapper and required integration checks, and record publication separately.
No root import, road, public count, paper, existing definition or theorem
signature was changed by this worker. This is a finite-volume response theorem,
not a uniform susceptibility estimate, thermodynamic-limit theorem, sign claim
for arbitrary cross covariance, or repair of the M1 Wilson-loop interface.

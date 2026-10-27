# Finite Wilson gauge averaging

The new leaf constructs the actual compact-Haar projection of continuous real
observables on the existing finite-torus Wilson configuration space. The
projection is continuous, linear, invariant under site gauges and idempotent.
It preserves expectation under the normalized Wilson Gibbs measure at every
real coupling. No original declaration or axiom was changed.

For site gauges `g : Site d L → SU(N)` and link configurations `U`, the
projection is `P F U = ∫ g, F (siteGauge g U) dHaar(g)`. This averages the
actual gauge orbit: it does not independently randomize links. Composition
of site gauges uses right translation of the integration variable; right
invariance of each normalized SU(N) Haar measure gives the product law's
right invariance. Compactness and joint continuity earn both each orbit's
integrability and integrability on Wilson configurations times site gauges.
Fubini then exchanges those genuine integrals, and the already proved
invariance of the actual Wilson law gives `E[P F] = E[F]`.

The resulting selection rule is `P F = 0 → E[F] = 0`. Every continuous
fluctuation `F − P F` has zero projection and zero expectation. This is a
sufficient sector condition, not a characterization of all mean-zero
observables. The invariant range is characterized exactly by `P F = F`.
Some algebraic identities hold even for the totalized integral on arbitrary
functions; continuity and explicit integrability are required and proved at
the substantive expectation endpoints and instantiated controls.

The controls distinguish the sectors in the same actual four-dimensional
SU(2) side-four model. A distinct-endpoint path with backtracking has zero
projection and zero mean but strictly positive variance at every real
coupling. The observable one plus that path trace remains gauge dependent,
has projection one, and has mean one. General closed walks survive averaging.
A nonconstant invariant plaquette survives with positive variance, showing
that the projection's image is larger than the constants. The empty path
has projected value one.

This directly corrects the overly broad informal sentence in the original
`Physics/GUT/SymmetryBreaking.lean` docstring claiming that every gauge-
noninvariant observable has zero expectation. Noninvariance alone is
insufficient; the affine control is an explicit counterexample. The opaque
`ElitzurTheoremHolds` predicate has no exposed mathematical body, so this is
not a formal refutation of that predicate or retirement of its placeholder.
Any content-bearing replacement requires a separately reviewed specification.
There is no continuum, thermodynamic-limit, spontaneous-symmetry-breaking,
matter-field, or FMS claim in this finite pure-gauge construction.

The final targeted wrapper run passed 3374 jobs, including this leaf in 2.6
seconds (3.532 seconds total). Every one of the 26 named declarations has a
strict `assert_pure_kernel` guard. Ten printed closures contain only
`propext`, `Classical.choice`, and `Quot.sound`. All nine scoped honesty scans
report zero findings. The final raw log has 78 inherited warnings from 13
existing modules, no own warnings, and no admission or compiler PANIC
diagnostics. This describes the observed targeted log and named closures,
not every declaration in the imported environment.

All six attempted source/raw/receipt sets are retained by deterministic gzip.
Attempt01 was interrupted during the previous turn: the original source and
complete available raw log are preserved, with exit status unknown and no
terminal result invented. Attempts02/03 failed elaboration; explicit
function-domain proofs resolved continuity inference without raising proof
budgets. Attempt04 passed the core. Attempt05 exposed two ordinary affine
control elaboration errors; attempt06 passed the complete source. No source
changed during any completed run. The wrapper and toolchain were unchanged.

The exact base is `71075c2de64a2f19572daa6a0bfb891a76cd7e59`, fetched main at
initial setup. The original isolated worktree and claim were resumed and
renewed after the interruption. The 2660 prior tracked Lean/configuration
files are checked against both their recorded hashes and exact base Git blobs.
All ten package revisions match the manifest and their tracked trees are
clean. Private build artifacts were seeded by an independently writable
reflink copy from the fixed Page–Wootters worker; all baseline source/config
bytes matched that donor, with distinct inode samples checked. This is an
incremental targeted validation, not a clean rebuild or independent kernel
replay. CPU affinity 18–19 is inherited by the wrapper; the thread environment
variable alone is not claimed to cap the compiler. Session is unassigned,
`PHYSPROOF_SESSION_ID` unset, and `LAKE_NO_EMIT=1` throughout.

In plain language, gauge averaging removes the part of a reading that changes
with a local gauge choice while keeping its invariant component. A reading
can change with that choice and still have a constant offset; that offset
survives averaging. Analogy fidelity: 95/100. It describes this finite compact
probability model, not a limiting quantum field theory.

Source and this report are frozen for independent source/API/evidence review.
Submission, canonical integration, full-build validation, independent replay
and publication remain distinct subsequent stages owned by the integrator.

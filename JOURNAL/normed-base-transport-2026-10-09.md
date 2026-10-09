# Unitary transport over real normed bases — 2026-10-09

`NormedBaseTransport.lean` removes the planar-base restriction from the
coordinate ODE construction. An open-domain connection is now a smooth
continuous-linear one-form over any real normed space. Its anti-Hermitian
values yield existence from every unitary initial value, uniqueness on the
whole compact interval, and the actual derivative of the total coordinate
curve. Compactness supplies the coefficient bound used by the linear solver.

The old planar interface embeds definitionally into this construction. The
four-dimensional quaternion example activates every base direction: all four
path coordinates move, every coefficient is nonzero, and two coefficients
do not commute. This checks that the generalized base is used rather than
being extra zero coordinates around the earlier planar example.

Source commit `d425d32ec69e029afff08ad5145a5390f23b1294` passes the targeted
8,276-job build, all eleven pure-kernel guards, the full cached 8,945-job
isolated build and a fresh one-module kernel replay. Six linters find zero
errors in 18,144 declarations plus 20,064 generated declarations. The
[source-bound receipt](../META/normed-base-transport-2026-10-09/validation.json)
retains source and compiled-input hashes and all three compressed logs.

This establishes coordinate transport over a real normed base. The connection
to the actual product manifold with the quaternion sphere still needs to be
generalized from the plane. Arbitrary manifold atlases and the separately
reviewed legacy migration remain open. No legacy admission is closed, and
no axiom or sorry is introduced. Main integration and whole-project replay
are not claimed at this checkpoint.

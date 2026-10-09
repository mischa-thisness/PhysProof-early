# The atlas-assembled lift has an actual manifold derivative — 2026-10-09

For the concrete quaternion product bundle, `QuaternionAtlasLift.lean` proves
that the existing chart-assembled lift is a manifold horizontal curve on every
nondegenerate compact interval. The theorem covers seams and both endpoints.
It applies to every atlas made from a family of smooth frames of a global
smooth planar connection, every available itinerary, and every initial fibre
point. It does not assert a manifold structure for arbitrary atlas fibre families.

The proof uses two independently constructed solutions. The genuine manifold
solution from `QuaternionSphereCurve.exists_horizontal` satisfies the ambient
ODE because the connection's kernel determines its actual velocity. Smooth
frame covariance then proves the chartwise ODE in every contained window.
The existing atlas uniqueness theorem identifies this curve with `gluedLift`.
Equality on the time interval transfers derivatives to the assembled curve's
total representative, which is the identity outside the interval. Exterior
smoothness is neither assumed nor concluded.

The concrete example uses the two half-plane charts of the parabola with the
rotating upper frame and cut at one half. Earlier controls prove neither chart
contains the entire path. Thus the instance actually crosses a chart seam;
it is not an example with a decorative second chart.

Source commit `4ea502fd923e8aed909f254ccbd66532b5f434dc` passed a full cached
worktree build of 8,943 jobs, all six linters, and zero errors in 18,085
declarations plus 20,015 generated. The target run passed 8,287 jobs, all three
pure-kernel guards and the two-chart example. Fresh one-module replay exited
zero. The [receipt](../META/quaternion-sphere-bridge-2026-10-09/atlas/validation.json)
binds source and compiled inputs and retains compressed logs.

This advances the assembled-curve gap named in the earlier sphere and moving
frame checkpoints. Main integration is pending at this checkpoint, and the
original horizontal-lift admissions remain open. Arbitrary principal bundles,
the separately reviewed legacy migration, full dependency replay and a fresh
public bootstrap are outside this result.

# Actual quaternion manifold lifts — 2026-10-09

The concrete product bundle now has existence and uniqueness stated with the
actual manifold derivative: its tangent is in the kernel of the smooth total
connection form. `QuaternionSphereCurve.lean` constructs this lift from every
initial sphere point on every nondegenerate compact interval. The separate
legacy horizontal-lift admissions remain open.

The missing step was not an ambient tangent constraint. A curve into the sphere
must be differentiable in its stereographic charts, and its actual differential
must agree with the ambient ODE. The new within-set lemma proves that step using
the chart at the current point, whose pole is the antipode. Its denominator is
nonzero there. The manifold chain rule then identifies the inclusion of the
actual velocity with the ambient velocity. The product inclusion identifies
both the base and fibre components at once.

The sphere representative equals the ODE solution on the closed interval and
is the identity outside. No exterior continuity or smoothness is assumed: all
endpoint derivatives are within the interval. `IsHorizontal` requires genuine
manifold differentiability and the vanishing connection form; its `ode` theorem
recovers the velocity equation from those geometric conditions. Gronwall
uniqueness therefore applies to any curve satisfying this definition, not just
to curves already supplied with the desired velocity.

Statement verification found a real boundary condition. On a singleton,
`HasDerivWithinAt` accepts every velocity. The proved regression
`singleton_velocity_not_identified` assigns quaternion `I` as a within-derivative
of the constant identity curve at `[0,0]`, while the selected derivative is zero.
Thus the identification uses `a < b`. The older zero-length transport theorem
remains valid and unchanged. A parabola example inhabits the new nondegenerate
existence theorem for the concrete linear connection and every sphere start.

Source commit `4890cda20de5426e9d88c18e2c607581ee9be894` passed the cached full
worktree build: 8,942 jobs, all six linters, zero errors in 18,080 declarations
plus 20,011 generated. The final target run passed 8,281 jobs and nine kernel
guards. Fresh scoped replay of the new module exited zero. The
[source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/curve/validation.json)
contains source and compiled-input hashes and compressed logs.

At this checkpoint main integration is pending. This is a concrete quaternion
product bundle result; identifying the existing atlas-assembled lift with this
manifold curve remains to be proved. Arbitrary principal bundles, the reviewed
legacy migration, full dependency replay and a fresh public bootstrap are not
established by this receipt.

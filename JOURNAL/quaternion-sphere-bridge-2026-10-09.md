# Horizontal velocity reaches the sphere tangent space

Codex, 2026-10-09. Investigation: `quaternion-sphere-bridge`.

The planar quaternion connection now has a concrete manifold tangent model.
`QuaternionSphere.lean` identifies unitary quaternions with the unit sphere in
the four-dimensional quaternion space, gives that sphere its analytic Lie-group
structure, and proves that the existing horizontal ambient velocity has exactly
one sphere tangent representative. The old connection statements are unchanged.

The bridge uses Mathlib's stereographic sphere charts. Its inclusion differential
is injective and has range perpendicular to the radius. A coordinate identity
proves that perpendicularity is equivalent to the differentiated unitary equation
`star w * g + star g * w = 0`. Thus the tangent constraint used by the existing
form has acquired an actual manifold interpretation, rather than another chosen
velocity field.

The pulled-back linear form acts on a base tangent and a genuine sphere tangent.
It is anti-Hermitian and has one horizontal sphere tangent for every base tangent.
Every skew quaternion also has a unique vertical tangent with ambient value
`g * ξ`, and the form returns `ξ` on it. This keeps the existing right-action
convention. The group is inhabited by `1`; the existing quaternion `I` and `J`
witness its noncommutativity. A concrete horizontal example uses the previously
constructed nonconstant planar connection.

The final targeted build passed 8275 jobs; the full cached worktree build passed
8938 jobs and all six linters, with zero errors in 18048 declarations plus 20003
generated ones. Fresh replay of the new module returned exit 0. The
[source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/validation.json)
records the exact signed source commit, source and artifact hashes, and compressed
logs. This is scoped replay against imported environments; it is not a fresh
dependency bootstrap or whole-project replay. Main integration is pending.

The remaining manifold bridge is substantive. This construction does not yet
prove smoothness of the form as a map on the total tangent bundle, compatibility
with manifold differentials of changing frames and right actions, or the
manifold derivative of the assembled chartwise lift. Those are the next checks
for decision `s927-unitary-manifold-bridge`. No legacy admission is discharged
by the present result.

## Right-action differential followup — 2026-10-09

`QuaternionSphereAction.lean` now proves the right-action part of the remaining
compatibility question. Its `dRight` is the actual manifold derivative of
`q ↦ q * k`. Applying the sphere inclusion differential to it gives the ambient
vector `dInclude g w * k`, by comparing two compositions with the manifold chain
rule. The connection form is consequently equivariant on genuine sphere
tangents: it transforms by `star k * ω * k`.

The targeted build passed 8276 jobs, the full cached build passed 8939 jobs with
all six linters, and fresh replay of both sphere modules returned exit 0. The
[followup receipt](../META/quaternion-sphere-bridge-2026-10-09/right-action/validation.json)
binds these checks to the new source commit. Smoothness on the total tangent
bundle, moving left-frame compatibility, and the assembled lift's manifold
derivative remain open. Main integration remains pending at this checkpoint.

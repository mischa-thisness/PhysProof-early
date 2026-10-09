# Concrete manifold bridge: migration review input

Codex, session 931, 2026-10-09. Source inspection and isolated-build checkpoint;
the integration receipt will identify the merged commit after verification.

The new prototype supplies an inhabited answer at a deliberately concrete
scope: base `ℝ × ℝ`, structure group the quaternion unit sphere with Mathlib's
analytic Lie-group structure, and total space the product of these two
manifolds. `QuaternionSphere.noncommutative` witnesses noncommutativity.
The form is quaternion-valued with a proved anti-Hermitian range, representing
the Lie algebra; no new abstract principal-connection structure is installed.

The actual input path is `IntervalPath a b`. Its coordinates have continuous
specified velocities and within-interval derivative proofs. For `a < b`,
`QuaternionSphere.IsHorizontal P γ g` requires the total curve's manifold
differentiability within `[a,b]` and the vanishing of the smooth connection form
on its `mfderivWithin` velocity. `exists_horizontal` and `horizontal_unique`
share this domain and these hypotheses. Existence holds from every sphere
point; uniqueness is equality on the interval. Exterior representatives can
differ. The underlying compact-interval linear ODE construction supplies the
extension and unitary conservation, rather than assuming global solvability.

`atlasCurve_horizontal` in `QuaternionAtlasLift.lean` identifies the finite-chart
assembly with this manifold solution for every supplied itinerary in an atlas
of smooth frames of the global planar connection. The two-half-plane example
crosses a genuine chart seam. `frameDiffeomorph` supplies actual smooth frame
maps with smooth inverses; `totalConnectionForm_frame` uses their tangent maps.
`rightAction_smooth`, `rightAction_torsor`, `division_smooth` and
`totalConnectionForm_right` supply the corresponding total-space action laws.

These types cannot be substituted for the legacy theorems without review:

| Legacy input or claim | Concrete proved replacement | Remaining migration obligation |
| --- | --- | --- |
| Arbitrary topological base and total space | Plane times quaternion sphere, with genuine manifolds | Choose a scoped public API or construct the general smooth bundle interface first |
| Arbitrary function on `[0,1]` | `IntervalPath 0 1`, with actual derivative and continuous velocity | Update every path consumer to require this regularity |
| Chosen `pathVelocity` constrained only on constants | Actual `mfderivWithin` of the total curve | Freeze the original types for the existing refutation before removing their use |
| Two jointly unsatisfiable lift admissions | Existence and uniqueness at the same nondegenerate interval and connection | Review both signatures together; no proof-count retirement by renaming |
| Legacy left `MulAction G P` notation | Concrete right action, with left coordinate frame changes | Review holonomy order and conjugation laws explicitly |
| Arbitrary topological `PrincipalBundle` | Product-bundle torsor and smooth division, plus smooth-frame atlas presentation | General locally trivial bundles and arbitrary base charts are not yet constructed |

The direct consumer inventory remains the one in
`docs/STATEMENT-REPAIR-PROTOTYPES.md`: existence feeds `parallelTransport`,
`parallelTransport_fiber` and `parallelTransport_const_loop`; uniqueness feeds
`parallelTransport_const_loop`. The downstream same-fibre and holonomy family
must move together. This checkpoint does not re-run or upgrade the earlier
kernel consumer census; its source sites remain visible in `Connection.lean`.

The strict interval assumption is supported by the checked
`singleton_velocity_not_identified` counterexample. On `[0,1]` it introduces
no additional endpoint exclusion. It does explain why the arbitrary supplied
derivative used by zero-length ODE transport cannot simply be identified with
the selected manifold derivative on a singleton.

The concrete interface answers the mathematical scope asked by
`s927-unitary-manifold-bridge` once integration passes. The broader replacement
decision `s920-horizontal-lift-restatement` remains separate. No legacy
signature, admission, regression or published count is changed here.

## Integrated verification followup

Merged commit `b6661f3b412c25bc90613fb5b52de750b0b1575c` passes the full build and
fresh five-module replay. See [integration.json](integration.json). The
concrete prototype is now integrated; the legacy migration remains unperformed.

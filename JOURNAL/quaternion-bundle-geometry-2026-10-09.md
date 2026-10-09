# Smooth frame geometry of the quaternion product bundle — 2026-10-09

`QuaternionBundleGeometry.lean` constructs the complete moving frame as an
actual diffeomorphism of the total manifold. Its inverse uses the inverse
unitary frame. The differential has the previously proved product-rule fibre
component, and the connection's gauge law now holds on the genuine total
tangent bundle.

The right quaternion action is jointly smooth, obeys the group action laws,
and is free and transitive on every fibre. Its actual tangent map satisfies
the adjoint connection law. The division map `p.fibre⁻¹ * q.fibre` is smooth
on all pairs, hence on the fibre product. Left frame changes commute with the
right action in the proved noncommutative order.

Source commit `5967a17551c6215b1765e26cf8cece1f4205ce06` passed a full cached
isolated build of 8,944 jobs. All six linters report zero errors in 18,103
declarations plus 20,019 generated declarations. The target build passed
8,288 jobs, nine pure-kernel guards and the concrete rotating-frame example.
At this source checkpoint, fresh one-module replay is queued behind session
931's whole-project replay; main integration is also pending.

The result concerns the concrete quaternion product bundle. It is not a
general smooth-principal-bundle type or a migration of the legacy connection
family. Those statements and admissions remain unchanged.

## Scoped replay followup — 2026-10-09

Fresh one-module replay completed with exit 0 after the shared lock released.
The [source-bound receipt](../META/quaternion-sphere-bridge-2026-10-09/bundle/validation.json)
retains source and compiled input hashes plus all three compressed check logs.
Main integration is pending at this followup.

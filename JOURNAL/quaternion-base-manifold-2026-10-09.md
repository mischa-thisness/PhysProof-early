# Quaternion manifold lifts over real normed bases — 2026-10-09

`QuaternionBaseManifold.lean` connects the normed-base coordinate transport to
the genuine product manifold `E × S³`. The connection is continuous linear in
its actual tangent argument and smooth on the total tangent bundle over its
open base domain. Its values are anti-Hermitian, and a fixed base velocity
selects exactly one horizontal sphere tangent.

The manifold derivative's kernel condition is equivalent to the coordinate
ODE on a nondegenerate compact interval. The proof derives the ODE from the
geometric condition; it does not include the ODE as an additional premise of
horizontality. Existence from every sphere point and uniqueness on the interval
then follow from the existing solver. Endpoints use within-set derivatives,
and no smoothness of an exterior representative is assumed.

Both the four-dimensional whole-space example and its restriction to the
proper half-space `x₀ > −1` instantiate existence. The earlier example proves
all four base directions active with noncommuting quaternion coefficients.
The geometric negative control rejects a curve changed at a point of the
interval while retaining its initial value.

Source commit `def0b01ca0b53400aa4ded536eef32d5f4193ad3` passed the targeted
8,283-job build, fourteen pure-kernel guards, the full 8,946-job cached isolated
build and fresh one-module kernel replay. Six linters find zero errors in
18,174 declarations plus 20,089 generated declarations. The
[source-bound receipt](../META/normed-base-transport-2026-10-09/manifold/validation.json)
retains the source and compiled-input hashes and compressed logs.

The base remains an open coordinate domain in a real normed space. Actual
moving-frame covariance over that general base and arbitrary manifold atlas
assembly remain separate constructions. Main integration and whole-project
replay are pending. No legacy statement changes and no admission closes.

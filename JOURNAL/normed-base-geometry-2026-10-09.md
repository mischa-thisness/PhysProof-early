# Connection and group laws over real normed bases — 2026-10-09

`NormedBaseGeometry.lean` proves the remaining frame and right-action laws for
the normed-base quaternion product bundle. Successive gauge transformations
compose in the same noncommutative order as fibre coordinates. Applying the
inverse frame restores the original connection coefficients. Both coordinate
and actual manifold horizontality are equivalent in the two frames.

The genuine total manifold has a jointly smooth right action, with identity
and multiplication laws. The connection is equivariant under its actual
tangent map. Two points on the same fibre are related by exactly one group
element, the division map is smooth, and left frame changes commute with the
right action. For each anti-Hermitian quaternion generator there is exactly
one vertical sphere tangent, and the connection form recovers that generator.

Source commit `8a5a9c48d0fcfe5452c3eb5a5cb4a91fd02e5754` passed the targeted
8,285-job build, fifteen pure-kernel guards, concrete action/vertical examples,
the full cached 8,948-job worktree build and fresh one-module replay. Six
linters find zero errors in 18,224 declarations plus 20,131 generated ones.
See the [source-bound receipt](../META/normed-base-transport-2026-10-09/geometry/validation.json)
for input hashes and compressed logs.

This completes these laws for the quaternion product bundle over a real
normed coordinate base. General local transition functions, arbitrary manifold
base charts and legacy migration remain separate. Main integration and
whole-project replay are not claimed. Existing admissions remain unchanged.

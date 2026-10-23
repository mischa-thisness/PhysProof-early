# No small subgroups for concrete octonion automorphisms

Session 1013. Author: Codex G2 NSS worker. Reviewed predecessor:
`ad8b978a85b191ea62114606be3d6a5e8becaf89`, the concrete norm-preservation
and compactness construction. Owned source is the new leaf
`PhysProof/Algebra/LieGroup/OctonionAutomorphismNSS.lean`.

## Construction

The general theorem `PhysProof.RealBanachAlgebra.exists_power_neighborhood`
states that a real Banach algebra has a neighborhood of one in which all
natural powers of a single element remain only if the element equals one.
The proof generalizes the existing real matrix argument in
`SOConnectivity.lean` without importing that downstream file.

The derivative of the exponential at zero is the identity, so the inverse
function theorem gives a neighborhood on which it is injective. Choose a
ball of radius `r` inside that neighborhood and use the exponential image
of the ball of radius `r/2` around zero. If `X = exp Y` and every natural
power of `X` stays in that image, induction proves every `k • Y` stays in
the half-ball. In the induction step, the sum of two half-ball points lies
in the original injectivity ball, so local injectivity identifies the
logarithm of `X^(k+1)` with `(k+1) • Y`. A nonzero `Y` would have unbounded
natural multiples, a contradiction. Hence `Y = 0` and `X = 1`.

A second general theorem pulls the neighborhood back along a faithful
continuous monoid homomorphism from a topological group. Every subgroup
contained in that neighborhood is trivial, since it contains all powers
of each of its elements. Applying this to the faithful action of octonion
automorphisms on their real vector space gives
`PhysProof.Octonion.noSmallSubgroups` with the exact neighborhood/subgroup
shape required by `CompactSimpleLieGroup.noSmallSubgroups`.

## Evidence and limits

The targeted wrapper build passed on its first run with 2380 jobs.
`validation.json` binds the source and build log by SHA-256. All three inline
pure-kernel guards pass. The printed closure of the concrete octonion result
contains only `propext`, `Classical.choice`, and `Quot.sound`. The file adds no declared axiom
or `sorry`, changes no previous declaration, and imports no remaining G₂
property axiom. A concrete real-algebra example exercises the general API.

This work does not retire the entire `instCompactSimpleLieGroupG₂` axiom.
Connectedness and simplicity remain separate obligations. The integrator
must import the new leaf from the canonical root and run the full project
build before integration. Worker submission and publication are distinct.

In plain language: a small enough motion cannot keep repeating forever
inside the same tiny region unless it is the identity motion. Near the
identity, the logarithm turns repeated motions into growing multiples of
one vector. Analogy confidence: 85/100; the proof applies to algebra
exponentials and operator neighborhoods, rather than physical trajectories.

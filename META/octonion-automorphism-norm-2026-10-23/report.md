# Concrete octonion automorphism norm preservation and compactness

Session 1013. Author: Codex G2 norm worker. Reviewed predecessor:
`37c01bf7cdb477236242c18d28912dbbb3289823`, the explicit noncommuting
automorphism construction. This dependent worktree adds the new leaf module
`PhysProof/Algebra/LieGroup/OctonionAutomorphismNorm.lean`; it does not edit
the submitted predecessor module or the G₂ compact-simple axiom.

## Mathematical construction

The coordinate identity

`mul x x = (2 * x.1.re) • x - normSq x • one`

holds for every real octonion. An automorphism fixes all real multiples of
the unit. If `x` is not such a multiple, scalar-coefficient uniqueness for
`x` and the unit follows directly by dividing a nonzero coefficient. Apply
the automorphism to the quadratic identity and compare it with the identity
for the image. This proves preservation of the real part and squared norm
for every automorphism, with no G₂ class assumptions.

The ambient product of two quaternion spaces uses the maximum norm. The
squared octonion norm is the sum of the two squared quaternion norms, so
its preservation gives `‖equiv g x‖ ≤ 2 * ‖x‖`. Thus both an automorphism
and its inverse have operator norm at most 2.

The product-preserving units form a closed set: each product-preservation
equation is closed by continuity, and one takes the intersection over
the two octonion arguments. Mathlib's `Units.isClosedEmbedding_embedProduct`
embeds units as the closed inverse graph in pairs of endomorphisms. Closed
balls in the finite-dimensional real endomorphism algebra are compact.
Their product therefore has compact preimage under this embedding. The
closed automorphism subgroup lies in that preimage, proving
`PhysProof.Octonion.instCompactSpaceAut : CompactSpace Aut`.

## Evidence and scope

`validation.json` binds the final targeted wrapper build to the source hash.
Inline pure-kernel guards check the quadratic identity, coefficient lemma,
norm preservation, operator bound, closedness and compactness. The printed
closures of `equiv_normSq` and `instCompactSpaceAut` contain only `propext`,
`Classical.choice`, and `Quot.sound`. The source introduces no `axiom` or
`sorry` and changes no existing declaration. Concrete examples instantiate
norm preservation on the previously built cycle and half-turn automorphisms.

This supplies the compactness field for the intended concrete G₂ group.
It does not retire the entire `instCompactSimpleLieGroupG₂` axiom:
connectedness, simplicity and no-small-subgroups still require proofs.
The new leaf must be imported by the integrator's canonical root. Full
project build, integration and publication remain integrator work; none is
claimed by this targeted receipt.

The next comparatively direct construction is no-small-subgroups: generalize
the existing exponential/IFT argument in `SOConnectivity.lean` from matrices
to complete normed real algebras, then pull the neighborhood back along the
faithful map from octonion automorphisms to continuous endomorphisms. This
observation is a plan, not proof evidence.

In plain language: every allowed symmetry preserves a size determined by
the multiplication rules. This prevents either a symmetry or its inverse
from stretching without bound. Limits of such symmetries still satisfy the
same multiplication rules, giving compactness. Analogy confidence: 90/100;
the actual size is a positive quadratic form on an eight-dimensional real
algebra.

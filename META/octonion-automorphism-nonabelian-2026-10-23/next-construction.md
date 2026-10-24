# Next octonion construction: norm preservation and compactness

This is a mathematical plan, not a compiler-checked theorem. It is separate
from the concrete noncommutativity submission.

The existing product satisfies the intrinsic quadratic identity

`mul x x = (2 * x.1.re) • x - normSq x • one`.

The proof is a coordinate expansion using `Quaternion.normSq_def'`, `simp`
and `ring`. Apply `equiv g` to this identity and compare it with the same
identity for `equiv g x`. If `x` is a real multiple of `one`, it is fixed
by linearity and `equiv_one`. Otherwise `one` and `x` are linearly
independent. The same is true of `one` and `equiv g x`, since `equiv g`
is injective and fixes all real multiples of `one`. Coefficient uniqueness
then gives preservation of the real part and of `normSq`. A direct proof
of coefficient uniqueness can divide by a nonzero coefficient of `x`,
avoiding a basis construction. Mathlib also provides
`linearIndependent_fin2` in `LinearAlgebra/LinearIndependent/Lemmas.lean`.

The existing `Space` is a product with the maximum norm, so preservation
of its sum-of-squares quadratic form does not make this particular norm
isometric. A convenient sufficient bound avoids square roots:

`‖equiv g x‖ ≤ 2 * ‖x‖`.

Each output quaternion norm squared is at most `normSq (equiv g x)`,
which equals `normSq x`, which is at most `2 * ‖x‖ ^ 2`.
Positivity and `nlinarith` yield the bound for each component. Consequently
both the forward operator and its inverse have operator norm at most 2.

Compactness can then use the existing topology without replacing the carrier:

1. The product-preserving units form a closed set: for each fixed `x,y`,
   product preservation is the equality of two continuous functions of
   the unit. Take the intersection over `x,y`.
2. `Units.isClosedEmbedding_embedProduct` embeds units as the closed inverse
   graph in the product of the endomorphism algebra and its opposite.
   This lemma is in `Topology/Algebra/Group/Basic.lean` and describes the
   exact topology already used by `Aut`.
3. The endomorphism algebra is finite dimensional over the reals. Closed
   balls of radius 2 are compact. The product of two such balls is compact,
   and its preimage under the closed embedding is compact.
4. The closed automorphism subgroup lies in that preimage by the forward
   and inverse bounds; `IsCompact.of_isClosed_subset` proves compactness.

This would establish the compactness field of the intended concrete G₂
instance independently. Connectedness, simplicity and no-small-subgroups
still need separate constructions. No claim of their proof follows from
noncommutativity or norm preservation.

## No-small-subgroups follow-up

The existing private `matrix_noSmallSubgroups_real` proof at
`SOConnectivity.lean:3214` uses the inverse function theorem for the
exponential, local injectivity, and the growth of `‖k • Y‖`. Its proof
does not use matrix entries. It can be generalized to a complete normed
real algebra and instantiated with `Space →L[ℝ] Space`. Pull back that
neighborhood along the faithful continuous map from `Aut` to endomorphisms;
the existing `so_noSmallSubgroups` proof at line 3494 shows the subgroup
argument. This should be a reusable algebra lemma in an upstream module,
since importing `SOConnectivity` into `OctonionAutomorphism` would create
a dependency cycle. The exact new path must be claimed before that work.

This source inspection suggests that connectedness and simplicity, rather
than no-small-subgroups, are the largest remaining G₂ obligations. It is
not a compiler-validated generalization yet.

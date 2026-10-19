# Elementary route to the SO(n) simplicity axiom

Author: Codex special orthogonal centralizer worker. Investigation only;
no coordinator session assigned. Source base is
`3aecebab5513f1cbebc199eb30ebd2efe37c6e10`. This is a construction plan,
not a completed retirement. The associated Lean file proves only the
coordinate centralizer support described below.

The unchanged target is `SOConnectivity.son_simple_axiom`: for n ≥ 5,
every closed connected normal subgroup of the in-house SO(n) is bottom or
top. A stronger algebraic intermediate is that every normal subgroup is
contained in the center or is top. This uses no closedness assumption;
connectedness finally eliminates a subgroup of the finite center.

## Odd dimensions

Let N be normal, containing A not equal to identity. If A preserved every
real line, basis vectors and their pairwise sums would force A to be scalar.
Orthogonality gives scalar ±1, and odd dimension with determinant 1 rules
out −1. Thus choose nonzero v with Av not parallel to v.

Mathlib's `Submodule.reflection (ℝ ∙ v)` is the **line reflection** s_v:
it fixes the line and negates its orthogonal complement. In odd dimension,
its determinant is +1. Conjugation gives A s_v A⁻¹ = s_(Av), so
C = A s_v A⁻¹ s_v = s_(Av) s_v belongs to N. It is nonidentity because
two line reflections are equal exactly when their fixed lines agree.
It fixes span{v,Av}⊥ pointwise, and hence is supported in a subspace of
dimension at most two. Enlarge this subspace to a three-dimensional U.
The pullback of N along the extension-by-identity embedding SO(U) → SO(V)
is a nontrivial normal subgroup. Apply the already proved SO(3) algebraic
simplicity theorem to obtain all of SO(U) in N.

An orthogonal map between any two three-dimensional subspaces can be made
orientation preserving: if its determinant is −1, compose on the source
with a hyperplane reflection whose normal lies inside U. This preserves U
as a subspace and changes the ambient determinant. It follows by normality
that N contains every conjugate SO(U'), and therefore every product of two
hyperplane reflections, each supported in span{x,y} of dimension at most two.
This argument transports subgroup ranges; it does not assume that every
orthogonal conjugation is inner in SO(n).

Mathlib already proves `LinearIsometryEquiv.reflections_generate_dim`:
every orthogonal map is a finite product of hyperplane reflections. Delete
zero-vector factors, which are identities. Each remaining factor has
determinant −1, so determinant 1 makes the length even. Pair consecutive
factors, which all belong to N. Therefore N is top. This avoids a separate
Givens-generation construction and applies in every odd dimension ≥3.

## Even dimensions n ≥ 6

Let A in N be noncentral. We need nonzero v and B in SO(V) such that B fixes
both v and A⁻¹v, but AB ≠ BA. Their commutator C = ABA⁻¹B⁻¹ belongs to N,
is nonidentity, and fixes v: apply the four factors from right to left.
The intersection with the stabilizer of v is then a nontrivial normal
subgroup of SO(v⊥), which has odd dimension n−1 ≥5. The odd-dimensional
result supplies the entire stabilizer. Orientation-preserving transport
of lines and reflection-pair generation then imply N is top.

Here is a complete justification that the desired v,B exist. Suppose they
do not. For every nonzero v, A commutes every B fixing v and A⁻¹v.
Put U=span{v,A⁻¹v} and W=U⊥. Then dim W ≥ n−2 ≥4. In an orthonormal basis
adapted to U⊕W, all rotations supported in W have form diag(I,B), B∈SO(W).
The block centralizer theorem proves A=diag(C,μI). It proves both absence
of mixing and scalar restriction: half turns on two W coordinates kill
mixed entries and off-diagonal W entries (a third coordinate separates any
two given W axes); quarter turns equate all W diagonal entries.
Orthogonality forces μ=±1, so any nonzero w in W is a real eigenvector.

For this w, A⁻¹w=μw. Every rotation fixing w therefore fixes A⁻¹w too, so
the original supposition makes A commute the whole SO(w⊥). Apply the same
block centralizer theorem, now with a one-dimensional first block:
A=diag(λ,νI), with λ,ν∈{±1}. Since n is even,
1=det A=λν^(n−1)=λν, whence λ=ν. Thus A is scalar and central, a contradiction.
The only dimension-sensitive centralizer input needs dimension ≥3;
this proof does not accidentally include SO(4).

## Verified API inventory at the source base

- `Mathlib/Analysis/InnerProductSpace/Projection/Reflection.lean`:
  `Submodule.reflection`, `reflection_map`, `reflection_map_apply`,
  `reflection_eq_self_iff`, `reflection_mem_subspace_eq_self`,
  `reflection_mem_subspace_orthogonalComplement_eq_neg`, `reflection_sub`.
- `Mathlib/Analysis/InnerProductSpace/Projection/FiniteDimensional.lean`:
  `Submodule.det_reflection`, `linearEquiv_det_reflection`,
  `finrank_add_finrank_orthogonal`, `finrank_orthogonal_span_singleton`,
  `LinearIsometryEquiv.reflections_generate_dim`.
- `Mathlib/Analysis/InnerProductSpace/PiL2.lean`:
  `Orthonormal.exists_orthonormalBasis_extension_of_card_eq`,
  `stdOrthonormalBasis`, `OrthonormalBasis.fromOrthogonalSpanSingleton`,
  `OrthonormalBasis.toMatrix_orthonormalBasis_mem_orthogonal`,
  `LinearIsometry.extend`, `LinearIsometry.extend_apply`,
  `Matrix.toEuclideanLin_eq_toLin_orthonormal`.
- `Mathlib/Analysis/Normed/Module/FiniteDimension.lean`:
  `LinearIsometry.toLinearIsometryEquiv`.
- `Mathlib/LinearAlgebra/Determinant.lean`: `LinearMap.det_toLin`.
- Existing in-house `CompactSimple.lean`: genuine `givensRotationSO`;
  existing `SOConnectivity.lean`: private `so3_no_proper_normal_subgroup`.

## Remaining construction boundaries

1. Matrix SO(n) ↔ determinant-one Euclidean linear isometries, including
   determinant and multiplication compatibility.
2. Extension by identity of SO(U), restriction of supported maps, injectivity,
   determinant compatibility, and adapted orthonormal-basis transport.
3. Reflection-pair generation for determinant-one isometries, including removal
   of zero factors and even-list pairing; no new geometric theorem is needed.
4. The odd-dimensional nontrivial commutator and SO(3) reduction.
5. The even-dimensional stabilizer reduction using the block centralizer.
6. Finite center plus connectedness, and assembly preserving the old type.

The geometric bridges and subgroup transport are substantial Lean work even
though the mathematics is elementary. A rough construction estimate is
1,500–3,000 new Lean lines across these boundaries, highly sensitive to reuse
of the matrix/isometry bridge. This is an estimate, not a completion promise.
The block centralizer file is independently useful and has no dependency on
the unproved assembly.

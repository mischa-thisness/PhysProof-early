# Proposed actual algebraic SU(2) Clebsch–Gordan decomposition

Proposed task: `su2-polynomial-clebsch-gordan-2026-10-27`.
Exact dependency: `5b250bf99ec174b7f67a89da62ff8891fbca707d`, the signed, independently reviewed tensor-injection submission. This is a dependent worker checkpoint, not a claim that the predecessor has been canonically integrated.

Proposed sole source: `PhysProof/Algebra/LieGroup/SU2PolynomialClebschGordan.lean`, plus `META/su2-polynomial-clebsch-gordan-2026-10-27/`. A fresh isolated worktree and atomic claim will be acquired only after this proposal is approved. The work remains unassigned, with explicit investigation identity, CPU20–21, two Lean threads, private cache, unchanged wrapper and LAKE_NO_EMIT=1.

## Exact mathematical endpoint

For every n,m, let the finite component index be r : Fin(min n m+1), and d_r=n+m-2r. Construct the actual complex-linear sum map

    F : (direct sum over r of Vec d_r) -> Vec n tensor Vec m
    F (single r v) = TensorIntertwiners.injection n m r hn hm v.

Prove F is bijective and bundle a `Representation.Equiv` from the actual `Representation.directSum` of the normalized native actions to the actual `Representation.tprod` of the same native actions. The inverse is earned from bijectivity of this specific F. It is not an arbitrary dimension-based equivalence. Include the actual single-component formula, both inverse laws, and native intertwining for all U in SU2 and all inputs.

The source degrees are the distinct allowed spins n+m,n+m-2,...,|n-m|. Earn the exact identification of these degrees with the existing combinatorial `SU2Irreps.clebschGordanRange`; this uses the proved finite index reversal, not the opaque equivariant-isomorphism axiom.

## Whole-sum independence

Convert each reviewed injection intertwiner to an actual linear map over C[SU2] using `Representation.IntertwiningMap.equivLinearMapAsModule`. Its image N_r is a simple group-algebra submodule: the source is the previously proved native irreducible representation, and the actual injective map gives a linear equivalence onto its range. Its complex finrank is d_r+1, proved through that equivalence and the actual coordinate-space dimension.

To prove `iSupIndep N`, fix r and the sum of all N_s with s != r. If its intersection with N_r is nonzero, simplicity/atomicity forces N_r to be contained in that whole sum. `Submodule.linearEquiv_of_le_sSup` then gives an actual group-algebra linear equivalence N_r ~= N_s for some s != r, because every summand is simple. Restricting scalars to C gives equal complex finranks, contradicting the earned pairwise distinct numbers d_r+1. This theorem requires simple summands, not semisimplicity of the ambient tensor representation. No complete reducibility or prior CG decomposition is assumed.

Use `iSupIndep_iff_finset_sum_eq_zero_imp_eq_zero` (or the equivalent DFinsupp sum injectivity theorem) to deduce that the actual sum map F is injective. This uses independence against the sum of all other components. Pairwise zero intersections alone are insufficient and will not be used as a substitute.

## Actual dimension and surjectivity

Prove the finite arithmetic identity

    sum over r<=min(n,m) of (n+m-2r+1) = (n+1)(m+1).

Use actual `Module.finrank_directSum` for the domain and either the proved tensor coordinate equivalence or the tensor-product finrank theorem for the codomain. Thus source and target have the same actual complex finrank. `LinearMap.injective_iff_surjective_of_finrank_eq_finrank` earns surjectivity of F; package the resulting linear equivalence together with the already proved native intertwining. This step does not infer an action-compatible map from dimension alone.

## Controls

- Degree-zero factors: the unique component maps to the genuine scalar-factor tensor inclusion, including n=m=0 with nonzero input. Retain the exact normalized right-unit formula and the left-factor action where the proved cast is needed.
- Fundamental pair n=m=1: the two actual component images are the previously earned triplet and alternating singlet, and together exhaust the four-dimensional tensor space. Record the actual single-component map formulas, so the direct sum cannot silently switch to an unrelated coordinate equivalence.
- Incomplete-family negative control: the r=0 triplet alone is a proper subspace for n=m=1, and the actual nonzero singlet is outside it. This prevents a spurious completeness proof using only the highest component.
- Preserve the concrete norm distinction: the current component maps have squared product-coordinate norms 4 and 2 on the selected fundamental unit vectors. The proposed algebraic equivalence is not asserted to be an isometry.

## Pinned primary APIs and uncertainty

The audited route uses Isotypic.lean `Submodule.linearEquiv_of_le_sSup`, SimpleModule/Basic.lean `IsSimpleModule.congr` and `isSimpleModule_iff_isAtom`, SupIndep.lean `iSupIndep_def'`, DFinsupp.lean finite-sum independence, RepresentationTheory/Basic.lean `Representation.directSum`, Intertwining.lean `equivLinearMapAsModule` and representation equivalence, and the actual finite-dimension APIs. The substantive remaining implementation uncertainty is the scalar-restriction/type-alias bookkeeping between native representations, their group-algebra modules, and the finite direct sum. These APIs were inspected read-only; this proposal is not a compiled theorem.

A later Hilbert checkpoint can prove adjoint intertwiners, cross-component orthogonality and positive Gram scalars before rescaling. That is separate from this bounded algebraic decomposition. The present scope assumes neither orthogonality nor isometry, and includes no Haar integral, character classification, Lie derivative, Casimir assertion or arbitrary-spin coefficient unitarity claim.

## Original axiom and ownership boundary

At the inspected exact dependency, `SU2Irreps.lean:816` declares opaque `ClebschGordanEquivariantIso`, and line841 assumes its inhabitation. The proposed actual representation equivalence supplies the mathematical algebraic decomposition, but cannot inhabit an inaccessible opaque carrier. Any later concrete body/specification migration remains a separately reviewed interface change. The active foreign task `lean436-sixth-gut-wilson-followers-2026-10-23` owns SU2Irreps. No source, consumer, MathLibDebt record, opaque statement, or foreign claim will be edited in this task.

The proposed leaf does not exist at the fixed dependency, `git log --all -- proposed-leaf` has no entries, and the current shared registry has no claim on it. That observation does not replace the fresh ownership check before claiming. Full attempted sources, raw wrapper logs and terminal receipts will be retained, all named exports guarded, relevant positive/negative controls printed, and all unchanged baseline/source inputs pinned for a sole independent full review before normal signed submission.

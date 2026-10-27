# Proposed native SU(2) tensor-intertwiner checkpoint

This is a read-only proposal, not a new source claim or a compiled result.

Exact dependency: reviewed and fixed submitted `2ee9992f22d56ad25c74cf3b80da4f5a2a9facf7` (`su2-polynomial-unitarity-2026-10-27`). This includes the actual native polynomial representations, all-degree irreducibility and the proved positive binomial normalization. Fresh isolated worktree and atomic ownership would follow scope approval. Suggested task: `su2-polynomial-tensor-intertwiners-2026-10-27`. Sole new leaf: `PhysProof/Algebra/LieGroup/SU2PolynomialTensorIntertwiners.lean`, plus matching `META/su2-polynomial-tensor-intertwiners-2026-10-27/`. Unassigned investigation, private cache, CPU 20–21, two threads and unchanged no-emission wrapper.

## Exact constructive endpoint

For each natural n,m and r <= min(n,m), put d=n+m-2*r. Construct an explicit nonzero injective intertwiner

`J(n,m,r) : normalizedRepresentation d -> (normalizedRepresentation n).tprod (normalizedRepresentation m)`.

The target is the actual Mathlib tensor representation of the native SU(2) group. No opaque representation interface, assumed projector, chosen arbitrary isomorphism or dimension-only permutation enters its definition. Bundle this as `Representation.IntertwiningMap`, prove injectivity from the already earned actual source irreducibility and an explicit nonzero image, and expose its action on highest vectors and low degrees.

## Actual tensor/bipolynomial bridge

Reuse the existing independent-variable carrier `BiPoly = MvPolynomial (Fin 2) Poly`, where inner variables are X and outer variables are Y. The existing `pair p q = C p * map C q` and `coeff_pair` already separate the two genuine blocks.

Define the bidegree-(n,m) submodule by the support condition: a nonzero coefficient at inner exponent a and outer exponent b requires `a.degree=n` and `b.degree=m`. Prove the bilinear product of actual homogeneous polynomials belongs to it. Construct the actual linear tensor bridge `Vec n tensor Vec m -> BiHomogeneous n m` by `encode` in each factor and `pair`, with inverse given by the two coefficient extractions at the already proved exhaustive monomial exponents. The proof uses the finite actual basis and double coefficient extensionality, rather than merely comparing dimensions. `TensorProduct.piScalarRight` supplies finite tensor coordinates and its pure-tensor formula; the existing predecessor `exponent_exhaustive`, `decode_encode` and `encode_decode` earn both inverse laws. Prove the bridge intertwines the simultaneous native substitution in X and Y.

## Determinant and polarization construction

Let `Delta = X0*Y1 - X1*Y0`. Prove its transformed polynomial is `det(U) * Delta` by the actual 2-by-2 determinant computation; specialize to the native determinant-one SU(2) group.

For a degree-d polynomial f, form the honest univariate polynomial with bipolynomial coefficients `f(X+tY)` using `MvPolynomial.aeval`. Define `P_b(f)` to be its coefficient of `t^b`. Earn linearity, bidegree `(d-b,b)` when b<=d, and equivariance by commuting simultaneous substitution with this algebra homomorphism and coefficient extraction. The pinned `Polynomial.coeff_mapAlgHom_apply` and `lcoeff_comp_mapAlgHom_eq` express the required naturality. If elaboration needs a finite expansion, prove the exact binomial formula on the existing monomial basis; this is an alternative proof of the same coefficient-defined map, not an assumption about its output.

Define the raw polynomial map `f -> Delta^r * P_(m-r)(f)` and prove it lands in bidegree `(n,m)`. Transport through the earned tensor bridge. Then use the already fixed normalization in the correct direction:

`J_normalized = (S_n.inverse tensor S_m.inverse) composed J_raw composed S_d`.

This gives the genuine reviewed normalized representations on both sides. Prove the intertwining identity before using irreducibility.

For the actual highest monomial, prove the full formula

`J_raw(X0^d) = choose(d,m-r) * Delta^r * X0^(n-r) * Y0^(m-r)`.

Its coefficient at `X0^n * Y0^(m-r) * Y1^r` is `choose(d,m-r)`, which is positive and nonzero because r<=min(n,m). This earns nonzero without presupposing injection or CG decomposition. The actual `Representation.IsIrreducible.injective_or_eq_zero` then yields injectivity. The case n=m=r=0 remains included and nonzero.

## Controls required in the same leaf

- n=0 or m=0, r=0: identify the actual scalar-unit tensor inclusion, on every vector.
- r=0: identify the actual symmetric polarization with the coefficient definition, not merely its dimension.
- n=m=1,r=1: the degree-zero vector maps to `e0 tensor e1 - e1 tensor e0`, giving the existing genuine singlet up to its explicit positive sqrt(2) normalization.
- n=m=1,r=0: the three normalized degree-two basis vectors map to `2 e0 tensor e0`, `sqrt(2)*(e0 tensor e1+e1 tensor e0)`, and `2 e1 tensor e1`. Thus half this injection recovers the reviewed triplet inclusion in the stated order.
- Distinguish equivariant injection from isometry: this triplet injection sends the first unit basis vector to squared norm 4, and the unnormalized singlet has squared norm 2. This explicitly prevents a premature unitary CG claim.
- Determinant necessity: simultaneous substitution by the concrete matrix diag(2,1), which is outside SU(2), sends Delta to 2*Delta rather than Delta.
- All-angle weight/central parity compatibility can be obtained as actual consequences of the intertwining equation, with `d=n+m-2r`, rather than substituted as hypotheses.

## Why stop at injections for this checkpoint

The bidegree bridge, coefficient-defined polarization, determinant invariant and nonzero family are the missing explicit maps. They form a coherent substantive prerequisite even without a direct-sum theorem. The next dependent leaf can prove their images form the full algebraic tensor decomposition and then normalize them to a unitary decomposition. No assumption is retired by this first checkpoint alone.

Pairwise disjoint simple images do not by themselves imply direct-sum independence. A subsequent proof can use the pinned `Submodule.linearEquiv_of_le_sSup`: if a simple image lay inside the sum of the others, it would be module-isomorphic to one of them. Restricting a genuine complex group-algebra linear equivalence to complex scalars contradicts their distinct dimensions `n+m-2r+1`. This earns each summand's disjointness from the sum of all the others and hence genuine independence. Alternatively `sSupIndep_isotypicComponents` gives the same global independence after actual containment in distinct isotypic components is established. Neither theorem requires the ambient tensor representation to be assumed semisimple. Only after independence is proved may the known dimension sum `(n+1)*(m+1)` earn surjectivity. Unitary orthogonality/rescaling needs its own adjoint-intertwiner/Schur proof or explicit Gram calculation; it is not included as an unproved corollary.

## Original-target and ownership boundary

`SU2Irreps.lean:816` still declares opaque `ClebschGordanEquivariantIso`; line 841 has its inhabitance axiom. The existing `clebschGordanDecomp` proves only its dimension shadow. Its recorded history contains the session-347 opaque-type blocker and session-394 axiom-discharge reformulation. Searches found no existing native bidegree/polarization CG construction in the project or pinned Mathlib. The current registry still assigns SU2Irreps to active foreign task `lean436-sixth-gut-wilson-followers-2026-10-23`, and Representations is separately submitted by its owner. No edits or takeover of either file are proposed. A future original-interface refinement needs ownership resolution plus the actual completed equivariant unitary construction; no equivalence to an inaccessible opaque meaning is claimed.

## Source/API audit and validation plan

Primary pinned APIs inspected: Representation.Basic `tprod`/`tprod_apply`; Representation.Intertwining `IntertwiningMap`/`range`/`equivLinearMapAsModule`; Representation.Irreducible `injective_or_eq_zero`; TensorProduct.Pi `piScalarRight`; MvPolynomial.Equiv `sumAlgEquiv`; Polynomial.AlgebraMap `coeff_mapAlgHom_apply`/`lcoeff_comp_mapAlgHom_eq`; RingTheory.SimpleModule.Isotypic `Submodule.linearEquiv_of_le_sSup`/`sSupIndep_isotypicComponents`. All are source-only planning evidence, not a compiled prototype.

The eventual claimed task would preserve all existing Lean/configuration bytes, retain every complete attempted source and raw/terminal build result, guard every new exported construction and endpoint, print complete axiom closures, and package honest scoped scans and controls before independent full source/evidence review. No resource-limit changes, new axiom, sorry-backed endpoint, clean replay, integration or publication claim is authorized by this proposal.

# Proposed native SU(2) unitary Clebsch–Gordan construction

Proposed task: `su2-polynomial-unitary-clebsch-gordan-2026-10-27`.
Proposed sole source: `PhysProof/Algebra/LieGroup/SU2PolynomialUnitaryClebschGordan.lean`, plus matching META.

This is read-only design while the algebraic CG package is frozen. No new source, worktree or claim has been created. The required predecessor is the future exact signed, independently reviewed fixed submission of `su2-polynomial-clebsch-gordan-2026-10-27`. The presently frozen source has SHA256 `4bbc6d0685f713ab018f9b68b3885c99d0adb6e0444c9e4849b8750e90e74264` and validation `7bdc210f263c5aaa70a55ef2558b66b6147b217f32d7262bb952539cdde22d34`. Its current Git HEAD `5b250bf99ec174b7f67a89da62ff8891fbca707d` is only the tensor-injection predecessor, so it is not a sufficient dependency base for this next leaf. Root approval and the fixed CG SHA are required before fresh live checks, exact atomic claim and isolated worker creation.

## Exact endpoint and standard Hilbert carriers

For every n,m, use the actual index r : Component n m and degree d_r=n+m-2r from the algebraic CG leaf. Define product indices P=Fin(n+1)×Fin(m+1), coupled indices J=Sigma(r,Fin(d_r+1)), and standard Hilbert spaces EuclideanSpace C P and EuclideanSpace C J. No norm is transferred to raw Pi or DFinsupp types and then called the standard norm. The source and target both use the actual Euclidean inner products.

The product-coordinate linear equivalence is explicit: w maps to the function (i,j) ↦ entries n m w j i. Its inverse is entries.symm applied to j ↦ i ↦ q(i,j). The coupled-coordinate equivalence is DirectSum.linearEquivFunOnFintype followed by inverse LinearEquiv.piCurry; WithLp.linearEquiv 2 supplies the actual Euclidean coordinate bridges. All forward/inverse and single-component formulas are proved.

Let I_r be the already constructed actual component injection and M_r its rectangular matrix in these product coordinates and the existing normalized Vec(d_r) coordinates. Define M_r through LinearMap.toMatrix' of the actual coordinate map, not by an assumed table. The theorem LinearMap.toMatrix'_mulVec identifies its action on every vector, and toMatrix'_apply identifies each entry with the corresponding injection of a basis vector.

Define the explicit positive normalization number

    c_r = tensorCoefficientNormSq n m (I_r (basisVector d_r 0)).

After proving c_r>0 and the actual Gram identities, rescale each I_r by the positive real number (sqrt(c_r)) inverse, cast to C. The final map sends a coupled vector v to the sum of these rescaled actual injections, in the standard product coordinates. Prove its inner-product preservation, native equivariance, both inverse laws and bundle an actual LinearIsometryEquiv. Its inverse gives the usual tensor-to-coupled direction. The map retains the determinant-polarization phase convention; no additional Wigner-3j or Condon–Shortley phase convention is asserted.

## 1. Native product action and cross-Gram adjoint equivariance

The normalizedMatrix n U are already proved unitary for every native U in SU2. The product action in P coordinates is exactly normalizedMatrix n U kronecker normalizedMatrix m U. Earn this equality from the actual TensorProduct.map action and entries on pure tensors, extended by TensorProduct.induction_on. This identifies the finite Hilbert product action with the existing native algebraic representation.

Matrix.mul_kronecker_mul, Matrix.conjTranspose_kronecker and Matrix.one_kronecker_one prove its unitarity from the two actual native factors. The actual injection equivariance gives

    M_r * rho_r(U) = Q(U) * M_r.

Conjugate transpose this equation, using the source and product unitarity identities, to earn the adjoint intertwining identity. Equivalently, use the same equation at U inverse and the earned native group laws. The order must be explicit: crossGram(r,s)=M_r conjugateTranspose * M_s maps source s to source r and satisfies

    crossGram(r,s) * rho_s(U) = rho_r(U) * crossGram(r,s).

Matrix.toEuclideanLin_conjTranspose_eq_adjoint identifies these conjugate-transpose maps with the actual finite-dimensional Hilbert adjoints. Thus cross-Gram is not merely a formally named bilinear matrix. The proof uses neither Haar averaging nor an assumed unitary CG map.

## 2. Pairwise Schur orthogonality, earned from actual adjoints

Bundle each cross-Gram map as an actual native IntertwiningMap and convert with equivLinearMapAsModule. The sources are the previously proved actual native irreducible representations. LinearMap.bijective_or_eq_zero is the pinned Schur lemma for simple modules. For r!=s, the bijective alternative would give a complex linear equivalence between Vec(d_s) and Vec(d_r), after restricting scalars from C[SU2]. Their finranks differ by componentDegree_injective. Hence crossGram(r,s)=0.

The resulting theorem states that the inner product of I_r(v) and I_s(w) in the actual Euclidean product coordinates is zero for every v,w and r!=s. This is pairwise orthogonality derived from unitary actions and Schur's lemma, not inferred merely from algebraic independence. If the asModule instance aliases obstruct elaboration, the equivalent direct proof uses the actual normalized_invariant_dichotomy on the cross-map kernel and range; a nonzero map is then both injective and surjective, yielding the same dimension contradiction. Either version earns the full adjoint-equivariance premise first.

## 3. Positive scalar self-Gram

For r=s, the Gram endomorphism commutes with every actual normalized native action. Over C, Module.End.exists_eigenvalue supplies a genuine eigenvalue; it requires finite-dimensionality, nontriviality and algebraic closure, all true for Vec(d_r), including d_r=0. Its eigenspace is invariant by the proved commutation relation. The normalized_invariant_dichotomy makes that nonzero eigenspace the whole space. Therefore the actual Gram endomorphism is scalar.

Evaluate the scalar identity on basisVector d_r 0. The actual adjoint identity identifies its scalar with c_r, the real finite sum of squared absolute values already defined above. Actual injection injectivity and basisVector_ne_zero give a nonzero image; tensorCoefficientNormSq_eq identifies c_r with its standard Euclidean squared norm, so c_r>0. This proves

    M_r conjugateTranspose * M_r = (c_r : C) • identity.

No self-Gram scalar, positivity, eigenvalue or normalization factor is assumed. The normalization is defined by the explicit finite sum, not by choosing an unidentified Schur scalar. No all-spin closed factorial formula is required for this endpoint.

## 4. Actual finite-coordinate unitary equivalence

Nonzero c_r and positive sqrt(c_r) make componentwise scaling an explicit linear equivalence of the finite direct sum, with inverse multiplying by sqrt(c_r). Compose this with the already earned specific algebraic CG equivalence and the proved Euclidean coordinate bridges. This produces an actual linear equivalence whose forward map is exactly the finite sum of the normalized injections.

Expand the inner product of two such finite sums. Cross-Gram zero removes the distinct components; self-Gram=c_r and inverse-square-root scaling give the standard sum of component inner products. The sigma-index Euclidean inner product is precisely that finite sum. Apply LinearEquiv.isometryOfInner to this specific equivalence. Scalar normalization commutes with each component's native action, so the actual native equivariance follows from the reviewed injection and sum-map equivariance.

The coefficient matrix has row type P and column type J, which have equal finite cardinality but are not definitionally the same type. Retain these honest rectangular index types. Prove both conjugate-transpose identities C* C=I_J and C C*=I_P, or equivalently identify the inverse matrix with the conjugate transpose via the earned surjective isometry. Do not silently introduce an arbitrary index permutation to claim membership in a square unitaryGroup. These identities are the actual all-spin coefficient orthogonality and completeness relations.

## Controls

- All degrees include zero. Both scalar-factor maps have c=1 and give the exact standard scalar-unit tensor inclusions; the n=m=0 input is nonzero.
- For n=m=1, c_triplet=4 and c_singlet=2 by the predecessor's actual norm controls, so the scaling factors are exactly 1/2 and 1/sqrt(2). Every resulting column is checked: e00, (e01+e10)/sqrt(2), e11, and (e01-e10)/sqrt(2).
- After the explicit source reorder placing the singlet first, the fundamental forward map equals the previously proved uncouple, and its inverse equals couple/coupleUnitary on all vectors. This tests the phase and source order, not just dimensions or one norm.
- Retain the negative control that the unscaled highest triplet has squared norm4 for a unit source vector. The old algebraic sum is not silently relabeled as the unitary map.
- The nonzero singlet remains outside the triplet range, and the two actual normalized families span the full fundamental product. General component orthogonality and both coefficient matrix identities hold for arbitrary n,m and all indices.

## Pinned primary APIs and bottlenecks

The companion JSON pins the exact local sources inspected. The shortest relevant APIs are:

- LinearMap.toMatrix'_apply and LinearMap.toMatrix'_mulVec in Matrix/ToLin, with Matrix.toEuclideanLin and ofLp_toLpLin for the actual Hilbert coordinate map.
- Matrix.toEuclideanLin_conjTranspose_eq_adjoint (InnerProductSpace/Adjoint:1035), LinearMap.adjoint_inner_right (:551), and adjoint_comp (:567).
- Matrix.mul_kronecker_mul (:363), conjTranspose_kronecker (:389), and one_kronecker_one (:349).
- Representation.IntertwiningMap.equivLinearMapAsModule and LinearMap.bijective_or_eq_zero (SimpleModule/Basic:503).
- Module.End.exists_eigenvalue (Eigenspace/Triangularizable:63), HasEigenvalue.exists_hasEigenvector (Basic:458), and mem_eigenspace_iff (:445).
- DirectSum.linearEquivFunOnFintype (:150), its lof formula (:156), LinearEquiv.piCurry (LinearAlgebra/Pi:508), and WithLp.linearEquiv.
- LinearEquiv.isometryOfInner (InnerProductSpace/LinearMap:139), already used by the actual fundamental coupleUnitary.

The substantive proof risks are index ordering in entries/Kronecker products, the adjoint intertwining direction, asModule instance aliases if using bundled Schur, and complex scalar versus real norm-square normalization. They are bounded finite-dimensional obligations. The actual spectral existence theorem is used only over C. No polar-decomposition theorem, CFC square root of a full matrix, infinite tensor completion, Lie derivative, integration, character classification or Haar orthogonality is needed.

The intended checkpoint is the full finite-coordinate isometry above in one additive leaf. If the implementation becomes too large, the coherent prerequisite is the complete actual cross-orthogonality and positive self-Gram theorem, with the same controls; such a scope change would be reported for review instead of weakening any stated endpoint.

## Original physical scope and ownership

The original SU2Irreps opaque ClebschGordanEquivariantIso advertises an actual action-intertwining tensor decomposition and mentions coefficient unitaries/Schur orthogonality as its missing infrastructure. The frozen algebraic CG leaf earns the first mathematical obligation; this proposed Hilbert leaf earns the coefficient unitarity and component Schur orthogonality in the standard physical finite Hilbert spaces. It does not claim Haar-integral orthogonality of Wigner D-matrix coefficient functions, complete classification of arbitrary SU2 representations, recoupling/6j symbols, or equality to an inaccessible old opaque type.

The fresh read-only registry snapshot still shows active foreign ownership of SU2Irreps under lean436-sixth-gut-wilson-followers-2026-10-23. The new proposed leaf has no Git history and no declaration or registry overlap in the inspected state. These observations must be refreshed before any later claim. This task would preserve all original statements, debt records, foreign claims and consumers. Concrete opaque-interface migration remains a separate reviewed task after ownership is resolved.

The successor would retain the established private-cache, unchanged wrapper, CPU20–21/two-thread/unassigned noemit setup, every complete attempted source/raw/terminal receipt, all named strict guards, full printed closures, exact baseline and selected API hashes, and independent review before normal signed submission. This document is a source/API proposal, not a compiled theorem or permission to create the successor now.

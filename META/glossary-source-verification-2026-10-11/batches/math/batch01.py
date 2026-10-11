from review_support import *

sets=web('https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html','§4.1 sets; §4.2 images, range, inverses','Type-based functions, predicates as sets, image/range and inverse properties.')
write('set-function-map',
 r'A set collects elements of a specified ambient type. A function $f:A\to B$ assigns exactly one value $f(a)\in B$ to each $a\in A$. Its domain is $A$, its codomain is $B$, and its range is $\{f(a):a\in A\}$.',
 'Lean treats functions between types as primitive and represents a set of elements of a type by a membership predicate. A relation is a predicate on pairs; it need not be a function. Partial functions require an explicit domain or a representation of undefined outputs.',
 'A lookup table gives one value for every allowed key. Some codomain values may never occur. The comparison explains total, single-valued functions; a general relation can associate one input with several outputs.',
 [sets,ml('Mathlib/Data/Set/Defs.lean','43–81','Set, membership, set-builder notation and extensionality.')],
 ['Corrected the old analogy that described an ordering as a vending machine dispensing pairs; an ordering is a relation and generally is not a function.'])

write('injective-surjective',
 r'A function is injective if $f(x)=f(y)$ implies $x=y$, surjective if every codomain value is attained, and bijective if it has both properties. A bijection has an inverse function.',
 'These are properties of the specified domain and codomain. A set-theoretic inverse need not preserve continuity, linear structure or norms without additional assumptions. Operator resolvents use a suitable bounded inverse, so bijectivity alone is not the whole analytic condition.',
 'Injectivity means no two keys lead to the same value; surjectivity means no target value is missed. Together they let the lookup be reversed uniquely, without by themselves saying how continuous that reversal is.',
 [sets,ml('Mathlib/Logic/Function/Defs.lean','52–61','Bijective is the conjunction of Injective and Surjective.')],
 ['Definition retained in substance; replaced an unrelated project-context source with direct function documentation.'])

write('vector-space',
 r'A vector space over a field has vector addition and scalar multiplication satisfying associativity, distributivity, additive-inverse and identity laws. In an algebraic basis, each vector has a unique finite linear expansion.',
 'Mathlib expresses a vector space through a field, an additive commutative group and a Module instance. The Module abstraction also covers semiring scalars and additive monoids; that broader generality is not itself a vector space. An inner product and completeness are further structures.',
 'Vectors can be added and rescaled consistently. Coordinate arrows are useful once a basis is chosen, but the vector-space axioms alone do not assign lengths or angles.',
 [ml('Mathlib/Algebra/Module/Defs.lean','46–77','Module laws and generality beyond vector spaces.'),ml('Mathlib/Analysis/InnerProductSpace/PiL2.lean','374–390','Additional inner-product and finite-coordinate structure of an orthonormal basis.')],
 ['Added the field restriction and distinguished a vector space from the more general Module class; removed unsupported project-context citation.'])

write('complex-numbers',
 r'A complex number is $z=a+bi$ with real $a,b$ and $i^2=-1$. Its conjugate is $a-bi$, and its squared modulus is $a^2+b^2$. Addition and multiplication extend real arithmetic to this two-dimensional real plane.',
 'Mathlib represents Complex using real and imaginary parts. Quantum amplitudes use this arithmetic, but a probability interpretation requires a normalized state and a specified measurement; the modulus of an arbitrary complex number need not be at most one.',
 'Multiplication by $i$ rotates the complex plane by a quarter turn. Length and phase are useful pictures for nonzero numbers; zero has no uniquely defined phase.',
 [ml('Mathlib/Data/Complex/Basic.lean','27–52; 456–488','Complex as two real components, conjugation and normSq.')],
 ['Qualified the former unconditional identification of an arbitrary amplitude squared with a probability; identified the zero-phase limitation of the clock-hand analogy.'])

write('matrix',
 r'An $m\times n$ matrix is an array of scalars. Over a field, after choosing bases, it represents a linear map from an $n$-dimensional vector space to an $m$-dimensional one. Matrix multiplication represents composition in the corresponding order.',
 'Mathlib’s Matrix row column R uses arbitrary index types; the ordinary finite-matrix algebra requires finite indices for its sums. A square matrix need not be diagonalizable, and an infinite array does not automatically define an everywhere-defined bounded operator on a Hilbert space.',
 'Each column records the image of one chosen input basis vector. Multiplying by coordinates combines those column vectors. This finite recipe does not settle convergence or domains for an infinite matrix.',
 [ml('Mathlib/LinearAlgebra/Matrix/Defs.lean','38–90','Matrix indexing and distinction between matrix and pointwise function multiplication.'),ml('Mathlib/Algebra/Module/LinearMap/Defs.lean','72–100','Linear maps and their additive/scalar laws.')],
 ['Added finiteness and domain limits; removed the suggestion that diagonalization is available for every square matrix.'])

write('linear-operator',
 r'A linear operator preserves addition and scalar multiplication: $T(ax+by)=aT(x)+bT(y)$. For an unbounded operator, this identity is required on its specified linear domain.',
 'An ordinary LinearMap is algebraic data; continuity and a uniform norm bound are additional conditions. An unbounded-operator declaration includes domain information, which is essential to adjoints and self-adjointness. Source inspection for this entry does not certify the axiom closure of any PhysProof module.',
 'In finite coordinates a linear operator is determined by the images of basis vectors. It preserves linear combinations, but it can collapse directions; it need not be an invertible deformation of a sheet.',
 [ml('Mathlib/Algebra/Module/LinearMap/Defs.lean','72–100','Addition and scalar preservation, bundled LinearMap and semilinear generality.')],
 ['Removed a sorry/axiom-free assertion based on text search of Adjoint.lean. Corrected the geometric analogy to permit noninvertible maps and distinguish algebraic linearity from analytic boundedness.'])

write('determinant',
 r'The determinant assigns a scalar to a finite square matrix by an alternating multilinear expression in its rows. It satisfies $\det(AB)=\det(A)\det(B)$. Over a field, a matrix is invertible exactly when its determinant is nonzero.',
 'Over a commutative ring the correct general condition is that the determinant is a unit, not merely nonzero. The determinant of a complex matrix may be complex; a signed real-volume interpretation uses real coordinates and orientation conventions.',
 'For a real diagonal matrix, the determinant multiplies the factors applied along the coordinate directions. A zero factor collapses a direction and makes the matrix singular. This example does not turn a complex determinant into a signed real volume.',
 [ml('Mathlib/LinearAlgebra/Matrix/Determinant/Basic.lean','48–76; det_mul','Alternating determinant, Leibniz formula, diagonal product and multiplicativity.'),ml('Mathlib/LinearAlgebra/Matrix/NonsingularInverse.lean','120–132','Invertibility iff the determinant is a unit.')],
 ['Added the ring-versus-field invertibility condition; retained the real/complex interpretation limit.'])

write('eigenvalue-eigenvector',
 r'For a linear operator $T$, an eigenvector is a nonzero vector $v$ satisfying $Tv=\lambda v$; the scalar $\lambda$ is its eigenvalue. For an operator with a restricted domain, $v$ must belong to that domain.',
 'Eigenvalues describe point spectrum. Infinite-dimensional spectra can also contain values with no eigenvectors, so a list of eigenvalues does not generally describe all spectral behavior. In quantum theory, connecting the operator to an observable requires the measurement model and the relevant self-adjoint realization.',
 'An eigenvector spans a direction preserved by the operator up to scalar multiplication. The scalar can be negative, zero or complex; the picture need not mean stretching forward along a real arrow.',
 [ml('Mathlib/LinearAlgebra/Eigenspace/Basic.lean','400–451','Eigenspace, nonzero eigenvector condition and eigenvalue definition.'),local('PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean','mulLp_hasEigenvalue and point-spectrum discussion','The project distinguishes symbol-range eigenvalues from closure-of-range spectrum.')],
 ['Made the nonzero/domain requirements explicit and corrected the direction analogy for zero and complex eigenvalues; kept point spectrum separate from the full spectrum.'])

write('matrix-diagonalization',
 r'A finite square matrix is diagonalizable over its scalar field when there is a basis of eigenvectors, equivalently when a change of basis makes its matrix diagonal. A real symmetric or complex Hermitian matrix has an orthonormal eigenbasis with real eigenvalues.',
 'Diagonalizability depends on the scalar field and is not automatic for arbitrary matrices. The finite-dimensional orthonormal-basis result does not assert that every infinite-dimensional self-adjoint operator has an eigenvector basis.',
 'Choosing eigenvectors as coordinates makes the transformation act separately on each coordinate. Such a coordinate choice exists under the stated hypotheses; a general matrix can fail to provide enough eigenvectors.',
 [ml('Mathlib/Analysis/InnerProductSpace/Spectrum.lean','18–40; 274–325','Finite-dimensional symmetric-operator eigenvalues and orthonormal eigenvector basis.')],
 ['Retained the finite/infinite distinction and supplied the exact finite-dimensional source rather than a project overview.'])

write('trace',
 r'The trace of a finite square matrix is the sum of its diagonal entries. Over a commutative field, $\operatorname{tr}(AB)=\operatorname{tr}(BA)$ whenever both products make sense, which gives invariance under change of basis.',
 'For a complex finite matrix, its trace also equals the sum of eigenvalues counted with algebraic multiplicity. Infinite-dimensional operators require additional conditions such as trace class for an ordinary finite trace; summing arbitrary diagonal entries is not automatically justified. This review records the finite-matrix definition and cyclic identity, not a general trace-class construction.',
 'Add the diagonal entries after choosing a basis. A different basis changes those entries but not their sum. That finite-dimensional invariance does not license an unqualified infinite sum.',
 [ml('Mathlib/LinearAlgebra/Matrix/Trace.lean','36–52; 150–162','Finite trace definition, diagonal case and trace_mul_comm.'),ml('Mathlib/LinearAlgebra/Matrix/Charpoly/Eigs.lean','65–99','Trace equals characteristic-polynomial roots counted with multiplicity when it splits; algebraically closed specialization.')],
 ['Specified finite dimension, commutative scalars and eigenvalue multiplicity; removed unverified applications to entropy and Killing forms from this definition.'])

write('orthonormal-basis',
 r'An algebraic basis gives unique finite linear expansions. An orthonormal family has $\langle e_i,e_j\rangle=\delta_{ij}$. A Hilbert basis is a complete orthonormal family: each vector is the norm-convergent sum $x=\sum_i\langle e_i,x\rangle e_i$, using the convention linear in the second slot.',
 'Mathlib distinguishes finite OrthonormalBasis from HilbertBasis, which identifies the space isometrically with square-summable coefficients indexed by the basis. The index set need not be countable; countability follows under suitable separability assumptions. A Hilbert basis generally is not an algebraic basis.',
 'Perpendicular unit directions give coordinates by inner products. In finite dimensions the expansion is finite; in a Hilbert basis it can require a convergent infinite sum. Confusing these two meanings of basis loses a necessary convergence condition.',
 [ml('Mathlib/Analysis/InnerProductSpace/PiL2.lean','374–390','Finite OrthonormalBasis as a linear isometry to Euclidean space.'),ml('Mathlib/Analysis/InnerProductSpace/l2Space.lean','365–431','HilbertBasis, square-summable representation, coefficients and HasSum expansion.')],
 ['Separated algebraic basis from complete orthonormal family; clarified indexed l2 rather than implicitly countable sequences and fixed the inner-product convention.'])

write('inner-product',
 r'An inner product is a positive-definite scalar-valued form with conjugate symmetry and linearity in one slot. With Mathlib’s complex convention it is conjugate-linear in the first slot and linear in the second. The induced norm satisfies $\|x\|^2=\langle x,x\rangle$, and $x,y$ are orthogonal when $\langle x,y\rangle=0$.',
 'An ordinary inner product is positive definite: zero squared norm implies the vector is zero. Mathlib’s most general InnerProductSpace class permits a seminormed ambient group; separation comes from the stronger normed-space assumptions in standard Hilbert-space uses. Completeness is an additional requirement. No module axiom-closure claim follows from this definition.',
 'For real vectors the inner product combines lengths with the angle between them. For complex vectors it also carries phase information, so a literal angle or flashlight-overlap picture captures only part of the structure.',
 [ml('Mathlib/Analysis/InnerProductSpace/Defs.lean','94–143','Inner-product axioms, conjugate-linear first slot and seminormed generality.')],
 ['Removed grep-based axiom/sorry-free claims; added definiteness, Mathlib’s convention and its seminormed generality; qualified the real-angle analogy.'])

print('batch01:12 directly reviewed entries written')

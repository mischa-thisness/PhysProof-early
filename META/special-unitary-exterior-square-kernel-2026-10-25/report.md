# Exact kernel of the SU(4) exterior-square action

The actual homomorphism `SpecialUnitaryExteriorSquareAction.exteriorSquareAction`
now has a proved exact kernel: its value at `U` is identity if and only if
`U = 1` or `U = negativeIdentity`. The two kernel elements are proved distinct,
and the actual central element `quarterIdentity = iI` is excluded. This is a
construction theorem for the reviewed concrete map; no existing axiom is removed.

The new leaf is `PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareKernel.lean`.
It depends exactly on reviewed predecessor `0c0def7949d44d5a70547da1a969625df3c76dd5`.
All 2,291 existing tracked Lean files and the pinned configuration remain unchanged.
The integrator should add the leaf import after the exterior-square action import.

## Mathematical argument

Identity of the real action implies that every vector `embed z` is fixed by the
complex second compound. An explicit formula expresses any complex wedge vector
as `embed z + i • embed u`; complex linearity therefore earns `compound U.val = I`.
This bridge does not assume the real subspace spans complex-linearly without proof.

A stronger purely matrix theorem then applies to an arbitrary complex four-by-four
matrix `A`. For each off-diagonal entry, three of the known second minors give the
Cramer identity forcing that entry to zero. Four diagonal minor equations yield
`a*b = a*c = a*d = b*c = 1`, and a polynomial combination yields `a*a = 1`.
Thus all four diagonal entries share the same sign. Subtype extensionality returns
the exact two native SU(4) elements. The reverse direction uses the previously
proved action of negative identity, and the `iI` control uses its actual `-I₆` image.

## Validation

Final attempt 06 passed `bash scripts/lake-build.sh
PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareKernel` with 8,278 jobs,
24 seconds for the new leaf and 29.665 seconds wrapper time. All 11 strict
`assert_pure_kernel` guards passed. Four printed closures contain only
`propext`, `Classical.choice`, and `Quot.sound`. Three concrete inline examples
instantiate identity, negative identity, and the excluded quarter identity.

The final source has no warnings or errors. The log retains 221 inherited warnings
from dependency replay and has no PANIC lines. All four scoped structural scans
(conditional form, axiom discharge, vacuous exfalso, unused hypotheses) returned
zero findings. The source has no admission, new axiom, native decision, or changed
proof-limit option. Exact source, raw logs, attempt snapshots, toolchain pins and
preservation hashes are bound in [validation.json](validation.json).

Six attempts are retained. Attempt 01 used 36 coordinate simplifications, left
finite-vector notation unreduced, and reached the existing heartbeat limit.
Attempt 02 replaced that with the six-coordinate decomposition but still had
normalization and coercion failures. Attempt 03 closed the decomposition and
coercion issues. Attempt 04 made each minor explicit and left only two forms of
the same finite index in each polynomial goal. Attempt 05 normalized those goals
and passed; attempt 06 removed minor linter warnings and added inline controls.
None of the failed attempts is counted as a proof or a mathematical refutation.

This is a targeted local build against copied private dependency artifacts.
It is not an independent kernel replay or a clean compilation of every dependency.
Root integration, full build, and publication are separate obligations. The worker
has not edited `PhysProof.lean` or canonical generated stores.

## In plain language

The six-dimensional action records the oriented areas made by pairs of four
complex directions. If every such area is unchanged, the original transformation
can only preserve every direction or reverse all four together. A quarter-turn of
all four directions changes those areas, so it remains detectable. Analogy
confidence: 95/100; the actual proof uses a real fixed subspace inside six complex
wedge coordinates, which the geometric shorthand suppresses.

## Next decision

Use this exact kernel in a separately claimed Spin(6) lift. That next task must
construct the pointed lift from the existing simply connected SU(4), earn its
homomorphism law and the image of `-I₄` using the balanced circle, then prove
injectivity. SO(6) surjectivity, a full SU(4)-Spin(6) equivalence, the Pati-Salam
quotient embedding, and replacement of old GUT maps remain outside this leaf.

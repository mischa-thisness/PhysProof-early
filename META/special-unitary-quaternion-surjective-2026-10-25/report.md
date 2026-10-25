# Native quaternion action surjectivity and quotient

The existing continuous native SU(2) × SU(2) action is now proved surjective onto the actual SO(4) matrix group. Its quotient by the earned two-element diagonal-sign kernel is constructed as a group equivalence and a homeomorphism with the same underlying map.

This worker submission is based on exact reviewed predecessor `aa32f753429cb6e3909cd159c329ae630e5b166f`, the quaternion-action task. It changes only the new leaf and this META directory. Assigned session remains 1015. All 2,284 preexisting tracked Lean files are byte-identical to the baseline, including the actual action, SU2Sphere, SOConnectivity, Spin and original GUT maps. This is a dependency worktree, not a claim about current canonical source, integration or publication.

## Mathematics and controls

For arbitrary quaternion coordinates, the proof first establishes
`u * conj(x) * u = 2⟨u,x⟩u − ‖u‖²x`. A nonzero reflection normal is normalized to the actual unit sphere; normalization preserves its line. Thus the actual hyperplane reflection is `x ↦ −u * conj(x) * u`.

For normalized normals `u,v`, the native SU(2) parameters corresponding to `(u*v⁻¹,u⁻¹*v)` act by the specified pair of hyperplane reflections. Every actual SO(4) matrix is a product of an even number of reflections by the existing Cartan–Dieudonné factorization. Applying that theorem to the action's range proves `quaternionAction_surjective` without an image-membership premise.

The quotient subgroup is explicitly characterized by `mem_kernel_iff` as exactly `(1,1)` and `(negativeIdentity,negativeIdentity)`. `quotientEquiv` is induced by the actual action. Its continuity descends through the quotient topology. Compactness transfers from the historical SU(2) matrix subtype through the existing native homeomorphism; the native product and its quotient are compact. The actual SO(4) subtype is Hausdorff. These earned facts upgrade the same group equivalence to `quotientHomeomorph`, whose multiplication law is also exported.

Controls prove that a single nonzero reflection is excluded by determinant one; the explicit coordinate half-turn acts as `(x₀,x₁,x₂,x₃) ↦ (−x₀,−x₁,x₂,x₃)`, is nonidentity, and has the actual reflection-parameter preimage. The diagonal negative pair is the identity quotient class, while each individual negative sign remains nonidentity. The two individual signs are not asserted to be distinct quotient classes.

## Validation and attempts

`LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSurjective` passed on exact final source: 8,277 jobs, 19 strict `assert_pure_kernel` guards, four complete axiom prints using only `propext`, `Classical.choice`, and `Quot.sound`. The final leaf has zero warnings; the incremental dependency replay includes 206 inherited warnings. No PANIC occurred. The private writable `.lake` was reflinked from the fixed predecessor and has distinct artifact inodes. This is targeted incremental validation, not a full integration build or independent clean replay.

All three attempted sources and complete logs remain private at the hashed paths in `validation.json`. Attempt 1 exposed scalar-inner-product simplification, matrix rewrite direction, explicit topology-instance and subtype-coercion errors. Attempt 2 fixed topology and controls but retained the coordinate expansion and quaternion composition simplification errors. Attempt 3 gave an explicit scalar sum, the correct conjugation involution lemma and `toLp/ofLp` cancellation; it passed without changing statements or relaxing checks. Guards rejected every failed dependency during the earlier attempts.

Eight bounded honesty scanners reported zero findings. They scan the exact leaf copy: the degenerate-witness registry is absent there; the conclusion-to-axiom scanner sees zero local axioms; orphan-premise scanning skips two external symbol classes. These lexical checks complement the strict dependency guards and are not a global catalogue claim. Complete outputs are retained in `scans.json`.

## Remaining boundary

The result identifies the vector-action quotient. It does not construct a Clifford lift, identify either individual sign with the Spin(4) kernel element, or prove an SU(2) × SU(2) to Spin(4) equivalence. The SU(4)/Spin(6) construction and the full corrected GUT commuting diagram remain separate. Existing axioms and original map conventions are unchanged. Integration, full-root build and publication belong to the named integrator.

# Actual quaternion identification with Spin(4)

The native SU(2) × SU(2) quaternion action now lifts to the actual Euclidean Clifford Spin(4), and the lift is proved to be a group equivalence and a homeomorphism. The diagonal negative pair is explicitly identified with the Clifford scalar minusOne through a computed continuous circle. The sign is not inferred from the vector-action kernel.

## Exact source and ownership

The managed worktree began at reviewed quaternion-surjectivity SHA `215e344e88114a74b99c8e5f6fad0faf311eee87`. Under the explicit coordinator instruction, it merged reviewed SHA `95b55fbb8d5efc62c81a9f35ec93e05341f1917e`, which supplies the separately constructed actual Spin covering and native SU topology/lift modules. The conflict-free, signed dependency merge is `32b601ec77f2ef742aaae48aaeea46e06a50093b`; this is the proof baseline. The atomic claim was acquired before the dependency merge and authored source writes, and covers only this new leaf and its META directory. Assigned session remains 1015.

The merge adds exactly four reviewed dependency leaves and their existing META records; it does not resolve or edit any existing source. Every Lean file in the 215e344 parent is preserved, and all four newly imported dependency leaf blobs match 95b55 exactly. Comparing the entire older 95b55 tree to the merge shows only its preexisting differences from the 215e344 parent in `PhysProof.lean` and `Spin10Model.lean`; neither file was changed by this task. All 2,289 tracked Lean files in the combined baseline remain byte-identical. The new proof commit changes only the claimed new leaf and META.

## Construction and decisive sign

The native SU(2) factors have earned simple connectivity and local path connectedness. Their product therefore admits a unique continuous lift of the actual quaternion SO(4) action through the existing Spin covering, fixing identity. Covering uniqueness applied to translates proves the multiplication law, defining `quaternionSpinLift` without assuming injectivity.

The diagonal native quaternion circle is `q(t) = (cos t + i sin t, cos t + i sin t)`. Its earned vector action fixes the real and i coordinates and rotates the j,k plane by positive angle 2t. Independently, `spinCircle t` is the actual Clifford product of the positive unit vectors `e₂` and `cos(t)e₂ − sin(t)e₃`. The proof checks its unit norm, continuity, identity at zero, and its full Clifford vector action with that same positive double-angle convention. A coordinate polarization lemma reduces the action calculation to polynomial identities and `cos²t + sin²t = 1`.

Covering uniqueness over the connected real line identifies the entire lifted diagonal circle with this explicit Clifford circle. At π, direct Clifford multiplication gives `e₂(−e₂) = −1`. Consequently `quaternionSpinLift_diagonal_negative` proves that the diagonal negative pair maps to the actual `minusOne (0 : Fin 4)`. This endpoint is established before either bijectivity theorem.

An element in the lift kernel projects into the earned two-point quaternion-action kernel. The diagonal negative possibility is excluded by its computed nonidentity Clifford sign, proving injectivity. Given any Spin element, SO(4) action surjectivity supplies a source pair with its projected action. The actual Spin fiber has two points; multiplying the source pair by the diagonal negative pair reaches the other point. This proves surjectivity. `quaternionSpinEquiv` bundles the group equivalence. Compactness of the native source and the existing Hausdorff Clifford topology yield `quaternionSpinHomeomorph` with the same underlying map and an exported multiplication law.

## Controls and validation

The diagonal sign is proved nonidentity in Spin while invisible to vectors. Both individual negative factors remain nonidentity. The native Pauli lift sends the real quaternion axis to the first imaginary axis. The explicit nonidentity SO coordinate half-turn has an actual nonidentity Spin lift.

`LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSpinLift` passed on final source: 8,310 jobs, 23 strict guards and six complete axiom reports using only `propext`, `Classical.choice`, and `Quot.sound`. There are five leaf warnings for unused simplifier arguments; no checks were disabled. Inherited dependency warnings are separately counted in the receipt. No PANIC occurred. This uses a private writable reflink cache seeded from the fixed surjectivity checkout, and is targeted incremental validation rather than an independent clean replay or full-root build.

Both raw attempted sources and complete logs are preserved at source-bound hashed paths in `validation.json`. Attempt 1 earned the pointed lift, multiplication/projection, continuity and Pauli control, but failed vector-notation simplification, finite-coordinate equality reduction, the nested polarization calculation, and a subgroup lemma name. Attempt 2 replaced that expansion with an explicit coordinate-polarization theorem, supplied the coordinate reductions and proved the bottom-kernel inclusion directly; the original endpoint statements then passed. The strict guards rejected failed proof dependencies on the first attempt.

Eight bounded honesty scans report zero findings. They inspect only an exact source copy; the degenerate-witness registry is absent there, the conclusion-to-axiom scanner sees no local axioms, and the orphan-premise scanner skips six data-alias premises. These lexical checks complement the full strict proof-dependency guards.

## Remaining boundary

This earns the actual SU(2) × SU(2) to Spin(4) identification, including the diagonal central sign needed by a later block construction. It does not construct SU(4) to Spin(6), compose the full Pati–Salam Spin(10) map, or prove the corrected full GUT diagram. Original maps, axioms and foreign files remain unchanged. Canonical integration, full-root validation and publication remain the named integrator's responsibility.

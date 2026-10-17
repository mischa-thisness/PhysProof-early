# Independent review

Reviewer: Codex root agent `/root`, read-only inspection on 2026-10-17 before signing. PASS, no actionable correctness issues.

Frozen source hashes:

- `PhysProof/Physics/Quantum/GHZBipartitionMap.lean`: `0633c765a3003d359c99092d4c1b340a00818174e5e37a6df431a1f665469f15`
- `PhysProof/Validation/QuantumInfo/GHZBipartitionBridge.lean`: `c1756158b13495e49f5c7ce4e77ab38dba19e4a5e745dd355ab7a5a0d3d8b4f0`

Reviewed: explicit assignment equivalence, tensor-basis isometry, computed GHZ image, orthonormal restrictions for nonempty proper subsets, finite mixture bound using the derived map/target, normalized heterogeneous-cut mixture, GHZ self-fidelity/non-product statement, empty-cut fidelity-one product, and six-qubit A interval exclusion. The density-matrix equivalence, statistical calibration and B-setting limitations are explicit. No source changes were requested.

Targeted wrapper passed 8,350 jobs and full root plus explicit bridge passed 9,082 jobs. This record does not elevate those incremental builds to cache-free kernel replay or hosted CI.

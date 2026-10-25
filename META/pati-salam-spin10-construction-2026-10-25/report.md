# Actual Pati-Salam quotient in Spin(10)

The existing native product SU(4) × SU(2) × SU(2) now has an explicit continuous homomorphism into the genuine Clifford Spin(10). Its kernel is exactly identity and the simultaneous sign (-I4, -I2, -I2). The quotient by the explicitly named cyclic sign subgroup therefore has an injective continuous homomorphism that is a closed embedding.

The construction composes the accepted actual SU(4) → Spin(6) lift, the actual SU(2)² → Spin(4) map, and the actual Spin block map. It proves the full vector action on the six- and four-dimensional coordinate blocks. Matching block signs cancel; either whole-block sign maps to genuine Clifford minus-one; each individual weak sign survives. The SU(4) central quarter-turn reverses the six-block, fixes the four-block, and defines a nonidentity quotient class. The earned hypercharge candidate betaPlus, composed with this actual map, has exactly the existing SU(5) map inclSM's kernel.

## Scope and preserved interfaces

Only the new construction leaf and this task's metadata are changed. All 2,293 existing tracked Lean sources and the four baseline configuration files match their starting hashes. The exact base is b87b00846f455afcf2b5eb6586c430f761b3d8d4, the accepted SU(4) Spin lift; all other required maps are ancestors, so no dependency merges were needed. Architecture rules were read before the Physics-to-Algebra imports.

The old opaque PatiSalamSpinIsomorphismHolds proposition and all original GUT axioms remain unchanged. This concrete construction is not an automatic proof of an uninterpreted proposition. It does not establish SO(6) surjectivity, a full SU(4)–Spin(6) equivalence, or a Standard Model commuting diagram. The composite-kernel bridge is a proved compatibility result, not a claim that the old incompatible diagram now commutes.

## Validation

Final attempt 03 passed `bash scripts/lake-build.sh PhysProof.Physics.GUT.PatiSalamSpin10Construction`: 8,322 jobs, 17.783 seconds wrapper time, 13 seconds reported for the new leaf. The source is 258 lines with SHA256 8891e0d722f3385caef537e3ba9b26fada78a9da6a783166b604bd8e8353ea4c. The final raw log is `/home/mischa/.codex/task-artifacts/axiom-loop-2026-10-23/patisalam-spin10/attempt-03.log`, SHA256 9bbacc3735605c6e802c0ff53c9105ea5885ffa33c2560e190c53c828d535390.

All 23 explicit strict declaration guards passed. All six complete printed axiom closures contain only propext, Classical.choice, and Quot.sound. The new leaf has zero warnings, errors, or compiler PANIC diagnostics. All eight scoped heuristic scans returned zero findings. The session 1015 continuity check returned ok. The private cache uses distinct inodes; builds used LAKE_NO_EMIT=1 and two Lean threads.

The raw dependency log retains 631 inherited warnings, including preexisting `sorry` warnings at Geometry/FiberBundle/Connection.lean:1598 and :1620. It also replays five compiler PANIC headers from the cached info diagnostic at GeorgiGlashow.lean:512. The unchanged cached GeorgiGlashow trace matches the accepted predecessor's private cache byte-for-byte, SHA256 44cfb02f67d5a02826f493ba64a661ffb51612a98f0dba51bfddf47e2041a344; the source is unchanged. The wrapper nevertheless reports successful completion, and no new export depends on nonstandard axioms. This is not an assertion that the complete imported environment is admission-free or that the entire raw log is PANIC-free. It is a targeted local build with inherited dependency artifacts, not a clean rebuild or independent kernel replay.

Attempts 01 and 02 remain preserved with exact source/log hashes. Attempt 01 exposed the predecessor's private sign helper and two API/elaboration details; attempt 02 left one matrix-negation simplification in the quarter-turn control. Neither failed attempt is presented as proof evidence. The final source and receipts supersede them.

The worker submits a fixed signed branch after independent source and raw-evidence review. Canonical integration, full build, and publication remain with the root integrator.

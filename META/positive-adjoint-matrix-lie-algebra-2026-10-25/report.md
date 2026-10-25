# Positive adjoints and nondegenerate Killing form

The new generic leaf proves that a finite real matrix Lie subalgebra closed under the adjoint for a positive Gram matrix has Killing-form radical equal to its center. An explicit zero-center hypothesis therefore implies a nondegenerate Killing form and semisimplicity. The zero-center premise is not assumed away or inferred from adjoint stability.

## Construction and controls

For positive Q, the form H(A,B) = tr(Q⁻¹ Aᵀ Q B) is identified with the matrix-vector quadratic form for Q⁻¹ ⊗ Q. Positive definiteness of both factors establishes genuine positivity of H on every nonzero matrix. This uses both weights; the one-sided matrix inner-product construction would not supply the needed adjoint formula.

The form restricts to a locally constructed inner-product core on the Lie subalgebra. Trace cyclicity and the actual Gram adjoint give H([A,X],Y) = H(X,[A†,Y]). For an orthonormal basis b, the trace of ad(A†) composed with ad(A) is the sum of H([A,bᵢ],[A,bᵢ]). If A belongs to the Killing orthogonal complement of the whole algebra, this sum is zero. Every nonnegative term is zero, the brackets vanish on the basis, and ad(A)=0. The converse follows because a central element has zero adjoint action. Thus the exact equality proved is `LieIdeal.killingCompl ℝ L ⊤ = LieAlgebra.center ℝ L`; it is not a statement about the solvable radical.

The positive control is the actual trace-zero 2×2 real matrix Lie algebra. Its center is proved zero by commuting with the explicit raising and lowering matrices and using the trace-zero equation. Transposition preserves it for Q=I; the generic theorem yields semisimplicity, and the raising matrix witnesses a nonzero element. The negative control uses all 2×2 matrices: H(I,I)=2, while I is a nonzero central element in the kernel of the Killing form, so this algebra is not `IsKilling`. This verifies that positivity alone does not justify removing the center hypothesis.

## Scope and ownership

Task `positive-adjoint-matrix-lie-algebra-2026-10-25`, worker Codex positive adjoint worker, assigned session 1023. The exact predecessor is `a245de3fabb55959e894299680ff36212c011d95`, the signed reviewed E8 contravariant-form construction designated by the root integrator for the next actual application. The generic source imports only Mathlib and the strict kernel guard. Only `PhysProof/Algebra/LieGroup/PositiveAdjointMatrixLieAlgebra.lean` and this META directory were claimed before writing, in a new ordinary isolated worktree after path, branch and claim-overlap checks. The read-only app inventory did not return; no managed creation was requested or left pending. The private cache is a reflink copy with distinct inodes.

All 2331 preexisting tracked Lean files and four build configuration files remain unchanged. The complete original baseline is retained externally and as a byte-preserving gzip in this package. The actual E8 center, its application to this result, Lie-algebra dimension, compact real form and compact group remain separate tasks. No original axiom or interface is changed.

## Validation and limits

Final attempt 08 passes the required wrapper target: 2716 jobs in 7.773 seconds, 6.1 seconds reported for the leaf. All 25 public exports have active strict kernel guards. Six complete printed axiom closures contain only propext, Classical.choice and Quot.sound. The final raw log has no warnings, errors or PANIC headers. All eight scoped advisory scans report zero findings; these heuristics supplement source review and strict guards.

All eight attempts retain original source snapshots and raw logs, with tracked snapshots and byte-preserving compressed logs. Earlier failures record section-variable binding, trace namespace and cyclic-order normalization, the algebra/norm instance diamond solved by constructing the norm locally from the core, and finite-coordinate normalization in the concrete control. No failed attempt is presented as successful validation.

Every build inherited CPU affinity to cores 20 and 21 before launching the unchanged wrapper, with LAKE_NO_EMIT=1 and explicit worker/session identity. LEAN_NUM_THREADS=2 was also set; it is not claimed to impose an internal operating-system thread count.

The exact historical dependency base lacks the authored coordinator capsule for session 1023, so the session-record check reports that absence. Its raw result is retained, and the owned outcome records the worker's result and reflection. This is a targeted private incremental build with inherited dependency artifacts. It is not an independent clean kernel replay, integrated build, lifecycle completion or publication. Those gates remain with the root integrator.

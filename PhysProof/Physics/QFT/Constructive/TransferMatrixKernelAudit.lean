/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: transfer_matrix_kernel_audit
label: Transfer-matrix path-β pure-kernel certificate
phase: 8
difficulty: easy
blocks:
blockedBy: transfer_matrix
desc: A build-gated certificate that the transfer-matrix square-root path-β lemmas rest on Lean's three standard axioms alone — no spectral-theorem axiom, no sorry. Locks the Yang-Mills property surface a future Mathlib-CFC retirement must preserve.
relevance: The path-β lemmas extract structural content from TransferMatrixSquareRootProperty as a hypothesis, deliberately NOT invoking the axiomatized spectral theorem, so that an honest discharge of that axiom leaves them intact. assert_pure_kernel turns "axiom-free at the kernel level" from a docstring into a compile-time invariant on the mass-gap road.
ref: PhysProof/Util/AssertPureKernel.lean, TransferMatrix.lean
links:
  - de Moura & Ullrich, The Lean 4 Theorem Prover and Programming Language, CADE 28 (2021) | https://doi.org/10.1007/978-3-030-79876-5_37 | paper
integrity: 100
findings: 0
contagion: 0
---
# Transfer-matrix path-β pure-kernel certificate

A build-gated certificate that the path-β transfer-matrix square-root lemmas
rest only on Lean's three standard axioms.
-/

/- NARRATIVE
The path-β lemmas (session 346 Stream D) extract consequences from
`TransferMatrixSquareRootProperty` taken as a hypothesis — double application,
composition, idempotency, pointwise factorisation — without ever reaching for
the axiomatized spectral theorem. Their docstrings call them "sorry-free +
axiom-free at the kernel level." This file makes that a build-gated invariant:
`assert_pure_kernel` fails compilation if any of them ever transitively acquires
a project axiom, a Mathlib-debt axiom, or a `sorry`.

This is structurally important for the Yang-Mills road. The comment in
`TransferMatrix.lean` notes these "form the stable property surface a future
Mathlib-CFC retirement must preserve." Locking the surface mechanically means a
future refactor of the spectral layer cannot silently contaminate the
property-only consequences without the build noticing.
-/

import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Util.AssertPureKernel

open PhysProof.Constructive

assert_pure_kernel transferMatrix_squareRoot_double_application
assert_pure_kernel transferMatrix_squareRoot_comp_eq
assert_pure_kernel transferMatrix_squareRoot_zero_case
assert_pure_kernel transferMatrix_squareRoot_idempotent_iff
assert_pure_kernel transferMatrix_squareRoot_via_T_squared
assert_pure_kernel transferMatrix_squareRoot_extract_spec
assert_pure_kernel transferMatrix_squareRoot_pointwise_factor
assert_pure_kernel transferMatrix_squareRoot_extract_comp_eq

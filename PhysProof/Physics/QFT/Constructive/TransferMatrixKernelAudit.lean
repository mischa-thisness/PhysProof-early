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

/- PLAIN
Think of a food-safety inspector who re-tests a recipe on every single batch and **bounces it the instant any ingredient outside the three approved ones shows up**. This file is exactly that automated check for eight building-block results about a physics operator: every time the project is rebuilt, it re-verifies that they trace back only to three permitted foundational rules of logic — no shortcuts, no unfinished steps. The **pure-kernel certificate** isn't a stamp printed once and trusted; the machine re-checks it on each rebuild, so no future change can quietly slip a forbidden ingredient in.
confidence: 70
breaks: The gate-and-sieve shows three-approved-vs-bounced and re-run-on-every-build, but can't depict what an axiom actually is, the literal count of eight lemmas, or why resting on plain classical logic instead of the axiomatized spectral theorem is the specific honesty win on the Yang-Mills road.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 15 8 A 7 7 0 1 1 9.6 11.2" stroke="var(--text2)"/>
  <line x1="9.6" y1="11.2" x2="7.6" y2="9.2" stroke="var(--text2)"/>
  <line x1="9.6" y1="11.2" x2="12.4" y2="9.4" stroke="var(--text2)"/>
  <rect x="14" y="44" width="52" height="6" rx="1.5" stroke="var(--green)"/>
  <line x1="26" y1="40" x2="26" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="40" y1="40" x2="40" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="54" y1="40" x2="54" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="34" cy="38" r="4" stroke="var(--red)"/>
  <line x1="31" y1="35" x2="37" y2="41" stroke="var(--red)"/>
  <polyline points="32,66 37,72 49,60" stroke="var(--green)" stroke-width="2.4"/>
</svg>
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

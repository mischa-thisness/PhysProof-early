/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: connection_kernel_audit
label: Horizontal-lift pure-kernel certificate
phase: 2
difficulty: easy
blocks:
blockedBy: connection
desc: A build-gated certificate that the horizontal-lift structural theorems (horizontality, gauge-equivariance, zero-lift) rest on Lean's three standard axioms alone — no dependence on the ODE-existence sorry or the smoothness placeholder axiom they sit beside.
relevance: Connection.lean contains the horizontalLift_exists sorry (ODE theory) and the LieAlgValued1FormIsSmooth placeholder axiom. The structural lift lemmas, by contrast, are pure algebra of the connection form and so are pure-kernel. assert_pure_kernel pins that separation: a future edit that accidentally routes them through the sorry/axiom breaks the build.
ref: PhysProof/Util/AssertPureKernel.lean, Connection.lean
links:
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I, Ch. II | https://doi.org/10.1002/9781118788561 | source
integrity: 100
findings: 0
contagion: 0
---
# Horizontal-lift pure-kernel certificate

A build-gated certificate that the horizontal-lift structural theorems rest
only on Lean's three standard axioms.
-/

/- NARRATIVE
`Connection.lean` mixes a hard analytic gap (`horizontalLift_exists`, sorry'd —
needs parallel-transport ODE theory) and a smoothness placeholder axiom
(`LieAlgValued1FormIsSmooth.placeholder`) with purely algebraic structural
lemmas about the horizontal lift: that it is horizontal (`ω` kills it), that it
is gauge-equivariant in coordinates, and that the lift of the zero tangent is
zero. Those three are pure algebra of the connection form — they do not touch
the ODE sorry or the smoothness axiom.

This certificate pins that separation. Each `assert_pure_kernel` fails the
build if the named structural lemma ever transitively acquires a project axiom,
a Mathlib-debt axiom, or a `sorry`. So the algebraic core of the gauge-connection
layer stays provably independent of the analytic gap above it — the same
mechanical-honesty discipline applied across the s573 audit certificates.
-/

import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Util.AssertPureKernel

open PhysProof.ConnectionForm

assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_is_horizontal
assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_equivariant
assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_zero

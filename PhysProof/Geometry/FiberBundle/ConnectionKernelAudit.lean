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
relevance: Connection.lean contains the horizontalLift_exists_unconditional sorry (ODE theory; sole existence marker since the s845 duplicate collapse) and the LieAlgValued1FormIsSmooth placeholder axiom. The structural lift lemmas, by contrast, are pure algebra of the connection form and so are pure-kernel. assert_pure_kernel pins that separation: a future edit that accidentally routes them through the sorry/axiom breaks the build.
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
`Connection.lean` mixes a hard analytic gap (`horizontalLift_exists_unconditional`, sorry'd —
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

/- PLAIN
Picture a room where the three load-bearing pillars must rest on the solid concrete foundation, not on the temporary scaffolding propped up beside them while an unfinished extension gets built. This file is an automatic inspector (the green checkmark) that re-checks, every time the project compiles, that three core statements about **horizontal lifts** (a way of lifting paths from a base space up into the bundle above it) lean only on plain logic — never on the still-missing analytic piece or the placeholder axiom sitting right beside them.
confidence: 70
breaks: The walls-and-scaffolding image captures the dependency separation but says nothing about what a horizontal lift or gauge connection actually is, and flattens 'rests only on Lean's three standard axioms' into a vague 'solid foundation'.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="15" r="6.5" stroke="var(--green)"/>
  <polyline points="13,15 15.5,18 19,11" stroke="var(--green)" stroke-width="2"/>
  <rect x="8" y="58" width="40" height="8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="15" y1="58" x2="15" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="28" y1="58" x2="28" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="41" y1="58" x2="41" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="12" y1="29" x2="44" y2="29" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="51" y1="24" x2="51" y2="66" stroke="var(--text2)" stroke-dasharray="2 3"/>
  <rect x="56" y="40" width="16" height="24" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="56" y1="40" x2="72" y2="64" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="72" y1="40" x2="56" y2="64" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="54" y1="64" x2="74" y2="64" stroke="var(--amber)" stroke-dasharray="3 3"/>
</svg>
-/

import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Util.AssertPureKernel

open PhysProof.ConnectionForm

assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_is_horizontal
assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_equivariant
assert_pure_kernel PhysProof.ConnectionForm.horizontalLift_zero

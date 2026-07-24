/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: spectral_general_case_audit
label: Spectral general-case axiom certificate
phase: 1
difficulty: easy
blocks:
blockedBy: borel_pvm
desc: Build-gated Stage-0 certificates (s736) — PVMBridge pipeline + D5 layer pinned clean of the spectral axiom pair, the BorelPVM layer pinned clean of all four PVM axioms, positive controls against rename-rot.
relevance: The general-case program supersedes the all-sets spectral axiom pair (not provable in ZFC as quantified, s733 §0) with theorems over BorelPVM. These pins record which foundations are already clean — a regression breaks the build instead of passing silently. Placed at bank time, BEFORE Stage 1, per the ST-A7 template.
ref: META/spectral-general-case-program-2026-07-23.md, PVMBridge.lean, BorelPVM.lean, PhysProof/Util/AssertNotAxiom.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Spectral general-case axiom certificates (Stage 0)

Build-gated pins for the supersession program: what is already clean, what
still carries the axiom pair, and the positive controls that keep the string
pins honest.
-/

/- NARRATIVE
Stage 0 of the spectral general-case program placed these certificates BEFORE
building Stage 1 (the ST-A7 lesson: pin the foundation at bank time, then a
regression during construction fails the build instead of passing silently).

Three groups. (1) The PVMBridge bounded-transform pipeline — resolvent layer,
gram operator, `gramSqrt` via CFC, the closed-graph domain lemma, the
transform CLM and its self-adjointness, the energy identities — is the
Stage-1/2 foundation, and every declaration is pinned clean of BOTH
PVM-integration axioms AND the bounded spectral existence axiom it will
supersede. (2) The D5 scalar/polarization layer of `SpectralMeasure.lean` and
its s736 Borel port (`BorelPVM.lean`) are pinned clean of all four axioms —
the new layer is certified clean at birth. (3) Positive controls: the two
axiom-backed front theorems (`bounded_spectral_theorem`, `spectral_theorem`)
are asserted to USE their axioms, so a rename or retirement of either axiom
fails these lines first and forces a re-audit of every string pin above —
the mechanism that keeps string-matching pins from rotting into vacuous
truths.

The private axioms (`spectralPVM_exists_axiom`, `spectral_theorem_axiom`,
`integralBounded_indicatorBdd_tendsto_axiom`) are invisible to cross-module
ident resolution, so their pins use the string-matching command
(`assert_not_axiom_matching`); the public `weighted_stepFun_L2_convergence`
is pinned by ident.
-/

/- PLAIN
Before renovating a bridge, the engineers tag every beam that is already
certified sound, and wire each tag to an alarm: if any tagged beam ever
starts carrying load from the condemned support pillar, the alarm trips at
the next inspection instead of the failure surfacing years later. Two beams
that genuinely DO rest on the condemned pillar are tagged the other way —
"this one still leans on it" — so that if the pillar is ever quietly renamed
or removed, those tags scream first and force a re-check of all the others.
confidence: 82
breaks: The alarm fires at build time, not on a schedule; "carrying load" means transitive axiom dependency via collectAxioms — sharper than structural load, with no partial degrees.
-/

import PhysProof.Analysis.SpectralTheory.PVMBridge
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Util.AssertNotAxiom

open PhysProof ProjectionValuedMeasure

/-! ## Positive controls (read these first — they guard everything below)

If any control line fails, the named axiom was renamed or retired: every
string pin in this file must then be re-audited before the build is trusted
again (the anti-rot policy from the s731 ST-A7 certificates). -/

-- The bounded front theorem rides the bounded existence axiom (by design,
-- until Stage 1 supersedes it).
assert_uses_axiom_matching bounded_spectral_theorem uses
  "PhysProof.spectralPVM_exists_axiom"

-- The unbounded front theorem rides the unbounded axiom (by design, until
-- Stage 5 supersedes it).
assert_uses_axiom_matching spectral_theorem uses
  "PhysProof.spectral_theorem_axiom"

-- The measurable calculus carries both PVM-integration axioms (the ST-A7
-- controls, re-asserted here so this file is self-guarding).
assert_uses_axiom_matching integralUnbounded uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_uses_axiom_matching integralUnbounded uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

/-! ## Group 1 — the PVMBridge bounded-transform pipeline (D7)

The Stage-1/2 foundation: every link certified clean of the two
PVM-integration axioms and of the bounded spectral existence axiom it is
about to supersede. -/

-- The resolvent layer.
assert_not_axiom resolventAtI uses weighted_stepFun_L2_convergence
assert_not_axiom_matching resolventAtI uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching resolventAtI uses
  "PhysProof.spectralPVM_exists_axiom"

-- The gram operator S = (I + T²)⁻¹.
assert_not_axiom gramResolvent uses weighted_stepFun_L2_convergence
assert_not_axiom_matching gramResolvent uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching gramResolvent uses
  "PhysProof.spectralPVM_exists_axiom"

-- √S via the continuous functional calculus.
assert_not_axiom gramSqrt uses weighted_stepFun_L2_convergence
assert_not_axiom_matching gramSqrt uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching gramSqrt uses
  "PhysProof.spectralPVM_exists_axiom"

-- The closed-graph domain lemma (√S maps H into D(T)).
assert_not_axiom gramSqrt_maps_to_domain uses weighted_stepFun_L2_convergence
assert_not_axiom_matching gramSqrt_maps_to_domain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching gramSqrt_maps_to_domain uses
  "PhysProof.spectralPVM_exists_axiom"

-- The energy identities feeding the transform bound.
assert_not_axiom energy_identity uses weighted_stepFun_L2_convergence
assert_not_axiom_matching energy_identity uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching energy_identity uses
  "PhysProof.spectralPVM_exists_axiom"

assert_not_axiom norm_sq_energy_on_domain uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_sq_energy_on_domain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching norm_sq_energy_on_domain uses
  "PhysProof.spectralPVM_exists_axiom"

-- The bounded transform B = T·√S as a CLM, with ‖B‖ ≤ 1 built in.
assert_not_axiom boundedTransformClm uses weighted_stepFun_L2_convergence
assert_not_axiom_matching boundedTransformClm uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching boundedTransformClm uses
  "PhysProof.spectralPVM_exists_axiom"

assert_not_axiom boundedTransformClm_isSelfAdjoint uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching boundedTransformClm_isSelfAdjoint uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching boundedTransformClm_isSelfAdjoint uses
  "PhysProof.spectralPVM_exists_axiom"

assert_not_axiom boundedTransform uses weighted_stepFun_L2_convergence
assert_not_axiom_matching boundedTransform uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching boundedTransform uses
  "PhysProof.spectralPVM_exists_axiom"

/-! ## Group 2a — the D5 scalar/polarization layer (all-sets originals)

The drawer the Stage-0 port transferred. Pinned clean of the PVM-integration
axiom (by ident) and of the unbounded spectral axiom (by string) — these
live UPSTREAM of both, and the pins keep it that way. -/

assert_not_axiom ProjectionValuedMeasure.scalarPVMMeasure uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching ProjectionValuedMeasure.scalarPVMMeasure uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom ProjectionValuedMeasure.scalarPVMMeasure_polarization uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching ProjectionValuedMeasure.scalarPVMMeasure_polarization
  uses "PhysProof.spectral_theorem_axiom"

assert_not_axiom ProjectionValuedMeasure.offDiagComplexMeasure uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching ProjectionValuedMeasure.offDiagComplexMeasure uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom ProjectionValuedMeasure.offDiagIntegral uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching ProjectionValuedMeasure.offDiagIntegral uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom ProjectionValuedMeasure.offDiagIntegral_indicator uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching ProjectionValuedMeasure.offDiagIntegral_indicator
  uses "PhysProof.spectral_theorem_axiom"

/-! ## Group 2b — the Stage-0 Borel layer, certified clean at birth

Every Stage-0 deliverable pinned against ALL FOUR axioms: the two
PVM-integration axioms and the two all-sets spectral axioms. The program's
statements are shaped to dodge the first pair and supersede the second; these
pins are that design goal as a build gate. -/

assert_not_axiom BorelPVM.scalarPVMMeasureB uses weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom BorelPVM.scalarPVMMeasureB_polarization uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB_polarization uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB_polarization uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.scalarPVMMeasureB_polarization uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom BorelPVM.offDiagComplexMeasureB uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.offDiagComplexMeasureB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.offDiagComplexMeasureB uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.offDiagComplexMeasureB uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom BorelPVM.offDiagIntegralB uses weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.offDiagIntegralB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.offDiagIntegralB uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.offDiagIntegralB uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom BorelPVM.offDiagIntegralB_indicator uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.offDiagIntegralB_indicator uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.offDiagIntegralB_indicator uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.offDiagIntegralB_indicator uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom BorelPVM.stepApprox uses weighted_stepFun_L2_convergence
assert_not_axiom_matching BorelPVM.stepApprox uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching BorelPVM.stepApprox uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching BorelPVM.stepApprox uses
  "PhysProof.spectral_theorem_axiom"

assert_not_axiom PhysProof.ProjectionValuedMeasure.toBorelPVM uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.ProjectionValuedMeasure.toBorelPVM uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.ProjectionValuedMeasure.toBorelPVM uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.ProjectionValuedMeasure.toBorelPVM uses
  "PhysProof.spectral_theorem_axiom"

-- Audit trail: the true axiom footprints of the two front theorems, for the
-- record alongside the controls above.
#print axioms bounded_spectral_theorem
#print axioms spectral_theorem

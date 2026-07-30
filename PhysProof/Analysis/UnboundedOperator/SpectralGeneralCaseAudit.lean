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
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="18" y="10" width="44" height="58" rx="3" stroke="var(--text2)"/>
  <line x1="24" y1="22" x2="56" y2="22" stroke="var(--text3)"/>
  <line x1="24" y1="34" x2="56" y2="34" stroke="var(--text3)"/>
  <line x1="24" y1="46" x2="56" y2="46" stroke="var(--text3)"/>
  <line x1="24" y1="58" x2="56" y2="58" stroke="var(--text3)"/>
  <path d="M22 18 L25 21 L30 14" stroke="var(--green)" stroke-width="1.8"/>
  <path d="M22 30 L25 33 L30 26" stroke="var(--green)" stroke-width="1.8"/>
  <path d="M22 42 L25 45 L30 38" stroke="var(--green)" stroke-width="1.8"/>
  <circle cx="26" cy="54" r="3" stroke="var(--amber)"/>
  <text x="8" y="76" font-size="7" fill="var(--text3)" stroke="none">which axioms remain, pinned by name</text></svg>
-/

import PhysProof.Analysis.SpectralTheory.PVMBridge
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
import PhysProof.Analysis.SpectralTheory.BoundedTransformLift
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

/-! ## Group 3 — the Stage-1 supersession pair (s746, withheld since s739)

The bank (§7) and every Stage-1 journal from s739 on said the same thing: the
control pair goes in **when the tie lands, not when the structure does**. A
`BorelPVM` bearing no relationship to `T` satisfies all four PVM laws, so the
structure alone superseded nothing. §10.15 landed the tie this session, so the
pair goes in now.

Read the two halves together — neither is worth much alone:

* the POSITIVE control at the top of this file asserts that
  `bounded_spectral_theorem` **does** ride `spectralPVM_exists_axiom`. If that
  line ever passes silently after a rename, every string pin here is vacuous.
* the NEGATIVE controls below assert that the replacement —
  `boundedBorelPVM_tie` and the whole §10.15 chain under it — rides **none**
  of the four axioms. A construction that quietly re-imported the axiom it
  claims to supersede would be caught here rather than in a docstring.

**What the pair does not certify.** It does not say the axiom is discharged.
`boundedBorelPVM_tie` is the *Borel-grade* statement; the axiom is the
*all-sets* statement, which is not provable in ZFC (bank §0). The pins record
independence of the construction from the axiom, which is the checkable half
of "superseded". -/

assert_not_axiom_matching PhysProof.RMKSpectral.boundedBorelPVM_tie uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.RMKSpectral.boundedBorelPVM_tie uses
  "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.RMKSpectral.boundedBorelPVM_tie uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.RMKSpectral.boundedBorelPVM_tie uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

assert_not_axiom_matching PhysProof.RMKSpectral.stepApprox_tendsto uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.RMKSpectral.stepApprox_tendsto uses
  "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.RMKSpectral.stepApprox_tendsto uses
  weighted_stepFun_L2_convergence

assert_not_axiom_matching PhysProof.RMKSpectral.norm_stepApprox_sub_sq uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom PhysProof.RMKSpectral.norm_stepApprox_sub_sq uses
  weighted_stepFun_L2_convergence

assert_not_axiom_matching PhysProof.RMKSpectral.spectralBorelPVM uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.RMKSpectral.spectralBorelPVM uses
  "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.RMKSpectral.spectralBorelPVM uses
  weighted_stepFun_L2_convergence

-- Audit trail: the replacement's actual footprint, next to the axiom-backed
-- original's above.
#print axioms PhysProof.RMKSpectral.boundedBorelPVM_tie

/-! ## Group 4 — the Stage-2 lift (s749)

The lift is built ON TOP of the Stage-1 construction, so the interesting
question is whether it quietly re-imports the axiom Stage 1 replaced. It does
not, and these pins say so at every build.

Note what the pins do NOT certify: that the lift *represents* `T`. The junk-set
hygiene (`E_B({t : 1 ≤ |t|}) = 0`, needing `±1 ∉ σ(B)`), the scalar change of
variables, and the energy identity are all still open. What is claimed here is
narrower and checkable — the construction is independent of all four axioms. -/

assert_not_axiom_matching PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
  uses "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

assert_not_axiom_matching
  PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj_eq_zero uses
  "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching
  PhysProof.BoundedTransformLift.surjective_fwdBoundedTransformFun uses
  "PhysProof.spectralPVM_exists_axiom"

#print axioms PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded

/-! ## §11 — Triage finding (session 739): the operator parameter is decorative

Triaging the eleven NEW findings of `scripts/detect-allsets-quantification.py`
(carried untriaged since s736) surfaced a defect the all-sets lint names but
**mis-diagnoses**, and which no detector in the honesty battery catches.

Ten of the eleven findings are wrappers or axioms that inherit the disclosed
all-sets typing transitively from `ProjectionValuedMeasure`. For those the
lint's diagnosis is inherited-and-real. But the two wrapper *structures* at
the head of that chain,

    structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
      pvm : ProjectionValuedMeasure H

    structure JointSpectralMeasure (P : Fin 4 → UnboundedOperator H)
        (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
      pvm : ProjectionValuedMeasure4 H

mention their operator parameters **in no field type**. The parameters are
decorative: a `SpectralMeasure T hsa` value constrains `T` not at all, and the
`WightmanTheory.spectralMeasureH` docstring's claim that it is "the spectral
measure E of the Hamiltonian P_0, obtained from the spectral theorem" is a
claim the type does not make.

The three theorems below exhibit this by construction, not by assertion.
`spectralMeasure_param_decorative` transports a `SpectralMeasure` between two
*arbitrary* self-adjoint operators; `hasMassGap_param_decorative` closes by
`Iff.rfl`, because `HasMassGap`'s body mentions only `E.pvm`.

**What this does and does not say.** It does NOT say any theorem in the repo
is false; every declaration here typechecks and the Clay statement is an
`axiom`, not a proof. It says the axiom is **weaker than the Clay statement
it is named for**: `constructive_yang_mills_existence_axiom` asserts a
`WightmanTheory` carrying *some* PVM with a gap, not that the *energy-momentum
operator's* spectrum has one. Discharging it as typed would not yield the
Clay theorem.

**Why the battery missed it.** `detect-phantom-enforcement.py` classifies
every `structure` as RIGID by fiat ("`structure` introduces a genuinely new
type; its parameters cannot be erased by unification"). That is true about
*unification* and irrelevant to *information*: a rigid type former can still
carry a parameter that occurs in none of its fields. The detector's own
caveat — "A RIGID VERDICT IS NOT A PROOF OF SAFETY … checked structurally,
not semantically" — anticipates the gap; this is the sub-case that is
mechanically checkable and was not being checked.

Fixing this is a level-2 change (it alters a public structure used across the
Wightman/Clay road), so it is recorded here and proposed, not executed. -/

section DecorativeParameterAudit

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-- **The operator parameter of `SpectralMeasure` is decorative.** A spectral
measure for `T₁` is *the same data* as a spectral measure for any other
self-adjoint `T₂`; the round trip is `rfl` in both directions. Nothing in the
type ties the carried PVM to the operator it is named for. -/
def spectralMeasure_param_decorative {T₁ T₂ : UnboundedOperator H}
    (h₁ : T₁.IsSelfAdjoint) (h₂ : T₂.IsSelfAdjoint) :
    SpectralMeasure T₁ h₁ ≃ SpectralMeasure T₂ h₂ where
  toFun E := ⟨E.pvm⟩
  invFun E := ⟨E.pvm⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- **The mass-gap predicate does not mention its operator.** Transporting a
spectral measure to an arbitrary other self-adjoint operator preserves
`HasMassGap` — by `Iff.rfl`, since the predicate's body reads only `E.pvm`.
This is the Clay-road consequence: `qft.hasMassGap Δ` is a statement about the
PVM a `WightmanTheory` happens to carry, not about the spectrum of
`energyMomentumOp 0`. -/
theorem hasMassGap_param_decorative {T₁ T₂ : UnboundedOperator H}
    (h₁ : T₁.IsSelfAdjoint) (h₂ : T₂.IsSelfAdjoint)
    (E : SpectralMeasure T₁ h₁) (Δ : ℝ) :
    HasMassGap T₁ h₁ E Δ ↔
      HasMassGap T₂ h₂ (spectralMeasure_param_decorative h₁ h₂ E) Δ :=
  Iff.rfl

/-- The same defect in the joint (4-momentum) wrapper. -/
def jointSpectralMeasure_param_decorative {P Q : Fin 4 → UnboundedOperator H}
    (hP : ∀ μ, (P μ).IsSelfAdjoint) (hQ : ∀ μ, (Q μ).IsSelfAdjoint) :
    JointSpectralMeasure P hP ≃ JointSpectralMeasure Q hQ where
  toFun E := ⟨E.pvm⟩
  invFun E := ⟨E.pvm⟩
  left_inv _ := rfl
  right_inv _ := rfl

end DecorativeParameterAudit

assert_no_sorry spectralMeasure_param_decorative
assert_no_sorry hasMassGap_param_decorative
assert_no_sorry jointSpectralMeasure_param_decorative

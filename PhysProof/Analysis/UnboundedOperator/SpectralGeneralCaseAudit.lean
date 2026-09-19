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
desc: Build-gated Stage-0 certificates (s736) — PVMBridge pipeline + D5 layer pinned clean of the spectral axiom pair, the BorelPVM layer pinned clean of all four PVM axioms, positive controls against rename-rot. s771: §11 flipped from defect-exhibits to repair-exhibits (transport now costs the tie; certified pvm pins its operator) and §12 added — the Stage-2 supersession control pins for constructSpectralPVM_domain_scalarMeasure_axiom vs mem_domain_iff_integrable_sq. s797: the axiom-backed front theorems deleted with tombstones (prop-2026-08-02-004) — spectral_theorem_axiom controls flipped from assert-uses to absence, the spectralPVM_exists_axiom control re-homed to spectralPVM (that axiom survives: live consumer chain found at the fresh grep).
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
the new layer is certified clean at birth. (3) Positive controls: a
declaration known to carry each surviving pinned axiom is asserted to USE
it, so a rename or retirement fails these lines first and forces a re-audit
of every string pin above — the mechanism that keeps string-matching pins
from rotting into vacuous truths. (s797, prop-2026-08-02-004: the two
axiom-backed front theorems `bounded_spectral_theorem` and
`spectral_theorem` were deleted with tombstones; `spectral_theorem_axiom`
is gone from the environment — its string pins are vacuously green by
design — and the `spectralPVM_exists_axiom` control re-homed to
`spectralPVM`, which still rides it.)

The private axioms (`spectralPVM_exists_axiom`, `spectral_theorem_axiom`,
`integralBounded_indicatorBdd_tendsto_axiom` — the last two since DELETED, s797
and s905) are invisible to cross-module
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
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Util.AssertNotAxiom
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral

open PhysProof ProjectionValuedMeasure

/-! ## Positive controls (read these first — they guard everything below)

If any control line fails, the named axiom was renamed or retired: every
string pin in this file must then be re-audited before the build is trusted
again (the anti-rot policy from the s731 ST-A7 certificates). -/

-- s797 (prop-2026-08-02-004): the two axiom-backed front theorems
-- (`bounded_spectral_theorem`, `spectral_theorem`) were DELETED with
-- tombstones (superseded by `boundedBorelPVM_tie` s746 and
-- `spectral_theoremB` s781, both proved). The controls flip accordingly:
--
-- (a) `spectralPVM_exists_axiom` SURVIVES (fresh consumer grep found the
-- live chain spectralPVM_exists → spectralPVM → constructSpectralPVM →
-- constructSpectralPVM_domain_scalarMeasure_axiom's statement), so its
-- presence control re-homes to `spectralPVM`, the surviving choose base —
-- keeping every string pin on that axiom below honest.
-- 2026-09-07: the last link of that chain is gone — the terminal axiom was
-- deleted as FALSE. `constructSpectralPVM` now occurs only in the hypothesis
-- of the conditional refutation, so the chain ends in a refutation artifact,
-- not in a claim. The presence control below still passes and still tests
-- something real (spectralPVM genuinely rides the axiom); what changed is the
-- REASON the axiom is retained, which is now weaker than this note recorded.
assert_uses_axiom_matching spectralPVM uses
  "PhysProof.spectralPVM_exists_axiom"

-- (b) `spectral_theorem_axiom` is GONE from the environment. The suite now
-- expects ABSENCE: the former assert-uses control is retired, and the §13
-- negative pins on the successor (`spectral_theoremB` and the Stage-4
-- battery, `assert_not_axiom_matching … "PhysProof.spectral_theorem_axiom"`)
-- become the standing guard — they fire if an axiom matching the deleted
-- name is ever re-introduced into the successor's closure. Note the string
-- pins naming "PhysProof.spectral_theorem_axiom" below are now vacuously
-- green BY DESIGN (deletion, not rename — the anti-rot re-audit happened
-- here, s797).

-- The measurable bounded calculus carries the first PVM-integration axiom (the
-- ST-A7 control, re-asserted here so this file is self-guarding). Until s905 the
-- control sat on `integralUnbounded` and covered the second axiom as well; the
-- `integralUnbounded` bloc AND `integralBounded_indicatorBdd_tendsto_axiom` were
-- DELETED at road-001 step D, so the string pins naming that second axiom below
-- are vacuously green BY DESIGN (deletion, not rename — the s797 precedent above).
assert_uses_axiom_matching integralBounded uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"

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

-- Audit trail: the front theorems were deleted s797 (prop-2026-08-02-004);
-- the surviving axiom-backed base's footprint stands in their place, for
-- the record alongside the controls above.
#print axioms spectralPVM

/-! ## Group 3 — the Stage-1 supersession pair (s746, withheld since s739)

The bank (§7) and every Stage-1 journal from s739 on said the same thing: the
control pair goes in **when the tie lands, not when the structure does**. A
`BorelPVM` bearing no relationship to `T` satisfies all four PVM laws, so the
structure alone superseded nothing. §10.15 landed the tie this session, so the
pair goes in now.

Read the two halves together — neither is worth much alone:

* the POSITIVE control at the top of this file asserts that
  `spectralPVM` **does** ride `spectralPVM_exists_axiom` (re-homed s797 from
  the deleted `bounded_spectral_theorem`, prop-2026-08-02-004). If that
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

/-! **Stage-2b pins (s772).** The packaged scalar-grade tie and its existence
theorem carry exactly the construction's closure: free of the axiom the §14
iff superseded, of both PVM-integration debt axioms, and of
`spectral_theorem_axiom`. The statement of `RepresentsB` names only
`scalarPVMMeasureB` and Bochner integration, so nothing can re-enter through
the statement side either. -/

assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsB
  uses "PhysProof.constructSpectralPVM_domain_scalarMeasure_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsB
  uses "PhysProof.spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsB
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.spectral_existsB uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsB
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

#print axioms PhysProof.BoundedTransformLift.spectral_existsB

/-! ## §11 — Triage finding (s739) → REPAIRED (s771): the operator parameter
was decorative; now it is priced

**The finding (s739, kept for the record).** Triaging the eleven NEW
findings of `scripts/detect-allsets-quantification.py` surfaced a defect
the all-sets lint names but mis-diagnoses: the wrapper structures
`SpectralMeasure T hsa` and `JointSpectralMeasure P hsa` mentioned their
operator parameters **in no field type**. A `SpectralMeasure T hsa` was
the same data as a bare PVM for every choice of `T`; kernel-checked
exhibits lived here (`spectralMeasure_param_decorative`, an `Equiv`
between spectral measures of ARBITRARY operators with `rfl` round trips;
`hasMassGap_param_decorative`, closing by `Iff.rfl`; and the joint twin).
Consequence on the Clay road: `constructive_yang_mills_existence_axiom`
asserted a `WightmanTheory` carrying *some* gapped PVM, not that the
*energy-momentum operator's* spectrum has a gap.

**The repair (s771, executing approved prop-2026-07-27-001).** Both
structures moved to `ClampedIntegral.lean` and gained a `represents`
field: `SpectralMeasure` carries `PVMRepresentsC T pvm` (domain equality
+ weak-form agreement against the axiom-free clamp calculus);
`JointSpectralMeasure` carries it per component through `marginalPVM`.
The three s739 exhibits above **no longer typecheck** — the transport
`fun E => ⟨E.pvm⟩` is now missing exactly the field that prices the
operator — and are replaced by the positive exhibits below. `HasMassGap`
is textually unchanged and still reads only `E.pvm`; what changed is that
`E`'s TYPE now ties that pvm to `T`, so the predicate speaks about `T`'s
spectrum through the field.

**Why the battery missed it** (unchanged finding, detector repaired in
the s770 phantom-param triage): `detect-phantom-enforcement.py`
classified every `structure` as RIGID by fiat — true about *unification*,
irrelevant to *information*: a rigid type former can still carry a
parameter occurring in none of its fields. -/

section DecorativeParameterAudit

open ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-- **Transport now costs the tie** (the s739 `Equiv` is dead). Moving a
spectral measure from `T₁` to `T₂` is no longer free data-shuffling: it
demands a proof that the carried PVM clamp-represents `T₂`. This def IS
the honest residue of `spectralMeasure_param_decorative` — the same
`⟨E.pvm, …⟩` body, now with a hole only mathematics can fill. -/
def spectralMeasure_transport_costs_tie {T₁ T₂ : UnboundedOperator H}
    (h₁ : T₁.IsSelfAdjoint) (h₂ : T₂.IsSelfAdjoint)
    (E : SpectralMeasure T₁ h₁) (htie : PVMRepresentsC T₂ E.pvm) :
    SpectralMeasure T₂ h₂ :=
  ⟨E.pvm, htie⟩

/-- **A certified PVM pins its operators' domains**: two operators
clamp-represented by the same PVM have the same domain (both equal the
clamp domain). With the s739 decorative parameter this was unprovable —
any PVM "represented" every operator. -/
theorem certified_pvm_domains_eq {T₁ T₂ : UnboundedOperator H}
    {pvm : ProjectionValuedMeasure H}
    (h₁ : PVMRepresentsC T₁ pvm) (h₂ : PVMRepresentsC T₂ pvm) :
    (T₁.domain : Set H) = (T₂.domain : Set H) :=
  h₁.1.trans h₂.1.symm

/-- **A certified PVM pins its operator weakly**: two operators
clamp-represented by the same PVM agree, in inner-product form, at every
vector of their (shared) domains. This is the theorem that says the
`represents` field is load-bearing: carrying the same `pvm` now FORCES
the operators to coincide where defined, which is exactly what the s739
`Equiv` exhibited the old structure failing to demand. -/
theorem certified_pvm_pins_operator {T₁ T₂ : UnboundedOperator H}
    {pvm : ProjectionValuedMeasure H}
    (h₁ : PVMRepresentsC T₁ pvm) (h₂ : PVMRepresentsC T₂ pvm)
    (x : H) (hx₁ : x ∈ T₁.domain) (hx₂ : x ∈ T₂.domain) (y : H) :
    @inner ℂ H _ (T₁.toFun ⟨x, hx₁⟩) y
      = @inner ℂ H _ (T₂.toFun ⟨x, hx₂⟩) y := by
  have hxE : x ∈ (clampedIntegralUnbounded pvm).domain := by
    rw [← SetLike.mem_coe, ← h₁.1, SetLike.mem_coe]
    exact hx₁
  exact (h₁.2 x hx₁ hxE y).trans (h₂.2 x hx₂ hxE y).symm

/-- The joint wrapper's transport costs four ties — one marginal per
component (the s739 joint `Equiv` is dead for the same reason). -/
def jointSpectralMeasure_transport_costs_tie
    {P Q : Fin 4 → UnboundedOperator H}
    (hP : ∀ μ, (P μ).IsSelfAdjoint) (hQ : ∀ μ, (Q μ).IsSelfAdjoint)
    (E : JointSpectralMeasure P hP)
    (htie : ∀ μ, PVMRepresentsC (Q μ) (E.pvm.marginalPVM μ)) :
    JointSpectralMeasure Q hQ :=
  ⟨E.pvm, htie⟩

end DecorativeParameterAudit

assert_no_sorry spectralMeasure_transport_costs_tie
assert_no_sorry certified_pvm_domains_eq
assert_no_sorry certified_pvm_pins_operator
assert_no_sorry jointSpectralMeasure_transport_costs_tie

/-! ## §12 — The Stage-2 supersession control pair (s771)

`constructSpectralPVM_domain_scalarMeasure_axiom` (`SpectralTheorem.lean`,
private, s148/s239) asserted the second-moment domain characterization of
`D(T)` over `constructSpectralPVM`'s integer-grid surface. Stage 2 of the
program re-proved its content at the honest home:
`BoundedTransformLift.mem_domain_iff_integrable_sq` (§14) — genuine
measure-theoretic integrability of `λ ↦ λ²` against the scalar measure of
the CONSTRUCTED `spectralBorelPVMUnbounded`. The supersession was gated on
the represents-design proposals (prop-2026-07-23-002, prop-2026-07-27-001),
approved 2026-07-30 and executed in s771.

**Stage 5 completed 2026-09-07: the axiom is deleted, and not for being
un-consumed.** It was shown FALSE outright — the second-moment
characterisation fails for *every* assignment of PVMs to self-adjoint
operators, by `SpectralTheorem.domain_secondMoment_characterisation_yields_false`
(pure kernel: `propext`, `Classical.choice`, `Quot.sound`). So the axiom
was an instance of a refuted schema, not merely superseded debt. Deleted
with it: the private wrapper `constructSpectralPVM_domain_scalarMeasure`,
the positive presence pin that rode it, and the public corollary
`exists_selfAdjoint_proper_domain_yields_false` that exported the
inconsistency. Retired under Mischa's 2026-09-07 instruction, s840 pattern.

**Read the pins below accordingly.** They are `assert_not_axiom_matching`
against a name that no longer denotes anything, so they can no longer
FAIL — they are absence guards against reintroduction by that name, not
supersession controls, and they are not evidence that the supersession
holds. The live evidence for supersession is the superseding theorem
itself (`mem_domain_iff_integrable_sq`, §14) together with the remaining
negative pins against axioms that DO still exist
(`spectral_theorem_axiom`, `weighted_stepFun_L2_convergence`), which can
still fail and therefore still test something. Keeping a pin that cannot
fail is only honest while it is labelled as one — see the s852
`gates_that_cannot_fail` finding. -/

assert_not_axiom_matching PhysProof.BoundedTransformLift.mem_domain_iff_integrable_sq
  uses "constructSpectralPVM_domain_scalarMeasure_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.mem_domain_iff_integrable_sq
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.mem_domain_iff_integrable_sq uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.mem_domain_iff_integrable_sq
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

/-! ## §13 — The Stage-4 statement finding (s774)

Stage 4 was banked as uniqueness at Borel grade over `RepresentsB`
(`spectral_theoremB : ∃! E, RepresentsB T hsa E` at Stage 5). The s774
pricing recheck — run BEFORE any uniqueness code, per the arc's
five-for-five discipline — found that front theorem FALSE as banked: both
`RepresentsB` clauses factor through `λ²`, so the negation pushforward
preserves them and every asymmetric witness doubles
(`SpectralUniqueness.lean`). The repaired grade `RepresentsBW` adds the
first-moment tie on `D(T) × D(T)`; the discrimination pair certifies the
repair does real work.

The pins below certify the finding's closure: the counterexample, the
mechanism theorem, and the discrimination pair ride NONE of the four legacy
axioms — the finding stands on the pure kernel set, so it cannot be an
artifact of the axiom layer whose successor program it corrects. The two
open Stage-4 targets (`spectral_existsBW`, `spectral_uniqueBW`) are typed
sorrys by design and are NOT pinned here — their pins land with their
proofs, per the Group-3 withholding precedent (s739-s746).

**s775 update:** `spectral_existsBW` landed (the §16 first-moment chain —
no truncation ladder; the density law bounds the symbol), so its pins go
in below. `spectral_uniqueBW` remains the open leg; its pin stays
withheld. -/

assert_no_sorry PhysProof.BoundedTransformLift.first_moment_identity
assert_no_sorry PhysProof.BoundedTransformLift.inner_toFun_eq_offDiagIntegralB
assert_no_sorry PhysProof.BoundedTransformLift.representsBW_lift
assert_no_sorry PhysProof.BoundedTransformLift.spectral_existsBW

assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsBW
  uses "spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsBW
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.spectral_existsBW uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_existsBW
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

/-! **s781 — Stage 4 CLOSED.** `spectral_uniqueBW` proved (full R-road ladder:
resolvent lower bound → dense range at every nonreal `z` → resolvent
agreement → DCT sampled-sum bridge → in-house Poisson measure-uniqueness
(`Measure.ext_of_Icc` the Mathlib key) → diagonal-direct band assembly →
`BorelPVM.ext`) and `spectral_theoremB : ∃! E, RepresentsBW T hsa E` — the
honest successor of the private `spectral_theorem_axiom` — landed in the
same motion. Pins below per the Group-3 land-with-the-proof idiom. The
Stage-5 deletion proposal is prop-2026-08-02-004. -/

assert_no_sorry PhysProof.BoundedTransformLift.spectral_uniqueBW
assert_no_sorry PhysProof.BoundedTransformLift.spectral_theoremB

assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_theoremB
  uses "spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_theoremB
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.spectral_theoremB uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_theoremB
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_uniqueBW
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_uniqueBW
  uses "spectralPVM_exists_axiom"

assert_no_sorry PhysProof.BoundedTransformLift.representsB_not_unique
assert_no_sorry PhysProof.BoundedTransformLift.representsB_negPushforward
assert_no_sorry PhysProof.BoundedTransformLift.representsBW_dirac_one_idOp
assert_no_sorry PhysProof.BoundedTransformLift.not_representsBW_dirac_neg_idOp
assert_no_sorry PhysProof.BorelPVM.offDiagIntegralB_dirac

assert_not_axiom_matching PhysProof.BoundedTransformLift.representsB_not_unique
  uses "spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.representsB_not_unique
  uses "PhysProof.spectral_theorem_axiom"
assert_not_axiom PhysProof.BoundedTransformLift.representsB_not_unique uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching PhysProof.BoundedTransformLift.representsB_not_unique
  uses "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.not_representsBW_dirac_neg_idOp
  uses "spectralPVM_exists_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.not_representsBW_dirac_neg_idOp
  uses "PhysProof.spectral_theorem_axiom"

/-! ## §14 — What `PVMRepresentsC` can and cannot see (s809)

**The question.** `PVMRepresentsC T E` (`ClampedIntegral.lean`) is the tie
the `SpectralMeasure.represents` field carries since s771, and §11 above
certifies the half of it that was the point of the repair: a PVM pins the
operators it represents (`certified_pvm_domains_eq`,
`certified_pvm_pins_operator`). The converse half — does an operator pin
its PVM? — was recorded as an open question in the s804, s805, s806 and
s807 journals and never checked. It matters because s774 (§13) found the
sibling predicate `RepresentsB` did **not** pin its PVM.

**The answer, and it is not the s774 answer.** `RepresentsB` failed by a
*symmetry*: both clauses factor through `λ²`, so the negation pushforward
produced a mirror twin. That route is closed here — `clampId` is odd, so
the negation pushforward sends the represented operator to its negative,
and the s774 twin does not survive. `PVMRepresentsC` fails differently, and
more basically: it is blind by *resolution*.

`stepApprox` (`SpectralMeasure.lean`) reads `E.proj` at exactly the
half-open dyadic cells `[m/2ⁿ, (m+1)/2ⁿ)` — nowhere else. Everything the
clamp calculus is built from is a function of that data:
`integralBoundedContinuous` is the strong limit of `stepApprox`,
`clampIntegral` is `integralBoundedContinuous` at the clamp symbols,
`clampDomain` is where those stay norm-bounded, and
`clampedIntegralUnbounded` takes their `limUnder`. So `PVMRepresentsC T E`
depends on `E` only through a **countable** family of values
(`dyadicCells_countable`), and any two PVMs agreeing there are
interchangeable in it (`pvmRepresentsC_blind_off_dyadicCells`).

**What this does and does not establish.** It does not exhibit two
representing PVMs — it proves that producing one is *exactly* the problem
of producing a dyadic twin (`pvmRepresentsC_not_unique_of_dyadic_twin`).
That residue is a genuine open question with a known shape, and it is not
the same question at every instance:

* The dyadic cells generate the Borel σ-algebra, so a twin agrees with `E`
  on every Borel set and can differ only on non-Borel sets. (Standard;
  **not formalized here** — stated as the reason the residue is a
  set-theoretic question rather than an analytic one.)
* At the live consumers — `diagPVM` and its Berry–Keating and band-gap
  descendants — the PVM is *atomic*, and an atomic PVM is determined by its
  atoms, which the cells do reach in the limit. The expected verdict there
  is that pinning **holds**. That proof is the next brick and is **not**
  landed: it needs continuity from above for projections plus the
  `proj_inter` argument down to singletons. Until it lands, no theorem in
  this repository says the diagonal witnesses' PVMs are unique.
* At continuous spectrum the question is moot for a different reason: by
  s733 (Banach–Kuratowski) an all-sets `ProjectionValuedMeasure` cannot
  exist there under CH at all.

The declarations below are the mechanism, not a warning label: if a future
change makes the clamp calculus sample sets outside the dyadic grid,
`stepApprox_congr_pvm` stops typechecking and this section fails the build.

Closure: the pure kernel set — the finding rides none of the four legacy
axioms, so it is not an artifact of the layer it is about. -/

namespace PhysProof

section ClampGradeVisibility

open ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-- **The dyadic cell `stepApprox` samples** at level `n`, index `m`: the
half-open interval `[m/2ⁿ, m/2ⁿ + 1/2ⁿ)`. Written to match the summand of
`stepApprox` syntactically, so `stepApprox_congr_pvm` is a `Finset.sum_congr`
away. -/
def dyadicCell (n : ℕ) (m : ℤ) : Set ℝ :=
  Set.Ico ((m : ℝ) / (2 ^ n : ℕ)) ((m : ℝ) / (2 ^ n : ℕ) + 1 / (2 ^ n : ℕ))

/-- **The whole grid is countable.** This is the quantitative form of the
finding: `E.proj` is a function on `Set ℝ`, and the clamp calculus consults
it at countably many arguments. -/
theorem dyadicCells_countable :
    (Set.range (fun p : ℕ × ℤ => dyadicCell p.1 p.2)).Countable :=
  Set.countable_range _

/-- **Dyadic twins**: two PVMs that agree at every cell the clamp calculus
looks at. Nothing is assumed about their values anywhere else. -/
def AgreeOnDyadicCells (E F : ProjectionValuedMeasure H) : Prop :=
  ∀ (n : ℕ) (m : ℤ), E.proj (dyadicCell n m) = F.proj (dyadicCell n m)

theorem AgreeOnDyadicCells.symm {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) : AgreeOnDyadicCells F E :=
  fun n m => (h n m).symm

/-- **The base case**: `stepApprox` is a finite sum whose only `E`-dependence
is one projection per dyadic cell, so dyadic twins give the same step
approximation — at every symbol and every level. -/
theorem stepApprox_congr_pvm {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E f n = stepApprox F f n := by
  simp only [stepApprox]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  have hcell := h n (-(n : ℤ) * (2 ^ n : ℕ) + (k : ℤ))
  simp only [dyadicCell] at hcell
  rw [hcell]

/-- The axiom-free bounded integral is the strong limit of `stepApprox`
(`integralBoundedContinuous_tendsto_stepApprox`), and limits are unique, so
it too sees only the grid. -/
theorem integralBoundedContinuous_congr_pvm {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) (f : ℝ → ℂ)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f) :
    integralBoundedContinuous E f hf_bdd hfc
      = integralBoundedContinuous F f hf_bdd hfc := by
  refine ContinuousLinearMap.ext (fun x => ?_)
  have hE := integralBoundedContinuous_tendsto_stepApprox E f hf_bdd hfc x
  have hF := integralBoundedContinuous_tendsto_stepApprox F f hf_bdd hfc x
  refine tendsto_nhds_unique hE ?_
  simpa only [stepApprox_congr_pvm h f] using hF

/-! **The blindness is not a property of the clamp route — and the operator-level
form of that claim is deliberately NOT landed (s809).**

`integralBounded` (the *measurable* route) is defined from the very same
`stepApprox` sequence as `integralBoundedContinuous`; only the convergence proof
differs. So the grid is not an artifact of the axiom-free detour — it sits in
`stepApprox`, which both routes share, and `stepApprox_congr_pvm` above is
therefore already the shared mechanism. That much is definitional and needs no
theorem.

The corollary `integralBounded E f _ _ = integralBounded F f _ _` compiles in
about six lines via `integralBounded_tendsto_stepApprox_meas`. It was written,
built, measured, and then **removed**, for the s804 reason:

* its only available characterisation rides `weighted_stepFun_L2_convergence`,
  which s800/s801 refuted — the axiom as retained entails `False`;
* so the statement is derivable from `False` in this neighbourhood and
  establishes nothing its own proof does not;
* and landing it would have grown the declared carrier set of a known-false
  premise, which is exactly what `assert_axiom_carriers_confined`
  (`PhysProof.lean`) exists to prevent. The gate caught it on the full build.

s804 declared two such carriers on purpose, and was right to: a *refutation*
must speak about the object the axiom is about, so naming `integralBounded` was
unavoidable there, and it shipped an `integralBounded`-free core alongside.
Here it is avoidable — the headline (`pvmRepresentsC_blind_off_dyadicCells`)
rides the clamp route and is pure kernel — so the carrier is not earned and the
claim stays prose. -/

/-- The clamped bounded approximants at every level. -/
theorem clampIntegral_congr_pvm {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) (N : ℕ) :
    clampIntegral E N = clampIntegral F N :=
  integralBoundedContinuous_congr_pvm h _ _ _

/-- The clamp domain is defined by norm-boundedness of those approximants,
so it is a function of them. -/
theorem clampDomain_congr_pvm {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) :
    clampDomain E = clampDomain F := by
  ext x
  simp only [clampDomain, Submodule.mem_mk, AddSubmonoid.mem_mk,
    AddSubsemigroup.mem_mk, Set.mem_setOf_eq]
  simp only [clampIntegral_congr_pvm h]

theorem clampedIntegralUnbounded_domain_congr_pvm
    {E F : ProjectionValuedMeasure H} (h : AgreeOnDyadicCells E F) :
    ((clampedIntegralUnbounded E).domain : Set H)
      = ((clampedIntegralUnbounded F).domain : Set H) := by
  change (clampDomain E : Set H) = (clampDomain F : Set H)
  rw [clampDomain_congr_pvm h]

/-- …and the operator's value, which is the `limUnder` of the same
sequence. Dyadic twins therefore define the *same* unbounded operator. -/
theorem clampedIntegralUnbounded_apply_congr_pvm
    {E F : ProjectionValuedMeasure H} (h : AgreeOnDyadicCells E F) (x : H)
    (hxE : x ∈ (clampedIntegralUnbounded E).domain)
    (hxF : x ∈ (clampedIntegralUnbounded F).domain) :
    (clampedIntegralUnbounded E).toFun ⟨x, hxE⟩
      = (clampedIntegralUnbounded F).toFun ⟨x, hxF⟩ := by
  change Filter.limUnder Filter.atTop (fun N : ℕ => clampIntegral E N x)
      = Filter.limUnder Filter.atTop (fun N : ℕ => clampIntegral F N x)
  simp only [clampIntegral_congr_pvm h]

/-- **Transfer**: representation passes to any dyadic twin. -/
theorem pvmRepresentsC_congr_pvm {T : UnboundedOperator H}
    {E F : ProjectionValuedMeasure H} (h : AgreeOnDyadicCells E F)
    (hrep : PVMRepresentsC T E) : PVMRepresentsC T F := by
  obtain ⟨hdom, hact⟩ := hrep
  have hdomEF := clampedIntegralUnbounded_domain_congr_pvm h
  refine ⟨hdom.trans hdomEF, ?_⟩
  intro x hxT hxF y
  have hxE : x ∈ (clampedIntegralUnbounded E).domain := by
    rw [← SetLike.mem_coe, hdomEF, SetLike.mem_coe]; exact hxF
  rw [hact x hxT hxE y, clampedIntegralUnbounded_apply_congr_pvm h x hxE hxF]

/-- **The headline (s809): `PVMRepresentsC` cannot distinguish dyadic
twins.** For every operator, the predicate holds of `E` exactly when it
holds of any PVM agreeing with `E` on the countable dyadic grid — whatever
the two do on the other `2^𝔠` subsets of `ℝ`. This is the answer to the
question the s804–s807 journals carried forward. -/
theorem pvmRepresentsC_blind_off_dyadicCells (T : UnboundedOperator H)
    {E F : ProjectionValuedMeasure H} (h : AgreeOnDyadicCells E F) :
    PVMRepresentsC T E ↔ PVMRepresentsC T F :=
  ⟨pvmRepresentsC_congr_pvm h, pvmRepresentsC_congr_pvm h.symm⟩

/-- **The reduction, stated as the residue it leaves.** Non-uniqueness of
the representing PVM is *equivalent* to the existence of a dyadic twin: any
twin of a representing PVM is itself representing, hence a second witness.
Whether a twin exists is a question about all-sets PVMs and non-Borel sets,
not about the clamp calculus — see the section header. -/
theorem pvmRepresentsC_not_unique_of_dyadic_twin {T : UnboundedOperator H}
    {E F : ProjectionValuedMeasure H} (h : AgreeOnDyadicCells E F)
    (hne : F ≠ E) (hrep : PVMRepresentsC T E) :
    ∃ G : ProjectionValuedMeasure H, PVMRepresentsC T G ∧ G ≠ E :=
  ⟨F, pvmRepresentsC_congr_pvm h hrep, hne⟩


/-! ### §14b — from cells to singletons (s810)

§14 leaves one question: must two PVMs agreeing on the dyadic grid agree
everywhere? The first half of the answer is here, and it is unconditional —
**dyadic twins agree on every singleton**, for any pair of PVMs whatsoever.

`{t}` is the intersection of the decreasing chain of cells around `t`
(`iInter_dyadicChain`); the twins agree at every finite stage of that chain by
`proj_inter` alone (`proj_dyadicChain_apply_congr`); and
`tendsto_proj_iInter_of_antitone` (`SpectralMeasure.lean`, s810) passes the
agreement to the limit.

**What remains.** For an ATOMIC PVM — `diagPVM` and its Berry–Keating and
band-gap descendants, i.e. every live consumer of `PVMRepresentsC` — the atoms
are singletons and `Σ E({t_k}) = id`, so singleton agreement should force
agreement on every set and hence pinning. That last assembly is **not landed**;
until it is, nothing in this repository says the diagonal witnesses' PVMs are
unique. For a non-atomic PVM singleton agreement says nothing at all — the
Lebesgue-like case has every singleton mapped to `0` on both sides — which is
exactly why the residue is set-theoretic and not analytic. -/

/-- The level-`n` dyadic cell that contains `t`. -/
def dyadicCellAt (n : ℕ) (t : ℝ) : Set ℝ := dyadicCell n ⌊t * (2 ^ n : ℕ)⌋

theorem mem_dyadicCellAt (n : ℕ) (t : ℝ) : t ∈ dyadicCellAt n t := by
  have hN : (0 : ℝ) < ((2 ^ n : ℕ) : ℝ) := by positivity
  constructor
  · rw [div_le_iff₀ hN]
    exact Int.floor_le _
  · have h := Int.lt_floor_add_one (t * ((2 ^ n : ℕ) : ℝ))
    have hlt : t < ((⌊t * ((2 ^ n : ℕ) : ℝ)⌋ : ℝ) + 1) / ((2 ^ n : ℕ) : ℝ) := by
      rw [lt_div_iff₀ hN]; linarith
    have heq : ((⌊t * ((2 ^ n : ℕ) : ℝ)⌋ : ℝ) + 1) / ((2 ^ n : ℕ) : ℝ)
        = (⌊t * ((2 ^ n : ℕ) : ℝ)⌋ : ℝ) / ((2 ^ n : ℕ) : ℝ)
          + 1 / ((2 ^ n : ℕ) : ℝ) := by ring
    rw [heq] at hlt
    exact hlt

theorem iInter_dyadicCellAt (t : ℝ) : (⋂ n, dyadicCellAt n t) = {t} := by
  ext s
  simp only [Set.mem_iInter, Set.mem_singleton_iff]
  constructor
  · intro hs
    by_contra hne
    have hpos : 0 < |s - t| := abs_pos.mpr (sub_ne_zero.mpr hne)
    obtain ⟨n, hn⟩ : ∃ n : ℕ, (1 / 2 : ℝ) ^ n < |s - t| :=
      exists_pow_lt_of_lt_one hpos (by norm_num)
    have hmem := hs n
    have htmem := mem_dyadicCellAt n t
    -- both s and t lie in an interval of length 1/2^n
    have hN : (0 : ℝ) < ((2 ^ n : ℕ) : ℝ) := by positivity
    have hwidth : |s - t| < 1 / ((2 ^ n : ℕ) : ℝ) := by
      simp only [dyadicCellAt, dyadicCell, Set.mem_Ico] at hmem htmem
      rw [abs_lt]
      constructor <;> [linarith [hmem.1, hmem.2, htmem.1, htmem.2];
                       linarith [hmem.1, hmem.2, htmem.1, htmem.2]]
    have : ((2 : ℝ) ^ n)⁻¹ = (1 / 2 : ℝ) ^ n := by
      rw [one_div, inv_pow]
    have hcast : ((2 ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
    rw [hcast, one_div] at hwidth
    rw [this] at hwidth
    linarith
  · rintro rfl
    intro n
    exact mem_dyadicCellAt n _

/-- The decreasing chain of finite intersections of the cells containing `t`. -/
def dyadicChain (t : ℝ) : ℕ → Set ℝ
  | 0 => dyadicCellAt 0 t
  | (n + 1) => dyadicChain t n ∩ dyadicCellAt (n + 1) t

theorem dyadicChain_antitone (t : ℝ) : Antitone (dyadicChain t) :=
  antitone_nat_of_succ_le (fun _ => Set.inter_subset_left)

theorem mem_dyadicChain (t : ℝ) (n : ℕ) : t ∈ dyadicChain t n := by
  induction n with
  | zero => exact mem_dyadicCellAt 0 t
  | succ n ih => exact ⟨ih, mem_dyadicCellAt (n + 1) t⟩

theorem iInter_dyadicChain (t : ℝ) : (⋂ n, dyadicChain t n) = {t} := by
  rw [← iInter_dyadicCellAt t]
  apply Set.Subset.antisymm
  · refine Set.subset_iInter (fun n => ?_)
    refine Set.iInter_subset_of_subset n ?_
    cases n with
    | zero => exact subset_rfl
    | succ n => exact Set.inter_subset_right
  · refine Set.subset_iInter (fun n => ?_)
    intro s hs
    simp only [Set.mem_iInter] at hs
    induction n with
    | zero => exact hs 0
    | succ n ih => exact ⟨ih, hs (n + 1)⟩

/-- Dyadic twins agree on every finite intersection of the cells around `t`.
Each step is `proj_inter` plus the hypothesis at one cell. -/
theorem proj_dyadicChain_apply_congr {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) (t : ℝ) :
    ∀ (n : ℕ) (x : H),
      (E.proj (dyadicChain t n)).toClm x = (F.proj (dyadicChain t n)).toClm x := by
  intro n
  induction n with
  | zero =>
    intro x
    simp only [dyadicChain, dyadicCellAt]
    rw [h 0 _]
  | succ n ih =>
    intro x
    simp only [dyadicChain]
    rw [E.proj_inter, F.proj_inter]
    simp only [ContinuousLinearMap.comp_apply]
    have hcell : E.proj (dyadicCellAt (n + 1) t) = F.proj (dyadicCellAt (n + 1) t) := by
      simp only [dyadicCellAt]; exact h (n + 1) _
    rw [hcell]
    exact ih _

/-- **Dyadic twins agree on every singleton** (s810). The decisive step from
"agree on the countable grid" toward "agree everywhere": `{t}` is the
intersection of the decreasing chain of cells around `t`, the twins agree on
every finite stage by `proj_inter`, and continuity from above passes to the
limit. -/
theorem proj_singleton_congr {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) (t : ℝ) (x : H) :
    (E.proj {t}).toClm x = (F.proj {t}).toClm x := by
  have hE := ProjectionValuedMeasure.tendsto_proj_iInter_of_antitone E
    (dyadicChain_antitone t) x
  have hF := ProjectionValuedMeasure.tendsto_proj_iInter_of_antitone F
    (dyadicChain_antitone t) x
  rw [iInter_dyadicChain] at hE hF
  have hfun : (fun n => (E.proj (dyadicChain t n)).toClm x)
      = (fun n => (F.proj (dyadicChain t n)).toClm x) := by
    funext n; exact proj_dyadicChain_apply_congr h t n x
  rw [hfun] at hE
  exact tendsto_nhds_unique hE hF


/-! ### §14c — atomic pinning: the residue closed where it can be (s810)

§14b gives singleton agreement unconditionally. For an **atomic** PVM that is
enough to force agreement everywhere: the atoms are singletons, their
projections sum to the identity, and every set meets the atom family in a
sub-family whose partial sums the twins share term by term. So on the atomic
side the residue is closed, and `PVMRepresentsC` **does** pin its PVM.

**The injectivity hypothesis here was REMOVED in s811 — see §14d below.**
This statement requires the atoms to be enumerated injectively, which
`diagPVM b lam` need not satisfy (a diagonal operator may repeat an
eigenvalue). `proj_congr_of_atomic_of_range` in §14d drops the condition
entirely by disjointifying the enumeration, and is the form to apply. This one
is kept because it is the proof that made the general form visible, and
because the s810 journal records it.

**And it says nothing off the atomic side.** For a non-atomic PVM §14b is
vacuous — in the Lebesgue-like case every singleton maps to `0` on both sides —
which is exactly why the general question stays set-theoretic. Combined with
s733 (all-sets PVMs are CH-uninstantiable at continuous spectrum), the honest
summary of the whole arc is: pinning holds where the PVM is atomic, and where
it is not, the object whose uniqueness is at issue may not exist at all. -/

/-- The atom family of an atomic PVM is pairwise disjoint. -/
private theorem singleton_family_disjoint {ts : ℕ → ℝ} (hinj : Function.Injective ts) :
    Pairwise (Function.onFun Disjoint fun k => ({ts k} : Set ℝ)) := by
  intro i j hij
  simp only [Function.onFun, Set.disjoint_singleton]
  exact fun hEq => hij (hinj hEq)

/-- For a PVM whose atoms exhaust the space at `x`, the projection of any set is
the limit of the partial sums over the atoms it contains. -/
private theorem proj_eq_lim_atoms (G : ProjectionValuedMeasure H) {ts : ℕ → ℝ}
    (hinj : Function.Injective ts) (V : Set ℝ) (x : H)
    (hfull : (G.proj (Set.range ts)).toClm x = x) :
    Filter.Tendsto
      (fun n => Finset.sum (Finset.range n)
        (fun k => (G.proj (V ∩ {ts k})).toClm x))
      Filter.atTop (nhds ((G.proj V).toClm x)) := by
  have hdisj : Pairwise (Function.onFun Disjoint fun k => V ∩ ({ts k} : Set ℝ)) := by
    intro i j hij
    exact ((singleton_family_disjoint hinj) hij).mono
      Set.inter_subset_right Set.inter_subset_right
  have htend := G.proj_iUnion_disjoint (fun k => V ∩ ({ts k} : Set ℝ)) hdisj x
  have hunion : (⋃ k, V ∩ ({ts k} : Set ℝ)) = V ∩ Set.range ts := by
    rw [← Set.inter_iUnion]
    congr 1
    ext s
    simp [Set.mem_range, eq_comm]
  rw [hunion] at htend
  have hsplit : (G.proj (V ∩ Set.range ts)).toClm x = (G.proj V).toClm x := by
    rw [G.proj_inter]
    simp only [ContinuousLinearMap.comp_apply]
    rw [hfull]
  rwa [hsplit] at htend

/-- **Atomic pinning (s810).** If two PVMs agree on the countable dyadic grid
and one of them is atomic — its atoms `ts` are distinct and their span is
everything — then they agree on **every** subset of `ℝ`, pathological ones
included.

This closes, for every atomic instance, the residue that §14 reduced the
`PVMRepresentsC` pinning question to. The live consumers (`diagPVM` and its
Berry–Keating and band-gap descendants) are exactly this case. -/
theorem proj_congr_of_atomic {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) {ts : ℕ → ℝ} (hinj : Function.Injective ts)
    (hE : (E.proj (Set.range ts)).toClm = ContinuousLinearMap.id ℂ H)
    (V : Set ℝ) (x : H) :
    (E.proj V).toClm x = (F.proj V).toClm x := by
  -- E is exhausted by its atoms at every vector
  have hEfull : ∀ y : H, (E.proj (Set.range ts)).toClm y = y := by
    intro y; rw [hE]; rfl
  -- so is F: the atom sums agree termwise with E's by singleton agreement
  have hFfull : ∀ y : H, (F.proj (Set.range ts)).toClm y = y := by
    intro y
    have hEt := E.proj_iUnion_disjoint (fun k => ({ts k} : Set ℝ))
      (singleton_family_disjoint hinj) y
    have hFt := F.proj_iUnion_disjoint (fun k => ({ts k} : Set ℝ))
      (singleton_family_disjoint hinj) y
    have hfun : (fun n => Finset.sum (Finset.range n)
          (fun k => (E.proj ({ts k} : Set ℝ)).toClm y))
        = (fun n => Finset.sum (Finset.range n)
          (fun k => (F.proj ({ts k} : Set ℝ)).toClm y)) := by
      funext n
      exact Finset.sum_congr rfl (fun k _ => proj_singleton_congr h (ts k) y)
    have hrange : (⋃ i, ({ts i} : Set ℝ)) = Set.range ts :=
      Set.iUnion_singleton_eq_range ts
    rw [hrange] at hEt hFt
    rw [hfun] at hEt
    have := tendsto_nhds_unique hFt hEt
    rw [this]
    exact hEfull y
  -- both are the limit of the same sequence of partial sums
  have hEV := proj_eq_lim_atoms E hinj V x (hEfull x)
  have hFV := proj_eq_lim_atoms F hinj V x (hFfull x)
  have hterm : (fun n => Finset.sum (Finset.range n)
        (fun k => (E.proj (V ∩ {ts k})).toClm x))
      = (fun n => Finset.sum (Finset.range n)
        (fun k => (F.proj (V ∩ {ts k})).toClm x)) := by
    funext n
    refine Finset.sum_congr rfl (fun k _ => ?_)
    by_cases hk : ts k ∈ V
    · have : V ∩ ({ts k} : Set ℝ) = {ts k} := by
        ext s; simp only [Set.mem_inter_iff, Set.mem_singleton_iff]
        constructor
        · rintro ⟨-, rfl⟩; rfl
        · rintro rfl; exact ⟨hk, rfl⟩
      rw [this]
      exact proj_singleton_congr h (ts k) x
    · have : V ∩ ({ts k} : Set ℝ) = ∅ := by
        ext s; simp only [Set.mem_inter_iff, Set.mem_singleton_iff, Set.mem_empty_iff_false,
          iff_false, not_and]
        rintro hs rfl; exact hk hs
      rw [this, E.proj_empty, F.proj_empty]
  rw [hterm] at hEV
  exact tendsto_nhds_unique hEV hFV


/-! ### §14d — the injectivity hypothesis removed (s811)

§14c landed with a stated boundary: its atoms had to be enumerated
*injectively*, and `diagPVM b lam` need not satisfy that, because a diagonal
operator may repeat an eigenvalue. That boundary is now closed, and the
hypothesis was not merely weakened — it is gone.

`disjointed` turns **any** enumeration into a pairwise-disjoint family whose
`k`-th member sits inside `{ts k}`; a subset of a singleton is `∅` or the
singleton itself, and dyadic twins agree on both. So the whole argument runs
with no condition on `ts` at all beyond the atoms exhausting the space.

`proj_congr_of_atomic` (§14c) is kept: it is the same statement with a stronger
hypothesis, it is what the s810 journal recorded, and its proof is the one that
made the general form visible. -/

/-- Dyadic twins agree on any set squeezed inside a single atom: such a set is
either empty or the whole singleton, and they agree on both. -/
private theorem proj_congr_of_subset_singleton {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) {S : Set ℝ} {t : ℝ} (hS : S ⊆ {t}) (x : H) :
    (E.proj S).toClm x = (F.proj S).toClm x := by
  rcases Set.subset_singleton_iff_eq.mp hS with hEmp | hSing
  · rw [hEmp, E.proj_empty, F.proj_empty]
  · rw [hSing]; exact proj_singleton_congr h t x

/-- **Atomic pinning without an injectivity hypothesis (s811).**

`proj_congr_of_atomic` (§14c) required the atoms to be enumerated injectively,
which `diagPVM b lam` need not satisfy — a diagonal operator may repeat an
eigenvalue. The hypothesis is removable: `disjointed` turns *any* enumeration
into a disjoint family whose members are each contained in a single atom, and
dyadic twins agree on every subset of an atom. -/
theorem proj_congr_of_atomic_of_range {E F : ProjectionValuedMeasure H}
    (h : AgreeOnDyadicCells E F) {ts : ℕ → ℝ}
    (hE : (E.proj (Set.range ts)).toClm = ContinuousLinearMap.id ℂ H)
    (V : Set ℝ) (x : H) :
    (E.proj V).toClm x = (F.proj V).toClm x := by
  classical
  set A : ℕ → Set ℝ := disjointed (fun k => ({ts k} : Set ℝ)) with hA
  have hAsub : ∀ k, A k ⊆ ({ts k} : Set ℝ) := fun k => disjointed_subset _ k
  have hAdisj : Pairwise (Function.onFun Disjoint A) :=
    disjoint_disjointed (fun k => ({ts k} : Set ℝ))
  have hAunion : (⋃ k, A k) = Set.range ts := by
    rw [hA, iUnion_disjointed, Set.iUnion_singleton_eq_range]
  -- agreement on every piece, and on every piece cut by V
  have hpiece : ∀ (W : Set ℝ) (k : ℕ) (y : H),
      (E.proj (W ∩ A k)).toClm y = (F.proj (W ∩ A k)).toClm y := fun W k y =>
    proj_congr_of_subset_singleton h
      (Set.inter_subset_right.trans (hAsub k)) y
  -- E exhausted by the pieces
  have hEfull : ∀ y : H, (E.proj (Set.range ts)).toClm y = y := by
    intro y; rw [hE]; rfl
  -- F likewise, derived from piecewise agreement
  have hFfull : ∀ y : H, (F.proj (Set.range ts)).toClm y = y := by
    intro y
    have hEt := E.proj_iUnion_disjoint A hAdisj y
    have hFt := F.proj_iUnion_disjoint A hAdisj y
    rw [hAunion] at hEt hFt
    have hfun : (fun n => Finset.sum (Finset.range n) (fun k => (E.proj (A k)).toClm y))
        = (fun n => Finset.sum (Finset.range n) (fun k => (F.proj (A k)).toClm y)) := by
      funext n
      refine Finset.sum_congr rfl (fun k _ => ?_)
      exact proj_congr_of_subset_singleton h (hAsub k) y
    rw [hfun] at hEt
    rw [tendsto_nhds_unique hFt hEt]
    exact hEfull y
  -- both projections are the limit of the same partial sums
  have hlim : ∀ (G : ProjectionValuedMeasure H),
      ((G.proj (Set.range ts)).toClm x = x) →
      Filter.Tendsto (fun n => Finset.sum (Finset.range n)
        (fun k => (G.proj (V ∩ A k)).toClm x)) Filter.atTop
        (nhds ((G.proj V).toClm x)) := by
    intro G hfull
    have hdisj' : Pairwise (Function.onFun Disjoint fun k => V ∩ A k) := by
      intro i j hij
      exact (hAdisj hij).mono Set.inter_subset_right Set.inter_subset_right
    have htend := G.proj_iUnion_disjoint (fun k => V ∩ A k) hdisj' x
    rw [← Set.inter_iUnion, hAunion] at htend
    have hsplit : (G.proj (V ∩ Set.range ts)).toClm x = (G.proj V).toClm x := by
      rw [G.proj_inter]
      simp only [ContinuousLinearMap.comp_apply]
      rw [hfull]
    rwa [hsplit] at htend
  have hEV := hlim E (hEfull x)
  have hFV := hlim F (hFfull x)
  have hterm : (fun n => Finset.sum (Finset.range n)
        (fun k => (E.proj (V ∩ A k)).toClm x))
      = (fun n => Finset.sum (Finset.range n)
        (fun k => (F.proj (V ∩ A k)).toClm x)) := by
    funext n
    exact Finset.sum_congr rfl (fun k _ => hpiece V k x)
  rw [hterm] at hEV
  exact tendsto_nhds_unique hEV hFV

end ClampGradeVisibility

end PhysProof

assert_no_sorry PhysProof.dyadicCells_countable
assert_no_sorry PhysProof.stepApprox_congr_pvm
assert_no_sorry PhysProof.integralBoundedContinuous_congr_pvm
assert_no_sorry PhysProof.clampIntegral_congr_pvm
assert_no_sorry PhysProof.clampDomain_congr_pvm
assert_no_sorry PhysProof.clampedIntegralUnbounded_apply_congr_pvm
assert_no_sorry PhysProof.pvmRepresentsC_congr_pvm
assert_no_sorry PhysProof.pvmRepresentsC_blind_off_dyadicCells
assert_no_sorry PhysProof.pvmRepresentsC_not_unique_of_dyadic_twin

assert_no_sorry PhysProof.mem_dyadicCellAt
assert_no_sorry PhysProof.iInter_dyadicCellAt
assert_no_sorry PhysProof.dyadicChain_antitone
assert_no_sorry PhysProof.mem_dyadicChain
assert_no_sorry PhysProof.iInter_dyadicChain
assert_no_sorry PhysProof.proj_dyadicChain_apply_congr
assert_no_sorry PhysProof.proj_singleton_congr

assert_pure_kernel PhysProof.iInter_dyadicChain
assert_pure_kernel PhysProof.proj_singleton_congr

assert_no_sorry PhysProof.proj_congr_of_atomic
assert_pure_kernel PhysProof.proj_congr_of_atomic

assert_no_sorry PhysProof.proj_congr_of_atomic_of_range
assert_pure_kernel PhysProof.proj_congr_of_atomic_of_range

assert_pure_kernel PhysProof.pvmRepresentsC_blind_off_dyadicCells
assert_pure_kernel PhysProof.pvmRepresentsC_not_unique_of_dyadic_twin
assert_pure_kernel PhysProof.clampedIntegralUnbounded_apply_congr_pvm

/-! ### §14e — the migration's premise, pinned two-sided (s815)

**s905:** `PVMRepresents` and the measurable uniqueness chain were deleted at
road-001 step A; this section is kept as the measurement that motivated the
migration, and its incumbent-side pins are gone with the incumbent.

`prop-2026-08-08-005` proposes retiring `weighted_stepFun_L2_convergence` by
migrating its carriers. s815 measured what that migration actually is, and it
is not "re-route the proofs off the axiom":

| declaration | closure |
|---|---|
| `integralUnbounded` | + `weighted_stepFun_L2_convergence`, + `integralBounded_indicatorBdd_tendsto_axiom` |
| `PVMRepresents` | inherits both — it NAMES `integralUnbounded` |
| `clampedIntegralUnbounded` | pure kernel |
| `PVMRepresentsC` | pure kernel |

`PVMRepresents` is a **definition used as a hypothesis**, so every theorem
quantifying over it carries both refuted axioms through its TYPE, whatever its
proof does. Restating the proofs of the `SpectralTheorem.lean` uniqueness
helpers over the axiom-free bounded integral — the obvious repair, and the one
s815 set out to do — would have moved nothing.

The migration is: **restate the uniqueness chain over `PVMRepresentsC`.** The
replacement predicate already exists, is already pure kernel, and is the one
§14–§14d characterised: it cannot see off the dyadic grid (§14), its twins
agree on singletons (§14b), and on atomic PVMs it pins (§14c/§14d). The
uniqueness half of the replacement was built before anyone knew it was the
replacement.

**These pins were two-sided by design.** The positive control asserted the
incumbent still carried the axiom; it went with the incumbent at s905 (the
`integralBounded` control at the top of this file plays that role now, for the
first axiom; the second was deleted at step D).
The negative pins assert the replacement is clean; if
`PVMRepresentsC` ever acquires an axiom, the migration target has moved and
the build says so instead of the plan silently becoming wrong. -/

-- The replacement is clean.
assert_pure_kernel PhysProof.PVMRepresentsC
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded

-- The incumbent `PVMRepresents` was DELETED s905 (road-001 step A; successor
-- `PVMRepresentsBorel`, pure kernel). Its two positive controls went with it; the
-- surviving positive control (on `integralBounded`, first axiom) sits at the top
-- of this file and in `PVMIntegrationAxiomAudit.lean`.

/-! ### §14f — the contamination class is small, and pinned (s816)

s815 found that `PVMRepresents` (deleted s905, road-001 step A) contaminated its
consumers through their TYPE, being a definition used as a hypothesis. The obvious follow-up: how many others?

MEASURED. 251 `Prop`-valued defs in the tree; 90 are used as a hypothesis
binder somewhere; **all 90 measured** (s816 resolved 77 and enumerated the
14 it could not; s817 closed that residue — the 14 were a namespace-stack
reconstruction bug plus a parser that only recognised the
`depends on axioms: [...]` form and silently dropped the
`does not depend on any axioms` form). Of the 90:

* **88 clean** — 12 depend on no axioms at all, the rest pure kernel.
* `PVMRepresents` (deleted s905) — `weighted_stepFun_L2_convergence` +
  `integralBounded_indicatorBdd_tendsto_axiom`, **both REFUTED** (s800/s801,
  s803). This is the s815 finding and the subject of `prop-2026-08-12-009`.
* `GaugeEquivalent` — `LieAlgValued1FormIsSmooth.placeholder`. A disclosed
  Mathlib-debt placeholder, not a refuted premise: `ConnectionForm` needs
  smoothness the tree has not built. This is the intended shape of debt and is
  reported, not indicted.

So the class is **one**, not a systemic pattern — over the complete
population, not a sample. That is the reassuring answer and the one worth
pinning, because a reassuring number is exactly the kind that rots without
anyone noticing.

The pins below are the four heaviest CLEAN hypothesis-predicates by binder
count. If any acquires an axiom, the build fails here and the "class is one"
claim above must be re-measured rather than re-read. -/

assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint
assert_pure_kernel PhysProof.HasMassGap
assert_pure_kernel PhysProof.BoundedTransformLift.RepresentsBW

-- `MinkowskiPrecedes` (6 binder uses, measured pure kernel) is NOT pinned
-- here: it lives in `MinkowskiCausal.lean`, which this file does not import,
-- and pulling the causal layer into the spectral audit's import graph to
-- carry one assertion is a worse trade than the assertion is worth. Recorded
-- rather than silently omitted — an unpinned clean name is not a pinned one.

/-! ### §14g — the legacy uniqueness chain, measured end to end (s832)

**EXECUTED s839 — the chain below is DELETED.** `prop-2026-08-13-001` was
approved and run: all members were removed from `SpectralTheorem.lean`, their
`assert_no_sorry` guards dropped, and their names removed from the two-sided
`assert_axiom_carriers_confined` list in `PhysProof.lean`. The table is retained
as the dated measurement that justified the deletion, not as a description of
live code — every name in it is now absent from the tree.

**One correction to the s832 record, measured s839 before executing.** This
section and the proposal body both enumerate **ten** declarations; the closed
subtree is **eleven**. `proj_inner_diag_of_measurable_agreement` is consumed by
`scalarMeasure_eq_of_bounded_integrals_agree`, which neither list named, and
that declaration's own only consumer is `scalarMeasure_diag_eq_of_represents`
— already inside the set. So the eleventh member was load-bearing for the tenth
and dead once the set was taken as a whole. (The proposal's *title* said eleven;
its rationale under-counted. The two disagreed for seven sessions.) This is the
s828 `narrative_unit_is_not_closure_unit` shape once more: a chain named by
narrative is not a closure unit, and the boundary has to be re-derived rather
than read off the list.

`prop-2026-08-12-009` says the migration is a predicate swap and §14e pins
why. Four sessions carried "restate the chain over `PVMRepresentsC`" as the
#1 item without opening it. Opening it changes the plan, because the chain
does not migrate as a unit and its replacement is not the clamp grade.

**What the chain is.** Eleven declarations in `SpectralTheorem.lean` bind
`PVMRepresents` (predicate deleted s905), and **every one of them is `private`**. Measured with
`Lean.collectAxioms` string-addressed (an `ident` cannot name a private
constant from outside its module):

| declaration | conclusion is about | non-kernel closure |
|---|---|---|
| `integralUnbounded_idℂ_eq_of_represents` | `integralUnbounded` | both refuted |
| `ib_resolvent_left_inverse` | `integralBounded (resolventFun z)` | both refuted |
| `resolvent_integralBounded_agree` | `integralBounded (resolventFun z)` | both refuted |
| `norm_tfc_idℂ_eq_of_represents` | `integralBounded` + `integralUnbounded` | both refuted |
| `proj_inner_diag_of_measurable_agreement` | *(private axiom)* | — |
| `scalarMeasure_agree_Ico_of_represents` | `scalarPVMMeasure` | *(private axiom)* |
| `bounded_integrals_agree_of_represents` | `integralBounded f`, `f` continuous | +2 private axioms |
| `scalarMeasure_diag_eq_of_represents` | `E.proj S` inner products | +2 private axioms |
| `proj_eq_of_represents` | `E₁.proj S = E₂.proj S` | +2 private axioms |
| `spectralMeasure_unique` | `E₁ = E₂` | +2 private axioms |

"both refuted" = `weighted_stepFun_L2_convergence` (s800/s801) +
`integralBounded_indicatorBdd_tendsto_axiom` (s803). Every member carries
both, because `PVMRepresents` carried both in its *type* (§14e; deleted s905).

**Finding 1 — the chain splits by statement grade, so it is not one
migration.** Four members are *about* the measurable integral: the object
their conclusion names IS `integralUnbounded` / `integralBounded`. Those
cannot be retyped over `PVMRepresentsC` at all; a clamp-grade statement
about them is a different theorem. Four are grade-neutral — they speak only
of `scalarPVMMeasure` and `E.proj` — and only those are retype candidates.
The s828 foot of the migrated chain
(`clampedIntegralUnbounded_eq_of_representsC`) is on the first side of that
split, which is why it is a twin rather than a replacement.

**Finding 2 — the axiom's stated blocker no longer stands, and has not for
about fifty sessions.** `scalarMeasure_agree_Ico_of_represents`'s docstring
says the Stieltjes-inversion / Herglotz–Nevanlinna warrant is missing
because it "is not in Mathlib v4.30" and would cost "~500–800 lines of
complex-analytic infrastructure". Sessions 775–781 built exactly that
in-house, in `SpectralUniqueness.lean`: `im_resolventSymbol` →
`integral_poisson_eq_im_integral` → `integral_poissonKernel_eq_arctan` →
`tendsto_integral_arctan_diff` → `measure_ext_of_integral_resolvent_eq`,
all pure kernel. This is the `stated_reasons_are_the_target` class again:
a justification written once at the moment of difficulty, inherited
untested by every later reader including its own author.

**Finding 3 — the replacement was proved and unreachable.** The composition
that gives the axiom's content — *two representing PVMs induce the same
diagonal spectral measure* — existed only as an anonymous `have` inside
`spectral_uniqueBW`'s proof body. s832 named it
(`scalarPVMMeasureB_agree_of_representsBW`) and added the interval form the
legacy chain consumes (`scalarPVMMeasureB_Ico_agree_of_representsBW`). Both
are pure kernel; neither adds mathematics. This is the fourth form of the
same wall: s821 private, s797/s821 cross-grade, s826 anonymous `example`,
and now an unnamed proof step.

**Finding 4 — the successor is Borel, not clamp.** The right replacement for
the uniqueness chain is `spectral_uniqueBW` / `spectral_theoremB`
(`RepresentsBW`, Borel PVMs), which is where the project already put the
flagship (s797). The clamp grade replaces the chain's *foot*; the Borel
grade replaces its *head*. Neither the legacy all-sets statement nor its
converse is derivable from the Borel one — different PVM type, different
predicate — and per s733 the all-sets object the legacy chain quantifies
over cannot exist at continuous spectrum under CH. So deleting the legacy
chain removes a warrant-empty claim, not a warranted one; it does not
inherit the Borel theorem's warrant either, and this section says so rather
than letting a reader assume it.

**Consumer scope, stated in the claim rather than left in the pipeline**
(the s830 correction): every member is `private`, so cross-file *code* use
is impossible; the four cross-file mentions
(`PVMIntegration.lean`, `MathLibDebt.lean`, `ClampedIntegral.lean`,
`SpectralMeasure.lean`) are all docstring prose. Inside
`SpectralTheorem.lean`, `spectralMeasure_unique` is consumed by nothing at
all, and `proj_eq_of_represents` only by `spectralMeasure_unique`. The
chain is a closed private subtree with zero code consumers anywhere.

The pins below are the replacement half. The incumbent half was pinned in §14e
(`assert_uses_axiom_matching PVMRepresents uses …`) until the incumbent was
deleted at s905, and the
private members cannot be pinned by name from here — an `ident` does not
resolve a private constant across modules. Recorded rather than silently
omitted; re-measure with a `collectAxioms` probe, not by re-reading this. -/

assert_pure_kernel PhysProof.BoundedTransformLift.measure_ext_of_integral_resolvent_eq
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_agree
assert_pure_kernel PhysProof.BoundedTransformLift.integral_resolvent_eq_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.scalarPVMMeasureB_agree_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.scalarPVMMeasureB_Ico_agree_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.spectral_uniqueBW
assert_pure_kernel PhysProof.BoundedTransformLift.spectral_theoremB

/-! ### §14h — the retirement road has a size, and the two contaminations nest (s833)

The s826 standing directive retires itself when
`#axiom_carriers weighted_stepFun_L2_convergence` reads zero. Nobody had run
that number since s803 (82), and the intervening deletions moved it. Measured
s833, whole environment, 774,662 declarations scanned:

| refuted axiom | reportable carriers |
|---|---|
| `weighted_stepFun_L2_convergence` (s800/s801) | **70** |
| `integralBounded_indicatorBdd_tendsto_axiom` (s803) | **34** |

**The 34 are a strict subset of the 70**, and the reason is structural rather
than coincidental: the second axiom's own *statement* names `integralBounded`,
so its type already carries the first. Retiring the first therefore removes
the second's entire reach as a side effect; they are one repair, not two.
That is what `prop-2026-08-08-005`'s "one migration" phrasing asserted without
having measured it.

**Composition of the 70** (grouped s833; the gate in `PhysProof.lean` pins the
set, nothing pinned the partition):

* **17** — the `SpectralTheorem.lean` uniqueness chain, all `private`, zero
  code consumers. Deletion filed as `prop-2026-08-13-001` with the replacement
  named and built (§14g).
* **26** — the integral core, 11 private in `PVMIntegration.lean`
  (`stepApprox_convergence`, `integralDomain`, `integralLinearMap`,
  `cauchySeq_*`, …) and 15 public (`integralBounded`, `integralUnbounded`,
  the `integralBounded_*` algebra, `weighted_stepFun_L2_convergence` itself).
  Deleted s905, road-001 step D: the `integralUnbounded` bloc (`integralUnbounded`,
  `integralDomain`, `integralDomain_dense`, `integralLinearMap`,
  `cauchySeq_truncIntegrals`, `norm_sq_truncIntegral_diff`,
  `inner_truncIntegrals_eq`, `integralBounded_indicatorBdd_in_domain`,
  `integralBounded_indicatorBdd_tendsto`; successor `pvmUnbOperator` and its
  lemmas) together with `integralBounded_indicatorBdd_tendsto_axiom` itself.
  *Replaceable, not deletable*: each has an axiom-free
  `integralBoundedContinuous_*` twin at the continuous grade, and it is the
  measurable grade that has no honest construction.
* **9** — the diagonal witnesses (`diagPVM_represents_diagOpMax`,
  `diagGapOperator_represents`, the `integralBounded_diagPVM_*` block,
  `integralBounded_truncFun_idC_diagPVM(')`,
  `tendsto_truncIntegrals_diagOpMax`, `diagOpMax_domain_eq_…`). Two are
  zero-consumer measurable-grade wrappers over axiom-free twins — the
  `prop-2026-08-12-007` shape, filed as `prop-2026-08-13-002`; the other seven
  have live call sites and are not deletion candidates.
* **9** — the functional-calculus remainder (`borelFunctionalCalculus`,
  `cauchySeq_tfc`, `functionalCalculus_polynomial`, `ib_indep`,
  `integralUnbounded_eq_limUnder`, `norm_integralBounded_le`, `tendsto_tfc`)
  plus the two contaminated hypothesis-predicates (`PVMRepresents`,
  `SpectralMeasure.Represents` — §14e/§14f). Deleted s905, road-001 step A:
  the two predicates, `borelFunctionalCalculus` and `functionalCalculus_polynomial`
  (successors `PVMRepresentsBorel`, `SpectralMeasure.RepresentsBorel`,
  `pvmUnbFunctionalCalculus`, `functionalCalculus_polynomial_borel`). Deleted
  s905, road-001 step B: the tfc chain (`cauchySeq_tfc`, `ib_indep`,
  `integralUnbounded_eq_limUnder`, `norm_integralBounded_le`, `tendsto_tfc`;
  successors `cauchySeq_pvmBorelOp_symTrunc`, `pvmBorelOp_congr'`,
  `tendsto_pvmUnbOp`, `norm_pvmBorelOp_apply_le_sharp`).
* **6** — the Stone's-theorem block (`stones_theorem_forward`,
  `spectralGenerator_extends` / `_restriction`, and their `_unconditional`
  companions). This is the headline-road group, the only one with no
  zero-consumer shortcut, and the one whose migration is a construction rather
  than a deletion. All six DELETED s905 (road-001 step A); the `_borel` twins
  (s904) are the live forms.
* **1** — `RiemannHypothesis.diagonalBKSpectralMeasure_represents`.
* **2** — the refutations themselves
  (`integralBounded_indicatorBdd_tendsto_axiom_yields_false`,
  `IndicatorBddRefutation.integralBounded_bad_eq_zero`). These carry it on
  purpose: s804's rule that a refutation must speak about the object the axiom
  is about. They are not migration targets and must not be counted as debt.

**Two follow-up measurements, s834–s835, both correcting an inference this
section made when it was written.**

*The Stone block is deferrable, not urgent.* §14h's first draft called the six
`stones_theorem_forward` / `spectralGenerator_*` carriers "the one whose
migration actually costs something", inferring live dependence from "this is a
headline road". Measured s834 over all of `PhysProof/`: **zero cross-file code
uses**. Every mention outside `StonesTheorem.lean` — `WightmanAxioms.lean:572`,
`ScalarField.lean:958`, `MathLibDebt.lean:922` — is docstring prose, and the
Wightman one is correctly hedged (it says a construction site *of that shape*
would discharge the W2 field, not that the file uses it). The group is not
deletable — it is the honest content of Stone's theorem — but nothing in code
is waiting on it.

*The integral core's migration is confined to `Analysis/`.* Measured s835 over
`PhysProof/Physics/`, `/Bridge/` and `/Targets/`: 31 occurrences of the tokens
`integralBounded` / `integralUnbounded` (excluding `integralBoundedContinuous`).
**Six are code, and every one of the six names `integralBoundedB`** — the
Borel-grade successor. The other 25 are docstring prose. The layer above the
spectral stack has already moved; the 26 + 9 replaceable declarations have no
consumers outside their own layer to re-route.

Taken together with the 19 deletable (17 + 2, both filed), the honest shape of
the remaining road is: nothing on it is blocked on new mathematics, nothing
above `Analysis/` is waiting on it, and its actionable half is two level-2
approvals.

**The pin below is the nesting claim, two-sided.** `integralBounded` (the
witness was `integralBounded_one` until its deletion at s905, road-001 step C)
carries the first axiom and NOT the second, so it witnesses that the two sets
are genuinely different (34 ⊊ 70) rather than equal; §14e pinned (until s905,
when `PVMRepresents` was deleted) that it carried both, witnessing that they do meet. If a future repair
makes `integralBounded` clean, or makes it acquire the second axiom, this
section's partition is wrong and the build says so.

**s905 (road-001 step D):** the second axiom was DELETED, so the negative half
of the pin below is vacuously green by design (deletion, not rename — the s797
precedent) and the 34 ⊊ 70 nesting is now a historical measurement; the positive
half still bites. -/

assert_uses_axiom_matching PhysProof.ProjectionValuedMeasure.integralBounded uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.ProjectionValuedMeasure.integralBounded uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

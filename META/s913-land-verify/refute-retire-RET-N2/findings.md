# refute-retire-RET-N2 — findings (appended as established)

## F1 [REASONED, code-read] The elab reads no file; the registry sentence is hardcoded
PhysProof/Util/AxiomCarriers.lean:596-609. Body: `env.constants.fold` over `.axiomInfo` only, then
`throwError` with the literal text "The registry (.refuted-axioms.json) records this name as retired".
No IO, no file read. Introduced in a44af0465 (road-001 U6, 2026-09-19) when the only two uses
(PhysProof.lean:663,665) were refutation-retired axioms that ARE in the registry's `retired` list.
RET-N2's core claim reproduces.

## F2 [REASONED, data-read] Registry does not record the s913 name
`grep -c vanishes_off_spectrum .refuted-axioms.json` = 0. `.refuted-axioms.json`: axioms[] = 0,
retired[] = 7 (adjointFieldMap_exists_axiom, constructSpectralPVM_domain_scalarMeasure_axiom,
bisectLimit_is_eigenvalue_axiom, bisectNth_converges_to_ith_axiom, freeScalarField_fieldMap_map_add_axiom,
integralBounded_indicatorBdd_tendsto_axiom, weighted_stepFun_L2_convergence). Registry description
scopes it to KERNEL-REFUTED axioms, so a proof-retired axiom is correctly absent — the mismatch is
in the gate's message, not in the registry.

## F3 [REASONED, code-read] The finding is UNDER-LOCATED: the docstring carries the same assumption
AxiomCarriers.lean:545-546 "the successor guard ... once a refuted axiom is finally gone" and
:563-564 "It says nothing about whether the mathematics the axiom asserted is true (here it is
false and kernel-refuted)". Both presuppose a refutation-retirement. The s913 pin at
PhysProof.lean:898 is the first proof-retirement use. Same defect class, two more locations.

## F4 [KERNEL-CHECKED] The registry sentence IS emitted at failure time
retn2_01_message_capture.lean (imports only PhysProof.Util.AxiomCarriers; plants
`axiom PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum : True`; runs the root gate line): rc=1, stderr =
"assert_axiom_retired failed: an axiom matching '…vanishes_off_spectrum' IS declared in this environment.
 The registry (.refuted-axioms.json) records this name as retired, so either the deletion was reverted or a new
 axiom has taken the retired name. Neither may pass silently.  - PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum".
`grep -c refuted-axioms.json` on the output = 1. Independent reproduction of the retire lens's R3a; the sentence is not
just in source, it is what a future reader would see.

## F5 [KERNEL-CHECKED] The name is a theorem retired by PROOF, so the registry is correctly silent about it
retn2_02_theorem_status.lean (import PhysProof.Targets.ItFromBitBridge; #print axioms): rc=0,
"'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]".
Declared `theorem` at ItFromBitBridge.lean:481. Not refuted → correctly absent from a registry whose description scopes it to
KERNEL-REFUTED axioms. Fixing this by ADDING the name to the registry would be a category error; the finding's direction
(reword the gate, leave the registry) is right.

## F6 [REASONED] Not already addressed: the landing commit did not touch the gate file
`git diff 45a20ce86 460a785f1 --stat -- PhysProof/Util/AxiomCarriers.lean` is empty.

## F7 [REASONED] Second wording defect the finding missed: "the deletion was reverted"
For a NAME-PRESERVING retirement (PhysProof.lean:888 "a name-preserving retirement") nothing was deleted — the `axiom`
keyword became `theorem` at the same name. "Deletion was reverted" presupposes the s906 pattern (name gone). Same class as
the registry sentence: the message was written for the only use case that existed on 2026-09-19.

## F8 [REASONED] The suggested fix is correct but lossy
It cites no declarations, is registry-independent, and would be true for both use cases. But it DROPS a genuinely useful
pointer: for refutation-retired names (the two s906 pins, PhysProof.lean:663,665) `.refuted-axioms.json` `retired[]` holds
the refutation theorem names and the reason for deletion (e.g. the weighted_stepFun_L2_convergence entry names three
refutation theorems and the s902 indicator-calculus consequence). A better fix keeps that pointer conditionally, and also
repairs the docstring (:545-546, :563-564) and "deletion" → "retirement".

## VERDICT: refuted = false. Severity stays LOW. Claim under-located (docstring + "deletion" wording); fix under-scoped.

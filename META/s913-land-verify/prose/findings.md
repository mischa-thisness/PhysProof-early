# prose lens findings (s913 land verify, commit 460a785f1 vs 45a20ce86)

## F-P1-01 (info, REASONED via git grep) — all cited declaration names in the changed prose resolve
Grepped 60 names cited in the added/changed docstrings (ItFromBitBridge, MathLibDebt, StonesTheorem,
SpectralMeasure, SpectralTheorem, Spectrum, BorelGradeCalculus, BorelGradeUnbounded header, charter).
Every one resolves to a live declaration in PhysProof (or Mathlib for not_subsingleton_iff_nontrivial,
TopologicalSpace.countable_cover_nhdsWithin), EXCEPT stones_unitary_uniqueness_axiom and
stones_quotient_convergence_axiom, which the s336 postmortem names as a never-declared intended
decomposition (the s913 edit adds "(never declared)" for the first — checked separately below).
File locations noted: eq_unbOperatorB_of_spectralMeasure BGU:1264, proj_Ioo_eq_zero_of_forall_mem_resolventSet
BGU:1760, proj_eq_zero_of_subset_of_toBorelPVM BGU:1773, representsBorel_of_structure BGU:1296,
spectral_theoremB_operator BGU:637, spectral_correspondenceB BGU:955, pvmBorelOp_mul SpectralMeasure:3502
(> pvmBorelOp_mul_indicator at :3157, so "later in this file" is correct), pvmUnbOperator_isSelfAdjoint BGU:1035,
IsSelfAdjoint.isClosed Adjoint.lean:501, diagGapOperator DiagonalMassGap:183, spectralBorelPVM RMKSpectralConstruction:2494,
cfcApply PVMBridge:296, nelson_analytic_vector_ess_self_adjoint_axiom AnalyticVector:239, spectralPVM_exists_axiom PVMBridge:565.

## F-P1-02 (low, REASONED via git log) — "ledgered s647" is off by one: the ledger entry was added by the s648 commit
MathLibDebt.lean:773-774 (s913-rewritten RETIRED note) says "(session 258, ledgered s647)". `git log -S'"mathlib_debt_spectralMeasure_vanishes_off_spectrum"' -- PhysProof/Axioms/MathLibDebt.lean`
gives df4022966 (2026-06-12, "s648: execute the full source audit") as the commit that first added the string; JOURNAL/session-648.md
mentions vanishes_off_spectrum, JOURNAL/session-647.md does not. The "ledgered s647" wording was inherited from the pre-s913
entry (and two sibling entries at :742/:758 say the same); it was re-asserted rather than checked. Fix: "ledgered s648".

## F-P1-03 (info, REASONED via git log) — session/history claims that check out
- axiom introduced s258: commit 16e7ab9ef 2026-04-21 "session 258 ... (+ 2 Mathlib-debt axioms)" — "axiom from session 258 to session 913" TRUE.
- stone_quotient_tendsto / spectral_stone_quot_conv: 85abbe7ec 2026-08-07 "s798: Bundle D — the s209 Stone-quotient hypothesis is DISCHARGED"; s797 commits the same day (Bundles C/D). "the s797/798 arc" TRUE.
- stones_theorem_forward_borel_unconditional / spectralGenerator_extends_borel_unconditional: 4d835f988 2026-09-17 "agent s904" — "(s904)" TRUE.
- pvmBorelOp_mul: e1b440869 2026-08-31, surrounded by s902 heartbeat/journal commits — "(pvmBorelOp_mul, s902)" TRUE.
- PVMRepresentsBorel: 508b401eb 2026-09-01 (s902) — "s902" TRUE; PVMRepresents deleted 41dda119a "agent s905" — "original deleted s905" TRUE.
- commit 000be0c94 (cited in the commit message) exists: "s913: the unbounded Borel spectral calculus, born identified".
- stones_unitary_uniqueness_axiom "(never declared)": `git log -S'axiom stones_unitary_uniqueness_axiom'` is empty across history — TRUE.
- PLAN.md: §3 line 126 carries the "uniqueness is elementary" claim; "Unit 5+" is at line 142 inside §4; Unit 4 named at line 138 — the "PLAN.md §3", "§4 Unit 5+", "Units 0-4" citations are TRUE.
- META/audit-2026-09-03/ exists with U14__audit findings; META/s913-verify/identify/table.md carries findings DIAG-01 (A7), STEPB-01 (B3), STONE-01 (B12), CFC-01 (B15), TRUNC-01, and the two "reasoned, not probed" residual pairs B19 (resolvent as operator equality) and B20 (bounded transform) — the BGU header's "residual unidentified pairs ... each reasoned only" is TRUE.
- META/s913-verify/honesty/lensA_02_nontrivial_inherited.lean and META/s913-verify/support/lensU4_04_mutant.lean exist.
- `assert_pure_kernel` (Util/AssertPureKernel.lean:68-76) collects axioms and fails unless the set minus {propext, Classical.choice, Quot.sound} is empty — PhysProof.lean's "fails unless the theorem's closure is exactly the kernel three" is accurate (a closure that is a strict SUBSET of the three also passes, which is a weaker-than-"exactly" reading but harmless).
- Counts: BGU §10 spans lines 1544–1780 = 236 lines ("~250 lines" OK). SpectralUniqueness.lean: 31 lines mention stepApprox, 22 whole-word `stepApprox` tokens ("some thirty sites" is at the generous end; acceptable).
- Charter's quoted statement of spectral_theoremB_operator matches BGU:637-640 exactly ([Nontrivial H], ∃! E, RepresentsBW ∧ T = unbOperatorB E idℂ idℂ_measurable).
- bit_implies_it_unconditional (ItFromBitBridge:704-722) takes `hE_support : SpectralMeasureSupportsSpectrum E` — the PLAIN's "the reverse direction still takes the forward support fact as a hypothesis" and the docstring's "still taken as the hypothesis hE_support by the callers" are TRUE.
- No Borel→all-sets constructor: `git grep -E 'BorelPVM H\) *: *ProjectionValuedMeasure H'` is empty — "no Borel→all-sets constructor exists" TRUE (by grep).

## F-P3-01 (info, KERNEL-CHECKED) — every declaration the Stone docstring / s336 postmortem cites resolves, with the stated meaning
Probe META/s913-land-verify/prose/lensP_01_stones_names.lean (rc=0, no sorry). All of PhysProof.stones_theorem_forward_borel_unconditional,
spectral_stone_quot_conv, stone_quotient_tendsto, spectralGenerator_extends_borel_unconditional,
StronglyContUnitaryGroup.generator_domain_invariant, StronglyContUnitaryGroup.generator_commutes_value, BorelPVM.offDiagOpB_mul,
BorelPVM.offDiagOpB_adjoint, BorelPVM.unbOperatorB, BorelPVM.spectral_theoremB_operator, BorelPVM.spectral_correspondenceB,
stones_theorem_reverse, spectralUnitaryOp_eq_pvmBorelOp, stones_theorem_bijection_nontrivial_axiom, not_subsingleton_iff_nontrivial #check.
`#print axioms`: stones_theorem_forward_borel_unconditional, spectral_stone_quot_conv, spectralGenerator_extends_borel_unconditional,
stones_theorem_reverse, spectralUnitaryOp_eq_pvmBorelOp, BorelPVM.spectral_correspondenceB all "[propext, Classical.choice, Quot.sound]".
Meanings match the prose: generator_domain_invariant = U(s) preserves D(A); generator_commutes_value = A U(s) x = U(s) A x;
forward_borel_unconditional takes RepresentsBorel and yields ∃ G with mutual extension; spectral_theoremB_operator has [Nontrivial H].

## F-P4-01 (info, KERNEL-CHECKED) — statement unchanged character for character; theorem and consumer pure kernel; `_hab` dispensable
Textual diff of the binder/conclusion block of `axiom ...` at 45a20ce86 vs `theorem ...` at 460a785f1 (with ` := by` stripped): IDENTICAL.
Probe lensP_02_bridge_kernel.lean (rc=0): '#print axioms' of mathlib_debt_spectralMeasure_vanishes_off_spectrum, bit_implies_it_unconditional,
eq_unbOperatorB_of_spectralMeasure, BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet, ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM,
UnboundedOperator.norm_le_of_mem_resolventSet: all "[propext, Classical.choice, Quot.sound]"; env.find? reports THEOREM.
`vanishes_off_spectrum_no_hab` (same conclusion, `_hab` binder dropped; a ≥ b branch via Set.Ioo_eq_empty + proj_empty) compiles pure kernel:
the binder is dispensable, so "_hab is not used" is TRUE of the proof.

## F-P1-06 (low, REASONED) — "as it was not used by the axiom's consumers" is a misleading justification
ItFromBitBridge.lean:475-476. The one consumer (bit_implies_it_unconditional, :771) DOES supply the binder (`hΔ₀_real_pos`); it could not
have "not used" it. What is true (kernel-checked above) is that the hypothesis is mathematically redundant — Ioo a b = ∅ when a ≥ b.
Suggested: "`_hab` is not used by the proof — for a ≥ b the interval is empty and the conclusion is `proj_empty`; the binder is kept so the
statement is unchanged."

## F-P1-10 (info, KERNEL-CHECKED) — BGU's import closure does not reach StonesTheorem or HilleYosida
Probe lensP_03_bgu_closure.lean (rc=0): env.contains false for PhysProof.stones_theorem_reverse, spectralUnitaryOp, stone_quotient_tendsto,
StronglyContUnitaryGroup, integrable_sq_of_bddAbove_clampIntegrals, UnboundedOperator.resolvent_left_inverse; moduleNames does not contain
StonesTheorem or HilleYosida; exists_band_proj_zero_of_mem_resolventSet present. The header's "none of whose closures reach StonesTheorem" is TRUE.

## F-P1-04 (medium, REASONED) — the Stone-port "Home" sentence contradicts itself in two files
StonesTheorem.lean (retirement path, "Home: a new leaf above both this file and `BorelGradeUnbounded.lean` (the leaf must not import this file)")
and MathLibDebt.lean ("A new leaf above both StonesTheorem.lean and BorelGradeUnbounded.lean (import direction forces it: the leaf must not
import StonesTheorem)"). A module ABOVE StonesTheorem imports it; the same paragraph builds Φ "from the port and stones_theorem_reverse",
which lives in StonesTheorem. The constraint that exists (PLAN.md:44, BGU header) is that BorelGradeUnbounded must not import StonesTheorem —
which is WHY the port cannot live in BGU and must be a new leaf above both. The parenthetical was transplanted from the BGU constraint.
Suggested: "(import direction forces it: BorelGradeUnbounded must not import StonesTheorem, so the port cannot live in either file)".

## F-P1-05 (medium, REASONED) — "name-preserving per docs/AXIOM-DISCHARGE-PROTOCOL.md" cites the protocol for a convention it does not state
ItFromBitBridge.lean:473-474 and MathLibDebt.lean (RETIRED note). grep -i 'name-preserving|same name|rename|preserv' in docs/AXIOM-DISCHARGE-PROTOCOL.md:
the only "preserve" hits are "Preserve the axiom's stated strength" (:82), "Preserve as principled axioms" (:115), "Preserve the original
statement" (:121). Nothing prescribes or names a name-preserving retirement. Suggested: cite the protocol for "the original statement is
preserved" (its :121 rule) and drop "name-preserving per ...", or say "(name and statement kept; cf. the s339 retirement of
mathlib_debt_spectralMeasure_Ici_nonzero_of_excited in this file, the precedent)".

## F-P1-07 (low, REASONED) — "the vanishing theorem below" points the wrong way
ItFromBitBridge.lean:699 (bit_implies_it_unconditional docstring, a sentence s913 edited): the theorem is at :481, ABOVE. Say "above".

## F-P1-08 (low, REASONED) — BGU header import list omits one PhysProof import
BorelGradeUnbounded.lean:150 "This module's PhysProof imports are BorelGradeCalculus, SpectralUniqueness, SpectralTheorem, ClampedIntegral and
DiagonalRepresents"; :173 also imports PhysProof.Util.AssertPureKernel. Harmless for the closure claim; say "mathematical imports".

## F-P1-09 (low, REASONED) — "spectral_correspondenceB : BorelPVM H ≃ {T // T.IsSelfAdjoint}" names an Equiv the declaration is not
docs/YANG-MILLS-CONSTRUCTION.md:102 and MathLibDebt.lean: spectral_correspondenceB is `Function.Bijective (fun E => ⟨unbOperatorB E idℂ _, _⟩)`
(probe lensP_01), not an Equiv term. Content-equivalent via Equiv.ofBijective; wording should say "the bijection (Function.Bijective) ...".

## F-P2-01 (medium, REASONED) — PUBLISHED: the Bootstrap paper still says the axiom is "named-but-not-retired" at a stale line
Papers/bootstrap/index.html:901 and :952 (Version 0.1) and its served copy dashboard/src/assets/bootstrap-paper.js:5: "The one in-scope L3
axiom is named-but-not-retired. The mathlib_debt_spectralMeasure_vanishes_off_spectrum axiom at Targets/ItFromBitBridge.lean:359 ... Its
retirement plan is the Mathlib unbounded-spectral-theorem upstream, or in-house construction". Since 460a785f1 it is a theorem at :481,
pure kernel, and bit_implies_it_unconditional is pure kernel. The paper is a versioned document: correct via a V0.2 note rather than silently.
Corrected sentence (for :952): "The one in-scope L3 axiom at the time of V0.1, mathlib_debt_spectralMeasure_vanishes_off_spectrum
(Targets/ItFromBitBridge.lean), was retired to a theorem of the same name and statement in session 913, proved in-house from the Borel-grade
support lemma (BorelGradeUnbounded.lean §10); bit_implies_it_unconditional now rests on the kernel's three standard axioms only."
For :901: "The reader should know there was one at V0.1: ... — a theorem since session 913; the audit's scope-axiom inventory for this pillar is now empty."

## F-P2-02 (medium, REASONED) — PUBLISHED: the ItFromBitBridge module page calls it a Mathlib-debt axiom
Papers/modules/PhysProof_Targets_ItFromBitBridge.html:154-155 ("(Mathlib-debt axiom: spectral measure vanishes off the spectrum.) ... It is
taken as an explicit axiom rather than a hypothesis ... Known approach: ... Difficulty: ...") and its source record .papers-db:664.
Corrected: "(Theorem, session 913 — formerly a Mathlib-debt axiom, session 258: spectral measure vanishes off the spectrum.) If a < b and no
real r ∈ (a, b) lies in σ(T), then E(S) = 0 for every S ⊆ (a, b). Proved by transferring E to Borel grade, the band estimate against the
resolvent bound at each point of (a, b), and a countable subcover; it rests on propext, Classical.choice and Quot.sound only."
Note (memory papers_export_traps): .papers-db is BEHIND some module pages; regenerate from the record, do not hand-edit only the HTML.

## F-P2-03 (low, REASONED) — paper SOURCE files for the Bootstrap paper still carry the axiom framing
Papers/bootstrap/CHAPTER-PLAN.md:613,662 ("The single canonical-scope axiom"); Papers/bootstrap/drafts/09-reproducibility.tex:5 (comment);
Papers/bootstrap/predrafting/{SUMMARY.md:24,55,160,221; 03-axiom-inventory.md:49,65,120,183,211; COHERENCE-PASS.md:224;
01-reproducibility-audit.md:61,82,108}; Papers/riemann/predrafting/01-reproducibility-audit.md:65. The predrafting/ files are dated audit
records (leave); CHAPTER-PLAN.md and the .tex draft feed a rebuild of index.html and should carry the s913 retirement so a rebuild does not
re-publish the stale claim. Corrected CHAPTER-PLAN:613: "The single canonical-scope axiom of V0.1 (... retired to a theorem s913) ...".

## F-P2-04 (low, REASONED) — registry: scripts/detect-allsets-quantification.py:240-246 still dispositions "this axiom"
Entry text: "so this axiom is currently carrying by assumption what the type should carry by construction. Disposition: ... the axiom may be
restatable over the tie; queue item". It is a theorem since s913; the disposition is moot. Corrected: "RETIRED s913 — a theorem of the same
statement, proved from the Borel-grade support lemma; the all-sets quantification it inherits from SpectralMeasure is now discharged by
proof, not assumed."

## F-P2-05 (info, REASONED) — generated caches and dated shards still list it as an axiom; no edit needed
.axiom-dependency-matrix.json (21 hits), .trust-factors.json / .prev (15 each), .sorry-db(.prev-briefing) attempt reason text,
.file-confidence-shards/F.md:67 (a rating shard dated 2026-05-08, "1 declared L3 axiom"). These refresh on `make end` / the next census; the
F.md shard is a dated record. docs/pillar-criteria.json bootstrap "scope_axioms": [] — no stale registry entry there. No hit in README.md,
ROADMAP.md, CLAUDE.md, AUTONOMY/DIRECTIVES/PROTOCOLS/OPERATIONS, or any docs/*.md other than the updated charter.
Historical dirs (JOURNAL/, META/, reports/) carry the remaining hits; not to be edited.

## F-P1-11 (info, REASONED) — other changed-prose claims that check out
- SpectralMeasure.lean: pvmBorelOp_mul (:3502) is later in the file than pvmBorelOp_mul_indicator (:3157); IsSelfAdjoint.isClosed is Adjoint.lean:501;
  no `pvmUnbOperator`-closedness theorem exists (grep), matching "not a separate named theorem"; pvmRepresentsC_iff_pvmRepresentsBorel BGU:1226.
- SpectralTheorem.lean: SpectralMeasure.ofBorelCalculus BGU:1283 and representsBorel_of_structure BGU:1296 are in the same downstream module (BGU imports SpectralTheorem, BGU:170).
- Spectrum.lean: resolvent_left_inverse is HilleYosida.lean:689; BorelPVM.exists_band_proj_zero_of_mem_resolventSet BGU:1704.
- BorelGradeCalculus.lean: pvmBorelOp_eq_offDiagOpB BGU:992 and pvmUnbOperator_eq_unbOperatorB BGU:1011 are in §7 (975-1049); pvmBorelOp_stepSymbol SpectralMeasure.lean:4368.
- BGU §9b docstring constants match the code: lamC = 2^k, fsq = t², x0 = e₀ (lp.single 2 0 1), yC = (1/2)^k.
- BGU header: "s913 honesty sweep proved the binder-free form" — lensA_02_nontrivial_inherited.lean:37 states spectral_correspondenceB without [Nontrivial H];
  "planted mutant ... fails at the planted line and carries sorryAx" — lensU4_04_mutant.out: linarith error at :157 and sorryAx in the axiom list.
- Charter: StonesTheorem.lean path exists; StoneTheorem.lean does not; nelson_analytic_vector_ess_self_adjoint_axiom AnalyticVector.lean:239.
- StonesTheorem: "Mathlib v4.30" matches lean-toolchain v4.30.0-rc1; postmortem item 2 (unchanged) is still accurate — stones_theorem_forward_borel (:2254) still takes h_stone_quot_conv.
- assert_axiom_retired (AxiomCarriers.lean:541-601) matches on `.axiomInfo` only, so a theorem of the same name passes — PhysProof.lean's description is accurate.

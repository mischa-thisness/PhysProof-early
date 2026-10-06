# refute-identify-I4-c findings

## R1 (info, KERNEL-CHECKED) Both lemmas exist at the cited lines, under PhysProof.BorelPVM, pure kernel
- StonesTheorem.lean:2949 `norm_offDiagOpB_sub_unbOpB_sq`, :3296 `mem_unbDomainB_idℂ_iff`; section StonePortB (:2922) / namespace BorelPVM (:2926), no `end` before :3300.
- Probe lensI4c_01_axioms.lean rc=0: both `#print axioms` = [propext, Classical.choice, Quot.sound]. No sorry warning.
- Neither type mentions expFun/stoneGroupB/StronglyContUnitaryGroup: the "no Stone content" claim reproduces (REASONED from the printed types).

## R2 (low, REASONED) The word "leaf" in the finding is false; the substantive claim survives
- StonesTheorem.lean is imported by AntiunitaryBorelConjugation.lean, PVMIntegrationAxiomAudit.lean, Physics/QFT/Axioms/WightmanAxioms.lean and PhysProof.lean (grep). It is not a leaf.
- "unusable by modules below StonesTheorem" is true by definition of "below"; the mis-statement is the title's "leaf".

## R3 (info→strengthens fix, REASONED) `mem_unbDomainB_idℂ_iff` is already proved INLINE twice in BorelGradeUnbounded.lean
- BGU:607-610 (inside `eq_unbOperatorB_of_dom_tie`, `hmem`) and BGU:925-927 (inside `representsBW_unbOperatorB`, first bullet, `show x ∈ unbDomainB E idℂ ↔ _`) run the identical script `rw [mem_unbDomainB]; simp only [norm_idℂ_sq]`.
- So "no duplicate exists" is true only at declaration level; the shape is in the tree twice as inline goals. The relocated lemma has two immediate consumers.

## R4 (info, REASONED) The seven "no prior lemma of the same shape" names check out
- Each of stoneQuotFun_measurable (StonesTheorem:3209), symTrunc_eq_indicator_mul (BGU:2035), proj_compl_apply_of_proj_eq_zero (BGU:2290), bandInvSym (BGU:2197), scalarPVMMeasureB_offDiagOpB (BGU:2048), offDiagOpB_unbOpB (BGU:2120), unbOpB_offDiagOpB (BGU:2161) has exactly one declaration site; shape greps (`scalarPVMMeasureB E (offDiagOpB`, `‖offDiagOpB … - unbOpB`, `unbDomainB E idℂ ↔`) find no prior standalone lemma. Adjacent-not-duplicate: proj_compl (BorelPVM.lean:269, SpectralMeasure.lean:751), proj_compl_mulB (BorelGradeCalculus:1412), symTrunc_* (SpectralMeasure 3728-4089, more than the cited 3728-3745 but same point).

## R5 (low, REASONED) The suggested fix cites a "§11c commit" that exists nowhere
- grep "11c" across META/, docs/, PhysProof/, and every META/s913-stone-verify/*/findings.md: zero hits. BGU has §11 and §11b only. The fix conditions relocation on an unnamed, unplanned commit.

## R6 (low, REASONED) The fix's "§3" target is wrong for the second lemma
- `mem_unbDomainB_idℂ_iff` uses `norm_idℂ_sq`, defined at BGU:588 (§4). It cannot be placed in §3 (:402-495) without also moving `norm_idℂ_sq`. Natural home: §4 immediately after `norm_idℂ_sq` (:590), then used at :607-610 and :925-927.
- `norm_offDiagOpB_sub_unbOpB_sq` depends on tendsto_unbOpB (BGU:354, §2), offDiagOpB_sub / norm_offDiagOpB_apply_sq (BorelGradeCalculus), symTrunc_* (SpectralMeasure, opened globally in BGU), plus helper `norm_sub_sq_le_two_mul` (StonesTheorem:2934, must move with it). §3 (after :402) is feasible for it.

## R7 (info, KERNEL-CHECKED) Relocation is feasible: both lemmas compile verbatim from BorelGradeUnbounded alone
- Probe lensI4c_02_reloc.lean imports ONLY PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded, restates both lemmas (suffix _r) with the landed proof text plus the `norm_sub_sq_le_two_mul` helper; rc=0, no sorry warning, `#print axioms` = [propext, Classical.choice, Quot.sound] for both.
- So the finding's core claim reproduces and its fix is executable (with the corrections R2, R5, R6).

## VERDICT: refuted=false, severity low (unchanged)
- Claim correct in substance (two general BorelPVM lemmas sit above BGU, unusable beneath StonesTheorem); three defects of the finding's wording/fix: "leaf" is false (R2); "§11c commit" is unanchored (R5); §3 cannot host `mem_unbDomainB_idℂ_iff` (R6). Bonus: BGU already proves the second lemma inline twice (R3), which is the argument for the move.

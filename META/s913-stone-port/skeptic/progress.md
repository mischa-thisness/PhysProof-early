# skeptic unit — progress (COMPLETE)

## DONE
- S1 recompile.lean (= bijection/deliverable.lean verbatim, md5 85b660f6…): rc=0, 0 errors, 0 warnings,
  0 sorry (the one token is the word "sorry-free" in a docstring, line 591), 22 #print axioms lines
  all [propext, Classical.choice, Quot.sound]. Log: recompile.log.
- S2+S3 dirac_sign.lean: rc=0; stoneOpB (dirac a) t x = expFun t a • x; generator of stoneGroupB (dirac a)
  is +a•id; unbOpB (dirac a) idℂ x = a•x; on ℂ, gen value at 1 is 1 ≠ -1 (kernel); stoneGroupB δ₁ ≠ δ₂;
  stonesEquivB (diracOpB a) = stoneGroupB (dirac a); Φ(δ₁-op) ≠ Φ(δ₂-op); Φ unique given clause 3.
- S4 statement_check.lean: rc=0; pp.universes #check of axiom and proved theorem textually identical;
  proved_has_axiom_type (type_of% axiom := proved) kernel-three; axiom_has_proved_type (converse) OK;
  `@axiom = @proved := rfl` OK; consumer .equiv accepts proved witness. stones_theorem_unconditional
  (tree) still shows the axiom (expected until in-tree swap at StonesTheorem.lean:3405).
- S5 mut_gen.lean (symbol -λ): FAILS, 3 type mismatches (domain is unbDomainB E (-λ), not idℂ).
  mut_gen_refute.lean: kernel-refuted at H=ℂ, E=δ₁ (1 = -1). rc=0 kernel-three.
  mut_uniq.lean: mutant A (no hypothesis) FAILS "Unknown identifier h"; mutant B (domain-only
  hypothesis) FAILS type mismatch. mut_uniq_refute.lean: both kernel-refuted on ℂ (phase vs trivial
  group; both generator domains = ⊤). rc=0 kernel-three.
- S6: no declaration-name collisions in PhysProof/ or Mathlib for any deliverable name, EXCEPT
  PhysProof.StronglyContUnitaryGroup.exists_ne shadows Mathlib root `exists_ne` INSIDE that namespace
  (shadow.lean line 921: "Function expected at exists_ne ... ∃ G₁ G₂, G₁ ≠ G₂"); under `open ... in`
  the root one still resolves. [Nontrivial H] on stonesEquivB is forced by spectralBorelPVMUnbounded.
- Rule 6 own mutant: mut_skeptic.lean (generator value (-a)•x) FAILS (type mismatch);
  generator_stoneGroupB_dirac_apply_MUT_refuted kernel-refutes it (in deliverable).
- deliverable.lean (1199 lines = bijection deliverable ++ tail_dirac ++ tail_statement_pure ++
  tail_mut_gen_refute ++ tail_mut_uniq_refute ++ tail_own_refute): rc=0, 0 errors, 0 warnings,
  49 #print axioms lines all kernel-three. Log: deliverable.log.

## NEXT
- nothing; unit delivered.

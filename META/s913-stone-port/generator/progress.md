# generator unit — progress

## DONE (unit complete)
- deliverable.lean GREEN (rc=0), pure kernel [propext, Classical.choice, Quot.sound] on
  generator_stoneGroupB (headline), generator_stoneGroupB_domain, generator_stoneGroupB_isSelfAdjoint,
  stoneGroupB_diffQuot_eq_offDiagOpB, tendsto_stoneGroupB_diffQuot, mem_unbDomainB_idℂ_of_mem_generator_domain
  (+ the seven group-unit headlines, unchanged). Zero sorry tokens.
  Compile: timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-stone-port/generator/deliverable.lean
- File = group/deliverable.lean lines 1-293 verbatim + part_f.lean (section (f)) + all #print axioms + ends.
- Route: diffQuot = offDiagOpB (stoneQuotFun t) (symbol linearity); (⊇) DCT with dominator 4λ² (stoneQuotFun_L2_tendsto,
  measure-generic); (⊆) Fatou via integrable_of_tendsto along t_n = 1/(n+1); values via tendsto_nhds_unique hx.choose_spec;
  graph equality via UnboundedOperator.ext.
- Mutation control (mutant_f.lean, .log): headline with idℂ → iIdℂ (i·λ), same proof → compile FAILS (3 errors:
  application type mismatch at the idℂ-specific domain/value lemmas). Mutated statement KERNEL-REFUTED:
  generator_stoneGroupB_mutant_refuted [Nontrivial H] : ¬ ∀ E, (stoneGroupB E).generator = unbOperatorB E iIdℂ …,
  pure kernel, via generator_stoneGroupB_isSelfAdjoint (dirac 1) + unbOperatorB_dirac_iIdℂ_not_selfAdjoint.
- Scratch: f_generator.lean (+ .log) = identical to deliverable; part_f.lean = section (f) fragment.

## NEXT
- nothing; unit delivered. Integration target: a NEW module above StonesTheorem and BorelGradeUnbounded
  (PLAN §2: BorelGradeUnbounded must not import StonesTheorem).

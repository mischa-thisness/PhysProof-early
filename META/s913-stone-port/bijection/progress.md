# bijection unit — progress

## DONE (unit complete)
- deliverable.lean (911 lines) = generator/deliverable.lean ++ uniq/deliverable.lean (minus
  imports) ++ tail.lean. GREEN, exit 0, zero warnings, 22 `#print axioms` lines all
  `[propext, Classical.choice, Quot.sound]`. Compile:
  timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-stone-port/bijection/deliverable.lean
- New declarations (namespace PhysProof, section StoneBijectionB):
  stoneSpectralPVMB (abbrev: spectralBorelPVMUnbounded A.val A.property),
  val_eq_unbOperatorB_stoneSpectralPVMB, generator_stoneGroupB_stoneSpectralPVMB,
  stonesEquivB (the Equiv; left_inv = Subtype.ext of the generator identification,
  right_inv = eq_of_generator_eq), stonesEquivB_apply, stonesEquivB_symm_apply,
  stonesEquivB_generator, stonesBijectionNontrivialProperty_proved (hH : ¬ Subsingleton H),
  stones_theorem_bijection_nontrivial_proved (axiom's binders verbatim, outside the variable block).
- Pure kernel confirmed for: stonesEquivB, stonesEquivB_generator,
  stonesBijectionNontrivialProperty_proved, stones_theorem_bijection_nontrivial_proved
  (NO stones_theorem_bijection_nontrivial_axiom in any list).
- Mutation control (mutant_g.lean / mutant_g.log): headline unfolded with third conjunct mutated
  `∀ A, (Φ A).generator = A.val` → `∀ A B, (Φ A).generator = B.val`, same proof script →
  compile FAILS with exactly one error (Type mismatch: has `(stonesEquivB A).generator = ↑A`,
  expected `= ↑B`). Mutant KERNEL-REFUTED on H = ℂ: stonesBijectionNontrivialProperty_MUTANT_refuted,
  pure kernel, via phaseGroup ≠ trivialGroup + eq_of_generator_eq.
- Only fix needed during assembly: `idℂ` is `PhysProof.idℂ` (SpectralTheorem.lean:198), not
  `PhysProof.BorelPVM.idℂ`.

## NEXT
- nothing; unit delivered. Integration home: a new leaf importing StonesTheorem +
  BorelGradeUnbounded (the leaf must not be imported by StonesTheorem), per PLAN.md §4 "Unit 5+".

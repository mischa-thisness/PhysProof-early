import «META».«s1063-lcqft-placeholder-intended-readings».LCQFTPlaceholderReadings

/-!
MUTANT M5 -- EXPECTED TO FAIL (negative control; not part of the evidence build).

Drop the hypothesis `hP : P chaoticGlobHyp.carrier chaoticGlobHyp.dim` from
`globHypReading_not_universal` and run the same proof. The goal `P Bool 2` stays open, and
for `P = False` the statement is false: the main file proves
`falseReading_entails_antisymm` (a reading that holds nowhere entails anything). So `hP`
does real work.
-/

open PhysProof PhysProof.LCQFT PhysProof.S1063LCQFTReadings

example (P : Type → ℕ → Prop) :
    ¬ ∀ (M : GlobHypSpacetime.{0}) (c : CausalOrderOn M), P M.carrier M.dim →
      IsAntisymmOrder c.order := by
  intro h
  refine (isAntisymmOrder_iff_not_closedLoop _).1 (h chaoticGlobHyp chaoticOn ?_)
    chaoticGlobHyp_props_and_loop.2.2

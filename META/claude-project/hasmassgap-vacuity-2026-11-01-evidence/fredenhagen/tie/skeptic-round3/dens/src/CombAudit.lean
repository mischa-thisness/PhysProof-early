import FreeRealizedNotHasMassGap
open PhysProof

set_option pp.fullNames true in
#check @PhysProof.WightmanTie.SkepticRound3.free_realized_not_hasMassGap

/-- The conclusion restated with fully-qualified repo names: the repo's free net, the repo's predicate. -/
theorem comb_pin (m : ℝ) (hm : 0 < m) :
    ¬ PhysProof.HKTheory.hasMassGap (PhysProof.FreeScalarVacuumAlgebraNet.theory m hm) (2 * Real.pi * m) :=
  (PhysProof.WightmanTie.SkepticRound3.free_realized_not_hasMassGap m hm).2.2.2

/-- The theory side restated on the repo's own instance. Its statement names `freeScalarField`, so its
closure is expected to carry the locality axiom. -/
theorem comb_pin_repo_instance (m : ℝ) (hm : 0 < m) :
    (PhysProof.freeScalarField m hm).hasMassGap (2 * Real.pi * m) := by
  rw [← PhysProof.WightmanTie.freeWightman_eq]
  exact (PhysProof.WightmanTie.SkepticRound3.free_realized_not_hasMassGap m hm).2.1

#print axioms comb_pin
#print axioms comb_pin_repo_instance

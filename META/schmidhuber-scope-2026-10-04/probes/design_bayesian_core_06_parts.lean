import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Designer scoping file 6, lens "bayesian_core" (2026-10-04).  NOT library code.
S3.11-3.13 in Shannon form.  LABEL: these are re-readings of two in-tree lemmas
(`crossEntropy_prod_marginals`, `crossEntropy_self'`) plus one use of
`klDivD_eq_zero_iff`; nothing here is new mathematics. -/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {α β : Type*} [Fintype α] [Fintype β]

/-- Expected compression progress when an observer who coded the two parts
    separately learns the joint regularity: exactly the mutual information. -/
theorem parts_to_whole_progress_eq_mutualInfo (d : FinDist (α × β)) :
    crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = mutualInfo d := by
  rw [crossEntropy_prod_marginals, crossEntropy_self']
  rfl

/-- There is something to get iff the parts are dependent (full-support product). -/
theorem parts_to_whole_progress_eq_zero_iff (d : FinDist (α × β))
    (hfull : ∀ x, 0 < (d.fst.prod d.snd).prob x) :
    crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = 0 ↔ d = d.fst.prod d.snd := by
  rw [parts_to_whole_progress_eq_mutualInfo, mutualInfo_eq_klDivD_prod]
  exact klDivD_eq_zero_iff _ _ hfull

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms parts_to_whole_progress_eq_zero_iff

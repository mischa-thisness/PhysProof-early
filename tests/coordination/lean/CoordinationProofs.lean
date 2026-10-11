import CoordinationProofs.Codex
import CoordinationProofs.Claude
import CoordinationProofs.CodexDouble
import CoordinationProofs.ClaudeMapAdd

namespace CoordinationProofs

/- Integration: the two independently authored worker lemmas compose. -/
theorem totalCost_two_batches (n m c : Nat) :
    totalCost (List.replicate n c ++ List.replicate m c) = (n + m) * c := by
  rw [totalCost_append, totalCost_replicate, totalCost_replicate, Nat.add_mul]

#check totalCost_two_batches
#print axioms totalCost_two_batches
example : totalCost (List.replicate 3 7 ++ List.replicate 2 7) = 35 := by
  exact totalCost_two_batches 3 2 7

end CoordinationProofs

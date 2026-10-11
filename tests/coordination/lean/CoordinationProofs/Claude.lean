import CoordinationProofs.Common

/- Claude worker: closed-form cost of a replicated list, by induction on the length. -/
namespace CoordinationProofs

theorem totalCost_replicate (n c : Nat) : totalCost (List.replicate n c) = n * c := by
  induction n with
  | zero =>
    simp [totalCost]
  | succ k ih =>
    rw [List.replicate_succ]
    show c + totalCost (List.replicate k c) = (k + 1) * c
    rw [ih, Nat.add_mul, Nat.one_mul]
    exact Nat.add_comm _ _

#check totalCost_replicate
#print axioms totalCost_replicate

/- Concrete instance, discharged through the lemma rather than by evaluation. -/
example : totalCost (List.replicate 4 7) = 28 := by
  rw [totalCost_replicate]

end CoordinationProofs

import CoordinationProofs.Common

/- Claude worker: the total cost of a uniformly shifted list is the original
   total cost plus the shift times the length. This file uses only Common. -/
namespace CoordinationProofs

theorem totalCost_map_add (xs : List Nat) (c : Nat) :
  totalCost (xs.map (fun x => x + c)) = totalCost xs + xs.length * c := by
  induction xs with
  | nil => simp [totalCost]
  | cons x xs ih =>
    simp only [List.map_cons, totalCost, ih, List.length_cons, Nat.add_mul, Nat.one_mul]
    omega

#check totalCost_map_add
#print axioms totalCost_map_add

/- Concrete nonempty instance obtained from the lemma. -/
example : totalCost ([2, 3, 5].map (fun x => x + 1))
    = totalCost [2, 3, 5] + [2, 3, 5].length * 1 :=
  totalCost_map_add [2, 3, 5] 1

/- The same instance evaluated concretely: 3 + 4 + 6 = 13 = 10 + 3 * 1. -/
example : totalCost ([2, 3, 5].map (fun x => x + 1)) = 13 := rfl
example : totalCost [2, 3, 5] + [2, 3, 5].length * 1 = 13 := rfl

end CoordinationProofs

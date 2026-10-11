import CoordinationProofs.Common

namespace CoordinationProofs

/-- Doubling every finite list entry doubles its total cost. -/
theorem totalCost_map_double (xs : List Nat) :
    totalCost (xs.map (fun x => 2 * x)) = 2 * totalCost xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      change 2 * x + totalCost (xs.map (fun x => 2 * x)) =
        2 * (x + totalCost xs)
      exact (congrArg (fun n => 2 * x + n) ih).trans
        (Nat.mul_add 2 x (totalCost xs)).symm

#check totalCost_map_double
#print axioms totalCost_map_double

example : totalCost ([2, 3, 5].map (fun x => 2 * x)) =
    2 * totalCost [2, 3, 5] :=
  totalCost_map_double [2, 3, 5]

example : totalCost ([2, 3, 5].map (fun x => 2 * x)) = 20 := rfl

end CoordinationProofs

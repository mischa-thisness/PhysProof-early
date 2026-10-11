import CoordinationProofs.Common

namespace CoordinationProofs

/-- Concatenating finite cost lists adds their separate total costs. -/
theorem totalCost_append (xs ys : List Nat) :
    totalCost (xs ++ ys) = totalCost xs + totalCost ys := by
  induction xs with
  | nil =>
      change totalCost ys = 0 + totalCost ys
      exact (Nat.zero_add (totalCost ys)).symm
  | cons x xs ih =>
      change x + totalCost (xs ++ ys) = (x + totalCost xs) + totalCost ys
      exact (congrArg (fun n => x + n) ih).trans
        (Nat.add_assoc x (totalCost xs) (totalCost ys)).symm

#check totalCost_append
#print axioms totalCost_append

example : totalCost ([2, 3, 5] ++ [7, 11]) =
    totalCost [2, 3, 5] + totalCost [7, 11] :=
  totalCost_append [2, 3, 5] [7, 11]

example : totalCost ([2, 3, 5] ++ [7, 11]) = 28 := rfl

end CoordinationProofs

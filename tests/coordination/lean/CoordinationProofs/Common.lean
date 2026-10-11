import Std

/- A test-only finite cost model. This package is not imported by PhysProof.lean. -/
namespace CoordinationProofs

def totalCost : List Nat → Nat
  | [] => 0
  | x :: xs => x + totalCost xs

#check totalCost
example : totalCost [2, 3, 5] = 10 := rfl

end CoordinationProofs

import Mathlib
namespace FrozenWitnessProbe
def witness : Nat := 1
theorem witness_ok : 0 ≤ witness := by exact Nat.zero_le _
end FrozenWitnessProbe

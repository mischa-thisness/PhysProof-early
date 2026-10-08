import Mathlib
namespace FrozenWitnessProbe
def witness : Nat := 1
theorem witness_ok : witness ≤ 2 := by decide
end FrozenWitnessProbe

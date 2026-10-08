import PhysProof.Foundations.Computability.CounterUniversality.RecursiveEnumeration
import PhysProof.Util.AssertPureKernel

/-!
# Finite counter-machine universality

Every recursively enumerable predicate on a finite tuple of natural numbers has
an accepting finite counter machine, compiled from Mathlib's partial-recursive
TM2 representation. The number of control states and registers is not fixed at
256. This theorem therefore does not upgrade PhysProof's bounded Brainfuck
compiler to an unrestricted universality theorem.
-/
namespace PhysProof.CounterUniversality

/-- An executable inhabitant: decrement a single counter, then halt at zero. -/
def countdown : Counter.Machine Bool Unit where
  instr q := if q then .halt else .test () true false
  start := false
  halt := true
  halt_iff q := by cases q <;> simp

example : Counter.Halts countdown (fun _ => 3) := by
  refine ⟨4, ?_, ?_⟩
  · decide +kernel
  · intro t ht
    interval_cases t <;> decide +kernel

#check TM2Macro.exists_counter
assert_pure_kernel TM2Macro.exists_counter
assert_pure_kernel TM2Macro.counter_halts
assert_pure_kernel Macro.eval_dom
end PhysProof.CounterUniversality

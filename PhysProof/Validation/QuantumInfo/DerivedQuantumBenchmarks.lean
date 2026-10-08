import PhysProof.Physics.Quantum.SingletBorn
import PhysProof.Physics.Quantum.GroverThreeQubit
import PhysProof.Validation.QuantumInfo.QuantumAlgorithmBenchmarksTest

/-!
# Quantum benchmark values tied to explicit states

The recorded Grover iteration count is two. At precisely that number of
oracle/diffusion steps the explicit eight-amplitude model gives 121/128.
This is a theoretical success probability, not an experimental measurement.
The singlet bridge identifies the Bell file's correlation with a unit-state
Born expectation. `IdentityCapacityBenchmark.lean` separately connects the
one-bit benchmark with a proved operational identity-channel capacity.
-/
namespace PhysProof

theorem grover_recorded_iterations_and_derived_success :
    (grover_3qubit_iterations.value : ℝ) = 2 ∧
    GroverThreeQubit.successProbability = 121 / 128 :=
  ⟨grover_3qubit_iterations_value, GroverThreeQubit.successProbability_eq⟩

theorem singlet_benchmark_from_born (a b : ℝ) :
    SingletBorn.expectation a b = quantumCorrelation_singlet a b :=
  SingletBorn.expectation_eq_bell_correlation a b

#check grover_recorded_iterations_and_derived_success
example : (grover_3qubit_iterations.value : ℝ) = 2 :=
  grover_recorded_iterations_and_derived_success.1
assert_pure_kernel grover_recorded_iterations_and_derived_success
assert_pure_kernel singlet_benchmark_from_born
end PhysProof

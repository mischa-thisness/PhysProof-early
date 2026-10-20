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

/-- **Derived 3-qubit Grover benchmark lock.** Connects the floor of the
    Grover optimal-iteration formula `⌊(π/4)√8⌋ = 2`, the derived eight-state
    Born success probability `121 / 128` after two iterations, and the
    `GroverThreeQubitTest` consistency certificate. -/
theorem grover_three_qubit_benchmark_matches_derived :
    (grover_3qubit_iterations.value : ℝ) =
      ((⌊(Real.pi / 4) * Real.sqrt 8⌋ : ℤ) : ℝ) ∧
    GroverThreeQubit.successProbability = 121 / 128 ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) :=
  ⟨grover_3qubit_iterations_matches_derived,
   GroverThreeQubit.successProbability_eq,
   groverThreeQubitTest_consistent⟩

/-- **Derived singlet Born-rule correlation lock.** Connects the explicit
    two-qubit singlet Born expectation `SingletBorn.expectation a b` to the
    Bell singlet correlation `-cos(a - b)` and certifies exact anti-correlation
    `-1` at aligned measurement axes `b = a`. -/
theorem singlet_born_correlation_matches_derived (a b : ℝ) :
    SingletBorn.expectation a b = quantumCorrelation_singlet a b ∧
    SingletBorn.expectation a a = -1 := by
  refine ⟨SingletBorn.expectation_eq_bell_correlation a b, ?_⟩
  rw [SingletBorn.expectation_eq_neg_cos, sub_self, Real.cos_zero]

#check grover_three_qubit_benchmark_matches_derived
#check singlet_born_correlation_matches_derived
assert_pure_kernel grover_three_qubit_benchmark_matches_derived
assert_pure_kernel singlet_born_correlation_matches_derived
end PhysProof

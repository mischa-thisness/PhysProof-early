import PhysProof.Physics.Quantum.IdentityChannelCapacity
import PhysProof.Validation.InformationTheoryBenchmarksTest

/-!
# The one-bit benchmark and operational identity-channel capacity

The benchmark value equals a capacity defined through arbitrary block codes,
vanishing average error, and an unrestricted collective POVM decoder. The proof
assumes a noiseless qubit channel and no preshared entanglement; it does not assert
that the cited experiment realizes every encoding or the full asymptotic limit.
-/
namespace PhysProof

/-- A recorded benchmark value meets the derived operational ceiling. -/
theorem holevo_benchmark_eq_identity_capacity :
    (holevo_qubit_bound.value : ℝ) = Quantum.IdentityChannel.capacity := by
  rw [holevo_qubit_bound_value, Quantum.IdentityChannel.capacity_eq_one]

/-- Every achievable rate is bounded by the recorded ideal one-bit value. -/
theorem achievable_rate_le_holevo_benchmark {R : ℝ}
    (hR : Quantum.IdentityChannel.Achievable R) : R ≤ (holevo_qubit_bound.value : ℝ) := by
  rw [holevo_qubit_bound_value]
  exact Quantum.IdentityChannel.achievable_le_one hR

#check holevo_benchmark_eq_identity_capacity
#check achievable_rate_le_holevo_benchmark
assert_pure_kernel holevo_benchmark_eq_identity_capacity
assert_pure_kernel achievable_rate_le_holevo_benchmark
end PhysProof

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

/-- **Derived operational identity-channel capacity lock.** Connects the
    proved operational noiseless-qubit capacity `Quantum.IdentityChannel.capacity`
    to the recorded `holevo_qubit_bound` central value, its 1σ interval, and
    the `HolevoQubitTest` consistency certificate. -/
theorem holevo_identity_capacity_matches_derived :
    (holevo_qubit_bound.value : ℝ) = Quantum.IdentityChannel.capacity ∧
    Quantum.IdentityChannel.capacity ∈ holevo_qubit_bound.interval ∧
    TestablePrediction.isConsistent (alpha := HolevoQubitTest) := by
  refine ⟨holevo_benchmark_eq_identity_capacity, ?_, holevoQubitTest_consistent⟩
  rw [Quantum.IdentityChannel.capacity_eq_one]
  simp only [Measurement.interval, Set.mem_Icc, holevo_qubit_bound]
  constructor <;> norm_num

/-- **Derived operational achievable-rate Holevo bound lock.** Every
    operationally achievable rate `R` on the noiseless qubit channel is bounded
    by `Quantum.IdentityChannel.capacity`, by `(holevo_qubit_bound.value : ℝ)`,
    and by the upper edge of `holevo_qubit_bound.interval`. -/
theorem holevo_achievable_rate_matches_derived {R : ℝ}
    (hR : Quantum.IdentityChannel.Achievable R) :
    R ≤ Quantum.IdentityChannel.capacity ∧
    R ≤ (holevo_qubit_bound.value : ℝ) ∧
    R ≤ (holevo_qubit_bound.value : ℝ) + holevo_qubit_bound.uncertainty := by
  have h1 : R ≤ (holevo_qubit_bound.value : ℝ) :=
    achievable_rate_le_holevo_benchmark hR
  refine ⟨?_, h1, ?_⟩
  · rwa [← holevo_benchmark_eq_identity_capacity]
  · have hnn : (0 : ℝ) ≤ holevo_qubit_bound.uncertainty := by
      exact_mod_cast holevo_qubit_bound.uncertainty_nonneg
    linarith

#check holevo_identity_capacity_matches_derived
#check holevo_achievable_rate_matches_derived
assert_pure_kernel holevo_identity_capacity_matches_derived
assert_pure_kernel holevo_achievable_rate_matches_derived
end PhysProof

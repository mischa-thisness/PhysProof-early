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

/-- **Derived zero-error computational-basis code and `log₂ 2` capacity lock.**
    Connects `Quantum.IdentityChannel.basisCode` (`averageError = 0` at every block length `n`
    and block rate `= capacity` for `0 < n`), the dimensional identity `capacity = Real.logb 2 2`,
    the band-rule equality `HolevoQubitTest.theoreticalBound = [0, capacity + σ]`, and membership
    of `capacity` in `HolevoQubitTest.theoreticalBound`. -/
theorem idcap_w7_basis_code_and_log2_dim_matches_derived :
    (∀ n : ℕ, Quantum.IdentityChannel.averageError (Quantum.IdentityChannel.basisCode n) = 0) ∧
    (∀ {n : ℕ}, 0 < n →
      Real.log ((Quantum.IdentityChannel.basisCode n).messages : ℝ) / Real.log 2 / (n : ℝ) =
        Quantum.IdentityChannel.capacity) ∧
    Quantum.IdentityChannel.capacity = Real.logb 2 2 ∧
    TestablePrediction.theoreticalBound (alpha := HolevoQubitTest) =
      Set.Icc 0 (Quantum.IdentityChannel.capacity + (holevo_qubit_bound.uncertainty : ℝ)) ∧
    Quantum.IdentityChannel.capacity ∈
      TestablePrediction.theoreticalBound (alpha := HolevoQubitTest) := by
  have hcap_log : Quantum.IdentityChannel.capacity = Real.logb 2 2 := by
    rw [Quantum.IdentityChannel.capacity_eq_one, holevo_qubit_ceiling_eq_log2_dim]
  refine ⟨Quantum.IdentityChannel.basisCode_error, ?_, hcap_log, ?_, ?_⟩
  · intro n hn
    rw [Quantum.IdentityChannel.basisCode_rate hn, Quantum.IdentityChannel.capacity_eq_one]
  · rw [hcap_log]
    exact holevo_bound_eq_ceiling_plus_sigma
  · exact holevoQubitTest_consistent holevo_identity_capacity_matches_derived.2.1

/-- **Derived finite-block converse, achievability of the Holevo benchmark, and falsifier lock.**
    Connects the finite-block rate upper bound `code_rate_bound` (`≤ holevo_qubit_bound.value + 1/n`
    whenever `averageError ≤ 1/2`), operational achievability of `holevo_qubit_bound.value`,
    operational non-achievability of `holevo_superluminal_claim.value`, and both Holevo falsifiers
    (`holevo_sub_capacity_falsified`, `holevo_superluminal_rate_falsified`). -/
theorem idcap_w7_finite_block_converse_and_falsifiers_matches_derived :
    (∀ {n : ℕ}, 0 < n → ∀ C : Quantum.IdentityChannel.Code n,
      Quantum.IdentityChannel.averageError C ≤ 1 / 2 →
      Real.log (C.messages : ℝ) / Real.log 2 / (n : ℝ) ≤
        (holevo_qubit_bound.value : ℝ) + 1 / (n : ℝ)) ∧
    Quantum.IdentityChannel.Achievable (holevo_qubit_bound.value : ℝ) ∧
    ¬ Quantum.IdentityChannel.Achievable (holevo_superluminal_claim.value : ℝ) ∧
    ¬ holevo_qubit_bound.consistentWith (Set.Icc (0 : ℝ) (1 / 2)) ∧
    ¬ holevo_superluminal_claim.consistentWith
        (TestablePrediction.theoreticalBound (alpha := HolevoQubitTest)) := by
  refine ⟨?_, ?_, ?_, holevo_sub_capacity_falsified, holevo_superluminal_rate_falsified⟩
  · intro n hn C he
    rw [holevo_qubit_bound_value]
    exact Quantum.IdentityChannel.code_rate_bound hn C he
  · rw [holevo_qubit_bound_value]
    exact Quantum.IdentityChannel.one_achievable
  · intro hach
    have hle := Quantum.IdentityChannel.achievable_le_one hach
    norm_num [holevo_superluminal_claim] at hle

/-- **Derived Hilbert-space dimension trace bound, finite-block message-count converse,
    and basis codebook scaling lock.** Connects
    `Quantum.IdentityChannel.code_success_dim_bound` (`≤ 2^n`),
    `Quantum.IdentityChannel.code_messages_bound` (`≤ 2 · 2^n` when `averageError ≤ 1/2`),
    and the computational-basis codebook size `(basisCode n).messages = (2 · capacity)^n`
    to the single-qubit (`n = 1`) codebook size `2 · holevo_qubit_bound.value` and membership
    of the 1σ lower edge `holevo_qubit_bound.value - σ` in `HolevoQubitTest.theoreticalBound`. -/
theorem idcap_w4_code_dimension_and_messages_bound_matches_derived :
    (∀ {n : ℕ} (C : Quantum.IdentityChannel.Code n),
      (∑ a, (C.decoding a * C.encoding a).trace.re) ≤ (2 : ℝ) ^ n) ∧
    (∀ {n : ℕ} (C : Quantum.IdentityChannel.Code n),
      Quantum.IdentityChannel.averageError C ≤ 1 / 2 →
      (C.messages : ℝ) ≤ 2 * (2 : ℝ) ^ n) ∧
    (∀ n : ℕ,
      ((Quantum.IdentityChannel.basisCode n).messages : ℝ) =
        (2 * Quantum.IdentityChannel.capacity) ^ n) ∧
    ((Quantum.IdentityChannel.basisCode 1).messages : ℝ) =
      2 * (holevo_qubit_bound.value : ℝ) ∧
    (holevo_qubit_bound.value : ℝ) - holevo_qubit_bound.uncertainty ∈
      TestablePrediction.theoreticalBound (alpha := HolevoQubitTest) := by
  refine ⟨fun C => Quantum.IdentityChannel.code_success_dim_bound C,
    fun C he => Quantum.IdentityChannel.code_messages_bound C he, ?_, ?_, ?_⟩
  · intro n
    rw [Quantum.IdentityChannel.capacity_eq_one, mul_one]
    simp [Quantum.IdentityChannel.basisCode]
  · rw [holevo_qubit_bound_value]
    simp [Quantum.IdentityChannel.basisCode]
  · change (holevo_qubit_bound.value : ℝ) - holevo_qubit_bound.uncertainty ∈
      Set.Icc (0 : ℝ) (102 / 100)
    simp only [Set.mem_Icc, holevo_qubit_bound]
    constructor <;> norm_num

/-- **Derived operational capacity, binary entropy maximum, and Shor–Preskill zero-QBER
    ceiling lock.** Connects `Quantum.IdentityChannel.capacity` to the zero-QBER Shor–Preskill
    BB84 ceiling `infobench_shorPreskillKeyRate 0`, the maximal binary Shannon entropy
    `infobench_binaryEntropyBits (1 / 2)`, the unit-bandwidth unit-SNR Shannon–Hartley capacity
    `infobench_shannonCapacity 1 1`, and the Micius QKD theoretical bound `[0, capacity]`. -/
theorem idcap_w4_capacity_entropy_and_shor_preskill_lock_matches_derived :
    Quantum.IdentityChannel.capacity = infobench_shorPreskillKeyRate 0 ∧
    Quantum.IdentityChannel.capacity = infobench_binaryEntropyBits (1 / 2) ∧
    Quantum.IdentityChannel.capacity = infobench_shannonCapacity 1 1 ∧
    (micius_qkd_rate_ratio.value : ℝ) + micius_qkd_rate_ratio.uncertainty <
      Quantum.IdentityChannel.capacity ∧
    TestablePrediction.theoreticalBound (alpha := MiciusQKDTest) =
      Set.Icc 0 Quantum.IdentityChannel.capacity := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [Quantum.IdentityChannel.capacity_eq_one,
      infobench_shor_preskill_qkd_ceiling_matches_derived.2.1]
  · rw [← holevo_benchmark_eq_identity_capacity,
      infobench_shor_preskill_qkd_ceiling_matches_derived.2.2.2.1]
  · rw [← holevo_benchmark_eq_identity_capacity,
      infobench_dyadic_shannon_and_unit_snr_matches_derived.1]
  · rw [Quantum.IdentityChannel.capacity_eq_one]
    norm_num [micius_qkd_rate_ratio]
  · rw [Quantum.IdentityChannel.capacity_eq_one]
    rfl

#check holevo_identity_capacity_matches_derived
#check holevo_achievable_rate_matches_derived
#check idcap_w7_basis_code_and_log2_dim_matches_derived
#check idcap_w7_finite_block_converse_and_falsifiers_matches_derived
#check idcap_w4_code_dimension_and_messages_bound_matches_derived
#check idcap_w4_capacity_entropy_and_shor_preskill_lock_matches_derived
example : ¬ Quantum.IdentityChannel.Achievable (holevo_superluminal_claim.value : ℝ) :=
  idcap_w7_finite_block_converse_and_falsifiers_matches_derived.2.2.1
assert_pure_kernel holevo_identity_capacity_matches_derived
assert_pure_kernel holevo_achievable_rate_matches_derived
assert_pure_kernel idcap_w7_basis_code_and_log2_dim_matches_derived
assert_pure_kernel idcap_w7_finite_block_converse_and_falsifiers_matches_derived
assert_pure_kernel idcap_w4_code_dimension_and_messages_bound_matches_derived
assert_pure_kernel idcap_w4_capacity_entropy_and_shor_preskill_lock_matches_derived
end PhysProof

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

/-- The CHSH correlator evaluated directly from the explicit two-qubit singlet Born expectations
`SingletBorn.expectation` at the Tsirelson angles `(0, π/2, π/4, -π/4)`. -/
noncomputable def dqb_w7_singletBornCHSH : ℝ :=
  |SingletBorn.expectation 0 (Real.pi / 4) +
    SingletBorn.expectation 0 (-(Real.pi / 4)) +
    SingletBorn.expectation (Real.pi / 2) (Real.pi / 4) -
    SingletBorn.expectation (Real.pi / 2) (-(Real.pi / 4))|

/-- **Derived 3-qubit Grover unitarity, amplitude-amplification ratio, and falsifier lock.**
    Connects the initial and two-step norm conservation (`GroverThreeQubit.initial_unit`,
    `GroverThreeQubit.afterTwo_unit`), the initial Born probability `initial 0 ^ 2 = 1 / 8`,
    the two-step amplification ratio `successProbability / (initial 0 ^ 2) = 121 / 16`,
    membership of `(grover_3qubit_iterations.value : ℝ)` in `GroverThreeQubitTest.theoreticalBound`,
    and the sub-optimal query falsifier `grover_sub_optimal_iterations_falsified`. -/
theorem dqb_w7_grover_unitarity_and_amplification_matches_derived :
    (∑ i, GroverThreeQubit.initial i ^ 2) = 1 ∧
    (∑ i, GroverThreeQubit.afterTwo i ^ 2) = 1 ∧
    GroverThreeQubit.initial 0 ^ 2 = 1 / 8 ∧
    GroverThreeQubit.successProbability / (GroverThreeQubit.initial 0 ^ 2) = 121 / 16 ∧
    (grover_3qubit_iterations.value : ℝ) ∈
      TestablePrediction.theoreticalBound (alpha := GroverThreeQubitTest) ∧
    ¬ grover_3qubit_iterations.consistentWith (Set.Icc (0 : ℝ) 1) := by
  have hinit0 : GroverThreeQubit.initial 0 ^ 2 = 1 / 8 := by
    norm_num [GroverThreeQubit.initial, div_pow, Real.sq_sqrt]
  refine ⟨GroverThreeQubit.initial_unit, GroverThreeQubit.afterTwo_unit, hinit0, ?_, ?_,
    grover_sub_optimal_iterations_falsified⟩
  · rw [GroverThreeQubit.successProbability_eq, hinit0]
    norm_num
  · change (grover_3qubit_iterations.value : ℝ) ∈ Set.Icc (2 : ℝ) 2
    rw [grover_3qubit_iterations_value, Set.mem_Icc]
    norm_num

/-- **Derived singlet Born-rule CHSH Tsirelson violation and Bell no-go lock.**
    Connects `SingletBorn.singlet_unit`, observable involutivity `SingletBorn.axis_sq`,
    the Tsirelson identity `2 * √2 = √8`, the strict CHSH violation
    `(grover_3qubit_iterations.value : ℝ) < dqb_w7_singletBornCHSH`, and the Bell no-go
    theorem excluding any `LocalHiddenVariableModel` from reproducing the four
    `SingletBorn.expectation` values. -/
theorem dqb_w7_singlet_born_chsh_tsirelson_matches_derived :
    (∑ i : Fin 2 × Fin 2, SingletBorn.singlet i ^ 2) = 1 ∧
    (∀ θ : ℝ, SingletBorn.axis θ * SingletBorn.axis θ = 1) ∧
    2 * Real.sqrt 2 = Real.sqrt 8 ∧
    (grover_3qubit_iterations.value : ℝ) < dqb_w7_singletBornCHSH ∧
    (¬ ∃ (model : LocalHiddenVariableModel),
      model.correlation 0 0 = SingletBorn.expectation 0 (Real.pi / 4) ∧
      model.correlation 0 1 = SingletBorn.expectation 0 (-(Real.pi / 4)) ∧
      model.correlation 1 0 = SingletBorn.expectation (Real.pi / 2) (Real.pi / 4) ∧
      model.correlation 1 1 = SingletBorn.expectation (Real.pi / 2) (-(Real.pi / 4))) := by
  refine ⟨SingletBorn.singlet_unit, SingletBorn.axis_sq, tsirelson_bound.1, ?_, ?_⟩
  · rw [grover_3qubit_iterations_value]
    unfold dqb_w7_singletBornCHSH
    simp only [SingletBorn.expectation_eq_bell_correlation]
    exact quantum_violates_chsh
  · simp only [SingletBorn.expectation_eq_bell_correlation]
    exact bells_theorem

#check grover_three_qubit_benchmark_matches_derived
#check singlet_born_correlation_matches_derived
#check dqb_w7_singletBornCHSH
#check dqb_w7_grover_unitarity_and_amplification_matches_derived
#check dqb_w7_singlet_born_chsh_tsirelson_matches_derived
example :
    GroverThreeQubit.successProbability / (GroverThreeQubit.initial 0 ^ 2) = 121 / 16 :=
  dqb_w7_grover_unitarity_and_amplification_matches_derived.2.2.2.1
assert_pure_kernel grover_three_qubit_benchmark_matches_derived
assert_pure_kernel singlet_born_correlation_matches_derived
assert_pure_kernel dqb_w7_singletBornCHSH
assert_pure_kernel dqb_w7_grover_unitarity_and_amplification_matches_derived
assert_pure_kernel dqb_w7_singlet_born_chsh_tsirelson_matches_derived
end PhysProof

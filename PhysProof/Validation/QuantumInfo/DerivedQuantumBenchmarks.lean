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

/-- **Derived 3-qubit Grover unmarked-state suppression and total failure-mass lock.**
    After two Grover iterations on eight basis states, each unmarked state carries Born
    probability `1 / 128`, the marked-to-unmarked probability ratio is `121`, the total
    failure probability across all seven unmarked states is `7 / 128`, and the optimal
    iteration bound equals `Set.Icc ((⌊(π/4)√8⌋ : ℤ) : ℝ) ((⌊(π/4)√8⌋ : ℤ) : ℝ)`. -/
theorem dqb_w3_grover_unmarked_suppression_and_failure_mass_matches_derived :
    GroverThreeQubit.afterTwo 1 ^ 2 = 1 / 128 ∧
    GroverThreeQubit.successProbability / (GroverThreeQubit.afterTwo 1 ^ 2) = 121 ∧
    1 - GroverThreeQubit.successProbability =
      7 * (GroverThreeQubit.afterTwo 1 ^ 2) ∧
    TestablePrediction.theoreticalBound (alpha := GroverThreeQubitTest) =
      Set.Icc ((⌊(Real.pi / 4) * Real.sqrt 8⌋ : ℤ) : ℝ)
        ((⌊(Real.pi / 4) * Real.sqrt 8⌋ : ℤ) : ℝ) := by
  have hunmarked : GroverThreeQubit.afterTwo 1 ^ 2 = 1 / 128 := by
    norm_num [GroverThreeQubit.afterTwo_amplitude, div_pow, mul_pow, Real.sq_sqrt]
  refine ⟨hunmarked, ?_, ?_, qalgo_grover_bound_matches_derived.1⟩
  · rw [GroverThreeQubit.successProbability_eq, hunmarked]
    norm_num
  · rw [GroverThreeQubit.successProbability_eq, hunmarked]
    norm_num

/-- **Derived singlet Born quadrature correlations and Tsirelson-square lock.**
    Connects anti-aligned (`a, a + π → 1`) and orthogonal (`a, a + π/2 → 0`) singlet Born
    expectations, the exact Tsirelson evaluation `dqb_w7_singletBornCHSH = 2 * √2`, and
    the squared CHSH identity `dqb_w7_singletBornCHSH ^ 2 = 4 * grover_3qubit_iterations.value = 8`. -/
theorem dqb_w3_singlet_quadrature_and_tsirelson_square_matches_derived (a : ℝ) :
    SingletBorn.expectation a (a + Real.pi) = 1 ∧
    SingletBorn.expectation a (a + Real.pi / 2) = 0 ∧
    dqb_w7_singletBornCHSH = 2 * Real.sqrt 2 ∧
    dqb_w7_singletBornCHSH ^ 2 = 4 * (grover_3qubit_iterations.value : ℝ) := by
  have hchsh_eq : dqb_w7_singletBornCHSH = 2 * Real.sqrt 2 := by
    unfold dqb_w7_singletBornCHSH
    simp only [SingletBorn.expectation_eq_neg_cos]
    have h1 : (0 : ℝ) - Real.pi / 4 = -(Real.pi / 4) := by ring
    have h2 : (0 : ℝ) - -(Real.pi / 4) = Real.pi / 4 := by ring
    have h3 : Real.pi / 2 - Real.pi / 4 = Real.pi / 4 := by ring
    have h4 : Real.pi / 2 - -(Real.pi / 4) = Real.pi - Real.pi / 4 := by ring
    rw [h1, h2, h3, h4, Real.cos_neg, Real.cos_pi_sub, Real.cos_pi_div_four]
    have hsqrt2_pos : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
    have hval : -(Real.sqrt 2 / 2) + -(Real.sqrt 2 / 2) +
        -(Real.sqrt 2 / 2) - -(-(Real.sqrt 2 / 2)) = -(2 * Real.sqrt 2) := by ring
    rw [hval, abs_neg, abs_of_pos (by linarith)]
  refine ⟨?_, ?_, hchsh_eq, ?_⟩
  · rw [SingletBorn.expectation_eq_neg_cos, show a - (a + Real.pi) = -Real.pi by ring,
      Real.cos_neg, Real.cos_pi]
    norm_num
  · rw [SingletBorn.expectation_eq_neg_cos, show a - (a + Real.pi / 2) = -(Real.pi / 2) by ring,
      Real.cos_neg, Real.cos_pi_div_two]
    norm_num
  · rw [hchsh_eq, grover_3qubit_iterations_value, mul_pow, Real.sq_sqrt (by norm_num)]
    norm_num

/-- **Wave 15 derived 3-qubit Grover one-step success probability, two-step amplification gain,
    and marked-to-unmarked amplitude ratio lock.** Connects the one-step marked amplitude
    `GroverThreeQubit.step GroverThreeQubit.initial 0 = 5 / (2 * √8)`, the one-step Born
    success probability `25 / 32`, the second-iteration probability gain
    `successProbability - 25 / 32 = 21 / 128`, the two-step amplitude ratio
    `afterTwo 0 / afterTwo 1 = -11`, and `GroverThreeQubitTest` consistency. -/
theorem dqb_w15_grover_one_step_and_two_step_gain_matches_derived :
    GroverThreeQubit.step GroverThreeQubit.initial 0 = 5 / (2 * Real.sqrt 8) ∧
    (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 25 / 32 ∧
    GroverThreeQubit.successProbability -
      (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 21 / 128 ∧
    GroverThreeQubit.afterTwo 0 / GroverThreeQubit.afterTwo 1 = -11 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hstep : GroverThreeQubit.step GroverThreeQubit.initial 0 = 5 / (2 * Real.sqrt 8) := by
    norm_num [GroverThreeQubit.step, GroverThreeQubit.diffusion, GroverThreeQubit.oracle,
      GroverThreeQubit.initial, Fin.sum_univ_succ]
    ring
  have h1 : (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 25 / 32 := by
    rw [hstep]
    norm_num [div_pow, mul_pow, Real.sq_sqrt]
  have ha0 : GroverThreeQubit.afterTwo 0 = 11 / (4 * Real.sqrt 8) := by
    rw [GroverThreeQubit.afterTwo_amplitude]
    simp
  have ha1 : GroverThreeQubit.afterTwo 1 = -1 / (4 * Real.sqrt 8) := by
    rw [GroverThreeQubit.afterTwo_amplitude]
    simp
  refine ⟨hstep, h1, ?_, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [GroverThreeQubit.successProbability_eq, h1]
    norm_num
  · rw [ha0, ha1]
    have hsqrt8 : Real.sqrt 8 ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr (by norm_num))
    field_simp [hsqrt8]

/-- **Wave 15 derived singlet Born hexagonal-angle correlations (`π/3`, `2π/3`) and squared
    Tsirelson excess lock.** Proves `SingletBorn.expectation a (a + π/3) = -1/2`,
    `SingletBorn.expectation a (a + 2π/3) = 1/2`, their exact cancellation, and that the
    squared Tsirelson CHSH correlator exceeds `(grover_3qubit_iterations.value)² = 4`
    by `4`, paired with `GroverThreeQubitTest` consistency. -/
theorem dqb_w15_singlet_hexagonal_axes_and_chsh_excess_matches_derived (a : ℝ) :
    SingletBorn.expectation a (a + Real.pi / 3) = -1 / 2 ∧
    SingletBorn.expectation a (a + 2 * Real.pi / 3) = 1 / 2 ∧
    SingletBorn.expectation a (a + Real.pi / 3) +
      SingletBorn.expectation a (a + 2 * Real.pi / 3) = 0 ∧
    dqb_w7_singletBornCHSH ^ 2 - (grover_3qubit_iterations.value : ℝ) ^ 2 = 4 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hexp1 : SingletBorn.expectation a (a + Real.pi / 3) = -1 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + Real.pi / 3) = -(Real.pi / 3) by ring,
      Real.cos_neg, Real.cos_pi_div_three]
    norm_num
  have hexp2 : SingletBorn.expectation a (a + 2 * Real.pi / 3) = 1 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + 2 * Real.pi / 3) = -(Real.pi - Real.pi / 3) by ring,
      Real.cos_neg, Real.cos_pi_sub, Real.cos_pi_div_three]
    norm_num
  refine ⟨hexp1, hexp2, by linarith, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  rw [(dqb_w3_singlet_quadrature_and_tsirelson_square_matches_derived a).2.2.2,
    grover_3qubit_iterations_value]
  norm_num

/-- **Wave 19 derived 3-qubit Grover one-step unmarked amplitude and probability normalization
    partition.** Proves `GroverThreeQubit.step GroverThreeQubit.initial 1 = 1 / (2 * √8)`,
    single unmarked probability `1 / 32`, total one-step norm `(step initial 0)² + 7 * (step initial 1)² = 1`,
    and marked-to-unmarked probability ratio `25`, paired with `GroverThreeQubitTest` consistency. -/
theorem dqb_w19_grover_one_step_unmarked_and_norm_split_matches_derived :
    GroverThreeQubit.step GroverThreeQubit.initial 1 = 1 / (2 * Real.sqrt 8) ∧
    (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 1 / 32 ∧
    (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 +
      7 * (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 1 ∧
    (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 /
      (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 25 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hstep1 : GroverThreeQubit.step GroverThreeQubit.initial 1 = 1 / (2 * Real.sqrt 8) := by
    norm_num [GroverThreeQubit.step, GroverThreeQubit.diffusion, GroverThreeQubit.oracle,
      GroverThreeQubit.initial, Fin.sum_univ_succ]
    ring
  have hsq1 : (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 1 / 32 := by
    rw [hstep1]
    norm_num [div_pow, mul_pow, Real.sq_sqrt]
  have hsq0 : (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 25 / 32 :=
    dqb_w15_grover_one_step_and_two_step_gain_matches_derived.2.1
  refine ⟨hstep1, hsq1, ?_, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [hsq0, hsq1]
    norm_num
  · rw [hsq0, hsq1]
    norm_num

/-- **Wave 19 derived singlet Born `π/4` and `3π/4` CHSH summand correlations and squared gap.**
    Proves `SingletBorn.expectation a (a + π/4) = -√2/2`,
    `SingletBorn.expectation a (a + 3π/4) = √2/2`, their exact cancellation, and that their
    squared difference equals `grover_3qubit_iterations.value = 2`, paired with
    `GroverThreeQubitTest` consistency. -/
theorem dqb_w19_singlet_quarter_pi_and_chsh_summand_decomposition_matches_derived (a : ℝ) :
    SingletBorn.expectation a (a + Real.pi / 4) = -Real.sqrt 2 / 2 ∧
    SingletBorn.expectation a (a + 3 * Real.pi / 4) = Real.sqrt 2 / 2 ∧
    SingletBorn.expectation a (a + Real.pi / 4) +
      SingletBorn.expectation a (a + 3 * Real.pi / 4) = 0 ∧
    (SingletBorn.expectation a (a + 3 * Real.pi / 4) -
      SingletBorn.expectation a (a + Real.pi / 4)) ^ 2 =
        (grover_3qubit_iterations.value : ℝ) ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hexp1 : SingletBorn.expectation a (a + Real.pi / 4) = -Real.sqrt 2 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + Real.pi / 4) = -(Real.pi / 4) by ring,
      Real.cos_neg, Real.cos_pi_div_four]
    ring
  have hexp2 : SingletBorn.expectation a (a + 3 * Real.pi / 4) = Real.sqrt 2 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + 3 * Real.pi / 4) = -(Real.pi - Real.pi / 4) by ring,
      Real.cos_neg, Real.cos_pi_sub, Real.cos_pi_div_four]
    ring
  refine ⟨hexp1, hexp2, by linarith, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  rw [hexp1, hexp2, grover_3qubit_iterations_value]
  calc (Real.sqrt 2 / 2 - -Real.sqrt 2 / 2) ^ 2
      = (Real.sqrt 2) ^ 2 := by ring
    _ = 2 := Real.sq_sqrt (by norm_num)
    _ = ((2 : ℚ) : ℝ) := by norm_num

/-- **Wave 23 derived 3-qubit Grover Chebyshev-to-state-vector bridge and step-to-step probability
    ratios.** Identifies the explicit eight-state Born probabilities after one and two Grover steps
    with `qalgo_groverSuccessProb1` and `qalgo_groverSuccessProb2` at `initial 0 ^ 2 = 1/8`,
    and derives the step-2 over step-1 marked (`121/100`) and unmarked (`1/4`) probability ratios,
    paired with `GroverThreeQubitTest` consistency. -/
theorem dqb_w23_grover_step_to_step_probability_ratios_and_chebyshev_bridge_matches_derived :
    (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 =
      qalgo_groverSuccessProb1 (GroverThreeQubit.initial 0 ^ 2) ∧
    GroverThreeQubit.successProbability =
      qalgo_groverSuccessProb2 (GroverThreeQubit.initial 0 ^ 2) ∧
    GroverThreeQubit.successProbability /
      (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 121 / 100 ∧
    (GroverThreeQubit.afterTwo 1 ^ 2) /
      (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 1 / 4 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hinit0 : GroverThreeQubit.initial 0 ^ 2 = 1 / 8 :=
    dqb_w7_grover_unitarity_and_amplification_matches_derived.2.2.1
  have hsq0 : (GroverThreeQubit.step GroverThreeQubit.initial 0) ^ 2 = 25 / 32 :=
    dqb_w15_grover_one_step_and_two_step_gain_matches_derived.2.1
  have hsq1 : (GroverThreeQubit.step GroverThreeQubit.initial 1) ^ 2 = 1 / 32 :=
    dqb_w19_grover_one_step_unmarked_and_norm_split_matches_derived.2.1
  have hunm2 : GroverThreeQubit.afterTwo 1 ^ 2 = 1 / 128 :=
    dqb_w3_grover_unmarked_suppression_and_failure_mass_matches_derived.1
  refine ⟨?_, ?_, ?_, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [hsq0, hinit0]
    unfold qalgo_groverSuccessProb1
    norm_num
  · rw [GroverThreeQubit.successProbability_eq, hinit0]
    unfold qalgo_groverSuccessProb2
    norm_num
  · rw [GroverThreeQubit.successProbability_eq, hsq0]
    norm_num
  · rw [hunm2, hsq1]
    norm_num

/-- **Wave 23 derived singlet Born Pythagorean quadrature identity and `π/6` correlation.**
    Proves that for any axis `a` and angle offset `θ`, the squared singlet Born expectations along
    orthogonal relative axes `a + θ` and `a + θ + π/2` sum to `1`, and evaluates the `π/6`
    expectation `-√3/2` with square `3/4`, paired with `GroverThreeQubitTest` consistency. -/
theorem dqb_w23_singlet_sixth_pi_and_pythagorean_quadrature_matches_derived (a θ : ℝ) :
    (SingletBorn.expectation a (a + θ)) ^ 2 +
      (SingletBorn.expectation a (a + θ + Real.pi / 2)) ^ 2 = 1 ∧
    SingletBorn.expectation a (a + Real.pi / 6) = -Real.sqrt 3 / 2 ∧
    (SingletBorn.expectation a (a + Real.pi / 6)) ^ 2 = 3 / 4 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hexp6 : SingletBorn.expectation a (a + Real.pi / 6) = -Real.sqrt 3 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + Real.pi / 6) = -(Real.pi / 6) by ring,
      Real.cos_neg, Real.cos_pi_div_six]
    ring
  refine ⟨?_, hexp6, ?_,
    groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [SingletBorn.expectation_eq_neg_cos, SingletBorn.expectation_eq_neg_cos,
      show a - (a + θ) = -θ by ring,
      show a - (a + θ + Real.pi / 2) = -(θ + Real.pi / 2) by ring,
      Real.cos_neg, Real.cos_neg, Real.cos_add_pi_div_two]
    calc (-Real.cos θ) ^ 2 + (- -Real.sin θ) ^ 2
        = Real.cos θ ^ 2 + Real.sin θ ^ 2 := by ring
      _ = 1 := Real.cos_sq_add_sin_sq θ
  · rw [hexp6]
    calc (-Real.sqrt 3 / 2) ^ 2
        = (Real.sqrt 3) ^ 2 / 4 := by ring
      _ = 3 / 4 := by rw [Real.sq_sqrt (by norm_num)]

/-- Wave 27 derived two-step Grover probability conservation `p₀ + 7 p₁ = 1` across the marked
and 7 unmarked basis states, together with the one-step amplitude ratio `5` and two-step
marked-to-unmarked probability ratio `121` (`(11/16)² / (1/16)²`), anchored to
`grover_3qubit_iterations` and `GroverThreeQubitTest`. -/
theorem dqb_w27_grover_marked_unmarked_probability_conservation_and_ratio_matches_derived :
    GroverThreeQubit.afterTwo 0 ^ 2 + 7 * (GroverThreeQubit.afterTwo 1 ^ 2) = 1 ∧
    GroverThreeQubit.step GroverThreeQubit.initial 0 /
      GroverThreeQubit.step GroverThreeQubit.initial 1 = 5 ∧
    (GroverThreeQubit.afterTwo 0 / GroverThreeQubit.afterTwo 1) ^ 2 = 121 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have h0_1 : GroverThreeQubit.step GroverThreeQubit.initial 0 = 5 / (2 * Real.sqrt 8) :=
    dqb_w15_grover_one_step_and_two_step_gain_matches_derived.1
  have h1_1 : GroverThreeQubit.step GroverThreeQubit.initial 1 = 1 / (2 * Real.sqrt 8) :=
    dqb_w19_grover_one_step_unmarked_and_norm_split_matches_derived.1
  have hrat2 : GroverThreeQubit.afterTwo 0 / GroverThreeQubit.afterTwo 1 = -11 :=
    dqb_w15_grover_one_step_and_two_step_gain_matches_derived.2.2.2.1
  have hsqrt : Real.sqrt 8 ≠ 0 := Real.sqrt_ne_zero'.mpr (by norm_num)
  refine ⟨?_, ?_, ?_, groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · norm_num [GroverThreeQubit.afterTwo_amplitude, div_pow, mul_pow, Real.sq_sqrt]
  · rw [h0_1, h1_1]
    field_simp [hsqrt]
  · rw [hrat2]
    norm_num

/-- Wave 27 derived singlet Born opposite-axis cancellation `E(a, a + θ) + E(a, a + θ + π) = 0`,
together with the obtuse `5π/6` correlation `E(a, a + 5π/6) = √3/2` and its squared intensity
`3/4`, anchored to `grover_3qubit_iterations` and `GroverThreeQubitTest`. -/
theorem dqb_w27_singlet_five_sixth_pi_and_opposite_axis_sum_matches_derived (a θ : ℝ) :
    SingletBorn.expectation a (a + θ) + SingletBorn.expectation a (a + θ + Real.pi) = 0 ∧
    SingletBorn.expectation a (a + 5 * Real.pi / 6) = Real.sqrt 3 / 2 ∧
    (SingletBorn.expectation a (a + 5 * Real.pi / 6)) ^ 2 = 3 / 4 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hexp56 : SingletBorn.expectation a (a + 5 * Real.pi / 6) = Real.sqrt 3 / 2 := by
    rw [SingletBorn.expectation_eq_neg_cos,
      show a - (a + 5 * Real.pi / 6) = -(Real.pi - Real.pi / 6) by ring,
      Real.cos_neg, Real.cos_pi_sub, Real.cos_pi_div_six]
    ring
  refine ⟨?_, hexp56, ?_, groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [SingletBorn.expectation_eq_neg_cos, SingletBorn.expectation_eq_neg_cos,
      show a - (a + θ) = -θ by ring,
      show a - (a + θ + Real.pi) = -(θ + Real.pi) by ring,
      Real.cos_neg, Real.cos_neg, Real.cos_add_pi]
    ring
  · rw [hexp56]
    calc (Real.sqrt 3 / 2) ^ 2
        = (Real.sqrt 3) ^ 2 / 4 := by ring
      _ = 3 / 4 := by rw [Real.sq_sqrt (by norm_num)]

/-- Wave 31 derived Grover two-step amplitude gap `afterTwo 0 - afterTwo 1 = 3 / √8`, its squared
separation `9/8`, and the marked-minus-unmarked probability excess
`afterTwo 0 ^ 2 - 7 * afterTwo 1 ^ 2 = 57/64`, anchored to `grover_3qubit_iterations` and
`GroverThreeQubitTest`. -/
theorem dqb_w31_grover_amp_prob_gap_matches_derived :
    GroverThreeQubit.afterTwo 0 - GroverThreeQubit.afterTwo 1 = 3 / Real.sqrt 8 ∧
    (GroverThreeQubit.afterTwo 0 - GroverThreeQubit.afterTwo 1) ^ 2 = 9 / 8 ∧
    GroverThreeQubit.afterTwo 0 ^ 2 - 7 * (GroverThreeQubit.afterTwo 1 ^ 2) = 57 / 64 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have ha0 : GroverThreeQubit.afterTwo 0 = 11 / (4 * Real.sqrt 8) := by
    rw [GroverThreeQubit.afterTwo_amplitude]
    simp
  have ha1 : GroverThreeQubit.afterTwo 1 = -1 / (4 * Real.sqrt 8) := by
    rw [GroverThreeQubit.afterTwo_amplitude]
    simp
  have hdiff : GroverThreeQubit.afterTwo 0 - GroverThreeQubit.afterTwo 1 = 3 / Real.sqrt 8 := by
    rw [ha0, ha1]
    ring
  have hp0 : GroverThreeQubit.afterTwo 0 ^ 2 = 121 / 128 := by
    rw [ha0]
    norm_num [div_pow, mul_pow, Real.sq_sqrt]
  have hp1 : GroverThreeQubit.afterTwo 1 ^ 2 = 1 / 128 :=
    dqb_w3_grover_unmarked_suppression_and_failure_mass_matches_derived.1
  refine ⟨hdiff, ?_, ?_, groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [hdiff]
    calc (3 / Real.sqrt 8) ^ 2
        = 9 / (Real.sqrt 8) ^ 2 := by ring
      _ = 9 / 8 := by rw [Real.sq_sqrt (by norm_num)]
  · rw [hp0, hp1]
    norm_num

/-- Wave 31 derived singlet Born reflection symmetry `E(a, a - θ) = E(a, a + θ)` and antipodal-to-
aligned difference `E(a, a) - E(a, a + π) = -grover_3qubit_iterations.value = -2` (with squared
span `4`), anchored to `grover_3qubit_iterations` and `GroverThreeQubitTest`. -/
theorem dqb_w31_singlet_refl_pi_diff_matches_derived (a θ : ℝ) :
    SingletBorn.expectation a (a - θ) = SingletBorn.expectation a (a + θ) ∧
    SingletBorn.expectation a a - SingletBorn.expectation a (a + Real.pi) =
      -(grover_3qubit_iterations.value : ℝ) ∧
    (SingletBorn.expectation a a - SingletBorn.expectation a (a + Real.pi)) ^ 2 = 4 ∧
    grover_3qubit_iterations.consistentWith (Set.Icc (2 : ℝ) 2) ∧
    TestablePrediction.isConsistent (alpha := GroverThreeQubitTest) := by
  have hdiff : SingletBorn.expectation a a - SingletBorn.expectation a (a + Real.pi) = -2 := by
    rw [(singlet_born_correlation_matches_derived a a).2,
      (dqb_w3_singlet_quadrature_and_tsirelson_square_matches_derived a).1]
    norm_num
  refine ⟨?_, ?_, ?_, groverThreeQubitTest_consistent, groverThreeQubitTest_consistent⟩
  · rw [SingletBorn.expectation_eq_neg_cos, SingletBorn.expectation_eq_neg_cos,
      show a - (a - θ) = θ by ring,
      show a - (a + θ) = -θ by ring,
      Real.cos_neg]
  · rw [hdiff, grover_3qubit_iterations_value]
  · rw [hdiff]
    norm_num

#check grover_three_qubit_benchmark_matches_derived
#check singlet_born_correlation_matches_derived
#check dqb_w7_singletBornCHSH
#check dqb_w7_grover_unitarity_and_amplification_matches_derived
#check dqb_w7_singlet_born_chsh_tsirelson_matches_derived
#check dqb_w3_grover_unmarked_suppression_and_failure_mass_matches_derived
#check dqb_w3_singlet_quadrature_and_tsirelson_square_matches_derived
#check dqb_w15_grover_one_step_and_two_step_gain_matches_derived
#check dqb_w15_singlet_hexagonal_axes_and_chsh_excess_matches_derived
#check dqb_w19_grover_one_step_unmarked_and_norm_split_matches_derived
#check dqb_w19_singlet_quarter_pi_and_chsh_summand_decomposition_matches_derived
#check dqb_w23_grover_step_to_step_probability_ratios_and_chebyshev_bridge_matches_derived
#check dqb_w23_singlet_sixth_pi_and_pythagorean_quadrature_matches_derived
#check dqb_w27_grover_marked_unmarked_probability_conservation_and_ratio_matches_derived
#check dqb_w27_singlet_five_sixth_pi_and_opposite_axis_sum_matches_derived
#check dqb_w31_grover_amp_prob_gap_matches_derived
#check dqb_w31_singlet_refl_pi_diff_matches_derived
example :
    GroverThreeQubit.successProbability / (GroverThreeQubit.initial 0 ^ 2) = 121 / 16 :=
  dqb_w7_grover_unitarity_and_amplification_matches_derived.2.2.2.1
assert_pure_kernel grover_three_qubit_benchmark_matches_derived
assert_pure_kernel singlet_born_correlation_matches_derived
assert_pure_kernel dqb_w7_singletBornCHSH
assert_pure_kernel dqb_w7_grover_unitarity_and_amplification_matches_derived
assert_pure_kernel dqb_w7_singlet_born_chsh_tsirelson_matches_derived
assert_pure_kernel dqb_w3_grover_unmarked_suppression_and_failure_mass_matches_derived
assert_pure_kernel dqb_w3_singlet_quadrature_and_tsirelson_square_matches_derived
assert_pure_kernel dqb_w15_grover_one_step_and_two_step_gain_matches_derived
assert_pure_kernel dqb_w15_singlet_hexagonal_axes_and_chsh_excess_matches_derived
assert_pure_kernel dqb_w19_grover_one_step_unmarked_and_norm_split_matches_derived
assert_pure_kernel dqb_w19_singlet_quarter_pi_and_chsh_summand_decomposition_matches_derived
assert_pure_kernel dqb_w23_grover_step_to_step_probability_ratios_and_chebyshev_bridge_matches_derived
assert_pure_kernel dqb_w23_singlet_sixth_pi_and_pythagorean_quadrature_matches_derived
assert_pure_kernel dqb_w27_grover_marked_unmarked_probability_conservation_and_ratio_matches_derived
assert_pure_kernel dqb_w27_singlet_five_sixth_pi_and_opposite_axis_sum_matches_derived
assert_pure_kernel dqb_w31_grover_amp_prob_gap_matches_derived
assert_pure_kernel dqb_w31_singlet_refl_pi_diff_matches_derived
end PhysProof

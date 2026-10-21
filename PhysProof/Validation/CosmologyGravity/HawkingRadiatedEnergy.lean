import PhysProof.Foundations.Holography.AreaTheorem
import PhysProof.Util.AssertPureKernel

/-!
# Hawking radiated-energy bound, with a GW150914 witness

In mass-equivalent units, the nonspinning mass–area premise
`m₁² + m₂² ≤ mf²` and energy conservation imply
`E ≤ m₁ + m₂ - sqrt (m₁² + m₂²)`. This file proves that algebraic
implication, not the geometric area theorem or a Kerr spin correction.

The existing GW150914 measurement is 3.0 ± 0.5 solar masses of energy.
Its whole interval fits the central-mass bound (about 18.77). It also fits
for every pair of masses above the recorded lower interval endpoints,
31 and 25. This is interval arithmetic, not a joint posterior analysis.

Sources: Hawking, PRL 26, 1344 (1971), doi:10.1103/PhysRevLett.26.1344;
Abbott et al., PRL 116, 061102 (2016), https://arxiv.org/abs/1602.03837.
OpenAI family 260 supplies a distinct Schwarzschild mass–area result;
its general Penrose manuscript is not imported or assumed proved here.
-/

noncomputable section
namespace PhysProof.Holography

/-- Schwarzschild mass–area upper bound in mass-equivalent energy units. -/
def radiatedEnergyBound (m₁ m₂ : ℝ) : ℝ :=
  m₁ + m₂ - Real.sqrt (m₁ ^ 2 + m₂ ^ 2)

/-- Conditional on the mass–area inequality and nonnegative remnant mass.
The physical premise is geometric; the conclusion is an energy inequality. -/
theorem radiatedEnergy_le_of_mass_area {m₁ m₂ mf E : ℝ}
    (hf : 0 ≤ mf) (harea : m₁ ^ 2 + m₂ ^ 2 ≤ mf ^ 2)
    (henergy : E = m₁ + m₂ - mf) : E ≤ radiatedEnergyBound m₁ m₂ := by
  have hs : Real.sqrt (m₁ ^ 2 + m₂ ^ 2) ≤ mf :=
    (Real.sqrt_le_iff).2 ⟨hf, harea⟩
  unfold radiatedEnergyBound
  linarith

/-- Robust against the full recorded initial-mass intervals; only their
lower endpoints are needed. This checks the upper energy endpoint 3.5. -/
theorem gw150914_energy_endpoint_le_bound {m₁ m₂ : ℝ}
    (h₁ : 31 ≤ m₁) (h₂ : 25 ≤ m₂) :
    (7 / 2 : ℝ) ≤ radiatedEnergyBound m₁ m₂ := by
  have hp := mul_nonneg (sub_nonneg.mpr h₁) (sub_nonneg.mpr h₂)
  have hs : Real.sqrt (m₁ ^ 2 + m₂ ^ 2) ≤ m₁ + m₂ - 7 / 2 := by
    apply Real.sqrt_le_iff.mpr
    constructor
    · linarith
    · nlinarith
  unfold radiatedEnergyBound
  linarith

/-- A separate physical upper-bound benchmark; the older sanity band is unchanged. -/
inductive HawkingRadiatedEnergyTest : Type

noncomputable instance : TestablePrediction HawkingRadiatedEnergyTest where
  theoreticalBound := Set.Icc 0 (radiatedEnergyBound
    (gw150914_primary_initial_mass.value : ℝ)
    (gw150914_secondary_initial_mass.value : ℝ))
  measurement := gw150914_energy_radiated

theorem hawkingRadiatedEnergyTest_consistent :
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  change gw150914_energy_radiated.consistentWith (Set.Icc 0 _)
  rw [Measurement.consistentWith_Icc_iff]
  constructor
  · norm_num [gw150914_energy_radiated]
  · have h := gw150914_energy_endpoint_le_bound
      (m₁ := 36) (m₂ := 29) (by norm_num) (by norm_num)
    norm_num [gw150914_energy_radiated, gw150914_primary_initial_mass,
      gw150914_secondary_initial_mass] at *
    exact h

/-- Any reported energy above the mass–area ceiling refutes that numerical bound.
It does not, by itself, isolate which physical premise failed. -/
theorem radiatedEnergy_falsifier {m₁ m₂ E : ℝ}
    (h : radiatedEnergyBound m₁ m₂ < E) : ¬ E ≤ radiatedEnergyBound m₁ m₂ :=
  not_le_of_gt h

/-- Equal-mass Schwarzschild merger radiative energy upper bound:
`radiatedEnergyBound m m = (2 - √2) m`. -/
theorem radiatedEnergyBound_equal_mass (m : ℝ) (hm : 0 ≤ m) :
    radiatedEnergyBound m m = (2 - Real.sqrt 2) * m := by
  unfold radiatedEnergyBound
  have hsq : m ^ 2 + m ^ 2 = 2 * m ^ 2 := by ring
  rw [hsq, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2), Real.sqrt_sq hm]
  ring

/-- The equal-mass Schwarzschild radiative efficiency ceiling is
`radiatedEnergyBound m m / (m + m) = 1 - √2 / 2 ≈ 0.2929`, which lies inside
`[0.29, 0.30]`. -/
theorem hawking_equal_mass_efficiency_matches_derived (m : ℝ) (hm : 0 < m) :
    radiatedEnergyBound m m / (m + m) = 1 - Real.sqrt 2 / 2 ∧
    (1 - Real.sqrt 2 / 2 ∈ Set.Icc (29 / 100 : ℝ) (30 / 100)) := by
  have hm0 : m ≠ 0 := ne_of_gt hm
  have heq : radiatedEnergyBound m m / (m + m) = 1 - Real.sqrt 2 / 2 := by
    rw [radiatedEnergyBound_equal_mass m (le_of_lt hm)]
    field_simp
    ring
  have hlo : (7 / 5 : ℝ) ≤ Real.sqrt 2 := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 7 / 5)]
    exact Real.sqrt_le_sqrt (by norm_num)
  have hhi : Real.sqrt 2 ≤ (71 / 50 : ℝ) := by
    rw [Real.sqrt_le_iff]
    constructor <;> norm_num
  refine ⟨heq, ?_⟩
  rw [Set.mem_Icc]
  constructor <;> linarith

/-- The GW150914 central-mass Hawking bound `radiatedEnergyBound 36 29` is
strictly positive and bounds the measured `3.0 M_sun c²` radiated energy. -/
theorem hawking_gw150914_energy_bound_matches_derived :
    0 < radiatedEnergyBound 36 29 ∧ (3 : ℝ) ≤ radiatedEnergyBound 36 29 := by
  have h := gw150914_energy_endpoint_le_bound (m₁ := 36) (m₂ := 29)
    (by norm_num) (by norm_num)
  constructor <;> linarith

/-- Across the entire GW150914 1σ initial-mass intervals
`m₁ ∈ gw150914_primary_initial_mass.interval` (`[31, 41]`) and
`m₂ ∈ gw150914_secondary_initial_mass.interval` (`[25, 33]`), every radiated
energy `E ∈ gw150914_energy_radiated.interval` (`[2.5, 3.5]`) satisfies the
Hawking mass–area ceiling `E ∈ Set.Icc 0 (radiatedEnergyBound m₁ m₂)`,
alongside `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_w6_gw150914_interval_robustness_matches_derived :
    (∀ m₁ ∈ gw150914_primary_initial_mass.interval,
      ∀ m₂ ∈ gw150914_secondary_initial_mass.interval,
        ∀ E ∈ gw150914_energy_radiated.interval,
          E ∈ Set.Icc (0 : ℝ) (radiatedEnergyBound m₁ m₂)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_, hawkingRadiatedEnergyTest_consistent⟩
  intro m₁ hm₁ m₂ hm₂ E hE
  rw [Measurement.interval, Set.mem_Icc] at hm₁ hm₂ hE
  norm_num [gw150914_primary_initial_mass] at hm₁
  norm_num [gw150914_secondary_initial_mass] at hm₂
  norm_num [gw150914_energy_radiated] at hE
  have hbound := gw150914_energy_endpoint_le_bound (m₁ := m₁) (m₂ := m₂)
    hm₁.1 hm₂.1
  rw [Set.mem_Icc]
  exact ⟨by linarith [hE.1], by linarith [hE.2, hbound]⟩

/-- The GW150914 central-mass Hawking bound
`radiatedEnergyBound 36 29 = 65 - √2137` lies inside `[93/5, 94/5]`
(`[18.6, 18.8] M_sun c²`), and the central mass defect
`36 + 29 - 62.2 = 14/5` (`2.8 M_sun c²`) lies inside the measured radiated
energy 1σ interval `gw150914_energy_radiated.interval` (`[2.5, 3.5]`) and
strictly below `radiatedEnergyBound 36 29`. -/
theorem hawk_rad_w6_gw150914_central_bracket_matches_derived :
    radiatedEnergyBound (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc (93 / 5 : ℝ) (94 / 5) ∧
    ((gw150914_primary_initial_mass.value : ℝ) +
      (gw150914_secondary_initial_mass.value : ℝ) -
      (gw150914_final_mass.value : ℝ)) ∈ gw150914_energy_radiated.interval ∧
    ((gw150914_primary_initial_mass.value : ℝ) +
      (gw150914_secondary_initial_mass.value : ℝ) -
      (gw150914_final_mass.value : ℝ)) <
      radiatedEnergyBound (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ) := by
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
    gw150914_final_mass]
  push_cast
  have hsq_sum : (36 : ℝ) ^ 2 + 29 ^ 2 = 2137 := by norm_num
  have hlo_sqrt : (231 / 5 : ℝ) ≤ Real.sqrt ((36 : ℝ) ^ 2 + 29 ^ 2) := by
    rw [hsq_sum, ← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 231 / 5)]
    exact Real.sqrt_le_sqrt (by norm_num)
  have hhi_sqrt : Real.sqrt ((36 : ℝ) ^ 2 + 29 ^ 2) ≤ (232 / 5 : ℝ) := by
    rw [hsq_sum, Real.sqrt_le_iff]
    constructor <;> norm_num
  have hrad_lo : (93 / 5 : ℝ) ≤ radiatedEnergyBound 36 29 := by
    unfold radiatedEnergyBound; linarith
  have hrad_hi : radiatedEnergyBound 36 29 ≤ (94 / 5 : ℝ) := by
    unfold radiatedEnergyBound; linarith
  refine ⟨⟨hrad_lo, hrad_hi⟩, ?_, by linarith⟩
  rw [Measurement.interval, Set.mem_Icc]
  simp only [gw150914_energy_radiated]
  constructor <;> norm_num

#check radiatedEnergy_le_of_mass_area
#check hawkingRadiatedEnergyTest_consistent
#check radiatedEnergyBound_equal_mass
#check hawking_equal_mass_efficiency_matches_derived
#check hawking_gw150914_energy_bound_matches_derived
#check hawk_rad_w6_gw150914_interval_robustness_matches_derived
#check hawk_rad_w6_gw150914_central_bracket_matches_derived
example : (3 : ℝ) ≤ radiatedEnergyBound 36 29 := by
  have h := gw150914_energy_endpoint_le_bound (m₁ := 36) (m₂ := 29)
    (by norm_num) (by norm_num)
  linarith

assert_pure_kernel radiatedEnergy_le_of_mass_area
assert_pure_kernel gw150914_energy_endpoint_le_bound
assert_pure_kernel hawkingRadiatedEnergyTest_consistent
assert_pure_kernel radiatedEnergyBound_equal_mass
assert_pure_kernel hawking_equal_mass_efficiency_matches_derived
assert_pure_kernel hawking_gw150914_energy_bound_matches_derived
assert_pure_kernel hawk_rad_w6_gw150914_interval_robustness_matches_derived
assert_pure_kernel hawk_rad_w6_gw150914_central_bracket_matches_derived
end PhysProof.Holography

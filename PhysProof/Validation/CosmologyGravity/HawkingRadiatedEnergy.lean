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

/-- Minimum Schwarzschild remnant mass `m_{f,min} = √(m₁² + m₂²)` permitted by the
    Hawking area theorem `m₁² + m₂² ≤ mf²`. -/
def hawk_rad_s987_minRemnantMass (m₁ m₂ : ℝ) : ℝ :=
  Real.sqrt (m₁ ^ 2 + m₂ ^ 2)

/-- Rationalized conjugate identity for the Hawking radiated-energy bound:
    for all `m₁, m₂ : ℝ`,
    `radiatedEnergyBound m₁ m₂ * (m₁ + m₂ + √(m₁² + m₂²)) = 2 * m₁ * m₂`
    (which equals `2088` for GW150914's central masses `36` and `29`), while
    the GW150914 radiated energy fraction `E / (36 + 29)` across
    `E ∈ gw150914_energy_radiated.interval` (`[2.5, 3.5]`) lies in
    `[1 / 26, 7 / 130]` (`[3.84%, 5.38%]`), strictly below the central-mass
    Hawking efficiency ceiling `radiatedEnergyBound 36 29 / 65 ∈ [93 / 325, 94 / 325]`. -/
theorem hawk_rad_s987_conjugate_identity_and_efficiency_matches_derived :
    (∀ m₁ m₂ : ℝ,
      radiatedEnergyBound m₁ m₂ * (m₁ + m₂ + Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) =
        2 * m₁ * m₂) ∧
    radiatedEnergyBound 36 29 * (36 + 29 + Real.sqrt ((36 : ℝ) ^ 2 + 29 ^ 2)) = 2088 ∧
    radiatedEnergyBound 36 29 / (36 + 29) ∈ Set.Icc (93 / 325 : ℝ) (94 / 325) ∧
    (∀ E ∈ gw150914_energy_radiated.interval,
      E / (36 + 29) ∈ Set.Icc (1 / 26 : ℝ) (7 / 130) ∧
      E / (36 + 29) < radiatedEnergyBound 36 29 / (36 + 29)) := by
  have hconj : ∀ m₁ m₂ : ℝ,
      radiatedEnergyBound m₁ m₂ * (m₁ + m₂ + Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) =
        2 * m₁ * m₂ := by
    intro m₁ m₂
    calc radiatedEnergyBound m₁ m₂ * (m₁ + m₂ + Real.sqrt (m₁ ^ 2 + m₂ ^ 2))
        = (m₁ + m₂) ^ 2 - Real.sqrt (m₁ ^ 2 + m₂ ^ 2) ^ 2 := by
          unfold radiatedEnergyBound; ring
      _ = (m₁ + m₂) ^ 2 - (m₁ ^ 2 + m₂ ^ 2) := by
          rw [Real.sq_sqrt (by positivity)]
      _ = 2 * m₁ * m₂ := by ring
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr
  push_cast at hbr
  rw [Set.mem_Icc] at hbr
  refine ⟨hconj, by linear_combination hconj 36 29, ?_, ?_⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [hbr.1, hbr.2]
  · intro E hE
    rw [Measurement.interval, Set.mem_Icc] at hE
    simp only [gw150914_energy_radiated] at hE
    refine ⟨?_, by linarith [hE.2, hbr.1]⟩
    rw [Set.mem_Icc]
    constructor <;> linarith [hE.1, hE.2]

/-- The minimum remnant mass `hawk_rad_s987_minRemnantMass m₁ m₂ = √(m₁² + m₂²)`
    satisfies `m₁ + m₂ = hawk_rad_s987_minRemnantMass m₁ m₂ + radiatedEnergyBound m₁ m₂`,
    saturates the Schwarzschild area theorem
    `schwarzschildHorizonArea (hawk_rad_s987_minRemnantMass m₁ m₂) =
      schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂`,
    lies in `[231 / 5, 232 / 5]` (`[46.2, 46.4] M_sun`) for GW150914's central
    initial masses `(36, 29)`, and sits at least `12.1 M_sun` below every
    remnant mass `mf ∈ gw150914_final_mass.interval` (`[58.5, 65.9] M_sun`). -/
theorem hawk_rad_s987_min_remnant_mass_and_horizon_area_matches_derived :
    (∀ m₁ m₂ : ℝ,
      hawk_rad_s987_minRemnantMass m₁ m₂ + radiatedEnergyBound m₁ m₂ = m₁ + m₂ ∧
      schwarzschildHorizonArea (hawk_rad_s987_minRemnantMass m₁ m₂) =
        schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) ∧
    hawk_rad_s987_minRemnantMass
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈ Set.Icc (231 / 5 : ℝ) (232 / 5) ∧
    (∀ mf ∈ gw150914_final_mass.interval,
      121 / 10 ≤ mf - hawk_rad_s987_minRemnantMass
        (gw150914_primary_initial_mass.value : ℝ)
        (gw150914_secondary_initial_mass.value : ℝ)) := by
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr ⊢
  push_cast at hbr ⊢
  rw [Set.mem_Icc] at hbr
  have hsum_id : hawk_rad_s987_minRemnantMass 36 29 = 65 - radiatedEnergyBound 36 29 := by
    unfold hawk_rad_s987_minRemnantMass radiatedEnergyBound
    ring
  refine ⟨?_, ?_, ?_⟩
  · intro m₁ m₂
    refine ⟨by unfold hawk_rad_s987_minRemnantMass radiatedEnergyBound; ring, ?_⟩
    unfold hawk_rad_s987_minRemnantMass schwarzschildHorizonArea schwarzschildRadius
    calc 4 * Real.pi * (2 * Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2
        = 16 * Real.pi * Real.sqrt (m₁ ^ 2 + m₂ ^ 2) ^ 2 := by ring
      _ = 16 * Real.pi * (m₁ ^ 2 + m₂ ^ 2) := by rw [Real.sq_sqrt (by positivity)]
      _ = 4 * Real.pi * (2 * m₁) ^ 2 + 4 * Real.pi * (2 * m₂) ^ 2 := by ring
  · rw [hsum_id, Set.mem_Icc]
    constructor <;> linarith [hbr.1, hbr.2]
  · intro mf hmf
    rw [Measurement.interval, Set.mem_Icc] at hmf
    simp only [gw150914_final_mass] at hmf
    rw [hsum_id]
    linarith [hmf.1, hbr.1]

/-- **Exchange symmetry, scale homogeneity, and GW150914 symmetric mass ratio.**
    Proves that both `radiatedEnergyBound m₁ m₂` and `hawk_rad_s987_minRemnantMass m₁ m₂`
    are symmetric under progenitor label exchange `(m₁, m₂) ↔ (m₂, m₁)`, that
    `radiatedEnergyBound` is positively homogeneous of degree 1 for `0 ≤ c`,
    and that the GW150914 central progenitor masses `(36, 29) M_⊙` yield the exact
    symmetric mass ratio `η = m₁ m₂ / (m₁ + m₂)² = 1044 / 4225 ∈ [0.24, 0.25]`
    near the equal-mass maximum `1/4`, alongside `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_s991_symmetry_and_chirp_product_matches_derived :
    (∀ m₁ m₂ : ℝ, radiatedEnergyBound m₁ m₂ = radiatedEnergyBound m₂ m₁) ∧
    (∀ m₁ m₂ : ℝ, hawk_rad_s987_minRemnantMass m₁ m₂ = hawk_rad_s987_minRemnantMass m₂ m₁) ∧
    (∀ c m₁ m₂ : ℝ, 0 ≤ c →
      radiatedEnergyBound (c * m₁) (c * m₂) = c * radiatedEnergyBound m₁ m₂) ∧
    ((gw150914_primary_initial_mass.value : ℝ) * gw150914_secondary_initial_mass.value) /
      ((gw150914_primary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.value) ^ 2 =
      1044 / 4225 ∧
    (1044 / 4225 : ℝ) ∈ Set.Icc (24 / 100 : ℝ) (25 / 100) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_, ?_, ?_,
          by norm_num [gw150914_primary_initial_mass, gw150914_secondary_initial_mass],
          by rw [Set.mem_Icc]; norm_num,
          hawkingRadiatedEnergyTest_consistent⟩
  · intro m₁ m₂
    unfold radiatedEnergyBound
    rw [add_comm (m₁ ^ 2) (m₂ ^ 2)]
    ring
  · intro m₁ m₂
    unfold hawk_rad_s987_minRemnantMass
    rw [add_comm (m₁ ^ 2) (m₂ ^ 2)]
  · intro c m₁ m₂ hc
    unfold radiatedEnergyBound
    have hsq : (c * m₁) ^ 2 + (c * m₂) ^ 2 = c ^ 2 * (m₁ ^ 2 + m₂ ^ 2) := by ring
    rw [hsq, Real.sqrt_mul (sq_nonneg c), Real.sqrt_sq hc]
    ring

/-- **Schwarzschild horizon area surplus and GW150914 radiative slack margin.**
    Proves the exact horizon area excess identity
    `A(mf) - (A(m₁) + A(m₂)) = 16 π (mf² - (m₁² + m₂²))`, evaluates the GW150914
    central mass-squared excess `62.2² - (36² + 29²) = 43296 / 25 ∈ [1731, 1732] M_⊙²`,
    and shows that every radiated energy reading `E ∈ gw150914_energy_radiated.interval`
    leaves a positive Hawking slack margin `radiatedEnergyBound 36 29 - E ∈ [15.1, 16.3] M_⊙`. -/
theorem hawk_rad_s991_area_surplus_and_slack_margin_matches_derived :
    (∀ m₁ m₂ mf : ℝ,
      schwarzschildHorizonArea mf -
        (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) =
      16 * Real.pi * (mf ^ 2 - (m₁ ^ 2 + m₂ ^ 2))) ∧
    ((gw150914_final_mass.value : ℝ) ^ 2 -
      ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
       (gw150914_secondary_initial_mass.value : ℝ) ^ 2)) = 43296 / 25 ∧
    (43296 / 25 : ℝ) ∈ Set.Icc (1731 : ℝ) 1732 ∧
    (∀ E ∈ gw150914_energy_radiated.interval,
      radiatedEnergyBound 36 29 - E ∈ Set.Icc (151 / 10 : ℝ) (163 / 10)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  rw [Set.mem_Icc] at hbr
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr
  norm_num at hbr
  refine ⟨?_,
          by norm_num [gw150914_final_mass, gw150914_primary_initial_mass,
                       gw150914_secondary_initial_mass],
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          hawkingRadiatedEnergyTest_consistent⟩
  · intro m₁ m₂ mf
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · intro E hE
    rw [Measurement.interval, Set.mem_Icc] at hE
    simp only [gw150914_energy_radiated] at hE
    norm_num at hE
    rw [Set.mem_Icc]
    constructor <;> linarith [hbr.1, hbr.2, hE.1, hE.2]

/-- **Hawking mass-energy partition and GW150914 remnant and radiated mass fractions.**
    Proves that `radiatedEnergyBound m₁ m₂ + hawk_rad_s987_minRemnantMass m₁ m₂ = m₁ + m₂`
    and `(m₁ + m₂ - radiatedEnergyBound m₁ m₂)² = m₁² + m₂²` for all `m₁, m₂ : ℝ`, evaluates
    the GW150914 observed remnant mass fraction `62.2 / (36 + 29) = 311 / 325 ∈ [0.956, 0.957]`
    and radiated energy fraction `3.0 / (36 + 29) = 3 / 65 ∈ [0.046, 0.047]`, and confirms
    `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_s995_mass_conservation_and_remnant_fraction_matches_derived :
    (∀ m₁ m₂ : ℝ,
      radiatedEnergyBound m₁ m₂ + hawk_rad_s987_minRemnantMass m₁ m₂ = m₁ + m₂ ∧
      (m₁ + m₂ - radiatedEnergyBound m₁ m₂) ^ 2 = m₁ ^ 2 + m₂ ^ 2) ∧
    (gw150914_final_mass.value : ℝ) /
      ((gw150914_primary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.value) =
        311 / 325 ∧
    (311 / 325 : ℝ) ∈ Set.Icc (956 / 1000 : ℝ) (957 / 1000) ∧
    (gw150914_energy_radiated.value : ℝ) /
      ((gw150914_primary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.value) =
        3 / 65 ∧
    (3 / 65 : ℝ) ∈ Set.Icc (46 / 1000 : ℝ) (47 / 1000) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_,
          by norm_num [gw150914_final_mass, gw150914_primary_initial_mass,
                       gw150914_secondary_initial_mass],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [gw150914_energy_radiated, gw150914_primary_initial_mass,
                       gw150914_secondary_initial_mass],
          by rw [Set.mem_Icc]; norm_num,
          hawkingRadiatedEnergyTest_consistent⟩
  intro m₁ m₂
  unfold radiatedEnergyBound hawk_rad_s987_minRemnantMass
  refine ⟨by ring, ?_⟩
  have hsub : m₁ + m₂ - (m₁ + m₂ - Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) =
      Real.sqrt (m₁ ^ 2 + m₂ ^ 2) := by ring
  rw [hsub, Real.sq_sqrt (by positivity)]

/-- **Schwarzschild horizon area quadratic scaling and GW150914 area growth factor.**
    Proves that `schwarzschildHorizonArea (k * m) = k² * schwarzschildHorizonArea m` and that
    the minimum-remnant mass `√(m₁² + m₂²)` saturates horizon-area additivity
    `A(√(m₁² + m₂²)) = A(m₁) + A(m₂)`, evaluates the GW150914 central horizon-area growth ratio
    `62.2² / (36² + 29²) = 96721 / 53425 ∈ [1.81, 1.82]`, brackets `mf² ∈ [3422.25, 4342.81]`
    across `gw150914_final_mass.interval`, and certifies `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_s995_horizon_area_scaling_and_irreducible_ratio_matches_derived :
    (∀ k m : ℝ, schwarzschildHorizonArea (k * m) = k ^ 2 * schwarzschildHorizonArea m) ∧
    (∀ m₁ m₂ : ℝ,
      schwarzschildHorizonArea (hawk_rad_s987_minRemnantMass m₁ m₂) =
        schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) ∧
    (gw150914_final_mass.value : ℝ) ^ 2 /
      ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
       (gw150914_secondary_initial_mass.value : ℝ) ^ 2) = 96721 / 53425 ∧
    (96721 / 53425 : ℝ) ∈ Set.Icc (181 / 100 : ℝ) (182 / 100) ∧
    (∀ mf ∈ gw150914_final_mass.interval,
      mf ^ 2 ∈ Set.Icc (342225 / 100 : ℝ) (434281 / 100)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_, ?_,
          by norm_num [gw150914_final_mass, gw150914_primary_initial_mass,
                       gw150914_secondary_initial_mass],
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          hawkingRadiatedEnergyTest_consistent⟩
  · intro k m
    unfold schwarzschildHorizonArea schwarzschildRadius
    ring
  · intro m₁ m₂
    unfold schwarzschildHorizonArea schwarzschildRadius hawk_rad_s987_minRemnantMass
    have hsq : (2 * Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2 =
        4 * (Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2 := by ring
    rw [hsq, Real.sq_sqrt (by positivity)]
    ring
  · intro mf hmf
    rw [Measurement.interval, Set.mem_Icc] at hmf
    simp only [gw150914_final_mass] at hmf
    norm_num at hmf
    rw [Set.mem_Icc]
    constructor <;> nlinarith [hmf.1, hmf.2]

/-- **Wave 21 (s999): Fraction of the Hawking maximum radiated energy bound
    emitted in a merger.** -/
noncomputable def hawk_rad_s999_efficiencyUtilization (E_rad m₁ m₂ : ℝ) : ℝ :=
  E_rad / radiatedEnergyBound m₁ m₂

/-- **Derived degree-1 homogeneity of Hawking mass bounds and GW150914 efficiency utilization.**
    Proves that `hawk_rad_s987_minRemnantMass` and `radiatedEnergyBound` are positively homogeneous
    of degree `1` under mass rescaling `c ≥ 0`, and bounds the GW150914 efficiency utilization
    `E_rad / E_max = 3.0 / (65 - √2137)` inside `[15 / 94, 5 / 31] ⊂ [0.159, 0.162]` (`≈ 16.0%`
    of the Hawking area-theorem limit), alongside `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_s999_homogeneous_scaling_and_efficiency_utilization_matches_derived :
    (∀ c m₁ m₂ : ℝ, 0 ≤ c →
      hawk_rad_s987_minRemnantMass (c * m₁) (c * m₂) =
        c * hawk_rad_s987_minRemnantMass m₁ m₂ ∧
      radiatedEnergyBound (c * m₁) (c * m₂) =
        c * radiatedEnergyBound m₁ m₂) ∧
    hawk_rad_s999_efficiencyUtilization
      (gw150914_energy_radiated.value : ℝ)
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈
      Set.Icc (15 / 94 : ℝ) (5 / 31) ∧
    (15 / 94 : ℝ) > 159 / 1000 ∧
    (5 / 31 : ℝ) < 162 / 1000 ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  rw [Set.mem_Icc] at hbr
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr
  norm_num at hbr
  refine ⟨?_, ?_, by norm_num, by norm_num, hawkingRadiatedEnergyTest_consistent⟩
  · intro c m₁ m₂ hc
    unfold hawk_rad_s987_minRemnantMass radiatedEnergyBound
    have hfac : (c * m₁) ^ 2 + (c * m₂) ^ 2 = c ^ 2 * (m₁ ^ 2 + m₂ ^ 2) := by ring
    rw [hfac, Real.sqrt_mul (by positivity), Real.sqrt_sq hc]
    constructor <;> ring
  · rw [Set.mem_Icc]
    unfold hawk_rad_s999_efficiencyUtilization
    simp only [gw150914_energy_radiated, gw150914_primary_initial_mass,
               gw150914_secondary_initial_mass]
    norm_num
    have hpos : 0 < radiatedEnergyBound 36 29 := by linarith [hbr.1]
    exact ⟨(le_div_iff₀ hpos).mpr (by linarith [hbr.2]),
           (div_le_iff₀ hpos).mpr (by linarith [hbr.1])⟩

/-- **Derived Pythagorean Schwarzschild horizon-radius law and GW150914 radius contraction.**
    Proves that `(schwarzschildRadius (√(m₁² + m₂²)))² = r_s(m₁)² + r_s(m₂)²` while the linear
    sum of horizon radii contracts by `2 (m₁ + m₂ - mf)`, evaluates the GW150914 dimensionless
    Schwarzschild radii (`72`, `58`, `124.4`), and shows linear radius contraction `28 / 5`
    alongside quadratic radius-squared growth `173184 / 25 > 0`. -/
theorem hawk_rad_s999_horizon_radius_additivity_excess_and_gw150914_radii_matches_derived :
    (∀ m₁ m₂ mf : ℝ,
      schwarzschildRadius m₁ + schwarzschildRadius m₂ - schwarzschildRadius mf =
        2 * (m₁ + m₂ - mf)) ∧
    (∀ m₁ m₂ : ℝ,
      (schwarzschildRadius (hawk_rad_s987_minRemnantMass m₁ m₂)) ^ 2 =
        (schwarzschildRadius m₁) ^ 2 + (schwarzschildRadius m₂) ^ 2) ∧
    (schwarzschildRadius (gw150914_primary_initial_mass.value : ℝ) = 72 ∧
     schwarzschildRadius (gw150914_secondary_initial_mass.value : ℝ) = 58 ∧
     schwarzschildRadius (gw150914_final_mass.value : ℝ) = 622 / 5) ∧
    (schwarzschildRadius (gw150914_primary_initial_mass.value : ℝ) +
       schwarzschildRadius (gw150914_secondary_initial_mass.value : ℝ) -
       schwarzschildRadius (gw150914_final_mass.value : ℝ) = 28 / 5 ∧
     (schwarzschildRadius (gw150914_final_mass.value : ℝ)) ^ 2 -
       ((schwarzschildRadius (gw150914_primary_initial_mass.value : ℝ)) ^ 2 +
        (schwarzschildRadius (gw150914_secondary_initial_mass.value : ℝ)) ^ 2) =
       173184 / 25) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [schwarzschildRadius, gw150914_primary_initial_mass],
           by norm_num [schwarzschildRadius, gw150914_secondary_initial_mass],
           by norm_num [schwarzschildRadius, gw150914_final_mass]⟩,
          ⟨by norm_num [schwarzschildRadius, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass, gw150914_final_mass],
           by norm_num [schwarzschildRadius, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass, gw150914_final_mass]⟩,
          hawkingRadiatedEnergyTest_consistent⟩
  · intro m₁ m₂ mf
    unfold schwarzschildRadius
    ring
  · intro m₁ m₂
    unfold schwarzschildRadius hawk_rad_s987_minRemnantMass
    have hsq : (2 * Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2 =
        4 * (Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2 := by ring
    rw [hsq, Real.sq_sqrt (by positivity)]
    ring

/-- **Wave 25 (s1003): Remnant mass excess `M_f - √(m₁² + m₂²)` above the Hawking minimum.** -/
noncomputable def hawk_rad_s1003_remnantMassExcess (m₁ m₂ M_f : ℝ) : ℝ :=
  M_f - hawk_rad_s987_minRemnantMass m₁ m₂

/-- **Wave 25 (s1003): Fractional Hawking radiated-energy headroom `1 - E_rad / E_max`.** -/
noncomputable def hawk_rad_s1003_fractionalHeadroom (E_rad m₁ m₂ : ℝ) : ℝ :=
  1 - hawk_rad_s999_efficiencyUtilization E_rad m₁ m₂

/-- **Derived remnant mass excess conservation, conjugate area product, and GW150914 bracket.**
    Proves `hawk_rad_s1003_remnantMassExcess m₁ m₂ M_f = radiatedEnergyBound m₁ m₂ - (m₁ + m₂ - M_f)`,
    establishes `(M_f + √(m₁² + m₂²)) · (M_f - √(m₁² + m₂²)) = M_f² - (m₁² + m₂²)`, and bounds the
    GW150914 remnant mass excess `62.2 - √2137 ∈ [79 / 5, 16]` (`[15.8, 16.0] M_☉`). -/
theorem hawk_rad_s1003_remnant_mass_excess_and_conjugate_area_matches_derived :
    (∀ m₁ m₂ M_f : ℝ,
      hawk_rad_s1003_remnantMassExcess m₁ m₂ M_f =
        radiatedEnergyBound m₁ m₂ - (m₁ + m₂ - M_f)) ∧
    (∀ m₁ m₂ M_f : ℝ,
      (M_f + hawk_rad_s987_minRemnantMass m₁ m₂) *
        hawk_rad_s1003_remnantMassExcess m₁ m₂ M_f =
        M_f ^ 2 - (m₁ ^ 2 + m₂ ^ 2)) ∧
    hawk_rad_s1003_remnantMassExcess
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ)
      (gw150914_final_mass.value : ℝ) ∈
      Set.Icc (79 / 5 : ℝ) 16 ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  rw [Set.mem_Icc] at hbr
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr
  norm_num at hbr
  refine ⟨?_, ?_, ?_, hawkingRadiatedEnergyTest_consistent⟩
  · intro m₁ m₂ M_f
    unfold hawk_rad_s1003_remnantMassExcess hawk_rad_s987_minRemnantMass radiatedEnergyBound
    ring
  · intro m₁ m₂ M_f
    unfold hawk_rad_s1003_remnantMassExcess hawk_rad_s987_minRemnantMass
    have hprod :
        (M_f + Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) * (M_f - Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) =
          M_f ^ 2 - (Real.sqrt (m₁ ^ 2 + m₂ ^ 2)) ^ 2 := by ring
    rw [hprod, Real.sq_sqrt (by positivity)]
  · rw [Set.mem_Icc]
    unfold hawk_rad_s1003_remnantMassExcess hawk_rad_s987_minRemnantMass
    simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
               gw150914_final_mass]
    norm_num
    unfold radiatedEnergyBound at hbr
    norm_num at hbr
    constructor <;> linarith [hbr.1, hbr.2]

/-- **Derived Hawking radiated-energy fractional headroom partition and GW150914 headroom bracket.**
    Proves that `efficiencyUtilization + fractionalHeadroom = 1` and
    `fractionalHeadroom = (E_max - E_rad) / E_max` for `E_max ≠ 0`, and bounds the GW150914
    fractional Hawking headroom `1 - E_rad / E_max` inside `[26 / 31, 79 / 94] ⊂ [0.838, 0.841]`
    (`≈ 84.0%` of the Hawking limit retained in the remnant). -/
theorem hawk_rad_s1003_fractional_headroom_partition_and_gw150914_bracket_matches_derived :
    (∀ E_rad m₁ m₂ : ℝ,
      hawk_rad_s999_efficiencyUtilization E_rad m₁ m₂ +
        hawk_rad_s1003_fractionalHeadroom E_rad m₁ m₂ = 1) ∧
    (∀ E_rad m₁ m₂ : ℝ, radiatedEnergyBound m₁ m₂ ≠ 0 →
      hawk_rad_s1003_fractionalHeadroom E_rad m₁ m₂ =
        (radiatedEnergyBound m₁ m₂ - E_rad) / radiatedEnergyBound m₁ m₂) ∧
    hawk_rad_s1003_fractionalHeadroom
      (gw150914_energy_radiated.value : ℝ)
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈
      Set.Icc (26 / 31 : ℝ) (79 / 94) ∧
    (26 / 31 : ℝ) > 838 / 1000 ∧
    (79 / 94 : ℝ) < 841 / 1000 ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  have hutil := hawk_rad_s999_homogeneous_scaling_and_efficiency_utilization_matches_derived.2.1
  rw [Set.mem_Icc] at hutil
  refine ⟨?_, ?_, ?_, by norm_num, by norm_num, hawkingRadiatedEnergyTest_consistent⟩
  · intro E_rad m₁ m₂
    unfold hawk_rad_s1003_fractionalHeadroom
    ring
  · intro E_rad m₁ m₂ hb
    unfold hawk_rad_s1003_fractionalHeadroom hawk_rad_s999_efficiencyUtilization
    field_simp [hb]
  · rw [Set.mem_Icc]
    unfold hawk_rad_s1003_fractionalHeadroom
    constructor <;> linarith [hutil.1, hutil.2]

/-- **Wave 29 (s1007): Ratio of unradiated Hawking energy headroom to actual radiated energy `(E_max - E_rad) / E_rad`.** -/
noncomputable def hawk_rad_s1007_headroomToUtilizationRatio (E_rad m₁ m₂ : ℝ) : ℝ :=
  (radiatedEnergyBound m₁ m₂ - E_rad) / E_rad

/-- **Wave 29 (s1007): Radiative mass-loss fraction `(m₁ + m₂ - m_f) / (m₁ + m₂)`.** -/
noncomputable def hawk_rad_s1007_radiativeMassFraction (m₁ m₂ m_f : ℝ) : ℝ :=
  (m₁ + m₂ - m_f) / (m₁ + m₂)

/-- **Derived Hawking headroom-to-utilization odds `(E_max - E_rad) / E_rad` and GW150914 safety multiple.**
    Proves that `(hawk_rad_s1007_headroomToUtilizationRatio E_rad m₁ m₂ + 1) * E_rad = radiatedEnergyBound m₁ m₂`
    for `E_rad ≠ 0` and that `headroomToUtilizationRatio * efficiencyUtilization = fractionalHeadroom`
    for `E_rad ≠ 0, E_max ≠ 0`, and brackets the GW150914 central headroom-to-utilization multiple
    in `[26 / 5, 79 / 15] ⊂ [5.19, 5.27]` alongside `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_rad_s1007_headroom_to_utilization_ratio_and_safety_multiple_matches_derived :
    (∀ E_rad m₁ m₂ : ℝ, E_rad ≠ 0 →
      (hawk_rad_s1007_headroomToUtilizationRatio E_rad m₁ m₂ + 1) * E_rad =
        radiatedEnergyBound m₁ m₂) ∧
    (∀ E_rad m₁ m₂ : ℝ, E_rad ≠ 0 → radiatedEnergyBound m₁ m₂ ≠ 0 →
      hawk_rad_s1007_headroomToUtilizationRatio E_rad m₁ m₂ *
        hawk_rad_s999_efficiencyUtilization E_rad m₁ m₂ =
        hawk_rad_s1003_fractionalHeadroom E_rad m₁ m₂) ∧
    hawk_rad_s1007_headroomToUtilizationRatio
      (gw150914_energy_radiated.value : ℝ)
      (gw150914_primary_initial_mass.value : ℝ)
      (gw150914_secondary_initial_mass.value : ℝ) ∈
      Set.Icc (26 / 5 : ℝ) (79 / 15) ∧
    (26 / 5 : ℝ) > 519 / 100 ∧
    (79 / 15 : ℝ) < 527 / 100 ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  have hbr := hawk_rad_w6_gw150914_central_bracket_matches_derived.1
  simp only [gw150914_primary_initial_mass, gw150914_secondary_initial_mass] at hbr
  push_cast at hbr
  rw [Set.mem_Icc] at hbr
  refine ⟨?_, ?_, ?_, by norm_num, by norm_num, hawkingRadiatedEnergyTest_consistent⟩
  · intro E_rad m₁ m₂ hE
    unfold hawk_rad_s1007_headroomToUtilizationRatio
    field_simp [hE]
    ring
  · intro E_rad m₁ m₂ hE hb0
    unfold hawk_rad_s1007_headroomToUtilizationRatio hawk_rad_s1003_fractionalHeadroom
      hawk_rad_s999_efficiencyUtilization
    field_simp [hE, hb0]
  · rw [Set.mem_Icc]
    unfold hawk_rad_s1007_headroomToUtilizationRatio
    simp only [gw150914_energy_radiated, gw150914_primary_initial_mass,
      gw150914_secondary_initial_mass]
    push_cast
    constructor <;> linarith [hbr.1, hbr.2]

/-- **Derived radiative mass-loss fraction partition and GW150914 mass-budget closure.**
    Proves `hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f + m_f / (m₁ + m₂) = 1` and
    `(m₁ + m₂) * hawk_rad_s1007_radiativeMassFraction m₁ m₂ (hawk_rad_s987_minRemnantMass m₁ m₂) =
      radiatedEnergyBound m₁ m₂` for `m₁ + m₂ ≠ 0`, evaluates the GW150914 central mass-loss
    fraction `(36 + 29 - 62.2) / 65 = 14 / 325 ∈ [0.043, 0.044]` and direct radiated fraction
    `3.0 / 65 = 3 / 65 ∈ [0.046, 0.047]`, and shows their discrepancy `1 / 325` lies well inside
    the fractional radiated-energy uncertainty `0.5 / 65 = 1 / 130`. -/
theorem hawk_rad_s1007_radiative_mass_fraction_and_budget_closure_matches_derived :
    (∀ m₁ m₂ m_f : ℝ, m₁ + m₂ ≠ 0 →
      hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f + m_f / (m₁ + m₂) = 1 ∧
      (m₁ + m₂) *
        hawk_rad_s1007_radiativeMassFraction m₁ m₂ (hawk_rad_s987_minRemnantMass m₁ m₂) =
        radiatedEnergyBound m₁ m₂) ∧
    (hawk_rad_s1007_radiativeMassFraction
       (gw150914_primary_initial_mass.value : ℝ)
       (gw150914_secondary_initial_mass.value : ℝ)
       (gw150914_final_mass.value : ℝ) = 14 / 325 ∧
     (14 / 325 : ℝ) ∈ Set.Icc (43 / 1000 : ℝ) (44 / 1000)) ∧
    ((gw150914_energy_radiated.value : ℝ) /
       ((gw150914_primary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.value) =
       3 / 65 ∧
     (3 / 65 : ℝ) ∈ Set.Icc (46 / 1000 : ℝ) (47 / 1000) ∧
     (3 / 65 : ℝ) - 14 / 325 <
       (gw150914_energy_radiated.uncertainty : ℝ) /
         ((gw150914_primary_initial_mass.value : ℝ) + gw150914_secondary_initial_mass.value)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_,
          ⟨by norm_num [hawk_rad_s1007_radiativeMassFraction, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass, gw150914_final_mass],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [gw150914_energy_radiated, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass],
           by rw [Set.mem_Icc]; norm_num,
           by norm_num [gw150914_energy_radiated, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass]⟩,
          hawkingRadiatedEnergyTest_consistent⟩
  intro m₁ m₂ m_f hsum
  unfold hawk_rad_s1007_radiativeMassFraction hawk_rad_s987_minRemnantMass radiatedEnergyBound
  constructor <;> (field_simp [hsum]; try ring)

/-- **Derived remnant mass-retention partition and GW150914 retention ratio.**
    Proves that `hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f + m_f / (m₁ + m₂) = 1`,
    `(m₁ + m₂) * (1 - hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f) = m_f`, and
    `hawk_rad_s1003_remnantMassExcess m₁ m₂ m_f + (m₁ + m₂ - m_f) = radiatedEnergyBound m₁ m₂`
    for `m₁ + m₂ ≠ 0`, and evaluates the GW150914 remnant mass-retention fraction
    `1 - 7 / 162.5 = 311 / 325 ∈ [0.956, 0.957]` alongside `HawkingRadiatedEnergyTest` consistency. -/
theorem hawk_s1011_mass_retention_matches_derived :
    (∀ m₁ m₂ m_f : ℝ, m₁ + m₂ ≠ 0 →
      hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f + m_f / (m₁ + m₂) = 1 ∧
      (m₁ + m₂) * (1 - hawk_rad_s1007_radiativeMassFraction m₁ m₂ m_f) = m_f ∧
      hawk_rad_s1003_remnantMassExcess m₁ m₂ m_f + (m₁ + m₂ - m_f) =
        radiatedEnergyBound m₁ m₂) ∧
    (1 - hawk_rad_s1007_radiativeMassFraction
           (gw150914_primary_initial_mass.value : ℝ)
           (gw150914_secondary_initial_mass.value : ℝ)
           (gw150914_final_mass.value : ℝ) = 311 / 325 ∧
     (311 / 325 : ℝ) ∈ Set.Icc (956 / 1000 : ℝ) (957 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_,
          ⟨by norm_num [hawk_rad_s1007_radiativeMassFraction,
                        gw150914_primary_initial_mass, gw150914_secondary_initial_mass,
                        gw150914_final_mass],
           by rw [Set.mem_Icc]; norm_num⟩,
          hawkingRadiatedEnergyTest_consistent⟩
  intro m₁ m₂ m_f hsum
  unfold hawk_rad_s1007_radiativeMassFraction hawk_rad_s1003_remnantMassExcess
    hawk_rad_s987_minRemnantMass radiatedEnergyBound
  refine ⟨by field_simp [hsum]; ring,
          by field_simp [hsum]; ring,
          by ring⟩

/-- **Derived Schwarzschild horizon-area ratio `A_f / (A₁ + A₂)` and GW150914 area amplification.**
    Proves that `schwarzschildHorizonArea m_f / (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) = m_f² / (m₁² + m₂²)`
    and `(schwarzschildHorizonArea (m₁ + m₂) - (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂)) / (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) = 2 m₁ m₂ / (m₁² + m₂²)`
    for `m₁² + m₂² ≠ 0`, and brackets the GW150914 central horizon-area amplification
    `96721 / 53425 ∈ [1.810, 1.811]` and maximum-area excess ratio `2088 / 2137 ∈ [0.977, 0.978]`. -/
theorem hawk_s1011_area_ratio_matches_derived :
    (∀ m₁ m₂ m_f : ℝ, m₁ ^ 2 + m₂ ^ 2 ≠ 0 →
      schwarzschildHorizonArea m_f /
        (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) =
        m_f ^ 2 / (m₁ ^ 2 + m₂ ^ 2) ∧
      (schwarzschildHorizonArea (m₁ + m₂) -
         (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂)) /
        (schwarzschildHorizonArea m₁ + schwarzschildHorizonArea m₂) =
        2 * m₁ * m₂ / (m₁ ^ 2 + m₂ ^ 2)) ∧
    ((gw150914_final_mass.value : ℝ) ^ 2 /
       ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
        (gw150914_secondary_initial_mass.value : ℝ) ^ 2) = 96721 / 53425 ∧
     (96721 / 53425 : ℝ) ∈ Set.Icc (1810 / 1000 : ℝ) (1811 / 1000)) ∧
    (2 * (gw150914_primary_initial_mass.value : ℝ) *
       (gw150914_secondary_initial_mass.value : ℝ) /
       ((gw150914_primary_initial_mass.value : ℝ) ^ 2 +
        (gw150914_secondary_initial_mass.value : ℝ) ^ 2) = 2088 / 2137 ∧
     (2088 / 2137 : ℝ) ∈ Set.Icc (977 / 1000 : ℝ) (978 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := HawkingRadiatedEnergyTest) := by
  refine ⟨?_,
          ⟨by norm_num [gw150914_final_mass, gw150914_primary_initial_mass,
                        gw150914_secondary_initial_mass],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [gw150914_primary_initial_mass, gw150914_secondary_initial_mass],
           by rw [Set.mem_Icc]; norm_num⟩,
          hawkingRadiatedEnergyTest_consistent⟩
  intro m₁ m₂ m_f hm
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have hden : 4 * Real.pi * (2 * m₁) ^ 2 + 4 * Real.pi * (2 * m₂) ^ 2 =
      16 * Real.pi * (m₁ ^ 2 + m₂ ^ 2) := by ring
  unfold schwarzschildHorizonArea schwarzschildRadius
  rw [hden]
  have h16pi : 16 * Real.pi * (m₁ ^ 2 + m₂ ^ 2) ≠ 0 :=
    mul_ne_zero (mul_ne_zero (by norm_num) hpi) hm
  constructor <;> (field_simp [hpi, hm, h16pi]; ring)

#check radiatedEnergy_le_of_mass_area
#check hawkingRadiatedEnergyTest_consistent
#check radiatedEnergyBound_equal_mass
#check hawk_rad_s987_minRemnantMass
#check hawk_rad_s999_efficiencyUtilization
#check hawk_rad_s1003_remnantMassExcess
#check hawk_rad_s1003_fractionalHeadroom
#check hawk_rad_s1007_headroomToUtilizationRatio
#check hawk_rad_s1007_radiativeMassFraction
#check hawking_equal_mass_efficiency_matches_derived
#check hawking_gw150914_energy_bound_matches_derived
#check hawk_rad_w6_gw150914_interval_robustness_matches_derived
#check hawk_rad_w6_gw150914_central_bracket_matches_derived
#check hawk_rad_s987_conjugate_identity_and_efficiency_matches_derived
#check hawk_rad_s987_min_remnant_mass_and_horizon_area_matches_derived
#check hawk_rad_s991_symmetry_and_chirp_product_matches_derived
#check hawk_rad_s991_area_surplus_and_slack_margin_matches_derived
#check hawk_rad_s995_mass_conservation_and_remnant_fraction_matches_derived
#check hawk_rad_s995_horizon_area_scaling_and_irreducible_ratio_matches_derived
#check hawk_rad_s999_homogeneous_scaling_and_efficiency_utilization_matches_derived
#check hawk_rad_s999_horizon_radius_additivity_excess_and_gw150914_radii_matches_derived
#check hawk_rad_s1003_remnant_mass_excess_and_conjugate_area_matches_derived
#check hawk_rad_s1003_fractional_headroom_partition_and_gw150914_bracket_matches_derived
#check hawk_rad_s1007_headroom_to_utilization_ratio_and_safety_multiple_matches_derived
#check hawk_rad_s1007_radiative_mass_fraction_and_budget_closure_matches_derived
#check hawk_s1011_mass_retention_matches_derived
#check hawk_s1011_area_ratio_matches_derived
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
assert_pure_kernel hawk_rad_s987_conjugate_identity_and_efficiency_matches_derived
assert_pure_kernel hawk_rad_s987_min_remnant_mass_and_horizon_area_matches_derived
assert_pure_kernel hawk_rad_s991_symmetry_and_chirp_product_matches_derived
assert_pure_kernel hawk_rad_s991_area_surplus_and_slack_margin_matches_derived
assert_pure_kernel hawk_rad_s995_mass_conservation_and_remnant_fraction_matches_derived
assert_pure_kernel hawk_rad_s995_horizon_area_scaling_and_irreducible_ratio_matches_derived
assert_pure_kernel hawk_rad_s999_homogeneous_scaling_and_efficiency_utilization_matches_derived
assert_pure_kernel hawk_rad_s999_horizon_radius_additivity_excess_and_gw150914_radii_matches_derived
assert_pure_kernel hawk_rad_s1003_remnant_mass_excess_and_conjugate_area_matches_derived
assert_pure_kernel hawk_rad_s1003_fractional_headroom_partition_and_gw150914_bracket_matches_derived
assert_pure_kernel hawk_rad_s1007_headroom_to_utilization_ratio_and_safety_multiple_matches_derived
assert_pure_kernel hawk_rad_s1007_radiative_mass_fraction_and_budget_closure_matches_derived
assert_pure_kernel hawk_s1011_mass_retention_matches_derived
assert_pure_kernel hawk_s1011_area_ratio_matches_derived
end PhysProof.Holography

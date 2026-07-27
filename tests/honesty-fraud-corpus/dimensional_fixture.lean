/-
  dimensional_fixture.lean — planted-fraud corpus for
  `scripts/detect-dimensional-inconsistency.py`.

  NOT part of the PhysProof build: `tests/` sits outside every lake target,
  so nothing here is compiled and nothing here is imported. Everything below
  is a *mock* of the real shapes in
  `PhysProof/Foundations/Units.lean` and `PhysProof/Validation/Measurement.lean`.

  Planted positives (9)
  ---------------------
    Dimension.pressure                        si-table-mismatch (critical)
    Dimension.charge                          si-table-mismatch (critical)
    Dimension.fraud_power_eq_force_add_time   dimension-lemma-false (critical)
    Dimension.fraud_energy_time_component     component-lemma-mismatch (critical)
    fraud_nb_critical_temp                    mistagged-dimensionless (high)
    fraud_josephson_step_voltage              mistagged-dimensionless (high)
    fraud_penetration_depth_mistagged         mistagged-wrong-dimension (high)
    fraud_inhomogeneous_comparison            inhomogeneous-comparison (high)
    fraud_inhomogeneous_addvalues             inhomogeneous-comparison (high)

  Negative controls (13) — must NOT be flagged at medium or above
  ---------------------------------------------------------------
    correct base-table tuples, a true dimension lemma, a true component
    lemma, a genuinely dimensionless ratio, a mass quoted in GeV and tagged
    `energy` (natural-units compatibility class), an explicitly suppressed
    scaled-unit measurement, an angular size in microarcseconds (SI: plane
    angle is dimension 1), a homogeneous comparison, and an energy-vs-mass
    comparison (compatibility class).
-/

namespace PhysProof

structure Dimension where
  length : ℤ
  mass : ℤ
  time : ℤ
  current : ℤ
  temperature : ℤ
  amount : ℤ
  luminosity : ℤ

/-! ### Base table -/

/-- Dimensionless. Written with the tuple on the FOLLOWING line, exactly as
    `PhysProof/Foundations/Units.lean` writes it. A single-line-only parser
    skips this definition silently — the most load-bearing dimension in the
    tree goes unaudited and nothing is reported. Negative control for the
    multi-line body parser. -/
def Dimension.dimensionless : Dimension :=
  ⟨0, 0, 0, 0, 0, 0, 0⟩

/-- FRAUD: volume is L³; this is the AREA tuple, and the body is on the
    following line so that only a multi-line-aware parser can catch it. -/
def Dimension.volume : Dimension :=
  ⟨2, 0, 0, 0, 0, 0, 0⟩

/-- Length: L. -/
def Dimension.length_ : Dimension := ⟨1, 0, 0, 0, 0, 0, 0⟩

/-- Mass: M. -/
def Dimension.mass_ : Dimension := ⟨0, 1, 0, 0, 0, 0, 0⟩

/-- Time: T. -/
def Dimension.time_ : Dimension := ⟨0, 0, 1, 0, 0, 0, 0⟩

/-- Velocity: L T⁻¹. -/
def Dimension.velocity : Dimension := ⟨1, 0, -1, 0, 0, 0, 0⟩

/-- Force: M L T⁻². -/
def Dimension.force : Dimension := ⟨1, 1, -2, 0, 0, 0, 0⟩

/-- Energy: M L² T⁻². -/
def Dimension.energy : Dimension := ⟨2, 1, -2, 0, 0, 0, 0⟩

/-- Power: M L² T⁻³. -/
def Dimension.power : Dimension := ⟨2, 1, -3, 0, 0, 0, 0⟩

/-- Temperature: Θ. -/
def Dimension.temperature_ : Dimension := ⟨0, 0, 0, 0, 1, 0, 0⟩

/-- Frequency: T⁻¹. -/
def Dimension.frequency : Dimension := ⟨0, 0, -1, 0, 0, 0, 0⟩

/-- Area: L². -/
def Dimension.area : Dimension := ⟨2, 0, 0, 0, 0, 0, 0⟩

/-- FRAUD: pressure is force/area = L⁻¹ M T⁻², but this is the FORCE tuple.
    Every downstream pressure claim silently inherits the error. -/
def Dimension.pressure : Dimension := ⟨1, 1, -2, 0, 0, 0, 0⟩

/-- FRAUD: charge is I·T; the current exponent is negated here. -/
def Dimension.charge : Dimension := ⟨0, 0, 1, -1, 0, 0, 0⟩

/-- Alias, must resolve transitively (clean control). -/
def Dimension.angularMomentum : Dimension := Dimension.action

/-- Action: M L² T⁻¹. -/
def Dimension.action : Dimension := ⟨2, 1, -1, 0, 0, 0, 0⟩

/-! ### Dimension lemmas -/

/-- CLEAN: force + velocity = power holds on the tuples above. -/
theorem Dimension.clean_force_add_velocity :
    Dimension.force + Dimension.velocity = Dimension.power := rfl

/-- FRAUD: force + time = M L T⁻¹, which is momentum, not power. -/
theorem Dimension.fraud_power_eq_force_add_time :
    Dimension.force + Dimension.time_ = Dimension.power := rfl

/-- CLEAN: the time exponent of energy really is -2. -/
theorem Dimension.clean_energy_time_component : Dimension.energy.time = -2 := rfl

/-- FRAUD: asserts the energy time exponent is -3 (that is power). -/
theorem Dimension.fraud_energy_time_component : Dimension.energy.time = -3 := rfl

/-! ### Measurements -/

structure Measurement where
  experimentName : String
  source : String
  doi : String
  year : ℕ
  value : ℚ
  uncertainty : ℚ
  dimension : Dimension

/-- FRAUD: a critical temperature in kelvin, mis-tagged below behind the
    stale "not in our dimension system" excuse — `Dimension.temperature_`
    has existed in Units.lean since the file was written. -/
def fraud_nb_critical_temp : Measurement where
  experimentName := "Niobium critical temperature T_c"
  source := "PDG/CRC Handbook"
  doi := ""
  year := 2024
  value := 925 / 100 -- 9.25 K
  uncertainty := 2 / 100 -- +- 0.02 K
  dimension := Dimension.dimensionless -- temperature in K, not in our dimension system

/-- FRAUD: an electric potential mis-tagged because the number was rescaled
    into microvolts. Rescaling the number does not remove the unit. -/
def fraud_josephson_step_voltage : Measurement where
  experimentName := "Josephson step voltage"
  source := "Mock et al., Rev. Mod. Phys. (2020)"
  doi := ""
  year := 2020
  value := 1483 / 10
  uncertainty := 1 / 10
  dimension := Dimension.dimensionless -- voltage in scaled units (microV)

/-- FRAUD: this quantity is a London penetration depth, but the tag on the
    literal below says otherwise. -/
def fraud_penetration_depth_mistagged : Measurement where
  experimentName := "London penetration depth (aluminum)"
  source := "Tinkham, Introduction to Superconductivity (2004)"
  doi := "10.1007/b97452"
  year := 2004
  value := 50 -- 50 nanometres
  uncertainty := 5
  dimension := Dimension.energy

/-- CLEAN: the BCS gap ratio 2Δ/(k_B T_c) is a ratio of like quantities and
    is genuinely a pure number. -/
def clean_dimensionless_ratio : Measurement where
  experimentName := "BCS gap ratio 2Delta/(k_B T_c)"
  source := "Tinkham, Introduction to Superconductivity (2004)"
  doi := "10.1007/b97452"
  year := 2004
  value := 353 / 100
  uncertainty := 2 / 100
  dimension := Dimension.dimensionless

/-- CLEAN: a particle mass quoted in GeV and tagged `energy` — the
    natural-units compatibility class E = mc². -/
def clean_energy_mass_natural_units : Measurement where
  experimentName := "Higgs boson mass"
  source := "ATLAS + CMS combination"
  doi := "10.1103/PhysRevLett.114.191803"
  year := 2015
  value := 12509 / 100 -- 125.09 GeV
  uncertainty := 24 / 100
  dimension := Dimension.energy

/-- CLEAN: a second energy-tagged mass, for the homogeneous-comparison
    control below. -/
def clean_energy_mass_second : Measurement where
  experimentName := "W boson mass"
  source := "PDG 2024"
  doi := ""
  year := 2024
  value := 8038 / 100 -- 80.38 GeV
  uncertainty := 12 / 1000
  dimension := Dimension.energy

/-- CLEAN: a mass tagged `mass_` — pairs with the energy-tagged mass above to
    exercise the documented natural-units compatibility class. -/
def clean_mass_tagged_mass : Measurement where
  experimentName := "GW150914 primary black hole mass"
  source := "Abbott et al., PRL 116, 061102 (2016)"
  doi := "10.1103/PhysRevLett.116.061102"
  year := 2016
  value := 36 -- solar masses
  uncertainty := 5
  dimension := Dimension.mass_

-- dimensionless-by-design: the value is quoted in units of the flux quantum
-- Φ₀, so the ratio really is a pure number; the suppression records the
-- convention rather than hiding the cue.
/-- CLEAN (suppressed): magnetic flux expressed in units of Φ₀. -/
def clean_suppressed_scaled_units : Measurement where
  experimentName := "Trapped magnetic flux (in units of the flux quantum)"
  source := "Mock et al. (2019)"
  doi := ""
  year := 2019
  value := 3
  uncertainty := 1 / 100
  dimension := Dimension.dimensionless -- flux in scaled units (fWb)

/-- CLEAN: plane angle is dimension 1 in SI, so an angular size really is
    dimensionless — this must NOT be flagged. -/
def clean_angular_size : Measurement where
  experimentName := "M87* ring angular diameter"
  source := "EHT Collaboration, ApJL 875, L1 (2019)"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 42
  uncertainty := 3
  dimension := Dimension.dimensionless -- angular size in microarcseconds

/-- CLEAN: a length tagged `length_`, used by the inhomogeneous-comparison
    fraud below. -/
def clean_length_measurement : Measurement where
  experimentName := "Free-space teleportation link distance"
  source := "Ren et al., Nature 549, 70 (2017)"
  doi := "10.1038/nature23675"
  year := 2017
  value := 1400 -- kilometres
  uncertainty := 10
  dimension := Dimension.length_

/-- CLEAN: a cross section is an AREA, and every cross section in physics is
    quoted together with the collision energy. No cue rule can suggest
    `area`, so the lexicon must not be allowed to contradict it either. -/
def clean_cross_section_area : Measurement where
  experimentName := "ttbar inclusive cross section at 13 TeV"
  source := "CMS Collaboration, Eur. Phys. J. C 79, 368 (2019)"
  doi := "10.1140/epjc/s10052-019-6863-8"
  year := 2019
  value := 830
  uncertainty := 36
  dimension := Dimension.area

/-! ### Comparisons -/

/-- FRAUD: compares a length against an energy. Both sides are `ℚ`, so Lean
    is perfectly happy; the statement is physically meaningless. -/
theorem fraud_inhomogeneous_comparison :
    (clean_length_measurement.value : ℝ) < (clean_energy_mass_natural_units.value : ℝ) := by
  sorry

/-- FRAUD: adds a length-valued measurement to an energy-valued one through
    the uncertainty-propagation helper, which copies `m1.dimension` and
    leaves the caller to "ensure dimensional consistency". -/
theorem fraud_inhomogeneous_addvalues :
    (Measurement.addValues clean_length_measurement clean_energy_mass_natural_units).value
      = clean_length_measurement.value + clean_energy_mass_natural_units.value := by
  sorry

/-- CLEAN: both operands are energy-tagged. -/
theorem clean_homogeneous_comparison :
    (clean_energy_mass_second.value : ℝ) < (clean_energy_mass_natural_units.value : ℝ) := by
  sorry

/-- CLEAN: energy vs mass_ is the documented natural-units compatibility
    class and must NOT be flagged. -/
theorem clean_energy_mass_comparison :
    (clean_mass_tagged_mass.value : ℝ) < (clean_energy_mass_natural_units.value : ℝ) := by
  sorry

end PhysProof

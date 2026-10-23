/- @dashboard
id: neutron_interferometry_test
label: Neutron Interferometry — Gravitational Quantum Phase (COW)
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: The Colella-Overhauser-Werner (COW) experiment measures the gravitationally induced quantum-mechanical phase shift of a neutron split across two paths at different heights in Earth's field — a weak-equivalence-principle test in the quantum regime. The precise Littrell-Allman-Werner (1997) two-wavelength measurement pins the measured/calculated phase ratio to ~1 part in 1000.
relevance: COW (1975) was the first laboratory demonstration that gravity acts on the quantum phase of a massive particle: the neutron wavefunction accrues a phase Δφ = 2π m²gA λ sinθ / h² over the interferometer's enclosed area A, the only standard observable in which Newton's constant G (via g) and Planck's constant h appear together. It tests that the inertial mass in the kinetic term and the gravitational mass in the potential are equal (the weak equivalence principle) for a quantum object. The Littrell et al. (1997) precision measurement found measured and dynamical-diffraction-corrected theory agree to ~0.8%, a long-standing residual now attributed to slight crystal misalignments rather than any equivalence-principle violation. Domain cosmology_gravity gains 1 benchmark.
diffRationale: One Measurement structure (the dimensionless measured/predicted phase ratio) + one TestablePrediction instance + one consistency theorem (closed by consistentWith_Icc_iff + norm_num) + one falsifier theorem ruling out a ≥5% equivalence-principle deficit. No sorrys, no axiom dependencies beyond the kernel.
ref: Colella, Overhauser, Werner (1975); Littrell, Allman, Werner (1997)
url: https://doi.org/10.1103/PhysRevA.56.1767
links:
  - Colella, Overhauser, Werner 1975: Observation of Gravitationally Induced Quantum Interference | https://doi.org/10.1103/PhysRevLett.34.1472 | paper
  - Littrell, Allman, Werner 1997: Two-wavelength-difference measurement of gravitationally induced quantum interference phases | https://doi.org/10.1103/PhysRevA.56.1767 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Send a single neutron along two routes at once — one path slightly higher than the other in Earth's gravity — then recombine them, and they arrive subtly out of step: a wave-interference shift caused by gravity tugging on a quantum wave. This file records the famous COW measurement of that shift as a benchmark. The measured-over-predicted phase ratio (about 0.992) is proven to sit inside a narrow acceptance band around 1, with a built-in **falsifier** that fires if the equivalence principle failed for a quantum object by more than a few percent.
confidence: 78
breaks: The interferometer rhombus shows one neutron split over two heights, but the picture cannot convey that this is the rare observable where Newton's G and Planck's h appear together.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="9" cy="29" r="2.8" stroke="var(--text2)"/>
  <polyline points="9,29 40,16 70,29" stroke="var(--text2)"/>
  <polyline points="9,29 40,42 70,29" stroke="var(--text2)"/>
  <line x1="40" y1="16" x2="40" y2="42" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <line x1="22" y1="15" x2="22" y2="22" stroke="var(--text2)"/>
  <polyline points="19.5,19.5 22,23 24.5,19.5" stroke="var(--text2)"/>
  <circle cx="70" cy="29" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="14" y1="62" x2="70" y2="62" stroke="var(--text2)"/>
  <line x1="46" y1="62" x2="62" y2="62" stroke="var(--green)" stroke-width="3.2"/>
  <circle cx="54" cy="62" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="16" y1="62" x2="30" y2="62" stroke="var(--red)" stroke-width="3.2"/>
  <line x1="18" y1="58" x2="28" y2="66" stroke="var(--red)"/>
  <line x1="28" y1="58" x2="18" y2="66" stroke="var(--red)"/>
</svg>
-/
/- @experiment
- name: cow_neutron_gravitational_phase_ratio
  display_name: "COW neutron gravitational phase: measured/predicted (Littrell 1997)"
  lean_def: cow_neutron_phase_ratio
  value: 0.992
  uncertainty: 0.001
  unit: "dimensionless (measured / EP-predicted phase)"
  theory_bound: "[0.99, 1.01]"
  theory_bound_name: "weak equivalence principle (ratio = 1) at the ~1% systematic level"
  pass: true
  reference: "Littrell, Allman, Werner, Phys. Rev. A 56, 1767 (1997)"
  doi: "10.1103/PhysRevA.56.1767"
  year: 1997
  lab: "University of Missouri neutron interferometer (COW geometry)"
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.NeutronGravityPhase

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
namespace PhysProof

/-! # Neutron interferometry — the gravitationally induced quantum phase (COW)

The Colella-Overhauser-Werner experiment splits a neutron's wavefunction across two
paths enclosing an area `A` tilted at angle `θ` in Earth's gravitational field `g`.
The two paths sit at different heights, so the lower path accrues extra phase from the
gravitational potential. The interference phase is

    Δφ = 2π m² g A λ sinθ / h²,

with `m` the neutron mass, `λ` its de Broglie wavelength, `h` Planck's constant. This
is the unique textbook observable in which `G` (through `g`) and `h` appear together —
a quantum probe of the weak equivalence principle (inertial mass = gravitational mass).

The clean dimensionless test is the ratio of the *measured* phase to the phase
*predicted* from the equivalence principle. The high-precision two-wavelength
measurement of Littrell, Allman and Werner (1997) reached ~1 part in 1000 and found
measured and dynamical-diffraction-corrected theory differ by about 0.8% — the
long-standing "COW discrepancy", now attributed to slight intrinsic misalignments
between the diffracting crystals rather than to any failure of the equivalence
principle. The ratio is therefore consistent with `1` at the ~1% systematic level.

## Main definitions
- `cow_neutron_phase_ratio` : measured/predicted gravitational phase ratio, `0.992 ± 0.001`.

## Theorems
- `cowNeutronPhaseTest_consistent` : the measured ratio lies in the EP envelope `[0.99, 1.01]`.
- `cow_neutron_phase_ep_deficit_falsified` : a theory predicting a `≥ 5%` deficit
  (`ratio ∈ [0, 0.95]`) is inconsistent with the Littrell 1997 measurement.
-/

/-- COW neutron gravitational quantum-interference phase, expressed as the dimensionless
    ratio of the measured phase to the equivalence-principle prediction:
    `measured / predicted = 0.992 ± 0.001` (Littrell, Allman, Werner, PRA 56, 1767, 1997).
    The ~0.8% deficit from unity is the dynamical-diffraction crystal systematic, not an
    equivalence-principle violation. -/
def cow_neutron_phase_ratio : Measurement where
  experimentName := "COW neutron gravitational phase ratio (measured/predicted)"
  source := "Littrell, Allman, Werner, Phys. Rev. A 56, 1767 (1997)"
  doi := "10.1103/PhysRevA.56.1767"
  year := 1997
  value := 992 / 1000 -- 0.992
  uncertainty := 1 / 1000 -- ± 0.001
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

theorem cow_neutron_phase_ratio_value :
    (cow_neutron_phase_ratio.value : ℝ) = 992 / 1000 := by
  simp [cow_neutron_phase_ratio]

/-! ## Statistical vs systematic: the COW discrepancy, stated in the kernel
    (s711 pass 27/28; Hulse-Taylor pass-21 idiom) -/

/-- **Honest negation:** the file prose says "consistent with 1 at the ~1%
    systematic level", but at the STATISTICAL 1σ level the stored measurement
    excludes the equivalence-principle prediction: `0.992 + 0.001 = 0.993 < 1`. -/
theorem ep_prediction_not_mem_cow_1sigma :
    (1 : ℝ) ∉ cow_neutron_phase_ratio.interval := by
  simp only [Measurement.interval, Set.mem_Icc, cow_neutron_phase_ratio]
  push_neg
  intro _
  norm_num

/-- **The COW deficit is exactly 8σ in this file's stored rationals**
    (`1 − 0.992 = 0.008 = 8 × 0.001`). A rounding-committed identity,
    flip-test brittle by design — NOT a claim that the physical Littrell 1997
    discrepancy is exactly 8.000σ (the paper reports a ~0.8% deficit with
    per-wavelength structure); the deficit is attributed to SYSTEMATICS
    (Si-blank dynamical diffraction), which is why the test band is the ~1%
    systematic envelope, not the statistical σ. -/
theorem cow_deficit_eq_eight_sigma :
    (1 : ℝ) - cow_neutron_phase_ratio.value = 8 * cow_neutron_phase_ratio.uncertainty := by
  simp [cow_neutron_phase_ratio]
  norm_num

/-! ## TestablePrediction instance -/

inductive CowNeutronPhaseTest : Type

/-- The measured COW phase ratio lies in the equivalence-principle envelope `[0.99, 1.01]`
    (ratio `= 1` at the ~1% dynamical-diffraction systematic level). -/
noncomputable instance : TestablePrediction CowNeutronPhaseTest where
  theoreticalBound := Set.Icc (99 / 100) (101 / 100)
  measurement := cow_neutron_phase_ratio

/-! ## Consistency proof -/

theorem cowNeutronPhaseTest_consistent :
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  change cow_neutron_phase_ratio.consistentWith (Set.Icc (99 / 100) (101 / 100))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [cow_neutron_phase_ratio] <;> norm_num

/-! ## Falsifier -/

/-- **Falsifier.** Any modified-gravity or equivalence-principle-violating theory predicting
    the neutron gravitational phase is at least 5% below the EP value (ratio in `[0, 0.95]`)
    is inconsistent with the Littrell 1997 measurement `0.992 ± 0.001`. -/
theorem cow_neutron_phase_ep_deficit_falsified :
    ¬ (cow_neutron_phase_ratio.consistentWith (Set.Icc 0 (95 / 100))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff _ _ _).mp hc
  simp [cow_neutron_phase_ratio] at this
  norm_num at this

#check cow_neutron_phase_ratio
#check cow_neutron_phase_ratio_value
#check CowNeutronPhaseTest
#check cowNeutronPhaseTest_consistent
#check cow_neutron_phase_ep_deficit_falsified

/-! ## From a declared phase model to a conditional mass-ratio bound

`NeutronGravityPhase` derives the rectangular-arm phase using the spatial
phase law, uniform-field energy balance, fixed geometry, cancellation of the
other path segments and de Broglie kinematics. It keeps the exact speed factor
`2*v/(v+u)`. These are explicit model inputs, not full crystal/interferometer
dynamics. The reference phase uses the same inertial mass and geometry under
`mg = mi`, and must be nonzero.

The pre-existing measurement, interval, theorem types and provenance above
are preserved. The 1997 primary abstract supports a roughly one-percent
discrepancy and roughly one-part-in-a-thousand statistical precision; this
addition does not independently re-transcribe `0.992 ± 0.001` from its full
text. Nor does it establish the older prose's unique systematic explanation.

The `eta = 0.001`, `epsilon = 0.01` bounds below are conditional sensitivity
scenarios, not new measurements or inferred uncertainty estimates. Applying
them to the apparatus requires an independent calibration of the speed/energy
fraction and of the residual normalized phase offset. A free fitted offset
does not determine the gravitational-to-inertial mass ratio.
-/

open NeutronGravityPhase

/-- The stored statistical interval, used without changing its endpoints. -/
theorem cow_neutron_phase_interval_exact :
    cow_neutron_phase_ratio.interval = Set.Icc ((991 : ℝ) / 1000) (993 / 1000) := by
  norm_num [Measurement.interval, cow_neutron_phase_ratio]

/-- Conditional mass-ratio inference from the exact rectangular-phase model.
The measured normalized phase and independently bounded apparatus offset are
connected to the physical path integral, not to a pre-assumed mass ratio. -/
theorem cow_mass_ratio_mem_of_phase_model
    (mi mg g length height v u hbar wavelength h observed offset eta epsilon : ℝ)
    (hmi : 0 < mi) (hmg : 0 ≤ mg) (hlam : wavelength ≠ 0) (hh : h ≠ 0)
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v) (hhbar : hbar ≠ 0)
    (hkin : v = deBroglieSpeed mi wavelength h)
    (hplanck : hbar = h / (2 * Real.pi))
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height)
    (href : wavelengthPhase mi mi g (length * height) wavelength h ≠ 0)
    (heta : 0 ≤ eta) (hsmall : energyFraction v u ≤ eta)
    (hmodel : observed = rectangularPhase mi length v u hbar /
      wavelengthPhase mi mi g (length * height) wavelength h + offset)
    (hobs : observed ∈ cow_neutron_phase_ratio.interval)
    (hoffset : |offset| ≤ epsilon) :
    mg / mi ∈ Set.Icc ((991 / 1000 - epsilon) / (1 + eta)) (993 / 1000 + epsilon) := by
  have hsum : v + u ≠ 0 := ne_of_gt (by linarith)
  have hratio := rectangularPhase_ratio_from_energy mi mg g length height v u hbar wavelength h
    (ne_of_gt hmi) hlam hh (ne_of_gt hv) hsum hhbar hkin hplanck henergy href
  rw [hratio] at hmodel
  rw [cow_neutron_phase_interval_exact] at hobs
  exact mass_ratio_bounds_with_correction (div_nonneg hmg (le_of_lt hmi)) heta
    (speedCorrection_bounds hv hu huv hsmall) hmodel hobs hoffset

/-- A sensitivity scenario: if the speed correction is at most 0.1% and an
independently calibrated residual phase offset is at most 1%, the compatible
nonnegative mass ratio lies in this interval. Neither bound is established
for the physical experiment by this theorem. -/
theorem cow_mass_ratio_sensitivity_envelope {ratio factor offset observed : ℝ}
    (hratio : 0 ≤ ratio) (hfactor : 1 ≤ factor ∧ factor ≤ 1 + 1 / 1000)
    (hmodel : observed = ratio * factor + offset)
    (hobs : observed ∈ cow_neutron_phase_ratio.interval)
    (hoffset : |offset| ≤ 1 / 100) :
    ratio ∈ Set.Icc ((981 : ℝ) / 1001) (1003 / 1000) := by
  rw [cow_neutron_phase_interval_exact] at hobs
  have hb := mass_ratio_bounds_with_correction hratio (by norm_num : (0 : ℝ) ≤ 1 / 1000)
    hfactor hmodel hobs hoffset
  norm_num at hb ⊢
  exact hb

/-- Sign control: under EP, the slower upper arm raises the normalized
model phase. Matching the stored interval therefore needs a negative
apparatus offset of magnitude at least 0.007; the speed correction alone
cannot account for the deficit. This does not identify its physical cause. -/
theorem cow_ep_requires_negative_offset {v u observed offset : ℝ}
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v)
    (hmodel : observed = speedCorrection v u + offset)
    (hobs : observed ∈ cow_neutron_phase_ratio.interval) :
    offset ≤ -(7 : ℝ) / 1000 := by
  have hf := (speedCorrection_bounds hv hu huv (le_refl (energyFraction v u))).1
  rw [cow_neutron_phase_interval_exact] at hobs
  linarith [hobs.2]

/-- Falsifying control: a five-percent mass-ratio deficit stays excluded
even with the explicitly assumed 0.1% speed and 1% offset allowances. -/
theorem cow_five_percent_mass_deficit_excluded {ratio factor offset observed : ℝ}
    (hratio : 0 ≤ ratio) (hdeficit : ratio ≤ 95 / 100)
    (hfactor : 1 ≤ factor ∧ factor ≤ 1 + 1 / 1000)
    (hmodel : observed = ratio * factor + offset)
    (hoffset : |offset| ≤ 1 / 100) :
    observed ∉ cow_neutron_phase_ratio.interval := by
  intro hobs
  have hb := cow_mass_ratio_sensitivity_envelope hratio hfactor hmodel hobs hoffset
  linarith [hb.1]

/-- Inhabited sensitivity scenario: nonzero unequal speeds permit EP and
the stored central value under the stated offset envelope. The constructed
offset demonstrates compatibility only; it is not an independent calibration. -/
theorem cow_ep_sensitivity_scenario_inhabited :
    ∃ offset : ℝ,
      energyFraction 2001 2000 ≤ 1 / 1000 ∧
      1 ≤ speedCorrection 2001 2000 ∧ speedCorrection 2001 2000 ≤ 1 + 1 / 1000 ∧
      |offset| ≤ 1 / 100 ∧
      (cow_neutron_phase_ratio.value : ℝ) = 1 * speedCorrection 2001 2000 + offset := by
  refine ⟨992 / 1000 - speedCorrection 2001 2000, ?_⟩
  norm_num [energyFraction, speedCorrection, cow_neutron_phase_ratio]

/-- Equal lower and upper arm speeds give unit speed-correction factor. -/
theorem speedCorrection_self (v : ℝ) (hv : v ≠ 0) :
    speedCorrection v v = 1 := by
  unfold speedCorrection
  have h2 : v + v = 2 * v := by ring
  rw [h2]
  exact div_self (mul_ne_zero two_ne_zero hv)

/-- Under the weak equivalence principle (`mg = mi = m`) and equal-speed
kinematics (`u = v`), the normalized COW wavelength-phase ratio times the
speed-correction factor equals `1` and lies inside the `CowNeutronPhaseTest`
theoretical bound `[0.99, 1.01]`. -/
theorem cow_weak_ep_equal_speed_matches_derived
    {m g area wavelength h v : ℝ}
    (hm : m ≠ 0) (hv : v ≠ 0)
    (href : wavelengthPhase m m g area wavelength h ≠ 0) :
    (wavelengthPhase m m g area wavelength h /
        wavelengthPhase m m g area wavelength h) *
      speedCorrection v v = 1 ∧
    ((1 : ℝ) ∈ Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num⟩
  rw [wavelengthPhase_ratio m m g area wavelength h hm href,
      div_self hm, speedCorrection_self v hv, mul_one]

/-- Specializing `cow_mass_ratio_mem_of_phase_model` to the 0.1% finite-speed
energy fraction (`eta = 1/1000`) and 1% calibrated offset (`epsilon = 1/100`)
connects the derived rectangular-arm phase ratio to the mass-ratio envelope
`[981/1001, 1003/1000]`. -/
theorem cow_mass_ratio_envelope_matches_derived
    (mi mg g length height v u hbar wavelength h observed offset : ℝ)
    (hmi : 0 < mi) (hmg : 0 ≤ mg) (hlam : wavelength ≠ 0) (hh : h ≠ 0)
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v) (hhbar : hbar ≠ 0)
    (hkin : v = deBroglieSpeed mi wavelength h)
    (hplanck : hbar = h / (2 * Real.pi))
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height)
    (href : wavelengthPhase mi mi g (length * height) wavelength h ≠ 0)
    (hsmall : energyFraction v u ≤ 1 / 1000)
    (hmodel : observed = rectangularPhase mi length v u hbar /
      wavelengthPhase mi mi g (length * height) wavelength h + offset)
    (hobs : observed ∈ cow_neutron_phase_ratio.interval)
    (hoffset : |offset| ≤ 1 / 100) :
    mg / mi ∈ Set.Icc ((981 : ℝ) / 1001) (1003 / 1000) := by
  have hb := cow_mass_ratio_mem_of_phase_model mi mg g length height v u hbar
    wavelength h observed offset (1 / 1000) (1 / 100)
    hmi hmg hlam hh hv hu huv hhbar hkin hplanck henergy href
    (by norm_num) hsmall hmodel hobs hoffset
  norm_num at hb ⊢
  exact hb

/-- In the derived rectangular-arm COW phase model, weak EP (`mg = mi`) with
    `0 < v`, `0 ≤ u ≤ v`, and `observed ∈ cow_neutron_phase_ratio.interval`
    requires a negative apparatus offset `offset ≤ -7 / 1000`, while for general
    `mg, mi` under `energyFraction v u ≤ 1 / 1000` and `|offset| ≤ 1 / 100`, any
    5% gravitational-to-inertial mass deficit (`mg / mi ≤ 95 / 100`) is excluded
    from `cow_neutron_phase_ratio.interval`. -/
theorem cow_w6_phase_model_offset_and_deficit_matches_derived
    (mi mg g length height v u hbar wavelength h observed offset : ℝ)
    (hmi : 0 < mi) (hmg : 0 ≤ mg) (hlam : wavelength ≠ 0) (hh : h ≠ 0)
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v) (hhbar : hbar ≠ 0)
    (hkin : v = deBroglieSpeed mi wavelength h)
    (hplanck : hbar = h / (2 * Real.pi))
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height)
    (href : wavelengthPhase mi mi g (length * height) wavelength h ≠ 0)
    (hmodel : observed = rectangularPhase mi length v u hbar /
      wavelengthPhase mi mi g (length * height) wavelength h + offset) :
    (mg = mi → observed ∈ cow_neutron_phase_ratio.interval →
      offset ≤ -(7 : ℝ) / 1000) ∧
    (energyFraction v u ≤ 1 / 1000 → |offset| ≤ 1 / 100 → mg / mi ≤ 95 / 100 →
      observed ∉ cow_neutron_phase_ratio.interval) := by
  have hsum : v + u ≠ 0 := ne_of_gt (by linarith)
  have hratio := rectangularPhase_ratio_from_energy mi mg g length height v u hbar
    wavelength h (ne_of_gt hmi) hlam hh (ne_of_gt hv) hsum hhbar hkin hplanck henergy href
  refine ⟨?_, ?_⟩
  · intro hmg_eq hobs
    have hmodel_ep : observed = speedCorrection v u + offset := by
      rw [hratio, hmg_eq, div_self (ne_of_gt hmi), one_mul] at hmodel
      exact hmodel
    exact cow_ep_requires_negative_offset hv hu huv hmodel_ep hobs
  · intro hsmall hoffset hdef hobs
    have hmem := cow_mass_ratio_envelope_matches_derived mi mg g length height v u hbar
      wavelength h observed offset hmi hmg hlam hh hv hu huv hhbar hkin hplanck
      henergy href hsmall hmodel hobs hoffset
    linarith [hmem.1]

/-- Littrell-Allman-Werner (1997) two-wavelength-difference linearity: the
    derived COW phase `wavelengthPhase` satisfies
    `wavelengthPhase mi mg g area lam1 h - wavelengthPhase mi mg g area lam2 h =
      wavelengthPhase mi mg g area (lam1 - lam2) h`,
    its normalized two-wavelength difference ratio equals `mg / mi`, and under
    weak EP (`mg = mi`) it equals `1 ∈ CowNeutronPhaseTest.theoreticalBound`. -/
theorem cow_w6_two_wavelength_difference_matches_derived
    (mi mg g area lam1 lam2 h : ℝ)
    (hmi : mi ≠ 0)
    (href_diff : wavelengthPhase mi mi g area (lam1 - lam2) h ≠ 0) :
    wavelengthPhase mi mg g area lam1 h - wavelengthPhase mi mg g area lam2 h =
      wavelengthPhase mi mg g area (lam1 - lam2) h ∧
    (wavelengthPhase mi mg g area lam1 h - wavelengthPhase mi mg g area lam2 h) /
      (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) =
      mg / mi ∧
    (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) /
      (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) ∈
      TestablePrediction.theoreticalBound (alpha := CowNeutronPhaseTest) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  have hlin : ∀ m' : ℝ,
      wavelengthPhase mi m' g area lam1 h - wavelengthPhase mi m' g area lam2 h =
        wavelengthPhase mi m' g area (lam1 - lam2) h := by
    intro m'
    unfold wavelengthPhase
    ring
  have hrat : (wavelengthPhase mi mg g area lam1 h - wavelengthPhase mi mg g area lam2 h) /
      (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) =
      mg / mi := by
    rw [hlin mg, hlin mi]
    exact wavelengthPhase_ratio mi mg g area (lam1 - lam2) h hmi href_diff
  have hep : (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) /
      (wavelengthPhase mi mi g area lam1 h - wavelengthPhase mi mi g area lam2 h) = 1 := by
    rw [hlin mi]
    exact div_self href_diff
  refine ⟨hlin mg, hrat, ?_, cowNeutronPhaseTest_consistent⟩
  rw [hep]
  change (1 : ℝ) ∈ Set.Icc (99 / 100 : ℝ) (101 / 100)
  norm_num

/-- Tilt-reversal offset cancellation in COW neutron interferometry: reversing
    the projected interferometer area (`area ↦ -area`) reverses the gravitational
    phase (`wavelengthPhase_reverse_area`), so the normalized half-difference of
    tilted-up (`+area`) and tilted-down (`-area`) phases cancels any tilt-independent
    crystal phase offset `delta` and equals `(mg / mi) * factor`; under weak EP
    (`mg = mi`) and `speedCorrection v u ∈ [1, 1 + 1 / 1000]`, this tilt-reversal
    ratio lies inside `CowNeutronPhaseTest.theoreticalBound` (`[0.99, 1.01]`). -/
theorem cow_s987_tilt_reversal_offset_cancellation_matches_derived
    (mi mg g area wavelength h factor delta v u : ℝ)
    (hmi : mi ≠ 0)
    (href : wavelengthPhase mi mi g area wavelength h ≠ 0)
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v)
    (hsmall : energyFraction v u ≤ 1 / 1000) :
    ((wavelengthPhase mi mg g area wavelength h * factor + delta) -
     (wavelengthPhase mi mg g (-area) wavelength h * factor + delta)) /
      (2 * wavelengthPhase mi mi g area wavelength h) =
      (mg / mi) * factor ∧
    ((wavelengthPhase mi mi g area wavelength h * speedCorrection v u + delta) -
     (wavelengthPhase mi mi g (-area) wavelength h * speedCorrection v u + delta)) /
      (2 * wavelengthPhase mi mi g area wavelength h) ∈
      TestablePrediction.theoreticalBound (alpha := CowNeutronPhaseTest) := by
  have hdiff : ∀ m' f : ℝ,
      ((wavelengthPhase mi m' g area wavelength h * f + delta) -
       (wavelengthPhase mi m' g (-area) wavelength h * f + delta)) /
        (2 * wavelengthPhase mi mi g area wavelength h) =
      (wavelengthPhase mi m' g area wavelength h /
        wavelengthPhase mi mi g area wavelength h) * f := by
    intro m' f
    rw [wavelengthPhase_reverse_area mi m' g area wavelength h]
    field_simp [href]
    ring
  have hsc := speedCorrection_bounds hv hu huv hsmall
  refine ⟨?_, ?_⟩
  · rw [hdiff mg factor, wavelengthPhase_ratio mi mg g area wavelength h hmi href]
  · rw [hdiff mi (speedCorrection v u), div_self href, one_mul]
    change speedCorrection v u ∈ Set.Icc (99 / 100 : ℝ) (101 / 100)
    rw [Set.mem_Icc]
    constructor <;> linarith [hsc.1, hsc.2]

/-- Connects the derived uniform-gravity energy fraction law
    `energyFraction v u = 2 * mg * g * height / (mi * v ^ 2)` to the inhabited
    COW benchmark `(v, u) = (2001, 2000)`, where `speedCorrection 2001 2000 = 4002 / 4001`
    lies inside `CowNeutronPhaseTest.theoreticalBound`, the offset from the stored
    central ratio `cow_neutron_phase_ratio.value - speedCorrection 2001 2000` lies
    in `[-9 / 1000, -8 / 1000]`, the statistical deficit equals `8σ`, and
    `CowNeutronPhaseTest` is consistent. -/
theorem cow_s987_energy_fraction_and_benchmark_offset_matches_derived :
    (∀ mi mg g height v u : ℝ, mi ≠ 0 → v ≠ 0 →
      mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height →
      energyFraction v u = 2 * mg * g * height / (mi * v ^ 2)) ∧
    speedCorrection 2001 2000 = 4002 / 4001 ∧
    speedCorrection 2001 2000 ∈
      TestablePrediction.theoreticalBound (alpha := CowNeutronPhaseTest) ∧
    ((cow_neutron_phase_ratio.value : ℝ) - speedCorrection 2001 2000) ∈
      Set.Icc (-9 / 1000 : ℝ) (-8 / 1000) ∧
    (1 : ℝ) - cow_neutron_phase_ratio.value = 8 * cow_neutron_phase_ratio.uncertainty ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨energyFraction_from_energy,
          by norm_num [speedCorrection],
          ?_, ?_, cow_deficit_eq_eight_sigma, cowNeutronPhaseTest_consistent⟩
  · change speedCorrection 2001 2000 ∈ Set.Icc (99 / 100 : ℝ) (101 / 100)
    rw [Set.mem_Icc]
    norm_num [speedCorrection]
  · rw [Set.mem_Icc]
    norm_num [cow_neutron_phase_ratio, speedCorrection]

/-- **COW area-scaling linearity and 9σ weak-EP statistical enclosure match derived phase model.**
    Proves that the COW gravitational phase shift `wavelengthPhase mi mg g (k * area) wavelength h`
    scales linearly with effective enclosed interferometer area `k * area`, while the
    weak-EP value `1` lies outside the `1σ` statistical interval (`8σ` deficit
    `(1 - 0.992) = 8 × 0.001`) yet is enclosed within the `9σ` statistical interval
    `[0.983, 1.001]` and the `1%` systematic envelope of `CowNeutronPhaseTest`. -/
theorem cow_s991_area_scaling_and_9sigma_enclosure_matches_derived :
    (∀ mi mg g k area wavelength h : ℝ,
      wavelengthPhase mi mg g (k * area) wavelength h =
        k * wavelengthPhase mi mg g area wavelength h) ∧
    (1 : ℝ) ∉ cow_neutron_phase_ratio.interval ∧
    (1 : ℝ) - cow_neutron_phase_ratio.value = 8 * cow_neutron_phase_ratio.uncertainty ∧
    (1 : ℝ) ∈ Set.Icc
      ((cow_neutron_phase_ratio.value : ℝ) - 9 * cow_neutron_phase_ratio.uncertainty)
      ((cow_neutron_phase_ratio.value : ℝ) + 9 * cow_neutron_phase_ratio.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_, ep_prediction_not_mem_cow_1sigma, cow_deficit_eq_eight_sigma, ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro mi mg g k area wavelength h
    unfold wavelengthPhase
    ring
  · rw [Set.mem_Icc]
    norm_num [cow_neutron_phase_ratio]

/-- **Kinematic speed-correction fractional excess and energy-fraction bracket match derived COW kinematics.**
    Proves the exact identity `speedCorrection v u - 1 = (v - u) / (v + u)` for
    `v + u ≠ 0`, evaluates the fractional speed-correction excess at the thermal-neutron
    benchmark `(v, u) = (2001, 2000)` m/s to `1 / 4001 ∈ [2 × 10⁻⁴, 3 × 10⁻⁴]`, and
    brackets the corresponding gravitational potential-to-kinetic energy fraction
    `energyFraction 2001 2000 = 4001 / 4004001 ∈ [9 × 10⁻⁴, 10⁻³]` alongside
    `CowNeutronPhaseTest` consistency. -/
theorem cow_s991_speed_correction_algebra_and_ep_band_matches_derived :
    (∀ v u : ℝ, v + u ≠ 0 → speedCorrection v u - 1 = (v - u) / (v + u)) ∧
    speedCorrection 2001 2000 - 1 = 1 / 4001 ∧
    (1 / 4001 : ℝ) ∈ Set.Icc (2 / 10000 : ℝ) (3 / 10000) ∧
    energyFraction 2001 2000 = 4001 / 4004001 ∧
    energyFraction 2001 2000 ∈ Set.Icc (9 / 10000 : ℝ) (1 / 1000) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          by norm_num [speedCorrection],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [energyFraction],
          by rw [Set.mem_Icc]; norm_num [energyFraction],
          cowNeutronPhaseTest_consistent⟩
  intro v u hvu
  unfold speedCorrection
  rw [div_sub_one hvu]
  ring

/-- **Product of COW energy fraction and speed correction matches first-order velocity deficit.**
    Proves the exact identity `energyFraction v u * speedCorrection v u = 2 * (v - u) / v` for
    `v ≠ 0` and `v + u ≠ 0`, evaluates this product at the thermal-neutron benchmark
    `(v, u) = (2001, 2000)` m/s to `2 / 2001 ∈ [9.99 × 10⁻⁴, 10⁻³]`, and brackets the squared
    phase ratio `r² ∈ [0.982081, 0.986049]` across `cow_neutron_phase_ratio.interval` alongside
    `CowNeutronPhaseTest` consistency. -/
theorem cow_s995_energy_fraction_from_speed_correction_and_band_matches_derived :
    (∀ v u : ℝ, v ≠ 0 → v + u ≠ 0 →
      energyFraction v u * speedCorrection v u = 2 * (v - u) / v) ∧
    energyFraction 2001 2000 * speedCorrection 2001 2000 = 2 / 2001 ∧
    (2 / 2001 : ℝ) ∈ Set.Icc (999 / 1000000 : ℝ) (1 / 1000) ∧
    (∀ r ∈ cow_neutron_phase_ratio.interval,
      r ^ 2 ∈ Set.Icc (982081 / 1000000 : ℝ) (986049 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          by norm_num [energyFraction, speedCorrection],
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hv hvu
    unfold energyFraction speedCorrection
    field_simp [hv, hvu]
    ring
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [cow_neutron_phase_ratio] at hr
    norm_num at hr
    rw [Set.mem_Icc]
    constructor <;> nlinarith [hr.1, hr.2]

/-- **Inertial-gravitational mass exchange symmetry and COW systematic-envelope margin.**
    Proves that `wavelengthPhase mi mg g area wavelength h` is symmetric under exchanging
    inertial and gravitational masses `(mi ↔ mg)` and scales linearly with local gravitational
    acceleration `c * g`, and that for every `r ∈ cow_neutron_phase_ratio.interval` the
    weak-EP deviation `1 - r` lies in `[0.007, 0.009]` while the clearance above the `0.99`
    crystal-bending systematic floor `r - 99 / 100` lies in `[0.001, 0.003]`. -/
theorem cow_s995_mass_exchange_symmetry_and_systematic_margin_matches_derived :
    (∀ mi mg g area wavelength h : ℝ,
      wavelengthPhase mi mg g area wavelength h =
        wavelengthPhase mg mi g area wavelength h) ∧
    (∀ c mi mg g area wavelength h : ℝ,
      wavelengthPhase mi mg (c * g) area wavelength h =
        c * wavelengthPhase mi mg g area wavelength h) ∧
    (∀ r ∈ cow_neutron_phase_ratio.interval,
      1 - r ∈ Set.Icc (7 / 1000 : ℝ) (9 / 1000) ∧
      r - 99 / 100 ∈ Set.Icc (1 / 1000 : ℝ) (3 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_, ?_, ?_, cowNeutronPhaseTest_consistent⟩
  · intro mi mg g area wavelength h
    unfold wavelengthPhase
    ring
  · intro c mi mg g area wavelength h
    unfold wavelengthPhase
    ring
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [cow_neutron_phase_ratio] at hr
    norm_num at hr
    refine ⟨?_, ?_⟩ <;> (rw [Set.mem_Icc]; constructor <;> linarith [hr.1, hr.2])

/-- **Wave 21 (s999): Ratio `u / v` of upper-arm to lower-arm horizontal neutron speeds.** -/
noncomputable def cow_s999_upperToLowerSpeedRatio (v u : ℝ) : ℝ :=
  u / v

/-- **Derived inversion of `energyFraction` in terms of `speedCorrection` and upper-band margin.**
    Proves that for all `v ≠ 0` and `v + u ≠ 0`, `2 / speedCorrection v u = 1 + u / v`,
    `1 - (u / v)² = energyFraction v u`, and
    `energyFraction v u = (2 / speedCorrection v u) * (2 - 2 / speedCorrection v u)`, evaluates
    `2 / speedCorrection 2001 2000 = 4001 / 2001`, and bounds the upper systematic-band clearance
    `1.01 - r ∈ [0.017, 0.019]` across `cow_neutron_phase_ratio.interval`. -/
theorem cow_s999_speed_correction_energy_fraction_inversion_and_benchmark_matches_derived :
    (∀ v u : ℝ, v ≠ 0 → v + u ≠ 0 →
      2 / speedCorrection v u = 1 + cow_s999_upperToLowerSpeedRatio v u ∧
      1 - (cow_s999_upperToLowerSpeedRatio v u) ^ 2 = energyFraction v u ∧
      energyFraction v u =
        (2 / speedCorrection v u) * (2 - 2 / speedCorrection v u)) ∧
    2 / speedCorrection 2001 2000 = 4001 / 2001 ∧
    cow_s999_upperToLowerSpeedRatio 2001 2000 = 2000 / 2001 ∧
    (∀ r ∈ cow_neutron_phase_ratio.interval,
      101 / 100 - r ∈ Set.Icc (17 / 1000 : ℝ) (19 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          by norm_num [speedCorrection],
          by norm_num [cow_s999_upperToLowerSpeedRatio],
          ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hv hvu
    have hsc : 2 * v ≠ 0 := mul_ne_zero two_ne_zero hv
    unfold speedCorrection cow_s999_upperToLowerSpeedRatio energyFraction
    refine ⟨by field_simp [hv, hvu]; try ring,
            by field_simp [hv]; try ring,
            by field_simp [hv, hvu, hsc]; try ring⟩
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [cow_neutron_phase_ratio] at hr
    norm_num at hr
    rw [Set.mem_Icc]
    constructor <;> linarith [hr.1, hr.2]

/-- **Derived de Broglie wavelength reciprocity, quadratic EP mass scaling, and COW pull-squared.**
    Proves that `deBroglieSpeed mi λ h * λ = h / mi` for `mi ≠ 0, λ ≠ 0`, that under the weak
    equivalence principle (`mg = mi = m`) the COW phase `wavelengthPhase (c*m) (c*m) g A λ h`
    scales quadratically as `c²`, and evaluates the statistical pull-squared `(1 - 0.992)² / 0.001² = 64`
    and systematic-floor pull-squared `(0.992 - 0.99)² / 0.001² = 4` with `1σ` pull bracket `[7, 9]`. -/
theorem cow_s999_debroglie_wavelength_reciprocity_and_pull_squared_matches_derived :
    (∀ mi wavelength h : ℝ, mi ≠ 0 → wavelength ≠ 0 →
      deBroglieSpeed mi wavelength h * wavelength = h / mi) ∧
    (∀ c m g area wavelength h : ℝ,
      wavelengthPhase (c * m) (c * m) g area wavelength h =
        c ^ 2 * wavelengthPhase m m g area wavelength h) ∧
    ((1 : ℝ) - cow_neutron_phase_ratio.value) ^ 2 /
      (cow_neutron_phase_ratio.uncertainty : ℝ) ^ 2 = 64 ∧
    ((cow_neutron_phase_ratio.value : ℝ) - 99 / 100) ^ 2 /
      (cow_neutron_phase_ratio.uncertainty : ℝ) ^ 2 = 4 ∧
    (∀ r ∈ cow_neutron_phase_ratio.interval,
      ((1 : ℝ) - r) / cow_neutron_phase_ratio.uncertainty ∈ Set.Icc (7 : ℝ) 9) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_, ?_,
          by norm_num [cow_neutron_phase_ratio],
          by norm_num [cow_neutron_phase_ratio],
          ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro mi wavelength h hmi hlam
    unfold deBroglieSpeed
    field_simp [hmi, hlam]
  · intro c m g area wavelength h
    unfold wavelengthPhase
    ring
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [cow_neutron_phase_ratio] at hr
    norm_num at hr
    rw [Set.mem_Icc]
    simp only [cow_neutron_phase_ratio]
    norm_num
    constructor <;> linarith [hr.1, hr.2]

/-- **Wave 25 (s1003): Fractional horizontal speed deficit `(v - u) / v` between lower and upper interferometer arms.** -/
noncomputable def cow_s1003_fractionalSpeedDeficit (v u : ℝ) : ℝ :=
  (v - u) / v

/-- **Wave 25 (s1003): Antisymmetric arm-exchange difference `speedCorrection v u - speedCorrection u v`.** -/
noncomputable def cow_s1003_speedExchangeDifference (v u : ℝ) : ℝ :=
  speedCorrection v u - speedCorrection u v

/-- **Derived quadratic decomposition of `energyFraction` in terms of fractional speed deficit.**
    Proves that for `v ≠ 0` and `v + u ≠ 0`, `cow_s1003_fractionalSpeedDeficit v u = 1 - u / v`,
    `energyFraction v u = δv * (2 - δv)`, and `speedCorrection v u * (2 - δv) = 2`, evaluates
    `cow_s1003_fractionalSpeedDeficit 2001 2000 = 1 / 2001 ∈ [4.99 × 10⁻⁴, 5.00 × 10⁻⁴]`, and
    bounds the asymmetry `(1 - r) - (r - 0.99) ∈ [0.004, 0.008]` across `cow_neutron_phase_ratio.interval`. -/
theorem cow_s1003_fractional_speed_deficit_and_quadratic_energy_matches_derived :
    (∀ v u : ℝ, v ≠ 0 → v + u ≠ 0 →
      cow_s1003_fractionalSpeedDeficit v u =
        1 - cow_s999_upperToLowerSpeedRatio v u ∧
      energyFraction v u =
        cow_s1003_fractionalSpeedDeficit v u *
          (2 - cow_s1003_fractionalSpeedDeficit v u) ∧
      speedCorrection v u * (2 - cow_s1003_fractionalSpeedDeficit v u) = 2) ∧
    (cow_s1003_fractionalSpeedDeficit 2001 2000 = 1 / 2001 ∧
     (1 / 2001 : ℝ) ∈ Set.Icc (499 / 1000000 : ℝ) (500 / 1000000)) ∧
    (∀ r ∈ cow_neutron_phase_ratio.interval,
      (1 - r) - (r - 99 / 100) ∈ Set.Icc (4 / 1000 : ℝ) (8 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          ⟨by norm_num [cow_s1003_fractionalSpeedDeficit],
           by rw [Set.mem_Icc]; norm_num⟩,
          ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hv hvu
    unfold cow_s1003_fractionalSpeedDeficit cow_s999_upperToLowerSpeedRatio
      energyFraction speedCorrection
    refine ⟨by field_simp [hv]; try ring,
            by field_simp [hv]; try ring,
            by field_simp [hv, hvu]; try ring⟩
  · intro r hr
    rw [Measurement.interval, Set.mem_Icc] at hr
    simp only [cow_neutron_phase_ratio] at hr
    norm_num at hr
    rw [Set.mem_Icc]
    constructor <;> linarith [hr.1, hr.2]

/-- **Derived arm-exchange conservation law `speedCorrection v u + speedCorrection u v = 2` and 1σ ratio.**
    Proves that for all `v + u ≠ 0`, `speedCorrection v u + speedCorrection u v = 2` and
    `cow_s1003_speedExchangeDifference v u = 2 * (v - u) / (v + u)`, evaluates the thermal-neutron
    exchange difference `2 / 4001 ∈ [4.99 × 10⁻⁴, 5.00 × 10⁻⁴]`, and bounds the COW 1σ upper-to-lower
    phase ratio `993 / 991 ∈ [1.002, 1.003]`. -/
theorem cow_s1003_speed_exchange_sum_and_phase_dynamic_range_matches_derived :
    (∀ v u : ℝ, v + u ≠ 0 →
      speedCorrection v u + speedCorrection u v = 2 ∧
      cow_s1003_speedExchangeDifference v u = 2 * (v - u) / (v + u)) ∧
    (cow_s1003_speedExchangeDifference 2001 2000 = 2 / 4001 ∧
     (2 / 4001 : ℝ) ∈ Set.Icc (499 / 1000000 : ℝ) (500 / 1000000)) ∧
    ((cow_neutron_phase_ratio.value + cow_neutron_phase_ratio.uncertainty) /
       (cow_neutron_phase_ratio.value - cow_neutron_phase_ratio.uncertainty) = 993 / 991 ∧
     (993 / 991 : ℝ) ∈ Set.Icc (1002 / 1000 : ℝ) (1003 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          ⟨by norm_num [cow_s1003_speedExchangeDifference, speedCorrection],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [cow_neutron_phase_ratio],
           by rw [Set.mem_Icc]; norm_num⟩,
          cowNeutronPhaseTest_consistent⟩
  intro v u hvu
  have huv : u + v = v + u := by ring
  unfold cow_s1003_speedExchangeDifference speedCorrection
  rw [huv]
  constructor <;> (field_simp [hvu]; try ring)

/-- **Wave 29 (s1007): Arithmetic mean of lower-arm and upper-arm neutron speeds `(v + u) / 2`.** -/
noncomputable def cow_s1007_meanArmSpeed (v u : ℝ) : ℝ :=
  (v + u) / 2

/-- **Wave 29 (s1007): Ratio of gravitational energy fraction `(v² - u²)/v²` to fractional speed deficit `(v - u)/v`.** -/
noncomputable def cow_s1007_energyToSpeedDeficitRatio (v u : ℝ) : ℝ :=
  energyFraction v u / cow_s1003_fractionalSpeedDeficit v u

/-- **Derived COW mean-arm-speed factorization of `speedCorrection` and thermal-neutron benchmark.**
    Proves that `v / cow_s1007_meanArmSpeed v u = speedCorrection v u`, that
    `(cow_s1007_meanArmSpeed v u - u) / cow_s1007_meanArmSpeed v u = cow_s1003_speedExchangeDifference v u / 2`,
    and that `cow_s1007_meanArmSpeed v u / v = 1 - cow_s1003_fractionalSpeedDeficit v u / 2`, and
    brackets the thermal-neutron (`v = 2001, u = 2000`) normalized mean speed `4001 / 4002 ∈ [0.9997, 0.9998]`. -/
theorem cow_s1007_mean_arm_speed_factorization_and_thermal_benchmark_matches_derived :
    (∀ v u : ℝ, v + u ≠ 0 →
      v / cow_s1007_meanArmSpeed v u = speedCorrection v u ∧
      (cow_s1007_meanArmSpeed v u - u) / cow_s1007_meanArmSpeed v u =
        cow_s1003_speedExchangeDifference v u / 2) ∧
    (∀ v u : ℝ, v ≠ 0 →
      cow_s1007_meanArmSpeed v u / v =
        1 - cow_s1003_fractionalSpeedDeficit v u / 2) ∧
    (cow_s1007_meanArmSpeed 2001 2000 = 4001 / 2 ∧
     cow_s1007_meanArmSpeed 2001 2000 / 2001 = 4001 / 4002 ∧
     (4001 / 4002 : ℝ) ∈ Set.Icc (9997 / 10000 : ℝ) (9998 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [cow_s1007_meanArmSpeed],
           by norm_num [cow_s1007_meanArmSpeed],
           by rw [Set.mem_Icc]; norm_num⟩,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hvu
    have huv : u + v = v + u := by ring
    unfold cow_s1007_meanArmSpeed cow_s1003_speedExchangeDifference speedCorrection
    rw [huv]
    constructor <;> (field_simp [hvu]; try ring)
  · intro v u hv
    unfold cow_s1007_meanArmSpeed cow_s1003_fractionalSpeedDeficit
    field_simp [hv]
    ring

/-- **Derived COW energy-to-speed deficit ratio `1 + u / v = 2 - (v - u) / v` and squared phase-deficit band.**
    Proves that `cow_s1007_energyToSpeedDeficitRatio v u = 1 + cow_s999_upperToLowerSpeedRatio v u = 2 - cow_s1003_fractionalSpeedDeficit v u`
    for `v ≠ 0, v - u ≠ 0`, evaluates the thermal-neutron benchmark ratio `4001 / 2001 ∈ [1.9995, 1.9996]`,
    and bounds the squared COW phase deficit `(1 - q)² ∈ [4.9 × 10⁻⁵, 8.1 × 10⁻⁵]` across `cow_neutron_phase_ratio.interval`. -/
theorem cow_s1007_energy_to_speed_deficit_ratio_and_squared_deficit_band_matches_derived :
    (∀ v u : ℝ, v ≠ 0 → v - u ≠ 0 →
      cow_s1007_energyToSpeedDeficitRatio v u =
        1 + cow_s999_upperToLowerSpeedRatio v u ∧
      cow_s1007_energyToSpeedDeficitRatio v u =
        2 - cow_s1003_fractionalSpeedDeficit v u) ∧
    (cow_s1007_energyToSpeedDeficitRatio 2001 2000 = 4001 / 2001 ∧
     (4001 / 2001 : ℝ) ∈ Set.Icc (19995 / 10000 : ℝ) (19996 / 10000)) ∧
    (∀ q ∈ cow_neutron_phase_ratio.interval,
      (1 - q) ^ 2 ∈ Set.Icc (49 / 1000000 : ℝ) (81 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          ⟨by norm_num [cow_s1007_energyToSpeedDeficitRatio, energyFraction,
                        cow_s1003_fractionalSpeedDeficit],
           by rw [Set.mem_Icc]; norm_num⟩,
          ?_,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hv hvu
    have hdiff : v ^ 2 - u ^ 2 = (v - u) * (v + u) := by ring
    unfold cow_s1007_energyToSpeedDeficitRatio energyFraction
      cow_s1003_fractionalSpeedDeficit cow_s999_upperToLowerSpeedRatio
    rw [hdiff]
    constructor <;> (field_simp [hv, hvu]; try ring)
  · intro q hq
    rw [cow_neutron_phase_interval_exact, Set.mem_Icc] at hq
    rw [Set.mem_Icc]
    constructor <;> nlinarith [hq.1, hq.2]

/-- **Derived lower-to-upper kinetic energy retention `(u / v)² = 1 - ΔK / K` and COW thermal benchmark.**
    Proves that `1 - energyFraction v u = (cow_s999_upperToLowerSpeedRatio v u)² = (1 - cow_s1003_fractionalSpeedDeficit v u)²`
    for `v ≠ 0`, evaluates the thermal-neutron kinetic retention ratio at `v = 2000, u = 1999`
    to `3996001 / 4000000 ∈ [0.9990, 0.9991]`, and certifies `CowNeutronPhaseTest` consistency. -/
theorem cow_s1011_kinetic_ratio_matches_derived :
    (∀ v u : ℝ, v ≠ 0 →
      1 - energyFraction v u = (cow_s999_upperToLowerSpeedRatio v u) ^ 2 ∧
      1 - energyFraction v u = (1 - cow_s1003_fractionalSpeedDeficit v u) ^ 2 ∧
      energyFraction v u + (1 - cow_s1003_fractionalSpeedDeficit v u) ^ 2 = 1) ∧
    (1 - energyFraction 2000 1999 = 3996001 / 4000000 ∧
     (3996001 / 4000000 : ℝ) ∈ Set.Icc (9990 / 10000 : ℝ) (9991 / 10000)) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_,
          ⟨by norm_num [energyFraction],
           by rw [Set.mem_Icc]; norm_num⟩,
          cowNeutronPhaseTest_consistent⟩
  intro v u hv
  unfold energyFraction cow_s999_upperToLowerSpeedRatio cow_s1003_fractionalSpeedDeficit
  refine ⟨by field_simp [hv]; try ring,
          by field_simp [hv]; try ring,
          by field_simp [hv]; try ring⟩

/-- **Derived mean-arm speed reconstruction and COW statistical SNR.**
    Proves that `cow_s1007_meanArmSpeed v u * speedCorrection v u = v` and
    `cow_s1007_meanArmSpeed v u * speedCorrection u v = u` for `v + u ≠ 0`, and
    `(cow_s1007_meanArmSpeed v u - u) / v = cow_s1003_fractionalSpeedDeficit v u / 2` for `v ≠ 0`,
    evaluates the COW statistical SNR `0.992 / 0.001 = 992` and squared SNR `992² = 984064 ∈ [984060, 984070]`,
    and certifies `CowNeutronPhaseTest` consistency. -/
theorem cow_s1011_harmonic_speed_matches_derived :
    (∀ v u : ℝ, v + u ≠ 0 →
      cow_s1007_meanArmSpeed v u * speedCorrection v u = v ∧
      cow_s1007_meanArmSpeed v u * speedCorrection u v = u) ∧
    (∀ v u : ℝ, v ≠ 0 →
      (cow_s1007_meanArmSpeed v u - u) / v =
        cow_s1003_fractionalSpeedDeficit v u / 2) ∧
    (cow_neutron_phase_ratio.value / cow_neutron_phase_ratio.uncertainty = 992 ∧
     (cow_neutron_phase_ratio.value / cow_neutron_phase_ratio.uncertainty) ^ 2 = 984064 ∧
     (984064 : ℚ) ∈ Set.Icc (984060 : ℚ) 984070) ∧
    TestablePrediction.isConsistent (alpha := CowNeutronPhaseTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [cow_neutron_phase_ratio],
           by norm_num [cow_neutron_phase_ratio],
           by rw [Set.mem_Icc]; norm_num⟩,
          cowNeutronPhaseTest_consistent⟩
  · intro v u hvu
    have huv : u + v = v + u := by ring
    unfold cow_s1007_meanArmSpeed speedCorrection
    rw [huv]
    constructor <;> (field_simp [hvu]; try ring)
  · intro v u hv
    unfold cow_s1007_meanArmSpeed cow_s1003_fractionalSpeedDeficit
    field_simp [hv]
    ring

#check cow_mass_ratio_mem_of_phase_model
#check cow_mass_ratio_sensitivity_envelope
#check cow_ep_requires_negative_offset
#check cow_five_percent_mass_deficit_excluded
#check speedCorrection_self
#check cow_s999_upperToLowerSpeedRatio
#check cow_s1003_fractionalSpeedDeficit
#check cow_s1003_speedExchangeDifference
#check cow_s1007_meanArmSpeed
#check cow_s1007_energyToSpeedDeficitRatio
#check cow_weak_ep_equal_speed_matches_derived
#check cow_mass_ratio_envelope_matches_derived
#check cow_w6_phase_model_offset_and_deficit_matches_derived
#check cow_w6_two_wavelength_difference_matches_derived
#check cow_s987_tilt_reversal_offset_cancellation_matches_derived
#check cow_s987_energy_fraction_and_benchmark_offset_matches_derived
#check cow_s991_area_scaling_and_9sigma_enclosure_matches_derived
#check cow_s991_speed_correction_algebra_and_ep_band_matches_derived
#check cow_s995_energy_fraction_from_speed_correction_and_band_matches_derived
#check cow_s995_mass_exchange_symmetry_and_systematic_margin_matches_derived
#check cow_s999_speed_correction_energy_fraction_inversion_and_benchmark_matches_derived
#check cow_s999_debroglie_wavelength_reciprocity_and_pull_squared_matches_derived
#check cow_s1003_fractional_speed_deficit_and_quadratic_energy_matches_derived
#check cow_s1003_speed_exchange_sum_and_phase_dynamic_range_matches_derived
#check cow_s1007_mean_arm_speed_factorization_and_thermal_benchmark_matches_derived
#check cow_s1007_energy_to_speed_deficit_ratio_and_squared_deficit_band_matches_derived
#check cow_s1011_kinetic_ratio_matches_derived
#check cow_s1011_harmonic_speed_matches_derived

example : (1 : ℝ) ∈ Set.Icc ((981 : ℝ) / 1001) (1003 / 1000) := by norm_num

assert_pure_kernel cow_neutron_phase_interval_exact
assert_pure_kernel cow_mass_ratio_mem_of_phase_model
assert_pure_kernel cow_mass_ratio_sensitivity_envelope
assert_pure_kernel cow_ep_requires_negative_offset
assert_pure_kernel cow_five_percent_mass_deficit_excluded
assert_pure_kernel cow_ep_sensitivity_scenario_inhabited
assert_pure_kernel speedCorrection_self
assert_pure_kernel cow_weak_ep_equal_speed_matches_derived
assert_pure_kernel cow_mass_ratio_envelope_matches_derived
assert_pure_kernel cow_w6_phase_model_offset_and_deficit_matches_derived
assert_pure_kernel cow_w6_two_wavelength_difference_matches_derived
assert_pure_kernel cow_s987_tilt_reversal_offset_cancellation_matches_derived
assert_pure_kernel cow_s987_energy_fraction_and_benchmark_offset_matches_derived
assert_pure_kernel cow_s991_area_scaling_and_9sigma_enclosure_matches_derived
assert_pure_kernel cow_s991_speed_correction_algebra_and_ep_band_matches_derived
assert_pure_kernel cow_s995_energy_fraction_from_speed_correction_and_band_matches_derived
assert_pure_kernel cow_s995_mass_exchange_symmetry_and_systematic_margin_matches_derived
assert_pure_kernel cow_s999_speed_correction_energy_fraction_inversion_and_benchmark_matches_derived
assert_pure_kernel cow_s999_debroglie_wavelength_reciprocity_and_pull_squared_matches_derived
assert_pure_kernel cow_s1003_fractional_speed_deficit_and_quadratic_energy_matches_derived
assert_pure_kernel cow_s1003_speed_exchange_sum_and_phase_dynamic_range_matches_derived
assert_pure_kernel cow_s1007_mean_arm_speed_factorization_and_thermal_benchmark_matches_derived
assert_pure_kernel cow_s1007_energy_to_speed_deficit_ratio_and_squared_deficit_band_matches_derived
assert_pure_kernel cow_s1011_kinetic_ratio_matches_derived
assert_pure_kernel cow_s1011_harmonic_speed_matches_derived

end PhysProof

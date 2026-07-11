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

end PhysProof

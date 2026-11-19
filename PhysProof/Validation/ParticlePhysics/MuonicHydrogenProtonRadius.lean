/- @dashboard
id: muonic_hydrogen_proton_radius
label: Proton radius from the muonic-hydrogen Lamb shift
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: fundamental_constants_test, particle_zoo_test, lamb_shift_test
desc: Computes the leading finite-size coefficient of the muonic-hydrogen 2S level, (1/12)·α⁴·m_r³/(ħc)², from the repo's CODATA-2022 α, PDG muon mass, CODATA-2022 proton mass and the SI-exact h, c, e, and proves it lies in (5.19745, 5.19746) meV/fm². Solving the cited Antognini et al. 2013 theory 206.0336 − 5.2275·r² + 0.0332 meV against the measured 202.3706(23) meV gives r_p² = 36962/52275 fm², r_p ∈ (0.84087, 0.84088) fm, inside the CODATA-2022 1σ interval. The leading coefficient alone gives r_p ∈ (0.8433, 0.84331) fm, outside that interval and more than 6 propagated standard deviations from the full-theory value. The CODATA-2010 electronic value 0.8775(51) fm is 7.1–7.2 combined standard deviations away, and every input moved by up to 10σ in the worst direction still gives r_p below its 1σ lower edge 0.8724 fm.
relevance: The proton-radius node now has a kernel-checked route from a measured muonic Lamb shift to its value, with the dominant size coefficient computed rather than copied and the cited subleading corrections shown to matter at the measurement's precision.
diffRationale: Exact rational arithmetic, Mathlib's six-digit π bounds for the single π² in ħc = hc/(2π), and squared rational brackets for the square roots.
ref: Antognini et al., Science 339, 417 (2013); Antognini et al., Ann. Phys. 331, 127 (2013); Mohr, Taylor & Newell (CODATA 2010), Rev. Mod. Phys. 84, 1527 (2012)
-/
/- @experiment
- name: muonic_hydrogen_lamb_shift_2013
  display_name: "Muonic hydrogen 2S-2P Lamb shift (CREMA, Antognini et al. 2013)"
  lean_def: muonic_hydrogen_lamb_shift_2013
  value: 202.3706
  uncertainty: 0.0023
  unit: "meV"
  theory_bound: "[202.36605, 202.37731]"
  theory_bound_name: "Antognini 2013 theory evaluated over the CODATA-2022 1-sigma proton radius"
  pass: true
  reference: "Antognini et al., Science 339, 417 (2013)"
  doi: "10.1126/science.1230016"
  year: 2013
  lab: "PSI (CREMA collaboration)"
  note: "Not an independent test: the CODATA-2022 proton radius used for the band includes the muonic-hydrogen data. The theory coefficients 206.0336(15), 5.2275(10), 0.0332(20) meV are cited from Antognini et al., Ann. Phys. 331, 127 (2013), Eq. (26); only the leading part 5.19745 of 5.2275 is computed in-repo."
- name: proton_charge_radius_codata2010
  display_name: "Proton charge radius (CODATA 2010, electronic data)"
  lean_def: proton_charge_radius_codata2010
  value: 0.8775
  uncertainty: 0.0051
  unit: "fm"
  theory_bound: "[0.84, 0.842]"
  theory_bound_name: "Muonic-hydrogen radius band: every nonnegative root of the 2013 Lamb-shift theory with all four inputs in their 1-sigma boxes (MuonicHydrogen.muonic_radius_band_1sigma)"
  pass: false
  reference: "Mohr, Taylor & Newell (CODATA 2010), Rev. Mod. Phys. 84, 1527 (2012)"
  doi: "10.1103/RevModPhys.84.1527"
  year: 2012
  lab: "CODATA Task Group"
  note: "Historical record kept for the 2010 proton-radius puzzle. Built from hydrogen spectroscopy and electron-proton scattering; the muonic result was excluded from that adjustment. pass: false is backed by proton_radius_codata2010_outside_muonic_band; the band itself by MuonicHydrogen.muonic_radius_band_1sigma."
-/

/- PLAIN
A muon is an electron two hundred times heavier, so in muonic hydrogen it sits two
hundred times closer to the proton and spends far more of its time inside it. Inside,
the pull is weaker than a point charge's, so the 2S level rises by an amount set by
the proton's size: about 5.2 meV for every square femtometre of radius. This module
computes that 5.2 from the fine-structure constant, the muon and proton masses and
the exact SI values of h, c and e, then reads the proton's radius off the measured
level splitting. The answer, 0.84087 fm, matches today's accepted value and sits
seven standard deviations below the 2010 value from ordinary hydrogen. The computed
coefficient alone is not enough: the small corrections to it, which are quoted from
the 2013 theory paper, move the radius by 0.0024 fm, six times the error bar.
confidence: 80
breaks: The kernel checks arithmetic on cited inputs. The 206.0336 meV QED term, the 0.03 meV/fm² of corrections to the size coefficient and the 0.0332 meV two-photon term come from the 2013 theory paper. The step from a size-dependent potential to the 1/12 is textbook first-order perturbation theory and is not formalised here. Today's accepted radius already contains this measurement, so agreeing with it is a consistency check, not an independent test.
-/

import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.TestablePrediction
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Real.Sqrt

/-!
# Proton charge radius from the muonic-hydrogen Lamb shift

One-line answer: with the repo's CODATA-2022 `α`, PDG muon mass, CODATA-2022 proton mass
and the SI-exact `h, c, e`, the leading finite-size coefficient of the muonic-hydrogen
2S level `(1/12)·α⁴·m_r³/(ħc)²` lies in `(5.19745, 5.19746)` meV/fm²; solving the cited
2013 Lamb-shift theory against the 2013 measurement gives `r_p² = 36962/52275` fm² and
`r_p ∈ (0.84087, 0.84088)` fm, inside the CODATA-2022 1σ interval, while the leading
coefficient alone gives `(0.8433, 0.84331)` fm, outside it.

## The physics

A charge distribution of mean-square radius `⟨r²⟩` raises an S level of a hydrogen-like
atom, to first order and leading order in `r_p/a`, by `(2π/3)·α·ħc·|ψ(0)|²·⟨r²⟩`.
For the 2S state `|ψ(0)|² = 1/(8π a³)` with `a = ħc/(α m_r c²)`, so the shift is
`(1/12)·α⁴·(m_r c²)³·⟨r²⟩/(ħc)²`. The 2P level is unaffected at this order, so the
2S–2P Lamb shift decreases by this amount. Antognini et al. (Ann. Phys. 331, 127 (2013),
Eq. (26)) write the full prediction as

  `ΔE_L = 206.0336(15) − 5.2275(10)·r_p² + 0.0332(20) meV`  (`r_p` in fm),

and CREMA measured `ΔE_L = 202.3706(23) meV` (Science 339, 417 (2013)).
Their Table II lists the non-relativistic leading coefficient as 5.1973 (Borie) and
5.1975 (Karshenboim; Pachucki) meV/fm²; the remaining 0.0300 of the 5.2275 comes from the
all-order relativistic one-photon exchange (5.1994 in total), finite-size corrections to
electron vacuum polarisation (0.0275) and smaller radiative terms (their Eq. (24)).

## Main definitions

* `MuonicHydrogen.finiteSizeLeadingCoeff` — `(1/12)·α⁴·m_r³/(ħc)²·10⁹` in meV/fm², from
  `alpha_inverse_codata2022`, `muon_mass_mev`, `proton_mass_mev` and SI-exact `h, c, e`.
* `MuonicHydrogen.lambShiftTheory r` — the cited prediction `206.0336 + 0.0332 − 5.2275·r²`.
* `MuonicHydrogen.muonicRadiusSq` — `(206.0336 + 0.0332 − 202.3706)/5.2275 = 36962/52275`.
* `MuonicHydrogen.muonicRadius` — its square root.
* `MuonicHydrogen.leadingOrderRadius` — the radius when `5.2275` is replaced by the
  computed leading coefficient.
* `muonic_hydrogen_lamb_shift_2013`, `proton_charge_radius_codata2010` — two new
  `Measurement` records.

## Main results

* `MuonicHydrogen.finiteSizeLeadingCoeff_eq` — the coefficient equals `π²·K` with `K`
  an explicit rational; `finiteSizeLeadingCoeff_bounds` — it lies in `(5.19745, 5.19746)`.
* `MuonicHydrogen.lambShiftTheory_muonicRadius` — the extracted radius solves the
  theory equation exactly.
* `MuonicHydrogen.muonicRadius_bounds` — `0.84087 < r_p < 0.84088`;
  `muonicRadius_mem_codata2022` — inside the CODATA-2022 1σ interval.
* `MuonicHydrogen.leadingOrderRadius_bounds` — `0.8433 < r_lead < 0.84331`;
  `leadingOrderRadius_not_mem_codata2022` — outside the CODATA-2022 1σ interval.
* `MuonicHydrogen.muonicRadiusVar_bounds` — linear propagation of the four quoted
  uncertainties gives `σ(r_p) ∈ (0.000394, 0.000395)` fm, reproducing the quoted `(39)`.
* `MuonicHydrogen.leadingOrder_shift_exceeds_six_sigma` — the leading-order radius lies
  more than `6σ(r_p)` above the full-theory radius.
* `MuonicHydrogen.codata2010_tension_sigma` — `0.8775 − r_p` lies between 7.1 and 7.2
  combined standard deviations.
* `MuonicHydrogen.muonicRadiusSq_lt_codata2010_lower_robust` — for every value of the
  four inputs within ten of their quoted standard deviations, `r_p² < 0.8724²`.
* `MuonicHydrogen.robust_codata2022_inclusion_fails` — the analogous 1σ worst-case
  statement for inclusion in the CODATA-2022 interval is false (explicit witness).
* `muonicLambShiftCodata2022Test_consistent` — `TestablePrediction` instance: the
  measured Lamb shift lies in the band the theory predicts over the CODATA-2022 radius.
* `muonic_lamb_shift_refutes_codata2010_radius` — the measured Lamb shift lies outside
  the band the theory predicts over the CODATA-2010 radius.
* `muonic_lamb_shift_refutes_leading_order_theory` — the measured Lamb shift lies
  outside the band of the leading-order theory over the CODATA-2022 radius.

## Where it breaks

* Cited, not derived: the radius-independent 206.0336 meV (vacuum polarisation,
  self-energy, recoil), the 0.0300 meV/fm² of corrections to the size coefficient, and
  the 0.0332 meV two-photon exchange. The kernel computes only the leading 5.19745.
* The formula `(2π/3)·α·ħc·|ψ(0)|²·⟨r²⟩` and `|ψ_2S(0)|² = 1/(8π a³)` are textbook
  inputs to the definition of `finiteSizeLeadingCoeff`; this module does not derive them
  from a Hamiltonian.
* Circularity: CODATA 2022 includes the muonic-hydrogen data, so agreement with
  `proton_charge_radius` is a consistency check, not an independent confirmation.
  The non-circular statements are the extraction itself, the 6σ leading-order shift and
  the CODATA-2010 exclusion (CODATA 2010 did not use muonic data).
* The `σ(r_p)` here is first-order propagation with the four inputs combined in
  quadrature, a convention; no probability statement is proved. The robust theorems
  are worst-case boxes, not confidence levels.
* `proton_charge_radius` keeps its owner-pending s921 dimension tag (`dimensionless`);
  this module does not touch it. The new CODATA-2010 record is tagged
  `Dimension.length_`.

Provenance: session 1062, task `claude-muonic-hydrogen-proton-radius-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-! ## Measurement records -/

/-- CREMA muonic-hydrogen 2S–2P Lamb shift `ΔE_L = 202.3706(23) meV`, extracted from the two
    measured transitions `2S₁/₂^{F=1} → 2P₃/₂^{F=2}` and `2S₁/₂^{F=0} → 2P₃/₂^{F=1}`
    (Antognini et al., "Proton structure from the measurement of 2S-2P transition
    frequencies of muonic hydrogen", Science 339, 417 (2013)). The value 202.3706(23) meV is
    also quoted in Carlson, Prog. Part. Nucl. Phys. 82, 59 (2015), Eq. (18). -/
def muonic_hydrogen_lamb_shift_2013 : Measurement where
  experimentName := "Muonic hydrogen 2S-2P Lamb shift (CREMA, Antognini et al. 2013)"
  source := "Antognini et al., Science 339, 417 (2013)"
  doi := "10.1126/science.1230016"
  year := 2013
  value := 2023706 / 10000          -- 202.3706 meV
  uncertainty := 23 / 10000         -- +- 0.0023 meV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy     -- meV

/-- CODATA-2010 proton charge radius `r_p = 0.8775(51) fm` (Mohr, Taylor & Newell,
    Rev. Mod. Phys. 84, 1527 (2012)), from hydrogen spectroscopy and electron–proton
    scattering. The 2010 adjustment did not use the muonic-hydrogen result. Kept as a
    historical record: it is the value the muonic Lamb shift excludes (the 2010 "proton
    radius puzzle"). Tagged `Dimension.length_` (fm is a unit of length). -/
def proton_charge_radius_codata2010 : Measurement where
  experimentName := "Proton charge radius (CODATA 2010, electronic data)"
  source := "Mohr, Taylor & Newell (CODATA 2010), Rev. Mod. Phys. 84, 1527 (2012)"
  doi := "10.1103/RevModPhys.84.1527"
  year := 2012
  value := 8775 / 10000             -- 0.8775 fm
  uncertainty := 51 / 10000         -- +- 0.0051 fm
  uncertainty_nonneg := by norm_num
  dimension := Dimension.length_    -- fm

end PhysProof

namespace PhysProof.MuonicHydrogen

open PhysProof

/-! ## Input values (definitional unfoldings of the encoded records) -/

theorem alphaInv_value : alpha_inverse_codata2022.value = 137035999177 / 1000000000 := rfl
theorem muonMass_value : muon_mass_mev.value = 1056583755 / 10000000 := rfl
theorem protonMass_value : proton_mass_mev.value = 93827208943 / 100000000 := rfl
theorem lamb_value : muonic_hydrogen_lamb_shift_2013.value = 2023706 / 10000 := rfl
theorem lamb_unc : muonic_hydrogen_lamb_shift_2013.uncertainty = 23 / 10000 := rfl
theorem r2010_value : proton_charge_radius_codata2010.value = 8775 / 10000 := rfl
theorem r2010_unc : proton_charge_radius_codata2010.uncertainty = 51 / 10000 := rfl
theorem r2022_value : proton_charge_radius.value = 84075 / 100000 := rfl
theorem r2022_unc : proton_charge_radius.uncertainty = 64 / 100000 := rfl

/-! ## The leading finite-size coefficient -/

/-- Planck constant, exact since the 2019 SI redefinition: `h = 6.62607015×10⁻³⁴ J·s`. -/
def planckConstantSI : ℚ := 662607015 / 10 ^ 42

/-- Speed of light, exact by definition of the metre: `c = 299792458 m/s`. -/
def speedOfLightSI : ℚ := 299792458

/-- Elementary charge, exact since the 2019 SI redefinition: `e = 1.602176634×10⁻¹⁹ C`. -/
def elementaryChargeSI : ℚ := 1602176634 / 10 ^ 28

/-- `hc/e` in MeV·fm. `h c / e` is in V·m = eV·m, and `1 eV·m = 10⁻⁶ MeV · 10¹⁵ fm = 10⁹ MeV·fm`.
    Numerically `1239.8419843…` MeV·fm. -/
def hcMeVfm : ℚ := planckConstantSI * speedOfLightSI / elementaryChargeSI * 10 ^ 9

/-- `ħc = hc/(2π)` in MeV·fm (numerically `197.32698…`). Real-valued because of `π`. -/
noncomputable def hbarcMeVfm : ℝ := (hcMeVfm : ℝ) / (2 * Real.pi)

/-- Fine-structure constant from the CODATA-2022 record, `α = 1/137.035999177`. -/
def fineStructure : ℚ := 1 / alpha_inverse_codata2022.value

/-- Muon–proton reduced mass `m_μ m_p/(m_μ + m_p)` in MeV (numerically `94.96447…`), from the
    PDG-2024 muon mass and the CODATA-2022 proton mass encoded in `ParticleZooTest`. -/
def reducedMassMeV : ℚ :=
  muon_mass_mev.value * proton_mass_mev.value / (muon_mass_mev.value + proton_mass_mev.value)

/-- **Leading finite-size coefficient of the muonic-hydrogen 2S level**, in meV/fm²:
    `(1/12)·α⁴·(m_r c²)³/(ħc)²`, with the factor `10⁹` converting MeV to meV.
    This is the textbook leading-order (non-relativistic, one-photon-exchange) shift
    `(2π/3)·α·ħc·|ψ_2S(0)|²` per unit `⟨r²⟩`, with `|ψ_2S(0)|² = 1/(8π a³)` and
    `a = ħc/(α m_r c²)`; that formula is an input here, not derived. -/
noncomputable def finiteSizeLeadingCoeff : ℝ :=
  (1 / 12 : ℝ) * (fineStructure : ℝ) ^ 4 * (reducedMassMeV : ℝ) ^ 3 / hbarcMeVfm ^ 2 * 10 ^ 9

/-- The rational part `K = α⁴·m_r³·10⁹/(3·(hc/e)²)` of the coefficient, which is `π²·K`. -/
def leadingCoeffOverPiSq : ℚ :=
  fineStructure ^ 4 * reducedMassMeV ^ 3 * 10 ^ 9 / (3 * hcMeVfm ^ 2)

theorem hcMeVfm_pos : 0 < hcMeVfm := by
  unfold hcMeVfm planckConstantSI speedOfLightSI elementaryChargeSI; norm_num

/-- `hc/e = 662607015·299792458/(1602176634·10⁵)` MeV·fm exactly. -/
theorem hcMeVfm_eq : hcMeVfm = 662607015 * 299792458 / (1602176634 * 10 ^ 5) := by
  unfold hcMeVfm planckConstantSI speedOfLightSI elementaryChargeSI; norm_num

/-- `ħc ∈ (197.3269, 197.3271)` MeV·fm, from the exact `hc/e` and Mathlib's π bounds. -/
theorem hbarcMeVfm_bounds :
    (1973269 / 10000 : ℝ) < hbarcMeVfm ∧ hbarcMeVfm < 1973271 / 10000 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  have hpos : (0 : ℝ) < 2 * Real.pi := by positivity
  have hc : (hcMeVfm : ℝ) = 662607015 * 299792458 / (1602176634 * 10 ^ 5) := by
    rw [hcMeVfm_eq]; push_cast; ring
  unfold hbarcMeVfm
  rw [hc]
  constructor
  · rw [lt_div_iff₀ hpos]; nlinarith
  · rw [div_lt_iff₀ hpos]; nlinarith

/-- **The coefficient is `π²` times an explicit rational**: `(1/12)·α⁴·m_r³/(hc/(2π))² =
    π²·α⁴·m_r³/(3·(hc)²)`. -/
theorem finiteSizeLeadingCoeff_eq :
    finiteSizeLeadingCoeff = Real.pi ^ 2 * (leadingCoeffOverPiSq : ℝ) := by
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  have hc : (hcMeVfm : ℝ) ≠ 0 := by exact_mod_cast hcMeVfm_pos.ne'
  unfold finiteSizeLeadingCoeff hbarcMeVfm leadingCoeffOverPiSq
  push_cast
  field_simp
  ring

/-- `K ∈ (0.526612119, 0.526612120)`: exact rational arithmetic on the encoded inputs. -/
theorem leadingCoeffOverPiSq_bounds :
    (526612119 / 1000000000 : ℚ) < leadingCoeffOverPiSq ∧
      leadingCoeffOverPiSq < 526612120 / 1000000000 := by
  unfold leadingCoeffOverPiSq fineStructure reducedMassMeV hcMeVfm planckConstantSI
    speedOfLightSI elementaryChargeSI
  rw [alphaInv_value, muonMass_value, protonMass_value]
  constructor <;> norm_num

/-- **The leading finite-size coefficient is `5.19745…` meV/fm²**: it lies in
    `(5.19745, 5.19746)`. Antognini et al. 2013, Table II, list the non-relativistic
    leading term as 5.1973 (Borie) and 5.1975 (Karshenboim; Pachucki) meV/fm². -/
theorem finiteSizeLeadingCoeff_bounds :
    (519745 / 100000 : ℝ) < finiteSizeLeadingCoeff ∧
      finiteSizeLeadingCoeff < 519746 / 100000 := by
  rw [finiteSizeLeadingCoeff_eq]
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  obtain ⟨hKl, hKu⟩ := leadingCoeffOverPiSq_bounds
  have hKl' : ((526612119 / 1000000000 : ℚ) : ℝ) < (leadingCoeffOverPiSq : ℝ) :=
    Rat.cast_lt.mpr hKl
  have hKu' : (leadingCoeffOverPiSq : ℝ) < ((526612120 / 1000000000 : ℚ) : ℝ) :=
    Rat.cast_lt.mpr hKu
  push_cast at hKl' hKu'
  have hπ2l : (3141592 / 1000000 : ℝ) ^ 2 < Real.pi ^ 2 := by nlinarith
  have hπ2u : Real.pi ^ 2 < (3141593 / 1000000 : ℝ) ^ 2 := by nlinarith [Real.pi_pos]
  constructor
  · calc (519745 / 100000 : ℝ) < (3141592 / 1000000) ^ 2 * (526612119 / 1000000000) := by
          norm_num
      _ ≤ Real.pi ^ 2 * (leadingCoeffOverPiSq : ℝ) :=
          mul_le_mul hπ2l.le hKl'.le (by norm_num) (by positivity)
  · calc Real.pi ^ 2 * (leadingCoeffOverPiSq : ℝ)
        ≤ (3141593 / 1000000) ^ 2 * (526612120 / 1000000000) :=
          mul_le_mul hπ2u.le hKu'.le (by linarith) (by norm_num)
      _ < 519746 / 100000 := by norm_num

/-- The work item's target: the computed coefficient is within `10⁻⁴` of `5.1975` meV/fm². -/
theorem finiteSizeLeadingCoeff_near_5_1975 :
    |finiteSizeLeadingCoeff - 51975 / 10000| < 1 / 10000 := by
  obtain ⟨h1, h2⟩ := finiteSizeLeadingCoeff_bounds
  rw [abs_lt]; constructor <;> linarith

/-- The computed leading coefficient falls short of the cited full coefficient 5.2275 by
    more than 0.0300 meV/fm², thirty times that coefficient's quoted uncertainty 0.0010. -/
theorem finiteSizeLeadingCoeff_gap :
    (3 / 100 : ℝ) < 52275 / 10000 - finiteSizeLeadingCoeff ∧
      52275 / 10000 - finiteSizeLeadingCoeff < 301 / 10000 := by
  obtain ⟨h1, h2⟩ := finiteSizeLeadingCoeff_bounds
  constructor <;> linarith

/-! ## The cited Lamb-shift theory (Antognini et al., Ann. Phys. 331, 127 (2013), Eq. (26)) -/

/-- Radius-independent part of the muonic-hydrogen Lamb shift, `206.0336(15) meV`
    (vacuum polarisation, self-energy, recoil and other QED terms). Cited. -/
def lambShiftRadiusIndependent : ℚ := 2060336 / 10000
/-- Quoted uncertainty of `lambShiftRadiusIndependent`, `0.0015 meV`. -/
def lambShiftRadiusIndependentUnc : ℚ := 15 / 10000
/-- Full coefficient of `r_p²`, `5.2275(10) meV/fm²` (leading term plus relativistic and
    radiative finite-size corrections, their Eq. (24)–(25)). Cited. -/
def lambShiftRadiusCoeff : ℚ := 52275 / 10000
/-- Quoted uncertainty of `lambShiftRadiusCoeff`, `0.0010 meV/fm²`. -/
def lambShiftRadiusCoeffUnc : ℚ := 10 / 10000
/-- Two-photon-exchange (proton polarisability and third Zemach moment) term,
    `0.0332(20) meV`. Cited. -/
def lambShiftTPE : ℚ := 332 / 10000
/-- Quoted uncertainty of `lambShiftTPE`, `0.0020 meV`. -/
def lambShiftTPEUnc : ℚ := 20 / 10000

/-- The cited theory prediction `ΔE_L(r) = 206.0336 + 0.0332 − 5.2275·r²` meV, `r` in fm. -/
noncomputable def lambShiftTheory (r : ℝ) : ℝ :=
  (lambShiftRadiusIndependent : ℝ) + lambShiftTPE - lambShiftRadiusCoeff * r ^ 2

/-- The same prediction with the full coefficient replaced by the computed leading one. -/
noncomputable def leadingOrderTheory (r : ℝ) : ℝ :=
  (lambShiftRadiusIndependent : ℝ) + lambShiftTPE - finiteSizeLeadingCoeff * r ^ 2

/-- The Lamb-shift band a radius record predicts: `lambShiftTheory` is decreasing in
    `r ≥ 0`, so the 1σ radius interval `[v − u, v + u]` maps to
    `[ΔE_L(v + u), ΔE_L(v − u)]`. -/
noncomputable def lambShiftBandOf (m : Measurement) : Set ℝ :=
  Set.Icc (lambShiftTheory ((m.value : ℝ) + m.uncertainty))
    (lambShiftTheory ((m.value : ℝ) - m.uncertainty))

/-- The band of the leading-order theory over a radius record's 1σ interval. -/
noncomputable def leadingOrderBandOf (m : Measurement) : Set ℝ :=
  Set.Icc (leadingOrderTheory ((m.value : ℝ) + m.uncertainty))
    (leadingOrderTheory ((m.value : ℝ) - m.uncertainty))

/-! ## The extracted radius -/

/-- `r_p² = (206.0336 + 0.0332 − 202.3706)/5.2275` fm², solving the cited theory against the
    measured Lamb shift. -/
def muonicRadiusSq : ℚ :=
  (lambShiftRadiusIndependent + lambShiftTPE - muonic_hydrogen_lamb_shift_2013.value) /
    lambShiftRadiusCoeff

/-- The extracted proton charge radius in fm. -/
noncomputable def muonicRadius : ℝ := Real.sqrt (muonicRadiusSq : ℝ)

/-- `r_p² = 36962/52275 = 0.707068…` fm² exactly. -/
theorem muonicRadiusSq_eq : muonicRadiusSq = 36962 / 52275 := by
  unfold muonicRadiusSq lambShiftRadiusIndependent lambShiftTPE lambShiftRadiusCoeff
  rw [lamb_value]; norm_num

theorem muonicRadiusSq_pos : 0 < muonicRadiusSq := by
  rw [muonicRadiusSq_eq]; norm_num

/-- **The extracted radius solves the theory equation exactly**:
    `ΔE_L(r_p) = 202.3706 meV`. -/
theorem lambShiftTheory_muonicRadius :
    lambShiftTheory muonicRadius = (muonic_hydrogen_lamb_shift_2013.value : ℝ) := by
  have h0 : (0 : ℝ) ≤ (muonicRadiusSq : ℝ) := by exact_mod_cast muonicRadiusSq_pos.le
  unfold lambShiftTheory muonicRadius
  rw [Real.sq_sqrt h0]
  unfold muonicRadiusSq lambShiftRadiusIndependent lambShiftTPE lambShiftRadiusCoeff
  rw [lamb_value]; push_cast; ring

/-- **`r_p ∈ (0.84087, 0.84088)` fm** (Antognini et al. 2013 quote `0.84087(39)` fm). -/
theorem muonicRadius_bounds :
    (84087 / 100000 : ℝ) < muonicRadius ∧ muonicRadius < 84088 / 100000 := by
  have hsq : ((muonicRadiusSq : ℚ) : ℝ) = 36962 / 52275 := by
    rw [muonicRadiusSq_eq]; push_cast; ring
  unfold muonicRadius
  rw [hsq]
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; norm_num
  · rw [Real.sqrt_lt' (by norm_num)]; norm_num

/-- **The extracted radius lies in the CODATA-2022 1σ interval** `[0.84011, 0.84139]` fm.
    Not an independent confirmation: CODATA 2022 includes the muonic data. -/
theorem muonicRadius_mem_codata2022 : muonicRadius ∈ proton_charge_radius.interval := by
  obtain ⟨h1, h2⟩ := muonicRadius_bounds
  unfold Measurement.interval
  rw [r2022_value, r2022_unc]
  constructor
  · push_cast; linarith
  · push_cast; linarith

/-! ## The leading coefficient alone is not enough -/

/-- `r² = (206.0336 + 0.0332 − 202.3706)/c₀` with `c₀ = finiteSizeLeadingCoeff`. -/
noncomputable def leadingOrderRadiusSq : ℝ :=
  ((lambShiftRadiusIndependent + lambShiftTPE - muonic_hydrogen_lamb_shift_2013.value : ℚ) : ℝ) /
    finiteSizeLeadingCoeff

/-- The radius extracted with the leading coefficient alone. -/
noncomputable def leadingOrderRadius : ℝ := Real.sqrt leadingOrderRadiusSq

theorem leadingOrderNumerator_eq :
    ((lambShiftRadiusIndependent + lambShiftTPE - muonic_hydrogen_lamb_shift_2013.value : ℚ) : ℝ)
      = 36962 / 10000 := by
  unfold lambShiftRadiusIndependent lambShiftTPE
  rw [lamb_value]; push_cast; norm_num

/-- `r_lead² ∈ (0.8433², 0.84331²)`. -/
theorem leadingOrderRadiusSq_bounds :
    (8433 / 10000 : ℝ) ^ 2 < leadingOrderRadiusSq ∧
      leadingOrderRadiusSq < (84331 / 100000 : ℝ) ^ 2 := by
  obtain ⟨h1, h2⟩ := finiteSizeLeadingCoeff_bounds
  have hc : 0 < finiteSizeLeadingCoeff := by linarith
  unfold leadingOrderRadiusSq
  rw [leadingOrderNumerator_eq]
  constructor
  · rw [lt_div_iff₀ hc]; nlinarith
  · rw [div_lt_iff₀ hc]; nlinarith

/-- **The leading coefficient alone gives `r_p ∈ (0.8433, 0.84331)` fm.** -/
theorem leadingOrderRadius_bounds :
    (8433 / 10000 : ℝ) < leadingOrderRadius ∧ leadingOrderRadius < 84331 / 100000 := by
  obtain ⟨h1, h2⟩ := leadingOrderRadiusSq_bounds
  unfold leadingOrderRadius
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; exact h1
  · rw [Real.sqrt_lt' (by norm_num)]; exact h2

/-- **The leading-order radius lies outside the CODATA-2022 1σ interval** (above its upper
    edge 0.84139 fm). -/
theorem leadingOrderRadius_not_mem_codata2022 :
    leadingOrderRadius ∉ proton_charge_radius.interval := by
  obtain ⟨h1, _⟩ := leadingOrderRadius_bounds
  unfold Measurement.interval
  rw [r2022_value, r2022_unc]
  intro h
  have := h.2
  push_cast at this
  linarith

/-! ## Uncertainty propagation -/

/-- Variance of `r²` by first-order propagation, the four quoted uncertainties combined in
    quadrature: `σ²(r²) = (δA² + δC² + δE² + (r²·δB)²)/B²`. -/
def muonicRadiusSqVar : ℚ :=
  (lambShiftRadiusIndependentUnc ^ 2 + lambShiftTPEUnc ^ 2 +
      muonic_hydrogen_lamb_shift_2013.uncertainty ^ 2 +
      (muonicRadiusSq * lambShiftRadiusCoeffUnc) ^ 2) / lambShiftRadiusCoeff ^ 2

/-- Variance of `r = √(r²)` at first order: `σ²(r) = σ²(r²)/(4 r²)`. Rational because `r²`
    is. -/
def muonicRadiusVar : ℚ := muonicRadiusSqVar / (4 * muonicRadiusSq)

/-- **`σ(r_p) ∈ (0.000394, 0.000395)` fm**, reproducing the quoted `0.84087(39)` fm
    (Antognini et al. 2013: `(26)_exp` and `(29)_th` in quadrature). -/
theorem muonicRadiusVar_bounds :
    (394 / 1000000 : ℚ) ^ 2 < muonicRadiusVar ∧ muonicRadiusVar < (395 / 1000000 : ℚ) ^ 2 := by
  unfold muonicRadiusVar muonicRadiusSqVar lambShiftRadiusIndependentUnc lambShiftTPEUnc
    lambShiftRadiusCoeffUnc lambShiftRadiusCoeff
  rw [lamb_unc, muonicRadiusSq_eq]
  constructor <;> norm_num

/-- **The subleading corrections matter**: the leading-order radius lies above the
    full-theory radius by more than six propagated standard deviations,
    `(r_lead − r_p)² > 36·σ²(r_p)` with `r_lead > r_p`. This statement does not use
    CODATA 2022. -/
theorem leadingOrder_shift_exceeds_six_sigma :
    muonicRadius < leadingOrderRadius ∧
      36 * (muonicRadiusVar : ℝ) < (leadingOrderRadius - muonicRadius) ^ 2 := by
  obtain ⟨h1, h2⟩ := muonicRadius_bounds
  obtain ⟨h3, h4⟩ := leadingOrderRadius_bounds
  obtain ⟨_, hv⟩ := muonicRadiusVar_bounds
  have hv' : (muonicRadiusVar : ℝ) < ((395 / 1000000 : ℚ) : ℝ) ^ 2 := by exact_mod_cast hv
  push_cast at hv'
  refine ⟨by linarith, ?_⟩
  have hd : (242 / 100000 : ℝ) < leadingOrderRadius - muonicRadius := by linarith
  nlinarith

/-! ## The CODATA-2010 electronic value is excluded -/

/-- **The 2010 proton-radius puzzle, 7.1 to 7.2 standard deviations**: with
    `d = 0.8775 − r_p` and `σ² = 0.0051² + σ²(r_p)`, `0 < d` and `7.1²·σ² < d² < 7.2²·σ²`.
    Antognini et al. 2013 describe the discrepancy as 7σ. -/
theorem codata2010_tension_sigma :
    muonicRadius < (proton_charge_radius_codata2010.value : ℝ) ∧
      (71 / 10 : ℝ) ^ 2 * ((proton_charge_radius_codata2010.uncertainty : ℝ) ^ 2 +
          (muonicRadiusVar : ℝ)) <
        ((proton_charge_radius_codata2010.value : ℝ) - muonicRadius) ^ 2 ∧
      ((proton_charge_radius_codata2010.value : ℝ) - muonicRadius) ^ 2 <
        (72 / 10 : ℝ) ^ 2 * ((proton_charge_radius_codata2010.uncertainty : ℝ) ^ 2 +
          (muonicRadiusVar : ℝ)) := by
  obtain ⟨h1, h2⟩ := muonicRadius_bounds
  obtain ⟨hvl, hvu⟩ := muonicRadiusVar_bounds
  have hvl' : ((394 / 1000000 : ℚ) : ℝ) ^ 2 < (muonicRadiusVar : ℝ) := by exact_mod_cast hvl
  have hvu' : (muonicRadiusVar : ℝ) < ((395 / 1000000 : ℚ) : ℝ) ^ 2 := by exact_mod_cast hvu
  rw [r2010_value, r2010_unc]
  push_cast at hvl' hvu' ⊢
  refine ⟨by linarith, ?_, ?_⟩
  · have hd : (3662 / 100000 : ℝ) < 8775 / 10000 - muonicRadius := by linarith
    nlinarith
  · have hd : 8775 / 10000 - muonicRadius < (3663 / 100000 : ℝ) := by linarith
    have hd0 : (0 : ℝ) < 8775 / 10000 - muonicRadius := by linarith
    nlinarith

/-- **Robust exclusion of the CODATA-2010 radius.** For every value of the four inputs
    within ten of their quoted standard deviations, moved independently and in the worst
    direction, `r² = (A + C − E)/B` stays below `(0.8775 − 0.0051)² = 0.8724²`, the square
    of the CODATA-2010 1σ lower edge. A worst-case box, not a confidence level. -/
theorem muonicRadiusSq_lt_codata2010_lower_robust (A B C E : ℝ)
    (hA : |A - lambShiftRadiusIndependent| ≤ 10 * lambShiftRadiusIndependentUnc)
    (hB : |B - lambShiftRadiusCoeff| ≤ 10 * lambShiftRadiusCoeffUnc)
    (hC : |C - lambShiftTPE| ≤ 10 * lambShiftTPEUnc)
    (hE : |E - muonic_hydrogen_lamb_shift_2013.value| ≤
      10 * muonic_hydrogen_lamb_shift_2013.uncertainty) :
    (A + C - E) / B <
      ((proton_charge_radius_codata2010.value : ℝ) -
        proton_charge_radius_codata2010.uncertainty) ^ 2 := by
  rw [lamb_value, lamb_unc] at hE
  rw [r2010_value, r2010_unc]
  unfold lambShiftRadiusIndependent lambShiftRadiusIndependentUnc at hA
  unfold lambShiftRadiusCoeff lambShiftRadiusCoeffUnc at hB
  unfold lambShiftTPE lambShiftTPEUnc at hC
  push_cast at hA hB hC hE ⊢
  rw [abs_le] at hA hB hC hE
  obtain ⟨hA1, hA2⟩ := hA
  obtain ⟨hB1, hB2⟩ := hB
  obtain ⟨hC1, hC2⟩ := hC
  obtain ⟨hE1, hE2⟩ := hE
  have hBpos : 0 < B := by linarith
  rw [div_lt_iff₀ hBpos]
  nlinarith

/-- The robust theorem is not vacuous: the central inputs satisfy its hypotheses. -/
example : ((lambShiftRadiusIndependent : ℝ) + lambShiftTPE -
    muonic_hydrogen_lamb_shift_2013.value) / lambShiftRadiusCoeff <
      ((proton_charge_radius_codata2010.value : ℝ) -
        proton_charge_radius_codata2010.uncertainty) ^ 2 :=
  muonicRadiusSq_lt_codata2010_lower_robust _ _ _ _
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusIndependentUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusCoeffUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftTPEUnc; norm_num)
    (by rw [sub_self, abs_zero, lamb_unc]; norm_num)

/-- **Negative control: inclusion in the CODATA-2022 interval is not robust at 1σ.** The
    worst-case corner `A + δA, C + δC, E − δE, B − δB` gives `r² = 3.7020/5.2265 = 0.70831`,
    above `0.84139² = 0.70794`. So `muonicRadius_mem_codata2022` is a statement about the
    central value only. -/
theorem robust_codata2022_inclusion_fails :
    ¬ ∀ A B C E : ℝ,
      |A - lambShiftRadiusIndependent| ≤ lambShiftRadiusIndependentUnc →
      |B - lambShiftRadiusCoeff| ≤ lambShiftRadiusCoeffUnc →
      |C - lambShiftTPE| ≤ lambShiftTPEUnc →
      |E - muonic_hydrogen_lamb_shift_2013.value| ≤ muonic_hydrogen_lamb_shift_2013.uncertainty →
      (A + C - E) / B ≤ ((proton_charge_radius.value : ℝ) + proton_charge_radius.uncertainty) ^ 2 := by
  intro h
  have := h (2060351 / 10000) (52265 / 10000) (352 / 10000) (2023683 / 10000)
    (by unfold lambShiftRadiusIndependent lambShiftRadiusIndependentUnc; norm_num [abs_le])
    (by unfold lambShiftRadiusCoeff lambShiftRadiusCoeffUnc; norm_num [abs_le])
    (by unfold lambShiftTPE lambShiftTPEUnc; norm_num [abs_le])
    (by rw [lamb_value, lamb_unc]; norm_num [abs_le])
  rw [r2022_value, r2022_unc] at this
  norm_num at this

/-- **The muonic radius band.** Every nonnegative `r` that solves the theory equation
    `A + C − B·r² = E`, with each of the four inputs anywhere in its quoted 1σ interval
    (a worst-case box), lies in `[0.840, 0.842]` fm. This is the band the YAML node of
    `proton_charge_radius_codata2010` tests against. -/
theorem muonic_radius_band_1sigma (A B C E r : ℝ) (hr : 0 ≤ r)
    (hA : |A - lambShiftRadiusIndependent| ≤ lambShiftRadiusIndependentUnc)
    (hB : |B - lambShiftRadiusCoeff| ≤ lambShiftRadiusCoeffUnc)
    (hC : |C - lambShiftTPE| ≤ lambShiftTPEUnc)
    (hE : |E - muonic_hydrogen_lamb_shift_2013.value| ≤
      muonic_hydrogen_lamb_shift_2013.uncertainty)
    (hsolve : A + C - B * r ^ 2 = E) :
    r ∈ Set.Icc (84 / 100 : ℝ) (842 / 1000) := by
  rw [lamb_value, lamb_unc] at hE
  unfold lambShiftRadiusIndependent lambShiftRadiusIndependentUnc at hA
  unfold lambShiftRadiusCoeff lambShiftRadiusCoeffUnc at hB
  unfold lambShiftTPE lambShiftTPEUnc at hC
  push_cast at hA hB hC hE
  rw [abs_le] at hA hB hC hE
  obtain ⟨hA1, hA2⟩ := hA
  obtain ⟨hB1, hB2⟩ := hB
  obtain ⟨hC1, hC2⟩ := hC
  obtain ⟨hE1, hE2⟩ := hE
  have hr2 : 0 ≤ r ^ 2 := sq_nonneg r
  have hBr : B * r ^ 2 = A + C - E := by linarith
  constructor
  · by_contra h
    rw [not_le] at h
    have hsq : r ^ 2 < (84 / 100 : ℝ) ^ 2 := by nlinarith
    have : B * r ^ 2 ≤ (52285 / 10000) * r ^ 2 :=
      mul_le_mul_of_nonneg_right (by linarith) hr2
    nlinarith
  · by_contra h
    rw [not_le] at h
    have hsq : (842 / 1000 : ℝ) ^ 2 < r ^ 2 := by nlinarith
    have : (52265 / 10000) * r ^ 2 ≤ B * r ^ 2 :=
      mul_le_mul_of_nonneg_right (by linarith) hr2
    nlinarith

/-- The band theorem is not vacuous: the central inputs and `r = muonicRadius` satisfy its
    hypotheses, so `muonicRadius ∈ [0.840, 0.842]`. -/
theorem muonicRadius_mem_band : muonicRadius ∈ Set.Icc (84 / 100 : ℝ) (842 / 1000) := by
  refine muonic_radius_band_1sigma lambShiftRadiusIndependent lambShiftRadiusCoeff lambShiftTPE
    muonic_hydrogen_lamb_shift_2013.value muonicRadius (Real.sqrt_nonneg _)
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusIndependentUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusCoeffUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftTPEUnc; norm_num)
    (by rw [sub_self, abs_zero, lamb_unc]; norm_num) ?_
  have h := lambShiftTheory_muonicRadius
  unfold lambShiftTheory at h
  exact h

/-- The CODATA-2022 1σ interval `[0.84011, 0.84139]` lies inside the muonic band. Circular
    in part: CODATA 2022 includes the muonic data. -/
theorem codata2022_inside_muonic_band :
    proton_charge_radius.consistentWith (Set.Icc (84 / 100 : ℝ) (842 / 1000)) := by
  apply Measurement.consistentWith_Icc
  · rw [r2022_value, r2022_unc]; norm_num
  · rw [r2022_value, r2022_unc]; norm_num

/-- **The CODATA-2010 radius predicts a Lamb shift 0.328 to 0.330 meV below the measured one**
    (`ΔE_L(0.8775) = 202.0416` meV against 202.3706 meV; Carlson 2015 quotes "≈ 320 µeV"). -/
theorem codata2010_lamb_shift_gap :
    (328 / 1000 : ℝ) < (muonic_hydrogen_lamb_shift_2013.value : ℝ) -
        lambShiftTheory (proton_charge_radius_codata2010.value : ℝ) ∧
      (muonic_hydrogen_lamb_shift_2013.value : ℝ) -
          lambShiftTheory (proton_charge_radius_codata2010.value : ℝ) < 330 / 1000 := by
  unfold lambShiftTheory lambShiftRadiusIndependent lambShiftTPE lambShiftRadiusCoeff
  rw [lamb_value, r2010_value]
  constructor <;> norm_num

end PhysProof.MuonicHydrogen

namespace PhysProof

/-! ## Registry entries -/

/-- Phantom type for the muonic Lamb shift against the theory band over the CODATA-2022
    radius. -/
inductive MuonicLambShiftCodata2022Test : Type

/-- The measured muonic Lamb shift against the band `[ΔE_L(0.84139), ΔE_L(0.84011)] =
    [202.36606, 202.37731]` meV that the cited theory predicts over the CODATA-2022 1σ
    radius interval. Not an independent test: CODATA 2022 includes the muonic data. -/
noncomputable instance : TestablePrediction MuonicLambShiftCodata2022Test where
  theoreticalBound := MuonicHydrogen.lambShiftBandOf proton_charge_radius
  measurement := muonic_hydrogen_lamb_shift_2013

/-- **The measured muonic Lamb shift lies in the band predicted from the CODATA-2022 radius**:
    `[202.3683, 202.3729] ⊆ [202.36606, 202.37731]` meV. -/
theorem muonicLambShiftCodata2022Test_consistent :
    TestablePrediction.isConsistent (alpha := MuonicLambShiftCodata2022Test) := by
  show muonic_hydrogen_lamb_shift_2013.consistentWith
    (MuonicHydrogen.lambShiftBandOf proton_charge_radius)
  unfold MuonicHydrogen.lambShiftBandOf
  apply Measurement.consistentWith_Icc
  · unfold MuonicHydrogen.lambShiftTheory MuonicHydrogen.lambShiftRadiusIndependent
      MuonicHydrogen.lambShiftTPE MuonicHydrogen.lambShiftRadiusCoeff
    rw [MuonicHydrogen.r2022_value, MuonicHydrogen.r2022_unc, MuonicHydrogen.lamb_value,
      MuonicHydrogen.lamb_unc]
    norm_num
  · unfold MuonicHydrogen.lambShiftTheory MuonicHydrogen.lambShiftRadiusIndependent
      MuonicHydrogen.lambShiftTPE MuonicHydrogen.lambShiftRadiusCoeff
    rw [MuonicHydrogen.r2022_value, MuonicHydrogen.r2022_unc, MuonicHydrogen.lamb_value,
      MuonicHydrogen.lamb_unc]
    norm_num

/-- **The muonic Lamb shift refutes the CODATA-2010 radius.** The cited theory evaluated over
    the CODATA-2010 1σ interval `[0.8724, 0.8826]` fm predicts `[201.99468, 202.08825]` meV;
    the measured `[202.3683, 202.3729]` meV lies wholly above it. CODATA 2010 did not use the
    muonic data, so this comparison is not circular. -/
theorem muonic_lamb_shift_refutes_codata2010_radius :
    ¬ (muonic_hydrogen_lamb_shift_2013.consistentWith
      (MuonicHydrogen.lambShiftBandOf proton_charge_radius_codata2010)) := by
  unfold MuonicHydrogen.lambShiftBandOf
  rw [Measurement.consistentWith_Icc_iff]
  unfold MuonicHydrogen.lambShiftTheory MuonicHydrogen.lambShiftRadiusIndependent
    MuonicHydrogen.lambShiftTPE MuonicHydrogen.lambShiftRadiusCoeff
  rw [MuonicHydrogen.r2010_value, MuonicHydrogen.r2010_unc, MuonicHydrogen.lamb_value,
    MuonicHydrogen.lamb_unc]
  norm_num

/-- **Kernel backing for the CODATA-2010 node's `pass: false`.** Its 1σ interval
    `[0.8724, 0.8826]` fm is not inside the muonic radius band `[0.840, 0.842]` fm
    (`MuonicHydrogen.muonic_radius_band_1sigma`); it lies wholly above it. -/
theorem proton_radius_codata2010_outside_muonic_band :
    ¬ (proton_charge_radius_codata2010.consistentWith (Set.Icc (84 / 100 : ℝ) (842 / 1000))) := by
  rw [Measurement.consistentWith_Icc_iff, MuonicHydrogen.r2010_value, MuonicHydrogen.r2010_unc]
  norm_num

/-- **The leading-order theory fails at the measurement's precision.** With `5.2275`
    replaced by the computed `5.19745…`, the band over the CODATA-2022 1σ radius is
    `[202.3873, 202.3986]` meV, wholly above the measured `[202.3683, 202.3729]` meV. Partly
    circular (CODATA 2022 contains the muonic data, analysed with the full theory); the
    non-circular form is `MuonicHydrogen.leadingOrder_shift_exceeds_six_sigma`. -/
theorem muonic_lamb_shift_refutes_leading_order_theory :
    ¬ (muonic_hydrogen_lamb_shift_2013.consistentWith
      (MuonicHydrogen.leadingOrderBandOf proton_charge_radius)) := by
  unfold MuonicHydrogen.leadingOrderBandOf
  rw [Measurement.consistentWith_Icc_iff]
  obtain ⟨_, hc⟩ := MuonicHydrogen.finiteSizeLeadingCoeff_bounds
  unfold MuonicHydrogen.leadingOrderTheory MuonicHydrogen.lambShiftRadiusIndependent
    MuonicHydrogen.lambShiftTPE
  rw [MuonicHydrogen.r2022_value, MuonicHydrogen.r2022_unc, MuonicHydrogen.lamb_value,
    MuonicHydrogen.lamb_unc]
  push_cast
  intro h
  have := h.1
  nlinarith

end PhysProof

namespace PhysProof.MuonicHydrogen

/-- The theory band over the CODATA-2022 radius, `[202.3660586…, 202.3773098…]` meV, lies
    inside the outward-rounded YAML band `[202.36605, 202.37731]`. -/
theorem lambShiftBandOf_codata2022_subset :
    lambShiftBandOf proton_charge_radius ⊆
      Set.Icc (20236605 / 100000 : ℝ) (20237731 / 100000) := by
  unfold lambShiftBandOf lambShiftTheory lambShiftRadiusIndependent lambShiftTPE
    lambShiftRadiusCoeff
  rw [r2022_value, r2022_unc]
  apply Set.Icc_subset_Icc <;> norm_num

/-- Kernel backing for the Lamb-shift node's YAML band `[202.36605, 202.37731]` and its
    `pass: true` (the same comparison as `muonicLambShiftCodata2022Test_consistent`, with the
    band rounded outward to the YAML digits). -/
theorem muonic_lamb_shift_in_yaml_band :
    muonic_hydrogen_lamb_shift_2013.consistentWith
      (Set.Icc (20236605 / 100000 : ℝ) (20237731 / 100000)) :=
  Measurement.consistentWith_mono muonicLambShiftCodata2022Test_consistent
    lambShiftBandOf_codata2022_subset

end PhysProof.MuonicHydrogen

/-! ## Checks -/

section Checks

open PhysProof PhysProof.MuonicHydrogen

#check @finiteSizeLeadingCoeff_eq
#check @finiteSizeLeadingCoeff_bounds
#check @finiteSizeLeadingCoeff_near_5_1975
#check @finiteSizeLeadingCoeff_gap
#check @lambShiftTheory_muonicRadius
#check @muonicRadius_bounds
#check @muonicRadius_mem_codata2022
#check @leadingOrderRadius_bounds
#check @leadingOrderRadius_not_mem_codata2022
#check @muonicRadiusVar_bounds
#check @leadingOrder_shift_exceeds_six_sigma
#check @codata2010_tension_sigma
#check @muonicRadiusSq_lt_codata2010_lower_robust
#check @robust_codata2022_inclusion_fails
#check @codata2010_lamb_shift_gap
#check @muonicLambShiftCodata2022Test_consistent
#check @muonic_lamb_shift_refutes_codata2010_radius
#check @muonic_lamb_shift_refutes_leading_order_theory
#check @proton_radius_codata2010_outside_muonic_band
#check @muonic_radius_band_1sigma
#check @muonicRadius_mem_band
#check @codata2022_inside_muonic_band
#check @muonic_lamb_shift_in_yaml_band

end Checks

assert_pure_kernel PhysProof.MuonicHydrogen.hcMeVfm_eq
assert_pure_kernel PhysProof.MuonicHydrogen.hbarcMeVfm_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_eq
assert_pure_kernel PhysProof.MuonicHydrogen.leadingCoeffOverPiSq_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_near_5_1975
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_gap
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadiusSq_eq
assert_pure_kernel PhysProof.MuonicHydrogen.lambShiftTheory_muonicRadius
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadius_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadius_mem_codata2022
assert_pure_kernel PhysProof.MuonicHydrogen.leadingOrderRadiusSq_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.leadingOrderRadius_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.leadingOrderRadius_not_mem_codata2022
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadiusVar_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.leadingOrder_shift_exceeds_six_sigma
assert_pure_kernel PhysProof.MuonicHydrogen.codata2010_tension_sigma
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadiusSq_lt_codata2010_lower_robust
assert_pure_kernel PhysProof.MuonicHydrogen.robust_codata2022_inclusion_fails
assert_pure_kernel PhysProof.MuonicHydrogen.codata2010_lamb_shift_gap
assert_pure_kernel PhysProof.muonicLambShiftCodata2022Test_consistent
assert_pure_kernel PhysProof.muonic_lamb_shift_refutes_codata2010_radius
assert_pure_kernel PhysProof.muonic_lamb_shift_refutes_leading_order_theory
assert_pure_kernel PhysProof.proton_radius_codata2010_outside_muonic_band
assert_pure_kernel PhysProof.MuonicHydrogen.muonic_radius_band_1sigma
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadius_mem_band
assert_pure_kernel PhysProof.MuonicHydrogen.codata2022_inside_muonic_band
assert_pure_kernel PhysProof.MuonicHydrogen.lambShiftBandOf_codata2022_subset
assert_pure_kernel PhysProof.MuonicHydrogen.muonic_lamb_shift_in_yaml_band

#print axioms PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_bounds
#print axioms PhysProof.MuonicHydrogen.muonicRadius_mem_codata2022
#print axioms PhysProof.muonic_lamb_shift_refutes_codata2010_radius

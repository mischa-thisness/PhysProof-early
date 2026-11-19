/- @dashboard
id: muonic_hydrogen_proton_radius
label: Proton radius from the muonic-hydrogen Lamb shift
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: fundamental_constants_test, particle_zoo_test, lamb_shift_test
desc: Computes the leading finite-size coefficient of the muonic-hydrogen 2S level, (1/12)·α⁴·m_r³/(ħc)², from the repo's CODATA-2022 α, PDG muon mass, CODATA-2022 proton mass and the SI-exact h, c, e, and proves it lies in (5.19745, 5.19746) meV/fm². The factor 1/12 = (2π/3)·(1/(8π)) is assembled from two kernel theorems: the shell moment ∫₀ˢ 4πr²(1/r − 1/s) dr = (2π/3)s², and |ψ_2S(0)|² = 1/(8πa³) for (2 − r/a)e^{−r/2a}, which is proved to solve the l = 0 Coulomb equation at E = −α²m/8 and to integrate to 32πa³; for a shell-shaped proton the first-order shift with the exact 2S density lies within 1 % below the leading term. Solving the cited Antognini et al. 2013 theory 206.0336 − 5.2275·r² + 0.0332 meV against the measured 202.3706(23) meV gives r_p² = 36962/52275 fm², r_p ∈ (0.84087, 0.84088) fm, inside the CODATA-2022 1σ interval. The leading coefficient alone gives r_p ∈ (0.8433, 0.84331) fm, outside that interval and more than 6 propagated standard deviations from the full-theory value. The CODATA-2010 electronic value 0.8775(51) fm is 7.1–7.2 combined standard deviations away, and every input moved by up to 10σ in the worst direction still gives r_p below its 1σ lower edge 0.8724 fm.
relevance: The proton-radius node now has a kernel-checked route from a measured muonic Lamb shift to its value, with the dominant size coefficient computed rather than copied and the cited subleading corrections shown to matter at the measurement's precision.
diffRationale: Exact rational arithmetic, Mathlib's six-digit π bounds for the single π² in ħc = hc/(2π), squared rational brackets for the square roots, polynomial interval integrals, Mathlib's Gamma integral for the 2S normalisation, and HasDerivAt for the radial equation.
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
seven standard deviations below the 2010 value from ordinary hydrogen and electron
scattering. The computed
coefficient alone is not enough: the small corrections to it, which are quoted from
the 2013 theory paper, move the radius by 0.0024 fm, six times the error bar.
confidence: 80
breaks: The 206.0336 meV QED term, the 0.03 meV/fm² of corrections to the size coefficient and the 0.0332 meV two-photon term come from the 2013 theory paper. The two ingredients of the 1/12 (the shell's (2π/3) and the 2S density at the centre) are proved, but that the energy shift is the overlap of the dent with the density is first-order perturbation theory, taken as the definition, not proved from a Hilbert-space formalism, and the 1 % check uses a shell-shaped proton. Today's accepted radius already contains this measurement, so agreeing with it is a consistency check, not an independent test.
-/

import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.TestablePrediction
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Mul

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
* `MuonicHydrogen.psi2S a r` — the unnormalised 2S radial function `(2 − r/a)·e^{−r/(2a)}`.
* `MuonicHydrogen.muonicBohrRadiusFm` — `a_μ = ħc/(α m_r c²)` in fm.
* `MuonicHydrogen.shellFirstOrderShift s` — the first-order shift (meV) of a shell of
  radius `s` with the exact normalised 2S density (a model quantity).
* `muonic_hydrogen_lamb_shift_2013`, `proton_charge_radius_codata2010` — two new
  `Measurement` records.

## Main results

* `MuonicHydrogen.finiteSizeLeadingCoeff_eq` — the coefficient equals `π²·K` with `K`
  an explicit rational; `finiteSizeLeadingCoeff_bounds` — it lies in `(5.19745, 5.19746)`.
* `MuonicHydrogen.shell_potential_moment` — `∫₀ˢ 4πr²(1/r − 1/s) dr = (2π/3)s²` for every
  `s`; `ball_moment_eq_two_pi_third_msr` — the uniform ball gives `(2π/3)·⟨r²⟩` too.
* `MuonicHydrogen.psi2S_radial_equation` — `psi2S (1/(αm))` solves
  `−(1/2m)(ψ'' + 2ψ'/r) − (α/r)ψ = −(α²m/8)ψ` for `r ≠ 0`; `psi2S_node` — node at `2a`;
  `psi2S_eq_zero_iff` — it is the only zero; `psi2S_norm` — `∫₀^∞ 4πr²·psi2S² = 32π a³`; `psi2S_density_origin` — any normalising
  constant gives `|ψ(0)|² = 1/(8π a³)`.
* `MuonicHydrogen.finiteSizeLeadingCoeff_eq_structural` — the coefficient equals
  `(2π/3)·α·ħc·(1/(8π a_μ³))·10⁹`; `muonicBohrRadiusFm_bounds` — `a_μ ∈ (284.74, 284.75)` fm;
  `proton_over_bohr_radius_lt` — `r_p/a_μ < 0.003`; `muonic_over_electronic_coeff` — the
  muonic coefficient is `(m_r^μ/m_r^e)³ ∈ (6.428, 6.429)×10⁶` times the electronic one.
* `MuonicHydrogen.shell_first_order_bracket`, `shellFirstOrderShift_bracket` — for a shell
  of radius `r_p`, the first-order shift with the exact 2S density lies in
  `[0.99, 1]·c₀·r_p²`.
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
* `muonic_lamb_shift_refutes_codata2010_radius` — the measured Lamb shift's 1σ interval
  is not contained in the band the theory predicts over the CODATA-2010 radius;
  `codata2010_band_below_muonic_lamb_shift` — every point of that band lies below every
  point of the measured interval (so the two are disjoint,
  `muonic_lamb_shift_disjoint_codata2010_band`).
* `muonic_lamb_shift_refutes_leading_order_theory` — the measured Lamb shift's 1σ
  interval is not contained in the band of the leading-order theory over the CODATA-2022
  radius; `muonic_lamb_shift_below_leading_order_band` — it lies wholly below that band
  (disjoint: `muonic_lamb_shift_disjoint_leading_order_band`).
* `MuonicHydrogen.muonic_radius_band_1sigma` — every nonnegative root of the theory with
  all four inputs in their 1σ boxes lies in `[0.840, 0.842]` fm;
  `proton_radius_codata2010_outside_muonic_band` — the CODATA-2010 1σ interval is not
  contained in that band; `muonic_band_below_codata2010` — it lies wholly above it
  (disjoint: `codata2010_disjoint_muonic_band`).
* `MuonicHydrogen.codata2010_central_mem_coarse_band`,
  `codata2010_overshoots_coarse_band` — the node's coarse `[0.82, 0.88]` fm band
  contains the 2010 central value but not its 1σ interval.

## Why this matters

The repo's proton-radius node (`FundamentalConstantsTest.proton_charge_radius`) carried
the CODATA-2022 value with a coarse `[0.82, 0.88]` fm band. That band contains the
superseded 2010 central value 0.8775 fm (`codata2010_central_mem_coarse_band`); the 2010
1σ interval `[0.8724, 0.8826]` fm reaches 0.0026 fm past its upper edge, so the 2010
record fails `consistentWith` on it, but only by that margin
(`codata2010_overshoots_coarse_band`). This module gives the node a route from a
measurement: the muonic Lamb shift fixes `r_p` to `±0.0004` fm because the muon's
density at the proton is `(m_r^μ/m_r^e)³ ≈ 6.4×10⁶` times the electron's, and it separates
the 2010 and 2022
values by more than seven standard deviations. The dominant size coefficient is computed
from encoded constants instead of copied, and the module shows that the cited 0.6 % of
corrections to it shift the radius by six standard deviations, so they cannot be dropped.

## Where it breaks

* Cited, not derived: the radius-independent 206.0336 meV (vacuum polarisation,
  self-energy, recoil), the 0.0300 meV/fm² of corrections to the size coefficient, and
  the 0.0332 meV two-photon exchange. The kernel computes only the leading 5.19745.
* Not formalised: that the first-order energy shift is the overlap `∫ δV·|ψ|² d³r`
  (first-order perturbation theory is the frame, taken as the definition of
  `shellFirstOrderShift`); the extension of the shell results to an arbitrary spherical
  charge distribution by superposition; and the 2P levels' finite-size shift (zero at
  this order, cited). `psi2S` is identified as the 2S state by its radial equation, its
  energy `−α²m/8` and its single node (`psi2S_eq_zero_iff`); that an `l = 0` eigenfunction
  with one node is the 2S state (Sturm oscillation, completeness of the Coulomb spectrum)
  is not proved.
* The 1 % bracket (`shellFirstOrderShift_bracket`) is for a shell-shaped proton. It shows
  the `|ψ(r)|² → |ψ(0)|²` step costs at most 1 % in that model; it does not compute the
  third-Zemach-moment correction of the real proton, which is part of the cited terms.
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
    `a = ħc/(α m_r c²)`. The two factors are proved below (`shell_potential_moment`,
    `psi2S_density_origin`) and assembled in `finiteSizeLeadingCoeff_eq_structural`; the
    first-order-perturbation step that multiplies them is not formalised. -/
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

/-! ## Where the 1/12 comes from

The coefficient is `(2π/3)·α·ħc·|ψ_2S(0)|²` with `|ψ_2S(0)|² = 1/(8π a³)` and
`a = ħc/(α m_r c²)`; `(2π/3)·(1/(8π)) = 1/12`. This section proves the three ingredients
that can be checked without a Hilbert-space formalism:

1. **The `(2π/3)` moment identity.** A spherical shell of charge of radius `s` replaces the
   point-Coulomb potential energy `−αħc/r` by `−αħc/s` inside the shell, so
   `δV = αħc·(1/r − 1/s)` for `r < s` and `0` outside. `shell_potential_moment`:
   `∫₀ˢ 4πr²·(1/r − 1/s) dr = (2π/3)·s²`, and `⟨r²⟩ = s²` for a shell. The uniformly charged
   ball gives the same `(2π/3)·⟨r²⟩` (`ball_potential_moment`, `ball_mean_square_radius`).
   A general spherical distribution is a superposition of shells and both sides are linear
   in it; that extension is not formalised.
2. **The 2S wavefunction.** `psi2S a r = (2 − r/a)·e^{−r/(2a)}` solves the `l = 0` radial
   Coulomb equation with `E = −α²m/8` (the `n = 2` Bohr level) when `a = 1/(α m)`
   (`psi2S_radial_equation`, natural units), has its one radial node at `r = 2a`
   (`psi2S_node`; the only zero by `psi2S_eq_zero_iff`), and `∫₀^∞ 4πr²·psi2S² dr = 32π a³` (`psi2S_norm`, through Mathlib's
   Gamma integral). Any normalising constant therefore gives `|ψ(0)|² = 1/(8π a³)`
   (`psi2S_density_origin`).
3. **Assembly.** `finiteSizeLeadingCoeff_eq_structural`: the coefficient equals
   `(2π/3)·α·ħc·(1/(8π a³))·10⁹` with `a = muonicBohrRadiusFm ∈ (284.74, 284.75)` fm.

Not formalised: that the first-order energy shift is `⟨ψ|δV|ψ⟩`. The replacement of
`|ψ(r)|²` by `|ψ(0)|²` across the proton is an expansion in `r_p/a`;
`proton_over_bohr_radius_lt` bounds that parameter by `0.003`, and the shell-model bracket
below (`shellFirstOrderShift_bracket`) shows the replacement costs at most 1 % there.
-/

/-- **The `(2π/3)` moment identity for a charged shell.** With `δV(r) = 1/r − 1/s` inside
    a shell of radius `s` (in units of `αħc`), `∫₀ˢ 4πr²·δV dr = (2π/3)·s²`, and a shell has
    `⟨r²⟩ = s²`. Stated for every real `s` (only `s > 0` is a radius; `s = 0` is `0 = 0`). -/
theorem shell_potential_moment (s : ℝ) :
    ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) = 2 * Real.pi / 3 * s ^ 2 := by
  rcases eq_or_ne s 0 with rfl | hs
  · simp
  have h : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) =
      4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 := by
    intro r
    rcases eq_or_ne r 0 with rfl | hr
    · simp
    · field_simp
  simp_rw [h]
  rw [intervalIntegral.integral_sub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, integral_id, integral_pow]
  · field_simp
    ring
  · exact (continuous_const.mul continuous_id).intervalIntegrable _ _
  · exact (continuous_const.mul (continuous_pow 2)).intervalIntegrable _ _

/-- The same moment for a uniformly charged ball of radius `R`: inside it the potential
    energy is `−αħc·(3R² − r²)/(2R³)`, and `∫₀ᴿ 4πr²·δV dr = (2π/5)·R²`. -/
theorem ball_potential_moment (R : ℝ) :
    ∫ r in (0 : ℝ)..R, 4 * Real.pi * r ^ 2 * (1 / r - (3 * R ^ 2 - r ^ 2) / (2 * R ^ 3)) =
      2 * Real.pi / 5 * R ^ 2 := by
  rcases eq_or_ne R 0 with rfl | hR
  · simp
  have h : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * (1 / r - (3 * R ^ 2 - r ^ 2) / (2 * R ^ 3)) =
      4 * Real.pi * r - 6 * Real.pi / R * r ^ 2 + 2 * Real.pi / R ^ 3 * r ^ 4 := by
    intro r
    rcases eq_or_ne r 0 with rfl | hr
    · simp
    · field_simp
      ring
  simp_rw [h]
  rw [intervalIntegral.integral_add, intervalIntegral.integral_sub,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, integral_id, integral_pow, integral_pow]
  · field_simp
    ring
  · exact (continuous_const.mul continuous_id).intervalIntegrable _ _
  · exact (continuous_const.mul (continuous_pow 2)).intervalIntegrable _ _
  · exact ((continuous_const.mul continuous_id).sub
      (continuous_const.mul (continuous_pow 2))).intervalIntegrable _ _
  · exact (continuous_const.mul (continuous_pow 4)).intervalIntegrable _ _

/-- Mean-square radius of the uniform ball: its normalised radial density is `3r²/R³` on
    `[0, R]`, and `∫₀ᴿ r²·3r²/R³ dr = (3/5)·R²`. -/
theorem ball_mean_square_radius (R : ℝ) :
    ∫ r in (0 : ℝ)..R, r ^ 2 * (3 * r ^ 2 / R ^ 3) = 3 / 5 * R ^ 2 := by
  rcases eq_or_ne R 0 with rfl | hR
  · simp
  have h : ∀ r : ℝ, r ^ 2 * (3 * r ^ 2 / R ^ 3) = 3 / R ^ 3 * r ^ 4 := by
    intro r; field_simp
  simp_rw [h]
  rw [intervalIntegral.integral_const_mul, integral_pow]
  field_simp
  ring

/-- **Ball and shell agree on `(2π/3)·⟨r²⟩`**: for the uniform ball,
    `∫ 4πr²·δV = (2π/3)·∫ r²·ρ`. -/
theorem ball_moment_eq_two_pi_third_msr (R : ℝ) :
    ∫ r in (0 : ℝ)..R, 4 * Real.pi * r ^ 2 * (1 / r - (3 * R ^ 2 - r ^ 2) / (2 * R ^ 3)) =
      2 * Real.pi / 3 * ∫ r in (0 : ℝ)..R, r ^ 2 * (3 * r ^ 2 / R ^ 3) := by
  rw [ball_potential_moment R, ball_mean_square_radius R]
  ring

/-- `∫₀^∞ rⁿ·e^{−r/a} dr = a^{n+1}·n!` for `a > 0`, from Mathlib's
    `Real.integral_rpow_mul_exp_neg_mul_Ioi` and `Real.Gamma_nat_eq_factorial`. -/
theorem integral_pow_mul_exp_neg_div (n : ℕ) {a : ℝ} (ha : 0 < a) :
    ∫ r in Set.Ioi (0 : ℝ), r ^ n * Real.exp (-r / a) = a ^ (n + 1) * n.factorial := by
  have h := Real.integral_rpow_mul_exp_neg_mul_Ioi (a := (n : ℝ) + 1) (r := 1 / a)
    (by positivity) (by positivity)
  rw [Real.Gamma_nat_eq_factorial, one_div_one_div,
    show (n : ℝ) + 1 = ((n + 1 : ℕ) : ℝ) by push_cast; ring, Real.rpow_natCast] at h
  rw [← h]
  refine MeasureTheory.setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [show ((n + 1 : ℕ) : ℝ) - 1 = (n : ℝ) by push_cast; ring, Real.rpow_natCast]
  congr 2
  ring

/-- The integrands `rⁿ·e^{−r/a}` are integrable on `(0, ∞)`: their integral is nonzero. -/
theorem integrableOn_pow_mul_exp_neg_div (n : ℕ) {a : ℝ} (ha : 0 < a) :
    MeasureTheory.IntegrableOn (fun r : ℝ => r ^ n * Real.exp (-r / a)) (Set.Ioi 0) := by
  apply MeasureTheory.Integrable.of_integral_ne_zero
  rw [integral_pow_mul_exp_neg_div n ha]
  positivity

/-- The unnormalised hydrogen-like 2S radial wavefunction with Bohr radius `a`:
    `(2 − r/a)·e^{−r/(2a)}`. -/
noncomputable def psi2S (a r : ℝ) : ℝ := (2 - r / a) * Real.exp (-r / (2 * a))

theorem psi2S_sq (a r : ℝ) :
    psi2S a r ^ 2 = (2 - r / a) ^ 2 * Real.exp (-r / a) := by
  rcases eq_or_ne a 0 with rfl | ha
  · simp [psi2S]
  unfold psi2S
  rw [mul_pow, ← Real.exp_nat_mul]
  congr 2
  push_cast
  field_simp

/-- **Normalisation integral of the 2S state**: `∫₀^∞ 4πr²·psi2S² dr = 32π a³`
    (`= 4π·(4·2a³ − (4/a)·6a⁴ + (1/a²)·24a⁵)`). -/
theorem psi2S_norm (a : ℝ) (ha : 0 < a) :
    ∫ r in Set.Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 = 32 * Real.pi * a ^ 3 := by
  have hf : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 =
      4 * Real.pi * (4 * (r ^ 2 * Real.exp (-r / a)) - 4 / a * (r ^ 3 * Real.exp (-r / a)) +
        1 / a ^ 2 * (r ^ 4 * Real.exp (-r / a))) := by
    intro r
    rw [psi2S_sq a r]
    field_simp
    ring
  simp_rw [hf]
  have i2 := integrableOn_pow_mul_exp_neg_div 2 ha
  have i3 := integrableOn_pow_mul_exp_neg_div 3 ha
  have i4 := integrableOn_pow_mul_exp_neg_div 4 ha
  have j : MeasureTheory.IntegrableOn (fun r : ℝ => 4 * (r ^ 2 * Real.exp (-r / a)) -
      4 / a * (r ^ 3 * Real.exp (-r / a))) (Set.Ioi 0) :=
    (i2.const_mul 4).sub (i3.const_mul (4 / a))
  rw [MeasureTheory.integral_const_mul, MeasureTheory.integral_add j (i4.const_mul (1 / a ^ 2)),
    MeasureTheory.integral_sub (i2.const_mul 4) (i3.const_mul (4 / a)),
    MeasureTheory.integral_const_mul, MeasureTheory.integral_const_mul,
    MeasureTheory.integral_const_mul,
    integral_pow_mul_exp_neg_div 2 ha, integral_pow_mul_exp_neg_div 3 ha,
    integral_pow_mul_exp_neg_div 4 ha]
  simp only [Nat.factorial, Nat.succ_eq_add_one]
  field_simp
  ring

/-- **`|ψ_2S(0)|² = 1/(8π a³)`**: for every constant `N²` that normalises the 2S state,
    `N²·psi2S(0)² = 1/(8π a³)`. -/
theorem psi2S_density_origin (a N2 : ℝ) (ha : 0 < a)
    (hN : N2 * ∫ r in Set.Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 = 1) :
    N2 * psi2S a 0 ^ 2 = 1 / (8 * Real.pi * a ^ 3) := by
  rw [psi2S_norm a ha] at hN
  have hpos : (0 : ℝ) < 32 * Real.pi * a ^ 3 := by positivity
  have hN2 : N2 = 1 / (32 * Real.pi * a ^ 3) := by
    field_simp; linarith
  rw [hN2]
  unfold psi2S
  simp
  field_simp
  ring

theorem psi2S_hasDerivAt (a r : ℝ) :
    HasDerivAt (psi2S a) (Real.exp (-r / (2 * a)) * (r / (2 * a ^ 2) - 2 / a)) r := by
  rcases eq_or_ne a 0 with rfl | ha
  · have hc : psi2S 0 = fun _ => 2 := by funext x; simp [psi2S]
    rw [hc]
    convert hasDerivAt_const r (2 : ℝ) using 1
    simp
  have h1 : HasDerivAt (fun x : ℝ => 2 - x / a) (-(1 / a)) r :=
    ((hasDerivAt_id r).div_const a).const_sub 2
  have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a))) r :=
    ((hasDerivAt_id r).neg.div_const (2 * a)).exp
  have h := h1.mul h2
  unfold psi2S
  convert h using 1
  field_simp
  ring

theorem psi2S_deriv_eq (a : ℝ) :
    deriv (psi2S a) = fun r => Real.exp (-r / (2 * a)) * (r / (2 * a ^ 2) - 2 / a) :=
  funext fun r => (psi2S_hasDerivAt a r).deriv

theorem psi2S_deriv2 (a r : ℝ) :
    deriv (deriv (psi2S a)) r =
      Real.exp (-r / (2 * a)) * (3 / (2 * a ^ 2) - r / (4 * a ^ 3)) := by
  rw [psi2S_deriv_eq a]
  rcases eq_or_ne a 0 with rfl | ha
  · simp
  have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a))) r :=
    ((hasDerivAt_id r).neg.div_const (2 * a)).exp
  have h3 : HasDerivAt (fun x : ℝ => x / (2 * a ^ 2) - 2 / a) (1 / (2 * a ^ 2)) r :=
    ((hasDerivAt_id r).div_const (2 * a ^ 2)).sub_const (2 / a)
  have h4 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)) * (x / (2 * a ^ 2) - 2 / a))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a)) * (r / (2 * a ^ 2) - 2 / a) +
        Real.exp (-r / (2 * a)) * (1 / (2 * a ^ 2))) r := h2.mul h3
  rw [h4.deriv]
  field_simp
  ring

/-- **`psi2S` is the 2S Coulomb state.** In natural units (`ħ = c = 1`), with reduced mass
    `m`, coupling `α` and Bohr radius `a = 1/(α m)`, it solves the `l = 0` radial equation
    `−(1/(2m))·(ψ'' + (2/r)·ψ') − (α/r)·ψ = E·ψ` at every `r ≠ 0` with
    `E = −α²m/8 = −α²m/(2n²)`, `n = 2`. -/
theorem psi2S_radial_equation (α m r : ℝ) (hm : m ≠ 0) (hr : r ≠ 0) :
    -(1 / (2 * m)) * (deriv (deriv (psi2S (1 / (α * m)))) r +
        2 / r * deriv (psi2S (1 / (α * m))) r) - α / r * psi2S (1 / (α * m)) r =
      -(α ^ 2 * m / 8) * psi2S (1 / (α * m)) r := by
  rw [psi2S_deriv2 _ r, (psi2S_hasDerivAt _ r).deriv]
  rcases eq_or_ne α 0 with rfl | hα
  · simp [psi2S]
  unfold psi2S
  field_simp
  ring

/-- The 2S radial function vanishes at `r = 2a`. That this is its only zero is
    `psi2S_eq_zero_iff`. -/
theorem psi2S_node (a : ℝ) (ha : a ≠ 0) : psi2S a (2 * a) = 0 := by
  unfold psi2S; field_simp; ring

/-- **The node at `r = 2a` is the only zero of `psi2S a`** (for `a ≠ 0`): the exponential
    never vanishes, so `psi2S a r = 0` exactly when `2 − r/a = 0`. -/
theorem psi2S_eq_zero_iff (a r : ℝ) (ha : a ≠ 0) : psi2S a r = 0 ↔ r = 2 * a := by
  unfold psi2S
  rw [mul_eq_zero, or_iff_left (Real.exp_ne_zero _), sub_eq_zero, eq_div_iff ha, eq_comm]

/-- The arithmetic of the assembly: `(2π/3)·(1/(8π)) = 1/12`. -/
theorem two_pi_third_times_density_factor :
    2 * Real.pi / 3 * (1 / (8 * Real.pi)) = 1 / 12 := by
  have : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp
  ring

/-- Reduced Bohr radius of muonic hydrogen in fm: `a = ħc/(α·m_r c²)` (numerically
    `284.7475…` fm). -/
noncomputable def muonicBohrRadiusFm : ℝ :=
  hbarcMeVfm / ((fineStructure : ℝ) * reducedMassMeV)

theorem fineStructure_pos : 0 < fineStructure := by
  unfold fineStructure; rw [alphaInv_value]; norm_num

theorem reducedMassMeV_pos : 0 < reducedMassMeV := by
  unfold reducedMassMeV; rw [muonMass_value, protonMass_value]; norm_num

/-- **Assembly of the coefficient**: `finiteSizeLeadingCoeff = (2π/3)·α·ħc·(1/(8π a³))·10⁹`
    with `a = muonicBohrRadiusFm`, i.e. the `(2π/3)` of `shell_potential_moment` times the
    `|ψ_2S(0)|²` of `psi2S_density_origin`, in units where `δV` carries `αħc`. -/
theorem finiteSizeLeadingCoeff_eq_structural :
    finiteSizeLeadingCoeff = 2 * Real.pi / 3 * (fineStructure : ℝ) * hbarcMeVfm *
      (1 / (8 * Real.pi * muonicBohrRadiusFm ^ 3)) * 10 ^ 9 := by
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  have hα : (fineStructure : ℝ) ≠ 0 := by exact_mod_cast fineStructure_pos.ne'
  have hm : (reducedMassMeV : ℝ) ≠ 0 := by exact_mod_cast reducedMassMeV_pos.ne'
  have hc : (hcMeVfm : ℝ) ≠ 0 := by exact_mod_cast hcMeVfm_pos.ne'
  unfold finiteSizeLeadingCoeff muonicBohrRadiusFm hbarcMeVfm
  field_simp
  ring

/-- **The muonic Bohr radius is `284.74…284.75` fm**, about 340 proton radii. -/
theorem muonicBohrRadiusFm_bounds :
    (28474 / 100 : ℝ) < muonicBohrRadiusFm ∧ muonicBohrRadiusFm < 28475 / 100 := by
  obtain ⟨h1, h2⟩ := hbarcMeVfm_bounds
  have hd : (0 : ℝ) < (fineStructure : ℝ) * reducedMassMeV := by
    have := fineStructure_pos; have := reducedMassMeV_pos; positivity
  have hval : ((fineStructure : ℝ) * reducedMassMeV) =
      ((fineStructure * reducedMassMeV : ℚ) : ℝ) := by push_cast; ring
  have hq1 : (6929892 / 10000000 : ℚ) < fineStructure * reducedMassMeV := by
    unfold fineStructure reducedMassMeV
    rw [alphaInv_value, muonMass_value, protonMass_value]; norm_num
  have hq2 : fineStructure * reducedMassMeV < (6929893 / 10000000 : ℚ) := by
    unfold fineStructure reducedMassMeV
    rw [alphaInv_value, muonMass_value, protonMass_value]; norm_num
  have hr1 : ((6929892 / 10000000 : ℚ) : ℝ) < (fineStructure : ℝ) * reducedMassMeV := by
    rw [hval]; exact_mod_cast hq1
  have hr2 : (fineStructure : ℝ) * reducedMassMeV < ((6929893 / 10000000 : ℚ) : ℝ) := by
    rw [hval]; exact_mod_cast hq2
  push_cast at hr1 hr2
  unfold muonicBohrRadiusFm
  constructor
  · rw [lt_div_iff₀ hd]; nlinarith
  · rw [div_lt_iff₀ hd]; nlinarith

/-- Electron–proton reduced mass in MeV, from the CODATA-2022 electron and proton masses. -/
def electronReducedMassMeV : ℚ :=
  electron_mass_mev.value * proton_mass_mev.value /
    (electron_mass_mev.value + proton_mass_mev.value)

/-- The same leading coefficient for a bound particle of reduced mass `m` (MeV). -/
noncomputable def leadingCoeffFor (m : ℚ) : ℝ :=
  (1 / 12 : ℝ) * (fineStructure : ℝ) ^ 4 * (m : ℝ) ^ 3 / hbarcMeVfm ^ 2 * 10 ^ 9

/-- **Why muonic hydrogen**: its leading size coefficient is `(m_r^μ/m_r^e)³` times that
    of ordinary hydrogen, and that factor lies in `(6.428, 6.429)×10⁶`. -/
theorem muonic_over_electronic_coeff :
    finiteSizeLeadingCoeff =
        ((reducedMassMeV / electronReducedMassMeV : ℚ) : ℝ) ^ 3 *
          leadingCoeffFor electronReducedMassMeV ∧
      (6428000 : ℚ) < (reducedMassMeV / electronReducedMassMeV) ^ 3 ∧
      (reducedMassMeV / electronReducedMassMeV) ^ 3 < 6429000 := by
  have he : (0 : ℚ) < electronReducedMassMeV := by
    unfold electronReducedMassMeV
    rw [show electron_mass_mev.value = 51099895069 / 100000000000 from rfl, protonMass_value]
    norm_num
  have he' : (electronReducedMassMeV : ℝ) ≠ 0 := by exact_mod_cast he.ne'
  refine ⟨?_, ?_, ?_⟩
  · unfold finiteSizeLeadingCoeff leadingCoeffFor
    push_cast
    field_simp
  · unfold reducedMassMeV electronReducedMassMeV
    rw [show electron_mass_mev.value = 51099895069 / 100000000000 from rfl, protonMass_value,
      muonMass_value]
    norm_num
  · unfold reducedMassMeV electronReducedMassMeV
    rw [show electron_mass_mev.value = 51099895069 / 100000000000 from rfl, protonMass_value,
      muonMass_value]
    norm_num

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

/-- **The expansion parameter is small**: `r_p/a_μ < 0.003`. The leading finite-size term
    replaces `|ψ(r)|²` by `|ψ(0)|²` across the proton; the corrections are higher order in
    this ratio (their size is part of the cited coefficients, not bounded here). -/
theorem proton_over_bohr_radius_lt : muonicRadius / muonicBohrRadiusFm < 3 / 1000 := by
  obtain ⟨_, h2⟩ := muonicRadius_bounds
  obtain ⟨h3, _⟩ := muonicBohrRadiusFm_bounds
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  rw [div_lt_iff₀ ha]
  linarith

/-- **The extracted radius lies in the CODATA-2022 1σ interval** `[0.84011, 0.84139]` fm.
    Not an independent confirmation: CODATA 2022 includes the muonic data. -/
theorem muonicRadius_mem_codata2022 : muonicRadius ∈ proton_charge_radius.interval := by
  obtain ⟨h1, h2⟩ := muonicRadius_bounds
  unfold Measurement.interval
  rw [r2022_value, r2022_unc]
  constructor
  · push_cast; linarith
  · push_cast; linarith

/-! ## How good is "leading order"? A shell-model bracket

For a shell of radius `s ≤ 2a`, the first-order integral `∫₀ˢ 4πr²·δV·psi2S²` lies between
`psi2S(s)²` and `psi2S(0)²` times the moment `(2π/3)·s²`, because `psi2S²` decreases on
`[0, 2a]` and `δV ≥ 0` inside the shell. For `s ≤ 0.003·a` the lower factor is at least
`0.99·psi2S(0)²`. With `s = r_p` and `a = a_μ`, the first-order shift of a shell-shaped
proton computed with the exact 2S density therefore lies within 1 % below the leading
term `c₀·r_p²` (`shellFirstOrderShift_bracket`). This bounds the `|ψ(r)|² → |ψ(0)|²` step
for the shell model only; a general spherical distribution supported inside `2a` would
follow by superposition, which is not formalised. -/

/-- `psi2S²` is non-increasing on `(−∞, 2a]` (only `[0, 2a]` is used). -/
theorem psi2S_sq_antitone (a r r' : ℝ) (ha : 0 < a) (hrr : r ≤ r')
    (hr' : r' ≤ 2 * a) : psi2S a r' ^ 2 ≤ psi2S a r ^ 2 := by
  rw [psi2S_sq a r, psi2S_sq a r']
  have hq : r / a ≤ r' / a := div_le_div_of_nonneg_right hrr ha.le
  have h1 : 0 ≤ 2 - r' / a := by
    have : r' / a ≤ 2 := by rw [div_le_iff₀ ha]; linarith
    linarith
  have h2 : 2 - r' / a ≤ 2 - r / a := by linarith
  have h3 : Real.exp (-r' / a) ≤ Real.exp (-r / a) := by
    apply Real.exp_le_exp.mpr
    rw [neg_div, neg_div]
    linarith
  have h4 : (2 - r' / a) ^ 2 ≤ (2 - r / a) ^ 2 := by nlinarith
  exact mul_le_mul h4 h3 (Real.exp_pos _).le (sq_nonneg _)

/-- **Shell bracket.** For `0 < s ≤ 2a`,
    `psi2S(s)²·(2π/3)s² ≤ ∫₀ˢ 4πr²(1/r − 1/s)·psi2S(r)² dr ≤ psi2S(0)²·(2π/3)s²`. -/
theorem shell_first_order_bracket (a s : ℝ) (ha : 0 < a) (hs : 0 < s) (hsa : s ≤ 2 * a) :
    psi2S a s ^ 2 * (2 * Real.pi / 3 * s ^ 2) ≤
        ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2S a r ^ 2 ∧
      ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2S a r ^ 2 ≤
        psi2S a 0 ^ 2 * (2 * Real.pi / 3 * s ^ 2) := by
  have hw : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) =
      4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 := by
    intro r
    rcases eq_or_ne r 0 with rfl | hr
    · simp
    · field_simp
  have hwc : Continuous (fun r : ℝ => 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2) :=
    (continuous_const.mul continuous_id).sub (continuous_const.mul (continuous_pow 2))
  have hpc : Continuous (psi2S a) := by
    unfold psi2S
    exact (continuous_const.sub (continuous_id.div_const a)).mul
      ((continuous_id.neg.div_const (2 * a)).rexp)
  have hwnn : ∀ r ∈ Set.Icc (0 : ℝ) s, 0 ≤ 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 := by
    intro r hr
    have hrs : r / s ≤ 1 := by rw [div_le_iff₀ hs]; linarith [hr.2]
    have : 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 = 4 * Real.pi * r * (1 - r / s) := by
      field_simp
    rw [this]
    have := hr.1
    have : 0 ≤ 1 - r / s := by linarith
    positivity
  have hM := shell_potential_moment s
  simp_rw [hw] at hM ⊢
  constructor
  · rw [← hM, ← intervalIntegral.integral_const_mul]
    apply intervalIntegral.integral_mono_on hs.le
    · exact (continuous_const.mul hwc).intervalIntegrable _ _
    · exact (hwc.mul (hpc.pow 2)).intervalIntegrable _ _
    · intro r hr
      have h1 := psi2S_sq_antitone a r s ha hr.2 hsa
      have h2 := hwnn r hr
      nlinarith
  · rw [← hM, ← intervalIntegral.integral_const_mul]
    apply intervalIntegral.integral_mono_on hs.le
    · exact (hwc.mul (hpc.pow 2)).intervalIntegrable _ _
    · exact (continuous_const.mul hwc).intervalIntegrable _ _
    · intro r hr
      have h1 := psi2S_sq_antitone a 0 r ha hr.1 (hr.2.trans hsa)
      have h2 := hwnn r hr
      nlinarith

/-- For `s ≤ 0.003·a`, `psi2S(s)² ≥ 0.99·psi2S(0)²`
    (`(2 − x)²·e^{−x} ≥ 1.997²·0.997 > 3.96` for `x ≤ 0.003`). -/
theorem psi2S_sq_ge_of_small (a s : ℝ) (ha : 0 < a) (hsa : s ≤ 3 / 1000 * a) :
    99 / 100 * psi2S a 0 ^ 2 ≤ psi2S a s ^ 2 := by
  rw [psi2S_sq a s, psi2S_sq a 0]
  have hx : s / a ≤ 3 / 1000 := by rw [div_le_iff₀ ha]; linarith
  have he : 1 - s / a ≤ Real.exp (-s / a) := by
    have := Real.add_one_le_exp (-s / a)
    rw [neg_div] at this ⊢
    linarith
  have h1 : (2 - 3 / 1000 : ℝ) ^ 2 ≤ (2 - s / a) ^ 2 := by nlinarith
  have h2 : (1 - 3 / 1000 : ℝ) ≤ Real.exp (-s / a) := by linarith
  simp only [zero_div, sub_zero, neg_zero, Real.exp_zero, mul_one]
  have h3 : (2 - 3 / 1000 : ℝ) ^ 2 * (1 - 3 / 1000) ≤ (2 - s / a) ^ 2 * Real.exp (-s / a) :=
    mul_le_mul h1 h2 (by norm_num) (sq_nonneg _)
  nlinarith

/-- First-order shift (meV) of a shell-shaped proton of radius `s` in the muonic 2S state,
    computed with the exact normalised 2S density: `α·ħc·N²·∫₀ˢ 4πr²·δV·psi2S²·10⁹`,
    `N² = 1/(32π a_μ³)`. A model quantity: the proton is not a shell. -/
noncomputable def shellFirstOrderShift (s : ℝ) : ℝ :=
  (fineStructure : ℝ) * hbarcMeVfm * (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) *
    (∫ r in (0 : ℝ)..s,
      4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2S muonicBohrRadiusFm r ^ 2) * 10 ^ 9

/-- **Leading order is good to 1 % in the shell model.** For a shell of radius `r_p`, the
    first-order shift with the exact 2S density lies in `[0.99, 1]·c₀·r_p²`, where
    `c₀ = finiteSizeLeadingCoeff`. -/
theorem shellFirstOrderShift_bracket :
    99 / 100 * (finiteSizeLeadingCoeff * muonicRadius ^ 2) ≤ shellFirstOrderShift muonicRadius ∧
      shellFirstOrderShift muonicRadius ≤ finiteSizeLeadingCoeff * muonicRadius ^ 2 := by
  obtain ⟨hr1, _⟩ := muonicRadius_bounds
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  have hlt := proton_over_bohr_radius_lt
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  have hs : (0 : ℝ) < muonicRadius := by linarith
  have hsa3 : muonicRadius ≤ 3 / 1000 * muonicBohrRadiusFm := by
    rw [div_lt_iff₀ ha] at hlt; linarith
  have hsa2 : muonicRadius ≤ 2 * muonicBohrRadiusFm := by linarith
  obtain ⟨hlo, hhi⟩ := shell_first_order_bracket muonicBohrRadiusFm muonicRadius ha hs hsa2
  have hsmall := psi2S_sq_ge_of_small muonicBohrRadiusFm muonicRadius ha hsa3
  have h0 : psi2S muonicBohrRadiusFm 0 ^ 2 = 4 := by unfold psi2S; simp; norm_num
  have hK : 0 < (fineStructure : ℝ) * hbarcMeVfm *
      (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) * 10 ^ 9 := by
    have := fineStructure_pos
    have : (0 : ℝ) < (fineStructure : ℝ) := by exact_mod_cast this
    have : (0 : ℝ) < hbarcMeVfm := by linarith [hbarcMeVfm_bounds.1]
    positivity
  have hc0 : finiteSizeLeadingCoeff * muonicRadius ^ 2 =
      ((fineStructure : ℝ) * hbarcMeVfm * (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) *
        10 ^ 9) * (psi2S muonicBohrRadiusFm 0 ^ 2 * (2 * Real.pi / 3 * muonicRadius ^ 2)) := by
    rw [finiteSizeLeadingCoeff_eq_structural, h0]
    have : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp
    ring
  have hS : shellFirstOrderShift muonicRadius =
      ((fineStructure : ℝ) * hbarcMeVfm * (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) *
        10 ^ 9) * (∫ r in (0 : ℝ)..muonicRadius,
          4 * Real.pi * r ^ 2 * (1 / r - 1 / muonicRadius) *
            psi2S muonicBohrRadiusFm r ^ 2) := by
    unfold shellFirstOrderShift; ring
  rw [hc0, hS]
  set K := (fineStructure : ℝ) * hbarcMeVfm * (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) *
    10 ^ 9
  set I := ∫ r in (0 : ℝ)..muonicRadius,
    4 * Real.pi * r ^ 2 * (1 / r - 1 / muonicRadius) * psi2S muonicBohrRadiusFm r ^ 2
  have hm : (0 : ℝ) ≤ 2 * Real.pi / 3 * muonicRadius ^ 2 := by positivity
  constructor
  · have : 99 / 100 * (psi2S muonicBohrRadiusFm 0 ^ 2 * (2 * Real.pi / 3 * muonicRadius ^ 2)) ≤ I :=
      le_trans (by nlinarith) hlo
    nlinarith
  · exact mul_le_mul_of_nonneg_left hhi hK.le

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

/-- The robust theorem is not vacuous: the central inputs satisfy its hypotheses, and give
    `muonicRadiusSq < 0.8724²`. -/
example : (muonicRadiusSq : ℝ) <
      ((proton_charge_radius_codata2010.value : ℝ) -
        proton_charge_radius_codata2010.uncertainty) ^ 2 := by
  have h := muonicRadiusSq_lt_codata2010_lower_robust _ _ _ _
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusIndependentUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftRadiusCoeffUnc; norm_num)
    (by rw [sub_self, abs_zero]; unfold lambShiftTPEUnc; norm_num)
    (by rw [sub_self, abs_zero, lamb_unc]; norm_num)
  unfold muonicRadiusSq
  push_cast
  exact h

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

/-- The proton-radius node's coarse band `[0.82, 0.88]` fm
    (`proton_charge_radius_consistent`) contains the superseded CODATA-2010 central value
    `0.8775` fm. -/
theorem codata2010_central_mem_coarse_band :
    (proton_charge_radius_codata2010.value : ℝ) ∈ Set.Icc (82 / 100 : ℝ) (88 / 100) := by
  rw [r2010_value]; norm_num

/-- The same coarse band does not contain the CODATA-2010 1σ interval `[0.8724, 0.8826]` fm:
    its upper end passes `0.88` (by `0.0026` fm), so the record is not `consistentWith` the
    band. Stated as a conjunction on purpose: the omnibus generator registers a bare
    `¬ m.consistentWith B` theorem as a refutation of a rival theory's band, and
    `[0.82, 0.88]` is the node's own coarse band, not a rival theory, so it must not be
    counted there. -/
theorem codata2010_overshoots_coarse_band :
    (88 / 100 : ℝ) <
        (proton_charge_radius_codata2010.value : ℝ) + proton_charge_radius_codata2010.uncertainty ∧
      ¬ proton_charge_radius_codata2010.consistentWith (Set.Icc (82 / 100 : ℝ) (88 / 100)) := by
  refine ⟨?_, ?_⟩
  · rw [r2010_value, r2010_unc]; norm_num
  · rw [Measurement.consistentWith_Icc_iff, r2010_value, r2010_unc]
    norm_num

/-- The Lamb shift (meV) the cited theory predicts at the CODATA-2010 central radius,
    `ΔE_L(0.8775) = 202.04159…` meV. An energy, so the gap below compares energies. -/
noncomputable def predictedLambShiftCodata2010 : ℝ :=
  lambShiftTheory (proton_charge_radius_codata2010.value : ℝ)

theorem predictedLambShiftCodata2010_eq :
    predictedLambShiftCodata2010 = 2060668 / 10000 - 52275 / 10000 * (8775 / 10000) ^ 2 := by
  unfold predictedLambShiftCodata2010 lambShiftTheory lambShiftRadiusIndependent lambShiftTPE
    lambShiftRadiusCoeff
  rw [r2010_value]
  push_cast
  ring

/-- **The CODATA-2010 radius predicts a Lamb shift 0.328 to 0.330 meV below the measured one**
    (`ΔE_L(0.8775) = 202.0416` meV against 202.3706 meV; Carlson 2015 quotes "≈ 320 µeV"). -/
theorem codata2010_lamb_shift_gap :
    (328 / 1000 : ℝ) < (muonic_hydrogen_lamb_shift_2013.value : ℝ) - predictedLambShiftCodata2010 ∧
      (muonic_hydrogen_lamb_shift_2013.value : ℝ) - predictedLambShiftCodata2010 < 330 / 1000 := by
  rw [predictedLambShiftCodata2010_eq, lamb_value]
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
    the measured `[202.3683, 202.3729]` meV is not contained in it. (It lies wholly above it:
    `codata2010_band_below_muonic_lamb_shift`.) CODATA 2010 did not use the muonic data, so
    this comparison is not circular. -/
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

/-- **The CODATA-2010 band lies wholly below the measured muonic Lamb shift**: every value
    `y` the cited theory predicts over the CODATA-2010 1σ radius interval (at most
    `202.08825` meV) is below every value `x` in the measured 1σ interval (at least
    `202.3683` meV). -/
theorem codata2010_band_below_muonic_lamb_shift :
    ∀ y ∈ MuonicHydrogen.lambShiftBandOf proton_charge_radius_codata2010,
      ∀ x ∈ muonic_hydrogen_lamb_shift_2013.interval, y < x := by
  intro y hy x hx
  unfold MuonicHydrogen.lambShiftBandOf MuonicHydrogen.lambShiftTheory
    MuonicHydrogen.lambShiftRadiusIndependent MuonicHydrogen.lambShiftTPE
    MuonicHydrogen.lambShiftRadiusCoeff at hy
  unfold Measurement.interval at hx
  rw [MuonicHydrogen.r2010_value, MuonicHydrogen.r2010_unc] at hy
  rw [MuonicHydrogen.lamb_value, MuonicHydrogen.lamb_unc] at hx
  simp only [Set.mem_Icc] at hx hy
  norm_num at hx hy
  linarith [hx.1, hy.2]

/-- The measured muonic Lamb shift interval and the CODATA-2010 theory band are disjoint. -/
theorem muonic_lamb_shift_disjoint_codata2010_band :
    Disjoint muonic_hydrogen_lamb_shift_2013.interval
      (MuonicHydrogen.lambShiftBandOf proton_charge_radius_codata2010) :=
  Set.disjoint_left.2 fun x hx hy =>
    lt_irrefl x (codata2010_band_below_muonic_lamb_shift x hy x hx)

/-- **Kernel backing for the CODATA-2010 node's `pass: false`.** Its 1σ interval
    `[0.8724, 0.8826]` fm is not inside the muonic radius band `[0.840, 0.842]` fm
    (`MuonicHydrogen.muonic_radius_band_1sigma`). (It lies wholly above it:
    `muonic_band_below_codata2010`.) -/
theorem proton_radius_codata2010_outside_muonic_band :
    ¬ (proton_charge_radius_codata2010.consistentWith (Set.Icc (84 / 100 : ℝ) (842 / 1000))) := by
  rw [Measurement.consistentWith_Icc_iff, MuonicHydrogen.r2010_value, MuonicHydrogen.r2010_unc]
  norm_num

/-- **The muonic radius band lies wholly below the CODATA-2010 interval**: every `y` in
    `[0.840, 0.842]` fm is below every `x` in `[0.8724, 0.8826]` fm. -/
theorem muonic_band_below_codata2010 :
    ∀ y ∈ Set.Icc (84 / 100 : ℝ) (842 / 1000),
      ∀ x ∈ proton_charge_radius_codata2010.interval, y < x := by
  intro y hy x hx
  unfold Measurement.interval at hx
  rw [MuonicHydrogen.r2010_value, MuonicHydrogen.r2010_unc] at hx
  simp only [Set.mem_Icc] at hx hy
  norm_num at hx
  linarith [hx.1, hy.2]

/-- The CODATA-2010 1σ radius interval and the muonic radius band are disjoint. -/
theorem codata2010_disjoint_muonic_band :
    Disjoint proton_charge_radius_codata2010.interval (Set.Icc (84 / 100 : ℝ) (842 / 1000)) :=
  Set.disjoint_left.2 fun x hx hy => lt_irrefl x (muonic_band_below_codata2010 x hy x hx)

/-- **The leading-order theory fails at the measurement's precision.** With `5.2275`
    replaced by the computed `5.19745…`, the band over the CODATA-2022 1σ radius is
    `[202.3873, 202.3986]` meV, and the measured `[202.3683, 202.3729]` meV is not contained
    in it. (It lies wholly below it: `muonic_lamb_shift_below_leading_order_band`.) Partly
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

/-- **The measured muonic Lamb shift lies wholly below the leading-order band**: every `x`
    in the measured 1σ interval (at most `202.3729` meV) is below every `z` the leading-order
    theory predicts over the CODATA-2022 1σ radius interval (at least `202.3873` meV, using
    `finiteSizeLeadingCoeff < 5.19746`). -/
theorem muonic_lamb_shift_below_leading_order_band :
    ∀ x ∈ muonic_hydrogen_lamb_shift_2013.interval,
      ∀ z ∈ MuonicHydrogen.leadingOrderBandOf proton_charge_radius, x < z := by
  intro x hx z hz
  obtain ⟨_, hc⟩ := MuonicHydrogen.finiteSizeLeadingCoeff_bounds
  unfold MuonicHydrogen.leadingOrderBandOf MuonicHydrogen.leadingOrderTheory
    MuonicHydrogen.lambShiftRadiusIndependent MuonicHydrogen.lambShiftTPE at hz
  unfold Measurement.interval at hx
  rw [MuonicHydrogen.r2022_value, MuonicHydrogen.r2022_unc] at hz
  rw [MuonicHydrogen.lamb_value, MuonicHydrogen.lamb_unc] at hx
  simp only [Set.mem_Icc] at hx hz
  norm_num at hx hz
  linarith [hx.2, hz.1]

/-- The measured muonic Lamb shift interval and the leading-order band are disjoint. -/
theorem muonic_lamb_shift_disjoint_leading_order_band :
    Disjoint muonic_hydrogen_lamb_shift_2013.interval
      (MuonicHydrogen.leadingOrderBandOf proton_charge_radius) :=
  Set.disjoint_left.2 fun x hx hz =>
    lt_irrefl x (muonic_lamb_shift_below_leading_order_band x hx x hz)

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
#check @shell_potential_moment
#check @ball_moment_eq_two_pi_third_msr
#check @psi2S_norm
#check @psi2S_density_origin
#check @psi2S_radial_equation
#check @psi2S_node
#check @finiteSizeLeadingCoeff_eq_structural
#check @muonicBohrRadiusFm_bounds
#check @muonic_over_electronic_coeff
#check @proton_over_bohr_radius_lt
#check @shell_first_order_bracket
#check @psi2S_sq_ge_of_small
#check @shellFirstOrderShift_bracket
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
#check @psi2S_eq_zero_iff
#check @codata2010_central_mem_coarse_band
#check @codata2010_overshoots_coarse_band
#check @codata2010_band_below_muonic_lamb_shift
#check @muonic_lamb_shift_disjoint_codata2010_band
#check @muonic_band_below_codata2010
#check @codata2010_disjoint_muonic_band
#check @muonic_lamb_shift_below_leading_order_band
#check @muonic_lamb_shift_disjoint_leading_order_band

-- Concrete instances: a 1 fm shell, and the 2S density for a = 1.
example : ∫ r in (0 : ℝ)..1, 4 * Real.pi * r ^ 2 * (1 / r - 1 / 1) = 2 * Real.pi / 3 := by
  simpa using shell_potential_moment 1
example : (1 / (32 * Real.pi)) * psi2S 1 0 ^ 2 = 1 / (8 * Real.pi) := by
  have h := psi2S_density_origin 1 (1 / (32 * Real.pi)) one_pos (by
    rw [psi2S_norm 1 one_pos]; have : Real.pi ≠ 0 := Real.pi_ne_zero; field_simp)
  simpa using h
-- The node is unique: for a = 1, psi2S vanishes at r = 2 and nowhere else (e.g. not at r = 3).
example : psi2S 1 2 = 0 := (psi2S_eq_zero_iff 1 2 one_ne_zero).2 (by norm_num)
example : psi2S 1 3 ≠ 0 := fun h => by
  have := (psi2S_eq_zero_iff 1 3 one_ne_zero).1 h
  norm_num at this

end Checks

assert_pure_kernel PhysProof.MuonicHydrogen.hcMeVfm_eq
assert_pure_kernel PhysProof.MuonicHydrogen.hbarcMeVfm_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_eq
assert_pure_kernel PhysProof.MuonicHydrogen.leadingCoeffOverPiSq_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_near_5_1975
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_gap
assert_pure_kernel PhysProof.MuonicHydrogen.shell_potential_moment
assert_pure_kernel PhysProof.MuonicHydrogen.ball_potential_moment
assert_pure_kernel PhysProof.MuonicHydrogen.ball_mean_square_radius
assert_pure_kernel PhysProof.MuonicHydrogen.ball_moment_eq_two_pi_third_msr
assert_pure_kernel PhysProof.MuonicHydrogen.integral_pow_mul_exp_neg_div
assert_pure_kernel PhysProof.MuonicHydrogen.integrableOn_pow_mul_exp_neg_div
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_sq
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_norm
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_density_origin
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_hasDerivAt
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_deriv_eq
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_deriv2
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_radial_equation
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_node
assert_pure_kernel PhysProof.MuonicHydrogen.two_pi_third_times_density_factor
assert_pure_kernel PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_eq_structural
assert_pure_kernel PhysProof.MuonicHydrogen.muonicBohrRadiusFm_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.muonic_over_electronic_coeff
assert_pure_kernel PhysProof.MuonicHydrogen.proton_over_bohr_radius_lt
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_sq_antitone
assert_pure_kernel PhysProof.MuonicHydrogen.shell_first_order_bracket
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_sq_ge_of_small
assert_pure_kernel PhysProof.MuonicHydrogen.shellFirstOrderShift_bracket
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
assert_pure_kernel PhysProof.MuonicHydrogen.predictedLambShiftCodata2010_eq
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

-- Input unfoldings and positivity helpers (used by the guarded theorems above).
assert_pure_kernel PhysProof.MuonicHydrogen.alphaInv_value
assert_pure_kernel PhysProof.MuonicHydrogen.muonMass_value
assert_pure_kernel PhysProof.MuonicHydrogen.protonMass_value
assert_pure_kernel PhysProof.MuonicHydrogen.lamb_value
assert_pure_kernel PhysProof.MuonicHydrogen.lamb_unc
assert_pure_kernel PhysProof.MuonicHydrogen.r2010_value
assert_pure_kernel PhysProof.MuonicHydrogen.r2010_unc
assert_pure_kernel PhysProof.MuonicHydrogen.r2022_value
assert_pure_kernel PhysProof.MuonicHydrogen.r2022_unc
assert_pure_kernel PhysProof.MuonicHydrogen.hcMeVfm_pos
assert_pure_kernel PhysProof.MuonicHydrogen.fineStructure_pos
assert_pure_kernel PhysProof.MuonicHydrogen.reducedMassMeV_pos
assert_pure_kernel PhysProof.MuonicHydrogen.muonicRadiusSq_pos
assert_pure_kernel PhysProof.MuonicHydrogen.leadingOrderNumerator_eq

-- Repair round: the single node, the strict orderings behind "wholly above", the coarse band.
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_eq_zero_iff
assert_pure_kernel PhysProof.MuonicHydrogen.codata2010_central_mem_coarse_band
assert_pure_kernel PhysProof.MuonicHydrogen.codata2010_overshoots_coarse_band
assert_pure_kernel PhysProof.codata2010_band_below_muonic_lamb_shift
assert_pure_kernel PhysProof.muonic_lamb_shift_disjoint_codata2010_band
assert_pure_kernel PhysProof.muonic_band_below_codata2010
assert_pure_kernel PhysProof.codata2010_disjoint_muonic_band
assert_pure_kernel PhysProof.muonic_lamb_shift_below_leading_order_band
assert_pure_kernel PhysProof.muonic_lamb_shift_disjoint_leading_order_band

#print axioms PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_bounds
#print axioms PhysProof.MuonicHydrogen.muonicRadius_mem_codata2022
#print axioms PhysProof.muonic_lamb_shift_refutes_codata2010_radius
#print axioms PhysProof.MuonicHydrogen.psi2S_norm
#print axioms PhysProof.MuonicHydrogen.psi2S_radial_equation
#print axioms PhysProof.MuonicHydrogen.finiteSizeLeadingCoeff_eq_structural
#print axioms PhysProof.MuonicHydrogen.shellFirstOrderShift_bracket
#print axioms PhysProof.muonicLambShiftCodata2022Test_consistent

/- @dashboard
id: bose_einstein_integrals
label: Bose–Einstein integrals ∫ t^(s−1)/(eᵗ − 1) = Γ(s)ζ(s) behind ζ(3/2), π⁴/15, 12π⁴/5 and the CMB photon density
domain: condensed_matter
phase: 10
difficulty: medium
blocks:
blockedBy: helium_ideal_bose_miss, condensed_matter_classics_test, qed_two_loop_closed_form, cmb_test, bbn_deuterium_test, fundamental_constants_test, particle_zoo_test
desc: Proves in the kernel that the Mellin transform of the Bose–Einstein occupation 1/(eᵗ − 1) is Γ(s)ζ(s) for every complex s with Re s > 1, and that the Mellin transform of eᵗ/(eᵗ − 1)² is Γ(s)ζ(s − 1) for Re s > 2, both through Mathlib's hasSum_mellin. Specialisations: ∫ √t/(eᵗ − 1) = (√π/2)·ζ(3/2) (the ζ(3/2) of the Bose condensation temperature), ∫ t²/(eᵗ − 1) = 2ζ(3), ∫ t³/(eᵗ − 1) = π⁴/15 (Planck), ∫ t⁴eᵗ/(eᵗ − 1)² = 4π⁴/15 (Debye), so 9× the Debye integral is 12π⁴/5, the prefactor behind cm_classics_w5_debyeT3Factor's 12/5. With SI-exact h, k_B, c the photon number density (2ζ(3)/π²)(k_B T/ħc)³ lies in [410.4, 411.1] cm⁻³ over the cited CMB interval [2.7249, 2.7261] K, and σ = 2π⁵k_B⁴/(15h³c²) lies in (5.670374419, 5.670374420)×10⁻⁸ W m⁻² K⁻⁴. The η₁₀ coefficient 10¹⁰ρ_crit/(m_p n_γ) at 2.7255 K lies in (273.41, 273.42), 0.17–0.18 % below the 273.9 that bbnEta10 cites.
relevance: Two constants the tree cites (ζ(3/2) in n λ³ = ζ(3/2) in HeliumIdealBoseMiss, and the Debye 12/5 of cm_classics_w5_debyeT3Factor, given the cited Debye factor 9) and two textbook constants not previously stated in the tree (the blackbody π⁴/15 and the CMB photon density, which bbnEta10's cited 273.9 uses only implicitly) become values of one integral identity proved in the kernel. The density of states and the sum-to-integral thermodynamic limit stay cited.
diffRationale: The integral identity is Mathlib's hasSum_mellin applied to the geometric series 1/(eᵗ − 1) = Σ e^{−(n+1)t} and to its derivative series eᵗ/(eᵗ − 1)² = Σ n e^{−nt}; ζ values come from Mathlib (riemannZeta_four) and from in-tree brackets for ζ(3/2) and ζ(3); the SI evaluations are exact rational arithmetic with Mathlib's π bounds.
ref: S. N. Bose, Z. Phys. 26, 178 (1924); A. Einstein, Sitzungsber. Preuss. Akad. Wiss. (1925) 3; P. Debye, Ann. Phys. (Leipzig) 39, 789 (1912); D. J. Fixsen, ApJ 707, 916 (2009), doi:10.1088/0004-637X/707/2/916; P. J. Mohr, D. B. Newell, B. N. Taylor and E. Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025), doi:10.1103/RevModPhys.97.025002 (the source of the in-tree G and m_p records); IAU 2012 Resolution B2 (au); IAU 2015 Resolution B2 (states the parsec as 648000/π au)
-/

/- PLAIN
Every glowing hot object and every cold cloud of bosons shares one integral: add up
t^(s−1)/(eᵗ − 1) over all positive t. This file proves, inside the proof checker,
that the answer is always Γ(s)·ζ(s), the Gamma function times the Riemann zeta
function, as long as s is bigger than 1. The trick is that 1/(eᵗ − 1) is a sum of
decaying exponentials, and each exponential integrates to a Gamma value. Four famous
numbers then drop out: π⁴/15 in the brightness of a black body (and the
Stefan–Boltzmann constant 5.670374419×10⁻⁸), 2ζ(3) in the number of photons left over
from the Big Bang (about 410.7 per cubic centimetre at today's 2.7255 K), ζ(3/2) ≈ 2.612 in the temperature
where an ideal Bose gas condenses, and 12π⁴/5 in how a crystal's heat capacity grows
as T³ near absolute zero. At s = 1 the integral diverges, and the file proves the
formula then fails, so the condition s > 1 is doing real work.
confidence: 85
breaks: The step from physics to the integral (counting photon or phonon modes with a density of states and replacing a sum over modes by an integral) is quoted, not derived. The Debye result is the low-temperature limit, with the upper cutoff sent to infinity.
-/

import PhysProof.Validation.CondensedMatter.HeliumIdealBoseMiss
import PhysProof.Validation.CondensedMatter.CondensedMatterClassicsTest
import PhysProof.Validation.ParticlePhysics.QEDTwoLoopClosedForm
import PhysProof.Validation.CosmologyGravity.CMBTest
import PhysProof.Validation.CosmologyGravity.BBNDeuteriumTest
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Util.AssertPureKernel
import Mathlib.NumberTheory.LSeries.MellinEqDirichlet
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.HurwitzZetaValues
import Mathlib.NumberTheory.Harmonic.ZetaAsymp
import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.Integrability.Basic
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Bose–Einstein integrals: `∫₀^∞ t^(s−1)/(eᵗ − 1) dt = Γ(s) ζ(s)`

One-line answer: for every complex `s` with `1 < Re s`, the Mellin transform of the
Bose–Einstein occupation `1/(eᵗ − 1)` is `Γ(s) ζ(s)` (`boseIntegral_eq`), with Mathlib's
`Complex.Gamma` and `riemannZeta`. The same argument gives `Γ(s) ζ(s − 1)` for the
Mellin transform of `eᵗ/(eᵗ − 1)²` when `2 < Re s` (`debyeIntegral_eq`).

## The mechanism

For `t > 0`, `1/(eᵗ − 1) = Σ_{n ≥ 0} e^{−(n+1)t}` (geometric series in `e^{−t}`), and
`∫₀^∞ t^(s−1) e^{−(n+1)t} dt = Γ(s)/(n+1)^s`. Mathlib's `hasSum_mellin`
(`Mathlib/NumberTheory/LSeries/MellinEqDirichlet.lean`) justifies exchanging sum and
integral when `Σ 1/(n+1)^{Re s}` converges, i.e. when `1 < Re s`. For the Debye kernel,
`eᵗ/(eᵗ − 1)² = Σ_{n ≥ 0} n e^{−nt}` (Mathlib's `hasSum_coe_mul_geometric_of_norm_lt_one`)
and `Σ n/n^s = ζ(s − 1)`.

## What is proved (sorry-free, standard axioms only)

* `boseIntegral_eq`: `mellin (t ↦ 1/(eᵗ − 1)) s = Γ(s) ζ(s)` for every `s : ℂ` with
  `1 < Re s`.
* `boseIntegral_real`, `boseIntegrand_integrableOn`: for every real `σ > 1`, the real
  integral `∫_{(0,∞)} t^(σ−1)/(eᵗ − 1) dt` converges and equals `Γ(σ) · Σ_{n≥1} n^{−σ}`;
  `riemannZeta_ofReal_eq` identifies the series with `riemannZeta σ`.
* `boseIntegral_three_halves`: `∫ √t/(eᵗ − 1) = (√π/2) · ζ(3/2)`, with `ζ(3/2)` the in-tree
  `HeliumIdealBoseMiss.zetaThreeHalves`; `boseCriticalPhaseSpaceDensity_eq`:
  `(2/√π) ∫ √t/(eᵗ − 1) = ζ(3/2)`; `boseIntegral_three_halves_bracket`: the integral lies in
  `(2.3145, 2.3156)` (true value `2.31516`).
* `idealBoseTc_iff_integral_degeneracy`: `HeliumIdealBoseMiss.idealBoseTc_iff_degeneracy`
  with `ζ(3/2)` replaced by the integral `(2/√π) ∫ √t/(eᵗ − 1)`.
* `photonNumberIntegral`: `∫ t²/(eᵗ − 1) = 2 ζ(3)`, with `ζ(3)` the in-tree
  `QEDTwoLoop.aperyConstant`.
* `planckIntegral`: `∫ t³/(eᵗ − 1) = π⁴/15`.
* `debyeIntegral_eq`: `mellin (t ↦ eᵗ/(eᵗ − 1)²) s = Γ(s) ζ(s − 1)` for `2 < Re s`;
  `debyeIntegral_eq_mul_boseIntegral`: it equals `(s − 1)` times the Bose transform at
  `s − 1` (the integration-by-parts identity, obtained here from `Γ(s) = (s−1)Γ(s−1)`).
* `debyeIntegral`: `∫ t⁴eᵗ/(eᵗ − 1)² = 4π⁴/15`; `debyeIntegral_eq_four_planckIntegral`;
  `debye_lowT_prefactor`: `9 × ∫ t⁴eᵗ/(eᵗ − 1)² = 12π⁴/5`;
  `debye_lowT_matches_debyeT3Factor`: for all rationals `T`, `Θ_D`,
  `9 (∫ …) (T/Θ_D)³ = π⁴ · cm_classics_w5_debyeT3Factor T Θ_D`, so the stated `12/5` in
  `CondensedMatterClassicsTest` is `9 · (4π⁴/15)/π⁴`, with the Debye factor `9` cited.
* `photonNumberDensity_eq`: `(1/π²)(k_B T/ħc)³ ∫ t²/(eᵗ − 1) = 16π ζ(3) (k_B T/(hc))³`, for
  every `T`, with `ħ = h/2π`; `photonNumberDensity_cmb_bracket`: for every `T` in
  `cmb_temperature.interval = [2.7249, 2.7261] K`, `n_γ(T)` lies in `[410.4, 411.1] cm⁻³`;
  `photonNumberDensity_cmb_central`: at the central `2.7255 K`, `n_γ ∈ (410.72, 410.73) cm⁻³`.
* `stefanBoltzmann_eq`, `stefanBoltzmann_bracket`: `(2π k_B⁴/(h³c²)) ∫ t³/(eᵗ − 1)
  = 2π⁵k_B⁴/(15h³c²)`, and this lies in `(5.670374419, 5.670374420) × 10⁻⁸ W m⁻² K⁻⁴`.
* `eta10Coefficient_eq`: the coefficient `10¹⁰ ρ_crit,100/(m_p n_γ(T))` with
  `ρ_crit,100 = 3H₁₀₀²/(8πG)`, `H₁₀₀ = 100 km/s/Mpc` and the IAU parsec `648000/π au` is
  free of `π` (both `π`'s cancel); `eta10Coefficient_central_bracket`: at `2.7255 K` it lies
  in `(273.41, 273.42)`; `eta10Coefficient_cmb_bracket`: over the whole CMB interval it lies
  in `[273.2, 273.6]`; `eta10Coefficient_gap_to_bbnEta10`: the cited `bbnEta10 1 = 273.9`
  exceeds it by between `0.17 %` and `0.18 %` of `273.9`. `bbnEta10` is not edited.
* `gravitationalConstant_eq_record`, `protonMass_matches_record`: the `G` and `m_p` literals
  used here agree with the in-tree CODATA 2022 records `gravitational_constant_scaled`
  (exactly) and `proton_mass_mev` (to `10⁻⁸ MeV`, about `0.03 σ`).

## Controls (proved, so the conclusions above are not automatic)

* `boseIntegrand_one_not_integrableOn`: at `s = 1` the integrand `1/(eᵗ − 1)` is not
  integrable on `(0, ∞)` (it is at least `e⁻¹/t` on `(0, 1)`).
* `boseIntegral_eq_fails_at_one`: the identity of `boseIntegral_eq` is false at `s = 1`:
  the Bochner integral of the non-integrable integrand is `0`, while Mathlib's
  `Γ(1) ζ(1) = (γ − log 4π)/2 ≠ 0`. The hypothesis `1 < Re s` cannot be weakened to
  `1 ≤ Re s`.
* `boseIntegral_three_halves_mutant_fails`: the mutant `Γ(3/2) = 1`, i.e.
  `∫ √t/(eᵗ − 1) = ζ(3/2)`, is false (it would force `π = 4`).

## What is not proved

* The physics-to-integral step is cited, not derived: the photon density of states
  (two polarizations, `4πp² dp/h³`), the phonon density of states of the Debye model with
  its factor `9`, the radiance-to-flux factor `π` in Stefan–Boltzmann, and the
  thermodynamic limit that replaces a sum over modes by an integral. Each physical
  quantity below is defined as (cited prefactor) × (integral), and only the integral is
  evaluated in the kernel.
* The Debye statement is the `T → 0` limit (upper cutoff `Θ_D/T → ∞`); the Debye function
  with a finite cutoff is not treated.
* The condensation criterion `n λ_T³ = (2/√π) ∫ √t/(eᵗ − 1)` at zero chemical potential is
  cited; what is derived is that the integral equals `ζ(3/2)`.
* The η₁₀ coefficient uses `m_p` as the mass per baryon and the Friedmann critical density
  `3H²/(8πG)`, both cited conventions. The `0.17–0.18 %` gap to `273.9` is reported, not
  explained (the cited value may rest on a different mass per baryon or temperature).
* `G` (`6.67430×10⁻¹¹`) and `m_p` (`1.67262192595×10⁻²⁷ kg`) are cited CODATA 2022 central
  values, used without their uncertainties. They are tied to the tree's own records rather
  than standing alone: `gravitationalConstant_eq_record` (exact equality with
  `gravitational_constant_scaled.value × 10⁻¹¹`) and `protonMass_matches_record` (within
  `10⁻⁸ MeV` of `proton_mass_mev.value` after the exact SI conversion).

This module adds no `@experiment` entry, no `Measurement`, and no `TestablePrediction`
instance, and it edits no existing declaration.

Provenance: session 1062, task `claude-bose-einstein-integrals-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.BoseEinsteinIntegrals

open Set MeasureTheory

/-! ## The Bose–Einstein Mellin transform -/

/-- **Geometric expansion of the Bose–Einstein occupation**, for every `t > 0`:
`Σ_{n ≥ 0} e^{−(n+1)t} = 1/(eᵗ − 1)`. -/
theorem boseOccupation_hasSum {t : ℝ} (ht : 0 < t) :
    HasSum (fun n : ℕ => Real.exp (-((n : ℝ) + 1) * t)) (1 / (Real.exp t - 1)) := by
  have hr0 : 0 ≤ Real.exp (-t) := (Real.exp_pos _).le
  have hr1 : Real.exp (-t) < 1 := Real.exp_lt_one_iff.mpr (by linarith)
  have h := (hasSum_geometric_of_lt_one hr0 hr1).mul_left (Real.exp (-t))
  have key : ∀ n : ℕ, Real.exp (-t) * Real.exp (-t) ^ n = Real.exp (-((n : ℝ) + 1) * t) := by
    intro n
    rw [← Real.exp_nat_mul, ← Real.exp_add]
    congr 1
    ring
  have he : 1 < Real.exp t := Real.one_lt_exp_iff.mpr ht
  have hval : Real.exp (-t) * (1 - Real.exp (-t))⁻¹ = 1 / (Real.exp t - 1) := by
    rw [Real.exp_neg]
    have h1 : Real.exp t - 1 ≠ 0 := by linarith
    have h2 : Real.exp t ≠ 0 := (Real.exp_pos t).ne'
    field_simp
  rw [← hval]
  simpa only [key] using h

/-- **The Bose–Einstein integral is `Γ(s) ζ(s)`.** For every complex `s` with `1 < Re s`,
`∫₀^∞ t^(s−1)/(eᵗ − 1) dt = Γ(s) ζ(s)`, stated as Mathlib's `mellin` of the occupation
`1/(eᵗ − 1)` (viewed in `ℂ`), with Mathlib's `Complex.Gamma` and `riemannZeta`. Proof:
`hasSum_mellin` with `a n = 1`, `p n = n + 1`, the expansion `boseOccupation_hasSum`, and
`zeta_eq_tsum_one_div_nat_add_one_cpow`. The hypothesis `1 < Re s` is needed:
`boseIntegral_eq_fails_at_one`. -/
theorem boseIntegral_eq {s : ℂ} (hs : 1 < s.re) :
    mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) s =
      Complex.Gamma s * riemannZeta s := by
  have hsum : Summable fun n : ℕ => ‖(1 : ℂ)‖ / ((n : ℝ) + 1) ^ s.re := by
    simp only [norm_one]
    have h := (summable_nat_add_iff 1).mpr (Real.summable_one_div_nat_rpow.mpr hs)
    refine h.congr (fun n => ?_)
    push_cast
    rfl
  have hF : ∀ t ∈ Ioi (0 : ℝ), HasSum
      (fun n : ℕ => (1 : ℂ) * ((Real.exp (-((n : ℝ) + 1) * t) : ℝ) : ℂ))
      (((1 / (Real.exp t - 1) : ℝ) : ℂ)) := by
    intro t ht
    simp only [one_mul]
    exact_mod_cast (boseOccupation_hasSum ht)
  have h := hasSum_mellin (a := fun _ : ℕ => (1 : ℂ)) (p := fun n : ℕ => (n : ℝ) + 1)
    (F := fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) (s := s)
    (fun n => Or.inr (by positivity)) (by linarith) hF hsum
  rw [zeta_eq_tsum_one_div_nat_add_one_cpow hs, ← h.tsum_eq, ← tsum_mul_left]
  congr 1
  funext n
  push_cast
  ring

/-! ## Real arguments -/

/-- The real series `Σ_{n ≥ 0} 1/(n+1)^σ`. It equals `ζ(σ)` for real `σ > 1`
(`riemannZeta_ofReal_eq`). For `σ ≤ 1` the series diverges and the `tsum` is `0` by
convention, which is not `ζ(σ)` (for example `ζ(0) = −1/2`); every use below assumes
`1 < σ`. -/
noncomputable def realZeta (σ : ℝ) : ℝ := ∑' n : ℕ, 1 / ((n : ℝ) + 1) ^ σ

theorem realZeta_summable {σ : ℝ} (hσ : 1 < σ) :
    Summable fun n : ℕ => 1 / ((n : ℝ) + 1) ^ σ := by
  have h := (summable_nat_add_iff 1).mpr (Real.summable_one_div_nat_rpow.mpr hσ)
  refine h.congr (fun n => ?_)
  push_cast
  rfl

theorem realZeta_pos {σ : ℝ} (hσ : 1 < σ) : 0 < realZeta σ :=
  (realZeta_summable hσ).tsum_pos (fun n => by positivity) 0 (by norm_num)

/-- For real `σ > 1`, Mathlib's `riemannZeta σ` is the real series `realZeta σ`. -/
theorem riemannZeta_ofReal_eq {σ : ℝ} (hσ : 1 < σ) :
    riemannZeta (σ : ℂ) = (realZeta σ : ℂ) := by
  rw [zeta_eq_tsum_one_div_nat_add_one_cpow (by simpa using hσ), realZeta, Complex.ofReal_tsum]
  congr 1
  funext n
  have hx : (0 : ℝ) ≤ (n : ℝ) + 1 := by positivity
  rw [Complex.ofReal_div, Complex.ofReal_one, Complex.ofReal_cpow hx]
  push_cast
  rfl

/-- The Mellin transform of a real function at a real point is the real integral
`∫_{(0,∞)} t^(σ−1) f(t) dt`, cast to `ℂ`. No integrability hypothesis is needed: both
sides follow the same Bochner convention. -/
theorem mellin_ofReal_eq (f : ℝ → ℝ) (σ : ℝ) :
    mellin (fun t => (f t : ℂ)) (σ : ℂ) = ((∫ t in Ioi 0, t ^ (σ - 1) * f t : ℝ) : ℂ) := by
  rw [mellin, ← integral_complex_ofReal]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t ht => ?_)
  simp only [smul_eq_mul]
  rw [Complex.ofReal_mul, Complex.ofReal_cpow (le_of_lt ht)]
  push_cast
  rfl

/-- **Real form of the Bose–Einstein integral**, for every real `σ > 1`:
`∫_{(0,∞)} t^(σ−1)/(eᵗ − 1) dt = Γ(σ) · Σ_{n≥1} n^{−σ}`. -/
theorem boseIntegral_real {σ : ℝ} (hσ : 1 < σ) :
    ∫ t in Ioi 0, t ^ (σ - 1) / (Real.exp t - 1) = Real.Gamma σ * realZeta σ := by
  have h := boseIntegral_eq (s := (σ : ℂ)) (by simpa using hσ)
  have h2 : mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) (σ : ℂ) =
      ((∫ t in Ioi 0, t ^ (σ - 1) * (1 / (Real.exp t - 1)) : ℝ) : ℂ) :=
    mellin_ofReal_eq (fun t => 1 / (Real.exp t - 1)) σ
  rw [h2, Complex.Gamma_ofReal, riemannZeta_ofReal_eq hσ] at h
  have h' : ∫ t in Ioi 0, t ^ (σ - 1) * (1 / (Real.exp t - 1)) = Real.Gamma σ * realZeta σ := by
    exact_mod_cast h
  simpa only [mul_one_div] using h'

/-- **Convergence:** for every real `σ > 1` the integrand `t^(σ−1)/(eᵗ − 1)` is integrable on
`(0, ∞)`. (Its integral is the nonzero `Γ(σ) ζ(σ)`, and a non-integrable function has
Bochner integral `0`.) -/
theorem boseIntegrand_integrableOn {σ : ℝ} (hσ : 1 < σ) :
    IntegrableOn (fun t => t ^ (σ - 1) / (Real.exp t - 1)) (Ioi 0) := by
  apply Integrable.of_integral_ne_zero
  rw [boseIntegral_real hσ]
  exact (mul_pos (Real.Gamma_pos_of_pos (by linarith)) (realZeta_pos hσ)).ne'

/-! ## Gamma values used below -/

/-- `Γ(3/2) = √π/2`, from `Γ(s+1) = sΓ(s)` and Mathlib's `Γ(1/2) = √π`. -/
theorem gamma_three_halves : Real.Gamma (3 / 2) = Real.sqrt Real.pi / 2 := by
  rw [show (3 / 2 : ℝ) = 1 / 2 + 1 by norm_num, Real.Gamma_add_one (by norm_num),
    Real.Gamma_one_half_eq]
  ring

theorem gamma_three : Real.Gamma 3 = 2 := by
  rw [show (3 : ℝ) = (2 : ℕ) + 1 by norm_num, Real.Gamma_nat_eq_factorial]
  norm_num [Nat.factorial]

theorem gamma_four : Real.Gamma 4 = 6 := by
  rw [show (4 : ℝ) = (3 : ℕ) + 1 by norm_num, Real.Gamma_nat_eq_factorial]
  norm_num [Nat.factorial]

theorem gamma_five : Real.Gamma 5 = 24 := by
  rw [show (5 : ℝ) = (4 : ℕ) + 1 by norm_num, Real.Gamma_nat_eq_factorial]
  norm_num [Nat.factorial]

/-! ## `s = 3/2`: the `ζ(3/2)` of Bose–Einstein condensation -/

/-- `realZeta (3/2)` is the in-tree `HeliumIdealBoseMiss.zetaThreeHalves`. -/
theorem realZeta_three_halves : realZeta (3 / 2) = HeliumIdealBoseMiss.zetaThreeHalves := by
  rw [realZeta, HeliumIdealBoseMiss.zetaThreeHalves]
  congr 1
  funext n
  rw [HeliumIdealBoseMiss.zetaTerm_eq_rpow]

/-- **The Bose integral at `s = 3/2`:** `∫₀^∞ √t/(eᵗ − 1) dt = (√π/2) · ζ(3/2)`, with `ζ(3/2)`
the in-tree `HeliumIdealBoseMiss.zetaThreeHalves` (= Mathlib's `riemannZeta (3/2)` by
`HeliumIdealBoseMiss.riemannZeta_three_halves`). -/
theorem boseIntegral_three_halves :
    ∫ t in Ioi 0, Real.sqrt t / (Real.exp t - 1) =
      Real.sqrt Real.pi / 2 * HeliumIdealBoseMiss.zetaThreeHalves := by
  rw [← gamma_three_halves, ← realZeta_three_halves, ← boseIntegral_real (by norm_num)]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [Real.sqrt_eq_rpow]
  norm_num

/-- The critical phase-space density of the ideal Bose gas at zero chemical potential,
written as the integral `g_{3/2}(1) = (2/√π) ∫₀^∞ √t/(eᵗ − 1) dt`. That this integral is the
critical value of `n λ_T³` (density of states and thermodynamic limit) is cited. -/
noncomputable def boseCriticalPhaseSpaceDensity : ℝ :=
  2 / Real.sqrt Real.pi * ∫ t in Ioi 0, Real.sqrt t / (Real.exp t - 1)

/-- **The cited constant is the integral:** `(2/√π) ∫ √t/(eᵗ − 1) = ζ(3/2)`. -/
theorem boseCriticalPhaseSpaceDensity_eq :
    boseCriticalPhaseSpaceDensity = HeliumIdealBoseMiss.zetaThreeHalves := by
  rw [boseCriticalPhaseSpaceDensity, boseIntegral_three_halves]
  have : 0 < Real.sqrt Real.pi := Real.sqrt_pos.mpr Real.pi_pos
  field_simp

/-- `HeliumIdealBoseMiss.idealBoseTc_iff_degeneracy` with the integral in place of `ζ(3/2)`:
for positive `k_B`, `m`, `n`, `T` (and every `h`),
`n² (λ_T²)³ = ((2/√π) ∫ √t/(eᵗ − 1))²` holds exactly at `T = idealBoseTc h k_B m n`. The
criterion itself (that the integral is the critical phase-space density) is cited. -/
theorem idealBoseTc_iff_integral_degeneracy {h kB m n T : ℝ} (hk : 0 < kB) (hm : 0 < m)
    (hn : 0 < n) (hT : 0 < T) :
    n ^ 2 * (cm_classics_w5_thermalDeBroglieSq h m kB T) ^ 3 =
        boseCriticalPhaseSpaceDensity ^ 2 ↔
      T = HeliumIdealBoseMiss.idealBoseTc h kB m n := by
  rw [boseCriticalPhaseSpaceDensity_eq]
  exact HeliumIdealBoseMiss.idealBoseTc_iff_degeneracy hk hm hn hT

/-- **Decimal bracket** `2.3145 < ∫ √t/(eᵗ − 1) < 2.3156` (true value `2.31516`), from
`1.7724 < √π < 1.7725` and `HeliumIdealBoseMiss.zetaThreeHalves_bracket`. -/
theorem boseIntegral_three_halves_bracket :
    (23145 / 10 ^ 4 : ℝ) < ∫ t in Ioi 0, Real.sqrt t / (Real.exp t - 1) ∧
      ∫ t in Ioi 0, Real.sqrt t / (Real.exp t - 1) < 23156 / 10 ^ 4 := by
  rw [boseIntegral_three_halves]
  have hp1 := HeliumIdealBoseMiss.rat_lt_pi
  have hp2 := HeliumIdealBoseMiss.pi_lt_rat
  have hs1 : (17724 / 10 ^ 4 : ℝ) < Real.sqrt Real.pi :=
    (Real.lt_sqrt (by norm_num)).mpr (by norm_num at hp1 ⊢; linarith)
  have hs2 : Real.sqrt Real.pi < 17725 / 10 ^ 4 :=
    (Real.sqrt_lt' (by norm_num)).mpr (by norm_num at hp2 ⊢; linarith)
  obtain ⟨hz1, hz2⟩ := HeliumIdealBoseMiss.zetaThreeHalves_bracket
  have hz0 : 0 < HeliumIdealBoseMiss.zetaThreeHalves := HeliumIdealBoseMiss.zetaThreeHalves_pos
  constructor
  · calc (23145 / 10 ^ 4 : ℝ) < 17724 / 10 ^ 4 / 2 * (26118 / 10 ^ 4) := by norm_num
      _ < Real.sqrt Real.pi / 2 * HeliumIdealBoseMiss.zetaThreeHalves := by gcongr
  · calc Real.sqrt Real.pi / 2 * HeliumIdealBoseMiss.zetaThreeHalves
        < 17725 / 10 ^ 4 / 2 * (26127 / 10 ^ 4) := by gcongr
      _ < 23156 / 10 ^ 4 := by norm_num

/-! ## `s = 3` and `s = 4`: photon number and Planck -/

/-- `realZeta 3` is the in-tree Apéry constant `QEDTwoLoop.aperyConstant = Σ 1/(n+1)³`. -/
theorem realZeta_three : realZeta 3 = QEDTwoLoop.aperyConstant := by
  rw [realZeta, QEDTwoLoop.aperyConstant]
  congr 1
  funext n
  rw [show (3 : ℝ) = ((3 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]

/-- `realZeta 4 = π⁴/90`, from Mathlib's `riemannZeta_four`. -/
theorem realZeta_four : realZeta 4 = Real.pi ^ 4 / 90 := by
  have h := riemannZeta_ofReal_eq (σ := 4) (by norm_num)
  push_cast at h
  rw [riemannZeta_four] at h
  exact_mod_cast h.symm

/-- **Photon-number integral:** `∫₀^∞ t²/(eᵗ − 1) dt = Γ(3) ζ(3) = 2 ζ(3)`. -/
theorem photonNumberIntegral :
    ∫ t in Ioi 0, t ^ 2 / (Real.exp t - 1) = 2 * QEDTwoLoop.aperyConstant := by
  rw [← gamma_three, ← realZeta_three, ← boseIntegral_real (by norm_num)]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [show (3 : ℝ) - 1 = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]

/-- **Planck integral:** `∫₀^∞ t³/(eᵗ − 1) dt = Γ(4) ζ(4) = 6 · π⁴/90 = π⁴/15`. -/
theorem planckIntegral :
    ∫ t in Ioi 0, t ^ 3 / (Real.exp t - 1) = Real.pi ^ 4 / 15 := by
  rw [show Real.pi ^ 4 / 15 = 6 * (Real.pi ^ 4 / 90) by ring, ← gamma_four, ← realZeta_four,
    ← boseIntegral_real (by norm_num)]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [show (4 : ℝ) - 1 = ((3 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]

/-! ## The Debye kernel `eᵗ/(eᵗ − 1)²` -/

/-- **Expansion of the Debye kernel**, for every `t > 0`:
`Σ_{n ≥ 0} n e^{−nt} = eᵗ/(eᵗ − 1)²`. -/
theorem debyeKernel_hasSum {t : ℝ} (ht : 0 < t) :
    HasSum (fun n : ℕ => (n : ℝ) * Real.exp (-(n : ℝ) * t))
      (Real.exp t / (Real.exp t - 1) ^ 2) := by
  have hr : ‖Real.exp (-t)‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
    exact Real.exp_lt_one_iff.mpr (by linarith)
  have h := hasSum_coe_mul_geometric_of_norm_lt_one hr
  have key : ∀ n : ℕ, (n : ℝ) * Real.exp (-t) ^ n = (n : ℝ) * Real.exp (-(n : ℝ) * t) := by
    intro n
    rw [← Real.exp_nat_mul]
    congr 2
    ring
  have he : 1 < Real.exp t := Real.one_lt_exp_iff.mpr ht
  have hval : Real.exp (-t) / (1 - Real.exp (-t)) ^ 2 = Real.exp t / (Real.exp t - 1) ^ 2 := by
    rw [Real.exp_neg]
    have h1 : Real.exp t - 1 ≠ 0 := by linarith
    have h2 : Real.exp t ≠ 0 := (Real.exp_pos t).ne'
    field_simp
  rw [← hval]
  simpa only [key] using h

/-- **The Debye-kernel Mellin transform is `Γ(s) ζ(s − 1)`**, for every complex `s` with
`2 < Re s`: `∫₀^∞ t^(s−1) eᵗ/(eᵗ − 1)² dt = Γ(s) ζ(s − 1)`. Proof: `hasSum_mellin` with
`a n = n`, `p n = n` (the `n = 0` term has `a 0 = 0`), `debyeKernel_hasSum`, `n/n^s = 1/n^(s−1)`,
and `zeta_eq_tsum_one_div_nat_cpow`. -/
theorem debyeIntegral_eq {s : ℂ} (hs : 2 < s.re) :
    mellin (fun t : ℝ => ((Real.exp t / (Real.exp t - 1) ^ 2 : ℝ) : ℂ)) s =
      Complex.Gamma s * riemannZeta (s - 1) := by
  have hsum : Summable fun n : ℕ => ‖(n : ℂ)‖ / (n : ℝ) ^ s.re := by
    have h := Real.summable_one_div_nat_rpow.mpr (show 1 < s.re - 1 by linarith)
    refine h.congr (fun n => ?_)
    rw [Complex.norm_natCast]
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp [Real.zero_rpow (show s.re - 1 ≠ 0 by linarith)]
    · have hn' : (0 : ℝ) < n := by exact_mod_cast hn
      rw [Real.rpow_sub hn', Real.rpow_one]
      have : (0 : ℝ) < (n : ℝ) ^ s.re := Real.rpow_pos_of_pos hn' _
      field_simp
  have hp : ∀ n : ℕ, (n : ℂ) = 0 ∨ 0 < (n : ℝ) := by
    intro n
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · left; simp
    · right; exact_mod_cast hn
  have hF : ∀ t ∈ Ioi (0 : ℝ), HasSum
      (fun n : ℕ => (n : ℂ) * ((Real.exp (-((n : ℕ) : ℝ) * t) : ℝ) : ℂ))
      (((Real.exp t / (Real.exp t - 1) ^ 2 : ℝ) : ℂ)) := by
    intro t ht
    exact_mod_cast (debyeKernel_hasSum ht)
  have h := hasSum_mellin (a := fun n : ℕ => (n : ℂ)) (p := fun n : ℕ => (n : ℝ))
    (F := fun t : ℝ => ((Real.exp t / (Real.exp t - 1) ^ 2 : ℝ) : ℂ)) (s := s) hp
    (by linarith) hF hsum
  have hs1 : 1 < (s - 1).re := by simp; linarith
  rw [zeta_eq_tsum_one_div_nat_cpow hs1, ← h.tsum_eq, ← tsum_mul_left]
  congr 1
  funext n
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · have hs0 : s - 1 ≠ 0 := by
      intro h0; have := congrArg Complex.re h0; simp at this; linarith
    simp [Complex.zero_cpow hs0]
  · have hn' : (n : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
    have hns : (n : ℂ) ^ s ≠ 0 := by
      rw [Ne, Complex.cpow_eq_zero_iff]; tauto
    push_cast
    rw [Complex.cpow_sub _ _ hn', Complex.cpow_one]
    field_simp

/-- **Integration by parts, read off the closed forms:** for `2 < Re s`, the Debye-kernel
transform at `s` is `(s − 1)` times the Bose transform at `s − 1`, by `Γ(s) = (s−1)Γ(s−1)`. -/
theorem debyeIntegral_eq_mul_boseIntegral {s : ℂ} (hs : 2 < s.re) :
    mellin (fun t : ℝ => ((Real.exp t / (Real.exp t - 1) ^ 2 : ℝ) : ℂ)) s =
      (s - 1) * mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) (s - 1) := by
  have hs1 : 1 < (s - 1).re := by simp; linarith
  have hs0 : s - 1 ≠ 0 := by
    intro h0; have := congrArg Complex.re h0; simp at this; linarith
  rw [debyeIntegral_eq hs, boseIntegral_eq hs1]
  conv_lhs => rw [show s = s - 1 + 1 by ring, Complex.Gamma_add_one _ hs0]
  ring_nf

/-- **Debye integral:** `∫₀^∞ t⁴eᵗ/(eᵗ − 1)² dt = Γ(5) ζ(4) = 24 · π⁴/90 = 4π⁴/15`. -/
theorem debyeIntegral :
    ∫ t in Ioi 0, t ^ 4 * Real.exp t / (Real.exp t - 1) ^ 2 = 4 * Real.pi ^ 4 / 15 := by
  have h := debyeIntegral_eq (s := ((5 : ℝ) : ℂ)) (by simp; norm_num)
  have h2 : mellin (fun t : ℝ => ((Real.exp t / (Real.exp t - 1) ^ 2 : ℝ) : ℂ)) ((5 : ℝ) : ℂ) =
      ((∫ t in Ioi 0, t ^ ((5 : ℝ) - 1) * (Real.exp t / (Real.exp t - 1) ^ 2) : ℝ) : ℂ) :=
    mellin_ofReal_eq (fun t => Real.exp t / (Real.exp t - 1) ^ 2) 5
  rw [h2, Complex.Gamma_ofReal, gamma_five, show ((5 : ℝ) : ℂ) - 1 = 4 by push_cast; norm_num,
    riemannZeta_four] at h
  have h' : ∫ t in Ioi 0, t ^ ((5 : ℝ) - 1) * (Real.exp t / (Real.exp t - 1) ^ 2) =
      24 * (Real.pi ^ 4 / 90) := by
    exact_mod_cast h
  rw [show 4 * Real.pi ^ 4 / 15 = 24 * (Real.pi ^ 4 / 90) by ring, ← h']
  refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [show (5 : ℝ) - 1 = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  ring

/-- The two routes agree with integration by parts: the Debye integral is `4 ×` the Planck
integral (`4π⁴/15 = 4 · π⁴/15`). -/
theorem debyeIntegral_eq_four_planckIntegral :
    ∫ t in Ioi 0, t ^ 4 * Real.exp t / (Real.exp t - 1) ^ 2 =
      4 * ∫ t in Ioi 0, t ^ 3 / (Real.exp t - 1) := by
  rw [debyeIntegral, planckIntegral]
  ring

/-- **The Debye `T³` prefactor:** `9 × ∫₀^∞ t⁴eᵗ/(eᵗ − 1)² dt = 12π⁴/5`. The factor `9` (three
acoustic branches normalised to `3N` modes below the Debye cutoff) and the `T → 0` limit are
cited. -/
theorem debye_lowT_prefactor :
    9 * ∫ t in Ioi 0, t ^ 4 * Real.exp t / (Real.exp t - 1) ^ 2 = 12 * Real.pi ^ 4 / 5 := by
  rw [debyeIntegral]
  ring

/-- **The `12/5` of `cm_classics_w5_debyeT3Factor` follows from the integral, given the cited
Debye factor `9`:** for all rationals `T`, `Θ_D`,
`9 · (∫ t⁴eᵗ/(eᵗ − 1)²) · (T/Θ_D)³ = π⁴ · cm_classics_w5_debyeT3Factor T Θ_D`, i.e. the stated
literal `12/5` in `C_V/(N k_B π⁴) = (12/5)(T/Θ_D)³` equals `9 · (4π⁴/15)/π⁴`. -/
theorem debye_lowT_matches_debyeT3Factor (T thetaD : ℚ) :
    9 * (∫ t in Ioi 0, t ^ 4 * Real.exp t / (Real.exp t - 1) ^ 2) * ((T : ℝ) / thetaD) ^ 3 =
      Real.pi ^ 4 * ((cm_classics_w5_debyeT3Factor T thetaD : ℚ) : ℝ) := by
  rw [debye_lowT_prefactor, cm_classics_w5_debyeT3Factor]
  push_cast
  ring

/-! ## The CMB photon number density -/

/-- Speed of light `c = 299792458 m/s`, exact in the SI. -/
noncomputable def speedOfLight : ℝ := 299792458

/-- **Photon number density** of blackbody radiation at temperature `T` (in m⁻³):
`n_γ(T) = (1/π²) (k_B T/(ħc))³ ∫₀^∞ t²/(eᵗ − 1) dt`, with `ħ = h/(2π)` and SI-exact `h`, `k_B`,
`c` (`HeliumIdealBoseMiss.planckSI`, `HeliumIdealBoseMiss.boltzmannSI`, `speedOfLight`). The
prefactor (two polarizations times the mode density `4πp² dp/h³`, and the thermodynamic limit)
is cited; the integral is evaluated by `photonNumberIntegral`. -/
noncomputable def photonNumberDensity (T : ℝ) : ℝ :=
  1 / Real.pi ^ 2 *
      (HeliumIdealBoseMiss.boltzmannSI * T /
        (HeliumIdealBoseMiss.planckSI / (2 * Real.pi) * speedOfLight)) ^ 3 *
    ∫ t in Ioi 0, t ^ 2 / (Real.exp t - 1)

/-- **Closed form**, for every `T`: `n_γ(T) = (2ζ(3)/π²)(k_B T/ħc)³ = 16π ζ(3) (k_B T/(hc))³`. -/
theorem photonNumberDensity_eq (T : ℝ) :
    photonNumberDensity T =
      16 * Real.pi * QEDTwoLoop.aperyConstant *
        (HeliumIdealBoseMiss.boltzmannSI * T / (HeliumIdealBoseMiss.planckSI * speedOfLight)) ^ 3 := by
  rw [photonNumberDensity, photonNumberIntegral]
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  have hh : HeliumIdealBoseMiss.planckSI ≠ 0 := by unfold HeliumIdealBoseMiss.planckSI; norm_num
  have hc : speedOfLight ≠ 0 := by unfold speedOfLight; norm_num
  field_simp
  ring

/-- The density in cm⁻³ as an explicit coefficient times `π ζ(3) T³`. -/
theorem photonNumberDensity_cm3_eq (T : ℝ) :
    photonNumberDensity T / 10 ^ 6 =
      16 * (HeliumIdealBoseMiss.boltzmannSI / (HeliumIdealBoseMiss.planckSI * speedOfLight)) ^ 3 /
          10 ^ 6 * (Real.pi * QEDTwoLoop.aperyConstant * T ^ 3) := by
  rw [photonNumberDensity_eq]
  ring

/-- **The CMB photon density over the cited temperature interval:** for every `T` in
`cmb_temperature.interval = [2.7249, 2.7261] K` (Fixsen 2009),
`n_γ(T) ∈ [410.4, 411.1] cm⁻³` (numerically `410.456` and `410.998` at the endpoints; the kernel
proves the stated bracket). -/
theorem photonNumberDensity_cmb_bracket :
    ∀ T ∈ cmb_temperature.interval,
      photonNumberDensity T / 10 ^ 6 ∈ Set.Icc (4104 / 10 : ℝ) (4111 / 10) := by
  intro T hT
  simp only [Measurement.interval, cmb_temperature, Set.mem_Icc] at hT
  norm_num at hT
  obtain ⟨hT1, hT2⟩ := hT
  rw [photonNumberDensity_cm3_eq]
  obtain ⟨hz1, hz2⟩ := QEDTwoLoop.aperyConstant_bracket
  have hp1 := HeliumIdealBoseMiss.rat_lt_pi
  have hp2 := HeliumIdealBoseMiss.pi_lt_rat
  have hT0 : 0 ≤ T := by linarith
  have hy1 : (27249 / 10000 : ℝ) ^ 3 ≤ T ^ 3 := pow_le_pow_left₀ (by norm_num) (by linarith) 3
  have hy2 : T ^ 3 ≤ (27261 / 10000 : ℝ) ^ 3 := pow_le_pow_left₀ hT0 (by linarith) 3
  have hx1 : (3141592 / 10 ^ 6 : ℝ) * (120205687 / 10 ^ 8) ≤
      Real.pi * QEDTwoLoop.aperyConstant :=
    mul_le_mul hp1.le hz1.le (by norm_num) Real.pi_pos.le
  have hx2 : Real.pi * QEDTwoLoop.aperyConstant ≤ (3141593 / 10 ^ 6) * (120205692 / 10 ^ 8) :=
    mul_le_mul hp2.le hz2.le (by linarith) (by norm_num)
  have hP1 := mul_le_mul hx1 hy1 (by positivity) (by positivity)
  have hP2 := mul_le_mul hx2 hy2 (by positivity) (by positivity)
  unfold HeliumIdealBoseMiss.boltzmannSI HeliumIdealBoseMiss.planckSI speedOfLight
  constructor
  · calc (4104 / 10 : ℝ) ≤ 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 /
          10 ^ 6 * ((3141592 / 10 ^ 6 : ℝ) * (120205687 / 10 ^ 8) * (27249 / 10000 : ℝ) ^ 3) := by
          norm_num
      _ ≤ _ := by gcongr
  · calc 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 / 10 ^ 6 *
          (Real.pi * QEDTwoLoop.aperyConstant * T ^ 3)
        ≤ 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 / 10 ^ 6 *
          ((3141593 / 10 ^ 6 : ℝ) * (120205692 / 10 ^ 8) * (27261 / 10000 : ℝ) ^ 3) := by
          gcongr
      _ ≤ 4111 / 10 := by norm_num

/-- At the central `cmb_temperature.value = 2.7255 K`, `n_γ ∈ (410.72, 410.73) cm⁻³`. -/
theorem photonNumberDensity_cmb_central :
    photonNumberDensity (cmb_temperature.value : ℝ) / 10 ^ 6 ∈
      Set.Ioo (41072 / 100 : ℝ) (41073 / 100) := by
  have hv : ((cmb_temperature.value : ℚ) : ℝ) = 27255 / 10000 := by
    norm_num [cmb_temperature]
  rw [hv, photonNumberDensity_cm3_eq]
  obtain ⟨hz1, hz2⟩ := QEDTwoLoop.aperyConstant_bracket
  have hp1 := HeliumIdealBoseMiss.rat_lt_pi
  have hp2 := HeliumIdealBoseMiss.pi_lt_rat
  have hx1 : (3141592 / 10 ^ 6 : ℝ) * (120205687 / 10 ^ 8) <
      Real.pi * QEDTwoLoop.aperyConstant :=
    mul_lt_mul'' hp1 hz1 (by norm_num) (by norm_num)
  have hx2 : Real.pi * QEDTwoLoop.aperyConstant < (3141593 / 10 ^ 6) * (120205692 / 10 ^ 8) :=
    mul_lt_mul'' hp2 hz2 Real.pi_pos.le (by linarith)
  unfold HeliumIdealBoseMiss.boltzmannSI HeliumIdealBoseMiss.planckSI speedOfLight
  constructor
  · calc (41072 / 100 : ℝ) < 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 /
          10 ^ 6 * ((3141592 / 10 ^ 6 : ℝ) * (120205687 / 10 ^ 8) * (27255 / 10000 : ℝ) ^ 3) := by
          norm_num
      _ < _ := by gcongr
  · calc 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 / 10 ^ 6 *
          (Real.pi * QEDTwoLoop.aperyConstant * (27255 / 10000) ^ 3)
        < 16 * (1380649 / 10 ^ 29 / (662607015 / 10 ^ 42 * 299792458)) ^ 3 / 10 ^ 6 *
          ((3141593 / 10 ^ 6 : ℝ) * (120205692 / 10 ^ 8) * (27255 / 10000 : ℝ) ^ 3) := by
          gcongr
      _ < 41073 / 100 := by norm_num

/-! ## The Stefan–Boltzmann constant -/

/-- **Stefan–Boltzmann constant** in W m⁻² K⁻⁴:
`σ = (2π k_B⁴/(h³c²)) ∫₀^∞ t³/(eᵗ − 1) dt`, with SI-exact `h`, `k_B`, `c`. The prefactor (Planck's
spectral radiance and the radiance-to-flux factor `π`) is cited; the integral is evaluated by
`planckIntegral`. -/
noncomputable def stefanBoltzmann : ℝ :=
  2 * Real.pi * HeliumIdealBoseMiss.boltzmannSI ^ 4 /
      (HeliumIdealBoseMiss.planckSI ^ 3 * speedOfLight ^ 2) *
    ∫ t in Ioi 0, t ^ 3 / (Real.exp t - 1)

/-- **Closed form:** `σ = 2π⁵ k_B⁴/(15 h³ c²)`. -/
theorem stefanBoltzmann_eq :
    stefanBoltzmann =
      2 * Real.pi ^ 5 * HeliumIdealBoseMiss.boltzmannSI ^ 4 /
        (15 * HeliumIdealBoseMiss.planckSI ^ 3 * speedOfLight ^ 2) := by
  rw [stefanBoltzmann, planckIntegral]
  have hh : HeliumIdealBoseMiss.planckSI ≠ 0 := by unfold HeliumIdealBoseMiss.planckSI; norm_num
  have hc : speedOfLight ≠ 0 := by unfold speedOfLight; norm_num
  field_simp

/-- **Decimal bracket** `5.670374419×10⁻⁸ < σ < 5.670374420×10⁻⁸ W m⁻² K⁻⁴` (value
`5.6703744191844…×10⁻⁸`), from Mathlib's twenty-digit bounds on `π`. The CODATA 2018 listing
`5.670374419…×10⁻⁸` is the same truncation. -/
theorem stefanBoltzmann_bracket :
    (5670374419 / 10 ^ 17 : ℝ) < stefanBoltzmann ∧ stefanBoltzmann < 5670374420 / 10 ^ 17 := by
  rw [stefanBoltzmann_eq]
  have hp1 : (314159265358979323846 / 10 ^ 20 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20; norm_num at this ⊢; linarith
  have hp2 : Real.pi < 314159265358979323847 / 10 ^ 20 := by
    have := Real.pi_lt_d20; norm_num at this ⊢; linarith
  have h5a : (314159265358979323846 / 10 ^ 20 : ℝ) ^ 5 < Real.pi ^ 5 :=
    pow_lt_pow_left₀ hp1 (by norm_num) (by norm_num)
  have h5b : Real.pi ^ 5 < (314159265358979323847 / 10 ^ 20 : ℝ) ^ 5 :=
    pow_lt_pow_left₀ hp2 Real.pi_pos.le (by norm_num)
  unfold HeliumIdealBoseMiss.boltzmannSI HeliumIdealBoseMiss.planckSI speedOfLight
  constructor
  · calc (5670374419 / 10 ^ 17 : ℝ) < 2 * (314159265358979323846 / 10 ^ 20 : ℝ) ^ 5 *
          (1380649 / 10 ^ 29) ^ 4 / (15 * (662607015 / 10 ^ 42) ^ 3 * 299792458 ^ 2) := by
          norm_num
      _ < _ := by gcongr
  · calc 2 * Real.pi ^ 5 * (1380649 / 10 ^ 29) ^ 4 / (15 * (662607015 / 10 ^ 42) ^ 3 * 299792458 ^ 2)
        < 2 * (314159265358979323847 / 10 ^ 20 : ℝ) ^ 5 *
          (1380649 / 10 ^ 29) ^ 4 / (15 * (662607015 / 10 ^ 42) ^ 3 * 299792458 ^ 2) := by
          gcongr
      _ < 5670374420 / 10 ^ 17 := by norm_num

/-! ## The η₁₀ coefficient -/

/-- Newtonian constant `G = 6.67430×10⁻¹¹ m³ kg⁻¹ s⁻²` (CODATA 2022 central value; cited,
uncertainty `0.00015×10⁻¹¹` not propagated). It is the in-tree record
`gravitational_constant_scaled` rescaled by `10⁻¹¹` (`gravitationalConstant_eq_record`). -/
noncomputable def gravitationalConstant : ℝ := 667430 / 10 ^ 16

/-- Proton mass `m_p = 1.67262192595×10⁻²⁷ kg` (CODATA 2022 central value; cited, uncertainty not
propagated). It is the same CODATA 2022 edition as the in-tree record `proton_mass_mev`
(`protonMass_matches_record`). -/
noncomputable def protonMass : ℝ := 167262192595 / 10 ^ 38

/-- **`G` is the tree's own record:** `gravitationalConstant` equals
`gravitational_constant_scaled.value × 10⁻¹¹` exactly (`FundamentalConstantsTest`, CODATA 2022
`6.67430`). A change to either literal breaks this equality. -/
theorem gravitationalConstant_eq_record :
    gravitationalConstant = (gravitational_constant_scaled.value : ℝ) / 10 ^ 11 := by
  unfold gravitationalConstant
  norm_num [gravitational_constant_scaled]

/-- **`m_p` agrees with the tree's own record:** converting `protonMass` to MeV with the exact
2019-SI `c` and `e = 1.602176634×10⁻¹⁹ C` (the value of the in-tree
`MuonicHydrogenProtonRadius.elementaryChargeSI`) lands within `10⁻⁸ MeV` of
`proton_mass_mev.value = 938.27208943 MeV` (`ParticleZooTest`, CODATA 2022), about `0.03 σ` of
that record's `±0.00000029 MeV`. The exact residual is `−1.74×10⁻⁹ MeV`, from the rounding of the
two printed values. The CODATA 2018 kg value `1.67262192369×10⁻²⁷` misses this window by
`1.27×10⁻⁶ MeV` (`4.4 σ`), so the theorem pins the edition. -/
theorem protonMass_matches_record :
    |protonMass * speedOfLight ^ 2 / (1602176634 / 10 ^ 28 * 10 ^ 6) -
        (proton_mass_mev.value : ℝ)| < 1 / 10 ^ 8 := by
  unfold protonMass speedOfLight
  rw [abs_lt]
  constructor <;> norm_num [proton_mass_mev]

/-- Astronomical unit `149597870700 m`, exact by IAU 2012 Resolution B2. -/
noncomputable def astronomicalUnit : ℝ := 149597870700

/-- Megaparsec in metres, with the parsec `648000/π au` (as stated in IAU 2015 Resolution B2). -/
noncomputable def megaparsec : ℝ := 10 ^ 6 * (648000 / Real.pi) * astronomicalUnit

/-- `H₁₀₀ = 100 km/s/Mpc` in s⁻¹. -/
noncomputable def hubble100 : ℝ := 10 ^ 5 / megaparsec

/-- Critical density per `h²`, `ρ_crit,100 = 3H₁₀₀²/(8πG)` in kg/m³ (Friedmann; cited). -/
noncomputable def criticalDensity100 : ℝ := 3 * hubble100 ^ 2 / (8 * Real.pi * gravitationalConstant)

/-- The coefficient `η₁₀/(Ω_b h²) = 10¹⁰ ρ_crit,100/(m_p n_γ(T))`, with `m_p` as the mass per
baryon (a cited convention). -/
noncomputable def eta10Coefficient (T : ℝ) : ℝ :=
  10 ^ 10 * criticalDensity100 / (protonMass * photonNumberDensity T)

/-- The `π`-free prefactor `3·10²⁰/(128 G (10⁶·648000 au)² m_p (k_B/(hc))³)`. -/
noncomputable def eta10Prefactor : ℝ :=
  3 * 10 ^ 20 / (128 * gravitationalConstant * (10 ^ 6 * 648000 * astronomicalUnit) ^ 2 *
    protonMass * (HeliumIdealBoseMiss.boltzmannSI / (HeliumIdealBoseMiss.planckSI * speedOfLight)) ^ 3)

/-- **Both `π`'s cancel:** for every `T ≠ 0`, `eta10Coefficient T = eta10Prefactor/(ζ(3) T³)`.
The `π²` from the IAU parsec in `H₁₀₀²` meets the `π` of `8πG` and the `π` of
`n_γ = 16π ζ(3)(k_BT/hc)³`. -/
theorem eta10Coefficient_eq {T : ℝ} (hT : T ≠ 0) :
    eta10Coefficient T = eta10Prefactor / (QEDTwoLoop.aperyConstant * T ^ 3) := by
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  have hz : QEDTwoLoop.aperyConstant ≠ 0 :=
    (lt_trans (by norm_num) QEDTwoLoop.aperyConstant_bracket.1).ne'
  rw [eta10Coefficient, criticalDensity100, hubble100, megaparsec, photonNumberDensity_eq,
    eta10Prefactor]
  unfold gravitationalConstant protonMass astronomicalUnit HeliumIdealBoseMiss.boltzmannSI
    HeliumIdealBoseMiss.planckSI speedOfLight
  field_simp
  ring

/-- **At the central CMB temperature** `2.7255 K`, the coefficient lies in `(273.41, 273.42)`
(numerically `273.4159`). -/
theorem eta10Coefficient_central_bracket :
    eta10Coefficient (cmb_temperature.value : ℝ) ∈ Set.Ioo (27341 / 100 : ℝ) (27342 / 100) := by
  have hv : ((cmb_temperature.value : ℚ) : ℝ) = 27255 / 10000 := by
    norm_num [cmb_temperature]
  rw [hv, eta10Coefficient_eq (by norm_num)]
  obtain ⟨hz1, hz2⟩ := QEDTwoLoop.aperyConstant_bracket
  have hz0 : 0 < QEDTwoLoop.aperyConstant := lt_trans (by norm_num) hz1
  unfold eta10Prefactor gravitationalConstant protonMass astronomicalUnit
    HeliumIdealBoseMiss.boltzmannSI HeliumIdealBoseMiss.planckSI speedOfLight
  constructor
  · rw [lt_div_iff₀ (by positivity)]
    calc (27341 / 100 : ℝ) * (QEDTwoLoop.aperyConstant * (27255 / 10000) ^ 3)
        < 27341 / 100 * (120205692 / 10 ^ 8 * (27255 / 10000) ^ 3) := by gcongr
      _ ≤ _ := by norm_num
  · rw [div_lt_iff₀ (by positivity)]
    calc _ ≤ (27342 / 100 : ℝ) * (120205687 / 10 ^ 8 * (27255 / 10000) ^ 3) := by norm_num
      _ < 27342 / 100 * (QEDTwoLoop.aperyConstant * (27255 / 10000) ^ 3) := by gcongr

/-- **Over the whole CMB interval** `[2.7249, 2.7261] K`, the coefficient lies in
`[273.2, 273.6]` (numerically `273.597` and `273.235` at the endpoints). The narrower
`[273.3, 273.6]` holds at the central value (`eta10Coefficient_central_bracket`) but not over the
whole interval. -/
theorem eta10Coefficient_cmb_bracket :
    ∀ T ∈ cmb_temperature.interval, eta10Coefficient T ∈ Set.Icc (2732 / 10 : ℝ) (2736 / 10) := by
  intro T hT
  simp only [Measurement.interval, cmb_temperature, Set.mem_Icc] at hT
  norm_num at hT
  obtain ⟨hT1, hT2⟩ := hT
  have hTpos : 0 < T := by linarith
  rw [eta10Coefficient_eq hTpos.ne']
  obtain ⟨hz1, hz2⟩ := QEDTwoLoop.aperyConstant_bracket
  have hz0 : 0 < QEDTwoLoop.aperyConstant := lt_trans (by norm_num) hz1
  have hy1 : (27249 / 10000 : ℝ) ^ 3 ≤ T ^ 3 := pow_le_pow_left₀ (by norm_num) (by linarith) 3
  have hy2 : T ^ 3 ≤ (27261 / 10000 : ℝ) ^ 3 := pow_le_pow_left₀ hTpos.le (by linarith) 3
  have hx1 : (120205687 / 10 ^ 8 : ℝ) * (27249 / 10000) ^ 3 ≤ QEDTwoLoop.aperyConstant * T ^ 3 :=
    mul_le_mul hz1.le hy1 (by positivity) hz0.le
  have hx2 : QEDTwoLoop.aperyConstant * T ^ 3 ≤ (120205692 / 10 ^ 8 : ℝ) * (27261 / 10000) ^ 3 :=
    mul_le_mul hz2.le hy2 (by positivity) (by norm_num)
  unfold eta10Prefactor gravitationalConstant protonMass astronomicalUnit
    HeliumIdealBoseMiss.boltzmannSI HeliumIdealBoseMiss.planckSI speedOfLight
  constructor
  · rw [le_div_iff₀ (by positivity)]
    calc (2732 / 10 : ℝ) * (QEDTwoLoop.aperyConstant * T ^ 3)
        ≤ 2732 / 10 * ((120205692 / 10 ^ 8 : ℝ) * (27261 / 10000) ^ 3) := by gcongr
      _ ≤ _ := by norm_num
  · rw [div_le_iff₀ (by positivity)]
    calc _ ≤ (2736 / 10 : ℝ) * ((120205687 / 10 ^ 8 : ℝ) * (27249 / 10000) ^ 3) := by norm_num
      _ ≤ 2736 / 10 * (QEDTwoLoop.aperyConstant * T ^ 3) := by gcongr

/-- **The gap to the cited `273.9`:** at the central CMB temperature, the coefficient `273.9`
of `bbnEta10` (`bbnEta10 1`) exceeds the derived coefficient by between `0.17 %` and `0.18 %`
of `273.9`. `bbnEta10` is not edited; the gap is reported. -/
theorem eta10Coefficient_gap_to_bbnEta10 :
    (17 / 10000 : ℝ) <
        (bbnEta10 1 - eta10Coefficient (cmb_temperature.value : ℝ)) / bbnEta10 1 ∧
      (bbnEta10 1 - eta10Coefficient (cmb_temperature.value : ℝ)) / bbnEta10 1 < 18 / 10000 := by
  obtain ⟨h1, h2⟩ := eta10Coefficient_central_bracket
  have hb : bbnEta10 1 = 2739 / 10 := by unfold bbnEta10; norm_num
  rw [hb]
  constructor <;> rw [div_eq_mul_inv] <;> norm_num <;> linarith

/-! ## Controls -/

/-- On `(0, 1)`, `1/(eᵗ − 1) ≥ e⁻¹/t`, from `eᵗ − 1 ≤ t eᵗ ≤ e t`. -/
theorem boseOccupation_ge_inv {t : ℝ} (ht0 : 0 < t) (ht1 : t < 1) :
    (Real.exp 1)⁻¹ * t⁻¹ ≤ 1 / (Real.exp t - 1) := by
  have he := Real.exp_pos t
  have h1 : Real.exp t - 1 ≤ t * Real.exp t := by
    have h0 := Real.add_one_le_exp (-t)
    have hm : Real.exp (-t) * Real.exp t = 1 := by rw [← Real.exp_add]; simp
    nlinarith
  have h2 : Real.exp t ≤ Real.exp 1 := Real.exp_le_exp.mpr ht1.le
  have hpos : 0 < Real.exp t - 1 := by
    linarith [Real.add_one_lt_exp (ne_of_gt ht0)]
  rw [← mul_inv, one_div]
  apply inv_anti₀ hpos
  calc Real.exp t - 1 ≤ t * Real.exp t := h1
    _ ≤ t * Real.exp 1 := by gcongr
    _ = Real.exp 1 * t := by ring

/-- **Control (`s = 1`): the integrand is not integrable.** `1/(eᵗ − 1)` is not integrable on
`(0, ∞)`: on `(0, 1)` it dominates `e⁻¹/t`, and `1/t` is not integrable on `(0, 1)`
(Mathlib's `integrableOn_Ioo_rpow_iff` at exponent `−1`). -/
theorem boseIntegrand_one_not_integrableOn :
    ¬ IntegrableOn (fun t : ℝ => 1 / (Real.exp t - 1)) (Ioi 0) := by
  intro h
  have h1 : IntegrableOn (fun t : ℝ => 1 / (Real.exp t - 1)) (Ioo 0 1) :=
    h.mono_set Ioo_subset_Ioi_self
  have h3 : IntegrableOn (fun t : ℝ => Real.exp 1 * (1 / (Real.exp t - 1))) (Ioo 0 1) :=
    h1.const_mul _
  have h2 : IntegrableOn (fun t : ℝ => t ^ (-1 : ℝ)) (Ioo 0 1) := by
    refine Integrable.mono' h3 (measurable_id.pow_const _).aestronglyMeasurable ?_
    refine (ae_restrict_iff' measurableSet_Ioo).mpr (Filter.Eventually.of_forall fun t ht => ?_)
    rw [Real.rpow_neg_one, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr ht.1)]
    have hb := boseOccupation_ge_inv ht.1 ht.2
    have he := Real.exp_pos 1
    calc t⁻¹ = Real.exp 1 * ((Real.exp 1)⁻¹ * t⁻¹) := by field_simp
      _ ≤ Real.exp 1 * (1 / (Real.exp t - 1)) := by gcongr
  have := (intervalIntegral.integrableOn_Ioo_rpow_iff (s := -1) one_pos).mp h2
  norm_num at this

/-- At `s = 1` the Mellin transform is the Bochner integral of a non-integrable function,
hence `0`. -/
theorem boseIntegral_at_one :
    mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) 1 = 0 := by
  rw [mellin]
  simp only [sub_self, Complex.cpow_zero, one_smul]
  apply integral_undef
  intro h
  apply boseIntegrand_one_not_integrableOn
  have h' := h.re
  simp only [RCLike.re_to_complex, Complex.ofReal_re] at h'
  exact h'

/-- **Control: `boseIntegral_eq` is false at `s = 1`.** The left side is `0`
(`boseIntegral_at_one`), while Mathlib's `Γ(1) ζ(1) = (γ − log 4π)/2` is nonzero because
`γ < 2/3 < 1 < log 4π`. So `1 < Re s` cannot be weakened to `1 ≤ Re s`. -/
theorem boseIntegral_eq_fails_at_one :
    mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) 1 ≠
      Complex.Gamma 1 * riemannZeta 1 := by
  rw [boseIntegral_at_one, Complex.Gamma_one, one_mul, riemannZeta_one]
  intro h
  have hlog : Complex.log (4 * Real.pi) = ((Real.log (4 * Real.pi) : ℝ) : ℂ) := by
    rw [Complex.ofReal_log (by positivity)]
    push_cast
    rfl
  rw [hlog] at h
  have h' : (0 : ℝ) = (Real.eulerMascheroniConstant - Real.log (4 * Real.pi)) / 2 := by
    exact_mod_cast h
  have hγ := Real.eulerMascheroniConstant_lt_two_thirds
  have hl : 1 < Real.log (4 * Real.pi) := by
    rw [Real.lt_log_iff_exp_lt (by positivity)]
    have := Real.exp_one_lt_d9
    have := Real.pi_gt_three
    linarith
  linarith

/-- **Control: the mutant `Γ(3/2) = 1` fails.** `∫ √t/(eᵗ − 1) = 1 · ζ(3/2)` is false: with
`boseIntegral_three_halves` it would give `√π/2 = 1`, i.e. `π = 4`. -/
theorem boseIntegral_three_halves_mutant_fails :
    ∫ t in Ioi 0, Real.sqrt t / (Real.exp t - 1) ≠ 1 * HeliumIdealBoseMiss.zetaThreeHalves := by
  rw [boseIntegral_three_halves]
  intro h
  have hz := HeliumIdealBoseMiss.zetaThreeHalves_pos
  have h1 : Real.sqrt Real.pi / 2 = 1 := mul_right_cancel₀ hz.ne' h
  have h2 : Real.sqrt Real.pi = 2 := by linarith
  have h3 : Real.pi = 4 := by
    have := Real.sq_sqrt Real.pi_pos.le
    rw [h2] at this
    linarith
  linarith [Real.pi_lt_d2]

/-! ## Checks and examples -/

#check @boseIntegral_eq
#check @debyeIntegral_eq
#check boseIntegral_three_halves
#check planckIntegral
#check debyeIntegral
#check photonNumberDensity_cmb_bracket
#check stefanBoltzmann_bracket
#check eta10Coefficient_gap_to_bbnEta10
#check gravitationalConstant_eq_record
#check protonMass_matches_record

/-- Instance of `boseIntegral_eq` at `s = 2`: `∫ t/(eᵗ − 1) = Γ(2) ζ(2) = π²/6`. -/
example : mellin (fun t : ℝ => ((1 / (Real.exp t - 1) : ℝ) : ℂ)) 2 = (Real.pi : ℂ) ^ 2 / 6 := by
  rw [boseIntegral_eq (by norm_num), riemannZeta_two,
    show (2 : ℂ) = (1 : ℕ) + 1 by norm_num, Complex.Gamma_nat_eq_factorial]
  simp

/-- Instance of `boseIntegral_real` at `σ = 3`, read against `photonNumberIntegral`. -/
example : Real.Gamma 3 * realZeta 3 = 2 * QEDTwoLoop.aperyConstant := by
  rw [← boseIntegral_real (by norm_num), ← photonNumberIntegral]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
  rw [show (3 : ℝ) - 1 = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]

/-- The cited CMB central value lies in its own interval, so `photonNumberDensity_cmb_bracket`
applies to it. -/
example : photonNumberDensity (cmb_temperature.value : ℝ) / 10 ^ 6 ∈
    Set.Icc (4104 / 10 : ℝ) (4111 / 10) :=
  photonNumberDensity_cmb_bracket _ (by norm_num [Measurement.interval, cmb_temperature])

/-- Copper (`Θ_D = 343 K`) at `T = 10 K`: the derived prefactor reproduces the stated factor. -/
example : 9 * (∫ t in Ioi 0, t ^ 4 * Real.exp t / (Real.exp t - 1) ^ 2) * (((10 : ℚ) : ℝ) / ((343 : ℚ) : ℝ)) ^ 3 =
    Real.pi ^ 4 * ((cm_classics_w5_debyeT3Factor 10 343 : ℚ) : ℝ) :=
  debye_lowT_matches_debyeT3Factor 10 343

assert_pure_kernel boseOccupation_hasSum
assert_pure_kernel boseIntegral_eq
assert_pure_kernel realZeta_summable
assert_pure_kernel realZeta_pos
assert_pure_kernel riemannZeta_ofReal_eq
assert_pure_kernel mellin_ofReal_eq
assert_pure_kernel boseIntegral_real
assert_pure_kernel boseIntegrand_integrableOn
assert_pure_kernel gamma_three_halves
assert_pure_kernel gamma_three
assert_pure_kernel gamma_four
assert_pure_kernel gamma_five
assert_pure_kernel realZeta_three_halves
assert_pure_kernel boseIntegral_three_halves
assert_pure_kernel boseCriticalPhaseSpaceDensity_eq
assert_pure_kernel idealBoseTc_iff_integral_degeneracy
assert_pure_kernel boseIntegral_three_halves_bracket
assert_pure_kernel realZeta_three
assert_pure_kernel realZeta_four
assert_pure_kernel photonNumberIntegral
assert_pure_kernel planckIntegral
assert_pure_kernel debyeKernel_hasSum
assert_pure_kernel debyeIntegral_eq
assert_pure_kernel debyeIntegral_eq_mul_boseIntegral
assert_pure_kernel debyeIntegral
assert_pure_kernel debyeIntegral_eq_four_planckIntegral
assert_pure_kernel debye_lowT_prefactor
assert_pure_kernel debye_lowT_matches_debyeT3Factor
assert_pure_kernel photonNumberDensity_eq
assert_pure_kernel photonNumberDensity_cm3_eq
assert_pure_kernel photonNumberDensity_cmb_bracket
assert_pure_kernel photonNumberDensity_cmb_central
assert_pure_kernel stefanBoltzmann_eq
assert_pure_kernel stefanBoltzmann_bracket
assert_pure_kernel eta10Coefficient_eq
assert_pure_kernel eta10Coefficient_central_bracket
assert_pure_kernel eta10Coefficient_cmb_bracket
assert_pure_kernel eta10Coefficient_gap_to_bbnEta10
assert_pure_kernel gravitationalConstant_eq_record
assert_pure_kernel protonMass_matches_record
assert_pure_kernel boseOccupation_ge_inv
assert_pure_kernel boseIntegrand_one_not_integrableOn
assert_pure_kernel boseIntegral_at_one
assert_pure_kernel boseIntegral_eq_fails_at_one
assert_pure_kernel boseIntegral_three_halves_mutant_fails

end PhysProof.BoseEinsteinIntegrals

/- @dashboard
id: lamb_shift_recoil_two_loop
label: Hydrogen 2S–2P Lamb shift with reduced mass, the two-loop B40 term and the proton size
domain: particle_physics
phase: 10
difficulty: medium
blocks:
blockedBy: lamb_shift_test, qed_two_loop_closed_form
desc: Extends the in-tree infinite-proton-mass two-term Lamb shift (one-loop α(Zα)⁴ plus the α(Zα)⁵ Baranger–Bethe–Feynman term, 1059.334 MHz) with three corrections in CODATA's prescription. (1) Reduced mass: every self-energy and vacuum-polarization term is multiplied by (m_r/m_e)³, the 2P₁/₂ magnetic-moment term by (m_r/m_e)², and the logarithm's argument (Zα)⁻² becomes (m_e/m_r)(Zα)⁻², with m_r/m_e = μ/(1+μ) and μ = m_p/m_e the CODATA-2022 record. (2) The two-loop α²(Zα)⁴ coefficient B40 for S and P₁/₂ states, written through the in-tree Petermann–Sommerfield closed form and ζ(3). (3) The leading finite-proton-size shift (2/3n³)(Zα)⁴ m_r³ r_p², with ħ/(m_e c) = α²/(4πR∞) built from the in-tree α and R∞ and r_p the CODATA-2022 record. The kernel proves the derived 2S₁/₂–2P₁/₂ splitting lies in (1057.927, 1057.928) MHz, 0.094–0.095 MHz above the Eides 2001 QED value and 0.082–0.083 MHz above Lundeen–Pipkin 1981, where the infinite-mass two-term value sat 1.500–1.502 MHz above QED. The Bethe logarithms and every coefficient formula are cited, not derived; the named omitted terms (Salpeter recoil ≈ +0.358 MHz, α(Zα)⁶ self-energy ≈ −0.390 MHz, B50 ≈ −0.037 MHz, smaller ones) are evaluated outside the kernel and net ≈ −0.084 MHz against the +0.094 MHz residual, leaving ≈ 0.01 MHz that this budget does not account for.
relevance: LambShiftTest enclosed the infinite-mass two-term value only in [1054, 1061.5] MHz (its residuals against QED and experiment within about ±3.8 MHz); this module pins it at 1.500–1.502 MHz above QED (twoTerm_infinite_mass_bracket) and accounts for the change term by term. The reduced-mass prescription moves the value down 1.65 MHz, to 0.145 MHz below QED; B40 and the proton size add 0.24 MHz, ending 0.094 MHz above. The remaining +0.094 MHz is not a bound on omitted physics: it is mostly the net of named terms larger than it that partly cancel.
ref: Mohr, Taylor & Newell, CODATA 2006, Rev. Mod. Phys. 80, 633 (2008), arXiv:0801.0028; Mohr, Taylor & Newell, CODATA 2010, Rev. Mod. Phys. 84, 1527 (2012), arXiv:1203.5425; Eides, Grotch & Shelyuto, Phys. Rep. 342, 63 (2001)
links:
  - Mohr, Taylor & Newell 2008: CODATA 2006 (two-photon reduced-mass prescription, B40 eq. 31) | https://arxiv.org/abs/0801.0028 | paper
  - Mohr, Taylor & Newell 2012: CODATA 2010 (self-energy, vacuum-polarization and finite-size formulas, B40 eq. 54) | https://arxiv.org/abs/1203.5425 | paper
  - Eides, Grotch & Shelyuto 2001: Theory of light hydrogenlike atoms | https://doi.org/10.1016/S0370-1573(00)00077-6 | paper
-/

/- NARRATIVE
The in-tree Lamb-shift file builds the hydrogen 2S₁/₂–2P₁/₂ splitting from the
one-loop self-energy and Uehling terms and the α(Zα)⁵ Baranger–Bethe–Feynman term,
all for an infinitely heavy proton, and lands 1.5 MHz above the QED value. This module
adds what an infinitely heavy proton leaves out at the next level of precision. The
electron really orbits the common centre of mass, so its wavefunction at the proton is
denser by (m_r/m_e)³ and the radiative shifts scale with it; the magnetic-moment term of
the 2P state scales with (m_r/m_e)² instead, and the logarithm of the Bethe self-energy
sees the reduced-mass Rydberg. Then comes the two-loop term B40 (two virtual photons at
order α²(Zα)⁴), whose closed form contains π², ln 2 and ζ(3) and reuses the
Petermann–Sommerfield coefficient of the electron's g−2. Last, the proton is not a point:
an S electron inside a charge cloud of radius r_p is bound less tightly by
(2/3n³)(Zα)⁴ m_r³ r_p². With these, the kernel pins the derived splitting in
(1057.927, 1057.928) MHz, 0.094 MHz above QED. Most of the residual is named: the
Salpeter recoil term and the α(Zα)⁶ self-energy are each about four times larger than it
and nearly cancel, and with the α²(Zα)⁵ two-loop term B50 and smaller named terms the
outside-kernel budget nets −0.084 MHz. About 0.01 MHz is left that this budget does not
account for.
-/

/- PLAIN
A clock that assumes its pendulum swings from an immovable nail runs 1.5 ticks per
thousand fast. Let the nail move a little with the swing (the proton recoils), add the
small drag of a second layer of air (two virtual photons), and account for the bob not
being a point (the proton has a size): the clock now runs 0.09 ticks fast. Most of the
remaining error is the net of several further effects, two of them each about four times
larger than the error, pulling in opposite directions; a small part is not accounted for.
confidence: 70
breaks: The clock hides that each correction is a cited QED formula, not derived here; the kernel only checks the arithmetic and the bookkeeping of which factor multiplies which term. The 0.09 agreement is not a guarantee that the omitted effects are small: they cancel.
-/

import PhysProof.Validation.ParticlePhysics.LambShiftTest
import PhysProof.Validation.ParticlePhysics.QEDTwoLoopClosedForm
import PhysProof.Validation.ParticlePhysics.HydrogenSpectrumTest
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.Log.Deriv

/-! # Hydrogen 2S₁/₂–2P₁/₂ Lamb shift: reduced mass, two-loop B40 and proton size

One-line answer: with CODATA's reduced-mass prescription, the two-loop coefficient `B40`
and the leading finite-proton-size term added to the in-tree two-term value, the derived
`2S₁/₂ − 2P₁/₂` splitting `lambShiftRecoilTwoLoop_MHz` lies in `(1057.927, 1057.928)` MHz,
`0.094`–`0.095` MHz above the Eides et al. 2001 QED value, where the in-tree
infinite-mass value `lamb_w6_twoTerm2S2P_MHz` lies `1.500`–`1.502` MHz above it.

## Main definitions

* `reducedMassRatio` — `m_r/m_e = μ/(1+μ)`, `μ = m_p/m_e` the CODATA-2022 record
  `proton_electron_mass_ratio`.
* `oneLoop2SAt r`, `oneLoop2P12At r` — one-loop `α(Zα)⁴` self-energy plus Uehling level
  shifts of `2S₁/₂` and `2P₁/₂` at reduced-mass ratio `r`, in CODATA's prescription.
* `bbf2SAt r` — the in-tree `α(Zα)⁵` term `lamb_w6_bbfShift2S_MHz` times `r³`.
* `b40S`, `b40P12` — the two-loop coefficient `B40` for `S` and `2P₁/₂` states.
* `twoLoopSplittingAt r` — `(α/π)²(Zα)⁴/n³ m_e c² (r³ B40(S) − r² B40(2P₁/₂))`, `n = 2`.
* `finiteSizeUnit_MHz`, `finiteSize2SAt r` — `(2/3n³)(Zα)⁴ m_e c² r³ (r_p/ƛ_C)²`, `n = 2`.
* `lambShiftAt r` — the sum of the five pieces; `lambShiftRecoilTwoLoop_MHz` is
  `lambShiftAt reducedMassRatio`.

## Main results

* `log_alphaInv_bracket` — `ln 137.035999` to `1.6×10⁻⁸` (six series terms and `ln 2`).
* `twoTerm_at_infinite_mass` — `lambShiftAt`'s first three pieces at `r = 1` are exactly
  the in-tree `lamb_w6_twoTerm2S2P_MHz`: the new definitions deform the old ones.
* `oneLoopUnit_eq_codata`, `bbf_eq_codata` — the in-tree prefactors written in CODATA's
  normalisation `(α/π)(Zα)⁴/n³ m_e c²` (the `427/384` is `A50 + V50`).
* `b40S_eq`, `b40P12_eq` — `B40(S) = −3A₂ − 13π²/108 + 961/1296` and
  `B40(2P₁/₂) = −A₂/3`, with `A₂` the in-tree `petermannSommerfield`.
* `lambShiftRecoilTwoLoop_bracket` — the derived splitting is in `(1057.927, 1057.928)`.
* `lambShiftRecoilTwoLoop_vs_qed`, `_vs_lundeenPipkin`, `_vs_bezginov2019` — two-sided
  residuals against the three reference values.
* `lamb_recoil_two_loop_gap_matches_derived` — the gap to QED shrinks from `1.500`–`1.502`
  MHz to `0.094`–`0.095` MHz, and the derived value sits `0.082`–`0.083` MHz above
  Lundeen–Pipkin (signed bounds, all above).
* Registry (namespace `PhysProof`): `LambShiftRecoilTwoLoopTest` and
  `LambShiftRecoilTwoLoopQedTest`, bands `derived ± 0.3` MHz, with their consistency
  theorems; `lamb_infinite_mass_two_term_band_refuted`, the same band around the
  infinite-mass value, refuted by Lundeen–Pipkin; `bezginov2019_interval_in_band`, the
  2019 interval also inside the band (the 1981 row carries the s921 flag).

## Why this matters

`LambShiftTest` derived the splitting only to the infinite-mass two-term level and enclosed
that value only in `[1054, 1061.5]` MHz
(`lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived`; its residuals
against QED and experiment are within about `±3.8` MHz). Here `twoTerm_infinite_mass_bracket`
pins it at `1.500`–`1.502` MHz above QED, and the change is accounted for term by term inside
the kernel (`lamb_recoil_two_loop_decomposition`): `−1.65` MHz from the proton's recoil in
CODATA's reduced-mass prescription, `+0.24` MHz from the two-loop `B40` term (`0.1013` MHz)
and the proton's size (`0.1382` MHz). The two-loop coefficient reuses the Petermann–Sommerfield closed form
already checked for the electron's g−2 (`QEDTwoLoopClosedForm`), so one cited formula now
feeds two observables. A wrong mass power on the magnetic-moment term (`9` kHz), a dropped
log argument (`74` kHz), a sign error in `B40` (`0.2` MHz), a 1 % slip in `m_p/m_e` or a
10 % slip in `r_p` each move the derived value out of its `0.001` MHz window.

## Where it breaks

* The Bethe logarithms `betheLog2S`, `betheLog2P` (Drake & Swainson 1990) are asserted
  inputs from `LambShiftTest`. Every coefficient formula (`A40`, `A41`, `A50`, `V40`,
  `V50`, `B40`, the finite-size formula) and the reduced-mass prescription are cited from
  CODATA 2006 and 2010 (checked against the arXiv texts for this module), not derived
  from QED. The kernel proves the arithmetic of the formulas and which mass factor
  multiplies which term.
* `α⁻¹ = 137.035999` and `R∞c = 3289841960` MHz are the literals of `LambShiftTest`;
  `R∞` in m⁻¹, `r_p` and `m_p/m_e` are the CODATA-2022 records of
  `FundamentalConstantsTest`. No uncertainty of these inputs is propagated.
* The residual `+0.094` MHz is not a bound on omitted physics. Named omitted terms,
  evaluated outside the kernel from the CODATA 2010 formulas (arXiv:1203.5425, eqs. 26–80
  and Tables VI–X), each on the `2S₁/₂ − 2P₁/₂` splitting: Salpeter relativistic recoil
  (eq. 28) ≈ `+0.358` MHz; one-loop `α(Zα)⁶` self-energy (`A62`, `A61`, `G_SE`) ≈
  `−0.390` MHz; `α(Zα)⁶` vacuum polarization (`V61`, `G_VP`) ≈ `−0.011` MHz; two-loop
  `B50` ≈ `−0.037` MHz; the Barker–Glover `(1−δ_l0)` recoil term of eq. 26 ≈ `−0.0022`
  MHz; radiative recoil (eq. 79, whose constant is `−448/27`) ≈ `−0.0015` MHz; the
  `(Zα)⁶ m_e/m_p` recoil (eqs. 30–33) ≈ `−0.0014` MHz; two-loop `B6x` ≈ `+0.0014` MHz;
  muonic plus hadronic vacuum polarization ≈ `−0.0011` MHz; the nucleus self-energy
  (eq. 80) ≈ `+0.0006` MHz; three-loop `C40`, the nuclear-size corrections of eqs. 75–78
  including the `2P₁/₂` finite-size term, and proton polarizability, each below
  `0.001` MHz. Their net is ≈ `−0.084` MHz; the largest two are each about four times the
  residual and cancel. This budget leaves ≈ `0.010` MHz of the residual unaccounted for; its
  source is not identified here.
* The reference value is not computed with this module's proton radius. Eides et al. 2001
  quote `1057.833(2)(4)` MHz for `r_p = 0.862(12)` fm (their Table XX, which also lists
  `1057.814` MHz at `0.805` fm and `1057.843` MHz at `0.891` fm); this module uses the CODATA-2022 `r_p = 0.84075` fm, at which the leading
  finite-size term is `0.0071` MHz smaller than at `0.862` fm. So this input difference does
  not explain any of the residual: rescaled to the same `r_p`, the QED value would be
  ≈ `1057.826` MHz, the residual ≈ `+0.101` MHz, and the part the budget above leaves
  unaccounted for ≈ `0.017` MHz.
* At the `0.3` MHz tolerance of the registry bands, the `B40` and proton-size terms are
  not resolved: `control_b40_finite_size_unresolved_at_tolerance` shows the reduced-mass
  value without them also passes. They move the residual from `−0.145` to `+0.094` MHz.
* The Bezginov et al. 2019 value `1057.8298` MHz is used as a plain literal in
  `lambShiftRecoilTwoLoop_vs_bezginov2019` and `bezginov2019_interval_in_band`; no
  `Measurement` row is added (the s921 owner decision on that row in `LambShiftTest` is
  untouched).

Provenance: session 1062, task `claude-lamb-shift-reduced-mass-two-loop-finite-size-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.LambShiftRecoilTwoLoop

/-! ## Inputs: the reduced-mass ratio and a sharp `ln α⁻¹` -/

/-- `μ = m_p/m_e`, the CODATA-2022 record `proton_electron_mass_ratio` (`1836.152673426`). -/
noncomputable def protonElectronMassRatio : ℝ := (proton_electron_mass_ratio.value : ℝ)

/-- The reduced-mass ratio `m_r/m_e = m_p/(m_p + m_e) = μ/(1 + μ)` for hydrogen. -/
noncomputable def reducedMassRatio : ℝ :=
  protonElectronMassRatio / (protonElectronMassRatio + 1)

/-- `m_r/m_e` as an exact rational: `1836152673426/1837152673426`. -/
theorem reducedMassRatio_eq : reducedMassRatio = 1836152673426 / 1837152673426 := by
  unfold reducedMassRatio protonElectronMassRatio
  simp only [proton_electron_mass_ratio]
  push_cast
  norm_num

/-- **Cross-check against the other in-tree route.** `HydrogenSpectrumTest.reducedMassFactor`
builds `m_r/m_e` from the CODATA-2022 masses in MeV; the two routes agree to `10⁻¹⁴`. -/
theorem reducedMassRatio_matches_hydrogenSpectrum :
    |reducedMassRatio - (reducedMassFactor : ℝ)| < 1 / 10 ^ 14 := by
  rw [reducedMassRatio_eq]
  unfold reducedMassFactor
  simp only [proton_mass_mev, electron_mass_mev]
  push_cast
  rw [abs_lt]
  constructor <;> norm_num

/-- `ln(m_e/m_r) = ln(1 + m_e/m_p)` bracketed by `1 − 1/y ≤ ln y ≤ y − 1`:
`1/(1+μ) ≤ ln r⁻¹ ≤ 1/μ` (width `3×10⁻⁷`). -/
theorem log_invReducedMass_bracket :
    (1000000000 / 1837152673426 : ℝ) ≤ Real.log reducedMassRatio⁻¹ ∧
      Real.log reducedMassRatio⁻¹ ≤ 1000000000 / 1836152673426 := by
  rw [reducedMassRatio_eq]
  have hpos : (0 : ℝ) < (1836152673426 / 1837152673426 : ℝ)⁻¹ := by positivity
  have h1 := Real.one_sub_inv_le_log_of_pos hpos
  have h2 := Real.log_le_sub_one_of_pos hpos
  rw [inv_inv] at h1
  constructor
  · norm_num at h1 ⊢
    linarith
  · norm_num at h2 ⊢
    linarith

/-- **`ln α⁻¹` to `1.6×10⁻⁸`.** `ln 137.035999 = 7 ln 2 − ln(1 − x)` with
`x = 9035999/137035999 ≈ 0.066`; six terms of `−ln(1 − x) = Σ xᵏ/k` with the remainder
bound `x⁷/(1 − x)` (`Real.abs_log_sub_add_sum_range_le`) and Mathlib's nine-digit `ln 2`
bounds. The in-tree bracket of `LambShiftTest` is `4.7×10⁻³` wide; this one is needed
because `ln α⁻¹` enters with weight `≈ 271` MHz. -/
theorem log_alphaInv_bracket :
    (49202436492 / 10 ^ 10 : ℝ) < Real.log ((137035999 : ℝ) / 1000000) ∧
      Real.log ((137035999 : ℝ) / 1000000) < 49202436645 / 10 ^ 10 := by
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have hx : |(9035999 / 137035999 : ℝ)| < 1 := by
    rw [abs_of_pos (by norm_num)]
    norm_num
  have hs := Real.abs_log_sub_add_sum_range_le hx 6
  rw [abs_of_pos (by norm_num : (0 : ℝ) < 9035999 / 137035999)] at hs
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  norm_num at hs
  have hsplit : Real.log ((137035999 : ℝ) / 1000000) =
      7 * Real.log 2 - Real.log (128000000 / 137035999) := by
    rw [show ((137035999 : ℝ) / 1000000) = 2 ^ 7 / (128000000 / 137035999) by norm_num,
      Real.log_div (by norm_num) (by norm_num), Real.log_pow]
    push_cast
    ring
  rw [abs_le] at hs
  obtain ⟨hs1, hs2⟩ := hs
  rw [hsplit]
  constructor <;> norm_num at h2lo h2hi ⊢ <;> linarith

/-- `π²` from Mathlib's six-digit `π` bounds. -/
theorem pi_sq_bracket :
    (3141592 / 10 ^ 6 : ℝ) ^ 2 < Real.pi ^ 2 ∧ Real.pi ^ 2 < (3141593 / 10 ^ 6 : ℝ) ^ 2 := by
  have hπl : (3141592 / 10 ^ 6 : ℝ) < Real.pi := by
    have := Real.pi_gt_d6
    norm_num at this ⊢
    linarith
  have hπu : Real.pi < 3141593 / 10 ^ 6 := by
    have := Real.pi_lt_d6
    norm_num at this ⊢
    linarith
  exact ⟨pow_lt_pow_left₀ hπl (by norm_num) (by norm_num),
    pow_lt_pow_left₀ hπu Real.pi_pos.le (by norm_num)⟩

/-! ## Units: the in-tree prefactors in CODATA's normalisation -/

/-- `α = 1/137.035999`, the value `LambShiftTest` uses. -/
noncomputable def alphaLamb : ℝ := ((137035999 : ℝ) / 1000000)⁻¹

/-- `R∞c = 3289841960` MHz, the literal `LambShiftTest` uses. -/
noncomputable def rydbergFreq_MHz : ℝ := 3289841960

/-- `m_e c²/h = 2R∞c/α²` in MHz (from `R∞ = α² m_e c/(2h)`). -/
noncomputable def electronRestFreq_MHz : ℝ := 2 * rydbergFreq_MHz / alphaLamb ^ 2

/-- The one-loop unit of `LambShiftTest`, `α³ R∞c/(3π)` in MHz. -/
noncomputable def oneLoopUnit_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960

/-- The in-tree leading-order `2S` value is `oneLoopUnit_MHz` times its bracket. -/
theorem lambShiftLeadingOrder_eq :
    lambShiftLeadingOrder_MHz = oneLoopUnit_MHz *
      (2 * Real.log ((137035999 : ℝ) / 1000000) - (betheLog2S : ℝ) + 19 / 30) := rfl

/-- **The one-loop unit in CODATA's normalisation.** `α³R∞c/(3π) = (4/3)·(α/π)(Zα)⁴/n³ m_e c²`
at `n = 2`, `Z = 1`. So `oneLoopUnit_MHz · (2 ln α⁻¹ − ln k₀ + 19/30)` is CODATA's
`(α/π)(Zα)⁴/n³ m_e c² · (A41 ln(Zα)⁻² + A40 + V40)` with `A41 = 4/3`,
`A40 = −(4/3) ln k₀ + 10/9`, `V40 = −4/15`. -/
theorem oneLoopUnit_eq_codata :
    oneLoopUnit_MHz =
      4 / 3 * (alphaLamb / Real.pi * alphaLamb ^ 4 / 2 ^ 3 * electronRestFreq_MHz) := by
  unfold oneLoopUnit_MHz electronRestFreq_MHz rydbergFreq_MHz alphaLamb
  field_simp
  ring

/-- **The in-tree `α(Zα)⁵` term is `A50 + V50`.** `lamb_w6_bbfShift2S_MHz` equals
`(α/π)(Zα)⁵/n³ m_e c² · (A50 + V50)` at `n = 2` with `A50 = (139/32 − 2 ln 2)π` and
`V50 = 5π/48` (CODATA 2010 eqs. 38, 48). -/
theorem bbf_eq_codata :
    lamb_w6_bbfShift2S_MHz =
      alphaLamb / Real.pi * alphaLamb ^ 5 / 2 ^ 3 * electronRestFreq_MHz *
        ((139 / 32 - 2 * Real.log 2) * Real.pi + 5 * Real.pi / 48) := by
  unfold lamb_w6_bbfShift2S_MHz electronRestFreq_MHz rydbergFreq_MHz alphaLamb
  field_simp
  ring

/-- The two-loop unit `(α/π)²(Zα)⁴/n³ m_e c²` at `n = 2`, `Z = 1`, in MHz. -/
noncomputable def twoLoopUnit_MHz : ℝ :=
  (alphaLamb / Real.pi) ^ 2 * alphaLamb ^ 4 / 2 ^ 3 * electronRestFreq_MHz

/-- The reduced Compton wavelength `ƛ_C = ħ/(m_e c) = α²/(4πR∞)` in metres, with `R∞` the
CODATA-2022 record `rydberg_constant` (m⁻¹). -/
noncomputable def comptonBar_m : ℝ :=
  alphaLamb ^ 2 / (4 * Real.pi * (rydberg_constant.value : ℝ))

/-- The proton charge radius in metres, from the CODATA-2022 record (`0.84075` fm). -/
noncomputable def protonRadius_m : ℝ := (proton_charge_radius.value : ℝ) / 10 ^ 15

/-- `ƛ_C ∈ (386.159, 386.160)` fm: the derived Compton wavelength is the CODATA one
(`386.159 267 44` fm, not encoded here) to the precision of the `π` bounds. -/
theorem comptonBar_bracket :
    (386159 / 10 ^ 18 : ℝ) < comptonBar_m ∧ comptonBar_m < 386160 / 10 ^ 18 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  unfold comptonBar_m alphaLamb
  simp only [rydberg_constant]
  push_cast
  have h4 : (0 : ℝ) < 4 * Real.pi * (10973731568157 / 1000000) := by positivity
  rw [lt_div_iff₀ h4, div_lt_iff₀ h4]
  norm_num at hπl hπu ⊢
  constructor <;> nlinarith

/-! ## The level shifts as functions of the reduced-mass ratio `r = m_r/m_e` -/

/-- **One-loop `2S₁/₂` shift at reduced-mass ratio `r`** (self-energy plus Uehling,
order `α(Zα)⁴`): `r³ · C · (2 ln α⁻¹ + ln r⁻¹ − ln k₀(2S) + 19/30)` with
`C = oneLoopUnit_MHz`. CODATA 2010 (after eq. 44, and after eq. 49 for the vacuum
polarization): every term is multiplied by `(m_r/m_e)³`, and the logarithm's argument
`(Zα)⁻²` becomes `(m_e/m_r)(Zα)⁻²`, which is the `ln r⁻¹`. -/
noncomputable def oneLoop2SAt (r : ℝ) : ℝ :=
  r ^ 3 * oneLoopUnit_MHz *
    (2 * Real.log ((137035999 : ℝ) / 1000000) + Real.log r⁻¹ - (betheLog2S : ℝ) + 19 / 30)

/-- **One-loop `2P₁/₂` shift at reduced-mass ratio `r`:** `C · (−r³ ln k₀(2,1) − r²/8)`.
The `−1/8` is the magnetic-moment term `−1/[2κ(2l+1)]` of `A40` (`κ = 1`, `l = 1`) times
`3/4`; CODATA multiplies it by `(m_r/m_e)²`, not `(m_r/m_e)³`. -/
noncomputable def oneLoop2P12At (r : ℝ) : ℝ :=
  oneLoopUnit_MHz * (-(r ^ 3) * (betheLog2P : ℝ) - r ^ 2 / 8)

/-- **`α(Zα)⁵` term at reduced-mass ratio `r`:** `r³ ·` the in-tree `A50 + V50` term. -/
noncomputable def bbf2SAt (r : ℝ) : ℝ := r ^ 3 * lamb_w6_bbfShift2S_MHz

/-- **Two-loop coefficient `B40` for `S` states** (CODATA 2006 eq. 31, CODATA 2010 eq. 54,
the `δ_l0` line): `(3π²/2) ln 2 − 10π²/27 − 2179/648 − (9/4) ζ(3)`, with `ζ(3)` the in-tree
`aperyConstant` (`= riemannZeta 3`). It covers the two-loop self-energy and vacuum
polarization at order `α²(Zα)⁴`. -/
noncomputable def b40S : ℝ :=
  3 * Real.pi ^ 2 / 2 * Real.log 2 - 10 * Real.pi ^ 2 / 27 - 2179 / 648 -
    9 / 4 * QEDTwoLoop.aperyConstant

/-- **Two-loop coefficient `B40` for `2P₁/₂`** (the magnetic-moment line of the same
equation): `[π² ln 2/2 − π²/12 − 197/144 − 3ζ(3)/4] / [κ(2l+1)]` with `κ = 1`, `l = 1`. -/
noncomputable def b40P12 : ℝ :=
  (Real.pi ^ 2 * Real.log 2 / 2 - Real.pi ^ 2 / 12 - 197 / 144 -
    3 * QEDTwoLoop.aperyConstant / 4) / (1 * (2 * 1 + 1))

/-- **Two-loop `2S₁/₂ − 2P₁/₂` contribution at reduced-mass ratio `r`:**
`(α/π)²(Zα)⁴/n³ m_e c² · (r³ B40(S) − r² B40(2P₁/₂))`. CODATA 2006 (end of its two-photon
subsection): the two-photon terms take `(m_r/m_e)³`, the magnetic-moment line `(m_r/m_e)²`. -/
noncomputable def twoLoopSplittingAt (r : ℝ) : ℝ :=
  twoLoopUnit_MHz * (r ^ 3 * b40S - r ^ 2 * b40P12)

/-- The leading finite-size shift of `2S` for an infinitely heavy proton:
`(2/3n³)(Zα)⁴ m_e c² (r_p/ƛ_C)²` at `n = 2`, `Z = 1` (CODATA 2010 eqs. 73–74 without the
`(m_r/m_e)³`). -/
noncomputable def finiteSizeUnit_MHz : ℝ :=
  2 / 3 * alphaLamb ^ 4 / 2 ^ 3 * electronRestFreq_MHz * (protonRadius_m / comptonBar_m) ^ 2

/-- **Leading finite-proton-size shift of `2S₁/₂` at reduced-mass ratio `r`:**
`(2/3n³)(Zα)⁴ m_r³ r_p²` in natural units, i.e. `r³ · finiteSizeUnit_MHz`. The `2P₁/₂`
finite-size shift is of order `(Zα)⁶` and is not included. -/
noncomputable def finiteSize2SAt (r : ℝ) : ℝ := r ^ 3 * finiteSizeUnit_MHz

/-- **The `2S₁/₂ − 2P₁/₂` splitting at reduced-mass ratio `r`:** one-loop splitting, the
`α(Zα)⁵` term, the two-loop `B40` splitting and the leading `2S` proton-size shift. -/
noncomputable def lambShiftAt (r : ℝ) : ℝ :=
  oneLoop2SAt r - oneLoop2P12At r + bbf2SAt r + twoLoopSplittingAt r + finiteSize2SAt r

/-- **The derived hydrogen Lamb shift** at the physical reduced-mass ratio. -/
noncomputable def lambShiftRecoilTwoLoop_MHz : ℝ := lambShiftAt reducedMassRatio

/-! ## The infinite-mass limit recovers the in-tree two-term value -/

/-- At `r = 1` the one-loop `2S` shift is the in-tree `lambShiftLeadingOrder_MHz`. -/
theorem oneLoop2SAt_one : oneLoop2SAt 1 = lambShiftLeadingOrder_MHz := by
  rw [lambShiftLeadingOrder_eq]
  unfold oneLoop2SAt
  simp

/-- At `r = 1` the one-loop `2P₁/₂` shift is the in-tree `lambShift2P12_MHz`. -/
theorem oneLoop2P12At_one : oneLoop2P12At 1 = lambShift2P12_MHz := by
  unfold oneLoop2P12At lambShift2P12_MHz oneLoopUnit_MHz
  ring

/-- **The new definitions deform the in-tree ones.** At `r = 1` (an infinitely heavy proton)
the one-loop splitting plus the `α(Zα)⁵` term is exactly `lamb_w6_twoTerm2S2P_MHz`. -/
theorem twoTerm_at_infinite_mass :
    oneLoop2SAt 1 - oneLoop2P12At 1 + bbf2SAt 1 = lamb_w6_twoTerm2S2P_MHz := by
  rw [oneLoop2SAt_one, oneLoop2P12At_one]
  unfold bbf2SAt lamb_w6_twoTerm2S2P_MHz lambShiftOneLoop2S2P_MHz
  ring

/-! ## The two-loop coefficients through the Petermann–Sommerfield closed form -/

/-- `B40(2P₁/₂) = −A₂/3`: the magnetic-moment line is minus the two-loop g−2 coefficient
over `κ(2l+1) = 3`. -/
theorem b40P12_eq : b40P12 = -QEDTwoLoop.petermannSommerfield / 3 := by
  unfold b40P12 QEDTwoLoop.petermannSommerfield
  ring

/-- `B40(S) = −3A₂ − 13π²/108 + 961/1296`, an exact rearrangement through the in-tree
Petermann–Sommerfield closed form `A₂`. -/
theorem b40S_eq :
    b40S = -3 * QEDTwoLoop.petermannSommerfield - 13 * Real.pi ^ 2 / 108 + 961 / 1296 := by
  unfold b40S QEDTwoLoop.petermannSommerfield
  ring

/-- `B40(S) ∈ (0.53894, 0.53895)` (cited value `0.538 941`). -/
theorem b40S_bracket : (53894 / 10 ^ 5 : ℝ) < b40S ∧ b40S < 53895 / 10 ^ 5 := by
  obtain ⟨hA1, hA2⟩ := QEDTwoLoop.petermannSommerfield_bracket
  obtain ⟨hP1, hP2⟩ := pi_sq_bracket
  rw [b40S_eq]
  norm_num at hA1 hA2 hP1 hP2 ⊢
  constructor <;> linarith

/-- `B40(2P₁/₂) ∈ (0.10949298, 0.10949301)`. -/
theorem b40P12_bracket :
    (10949298 / 10 ^ 8 : ℝ) < b40P12 ∧ b40P12 < 10949301 / 10 ^ 8 := by
  obtain ⟨hA1, hA2⟩ := QEDTwoLoop.petermannSommerfield_bracket
  rw [b40P12_eq]
  norm_num at hA1 hA2 ⊢
  constructor <;> linarith

/-! ## Brackets of the pieces -/

/-- The two-loop unit `α⁴R∞c/(4π²) ∈ (0.236306, 0.236308)` MHz. -/
theorem twoLoopUnit_bracket :
    (236306 / 10 ^ 6 : ℝ) < twoLoopUnit_MHz ∧ twoLoopUnit_MHz < 236308 / 10 ^ 6 := by
  obtain ⟨hq1, hq2⟩ := pi_sq_bracket
  have hπ2 : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hval : twoLoopUnit_MHz = ((1000000 / 137035999 : ℝ) ^ 4 * 3289841960 / 4) / Real.pi ^ 2 := by
    unfold twoLoopUnit_MHz electronRestFreq_MHz rydbergFreq_MHz alphaLamb
    field_simp
    ring
  rw [hval, lt_div_iff₀ hπ2, div_lt_iff₀ hπ2]
  norm_num at hq1 hq2 ⊢
  constructor <;> nlinarith

/-- The infinite-mass finite-size unit `∈ (0.1384060, 0.1384063)` MHz (`r_p = 0.84075` fm). -/
theorem finiteSizeUnit_bracket :
    (1384060 / 10 ^ 7 : ℝ) < finiteSizeUnit_MHz ∧ finiteSizeUnit_MHz < 1384063 / 10 ^ 7 := by
  obtain ⟨hq1, hq2⟩ := pi_sq_bracket
  have hval : finiteSizeUnit_MHz =
      (2 / 3 / 2 ^ 3 * 2 * 3289841960 * (137035999 / 1000000 : ℝ) ^ 2 *
        (84075 / 100000 / 10 ^ 15 * 4 * (10973731568157 / 1000000)) ^ 2) * Real.pi ^ 2 := by
    unfold finiteSizeUnit_MHz protonRadius_m comptonBar_m electronRestFreq_MHz rydbergFreq_MHz
      alphaLamb
    simp only [proton_charge_radius, rydberg_constant]
    push_cast
    field_simp
  rw [hval]
  norm_num at hq1 hq2 ⊢
  constructor <;> nlinarith

/-- The reduced-mass one-loop `2S₁/₂` shift `∈ (1037.6869, 1037.6874)` MHz
(infinite mass: `1039.3096`). -/
theorem oneLoop2S_bracket :
    (10376869 / 10 ^ 4 : ℝ) < oneLoop2SAt reducedMassRatio ∧
      oneLoop2SAt reducedMassRatio < 10376874 / 10 ^ 4 := by
  obtain ⟨hL1, hL2⟩ := log_alphaInv_bracket
  obtain ⟨hl1, hl2⟩ := log_invReducedMass_bracket
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  unfold oneLoop2SAt oneLoopUnit_MHz
  generalize Real.log reducedMassRatio⁻¹ = ℓ at hl1 hl2 ⊢
  generalize Real.log ((137035999 : ℝ) / 1000000) = L at hL1 hL2 ⊢
  rw [reducedMassRatio_eq]
  simp only [betheLog2S]
  have hval : ∀ x : ℝ, (1836152673426 / 1837152673426 : ℝ) ^ 3 *
      (((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960) * x =
      ((1836152673426 / 1837152673426 : ℝ) ^ 3 * (1000000 / 137035999) ^ 3 * 3289841960 / 3) *
        x / Real.pi := by
    intro x
    field_simp
  push_cast
  rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
  norm_num at hπl hπu ⊢
  constructor <;> nlinarith

/-- The reduced-mass one-loop `2P₁/₂` shift `∈ (−12.87209, −12.87208)` MHz
(infinite mass: `−12.88389`). -/
theorem oneLoop2P12_bracket :
    (-1287209 / 10 ^ 5 : ℝ) < oneLoop2P12At reducedMassRatio ∧
      oneLoop2P12At reducedMassRatio < -1287208 / 10 ^ 5 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  unfold oneLoop2P12At oneLoopUnit_MHz
  rw [reducedMassRatio_eq]
  simp only [betheLog2P]
  push_cast
  have hval : ∀ x : ℝ, ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 * x =
      ((1000000 / 137035999 : ℝ) ^ 3 * 3289841960 / 3) * x / Real.pi := by
    intro x
    field_simp
  rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
  norm_num at hπl hπu ⊢
  constructor <;> nlinarith

/-- The reduced-mass `α(Zα)⁵` term `∈ (7.128835, 7.128836)` MHz (infinite mass: `7.140489`). -/
theorem bbf2S_bracket :
    (7128835 / 10 ^ 6 : ℝ) < bbf2SAt reducedMassRatio ∧
      bbf2SAt reducedMassRatio < 7128836 / 10 ^ 6 := by
  have h2l := Real.log_two_gt_d9
  have h2u := Real.log_two_lt_d9
  unfold bbf2SAt lamb_w6_bbfShift2S_MHz
  rw [reducedMassRatio_eq]
  norm_num at h2l h2u ⊢
  constructor <;> nlinarith

/-- The two-loop `B40` splitting `∈ (0.1013, 0.10131)` MHz at the physical `m_r/m_e`. -/
theorem twoLoopSplitting_bracket :
    (1013 / 10 ^ 4 : ℝ) < twoLoopSplittingAt reducedMassRatio ∧
      twoLoopSplittingAt reducedMassRatio < 10131 / 10 ^ 5 := by
  obtain ⟨hS1, hS2⟩ := b40S_bracket
  obtain ⟨hP1, hP2⟩ := b40P12_bracket
  obtain ⟨hU1, hU2⟩ := twoLoopUnit_bracket
  unfold twoLoopSplittingAt
  rw [reducedMassRatio_eq]
  generalize b40S = s at hS1 hS2 ⊢
  generalize b40P12 = p at hP1 hP2 ⊢
  generalize twoLoopUnit_MHz = U at hU1 hU2 ⊢
  norm_num at hS1 hS2 hP1 hP2 hU1 hU2 ⊢
  constructor <;> nlinarith

/-- The reduced-mass finite-size shift of `2S₁/₂` `∈ (0.13818, 0.13819)` MHz. -/
theorem finiteSize2S_bracket :
    (13818 / 10 ^ 5 : ℝ) < finiteSize2SAt reducedMassRatio ∧
      finiteSize2SAt reducedMassRatio < 13819 / 10 ^ 5 := by
  obtain ⟨hF1, hF2⟩ := finiteSizeUnit_bracket
  unfold finiteSize2SAt
  rw [reducedMassRatio_eq]
  generalize finiteSizeUnit_MHz = F at hF1 hF2 ⊢
  norm_num at hF1 hF2 ⊢
  constructor <;> nlinarith

/-! ## The infinite-mass two-term value, sharply -/

/-- The in-tree infinite-mass two-term value `lamb_w6_twoTerm2S2P_MHz ∈ (1059.3337, 1059.3342)`
MHz. `LambShiftTest`'s tightest exported enclosure is `[1054, 1061.5]` MHz
(`lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived`). -/
theorem twoTerm_infinite_mass_bracket :
    (10593337 / 10 ^ 4 : ℝ) < lamb_w6_twoTerm2S2P_MHz ∧
      lamb_w6_twoTerm2S2P_MHz < 10593342 / 10 ^ 4 := by
  have hS : (10393094 / 10 ^ 4 : ℝ) < lambShiftLeadingOrder_MHz ∧
      lambShiftLeadingOrder_MHz < 10393098 / 10 ^ 4 := by
    obtain ⟨hL1, hL2⟩ := log_alphaInv_bracket
    have hπl := Real.pi_gt_d6
    have hπu := Real.pi_lt_d6
    unfold lambShiftLeadingOrder_MHz
    generalize Real.log ((137035999 : ℝ) / 1000000) = L at hL1 hL2 ⊢
    simp only [betheLog2S]
    have hval : ∀ x : ℝ, ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 * x =
        ((1000000 / 137035999 : ℝ) ^ 3 * 3289841960 / 3) * x / Real.pi := by
      intro x
      field_simp
    push_cast
    rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
    norm_num at hπl hπu ⊢
    constructor <;> nlinarith
  have hP : (-1288390 / 10 ^ 5 : ℝ) < lambShift2P12_MHz ∧
      lambShift2P12_MHz < -1288389 / 10 ^ 5 := by
    have hπl := Real.pi_gt_d6
    have hπu := Real.pi_lt_d6
    unfold lambShift2P12_MHz
    simp only [betheLog2P]
    push_cast
    have hval : ∀ x : ℝ, ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 * x =
        ((1000000 / 137035999 : ℝ) ^ 3 * 3289841960 / 3) * x / Real.pi := by
      intro x
      field_simp
    rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
    norm_num at hπl hπu ⊢
    constructor <;> nlinarith
  have hB : (7140489 / 10 ^ 6 : ℝ) < lamb_w6_bbfShift2S_MHz ∧
      lamb_w6_bbfShift2S_MHz < 7140490 / 10 ^ 6 := by
    have h2l := Real.log_two_gt_d9
    have h2u := Real.log_two_lt_d9
    unfold lamb_w6_bbfShift2S_MHz
    norm_num at h2l h2u ⊢
    constructor <;> nlinarith
  unfold lamb_w6_twoTerm2S2P_MHz lambShiftOneLoop2S2P_MHz
  constructor <;> linarith [hS.1, hS.2, hP.1, hP.2, hB.1, hB.2]

/-! ## The derived Lamb shift against QED and experiment -/

/-- **The derived splitting:** `lambShiftRecoilTwoLoop_MHz ∈ (1057.927, 1057.928)` MHz. -/
theorem lambShiftRecoilTwoLoop_bracket :
    (1057927 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz ∧
      lambShiftRecoilTwoLoop_MHz < 1057928 / 1000 := by
  obtain ⟨h1, h2⟩ := oneLoop2S_bracket
  obtain ⟨h3, h4⟩ := oneLoop2P12_bracket
  obtain ⟨h5, h6⟩ := bbf2S_bracket
  obtain ⟨h7, h8⟩ := twoLoopSplitting_bracket
  obtain ⟨h9, h10⟩ := finiteSize2S_bracket
  unfold lambShiftRecoilTwoLoop_MHz lambShiftAt
  constructor <;> linarith

/-- **Against the Eides et al. 2001 QED value** (`lamb_shift_qed_prediction`, 1057.833 MHz):
the derived splitting is `0.094`–`0.095` MHz above it. Two-sided: it does not agree to
better than `0.094` MHz. -/
theorem lambShiftRecoilTwoLoop_vs_qed :
    (94 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz - (lamb_shift_qed_prediction.value : ℝ) ∧
      lambShiftRecoilTwoLoop_MHz - (lamb_shift_qed_prediction.value : ℝ) < 95 / 1000 := by
  obtain ⟨h1, h2⟩ := lambShiftRecoilTwoLoop_bracket
  have hq : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  rw [hq]
  constructor <;> linarith

/-- **Against Lundeen & Pipkin 1981** (`lamb_shift_2s_2p`, 1057.845 MHz): the derived
splitting is `0.082`–`0.083` MHz above it. -/
theorem lambShiftRecoilTwoLoop_vs_lundeenPipkin :
    (82 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz - (lamb_shift_2s_2p.value : ℝ) ∧
      lambShiftRecoilTwoLoop_MHz - (lamb_shift_2s_2p.value : ℝ) < 83 / 1000 := by
  obtain ⟨h1, h2⟩ := lambShiftRecoilTwoLoop_bracket
  have hm : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  rw [hm]
  constructor <;> linarith

/-- **Against Bezginov et al. 2019** (Science 365, 1007; `1057.8298(32)` MHz, CODATA-2022
input A29): the derived splitting is `0.097`–`0.099` MHz above the central value. The
number is a plain cited literal here, not a `Measurement` row (see the s921 note in
`LambShiftTest`). -/
theorem lambShiftRecoilTwoLoop_vs_bezginov2019 :
    (97 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz - 10578298 / 10 ^ 4 ∧
      lambShiftRecoilTwoLoop_MHz - 10578298 / 10 ^ 4 < 99 / 1000 := by
  obtain ⟨h1, h2⟩ := lambShiftRecoilTwoLoop_bracket
  constructor <;> linarith

/-- **The gap to QED shrinks from `1.500`–`1.502` MHz to `0.094`–`0.095` MHz.** The in-tree
infinite-mass two-term value sits `1.500`–`1.502` MHz above the Eides 2001 value; the
reduced-mass value with `B40` and the proton size sits `0.094`–`0.095` MHz above the Eides
2001 value and `0.082`–`0.083` MHz above Lundeen–Pipkin 1981, so less than `0.1` MHz above
both. All six bounds are signed. -/
theorem lamb_recoil_two_loop_gap_matches_derived :
    (3 / 2 : ℝ) < lamb_w6_twoTerm2S2P_MHz - (lamb_shift_qed_prediction.value : ℝ) ∧
      lamb_w6_twoTerm2S2P_MHz - (lamb_shift_qed_prediction.value : ℝ) < 1502 / 1000 ∧
      (94 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz - (lamb_shift_qed_prediction.value : ℝ) ∧
      lambShiftRecoilTwoLoop_MHz - (lamb_shift_qed_prediction.value : ℝ) < 95 / 1000 ∧
      (82 / 1000 : ℝ) < lambShiftRecoilTwoLoop_MHz - (lamb_shift_2s_2p.value : ℝ) ∧
      lambShiftRecoilTwoLoop_MHz - (lamb_shift_2s_2p.value : ℝ) < 83 / 1000 := by
  obtain ⟨h1, h2⟩ := twoTerm_infinite_mass_bracket
  obtain ⟨h3, h4⟩ := lambShiftRecoilTwoLoop_vs_qed
  obtain ⟨h5, h6⟩ := lambShiftRecoilTwoLoop_vs_lundeenPipkin
  have hq : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  exact ⟨by rw [hq]; linarith, by rw [hq]; linarith, h3, h4, h5, h6⟩

/-- **Where the 1.41 MHz went.** Exact decomposition of the change from the in-tree
infinite-mass value into three pieces, each bracketed: the reduced-mass factors move the
one-loop and `α(Zα)⁵` terms by `−1.647`…`−1.645` MHz; the two-loop `B40` splitting adds
`0.1013`…`0.10131` MHz (`twoLoopSplitting_bracket`) and the proton size
`0.13818`…`0.13819` MHz (`finiteSize2S_bracket`). -/
theorem lamb_recoil_two_loop_decomposition :
    lambShiftRecoilTwoLoop_MHz - lamb_w6_twoTerm2S2P_MHz =
        ((oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
            bbf2SAt reducedMassRatio) - lamb_w6_twoTerm2S2P_MHz) +
          twoLoopSplittingAt reducedMassRatio + finiteSize2SAt reducedMassRatio ∧
      (-1647 / 1000 : ℝ) < (oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
          bbf2SAt reducedMassRatio) - lamb_w6_twoTerm2S2P_MHz ∧
      (oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
          bbf2SAt reducedMassRatio) - lamb_w6_twoTerm2S2P_MHz < -1645 / 1000 ∧
      (1013 / 10 ^ 4 : ℝ) < twoLoopSplittingAt reducedMassRatio ∧
      twoLoopSplittingAt reducedMassRatio < 10131 / 10 ^ 5 ∧
      (13818 / 10 ^ 5 : ℝ) < finiteSize2SAt reducedMassRatio ∧
      finiteSize2SAt reducedMassRatio < 13819 / 10 ^ 5 := by
  obtain ⟨h1, h2⟩ := oneLoop2S_bracket
  obtain ⟨h3, h4⟩ := oneLoop2P12_bracket
  obtain ⟨h5, h6⟩ := bbf2S_bracket
  obtain ⟨h7, h8⟩ := twoTerm_infinite_mass_bracket
  obtain ⟨h9, h10⟩ := twoLoopSplitting_bracket
  obtain ⟨h11, h12⟩ := finiteSize2S_bracket
  refine ⟨?_, by linarith, by linarith, h9, h10, h11, h12⟩
  unfold lambShiftRecoilTwoLoop_MHz lambShiftAt
  ring

/-! ## Controls -/

/-- **Control: the residual is not below `0.09` MHz.** The claim "agrees with QED to
`0.09` MHz" is false; the derived value overshoots. -/
theorem control_residual_exceeds_nine_hundredths :
    ¬ (|lambShiftRecoilTwoLoop_MHz - (lamb_shift_qed_prediction.value : ℝ)| < 9 / 100) := by
  obtain ⟨h1, -⟩ := lambShiftRecoilTwoLoop_vs_qed
  intro h
  rw [abs_lt] at h
  linarith [h.2]

/-- **Control: an infinitely heavy proton misses even with `B40` and the proton size.**
`lambShiftAt 1` (all five pieces, `m_r = m_e`) lies more than `1.7` MHz above the Eides
2001 value: the reduced-mass factors are what close the gap. -/
theorem control_infinite_mass_with_b40_finite_size_misses :
    (17 / 10 : ℝ) < lambShiftAt 1 - (lamb_shift_qed_prediction.value : ℝ) := by
  obtain ⟨h1, -⟩ := twoTerm_infinite_mass_bracket
  obtain ⟨hS1, -⟩ := b40S_bracket
  obtain ⟨-, hP2⟩ := b40P12_bracket
  obtain ⟨hU1, -⟩ := twoLoopUnit_bracket
  obtain ⟨hF1, -⟩ := finiteSizeUnit_bracket
  have hq : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  have h2L : (1 / 10 : ℝ) < twoLoopSplittingAt 1 := by
    unfold twoLoopSplittingAt
    generalize b40S = s at hS1 ⊢
    generalize b40P12 = p at hP2 ⊢
    generalize twoLoopUnit_MHz = U at hU1 ⊢
    norm_num at hS1 hP2 hU1 ⊢
    nlinarith
  have hFS : (138 / 1000 : ℝ) < finiteSize2SAt 1 := by
    unfold finiteSize2SAt
    linarith
  have h3 := twoTerm_at_infinite_mass
  unfold lambShiftAt
  rw [hq]
  linarith

/-- **Control: at the `0.3` MHz tolerance, `B40` and the proton size are not resolved.**
The reduced-mass value WITHOUT them (`≈ 1057.688` MHz) is also within `0.3` MHz of the Eides
2001 value and of Lundeen–Pipkin 1981, `0.144`–`0.146` MHz below QED. So the registry bands
below test the reduced-mass prescription, not the two-loop or proton-size terms; those two
move the residual from `−0.145` to `+0.094` MHz. -/
theorem control_b40_finite_size_unresolved_at_tolerance :
    |(oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
        bbf2SAt reducedMassRatio) - (lamb_shift_qed_prediction.value : ℝ)| < 3 / 10 ∧
      |(oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
        bbf2SAt reducedMassRatio) - (lamb_shift_2s_2p.value : ℝ)| < 3 / 10 ∧
      (144 / 1000 : ℝ) < (lamb_shift_qed_prediction.value : ℝ) -
        (oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
          bbf2SAt reducedMassRatio) ∧
      (lamb_shift_qed_prediction.value : ℝ) -
        (oneLoop2SAt reducedMassRatio - oneLoop2P12At reducedMassRatio +
          bbf2SAt reducedMassRatio) < 146 / 1000 := by
  obtain ⟨h1, h2⟩ := oneLoop2S_bracket
  obtain ⟨h3, h4⟩ := oneLoop2P12_bracket
  obtain ⟨h5, h6⟩ := bbf2S_bracket
  have hq : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  have hm : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  rw [hq, hm]
  refine ⟨?_, ?_, by linarith, by linarith⟩
  · rw [abs_lt]; constructor <;> linarith
  · rw [abs_lt]; constructor <;> linarith

/-- **Control: the `(m_r/m_e)²` versus `(m_r/m_e)³` choice on the `2P₁/₂` magnetic-moment
term is visible.** Scaling that term by `r³` instead of `r²` would lower the splitting by
`C·(r² − r³)/8 ∈ (0.0092, 0.00922)` MHz, `9` times the width of
`lambShiftRecoilTwoLoop_bracket`'s window. -/
theorem control_magnetic_moment_prescription :
    (92 / 10 ^ 4 : ℝ) < oneLoopUnit_MHz * (reducedMassRatio ^ 2 - reducedMassRatio ^ 3) / 8 ∧
      oneLoopUnit_MHz * (reducedMassRatio ^ 2 - reducedMassRatio ^ 3) / 8 < 922 / 10 ^ 5 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  unfold oneLoopUnit_MHz
  rw [reducedMassRatio_eq]
  have hval : ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 *
      ((1836152673426 / 1837152673426 : ℝ) ^ 2 - (1836152673426 / 1837152673426) ^ 3) / 8 =
      ((1000000 / 137035999 : ℝ) ^ 3 * 3289841960 / 3 *
        ((1836152673426 / 1837152673426 : ℝ) ^ 2 - (1836152673426 / 1837152673426) ^ 3) / 8) /
        Real.pi := by
    field_simp
  rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
  norm_num at hπl hπu ⊢
  constructor <;> nlinarith

/-- **Control: the log-argument factor `m_e/m_r` is visible.** Its contribution
`r³ C ln r⁻¹ ∈ (0.0737, 0.0738)` MHz is `0.78` of the residual against QED; dropping it would
move the derived value to `≈ 1057.854` MHz. -/
theorem control_log_argument_piece :
    (737 / 10 ^ 4 : ℝ) < reducedMassRatio ^ 3 * oneLoopUnit_MHz * Real.log reducedMassRatio⁻¹ ∧
      reducedMassRatio ^ 3 * oneLoopUnit_MHz * Real.log reducedMassRatio⁻¹ < 738 / 10 ^ 4 := by
  obtain ⟨hl1, hl2⟩ := log_invReducedMass_bracket
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  unfold oneLoopUnit_MHz
  generalize Real.log reducedMassRatio⁻¹ = ℓ at hl1 hl2 ⊢
  rw [reducedMassRatio_eq]
  have hval : (1836152673426 / 1837152673426 : ℝ) ^ 3 *
      (((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960) * ℓ =
      ((1836152673426 / 1837152673426 : ℝ) ^ 3 * (1000000 / 137035999) ^ 3 * 3289841960 / 3) *
        ℓ / Real.pi := by
    field_simp
  rw [hval, lt_div_iff₀ Real.pi_pos, div_lt_iff₀ Real.pi_pos]
  norm_num at hπl hπu hl1 hl2 ⊢
  constructor <;> nlinarith

end PhysProof.LambShiftRecoilTwoLoop

/-! ## Registry entries -/

namespace PhysProof

/-- Phantom type: the derived reduced-mass + `B40` + proton-size Lamb shift against
Lundeen–Pipkin 1981. -/
inductive LambShiftRecoilTwoLoopTest : Type

/-- **Band `derived ± 0.3` MHz against Lundeen–Pipkin 1981.** The bound
`[1057.627, 1058.228]` is `LambShiftRecoilTwoLoop.lambShiftRecoilTwoLoop_MHz`'s kernel window
`(1057.927, 1057.928)` widened by the stated tolerance `0.3` MHz (the work item's
suggestion, fixed before the value was computed). The tolerance is a comparison band, not a
bound on omitted physics; at this tolerance `B40` and the proton size are not resolved
(`control_b40_finite_size_unresolved_at_tolerance`). The datum `lamb_shift_2s_2p` carries the
open s921 superseded-datum flag in `LambShiftTest`; the Bezginov et al. 2019 interval
`[1057.8266, 1057.8330]` also lies inside this band (`bezginov2019_interval_in_band` below),
so the pass does not depend on which datum is used. -/
noncomputable instance : TestablePrediction LambShiftRecoilTwoLoopTest where
  theoreticalBound := Set.Icc (1057627 / 1000) (1058228 / 1000)
  measurement := lamb_shift_2s_2p

/-- Lundeen–Pipkin's interval `[1057.836, 1057.854]` lies inside `derived ± 0.3` MHz. -/
theorem lambShiftRecoilTwoLoopTest_consistent :
    TestablePrediction.isConsistent (alpha := LambShiftRecoilTwoLoopTest) := by
  change lamb_shift_2s_2p.consistentWith (Set.Icc (1057627 / 1000) (1058228 / 1000))
  apply Measurement.consistentWith_Icc
  · simp [lamb_shift_2s_2p]; norm_num
  · simp [lamb_shift_2s_2p]; norm_num

/-- Phantom type: the same derived band against the Eides et al. 2001 QED value. -/
inductive LambShiftRecoilTwoLoopQedTest : Type

/-- **Band `derived ± 0.3` MHz against the Eides et al. 2001 QED value** (a cited
computation encoded as a `Measurement`, not measured). Same band as
`LambShiftRecoilTwoLoopTest`. -/
noncomputable instance : TestablePrediction LambShiftRecoilTwoLoopQedTest where
  theoreticalBound := Set.Icc (1057627 / 1000) (1058228 / 1000)
  measurement := lamb_shift_qed_prediction

/-- The Eides 2001 interval `[1057.829, 1057.837]` lies inside `derived ± 0.3` MHz. -/
theorem lambShiftRecoilTwoLoopQedTest_consistent :
    TestablePrediction.isConsistent (alpha := LambShiftRecoilTwoLoopQedTest) := by
  change lamb_shift_qed_prediction.consistentWith (Set.Icc (1057627 / 1000) (1058228 / 1000))
  apply Measurement.consistentWith_Icc
  · simp [lamb_shift_qed_prediction]; norm_num
  · simp [lamb_shift_qed_prediction]; norm_num

/-- **The registry bands are the derived window widened by `0.3` MHz.** The derived value is
in `[1057.927, 1057.928]`, both bands equal `Set.Icc (1057.927 − 0.3) (1057.928 + 0.3)`,
and the derived value lies inside the old `LambShiftTest` window `[1050, 1065]`. -/
theorem lamb_recoil_two_loop_band_matches_derived :
    LambShiftRecoilTwoLoop.lambShiftRecoilTwoLoop_MHz ∈
        Set.Icc (1057927 / 1000 : ℝ) (1057928 / 1000) ∧
      TestablePrediction.theoreticalBound (alpha := LambShiftRecoilTwoLoopTest) =
        Set.Icc (1057927 / 1000 - 3 / 10 : ℝ) (1057928 / 1000 + 3 / 10) ∧
      TestablePrediction.theoreticalBound (alpha := LambShiftRecoilTwoLoopQedTest) =
        Set.Icc (1057927 / 1000 - 3 / 10 : ℝ) (1057928 / 1000 + 3 / 10) ∧
      LambShiftRecoilTwoLoop.lambShiftRecoilTwoLoop_MHz ∈
        TestablePrediction.theoreticalBound (alpha := LambShiftTest) := by
  obtain ⟨h1, h2⟩ := LambShiftRecoilTwoLoop.lambShiftRecoilTwoLoop_bracket
  refine ⟨⟨h1.le, h2.le⟩, ?_, ?_, ?_⟩
  · change Set.Icc (1057627 / 1000 : ℝ) (1058228 / 1000) = _
    norm_num
  · change Set.Icc (1057627 / 1000 : ℝ) (1058228 / 1000) = _
    norm_num
  · change LambShiftRecoilTwoLoop.lambShiftRecoilTwoLoop_MHz ∈ Set.Icc (1050 : ℝ) 1065
    exact ⟨by linarith, by linarith⟩

/-- **Refutation: the infinite-mass two-term value at the same tolerance.** The band
`[1059.0337, 1059.6342]` is `twoTerm_infinite_mass_bracket`'s window widened by the same
`0.3` MHz; Lundeen–Pipkin's interval `[1057.836, 1057.854]` lies outside it, so an
infinitely heavy proton fails the test the reduced-mass value passes. -/
theorem lamb_infinite_mass_two_term_band_refuted :
    ¬ lamb_shift_2s_2p.consistentWith (Set.Icc (10590337 / 10 ^ 4 : ℝ) (10596342 / 10 ^ 4)) := by
  rw [Measurement.consistentWith_Icc_iff]
  rintro ⟨h, -⟩
  have hv : (lamb_shift_2s_2p.value : ℝ) - lamb_shift_2s_2p.uncertainty = 1057836 / 1000 := by
    simp [lamb_shift_2s_2p]
    norm_num
  rw [hv] at h
  norm_num at h

/-- The refutation band is the infinite-mass window widened by `0.3` MHz. -/
theorem lamb_infinite_mass_band_matches_derived :
    lamb_w6_twoTerm2S2P_MHz ∈ Set.Icc (10593337 / 10 ^ 4 : ℝ) (10593342 / 10 ^ 4) ∧
      Set.Icc (10590337 / 10 ^ 4 : ℝ) (10596342 / 10 ^ 4) =
        Set.Icc (10593337 / 10 ^ 4 - 3 / 10 : ℝ) (10593342 / 10 ^ 4 + 3 / 10) := by
  obtain ⟨h1, h2⟩ := LambShiftRecoilTwoLoop.twoTerm_infinite_mass_bracket
  exact ⟨⟨h1.le, h2.le⟩, by norm_num⟩

/-- **The registry pass does not hinge on the flagged 1981 datum.** The Bezginov et al. 2019
`1σ` interval `[1057.8266, 1057.8330]` MHz (`1057.8298(32)`, a plain cited literal, not a
`Measurement` row) lies inside the band of `LambShiftRecoilTwoLoopTest`, as does
Lundeen–Pipkin's (`lambShiftRecoilTwoLoopTest_consistent`). -/
theorem bezginov2019_interval_in_band :
    Set.Icc (10578266 / 10 ^ 4 : ℝ) (10578330 / 10 ^ 4) ⊆
      TestablePrediction.theoreticalBound (alpha := LambShiftRecoilTwoLoopTest) := by
  change Set.Icc (10578266 / 10 ^ 4 : ℝ) (10578330 / 10 ^ 4) ⊆
    Set.Icc (1057627 / 1000 : ℝ) (1058228 / 1000)
  exact Set.Icc_subset_Icc (by norm_num) (by norm_num)

end PhysProof

/-! ## Inline checks -/

namespace PhysProof.LambShiftRecoilTwoLoop

#check reducedMassRatio_eq
#check log_alphaInv_bracket
#check twoTerm_at_infinite_mass
#check b40S_eq
#check lambShiftRecoilTwoLoop_bracket
#check lambShiftRecoilTwoLoop_vs_qed
#check lamb_recoil_two_loop_gap_matches_derived
#check PhysProof.lambShiftRecoilTwoLoopTest_consistent
#check PhysProof.lamb_infinite_mass_two_term_band_refuted

/-- At `r = 1` the finite-size shift is its infinite-mass unit. -/
example : finiteSize2SAt 1 = finiteSizeUnit_MHz := by
  unfold finiteSize2SAt
  ring

/-- At `r = 1` the log-argument correction vanishes: `ln 1⁻¹ = 0`. -/
example : Real.log (1 : ℝ)⁻¹ = 0 := by simp

/-- The reduced-mass ratio is strictly between `0.99945` and `1`. -/
example : (99945 / 100000 : ℝ) < reducedMassRatio ∧ reducedMassRatio < 1 := by
  rw [reducedMassRatio_eq]
  constructor <;> norm_num

/-- The reduced-mass factors lower the splitting: the derived value is below the
infinite-mass two-term value. -/
example : lambShiftRecoilTwoLoop_MHz < lamb_w6_twoTerm2S2P_MHz := by
  have h1 := lambShiftRecoilTwoLoop_bracket.2
  have h2 := twoTerm_infinite_mass_bracket.1
  linarith

/-- `B40(S)` is positive and `B40(2P₁/₂)` is about a fifth of it. -/
example : 0 < b40P12 ∧ b40P12 < b40S / 4 := by
  obtain ⟨h1, -⟩ := b40S_bracket
  obtain ⟨h3, h4⟩ := b40P12_bracket
  constructor <;> linarith

assert_pure_kernel reducedMassRatio_eq
assert_pure_kernel reducedMassRatio_matches_hydrogenSpectrum
assert_pure_kernel log_invReducedMass_bracket
assert_pure_kernel log_alphaInv_bracket
assert_pure_kernel pi_sq_bracket
assert_pure_kernel lambShiftLeadingOrder_eq
assert_pure_kernel oneLoopUnit_eq_codata
assert_pure_kernel bbf_eq_codata
assert_pure_kernel comptonBar_bracket
assert_pure_kernel oneLoop2SAt_one
assert_pure_kernel oneLoop2P12At_one
assert_pure_kernel twoTerm_at_infinite_mass
assert_pure_kernel b40P12_eq
assert_pure_kernel b40S_eq
assert_pure_kernel b40S_bracket
assert_pure_kernel b40P12_bracket
assert_pure_kernel twoLoopUnit_bracket
assert_pure_kernel finiteSizeUnit_bracket
assert_pure_kernel oneLoop2S_bracket
assert_pure_kernel oneLoop2P12_bracket
assert_pure_kernel bbf2S_bracket
assert_pure_kernel twoLoopSplitting_bracket
assert_pure_kernel finiteSize2S_bracket
assert_pure_kernel twoTerm_infinite_mass_bracket
assert_pure_kernel lambShiftRecoilTwoLoop_bracket
assert_pure_kernel lambShiftRecoilTwoLoop_vs_qed
assert_pure_kernel lambShiftRecoilTwoLoop_vs_lundeenPipkin
assert_pure_kernel lambShiftRecoilTwoLoop_vs_bezginov2019
assert_pure_kernel lamb_recoil_two_loop_gap_matches_derived
assert_pure_kernel lamb_recoil_two_loop_decomposition
assert_pure_kernel control_residual_exceeds_nine_hundredths
assert_pure_kernel control_infinite_mass_with_b40_finite_size_misses
assert_pure_kernel control_b40_finite_size_unresolved_at_tolerance
assert_pure_kernel control_magnetic_moment_prescription
assert_pure_kernel control_log_argument_piece
assert_pure_kernel PhysProof.lambShiftRecoilTwoLoopTest_consistent
assert_pure_kernel PhysProof.lambShiftRecoilTwoLoopQedTest_consistent
assert_pure_kernel PhysProof.lamb_recoil_two_loop_band_matches_derived
assert_pure_kernel PhysProof.lamb_infinite_mass_two_term_band_refuted
assert_pure_kernel PhysProof.lamb_infinite_mass_band_matches_derived
assert_pure_kernel PhysProof.bezginov2019_interval_in_band

end PhysProof.LambShiftRecoilTwoLoop

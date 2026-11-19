/- @dashboard
id: neutron_lifetime_master_formula
label: Neutron lifetime from G_F, m_e, V_ud and λ (master formula)
domain: particle_physics
phase: 4
difficulty: easy
blocks:
blockedBy: particle_zoo_test, higgs_test, cp_violation_test
desc: Evaluates the neutron-decay master formula τ_n = K / (f (1 + RC) |V_ud|² (1 + 3λ²)) with K = 2π³ħ / (G_F² m_e⁵) built from three in-tree literals (the muon-decay G_F of HiggsTest, the CODATA 2022 electron mass and the SI-exact Planck constant of ParticleZooTest), the in-tree CKM global-fit |V_ud| of CPViolationTest, the PDG average λ = g_A/g_V = −1.2754, and cited theory numbers (the rate function f = 1.6887 and the total radiative correction RC, for which three published evaluations are used: the Seng et al. dispersive 0.03992, Czarnecki–Marciano–Sirlin's own 2019 value 0.03947 and the 2006 value 0.03886). Proves K ∈ [8611.2525, 8611.2527] s, τ_n ∈ [878.43, 878.44] s at the central inputs with the dispersive RC (0.04 s from the PDG average 878.4 s; 878.82 s with the CMS 2019 RC), τ_n ∈ [876.4, 880.5] s over the ±1σ box with the dispersive RC and [876.4, 880.93] s when the RC range also covers the CMS 2019 value, and that the NIST beam value 887.7 s lies more than three of its own combined standard deviations above every value in both boxes; in the second box the margin is about 0.04 s, and it fails just outside it.
relevance: The bottle and beam neutron-lifetime methods disagree by about 9 s. The master formula ties τ_n to quantities measured without timing neutrons (G_F from the muon lifetime, |V_ud|, and λ from decay asymmetries), so it is an independent referee. Here the referee's verdict is a kernel-checked interval statement over the input box, not a single central number.
diffRationale: Exact rational interval arithmetic; π enters only as π², bracketed with Mathlib's 20-digit π bounds. The box enclosure is a monotonicity argument on a product of four positive factors.
ref: Czarnecki, Marciano & Sirlin, Phys. Rev. Lett. 120, 202002 (2018); Czarnecki, Marciano & Sirlin, Phys. Rev. D 100, 073008 (2019); Seng, Gorchtein, Patel & Ramsey-Musolf, Phys. Rev. Lett. 121, 241804 (2018); Marciano & Sirlin, Phys. Rev. Lett. 96, 032002 (2006); Yue et al., Phys. Rev. Lett. 111, 222501 (2013); S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
links:
  - Czarnecki, Marciano & Sirlin 2018, Neutron Lifetime and Axial Coupling Connection | https://doi.org/10.1103/PhysRevLett.120.202002 | paper
  - Czarnecki, Marciano & Sirlin 2019, Radiative Corrections to Neutron and Nuclear Beta Decays Revisited | https://arxiv.org/abs/1907.06737 | paper
  - Seng, Gorchtein, Patel & Ramsey-Musolf 2018, Reduced hadronic uncertainty in the determination of V_ud | https://arxiv.org/abs/1807.10197 | paper
  - Yue et al. 2013, Improved Determination of the Neutron Lifetime | https://doi.org/10.1103/PhysRevLett.111.222501 | paper
-/

/- PLAIN
Think of a radioactive hourglass whose sand grains are neutrons. Two labs time it
two ways. One counts how many neutrons are left in a bottle after a while; the
other counts the protons that come out of a passing beam. The bottle says about
878 seconds, the beam says about 888. Who is right? There is a third way that
uses no stopwatch on neutrons at all: the decay rate is fixed by the strength of
the weak force (measured from muon decays), the electron's mass, one entry of the
quark-mixing table, and a ratio measured from which way the electrons fly. Put
those into the textbook formula and the hourglass should run out in about 878.4
to 878.8 seconds, depending on which theory group's 4% radiative correction you
use. Even when every input is pushed to the edge of its error bar, the answer
stays between 876.4 and 880.9 seconds, on the bottle's side. The beam's 887.7 is
more than three of its own error bars away from all of those, but only just: with
the theorists' own correction pushed to the edge, the margin is a few hundredths of
a second.
confidence: 70
breaks: The formula is not derived here: two of its factors, the phase-space number f and the 4% radiative correction, are taken from theory papers and only their stated values are used. Three published evaluations of that correction disagree by more than their error bars; the central number uses the one most favourable to the bottle (Seng et al.'s dispersive 0.03992). With Czarnecki, Marciano and Sirlin's own 2019 value 0.03947 pushed to its −1σ edge the box reaches 880.92 s and the beam gap is 3.02 error bars, a margin that disappears at the edge of their AdS value or if their printed master-formula constant 4906.4 s is used instead of the one recomputed here. The 0.04 s match with the bottle average is luck within a 2 s spread of the inputs, not precision. The verdict also leans on the quark-mixing entry being the global-fit value; with the direct value and the older radiative correction, the beam value is only about two error bars away.
-/

import Mathlib.Analysis.Real.Pi.Bounds
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.ParticlePhysics.HiggsTest
import PhysProof.Validation.ParticlePhysics.CPViolationTest
import PhysProof.Util.AssertPureKernel

/-!
# The neutron lifetime from the master formula

`ParticleZooTest.neutron_lifetime` records the PDG 2024 average `τ_n = 878.4 ± 0.5 s`.
That average is dominated by ultracold-neutron storage ("bottle") experiments; the
NIST in-beam measurement (Yue et al., Phys. Rev. Lett. 111, 222501 (2013)) gives
`887.7 ± 1.2 (stat) ± 1.9 (syst) s`. This module evaluates the Standard Model
master formula, which predicts `τ_n` from inputs that do not time neutrons.

## The formula

Czarnecki, Marciano & Sirlin, Phys. Rev. Lett. 120, 202002 (2018), eq. (1)
(units `ħ = c = 1`):

  `1/τ_n = G_F² |V_ud|² m_e⁵ / (2π³) · (1 + 3λ²) · (1 + RC) · f`,

so `τ_n = K / (f (1 + RC) |V_ud|² (1 + 3λ²))` with `K = 2π³ ħ / (G_F² m_e⁵)`. With
`G_F` in MeV⁻², `m_e` in MeV and `ħ` in MeV·s, `K` is in seconds. Because
`ħ = h / 2π` and `h` is exact in the 2019 SI, `K = π² h / (G_F² m_e⁵)` is `π²` times
an exact rational (`masterK_eq`).

## Inputs

In-tree literals (not restated here):
* `G_F = 1.1663785 × 10⁻⁵ GeV⁻²`: `HiggsTest.fermiConstant_GeVm2` (the muon-decay
  Fermi constant), divided by `10⁶` to get MeV⁻².
* `m_e = 0.51099895069 MeV`: `ParticleZooTest.electron_mass_mev` (CODATA 2022).
* `h = 4.135667696… × 10⁻²¹ MeV·s`: `ParticleZooTest.planck_h_MeVs` (SI-exact).
* `|V_ud| = 0.97435 ± 0.00016`: `CPViolationTest.ckm_vud`, the PDG 2022 CKM
  **global-fit** value. The global fit leans on three-generation unitarity; the
  PDG 2022 direct superallowed value is `0.97373 ± 0.00031` (quoted in that file's
  docstring and used below as `vudDirect`).

Plain rationals introduced here (no new `Measurement`):
* `λ = g_A/g_V = −1.2754 ± 0.0013` (`lambdaPDG`), the PDG 2024 average, whose error
  includes a scale factor `S = 2.7`. Only `λ²` enters the formula, so the sign
  convention is immaterial (`lifetimeAt_neg_lambda`).
* `f = 1.6887 ± 0.0001` (`phaseSpaceF`), the statistical rate function, as given by
  Czarnecki, Marciano & Sirlin (2018).
* Three evaluations of the total neutron radiative correction `RC` are used. They
  differ by more than their quoted errors, and the choice matters for the beam verdict:
  - `RC = 0.03992 ± 0.00022` (`radCorrDR`): the dispersion-relation result of Seng,
    Gorchtein, Patel & Ramsey-Musolf, Phys. Rev. Lett. 121, 241804 (2018) (inner
    correction `Δ_R^V = 0.02467(22)`), **as quoted** by Czarnecki, Marciano & Sirlin,
    Phys. Rev. D 100, 073008 (2019), eq. (35) and Table I line 1. CMS 2019 quote it for
    comparison; it is not their own evaluation.
  - `RC = 0.03947 ± 0.00032` (`radCorrCMS19`): Czarnecki, Marciano & Sirlin's own value
    in that 2019 paper (Table I line 5, the average of their AdS/Bjorken-sum-rule value
    `0.03942(32)`, eq. (33), and their three-resonance value `0.03952(32)`), which they
    use for their implications section.
  - `RC = 0.03886 ± 0.00038` (`radCorrMS06`): the 2006 Marciano & Sirlin evaluation
    (Phys. Rev. Lett. 96, 032002, inner correction `Δ_R^V = 0.02361(38)`), as used in
    Czarnecki, Marciano & Sirlin (2018) and listed in Table I line 2 of the 2019 paper.
* Beam value `887.7 s`, `1.2 s` statistical, `1.9 s` systematic (`beamLifetime`,
  `beamStat`, `beamSyst`).

## What is proved (kernel-checked, standard axioms only)

* `masterK_mem`: `K ∈ [8611.2525, 8611.2527] s`, hence `K ∈ [8611.25, 8611.26] s`
  (`masterK_mem_target`).
* `tauPredicted_mem`: at the central inputs, `τ_n ∈ [878.43, 878.44] s`;
  `tauPredicted_mem_target`: `τ_n ∈ [877, 880] s`;
  `tauPredicted_near_pdg`: `|τ_n − 878.4 s| < 0.05 s`.
* `lifetimeAt_mem_box`: for every `(f, RC, V_ud, λ)` in the box
  `f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]` (the Seng et al. dispersive value
  ±1σ), `V_ud ∈ [0.97419, 0.97451]`, `λ ∈ [−1.2767, −1.2741]` (each input's cited ±1σ
  range, all varied at once), the formula gives `τ_n ∈ [876.4, 880.5] s`.
* `beam_excluded_over_box`: for every input in that box, `τ_n < 887.7 s` and
  `(887.7 − τ_n)² > 9 (1.2² + 1.9²)`, i.e. the beam value is more than three combined
  beam standard deviations (`√(1.2² + 1.9²) ≈ 2.25 s`) above the prediction.
* `lifetimeAt_mem_jointRCBox`, `beam_excluded_over_jointRCBox`: on the box that widens
  the `RC` range to `[0.03915, 0.04014]`, covering both the Seng et al. value ±1σ and
  Czarnecki, Marciano & Sirlin's own 2019 value `0.03947 ± 0.00032`, `τ_n ∈ [876.4,
  880.93] s` and the beam value is still more than three combined beam deviations above
  every value. The margin is thin: the box maximum is `880.920 s` against the
  three-deviation line at `880.958 s`.
* `beam_not_three_sigma_at_adsBjSR_corner`: the three-deviation statement fails just
  outside that box. At `RC = 0.03910` (the lower ±1σ edge of CMS 2019's AdS/Bjorken
  value `0.03942(32)`, eq. (33)) with the other inputs at their long-lifetime edges,
  `τ_n ≈ 880.962 s` and `(887.7 − τ_n)² < 9 (1.2² + 1.9²)`.
* `lifetime_cms19_mem`: with CMS 2019's own `RC = 0.03947` the central value is in
  `[878.81, 878.82] s`.
* `lifetimeAt_mem_wideBox`, `beam_excluded_over_wideBox`: on the wider box that also
  covers the older radiative correction (`RC ∈ [0.03848, 0.04014]`) and the direct
  superallowed `V_ud` (`V_ud ∈ [0.97342, 0.97451]`), `τ_n ∈ [876.4, 883] s` and the beam
  value is more than two combined beam standard deviations above every value.
* `lifetime_ms06_mem`, `lifetime_directVud_mem`: the central value with the older RC
  is in `[879.33, 879.34] s`, with the direct `V_ud` in `[879.55, 879.56] s`; both are
  inside `[877, 880]`.
* Controls: `lifetime_without_radiative_correction_mem` (dropping `RC` gives
  `[913.50, 913.51] s`, outside `[877, 880]`), `lifetime_pre2002_gA_mem` (the pre-2002
  axial-coupling average `|λ| = 1.2637` gives `[891.95, 891.96] s`, also outside), and
  `beam_not_mem_window`.
* `neutronLifetimeMasterFormulaTest_consistent`: the PDG interval `[877.9, 878.9] s`
  lies inside the box enclosure `[876.4, 880.5] s` (it also lies inside the wider
  `JointRCBox` enclosure `[876.4, 880.93] s`; the registry keeps the narrower band,
  which is the harder consistency test).

## What is not proved

* The master formula, `f` and `RC` are cited, not derived. In particular the
  radiative correction is a 4% effect (`lifetime_without_radiative_correction_mem`
  shows it is load-bearing) and its value is taken from the literature.
* Which `RC` to use is not settled here. The central prediction and `InputBox` use
  the Seng et al. dispersive value, the evaluation most favourable to excluding the beam
  value among the three listed above. Czarnecki, Marciano & Sirlin's own 2019 value
  `0.03947(32)` lies below `InputBox`'s `RC` range; with it the ±1σ box reaches
  `880.92 s` instead of `880.45 s`, and the three-deviation beam verdict survives
  (`beam_excluded_over_jointRCBox`) with about `0.04 s` to spare
  (`3.02` beam deviations). It fails at the lower edge of their AdS/Bjorken value
  (`beam_not_three_sigma_at_adsBjSR_corner`), and with the 2006 value and the direct
  `V_ud` it is only more than two deviations (`beam_excluded_over_wideBox`).
* `K` is computed here from the in-tree `G_F` and `m_e`, not taken from the papers'
  rounded master-formula constants. `K / (f (1 + RC))` at `RC = 0.03886` is
  `4908.59 s`, matching the `4908.6(1.9) s` of Czarnecki, Marciano & Sirlin (2018),
  eq. (2). At `RC = 0.03947` it is `4905.71 s`, while CMS 2019 eq. (49) prints
  `4906.4(1.7) s` for the same `RC`; the `0.7 s` difference is not explained here. Had
  `4906.4 s` been used, the box maximum would move up by about `0.12 s` and the
  three-deviation margin of `beam_excluded_over_jointRCBox` would be gone. These
  numbers are a Python recomputation, not kernel statements.
* The box is a worst-case range (all inputs moved together to their ±1σ edges), not a
  statistical confidence interval; no correlations or probability distributions are
  modelled. The uncertainties of `G_F`, `m_e` and `h` are not propagated (`h` is exact;
  the other two are below `10⁻⁶` relative and move `τ_n` by well under `0.01 s`, an
  estimate that is not proved here).
* Independence of the inputs from `τ_n` is cited, not checked: `G_F` comes from the
  muon lifetime and `λ` from decay-asymmetry measurements. The CKM global fit's
  `V_ud` is a fit output; to our reading of the PDG 2022 CKM review its direct `V_ud`
  input is the superallowed nuclear average, but that has not been verified
  line by line here.
* The `0.04 s` agreement with the PDG average is well inside the `≈ 2 s` half-width of
  the box enclosure; it is not evidence of precision beyond that width.
* The beam-exclusion statements compare the prediction with the beam value and its
  quoted uncertainties only. They say nothing about which experimental systematic,
  if any, causes the bottle–beam difference, and nothing about exotic decay channels.
* The work item proposed splitting `1 + RC = (1 + δ_R′)(1 + Δ_R)` with
  `δ_R′ = 0.014902`; that value was not found in the two Czarnecki–Marciano–Sirlin
  papers consulted, so this module uses the total `RC` values those papers quote
  (their own and the Seng et al. value they compare against) instead.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.NeutronLifetimeMasterFormula

open PhysProof

/-! ## The constant `K = 2π³ħ / (G_F² m_e⁵)` -/

/-- Reduced Planck constant in MeV·s, `ħ = h / 2π`, from the SI-exact
    `ParticleZooTest.planck_h_MeVs`. -/
noncomputable def hbarMeVs : ℝ := (planck_h_MeVs : ℝ) / (2 * Real.pi)

/-- The muon-decay Fermi constant `HiggsTest.fermiConstant_GeVm2` converted from
    GeV⁻² to MeV⁻² (divide by `10⁶`). -/
noncomputable def gFermiMeVm2 : ℝ := fermiConstant_GeVm2 / 10 ^ 6

/-- **The master-formula time scale** `K = 2π³ ħ / (G_F² m_e⁵)` in seconds, with
    `G_F` in MeV⁻² and `m_e = electron_mass_mev` in MeV. This is the lifetime a
    neutron would have if `f (1 + RC) |V_ud|² (1 + 3λ²)` were `1`. -/
noncomputable def masterK : ℝ :=
  2 * Real.pi ^ 3 * hbarMeVs / (gFermiMeVm2 ^ 2 * (electron_mass_mev.value : ℝ) ^ 5)

/-- The exact rational `h / (G_F² m_e⁵)` (MeV·s · MeV⁻¹ = s), from the in-tree
    literals `planck_h_MeVs`, `1.1663785 × 10⁻¹¹ MeV⁻²` and `0.51099895069 MeV`. -/
def kCoeff : ℚ :=
  planck_h_MeVs / ((11663785 / 10 ^ 18) ^ 2 * (51099895069 / 10 ^ 11) ^ 5)

/-- `K = π² · h / (G_F² m_e⁵)`: the `2π³` of the phase-space integral and the `2π`
    of `ħ = h/2π` cancel to `π²`, leaving an exact rational coefficient. -/
theorem masterK_eq : masterK = Real.pi ^ 2 * (kCoeff : ℝ) := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  unfold masterK hbarMeVs gFermiMeVm2 kCoeff
  simp only [fermiConstant_GeVm2, electron_mass_mev]
  push_cast
  field_simp
  ring

/-- The rational coefficient `h / (G_F² m_e⁵) = 872.50230454913… s`, bracketed to
    `10⁻⁷ s` by `norm_num`. -/
theorem kCoeff_bounds :
    (8725023045 / 10000000 : ℚ) ≤ kCoeff ∧ kCoeff ≤ 8725023046 / 10000000 := by
  constructor <;> norm_num [kCoeff, planck_h_MeVs]

/-- `π² ∈ [9.869604401, 9.869604402]`, from Mathlib's 20-digit bounds
    `Real.pi_gt_d20` and `Real.pi_lt_d20`. -/
theorem pi_sq_bounds :
    (9869604401 / 10 ^ 9 : ℝ) ≤ Real.pi ^ 2 ∧ Real.pi ^ 2 ≤ 9869604402 / 10 ^ 9 := by
  have h1 := Real.pi_gt_d20
  have h2 := Real.pi_lt_d20
  norm_num at h1 h2
  constructor <;> nlinarith [Real.pi_pos]

/-- **`K ∈ [8611.2525, 8611.2527] s`** (true value `8611.25258… s`), as exact
    arithmetic from the in-tree `G_F`, `m_e`, the SI-exact `h` and the Mathlib
    `π` bounds. -/
theorem masterK_mem :
    masterK ∈ Set.Icc (86112525 / 10 ^ 4 : ℝ) (86112527 / 10 ^ 4) := by
  rw [masterK_eq]
  obtain ⟨hp1, hp2⟩ := pi_sq_bounds
  obtain ⟨hk1, hk2⟩ := kCoeff_bounds
  have hk1' := (Rat.cast_le (K := ℝ)).mpr hk1
  have hk2' := (Rat.cast_le (K := ℝ)).mpr hk2
  push_cast at hk1' hk2'
  constructor <;> nlinarith

/-- The item's target form: `K = 8611.25 s` to the hundredth of a second,
    `K ∈ [8611.25, 8611.26] s`. -/
theorem masterK_mem_target :
    masterK ∈ Set.Icc (861125 / 100 : ℝ) (861126 / 100) := by
  obtain ⟨h1, h2⟩ := masterK_mem
  constructor <;> linarith

/-! ## The lifetime as a function of the four non-`K` inputs -/

/-- **The master formula** `τ_n = K / (f (1 + RC) V² (1 + 3λ²))` in seconds, as a
    function of the rate function `f`, the total radiative correction `RC`, the CKM
    element `V = |V_ud|` and `λ = g_A/g_V`. -/
noncomputable def lifetimeAt (f rc v lam : ℝ) : ℝ :=
  masterK / (f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2))

/-- Only `λ²` enters: the lifetime cannot tell the sign convention of `g_A/g_V`. -/
theorem lifetimeAt_neg_lambda (f rc v lam : ℝ) :
    lifetimeAt f rc v (-lam) = lifetimeAt f rc v lam := by
  simp [lifetimeAt]

/-- Interval step used by every enclosure below: if the denominator `D` is positive,
    `lo · D ≤ 8611.2525` and `8611.2527 ≤ hi · D`, then `K / D ∈ [lo, hi]`. -/
theorem lifetimeAt_mem_Icc_of (f rc v lam lo hi : ℝ)
    (hD : 0 < f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2))
    (hlo : lo * (f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2)) ≤ 86112525 / 10 ^ 4)
    (hhi : 86112527 / 10 ^ 4 ≤ hi * (f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2))) :
    lifetimeAt f rc v lam ∈ Set.Icc lo hi := by
  obtain ⟨hK1, hK2⟩ := masterK_mem
  unfold lifetimeAt
  constructor
  · rw [le_div_iff₀ hD]; linarith
  · rw [div_le_iff₀ hD]; linarith

/-- Product of two nonnegative intervals. -/
theorem mul_mem_Icc_of_nonneg {a b alo ahi blo bhi : ℝ}
    (ha : a ∈ Set.Icc alo ahi) (hb : b ∈ Set.Icc blo bhi)
    (h0a : 0 ≤ alo) (h0b : 0 ≤ blo) :
    a * b ∈ Set.Icc (alo * blo) (ahi * bhi) :=
  ⟨mul_le_mul ha.1 hb.1 h0b (h0a.trans ha.1),
   mul_le_mul ha.2 hb.2 (h0b.trans hb.1) ((h0a.trans ha.1).trans ha.2)⟩

/-! ## Inputs introduced here (plain rationals) -/

/-- Statistical rate function `f = 1.6887 ± 0.0001` (Czarnecki, Marciano & Sirlin,
    Phys. Rev. Lett. 120, 202002 (2018), quoting Wilkinson's analysis). -/
def phaseSpaceF : ℚ := 16887 / 10000

/-- Total neutron radiative correction `RC = 0.03992 ± 0.00022` from the dispersion-
    relation evaluation of Seng, Gorchtein, Patel & Ramsey-Musolf, Phys. Rev. Lett. 121,
    241804 (2018) (`Δ_R^V = 0.02467(22)`), as quoted by Czarnecki, Marciano & Sirlin,
    Phys. Rev. D 100, 073008 (2019), arXiv:1907.06737, eq. (35) and Table I line 1.
    CMS 2019 quote it for comparison; their own value is `radCorrCMS19`. Of the three
    evaluations used here it gives the shortest lifetime. -/
def radCorrDR : ℚ := 3992 / 100000

/-- Czarnecki, Marciano & Sirlin's own total `RC = 0.03947 ± 0.00032` (Phys. Rev. D 100,
    073008 (2019), Table I line 5: the average of their AdS/Bjorken-sum-rule value
    `radCorrAdS` and their three-resonance value `0.03952(32)`). -/
def radCorrCMS19 : ℚ := 3947 / 100000

/-- Czarnecki, Marciano & Sirlin's AdS/Bjorken-sum-rule total `RC = 0.03942 ± 0.00032`
    (Phys. Rev. D 100, 073008 (2019), eq. (33)); used for the edge case
    `beam_not_three_sigma_at_adsBjSR_corner`. -/
def radCorrAdS : ℚ := 3942 / 100000

/-- The 2006 total `RC = 0.03886 ± 0.00038` of Marciano & Sirlin, Phys. Rev. Lett. 96,
    032002 (2006) (`Δ_R^V = 0.02361(38)`), as used by Czarnecki, Marciano & Sirlin (2018)
    and listed in Table I line 2 of their 2019 paper. -/
def radCorrMS06 : ℚ := 3886 / 100000

/-- `λ = g_A/g_V = −1.2754 ± 0.0013` (PDG 2024 average, error includes `S = 2.7`;
    S. Navas et al., Phys. Rev. D 110, 030001 (2024)). -/
def lambdaPDG : ℚ := -12754 / 10000

/-- The pre-2002 axial-coupling average `|λ| = 1.2637(21)` quoted by Czarnecki,
    Marciano & Sirlin (2018); used only as a control. -/
def lambdaPre2002 : ℚ := -12637 / 10000

/-- Direct superallowed `|V_ud| = 0.97373 ± 0.00031` (PDG 2022 CKM review; quoted in
    the `CPViolationTest.ckm_vud` docstring). -/
def vudDirect : ℚ := 97373 / 100000

/-- NIST in-beam neutron lifetime `887.7 s` (Yue et al., Phys. Rev. Lett. 111,
    222501 (2013)). -/
def beamLifetime : ℚ := 8877 / 10

/-- Statistical uncertainty of `beamLifetime`, `1.2 s`. -/
def beamStat : ℚ := 12 / 10

/-- Systematic uncertainty of `beamLifetime`, `1.9 s`. -/
def beamSyst : ℚ := 19 / 10

/-- **The predicted neutron lifetime** at the central inputs: `f = 1.6887`,
    `RC = 0.03992`, `|V_ud| = ckm_vud.value = 0.97435`, `λ = −1.2754`. -/
noncomputable def tauPredicted : ℝ :=
  lifetimeAt phaseSpaceF radCorrDR ckm_vud.value lambdaPDG

/-! ## Central values -/

/-- **`τ_n ∈ [878.43, 878.44] s` at the central inputs** (true value `878.4385 s`). -/
theorem tauPredicted_mem :
    tauPredicted ∈ Set.Icc (87843 / 100 : ℝ) (87844 / 100) := by
  unfold tauPredicted
  simp only [phaseSpaceF, radCorrDR, lambdaPDG, ckm_vud]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-- The item's target window: `τ_n ∈ [877, 880] s`. -/
theorem tauPredicted_mem_target : tauPredicted ∈ Set.Icc (877 : ℝ) 880 := by
  obtain ⟨h1, h2⟩ := tauPredicted_mem
  constructor <;> linarith

/-- The central prediction is within `0.05 s` of the PDG 2024 average `878.4 s`
    (`neutron_lifetime.value`). This is far inside the `≈ 2 s` spread of
    `lifetimeAt_mem_box`, so it is agreement, not a precision test. -/
theorem tauPredicted_near_pdg :
    |tauPredicted - (neutron_lifetime.value : ℝ)| < 1 / 20 := by
  obtain ⟨h1, h2⟩ := tauPredicted_mem
  simp only [neutron_lifetime]
  push_cast
  rw [abs_lt]
  constructor <;> linarith

/-- With the older radiative correction `RC = 0.03886` the central value is
    `879.335 s`, in `[879.33, 879.34]`. -/
theorem lifetime_ms06_mem :
    lifetimeAt phaseSpaceF radCorrMS06 ckm_vud.value lambdaPDG ∈
      Set.Icc (87933 / 100 : ℝ) (87934 / 100) := by
  simp only [phaseSpaceF, radCorrMS06, lambdaPDG, ckm_vud]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-- With Czarnecki, Marciano & Sirlin's own 2019 value `RC = 0.03947` the central value
    is `878.819 s`, in `[878.81, 878.82]`. -/
theorem lifetime_cms19_mem :
    lifetimeAt phaseSpaceF radCorrCMS19 ckm_vud.value lambdaPDG ∈
      Set.Icc (87881 / 100 : ℝ) (87882 / 100) := by
  simp only [phaseSpaceF, radCorrCMS19, lambdaPDG, ckm_vud]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-- With the direct superallowed `|V_ud| = 0.97373` in place of the global fit the
    central value is `879.557 s`, in `[879.55, 879.56]`. -/
theorem lifetime_directVud_mem :
    lifetimeAt phaseSpaceF radCorrDR vudDirect lambdaPDG ∈
      Set.Icc (87955 / 100 : ℝ) (87956 / 100) := by
  simp only [phaseSpaceF, radCorrDR, lambdaPDG, vudDirect]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-! ## The input box -/

/-- The ±1σ input box: `f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]` (the Seng et
    al. dispersive `radCorrDR` ± its uncertainty; Czarnecki, Marciano & Sirlin's own
    2019 value `0.03947` lies below this range, see `JointRCBox`),
    `V ∈ [0.97419, 0.97451]` (global-fit `ckm_vud` ± its uncertainty),
    `λ ∈ [−1.2767, −1.2741]`. A deterministic range, not a probability model. -/
def InputBox (f rc v lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3970 / 100000 : ℝ) (4014 / 100000) ∧
  v ∈ Set.Icc (97419 / 100000 : ℝ) (97451 / 100000) ∧
  lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000)

/-- As `InputBox`, but with `RC ∈ [0.03915, 0.04014]`, the union of the Seng et al.
    range `radCorrDR ± 0.00022` and Czarnecki, Marciano & Sirlin's own 2019 range
    `radCorrCMS19 ± 0.00032` (the two overlap). `f`, the global-fit `V` and `λ` keep
    their ±1σ ranges. -/
def JointRCBox (f rc v lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3915 / 100000 : ℝ) (4014 / 100000) ∧
  v ∈ Set.Icc (97419 / 100000 : ℝ) (97451 / 100000) ∧
  lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000)

/-- The wider box: as `InputBox`, but `RC ∈ [0.03848, 0.04014]` (covering both
    `radCorrMS06 ± 0.00038` and `radCorrDR ± 0.00022`) and `V ∈ [0.97342, 0.97451]`
    (covering both the direct superallowed and the global-fit `V_ud` ±1σ). -/
def WideBox (f rc v lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3848 / 100000 : ℝ) (4014 / 100000) ∧
  v ∈ Set.Icc (97342 / 100000 : ℝ) (97451 / 100000) ∧
  lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000)

/-- The central inputs lie in `InputBox`. -/
theorem central_mem_inputBox :
    InputBox (phaseSpaceF : ℝ) radCorrDR ckm_vud.value lambdaPDG := by
  simp only [InputBox, phaseSpaceF, radCorrDR, ckm_vud, lambdaPDG, Set.mem_Icc]
  push_cast
  norm_num

/-- `InputBox ⊆ WideBox`. -/
theorem inputBox_subset_wideBox {f rc v lam : ℝ} (h : InputBox f rc v lam) :
    WideBox f rc v lam := by
  obtain ⟨hf, ⟨hr1, hr2⟩, ⟨hv1, hv2⟩, hl⟩ := h
  exact ⟨hf, ⟨by linarith, hr2⟩, ⟨by linarith, hv2⟩, hl⟩

/-- `InputBox ⊆ JointRCBox`. -/
theorem inputBox_subset_jointRCBox {f rc v lam : ℝ} (h : InputBox f rc v lam) :
    JointRCBox f rc v lam := by
  obtain ⟨hf, ⟨hr1, hr2⟩, hv, hl⟩ := h
  exact ⟨hf, ⟨by linarith, hr2⟩, hv, hl⟩

/-- `JointRCBox ⊆ WideBox`. -/
theorem jointRCBox_subset_wideBox {f rc v lam : ℝ} (h : JointRCBox f rc v lam) :
    WideBox f rc v lam := by
  obtain ⟨hf, ⟨hr1, hr2⟩, ⟨hv1, hv2⟩, hl⟩ := h
  exact ⟨hf, ⟨by linarith, hr2⟩, ⟨by linarith, hv2⟩, hl⟩

/-- The central inputs with Czarnecki, Marciano & Sirlin's own 2019 `RC` lie in
    `JointRCBox` but not in `InputBox`. -/
theorem cms19_central_mem_jointRCBox :
    JointRCBox (phaseSpaceF : ℝ) radCorrCMS19 ckm_vud.value lambdaPDG ∧
    ¬ InputBox (phaseSpaceF : ℝ) radCorrCMS19 ckm_vud.value lambdaPDG := by
  simp only [JointRCBox, InputBox, phaseSpaceF, radCorrCMS19, ckm_vud, lambdaPDG,
    Set.mem_Icc]
  push_cast
  norm_num

/-- Denominator bounds for a box with lower edges `(f₁, r₁, v₁, l)` and upper edges
    `(f₂, r₂, v₂, l')`, `0 < v₁`, `λ ∈ [−1.2767, −1.2741]`. -/
theorem denom_mem {f rc v lam f1 f2 r1 r2 v1 v2 : ℝ}
    (hf : f ∈ Set.Icc f1 f2) (hr : rc ∈ Set.Icc r1 r2) (hv : v ∈ Set.Icc v1 v2)
    (hl : lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000))
    (hf1 : 0 ≤ f1) (hr1 : 0 ≤ 1 + r1) (hv1 : 0 ≤ v1) :
    f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2) ∈
      Set.Icc (f1 * (1 + r1) * v1 ^ 2 * (1 + 3 * (12741 / 10000) ^ 2))
        (f2 * (1 + r2) * v2 ^ 2 * (1 + 3 * (12767 / 10000) ^ 2)) := by
  obtain ⟨hv1', hv2'⟩ := hv
  obtain ⟨hl1, hl2⟩ := hl
  have hR : 1 + rc ∈ Set.Icc (1 + r1) (1 + r2) := ⟨by linarith [hr.1], by linarith [hr.2]⟩
  have hV : v ^ 2 ∈ Set.Icc (v1 ^ 2) (v2 ^ 2) := ⟨by nlinarith, by nlinarith⟩
  have hL : 1 + 3 * lam ^ 2 ∈
      Set.Icc (1 + 3 * (12741 / 10000 : ℝ) ^ 2) (1 + 3 * (12767 / 10000) ^ 2) :=
    ⟨by nlinarith, by nlinarith⟩
  have hA := mul_mem_Icc_of_nonneg hf hR hf1 hr1
  have hB := mul_mem_Icc_of_nonneg hA hV (mul_nonneg hf1 hr1) (sq_nonneg _)
  exact mul_mem_Icc_of_nonneg hB hL (mul_nonneg (mul_nonneg hf1 hr1) (sq_nonneg _))
    (by positivity)

/-- **For every input in the ±1σ box, `τ_n ∈ [876.4, 880.5] s`** (exact image
    endpoints `876.429 s` and `880.454 s`). -/
theorem lifetimeAt_mem_box {f rc v lam : ℝ} (h : InputBox f rc v lam) :
    lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) (8805 / 10) := by
  obtain ⟨hf, hr, hv, hl⟩ := h
  have hD := denom_mem hf hr hv hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  apply lifetimeAt_mem_Icc_of _ _ _ _ _ _ hDpos
  · linarith [hD.2]
  · linarith [hD.1]

/-- **For every input in the wide box, `τ_n ∈ [876.4, 883] s`** (exact image
    endpoints `876.429 s` and `882.883 s`). -/
theorem lifetimeAt_mem_wideBox {f rc v lam : ℝ} (h : WideBox f rc v lam) :
    lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) 883 := by
  obtain ⟨hf, hr, hv, hl⟩ := h
  have hD := denom_mem hf hr hv hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  apply lifetimeAt_mem_Icc_of _ _ _ _ _ _ hDpos
  · linarith [hD.2]
  · linarith [hD.1]

/-- **For every input in `JointRCBox`, `τ_n ∈ [876.4, 880.93] s`** (exact image
    endpoints `876.429 s` and `880.920 s`; the maximum sits at `RC = 0.03915`, the
    lower ±1σ edge of Czarnecki, Marciano & Sirlin's own 2019 value). -/
theorem lifetimeAt_mem_jointRCBox {f rc v lam : ℝ} (h : JointRCBox f rc v lam) :
    lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) (88093 / 100) := by
  obtain ⟨hf, hr, hv, hl⟩ := h
  have hD := denom_mem hf hr hv hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * v ^ 2 * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  apply lifetimeAt_mem_Icc_of _ _ _ _ _ _ hDpos
  · linarith [hD.2]
  · linarith [hD.1]

/-! ## The beam value against the prediction -/

/-- **The beam value is excluded at three of its own standard deviations over the
    whole ±1σ box.** For every input in `InputBox`, `τ_n < 887.7 s` and
    `(887.7 − τ_n)² > 9 (1.2² + 1.9²)`, i.e. `887.7 − τ_n > 3 √(1.2² + 1.9²) ≈ 6.74 s`
    (the actual gap is at least `7.2 s`). Only the beam's own uncertainty is used as
    the yardstick; the prediction's spread is covered by quantifying over the box.
    `InputBox` uses the Seng et al. `RC`, the most favourable of the three evaluations
    for this verdict; `beam_excluded_over_jointRCBox` is the statement that also covers
    Czarnecki, Marciano & Sirlin's own 2019 `RC`. -/
theorem beam_excluded_over_box {f rc v lam : ℝ} (h : InputBox f rc v lam) :
    lifetimeAt f rc v lam < (beamLifetime : ℝ) ∧
    9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
      ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2 := by
  have hb := (lifetimeAt_mem_box h).2
  simp only [beamLifetime, beamStat, beamSyst]
  push_cast
  have hx : (72 / 10 : ℝ) ≤ 8877 / 10 - lifetimeAt f rc v lam := by linarith
  constructor
  · linarith
  · nlinarith

/-- **The three-deviation exclusion also holds when the `RC` range covers Czarnecki,
    Marciano & Sirlin's own 2019 value.** For every input in `JointRCBox`,
    `τ_n < 887.7 s` and `(887.7 − τ_n)² > 9 (1.2² + 1.9²)`. The gap is at least
    `6.77 s` against the three-deviation line `6.742 s`: the box maximum `880.920 s`
    is `3.02` beam deviations below `887.7 s`, so the verdict holds with about `0.04 s`
    to spare and fails just outside the box
    (`beam_not_three_sigma_at_adsBjSR_corner`). -/
theorem beam_excluded_over_jointRCBox {f rc v lam : ℝ} (h : JointRCBox f rc v lam) :
    lifetimeAt f rc v lam < (beamLifetime : ℝ) ∧
    9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
      ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2 := by
  have hb := (lifetimeAt_mem_jointRCBox h).2
  simp only [beamLifetime, beamStat, beamSyst]
  push_cast
  have hx : (677 / 100 : ℝ) ≤ 8877 / 10 - lifetimeAt f rc v lam := by linarith
  constructor
  · linarith
  · nlinarith

/-- **The three-deviation exclusion is at its edge**: at `RC = 0.03910`, the lower ±1σ
    edge of Czarnecki, Marciano & Sirlin's AdS/Bjorken value `radCorrAdS = 0.03942(32)`
    (just below `JointRCBox`), with `f = 1.6886`, `V = 0.97419`, `λ = −1.2741`, the
    lifetime is in `[880.962, 880.963] s` and `(887.7 − τ_n)² < 9 (1.2² + 1.9²)`
    (`2.998` beam deviations). -/
theorem beam_not_three_sigma_at_adsBjSR_corner :
    lifetimeAt (16886 / 10000) (radCorrAdS - 32 / 100000) (97419 / 100000)
        (-12741 / 10000) ∈ Set.Icc (880962 / 1000 : ℝ) (880963 / 1000) ∧
    ((beamLifetime : ℝ) - lifetimeAt (16886 / 10000) (radCorrAdS - 32 / 100000)
        (97419 / 100000) (-12741 / 10000)) ^ 2 <
      9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) := by
  have h := lifetimeAt_mem_Icc_of (16886 / 10000) (3910 / 100000) (97419 / 100000)
    (-12741 / 10000) (880962 / 1000) (880963 / 1000) (by norm_num) (by norm_num)
    (by norm_num)
  have hrc : ((radCorrAdS : ℝ) - 32 / 100000) = 3910 / 100000 := by
    simp only [radCorrAdS]; push_cast; norm_num
  rw [hrc]
  refine ⟨h, ?_⟩
  obtain ⟨h1, h2⟩ := h
  simp only [beamLifetime, beamStat, beamSyst]
  push_cast
  nlinarith

/-- **On the wide box the beam value is still more than two combined standard
    deviations above every prediction**: `(887.7 − τ_n)² > 4 (1.2² + 1.9²)`
    (gap at least `4.7 s` against `2 · 2.25 s`). It is not three: the worst corner
    (older `RC`, direct `V_ud`, all edges toward a longer lifetime) reaches
    `882.88 s`, `2.1` beam deviations below `887.7 s`. -/
theorem beam_excluded_over_wideBox {f rc v lam : ℝ} (h : WideBox f rc v lam) :
    lifetimeAt f rc v lam < (beamLifetime : ℝ) ∧
    4 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
      ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2 := by
  have hb := (lifetimeAt_mem_wideBox h).2
  simp only [beamLifetime, beamStat, beamSyst]
  push_cast
  have hx : (47 / 10 : ℝ) ≤ 8877 / 10 - lifetimeAt f rc v lam := by linarith
  constructor
  · linarith
  · nlinarith

/-- The three-deviation exclusion does not extend to the wide box: at its worst
    corner (`f = 1.6886`, `RC = 0.03848`, `V = 0.97342`, `λ = −1.2741`) the gap
    satisfies `(887.7 − τ_n)² < 9 (1.2² + 1.9²)`. -/
theorem beam_not_three_sigma_at_wideBox_corner :
    ((beamLifetime : ℝ) - lifetimeAt (16886 / 10000) (3848 / 100000)
        (97342 / 100000) (-12741 / 10000)) ^ 2 <
      9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) := by
  have h := lifetimeAt_mem_Icc_of (16886 / 10000) (3848 / 100000) (97342 / 100000)
    (-12741 / 10000) (88288 / 100) (88289 / 100) (by norm_num) (by norm_num) (by norm_num)
  obtain ⟨h1, h2⟩ := h
  simp only [beamLifetime, beamStat, beamSyst]
  push_cast
  nlinarith

/-- The beam value is outside the target window `[877, 880] s`. -/
theorem beam_not_mem_window : (beamLifetime : ℝ) ∉ Set.Icc (877 : ℝ) 880 := by
  simp only [beamLifetime, Set.mem_Icc, not_and, not_le]
  push_cast
  intro _
  norm_num

/-! ## Controls: the corrections are load-bearing -/

/-- **Dropping the radiative correction** (`RC = 0`) gives `913.506 s`, in
    `[913.50, 913.51]`, which is outside `[877, 880]`: the 4% correction is needed. -/
theorem lifetime_without_radiative_correction_mem :
    lifetimeAt phaseSpaceF 0 ckm_vud.value lambdaPDG ∈
      Set.Icc (91350 / 100 : ℝ) (91351 / 100) := by
  simp only [phaseSpaceF, lambdaPDG, ckm_vud]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-- **The pre-2002 axial coupling** `|λ| = 1.2637` gives `891.958 s`, in
    `[891.95, 891.96]`, outside `[877, 880]`: `λ` at the 1% level decides the window. -/
theorem lifetime_pre2002_gA_mem :
    lifetimeAt phaseSpaceF radCorrDR ckm_vud.value lambdaPre2002 ∈
      Set.Icc (89195 / 100 : ℝ) (89196 / 100) := by
  simp only [phaseSpaceF, radCorrDR, lambdaPre2002, ckm_vud]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-- Both controls miss the target window. -/
theorem controls_miss_window :
    lifetimeAt phaseSpaceF 0 ckm_vud.value lambdaPDG ∉ Set.Icc (877 : ℝ) 880 ∧
    lifetimeAt phaseSpaceF radCorrDR ckm_vud.value lambdaPre2002 ∉
      Set.Icc (877 : ℝ) 880 := by
  have h1 := lifetime_without_radiative_correction_mem.1
  have h2 := lifetime_pre2002_gA_mem.1
  refine ⟨fun h => ?_, fun h => ?_⟩
  · linarith [h.2]
  · linarith [h.2]

/-! ## Registry entry -/

/-- Phantom type for the master-formula prediction of the neutron lifetime. -/
inductive NeutronLifetimeMasterFormulaTest : Type

/-- Band `[876.4, 880.5] s`: the rational outer enclosure of the master formula over
    `InputBox` (`lifetimeAt_mem_box`). Measurement: the PDG 2024 average
    `neutron_lifetime = 878.4 ± 0.5 s`. -/
noncomputable instance : TestablePrediction NeutronLifetimeMasterFormulaTest where
  theoreticalBound := Set.Icc (8764 / 10 : ℝ) (8805 / 10)
  measurement := neutron_lifetime

/-- `[877.9, 878.9] ⊆ [876.4, 880.5]`: the PDG interval lies inside the master-formula
    box enclosure. -/
theorem neutronLifetimeMasterFormulaTest_consistent :
    TestablePrediction.isConsistent (alpha := NeutronLifetimeMasterFormulaTest) := by
  change neutron_lifetime.consistentWith (Set.Icc (8764 / 10 : ℝ) (8805 / 10))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [neutron_lifetime]

/-- **The master-formula verdict in one statement**: `K ∈ [8611.25, 8611.26] s`, the
    central prediction (Seng et al. `RC`) lies in `[877, 880] s`, every input in the
    ±1σ box `InputBox` gives a lifetime in `[876.4, 880.5] s` more than three beam
    deviations below `887.7 s`, every input in `JointRCBox` (which also covers
    Czarnecki, Marciano & Sirlin's own 2019 `RC`) gives a lifetime in
    `[876.4, 880.93] s` still more than three beam deviations below `887.7 s`, and the
    PDG average is consistent with the `InputBox` enclosure. -/
theorem neutron_lifetime_master_formula_verdict :
    masterK ∈ Set.Icc (861125 / 100 : ℝ) (861126 / 100) ∧
    tauPredicted ∈ Set.Icc (877 : ℝ) 880 ∧
    (∀ f rc v lam : ℝ, InputBox f rc v lam →
      lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) (8805 / 10) ∧
      9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
        ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2) ∧
    (∀ f rc v lam : ℝ, JointRCBox f rc v lam →
      lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) (88093 / 100) ∧
      9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
        ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := NeutronLifetimeMasterFormulaTest) :=
  ⟨masterK_mem_target, tauPredicted_mem_target,
   fun _ _ _ _ h => ⟨lifetimeAt_mem_box h, (beam_excluded_over_box h).2⟩,
   fun _ _ _ _ h => ⟨lifetimeAt_mem_jointRCBox h, (beam_excluded_over_jointRCBox h).2⟩,
   neutronLifetimeMasterFormulaTest_consistent⟩

/-! ## Checks and instances -/

#check masterK_eq
#check masterK_mem
#check tauPredicted_mem
#check lifetimeAt_mem_box
#check beam_excluded_over_box
#check beam_excluded_over_wideBox
#check beam_excluded_over_jointRCBox
#check beam_not_three_sigma_at_adsBjSR_corner
#check neutron_lifetime_master_formula_verdict

/-- The joint-`RC` box theorem at its long-lifetime corner, `RC = 0.03915`. -/
example : lifetimeAt (16886 / 10000) (3915 / 100000) (97419 / 100000) (-12741 / 10000) ≤
    88093 / 100 :=
  (lifetimeAt_mem_jointRCBox ⟨by norm_num, by norm_num, by norm_num, by norm_num⟩).2

/-- Czarnecki, Marciano & Sirlin's own central `RC` gives a lifetime more than three
    beam deviations below `887.7 s`. -/
example : 9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
    ((beamLifetime : ℝ) - lifetimeAt phaseSpaceF radCorrCMS19 ckm_vud.value lambdaPDG) ^ 2 :=
  (beam_excluded_over_jointRCBox cms19_central_mem_jointRCBox.1).2

/-- The box theorem applied at the central inputs recovers a (weaker) enclosure of
    `tauPredicted`. -/
example : tauPredicted ∈ Set.Icc (8764 / 10 : ℝ) (8805 / 10) :=
  lifetimeAt_mem_box central_mem_inputBox

/-- The box theorem at the box corner that maximises the lifetime. -/
example : lifetimeAt (16886 / 10000) (3970 / 100000) (97419 / 100000) (-12741 / 10000) ≤
    8805 / 10 :=
  (lifetimeAt_mem_box ⟨by norm_num, by norm_num, by norm_num, by norm_num⟩).2

/-- The direct-`V_ud` central input is in the wide box but not in the ±1σ box. -/
example : WideBox (phaseSpaceF : ℝ) radCorrDR vudDirect lambdaPDG ∧
    ¬ InputBox (phaseSpaceF : ℝ) radCorrDR vudDirect lambdaPDG := by
  simp only [WideBox, InputBox, phaseSpaceF, radCorrDR, vudDirect, lambdaPDG, Set.mem_Icc]
  push_cast
  norm_num

/-- Sign of `λ` is invisible: the central prediction with `λ = +1.2754`. -/
example : lifetimeAt phaseSpaceF radCorrDR ckm_vud.value (-lambdaPDG) = tauPredicted := by
  rw [lifetimeAt_neg_lambda]
  rfl

assert_pure_kernel masterK_eq
assert_pure_kernel kCoeff_bounds
assert_pure_kernel pi_sq_bounds
assert_pure_kernel masterK_mem
assert_pure_kernel masterK_mem_target
assert_pure_kernel lifetimeAt_neg_lambda
assert_pure_kernel lifetimeAt_mem_Icc_of
assert_pure_kernel mul_mem_Icc_of_nonneg
assert_pure_kernel tauPredicted_mem
assert_pure_kernel tauPredicted_mem_target
assert_pure_kernel tauPredicted_near_pdg
assert_pure_kernel lifetime_ms06_mem
assert_pure_kernel lifetime_cms19_mem
assert_pure_kernel lifetime_directVud_mem
assert_pure_kernel central_mem_inputBox
assert_pure_kernel inputBox_subset_wideBox
assert_pure_kernel inputBox_subset_jointRCBox
assert_pure_kernel jointRCBox_subset_wideBox
assert_pure_kernel cms19_central_mem_jointRCBox
assert_pure_kernel denom_mem
assert_pure_kernel lifetimeAt_mem_box
assert_pure_kernel lifetimeAt_mem_wideBox
assert_pure_kernel lifetimeAt_mem_jointRCBox
assert_pure_kernel beam_excluded_over_box
assert_pure_kernel beam_excluded_over_jointRCBox
assert_pure_kernel beam_not_three_sigma_at_adsBjSR_corner
assert_pure_kernel beam_excluded_over_wideBox
assert_pure_kernel beam_not_three_sigma_at_wideBox_corner
assert_pure_kernel beam_not_mem_window
assert_pure_kernel lifetime_without_radiative_correction_mem
assert_pure_kernel lifetime_pre2002_gA_mem
assert_pure_kernel controls_miss_window
assert_pure_kernel neutronLifetimeMasterFormulaTest_consistent
assert_pure_kernel neutron_lifetime_master_formula_verdict

end PhysProof.NeutronLifetimeMasterFormula

/- @dashboard
id: neutron_lifetime_master_formula
label: Neutron lifetime from G_F, m_e, V_ud and λ (master formula)
domain: particle_physics
phase: 4
difficulty: easy
blocks:
blockedBy: particle_zoo_test, higgs_test, cp_violation_test
desc: Evaluates the neutron-decay master formula τ_n = K / (f (1 + RC) |V_ud|² (1 + 3λ²)) with K = 2π³ħ / (G_F² m_e⁵) built from three in-tree literals (the muon-decay G_F of HiggsTest, the CODATA 2022 electron mass and the SI-exact Planck constant of ParticleZooTest), the in-tree CKM global-fit |V_ud| of CPViolationTest, the PDG average λ = g_A/g_V = −1.2754, and two cited theory numbers (the rate function f = 1.6887 and the total radiative correction RC = 0.03992). Proves K ∈ [8611.2525, 8611.2527] s, τ_n ∈ [878.43, 878.44] s at the central inputs (0.04 s from the PDG average 878.4 s), τ_n ∈ [876.4, 880.5] s for every input in a stated ±1σ box, and that the NIST beam value 887.7 s lies more than three of its own combined standard deviations above every value in that box.
relevance: The bottle and beam neutron-lifetime methods disagree by about 9 s. The master formula ties τ_n to quantities measured without timing neutrons (G_F from the muon lifetime, |V_ud|, and λ from decay asymmetries), so it is an independent referee. Here the referee's verdict is a kernel-checked interval statement over the input box, not a single central number.
diffRationale: Exact rational interval arithmetic; π enters only as π², bracketed with Mathlib's 20-digit π bounds. The box enclosure is a monotonicity argument on a product of four positive factors.
ref: Czarnecki, Marciano & Sirlin, Phys. Rev. Lett. 120, 202002 (2018); Czarnecki, Marciano & Sirlin, Phys. Rev. D 100, 073008 (2019); Seng, Gorchtein, Patel & Ramsey-Musolf, Phys. Rev. Lett. 121, 241804 (2018); Yue et al., Phys. Rev. Lett. 111, 222501 (2013); S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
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
those into the textbook formula and the hourglass should run out in 878.4
seconds. Even when every input is pushed to the edge of its error bar, the answer
stays between 876.4 and 880.5 seconds, on the bottle's side. The beam's 887.7 is
more than three of its own error bars away from all of those.
confidence: 75
breaks: The formula is not derived here: two of its factors, the phase-space number f and the 4% radiative correction, are taken from theory papers and only their stated values are used. The 0.04 s match with the bottle average is luck within a 2 s spread of the inputs, not precision. The verdict also leans on the quark-mixing entry being the global-fit value; with the direct value and the older radiative correction, the beam value is only about two error bars away.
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
* `RC = 0.03992 ± 0.00022` (`radCorrDR`), the total neutron radiative correction of
  Czarnecki, Marciano & Sirlin, Phys. Rev. D 100, 073008 (2019), eq. (35), built on the
  dispersive inner correction `Δ_R^V = 0.02467(22)` of Seng, Gorchtein, Patel &
  Ramsey-Musolf, Phys. Rev. Lett. 121, 241804 (2018). The older total
  `RC = 0.03886 ± 0.00038` (2018 paper, with `Δ_R^V = 0.02361(38)` of Marciano &
  Sirlin 2006) is `radCorrMS06`.
* Beam value `887.7 s`, `1.2 s` statistical, `1.9 s` systematic (`beamLifetime`,
  `beamStat`, `beamSyst`).

## What is proved (kernel-checked, standard axioms only)

* `masterK_mem`: `K ∈ [8611.2525, 8611.2527] s`, hence `K ∈ [8611.25, 8611.26] s`
  (`masterK_mem_target`).
* `tauPredicted_mem`: at the central inputs, `τ_n ∈ [878.43, 878.44] s`;
  `tauPredicted_mem_target`: `τ_n ∈ [877, 880] s`;
  `tauPredicted_near_pdg`: `|τ_n − 878.4 s| < 0.05 s`.
* `lifetimeAt_mem_box`: for every `(f, RC, V_ud, λ)` in the box
  `f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]`, `V_ud ∈ [0.97419, 0.97451]`,
  `λ ∈ [−1.2767, −1.2741]` (each input's cited ±1σ range, all varied at once), the
  formula gives `τ_n ∈ [876.4, 880.5] s`.
* `beam_excluded_over_box`: for every input in that box, `τ_n < 887.7 s` and
  `(887.7 − τ_n)² > 9 (1.2² + 1.9²)`, i.e. the beam value is more than three combined
  beam standard deviations (`√(1.2² + 1.9²) ≈ 2.25 s`) above the prediction.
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
  lies inside the box enclosure `[876.4, 880.5] s`.

## What is not proved

* The master formula, `f` and `RC` are cited, not derived. In particular the
  radiative correction is a 4% effect (`lifetime_without_radiative_correction_mem`
  shows it is load-bearing) and its value is taken from the literature.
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
  papers consulted, so this module uses their quoted total `RC` instead.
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

/-- Total neutron radiative correction `RC = 0.03992 ± 0.00022` (Czarnecki, Marciano &
    Sirlin, Phys. Rev. D 100, 073008 (2019), arXiv:1907.06737, eq. (35)), using the
    dispersive `Δ_R^V = 0.02467(22)` of Seng, Gorchtein, Patel & Ramsey-Musolf,
    Phys. Rev. Lett. 121, 241804 (2018). -/
def radCorrDR : ℚ := 3992 / 100000

/-- The earlier total `RC = 0.03886 ± 0.00038` (Czarnecki, Marciano & Sirlin 2018),
    built on `Δ_R^V = 0.02361(38)` (Marciano & Sirlin 2006). -/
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

/-- With the direct superallowed `|V_ud| = 0.97373` in place of the global fit the
    central value is `879.557 s`, in `[879.55, 879.56]`. -/
theorem lifetime_directVud_mem :
    lifetimeAt phaseSpaceF radCorrDR vudDirect lambdaPDG ∈
      Set.Icc (87955 / 100 : ℝ) (87956 / 100) := by
  simp only [phaseSpaceF, radCorrDR, lambdaPDG, vudDirect]
  push_cast
  exact lifetimeAt_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)

/-! ## The input box -/

/-- The ±1σ input box: `f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]`,
    `V ∈ [0.97419, 0.97451]` (global-fit `ckm_vud` ± its uncertainty),
    `λ ∈ [−1.2767, −1.2741]`. A deterministic range, not a probability model. -/
def InputBox (f rc v lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3970 / 100000 : ℝ) (4014 / 100000) ∧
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

/-! ## The beam value against the prediction -/

/-- **The beam value is excluded at three of its own standard deviations over the
    whole ±1σ box.** For every input in `InputBox`, `τ_n < 887.7 s` and
    `(887.7 − τ_n)² > 9 (1.2² + 1.9²)`, i.e. `887.7 − τ_n > 3 √(1.2² + 1.9²) ≈ 6.74 s`
    (the actual gap is at least `7.2 s`). Only the beam's own uncertainty is used as
    the yardstick; the prediction's spread is covered by quantifying over the box. -/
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
    central prediction lies in `[877, 880] s`, every input in the ±1σ box gives a
    lifetime in `[876.4, 880.5] s` more than three beam deviations below `887.7 s`,
    and the PDG average is consistent with the box enclosure. -/
theorem neutron_lifetime_master_formula_verdict :
    masterK ∈ Set.Icc (861125 / 100 : ℝ) (861126 / 100) ∧
    tauPredicted ∈ Set.Icc (877 : ℝ) 880 ∧
    (∀ f rc v lam : ℝ, InputBox f rc v lam →
      lifetimeAt f rc v lam ∈ Set.Icc (8764 / 10 : ℝ) (8805 / 10) ∧
      9 * ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) <
        ((beamLifetime : ℝ) - lifetimeAt f rc v lam) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := NeutronLifetimeMasterFormulaTest) :=
  ⟨masterK_mem_target, tauPredicted_mem_target,
   fun _ _ _ _ h => ⟨lifetimeAt_mem_box h, (beam_excluded_over_box h).2⟩,
   neutronLifetimeMasterFormulaTest_consistent⟩

/-! ## Checks and instances -/

#check masterK_eq
#check masterK_mem
#check tauPredicted_mem
#check lifetimeAt_mem_box
#check beam_excluded_over_box
#check beam_excluded_over_wideBox
#check neutron_lifetime_master_formula_verdict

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
assert_pure_kernel lifetime_directVud_mem
assert_pure_kernel central_mem_inputBox
assert_pure_kernel inputBox_subset_wideBox
assert_pure_kernel denom_mem
assert_pure_kernel lifetimeAt_mem_box
assert_pure_kernel lifetimeAt_mem_wideBox
assert_pure_kernel beam_excluded_over_box
assert_pure_kernel beam_excluded_over_wideBox
assert_pure_kernel beam_not_three_sigma_at_wideBox_corner
assert_pure_kernel beam_not_mem_window
assert_pure_kernel lifetime_without_radiative_correction_mem
assert_pure_kernel lifetime_pre2002_gA_mem
assert_pure_kernel controls_miss_window
assert_pure_kernel neutronLifetimeMasterFormulaTest_consistent
assert_pure_kernel neutron_lifetime_master_formula_verdict

end PhysProof.NeutronLifetimeMasterFormula

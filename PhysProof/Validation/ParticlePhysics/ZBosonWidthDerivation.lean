/- @dashboard
id: z_boson_width_derivation
label: Z width from Standard Model partial widths (light-neutrino count)
domain: particle_physics
phase: 4
difficulty: medium
blocks:
blockedBy: particle_zoo_test, asymptotic_freedom_test, top_quark_test
desc: Sums the improved-Born partial widths Γ(Z → f f̄) = N_c G_F M_Z³ (g_V² + g_A²)/(6√2π) over the open channels (N_ν neutrinos, three charged leptons, u, c, d, s, b; the top is kinematically closed), with sin²θ in the effective leptonic scheme. Proves that the [2, 3] GeV band on the Z width node admits exactly N_ν ∈ {1, …, 6} (an iff over all naturals, at tree level and with the QCD factor), and that only N_ν = 3 lies within 0.08 GeV of the measured 2.4955 GeV. The tree-level sum already selects 3 at that window, by a margin of 0.006 GeV (zWidthTree_selects_three); the first-order QCD factor (1 + α_s/π) on the hadronic channels shrinks the N_ν = 3 residual from 0.074 to 0.011 GeV (zWidth_corrected_selects_three) rather than creating the selection.
relevance: The measured Z width is the classic count of light neutrino species, but the node's [2, 3] GeV band is six neutrino steps wide, so passing it says nothing about N_ν. This module shows that a 0.08 GeV window around the measurement, a chosen resolution just under half the 0.166 GeV neutrino step, does single out N_ν = 3; it does not derive a required band width.
diffRationale: Exact rational interval arithmetic; π and √2 enter through Mathlib's six-digit π bounds and squared rational brackets for √2. Every N_ν statement is an affine function of N_ν with two certified real coefficients.
ref: PDG 2024 Z-boson review (Grünewald & Gurtu), eq. (55.7); LEP/SLD Z-pole combination, Phys. Rept. 427 (2006) 257; Chetyrkin, Kühn & Kwiatkowski, Phys. Rept. 277 (1996) 189
-/

/- PLAIN
Think of weighing a bag of coins whose denominations you know. Every kind of
particle the Z boson can decay into adds a fixed amount to its total decay rate,
and each light neutrino species adds the same coin, about 0.166 GeV. Weigh the
bag (measure the width) and you can count the neutrino coins, but only if the
scale is read more finely than one coin. The project's existing check accepted
any reading between 2 and 3 GeV, a window six coins wide: one to six neutrino
species all pass. Read to 0.08 GeV instead, even the bare sum already puts three
closest: 2.422 GeV for three species, 0.074 GeV below the measured 2.4955, while
four species miss by 0.092 GeV. Three wins, but only just. Adding the leading
strong-force correction to the quark coins brings the three-species prediction to
2.484 GeV and shrinks the gap to 0.011 GeV. The correction makes the fit close; it
does not change which count wins.
confidence: 80
breaks: The coins are not exactly fixed: the prediction leaves out QED, electroweak-vertex, quark-mass and higher-order QCD corrections, and the remaining 0.011 GeV gap is about five times the experimental error. The count is decided by the coin size (0.166 GeV) being much larger than that gap, not by the prediction matching the measurement to its own precision.
-/

import Mathlib.Analysis.Real.Pi.Bounds
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest
import PhysProof.Validation.ParticlePhysics.TopQuarkTest
import PhysProof.Util.AssertPureKernel

/-!
# The Z boson width summed over Standard Model channels

`ParticleZooTest.z_boson_width` records the measured total width
`Γ_Z = 2.4955 ± 0.0023 GeV` (PDG 2024) and checks it against the band `[2, 3] GeV`,
labelled "SM 3-generation prediction". This module computes the prediction as a
function of the number `N_ν` of light neutrino species and asks what that band tests.

## The formula

Each open channel `Z → f f̄` contributes (PDG 2024 Z-boson review, eq. (55.7), with the
radiator factors set to 1 and the non-factorisable term dropped)

  `Γ(f f̄) = N_c · G_F M_Z³ / (6√2 π) · (g_V² + g_A²)`,
  `g_A = T₃`,  `g_V = T₃ − 2 Q sin²θ`,

where `sin²θ = sin²θ_eff^lept = 0.23153` is the **effective leptonic** weak mixing angle
of the LEP/SLD Z-pole combination (Phys. Rept. 427 (2006) 257), used for every channel.
Normalising with `G_F` and the effective angle is the improved Born approximation: the
leading electroweak corrections are absorbed into those two inputs. `G_F` is
`HiggsTest.fermiConstant_GeVm2`, `M_Z` is `z_boson_mass`, `α_s(M_Z) = 0.1180` is
`AsymptoticFreedomTest.alpha_s_mz`.

Open channels: `N_ν` neutrinos, `e, μ, τ`, up-type `u, c`, down-type `d, s, b`. The top
quark is closed because `M_Z < 2 m_t` (`top_channel_closed`). All open fermions are
treated as massless.

## What is proved (all sorry-free, standard axioms only)

* `zWidthTree_three_mem`: the tree-level sum for `N_ν = 3` lies in `[2.421, 2.422] GeV`.
* `zWidth_band_admits_one_to_six`: for every natural `n`,
  `zWidthTree n ∈ [2, 3] ↔ 1 ≤ n ∧ n ≤ 6` (tree widths 2.090, 2.256, 2.422, 2.587,
  2.753, 2.919 GeV for `n = 1, …, 6`; 1.924 for `n = 0` and 3.085 for `n = 7`).
  `zWidthCorrected_band_admits_one_to_six` is the same iff with the QCD factor.
  `zWidth_band_does_not_select_three` is the negation of the naive reading.
* `zWidth_corrected_selects_three`: with `(1 + α_s/π)` on the hadronic channels,
  `|zWidthCorrected n − 2.4955| ≤ 0.08 ↔ n = 3` for every natural `n`
  (2.484 GeV for `n = 3`, against 2.319 and 2.650 for `n = 2` and `4`).
* `zWidthTree_selects_three`: the bare tree-level sum already satisfies the same iff,
  `|zWidthTree n − 2.4955| ≤ 0.08 ↔ n = 3`, by a margin of 0.006 GeV (residual 0.074
  for `n = 3`, 0.092 for `n = 4`). The QCD factor shrinks the residual; it does not
  create the selection.
* `zPartialWidth_neutrino_vs_neutrinoTest`: the improved-Born `Γ_ν` here is 0.0012 to
  0.0013 GeV below the `Γ_ν = 0.1671 GeV` that `NeutrinoTest` uses for the same channel.
* `zWidthTree_misses_measurement`: without the QCD factor every `N_ν` misses the
  measurement by more than 0.07 GeV; `zWidthCorrected_three_residual`: with it the
  `N_ν = 3` residual is between 0.011 and 0.012 GeV.
* `nuCountFromWidthTree_mem`, `nuCountFromWidthCorrected_mem`: solving the affine
  prediction for the real `N_ν` that reproduces 2.4955 GeV gives `[3.44, 3.45]` at tree
  level and `[3.06, 3.07]` with the QCD factor.
* `zWidth_corrected_selects_three_robust`: the selection holds uniformly for every
  `sin²θ`, `α_s` and measured width within three standard deviations of their cited
  values (`G_F` and `M_Z` held central).

## What is not proved

* The formula itself is cited, not derived from a Lagrangian here. The QCD factor is the
  first-order term of the massless-quark radiator `1 + α_s/π + O(α_s²)`
  (Chetyrkin, Kühn & Kwiatkowski, Phys. Rept. 277 (1996) 189); QED final-state
  corrections, the `ρ_f` factors, flavour-dependent effective angles, the `Z b b̄`
  vertex, fermion-mass effects and higher QCD orders are all omitted. Their combined
  size shows up as the 0.011 GeV residual, about 4.8 times the experimental error, so
  this is not a precision test of the Standard Model.
* Two numbers for one quantity: `NeutrinoTest` (`neutrino_w5_zInvisibleWidthGeV`, used
  with `gamma_nu_gev = 0.1671`) takes the full Standard Model `Γ(Z → ν ν̄) = 0.1671 GeV`
  per species, while the improved-Born value here is `Γ_unit/2 ≈ 0.1659 GeV`. The
  difference, 0.0012 GeV or about 0.7 % (`zPartialWidth_neutrino_vs_neutrinoTest`), is
  the electroweak normalisation `ρ_ν` that this module sets to 1: in PDG eq. (55.7) the
  neutrino width carries no QED or QCD radiator, so within that formula the gap is the
  factor `ρ_ν` (implied `ρ_ν ≈ 1.007`). That attribution is cited, not proved; the
  kernel checks only the size of the gap.
* Apart from `zWidth_corrected_selects_three_robust`, the theorems use the central values
  of the inputs. That theorem covers `sin²θ`, `α_s` and the measured width over their
  ±3σ boxes; the errors of `G_F` (relative `5·10⁻⁷`) and `M_Z` (relative `2·10⁻⁵`) are
  not propagated (they move the widths by under 0.0002 GeV, an estimate not proved here).
  The band theorems are not given robust versions; their smallest margins to the band
  edges are 0.076 GeV at tree level (`N_ν = 0`) and, with the QCD factor, 0.013 GeV
  (`N_ν = 0`) and 0.018 GeV (`N_ν = 6`).
* The 0.08 GeV window is a choice: it is just under half of the per-neutrino step
  `Γ_ν ≈ 0.166 GeV`, which is the natural resolution for counting. The tree-level sum
  alone also passes it for `n = 3` (residual 0.074 GeV), so the window selects 3 at tree
  level too, by a margin of 0.006 GeV (`zWidthTree_selects_three`). The QCD factor's
  role is to shrink the residual from 0.074 to 0.011 GeV, not to make the selection.
* Relabelling or narrowing the `[2, 3] GeV` band in `ParticleZooTest` is not done here.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.ZBosonWidthDerivation

open PhysProof

/-! ## Inputs -/

/-- Effective leptonic weak mixing angle `sin²θ_eff^lept = 0.23153 ± 0.00016`, the
    combination of all LEP and SLD Z-pole asymmetries (ALEPH, DELPHI, L3, OPAL, SLD, the
    LEP Electroweak Working Group and the SLD Electroweak and Heavy Flavour Groups,
    "Precision electroweak measurements on the Z resonance", Phys. Rept. 427 (2006) 257,
    arXiv:hep-ex/0509008). This is the effective scheme, not the MS-bar value
    `FundamentalConstantsTest.sin2_theta_w = 0.23129`, and not the on-shell
    `1 − M_W²/M_Z²`. -/
def sin2_theta_eff_lept : Measurement where
  experimentName := "Effective leptonic weak mixing angle sin²θ_eff^lept (LEP+SLD Z-pole combination)"
  source := "ALEPH, DELPHI, L3, OPAL, SLD, LEP EWWG, SLD EW and HF Groups, Phys. Rept. 427 (2006) 257, arXiv:hep-ex/0509008"
  doi := "10.1016/j.physrep.2005.12.006"
  year := 2006
  value := 23153 / 100000 -- 0.23153
  uncertainty := 16 / 100000 -- ± 0.00016
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The top channel is closed.** `M_Z = 91.188 GeV` is below the `t t̄` threshold
    `2 m_t = 345.14 GeV` (`TopQuarkTest.top_mass_world`, PDG 2024), so only five quark
    flavours enter the hadronic width. -/
theorem top_channel_closed : z_boson_mass.value < 2 * top_mass_world.value := by
  norm_num [z_boson_mass, top_mass_world]

/-! ## Channels and couplings -/

/-- The four kinds of fermion the Z decays into at `M_Z`, one entry per kind; the
    multiplicities (`N_ν`, 3, 2, 3) are applied in `zWidthTree`. -/
inductive ZChannel
  | neutrino
  | chargedLepton
  | upQuark
  | downQuark
  deriving DecidableEq, Repr

namespace ZChannel

/-- Third component of weak isospin of the left-handed member. -/
def isospin3 : ZChannel → ℚ
  | neutrino => 1 / 2
  | chargedLepton => -1 / 2
  | upQuark => 1 / 2
  | downQuark => -1 / 2

/-- Electric charge in units of the positron charge. -/
def charge : ZChannel → ℚ
  | neutrino => 0
  | chargedLepton => -1
  | upQuark => 2 / 3
  | downQuark => -1 / 3

/-- Number of colours `N_c`. -/
def colours : ZChannel → ℕ
  | neutrino => 1
  | chargedLepton => 1
  | upQuark => 3
  | downQuark => 3

end ZChannel

/-- Effective vector coupling `g_V = T₃ − 2 Q sin²θ_eff^lept`. -/
def vectorCoupling (c : ZChannel) : ℚ :=
  c.isospin3 - 2 * c.charge * sin2_theta_eff_lept.value

/-- Effective axial coupling `g_A = T₃`. -/
def axialCoupling (c : ZChannel) : ℚ := c.isospin3

/-- The dimensionless channel weight `N_c (g_V² + g_A²)`. -/
def channelWeight (c : ZChannel) : ℚ :=
  c.colours * (vectorCoupling c ^ 2 + axialCoupling c ^ 2)

/-- The width unit `G_F M_Z³ / (6√2 π)`, in GeV (about 0.3318 GeV). -/
noncomputable def zWidthUnit : ℝ :=
  fermiConstant_GeVm2 * (z_boson_mass.value : ℝ) ^ 3 / (6 * Real.sqrt 2 * Real.pi)

/-- **Partial width of one fermion species**, improved Born approximation with massless
    fermions: `Γ(Z → f f̄) = N_c G_F M_Z³ (g_V² + g_A²) / (6√2 π)` (PDG 2024 eq. (55.7)
    with `R_V = R_A = 1` and no non-factorisable term). -/
noncomputable def zPartialWidth (c : ZChannel) : ℝ :=
  zWidthUnit * (channelWeight c : ℝ)

/-- Hadronic width without QCD correction: two up-type (`u, c`) and three down-type
    (`d, s, b`) quark species; the top is closed (`top_channel_closed`). -/
noncomputable def zHadronicWidthTree : ℝ :=
  2 * zPartialWidth .upQuark + 3 * zPartialWidth .downQuark

/-- **Total Z width at tree level (improved Born), as a function of the number `nν` of
    light neutrino species**: `nν` neutrinos, three charged leptons, five quarks. -/
noncomputable def zWidthTree (nν : ℕ) : ℝ :=
  nν * zPartialWidth .neutrino + 3 * zPartialWidth .chargedLepton + zHadronicWidthTree

/-- First-order QCD factor `1 + α_s(M_Z)/π` for massless quarks, with
    `α_s(M_Z) = 0.1180` (`AsymptoticFreedomTest.alpha_s_mz`, PDG 2024). -/
noncomputable def qcdFactor : ℝ := 1 + (alpha_s_mz.value : ℝ) / Real.pi

/-- **Total Z width with the first-order QCD factor on the hadronic channels only.** -/
noncomputable def zWidthCorrected (nν : ℕ) : ℝ :=
  nν * zPartialWidth .neutrino + 3 * zPartialWidth .chargedLepton +
    qcdFactor * zHadronicWidthTree

/-- The size of the QCD shift per unit hadronic weight: `G_F M_Z³/(6√2π) · α_s/π`. -/
noncomputable def qcdShiftUnit : ℝ := zWidthUnit * ((alpha_s_mz.value : ℝ) / Real.pi)

/-! ## Exact channel weights -/

/-- The neutrino weight is exactly `1/2` (`g_V = g_A = 1/2`, no dependence on `sin²θ`). -/
theorem channelWeight_neutrino : channelWeight .neutrino = 1 / 2 := by
  norm_num [channelWeight, vectorCoupling, axialCoupling, ZChannel.isospin3,
    ZChannel.charge, ZChannel.colours]

/-- Charged-lepton weight `(−1/2 + 2 s²)² + 1/4 = 0.2513645636` at `s² = 0.23153`. -/
theorem channelWeight_chargedLepton :
    channelWeight .chargedLepton = 628411409 / 2500000000 := by
  norm_num [channelWeight, vectorCoupling, axialCoupling, ZChannel.isospin3,
    ZChannel.charge, ZChannel.colours, sin2_theta_eff_lept]

/-- Hadronic weight `2 · 3((1/2 − 4s²/3)² + 1/4) + 3 · 3((−1/2 + 2s²/3)² + 1/4)
    = 5.0448033998…`. -/
theorem hadronicWeight :
    2 * channelWeight .upQuark + 3 * channelWeight .downQuark = 37836025499 / 7500000000 := by
  norm_num [channelWeight, vectorCoupling, axialCoupling, ZChannel.isospin3,
    ZChannel.charge, ZChannel.colours, sin2_theta_eff_lept]

/-- Everything except the neutrinos: `3 · w_ℓ + 2 · w_u + 3 · w_d = 5.798897090666…`. -/
theorem nonNeutrinoWeight :
    3 * channelWeight .chargedLepton +
      (2 * channelWeight .upQuark + 3 * channelWeight .downQuark) =
      2174586409 / 375000000 := by
  rw [channelWeight_chargedLepton, hadronicWeight]; norm_num

/-! ## Affine structure in `N_ν` -/

/-- Each extra light neutrino species adds the same partial width. -/
theorem zWidthTree_succ (n : ℕ) :
    zWidthTree (n + 1) = zWidthTree n + zPartialWidth .neutrino := by
  unfold zWidthTree; push_cast; ring

/-- Same step with the QCD factor (which does not touch the neutrinos). -/
theorem zWidthCorrected_succ (n : ℕ) :
    zWidthCorrected (n + 1) = zWidthCorrected n + zPartialWidth .neutrino := by
  unfold zWidthCorrected; push_cast; ring

/-- The neutrino partial width is half the width unit. -/
theorem zPartialWidth_neutrino : zPartialWidth .neutrino = zWidthUnit / 2 := by
  unfold zPartialWidth; rw [channelWeight_neutrino]; push_cast; ring

/-- Closed form of the tree-level total: `Γ_unit · (n/2 + 5.798897…)`. -/
theorem zWidthTree_eq (n : ℕ) :
    zWidthTree n = zWidthUnit * ((n : ℝ) / 2 + 2174586409 / 375000000) := by
  have hν : (channelWeight .neutrino : ℝ) = 1 / 2 := by
    rw [channelWeight_neutrino]; push_cast; ring
  have hrest : (3 * (channelWeight .chargedLepton : ℝ) +
      (2 * (channelWeight .upQuark : ℝ) + 3 * (channelWeight .downQuark : ℝ))) =
      2174586409 / 375000000 := by
    have := congrArg (fun q : ℚ => (q : ℝ)) nonNeutrinoWeight
    push_cast at this; linarith
  unfold zWidthTree zHadronicWidthTree zPartialWidth
  linear_combination (n : ℝ) * zWidthUnit * hν + zWidthUnit * hrest

/-- Closed form with the QCD factor: `Γ_unit · (n/2 + 5.798897…) + shift · 5.044803…`. -/
theorem zWidthCorrected_eq (n : ℕ) :
    zWidthCorrected n = zWidthUnit * ((n : ℝ) / 2 + 2174586409 / 375000000) +
      qcdShiftUnit * (37836025499 / 7500000000) := by
  have hν : (channelWeight .neutrino : ℝ) = 1 / 2 := by
    rw [channelWeight_neutrino]; push_cast; ring
  have hrest : (3 * (channelWeight .chargedLepton : ℝ) +
      (2 * (channelWeight .upQuark : ℝ) + 3 * (channelWeight .downQuark : ℝ))) =
      2174586409 / 375000000 := by
    have := congrArg (fun q : ℚ => (q : ℝ)) nonNeutrinoWeight
    push_cast at this; linarith
  have hhad : (2 * (channelWeight .upQuark : ℝ) + 3 * (channelWeight .downQuark : ℝ)) =
      37836025499 / 7500000000 := by
    have := congrArg (fun q : ℚ => (q : ℝ)) hadronicWeight
    push_cast at this; linarith
  unfold zWidthCorrected qcdFactor zHadronicWidthTree zPartialWidth qcdShiftUnit
  linear_combination (n : ℝ) * zWidthUnit * hν + zWidthUnit * hrest +
    zWidthUnit * ((alpha_s_mz.value : ℝ) / Real.pi) * hhad

/-! ## Certified brackets for the two real coefficients -/

/-- `π` to six decimals, as rationals. -/
theorem pi_bracket : (3141592 / 1000000 : ℝ) < Real.pi ∧ Real.pi < 3141593 / 1000000 := by
  have h1 := Real.pi_gt_d6
  have h2 := Real.pi_lt_d6
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-- **The width unit** `G_F M_Z³/(6√2π) ∈ [0.331769, 0.33177] GeV`. -/
theorem zWidthUnit_bounds :
    (331769 / 1000000 : ℝ) ≤ zWidthUnit ∧ zWidthUnit ≤ 33177 / 100000 := by
  obtain ⟨hpi1, hpi2⟩ := pi_bracket
  have hs1 : (14142135 / 10000000 : ℝ) < Real.sqrt 2 := by
    rw [Real.lt_sqrt (by norm_num)]; norm_num
  have hs2 : Real.sqrt 2 < 14142136 / 10000000 := by
    rw [Real.sqrt_lt' (by norm_num)]; norm_num
  have hlo : (14142135 / 10000000 : ℝ) * (3141592 / 1000000) < Real.sqrt 2 * Real.pi :=
    mul_lt_mul'' hs1 hpi1 (by norm_num) (by norm_num)
  have hhi : Real.sqrt 2 * Real.pi < (14142136 / 10000000 : ℝ) * (3141593 / 1000000) :=
    mul_lt_mul'' hs2 hpi2 (Real.sqrt_nonneg 2) Real.pi_pos.le
  have hp : 0 < 6 * Real.sqrt 2 * Real.pi := by positivity
  have hK : fermiConstant_GeVm2 * (z_boson_mass.value : ℝ) ^ 3 =
      11663785 / 1000000000000 * (911880 / 10000) ^ 3 := by
    norm_num [fermiConstant_GeVm2, z_boson_mass]
  have h6 : 6 * Real.sqrt 2 * Real.pi = 6 * (Real.sqrt 2 * Real.pi) := by ring
  unfold zWidthUnit
  rw [hK]
  constructor
  · rw [le_div_iff₀ hp, h6]; nlinarith
  · rw [div_le_iff₀ hp, h6]; nlinarith

/-- **The QCD shift unit** `G_F M_Z³/(6√2π) · α_s/π ∈ [0.012461, 0.012462] GeV`. -/
theorem qcdShiftUnit_bounds :
    (12461 / 1000000 : ℝ) ≤ qcdShiftUnit ∧ qcdShiftUnit ≤ 12462 / 1000000 := by
  obtain ⟨hpi1, hpi2⟩ := pi_bracket
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  have hα : (alpha_s_mz.value : ℝ) = 1180 / 10000 := by norm_num [alpha_s_mz]
  unfold qcdShiftUnit
  rw [hα, mul_div_assoc']
  constructor
  · rw [le_div_iff₀ Real.pi_pos]; nlinarith
  · rw [div_le_iff₀ Real.pi_pos]; nlinarith

/-- **Cross-check against `NeutrinoTest`.** That module evaluates the invisible width with
    the full Standard Model per-species value `Γ_ν = 0.1671 GeV`
    (`neutrino_w5_zInvisibleWidthGeV _ (1671 / 10000)`). The improved-Born neutrino width
    here, `Γ_unit/2`, is smaller by between 0.0012 and 0.0013 GeV (about 0.7 %). Within
    PDG eq. (55.7) the neutrino channel has no QED or QCD radiator, so the gap is the
    electroweak factor `ρ_ν` set to 1 here (implied `ρ_ν ≈ 1.007`); that attribution is
    cited, not proved. -/
theorem zPartialWidth_neutrino_vs_neutrinoTest :
    (1671 / 10000 : ℝ) - zPartialWidth .neutrino ∈ Set.Icc (12 / 10000 : ℝ) (13 / 10000) := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  rw [zPartialWidth_neutrino, Set.mem_Icc]
  constructor <;> linarith

/-- The measured width `Γ_Z = 2.4955 GeV` as a real number. -/
theorem z_boson_width_value : (z_boson_width.value : ℝ) = 24955 / 10000 := by
  norm_num [z_boson_width]

/-! ## Target 1: the three-neutrino tree-level width -/

/-- **Tree-level Z width for three light neutrinos: `2.421 ≤ Γ ≤ 2.422 GeV`**
    (central `2.42155`). The full Standard Model prediction is `2.4942 GeV`; the gap is
    the omitted QCD, QED and electroweak-vertex corrections. -/
theorem zWidthTree_three_mem : zWidthTree 3 ∈ Set.Icc (2421 / 1000 : ℝ) (2422 / 1000) := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  rw [zWidthTree_eq, Set.mem_Icc]
  push_cast
  constructor <;> nlinarith

/-! ## Target 2: the `[2, 3] GeV` band admits one to six neutrino species -/

/-- **The `[2, 3] GeV` band does not count neutrinos.** For every natural `n`, the
    tree-level width with `n` light neutrino species lies in `[2, 3] GeV` exactly when
    `1 ≤ n ≤ 6`. The band on `ParticleZooTest.z_boson_width`, labelled "SM 3-generation
    prediction", is therefore passed by six different neutrino counts. -/
theorem zWidth_band_admits_one_to_six (n : ℕ) :
    zWidthTree n ∈ Set.Icc (2 : ℝ) 3 ↔ 1 ≤ n ∧ n ≤ 6 := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [zWidthTree_eq, Set.mem_Icc]
  constructor
  · rintro ⟨h2, h3⟩
    by_contra hn
    rcases (show n = 0 ∨ 7 ≤ n by omega) with h0 | h7
    · subst h0
      push_cast at h2
      nlinarith
    · have h7' : (7 : ℝ) ≤ n := by exact_mod_cast h7
      have hm := mul_le_mul_of_nonneg_left h7' hg
      nlinarith
  · rintro ⟨h1, h6⟩
    have h1' : (1 : ℝ) ≤ n := by exact_mod_cast h1
    have h6' : (n : ℝ) ≤ 6 := by exact_mod_cast h6
    have hm1 := mul_le_mul_of_nonneg_left h1' hg
    have hm6 := mul_le_mul_of_nonneg_left h6' hg
    constructor <;> nlinarith

/-- **The same with the QCD factor**: `zWidthCorrected n ∈ [2, 3] ↔ 1 ≤ n ≤ 6`
    (corrected widths 2.153 and 2.982 GeV at `n = 1` and `6`; 1.987 and 3.148 GeV at
    `n = 0` and `7`). -/
theorem zWidthCorrected_band_admits_one_to_six (n : ℕ) :
    zWidthCorrected n ∈ Set.Icc (2 : ℝ) 3 ↔ 1 ≤ n ∧ n ≤ 6 := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  obtain ⟨q1, q2⟩ := qcdShiftUnit_bounds
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [zWidthCorrected_eq, Set.mem_Icc]
  constructor
  · rintro ⟨h2, h3⟩
    by_contra hn
    rcases (show n = 0 ∨ 7 ≤ n by omega) with h0 | h7
    · subst h0
      push_cast at h2
      nlinarith
    · have h7' : (7 : ℝ) ≤ n := by exact_mod_cast h7
      have hm := mul_le_mul_of_nonneg_left h7' hg
      nlinarith
  · rintro ⟨h1, h6⟩
    have h1' : (1 : ℝ) ≤ n := by exact_mod_cast h1
    have h6' : (n : ℝ) ≤ 6 := by exact_mod_cast h6
    have hm1 := mul_le_mul_of_nonneg_left h1' hg
    have hm6 := mul_le_mul_of_nonneg_left h6' hg
    constructor <;> nlinarith

/-- **The naive reading is false.** It is not the case that every neutrino count whose
    tree-level width lies in `[2, 3] GeV` equals 3: one species (2.090 GeV) passes. -/
theorem zWidth_band_does_not_select_three :
    ¬ ∀ n : ℕ, zWidthTree n ∈ Set.Icc (2 : ℝ) 3 → n = 3 := by
  intro h
  have h1 : zWidthTree 1 ∈ Set.Icc (2 : ℝ) 3 := (zWidth_band_admits_one_to_six 1).2 ⟨le_rfl, by norm_num⟩
  exact absurd (h 1 h1) (by norm_num)

/-! ## Target 3: with the QCD factor only three species fit -/

/-- **Only `N_ν = 3` lands within 0.08 GeV of the measured width.** With the first-order
    QCD factor on the hadronic channels, for every natural `n`,
    `|zWidthCorrected n − 2.4955| ≤ 0.08 ↔ n = 3`. Widths: 2.319 (`n = 2`),
    2.484 (`n = 3`), 2.650 (`n = 4`) GeV. The window 0.08 GeV is just under half the
    per-species step `Γ_ν = 0.1659 GeV`. The QCD factor is not what makes the selection:
    the bare tree-level sum passes the same iff (`zWidthTree_selects_three`, margin
    0.006 GeV); the factor shrinks the `n = 3` residual from 0.074 to 0.011 GeV. -/
theorem zWidth_corrected_selects_three (n : ℕ) :
    |zWidthCorrected n - (z_boson_width.value : ℝ)| ≤ 8 / 100 ↔ n = 3 := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  obtain ⟨q1, q2⟩ := qcdShiftUnit_bounds
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [zWidthCorrected_eq, z_boson_width_value, abs_le]
  constructor
  · rintro ⟨hlo, hhi⟩
    by_contra hn
    rcases (show n ≤ 2 ∨ 4 ≤ n by omega) with h | h
    · have h' : (n : ℝ) ≤ 2 := by exact_mod_cast h
      have hm := mul_le_mul_of_nonneg_left h' hg
      nlinarith
    · have h' : (4 : ℝ) ≤ n := by exact_mod_cast h
      have hm := mul_le_mul_of_nonneg_left h' hg
      nlinarith
  · rintro rfl
    push_cast
    constructor <;> nlinarith

/-- **The corrected `N_ν = 3` residual**: the measured width exceeds the prediction by
    between 0.011 and 0.012 GeV, about 4.8 times the experimental error of 0.0023 GeV.
    This is the size of the corrections the module omits. -/
theorem zWidthCorrected_three_residual :
    (z_boson_width.value : ℝ) - zWidthCorrected 3 ∈ Set.Icc (11 / 1000 : ℝ) (12 / 1000) := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  obtain ⟨q1, q2⟩ := qcdShiftUnit_bounds
  rw [zWidthCorrected_eq, z_boson_width_value, Set.mem_Icc]
  push_cast
  constructor <;> nlinarith

/-- **Without the QCD factor no neutrino count fits to 0.07 GeV.** For every natural `n`,
    the tree-level width misses the measured 2.4955 GeV by more than 0.07 GeV
    (closest: `n = 3` at 0.074 GeV, `n = 4` at 0.092 GeV). -/
theorem zWidthTree_misses_measurement (n : ℕ) :
    7 / 100 < |zWidthTree n - (z_boson_width.value : ℝ)| := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [zWidthTree_eq, z_boson_width_value, lt_abs]
  rcases (show n ≤ 3 ∨ 4 ≤ n by omega) with h | h
  · right
    have h' : (n : ℝ) ≤ 3 := by exact_mod_cast h
    have hm := mul_le_mul_of_nonneg_left h' hg
    nlinarith
  · left
    have h' : (4 : ℝ) ≤ n := by exact_mod_cast h
    have hm := mul_le_mul_of_nonneg_left h' hg
    nlinarith

/-- **The tree-level sum also selects 3 at 0.08 GeV, narrowly.** For every natural `n`,
    `|zWidthTree n − 2.4955| ≤ 0.08 ↔ n = 3` (residuals 0.074 for `n = 3` and 0.092
    for `n = 4`). Recorded so that the role of the QCD factor is not overstated: it
    shrinks the `n = 3` residual from 0.074 to 0.011 GeV, it does not create the
    selection. -/
theorem zWidthTree_selects_three (n : ℕ) :
    |zWidthTree n - (z_boson_width.value : ℝ)| ≤ 8 / 100 ↔ n = 3 := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [zWidthTree_eq, z_boson_width_value, abs_le]
  constructor
  · rintro ⟨hlo, hhi⟩
    by_contra hn
    rcases (show n ≤ 2 ∨ 4 ≤ n by omega) with h | h
    · have h' : (n : ℝ) ≤ 2 := by exact_mod_cast h
      have hm := mul_le_mul_of_nonneg_left h' hg
      nlinarith
    · have h' : (4 : ℝ) ≤ n := by exact_mod_cast h
      have hm := mul_le_mul_of_nonneg_left h' hg
      nlinarith
  · rintro rfl
    push_cast
    constructor <;> nlinarith

/-! ## The neutrino count the width implies -/

/-- The real number `x` with `zWidthTree 0 + x · Γ_ν = Γ_Z(measured)`: the light-neutrino
    count the tree-level prediction needs to reproduce the measured width. -/
noncomputable def nuCountFromWidthTree : ℝ :=
  ((z_boson_width.value : ℝ) - zWidthTree 0) / zPartialWidth .neutrino

/-- The same count with the QCD factor on the hadronic channels. -/
noncomputable def nuCountFromWidthCorrected : ℝ :=
  ((z_boson_width.value : ℝ) - zWidthCorrected 0) / zPartialWidth .neutrino

/-- **Tree level implies `N_ν ∈ [3.44, 3.45]`**: nearly halfway between 3 and 4. -/
theorem nuCountFromWidthTree_mem :
    nuCountFromWidthTree ∈ Set.Icc (344 / 100 : ℝ) (345 / 100) := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  have hp : 0 < zWidthUnit / 2 := by linarith
  have h0 := zWidthTree_eq 0
  unfold nuCountFromWidthTree
  rw [zPartialWidth_neutrino, h0, z_boson_width_value, Set.mem_Icc, le_div_iff₀ hp,
    div_le_iff₀ hp]
  push_cast
  constructor <;> nlinarith

/-- **With the QCD factor, `N_ν ∈ [3.06, 3.07]`.** For comparison, the LEP invisible-width
    determination with the corrected luminosity is `2.9963 ± 0.0074`
    (`ChargeAndUnitarityTest.neutrino_generations_lep_corrected`); that analysis uses the
    measured hadronic and leptonic widths, this one uses predicted ones, and the 0.07
    difference is the omitted corrections. -/
theorem nuCountFromWidthCorrected_mem :
    nuCountFromWidthCorrected ∈ Set.Icc (306 / 100 : ℝ) (307 / 100) := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  obtain ⟨q1, q2⟩ := qcdShiftUnit_bounds
  have hp : 0 < zWidthUnit / 2 := by linarith
  have h0 := zWidthCorrected_eq 0
  unfold nuCountFromWidthCorrected
  rw [zPartialWidth_neutrino, h0, z_boson_width_value, Set.mem_Icc, le_div_iff₀ hp,
    div_le_iff₀ hp]
  push_cast
  constructor <;> nlinarith

/-! ## Robustness: the selection survives the inputs' quoted errors -/

/-- Channel weight `N_c((T₃ − 2Qs)² + T₃²)` at an arbitrary mixing angle `s`. -/
noncomputable def channelWeightAt (s : ℝ) (c : ZChannel) : ℝ :=
  (c.colours : ℝ) * (((c.isospin3 : ℝ) - 2 * (c.charge : ℝ) * s) ^ 2 + (c.isospin3 : ℝ) ^ 2)

/-- The QCD-corrected total width at mixing angle `s` and strong coupling `αs`
    (`G_F` and `M_Z` held at their central values through `zWidthUnit`). -/
noncomputable def zWidthCorrectedAt (s αs : ℝ) (nν : ℕ) : ℝ :=
  zWidthUnit * (nν * channelWeightAt s .neutrino + 3 * channelWeightAt s .chargedLepton +
    (1 + αs / Real.pi) * (2 * channelWeightAt s .upQuark + 3 * channelWeightAt s .downQuark))

/-- At the cited central inputs the parametrised width is `zWidthCorrected`. -/
theorem zWidthCorrectedAt_central (n : ℕ) :
    zWidthCorrectedAt (sin2_theta_eff_lept.value : ℝ) (alpha_s_mz.value : ℝ) n =
      zWidthCorrected n := by
  unfold zWidthCorrectedAt zWidthCorrected qcdFactor zHadronicWidthTree zPartialWidth
    channelWeightAt channelWeight vectorCoupling axialCoupling
  push_cast
  ring

/-- **The selection is not an artefact of central values.** For every mixing angle `s`
    within three standard deviations of `sin²θ_eff^lept = 0.23153 ± 0.00016`, every
    `α_s` within three standard deviations of `0.1180 ± 0.0009`, every measured width `Γ`
    within three standard deviations of `2.4955 ± 0.0023 GeV`, and every natural `n`:
    `|zWidthCorrectedAt s α_s n − Γ| ≤ 0.08 ↔ n = 3`. `G_F` and `M_Z` stay at their
    central values (their relative errors, `5·10⁻⁷` and `2·10⁻⁵`, are not propagated
    here). -/
theorem zWidth_corrected_selects_three_robust (s αs Γ : ℝ)
    (hs : s ∈ Set.Icc (23105 / 100000 : ℝ) (23201 / 100000))
    (hα : αs ∈ Set.Icc (1153 / 10000 : ℝ) (1207 / 10000))
    (hΓ : Γ ∈ Set.Icc (24886 / 10000 : ℝ) (25024 / 10000)) (n : ℕ) :
    |zWidthCorrectedAt s αs n - Γ| ≤ 8 / 100 ↔ n = 3 := by
  obtain ⟨g1, g2⟩ := zWidthUnit_bounds
  obtain ⟨pi1, pi2⟩ := pi_bracket
  obtain ⟨hs1, hs2⟩ := hs
  obtain ⟨ha1, ha2⟩ := hα
  obtain ⟨hΓ1, hΓ2⟩ := hΓ
  have eν : channelWeightAt s .neutrino = 1 / 2 := by
    simp only [channelWeightAt, ZChannel.colours, ZChannel.isospin3, ZChannel.charge]
    push_cast; ring
  have eL : channelWeightAt s .chargedLepton = (-1 / 2 + 2 * s) ^ 2 + 1 / 4 := by
    simp only [channelWeightAt, ZChannel.colours, ZChannel.isospin3, ZChannel.charge]
    push_cast; ring
  have eU : channelWeightAt s .upQuark = 3 * ((1 / 2 - 4 / 3 * s) ^ 2 + 1 / 4) := by
    simp only [channelWeightAt, ZChannel.colours, ZChannel.isospin3, ZChannel.charge]
    push_cast; ring
  have eD : channelWeightAt s .downQuark = 3 * ((-1 / 2 + 2 / 3 * s) ^ 2 + 1 / 4) := by
    simp only [channelWeightAt, ZChannel.colours, ZChannel.isospin3, ZChannel.charge]
    push_cast; ring
  -- each weight is a convex quadratic, decreasing on the box: bound it by its endpoints
  have hL1 : (7538 / 10000 : ℝ) ≤ 3 * ((-1 / 2 + 2 * s) ^ 2 + 1 / 4) := by
    nlinarith [sq_nonneg (23201 / 100000 - s)]
  have hL2 : 3 * ((-1 / 2 + 2 * s) ^ 2 + 1 / 4) ≤ 7544 / 10000 := by
    nlinarith [mul_nonneg (sub_nonneg.2 hs1) (sub_nonneg.2 hs2)]
  have hH1 : (50413 / 10000 : ℝ) ≤ 2 * (3 * ((1 / 2 - 4 / 3 * s) ^ 2 + 1 / 4)) +
      3 * (3 * ((-1 / 2 + 2 / 3 * s) ^ 2 + 1 / 4)) := by
    nlinarith [sq_nonneg (23201 / 100000 - s)]
  have hH2 : 2 * (3 * ((1 / 2 - 4 / 3 * s) ^ 2 + 1 / 4)) +
      3 * (3 * ((-1 / 2 + 2 / 3 * s) ^ 2 + 1 / 4)) ≤ 50483 / 10000 := by
    nlinarith [mul_nonneg (sub_nonneg.2 hs1) (sub_nonneg.2 hs2)]
  have ht1 : (367 / 10000 : ℝ) ≤ αs / Real.pi := by
    rw [le_div_iff₀ Real.pi_pos]; nlinarith
  have ht2 : αs / Real.pi ≤ 3843 / 100000 := by
    rw [div_le_iff₀ Real.pi_pos]; nlinarith
  unfold zWidthCorrectedAt
  rw [eν, eL, eU, eD]
  generalize 3 * ((-1 / 2 + 2 * s) ^ 2 + 1 / 4) = L at hL1 hL2 ⊢
  generalize 2 * (3 * ((1 / 2 - 4 / 3 * s) ^ 2 + 1 / 4)) +
      3 * (3 * ((-1 / 2 + 2 / 3 * s) ^ 2 + 1 / 4)) = H at hH1 hH2 ⊢
  generalize αs / Real.pi = t at ht1 ht2 ⊢
  have hP1 : (1 + 367 / 10000) * (50413 / 10000 : ℝ) ≤ (1 + t) * H :=
    mul_le_mul (by linarith) hH1 (by norm_num) (by linarith)
  have hP2 : (1 + t) * H ≤ (1 + 3843 / 100000) * (50483 / 10000 : ℝ) :=
    mul_le_mul (by linarith) hH2 (by linarith) (by norm_num)
  generalize (1 + t) * H = P at hP1 hP2 ⊢
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have hg : (0 : ℝ) ≤ zWidthUnit := by linarith
  rw [abs_le]
  constructor
  · rintro ⟨hlo, hhi⟩
    by_contra hn
    rcases (show n ≤ 2 ∨ 4 ≤ n by omega) with h | h
    · have h' : (n : ℝ) ≤ 2 := by exact_mod_cast h
      have hb := mul_le_mul g2
        (show (n : ℝ) * (1 / 2) + L + P ≤ 2 * (1 / 2) + 7544 / 10000 +
          (1 + 3843 / 100000) * (50483 / 10000) by linarith)
        (by nlinarith) (by norm_num)
      linarith
    · have h' : (4 : ℝ) ≤ n := by exact_mod_cast h
      have hb := mul_le_mul g1
        (show 4 * (1 / 2) + 7538 / 10000 + (1 + 367 / 10000) * (50413 / 10000) ≤
          (n : ℝ) * (1 / 2) + L + P by linarith)
        (by norm_num) hg
      linarith
  · rintro rfl
    push_cast
    have hb1 := mul_le_mul g1
      (show 3 * (1 / 2) + 7538 / 10000 + (1 + 367 / 10000) * (50413 / 10000) ≤
        (3 : ℝ) * (1 / 2) + L + P by linarith)
      (by norm_num) hg
    have hb2 := mul_le_mul g2
      (show (3 : ℝ) * (1 / 2) + L + P ≤ 3 * (1 / 2) + 7544 / 10000 +
        (1 + 3843 / 100000) * (50483 / 10000) by linarith)
      (by linarith) (by norm_num)
    constructor <;> linarith

/-- The cited central inputs lie in the robustness boxes, so the robust theorem contains
    `zWidth_corrected_selects_three` as an instance. -/
example (n : ℕ) : |zWidthCorrected n - (z_boson_width.value : ℝ)| ≤ 8 / 100 ↔ n = 3 := by
  rw [← zWidthCorrectedAt_central]
  exact zWidth_corrected_selects_three_robust _ _ _
    (by norm_num [sin2_theta_eff_lept]) (by norm_num [alpha_s_mz])
    (by norm_num [z_boson_width]) n

/-! ## Summary -/

/-- **The verdict in one statement.** The `[2, 3] GeV` band is passed by exactly the
    neutrino counts `1, …, 6`, while the QCD-corrected sum of partial widths is within
    0.08 GeV of the measured `Γ_Z` for `N_ν = 3` and for no other natural number. The
    second conjunct also holds without the QCD factor (`zWidthTree_selects_three`), with
    a 0.006 GeV margin instead of 0.069 GeV. -/
theorem zWidth_generation_count_verdict :
    (∀ n : ℕ, zWidthTree n ∈ Set.Icc (2 : ℝ) 3 ↔ 1 ≤ n ∧ n ≤ 6) ∧
    (∀ n : ℕ, |zWidthCorrected n - (z_boson_width.value : ℝ)| ≤ 8 / 100 ↔ n = 3) :=
  ⟨zWidth_band_admits_one_to_six, zWidth_corrected_selects_three⟩

/-! ## Checks -/

#check @zWidth_band_admits_one_to_six
#check @zWidth_corrected_selects_three
#check zWidthTree_three_mem

/-- Concrete instance: the tree width with six species is inside the band, and with
    seven it is not. -/
example : zWidthTree 6 ∈ Set.Icc (2 : ℝ) 3 ∧ zWidthTree 7 ∉ Set.Icc (2 : ℝ) 3 :=
  ⟨(zWidth_band_admits_one_to_six 6).2 ⟨by norm_num, le_rfl⟩,
    fun h => absurd ((zWidth_band_admits_one_to_six 7).1 h).2 (by norm_num)⟩

/-- Concrete instance: two and four species are both outside the 0.08 GeV window. -/
example : 8 / 100 < |zWidthCorrected 2 - (z_boson_width.value : ℝ)| ∧
    8 / 100 < |zWidthCorrected 4 - (z_boson_width.value : ℝ)| :=
  ⟨lt_of_not_ge fun h => absurd ((zWidth_corrected_selects_three 2).1 h) (by norm_num),
    lt_of_not_ge fun h => absurd ((zWidth_corrected_selects_three 4).1 h) (by norm_num)⟩

/-- Concrete instance: the charged-lepton vector coupling is small and negative,
    `g_V^ℓ = −1/2 + 2 · 0.23153 = −0.03694`. -/
example : vectorCoupling .chargedLepton = -3694 / 100000 := by
  norm_num [vectorCoupling, ZChannel.isospin3, ZChannel.charge, sin2_theta_eff_lept]

assert_pure_kernel top_channel_closed
assert_pure_kernel channelWeight_neutrino
assert_pure_kernel channelWeight_chargedLepton
assert_pure_kernel hadronicWeight
assert_pure_kernel nonNeutrinoWeight
assert_pure_kernel zWidthTree_succ
assert_pure_kernel zWidthCorrected_succ
assert_pure_kernel zPartialWidth_neutrino
assert_pure_kernel zWidthTree_eq
assert_pure_kernel zWidthCorrected_eq
assert_pure_kernel pi_bracket
assert_pure_kernel zWidthUnit_bounds
assert_pure_kernel qcdShiftUnit_bounds
assert_pure_kernel zPartialWidth_neutrino_vs_neutrinoTest
assert_pure_kernel z_boson_width_value
assert_pure_kernel zWidthTree_three_mem
assert_pure_kernel zWidth_band_admits_one_to_six
assert_pure_kernel zWidthCorrected_band_admits_one_to_six
assert_pure_kernel zWidth_band_does_not_select_three
assert_pure_kernel zWidth_corrected_selects_three
assert_pure_kernel zWidthCorrected_three_residual
assert_pure_kernel zWidthTree_misses_measurement
assert_pure_kernel zWidthTree_selects_three
assert_pure_kernel nuCountFromWidthTree_mem
assert_pure_kernel nuCountFromWidthCorrected_mem
assert_pure_kernel zWidth_generation_count_verdict
assert_pure_kernel zWidthCorrectedAt_central
assert_pure_kernel zWidth_corrected_selects_three_robust

end PhysProof.ZBosonWidthDerivation

/- @dashboard
id: muon_decay_radiative_correction
label: Muon lifetime with electron phase space and the one-loop QED factor
domain: particle_physics
phase: 4
difficulty: easy
blocks:
blockedBy: particle_zoo_test, higgs_test, fundamental_constants_test
desc: Multiplies the tree-level muon-decay rate by the electron phase-space factor F(x) = 1 − 8x + 8x³ − x⁴ − 12x² ln x at x = (m_e/m_μ)² and by the Kinoshita–Sirlin one-loop QED factor 1 + (α/2π)(25/4 − π²), then checks the encoded PDG Fermi constant, muon mass and lifetime, CODATA electron mass and fine-structure constant and SI-exact Planck constant against the corrected formula. The ratio G_F² m_μ⁵ τ_μ F(x)(1 + δ)/(192π³ħ) lies in [0.999994, 0.999995], inside the window [1 − 5×10⁻⁵, 1 + 5×10⁻⁵]. Dropping the loop factor gives [1.0042, 1.0043]; dropping the phase-space factor gives [1.00018, 1.00019]; flipping the sign of the loop coefficient gives [1.0084, 1.0085]; all three fall outside the window.
relevance: ParticleZooTest brackets a 0.44 % gap between the PDG G_F² and the tree-level extraction from the muon lifetime and leaves the loop correction open. This module evaluates the two corrections that account for that gap and shows that together they leave a residual between 5×10⁻⁶ and 6×10⁻⁶ in the ratio. PDG extracts G_F from τ_μ with this formula, so the result is a consistency check of the encoded literals, not an independent prediction of G_F.
diffRationale: Exact rational arithmetic. π enters through Mathlib's six-digit bounds, ln 2 through its nine-digit bounds; the electron mass ratio is pinned between 2⁻¹⁶ and 2⁻¹⁴ so that the logarithm in F(x) is bracketed by multiples of ln 2.
ref: T. Kinoshita and A. Sirlin, Phys. Rev. 113, 1652 (1959); T. van Ritbergen and R. G. Stuart, Phys. Rev. Lett. 82, 488 (1999); S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
-/

/- PLAIN
Think of reconciling a till receipt. The muon's measured lifetime, read with the
simplest formula, says the weak force is 0.44 % weaker (in the squared coupling)
than the textbook value. Two itemised deductions explain the shortfall. First,
the electron the muon decays into is not massless, which removes a little room
for the decay products: the rate drops by 0.019 %. Second, the electron can emit
and reabsorb photons, which lowers the rate by another 0.42 %. Put both on the
receipt and the totals agree to six parts in a million.
confidence: 80
breaks: The textbook value of the coupling was itself extracted from this same lifetime with this same formula and its higher-order terms, so agreement is expected; the check is that the encoded numbers are mutually consistent, not that the formula predicts the coupling from nothing.
-/

import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Complex.ExponentialBounds
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Util.AssertPureKernel

/-! # Muon lifetime: electron phase space and the Kinoshita–Sirlin one-loop factor

One-line answer: with the electron phase-space factor and the one-loop QED factor
included, the muon-decay formula reproduces the encoded PDG Fermi constant from the
encoded muon mass and lifetime to within `6×10⁻⁶`, closing the `0.44 %` tree-level gap
that `ParticleZooTest.fermi_constant_radiative_gap_in_band` brackets.

The muon-decay rate including the leading corrections is (Kinoshita–Sirlin 1959; PDG
2024 electroweak review)

  `Γ_μ = G_F² m_μ⁵ / (192 π³) · F(x) · (1 + (α/2π)(25/4 − π²))`,
  `F(x) = 1 − 8x + 8x³ − x⁴ − 12 x² ln x`,  `x = (m_e/m_μ)²`,

with `ħ = 1`. Restoring `ħ` and using `τ_μ = ħ/Γ_μ`, the dimensionless ratio
`G_F² m_μ⁵ τ_μ F(x) (1 + δ) / (192 π³ ħ)` equals `1` when the inputs are consistent.
Since `ħ = h/(2π)`, `192 π³ ħ = 96 π² h`, the same rewriting that
`ParticleZooTest.gFermiSq_tree_MeVm4` uses, so `h` stays an exact SI rational.

## Main definitions

* `phaseSpaceF` — the electron phase-space function `F(x)`, for any real `x`.
* `kinoshitaSirlinDelta` — the one-loop QED correction `δ(α) = (α/2π)(25/4 − π²)`.
* `electronMuonMassRatioSq` — `x = (m_e/m_μ)²` from `electron_mass_mev` (CODATA 2022)
  and `muon_mass_mev` (PDG 2024).
* `alphaCodata2022` — `α = 1/137.035999177` from `alpha_inverse_codata2022`.
* `gFermiSqPDG_MeVm4` — `(G_F)²` in MeV⁻⁴ from `HiggsTest.fermiConstant_GeVm2`.
* `lifetimeRatioWith F δ` — `G_F² m_μ⁵ τ_μ F (1 + δ) / (96 π² h)` for any factor values.
* `lifetimeRatio` — that ratio at `F = phaseSpaceF x` and `δ = kinoshitaSirlinDelta α`.
* `lifetimeRatioNoLoop`, `lifetimeRatioNoPhaseSpace`, `lifetimeRatioTree` — the same
  ratio with the loop factor, the phase-space factor, or both set to `1`.
* `gFermiSqCorrected_MeVm4` — the corrected extraction `G_F²_tree / (F(x)(1 + δ))`.

## Main results

* `phaseSpaceF_one`, `phaseSpaceF_zero` — `F(1) = 0` (no phase space when `m_e = m_μ`)
  and `F(0) = 1` (massless electron; in Lean `log 0 = 0`, which agrees with the limit
  `x² ln x → 0`).
* `kinoshitaSirlinDelta_neg` — for `α > 0` the one-loop factor lowers the rate
  (`25/4 < π²`).
* `phaseSpaceF_at_electron_bounds` — `F(x) ∈ [0.99981294, 0.99981296]`.
* `one_add_kinoshitaSirlinDelta_bounds` — `1 + δ(α) ∈ [0.995796154, 0.995796161]`.
* `lifetimeRatio_tight` — the corrected ratio lies in `[0.999994, 0.999995]`.
* `lifetimeRatio_mem_window` — the corrected ratio lies in `[1 − 5×10⁻⁵, 1 + 5×10⁻⁵]`.
* Controls: `lifetimeRatioNoLoop_mem` (`[1.0042, 1.0043]`), `lifetimeRatioNoLoop_gt`
  (`> 1.004`), `lifetimeRatioNoPhaseSpace_mem` (`[1.00018, 1.00019]`),
  `lifetimeRatioTree_mem` (`[1.0044, 1.0045]`), `lifetimeRatioSignFlipped_mem`
  (`[1.0084, 1.0085]` with `π² − 25/4` in place of `25/4 − π²`), and the four
  `*_not_mem_window` theorems: each correction, with its sign, is needed to enter the
  window.
* `lifetimeRatioWith_eq_tree` — the ratio is `G_F²_PDG · F · (1 + δ) / G_F²_tree`, tying
  it to the in-tree `gFermiSq_tree_MeVm4`.
* `gFermiSq_corrected_residual_mem` — `G_F²_PDG − G_F²_corrected ∈ [−9, −6] × 10⁻²⁸`
  MeV⁻⁴, against the tree-level gap `[59, 61] × 10⁻²⁶`.
* `gFermiSq_corrected_residual_lt_tree_gap` — the corrected residual is less than
  `1/600` of the tree-level gap.

## Why this matters

`ParticleZooTest.fermi_constant_radiative_gap_in_band` records that the tree-level
extraction of `G_F²` from the muon lifetime sits `0.44 %` below the PDG value and
attributes the gap, in prose, to the Kinoshita–Sirlin correction and electron phase
space, while stating that deriving the loop correction stays open. This module
evaluates both factors in the kernel and shows that together they leave a residual
between `5×10⁻⁶` and `6×10⁻⁶` in the ratio. The controls show that neither factor alone suffices.

## Where it breaks

* Circularity. PDG and CODATA extract `G_F` from `τ_μ` using this formula together with
  its higher-order terms. Agreement is therefore expected: the module checks that the
  encoded literals are mutually consistent with the one-loop formula. It does not
  predict `G_F` independently of the muon lifetime.
* The formula is cited, not derived. The phase-space function is the tree-level
  Fermi-theory result as quoted in the PDG 2024 electroweak review; the coefficient
  `25/4 − π²` is the one-loop QED result of Kinoshita and Sirlin (Phys. Rev. 113, 1652
  (1959)). No phase-space integral or Feynman diagram is evaluated here.
* Omitted terms. The two-loop QED term (van Ritbergen and Stuart, Phys. Rev. Lett. 82,
  488 (1999)), the running of `α` to the muon mass scale, electron-mass corrections to the
  one-loop coefficient and the W-propagator term are not included, and their sizes are
  not computed here. The residual `ratio − 1 ≈ −5.6×10⁻⁶`, which `lifetimeRatio_tight`
  pins between `−6×10⁻⁶` and `−5×10⁻⁶`, is what the encoded inputs leave for them; this
  module does not attribute it.
* The window `5×10⁻⁵` is a chosen tolerance meant to leave room for those terms and for
  convention differences; that it does so is not proved. It is about nine times the
  residual. Input uncertainties are not propagated; every theorem uses
  central values.
* The `G_F` literal is the PDG 2025/2026 table value recorded in `HiggsTest`; the module
  inherits that literal's provenance notes.

Provenance: session 1062, task claude-muon-decay-kinoshita-sirlin-2026-11-16; extends
`ParticleZooTest` pass 28 (`gFermiSq_tree_MeVm4`, `fermi_constant_radiative_gap_in_band`).
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.MuonDecayRadiativeCorrection

open PhysProof

/-! ## The two correction factors -/

/-- **Electron phase-space function for muon decay**,
    `F(x) = 1 − 8x + 8x³ − x⁴ − 12 x² ln x`, with `x = (m_e/m_μ)²`. Cited from the
    Fermi-theory muon-decay rate (PDG 2024 electroweak review); defined here for every
    real `x`, with Mathlib's `Real.log` (so `log 0 = 0` and `log x = log |x|`). Only
    `0 < x < 1` is physical. -/
noncomputable def phaseSpaceF (x : ℝ) : ℝ :=
  1 - 8 * x + 8 * x ^ 3 - x ^ 4 - 12 * x ^ 2 * Real.log x

/-- **One-loop QED correction to the muon-decay rate** (Kinoshita and Sirlin,
    Phys. Rev. 113, 1652 (1959)), in the limit `m_e → 0`:
    `δ(α) = (α / 2π) (25/4 − π²)`. The rate is multiplied by `1 + δ(α)`. The
    coefficient is cited, not derived here. -/
noncomputable def kinoshitaSirlinDelta (α : ℝ) : ℝ :=
  α / (2 * Real.pi) * (25 / 4 - Real.pi ^ 2)

/-- `F(1) = 0`: when the electron is as heavy as the muon there is no phase space. -/
theorem phaseSpaceF_one : phaseSpaceF 1 = 0 := by
  unfold phaseSpaceF
  simp

/-- `F(0) = 1`: the massless-electron value. Lean's `Real.log 0 = 0` makes this an
    evaluation; it also agrees with the limit, since `x² ln x → 0` as `x → 0⁺`
    (not proved here). -/
theorem phaseSpaceF_zero : phaseSpaceF 0 = 1 := by
  unfold phaseSpaceF
  simp

/-- `δ(α) = α (25/(8π) − π/2)`: the form used for interval bounds. -/
theorem kinoshitaSirlinDelta_eq (α : ℝ) :
    kinoshitaSirlinDelta α = α * (25 / (8 * Real.pi) - Real.pi / 2) := by
  unfold kinoshitaSirlinDelta
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp
  ring

/-- **The one-loop factor lowers the decay rate.** For every `α > 0`, `δ(α) < 0`,
    because `25/4 < π²` (`π > 3`). A slower decay means a longer lifetime, so the
    tree-level formula, which omits this factor, reads the measured lifetime as a
    weaker coupling. -/
theorem kinoshitaSirlinDelta_neg {α : ℝ} (hα : 0 < α) : kinoshitaSirlinDelta α < 0 := by
  unfold kinoshitaSirlinDelta
  have h3 := Real.pi_gt_three
  apply mul_neg_of_pos_of_neg
  · positivity
  · nlinarith

/-! ## Inputs -/

/-- Squared electron-to-muon mass ratio `x = (m_e/m_μ)² ≈ 2.339×10⁻⁵`, from
    `electron_mass_mev` (CODATA 2022) and `muon_mass_mev` (PDG 2024). -/
noncomputable def electronMuonMassRatioSq : ℝ :=
  ((electron_mass_mev.value : ℝ) / (muon_mass_mev.value : ℝ)) ^ 2

/-- Fine-structure constant `α = 1/137.035999177` from `alpha_inverse_codata2022`
    (CODATA 2022), the Thomson-limit value. The running value at `m_μ` is not used. -/
noncomputable def alphaCodata2022 : ℝ := 1 / (alpha_inverse_codata2022.value : ℝ)

/-- `G_F²` in MeV⁻⁴ from `HiggsTest.fermiConstant_GeVm2` (GeV⁻² converted by `10⁻⁶`),
    the same expression `fermi_constant_radiative_gap_in_band` uses. -/
noncomputable def gFermiSqPDG_MeVm4 : ℝ := (fermiConstant_GeVm2 / 10 ^ 6) ^ 2

/-- **The muon-lifetime consistency ratio for given correction factors**,
    `G_F² m_μ⁵ τ_μ · F · (1 + δ) / (96 π² h)`, with `τ_μ` in seconds and `h` in MeV·s.
    Since `96 π² h = 192 π³ ħ`, this is `G_F² m_μ⁵ τ_μ F (1 + δ) / (192 π³ ħ)`, which
    equals `1` exactly when the corrected rate formula holds for the inputs. -/
noncomputable def lifetimeRatioWith (F δ : ℝ) : ℝ :=
  gFermiSqPDG_MeVm4 * (muon_mass_mev.value : ℝ) ^ 5 * ((muon_lifetime_us.value : ℝ) / 10 ^ 6) *
    F * (1 + δ) / (96 * Real.pi ^ 2 * (planck_h_MeVs : ℝ))

/-- The corrected ratio: phase space at `x = (m_e/m_μ)²`, one-loop factor at the
    CODATA 2022 `α`. -/
noncomputable def lifetimeRatio : ℝ :=
  lifetimeRatioWith (phaseSpaceF electronMuonMassRatioSq) (kinoshitaSirlinDelta alphaCodata2022)

/-- Control: the ratio with the phase-space factor but without the loop factor. -/
noncomputable def lifetimeRatioNoLoop : ℝ :=
  lifetimeRatioWith (phaseSpaceF electronMuonMassRatioSq) 0

/-- Control: the ratio with the loop factor but without the phase-space factor. -/
noncomputable def lifetimeRatioNoPhaseSpace : ℝ :=
  lifetimeRatioWith 1 (kinoshitaSirlinDelta alphaCodata2022)

/-- Control: the tree-level ratio, with neither factor. -/
noncomputable def lifetimeRatioTree : ℝ := lifetimeRatioWith 1 0

/-- The π-free prefactor `G_F² m_μ⁵ τ_μ / (96 h)`; the ratio is this times
    `F (1 + δ) / π²`. -/
noncomputable def ratioPrefactor : ℝ :=
  gFermiSqPDG_MeVm4 * (muon_mass_mev.value : ℝ) ^ 5 * ((muon_lifetime_us.value : ℝ) / 10 ^ 6) /
    (96 * (planck_h_MeVs : ℝ))

/-! ## Exact rewritings -/

theorem lifetimeRatioWith_eq (F δ : ℝ) :
    lifetimeRatioWith F δ = ratioPrefactor * F * (1 + δ) / Real.pi ^ 2 := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have hh : (planck_h_MeVs : ℝ) ≠ 0 := by norm_num [planck_h_MeVs]
  unfold lifetimeRatioWith ratioPrefactor
  field_simp

/-- The prefactor as an explicit rational expression in the encoded literals. -/
theorem ratioPrefactor_eq :
    ratioPrefactor = (11663785 / 10 ^ 18 : ℝ) ^ 2 * (1056583755 / 10 ^ 7) ^ 5 *
      (21969811 / 10 ^ 13) / (96 * (662607015 / (1602176634 * 10 ^ 20))) := by
  unfold ratioPrefactor gFermiSqPDG_MeVm4 fermiConstant_GeVm2
  simp only [muon_mass_mev, muon_lifetime_us, planck_h_MeVs]
  push_cast
  ring

/-- **Tie to the in-tree tree-level extraction.** For any factor values the ratio is
    `G_F²_PDG · F · (1 + δ) / G_F²_tree`, where `G_F²_tree` is
    `ParticleZooTest.gFermiSq_tree_MeVm4 = 96 π² h / (m_μ⁵ τ_μ)`. -/
theorem lifetimeRatioWith_eq_tree (F δ : ℝ) :
    lifetimeRatioWith F δ = gFermiSqPDG_MeVm4 * F * (1 + δ) / gFermiSq_tree_MeVm4 := by
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have hh : (planck_h_MeVs : ℝ) ≠ 0 := by norm_num [planck_h_MeVs]
  have hm : (muon_mass_mev.value : ℝ) ≠ 0 := by norm_num [muon_mass_mev]
  have ht : (muon_lifetime_us.value : ℝ) ≠ 0 := by norm_num [muon_lifetime_us]
  unfold lifetimeRatioWith gFermiSq_tree_MeVm4
  field_simp

/-- The tree-level ratio is `G_F²_PDG / G_F²_tree`. -/
theorem lifetimeRatioTree_eq : lifetimeRatioTree = gFermiSqPDG_MeVm4 / gFermiSq_tree_MeVm4 := by
  unfold lifetimeRatioTree
  rw [lifetimeRatioWith_eq_tree]
  ring

theorem electronMuonMassRatioSq_eq :
    electronMuonMassRatioSq = ((51099895069 / 10 ^ 11 : ℝ) / (1056583755 / 10 ^ 7)) ^ 2 := by
  unfold electronMuonMassRatioSq
  simp only [electron_mass_mev, muon_mass_mev]
  push_cast
  ring

theorem alphaCodata2022_eq : alphaCodata2022 = 1000000000 / 137035999177 := by
  unfold alphaCodata2022
  simp only [alpha_inverse_codata2022]
  push_cast
  norm_num

/-! ## Bounds on the factors -/

/-- Six-digit π bracket from Mathlib's `Real.pi_gt_d6` and `Real.pi_lt_d6`. -/
theorem pi_bracket : (3141592 / 10 ^ 6 : ℝ) < Real.pi ∧ Real.pi < 3141593 / 10 ^ 6 := by
  constructor
  · have h := Real.pi_gt_d6
    norm_num at h ⊢
    linarith
  · have h := Real.pi_lt_d6
    norm_num at h ⊢
    linarith

/-- **The logarithm in `F(x)` is bracketed by multiples of `ln 2`.** Since
    `2⁻¹⁶ < x < 2⁻¹⁴` (`m_μ/m_e ≈ 206.77` lies between `2⁷` and `2⁸`),
    `−16 ln 2 < ln x < −14 ln 2`. -/
theorem log_electronMuonMassRatioSq_bounds :
    -(16 * Real.log 2) < Real.log electronMuonMassRatioSq ∧
      Real.log electronMuonMassRatioSq < -(14 * Real.log 2) := by
  have hx : 0 < electronMuonMassRatioSq := by
    rw [electronMuonMassRatioSq_eq]; positivity
  have h16 : 1 < (2 : ℝ) ^ 16 * electronMuonMassRatioSq := by
    rw [electronMuonMassRatioSq_eq]; norm_num
  have h14 : (2 : ℝ) ^ 14 * electronMuonMassRatioSq < 1 := by
    rw [electronMuonMassRatioSq_eq]; norm_num
  have e16 : Real.log ((2 : ℝ) ^ 16 * electronMuonMassRatioSq) =
      16 * Real.log 2 + Real.log electronMuonMassRatioSq := by
    rw [Real.log_mul (by positivity) hx.ne', Real.log_pow]; norm_num
  have e14 : Real.log ((2 : ℝ) ^ 14 * electronMuonMassRatioSq) =
      14 * Real.log 2 + Real.log electronMuonMassRatioSq := by
    rw [Real.log_mul (by positivity) hx.ne', Real.log_pow]; norm_num
  have p16 := Real.log_pos h16
  have n14 := Real.log_neg (by positivity) h14
  constructor <;> linarith

/-- `F(x)` lies between the polynomial part plus `12 x² ℓ_lo` and plus `12 x² ℓ_hi`
    whenever `ℓ_lo ≤ −ln x ≤ ℓ_hi`. -/
theorem phaseSpaceF_bounds_of_neg_log {x lLo lHi : ℝ}
    (hlo : lLo ≤ -Real.log x) (hhi : -Real.log x ≤ lHi) :
    1 - 8 * x + 8 * x ^ 3 - x ^ 4 + 12 * x ^ 2 * lLo ≤ phaseSpaceF x ∧
      phaseSpaceF x ≤ 1 - 8 * x + 8 * x ^ 3 - x ^ 4 + 12 * x ^ 2 * lHi := by
  have hx2 : 0 ≤ 12 * x ^ 2 := by positivity
  have a := mul_le_mul_of_nonneg_left hlo hx2
  have b := mul_le_mul_of_nonneg_left hhi hx2
  unfold phaseSpaceF
  constructor <;> nlinarith

/-- **Electron phase space at the physical mass ratio:**
    `F((m_e/m_μ)²) ∈ [0.99981294, 0.99981296]` (value `0.9998129492`). The electron
    mass lowers the rate by `0.0187 %`; the logarithmic term contributes only
    `7×10⁻⁸`. -/
theorem phaseSpaceF_at_electron_bounds :
    phaseSpaceF electronMuonMassRatioSq ∈ Set.Icc (99981294 / 10 ^ 8 : ℝ) (99981296 / 10 ^ 8) := by
  obtain ⟨hlo, hhi⟩ := log_electronMuonMassRatioSq_bounds
  have l2lo := Real.log_two_gt_d9
  have l2hi := Real.log_two_lt_d9
  have hA : (14 * (6931471803 / 10 ^ 10) : ℝ) ≤ -Real.log electronMuonMassRatioSq := by
    norm_num at l2lo ⊢; linarith
  have hB : -Real.log electronMuonMassRatioSq ≤ (16 * (6931471808 / 10 ^ 10) : ℝ) := by
    norm_num at l2hi ⊢; linarith
  obtain ⟨f1, f2⟩ := phaseSpaceF_bounds_of_neg_log hA hB
  rw [electronMuonMassRatioSq_eq] at f1 f2
  rw [electronMuonMassRatioSq_eq]
  constructor
  · refine le_trans ?_ f1; norm_num
  · refine le_trans f2 ?_; norm_num

/-- **The Kinoshita–Sirlin factor at the CODATA 2022 `α`:**
    `1 + (α/2π)(25/4 − π²) ∈ [0.995796154, 0.995796161]` (value `0.9957961562`, a
    `0.420 %` reduction of the rate). -/
theorem one_add_kinoshitaSirlinDelta_bounds :
    1 + kinoshitaSirlinDelta alphaCodata2022 ∈
      Set.Icc (995796154 / 10 ^ 9 : ℝ) (995796161 / 10 ^ 9) := by
  obtain ⟨hlo, hhi⟩ := pi_bracket
  have hpos : 0 < Real.pi := Real.pi_pos
  rw [kinoshitaSirlinDelta_eq, alphaCodata2022_eq]
  have i1 : 25 / (8 * (3141593 / 10 ^ 6 : ℝ)) ≤ 25 / (8 * Real.pi) :=
    div_le_div_of_nonneg_left (by norm_num) (by positivity) (by linarith)
  have i2 : 25 / (8 * Real.pi) ≤ 25 / (8 * (3141592 / 10 ^ 6 : ℝ)) :=
    div_le_div_of_nonneg_left (by norm_num) (by norm_num) (by linarith)
  constructor
  · norm_num at i1 ⊢; nlinarith
  · norm_num at i2 ⊢; nlinarith

/-! ## The ratio -/

/-- Interval enclosure of the ratio from enclosures of its two factors and the
    six-digit π bracket. -/
theorem lifetimeRatioWith_mem {F δ Flo Fhi dlo dhi lo hi : ℝ}
    (hF : F ∈ Set.Icc Flo Fhi) (hd : 1 + δ ∈ Set.Icc dlo dhi)
    (hFlo : 0 ≤ Flo) (hdlo : 0 ≤ dlo) (hlo0 : 0 ≤ lo) (hhi0 : 0 ≤ hi)
    (hlo : lo * (3141593 / 10 ^ 6) ^ 2 ≤ ratioPrefactor * (Flo * dlo))
    (hhi : ratioPrefactor * (Fhi * dhi) ≤ hi * (3141592 / 10 ^ 6) ^ 2) :
    lifetimeRatioWith F δ ∈ Set.Icc lo hi := by
  rw [lifetimeRatioWith_eq]
  obtain ⟨p1, p2⟩ := pi_bracket
  have hK : 0 < ratioPrefactor := by rw [ratioPrefactor_eq]; positivity
  have hπ2pos : 0 < Real.pi ^ 2 := by positivity
  have q1 : (3141592 / 10 ^ 6 : ℝ) ^ 2 ≤ Real.pi ^ 2 := by nlinarith
  have q2 : Real.pi ^ 2 ≤ (3141593 / 10 ^ 6 : ℝ) ^ 2 := by nlinarith
  have m1 : Flo * dlo ≤ F * (1 + δ) :=
    mul_le_mul hF.1 hd.1 hdlo (le_trans hFlo hF.1)
  have m2 : F * (1 + δ) ≤ Fhi * dhi :=
    mul_le_mul hF.2 hd.2 (le_trans hdlo hd.1) (le_trans hFlo (le_trans hF.1 hF.2))
  have k1 := mul_le_mul_of_nonneg_left m1 hK.le
  have k2 := mul_le_mul_of_nonneg_left m2 hK.le
  have r1 := mul_le_mul_of_nonneg_left q2 hlo0
  have r2 := mul_le_mul_of_nonneg_left q1 hhi0
  constructor
  · rw [le_div_iff₀ hπ2pos]
    nlinarith
  · rw [div_le_iff₀ hπ2pos]
    nlinarith

/-- **The corrected muon-lifetime ratio is `0.9999944` to six digits:**
    `G_F² m_μ⁵ τ_μ F(x) (1 + δ(α)) / (192 π³ ħ) ∈ [0.999994, 0.999995]` at the encoded
    PDG/CODATA literals. The residual `≈ −5.6×10⁻⁶` is what the one-loop formula leaves
    for the omitted higher-order terms; it is not attributed here. -/
theorem lifetimeRatio_tight :
    lifetimeRatio ∈ Set.Icc (999994 / 10 ^ 6 : ℝ) (999995 / 10 ^ 6) :=
  lifetimeRatioWith_mem phaseSpaceF_at_electron_bounds one_add_kinoshitaSirlinDelta_bounds
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by rw [ratioPrefactor_eq]; norm_num) (by rw [ratioPrefactor_eq]; norm_num)

/-- **Main result: the two corrections close the tree-level gap.** With the electron
    phase-space factor and the Kinoshita–Sirlin one-loop factor, the ratio
    `G_F² m_μ⁵ τ_μ F(x)(1 + δ(α)) / (192 π³ ħ)` lies within `5×10⁻⁵` of `1`.
    Consistency check of the encoded literals: PDG extracts `G_F` from `τ_μ` with this
    formula and its higher-order terms, so this is not an independent prediction. -/
theorem lifetimeRatio_mem_window :
    lifetimeRatio ∈ Set.Icc (1 - 5 / 10 ^ 5 : ℝ) (1 + 5 / 10 ^ 5) := by
  obtain ⟨h1, h2⟩ := lifetimeRatio_tight
  constructor <;> linarith

/-! ## Controls: each factor is needed -/

/-- Without the loop factor the ratio is `1.00422`: in `[1.0042, 1.0043]`. -/
theorem lifetimeRatioNoLoop_mem :
    lifetimeRatioNoLoop ∈ Set.Icc (10042 / 10 ^ 4 : ℝ) (10043 / 10 ^ 4) :=
  lifetimeRatioWith_mem phaseSpaceF_at_electron_bounds (by norm_num : (1 + 0 : ℝ) ∈ Set.Icc 1 1)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by rw [ratioPrefactor_eq]; norm_num) (by rw [ratioPrefactor_eq]; norm_num)

/-- **Control: without the loop factor the ratio exceeds `1.004`.** Phase space alone
    removes only `0.019 %` of the `0.44 %` gap. -/
theorem lifetimeRatioNoLoop_gt : (1004 / 1000 : ℝ) < lifetimeRatioNoLoop := by
  have h := lifetimeRatioNoLoop_mem.1
  linarith

/-- Without the phase-space factor the ratio is `1.00018`: in `[1.00018, 1.00019]`. -/
theorem lifetimeRatioNoPhaseSpace_mem :
    lifetimeRatioNoPhaseSpace ∈ Set.Icc (100018 / 10 ^ 5 : ℝ) (100019 / 10 ^ 5) :=
  lifetimeRatioWith_mem (by norm_num : (1 : ℝ) ∈ Set.Icc 1 1) one_add_kinoshitaSirlinDelta_bounds
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by rw [ratioPrefactor_eq]; norm_num) (by rw [ratioPrefactor_eq]; norm_num)

/-- With neither factor the ratio is `1.0044`: in `[1.0044, 1.0045]`, the squared-form
    `0.44 %` gap of `fermi_constant_radiative_gap_in_band`. -/
theorem lifetimeRatioTree_mem :
    lifetimeRatioTree ∈ Set.Icc (10044 / 10 ^ 4 : ℝ) (10045 / 10 ^ 4) :=
  lifetimeRatioWith_mem (by norm_num : (1 : ℝ) ∈ Set.Icc 1 1)
    (by norm_num : (1 + 0 : ℝ) ∈ Set.Icc 1 1)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by rw [ratioPrefactor_eq]; norm_num) (by rw [ratioPrefactor_eq]; norm_num)

/-- **Control: dropping the loop factor leaves the window.** -/
theorem lifetimeRatioNoLoop_not_mem_window :
    lifetimeRatioNoLoop ∉ Set.Icc (1 - 5 / 10 ^ 5 : ℝ) (1 + 5 / 10 ^ 5) := by
  intro h
  have := lifetimeRatioNoLoop_mem.1
  linarith [h.2]

/-- **Control: dropping the phase-space factor leaves the window.** The electron mass
    correction (`1.9×10⁻⁴`) is larger than the window (`5×10⁻⁵`). -/
theorem lifetimeRatioNoPhaseSpace_not_mem_window :
    lifetimeRatioNoPhaseSpace ∉ Set.Icc (1 - 5 / 10 ^ 5 : ℝ) (1 + 5 / 10 ^ 5) := by
  intro h
  have := lifetimeRatioNoPhaseSpace_mem.1
  linarith [h.2]

/-- **Control: the tree-level ratio leaves the window.** -/
theorem lifetimeRatioTree_not_mem_window :
    lifetimeRatioTree ∉ Set.Icc (1 - 5 / 10 ^ 5 : ℝ) (1 + 5 / 10 ^ 5) := by
  intro h
  have := lifetimeRatioTree_mem.1
  linarith [h.2]

/-- With the sign of the one-loop coefficient flipped, `(α/2π)(π² − 25/4)`, the ratio is
    `1.00844`: in `[1.0084, 1.0085]`. -/
theorem lifetimeRatioSignFlipped_mem :
    lifetimeRatioWith (phaseSpaceF electronMuonMassRatioSq) (-kinoshitaSirlinDelta alphaCodata2022) ∈
      Set.Icc (10084 / 10 ^ 4 : ℝ) (10085 / 10 ^ 4) := by
  obtain ⟨d1, d2⟩ := one_add_kinoshitaSirlinDelta_bounds
  have hd : 1 + -kinoshitaSirlinDelta alphaCodata2022 ∈
      Set.Icc (1004203839 / 10 ^ 9 : ℝ) (1004203846 / 10 ^ 9) := by
    constructor <;> linarith
  exact lifetimeRatioWith_mem phaseSpaceF_at_electron_bounds hd
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by rw [ratioPrefactor_eq]; norm_num) (by rw [ratioPrefactor_eq]; norm_num)

/-- **Control: the window fixes the sign of the one-loop coefficient.** With
    `π² − 25/4` in place of `25/4 − π²` the ratio leaves the window. -/
theorem lifetimeRatioSignFlipped_not_mem_window :
    lifetimeRatioWith (phaseSpaceF electronMuonMassRatioSq) (-kinoshitaSirlinDelta alphaCodata2022) ∉
      Set.Icc (1 - 5 / 10 ^ 5 : ℝ) (1 + 5 / 10 ^ 5) := by
  intro h
  have := lifetimeRatioSignFlipped_mem.1
  linarith [h.2]

/-! ## The corrected extraction of `G_F²` -/

/-- **Corrected extraction of `G_F²` from the muon lifetime** (MeV⁻⁴):
    `G_F²_tree / (F(x) (1 + δ(α)))`, dividing the in-tree tree-level value
    `ParticleZooTest.gFermiSq_tree_MeVm4` by the two correction factors. -/
noncomputable def gFermiSqCorrected_MeVm4 : ℝ :=
  gFermiSq_tree_MeVm4 /
    (phaseSpaceF electronMuonMassRatioSq * (1 + kinoshitaSirlinDelta alphaCodata2022))

/-- The corrected extraction is `G_F²_PDG / lifetimeRatio`. -/
theorem gFermiSqCorrected_eq :
    gFermiSqCorrected_MeVm4 = gFermiSqPDG_MeVm4 / lifetimeRatio := by
  have hF : 0 < phaseSpaceF electronMuonMassRatioSq :=
    lt_of_lt_of_le (by norm_num) phaseSpaceF_at_electron_bounds.1
  have hd : 0 < 1 + kinoshitaSirlinDelta alphaCodata2022 :=
    lt_of_lt_of_le (by norm_num) one_add_kinoshitaSirlinDelta_bounds.1
  have hG : gFermiSqPDG_MeVm4 ≠ 0 := by
    unfold gFermiSqPDG_MeVm4 fermiConstant_GeVm2; norm_num
  have ht : gFermiSq_tree_MeVm4 ≠ 0 := by
    have := gFermiSq_tree_in_band.1
    have : (0 : ℝ) < gFermiSq_tree_MeVm4 := lt_of_lt_of_le (by norm_num) this
    exact this.ne'
  unfold gFermiSqCorrected_MeVm4 lifetimeRatio
  rw [lifetimeRatioWith_eq_tree]
  field_simp

/-- **The corrected residual:** `G_F²_PDG − G_F²_corrected ∈ [−9×10⁻²⁸, −6×10⁻²⁸]`
    MeV⁻⁴, against the tree-level gap `[5.9×10⁻²⁵, 6.1×10⁻²⁵]` of
    `fermi_constant_radiative_gap_in_band`. -/
theorem gFermiSq_corrected_residual_mem :
    gFermiSqPDG_MeVm4 - gFermiSqCorrected_MeVm4 ∈ Set.Icc (-9 / 10 ^ 28 : ℝ) (-6 / 10 ^ 28) := by
  obtain ⟨r1, r2⟩ := lifetimeRatio_tight
  have hG : gFermiSqPDG_MeVm4 = (11663785 / 10 ^ 18 : ℝ) ^ 2 := by
    unfold gFermiSqPDG_MeVm4 fermiConstant_GeVm2; norm_num
  have hG0 : (0 : ℝ) ≤ gFermiSqPDG_MeVm4 := by rw [hG]; positivity
  have hR : (0 : ℝ) < lifetimeRatio := lt_of_lt_of_le (by norm_num) r1
  have d1 : gFermiSqPDG_MeVm4 / lifetimeRatio ≤ gFermiSqPDG_MeVm4 / (999994 / 10 ^ 6) :=
    div_le_div_of_nonneg_left hG0 (by norm_num) r1
  have d2 : gFermiSqPDG_MeVm4 / (999995 / 10 ^ 6) ≤ gFermiSqPDG_MeVm4 / lifetimeRatio :=
    div_le_div_of_nonneg_left hG0 hR r2
  rw [gFermiSqCorrected_eq]
  rw [hG] at d1 d2 ⊢
  constructor
  · norm_num at d1 ⊢; linarith
  · norm_num at d2 ⊢; linarith

/-- **The corrections remove more than `599/600` of the tree-level gap:**
    `600 · |G_F²_PDG − G_F²_corrected| < G_F²_PDG − G_F²_tree`. -/
theorem gFermiSq_corrected_residual_lt_tree_gap :
    600 * |gFermiSqPDG_MeVm4 - gFermiSqCorrected_MeVm4| <
      gFermiSqPDG_MeVm4 - gFermiSq_tree_MeVm4 := by
  obtain ⟨a1, a2⟩ := gFermiSq_corrected_residual_mem
  have g : (59 / 10 ^ 26 : ℝ) ≤ gFermiSqPDG_MeVm4 - gFermiSq_tree_MeVm4 :=
    fermi_constant_radiative_gap_in_band.1
  have habs : |gFermiSqPDG_MeVm4 - gFermiSqCorrected_MeVm4| ≤ 9 / 10 ^ 28 := by
    rw [abs_le]; constructor <;> linarith
  linarith

/-! ## Checks -/

#check @phaseSpaceF
#check @kinoshitaSirlinDelta
#check lifetimeRatio_tight
#check lifetimeRatio_mem_window
#check lifetimeRatioNoLoop_gt
#check gFermiSq_corrected_residual_lt_tree_gap

/-- The tree-level control reproduces the in-tree squared-form gap as a ratio. -/
example : lifetimeRatioTree = gFermiSqPDG_MeVm4 / gFermiSq_tree_MeVm4 := lifetimeRatioTree_eq

/-- At `α = 0` the loop factor vanishes, so the corrected ratio reduces to the
    phase-space-only control. -/
example : lifetimeRatioWith (phaseSpaceF electronMuonMassRatioSq) (kinoshitaSirlinDelta 0) =
    lifetimeRatioNoLoop := by
  unfold lifetimeRatioNoLoop kinoshitaSirlinDelta
  simp

/-- The one-loop correction at the CODATA `α` is negative. -/
example : kinoshitaSirlinDelta alphaCodata2022 < 0 :=
  kinoshitaSirlinDelta_neg (by rw [alphaCodata2022_eq]; norm_num)

/-- Concrete counterexample to the tree-level reading: the uncorrected ratio is not
    within `10⁻³` of `1`. -/
example : ¬ (|lifetimeRatioTree - 1| ≤ 1 / 10 ^ 3) := by
  intro h
  have := lifetimeRatioTree_mem.1
  rw [abs_le] at h
  linarith [h.2]

assert_pure_kernel phaseSpaceF_one
assert_pure_kernel phaseSpaceF_zero
assert_pure_kernel kinoshitaSirlinDelta_eq
assert_pure_kernel kinoshitaSirlinDelta_neg
assert_pure_kernel lifetimeRatioWith_eq
assert_pure_kernel ratioPrefactor_eq
assert_pure_kernel lifetimeRatioWith_eq_tree
assert_pure_kernel lifetimeRatioTree_eq
assert_pure_kernel electronMuonMassRatioSq_eq
assert_pure_kernel alphaCodata2022_eq
assert_pure_kernel pi_bracket
assert_pure_kernel log_electronMuonMassRatioSq_bounds
assert_pure_kernel phaseSpaceF_bounds_of_neg_log
assert_pure_kernel phaseSpaceF_at_electron_bounds
assert_pure_kernel one_add_kinoshitaSirlinDelta_bounds
assert_pure_kernel lifetimeRatioWith_mem
assert_pure_kernel lifetimeRatio_tight
assert_pure_kernel lifetimeRatio_mem_window
assert_pure_kernel lifetimeRatioNoLoop_mem
assert_pure_kernel lifetimeRatioNoLoop_gt
assert_pure_kernel lifetimeRatioNoPhaseSpace_mem
assert_pure_kernel lifetimeRatioTree_mem
assert_pure_kernel lifetimeRatioNoLoop_not_mem_window
assert_pure_kernel lifetimeRatioNoPhaseSpace_not_mem_window
assert_pure_kernel lifetimeRatioTree_not_mem_window
assert_pure_kernel lifetimeRatioSignFlipped_mem
assert_pure_kernel lifetimeRatioSignFlipped_not_mem_window
assert_pure_kernel gFermiSqCorrected_eq
assert_pure_kernel gFermiSq_corrected_residual_mem
assert_pure_kernel gFermiSq_corrected_residual_lt_tree_gap

end PhysProof.MuonDecayRadiativeCorrection

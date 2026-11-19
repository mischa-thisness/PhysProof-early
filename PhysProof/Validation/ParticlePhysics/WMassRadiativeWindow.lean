/- @dashboard
id: w_mass_radiative_window
label: W mass band as a window on the electroweak correction Δr
domain: particle_physics
phase: 4
difficulty: medium
blocks:
blockedBy: wboson_test, higgs_test, top_quark_test, fundamental_constants_test, asymptotic_freedom_test
desc: Writes Sirlin's on-shell relation as Δr(M_W) = 1 − πα/(√2 G_F M_W²(1 − M_W²/M_Z²)) with α(0), G_F and M_Z from the tree, proves it strictly decreasing on the physical branch M_Z/√2 < M_W < M_Z, and so turns the [80.2, 80.5] GeV "SM prediction" band of the W-mass node into the exact window Δr ∈ [Δr(80.5), Δr(80.2)] ⊂ [0.028130, 0.045913]. Tree level (Δr = 0) puts M_W in (80.93, 80.95) GeV, above the band; the tree relation with the on-shell running coupling α(M_Z) (Δr = Δα) puts it in (79.96, 79.97) GeV, below. Adding Veltman's one-loop top-quark term inserted linearly, Δr ≈ Δα − (c²/s²)·3G_F m_t²/(8√2π²), gives exactly one solution on the physical branch, in (80.50, 80.55) GeV: it misses the band by less than 50 MeV. That size depends on the convention: the resummed form 1 − Δr = (1 − Δα)(1 + (c²/s²)Δρ), which differs only by the second-order cross term, puts the solution in (80.50, 80.51) GeV, and with m_t one standard deviation low it puts it in (80.49, 80.50) GeV, inside the band. Dressing the top term with its first QCD correction, factor 1 − (2/3)(1 + π²/3)α_s/π for any α_s in [0.10, 0.12], moves the linear solution into (80.4, 80.5) GeV, inside the band.
relevance: The node's band was a quoted interval. Here it becomes a statement about the loop correction: no M_W in the band is reachable at tree level with either α(0) or α(M_Z), and the band pins Δr to a window of width 0.018. The one-loop truncation with linear insertion lands less than 50 MeV above the band (34 MeV at the central inputs, a numerical estimate), and what it leaves out is 0.0099 in Δr at the CMS mass. The resummed form of the same two pieces lands less than 10 MeV above (about 0.5 MeV, numerical) and inside at m_t − 1σ, and the first QCD correction to the top term also brings the truncation inside. The near miss is a property of the insertion convention and of where the series is cut, not a statement about the Standard Model.
diffRationale: Strict monotonicity is an algebraic identity plus sign analysis; every number is exact rational arithmetic with π from Mathlib's certified decimal bounds (20 digits for A², 6 digits for Δρ and the QCD coefficient) and √2 from squared rational brackets; the root statements use the intermediate value theorem, and uniqueness uses strict monotonicity.
ref: Sirlin, Phys. Rev. D 22, 971 (1980); Veltman, Nucl. Phys. B 123, 89 (1977); Steinhauser, Phys. Lett. B 429, 158 (1998); Keshavarzi, Nomura & Teubner, Phys. Rev. D 97, 114025 (2018); Djouadi & Verzegnassi, Phys. Lett. B 195, 265 (1987); Consoli, Hollik & Jegerlehner, Phys. Lett. B 227, 167 (1989)
-/

/- PLAIN
Think of the W mass as the reading on a dial whose setting is a single correction
number, Δr. The muon lifetime, the fine-structure constant and the Z mass fix the
dial; Δr says how much the quantum loops shift the reading. Turn Δr down to zero (no
loops) and the needle points at 80.94 GeV, well above the 80.2 to 80.5 GeV band the
project uses for the Standard Model prediction. Because the dial only ever turns one
way on the physical side, the band corresponds to exactly one stretch of settings,
Δr from 0.0281 to 0.0459. Putting in the two famous loop pieces, the running of the
electric charge up to the Z mass and the top quark's contribution, simply added, lands
the needle at about 80.53 GeV: almost in the band, not quite. How close depends on how
the two pieces are combined: multiplied instead of added, as the standard resummed form
does, they land just above the band's edge (within 10 MeV), and inside it if the top quark
is one standard deviation lighter. The first correction to the top-quark piece, from the strong force,
also moves the needle inside, to about 80.47 GeV.
confidence: 75
breaks: The dial image hides that Δr is computed in a specific (on-shell) scheme and that the two loop pieces used here are leading terms with cited inputs (the hadronic vacuum polarisation is measured, not computed); "not quite" is a statement about where the series is cut and how the two pieces are combined, not a failure of the Standard Model.
-/

import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.Order.IntermediateValue
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.ParticlePhysics.TopQuarkTest
import PhysProof.Util.AssertPureKernel

/-!
# The W-mass band as a window on Sirlin's Δr

`WBosonTest` checks the CMS 2024 W mass `80.3602 GeV` against the band
`[80.2, 80.5] GeV`, labelled "SM prediction" (`WBosonMassTest`). The Standard Model
prediction of `M_W` comes from the on-shell relation (Sirlin, Phys. Rev. D 22, 971
(1980))

  `M_W² (1 − M_W²/M_Z²) = π α / (√2 G_F) · 1/(1 − Δr)`,

where `α = α(0)` is the Thomson-limit fine-structure constant, `G_F` the muon-decay
Fermi constant and `Δr` the collected electroweak loop corrections. Solved for `Δr`:

  `Δr(M_W) = 1 − π α / (√2 G_F M_W² (1 − M_W²/M_Z²))`  (`deltaRAt`, `deltaR`).

Inputs, all already in the tree: `α⁻¹ = 137.035999177`
(`FundamentalConstantsTest.alpha_inverse_codata2022`, CODATA 2022),
`G_F = 1.1663785·10⁻⁵ GeV⁻²` (`HiggsTest.fermiConstant_GeVm2`),
`M_Z = 91.1880 GeV` (`WBosonTest.z_boson_mass_pdg`),
`m_t = 172.57 GeV` (`TopQuarkTest.top_mass_world`). Two inputs are new here and cited:
the leptonic running `Δα_lep(M_Z²) = 314.97686·10⁻⁴` (Steinhauser 1998, three loops)
and the five-flavour hadronic running `Δα_had^(5)(M_Z²) = (276.11 ± 1.11)·10⁻⁴`
(Keshavarzi, Nomura & Teubner 2018).

## What is proved (sorry-free, standard axioms only)

* `deltaRAt_strictAntiOn`: for any `α, G_F, M_Z > 0`, `Δr` is strictly decreasing in
  `M_W` on the physical branch `M_Z/√2 < M_W < M_Z` (`physicalBranch`, stated without
  square roots as `M_Z² < 2 M_W²`). `deltaR_not_antitone_below_branch` shows the lower
  limit does work, `Δr(50) < Δr(60)`, and `deltaR_not_strictAntiOn_without_floor` refutes
  the variant without it.
* `band_iff_deltaR_window`: for every `M_W` on the physical branch,
  `M_W ∈ [80.2, 80.5] ↔ Δr(M_W) ∈ [Δr(80.5), Δr(80.2)]`, with
  `Δr(80.5) ∈ [0.028130, 0.028131]` and `Δr(80.2) ∈ [0.045912, 0.045913]`
  (`deltaR_at_805`, `deltaR_at_802`). The work item quoted `0.0282` for the lower edge;
  `scout_edge_excludes_band_point` shows a window starting at `0.0282` would cut off
  the band point `80.5 GeV`.
* `tree_level_alpha0`: the tree-level relation (`Δr = 0`) has a solution in
  `(80.93, 80.95) GeV`, and every physical-branch solution lies there: above the band.
  `tree_level_alpha0_unique` adds that there is exactly one physical-branch solution.
* `tree_level_alphaMZ`: the tree-level relation with the on-shell running coupling
  `α(M_Z) = α/(1 − Δα)` (equivalently `Δr = Δα`, `deltaRAt_alphaMZ_eq_zero_iff`) has a
  solution in `(79.96, 79.97) GeV`, and every physical-branch solution lies there: below the
  band. `tree_level_alphaMZ_unique` adds that there is exactly one.
* `tree_level_band_iff_coupling_window`: for any effective inverse coupling `a > 0`,
  the tree-level solution with `α = 1/a` lies in the band iff
  `a ∈ [α⁻¹(1 − Δr(80.2)), α⁻¹(1 − Δr(80.5))] ⊂ [130.744, 133.182]`
  (`coupling_window_numeric`). Neither `137.036` nor any `α(M_Z)⁻¹ ≤ 130.744` is in that
  window (`couplings_outside_window`); that covers the on-shell `128.936` here and the
  MS-bar `≈ 127.95` behind the work item's `79.83 GeV`.
* `deltaRhoTop_mem`: Veltman's leading top-quark term
  `Δρ = 3 G_F m_t² / (8√2 π²) ∈ [0.009332, 0.009333]`, evaluated at the tree's inputs.
* `truncation_misses_band_robust`: for every `Δα ≤ 0.0597`, every `Δρ ≥ 0.0091` and
  every `M_W ∈ [80.2, 80.5]`,
  `Δα − (c²/s²)Δρ < Δr(M_W)` with on-shell `c²/s² = M_W²/(M_Z² − M_W²)`: the leading
  truncation, inserted linearly, is never self-consistent inside the band.
  `truncation_misses_band` is the instance at the cited inputs (`Δα = 0.059108686`);
  `truncation_box_is_load_bearing` shows that at `Δα = 0.061` the inequality fails at the
  band edge.
* `truncation_root`: at the cited inputs the truncated equation
  `Δr(M_W) = Δα − (c²/s²)Δρ` has a solution in `(80.50, 80.55) GeV`, and every
  physical-branch solution lies there (`truncation_roots_between` is the general locating
  lemma; `truncation_root_unique` adds that there is exactly one). With linear insertion
  the one-loop leading pieces miss the band by less than 50 MeV.
  `band_unreachable_without_remainder` collects the three negations: no band mass solves
  the tree relation with `α(0)`, with `α(M_Z)`, or the one-loop truncated equation.
* `qcd_dressed_truncation_enters_band` (counterpoint): with `Δρ` multiplied by the
  first QCD factor `1 − (2/3)(1 + π²/3) α_s/π`, for every `α_s ∈ [0.10, 0.12]`, the
  truncated equation has a solution in `(80.4, 80.5) GeV`, inside the band, and every
  physical-branch solution lies there (`qcd_dressed_truncation_unique`: exactly one;
  `qcd_dressed_truncation_at_alpha_s_mz` at `α_s = 0.1180`). The near miss of
  `truncation_root` is smaller than this one known correction.
* Convention dependence (counterpoint): `deltaRResummed_eq_leading` shows the resummed form
  `1 − Δr = (1 − Δα)(1 + (c²/s²)Δρ)` equals the linear form with `Δρ` scaled by `1 − Δα`.
  `resummed_truncation_root`: at the cited inputs its solution is in `(80.50, 80.51) GeV`
  (`resummed_truncation_root_unique`: exactly one), still above the band but by less than
  10 MeV. `resummed_enters_band_at_mt_minus_sigma`: with `m_t − σ = 172.28 GeV` the
  resummed solution is in `(80.49, 80.50) GeV`, inside the band, while the linear insertion
  at the same `m_t` still misses (`linear_misses_band_at_mt_minus_sigma`).
  `resummed_box_not_robust` refutes the resummed analogue of
  `truncation_misses_band_robust` over the same box.
* `remainder_at_cms`, `remainder_across_band`: what the one-loop truncation leaves out of
  `Δr` (the remainder `Δr_rem` together with the higher-order parts of `Δα` and `Δρ`) is
  in `[0.00988, 0.00990]` at the CMS mass and in `[0.0019, 0.0187]` across the band
  (`truncationGap_strictAntiOn` makes it monotone there).

## What is not proved

* The on-shell relation and the decomposition `Δr = Δα − (c²/s²)Δρ + Δr_rem` are cited
  (Sirlin 1980; Veltman 1977 for `Δρ`), not derived from a Lagrangian. Nothing here
  computes `Δr_rem`; the module only brackets how large it must be.
* `Δα_lep` and `Δα_had^(5)` are cited numbers (the hadronic one is a dispersion integral
  over measured `e⁺e⁻ → hadrons` data). The top-quark contribution to the running of
  `α` (about `−0.7·10⁻⁴`) is not included in `Δα`; it is part of what is called the
  remainder here. `alphaMZ_inverse_vs_KNT` shows the resulting `α(M_Z)⁻¹ = 128.936` is
  within KNT's own `±0.015` of their `128.946`; the `0.010` difference matches the top
  contribution (checked by arithmetic, not read from the paper).
* `Δρ_top` is the one-loop, `m_b → 0` term. The box `Δρ ≥ 0.0091` of
  `truncation_misses_band_robust` contains, by an estimate made outside the kernel, the
  `m_b` correction (about −1 %) and `m_t` three standard deviations low. It does not
  contain the first QCD correction (factor ≈ 0.89, `Δρ ≈ 0.0083`); with that correction
  the truncated solution is inside the band (`qcd_dressed_truncation_enters_band`). The
  QCD coefficient is cited (Djouadi & Verzegnassi 1987), not derived; higher orders are
  not considered.
* The "near miss" and its robustness belong to the linear insertion
  `1/(1 − Δα + (c²/s²)Δρ)` used by `deltaRLeading`. The resummed form
  `(1 − Δα)(1 + (c²/s²)Δρ)` (Consoli, Hollik & Jegerlehner 1989) differs only by the
  second-order cross term `Δα (c²/s²)Δρ ≈ 0.0019` in `Δr`, yet it moves the central solution
  to about `80.5005 GeV` (0.5 MeV above the band, a numerical estimate; the kernel proves
  `(80.50, 80.51)`), and it puts the solution inside the band already at `m_t − 1σ`
  (proved). So the 34 MeV size of the miss and the "robust" box (`m_t − 3σ`, `m_b`
  correction) are properties of the linear insertion, not of the two leading pieces as
  such. Which insertion is "the" one-loop truncation is a convention; the module proves the
  outcome under both and does not choose.
* "Leading pieces miss" is a statement about the one-loop truncation, not a test of the
  Standard Model: the full prediction (`80.357 GeV`, cited in `WBosonTest`) needs
  `Δr_rem`. The `EmpiricalDischarge` certificate in `WBosonTest` is untouched.
* Central values are used except where a theorem quantifies over a box. The errors of
  `α`, `G_F`, `M_Z` and `m_t` are not propagated outside those boxes.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.WMassRadiativeWindow

open PhysProof

/-! ## The on-shell relation, generically -/

/-- The physical branch of the on-shell relation, `M_Z/√2 < m < M_Z`, written without
    square roots. Below `M_Z/√2` the map `m ↦ m²(1 − m²/M_Z²)` increases, above `M_Z`
    it is negative. -/
def physicalBranch (MZ : ℝ) : Set ℝ := {m | 0 < m ∧ MZ ^ 2 < 2 * m ^ 2 ∧ m < MZ}

/-- **Sirlin's `Δr` as a function of the W mass** (on-shell scheme):
    `Δr = 1 − π α / (√2 G_F m² (1 − m²/M_Z²))`. -/
noncomputable def deltaRAt (α GF MZ m : ℝ) : ℝ :=
  1 - Real.pi * α / (Real.sqrt 2 * GF * m ^ 2 * (1 - m ^ 2 / MZ ^ 2))

/-- On the physical branch `m²(1 − m²/M_Z²)` is positive. -/
theorem onShellFactor_pos {MZ m : ℝ} (hM : 0 < MZ) (hm : m ∈ physicalBranch MZ) :
    0 < m ^ 2 * (1 - m ^ 2 / MZ ^ 2) := by
  obtain ⟨h0, -, h2⟩ := hm
  have hM2 : 0 < MZ ^ 2 := by positivity
  have hlt : m ^ 2 < MZ ^ 2 := by nlinarith
  have : 0 < 1 - m ^ 2 / MZ ^ 2 := by rw [sub_pos, div_lt_one hM2]; exact hlt
  positivity

/-- **`Δr` is strictly decreasing in `M_W` on the physical branch**, for any positive
    `α`, `G_F`, `M_Z`. The key identity is
    `a²(1 − a²/M²) − b²(1 − b²/M²) = (b² − a²)(a² + b² − M²)/M²`, positive for
    `a < b` once `a² + b² > M²`. -/
theorem deltaRAt_strictAntiOn {α GF MZ : ℝ} (hα : 0 < α) (hG : 0 < GF) (hM : 0 < MZ) :
    StrictAntiOn (deltaRAt α GF MZ) (physicalBranch MZ) := by
  intro a ha b hb hab
  have hfa := onShellFactor_pos hM ha
  have hfb := onShellFactor_pos hM hb
  obtain ⟨ha0, ha1, ha2⟩ := ha
  obtain ⟨hb0, hb1, hb2⟩ := hb
  have hM2 : 0 < MZ ^ 2 := by positivity
  have hMne : MZ ≠ 0 := hM.ne'
  have key : a ^ 2 * (1 - a ^ 2 / MZ ^ 2) - b ^ 2 * (1 - b ^ 2 / MZ ^ 2) =
      (b ^ 2 - a ^ 2) * (a ^ 2 + b ^ 2 - MZ ^ 2) / MZ ^ 2 := by
    field_simp
    ring
  have hpos : 0 < (b ^ 2 - a ^ 2) * (a ^ 2 + b ^ 2 - MZ ^ 2) / MZ ^ 2 := by
    apply div_pos _ hM2
    apply mul_pos
    · nlinarith
    · nlinarith
  have hlt : b ^ 2 * (1 - b ^ 2 / MZ ^ 2) < a ^ 2 * (1 - a ^ 2 / MZ ^ 2) := by linarith
  have hc : 0 < Real.sqrt 2 * GF := by positivity
  have hDa : Real.sqrt 2 * GF * a ^ 2 * (1 - a ^ 2 / MZ ^ 2) =
      (Real.sqrt 2 * GF) * (a ^ 2 * (1 - a ^ 2 / MZ ^ 2)) := by ring
  have hDb : Real.sqrt 2 * GF * b ^ 2 * (1 - b ^ 2 / MZ ^ 2) =
      (Real.sqrt 2 * GF) * (b ^ 2 * (1 - b ^ 2 / MZ ^ 2)) := by ring
  have hnum : 0 < Real.pi * α := by positivity
  have hdiv : Real.pi * α / ((Real.sqrt 2 * GF) * (a ^ 2 * (1 - a ^ 2 / MZ ^ 2))) <
      Real.pi * α / ((Real.sqrt 2 * GF) * (b ^ 2 * (1 - b ^ 2 / MZ ^ 2))) :=
    div_lt_div_of_pos_left hnum (mul_pos hc hfb) (mul_lt_mul_of_pos_left hlt hc)
  unfold deltaRAt
  rw [hDa, hDb]
  linarith

/-! ## The inputs -/

/-- `M_Z` as a real number (`WBosonTest.z_boson_mass_pdg`, PDG 2024). -/
noncomputable def zMass : ℝ := (z_boson_mass_pdg.value : ℝ)

theorem zMass_eq : zMass = 911880 / 10000 := by
  norm_num [zMass, z_boson_mass_pdg]

/-- `α(0) = 1/137.035999177` (`FundamentalConstantsTest.alpha_inverse_codata2022`). -/
noncomputable def alphaZero : ℝ := 1 / (alpha_inverse_codata2022.value : ℝ)

theorem alphaInv_eq : (alpha_inverse_codata2022.value : ℝ) = 137035999177 / 1000000000 := by
  norm_num [alpha_inverse_codata2022]

/-- **`Δr` at the tree's inputs**, `α(0)`, `G_F` (`HiggsTest.fermiConstant_GeVm2`) and
    `M_Z`. -/
noncomputable def deltaR (m : ℝ) : ℝ :=
  deltaRAt alphaZero fermiConstant_GeVm2 zMass m

/-- The combination `A² = π / (√2 G_F α⁻¹) = π α/(√2 G_F)`, in GeV²
    (`A ≈ 37.28 GeV`). -/
noncomputable def sirlinScale : ℝ :=
  Real.pi / (Real.sqrt 2 * fermiConstant_GeVm2 * (alpha_inverse_codata2022.value : ℝ))

theorem deltaR_eq (m : ℝ) :
    deltaR m = 1 - sirlinScale / (m ^ 2 * (1 - m ^ 2 / zMass ^ 2)) := by
  unfold deltaR deltaRAt alphaZero sirlinScale
  generalize 1 - m ^ 2 / zMass ^ 2 = s
  ring

/-- `√2` to twelve decimals, by squaring. -/
theorem sqrt_two_bracket :
    (1414213562373 / 1000000000000 : ℝ) < Real.sqrt 2 ∧
      Real.sqrt 2 < 1414213562374 / 1000000000000 := by
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; norm_num
  · rw [Real.sqrt_lt' (by norm_num)]; norm_num

/-- **`A² = πα/(√2 G_F) ∈ (1389.82685, 1389.82686) GeV²`** (central `1389.8268530`). -/
theorem sirlinScale_bracket :
    (138982685 / 100000 : ℝ) < sirlinScale ∧ sirlinScale < 138982686 / 100000 := by
  obtain ⟨s1, s2⟩ := sqrt_two_bracket
  have p1 := Real.pi_gt_d20
  have p2 := Real.pi_lt_d20
  have hG : fermiConstant_GeVm2 = 11663785 / 1000000000000 := by
    unfold fermiConstant_GeVm2; rfl
  have hc : (0 : ℝ) < Real.sqrt 2 * (11663785 / 1000000000000) * (137035999177 / 1000000000) := by
    positivity
  unfold sirlinScale
  rw [hG, alphaInv_eq]
  constructor
  · rw [lt_div_iff₀ hc]; norm_num at p1 ⊢; linarith
  · rw [div_lt_iff₀ hc]; norm_num at p2 ⊢; linarith

theorem sirlinScale_pos : 0 < sirlinScale := by
  linarith [sirlinScale_bracket.1]

/-- **Enclosure helper.** At a W mass `m` with `Q = m²(1 − m²/M_Z²) > 0`, `Δr(m) = 1 − A²/Q`
    lies in `[lo, hi]` as soon as the two rational inequalities against the bracket of
    `A²` hold. -/
theorem deltaR_mem_of {m lo hi : ℝ}
    (hQ : 0 < m ^ 2 * (1 - m ^ 2 / (911880 / 10000) ^ 2))
    (hlo : (138982686 / 100000 : ℝ) ≤ (1 - lo) * (m ^ 2 * (1 - m ^ 2 / (911880 / 10000) ^ 2)))
    (hhi : (1 - hi) * (m ^ 2 * (1 - m ^ 2 / (911880 / 10000) ^ 2)) ≤ 138982685 / 100000) :
    deltaR m ∈ Set.Icc lo hi := by
  obtain ⟨hS1, hS2⟩ := sirlinScale_bracket
  rw [deltaR_eq, zMass_eq, Set.mem_Icc]
  constructor
  · rw [le_sub_comm, div_le_iff₀ hQ]; linarith
  · rw [sub_le_comm, le_div_iff₀ hQ]; linarith

/-! ## Monotonicity at the inputs, and the window -/

theorem zMass_pos : 0 < zMass := by rw [zMass_eq]; norm_num

/-- **`Δr` at the tree's inputs is strictly decreasing on the physical branch.** -/
theorem deltaR_strictAntiOn : StrictAntiOn deltaR (physicalBranch zMass) :=
  deltaRAt_strictAntiOn (by unfold alphaZero; rw [alphaInv_eq]; norm_num) fermiConstant_pos
    zMass_pos

/-- Every `m ∈ [65, 91] GeV` is on the physical branch (`M_Z/√2 ≈ 64.48 GeV`). -/
theorem mem_physicalBranch {m : ℝ} (h1 : 65 ≤ m) (h2 : m ≤ 91) : m ∈ physicalBranch zMass := by
  rw [zMass_eq]
  refine ⟨by linarith, by nlinarith, by linarith⟩

/-- **Negative control: the lower limit of the branch does work.** Below `M_Z/√2`,
    `Δr` increases: `Δr(50) ≈ 0.2051 < Δr(60) ≈ 0.3192`. -/
theorem deltaR_not_antitone_below_branch : deltaR 50 < deltaR 60 := by
  have h50 := deltaR_mem_of (m := 50) (lo := 205 / 1000) (hi := 206 / 1000)
    (by norm_num) (by norm_num) (by norm_num)
  have h60 := deltaR_mem_of (m := 60) (lo := 319 / 1000) (hi := 320 / 1000)
    (by norm_num) (by norm_num) (by norm_num)
  linarith [h50.2, h60.1]

/-- **Negative control, stated as a theorem: the naive variant is false.** Without the
    floor `M_Z² < 2 M_W²`, `Δr` is not strictly decreasing on `0 < M_W < M_Z`. -/
theorem deltaR_not_strictAntiOn_without_floor :
    ¬ StrictAntiOn deltaR {m : ℝ | 0 < m ∧ m < zMass} := by
  intro h
  have h50 : (50 : ℝ) ∈ {m : ℝ | 0 < m ∧ m < zMass} := ⟨by norm_num, by rw [zMass_eq]; norm_num⟩
  have h60 : (60 : ℝ) ∈ {m : ℝ | 0 < m ∧ m < zMass} := ⟨by norm_num, by rw [zMass_eq]; norm_num⟩
  have := h h50 h60 (by norm_num)
  linarith [deltaR_not_antitone_below_branch]

/-- `Δr(80.2 GeV) ∈ [0.045912, 0.045913]` (central `0.0459123`). -/
theorem deltaR_at_802 : deltaR (802 / 10) ∈ Set.Icc (45912 / 1000000 : ℝ) (45913 / 1000000) :=
  deltaR_mem_of (by norm_num) (by norm_num) (by norm_num)

/-- `Δr(80.5 GeV) ∈ [0.028130, 0.028131]` (central `0.0281305`). -/
theorem deltaR_at_805 : deltaR (805 / 10) ∈ Set.Icc (28130 / 1000000 : ℝ) (28131 / 1000000) :=
  deltaR_mem_of (by norm_num) (by norm_num) (by norm_num)

/-- `Δr` at the CMS 2024 mass `80.3602 GeV`: `[0.036553, 0.036554]` (central `0.0365534`).
    This is the value of `Δr` the measurement requires. -/
theorem deltaR_at_cms :
    deltaR (w_boson_mass_cms.value : ℝ) ∈ Set.Icc (36553 / 1000000 : ℝ) (36554 / 1000000) := by
  have h : (w_boson_mass_cms.value : ℝ) = 803602 / 10000 := by norm_num [w_boson_mass_cms]
  rw [h]
  exact deltaR_mem_of (by norm_num) (by norm_num) (by norm_num)

/-- **The band is a `Δr` window.** For every W mass on the physical branch,
    `M_W ∈ [80.2, 80.5]` exactly when `Δr(M_W) ∈ [Δr(80.5), Δr(80.2)]`. -/
theorem band_iff_deltaR_window {m : ℝ} (hm : m ∈ physicalBranch zMass) :
    m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10) ↔
      deltaR m ∈ Set.Icc (deltaR (805 / 10)) (deltaR (802 / 10)) := by
  have h1 := mem_physicalBranch (m := 802 / 10) (by norm_num) (by norm_num)
  have h2 := mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)
  simp only [Set.mem_Icc]
  rw [StrictAntiOn.le_iff_ge deltaR_strictAntiOn h2 hm,
    StrictAntiOn.le_iff_ge deltaR_strictAntiOn hm h1]
  exact and_comm

/-- **The window in numbers.** On the physical branch: a band mass has
    `Δr ∈ [0.028130, 0.045913]`, and `Δr ∈ [0.028131, 0.045912]` forces a band mass. -/
theorem band_deltaR_window_numeric {m : ℝ} (hm : m ∈ physicalBranch zMass) :
    (m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10) →
      deltaR m ∈ Set.Icc (28130 / 1000000 : ℝ) (45913 / 1000000)) ∧
    (deltaR m ∈ Set.Icc (28131 / 1000000 : ℝ) (45912 / 1000000) →
      m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10)) := by
  obtain ⟨a1, a2⟩ := deltaR_at_802
  obtain ⟨b1, b2⟩ := deltaR_at_805
  constructor
  · intro h
    obtain ⟨w1, w2⟩ := (band_iff_deltaR_window hm).1 h
    exact ⟨by linarith, by linarith⟩
  · rintro ⟨w1, w2⟩
    exact (band_iff_deltaR_window hm).2 ⟨by linarith, by linarith⟩

/-- **Negative control: the scouts' lower edge `0.0282` is too high.** `M_W = 80.5 GeV` is
    in the band but has `Δr < 0.0282`, so a window starting at `0.0282` would cut it off. -/
theorem scout_edge_excludes_band_point :
    (805 / 10 : ℝ) ∈ Set.Icc (802 / 10 : ℝ) (805 / 10) ∧ deltaR (805 / 10) < 282 / 10000 :=
  ⟨⟨by norm_num, le_rfl⟩, by linarith [deltaR_at_805.2]⟩

/-! ## Tree level -/

theorem deltaR_continuousOn : ContinuousOn deltaR (physicalBranch zMass) := by
  have hfun : deltaR = fun m => 1 - sirlinScale / (m ^ 2 * (1 - m ^ 2 / zMass ^ 2)) := by
    funext m; exact deltaR_eq m
  rw [hfun]
  refine continuousOn_const.sub (continuousOn_const.div (by fun_prop) ?_)
  intro m hm
  exact (onShellFactor_pos zMass_pos hm).ne'

/-- **Tree level with `α(0)` lands above the band.** The tree-level relation `Δr = 0`
    (`π α/(√2 G_F) = M_W²(1 − M_W²/M_Z²)`) has a solution in `(80.93, 80.95) GeV`
    (central `80.939`), and every solution on the physical branch lies there. -/
theorem tree_level_alpha0 :
    (∃ m ∈ Set.Ioo (8093 / 100 : ℝ) (8095 / 100), deltaR m = 0) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = 0 → m ∈ Set.Ioo (8093 / 100 : ℝ) (8095 / 100)) := by
  have d1 := deltaR_mem_of (m := 8093 / 100) (lo := 6 / 10000) (hi := 7 / 10000)
    (by norm_num) (by norm_num) (by norm_num)
  have d2 := deltaR_mem_of (m := 8095 / 100) (lo := -72 / 100000) (hi := -71 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have m1 := mem_physicalBranch (m := 8093 / 100) (by norm_num) (by norm_num)
  have m2 := mem_physicalBranch (m := 8095 / 100) (by norm_num) (by norm_num)
  constructor
  · have hsub : Set.Icc (8093 / 100 : ℝ) (8095 / 100) ⊆ physicalBranch zMass :=
      fun m hm => mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2])
    have hivt := intermediate_value_Ioo' (by norm_num) (deltaR_continuousOn.mono hsub)
    obtain ⟨m, hm, hm0⟩ := hivt (show (0 : ℝ) ∈ Set.Ioo (deltaR (8095 / 100)) (deltaR (8093 / 100))
      from ⟨by linarith [d2.2], by linarith [d1.1]⟩)
    exact ⟨m, hm, hm0⟩
  · intro m hm h0
    constructor
    · by_contra h
      have := StrictAntiOn.antitoneOn deltaR_strictAntiOn hm m1 (not_lt.mp h)
      linarith [d1.1]
    · by_contra h
      have := StrictAntiOn.antitoneOn deltaR_strictAntiOn m2 hm (not_lt.mp h)
      linarith [d2.2]

/-! ## The running coupling: cited `Δα` -/

/-- **Leptonic running of `α` to `M_Z`**, `Δα_lep(M_Z²) = 314.97686 · 10⁻⁴` (sum over
    `e, μ, τ` to three loops): M. Steinhauser, "Leptonic contribution to the effective
    electromagnetic coupling constant up to three loops", Phys. Lett. B 429 (1998) 158,
    doi:10.1016/S0370-2693(98)00503-6, arXiv:hep-ph/9803313. Cited, not computed here. -/
def deltaAlphaLepton : ℚ := 31497686 / 1000000000

/-- **Five-flavour hadronic running of `α` to `M_Z`**,
    `Δα_had^(5)(M_Z²) = (276.11 ± 1.11) · 10⁻⁴` (dispersion integral over measured
    `e⁺e⁻ → hadrons` cross sections). Value asserted from the cited paper. -/
def deltaAlphaHad5 : Measurement where
  experimentName := "Five-flavour hadronic contribution to the running of alpha, Delta alpha_had^(5)(M_Z^2) (KNT18)"
  source := "A. Keshavarzi, D. Nomura, T. Teubner, Phys. Rev. D 97, 114025 (2018), arXiv:1802.02995"
  doi := "10.1103/PhysRevD.97.114025"
  year := 2018
  value := 27611 / 1000000 -- 0.027611
  uncertainty := 111 / 1000000 -- ± 0.000111
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- `Δα = Δα_lep + Δα_had^(5)`, the running of `α` from `0` to `M_Z` without the top
    quark's `≈ −0.7·10⁻⁴`. -/
noncomputable def deltaAlpha : ℝ := (deltaAlphaLepton : ℝ) + (deltaAlphaHad5.value : ℝ)

theorem deltaAlpha_eq : deltaAlpha = 59108686 / 1000000000 := by
  norm_num [deltaAlpha, deltaAlphaLepton, deltaAlphaHad5]

/-- The on-shell inverse coupling at `M_Z`, `α(M_Z)⁻¹ = α⁻¹ (1 − Δα)`. -/
noncomputable def alphaInvMZ : ℝ := (alpha_inverse_codata2022.value : ℝ) * (1 - deltaAlpha)

/-- **Cross-check against KNT's own `α⁻¹(M_Z²) = 128.946 ± 0.015`.** Ours is
    `128.936` (`[128.935, 128.937]`), `0.010` lower, inside their quoted error. The size
    of the difference matches the top-quark running `≈ −0.7·10⁻⁴` that `deltaAlpha` leaves
    out; that attribution is arithmetic, not proved here. -/
theorem alphaMZ_inverse_vs_KNT :
    alphaInvMZ ∈ Set.Icc (128935 / 1000 : ℝ) (128937 / 1000) ∧
      |alphaInvMZ - 128946 / 1000| < 15 / 1000 := by
  have h : alphaInvMZ = 137035999177 / 1000000000 * (1 - 59108686 / 1000000000) := by
    rw [alphaInvMZ, alphaInv_eq, deltaAlpha_eq]
  rw [h]
  refine ⟨⟨by norm_num, by norm_num⟩, ?_⟩
  rw [abs_lt]; constructor <;> norm_num

/-- **Effective-coupling form of the tree relation.** With `α = 1/a` in place of `α(0)`:
    `Δr_a(m) = 1 − (α⁻¹(0)/a)(1 − Δr(m))`. -/
theorem deltaRAt_effective (a m : ℝ) :
    deltaRAt (1 / a) fermiConstant_GeVm2 zMass m =
      1 - ((alpha_inverse_codata2022.value : ℝ) / a) * (1 - deltaR m) := by
  have ha0 : (alpha_inverse_codata2022.value : ℝ) ≠ 0 := by rw [alphaInv_eq]; norm_num
  unfold deltaR deltaRAt alphaZero
  set D := Real.sqrt 2 * fermiConstant_GeVm2 * m ^ 2 * (1 - m ^ 2 / zMass ^ 2)
  set A := (alpha_inverse_codata2022.value : ℝ)
  have : A / a * (1 - (1 - Real.pi * (1 / A) / D)) = (A * (1 / A)) * (Real.pi * (1 / a) / D) := by
    ring
  rw [this, mul_one_div_cancel ha0, one_mul]

/-- **The tree relation holds at coupling `1/a` exactly when `a = α⁻¹(0)(1 − Δr(m))`.** -/
theorem tree_relation_iff (a m : ℝ) (ha : a ≠ 0) :
    deltaRAt (1 / a) fermiConstant_GeVm2 zMass m = 0 ↔
      a = (alpha_inverse_codata2022.value : ℝ) * (1 - deltaR m) := by
  rw [deltaRAt_effective, sub_eq_zero, eq_comm, div_mul_eq_mul_div, div_eq_one_iff_eq ha,
    eq_comm]

/-- **The tree relation with the on-shell `α(M_Z) = α/(1 − Δα)` is `Δr = Δα`.** -/
theorem deltaRAt_alphaMZ_eq_zero_iff (m : ℝ) :
    deltaRAt (1 / alphaInvMZ) fermiConstant_GeVm2 zMass m = 0 ↔ deltaR m = deltaAlpha := by
  have hA : (alpha_inverse_codata2022.value : ℝ) ≠ 0 := by rw [alphaInv_eq]; norm_num
  have hne : alphaInvMZ ≠ 0 := by rw [alphaInvMZ, alphaInv_eq, deltaAlpha_eq]; norm_num
  rw [tree_relation_iff _ _ hne, alphaInvMZ]
  constructor
  · intro h
    have := mul_left_cancel₀ hA h
    linarith
  · intro h; rw [h]

/-- **Tree level with the running `α(M_Z)` lands below the band.** The relation
    `Δr = Δα` has a solution in `(79.96, 79.97) GeV` (central `79.965`), and every
    solution on the physical branch lies there. -/
theorem tree_level_alphaMZ :
    (∃ m ∈ Set.Ioo (7996 / 100 : ℝ) (7997 / 100), deltaR m = deltaAlpha) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaAlpha →
      m ∈ Set.Ioo (7996 / 100 : ℝ) (7997 / 100)) := by
  have d1 := deltaR_mem_of (m := 7996 / 100) (lo := 5937 / 100000) (hi := 5938 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have d2 := deltaR_mem_of (m := 7997 / 100) (lo := 5882 / 100000) (hi := 5883 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have m1 := mem_physicalBranch (m := 7996 / 100) (by norm_num) (by norm_num)
  have m2 := mem_physicalBranch (m := 7997 / 100) (by norm_num) (by norm_num)
  rw [deltaAlpha_eq]
  constructor
  · have hsub : Set.Icc (7996 / 100 : ℝ) (7997 / 100) ⊆ physicalBranch zMass :=
      fun m hm => mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2])
    have hivt := intermediate_value_Ioo' (by norm_num) (deltaR_continuousOn.mono hsub)
    obtain ⟨m, hm, hm0⟩ := hivt
      (show (59108686 / 1000000000 : ℝ) ∈ Set.Ioo (deltaR (7997 / 100)) (deltaR (7996 / 100))
        from ⟨by linarith [d2.2], by linarith [d1.1]⟩)
    exact ⟨m, hm, hm0⟩
  · intro m hm h0
    constructor
    · by_contra h
      have := StrictAntiOn.antitoneOn deltaR_strictAntiOn hm m1 (not_lt.mp h)
      linarith [d1.1]
    · by_contra h
      have := StrictAntiOn.antitoneOn deltaR_strictAntiOn m2 hm (not_lt.mp h)
      linarith [d2.2]

/-- **The band fixes the effective tree-level coupling.** For any inverse coupling
    `a > 0` and any physical-branch `m` solving the tree relation with `α = 1/a`,
    `m` is in the band exactly when `a ∈ [α⁻¹(1 − Δr(80.2)), α⁻¹(1 − Δr(80.5))]`. -/
theorem tree_level_band_iff_coupling_window {a m : ℝ} (ha : 0 < a)
    (hm : m ∈ physicalBranch zMass)
    (htree : deltaRAt (1 / a) fermiConstant_GeVm2 zMass m = 0) :
    m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10) ↔
      a ∈ Set.Icc ((alpha_inverse_codata2022.value : ℝ) * (1 - deltaR (802 / 10)))
        ((alpha_inverse_codata2022.value : ℝ) * (1 - deltaR (805 / 10))) := by
  rw [(tree_relation_iff a m ha.ne').1 htree, band_iff_deltaR_window hm, alphaInv_eq]
  simp only [Set.mem_Icc]
  constructor
  · rintro ⟨h1, h2⟩; constructor <;> nlinarith
  · rintro ⟨h1, h2⟩; constructor <;> nlinarith

/-- **The coupling window in numbers: `[130.744, 133.182]`** (endpoints `130.7444`
    and `133.1811`). -/
theorem coupling_window_numeric :
    (alpha_inverse_codata2022.value : ℝ) * (1 - deltaR (802 / 10)) ∈
        Set.Icc (130744 / 1000 : ℝ) (130745 / 1000) ∧
      (alpha_inverse_codata2022.value : ℝ) * (1 - deltaR (805 / 10)) ∈
        Set.Icc (133181 / 1000 : ℝ) (133182 / 1000) := by
  obtain ⟨a1, a2⟩ := deltaR_at_802
  obtain ⟨b1, b2⟩ := deltaR_at_805
  rw [alphaInv_eq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> nlinarith

/-- **Neither coupling is in the window.** `α(0)⁻¹ = 137.036 > 133.182` and the on-shell
    `α(M_Z)⁻¹ = 128.936 < 130.744`; so is any `α(M_Z)⁻¹ ≤ 130.744`, which includes the
    MS-bar `α̂(M_Z)⁻¹ ≈ 127.95` (cited in `AsymptoticFreedomTest`, not a literal here). -/
theorem couplings_outside_window :
    (133182 / 1000 : ℝ) < (alpha_inverse_codata2022.value : ℝ) ∧ alphaInvMZ < 130744 / 1000 := by
  refine ⟨by rw [alphaInv_eq]; norm_num, ?_⟩
  rw [alphaInvMZ, alphaInv_eq, deltaAlpha_eq]; norm_num

/-! ## Veltman's top-quark term -/

/-- **Veltman's leading `Δρ`** from a heavy top and a massless bottom:
    `Δρ = 3 G_F m_t² / (8√2 π²)` (M. Veltman, "Limit on mass differences in the Weinberg
    model", Nucl. Phys. B 123 (1977) 89, doi:10.1016/0550-3213(77)90342-X; `N_c = 3`).
    The formula is cited; it is evaluated, not derived from a loop integral, here. -/
noncomputable def veltmanDeltaRho (GF mt : ℝ) : ℝ :=
  3 * GF * mt ^ 2 / (8 * Real.sqrt 2 * Real.pi ^ 2)

/-- `Δρ` at `G_F` and `m_t = 172.57 GeV` (`TopQuarkTest.top_mass_world`). -/
noncomputable def deltaRhoTop : ℝ :=
  veltmanDeltaRho fermiConstant_GeVm2 (top_mass_world.value : ℝ)

/-- **`Δρ_top ∈ [0.009332, 0.009333]`** (central `0.0093323`). -/
theorem deltaRhoTop_mem : deltaRhoTop ∈ Set.Icc (9332 / 1000000 : ℝ) (9333 / 1000000) := by
  obtain ⟨s1, s2⟩ := sqrt_two_bracket
  have p1 := Real.pi_gt_d6
  have p2 := Real.pi_lt_d6
  norm_num at p1 p2
  have hpi2lo : (3141592 / 1000000 : ℝ) ^ 2 < Real.pi ^ 2 := by
    have := Real.pi_pos; nlinarith
  have hpi2hi : Real.pi ^ 2 < (3141593 / 1000000 : ℝ) ^ 2 := by
    have := Real.pi_pos; nlinarith
  have hlo : (1414213562373 / 1000000000000 : ℝ) * (3141592 / 1000000) ^ 2 <
      Real.sqrt 2 * Real.pi ^ 2 :=
    mul_lt_mul'' s1 hpi2lo (by norm_num) (by norm_num)
  have hhi : Real.sqrt 2 * Real.pi ^ 2 <
      (1414213562374 / 1000000000000 : ℝ) * (3141593 / 1000000) ^ 2 :=
    mul_lt_mul'' s2 hpi2hi (Real.sqrt_nonneg 2) (sq_nonneg _)
  have hG : fermiConstant_GeVm2 = 11663785 / 1000000000000 := by
    unfold fermiConstant_GeVm2; rfl
  have ht : (top_mass_world.value : ℝ) = 17257 / 100 := by norm_num [top_mass_world]
  have hden : 0 < 8 * Real.sqrt 2 * Real.pi ^ 2 := by positivity
  have h8 : 8 * Real.sqrt 2 * Real.pi ^ 2 = 8 * (Real.sqrt 2 * Real.pi ^ 2) := by ring
  unfold deltaRhoTop veltmanDeltaRho
  rw [hG, ht, Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ hden, h8]; norm_num; linarith
  · rw [div_le_iff₀ hden, h8]; norm_num; linarith

/-! ## The leading truncation `Δr ≈ Δα − (c²/s²)Δρ` -/

/-- On-shell `c²/s² = (M_W²/M_Z²)/(1 − M_W²/M_Z²)`. -/
noncomputable def cosSqOverSinSq (m : ℝ) : ℝ :=
  (m ^ 2 / zMass ^ 2) / (1 - m ^ 2 / zMass ^ 2)

/-- **The leading two pieces of `Δr`:** `Δα − (c²/s²) Δρ`, inserted linearly in
    `1/(1 − Δr)`. The resummed alternative is `deltaRResummed`. -/
noncomputable def deltaRLeading (Δα Δρ m : ℝ) : ℝ :=
  Δα - cosSqOverSinSq m * Δρ

/-- What the truncation leaves out: `Δr(m) − (Δα − (c²/s²)Δρ)`. At the cited inputs this
    is the remainder `Δr_rem` that the measured or band mass requires. -/
noncomputable def truncationGap (Δα Δρ m : ℝ) : ℝ :=
  deltaR m - deltaRLeading Δα Δρ m

/-- **The difference identity** behind the monotonicity of the gap: with `x = a²`,
    `y = b²`, `M = M_Z²`,
    `gap(a) − gap(b) = M (y − x)(A²(x + y − M) − Δρ x y) / (x y (M − x)(M − y))`. -/
theorem truncationGap_sub (Δα Δρ a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0)
    (haM : zMass ^ 2 - a ^ 2 ≠ 0) (hbM : zMass ^ 2 - b ^ 2 ≠ 0) :
    truncationGap Δα Δρ a - truncationGap Δα Δρ b =
      zMass ^ 2 * (b ^ 2 - a ^ 2) *
          (sirlinScale * (a ^ 2 + b ^ 2 - zMass ^ 2) - Δρ * a ^ 2 * b ^ 2) /
        (a ^ 2 * b ^ 2 * (zMass ^ 2 - a ^ 2) * (zMass ^ 2 - b ^ 2)) := by
  have hM : zMass ≠ 0 := zMass_pos.ne'
  have ha1 : 1 - a ^ 2 / zMass ^ 2 = (zMass ^ 2 - a ^ 2) / zMass ^ 2 := by
    field_simp
  have hb1 : 1 - b ^ 2 / zMass ^ 2 = (zMass ^ 2 - b ^ 2) / zMass ^ 2 := by
    field_simp
  unfold truncationGap deltaRLeading cosSqOverSinSq
  rw [deltaR_eq, deltaR_eq, ha1, hb1]
  field_simp
  ring

/-- The upper part of the branch, `70 GeV ≤ m < M_Z`, where the gap is monotone. -/
def upperBranch : Set ℝ := {m | 70 ≤ m ∧ m < zMass}

/-- **The gap is strictly decreasing for `70 GeV ≤ M_W < M_Z`**, for any `Δα` and any
    `Δρ ≤ 1/50` (no lower limit is needed: a negative `Δρ` only steepens the descent):
    there `A²(x + y − M) ≥ 1389·1484 > M⁴/50 ≥ Δρ x y`. -/
theorem truncationGap_strictAntiOn {Δα Δρ : ℝ} (h1 : Δρ ≤ 1 / 50) :
    StrictAntiOn (truncationGap Δα Δρ) upperBranch := by
  intro a ha b hb hab
  obtain ⟨ha1, ha2⟩ := ha
  obtain ⟨hb1, hb2⟩ := hb
  have hM := zMass_eq
  have hapos : 0 < a := by linarith
  have hbpos : 0 < b := by linarith
  have haM : 0 < zMass ^ 2 - a ^ 2 := by nlinarith
  have hbM : 0 < zMass ^ 2 - b ^ 2 := by nlinarith
  rw [← sub_pos, truncationGap_sub Δα Δρ a b hapos.ne' hbpos.ne' haM.ne' hbM.ne']
  have hS := sirlinScale_bracket.1
  have hx : 4900 ≤ a ^ 2 := by nlinarith
  have hy : 4900 ≤ b ^ 2 := by nlinarith
  rw [hM] at haM hbM ⊢
  have hxM : a ^ 2 < (911880 / 10000) ^ 2 := by linarith
  have hyM : b ^ 2 < (911880 / 10000) ^ 2 := by linarith
  have hxy : a ^ 2 * b ^ 2 ≤ (911880 / 10000) ^ 2 * (911880 / 10000) ^ 2 :=
    mul_le_mul hxM.le hyM.le (by positivity) (by positivity)
  have hsum : 0 ≤ a ^ 2 + b ^ 2 - (911880 / 10000) ^ 2 := by nlinarith
  have hS2 : 1389 * (a ^ 2 + b ^ 2 - (911880 / 10000) ^ 2) ≤
      sirlinScale * (a ^ 2 + b ^ 2 - (911880 / 10000) ^ 2) :=
    mul_le_mul_of_nonneg_right (by linarith) hsum
  have hρ : Δρ * a ^ 2 * b ^ 2 ≤ 1 / 50 * (a ^ 2 * b ^ 2) := by
    rw [mul_assoc]; exact mul_le_mul_of_nonneg_right h1 (by positivity)
  have hkey : 0 < sirlinScale * (a ^ 2 + b ^ 2 - (911880 / 10000) ^ 2) - Δρ * a ^ 2 * b ^ 2 := by
    linarith
  have hba : 0 < b ^ 2 - a ^ 2 := by nlinarith
  apply div_pos
  · exact mul_pos (mul_pos (by norm_num) hba) hkey
  · exact mul_pos (mul_pos (mul_pos (by positivity) (by positivity)) haM) hbM

/-! ## The leading truncation misses the band -/

/-- `c²/s²` at `80.2 GeV`: `[3.4154, 3.4155]` (exact rational arithmetic). -/
theorem cosSqOverSinSq_at_802 : cosSqOverSinSq (802 / 10) ∈ Set.Icc (34154 / 10000 : ℝ) (34155 / 10000) := by
  rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num

/-- `c²/s²` at `80.5 GeV`: `[3.5314, 3.5315]`. -/
theorem cosSqOverSinSq_at_805 : cosSqOverSinSq (805 / 10) ∈ Set.Icc (35314 / 10000 : ℝ) (35315 / 10000) := by
  rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num

/-- `c²/s²` at `80.55 GeV`: `[3.5514, 3.5515]`. -/
theorem cosSqOverSinSq_at_8055 : cosSqOverSinSq (8055 / 100) ∈ Set.Icc (35514 / 10000 : ℝ) (35515 / 10000) := by
  rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num

/-- `c²/s²` at the CMS mass `80.3602 GeV`: `[3.4766, 3.4767]`. -/
theorem cosSqOverSinSq_at_cms :
    cosSqOverSinSq (w_boson_mass_cms.value : ℝ) ∈ Set.Icc (34766 / 10000 : ℝ) (34767 / 10000) := by
  have h : (w_boson_mass_cms.value : ℝ) = 803602 / 10000 := by norm_num [w_boson_mass_cms]
  rw [h, cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num

/-- On the physical branch `1 − m²/M_Z² > 0`. -/
theorem one_sub_ratio_pos {m : ℝ} (hm : m ∈ physicalBranch zMass) : 0 < 1 - m ^ 2 / zMass ^ 2 := by
  obtain ⟨h0, -, h2⟩ := hm
  have hM2 : 0 < zMass ^ 2 := by have := zMass_pos; positivity
  rw [sub_pos, div_lt_one hM2]
  nlinarith

/-- `c²/s² ≥ 0` on the physical branch. -/
theorem cosSqOverSinSq_nonneg {m : ℝ} (hm : m ∈ physicalBranch zMass) : 0 ≤ cosSqOverSinSq m :=
  div_nonneg (by have := zMass_pos; positivity) (one_sub_ratio_pos hm).le

/-- `c²/s² ≥ 3` for `m ≥ 80.2 GeV` below `M_Z` (it needs `m² ≥ 3M_Z²/4 ≈ 6236 GeV²`). -/
theorem cosSqOverSinSq_ge_three {m : ℝ} (h1 : 802 / 10 ≤ m) (h2 : m < zMass) :
    3 ≤ cosSqOverSinSq m := by
  have hm : m ∈ physicalBranch zMass := ⟨by linarith, by rw [zMass_eq] at h2 ⊢; nlinarith, h2⟩
  have hpos := one_sub_ratio_pos hm
  have hsq : (802 / 10 : ℝ) ^ 2 ≤ m ^ 2 := pow_le_pow_left₀ (by norm_num) h1 2
  rw [cosSqOverSinSq, le_div_iff₀ hpos, zMass_eq]
  have hx : (3 : ℝ) / 4 ≤ m ^ 2 / (911880 / 10000) ^ 2 := by
    rw [le_div_iff₀ (by norm_num)]; norm_num at hsq ⊢; linarith
  linarith

/-- The gap written out: `Δr(m) − Δα + (c²/s²) Δρ`. -/
theorem truncationGap_eq (Δα Δρ m : ℝ) :
    truncationGap Δα Δρ m = deltaR m - Δα + cosSqOverSinSq m * Δρ := by
  unfold truncationGap deltaRLeading; ring

/-- **The linearly inserted leading truncation is never self-consistent inside the band,
    robustly.** For
    every `Δα ≤ 0.0597` and every `Δρ ≥ 0.0091` (no upper limit), and every
    `M_W ∈ [80.2, 80.5]`: `Δα − (c²/s²)Δρ < Δr(M_W)`. The cited inputs give
    `Δα = 0.05911`, `Δρ = 0.00933`. The box covers `Δα_had` up to `0.0282` (more than
    five KNT standard deviations) and, by estimates made outside the kernel, `m_t` three
    standard deviations low together with the roughly one-percent `m_b` correction to
    `Δρ`. It does not cover the first QCD correction to `Δρ`
    (`qcd_dressed_truncation_enters_band`). The robustness is a property of the linear
    insertion `1/(1 − Δα + (c²/s²)Δρ)`: for the resummed form `(1 − Δα)(1 + (c²/s²)Δρ)` the
    same statement over the same box is false (`resummed_box_not_robust`), and the resummed
    solution is inside the band already at `m_t − 1σ`
    (`resummed_enters_band_at_mt_minus_sigma`). -/
theorem truncation_misses_band_robust {Δα Δρ : ℝ} (hα : Δα ≤ 597 / 10000)
    (hρ : 91 / 10000 ≤ Δρ) :
    ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaRLeading Δα Δρ m < deltaR m := by
  intro m hm
  have hmB := mem_physicalBranch (m := m) (by linarith [hm.1]) (by linarith [hm.2])
  have h805B := mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)
  have hd805 := deltaR_at_805.1
  rcases le_or_gt Δρ (1 / 50) with hsmall | hbig
  · have hmU : m ∈ upperBranch := ⟨by linarith [hm.1], hmB.2.2⟩
    have h805U : (805 / 10 : ℝ) ∈ upperBranch := ⟨by norm_num, h805B.2.2⟩
    have hmono := StrictAntiOn.antitoneOn (truncationGap_strictAntiOn (Δα := Δα) hsmall)
      hmU h805U hm.2
    have hcs := cosSqOverSinSq_at_805.1
    have hprod : 35314 / 10000 * Δρ ≤ cosSqOverSinSq (805 / 10) * Δρ :=
      mul_le_mul_of_nonneg_right hcs (by linarith)
    have hgap : 0 < truncationGap Δα Δρ (805 / 10) := by
      rw [truncationGap_eq]; linarith
    have hgm := lt_of_lt_of_le hgap hmono
    unfold truncationGap at hgm
    linarith
  · have hcs := cosSqOverSinSq_ge_three hm.1 hmB.2.2
    have hprod : 3 * Δρ ≤ cosSqOverSinSq m * Δρ :=
      mul_le_mul_of_nonneg_right hcs (by linarith)
    have hdm := StrictAntiOn.antitoneOn deltaR_strictAntiOn hmB h805B hm.2
    unfold deltaRLeading
    linarith

/-- **At the cited inputs** (`Δα = Δα_lep + Δα_had^(5)`, Veltman's `Δρ_top`), the
    leading truncation misses every point of the band. -/
theorem truncation_misses_band :
    ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaRLeading deltaAlpha deltaRhoTop m < deltaR m :=
  truncation_misses_band_robust (by rw [deltaAlpha_eq]; norm_num)
    (by linarith [deltaRhoTop_mem.1])

/-- **Negative control: the `Δα` limit of the robust theorem does work.** At
    `Δα = 0.061` (and `Δρ = 0.0091`) the truncation overshoots `Δr` at the band edge
    `80.5 GeV`: `0.0289 > 0.0281`. -/
theorem truncation_box_is_load_bearing :
    deltaR (805 / 10) < deltaRLeading (61 / 1000) (91 / 10000) (805 / 10) := by
  have h1 := deltaR_at_805.2
  have h2 := cosSqOverSinSq_at_805.2
  unfold deltaRLeading
  linarith

theorem truncationGap_continuousOn (Δα Δρ : ℝ) :
    ContinuousOn (truncationGap Δα Δρ) (physicalBranch zMass) := by
  have hne : ∀ m ∈ physicalBranch zMass, 1 - m ^ 2 / zMass ^ 2 ≠ 0 :=
    fun m hm => (one_sub_ratio_pos hm).ne'
  have hfun : truncationGap Δα Δρ =
      fun m => deltaR m - (Δα - (m ^ 2 / zMass ^ 2) / (1 - m ^ 2 / zMass ^ 2) * Δρ) := by
    funext m; rfl
  rw [hfun]
  exact deltaR_continuousOn.sub (continuousOn_const.sub
    ((ContinuousOn.div (by fun_prop) (by fun_prop) hne).mul continuousOn_const))

theorem upperBranch_subset : upperBranch ⊆ physicalBranch zMass := by
  rintro m ⟨h1, h2⟩
  refine ⟨by linarith, ?_, h2⟩
  rw [zMass_eq]; nlinarith

/-- **Locating a truncated solution.** For `Δα < 0.3094` and `0 ≤ Δρ ≤ 1/50`: if the gap
    is positive at `a` and negative at `b`, with `a ≤ b` in `[70 GeV, M_Z)`, then the
    truncated equation `Δr(m) = Δα − (c²/s²)Δρ` has a solution strictly between `a` and
    `b` and no solution anywhere else on the physical branch (below 70 GeV, `Δr ≥ 0.3094`
    exceeds `Δα ≥ Δα − (c²/s²)Δρ`; above, the gap is strictly decreasing). -/
theorem truncation_roots_between {Δα Δρ a b : ℝ} (hα : Δα < 3094 / 10000) (hρ0 : 0 ≤ Δρ)
    (hρ1 : Δρ ≤ 1 / 50) (ha : a ∈ upperBranch) (hb : b ∈ upperBranch) (hab : a ≤ b)
    (ga : 0 < truncationGap Δα Δρ a) (gb : truncationGap Δα Δρ b < 0) :
    (∃ m ∈ Set.Ioo a b, deltaR m = deltaRLeading Δα Δρ m) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaRLeading Δα Δρ m → m ∈ Set.Ioo a b) := by
  have d70 := deltaR_mem_of (m := 70) (lo := 3094 / 10000) (hi := 3095 / 10000)
    (by norm_num) (by norm_num) (by norm_num)
  have h70B := mem_physicalBranch (m := 70) (by norm_num) (by norm_num)
  have hanti := truncationGap_strictAntiOn (Δα := Δα) hρ1
  constructor
  · have hsub : Set.Icc a b ⊆ physicalBranch zMass := fun m hm =>
      upperBranch_subset ⟨le_trans ha.1 hm.1, lt_of_le_of_lt hm.2 hb.2⟩
    have hivt := intermediate_value_Ioo' hab ((truncationGap_continuousOn Δα Δρ).mono hsub)
    obtain ⟨m, hm, hm0⟩ := hivt
      (show (0 : ℝ) ∈ Set.Ioo (truncationGap Δα Δρ b) (truncationGap Δα Δρ a) from ⟨gb, ga⟩)
    refine ⟨m, hm, ?_⟩
    unfold truncationGap at hm0
    linarith
  · intro m hm heq
    have hg0 : truncationGap Δα Δρ m = 0 := by
      unfold truncationGap; rw [heq]; ring
    rcases lt_or_ge m 70 with hlow | hhigh
    · exfalso
      have hd := StrictAntiOn.antitoneOn deltaR_strictAntiOn hm h70B hlow.le
      have hc : 0 ≤ cosSqOverSinSq m * Δρ := mul_nonneg (cosSqOverSinSq_nonneg hm) hρ0
      rw [truncationGap_eq] at hg0
      linarith [d70.1]
    · have hmU : m ∈ upperBranch := ⟨hhigh, hm.2.2⟩
      constructor
      · by_contra h
        have := hanti.antitoneOn hmU ha (not_lt.mp h)
        linarith
      · by_contra h
        have := hanti.antitoneOn hb hmU (not_lt.mp h)
        linarith

/-- **Where the one-loop truncation does land: just above the band.** At the cited
    inputs the truncated equation `Δr(M_W) = Δα − (c²/s²)Δρ_top` has a solution in
    `(80.50, 80.55) GeV` (central `80.534`, a numerical estimate), and every
    physical-branch solution lies there (`truncation_root_unique`: exactly one). With linear
    insertion the two leading one-loop pieces miss the band by less than 50 MeV, against
    about 0.44 GeV above for tree level with `α(0)` and 0.23 GeV below with `α(M_Z)`. This
    near miss does not survive the first QCD correction to `Δρ`
    (`qcd_dressed_truncation_enters_band`), and its size depends on the insertion: the
    resummed form puts the solution in `(80.50, 80.51) GeV` (`resummed_truncation_root`). -/
theorem truncation_root :
    (∃ m ∈ Set.Ioo (805 / 10 : ℝ) (8055 / 100),
        deltaR m = deltaRLeading deltaAlpha deltaRhoTop m) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaRLeading deltaAlpha deltaRhoTop m →
        m ∈ Set.Ioo (805 / 10 : ℝ) (8055 / 100)) := by
  obtain ⟨r1, r2⟩ := deltaRhoTop_mem
  have hρ0 : 0 ≤ deltaRhoTop := by linarith
  have hα := deltaAlpha_eq
  have d8055 := deltaR_mem_of (m := 8055 / 100) (lo := 2505 / 100000) (hi := 2506 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have g1 : 0 < truncationGap deltaAlpha deltaRhoTop (805 / 10) := by
    have hd := deltaR_at_805.1
    have hc : 35314 / 10000 * deltaRhoTop ≤ cosSqOverSinSq (805 / 10) * deltaRhoTop :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.1 hρ0
    rw [truncationGap_eq, hα]; linarith
  have g2 : truncationGap deltaAlpha deltaRhoTop (8055 / 100) < 0 := by
    have hd := d8055.2
    have hc : cosSqOverSinSq (8055 / 100) * deltaRhoTop ≤ 35515 / 10000 * deltaRhoTop :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_8055.2 hρ0
    rw [truncationGap_eq, hα]; linarith
  have h805U : (805 / 10 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)).2.2⟩
  have h8055U : (8055 / 100 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 8055 / 100) (by norm_num) (by norm_num)).2.2⟩
  exact truncation_roots_between (by rw [hα]; norm_num) hρ0 (by linarith) h805U h8055U
    (by norm_num) g1 g2

/-- **Negative control: the naive claims are false.** No band mass solves the tree
    relation with `α(0)`, none solves it with the on-shell `α(M_Z)`, and none solves the
    one-loop truncated equation. -/
theorem band_unreachable_without_remainder :
    (¬ ∃ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaR m = 0) ∧
    (¬ ∃ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaR m = deltaAlpha) ∧
    (¬ ∃ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10),
        deltaR m = deltaRLeading deltaAlpha deltaRhoTop m) := by
  refine ⟨?_, ?_, ?_⟩
  · rintro ⟨m, hm, h⟩
    have := (tree_level_alpha0.2 m (mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2])) h).1
    linarith [hm.2]
  · rintro ⟨m, hm, h⟩
    have := (tree_level_alphaMZ.2 m (mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2])) h).2
    linarith [hm.1]
  · rintro ⟨m, hm, h⟩
    have := truncation_misses_band m hm
    linarith

/-! ## Counterpoint: the first QCD correction to `Δρ` moves the root into the band -/

/-- The coefficient `(2/3)(1 + π²/3)/π ≈ 0.9103` of the first-order QCD correction to
    Veltman's `Δρ`: `Δρ = Δρ_top (1 − (2/3)(1 + π²/3) α_s/π)` (A. Djouadi and
    C. Verzegnassi, "Virtual very heavy top effects in LEP/SLC precision measurements",
    Phys. Lett. B 195 (1987) 265, doi:10.1016/0370-2693(87)91206-8). Cited, not
    derived here. -/
noncomputable def qcdRhoCoeff : ℝ := (2 / 3) * (1 + Real.pi ^ 2 / 3) / Real.pi

/-- The QCD factor `1 − (2/3)(1 + π²/3) α_s/π` on `Δρ_top`. -/
noncomputable def qcdRhoFactor (αs : ℝ) : ℝ := 1 - qcdRhoCoeff * αs

/-- `(2/3)(1 + π²/3)/π ∈ [0.9103, 0.9104]` (central `0.910338`). -/
theorem qcdRhoCoeff_mem : qcdRhoCoeff ∈ Set.Icc (9103 / 10000 : ℝ) (9104 / 10000) := by
  have p1 := Real.pi_gt_d6
  have p2 := Real.pi_lt_d6
  norm_num at p1 p2
  have hpi := Real.pi_pos
  have hk : qcdRhoCoeff = 2 / 3 * (1 / Real.pi) + 2 / 9 * Real.pi := by
    unfold qcdRhoCoeff; field_simp; ring
  have i1 := one_div_lt_one_div_of_lt (by norm_num) p1
  have i2 := one_div_lt_one_div_of_lt hpi p2
  rw [hk, Set.mem_Icc, one_div]
  norm_num at i1 i2
  constructor <;> linarith

/-- **With the QCD-dressed top term the truncation lands inside the band.** For every
    `α_s ∈ [0.10, 0.12]` (this covers `α_s(M_Z) = 0.1180` and `α_s(m_t) ≈ 0.108`), the
    truncated equation `Δr(M_W) = Δα − (c²/s²) Δρ_top (1 − (2/3)(1 + π²/3) α_s/π)` has a
    solution in `(80.4, 80.5) GeV`, and every physical-branch solution lies there
    (`qcd_dressed_truncation_unique`: exactly one). So "the leading pieces almost but not
    quite suffice" holds for the strict one-loop truncation with linear insertion
    (`truncation_root`) and not for the QCD-dressed one: the 50 MeV near miss is smaller
    than the effect of the first known correction to `Δρ`. -/
theorem qcd_dressed_truncation_enters_band {αs : ℝ} (h1 : 1 / 10 ≤ αs) (h2 : αs ≤ 12 / 100) :
    (∃ m ∈ Set.Ioo (804 / 10 : ℝ) (805 / 10),
        deltaR m = deltaRLeading deltaAlpha (deltaRhoTop * qcdRhoFactor αs) m) ∧
    (∀ m ∈ physicalBranch zMass,
        deltaR m = deltaRLeading deltaAlpha (deltaRhoTop * qcdRhoFactor αs) m →
        m ∈ Set.Ioo (804 / 10 : ℝ) (805 / 10)) := by
  obtain ⟨r1, r2⟩ := deltaRhoTop_mem
  obtain ⟨k1, k2⟩ := qcdRhoCoeff_mem
  have hα := deltaAlpha_eq
  have hf1 : 1 - 9104 / 10000 * (12 / 100) ≤ qcdRhoFactor αs := by
    have : qcdRhoCoeff * αs ≤ 9104 / 10000 * (12 / 100) :=
      mul_le_mul k2 h2 (by linarith) (by norm_num)
    unfold qcdRhoFactor; linarith
  have hf2 : qcdRhoFactor αs ≤ 1 - 9103 / 10000 * (1 / 10) := by
    have : 9103 / 10000 * (1 / 10) ≤ qcdRhoCoeff * αs :=
      mul_le_mul k1 h1 (by norm_num) (by linarith)
    unfold qcdRhoFactor; linarith
  set ρ := deltaRhoTop * qcdRhoFactor αs with hρdef
  have hρ1 : 83 / 10000 ≤ ρ := by
    have := mul_le_mul r1 hf1 (by norm_num) (by linarith)
    rw [hρdef]; nlinarith
  have hρ2 : ρ ≤ 85 / 10000 := by
    have := mul_le_mul r2 hf2 (by linarith) (by norm_num)
    rw [hρdef]; nlinarith
  have d804 := deltaR_mem_of (m := 804 / 10) (lo := 3418 / 100000) (hi := 3419 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have c804 : cosSqOverSinSq (804 / 10) ∈ Set.Icc (34920 / 10000 : ℝ) (34921 / 10000) := by
    rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num
  have g1 : 0 < truncationGap deltaAlpha ρ (804 / 10) := by
    have hc : 34920 / 10000 * ρ ≤ cosSqOverSinSq (804 / 10) * ρ :=
      mul_le_mul_of_nonneg_right c804.1 (by linarith)
    rw [truncationGap_eq, hα]; linarith [d804.1]
  have g2 : truncationGap deltaAlpha ρ (805 / 10) < 0 := by
    have hc : cosSqOverSinSq (805 / 10) * ρ ≤ 35315 / 10000 * ρ :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.2 (by linarith)
    rw [truncationGap_eq, hα]; linarith [deltaR_at_805.2]
  have h804U : (804 / 10 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 804 / 10) (by norm_num) (by norm_num)).2.2⟩
  have h805U : (805 / 10 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)).2.2⟩
  exact truncation_roots_between (by rw [hα]; norm_num) (by linarith) (by linarith)
    h804U h805U (by norm_num) g1 g2

/-- **The same at the tree's own `α_s(M_Z) = 0.1180`** (`AsymptoticFreedomTest.alpha_s_mz`,
    PDG 2024): the QCD-dressed truncation's solution is in `(80.4, 80.5) GeV`, inside the
    band (central `80.473`). -/
theorem qcd_dressed_truncation_at_alpha_s_mz :
    ∃ m ∈ Set.Ioo (804 / 10 : ℝ) (805 / 10),
      deltaR m = deltaRLeading deltaAlpha
        (deltaRhoTop * qcdRhoFactor (alpha_s_mz.value : ℝ)) m :=
  (qcd_dressed_truncation_enters_band (by norm_num [alpha_s_mz]) (by norm_num [alpha_s_mz])).1

/-- **The remainder at the CMS mass.** What the measured `80.3602 GeV` needs beyond the
    two leading pieces: `Δr − (Δα − (c²/s²)Δρ) ∈ [0.00988, 0.00990]` (central
    `0.009889`). This brackets `Δr_rem` plus the omitted higher-order parts of `Δα` and
    `Δρ`; it does not compute them. -/
theorem remainder_at_cms :
    truncationGap deltaAlpha deltaRhoTop (w_boson_mass_cms.value : ℝ) ∈
      Set.Icc (988 / 100000 : ℝ) (990 / 100000) := by
  obtain ⟨r1, r2⟩ := deltaRhoTop_mem
  obtain ⟨c1, c2⟩ := cosSqOverSinSq_at_cms
  obtain ⟨d1, d2⟩ := deltaR_at_cms
  have p1 : 34766 / 10000 * (9332 / 1000000) ≤
      cosSqOverSinSq (w_boson_mass_cms.value : ℝ) * deltaRhoTop :=
    mul_le_mul c1 r1 (by norm_num) (by linarith)
  have p2 : cosSqOverSinSq (w_boson_mass_cms.value : ℝ) * deltaRhoTop ≤
      34767 / 10000 * (9333 / 1000000) :=
    mul_le_mul c2 r2 (by linarith) (by norm_num)
  rw [truncationGap_eq, deltaAlpha_eq, Set.mem_Icc]
  constructor <;> linarith

/-- **The remainder across the band.** For every `M_W ∈ [80.2, 80.5]` the part of `Δr`
    the truncation leaves out lies in `[0.0019, 0.0187]`: strictly positive everywhere,
    so the band needs more than the two leading pieces, and at most `0.0187`. -/
theorem remainder_across_band :
    ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10),
      truncationGap deltaAlpha deltaRhoTop m ∈ Set.Icc (19 / 10000 : ℝ) (187 / 10000) := by
  intro m hm
  obtain ⟨r1, r2⟩ := deltaRhoTop_mem
  have hρ0 : 0 ≤ deltaRhoTop := by linarith
  have hanti := truncationGap_strictAntiOn (Δα := deltaAlpha) (Δρ := deltaRhoTop) (by linarith)
  have hmB := mem_physicalBranch (m := m) (by linarith [hm.1]) (by linarith [hm.2])
  have h802B := mem_physicalBranch (m := 802 / 10) (by norm_num) (by norm_num)
  have h805B := mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)
  have hmU : m ∈ upperBranch := ⟨by linarith [hm.1], hmB.2.2⟩
  have h802U : (802 / 10 : ℝ) ∈ upperBranch := ⟨by norm_num, h802B.2.2⟩
  have h805U : (805 / 10 : ℝ) ∈ upperBranch := ⟨by norm_num, h805B.2.2⟩
  have hlo := hanti.antitoneOn hmU h805U hm.2
  have hhi := hanti.antitoneOn h802U hmU hm.1
  have g805 : 19 / 10000 ≤ truncationGap deltaAlpha deltaRhoTop (805 / 10) := by
    have hd := deltaR_at_805.1
    have hc : 35314 / 10000 * deltaRhoTop ≤ cosSqOverSinSq (805 / 10) * deltaRhoTop :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.1 hρ0
    rw [truncationGap_eq, deltaAlpha_eq]; linarith
  have g802 : truncationGap deltaAlpha deltaRhoTop (802 / 10) ≤ 187 / 10000 := by
    have hd := deltaR_at_802.2
    have hc : cosSqOverSinSq (802 / 10) * deltaRhoTop ≤ 34155 / 10000 * deltaRhoTop :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_802.2 hρ0
    rw [truncationGap_eq, deltaAlpha_eq]; linarith
  exact ⟨le_trans g805 hlo, le_trans hhi g802⟩

/-! ## Uniqueness of the located solutions -/

/-- **A solution of `Δr(m) = c` on the physical branch is the only one there**, because
    `Δr` is strictly decreasing, hence injective, on the branch (`deltaR_strictAntiOn`). -/
theorem deltaR_eq_const_existsUnique {c : ℝ} (h : ∃ m ∈ physicalBranch zMass, deltaR m = c) :
    ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = c := by
  obtain ⟨m, hm, hmc⟩ := h
  exact ⟨m, ⟨hm, hmc⟩, fun y hy => deltaR_strictAntiOn.injOn hy.1 hm (hy.2.trans hmc.symm)⟩

/-- **Tree level with `α(0)` has exactly one solution on the physical branch** (the one in
    `(80.93, 80.95) GeV` of `tree_level_alpha0`). -/
theorem tree_level_alpha0_unique : ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = 0 := by
  obtain ⟨m, hm, h0⟩ := tree_level_alpha0.1
  exact deltaR_eq_const_existsUnique
    ⟨m, mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2]), h0⟩

/-- **Tree level with the on-shell `α(M_Z)` has exactly one solution on the physical branch**
    (the one in `(79.96, 79.97) GeV` of `tree_level_alphaMZ`). -/
theorem tree_level_alphaMZ_unique : ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = deltaAlpha := by
  obtain ⟨m, hm, h0⟩ := tree_level_alphaMZ.1
  exact deltaR_eq_const_existsUnique
    ⟨m, mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2]), h0⟩

/-- **A located truncated solution is unique.** For `Δρ ≤ 1/50`, if the truncated equation
    `Δr(m) = Δα − (c²/s²)Δρ` has a solution in `(a, b)` with `70 ≤ a` and `b ≤ 91`, and
    every physical-branch solution lies in `(a, b)`, then it has exactly one physical-branch
    solution: all of them lie in `upperBranch`, where the gap is strictly decreasing
    (`truncationGap_strictAntiOn`). -/
theorem truncation_existsUnique_of_located {Δα Δρ a b : ℝ} (hρ1 : Δρ ≤ 1 / 50) (ha : 70 ≤ a)
    (hb : b ≤ 91)
    (h : (∃ m ∈ Set.Ioo a b, deltaR m = deltaRLeading Δα Δρ m) ∧
      (∀ m ∈ physicalBranch zMass, deltaR m = deltaRLeading Δα Δρ m → m ∈ Set.Ioo a b)) :
    ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = deltaRLeading Δα Δρ m := by
  obtain ⟨⟨m, hm, heq⟩, hloc⟩ := h
  have hmB : m ∈ physicalBranch zMass :=
    mem_physicalBranch (by linarith [hm.1]) (by linarith [hm.2])
  refine ⟨m, ⟨hmB, heq⟩, ?_⟩
  rintro y ⟨hyB, hyeq⟩
  have hy := hloc y hyB hyeq
  have hyU : y ∈ upperBranch := ⟨by linarith [hy.1], hyB.2.2⟩
  have hmU : m ∈ upperBranch := ⟨by linarith [hm.1], hmB.2.2⟩
  have gy : truncationGap Δα Δρ y = 0 := by unfold truncationGap; rw [hyeq]; ring
  have gm : truncationGap Δα Δρ m = 0 := by unfold truncationGap; rw [heq]; ring
  exact (truncationGap_strictAntiOn (Δα := Δα) hρ1).injOn hyU hmU (gy.trans gm.symm)

/-- **The one-loop truncated equation has exactly one solution on the physical branch** (the
    one in `(80.50, 80.55) GeV` of `truncation_root`). -/
theorem truncation_root_unique :
    ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = deltaRLeading deltaAlpha deltaRhoTop m :=
  truncation_existsUnique_of_located (by linarith [deltaRhoTop_mem.2]) (by norm_num) (by norm_num)
    truncation_root

/-- **The QCD-dressed truncated equation has exactly one solution on the physical branch**,
    for every `α_s ∈ [0.10, 0.12]` (the one in `(80.4, 80.5) GeV` of
    `qcd_dressed_truncation_enters_band`). -/
theorem qcd_dressed_truncation_unique {αs : ℝ} (h1 : 1 / 10 ≤ αs) (h2 : αs ≤ 12 / 100) :
    ∃! m, m ∈ physicalBranch zMass ∧
      deltaR m = deltaRLeading deltaAlpha (deltaRhoTop * qcdRhoFactor αs) m := by
  obtain ⟨k1, k2⟩ := qcdRhoCoeff_mem
  have hf : qcdRhoFactor αs ≤ 1 := by
    unfold qcdRhoFactor; nlinarith
  have hf0 : 0 ≤ qcdRhoFactor αs := by
    unfold qcdRhoFactor; nlinarith
  have hp := mul_le_mul deltaRhoTop_mem.2 hf hf0 (by norm_num)
  exact truncation_existsUnique_of_located (by linarith) (by norm_num) (by norm_num)
    (qcd_dressed_truncation_enters_band h1 h2)

/-! ## Convention dependence: linear insertion versus the resummed form

`deltaRLeading` inserts the two leading pieces linearly, `1/(1 − Δr)` with
`Δr = Δα − (c²/s²)Δρ`. The standard resummed form (M. Consoli, W. Hollik and F. Jegerlehner,
Phys. Lett. B 227 (1989) 167, doi:10.1016/0370-2693(89)91301-4; cited, not derived here) writes
`1 − Δr = (1 − Δα)(1 + (c²/s²)Δρ)`. The two agree at first order and
differ by the cross term `Δα (c²/s²)Δρ ≈ 0.0019` in `Δr`. That is small against `Δr ≈ 0.03`,
but not against the near miss of `truncation_root`, so the size of that near miss is a property
of the linear insertion. The theorems below put this in the kernel. -/

/-- **The resummed leading form**, `Δr = 1 − (1 − Δα)(1 + (c²/s²)Δρ)`. -/
noncomputable def deltaRResummed (Δα Δρ m : ℝ) : ℝ :=
  1 - (1 - Δα) * (1 + cosSqOverSinSq m * Δρ)

/-- The resummed form is the linear one plus the second-order cross term
    `Δα (c²/s²) Δρ`. -/
theorem deltaRResummed_eq_add (Δα Δρ m : ℝ) :
    deltaRResummed Δα Δρ m = deltaRLeading Δα Δρ m + Δα * (cosSqOverSinSq m * Δρ) := by
  unfold deltaRResummed deltaRLeading; ring

/-- **The resummed form is the linear form with `Δρ` scaled by `1 − Δα`.** At the cited
    inputs the effective `(1 − Δα)Δρ_top ≈ 0.00878` lies below the floor `0.0091` of the box in
    `truncation_misses_band_robust`. -/
theorem deltaRResummed_eq_leading (Δα Δρ m : ℝ) :
    deltaRResummed Δα Δρ m = deltaRLeading Δα ((1 - Δα) * Δρ) m := by
  unfold deltaRResummed deltaRLeading; ring

/-- **At the cited inputs the resummed solution sits just above the band edge.** The
    resummed equation `Δr(M_W) = 1 − (1 − Δα)(1 + (c²/s²)Δρ_top)` has a solution in
    `(80.50, 80.51) GeV` (central `80.5005`, a numerical estimate), and every physical-branch
    solution lies there. Against the linear insertion's `(80.50, 80.55)` (central `80.534`), the
    miss shrinks from about 34 MeV to about 0.5 MeV. -/
theorem resummed_truncation_root :
    (∃ m ∈ Set.Ioo (805 / 10 : ℝ) (8051 / 100),
        deltaR m = deltaRResummed deltaAlpha deltaRhoTop m) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaRResummed deltaAlpha deltaRhoTop m →
        m ∈ Set.Ioo (805 / 10 : ℝ) (8051 / 100)) := by
  simp only [deltaRResummed_eq_leading]
  obtain ⟨r1, r2⟩ := deltaRhoTop_mem
  have hα := deltaAlpha_eq
  set ρ := (1 - deltaAlpha) * deltaRhoTop with hρdef
  have hρ1 : (1 - 59108686 / 1000000000) * (9332 / 1000000) ≤ ρ := by
    rw [hρdef, hα]; exact mul_le_mul_of_nonneg_left r1 (by norm_num)
  have hρ2 : ρ ≤ (1 - 59108686 / 1000000000) * (9333 / 1000000) := by
    rw [hρdef, hα]; exact mul_le_mul_of_nonneg_left r2 (by norm_num)
  norm_num at hρ1 hρ2
  have hρ0 : 0 ≤ ρ := by linarith
  have d8051 := deltaR_mem_of (m := 8051 / 100) (lo := 2751 / 100000) (hi := 2752 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have c8051 : cosSqOverSinSq (8051 / 100) ∈ Set.Icc (35354 / 10000 : ℝ) (35355 / 10000) := by
    rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num
  have g1 : 0 < truncationGap deltaAlpha ρ (805 / 10) := by
    have hc : 35314 / 10000 * ρ ≤ cosSqOverSinSq (805 / 10) * ρ :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.1 hρ0
    rw [truncationGap_eq, hα]; linarith [deltaR_at_805.1]
  have g2 : truncationGap deltaAlpha ρ (8051 / 100) < 0 := by
    have hc : cosSqOverSinSq (8051 / 100) * ρ ≤ 35355 / 10000 * ρ :=
      mul_le_mul_of_nonneg_right c8051.2 hρ0
    rw [truncationGap_eq, hα]; linarith [d8051.2]
  have h805U : (805 / 10 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)).2.2⟩
  have h8051U : (8051 / 100 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 8051 / 100) (by norm_num) (by norm_num)).2.2⟩
  exact truncation_roots_between (by rw [hα]; norm_num) hρ0 (by linarith) h805U h8051U
    (by norm_num) g1 g2

/-- **The resummed equation at the cited inputs has exactly one physical-branch
    solution** (the one in `(80.50, 80.51) GeV`). -/
theorem resummed_truncation_root_unique :
    ∃! m, m ∈ physicalBranch zMass ∧ deltaR m = deltaRResummed deltaAlpha deltaRhoTop m := by
  simp only [deltaRResummed_eq_leading]
  have hρ : (1 - deltaAlpha) * deltaRhoTop ≤ 1 / 50 := by
    have r2 := deltaRhoTop_mem.2
    have r1 := deltaRhoTop_mem.1
    rw [deltaAlpha_eq]; nlinarith
  have h := resummed_truncation_root
  simp only [deltaRResummed_eq_leading] at h
  exact truncation_existsUnique_of_located hρ (by norm_num) (by norm_num) h

/-- **Negative control: the robust box does not survive resummation.** The statement of
    `truncation_misses_band_robust` with the resummed form in place of the linear one is
    false: at the box corner `Δα = Δα_lep + Δα_had^(5) = 0.05911`, `Δρ = 0.0091`, the resummed
    form exceeds `Δr` at the band edge `80.5 GeV` (`0.02887 > 0.02813`). -/
theorem resummed_box_not_robust :
    ¬ ∀ Δα Δρ : ℝ, Δα ≤ 597 / 10000 → 91 / 10000 ≤ Δρ →
      ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaRResummed Δα Δρ m < deltaR m := by
  intro h
  have hlt := h deltaAlpha (91 / 10000) (by rw [deltaAlpha_eq]; norm_num) le_rfl (805 / 10)
    ⟨by norm_num, le_rfl⟩
  rw [deltaRResummed_eq_leading, deltaAlpha_eq] at hlt
  unfold deltaRLeading at hlt
  have hc : cosSqOverSinSq (805 / 10) * ((1 - 59108686 / 1000000000) * (91 / 10000)) ≤
      35315 / 10000 * ((1 - 59108686 / 1000000000) * (91 / 10000)) :=
    mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.2 (by norm_num)
  linarith [deltaR_at_805.2]

/-- `Δρ` with `m_t` one standard deviation low, `m_t − σ = 172.57 − 0.29 = 172.28 GeV`
    (`TopQuarkTest.top_mass_world` and its quoted uncertainty). -/
noncomputable def deltaRhoTopLow : ℝ :=
  veltmanDeltaRho fermiConstant_GeVm2
    ((top_mass_world.value : ℝ) - (top_mass_world.uncertainty : ℝ))

/-- **`Δρ` at `m_t − σ`: `[0.009300, 0.009301]`** (central `0.0093009`). -/
theorem deltaRhoTopLow_mem :
    deltaRhoTopLow ∈ Set.Icc (9300 / 1000000 : ℝ) (9301 / 1000000) := by
  obtain ⟨s1, s2⟩ := sqrt_two_bracket
  have p1 := Real.pi_gt_d6
  have p2 := Real.pi_lt_d6
  norm_num at p1 p2
  have hpi2lo : (3141592 / 1000000 : ℝ) ^ 2 < Real.pi ^ 2 := by
    have := Real.pi_pos; nlinarith
  have hpi2hi : Real.pi ^ 2 < (3141593 / 1000000 : ℝ) ^ 2 := by
    have := Real.pi_pos; nlinarith
  have hlo : (1414213562373 / 1000000000000 : ℝ) * (3141592 / 1000000) ^ 2 <
      Real.sqrt 2 * Real.pi ^ 2 :=
    mul_lt_mul'' s1 hpi2lo (by norm_num) (by norm_num)
  have hhi : Real.sqrt 2 * Real.pi ^ 2 <
      (1414213562374 / 1000000000000 : ℝ) * (3141593 / 1000000) ^ 2 :=
    mul_lt_mul'' s2 hpi2hi (Real.sqrt_nonneg 2) (sq_nonneg _)
  have hG : fermiConstant_GeVm2 = 11663785 / 1000000000000 := by
    unfold fermiConstant_GeVm2; rfl
  have ht : (top_mass_world.value : ℝ) - (top_mass_world.uncertainty : ℝ) = 17228 / 100 := by
    norm_num [top_mass_world]
  have hden : 0 < 8 * Real.sqrt 2 * Real.pi ^ 2 := by positivity
  have h8 : 8 * Real.sqrt 2 * Real.pi ^ 2 = 8 * (Real.sqrt 2 * Real.pi ^ 2) := by ring
  unfold deltaRhoTopLow veltmanDeltaRho
  rw [hG, ht, Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ hden, h8]; norm_num; linarith
  · rw [div_le_iff₀ hden, h8]; norm_num; linarith

/-- **With `m_t` one standard deviation low, the resummed solution is inside the band.** At
    `m_t = 172.28 GeV` the resummed equation has a solution in `(80.49, 80.50) GeV` (central
    `80.4987`, a numerical estimate), and every physical-branch solution lies there. The linear
    insertion at the same `m_t` has no solution in the band (`truncation_misses_band_robust`,
    since `Δρ ≥ 0.0093 ≥ 0.0091`). -/
theorem resummed_enters_band_at_mt_minus_sigma :
    (∃ m ∈ Set.Ioo (8049 / 100 : ℝ) (805 / 10),
        deltaR m = deltaRResummed deltaAlpha deltaRhoTopLow m) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaRResummed deltaAlpha deltaRhoTopLow m →
        m ∈ Set.Ioo (8049 / 100 : ℝ) (805 / 10)) := by
  simp only [deltaRResummed_eq_leading]
  obtain ⟨r1, r2⟩ := deltaRhoTopLow_mem
  have hα := deltaAlpha_eq
  set ρ := (1 - deltaAlpha) * deltaRhoTopLow with hρdef
  have hρ1 : (1 - 59108686 / 1000000000) * (9300 / 1000000) ≤ ρ := by
    rw [hρdef, hα]; exact mul_le_mul_of_nonneg_left r1 (by norm_num)
  have hρ2 : ρ ≤ (1 - 59108686 / 1000000000) * (9301 / 1000000) := by
    rw [hρdef, hα]; exact mul_le_mul_of_nonneg_left r2 (by norm_num)
  norm_num at hρ1 hρ2
  have hρ0 : 0 ≤ ρ := by linarith
  have d8049 := deltaR_mem_of (m := 8049 / 100) (lo := 2874 / 100000) (hi := 2875 / 100000)
    (by norm_num) (by norm_num) (by norm_num)
  have c8049 : cosSqOverSinSq (8049 / 100) ∈ Set.Icc (35274 / 10000 : ℝ) (35275 / 10000) := by
    rw [cosSqOverSinSq, zMass_eq, Set.mem_Icc]; constructor <;> norm_num
  have g1 : 0 < truncationGap deltaAlpha ρ (8049 / 100) := by
    have hc : 35274 / 10000 * ρ ≤ cosSqOverSinSq (8049 / 100) * ρ :=
      mul_le_mul_of_nonneg_right c8049.1 hρ0
    rw [truncationGap_eq, hα]; linarith [d8049.1]
  have g2 : truncationGap deltaAlpha ρ (805 / 10) < 0 := by
    have hc : cosSqOverSinSq (805 / 10) * ρ ≤ 35315 / 10000 * ρ :=
      mul_le_mul_of_nonneg_right cosSqOverSinSq_at_805.2 hρ0
    rw [truncationGap_eq, hα]; linarith [deltaR_at_805.2]
  have h8049U : (8049 / 100 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 8049 / 100) (by norm_num) (by norm_num)).2.2⟩
  have h805U : (805 / 10 : ℝ) ∈ upperBranch :=
    ⟨by norm_num, (mem_physicalBranch (m := 805 / 10) (by norm_num) (by norm_num)).2.2⟩
  exact truncation_roots_between (by rw [hα]; norm_num) hρ0 (by linarith) h8049U h805U
    (by norm_num) g1 g2

/-- **The linear insertion at the same `m_t − σ` still misses the band**: the convention, not
    the input, decides the verdict at that point of the input range. -/
theorem linear_misses_band_at_mt_minus_sigma :
    ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaRLeading deltaAlpha deltaRhoTopLow m < deltaR m :=
  truncation_misses_band_robust (by rw [deltaAlpha_eq]; norm_num)
    (by linarith [deltaRhoTopLow_mem.1])

/-! ## Summary -/

/-- **The verdict in one statement.** On the physical branch the band `[80.2, 80.5] GeV`
    is exactly the `Δr` window `[Δr(80.5), Δr(80.2)]`; tree level with `α(0)` lands
    above it, tree level with the on-shell `α(M_Z)` below it; the one-loop truncation
    `Δα − (c²/s²)Δρ_top`, inserted linearly, is self-consistent nowhere in the band and has
    a solution within 50 MeV above it; with the first QCD correction on `Δρ_top` (at
    `α_s(M_Z) = 0.1180`) the truncation has a solution inside the band. The last two
    conjuncts record the convention dependence: the resummed form
    `(1 − Δα)(1 + (c²/s²)Δρ_top)` has its solution within 10 MeV above the band, and with
    `m_t` one standard deviation low it has a solution inside the band. -/
theorem w_mass_radiative_window_verdict :
    (∀ m ∈ physicalBranch zMass, m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10) ↔
      deltaR m ∈ Set.Icc (deltaR (805 / 10)) (deltaR (802 / 10))) ∧
    deltaR (805 / 10) ∈ Set.Icc (28130 / 1000000 : ℝ) (28131 / 1000000) ∧
    deltaR (802 / 10) ∈ Set.Icc (45912 / 1000000 : ℝ) (45913 / 1000000) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = 0 → 805 / 10 < m) ∧
    (∀ m ∈ physicalBranch zMass, deltaR m = deltaAlpha → m < 802 / 10) ∧
    (∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10), deltaRLeading deltaAlpha deltaRhoTop m < deltaR m) ∧
    (∃ m ∈ Set.Ioo (805 / 10 : ℝ) (8055 / 100), deltaR m = deltaRLeading deltaAlpha deltaRhoTop m) ∧
    (∃ m ∈ Set.Ioo (804 / 10 : ℝ) (805 / 10),
      deltaR m = deltaRLeading deltaAlpha (deltaRhoTop * qcdRhoFactor (alpha_s_mz.value : ℝ)) m) ∧
    (∃ m ∈ Set.Ioo (805 / 10 : ℝ) (8051 / 100), deltaR m = deltaRResummed deltaAlpha deltaRhoTop m) ∧
    (∃ m ∈ Set.Ioo (8049 / 100 : ℝ) (805 / 10),
      deltaR m = deltaRResummed deltaAlpha deltaRhoTopLow m) :=
  ⟨fun _ hm => band_iff_deltaR_window hm,
   deltaR_at_805,
   deltaR_at_802,
   fun m hm h0 => by linarith [(tree_level_alpha0.2 m hm h0).1],
   fun m hm h0 => by linarith [(tree_level_alphaMZ.2 m hm h0).2],
   truncation_misses_band,
   truncation_root.1,
   qcd_dressed_truncation_at_alpha_s_mz,
   resummed_truncation_root.1,
   resummed_enters_band_at_mt_minus_sigma.1⟩

/-! ## Checks -/

#check @deltaRAt_strictAntiOn
#check @band_iff_deltaR_window
#check tree_level_alpha0
#check tree_level_alphaMZ
#check @tree_level_band_iff_coupling_window
#check deltaRhoTop_mem
#check @truncation_misses_band_robust
#check truncation_root
#check remainder_at_cms
#check w_mass_radiative_window_verdict
#check @qcd_dressed_truncation_enters_band
#check truncation_root_unique
#check @deltaRResummed_eq_leading
#check resummed_truncation_root
#check resummed_box_not_robust
#check resummed_enters_band_at_mt_minus_sigma

/-- Concrete instance of the identity behind the convention dependence: at the cited inputs
    the resummed form is the linear form with `Δρ_top` replaced by `(1 − Δα)Δρ_top`, and that
    effective `Δρ` is below the robust box's floor `0.0091`. -/
example : (1 - deltaAlpha) * deltaRhoTop < 91 / 10000 := by
  rw [deltaAlpha_eq]; nlinarith [deltaRhoTop_mem.2]

/-- Concrete instance: the CMS 2024 mass is in the band, so its `Δr` is in the window. -/
example : deltaR (w_boson_mass_cms.value : ℝ) ∈ Set.Icc (deltaR (805 / 10)) (deltaR (802 / 10)) := by
  have h : (w_boson_mass_cms.value : ℝ) = 803602 / 10000 := by norm_num [w_boson_mass_cms]
  rw [h]
  exact (band_iff_deltaR_window (mem_physicalBranch (by norm_num) (by norm_num))).1
    ⟨by norm_num, by norm_num⟩

/-- Concrete instance: the CDF II 2022 mass `80.4335 GeV` is also in the band; the band
    alone does not separate CMS from CDF. -/
example : deltaR (w_boson_mass_cdf.value : ℝ) ∈ Set.Icc (deltaR (805 / 10)) (deltaR (802 / 10)) := by
  have h : (w_boson_mass_cdf.value : ℝ) = 804335 / 10000 := by norm_num [w_boson_mass_cdf]
  rw [h]
  exact (band_iff_deltaR_window (mem_physicalBranch (by norm_num) (by norm_num))).1
    ⟨by norm_num, by norm_num⟩

/-- Concrete instance of the coupling window: the tree-level solution with `α(0)` is not
    in the band, because `137.036` is above `133.182`. -/
example (m : ℝ) (hm : m ∈ physicalBranch zMass) (h0 : deltaR m = 0) :
    m ∉ Set.Icc (802 / 10 : ℝ) (805 / 10) := by
  have htree : deltaRAt (1 / (alpha_inverse_codata2022.value : ℝ)) fermiConstant_GeVm2 zMass m = 0 :=
    h0
  intro hband
  have ha : (0 : ℝ) < alpha_inverse_codata2022.value := by rw [alphaInv_eq]; norm_num
  have hw := ((tree_level_band_iff_coupling_window ha hm htree).1 hband).2
  have := coupling_window_numeric.2.2
  have := couplings_outside_window.1
  linarith

/-- Concrete instance of the robust theorem at a different box point: `Δα_had` at KNT's
    `+1σ` (`Δα = 0.0592197`) and `m_t` at `−3σ` (`Δρ ≥ 0.0091`). -/
example : ∀ m ∈ Set.Icc (802 / 10 : ℝ) (805 / 10),
    deltaRLeading (592197 / 10000000) (91 / 10000) m < deltaR m :=
  truncation_misses_band_robust (by norm_num) le_rfl

assert_pure_kernel onShellFactor_pos
assert_pure_kernel deltaRAt_strictAntiOn
assert_pure_kernel zMass_eq
assert_pure_kernel alphaInv_eq
assert_pure_kernel deltaR_eq
assert_pure_kernel sqrt_two_bracket
assert_pure_kernel sirlinScale_bracket
assert_pure_kernel sirlinScale_pos
assert_pure_kernel deltaR_mem_of
assert_pure_kernel zMass_pos
assert_pure_kernel deltaR_strictAntiOn
assert_pure_kernel mem_physicalBranch
assert_pure_kernel deltaR_not_antitone_below_branch
assert_pure_kernel deltaR_not_strictAntiOn_without_floor
assert_pure_kernel deltaR_at_802
assert_pure_kernel deltaR_at_805
assert_pure_kernel deltaR_at_cms
assert_pure_kernel band_iff_deltaR_window
assert_pure_kernel band_deltaR_window_numeric
assert_pure_kernel scout_edge_excludes_band_point
assert_pure_kernel deltaR_continuousOn
assert_pure_kernel tree_level_alpha0
assert_pure_kernel deltaAlpha_eq
assert_pure_kernel alphaMZ_inverse_vs_KNT
assert_pure_kernel deltaRAt_effective
assert_pure_kernel tree_relation_iff
assert_pure_kernel deltaRAt_alphaMZ_eq_zero_iff
assert_pure_kernel tree_level_alphaMZ
assert_pure_kernel tree_level_band_iff_coupling_window
assert_pure_kernel coupling_window_numeric
assert_pure_kernel couplings_outside_window
assert_pure_kernel deltaRhoTop_mem
assert_pure_kernel truncationGap_sub
assert_pure_kernel truncationGap_strictAntiOn
assert_pure_kernel cosSqOverSinSq_at_802
assert_pure_kernel cosSqOverSinSq_at_805
assert_pure_kernel cosSqOverSinSq_at_8055
assert_pure_kernel cosSqOverSinSq_at_cms
assert_pure_kernel one_sub_ratio_pos
assert_pure_kernel cosSqOverSinSq_nonneg
assert_pure_kernel cosSqOverSinSq_ge_three
assert_pure_kernel truncationGap_eq
assert_pure_kernel truncation_misses_band_robust
assert_pure_kernel truncation_misses_band
assert_pure_kernel truncation_box_is_load_bearing
assert_pure_kernel truncationGap_continuousOn
assert_pure_kernel upperBranch_subset
assert_pure_kernel truncation_roots_between
assert_pure_kernel truncation_root
assert_pure_kernel band_unreachable_without_remainder
assert_pure_kernel qcdRhoCoeff_mem
assert_pure_kernel qcd_dressed_truncation_enters_band
assert_pure_kernel qcd_dressed_truncation_at_alpha_s_mz
assert_pure_kernel remainder_at_cms
assert_pure_kernel remainder_across_band
assert_pure_kernel deltaR_eq_const_existsUnique
assert_pure_kernel tree_level_alpha0_unique
assert_pure_kernel tree_level_alphaMZ_unique
assert_pure_kernel truncation_existsUnique_of_located
assert_pure_kernel truncation_root_unique
assert_pure_kernel qcd_dressed_truncation_unique
assert_pure_kernel deltaRResummed_eq_add
assert_pure_kernel deltaRResummed_eq_leading
assert_pure_kernel resummed_truncation_root
assert_pure_kernel resummed_truncation_root_unique
assert_pure_kernel resummed_box_not_robust
assert_pure_kernel deltaRhoTopLow_mem
assert_pure_kernel resummed_enters_band_at_mt_minus_sigma
assert_pure_kernel linear_misses_band_at_mt_minus_sigma
assert_pure_kernel w_mass_radiative_window_verdict

end PhysProof.WMassRadiativeWindow

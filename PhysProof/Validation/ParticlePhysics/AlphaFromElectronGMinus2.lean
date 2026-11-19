/- @dashboard
id: alpha_from_electron_g_minus_2
label: Fine-structure constant from the measured electron g-2, loop by loop
phase: 10
difficulty: medium
blocks:
blockedBy: qed_three_loop_closed_form, qed_two_loop_closed_form, electron_gminus2_test
desc: Solves the truncated QED series a_e = c₀ + x/2 + c₂x² + c₃x³ + c₄x⁴ + c₅x⁵ for x = α/π, with a_e anywhere in the 1σ interval of the Fan et al. 2023 measurement. Under coefficient bounds the module states (|c₂| ≤ 1, |c₃| ≤ 2, |c₄| ≤ 2, |c₅| ≤ 10) the series is strictly increasing on [0, 1/100], so each such a_e has exactly one root there (intermediate value theorem plus monotonicity), and the kernel brackets α⁻¹ = 1/(πx) for every a_e in the interval. Schwinger's term alone gives (137.2436888, 137.2436890), outside [137.03, 137.04]. Two loops give (137.0342530, 137.0342532). Three loops give (137.0360051, 137.0360052), more than 5.9×10⁻⁶ above CODATA 2022's 1σ interval. Adding the cited four-loop (Laporta 2017), five-loop, mass-dependent, hadronic and electroweak terms (Aoyama, Kinoshita and Nio 2019) gives (137.03599914, 137.03599919), which excludes CODATA 2018's 1σ interval and overlaps CODATA 2022's. Two-loop and three-loop coefficients enter as their closed forms (Petermann–Sommerfield, Laporta–Remiddi); the higher-order and non-QED terms are cited numbers.
relevance: One of the three most precise determinations of the fine-structure constant (with the rubidium and caesium atom-recoil measurements) is the root of a fifth-degree polynomial in α/π; the kernel brackets that root and shows which terms decide where it lands.
ref: Fan et al., PRL 130, 071801 (2023); Aoyama, Kinoshita and Nio, Atoms 7, 28 (2019); Laporta, Phys. Lett. B 772, 232 (2017)
-/

/- NARRATIVE
The electron's anomalous magnetic moment is predicted by QED as a power series in
x = α/π: a_e = x/2 − 0.3285x² + 1.1812x³ − 1.9122x⁴ + 6.737x⁵ + (small terms from the
muon, the tau, hadrons and the weak force). Read backwards, the 2023 measurement of
a_e fixes α. This module solves the series for x inside the kernel. It proves once,
for any coefficients in stated bounds, that the series rises strictly on [0, 1/100];
the intermediate value theorem then gives exactly one root there. Each α⁻¹ window is
two exact evaluations of the series at rational points, one each side of the root,
over the whole 1σ range of the measurement. Truncating after one, two, three loops
gives three different windows; the series with the cited four- and five-loop,
mass-dependent and hadronic terms overlaps CODATA 2022 (at the lower edge of the
measurement's 1σ interval), and dropping any one of those four pieces (the mass-dependent
terms as a group, or the muon terms alone) moves the root off it again. The tau terms and
the electroweak term are too small to change that verdict.
-/

/- PLAIN
The strength of electromagnetism, the fine-structure constant, is read off from how
strongly an electron's spin responds to a magnetic field. Quantum electrodynamics gives
that response as a sum of ever-smaller corrections. Running the sum backwards from the
measured response gives the constant. Stopping after the first correction gives the
wrong answer in the fourth digit. Each further correction moves the answer. With the
four- and five-loop corrections, the loops of the heavier muon and the hadronic
contribution all included, the answer overlaps the official 2022 value, and leaving out
any one of them moves it off. The tau loops and the weak-force contribution are too small
to matter at this precision.
confidence: 80
breaks: The four- and five-loop numbers and the hadronic and weak contributions are copied from the literature; the kernel checks the arithmetic of the inversion, not those calculations. The official 2022 value itself used this same measurement, so agreeing with it is a consistency check, not an independent test.
-/

import PhysProof.Validation.ParticlePhysics.QEDThreeLoopClosedForm
import PhysProof.Util.AssertPureKernel
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Complex.ExponentialBounds

/-! # α⁻¹ from the measured electron g−2, by inverting the QED series

One-line answer: for every `a` in the 1σ interval of the Fan et al. 2023 measurement
`a_e = 0.00115965218059(13)` and for each coefficient set used here, the equation
`a = c₀ + x/2 + c₂x² + c₃x³ + c₄x⁴ + c₅x⁵` has exactly one root `x = α/π` in `(0, 1/100)`,
and the kernel brackets `α⁻¹ = 1/(πx)`:

| series                                   | proved window for `1/(πx)`    |
|------------------------------------------|-------------------------------|
| one loop (Schwinger)                     | `(137.2436888, 137.2436890)`  |
| two loops (Petermann–Sommerfield)        | `(137.0342530, 137.0342532)`  |
| three loops (Laporta–Remiddi)            | `(137.0360051, 137.0360052)`  |
| full (cited 4-, 5-loop, mass, had, EW)   | `(137.03599914, 137.03599919)`|

The one-loop root lies outside `[137.03, 137.04]`; the three-loop root lies more than
`5.9×10⁻⁶` above the CODATA 2022 1σ interval `[137.035999156, 137.035999198]`; the full
root lies above the CODATA 2018 1σ interval `[137.035999063, 137.035999105]` for every `a`
in the 1σ interval, and lies inside CODATA 2022's interval at the lower edge of the `a`
interval (it falls below it at the upper edge).

## Main definitions

* `aeSeries c₀ c₂ c₃ c₄ c₅ x` — `c₀ + x/2 + c₂x² + c₃x³ + c₄x⁴ + c₅x⁵`.
* `twoLoopSeries`, `threeLoopSeries` — the series with `c₂ = petermannSommerfield` and
  `c₃ = laportaRemiddi` (the in-tree closed forms), all other coefficients `0`.
* `fullSeries` — `c₀` = hadronic + electroweak, `c₂` = closed form + mass-dependent,
  `c₃` = closed form + mass-dependent, `c₄` = Laporta's four-loop number + mass-dependent,
  `c₅` = the AKN 2019 five-loop number + mass-dependent. `fullSeriesVolkov` swaps in
  Volkov's five-loop number.
* Cited numbers (each a `noncomputable def` of an exact decimal): `fourLoopLaporta2017`,
  `fiveLoopAKN2019`, `fiveLoopVolkov2024`, `massDependent4`, `massDependent6`,
  `massDependent8`, `massDependent10`, `hadronicAKN2019`, `electroweakAKN2019`, and the
  electron–muon parts `muonMassDependent4`, `muonMassDependent6`, `muonMassDependent8`
  (used only by the muon and tau controls).

## Main results

* `aeSeries_strictMonoOn` — `|c₂| ≤ 1`, `|c₃| ≤ 2`, `|c₄| ≤ 2`, `|c₅| ≤ 10` imply the series is
  strictly increasing on `[0, 1/100]`, for every `c₀`.
* `aeSeries_existsUnique_root` — with those bounds and `c₀ < a < c₀ + 0.0048`, exactly one
  root in `(0, 1/100)`.
* `aeSeries_root_inv_lt`, `aeSeries_root_lt_inv` — a rational evaluation point on each
  side of the root brackets `1/(πx)`, through Mathlib's 20-digit `π` bounds.
* `petermannSommerfield_bracket_tight` — `A₁⁽⁴⁾ ∈ (−0.3284789665, −0.3284789648)`, from the
  in-tree 20-term `ζ(3)` bracket and Mathlib's `ln 2` to `10⁻¹⁰`.
* `schwinger_only_misses`, `two_loop_root`, `three_loop_root`, `full_root` — the four
  windows above, each with existence and uniqueness of the root, for every `a` in
  `electron_ae_measured.interval`.
* `full_root_overlaps_codata2022`, `full_root_at_lower_edge`,
  `full_root_at_upper_edge_below_codata2022` — the overlap with CODATA 2022 and its limit.
* `full_root_volkov`, `full_root_volkov_at_lower_edge`,
  `full_root_volkov_overlaps_codata2022` — the same conclusions with Volkov's five-loop
  number.
* `akn2019_inversion_reproduced` — at the Harvard 2008 value `a_e = 0.00115965218073`, the
  root lies in `(137.0359991485, 137.0359991510)`, around the published
  `α⁻¹(a_e) = 137.0359991496` of AKN 2019, eq. (17): a check on the transcription.
* Controls: `without_four_loop_misses_codata2022`, `without_five_loop_misses_codata2022`,
  `without_hadronic_misses_codata2022`, `without_mass_dependent_misses_codata2022`,
  `without_muon_misses_codata2022` (each piece is needed, dropped one at a time),
  `without_tau_at_lower_edge`, `without_tau_still_overlaps_codata2022`,
  `without_electroweak_at_lower_edge`, `without_electroweak_still_overlaps_codata2022`
  (the tau terms and the electroweak term are not resolved at 1σ: at the lower edge of the
  measurement interval the root, unique in `(0, 1/100)`, stays inside CODATA 2022),
  `aeSeries_not_strictMonoOn_of_large_c2` (a coefficient bound is needed), and
  `twoLoopSeries_second_root` (the domain `(0, 1/100)` is needed for uniqueness).

## Where it breaks

* Cited, not derived: that `petermannSommerfield` and `laportaRemiddi` are the two- and
  three-loop QED coefficients (their modules evaluate the closed forms, not the Feynman
  diagrams); the four-loop number (Laporta, PLB 772, 232 (2017), truncated to 12
  decimals of its 1100 known digits); and the five-loop, mass-dependent, hadronic and
  electroweak numbers (Aoyama, Kinoshita and Nio, Atoms 7, 28 (2019), Table 1, eq. (8) and
  Table 2). They are transcribed central values; their quoted uncertainties are not carried.
  By external evaluation, the five-loop uncertainty `±0.159` moves the root by about
  `±1.3×10⁻⁹` and the hadronic uncertainty `±0.012×10⁻¹²` by about `±1.4×10⁻⁹`.
* The five-loop coefficient: AKN's 2019 value `6.737(159)` was about `5σ` from Volkov's
  `5.891(61)` (arXiv:2404.00649). Aoyama and Nio, with Hayakawa and Hirayama (Phys. Rev. D
  111, L031902 (2025), arXiv:2412.06473), later traced the gap to 98 of their Set V
  integrals, recomputed them, and revised Set V from AKN 2019's `7.668(159)` to
  `6.800(128)`, consistent with Volkov. That paper states no new total; putting its Set V into AKN's
  total gives about `5.87` (arithmetic here), which moves the root by about `−2×10⁻¹⁰`
  from the Volkov-based one (external evaluation). `full_root_volkov` is therefore the
  variant closer to the revised five-loop value. The AKN 2019 series stays the headline
  because `akn2019_inversion_reproduced` checks the transcription against that paper.
  Switching from AKN's to Volkov's number moves the root by about `−6.8×10⁻⁹`; the
  CODATA 2022 overlap and the CODATA 2018 exclusion hold with either value
  (`full_root_volkov`, `full_root_volkov_at_lower_edge`). CODATA 2022 itself adopted
  `6.08(16)`, a combination of AKN 2019 and Volkov 2019 with an expansion factor `2.1`
  (CODATA 2022, eq. (81)); that value is not run here.
* The tenth-order tau and muon–tau mass-dependent terms, listed as `O(10⁻⁵)` by AKN, are
  omitted (at most about `10⁻¹⁸` in `a_e`). The hadronic and electroweak terms enter as
  fixed numbers, not as functions of `α`.
* Circularity: the CODATA 2022 adjustment takes the Fan 2023 `a_e` as an input datum
  (entry D1, superseding Hanneke et al. 2008), and `a_e` is one of its three most accurate
  determinations of `α`. The overlap with CODATA 2022 is therefore a consistency check, not
  an independent test. CODATA 2018 predates that measurement.
* Only the measurement's 1σ interval is propagated; theory uncertainties are not combined
  with it. The root is selected by the domain `(0, 1/100)`: the two-loop polynomial has a
  second root in `[1, 2]` (`twoLoopSeries_second_root`).
* The quoted root values in docstrings (for example `137.0359991663` at the central `a_e`,
  next to Fan et al.'s `137.035999166(15)`) come from external 50-digit evaluation; the
  theorems prove only the stated windows.

Provenance: session 1062, task `claude-alpha-inverse-from-electron-g2-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.AlphaFromElectronG2

open PhysProof.QEDTwoLoop PhysProof.QEDThreeLoop

/-! ## The truncated series and the existence and uniqueness of its root -/

/-- The QED series for the electron anomalous magnetic moment, truncated at five loops, in
the expansion parameter `x = α/π`: `c₀ + x/2 + c₂x² + c₃x³ + c₄x⁴ + c₅x⁵`. The one-loop
coefficient `1/2` (Schwinger) is built in; `c₀` collects terms treated as independent of
`α`. -/
noncomputable def aeSeries (c0 c2 c3 c4 c5 x : ℝ) : ℝ :=
  c0 + x / 2 + c2 * x ^ 2 + c3 * x ^ 3 + c4 * x ^ 4 + c5 * x ^ 5

/-- For `x, y ∈ [0, 1/100]`, `xⁱyʲ ≤ (1/100)^(i+j)`. -/
theorem monomial_le_of_mem_Icc {x y : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1 / 100) (hy0 : 0 ≤ y)
    (hy1 : y ≤ 1 / 100) (i j : ℕ) : x ^ i * y ^ j ≤ (1 / 100) ^ (i + j) := by
  rw [pow_add]
  exact mul_le_mul (pow_le_pow_left₀ hx0 hx1 i) (pow_le_pow_left₀ hy0 hy1 j)
    (by positivity) (by positivity)

/-- **Strict monotonicity on the perturbative domain.** If `|c₂| ≤ 1`, `|c₃| ≤ 2`, `|c₄| ≤ 2`
and `|c₅| ≤ 10`, then `aeSeries c₀ c₂ c₃ c₄ c₅` is strictly increasing on `[0, 1/100]`, for
every `c₀`. Proof: `f(y) − f(x) = (y − x)·(1/2 + c₂s₁ + c₃s₂ + c₄s₃ + c₅s₄)` with `s_k` the
complete homogeneous sums of degree `k` in `x, y`, and the second factor is at least
`1/2 − 0.02 − 6×10⁻⁴ − 8×10⁻⁶ − 5×10⁻⁷ > 0`. -/
theorem aeSeries_strictMonoOn {c0 c2 c3 c4 c5 : ℝ} (h2 : |c2| ≤ 1) (h3 : |c3| ≤ 2)
    (h4 : |c4| ≤ 2) (h5 : |c5| ≤ 10) :
    StrictMonoOn (aeSeries c0 c2 c3 c4 c5) (Set.Icc 0 (1 / 100)) := by
  intro x hx y hy hxy
  obtain ⟨hx0, hx1⟩ := hx
  obtain ⟨hy0, hy1⟩ := hy
  rw [abs_le] at h2 h3 h4 h5
  have hfac : aeSeries c0 c2 c3 c4 c5 y - aeSeries c0 c2 c3 c4 c5 x =
      (y - x) * (1 / 2 + c2 * (x + y) + c3 * (x ^ 2 * y ^ 0 + x ^ 1 * y ^ 1 + x ^ 0 * y ^ 2)
        + c4 * (x ^ 3 * y ^ 0 + x ^ 2 * y ^ 1 + x ^ 1 * y ^ 2 + x ^ 0 * y ^ 3)
        + c5 * (x ^ 4 * y ^ 0 + x ^ 3 * y ^ 1 + x ^ 2 * y ^ 2 + x ^ 1 * y ^ 3
          + x ^ 0 * y ^ 4)) := by
    unfold aeSeries; ring
  have m := monomial_le_of_mem_Icc hx0 hx1 hy0 hy1
  have p : ∀ i j : ℕ, 0 ≤ x ^ i * y ^ j := fun i j => by positivity
  have s2n : 0 ≤ x ^ 2 * y ^ 0 + x ^ 1 * y ^ 1 + x ^ 0 * y ^ 2 := by
    linarith [p 2 0, p 1 1, p 0 2]
  have s3n : 0 ≤ x ^ 3 * y ^ 0 + x ^ 2 * y ^ 1 + x ^ 1 * y ^ 2 + x ^ 0 * y ^ 3 := by
    linarith [p 3 0, p 2 1, p 1 2, p 0 3]
  have s4n : 0 ≤ x ^ 4 * y ^ 0 + x ^ 3 * y ^ 1 + x ^ 2 * y ^ 2 + x ^ 1 * y ^ 3
      + x ^ 0 * y ^ 4 := by
    linarith [p 4 0, p 3 1, p 2 2, p 1 3, p 0 4]
  have s2b : x ^ 2 * y ^ 0 + x ^ 1 * y ^ 1 + x ^ 0 * y ^ 2 ≤ 3 / 10 ^ 4 := by
    have := m 2 0; have := m 1 1; have := m 0 2; norm_num at *; linarith
  have s3b : x ^ 3 * y ^ 0 + x ^ 2 * y ^ 1 + x ^ 1 * y ^ 2 + x ^ 0 * y ^ 3 ≤ 4 / 10 ^ 6 := by
    have := m 3 0; have := m 2 1; have := m 1 2; have := m 0 3; norm_num at *; linarith
  have s4b : x ^ 4 * y ^ 0 + x ^ 3 * y ^ 1 + x ^ 2 * y ^ 2 + x ^ 1 * y ^ 3
      + x ^ 0 * y ^ 4 ≤ 5 / 10 ^ 8 := by
    have := m 4 0; have := m 3 1; have := m 2 2; have := m 1 3; have := m 0 4
    norm_num at *; linarith
  have hF : 0 < 1 / 2 + c2 * (x + y) + c3 * (x ^ 2 * y ^ 0 + x ^ 1 * y ^ 1 + x ^ 0 * y ^ 2)
        + c4 * (x ^ 3 * y ^ 0 + x ^ 2 * y ^ 1 + x ^ 1 * y ^ 2 + x ^ 0 * y ^ 3)
        + c5 * (x ^ 4 * y ^ 0 + x ^ 3 * y ^ 1 + x ^ 2 * y ^ 2 + x ^ 1 * y ^ 3
          + x ^ 0 * y ^ 4) := by
    have e1 := mul_nonneg (by linarith : (0 : ℝ) ≤ c2 + 1) (by linarith : (0 : ℝ) ≤ x + y)
    have e2 := mul_nonneg (by linarith : (0 : ℝ) ≤ c3 + 2) s2n
    have e3 := mul_nonneg (by linarith : (0 : ℝ) ≤ c4 + 2) s3n
    have e4 := mul_nonneg (by linarith : (0 : ℝ) ≤ c5 + 10) s4n
    nlinarith
  have := mul_pos (sub_pos.mpr hxy) hF
  linarith

/-- **Existence and uniqueness of the perturbative root.** Under the coefficient bounds of
`aeSeries_strictMonoOn`, if `c₀ < a < c₀ + 0.0048` then `aeSeries c₀ c₂ c₃ c₄ c₅ x = a` has
exactly one solution `x ∈ (0, 1/100)`. Existence: `f(0) = c₀ < a` and
`f(1/100) > c₀ + 0.0048 > a`, so the intermediate value theorem gives a root in
`[0, 1/100]`, not at either end. Uniqueness: strict monotonicity. -/
theorem aeSeries_existsUnique_root {c0 c2 c3 c4 c5 a : ℝ} (h2 : |c2| ≤ 1) (h3 : |c3| ≤ 2)
    (h4 : |c4| ≤ 2) (h5 : |c5| ≤ 10) (ha0 : c0 < a) (ha1 : a < c0 + 48 / 10000) :
    ∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ aeSeries c0 c2 c3 c4 c5 x = a := by
  have hmono := aeSeries_strictMonoOn (c0 := c0) h2 h3 h4 h5
  have hc : Continuous fun x : ℝ => c0 + x / 2 + c2 * x ^ 2 + c3 * x ^ 3 + c4 * x ^ 4
      + c5 * x ^ 5 := by fun_prop
  have hcont : ContinuousOn (aeSeries c0 c2 c3 c4 c5) (Set.Icc 0 (1 / 100)) :=
    hc.continuousOn
  have hf0 : aeSeries c0 c2 c3 c4 c5 0 = c0 := by unfold aeSeries; ring
  rw [abs_le] at h2 h3 h4 h5
  have hf1 : c0 + 48 / 10000 < aeSeries c0 c2 c3 c4 c5 (1 / 100) := by
    unfold aeSeries
    linarith [h2.1, h3.1, h4.1, h5.1]
  have hmem : a ∈ Set.Icc (aeSeries c0 c2 c3 c4 c5 0) (aeSeries c0 c2 c3 c4 c5 (1 / 100)) :=
    ⟨by rw [hf0]; exact ha0.le, by linarith⟩
  obtain ⟨x, hxI, hfx⟩ := intermediate_value_Icc (by norm_num : (0 : ℝ) ≤ 1 / 100) hcont hmem
  have hx0 : x ≠ 0 := by
    rintro rfl
    rw [hf0] at hfx
    linarith
  have hx1 : x ≠ 1 / 100 := by
    rintro rfl
    linarith
  refine ⟨x, ⟨⟨lt_of_le_of_ne hxI.1 (Ne.symm hx0), lt_of_le_of_ne hxI.2 hx1⟩, hfx⟩, ?_⟩
  rintro y ⟨hy, hfy⟩
  exact hmono.injOn ⟨hy.1.le, hy.2.le⟩ hxI (hfy.trans hfx.symm)

/-! ## From the root `x = α/π` to `α⁻¹ = 1/(πx)` -/

/-- If `0 < r < x` and `1 < π₋·r·U` with `π₋ = 3.14159265358979323846` (Mathlib's 20-digit
lower bound), then `1/(πx) < U`. -/
theorem inv_pi_mul_lt {r x U : ℝ} (hr : 0 < r) (hrx : r < x)
    (hU : 1 < 314159265358979323846 / 10 ^ 20 * r * U) : 1 / (Real.pi * x) < U := by
  have hπ : (314159265358979323846 / 10 ^ 20 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    norm_num at this ⊢
    linarith
  have hx : 0 < x := hr.trans hrx
  have hU0 : 0 < U := by
    by_contra h
    have : 314159265358979323846 / 10 ^ 20 * r * U ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (by positivity) (not_lt.mp h)
    linarith
  rw [div_lt_iff₀ (by positivity)]
  have h1 : 314159265358979323846 / 10 ^ 20 * r < Real.pi * x :=
    mul_lt_mul'' hπ hrx (by norm_num) hr.le
  have h2 := mul_lt_mul_of_pos_left h1 hU0
  linarith

/-- If `0 < x < r`, `0 < L` and `π₊·r·L < 1` with `π₊ = 3.14159265358979323847` (Mathlib's
20-digit upper bound), then `L < 1/(πx)`. -/
theorem lt_inv_pi_mul {r x L : ℝ} (hx : 0 < x) (hxr : x < r) (hL0 : 0 < L)
    (hL : 314159265358979323847 / 10 ^ 20 * r * L < 1) : L < 1 / (Real.pi * x) := by
  have hπ : Real.pi < 314159265358979323847 / 10 ^ 20 := by
    have := Real.pi_lt_d20
    norm_num at this ⊢
    linarith
  rw [lt_div_iff₀ (by positivity)]
  have h1 : Real.pi * x < 314159265358979323847 / 10 ^ 20 * r :=
    mul_lt_mul'' hπ hxr Real.pi_pos.le hx.le
  have h2 := mul_lt_mul_of_pos_left h1 hL0
  linarith

/-- **Upper bound on `α⁻¹` from one evaluation.** If `0 < rL ≤ 1/100`, the series at `rL` is
below `aL`, and `1 < π₋·rL·U`, then for every `a ≥ aL` every root `x ∈ (0, 1/100)` of
`f(x) = a` has `1/(πx) < U` (the root lies above `rL` by monotonicity). -/
theorem aeSeries_root_inv_lt {c0 c2 c3 c4 c5 aL rL U : ℝ} (h2 : |c2| ≤ 1) (h3 : |c3| ≤ 2)
    (h4 : |c4| ≤ 2) (h5 : |c5| ≤ 10) (hrL0 : 0 < rL) (hrL1 : rL ≤ 1 / 100)
    (hfL : aeSeries c0 c2 c3 c4 c5 rL < aL)
    (hU : 1 < 314159265358979323846 / 10 ^ 20 * rL * U)
    {a x : ℝ} (ha : aL ≤ a) (hx : x ∈ Set.Ioo (0 : ℝ) (1 / 100))
    (hfx : aeSeries c0 c2 c3 c4 c5 x = a) : 1 / (Real.pi * x) < U := by
  have hrx : rL < x :=
    ((aeSeries_strictMonoOn h2 h3 h4 h5).lt_iff_lt ⟨hrL0.le, hrL1⟩ ⟨hx.1.le, hx.2.le⟩).mp
      (by rw [hfx]; linarith)
  exact inv_pi_mul_lt hrL0 hrx hU

/-- **Lower bound on `α⁻¹` from one evaluation.** If `0 ≤ rH ≤ 1/100`, the series at `rH` is
above `aH`, `0 < L` and `π₊·rH·L < 1`, then for every `a ≤ aH` every root `x ∈ (0, 1/100)` of
`f(x) = a` has `L < 1/(πx)` (the root lies below `rH` by monotonicity). -/
theorem aeSeries_root_lt_inv {c0 c2 c3 c4 c5 aH rH L : ℝ} (h2 : |c2| ≤ 1) (h3 : |c3| ≤ 2)
    (h4 : |c4| ≤ 2) (h5 : |c5| ≤ 10) (hrH0 : 0 ≤ rH) (hrH1 : rH ≤ 1 / 100)
    (hfH : aH < aeSeries c0 c2 c3 c4 c5 rH) (hL0 : 0 < L)
    (hL : 314159265358979323847 / 10 ^ 20 * rH * L < 1)
    {a x : ℝ} (ha : a ≤ aH) (hx : x ∈ Set.Ioo (0 : ℝ) (1 / 100))
    (hfx : aeSeries c0 c2 c3 c4 c5 x = a) : L < 1 / (Real.pi * x) := by
  have hxr : x < rH :=
    ((aeSeries_strictMonoOn h2 h3 h4 h5).lt_iff_lt ⟨hx.1.le, hx.2.le⟩ ⟨hrH0, hrH1⟩).mp
      (by rw [hfx]; linarith)
  exact lt_inv_pi_mul hx.1 hxr hL0 hL

/-! ## Inputs: the measurement, the CODATA intervals, a tighter two-loop bracket -/

/-- The 1σ interval of the Fan et al. 2023 measurement:
`[0.00115965218046, 0.00115965218072]`. -/
theorem electron_ae_interval_eq :
    electron_ae_measured.interval =
      Set.Icc (115965218046 / 10 ^ 14 : ℝ) (115965218072 / 10 ^ 14) := by
  simp only [Measurement.interval, electron_ae_measured]
  push_cast
  norm_num

/-- The CODATA 2022 1σ interval `[137.035999156, 137.035999198]`. -/
theorem codata2022_interval_eq :
    alpha_inverse_codata2022.interval =
      Set.Icc (137035999156 / 10 ^ 9 : ℝ) (137035999198 / 10 ^ 9) := by
  simp only [Measurement.interval, alpha_inverse_codata2022]
  push_cast
  norm_num

/-- The CODATA 2018 1σ interval `[137.035999063, 137.035999105]`. -/
theorem codata2018_interval_eq :
    alpha_inverse_codata2018.interval =
      Set.Icc (137035999063 / 10 ^ 9 : ℝ) (137035999105 / 10 ^ 9) := by
  simp only [Measurement.interval, alpha_inverse_codata2018]
  push_cast
  norm_num

/-- **A tighter bracket for the Petermann–Sommerfield closed form:**
`−0.3284789665 < A₁⁽⁴⁾ < −0.3284789648` (width `1.7×10⁻⁹`, against `5×10⁻⁸` for the two-loop
module's `petermannSommerfield_bracket`). Inputs: Mathlib's 20-digit `π` bounds,
`Real.log_two_near_10` (`ln 2` to `10⁻¹⁰`) and the three-loop module's 20-term
`aperyConstant_bracket_tight` (`ζ(3)` to `8×10⁻¹⁰`). The full-series windows below need it:
with the wider bracket the root can move by up to `2.2×10⁻⁸` (external evaluation), and the
`full_root` window no longer follows (negative control in the receipt). -/
theorem petermannSommerfield_bracket_tight :
    (-3284789665 / 10 ^ 10 : ℝ) < petermannSommerfield ∧
      petermannSommerfield < -3284789648 / 10 ^ 10 := by
  have hπlo : (3141592653589793 / 10 ^ 15 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    norm_num at this ⊢
    linarith
  have hπhi : Real.pi < 3141592653589794 / 10 ^ 15 := by
    have := Real.pi_lt_d20
    norm_num at this ⊢
    linarith
  have hL := Real.log_two_near_10
  rw [abs_le] at hL
  have hLlo : (693147180457734 / 10 ^ 15 : ℝ) ≤ Real.log 2 := by
    have := hL.1
    norm_num at this ⊢
    linarith
  have hLhi : Real.log 2 ≤ 693147180657735 / 10 ^ 15 := by
    have := hL.2
    norm_num at this ⊢
    linarith
  have hL0 : (0 : ℝ) ≤ Real.log 2 := by linarith
  have hP0 : (0 : ℝ) ≤ Real.pi ^ 2 := by positivity
  have hPlo : (9869604401089357 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 :=
    le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) hπlo.le 2)
  have hPhi : Real.pi ^ 2 ≤ 9869604401089364 / 10 ^ 15 :=
    le_trans (pow_le_pow_left₀ Real.pi_pos.le hπhi.le 2) (by norm_num)
  have hPLlo : (6841088462848330 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 * Real.log 2 :=
    le_trans (by norm_num) (mul_le_mul hPlo hLlo (by norm_num) hP0)
  have hPLhi : Real.pi ^ 2 * Real.log 2 ≤ 6841088464822266 / 10 ^ 15 :=
    le_trans (mul_le_mul hPhi hLhi hL0 (by norm_num)) (by norm_num)
  obtain ⟨hZ3lo, hZ3hi⟩ := aperyConstant_bracket_tight
  unfold petermannSommerfield
  constructor
  · linarith
  · linarith

/-! ## Cited higher-order and non-QED coefficients

Each is an exact decimal transcribed from the source named in its docstring. None is
derived here. -/

/-- Four-loop mass-independent coefficient `A₁⁽⁸⁾ = −1.912245764926…`, Laporta, Phys. Lett. B
772, 232 (2017), abstract (known there to 1100 digits); truncated to 12 decimals. CITED. -/
noncomputable def fourLoopLaporta2017 : ℝ := -1912245764926 / 10 ^ 12

/-- Five-loop mass-independent coefficient `A₁⁽¹⁰⁾ = 6.737(159)`, Aoyama, Kinoshita and Nio,
Atoms 7, 28 (2019), eq. (8). Central value; numerical integration. Its Set V part was
revised in 2025 (see `fiveLoopVolkov2024` and the module header); this 2019 value is kept
because `akn2019_inversion_reproduced` checks the transcription against that paper. CITED. -/
noncomputable def fiveLoopAKN2019 : ℝ := 6737 / 1000

/-- Volkov's five-loop mass-independent coefficient `A₁⁽¹⁰⁾ = 5.891(61)`, arXiv:2404.00649
(2024), abstract. AKN's 2019 value `6.737(159)` was about `5σ` from it; Aoyama, Hayakawa,
Hirayama and Nio (Phys. Rev. D 111, L031902 (2025), arXiv:2412.06473) traced that gap to
98 of their Set V integrals and revised Set V from `7.668(159)` to `6.800(128)`, consistent
with Volkov. This is therefore the variant closer to the revised five-loop value. Central
value. CITED. -/
noncomputable def fiveLoopVolkov2024 : ℝ := 5891 / 1000

/-- Fourth-order mass-dependent coefficients, AKN 2019 Table 1:
`A₂⁽⁴⁾(m_e/m_μ) = 0.519738676(24)×10⁻⁶`, `A₂⁽⁴⁾(m_e/m_τ) = 0.183790(25)×10⁻⁸`. CITED. -/
noncomputable def massDependent4 : ℝ := 519738676 / 10 ^ 15 + 183790 / 10 ^ 14

/-- Sixth-order mass-dependent coefficients, AKN 2019 Table 1:
`A₂⁽⁶⁾(m_e/m_μ) = −0.737394164(24)×10⁻⁵`, `A₂⁽⁶⁾(m_e/m_τ) = −0.658273(79)×10⁻⁷`,
`A₃⁽⁶⁾ = 0.1909(1)×10⁻¹²`. CITED. -/
noncomputable def massDependent6 : ℝ :=
  -737394164 / 10 ^ 14 - 658273 / 10 ^ 13 + 1909 / 10 ^ 16

/-- Eighth-order mass-dependent coefficients, AKN 2019 Table 1:
`A₂⁽⁸⁾(m_e/m_μ) = 0.916197070(37)×10⁻³`, `A₂⁽⁸⁾(m_e/m_τ) = 0.74292(12)×10⁻⁵`,
`A₃⁽⁸⁾ = 0.74687(28)×10⁻⁶`. CITED. -/
noncomputable def massDependent8 : ℝ :=
  916197070 / 10 ^ 12 + 74292 / 10 ^ 10 + 74687 / 10 ^ 11

/-- Tenth-order mass-dependent coefficient, AKN 2019 Table 1:
`A₂⁽¹⁰⁾(m_e/m_μ) = −0.00382(39)`; the tau and mixed terms, listed as `O(10⁻⁵)`, are
omitted. CITED. -/
noncomputable def massDependent10 : ℝ := -382 / 10 ^ 5

/-- Electron–muon part of `massDependent4`: `A₂⁽⁴⁾(m_e/m_μ) = 0.519738676(24)×10⁻⁶`, AKN 2019
Table 1. `massDependent4 − muonMassDependent4` is the tau term `A₂⁽⁴⁾(m_e/m_τ)`. Used only by
the muon and tau controls. CITED. -/
noncomputable def muonMassDependent4 : ℝ := 519738676 / 10 ^ 15

/-- Electron–muon part of `massDependent6`: `A₂⁽⁶⁾(m_e/m_μ) = −0.737394164(24)×10⁻⁵`, AKN 2019
Table 1. `massDependent6 − muonMassDependent6` is the tau term `A₂⁽⁶⁾(m_e/m_τ)` plus the
muon–tau term `A₃⁽⁶⁾`. Used only by the muon and tau controls. CITED. -/
noncomputable def muonMassDependent6 : ℝ := -737394164 / 10 ^ 14

/-- Electron–muon part of `massDependent8`: `A₂⁽⁸⁾(m_e/m_μ) = 0.916197070(37)×10⁻³`, AKN 2019
Table 1. `massDependent8 − muonMassDependent8` is the tau term `A₂⁽⁸⁾(m_e/m_τ)` plus the
muon–tau term `A₃⁽⁸⁾`. Used only by the muon and tau controls. CITED. -/
noncomputable def muonMassDependent8 : ℝ := 916197070 / 10 ^ 12

/-- Hadronic contribution `a_e(hadron) = 1.693(12)×10⁻¹²`, AKN 2019 Table 2 (quoted there
from Jegerlehner). Treated as a constant. CITED. -/
noncomputable def hadronicAKN2019 : ℝ := 1693 / 10 ^ 15

/-- Electroweak contribution `a_e(weak) = 0.03053(23)×10⁻¹²`, AKN 2019 Table 2. Treated as a
constant. CITED. -/
noncomputable def electroweakAKN2019 : ℝ := 3053 / 10 ^ 17

/-- The two-loop truncation `x/2 + A₁⁽⁴⁾x²`, with `A₁⁽⁴⁾` the Petermann–Sommerfield closed
form. -/
noncomputable abbrev twoLoopSeries (x : ℝ) : ℝ := aeSeries 0 petermannSommerfield 0 0 0 x

/-- The three-loop truncation `x/2 + A₁⁽⁴⁾x² + A₁⁽⁶⁾x³`, with the Petermann–Sommerfield and
Laporta–Remiddi closed forms. -/
noncomputable abbrev threeLoopSeries (x : ℝ) : ℝ :=
  aeSeries 0 petermannSommerfield laportaRemiddi 0 0 x

/-- The full series of AKN 2019, eq. (3)–(4): hadronic + electroweak, plus the universal
QED coefficients (closed forms at two and three loops, Laporta at four, AKN at five) each
with its muon and tau mass-dependent terms. -/
noncomputable abbrev fullSeries (x : ℝ) : ℝ :=
  aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
    (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
    (fiveLoopAKN2019 + massDependent10) x

/-- `fullSeries` with Volkov's five-loop coefficient in place of AKN's. -/
noncomputable abbrev fullSeriesVolkov (x : ℝ) : ℝ :=
  aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
    (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
    (fiveLoopVolkov2024 + massDependent10) x

/-- The coefficients of the full series (and of its variants below) satisfy the bounds of
`aeSeries_strictMonoOn`. -/
theorem full_coeff_bounds :
    |petermannSommerfield + massDependent4| ≤ 1 ∧
    |laportaRemiddi + massDependent6| ≤ 2 ∧
    |fourLoopLaporta2017 + massDependent8| ≤ 2 ∧
    |fiveLoopAKN2019 + massDependent10| ≤ 10 ∧
    |fiveLoopVolkov2024 + massDependent10| ≤ 10 ∧
    |massDependent10| ≤ 10 ∧
    |petermannSommerfield| ≤ 1 ∧ |laportaRemiddi| ≤ 2 ∧ |fourLoopLaporta2017| ≤ 2 ∧
    |fiveLoopAKN2019| ≤ 10 := by
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  simp only [massDependent4, massDependent6, massDependent8, massDependent10,
    fourLoopLaporta2017, fiveLoopAKN2019, fiveLoopVolkov2024]
  refine ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩,
    abs_le.mpr ⟨by norm_num, by norm_num⟩, abs_le.mpr ⟨by norm_num, by norm_num⟩,
    abs_le.mpr ⟨by norm_num, by norm_num⟩, abs_le.mpr ⟨by norm_num, by norm_num⟩,
    abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩,
    abs_le.mpr ⟨by norm_num, by norm_num⟩, abs_le.mpr ⟨by norm_num, by norm_num⟩⟩

/-- Unfolds `aeSeries` and every cited coefficient to explicit decimals. -/
local macro "unfold_cited" : tactic =>
  `(tactic| simp only [aeSeries, hadronicAKN2019, electroweakAKN2019, massDependent4,
    massDependent6, massDependent8, massDependent10, fourLoopLaporta2017, fiveLoopAKN2019,
    fiveLoopVolkov2024, muonMassDependent4, muonMassDependent6, muonMassDependent8])

/-! ## Loop by loop: one, two and three loops -/

/-- **Schwinger's term alone misses.** For every `a` in the 1σ interval of the Fan 2023
measurement, `x/2 = a` has the unique root `x = 2a` in `(0, 1/100)`, and
`α⁻¹ = 1/(πx) = 1/(2πa) ∈ (137.2436888, 137.2436890)`, outside `[137.03, 137.04]` (the band of
`alpha_inverse_2022_consistent`). External evaluation: `137.2436888732…137.2436889040`. -/
theorem schwinger_only_misses {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ aeSeries 0 0 0 0 0 x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), aeSeries 0 0 0 0 0 x = a →
      x = 2 * a ∧
      (1372436888 / 10 ^ 7 : ℝ) < 1 / (Real.pi * x) ∧ 1 / (Real.pi * x) < 1372436890 / 10 ^ 7 ∧
      1 / (Real.pi * x) ∉ Set.Icc (13703 / 100 : ℝ) (13704 / 100) := by
  rw [electron_ae_interval_eq] at ha
  have z1 : |(0 : ℝ)| ≤ 1 := by norm_num
  have z2 : |(0 : ℝ)| ≤ 2 := by norm_num
  have z10 : |(0 : ℝ)| ≤ 10 := by norm_num
  refine ⟨aeSeries_existsUnique_root z1 z2 z2 z10 (by linarith [ha.1]) (by linarith [ha.2]),
    fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv z1 z2 z2 z10 (rH := 23193043626774 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 1372436888 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; norm_num) (by norm_num) (by norm_num) ha.2 hx hfx
  have hU := aeSeries_root_inv_lt z1 z2 z2 z10 (rL := 23193043592977 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 1372436890 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; norm_num) (by norm_num) ha.1 hx hfx
  refine ⟨by unfold aeSeries at hfx; linarith, hL, hU, fun h => ?_⟩
  linarith [h.2]

/-- **Two loops land in the band.** For every `a` in the 1σ interval, the two-loop equation
`x/2 + A₁⁽⁴⁾x² = a` (Petermann–Sommerfield closed form) has a unique root in `(0, 1/100)`, and
`α⁻¹ = 1/(πx) ∈ (137.0342530, 137.0342532)`: inside `[137.03, 137.04]`, and more than
`1.7×10⁻³` below the CODATA 2022 1σ interval. External evaluation:
`137.0342530669…137.0342530977`. -/
theorem two_loop_root {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ twoLoopSeries x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), twoLoopSeries x = a →
      (1370342530 / 10 ^ 7 : ℝ) < 1 / (Real.pi * x) ∧ 1 / (Real.pi * x) < 1370342532 / 10 ^ 7 ∧
      1 / (Real.pi * x) ∈ Set.Icc (13703 / 100 : ℝ) (13704 / 100) ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨-, -, -, -, -, -, bA, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  have z2 : |(0 : ℝ)| ≤ 2 := by norm_num
  have z10 : |(0 : ℝ)| ≤ 10 := by norm_num
  refine ⟨aeSeries_existsUnique_root bA z2 z2 z10 (by linarith [ha.1]) (by linarith [ha.2]),
    fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv bA z2 z2 z10 (rH := 23228490630279 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 1370342530 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; linarith) (by norm_num) (by norm_num) ha.2 hx hfx
  have hU := aeSeries_root_inv_lt bA z2 z2 z10 (rL := 23228490596379 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 1370342532 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, ⟨by linarith, by linarith⟩, fun h => by linarith [h.1]⟩

/-- **Three loops overshoot CODATA 2022 by more than `5.9×10⁻⁶`.** For every `a` in the 1σ
interval, the three-loop equation `x/2 + A₁⁽⁴⁾x² + A₁⁽⁶⁾x³ = a` (both closed forms) has a
unique root in `(0, 1/100)`, and `α⁻¹ = 1/(πx) ∈ (137.0360051, 137.0360052)`, which lies more
than `5.9×10⁻⁶` (about `280` CODATA standard deviations) above the CODATA 2022 1σ interval.
External evaluation: `137.0360051560…137.0360051868`. -/
theorem three_loop_root {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ threeLoopSeries x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), threeLoopSeries x = a →
      (1370360051 / 10 ^ 7 : ℝ) < 1 / (Real.pi * x) ∧ 1 / (Real.pi * x) < 1370360052 / 10 ^ 7 ∧
      59 / 10 ^ 7 < 1 / (Real.pi * x) - 137035999198 / 10 ^ 9 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨-, -, -, -, -, -, bA, bB, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  have z2 : |(0 : ℝ)| ≤ 2 := by norm_num
  have z10 : |(0 : ℝ)| ≤ 10 := by norm_num
  refine ⟨aeSeries_existsUnique_root bA bB z2 z10 (by linarith [ha.1]) (by linarith [ha.2]),
    fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv bA bB z2 z10 (rH := 23228193637979 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 1370360051 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; linarith) (by norm_num) (by norm_num) ha.2 hx hfx
  have hU := aeSeries_root_inv_lt bA bB z2 z10 (rL := 23228193621029 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 1370360052 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold aeSeries; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, by linarith, fun h => by linarith [h.2]⟩

/-! ## The full series: the cited higher orders bring the root onto CODATA 2022 -/

/-- `c₀` of the full series: `1.693×10⁻¹² + 0.03053×10⁻¹² = 1.72353×10⁻¹²`. -/
theorem full_c0_eq : hadronicAKN2019 + electroweakAKN2019 = 172353 / 10 ^ 17 := by
  simp only [hadronicAKN2019, electroweakAKN2019]
  norm_num

/-- **The full series: window, and CODATA 2018 excluded.** For every `a` in the 1σ interval,
`fullSeries x = a` has a unique root in `(0, 1/100)`, and
`α⁻¹ = 1/(πx) ∈ (137.03599914, 137.03599919)`, which lies above the CODATA 2018 1σ interval
`[137.035999063, 137.035999105]`. External evaluation: `137.0359991509…137.0359991817`,
`137.0359991663` at the central `a_e` (Fan et al. quote `137.035999166(15)`). The four-loop,
five-loop, mass-dependent, hadronic and electroweak inputs are cited; see the module
header. -/
theorem full_root {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeries x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries x = a →
      (13703599914 / 10 ^ 8 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599919 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2018.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194648224 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 13703599914 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) ha.2 hx hfx
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194639750 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599919 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2018_interval_eq]
  exact ⟨hL, hU, fun h => by linarith [h.2]⟩

/-- **At the lower edge of the measurement interval the full root is inside CODATA 2022.**
At `a = 0.00115965218046`, the unique root has `α⁻¹ = 1/(πx) ∈ (137.035999170, 137.03599919)`,
inside the CODATA 2022 1σ interval `[137.035999156, 137.035999198]`. External evaluation:
`137.0359991817`. -/
theorem full_root_at_lower_edge :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeries x = 115965218046 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries x = 115965218046 / 10 ^ 14 →
      (137035999170 / 10 ^ 9 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599919 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  have ha : (115965218046 / 10 ^ 14 : ℝ) ∈ electron_ae_measured.interval := by
    rw [electron_ae_interval_eq]; constructor <;> norm_num
  obtain ⟨hex, hwin⟩ := full_root ha
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨hex, fun x hx hfx => ?_⟩
  obtain ⟨-, hU, -⟩ := hwin x hx hfx
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194643139 / 10 ^ 16)
    (aH := 115965218046 / 10 ^ 14) (L := 137035999170 / 10 ^ 9) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) le_rfl hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, by linarith, by linarith⟩

/-- **The full root overlaps CODATA 2022:** some `a` in the 1σ interval of the Fan 2023
measurement (the proof uses its lower edge) has a root in `(0, 1/100)` inside the CODATA 2022
1σ interval. Uniqueness of that root and its window are `full_root_at_lower_edge`. This is a
consistency check: CODATA 2022 uses the Fan 2023 `a_e` among its inputs. -/
theorem full_root_overlaps_codata2022 :
    ∃ a ∈ electron_ae_measured.interval, ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      fullSeries x = a ∧ 1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨hex, hwin⟩ := full_root_at_lower_edge
  obtain ⟨x, ⟨hx, hfx⟩, -⟩ := hex
  exact ⟨_, by rw [electron_ae_interval_eq]; constructor <;> norm_num, x, hx, hfx,
    (hwin x hx hfx).2.2⟩

/-- **The overlap is partial.** At the upper edge `a = 0.00115965218072` the unique root has
`α⁻¹ = 1/(πx) < 137.035999156`, below the CODATA 2022 1σ interval. So the 1σ inversion
straddles the lower CODATA 2022 edge; it is not contained in that interval. External
evaluation: `137.0359991509`. -/
theorem full_root_at_upper_edge_below_codata2022 :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeries x = 115965218072 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries x = 115965218072 / 10 ^ 14 →
      1 / (Real.pi * x) < 137035999156 / 10 ^ 9 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  have ha : (115965218072 / 10 ^ 14 : ℝ) ∈ electron_ae_measured.interval := by
    rw [electron_ae_interval_eq]; constructor <;> norm_num
  obtain ⟨hex, -⟩ := full_root ha
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨hex, fun x hx hfx => ?_⟩
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194645513 / 10 ^ 16)
    (aL := 115965218072 / 10 ^ 14) (U := 137035999156 / 10 ^ 9) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) le_rfl hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hU, fun h => by linarith [h.1]⟩

/-- **Transcription check against the source.** AKN 2019, eq. (17), invert their series at the
Harvard 2008 value `a_e = 1159652180.73×10⁻¹²` (their eq. (14)) and publish
`α⁻¹(a_e) = 137.0359991496`. With the coefficients as transcribed here, the unique root at that
`a_e` has `α⁻¹ ∈ (137.0359991485, 137.0359991510)`, which contains the published value. -/
theorem akn2019_inversion_reproduced :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeries x = 115965218073 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries x = 115965218073 / 10 ^ 14 →
      (1370359991485 / 10 ^ 10 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 1370359991510 / 10 ^ 10 := by
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; norm_num)
    (by rw [full_c0_eq]; norm_num), fun x hx hfx => ⟨?_, ?_⟩⟩
  · exact aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194646784 / 10 ^ 16)
      (aH := 115965218073 / 10 ^ 14) (L := 1370359991485 / 10 ^ 10) (by norm_num) (by norm_num)
      (by unfold_cited; linarith) (by norm_num) (by norm_num) le_rfl hx hfx
  · exact aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194646361 / 10 ^ 16)
      (aL := 115965218073 / 10 ^ 14) (U := 1370359991510 / 10 ^ 10) (by norm_num) (by norm_num)
      (by unfold_cited; linarith) (by norm_num) le_rfl hx hfx

/-! ## Robustness: Volkov's five-loop coefficient -/

/-- **With Volkov's five-loop coefficient** (`5.891` instead of AKN's `6.737`), for every `a`
in the 1σ interval the unique root has `α⁻¹ = 1/(πx) ∈ (137.03599913, 137.03599918)`, still
above the CODATA 2018 1σ interval. External evaluation: `137.0359991441…137.0359991749`,
about `6.8×10⁻⁹` below the AKN-based root. -/
theorem full_root_volkov {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeriesVolkov x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeriesVolkov x = a →
      (13703599913 / 10 ^ 8 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599918 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2018.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨b2, b3, b4, -, b5, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194649919 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 13703599913 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) ha.2 hx hfx
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194641445 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599918 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2018_interval_eq]
  exact ⟨hL, hU, fun h => by linarith [h.2]⟩

/-- **With Volkov's five-loop coefficient, at the lower edge of the measurement interval the
root is inside CODATA 2022.** At `a = 0.00115965218046`, `fullSeriesVolkov x = a` has a
unique root in `(0, 1/100)`, and every root there has
`α⁻¹ = 1/(πx) ∈ (137.035999165, 137.03599918)`, inside the CODATA 2022 1σ interval
`[137.035999156, 137.035999198]`. External evaluation: `137.0359991749`. -/
theorem full_root_volkov_at_lower_edge :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧ fullSeriesVolkov x = 115965218046 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeriesVolkov x = 115965218046 / 10 ^ 14 →
      (137035999165 / 10 ^ 9 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599918 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  have ha : (115965218046 / 10 ^ 14 : ℝ) ∈ electron_ae_measured.interval := by
    rw [electron_ae_interval_eq]; constructor <;> norm_num
  obtain ⟨hex, hwin⟩ := full_root_volkov ha
  obtain ⟨b2, b3, b4, -, b5, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨hex, fun x hx hfx => ?_⟩
  obtain ⟨-, hU, -⟩ := hwin x hx hfx
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194643987 / 10 ^ 16)
    (aH := 115965218046 / 10 ^ 14) (L := 137035999165 / 10 ^ 9) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) le_rfl hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, by linarith, by linarith⟩

/-- **With Volkov's five-loop coefficient the root still overlaps CODATA 2022:** some `a` in
the 1σ interval (the proof uses its lower edge) has a root in `(0, 1/100)` inside the CODATA
2022 1σ interval. Uniqueness of that root and its window are
`full_root_volkov_at_lower_edge`. -/
theorem full_root_volkov_overlaps_codata2022 :
    ∃ a ∈ electron_ae_measured.interval, ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      fullSeriesVolkov x = a ∧ 1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨hex, hwin⟩ := full_root_volkov_at_lower_edge
  obtain ⟨x, ⟨hx, hfx⟩, -⟩ := hex
  exact ⟨_, by rw [electron_ae_interval_eq]; constructor <;> norm_num, x, hx, hfx,
    (hwin x hx hfx).2.2⟩

/-! ## Controls: which pieces are load-bearing -/

/-- **Control: the four-loop term is needed.** With Laporta's `A₁⁽⁸⁾` dropped (only the
eighth-order mass-dependent terms kept), for every `a` in the 1σ interval the unique root has
`α⁻¹ = 1/(πx) > 137.0360057`, more than `6.5×10⁻⁶` above the CODATA 2022 1σ interval.
External evaluation: `137.0360057391…137.0360057699`. -/
theorem without_four_loop_misses_codata2022 {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) massDependent8
        (fiveLoopAKN2019 + massDependent10) x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) massDependent8
        (fiveLoopAKN2019 + massDependent10) x = a →
      (1370360057 / 10 ^ 7 : ℝ) < 1 / (Real.pi * x) ∧
      65 / 10 ^ 7 < 1 / (Real.pi * x) - 137035999198 / 10 ^ 9 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨b2, b3, -, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  have b4 : |massDependent8| ≤ 2 := by
    simp only [massDependent8]; rw [abs_le]; constructor <;> norm_num
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228193536276 / 10 ^ 16)
    (aH := 115965218072 / 10 ^ 14) (L := 1370360057 / 10 ^ 7) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) ha.2 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, by linarith, fun h => by linarith [h.2]⟩

/-- **Control: the five-loop term is needed.** With `A₁⁽¹⁰⁾` dropped (only the tenth-order
mass-dependent term kept), for every `a` in the 1σ interval the unique root has
`α⁻¹ = 1/(πx) < 137.03599914`, below the CODATA 2022 1σ interval. External evaluation:
`137.0359990970…137.0359991278`. -/
theorem without_five_loop_misses_codata2022 {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        massDependent10 x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        massDependent10 x = a →
      1 / (Real.pi * x) < 13703599914 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨b2, b3, b4, -, -, b5, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194648225 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599914 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hU, fun h => by linarith [h.1]⟩

/-- **Control: the hadronic term is needed.** With `a_e(hadron)` dropped, for every `a` in the
1σ interval the unique root has `α⁻¹ = 1/(πx) < 137.03599911`, below the CODATA 2022 1σ
interval. External evaluation: `137.0359989505…137.0359989813`. -/
theorem without_hadronic_misses_codata2022 {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries electroweakAKN2019 (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        (fiveLoopAKN2019 + massDependent10) x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries electroweakAKN2019 (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        (fiveLoopAKN2019 + massDependent10) x = a →
      1 / (Real.pi * x) < 13703599911 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  have hc0 : electroweakAKN2019 = 3053 / 10 ^ 17 := rfl
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [hc0]; linarith [ha.1])
    (by rw [hc0]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194653311 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599911 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hU, fun h => by linarith [h.1]⟩

/-- **Control: the mass-dependent terms are needed.** With every muon and tau
mass-dependent coefficient dropped (universal QED plus hadronic and electroweak), for every
`a` in the 1σ interval the unique root has `α⁻¹ = 1/(πx) < 137.03599910`, below the CODATA
2022 1σ interval. External evaluation: `137.0359988257…137.0359988565`. -/
theorem without_mass_dependent_misses_codata2022 {a : ℝ}
    (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries (hadronicAKN2019 + electroweakAKN2019) petermannSommerfield laportaRemiddi
        fourLoopLaporta2017 fiveLoopAKN2019 x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019) petermannSommerfield laportaRemiddi
        fourLoopLaporta2017 fiveLoopAKN2019 x = a →
      1 / (Real.pi * x) < 13703599910 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨-, -, -, -, -, -, bA, bB, bC8, bC10⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  refine ⟨aeSeries_existsUnique_root bA bB bC8 bC10 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hU := aeSeries_root_inv_lt bA bB bC8 bC10 (rL := 23228194655006 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599910 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hU, fun h => by linarith [h.1]⟩

/-- **Control: the muon terms alone are needed.** With the electron–muon mass-dependent terms
`A₂(m_e/m_μ)` dropped at fourth, sixth, eighth and tenth order (the tau terms `A₂(m_e/m_τ)` and
the muon–tau terms `A₃` kept), for every `a` in the 1σ interval the unique root has
`α⁻¹ = 1/(πx) < 137.03599890`, below the CODATA 2022 1σ interval. External evaluation:
`137.0359988268…137.0359988576`, about `1.1×10⁻⁹` above the root with every mass-dependent
term dropped (`without_mass_dependent_misses_codata2022`): the muon terms carry almost all of
the mass-dependent shift. -/
theorem without_muon_misses_codata2022 {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries (hadronicAKN2019 + electroweakAKN2019)
        (petermannSommerfield + (massDependent4 - muonMassDependent4))
        (laportaRemiddi + (massDependent6 - muonMassDependent6))
        (fourLoopLaporta2017 + (massDependent8 - muonMassDependent8)) fiveLoopAKN2019 x = a) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019)
        (petermannSommerfield + (massDependent4 - muonMassDependent4))
        (laportaRemiddi + (massDependent6 - muonMassDependent6))
        (fourLoopLaporta2017 + (massDependent8 - muonMassDependent8)) fiveLoopAKN2019 x = a →
      1 / (Real.pi * x) < 13703599890 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∉ alpha_inverse_codata2022.interval := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨-, -, -, -, -, -, -, -, -, b5⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  have b2 : |petermannSommerfield + (massDependent4 - muonMassDependent4)| ≤ 1 := by
    simp only [massDependent4, muonMassDependent4]
    rw [abs_le]; constructor <;> linarith
  have b3 : |laportaRemiddi + (massDependent6 - muonMassDependent6)| ≤ 2 := by
    simp only [massDependent6, muonMassDependent6]
    rw [abs_le]; constructor <;> linarith
  have b4 : |fourLoopLaporta2017 + (massDependent8 - muonMassDependent8)| ≤ 2 := by
    simp only [fourLoopLaporta2017, massDependent8, muonMassDependent8]
    rw [abs_le]; constructor <;> norm_num
  refine ⟨aeSeries_existsUnique_root b2 b3 b4 b5 (by rw [full_c0_eq]; linarith [ha.1])
    (by rw [full_c0_eq]; linarith [ha.2]), fun x hx hfx => ?_⟩
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194688906 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599890 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) ha.1 hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hU, fun h => by linarith [h.1]⟩

/-- **Control: the tau terms are not resolved at 1σ.** With every mass-dependent term that
involves the tau dropped (the tau terms `A₂(m_e/m_τ)` and the muon–tau terms `A₃` at fourth,
sixth and eighth order; only the electron–muon terms `A₂(m_e/m_μ)` kept), at the lower edge
`a = 0.00115965218046` the series has a unique root in `(0, 1/100)`, and every root there has
`α⁻¹ = 1/(πx) ∈ (137.035999170, 137.03599919)`, inside the CODATA 2022 1σ interval: the tau
terms (`≈ 1.1×10⁻⁹` in `α⁻¹`, external evaluation) are too small to change the CODATA 2022
verdict. External evaluation: `137.0359991806`. -/
theorem without_tau_at_lower_edge :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + muonMassDependent4)
        (laportaRemiddi + muonMassDependent6) (fourLoopLaporta2017 + muonMassDependent8)
        (fiveLoopAKN2019 + massDependent10) x = 115965218046 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + muonMassDependent4)
        (laportaRemiddi + muonMassDependent6) (fourLoopLaporta2017 + muonMassDependent8)
        (fiveLoopAKN2019 + massDependent10) x = 115965218046 / 10 ^ 14 →
      (137035999170 / 10 ^ 9 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599919 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨-, -, -, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  have b2 : |petermannSommerfield + muonMassDependent4| ≤ 1 := by
    simp only [muonMassDependent4]
    rw [abs_le]; constructor <;> linarith
  have b3 : |laportaRemiddi + muonMassDependent6| ≤ 2 := by
    simp only [muonMassDependent6]
    rw [abs_le]; constructor <;> linarith
  have b4 : |fourLoopLaporta2017 + muonMassDependent8| ≤ 2 := by
    simp only [fourLoopLaporta2017, muonMassDependent8]
    rw [abs_le]; constructor <;> norm_num
  refine ⟨aeSeries_existsUnique_root (a := 115965218046 / 10 ^ 14)
    (c0 := hadronicAKN2019 + electroweakAKN2019) b2 b3 b4 b5 (by rw [full_c0_eq]; norm_num)
    (by rw [full_c0_eq]; norm_num), fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194643139 / 10 ^ 16)
    (aH := 115965218046 / 10 ^ 14) (L := 137035999170 / 10 ^ 9) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) le_rfl hx hfx
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194639750 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599919 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) le_rfl hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, by linarith, by linarith⟩

/-- **Control, overlap form: without the tau terms the root still overlaps CODATA 2022.** Some
`a` in the 1σ interval (the proof uses its lower edge) has a root in `(0, 1/100)` of the series
with every tau-involving term dropped, inside the CODATA 2022 1σ interval. Uniqueness of that
root and its window are `without_tau_at_lower_edge`. -/
theorem without_tau_still_overlaps_codata2022 :
    ∃ a ∈ electron_ae_measured.interval, ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries (hadronicAKN2019 + electroweakAKN2019) (petermannSommerfield + muonMassDependent4)
        (laportaRemiddi + muonMassDependent6) (fourLoopLaporta2017 + muonMassDependent8)
        (fiveLoopAKN2019 + massDependent10) x = a ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨hex, hwin⟩ := without_tau_at_lower_edge
  obtain ⟨x, ⟨hx, hfx⟩, -⟩ := hex
  exact ⟨_, by rw [electron_ae_interval_eq]; constructor <;> norm_num, x, hx, hfx,
    (hwin x hx hfx).2.2⟩

/-- **Control: the electroweak term is not resolved at 1σ.** With `a_e(weak)` dropped, at the
lower edge `a = 0.00115965218046` the series has a unique root in `(0, 1/100)`, and every root
there has `α⁻¹ = 1/(πx) ∈ (137.035999170, 137.03599919)`, inside the CODATA 2022 1σ interval:
the electroweak term (`≈ 3.6×10⁻⁹` in `α⁻¹`) is too small to change the CODATA 2022 verdict.
External evaluation: `137.0359991781`. -/
theorem without_electroweak_at_lower_edge :
    (∃! x, x ∈ Set.Ioo (0 : ℝ) (1 / 100) ∧
      aeSeries hadronicAKN2019 (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        (fiveLoopAKN2019 + massDependent10) x = 115965218046 / 10 ^ 14) ∧
    ∀ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries hadronicAKN2019 (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        (fiveLoopAKN2019 + massDependent10) x = 115965218046 / 10 ^ 14 →
      (137035999170 / 10 ^ 9 : ℝ) < 1 / (Real.pi * x) ∧
      1 / (Real.pi * x) < 13703599919 / 10 ^ 8 ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨b2, b3, b4, b5, -, -, -, -, -, -⟩ := full_coeff_bounds
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket_tight
  obtain ⟨hB1, hB2⟩ := laportaRemiddi_bracket
  have hc0 : hadronicAKN2019 = 1693 / 10 ^ 15 := rfl
  refine ⟨aeSeries_existsUnique_root (a := 115965218046 / 10 ^ 14)
    (c0 := hadronicAKN2019) b2 b3 b4 b5 (by rw [hc0]; norm_num) (by rw [hc0]; norm_num),
    fun x hx hfx => ?_⟩
  have hL := aeSeries_root_lt_inv b2 b3 b4 b5 (rH := 23228194643139 / 10 ^ 16)
    (aH := 115965218046 / 10 ^ 14) (L := 137035999170 / 10 ^ 9) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) (by norm_num) le_rfl hx hfx
  have hU := aeSeries_root_inv_lt b2 b3 b4 b5 (rL := 23228194639750 / 10 ^ 16)
    (aL := 115965218046 / 10 ^ 14) (U := 13703599919 / 10 ^ 8) (by norm_num) (by norm_num)
    (by unfold_cited; linarith) (by norm_num) le_rfl hx hfx
  rw [codata2022_interval_eq]
  exact ⟨hL, hU, by linarith, by linarith⟩

/-- **Control, overlap form: without the electroweak term the root still overlaps CODATA
2022.** Some `a` in the 1σ interval (the proof uses its lower edge) has a root in `(0, 1/100)`
of the series with `a_e(weak)` dropped, inside the CODATA 2022 1σ interval. Uniqueness of that
root and its window are `without_electroweak_at_lower_edge`. -/
theorem without_electroweak_still_overlaps_codata2022 :
    ∃ a ∈ electron_ae_measured.interval, ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 100),
      aeSeries hadronicAKN2019 (petermannSommerfield + massDependent4)
        (laportaRemiddi + massDependent6) (fourLoopLaporta2017 + massDependent8)
        (fiveLoopAKN2019 + massDependent10) x = a ∧
      1 / (Real.pi * x) ∈ alpha_inverse_codata2022.interval := by
  obtain ⟨hex, hwin⟩ := without_electroweak_at_lower_edge
  obtain ⟨x, ⟨hx, hfx⟩, -⟩ := hex
  exact ⟨_, by rw [electron_ae_interval_eq]; constructor <;> norm_num, x, hx, hfx,
    (hwin x hx hfx).2.2⟩

/-- **Control: a coefficient bound is needed for monotonicity.** With `c₂ = −50` the series
`x/2 − 50x²` takes the value `0` at both `x = 0` and `x = 1/100`, so it is not strictly
increasing on `[0, 1/100]`. (The bound `|c₂| ≤ 1` in `aeSeries_strictMonoOn` is generous;
with the other coefficients `0`, strict monotonicity on `[0, 1/100]` fails exactly when
`c₂ < −25`.) -/
theorem aeSeries_not_strictMonoOn_of_large_c2 :
    ¬ StrictMonoOn (aeSeries 0 (-50) 0 0 0) (Set.Icc 0 (1 / 100)) := by
  intro h
  have := @h 0 ⟨le_rfl, by norm_num⟩ (1 / 100) ⟨by norm_num, le_rfl⟩ (by norm_num)
  unfold aeSeries at this
  norm_num at this

/-- **Control: the domain `(0, 1/100)` is needed for uniqueness.** For every `a` in the 1σ
interval the two-loop equation also has a root in `[1, 2]`, far outside the perturbative
regime: `x/2 + A₁⁽⁴⁾x²` is about `0.17 > a` at `x = 1` and about `−0.31 < a` at `x = 2`. -/
theorem twoLoopSeries_second_root {a : ℝ} (ha : a ∈ electron_ae_measured.interval) :
    ∃ x ∈ Set.Icc (1 : ℝ) 2, twoLoopSeries x = a := by
  rw [electron_ae_interval_eq] at ha
  obtain ⟨hA1, hA2⟩ := petermannSommerfield_bracket
  have hc : Continuous fun x : ℝ => 0 + x / 2 + petermannSommerfield * x ^ 2 + 0 * x ^ 3
      + 0 * x ^ 4 + 0 * x ^ 5 := by fun_prop
  have hmem : a ∈ Set.Icc (twoLoopSeries 2) (twoLoopSeries 1) := by
    constructor
    · unfold twoLoopSeries aeSeries; linarith [ha.1]
    · unfold twoLoopSeries aeSeries; linarith [ha.2]
  obtain ⟨x, hxI, hfx⟩ := intermediate_value_Icc' (by norm_num : (1 : ℝ) ≤ 2)
    (hc.continuousOn : ContinuousOn twoLoopSeries (Set.Icc 1 2)) hmem
  exact ⟨x, hxI, hfx⟩

/-! ## Instances and checks -/

/-- The full root at the central measured value exists, lies in
`(137.03599914, 137.03599919)`, and is the only root in `(0, 1/100)`. -/
example : ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries x = 115965218059 / 10 ^ 14 ∧
    (13703599914 / 10 ^ 8 : ℝ) < 1 / (Real.pi * x) ∧
    1 / (Real.pi * x) < 13703599919 / 10 ^ 8 ∧
    ∀ y ∈ Set.Ioo (0 : ℝ) (1 / 100), fullSeries y = 115965218059 / 10 ^ 14 → y = x := by
  have ha : (115965218059 / 10 ^ 14 : ℝ) ∈ electron_ae_measured.interval := by
    rw [electron_ae_interval_eq]; constructor <;> norm_num
  obtain ⟨⟨x, ⟨hx, hfx⟩, huniq⟩, hwin⟩ := full_root ha
  exact ⟨x, hx, hfx, (hwin x hx hfx).1, (hwin x hx hfx).2.1, fun y hy hfy => huniq y ⟨hy, hfy⟩⟩

/-- The two-loop and three-loop roots at the same `a` differ by more than `10⁻³` in `α⁻¹`:
the three-loop term is load-bearing. -/
example {a x y : ℝ} (ha : a ∈ electron_ae_measured.interval)
    (hx : x ∈ Set.Ioo (0 : ℝ) (1 / 100)) (hfx : twoLoopSeries x = a)
    (hy : y ∈ Set.Ioo (0 : ℝ) (1 / 100)) (hfy : threeLoopSeries y = a) :
    1 / 10 ^ 3 < 1 / (Real.pi * y) - 1 / (Real.pi * x) := by
  have h2 := (two_loop_root ha).2 x hx hfx
  have h3 := (three_loop_root ha).2 y hy hfy
  linarith [h2.2.1, h3.1]

#check @aeSeries_strictMonoOn
#check @aeSeries_existsUnique_root
#check @schwinger_only_misses
#check @two_loop_root
#check @three_loop_root
#check @full_root
#check @full_root_overlaps_codata2022
#check @full_root_at_upper_edge_below_codata2022
#check @full_root_volkov_overlaps_codata2022
#check @akn2019_inversion_reproduced
#check @without_muon_misses_codata2022
#check @without_tau_still_overlaps_codata2022
#check @without_tau_at_lower_edge

assert_pure_kernel monomial_le_of_mem_Icc
assert_pure_kernel aeSeries_strictMonoOn
assert_pure_kernel aeSeries_existsUnique_root
assert_pure_kernel inv_pi_mul_lt
assert_pure_kernel lt_inv_pi_mul
assert_pure_kernel aeSeries_root_inv_lt
assert_pure_kernel aeSeries_root_lt_inv
assert_pure_kernel electron_ae_interval_eq
assert_pure_kernel codata2022_interval_eq
assert_pure_kernel codata2018_interval_eq
assert_pure_kernel petermannSommerfield_bracket_tight
assert_pure_kernel full_coeff_bounds
assert_pure_kernel schwinger_only_misses
assert_pure_kernel two_loop_root
assert_pure_kernel three_loop_root
assert_pure_kernel full_c0_eq
assert_pure_kernel full_root
assert_pure_kernel full_root_at_lower_edge
assert_pure_kernel full_root_overlaps_codata2022
assert_pure_kernel full_root_at_upper_edge_below_codata2022
assert_pure_kernel akn2019_inversion_reproduced
assert_pure_kernel full_root_volkov
assert_pure_kernel full_root_volkov_at_lower_edge
assert_pure_kernel full_root_volkov_overlaps_codata2022
assert_pure_kernel without_four_loop_misses_codata2022
assert_pure_kernel without_five_loop_misses_codata2022
assert_pure_kernel without_hadronic_misses_codata2022
assert_pure_kernel without_mass_dependent_misses_codata2022
assert_pure_kernel without_muon_misses_codata2022
assert_pure_kernel without_tau_at_lower_edge
assert_pure_kernel without_tau_still_overlaps_codata2022
assert_pure_kernel without_electroweak_at_lower_edge
assert_pure_kernel without_electroweak_still_overlaps_codata2022
assert_pure_kernel aeSeries_not_strictMonoOn_of_large_c2
assert_pure_kernel twoLoopSeries_second_root

end PhysProof.AlphaFromElectronG2

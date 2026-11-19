/- @dashboard
id: ckm_vud_from_neutron_lifetime
label: |V_ud| from the neutron lifetime (master formula read backwards)
domain: particle_physics
phase: 4
difficulty: easy
blocks:
blockedBy: neutron_lifetime_master_formula, particle_zoo_test, cp_violation_test
desc: Inverts the neutron-decay master formula of NeutronLifetimeMasterFormula, defining |V_ud| = √(K / (f (1 + RC) τ_n (1 + 3λ²))) with the same kernel-bracketed K = 2π³ħ / (G_F² m_e⁵). Proves the round trip in both directions for positive f, 1 + RC and τ_n (and positive V_ud), and that this is the only non-negative V_ud reproducing a given τ_n (−V_ud also does, so non-negativity is needed). Over f ∈ [1.6886, 1.6888], RC ∈ [0.03970, 0.04014] (Seng et al. dispersive ±1σ), τ_n in the PDG 2024 interval [877.9, 878.9] s and λ ∈ [−1.2767, −1.2741], every value lies in [0.9731, 0.9757]; widening RC to [0.03915, 0.04014] (also covering Czarnecki–Marciano–Sirlin 2019) gives [0.9731, 0.9759]. The band edges are close to values attained at box corners (within 0.00004 below and 0.0001 above; within 0.00004 above for the wider band), and kernel theorems show neither edge of the main band can be moved inward to those corner brackets. At the central inputs |V_ud| ∈ [0.97437, 0.97438]. Registers the PDG 2022 CKM global-fit |V_ud| = 0.97435(16) against the band (inside with more than 0.001 to spare on each side); the direct superallowed 0.97373(31) is also inside. Controls, at the central values of the other inputs: dropping RC, the pre-2002 λ, and the NIST beam lifetime each put |V_ud| outside the band; the beam statement also holds for every τ_n ≥ 885.45 s (at or below the beam's lower one-deviation edge 887.7 − √(1.2² + 1.9²) ≈ 885.4528 s) with f, RC and λ anywhere in the wider box, and the 885.45 s threshold cannot be lowered to 885.44 s.
relevance: This is the wave-2 master-formula relation read the other way: the input is the timed lifetime and the output is a CKM matrix element. It adds an enclosure and a registry entry, not new physical input: the agreement it records is the same agreement NeutronLifetimeMasterFormulaTest records, and the two registry entries are not independent tests.
diffRationale: Exact rational interval arithmetic. The square root is handled by comparing squares (Real.le_sqrt', Real.sqrt_le_left); the denominator is a product of four positive interval factors, bracketed as in the wave-2 module.
ref: Czarnecki, Marciano & Sirlin, Phys. Rev. Lett. 120, 202002 (2018); Czarnecki, Marciano & Sirlin, Phys. Rev. D 100, 073008 (2019); Seng, Gorchtein, Patel & Ramsey-Musolf, Phys. Rev. Lett. 121, 241804 (2018); Yue et al., Phys. Rev. Lett. 111, 222501 (2013); R. L. Workman et al. (PDG), PTEP 2022, 083C01 (2022); S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)
links:
  - Czarnecki, Marciano & Sirlin 2018, Neutron Lifetime and Axial Coupling Connection | https://doi.org/10.1103/PhysRevLett.120.202002 | paper
  - Czarnecki, Marciano & Sirlin 2019, Radiative Corrections to Neutron and Nuclear Beta Decays Revisited | https://arxiv.org/abs/1907.06737 | paper
  - Seng, Gorchtein, Patel & Ramsey-Musolf 2018, Reduced hadronic uncertainty in the determination of V_ud | https://arxiv.org/abs/1807.10197 | paper
-/

/- PLAIN
Think of the neutron as a clock that runs out after about 878 seconds. How fast it
runs is fixed by a textbook formula with one entry of the quark-mixing table in it.
The previous step used that table entry to predict the clock. This step turns the
formula around: start from the measured clock, timed with neutrons stored in bottles,
and ask which table entry it implies. Pushing every input to the edge of its error
bar, the answer stays between 0.9731 and 0.9757. The table entry from the global fit
of all quark-mixing data, 0.97435, sits close to the middle of that range, and the
value from nuclear beta decays alone, 0.97373, is also inside it. Use the beam
experiment's 887.7 seconds instead and the answer drops to about 0.969, below the
range.
confidence: 70
breaks: This is the same formula read backwards, so it confirms the same single agreement as the forward prediction, not a second one. The phase-space number f and the 4% radiative correction are taken from theory papers, and three published values of that correction disagree by more than their error bars; the main band uses the dispersive value, and a second band covers the 2019 value too. The lifetime and λ come from the 2024 data tables while the quark-mixing entry comes from the 2022 tables. The range is a worst case with every input pushed together, not a confidence interval.
-/

import Mathlib.Analysis.Real.Sqrt
import PhysProof.Validation.ParticlePhysics.NeutronLifetimeMasterFormula
import PhysProof.Util.AssertPureKernel

/-!
# `|V_ud|` from the neutron lifetime

`NeutronLifetimeMasterFormula` evaluates the master formula (Czarnecki, Marciano &
Sirlin, Phys. Rev. Lett. 120, 202002 (2018), eq. (1))

  `τ_n = K / (f (1 + RC) |V_ud|² (1 + 3λ²))`,  `K = 2π³ħ / (G_F² m_e⁵)`,

as `lifetimeAt f rc v lam`, and pushes the global-fit `|V_ud|` box through it to an
enclosure of `τ_n`. This module solves the same equation for `|V_ud|`:

  `|V_ud| = √(K / (f (1 + RC) τ_n (1 + 3λ²)))`  (`vudFromLifetime`),

and pushes the PDG 2024 `τ_n` interval through it to an enclosure of `|V_ud|`.

## Inputs

Nothing new is measured or cited here; every number is already in the tree.
* `K = masterK ∈ [8611.2525, 8611.2527] s` (`NeutronLifetimeMasterFormula.masterK_mem`),
  built from the muon-decay `G_F`, the CODATA 2022 `m_e` and the SI-exact `h`.
* `f = 1.6887 ± 0.0001` (`phaseSpaceF`), `RC = 0.03992 ± 0.00022` (`radCorrDR`, the
  Seng et al. dispersive value as quoted by Czarnecki, Marciano & Sirlin 2019),
  `RC = 0.03947 ± 0.00032` (`radCorrCMS19`) and `λ = −1.2754 ± 0.0013` (`lambdaPDG`,
  PDG 2024): cited numbers introduced in the wave-2 module. `f` and both `RC` values
  are theory numbers taken from the papers, not derived.
* `τ_n = 878.4 ± 0.5 s`: `ParticleZooTest.neutron_lifetime` (PDG 2024; dominated by
  ultracold-neutron storage experiments).
* `|V_ud| = 0.97435 ± 0.00016`: `CPViolationTest.ckm_vud`, the PDG 2022 CKM
  **global-fit** value, used only as the registry's measurement. The direct
  superallowed value `0.97373 ± 0.00031` (`vudDirect`, PDG 2022) is used as a control.
* NIST beam lifetime `887.7 s`, `1.2 s` stat., `1.9 s` syst. (`beamLifetime`,
  `beamStat`, `beamSyst`), used only in a control.

Epochs are mixed: `τ_n` and `λ` are PDG 2024 values, both `|V_ud|` values are PDG 2022.

## What is proved (kernel-checked, standard axioms only)

* `lifetimeAt_vudFromLifetime`: for `0 < f`, `0 < 1 + RC`, `0 < τ` and every `λ`,
  `lifetimeAt f rc (vudFromLifetime f rc τ lam) lam = τ`.
* `vudFromLifetime_lifetimeAt`: for `0 < f`, `0 < 1 + RC`, `0 < V` and every `λ`,
  `vudFromLifetime f rc (lifetimeAt f rc V lam) lam = V`.
* `lifetimeAt_eq_iff`: under the same positivity of `f`, `1 + RC`, `τ`, a
  **non-negative** `V` gives lifetime `τ` iff `V = vudFromLifetime f rc τ lam`.
  `lifetimeAt_neg_vudFromLifetime` shows the non-negativity is needed: `−V` gives the
  same lifetime.
* `vudFromLifetime_mem_box`: for every `(f, RC, τ, λ)` in `TauBox`
  (`f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]`, `τ ∈ neutron_lifetime.interval
  = [877.9, 878.9] s`, `λ ∈ [−1.2767, −1.2741]`), `vudFromLifetime ∈ [0.9731, 0.9757]`.
* `vudFromLifetime_mem_jointRCBox`: on `JointRCTauBox` (`RC ∈ [0.03915, 0.04014]`,
  covering both the Seng et al. and the Czarnecki–Marciano–Sirlin 2019 `RC` ±1σ),
  `vudFromLifetime ∈ [0.9731, 0.9759]`.
* `vud_lowCorner_mem`, `vud_highCorner_mem`, `vud_jointHighCorner_mem`: at box corners
  (shown to lie in the boxes) the value is in `[0.97313, 0.97314]`, `[0.97560, 0.97561]`
  and `[0.97586, 0.97587]`, so the `TauBox` band's lower edge is within `0.00004` and its
  upper edge within `0.0001` of a value attained in the box, and the `JointRCTauBox`
  band's upper edge within `0.00004`; `band_lower_edge_sharp` and `band_upper_edge_sharp`
  state that the band cannot be narrowed to `[0.97314, 0.9757]` or `[0.9731, 0.97560]`,
  and `jointRC_band_exceeds_tauBox_band` that `JointRCTauBox` does leave the `TauBox` band.
  "Cannot be narrowed" means only to those corner brackets: the exact image of the box,
  about `[0.973139, 0.975606]` (a numerical corner recomputation that assumes
  monotonicity in each input, not proved in Lean; see `vudFromLifetime_mem_box`), is
  itself narrower than the stated 4-decimal band `[0.9731, 0.9757]`.
* `vudCentral_mem`: at the central inputs `|V_ud| ∈ [0.97437, 0.97438]`;
  `vudCentral_near_ckm_vud`: within `0.00003` of `ckm_vud.value = 0.97435`.
* `ckmVudNeutronTest_consistent`: the global-fit interval `[0.97419, 0.97451]` lies inside
  `[0.9731, 0.9757]`; `ckm_vud_margin`: with more than `0.001` to spare on each side.
* Control `vudDirect_mem_band`: the direct superallowed `0.97373 ± 0.00031`, i.e.
  `[0.97342, 0.97404]`, also lies inside `[0.9731, 0.9757]`.
* Negative controls, each at the central values of the other inputs: dropping `RC` gives
  `[0.99362, 0.99363]` (`vud_without_radiative_correction_mem`), the pre-2002
  `|λ| = 1.2637` gives `[0.98184, 0.98185]` (`vud_pre2002_gA_mem`), and the beam lifetime
  `887.7 s` gives
  `[0.96925, 0.96926]` (`vud_from_beam_lifetime_mem`), all outside the band
  (`controls_miss_band`). `vud_below_band_of_tau_ge`: every `τ ≥ 885.45 s`, with `f`,
  `RC` and `λ` anywhere in the `JointRCTauBox` ranges (a hypothesis), gives
  `|V_ud| ≤ 0.9717`, below the band; `vud_below_band_of_beam_range` is its corollary for
  every `τ` at or above the beam's lower edge `887.7 − √(1.2² + 1.9²) s ≈ 885.4528 s`.
  Among the universally quantified enclosures (the `TauBox` and `JointRCTauBox` bands and
  this threshold bound) it has the least room: about `0.000005` in `V` at the worst corner
  `τ = 885.45 s`, against `0.000036` (`JointRCTauBox` upper edge), `0.000039` (`TauBox`
  lower edge) and `0.000094` (`TauBox` upper edge), by the Python recheck. The 5-decimal
  point brackets at single inputs (`vudCentral_mem` and the corner and control `_mem`
  theorems) have less room, down to about `5e-7`. `tau_threshold_sharp` shows the
  threshold cannot be lowered to `885.44 s`.

## What is not proved

* No new physics input. The band is the wave-2 relation read in the other direction:
  `NeutronLifetimeMasterFormulaTest` checks `τ_n` against a band computed from
  `|V_ud|`; `CKMVudNeutronTest` checks `|V_ud|` against a band computed from `τ_n`.
  Both rest on one equation and one agreement, so the two registry entries are not
  independent tests; registering this one raises the omnibus coverage count without
  adding an independent check.
* The master formula, `f` and `RC` are cited, not derived (as in the wave-2 module).
  Which `RC` is right is not settled here; `TauBox` uses the Seng et al. dispersive range
  and `JointRCTauBox` also covers Czarnecki, Marciano & Sirlin's own 2019 value. The
  2006 Marciano–Sirlin value `0.03886` lies outside both boxes and is not covered.
* The box is a worst-case range (all inputs moved together to their ±1σ edges), not a
  statistical confidence interval. The uncertainties of `G_F` and `m_e` are not
  propagated: `K` is bracketed only for rounding, at their central values (as in the
  wave-2 module).
* The band is wide (`0.0026`, about 16 times the global-fit uncertainty `0.00016`), so
  `ckmVudNeutronTest_consistent` is a weak test: the direct superallowed value and the
  global fit, which differ by `0.0006`, both lie inside the band. The controls show which
  inputs it can discriminate: the radiative correction, the post-2002 `λ`, and bottle
  versus beam.
* Independence of the inputs is cited, not checked: whether the PDG CKM global fit uses
  neutron data, and how the PDG `λ` average relates to `τ_n`, are not examined here.
* `vud_below_band_of_beam_range` is a worst-case statement about the beam value and its
  quoted uncertainties; it says nothing about which experimental systematic, if any,
  causes the bottle–beam difference.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.CKMVudNeutron

open PhysProof PhysProof.NeutronLifetimeMasterFormula

/-! ## The inverse of the master formula -/

/-- `K > 0`, from the lower bracket of `masterK_mem`. -/
theorem masterK_pos : 0 < masterK :=
  lt_of_lt_of_le (by norm_num) masterK_mem.1

/-- **`|V_ud|` from the lifetime**: `√(K / (f (1 + RC) τ (1 + 3λ²)))`, the master
    formula `lifetimeAt` solved for its CKM argument. As a function on all of `ℝ⁴` it is
    the real square root of that quotient (so `0` where the quotient is negative); it is
    the inverse of `lifetimeAt` only under the positivity hypotheses of
    `lifetimeAt_vudFromLifetime` and `lifetimeAt_eq_iff`. -/
noncomputable def vudFromLifetime (f rc τ lam : ℝ) : ℝ :=
  Real.sqrt (masterK / (f * (1 + rc) * τ * (1 + 3 * lam ^ 2)))

/-- `vudFromLifetime` is non-negative everywhere (it is a real square root). -/
theorem vudFromLifetime_nonneg (f rc τ lam : ℝ) : 0 ≤ vudFromLifetime f rc τ lam :=
  Real.sqrt_nonneg _

/-- Only `λ²` enters, so the sign convention of `g_A/g_V` is invisible. -/
theorem vudFromLifetime_neg_lambda (f rc τ lam : ℝ) :
    vudFromLifetime f rc τ (-lam) = vudFromLifetime f rc τ lam := by
  simp [vudFromLifetime]

/-- For positive `f`, `1 + RC` and `τ`, the square of `vudFromLifetime` is the quotient
    `K / (f (1 + RC) τ (1 + 3λ²))`. -/
theorem vudFromLifetime_sq {f rc τ : ℝ} (lam : ℝ) (hf : 0 < f) (hr : 0 < 1 + rc)
    (hτ : 0 < τ) :
    vudFromLifetime f rc τ lam ^ 2 = masterK / (f * (1 + rc) * τ * (1 + 3 * lam ^ 2)) := by
  unfold vudFromLifetime
  rw [Real.sq_sqrt]
  have hD : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2) := by positivity
  exact div_nonneg masterK_pos.le hD.le

/-- For positive `f`, `1 + RC` and `τ`, `vudFromLifetime` is strictly positive. -/
theorem vudFromLifetime_pos {f rc τ : ℝ} (lam : ℝ) (hf : 0 < f) (hr : 0 < 1 + rc)
    (hτ : 0 < τ) : 0 < vudFromLifetime f rc τ lam := by
  unfold vudFromLifetime
  have hD : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2) := by positivity
  exact Real.sqrt_pos.mpr (div_pos masterK_pos hD)

/-- **Round trip, lifetime → `|V_ud|` → lifetime.** For `0 < f`, `0 < 1 + RC`, `0 < τ`
    and every `λ`, feeding `vudFromLifetime f rc τ lam` into the master formula returns
    `τ`. -/
theorem lifetimeAt_vudFromLifetime {f rc τ : ℝ} (lam : ℝ) (hf : 0 < f) (hr : 0 < 1 + rc)
    (hτ : 0 < τ) :
    lifetimeAt f rc (vudFromLifetime f rc τ lam) lam = τ := by
  unfold lifetimeAt
  rw [vudFromLifetime_sq lam hf hr hτ]
  have hK := masterK_pos
  have hL : 0 < 1 + 3 * lam ^ 2 := by positivity
  field_simp

/-- **Round trip, `|V_ud|` → lifetime → `|V_ud|`.** For `0 < f`, `0 < 1 + RC`, `0 < V`
    and every `λ`, inverting the master-formula lifetime returns `V`. -/
theorem vudFromLifetime_lifetimeAt {f rc v : ℝ} (lam : ℝ) (hf : 0 < f) (hr : 0 < 1 + rc)
    (hv : 0 < v) :
    vudFromLifetime f rc (lifetimeAt f rc v lam) lam = v := by
  unfold vudFromLifetime lifetimeAt
  have hK := masterK_pos
  have hL : 0 < 1 + 3 * lam ^ 2 := by positivity
  have h : masterK / (f * (1 + rc) * (masterK / (f * (1 + rc) * v ^ 2 *
      (1 + 3 * lam ^ 2))) * (1 + 3 * lam ^ 2)) = v ^ 2 := by
    field_simp
  rw [h, Real.sqrt_sq hv.le]

/-- **`vudFromLifetime` is the unique non-negative inverse.** For `0 < f`, `0 < 1 + RC`,
    `0 < τ` and `0 ≤ V`, the master formula gives lifetime `τ` exactly when
    `V = vudFromLifetime f rc τ lam`. The hypothesis `0 ≤ V` is needed:
    `lifetimeAt_neg_vudFromLifetime`. -/
theorem lifetimeAt_eq_iff {f rc τ v : ℝ} (lam : ℝ) (hf : 0 < f) (hr : 0 < 1 + rc)
    (hτ : 0 < τ) (hv : 0 ≤ v) :
    lifetimeAt f rc v lam = τ ↔ v = vudFromLifetime f rc τ lam := by
  constructor
  · intro h
    rcases hv.lt_or_eq with hv | hv
    · rw [← h, vudFromLifetime_lifetimeAt lam hf hr hv]
    · subst hv
      simp [lifetimeAt] at h
      linarith
  · rintro rfl
    exact lifetimeAt_vudFromLifetime lam hf hr hτ

/-- **Uniqueness fails without `0 ≤ V`.** For `0 < f`, `0 < 1 + RC`, `0 < τ`, the
    negative number `−vudFromLifetime f rc τ lam` also gives lifetime `τ`, and it differs
    from `vudFromLifetime f rc τ lam`. -/
theorem lifetimeAt_neg_vudFromLifetime {f rc τ : ℝ} (lam : ℝ) (hf : 0 < f)
    (hr : 0 < 1 + rc) (hτ : 0 < τ) :
    lifetimeAt f rc (-vudFromLifetime f rc τ lam) lam = τ ∧
      -vudFromLifetime f rc τ lam ≠ vudFromLifetime f rc τ lam := by
  have hpos := vudFromLifetime_pos lam hf hr hτ
  refine ⟨?_, by linarith⟩
  have h := lifetimeAt_vudFromLifetime lam hf hr hτ
  unfold lifetimeAt at h ⊢
  rwa [neg_sq]

/-! ## Interval step and denominator bounds -/

/-- Interval step used by every enclosure below: if the denominator `D` is positive,
    `lo² · D ≤ 8611.2525`, `8611.2527 ≤ hi² · D` and `0 ≤ hi`, then
    `√(K / D) ∈ [lo, hi]`. (No sign hypothesis on `lo` is needed: for `lo ≤ 0` the lower
    bound holds because the square root is non-negative.) -/
theorem vudFromLifetime_mem_Icc_of (f rc τ lam lo hi : ℝ) (hhi0 : 0 ≤ hi)
    (hD : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2))
    (hlo : lo ^ 2 * (f * (1 + rc) * τ * (1 + 3 * lam ^ 2)) ≤ 86112525 / 10 ^ 4)
    (hhi : 86112527 / 10 ^ 4 ≤ hi ^ 2 * (f * (1 + rc) * τ * (1 + 3 * lam ^ 2))) :
    vudFromLifetime f rc τ lam ∈ Set.Icc lo hi := by
  obtain ⟨hK1, hK2⟩ := masterK_mem
  unfold vudFromLifetime
  constructor
  · rcases le_or_gt lo 0 with h0 | h0
    · exact h0.trans (Real.sqrt_nonneg _)
    · rw [Real.le_sqrt' h0, le_div_iff₀ hD]; linarith
  · rw [Real.sqrt_le_left hhi0, div_le_iff₀ hD]; linarith

/-- Bounds on the lifetime-side denominator `f (1 + RC) τ (1 + 3λ²)` for a box with lower
    edges `(f₁, r₁, t₁)`, upper edges `(f₂, r₂, t₂)`, `0 ≤ f₁`, `0 ≤ 1 + r₁`, `0 ≤ t₁` and
    `λ ∈ [−1.2767, −1.2741]`. The `τ` analogue of `NeutronLifetimeMasterFormula.denom_mem`
    (which has `V²` in place of `τ`). -/
theorem tauDenom_mem {f rc τ lam f1 f2 r1 r2 t1 t2 : ℝ}
    (hf : f ∈ Set.Icc f1 f2) (hr : rc ∈ Set.Icc r1 r2) (ht : τ ∈ Set.Icc t1 t2)
    (hl : lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000))
    (hf1 : 0 ≤ f1) (hr1 : 0 ≤ 1 + r1) (ht1 : 0 ≤ t1) :
    f * (1 + rc) * τ * (1 + 3 * lam ^ 2) ∈
      Set.Icc (f1 * (1 + r1) * t1 * (1 + 3 * (12741 / 10000) ^ 2))
        (f2 * (1 + r2) * t2 * (1 + 3 * (12767 / 10000) ^ 2)) := by
  obtain ⟨hl1, hl2⟩ := hl
  have hR : 1 + rc ∈ Set.Icc (1 + r1) (1 + r2) := ⟨by linarith [hr.1], by linarith [hr.2]⟩
  have hL : 1 + 3 * lam ^ 2 ∈
      Set.Icc (1 + 3 * (12741 / 10000 : ℝ) ^ 2) (1 + 3 * (12767 / 10000) ^ 2) :=
    ⟨by nlinarith, by nlinarith⟩
  have hA := mul_mem_Icc_of_nonneg hf hR hf1 hr1
  have hB := mul_mem_Icc_of_nonneg hA ht (mul_nonneg hf1 hr1) ht1
  exact mul_mem_Icc_of_nonneg hB hL (mul_nonneg (mul_nonneg hf1 hr1) ht1) (by positivity)

/-! ## The measurement intervals -/

/-- `neutron_lifetime.interval = [877.9, 878.9] s` (PDG 2024, `878.4 ± 0.5 s`). -/
theorem neutron_lifetime_interval_eq :
    neutron_lifetime.interval = Set.Icc (8779 / 10 : ℝ) (8789 / 10) := by
  simp only [Measurement.interval, neutron_lifetime]
  norm_num

/-- `ckm_vud.interval = [0.97419, 0.97451]` (PDG 2022 global fit, `0.97435 ± 0.00016`). -/
theorem ckm_vud_interval_eq :
    ckm_vud.interval = Set.Icc (97419 / 100000 : ℝ) (97451 / 100000) := by
  simp only [Measurement.interval, ckm_vud]
  norm_num

/-! ## The boxes -/

/-- The lifetime-side input box: `InputBox`'s ranges for `f`, `RC` and `λ`
    (`f ∈ [1.6886, 1.6888]`, `RC ∈ [0.03970, 0.04014]`, the Seng et al. dispersive
    `radCorrDR` ± its uncertainty, `λ ∈ [−1.2767, −1.2741]`), with the PDG 2024 lifetime
    interval in place of the `V_ud` range. A deterministic range, not a probability
    model. -/
def TauBox (f rc τ lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3970 / 100000 : ℝ) (4014 / 100000) ∧
  τ ∈ neutron_lifetime.interval ∧
  lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000)

/-- As `TauBox`, with `JointRCBox`'s wider `RC ∈ [0.03915, 0.04014]`, the union of the
    Seng et al. range and Czarnecki, Marciano & Sirlin's own 2019 range
    `radCorrCMS19 ± 0.00032`. -/
def JointRCTauBox (f rc τ lam : ℝ) : Prop :=
  f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) ∧
  rc ∈ Set.Icc (3915 / 100000 : ℝ) (4014 / 100000) ∧
  τ ∈ neutron_lifetime.interval ∧
  lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000)

/-- `TauBox` is `InputBox` with the `V_ud` slot exchanged for the `τ` slot: for each
    fixed `τ` in the lifetime interval, a point `(f, RC, V, λ)` is in the wave-2
    `InputBox` iff `V ∈ ckm_vud.interval` and `(f, RC, τ, λ)` is in `TauBox`. -/
theorem inputBox_iff_tauBox {f rc v τ lam : ℝ} (hτ : τ ∈ neutron_lifetime.interval) :
    InputBox f rc v lam ↔ v ∈ ckm_vud.interval ∧ TauBox f rc τ lam := by
  rw [ckm_vud_interval_eq]
  unfold InputBox TauBox
  constructor
  · rintro ⟨hf, hr, hv, hl⟩
    exact ⟨hv, hf, hr, hτ, hl⟩
  · rintro ⟨hv, hf, hr, -, hl⟩
    exact ⟨hf, hr, hv, hl⟩

/-- `TauBox ⊆ JointRCTauBox`. -/
theorem tauBox_subset_jointRCTauBox {f rc τ lam : ℝ} (h : TauBox f rc τ lam) :
    JointRCTauBox f rc τ lam := by
  obtain ⟨hf, ⟨hr1, hr2⟩, ht, hl⟩ := h
  exact ⟨hf, ⟨by linarith, hr2⟩, ht, hl⟩

/-- The central inputs (`f = 1.6887`, `RC = 0.03992`, `τ = 878.4 s`, `λ = −1.2754`) lie in
    `TauBox`. -/
theorem central_mem_tauBox :
    TauBox (phaseSpaceF : ℝ) radCorrDR neutron_lifetime.value lambdaPDG := by
  refine ⟨?_, ?_, Measurement.value_mem_interval _, ?_⟩ <;>
    simp only [phaseSpaceF, radCorrDR, lambdaPDG, Set.mem_Icc] <;> push_cast <;> norm_num

/-! ## The enclosures -/

/-- **For every input in `TauBox`, `|V_ud| = vudFromLifetime ∈ [0.9731, 0.9757]`**
    (the image endpoints are `0.973139` and `0.975606` by a numerical recomputation that
    assumes the extremes sit at the two corners, where the function is monotone in each
    input; that monotonicity is not proved here. The corner theorems below bracket the
    values at those two corners in the kernel). -/
theorem vudFromLifetime_mem_box {f rc τ lam : ℝ} (h : TauBox f rc τ lam) :
    vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) := by
  obtain ⟨hf, hr, ht, hl⟩ := h
  rw [neutron_lifetime_interval_eq] at ht
  have hD := tauDenom_mem hf hr ht hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  apply vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) hDpos
  · linarith [hD.2]
  · linarith [hD.1]

/-- **For every input in `JointRCTauBox`, `vudFromLifetime ∈ [0.9731, 0.9759]`** (image
    endpoints `0.973139` and `0.975864` by the same numerical corner recomputation; the
    maximum sits at `RC = 0.03915`, bracketed by `vud_jointHighCorner_mem`). -/
theorem vudFromLifetime_mem_jointRCBox {f rc τ lam : ℝ} (h : JointRCTauBox f rc τ lam) :
    vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (9759 / 10000) := by
  obtain ⟨hf, hr, ht, hl⟩ := h
  rw [neutron_lifetime_interval_eq] at ht
  have hD := tauDenom_mem hf hr ht hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  apply vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) hDpos
  · linarith [hD.2]
  · linarith [hD.1]

/-! ## How sharp the band is -/

/-- The short-`|V_ud|` corner `(1.6888, 0.04014, 878.9 s, −1.2767)` lies in `TauBox`. -/
theorem lowCorner_mem_tauBox :
    TauBox (16888 / 10000) (4014 / 100000) (8789 / 10) (-12767 / 10000) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · norm_num
  · norm_num
  · rw [neutron_lifetime_interval_eq]; norm_num
  · norm_num

/-- The long-`|V_ud|` corner `(1.6886, 0.03970, 877.9 s, −1.2741)` lies in `TauBox`. -/
theorem highCorner_mem_tauBox :
    TauBox (16886 / 10000) (3970 / 100000) (8779 / 10) (-12741 / 10000) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · norm_num
  · norm_num
  · rw [neutron_lifetime_interval_eq]; norm_num
  · norm_num

/-- The long-`|V_ud|` corner of the joint box, `(1.6886, 0.03915, 877.9 s, −1.2741)`, lies
    in `JointRCTauBox` and not in `TauBox`. -/
theorem jointHighCorner_mem :
    JointRCTauBox (16886 / 10000) (3915 / 100000) (8779 / 10) (-12741 / 10000) ∧
      ¬ TauBox (16886 / 10000) (3915 / 100000) (8779 / 10) (-12741 / 10000) := by
  refine ⟨⟨?_, ?_, ?_, ?_⟩, fun h => ?_⟩
  · norm_num
  · norm_num
  · rw [neutron_lifetime_interval_eq]; norm_num
  · norm_num
  · have := h.2.1.1
    norm_num at this

/-- At the short corner, `|V_ud| ∈ [0.97313, 0.97314]` (true value `0.9731390`). -/
theorem vud_lowCorner_mem :
    vudFromLifetime (16888 / 10000) (4014 / 100000) (8789 / 10) (-12767 / 10000) ∈
      Set.Icc (97313 / 100000 : ℝ) (97314 / 100000) :=
  vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- At the long corner, `|V_ud| ∈ [0.97560, 0.97561]` (true value `0.9756060`). -/
theorem vud_highCorner_mem :
    vudFromLifetime (16886 / 10000) (3970 / 100000) (8779 / 10) (-12741 / 10000) ∈
      Set.Icc (97560 / 100000 : ℝ) (97561 / 100000) :=
  vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- At the long corner of the joint box, `|V_ud| ∈ [0.97586, 0.97587]` (true value
    `0.9758641`). -/
theorem vud_jointHighCorner_mem :
    vudFromLifetime (16886 / 10000) (3915 / 100000) (8779 / 10) (-12741 / 10000) ∈
      Set.Icc (97586 / 100000 : ℝ) (97587 / 100000) :=
  vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- The lower edge `0.9731` of the `TauBox` band cannot be raised to `0.97314`: the short
    corner of the box falls below it. -/
theorem band_lower_edge_sharp :
    ¬ ∀ f rc τ lam : ℝ, TauBox f rc τ lam →
      vudFromLifetime f rc τ lam ∈ Set.Icc (97314 / 100000 : ℝ) (9757 / 10000) := by
  intro h
  have h1 := (h _ _ _ _ lowCorner_mem_tauBox).1
  have h2 := vud_lowCorner_mem.2
  have h3 : vudFromLifetime (16888 / 10000) (4014 / 100000) (8789 / 10) (-12767 / 10000) ≠
      97314 / 100000 := by
    intro heq
    have hsq : vudFromLifetime (16888 / 10000) (4014 / 100000) (8789 / 10)
        (-12767 / 10000) ^ 2 = (97314 / 100000) ^ 2 := by rw [heq]
    rw [vudFromLifetime_sq _ (by norm_num) (by norm_num) (by norm_num)] at hsq
    have hD : (0 : ℝ) < 16888 / 10000 * (1 + 4014 / 100000) * (8789 / 10) *
        (1 + 3 * (-12767 / 10000) ^ 2) := by norm_num
    rw [div_eq_iff hD.ne'] at hsq
    have := masterK_mem.2
    norm_num at hsq this
    linarith
  exact h3 (le_antisymm h2 h1)

/-- The upper edge `0.9757` of the `TauBox` band cannot be lowered to `0.97560`: the long
    corner of the box lies above it. -/
theorem band_upper_edge_sharp :
    ¬ ∀ f rc τ lam : ℝ, TauBox f rc τ lam →
      vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (97560 / 100000) := by
  intro h
  have h1 := (h _ _ _ _ highCorner_mem_tauBox).2
  have h2 := vud_highCorner_mem.1
  have h3 : vudFromLifetime (16886 / 10000) (3970 / 100000) (8779 / 10) (-12741 / 10000) ≠
      97560 / 100000 := by
    intro heq
    have hsq : vudFromLifetime (16886 / 10000) (3970 / 100000) (8779 / 10)
        (-12741 / 10000) ^ 2 = (97560 / 100000) ^ 2 := by rw [heq]
    rw [vudFromLifetime_sq _ (by norm_num) (by norm_num) (by norm_num)] at hsq
    have hD : (0 : ℝ) < 16886 / 10000 * (1 + 3970 / 100000) * (8779 / 10) *
        (1 + 3 * (-12741 / 10000) ^ 2) := by norm_num
    rw [div_eq_iff hD.ne'] at hsq
    have := masterK_mem.1
    norm_num at hsq this
    linarith
  exact h3 (le_antisymm h1 h2)

/-- Widening `RC` to cover Czarnecki, Marciano & Sirlin's 2019 value really does widen the
    band: on `JointRCTauBox` the `TauBox` upper edge `0.9757` fails, because the joint
    box's long corner gives at least `0.97586`. -/
theorem jointRC_band_exceeds_tauBox_band :
    ¬ ∀ f rc τ lam : ℝ, JointRCTauBox f rc τ lam →
      vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) := by
  intro h
  have h1 := (h _ _ _ _ jointHighCorner_mem.1).2
  have h2 := vud_jointHighCorner_mem.1
  linarith

/-! ## Central value -/

/-- `|V_ud|` from the central inputs: `f = 1.6887`, `RC = 0.03992`,
    `τ = neutron_lifetime.value = 878.4 s`, `λ = −1.2754`. -/
noncomputable def vudCentral : ℝ :=
  vudFromLifetime phaseSpaceF radCorrDR neutron_lifetime.value lambdaPDG

/-- **`|V_ud| ∈ [0.97437, 0.97438]` at the central inputs** (true value `0.9743713`). -/
theorem vudCentral_mem : vudCentral ∈ Set.Icc (97437 / 100000 : ℝ) (97438 / 100000) := by
  unfold vudCentral
  simp only [phaseSpaceF, radCorrDR, lambdaPDG, neutron_lifetime]
  push_cast
  exact vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- The central value is within `0.00003` of the global-fit `ckm_vud.value = 0.97435`
    (the true difference is `0.0000213`). This is far inside the band's `0.0026` width,
    so it is agreement, not a precision test. -/
theorem vudCentral_near_ckm_vud :
    |vudCentral - (ckm_vud.value : ℝ)| ≤ 3 / 100000 := by
  obtain ⟨h1, h2⟩ := vudCentral_mem
  simp only [ckm_vud]
  push_cast
  rw [abs_le]
  constructor <;> linarith

/-! ## Registry entry -/

/-- Phantom type for `|V_ud|` inferred from the neutron lifetime through the master
    formula. -/
inductive CKMVudNeutronTest : Type

/-- Band `[0.9731, 0.9757]`: the rational outer enclosure of `vudFromLifetime` over
    `TauBox` (`vudFromLifetime_mem_box`). Measurement: the PDG 2022 CKM global fit
    `ckm_vud = 0.97435 ± 0.00016`. Not independent of `NeutronLifetimeMasterFormulaTest`:
    both entries test the same master-formula relation. -/
noncomputable instance : TestablePrediction CKMVudNeutronTest where
  theoreticalBound := Set.Icc (9731 / 10000 : ℝ) (9757 / 10000)
  measurement := ckm_vud

/-- `[0.97419, 0.97451] ⊆ [0.9731, 0.9757]`: the global-fit `|V_ud|` interval lies inside
    the band inferred from the neutron lifetime. -/
theorem ckmVudNeutronTest_consistent :
    TestablePrediction.isConsistent (alpha := CKMVudNeutronTest) := by
  change ckm_vud.consistentWith (Set.Icc (9731 / 10000 : ℝ) (9757 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [ckm_vud]

/-- The global-fit interval sits more than `0.001` inside the band on each side
    (`0.00109` below, `0.00119` above). -/
theorem ckm_vud_margin :
    (9731 / 10000 : ℝ) + 1 / 1000 < (ckm_vud.value : ℝ) - ckm_vud.uncertainty ∧
      (ckm_vud.value : ℝ) + ckm_vud.uncertainty + 1 / 1000 < 9757 / 10000 := by
  simp only [ckm_vud]
  push_cast
  constructor <;> norm_num

/-! ## Controls -/

/-- **Control: the direct superallowed `|V_ud|` is also inside the band.** The PDG 2022
    direct value `0.97373 ± 0.00031` spans `[0.97342, 0.97404] ⊆ [0.9731, 0.9757]`. -/
theorem vudDirect_mem_band :
    (9731 / 10000 : ℝ) ≤ (vudDirect : ℝ) - 31 / 100000 ∧
      (vudDirect : ℝ) + 31 / 100000 ≤ 9757 / 10000 := by
  simp only [vudDirect]
  push_cast
  constructor <;> norm_num

/-- **Dropping the radiative correction** (`RC = 0`) gives `|V_ud| ∈ [0.99362, 0.99363]`,
    above the band: the 4% correction is load-bearing. -/
theorem vud_without_radiative_correction_mem :
    vudFromLifetime phaseSpaceF 0 neutron_lifetime.value lambdaPDG ∈
      Set.Icc (99362 / 100000 : ℝ) (99363 / 100000) := by
  simp only [phaseSpaceF, lambdaPDG, neutron_lifetime]
  push_cast
  exact vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- **The pre-2002 axial coupling** `|λ| = 1.2637` gives `|V_ud| ∈ [0.98184, 0.98185]`,
    above the band. -/
theorem vud_pre2002_gA_mem :
    vudFromLifetime phaseSpaceF radCorrDR neutron_lifetime.value lambdaPre2002 ∈
      Set.Icc (98184 / 100000 : ℝ) (98185 / 100000) := by
  simp only [phaseSpaceF, radCorrDR, lambdaPre2002, neutron_lifetime]
  push_cast
  exact vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- **The NIST beam lifetime** `887.7 s` gives `|V_ud| ∈ [0.96925, 0.96926]`, below the
    band and below the direct superallowed range `[0.97342, 0.97404]`. -/
theorem vud_from_beam_lifetime_mem :
    vudFromLifetime phaseSpaceF radCorrDR beamLifetime lambdaPDG ∈
      Set.Icc (96925 / 100000 : ℝ) (96926 / 100000) := by
  simp only [phaseSpaceF, radCorrDR, lambdaPDG, beamLifetime]
  push_cast
  exact vudFromLifetime_mem_Icc_of _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- All three controls miss the band `[0.9731, 0.9757]`. -/
theorem controls_miss_band :
    vudFromLifetime phaseSpaceF 0 neutron_lifetime.value lambdaPDG ∉
        Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) ∧
      vudFromLifetime phaseSpaceF radCorrDR neutron_lifetime.value lambdaPre2002 ∉
        Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) ∧
      vudFromLifetime phaseSpaceF radCorrDR beamLifetime lambdaPDG ∉
        Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) := by
  have h1 := vud_without_radiative_correction_mem.1
  have h2 := vud_pre2002_gA_mem.1
  have h3 := vud_from_beam_lifetime_mem.2
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩
  · linarith [h.2]
  · linarith [h.2]
  · linarith [h.1]

/-- `√(1.2² + 1.9²) ≤ 2.25`, so the beam's lower one-deviation edge is at least
    `885.45 s`. -/
theorem beam_lower_edge_ge :
    (88545 / 100 : ℝ) ≤ (beamLifetime : ℝ) - Real.sqrt ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) := by
  have h : Real.sqrt ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) ≤ 225 / 100 := by
    rw [Real.sqrt_le_left (by norm_num)]
    simp only [beamStat, beamSyst]
    push_cast
    norm_num
  simp only [beamLifetime] at h ⊢
  push_cast at h ⊢
  linarith

/-- **Every lifetime at or above `885.45 s` gives `|V_ud|` below the band.** For `f`, `RC`
    and `λ` anywhere in the `JointRCTauBox` ranges (`f ∈ [1.6886, 1.6888]`,
    `RC ∈ [0.03915, 0.04014]`, `λ ∈ [−1.2767, −1.2741]`) and every `τ ≥ 885.45 s`,
    `vudFromLifetime f rc τ lam ≤ 0.9717 < 0.9731`. The `f`, `RC` and `λ` ranges are
    hypotheses; the statement says nothing outside them. The bound is close to tight: at the
    largest-`|V_ud|` corner `(1.6886, 0.03915, 885.45 s, −1.2741)` the value is about
    `0.9716948` (exact-rational Python recheck, not a kernel statement), about `0.000005`
    below `0.9717`, and `tau_threshold_sharp` shows in the kernel that the threshold
    cannot be lowered to `885.44 s`. -/
theorem vud_below_band_of_tau_ge {f rc τ lam : ℝ}
    (hf : f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000))
    (hr : rc ∈ Set.Icc (3915 / 100000 : ℝ) (4014 / 100000))
    (hl : lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000))
    (ht : 88545 / 100 ≤ τ) :
    vudFromLifetime f rc τ lam ≤ 9717 / 10000 := by
  have hD := tauDenom_mem hf hr ⟨ht, le_refl τ⟩ hl (by norm_num) (by norm_num) (by norm_num)
  have hDpos : 0 < f * (1 + rc) * τ * (1 + 3 * lam ^ 2) :=
    lt_of_lt_of_le (by norm_num) hD.1
  refine (vudFromLifetime_mem_Icc_of f rc τ lam 0 (9717 / 10000) (by norm_num) hDpos
    (by linarith) ?_).2
  linarith [hD.1]

/-- **The beam value and everything above its lower edge give `|V_ud|` below the band.**
    For `f`, `RC` and `λ` anywhere in the `JointRCTauBox` ranges and every `τ` at or above
    the beam's lower one-deviation edge `887.7 − √(1.2² + 1.9²) s ≈ 885.4528 s`,
    `vudFromLifetime ≤ 0.9717 < 0.9731`. A corollary of `vud_below_band_of_tau_ge`
    through `beam_lower_edge_ge` (`885.45 s` is at or below that edge); the threshold
    form `vud_below_band_of_tau_ge` also covers `τ ∈ [885.45, 885.4528) s`. -/
theorem vud_below_band_of_beam_range {f rc τ lam : ℝ}
    (hf : f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000))
    (hr : rc ∈ Set.Icc (3915 / 100000 : ℝ) (4014 / 100000))
    (hl : lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000))
    (hτ : (beamLifetime : ℝ) - Real.sqrt ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2) ≤ τ) :
    vudFromLifetime f rc τ lam ≤ 9717 / 10000 :=
  vud_below_band_of_tau_ge hf hr hl (beam_lower_edge_ge.trans hτ)

/-- **The `885.45 s` threshold of `vud_below_band_of_tau_ge` is sharp to `0.01 s`.** The
    same statement with threshold `885.44 s` is false: at
    `(1.6886, 0.03915, 885.44 s, −1.2741)`, whose `f`, `RC` and `λ` lie in the
    `JointRCTauBox` ranges, `vudFromLifetime > 0.9717` (the value is about `0.9717002`;
    the kernel uses only `K ≥ 8611.2525`). -/
theorem tau_threshold_sharp :
    ¬ ∀ f rc τ lam : ℝ, f ∈ Set.Icc (16886 / 10000 : ℝ) (16888 / 10000) →
      rc ∈ Set.Icc (3915 / 100000 : ℝ) (4014 / 100000) →
      lam ∈ Set.Icc (-12767 / 10000 : ℝ) (-12741 / 10000) → 88544 / 100 ≤ τ →
      vudFromLifetime f rc τ lam ≤ 9717 / 10000 := by
  intro h
  have h1 := h (16886 / 10000) (3915 / 100000) (88544 / 100) (-12741 / 10000)
    (by norm_num) (by norm_num) (by norm_num) le_rfl
  have hsq := pow_le_pow_left₀ (vudFromLifetime_nonneg _ _ _ _) h1 2
  rw [vudFromLifetime_sq _ (by norm_num) (by norm_num) (by norm_num)] at hsq
  have hD : (0 : ℝ) < 16886 / 10000 * (1 + 3915 / 100000) * (88544 / 100) *
      (1 + 3 * (-12741 / 10000) ^ 2) := by norm_num
  rw [div_le_iff₀ hD] at hsq
  have := masterK_mem.1
  norm_num at hsq this
  linarith

/-! ## Summary -/

/-- **`|V_ud|` from the neutron lifetime in one statement**: the inverse round-trips for
    positive inputs; every input in `TauBox` gives `|V_ud| ∈ [0.9731, 0.9757]` and every
    input in `JointRCTauBox` gives `[0.9731, 0.9759]`; the central value is in
    `[0.97437, 0.97438]`; and the global-fit `ckm_vud` interval is consistent with the
    `TauBox` band. -/
theorem ckm_vud_from_neutron_lifetime_verdict :
    (∀ f rc τ lam : ℝ, 0 < f → 0 < 1 + rc → 0 < τ →
      lifetimeAt f rc (vudFromLifetime f rc τ lam) lam = τ) ∧
    (∀ f rc τ lam : ℝ, TauBox f rc τ lam →
      vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (9757 / 10000)) ∧
    (∀ f rc τ lam : ℝ, JointRCTauBox f rc τ lam →
      vudFromLifetime f rc τ lam ∈ Set.Icc (9731 / 10000 : ℝ) (9759 / 10000)) ∧
    vudCentral ∈ Set.Icc (97437 / 100000 : ℝ) (97438 / 100000) ∧
    TestablePrediction.isConsistent (alpha := CKMVudNeutronTest) :=
  ⟨fun _ _ _ lam hf hr hτ => lifetimeAt_vudFromLifetime lam hf hr hτ,
   fun _ _ _ _ h => vudFromLifetime_mem_box h,
   fun _ _ _ _ h => vudFromLifetime_mem_jointRCBox h,
   vudCentral_mem, ckmVudNeutronTest_consistent⟩

/-! ## Checks and instances -/

#check vudFromLifetime
#check lifetimeAt_vudFromLifetime
#check vudFromLifetime_lifetimeAt
#check lifetimeAt_eq_iff
#check vudFromLifetime_mem_box
#check vudFromLifetime_mem_jointRCBox
#check ckmVudNeutronTest_consistent
#check ckm_vud_from_neutron_lifetime_verdict
#check vud_below_band_of_tau_ge
#check tau_threshold_sharp

/-- Inverting the wave-2 central prediction `tauPredicted` returns the global-fit
    `|V_ud| = 0.97435` exactly. -/
example : vudFromLifetime phaseSpaceF radCorrDR tauPredicted lambdaPDG = ckm_vud.value := by
  unfold tauPredicted
  exact vudFromLifetime_lifetimeAt _ (by norm_num [phaseSpaceF])
    (by norm_num [radCorrDR]) (by norm_num [ckm_vud])

/-- The box theorem at the central inputs recovers a (weaker) enclosure of `vudCentral`. -/
example : vudCentral ∈ Set.Icc (9731 / 10000 : ℝ) (9757 / 10000) :=
  vudFromLifetime_mem_box central_mem_tauBox

/-- The joint box at Czarnecki, Marciano & Sirlin's own central `RC = 0.03947`. -/
example : vudFromLifetime phaseSpaceF radCorrCMS19 neutron_lifetime.value lambdaPDG ≤
    9759 / 10000 := by
  refine (vudFromLifetime_mem_jointRCBox ⟨?_, ?_, Measurement.value_mem_interval _, ?_⟩).2 <;>
    simp only [phaseSpaceF, radCorrCMS19, lambdaPDG, Set.mem_Icc] <;> push_cast <;> norm_num

/-- Sign of `λ` is invisible: the central value with `λ = +1.2754`. -/
example : vudFromLifetime phaseSpaceF radCorrDR neutron_lifetime.value (-lambdaPDG) =
    vudCentral := by
  rw [vudFromLifetime_neg_lambda]
  rfl

/-- The beam value itself satisfies the hypothesis of `vud_below_band_of_beam_range`. -/
example : vudFromLifetime phaseSpaceF radCorrDR beamLifetime lambdaPDG ≤ 9717 / 10000 := by
  refine vud_below_band_of_beam_range ?_ ?_ ?_ ?_
  · simp only [phaseSpaceF, Set.mem_Icc]; push_cast; norm_num
  · simp only [radCorrDR, Set.mem_Icc]; push_cast; norm_num
  · simp only [lambdaPDG, Set.mem_Icc]; push_cast; norm_num
  · have := Real.sqrt_nonneg ((beamStat : ℝ) ^ 2 + (beamSyst : ℝ) ^ 2)
    linarith

assert_pure_kernel masterK_pos
assert_pure_kernel vudFromLifetime_nonneg
assert_pure_kernel vudFromLifetime_neg_lambda
assert_pure_kernel vudFromLifetime_sq
assert_pure_kernel vudFromLifetime_pos
assert_pure_kernel lifetimeAt_vudFromLifetime
assert_pure_kernel vudFromLifetime_lifetimeAt
assert_pure_kernel lifetimeAt_eq_iff
assert_pure_kernel lifetimeAt_neg_vudFromLifetime
assert_pure_kernel vudFromLifetime_mem_Icc_of
assert_pure_kernel tauDenom_mem
assert_pure_kernel neutron_lifetime_interval_eq
assert_pure_kernel ckm_vud_interval_eq
assert_pure_kernel inputBox_iff_tauBox
assert_pure_kernel tauBox_subset_jointRCTauBox
assert_pure_kernel central_mem_tauBox
assert_pure_kernel vudFromLifetime_mem_box
assert_pure_kernel vudFromLifetime_mem_jointRCBox
assert_pure_kernel lowCorner_mem_tauBox
assert_pure_kernel highCorner_mem_tauBox
assert_pure_kernel jointHighCorner_mem
assert_pure_kernel vud_lowCorner_mem
assert_pure_kernel vud_highCorner_mem
assert_pure_kernel vud_jointHighCorner_mem
assert_pure_kernel band_lower_edge_sharp
assert_pure_kernel band_upper_edge_sharp
assert_pure_kernel jointRC_band_exceeds_tauBox_band
assert_pure_kernel vudCentral_mem
assert_pure_kernel vudCentral_near_ckm_vud
assert_pure_kernel ckmVudNeutronTest_consistent
assert_pure_kernel ckm_vud_margin
assert_pure_kernel vudDirect_mem_band
assert_pure_kernel vud_without_radiative_correction_mem
assert_pure_kernel vud_pre2002_gA_mem
assert_pure_kernel vud_from_beam_lifetime_mem
assert_pure_kernel controls_miss_band
assert_pure_kernel beam_lower_edge_ge
assert_pure_kernel vud_below_band_of_tau_ge
assert_pure_kernel vud_below_band_of_beam_range
assert_pure_kernel tau_threshold_sharp
assert_pure_kernel ckm_vud_from_neutron_lifetime_verdict

end PhysProof.CKMVudNeutron

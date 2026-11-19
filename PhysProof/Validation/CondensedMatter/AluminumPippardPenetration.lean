/- @dashboard
id: aluminum_pippard_penetration
label: Aluminium penetration depth: local London misses, Pippard's nonlocal limit lands in the band
domain: condensed_matter
phase: 10
difficulty: medium
blocks:
blockedBy: superconductor_test, condensed_matter_classics_test
desc: Evaluates the local London penetration depth λ_L² = m_e/(μ₀ n e²) of free-electron aluminium exactly (CODATA 2022 m_e and μ₀, SI-exact e, n = 18.06×10²⁸ m⁻³ from Ashcroft–Mermin Table 1.1) and proves λ_L lies in (12.504, 12.505) nm, below the cited [30, 70] nm band of LondonPenetrationAlTest and below the recorded 50 ± 5 nm. The miss holds for every electron density of at least 3.2×10²⁸ m⁻³ and fails at 3.1×10²⁸ m⁻³. Pippard's extreme-anomalous cube law λ³ = c·ξ₀·λ_L² is then stated for every ξ₀ in the coherence-length interval [1500, 1700] nm and every coefficient c between the specular value (8/9)³·√3/(2π) and the diffuse value √3/(2π): every real λ solving it lies in [35.6, 42] nm, inside [30, 70] and below 45 nm. Such a λ exists and is unique.
relevance: The [30, 70] nm band of LondonPenetrationAlTest is cited and the aluminium coherence length had been used only beside a literal λ_L = 16 nm. This module shows that the local free-electron formula cannot supply the band. Pippard's nonlocal correction, fed the in-tree coherence-length measurement, does land in it. Nonlocality is load-bearing for the band claim. The prediction stays below the recorded 1σ interval [45, 55] nm, and theorems below show that this residual depends on the coefficient and on the λ_L input.
diffRationale: Exact rational arithmetic on cited inputs; √3 and π enter through rational brackets (Mathlib's six-digit π bounds); cube roots are avoided by stating every Pippard result on the cube and using the strict monotonicity of x ↦ x³.
ref: A. B. Pippard, Proc. R. Soc. Lond. A 216, 547 (1953), doi:10.1098/rspa.1953.0040; N. W. Ashcroft & N. D. Mermin, Solid State Physics (1976), Table 1.1; G. E. H. Reuter & E. H. Sondheimer, Proc. R. Soc. Lond. A 195, 336 (1948), doi:10.1098/rspa.1948.0123; J. Gao, PhD thesis, Caltech (2008), doi:10.7907/RAT0-VM75
-/

/- PLAIN
A superconductor pushes a magnetic field out, but the field still leaks in a short
distance before it dies away. The simplest theory, due to the London brothers, says
the leak depth depends only on how many free electrons the metal has. For aluminium,
with three free electrons per atom, that recipe gives about 12.5 nanometres. The
recorded value is about 50 nanometres, and the comparison band runs from 30 to 70.
The simple recipe misses by a factor of four. Aluminium's Cooper pairs are huge, about
1600 nanometres across, far larger than the leak depth, so the electrons respond to the
field averaged over a long stretch instead of point by point. Pippard's 1953 correction
accounts for that averaging. Fed the measured pair size, it gives 36 to 42 nanometres,
depending on how electrons bounce off the surface. That lands inside the band, though still a
little below the recorded value.
confidence: 80
breaks: The London formula, the Pippard cube law and the surface-scattering coefficients are quoted, not derived from BCS theory here. The file proves the arithmetic: where those formulas land on cited inputs. It does not explain the remaining gap to 50 nm.
-/

import PhysProof.Validation.CondensedMatter.SuperconductorTest
import PhysProof.Validation.CondensedMatter.CondensedMatterClassicsTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Aluminium penetration depth: local London misses, Pippard's nonlocal limit lands

One-line answer: the local London depth of free-electron aluminium lies in
`(12.504, 12.505) nm`, outside the cited `[30, 70] nm` band of `LondonPenetrationAlTest`.
Pippard's extreme-anomalous limit uses the in-tree coherence length
`ξ₀ ∈ [1500, 1700] nm`. It puts the depth in `[35.6, 42] nm`, inside the band and below
the recorded 1σ interval `[45, 55] nm`.

## The formulas

* **Local London.** `λ_L² = m / (μ₀ n e²)` (SI), the London depth of a free-electron gas
  of density `n` with every electron superconducting (zero temperature). `londonDepthSq`
  is this formula. `londonDepthNm n` is `√(10¹⁸ λ_L²)`, the depth in nanometres.
* **Pippard, extreme anomalous limit.** When the coherence length is much longer than the
  penetration depth, the field-current kernel can be replaced by its large-`q` tail
  `K(q) = K∞ / q` with `K∞ = 3π / (4 ξ₀ λ_L²)`. The tail comes from Pippard's kernel
  `3 e^{-r/ξ} r̂ r̂ / (4π ξ₀ r²)`, Pippard (1953), Eq. (1.35) of Arovas's lecture notes
  (UCSD Physics 239, 2014). Two surface conventions then give
  `λ³ = c · ξ₀ · λ_L²`:
  - diffuse electron scattering: `λ = π / ∫₀^∞ ln(1 + K(q)/q²) dq`
    (Reuter & Sondheimer 1948; Gao 2008, Eqs. 2.36, 2.39 and 2.44). With
    `∫₀^∞ ln(1 + x⁻³) dx = 2π/√3` this gives `c = √3/(2π)` (`pippardDiffuseCoeff`);
  - specular reflection: `λ = (2/π) ∫₀^∞ dq / (q² + K(q))` (Gao 2008, Eq. 2.35). With
    `∫₀^∞ x dx / (x³ + 1) = 2π/(3√3)` this gives `c = (8/9)³ · √3/(2π)`
    (`pippardSpecularCoeff`).
  The diffuse value `(√3/(2π))^{1/3} = (3/(4π²))^{1/6}` is the coefficient that Arovas's
  notes attribute to Pippard (1953).

**Correction to the scouting note.** The work item called `√3/(2π)` the specular
coefficient and said diffuse scattering multiplies the depth by `9/8`, giving about 46 nm.
The formulas above give the reverse. `√3/(2π)` is the diffuse coefficient and specular
reflection multiplies the depth by `8/9` (`specular_eq_eight_ninths_diffuse`). The 46 nm
figure applies the `9/8` twice. `ninthEighths_variant_enters_measurement` records where
that variant would land.

## Inputs (cited)

* `electronMassSI = 9.1093837139 × 10⁻³¹ kg` and
  `vacuumPermeabilitySI = 1.25663706127 × 10⁻⁶ N A⁻²` (CODATA 2022, read from the NIST
  constants pages in this run); `elementaryChargeSI = 1.602176634 × 10⁻¹⁹ C` (SI-exact).
* `aluminumElectronDensity = 18.06 × 10²⁸ m⁻³`: three conduction electrons per atom,
  Ashcroft & Mermin Table 1.1. The book was not open in this run, so the value is cited.
  HyperPhysics quotes 18.1 × 10²⁸ m⁻³ from the same table. The miss
  (`londonDepthNm_lt_30`) holds for every density of at least 3.2 × 10²⁸ m⁻³, so it does
  not rest on these digits.
* `ξ₀`: the measurement interval of `aluminum_coherence_length` (`1600 ± 100 nm`,
  Tinkham, cited in `CondensedMatterClassicsTest`).

## What is proved (sorry-free, standard axioms only)

* `londonDepthSqNm_bracket`, `londonDepthNm_bracket`: `156.36 < λ_L² < 156.37 nm²` and
  `12.504 < λ_L < 12.505 nm` at the cited density.
* `londonDepthNm_lt_30`: `λ_L < 30 nm` for every density `n ≥ 3.2 × 10²⁸ m⁻³`.
* `londonDepthNm_misses`: for every such density, `λ_L` lies below every point of the
  `[30, 70] nm` band and of the measurement interval `[45, 55] nm`, so it belongs to
  neither. `aluminumLondonDepth_misses` is the cited-density instance.
* `cube_bounds_of_product`: if `λ³ = c ξ L` and `c`, `ξ`, `L` lie in nonnegative intervals,
  then `λ` lies between the cube roots of the extreme products. No sign hypothesis on `λ`
  is needed, because `x ↦ x³` is strictly monotone on all of `ℝ`.
* `pippard_depth_mem`: for every `ξ₀` in the coherence-length interval, every coefficient
  `c` with `pippardSpecularCoeff ≤ c ≤ pippardDiffuseCoeff`, and every real `λ` with
  `λ³ = c ξ₀ λ_L²`, `35.6 ≤ λ ≤ 42` (nm).
* `pippardDiffuse_depth_mem`: diffuse coefficient, `40 ≤ λ ≤ 42`.
  `pippardSpecular_depth_mem`: specular coefficient, `35.6 ≤ λ ≤ 37.3`.
* `pippard_in_band_below_measurement`: under the hypotheses of `pippard_depth_mem`, `λ`
  lies in the `[30, 70]` band, `λ < 45`, and `λ` lies below every point of the
  measurement interval `[45, 55]`.
* `pippard_exists_unique`: for every such `ξ₀` and `c`, exactly one real `λ` solves the
  cube law, namely `pippardDepth c ξ₀ λ_L² = (c ξ₀ λ_L²)^{1/3}`. The universal statements
  above are therefore not vacuous.
* `pippard_enhancement`: `2.8 < λ / λ_L < 3.4`. Nonlocality makes the depth about three
  times the local value.
* `pippard_regime_selfconsistent`: `λ / ξ₀ < 0.03`. The output satisfies the
  `λ ≪ ξ₀` condition that the extreme-anomalous limit assumes. This is a consistency
  check, not an error bound.
* `diffuse_cube_law`, `specular_cube_law`: the algebra from the cited integral constants
  and `k³ = K∞ = 3π/(4 ξ₀ λ_L²)` to the two coefficients. If `λ = π / (k · 2π/√3)`
  (diffuse) or `λ = (2/π)(2π/(3√3)) / k` (specular), then `λ³ = c ξ₀ λ_L²` with the
  stated `c`.
* `specular_eq_eight_ninths_diffuse`: the specular solution is `8/9` of the diffuse one.

## Controls (proved, so the conclusions above are not automatic)

* `londonDepthNm_in_band_at_31`: at `n = 3.1 × 10²⁸ m⁻³` the local London depth lies
  inside `[30, 70]`. `londonDepthNm_density_threshold_needed` shows the density
  hypothesis of `londonDepthNm_lt_30` cannot be lowered to `3.1 × 10²⁸`. The miss is a
  statement about aluminium's electron density, not a property of the formula.
* `pippard_coherence_hypothesis_needed`: without the coherence-length hypothesis the
  bound `λ ≤ 42` fails. At `ξ₀ = 2000 nm` the diffuse cube law has a solution above 42.
* `ninthEighths_variant_enters_measurement`: with the coefficient `(9/8)³ · √3/(2π)` (the
  scouting note's double-counted variant), every solution lies in `[45, 47.1]`, inside the
  1σ interval. The residual `λ < 45` rests on the coefficient.
* `pippard_with_literal_16nm`: with the literal `λ_L = 16 nm` that
  `cm_classics_s989_type_i_gl_kappa_and_free_electron_exclusion_matches_derived` uses,
  the diffuse solution lies in `[47, 49.4]` (inside `[45, 55]`) and the specular one in
  `[42, 43.9]`. The residual also rests on the `λ_L` input. This is a sensitivity
  statement. Nothing here derives 16 nm or claims agreement with the measurement.

## What is not proved

* None of the formulas is derived from BCS theory here: not the London equation, not
  Pippard's kernel and its large-`q` tail `K∞ = 3π/(4 ξ₀ λ_L²)`, not the
  Reuter–Sondheimer boundary formulas, and not the extreme-anomalous replacement of `K(q)`
  by its tail. The two integral constants `2π/√3` and `2π/(3√3)` are cited
  (Gao 2008 states the first). Both were checked numerically in this run, together with
  the large-`q` limit of Pippard's kernel. Neither is proved in Lean, and neither is the
  substitution `q = k x` that brings them in.
* Pippard's 1953 paper was not readable in this run (HTTP 403). The coefficient is
  attributed to it through Arovas's lecture notes. The diffuse/specular assignment rests
  on the formulas quoted from Gao (2008), not on the primary paper.
* Partially specular surfaces are not treated. `pippard_depth_mem` covers every
  coefficient between the two pure conventions, but this file does not prove that a
  partially specular surface yields such a coefficient.
* The inputs are cited literals and are not propagated with their uncertainties. Finite
  temperature, band structure (an effective mass or a Fermi-surface average in `λ_L`)
  and finite-`ξ₀/λ` corrections to the extreme limit are not analysed. The gap between
  the prediction and the recorded 50 nm is not explained.
* The module adds no `@experiment` entry and no `TestablePrediction` instance. It leaves
  `SuperconductorTest` and `CondensedMatterClassicsTest` unchanged.

Provenance: session 1062, task `claude-aluminum-london-pippard-penetration-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.AluminumPippardPenetration

/-! ## The local London depth -/

/-- **Local London penetration depth squared** (SI): `λ_L² = m / (μ₀ n e²)` for carriers
of mass `m`, density `n` and charge `e`, all of them superconducting. -/
noncomputable def londonDepthSq (m μ0 n e : ℝ) : ℝ := m / (μ0 * n * e ^ 2)

/-- CODATA 2022 electron mass `9.1093837139 × 10⁻³¹ kg` (cited). -/
noncomputable def electronMassSI : ℝ := 91093837139 / 10 ^ 41

/-- CODATA 2022 vacuum magnetic permeability `1.25663706127 × 10⁻⁶ N A⁻²` (cited). -/
noncomputable def vacuumPermeabilitySI : ℝ := 125663706127 / 10 ^ 17

/-- Elementary charge `1.602176634 × 10⁻¹⁹ C`, exact in the 2019 SI. -/
noncomputable def elementaryChargeSI : ℝ := 1602176634 / 10 ^ 28

/-- Free-electron density of aluminium, `18.06 × 10²⁸ m⁻³`: three conduction electrons
per atom (Ashcroft & Mermin, Table 1.1; cited). -/
noncomputable def aluminumElectronDensity : ℝ := 1806 * 10 ^ 26

/-- The local London depth squared in nm² for free electrons of density `n` (m⁻³). -/
noncomputable def londonDepthSqNm (n : ℝ) : ℝ :=
  10 ^ 18 * londonDepthSq electronMassSI vacuumPermeabilitySI n elementaryChargeSI

/-- The local London depth in nm for free electrons of density `n` (m⁻³). -/
noncomputable def londonDepthNm (n : ℝ) : ℝ := Real.sqrt (londonDepthSqNm n)

/-- The density-independent factor `10¹⁸ m_e / (μ₀ e²)` (nm² · m⁻³). -/
noncomputable def londonConstNm : ℝ :=
  10 ^ 18 * electronMassSI / (vacuumPermeabilitySI * elementaryChargeSI ^ 2)

/-- `λ_L² = londonConstNm / n`, for every `n` (both sides are `0` at `n = 0`). -/
theorem londonDepthSqNm_eq (n : ℝ) : londonDepthSqNm n = londonConstNm / n := by
  unfold londonDepthSqNm londonDepthSq londonConstNm
  ring

/-- **At the cited density, `156.36 nm² < λ_L² < 156.37 nm²`.** -/
theorem londonDepthSqNm_bracket :
    (15636 / 100 : ℝ) < londonDepthSqNm aluminumElectronDensity ∧
      londonDepthSqNm aluminumElectronDensity < 15637 / 100 := by
  rw [londonDepthSqNm_eq]
  unfold londonConstNm electronMassSI vacuumPermeabilitySI elementaryChargeSI
    aluminumElectronDensity
  constructor <;> norm_num

/-- **At the cited density, `12.504 nm < λ_L < 12.505 nm`.** -/
theorem londonDepthNm_bracket :
    (12504 / 1000 : ℝ) < londonDepthNm aluminumElectronDensity ∧
      londonDepthNm aluminumElectronDensity < 12505 / 1000 := by
  obtain ⟨h1, h2⟩ := londonDepthSqNm_bracket
  unfold londonDepthNm
  constructor
  · rw [Real.lt_sqrt (by norm_num)]
    have : (12504 / 1000 : ℝ) ^ 2 < 15636 / 100 := by norm_num
    linarith
  · rw [Real.sqrt_lt' (by norm_num)]
    have : (15637 / 100 : ℝ) < (12505 / 1000) ^ 2 := by norm_num
    linarith

/-- **`λ_L < 30 nm` for every density `n ≥ 3.2 × 10²⁸ m⁻³`**, about 18 % of the cited
free-electron density. One conduction electron per atom (`≈ 6.02 × 10²⁸ m⁻³`) is also
covered. -/
theorem londonDepthNm_lt_30 (n : ℝ) (hn : 32 * 10 ^ 27 ≤ n) : londonDepthNm n < 30 := by
  have hn0 : 0 < n := lt_of_lt_of_le (by norm_num) hn
  unfold londonDepthNm
  rw [Real.sqrt_lt' (by norm_num), londonDepthSqNm_eq, div_lt_iff₀ hn0]
  have hK : londonConstNm < 30 ^ 2 * (32 * 10 ^ 27) := by
    unfold londonConstNm electronMassSI vacuumPermeabilitySI elementaryChargeSI
    norm_num
  nlinarith

/-- **The local London miss, for every density `n ≥ 3.2 × 10²⁸ m⁻³`:** `λ_L` lies below
every point of the `[30, 70] nm` band of `LondonPenetrationAlTest` and below every point of
the measurement interval `[45, 55] nm` of `london_penetration_al`, so it belongs to
neither. -/
theorem londonDepthNm_misses (n : ℝ) (hn : 32 * 10 ^ 27 ≤ n) :
    (∀ x ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest),
        londonDepthNm n < x) ∧
      (∀ x ∈ london_penetration_al.interval, londonDepthNm n < x) ∧
      londonDepthNm n ∉ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      londonDepthNm n ∉ london_penetration_al.interval := by
  have hl := londonDepthNm_lt_30 n hn
  have hband : ∀ x ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest),
      londonDepthNm n < x := by
    intro x hx
    change x ∈ Set.Icc (30 : ℝ) 70 at hx
    exact lt_of_lt_of_le hl hx.1
  have hint : ∀ x ∈ london_penetration_al.interval, londonDepthNm n < x := by
    intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [london_penetration_al] at hx
    push_cast at hx
    linarith [hx.1]
  exact ⟨hband, hint, fun h => lt_irrefl _ (hband _ h), fun h => lt_irrefl _ (hint _ h)⟩

/-- **The miss at the cited aluminium density** (`18.06 × 10²⁸ m⁻³`). -/
theorem aluminumLondonDepth_misses :
    londonDepthNm aluminumElectronDensity < 30 ∧
      londonDepthNm aluminumElectronDensity ∉
        TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      londonDepthNm aluminumElectronDensity ∉ london_penetration_al.interval := by
  have hn : (32 * 10 ^ 27 : ℝ) ≤ aluminumElectronDensity := by
    unfold aluminumElectronDensity; norm_num
  exact ⟨londonDepthNm_lt_30 _ hn, (londonDepthNm_misses _ hn).2.2.1,
    (londonDepthNm_misses _ hn).2.2.2⟩

/-! ## Controls for the local miss -/

/-- **Control: the local formula can land in the band.** At `n = 3.1 × 10²⁸ m⁻³` the local
London depth lies inside `[30, 70] nm` (it is about 30.2 nm). So the miss above is a
statement about aluminium's electron density, not a property of the formula. -/
theorem londonDepthNm_in_band_at_31 :
    londonDepthNm (31 * 10 ^ 27) ∈
      TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) := by
  change londonDepthNm (31 * 10 ^ 27) ∈ Set.Icc (30 : ℝ) 70
  unfold londonDepthNm
  rw [londonDepthSqNm_eq]
  constructor
  · refine ((Real.lt_sqrt (by norm_num)).2 ?_).le
    unfold londonConstNm electronMassSI vacuumPermeabilitySI elementaryChargeSI
    norm_num
  · rw [Real.sqrt_le_left (by norm_num)]
    unfold londonConstNm electronMassSI vacuumPermeabilitySI elementaryChargeSI
    norm_num

/-- **Control: the density hypothesis does work.** The threshold `3.2 × 10²⁸ ≤ n` in
`londonDepthNm_lt_30` cannot be lowered to `3.1 × 10²⁸ ≤ n`. -/
theorem londonDepthNm_density_threshold_needed :
    ¬ ∀ n : ℝ, 31 * 10 ^ 27 ≤ n → londonDepthNm n < 30 := by
  intro H
  have h1 := H (31 * 10 ^ 27) le_rfl
  have h2 := londonDepthNm_in_band_at_31
  change londonDepthNm (31 * 10 ^ 27) ∈ Set.Icc (30 : ℝ) 70 at h2
  linarith [h2.1]

/-! ## Brackets for `√3`, `π` and the Pippard coefficients -/

theorem sqrt3_bracket :
    (17320508 / 10 ^ 7 : ℝ) < Real.sqrt 3 ∧ Real.sqrt 3 < 17320509 / 10 ^ 7 := by
  constructor
  · rw [Real.lt_sqrt (by norm_num)]; norm_num
  · rw [Real.sqrt_lt' (by norm_num)]; norm_num

theorem rat_lt_pi : (3141592 / 10 ^ 6 : ℝ) < Real.pi := by
  have := Real.pi_gt_d6
  norm_num at this ⊢
  linarith

theorem pi_lt_rat : Real.pi < 3141593 / 10 ^ 6 := by
  have := Real.pi_lt_d6
  norm_num at this ⊢
  linarith

/-- **Diffuse-scattering coefficient** of Pippard's extreme-anomalous cube law,
`√3 / (2π)`; `λ³ = (√3/(2π)) ξ₀ λ_L²` (cited; see the module header). -/
noncomputable def pippardDiffuseCoeff : ℝ := Real.sqrt 3 / (2 * Real.pi)

/-- **Specular-reflection coefficient** of the extreme-anomalous cube law,
`(8/9)³ · √3/(2π)` (cited; see the module header). -/
noncomputable def pippardSpecularCoeff : ℝ := (8 / 9) ^ 3 * pippardDiffuseCoeff

theorem pippardDiffuseCoeff_bracket :
    (27566 / 10 ^ 5 : ℝ) < pippardDiffuseCoeff ∧ pippardDiffuseCoeff < 27567 / 10 ^ 5 := by
  obtain ⟨hs1, hs2⟩ := sqrt3_bracket
  have hp1 := rat_lt_pi
  have hp2 := pi_lt_rat
  have hpi : 0 < Real.pi := Real.pi_pos
  unfold pippardDiffuseCoeff
  constructor
  · rw [lt_div_iff₀ (by positivity)]; linarith
  · rw [div_lt_iff₀ (by positivity)]; linarith

theorem pippardSpecularCoeff_bracket :
    (8 / 9) ^ 3 * (27566 / 10 ^ 5 : ℝ) < pippardSpecularCoeff ∧
      pippardSpecularCoeff < (8 / 9) ^ 3 * (27567 / 10 ^ 5) := by
  obtain ⟨h1, h2⟩ := pippardDiffuseCoeff_bracket
  unfold pippardSpecularCoeff
  constructor <;> nlinarith

theorem pippardSpecularCoeff_le_diffuse : pippardSpecularCoeff ≤ pippardDiffuseCoeff := by
  have h := pippardDiffuseCoeff_bracket.1
  unfold pippardSpecularCoeff
  nlinarith

/-! ## Pippard's extreme-anomalous cube law -/

/-- **Cube-root bounds without cube roots.** If `λ³ = c ξ L` and `c`, `ξ`, `L` lie in
intervals with nonnegative lower ends, then `λ` lies between any `lo` and `hi` whose cubes
bracket the extreme products. No sign hypothesis on `λ` is needed: `x ↦ x³` is strictly
monotone on `ℝ`. -/
theorem cube_bounds_of_product {c ξ L lam c₀ c₁ ξ₀ ξ₁ L₀ L₁ lo hi : ℝ}
    (hc₀ : 0 ≤ c₀) (hξ₀ : 0 ≤ ξ₀) (hL₀ : 0 ≤ L₀)
    (hc : c₀ ≤ c ∧ c ≤ c₁) (hξ : ξ₀ ≤ ξ ∧ ξ ≤ ξ₁) (hL : L₀ ≤ L ∧ L ≤ L₁)
    (hlo : lo ^ 3 ≤ c₀ * ξ₀ * L₀) (hhi : c₁ * ξ₁ * L₁ ≤ hi ^ 3)
    (hrel : lam ^ 3 = c * ξ * L) : lo ≤ lam ∧ lam ≤ hi := by
  have hodd : Odd 3 := by decide
  have hc0 : 0 ≤ c := hc₀.trans hc.1
  have hξ0 : 0 ≤ ξ := hξ₀.trans hξ.1
  have hL0 : 0 ≤ L := hL₀.trans hL.1
  have hc1 : 0 ≤ c₁ := hc0.trans hc.2
  have hξ1 : 0 ≤ ξ₁ := hξ0.trans hξ.2
  have h1 : c₀ * ξ₀ * L₀ ≤ c * ξ * L :=
    mul_le_mul (mul_le_mul hc.1 hξ.1 hξ₀ hc0) hL.1 hL₀ (mul_nonneg hc0 hξ0)
  have h2 : c * ξ * L ≤ c₁ * ξ₁ * L₁ :=
    mul_le_mul (mul_le_mul hc.2 hξ.2 hξ0 hc1) hL.2 hL0 (mul_nonneg hc1 hξ1)
  constructor
  · exact hodd.pow_le_pow.mp (by rw [hrel]; linarith)
  · exact hodd.pow_le_pow.mp (by rw [hrel]; linarith)

/-- The aluminium coherence-length measurement interval is `[1500, 1700] nm`. -/
theorem coherence_interval_bounds {ξ : ℝ} (hξ : ξ ∈ aluminum_coherence_length.interval) :
    1500 ≤ ξ ∧ ξ ≤ 1700 := by
  rw [Measurement.interval, Set.mem_Icc] at hξ
  simp only [aluminum_coherence_length] at hξ
  push_cast at hξ
  constructor <;> linarith [hξ.1, hξ.2]

/-- **Pippard depth, both surface conventions and everything between.** For every `ξ₀` in
the aluminium coherence-length interval `[1500, 1700] nm`, every coefficient `c` from the
specular value to the diffuse value, and every real `λ` with `λ³ = c · ξ₀ · λ_L²`
(free-electron `λ_L²` at the cited density), `35.6 nm ≤ λ ≤ 42 nm`. -/
theorem pippard_depth_mem {c ξ lam : ℝ}
    (hc : pippardSpecularCoeff ≤ c ∧ c ≤ pippardDiffuseCoeff)
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = c * ξ * londonDepthSqNm aluminumElectronDensity) :
    (356 / 10 : ℝ) ≤ lam ∧ lam ≤ 42 := by
  obtain ⟨hs1, -⟩ := pippardSpecularCoeff_bracket
  obtain ⟨-, hd2⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hL1, hL2⟩ := londonDepthSqNm_bracket
  exact cube_bounds_of_product (c₀ := (8 / 9) ^ 3 * (27566 / 10 ^ 5)) (c₁ := 27567 / 10 ^ 5)
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hs1.le.trans hc.1, hc.2.trans hd2.le⟩ (coherence_interval_bounds hξ) ⟨hL1.le, hL2.le⟩
    (by norm_num) (by norm_num) hrel

/-- **Diffuse convention: `40 nm ≤ λ ≤ 42 nm`** for every `ξ₀` in `[1500, 1700] nm` and
every real solution `λ` of `λ³ = (√3/(2π)) ξ₀ λ_L²`. -/
theorem pippardDiffuse_depth_mem {ξ lam : ℝ} (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = pippardDiffuseCoeff * ξ * londonDepthSqNm aluminumElectronDensity) :
    (40 : ℝ) ≤ lam ∧ lam ≤ 42 := by
  obtain ⟨hd1, hd2⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hL1, hL2⟩ := londonDepthSqNm_bracket
  exact cube_bounds_of_product (c₀ := 27566 / 10 ^ 5) (c₁ := 27567 / 10 ^ 5)
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hd1.le, hd2.le⟩ (coherence_interval_bounds hξ) ⟨hL1.le, hL2.le⟩
    (by norm_num) (by norm_num) hrel

/-- **Specular convention: `35.6 nm ≤ λ ≤ 37.3 nm`** for every `ξ₀` in `[1500, 1700] nm`
and every real solution `λ` of `λ³ = (8/9)³ (√3/(2π)) ξ₀ λ_L²`. -/
theorem pippardSpecular_depth_mem {ξ lam : ℝ} (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = pippardSpecularCoeff * ξ * londonDepthSqNm aluminumElectronDensity) :
    (356 / 10 : ℝ) ≤ lam ∧ lam ≤ 373 / 10 := by
  obtain ⟨hs1, hs2⟩ := pippardSpecularCoeff_bracket
  obtain ⟨hL1, hL2⟩ := londonDepthSqNm_bracket
  exact cube_bounds_of_product (c₀ := (8 / 9) ^ 3 * (27566 / 10 ^ 5))
    (c₁ := (8 / 9) ^ 3 * (27567 / 10 ^ 5))
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hs1.le, hs2.le⟩ (coherence_interval_bounds hξ) ⟨hL1.le, hL2.le⟩
    (by norm_num) (by norm_num) hrel

/-- **The Pippard depth lands in the band and stays below the recorded interval.** Under
the hypotheses of `pippard_depth_mem`, `λ` lies in the `[30, 70] nm` band of
`LondonPenetrationAlTest`, `λ < 45 nm`, `λ` lies below every point of the measurement
interval `[45, 55] nm` of `london_penetration_al`, and so lies outside it. -/
theorem pippard_in_band_below_measurement {c ξ lam : ℝ}
    (hc : pippardSpecularCoeff ≤ c ∧ c ≤ pippardDiffuseCoeff)
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = c * ξ * londonDepthSqNm aluminumElectronDensity) :
    lam ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      lam < 45 ∧
      (∀ x ∈ london_penetration_al.interval, lam < x) ∧
      lam ∉ london_penetration_al.interval := by
  obtain ⟨h1, h2⟩ := pippard_depth_mem hc hξ hrel
  have hint : ∀ x ∈ london_penetration_al.interval, lam < x := by
    intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [london_penetration_al] at hx
    push_cast at hx
    linarith [hx.1]
  refine ⟨?_, by linarith, hint, fun h => lt_irrefl _ (hint _ h)⟩
  change lam ∈ Set.Icc (30 : ℝ) 70
  exact ⟨by linarith, by linarith⟩

/-! ## Existence and uniqueness of the Pippard depth -/

/-- The real cube root `(c ξ L)^{1/3}`. -/
noncomputable def pippardDepth (c ξ L : ℝ) : ℝ := (c * ξ * L) ^ ((3 : ℕ) : ℝ)⁻¹

theorem pippardDepth_cube {c ξ L : ℝ} (h : 0 ≤ c * ξ * L) :
    pippardDepth c ξ L ^ 3 = c * ξ * L :=
  Real.rpow_inv_natCast_pow h (by norm_num)

/-- Real cubes determine their roots. -/
theorem cube_eq_unique {a b x : ℝ} (ha : a ^ 3 = x) (hb : b ^ 3 = x) : a = b :=
  (show Odd 3 by decide).pow_inj.mp (ha.trans hb.symm)

/-- **Existence and uniqueness:** for every `ξ₀` in the coherence-length interval and every
coefficient between the two conventions, exactly one real `λ` solves the cube law. So the
universal statements above are not vacuous. -/
theorem pippard_exists_unique {c ξ : ℝ}
    (hc : pippardSpecularCoeff ≤ c ∧ c ≤ pippardDiffuseCoeff)
    (hξ : ξ ∈ aluminum_coherence_length.interval) :
    ∃! lam : ℝ, lam ^ 3 = c * ξ * londonDepthSqNm aluminumElectronDensity := by
  have hc0 : 0 ≤ c := by
    have := pippardSpecularCoeff_bracket.1
    have hpos : (0 : ℝ) < (8 / 9) ^ 3 * (27566 / 10 ^ 5) := by norm_num
    linarith [hc.1]
  have hξ0 : 0 ≤ ξ := by linarith [(coherence_interval_bounds hξ).1]
  have hL0 : 0 ≤ londonDepthSqNm aluminumElectronDensity := by
    linarith [londonDepthSqNm_bracket.1]
  have h : 0 ≤ c * ξ * londonDepthSqNm aluminumElectronDensity := by positivity
  exact ⟨pippardDepth c ξ _, pippardDepth_cube h,
    fun y hy => cube_eq_unique hy (pippardDepth_cube h)⟩

/-- **The specular solution is `8/9` of the diffuse one**, for every `ξ` and `L`. -/
theorem specular_eq_eight_ninths_diffuse {ξ L lamS lamD : ℝ}
    (hS : lamS ^ 3 = pippardSpecularCoeff * ξ * L)
    (hD : lamD ^ 3 = pippardDiffuseCoeff * ξ * L) : lamS = 8 / 9 * lamD := by
  refine cube_eq_unique hS ?_
  rw [mul_pow, hD]
  unfold pippardSpecularCoeff
  ring

/-! ## What nonlocality does -/

/-- **Nonlocality triples the depth:** `2.8 < λ / λ_L < 3.4` for every Pippard solution
`λ` under the hypotheses of `pippard_depth_mem`, with `λ_L` the free-electron local depth
at the cited density. -/
theorem pippard_enhancement {c ξ lam : ℝ}
    (hc : pippardSpecularCoeff ≤ c ∧ c ≤ pippardDiffuseCoeff)
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = c * ξ * londonDepthSqNm aluminumElectronDensity) :
    (28 / 10 : ℝ) < lam / londonDepthNm aluminumElectronDensity ∧
      lam / londonDepthNm aluminumElectronDensity < 34 / 10 := by
  obtain ⟨h1, h2⟩ := pippard_depth_mem hc hξ hrel
  obtain ⟨l1, l2⟩ := londonDepthNm_bracket
  have hl0 : 0 < londonDepthNm aluminumElectronDensity := by linarith
  constructor
  · rw [lt_div_iff₀ hl0]; nlinarith
  · rw [div_lt_iff₀ hl0]; nlinarith

/-- **Self-consistency of the extreme-anomalous regime:** every Pippard solution satisfies
`λ / ξ₀ < 0.03`, so the output obeys the `λ ≪ ξ₀` condition the limit assumes. This is a
consistency check on the regime, not a bound on the error of the limit. -/
theorem pippard_regime_selfconsistent {c ξ lam : ℝ}
    (hc : pippardSpecularCoeff ≤ c ∧ c ≤ pippardDiffuseCoeff)
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = c * ξ * londonDepthSqNm aluminumElectronDensity) :
    lam / ξ < 3 / 100 := by
  obtain ⟨-, h2⟩ := pippard_depth_mem hc hξ hrel
  obtain ⟨hξ1, -⟩ := coherence_interval_bounds hξ
  rw [div_lt_iff₀ (by linarith)]
  linarith

/-! ## From the cited integral constants to the coefficients -/

/-- **Diffuse cube law from its integral constant.** Whenever `k³ · 4 ξ L = 3π` (that is,
`k³ = K∞ = 3π / (4 ξ L)`, the kernel-tail constant), the diffuse value
`λ = π / (k · 2π/√3)`, where `2π/√3 = ∫₀^∞ ln(1 + x⁻³) dx` (cited), satisfies
`λ³ = (√3/(2π)) ξ L`. The hypothesis forces `k ≠ 0`; no sign condition is needed. -/
theorem diffuse_cube_law {ξ L k : ℝ} (hK : k ^ 3 * (4 * ξ * L) = 3 * Real.pi) :
    (Real.pi / (k * (2 * Real.pi / Real.sqrt 3))) ^ 3 = pippardDiffuseCoeff * ξ * L := by
  have hs : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < Real.sqrt 3 := by positivity
  have hpi : 0 < Real.pi := Real.pi_pos
  have hk : k ≠ 0 := by
    rintro rfl
    norm_num at hK
  unfold pippardDiffuseCoeff
  field_simp
  linear_combination Real.pi * hs - hK

/-- **Specular cube law from its integral constant.** Whenever `k³ · 4 ξ L = 3π`, the
specular value `λ = (2/π) · (2π/(3√3)) / k`, where `2π/(3√3) = ∫₀^∞ x dx / (x³ + 1)`
(cited), satisfies `λ³ = (8/9)³ (√3/(2π)) ξ L`. -/
theorem specular_cube_law {ξ L k : ℝ} (hK : k ^ 3 * (4 * ξ * L) = 3 * Real.pi) :
    (2 / Real.pi * (2 * Real.pi / (3 * Real.sqrt 3)) / k) ^ 3 =
      pippardSpecularCoeff * ξ * L := by
  have hs : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs0 : 0 < Real.sqrt 3 := by positivity
  have hpi : 0 < Real.pi := Real.pi_pos
  have hk : k ≠ 0 := by
    rintro rfl
    norm_num at hK
  unfold pippardSpecularCoeff pippardDiffuseCoeff
  field_simp
  linear_combination (-13824 * k ^ 3 * ξ * L * (Real.sqrt 3 ^ 2 + 3)) * hs - 31104 * hK

/-! ## Controls for the Pippard statements -/

/-- **Control: the coherence-length hypothesis does work.** Without it the bound `λ ≤ 42`
fails: at `ξ₀ = 2000 nm` the diffuse cube law has a real solution above 42 nm. -/
theorem pippard_coherence_hypothesis_needed :
    ¬ ∀ ξ lam : ℝ, 0 < ξ →
      lam ^ 3 = pippardDiffuseCoeff * ξ * londonDepthSqNm aluminumElectronDensity →
      lam ≤ 42 := by
  intro H
  obtain ⟨hd1, -⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hL1, -⟩ := londonDepthSqNm_bracket
  have hprod : (27566 / 10 ^ 5 : ℝ) * 2000 * (15636 / 100) ≤
      pippardDiffuseCoeff * 2000 * londonDepthSqNm aluminumElectronDensity := by
    have h1 : (27566 / 10 ^ 5 : ℝ) * 2000 ≤ pippardDiffuseCoeff * 2000 := by linarith
    exact mul_le_mul h1 hL1.le (by norm_num) (by linarith)
  have h0 : 0 ≤ pippardDiffuseCoeff * 2000 * londonDepthSqNm aluminumElectronDensity := by
    have : (0 : ℝ) ≤ (27566 / 10 ^ 5 : ℝ) * 2000 * (15636 / 100) := by norm_num
    linarith
  have hcube := pippardDepth_cube h0
  have hle := H 2000 _ (by norm_num) hcube
  have h42 : pippardDepth pippardDiffuseCoeff 2000 (londonDepthSqNm aluminumElectronDensity) ^ 3
      ≤ 42 ^ 3 := (show Odd 3 by decide).pow_le_pow.mpr hle
  rw [hcube] at h42
  have : (42 : ℝ) ^ 3 < (27566 / 10 ^ 5 : ℝ) * 2000 * (15636 / 100) := by norm_num
  linarith

/-- **Sensitivity of the residual to the coefficient.** With the coefficient
`(9/8)³ · √3/(2π)`, the scouting note's variant that applies the `9/8` twice, every real
solution lies in `[45, 47.1] nm`, inside the recorded 1σ interval. The statement
`λ < 45` therefore rests on the coefficient. This is not a physical convention by the
derivation in the module header. -/
theorem ninthEighths_variant_enters_measurement {ξ lam : ℝ}
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hrel : lam ^ 3 = (9 / 8) ^ 3 * pippardDiffuseCoeff * ξ *
      londonDepthSqNm aluminumElectronDensity) :
    (45 : ℝ) ≤ lam ∧ lam ≤ 471 / 10 ∧ lam ∈ london_penetration_al.interval := by
  obtain ⟨hd1, hd2⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hL1, hL2⟩ := londonDepthSqNm_bracket
  have hb := cube_bounds_of_product (c := (9 / 8) ^ 3 * pippardDiffuseCoeff)
    (c₀ := (9 / 8) ^ 3 * (27566 / 10 ^ 5)) (c₁ := (9 / 8) ^ 3 * (27567 / 10 ^ 5))
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (lo := 45) (hi := 471 / 10)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨by nlinarith, by nlinarith⟩ (coherence_interval_bounds hξ) ⟨hL1.le, hL2.le⟩
    (by norm_num) (by norm_num) hrel
  refine ⟨hb.1, hb.2, ?_⟩
  rw [Measurement.interval, Set.mem_Icc]
  simp only [london_penetration_al]
  push_cast
  constructor <;> linarith [hb.1, hb.2]

/-- **Sensitivity of the residual to the `λ_L` input.** With the literal `λ_L = 16 nm`
(`λ_L² = 256 nm²`) that `CondensedMatterClassicsTest` uses beside the coherence length,
every diffuse solution lies in `[47, 49.4] nm`, inside the recorded 1σ interval, and every
specular solution lies in `[42, 43.9] nm`. The 16 nm literal is cited in-tree and not
derived here, and no agreement with the measurement is claimed. -/
theorem pippard_with_literal_16nm {ξ lamD lamS : ℝ}
    (hξ : ξ ∈ aluminum_coherence_length.interval)
    (hD : lamD ^ 3 = pippardDiffuseCoeff * ξ * 16 ^ 2)
    (hS : lamS ^ 3 = pippardSpecularCoeff * ξ * 16 ^ 2) :
    ((47 : ℝ) ≤ lamD ∧ lamD ≤ 494 / 10 ∧ lamD ∈ london_penetration_al.interval) ∧
      ((42 : ℝ) ≤ lamS ∧ lamS ≤ 439 / 10) := by
  obtain ⟨hd1, hd2⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hs1, hs2⟩ := pippardSpecularCoeff_bracket
  have hbD := cube_bounds_of_product (c₀ := 27566 / 10 ^ 5) (c₁ := 27567 / 10 ^ 5)
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 16 ^ 2) (L₁ := 16 ^ 2) (lo := 47) (hi := 494 / 10)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hd1.le, hd2.le⟩ (coherence_interval_bounds hξ) ⟨le_rfl, le_rfl⟩
    (by norm_num) (by norm_num) hD
  have hbS := cube_bounds_of_product (c₀ := (8 / 9) ^ 3 * (27566 / 10 ^ 5))
    (c₁ := (8 / 9) ^ 3 * (27567 / 10 ^ 5))
    (ξ₀ := 1500) (ξ₁ := 1700) (L₀ := 16 ^ 2) (L₁ := 16 ^ 2) (lo := 42) (hi := 439 / 10)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hs1.le, hs2.le⟩ (coherence_interval_bounds hξ) ⟨le_rfl, le_rfl⟩
    (by norm_num) (by norm_num) hS
  refine ⟨⟨hbD.1, hbD.2, ?_⟩, hbS⟩
  rw [Measurement.interval, Set.mem_Icc]
  simp only [london_penetration_al]
  push_cast
  constructor <;> linarith [hbD.1, hbD.2]

/-! ## Inline checks -/

#check @londonDepthSqNm_bracket
#check @londonDepthNm_bracket
#check @londonDepthNm_lt_30
#check @londonDepthNm_misses
#check @aluminumLondonDepth_misses
#check @londonDepthNm_in_band_at_31
#check @londonDepthNm_density_threshold_needed
#check @cube_bounds_of_product
#check @pippard_depth_mem
#check @pippardDiffuse_depth_mem
#check @pippardSpecular_depth_mem
#check @pippard_in_band_below_measurement
#check @pippard_exists_unique
#check @specular_eq_eight_ninths_diffuse
#check @pippard_enhancement
#check @pippard_regime_selfconsistent
#check @diffuse_cube_law
#check @specular_cube_law
#check @pippard_coherence_hypothesis_needed
#check @ninthEighths_variant_enters_measurement
#check @pippard_with_literal_16nm

/-- One conduction electron per atom (`6.02 × 10²⁸ m⁻³`) still gives a local depth below
30 nm. -/
example : londonDepthNm (602 * 10 ^ 26) < 30 := londonDepthNm_lt_30 _ (by norm_num)

/-- The central coherence length `ξ₀ = 1600 nm`, diffuse convention: the unique cube-law
solution `pippardDepth` lies in `[40, 42] nm`, inside the band, below the 1σ interval. -/
example :
    let lam := pippardDepth pippardDiffuseCoeff 1600 (londonDepthSqNm aluminumElectronDensity)
    (40 : ℝ) ≤ lam ∧ lam ≤ 42 ∧
      lam ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      lam ∉ london_penetration_al.interval := by
  intro lam
  have hξ : (1600 : ℝ) ∈ aluminum_coherence_length.interval := by
    have := aluminum_coherence_length.value_mem_interval
    simpa [aluminum_coherence_length] using this
  have hc : pippardSpecularCoeff ≤ pippardDiffuseCoeff ∧
      pippardDiffuseCoeff ≤ pippardDiffuseCoeff := ⟨pippardSpecularCoeff_le_diffuse, le_rfl⟩
  have h0 : 0 ≤ pippardDiffuseCoeff * 1600 * londonDepthSqNm aluminumElectronDensity := by
    have := pippardDiffuseCoeff_bracket.1
    have := londonDepthSqNm_bracket.1
    positivity
  have hrel := pippardDepth_cube h0
  obtain ⟨h1, h2⟩ := pippardDiffuse_depth_mem hξ hrel
  obtain ⟨hb, -, -, hn⟩ := pippard_in_band_below_measurement hc hξ hrel
  exact ⟨h1, h2, hb, hn⟩

assert_pure_kernel londonDepthSqNm_eq
assert_pure_kernel londonDepthSqNm_bracket
assert_pure_kernel londonDepthNm_bracket
assert_pure_kernel londonDepthNm_lt_30
assert_pure_kernel londonDepthNm_misses
assert_pure_kernel aluminumLondonDepth_misses
assert_pure_kernel londonDepthNm_in_band_at_31
assert_pure_kernel londonDepthNm_density_threshold_needed
assert_pure_kernel sqrt3_bracket
assert_pure_kernel rat_lt_pi
assert_pure_kernel pi_lt_rat
assert_pure_kernel pippardDiffuseCoeff_bracket
assert_pure_kernel pippardSpecularCoeff_bracket
assert_pure_kernel pippardSpecularCoeff_le_diffuse
assert_pure_kernel cube_bounds_of_product
assert_pure_kernel coherence_interval_bounds
assert_pure_kernel pippard_depth_mem
assert_pure_kernel pippardDiffuse_depth_mem
assert_pure_kernel pippardSpecular_depth_mem
assert_pure_kernel pippard_in_band_below_measurement
assert_pure_kernel pippardDepth_cube
assert_pure_kernel cube_eq_unique
assert_pure_kernel pippard_exists_unique
assert_pure_kernel specular_eq_eight_ninths_diffuse
assert_pure_kernel pippard_enhancement
assert_pure_kernel pippard_regime_selfconsistent
assert_pure_kernel diffuse_cube_law
assert_pure_kernel specular_cube_law
assert_pure_kernel pippard_coherence_hypothesis_needed
assert_pure_kernel ninthEighths_variant_enters_measurement
assert_pure_kernel pippard_with_literal_16nm

end PhysProof.AluminumPippardPenetration

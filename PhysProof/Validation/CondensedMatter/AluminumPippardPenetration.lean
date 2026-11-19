/- @dashboard
id: aluminum_pippard_penetration
label: Aluminium penetration depth: local London misses, Pippard's nonlocal limit lands in the band
domain: condensed_matter
phase: 10
difficulty: medium
blocks:
blockedBy: superconductor_test, condensed_matter_classics_test
desc: Evaluates the local London penetration depth λ_L² = m_e/(μ₀ n e²) of free-electron aluminium exactly (CODATA 2022 m_e and μ₀, SI-exact e, n = 18.06×10²⁸ m⁻³ from Ashcroft–Mermin Table 1.1) and proves λ_L lies in (12.504, 12.505) nm, below the cited [30, 70] nm band of LondonPenetrationAlTest and below the recorded 50 ± 5 nm (london_penetration_al; SuperconductorTest labels it λ_L, but 50 nm is aluminium's bulk effective, nonlocal penetration depth, not the local London depth, so this miss does not refute the record). The miss holds for every electron density of at least 3.2×10²⁸ m⁻³ and fails at 3.1×10²⁸ m⁻³. Pippard's extreme-anomalous cube law λ³ = c·ξ₀·λ_L² is then stated for every ξ₀ in the coherence-length interval [1500, 1700] nm and every coefficient c between the specular value (8/9)³·√3/(2π) and the diffuse value √3/(2π): every real λ solving it lies in [35.6, 42] nm, inside [30, 70] and below 45 nm. Such a λ exists and is unique. The two coefficients are derived, not quoted: the improper integrals ∫₀^∞ x/(x³+1) dx = 2π/(3√3) and ∫₀^∞ ln(1+x⁻³) dx = 2π/√3 are proved, so the cited Reuter–Sondheimer specular and diffuse depth formulas, applied to the cited large-q Pippard kernel tail 3π/(4ξ₀λ_L²q), give exactly these cube laws. The [35.6, 42] nm result pairs the free-electron λ_L with Tinkham's effective-v_F coherence length; the product ξ₀λ_L² does not depend on the carrier mass when both inputs use one mass (proved), and with the free-electron coherence length (≈ 2363 nm, the value aluminum_coherence_free_electron_derivation_excluded evaluates) the diffuse depth lies in [46.6, 46.8] nm, inside the recorded 1σ interval, and the specular depth in [41.4, 41.6] nm.
relevance: The [30, 70] nm band of LondonPenetrationAlTest is cited, and the aluminium coherence length had been combined with a penetration depth only through the literal λ_L = 16 nm of cm_classics_s989_type_i_gl_kappa_and_free_electron_exclusion_matches_derived. This module shows that the local free-electron formula cannot supply the band. Pippard's nonlocal correction does land in it, whether its inputs are Tinkham's coherence length with the free-electron λ_L or both free-electron. Nonlocality is load-bearing for the band claim. Whether the depth also reaches the recorded 1σ interval [45, 55] nm depends on the inputs and the surface convention: the mixed pair (Tinkham's effective-v_F ξ₀ = 1600 ± 100 nm with the free-electron λ_L) gives 35.6-42 nm, below it; all-free-electron inputs give 46.6-46.8 nm (diffuse, inside it) and 41.4-41.6 nm (specular, below it). Only the claim that every surface convention stays below 45 nm comes from the mixed inputs. With one-model inputs the diffuse depth enters [45, 55] while the specular depth stays below it (41.4-41.6 nm; 42-43.9 nm with Tinkham's 1600 ± 100 nm and the 16 nm literal λ_L), so whether a shortfall remains depends on the surface convention, which is not decided here.
diffRationale: Exact rational arithmetic on cited inputs; √3 and π enter through rational brackets (Mathlib's six-digit π bounds); cube roots are avoided by stating every Pippard result on the cube and using the strict monotonicity of x ↦ x³. The two integral constants come from one shared log/arctan antiderivative and Mathlib's improper-integral fundamental theorem, plus the scaling substitution q = kx.
ref: A. B. Pippard, Proc. R. Soc. Lond. A 216, 547 (1953), doi:10.1098/rspa.1953.0040; N. W. Ashcroft & N. D. Mermin, Solid State Physics (1976), Table 1.1; G. E. H. Reuter & E. H. Sondheimer, Proc. R. Soc. Lond. A 195, 336 (1948); J. Gao, The Physics of Superconducting Microwave Resonators, PhD thesis, California Institute of Technology (2008); D. López-Núñez et al., Superconducting penetration depth of Aluminum thin films, arXiv:2311.14119v2 (2025)
-/

/- PLAIN
A superconductor pushes a magnetic field out, but the field still leaks in a short
distance before it dies away. The simplest theory, due to the London brothers, says
the leak depth depends only on how many free electrons the metal has. For aluminium,
with three free electrons per atom, that recipe gives about 12.5 nanometres. The
recorded value is about 50 nanometres, and the comparison band runs from 30 to 70.
The simple recipe misses by a factor of four. Aluminium's Cooper pairs are huge, more
than a thousand nanometres across, far larger than the leak depth, so the electrons respond
to the field averaged over a long stretch instead of point by point. Pippard's 1953
correction accounts for that averaging. Fed Tinkham's coherence length (1600 nanometres, a
value fitted with an effective electron speed) together with the free-electron London
depth, it gives 36 to 42 nanometres, depending on how electrons bounce off the surface.
That lands inside the band but below the recorded value. Those two inputs come from
different models, though. In Pippard's formula the electron mass cancels when both inputs
use the same electrons, and taking both from the free-electron model gives about 46.7
nanometres for rough (diffuse) surfaces, inside the recorded range, and about 41.5 for
mirror-like (specular) ones.
confidence: 80
breaks: The London formula, Pippard's kernel, the BCS coherence-length formula and the two surface-scattering depth formulas are quoted, not derived from BCS theory here. The file proves the integrals those formulas need and where they land on cited inputs. Which surface convention fits the measured samples, finite temperature and corrections to the extreme limit are not analysed.
-/

import PhysProof.Validation.CondensedMatter.SuperconductorTest
import PhysProof.Validation.CondensedMatter.CondensedMatterClassicsTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog

/-!
# Aluminium penetration depth: local London misses, Pippard's nonlocal limit lands

One-line answer: the local London depth of free-electron aluminium lies in
`(12.504, 12.505) nm`, outside the cited `[30, 70] nm` band of `LondonPenetrationAlTest`.
Pippard's extreme-anomalous limit with the in-tree coherence length `ξ₀ ∈ [1500, 1700] nm`
puts the depth in `[35.6, 42] nm`, inside the band and below the recorded 1σ interval
`[45, 55] nm`. That pair of inputs mixes two models: the in-tree record calls 1600 nm
Tinkham's effective-`v_F` value, while `λ_L` is free-electron. With both inputs
free-electron (`ξ₀ ≈ 2363 nm`) the diffuse depth lies in `[46.6, 46.8] nm`, inside the
recorded interval, and the specular depth in `[41.4, 41.6] nm`
(`pippard_freeElectron_consistent`).

## The formulas

* **Local London.** `λ_L² = m / (μ₀ n e²)` (SI), the London depth of a free-electron gas
  of density `n` with every electron superconducting (zero temperature). `londonDepthSq`
  is this formula. `londonDepthNm n` is `√(10¹⁸ λ_L²)`, the depth in nanometres.
* **Pippard, extreme anomalous limit.** When the coherence length is much longer than the
  penetration depth, the field-current kernel can be replaced by its large-`q` tail
  `K(q) = K∞ / q` with `K∞ = 3π / (4 ξ₀ λ_L²)` (`pippardTail`). The tail comes from
  Pippard's kernel `3 e^{-r/ξ} r̂ r̂ / (4π ξ₀ r²)`, Pippard (1953), Eq. (1.35) of Arovas's
  lecture notes (UCSD Physics 239, 2014); it is cited here. Two surface conventions then
  give `λ³ = c · ξ₀ · λ_L²`:
  - diffuse electron scattering: `λ = π / ∫₀^∞ ln(1 + K(q)/q²) dq` (`diffuseDepth`;
    Reuter & Sondheimer 1948, as quoted in Gao 2008, Eqs. 2.36 and 2.39). With
    `∫₀^∞ ln(1 + x⁻³) dx = 2π/√3` (proved: `integral_log_one_add_inv_cube`) this gives
    `c = √3/(2π)` (`pippardDiffuseCoeff`; proved: `diffuseDepth_pippardTail_cube`);
  - specular reflection: `λ = (2/π) ∫₀^∞ dq / (q² + K(q))` (`specularDepth`; Gao 2008,
    Eq. 2.35). With `∫₀^∞ x dx / (x³ + 1) = 2π/(3√3)` (proved:
    `integral_x_div_cube_add_one`) this gives `c = (8/9)³ · √3/(2π)`
    (`pippardSpecularCoeff`; proved: `specularDepth_pippardTail_cube`).
  The diffuse value `(√3/(2π))^{1/3} = (3/(4π²))^{1/6}` is the coefficient that Arovas's
  notes attribute to Pippard (1953). Gao's Eq. 2.44 states the diffuse result as
  `λ = (√3/2) K∞^{-1/3}`, which is the same law written with the tail constant.

**Correction to the scouting note.** The work item called `√3/(2π)` the specular
coefficient and said diffuse scattering multiplies the depth by `9/8`, giving about 46 nm.
The formulas above give the reverse. `√3/(2π)` is the diffuse coefficient and specular
reflection multiplies the depth by `8/9` (`specularDepth_eq_eight_ninths_diffuseDepth`,
proved from the two depth formulas). The 46 nm figure applies the `9/8` twice.
`ninthEighths_variant_enters_measurement` records where that variant would land. Its
closeness to the all-free-electron diffuse depth (46.7 nm, `pippard_freeElectron_consistent`)
is a numerical coincidence: that value comes from changing `ξ₀`, not the coefficient.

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
  Tinkham, cited in `CondensedMatterClassicsTest`). That record calls 1600 nm an
  empirical, effective-`v_F` value (back-solved `v_F ≈ 1.37 × 10⁶ m/s`). It is not the
  free-electron value: `aluminum_coherence_free_electron_derivation_excluded` shows that
  `ħ v_F / (π Δ₀)` with the free-electron `v_F = 2.03 × 10⁶ m/s` gives about 2363 nm,
  outside its band. Pairing this `ξ₀` with the free-electron `λ_L` therefore mixes two
  models; the section "The inputs come from two models" below treats this.
* `freeElectronCoherenceNm`: that free-electron value, defined as
  `10⁹ · cm_classics_s991_bcsCoherence ħ v_F Δ₀` (the in-tree `ħ v_F / (π Δ₀)`) at the
  inputs of `aluminum_coherence_free_electron_derivation_excluded` (cited there).
  `cm_classics_s991_bcs_pippard_coherence_and_helium_ratio_matches_derived` already proves
  that this number lies in `[2362, 2363] nm` and outside the `[1400, 1800] nm` band of
  `AluminumCoherenceTest`. This module reuses that bracket
  (`freeElectronCoherenceNm_mem_Icc`) and adds only a strict lower bound and the exclusion
  from the measurement interval `[1500, 1700] nm` (`freeElectronCoherenceNm_bracket`).
* The recorded depth. `london_penetration_al` is labelled "London penetration depth"
  (`lambda_L = 50 +- 5 nm`) in `SuperconductorTest`, but 50 nm is aluminium's bulk
  effective (nonlocal) penetration depth `λ(0)`, not its local London depth. López-Núñez
  et al., arXiv:2311.14119v2 (2025; read at https://arxiv.org/abs/2311.14119 on
  2026-11-19 UTC), quote `λ_bulk = 50 nm` for bulk aluminium, citing de Gennes and
  Faber & Pippard (1955), and contrast it with the London value `λ_L = 15.7 nm`; their
  thickest films measure `54 ± 1 nm`. The local London value of this module is the
  free-electron `12.5 nm`; the literal `λ_L = 16 nm` used elsewhere in the tree is a
  different estimate of the local London depth. Comparing the Pippard depth with
  `50 ± 5 nm` is therefore the like-for-like comparison, and the local miss below does not
  refute the record. This module leaves `SuperconductorTest` unchanged.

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
  measurement interval `[45, 55]`. The part below `45`, for every coefficient in the
  range, holds for these mixed inputs (Tinkham's effective-`v_F` `ξ₀` with the
  free-electron `λ_L`). With one-model inputs it fails at the diffuse end and still holds
  at the specular end (`pippard_freeElectron_consistent`).
* `pippard_exists_unique`: for every such `ξ₀` and `c`, exactly one real `λ` solves the
  cube law, namely `pippardDepth c ξ₀ λ_L² = (c ξ₀ λ_L²)^{1/3}`. The universal statements
  above are therefore not vacuous.
* `pippard_enhancement`: `2.8 < λ / λ_L < 3.4`. Nonlocality makes the depth about three
  times the local value.
* `pippard_regime_selfconsistent`: `λ / ξ₀ < 0.03`. The output satisfies the
  `λ ≪ ξ₀` condition that the extreme-anomalous limit assumes. This is a consistency
  check, not an error bound.
* `diffuse_cube_law`, `specular_cube_law`: the algebra from the integral constants and
  `k³ = K∞ = 3π/(4 ξ₀ λ_L²)` to the two coefficients. If `λ = π / (k · 2π/√3)`
  (diffuse) or `λ = (2/π)(2π/(3√3)) / k` (specular), then `λ³ = c ξ₀ λ_L²` with the
  stated `c`.
* `specular_eq_eight_ninths_diffuse`: the specular solution is `8/9` of the diffuse one.
* `integral_x_div_cube_add_one`: `∫₀^∞ x / (x³ + 1) dx = 2π / (3√3)`, and
  `integral_log_one_add_inv_cube`: `∫₀^∞ ln(1 + x⁻³) dx = 2π / √3`. Both come from the
  antiderivatives `specAnti` and `diffAnti` (built on `log(x + 1)`, `log(x² − x + 1)` and
  `arctan((2x − 1)/√3)`) and `integral_Ioi_of_hasDerivAt_of_nonneg`.
* `integral_specular_tail`, `integral_diffuse_tail`: for every `k > 0`, the two depth
  integrals of the tail `k³/q` equal `(2π/(3√3))/k` and `k · 2π/√3` (substitution
  `q = k x`).
* `specularDepth_pippardTail_cube`, `diffuseDepth_pippardTail_cube`: for every `ξ > 0` and
  `L > 0`, the specular and diffuse depths of `pippardTail ξ L` satisfy
  `λ³ = pippardSpecularCoeff · ξ · L` and `λ³ = pippardDiffuseCoeff · ξ · L`.
  `specularDepth_eq_eight_ninths_diffuseDepth`: specular depth `= (8/9) ·` diffuse depth.
* `aluminumDiffuseDepth_mem`, `aluminumSpecularDepth_mem`: for every `ξ₀` in the
  coherence-length interval, the diffuse depth of the aluminium tail lies in `[40, 42] nm`
  and the specular depth in `[35.6, 37.3] nm`, each inside the `[30, 70]` band and, with
  these mixed inputs, outside the recorded 1σ interval.
* `coherence_london_product_mass_free`: with `ξ₀ = ħ v_F/(π Δ)`, `v_F = ħ k_F/m` and
  `λ_L² = m/(μ₀ n e²)`, `ξ₀ λ_L² = ħ² k_F/(π Δ μ₀ n e²)` for every `m ≠ 0`.
  `coherence_london_product_eq`: two nonzero masses give the same product.
  `coherence_london_product_mixed`: taking `ξ₀` with mass `m₁` and `λ_L` with mass `m₂`
  multiplies the product by `m₂ / m₁` (no hypotheses).
* `freeElectronCoherenceNm_mem_Icc`: the free-electron coherence length of
  `aluminum_coherence_free_electron_derivation_excluded`, in nm, lies in `[2362, 2363]`.
  This is the bracket conjunct of
  `cm_classics_s991_bcs_pippard_coherence_and_helium_ratio_matches_derived`, restated for
  `freeElectronCoherenceNm`, not a new bound. `freeElectronCoherenceNm_bracket`: it lies in
  `(2362, 2364)` and outside the measurement interval `[1500, 1700]`. The upper end comes
  from the s991 bracket; the strict lower end and the exclusion are new here.
* `pippard_freeElectron_consistent`: for every `ξ₀ ∈ [2350, 2370] nm` (all-free-electron
  inputs), every diffuse solution lies in `[46.6, 46.8] nm`, in the band and inside the
  recorded 1σ interval, and every specular solution lies in `[41.4, 41.6] nm`, in the band
  and outside that interval. `pippard_at_freeElectronCoherence` is the instance at
  `freeElectronCoherenceNm`.

## Controls (proved, so the conclusions above are not automatic)

* `londonDepthNm_in_band_at_31`: at `n = 3.1 × 10²⁸ m⁻³` the local London depth lies
  inside `[30, 70]`. `londonDepthNm_density_threshold_needed` shows the density
  hypothesis of `londonDepthNm_lt_30` cannot be lowered to `3.1 × 10²⁸`. The miss is a
  statement about aluminium's electron density, not a property of the formula.
* `pippard_coherence_hypothesis_needed`: without the coherence-length hypothesis the
  bound `λ ≤ 42` fails. At `ξ₀ = 2000 nm` the diffuse cube law has a solution above 42.
* `ninthEighths_variant_enters_measurement`: with the coefficient `(9/8)³ · √3/(2π)` (the
  scouting note's double-counted variant), every solution lies in `[45, 47.1]`, inside the
  1σ interval. The statement `λ < 45` rests on the coefficient.
* `pippard_with_literal_16nm`: with the literal `λ_L = 16 nm` that
  `cm_classics_s989_type_i_gl_kappa_and_free_electron_exclusion_matches_derived` uses,
  the diffuse solution lies in `[47, 49.4]` (inside `[45, 55]`) and the specular one in
  `[42, 43.9]`. The statement `λ < 45` also rests on the `λ_L` input. This is a
  sensitivity statement. Nothing here derives 16 nm or claims agreement with the
  measurement.
* `pippard_freeElectron_consistent` (listed above) is the third sensitivity statement:
  with `ξ₀` and `λ_L` from one model, the diffuse depth enters the recorded interval and
  the specular depth does not. So in `pippard_in_band_below_measurement` only the claim
  that every surface convention stays below `45 nm` comes from mixing Tinkham's
  effective-`v_F` `ξ₀` with the free-electron `λ_L`. With one-model inputs the diffuse
  depth enters `[45, 55]` (`46.6`–`46.8 nm`) while the specular depth stays below it
  (`41.4`–`41.6 nm`; `42`–`43.9 nm` with Tinkham's 1600 ± 100 nm and the 16 nm literal of
  `pippard_with_literal_16nm`). Whether a shortfall remains therefore depends on the
  surface convention, which is not decided here.

## What is not proved

* None of the physical formulas is derived from BCS theory here: not the London
  equation, not Pippard's kernel or its large-`q` tail `K∞ = 3π/(4 ξ₀ λ_L²)`, not the
  Reuter–Sondheimer specular and diffuse depth formulas (`specularDepth` and
  `diffuseDepth` are those formulas as definitions), and not the extreme-anomalous
  replacement of the full kernel by its tail at every `q`. The depth of the full Pippard
  kernel is not computed. The large-`q` limit of Pippard's kernel was checked numerically
  in this run and is not proved in Lean. The integrals and the substitution that turn
  these formulas into the coefficients are proved.
* Pippard's 1953 paper was not readable in this run (HTTP 403). The coefficient is
  attributed to it through Arovas's lecture notes. The diffuse/specular assignment rests
  on the depth formulas as quoted in Gao (2008), not on the primary paper.
* Partially specular surfaces are not treated. `pippard_depth_mem` covers every
  coefficient between the two pure conventions, but this file does not prove that a
  partially specular surface yields such a coefficient.
* The inputs are cited literals and are not propagated with their uncertainties. Finite
  temperature, band structure (an effective mass or a Fermi-surface average in `λ_L`)
  and finite-`ξ₀/λ` corrections to the extreme limit are not analysed.
* What the comparison with the recorded `50 ± 5 nm` does and does not show. With Tinkham's
  `ξ₀ = 1600 ± 100 nm` (an effective-`v_F` value, per `aluminum_coherence_length`) and the
  free-electron `λ_L`, the depth is `35.6`–`42 nm`, below the recorded interval. These two
  inputs come from different models. Since `ξ₀ λ_L²` does not depend on the carrier mass
  when both use one mass (`coherence_london_product_mass_free`), the all-free-electron pair
  gives diffuse `46.6`–`46.8 nm` (inside the interval) and specular `41.4`–`41.6 nm`
  (below it). If Tinkham's effective `v_F ≈ 1.37 × 10⁶ m/s` is read as `ħ k_F / m*` with
  the free-electron `k_F`, then `m* ≈ 1.48 m_e`, and the matching `λ_L ≈ 15.2 nm` gives the
  same product as the all-free-electron pair (`numeric_checks.py`, not Lean). Which surface
  convention fits the measured samples is not decided here, and no agreement with the
  measurement is claimed.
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
neither. `SuperconductorTest` labels `london_penetration_al` "London penetration depth"
(`lambda_L`), but its `50 ± 5 nm` is aluminium's bulk effective (nonlocal) penetration depth
`λ(0)`, not the local London depth computed here (see the module header, "The recorded
depth"). This miss therefore says that the local formula cannot reproduce the effective
depth; it does not refute the record. The literal `λ_L = 16 nm` elsewhere in the tree is a
different estimate of the local London depth. `SuperconductorTest` is left unchanged. -/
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
`√3 / (2π)`: `λ³ = (√3/(2π)) ξ₀ λ_L²`. `diffuseDepth_pippardTail_cube` below derives it from
the cited diffuse depth formula and kernel tail. -/
noncomputable def pippardDiffuseCoeff : ℝ := Real.sqrt 3 / (2 * Real.pi)

/-- **Specular-reflection coefficient** of the extreme-anomalous cube law,
`(8/9)³ · √3/(2π)`. `specularDepth_pippardTail_cube` below derives it from the cited
specular depth formula and kernel tail. -/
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

/-- **With the mixed inputs, the Pippard depth lands in the band and stays below the
recorded interval.** Under the hypotheses of `pippard_depth_mem`, `λ` lies in the
`[30, 70] nm` band of `LondonPenetrationAlTest`, `λ < 45 nm`, `λ` lies below every point of
the measurement interval `[45, 55] nm` of `london_penetration_al`, and so lies outside it.
The inputs are Tinkham's coherence-length interval, which `aluminum_coherence_length` calls
an effective-`v_F` value, and the free-electron `λ_L`. The band landing does not depend on
this pairing. The part below `45 nm`, as a claim about every coefficient from specular to
diffuse, does: with both inputs free-electron the diffuse depth lies inside the recorded
interval while the specular depth stays below it (`pippard_freeElectron_consistent`). -/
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
`λ = π / (k · 2π/√3)`, where `2π/√3 = ∫₀^∞ ln(1 + x⁻³) dx`
(`integral_log_one_add_inv_cube`), satisfies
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
(`integral_x_div_cube_add_one`), satisfies `λ³ = (8/9)³ (√3/(2π)) ξ L`. -/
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

/-! ## The two integral constants, and the depths of the kernel tail

The specular and diffuse penetration depths of a transverse kernel `K` are taken in the
Reuter–Sondheimer form (Gao 2008, Eqs. 2.35, 2.36 and 2.39; cited, not derived here):
`specularDepth K = (2/π) ∫₀^∞ dq / (q² + K(q))` and
`diffuseDepth K = π / ∫₀^∞ ln(1 + K(q)/q²) dq`. For the extreme-anomalous tail
`K(q) = 3π / (4 ξ L q)` (`pippardTail`) both integrals are evaluated below, so the two cube
coefficients are derived from those formulas instead of quoted. -/

section TailIntegrals

open Filter Topology MeasureTheory Set

/-- `x² − x + 1 > 0` for every real `x`. -/
theorem quad_pos (x : ℝ) : 0 < x ^ 2 - x + 1 := by nlinarith [sq_nonneg (x - 1 / 2)]

theorem sqrt3_sq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)

theorem sqrt3_pos : 0 < Real.sqrt 3 := by positivity

/-- The arctangent part of both antiderivatives. -/
noncomputable def atanPart (x : ℝ) : ℝ := Real.arctan ((2 * x - 1) / Real.sqrt 3)

/-- The logarithmic part `log(x² − x + 1) − 2 log(x + 1)`. -/
noncomputable def logPart (x : ℝ) : ℝ := Real.log (x ^ 2 - x + 1) - 2 * Real.log (x + 1)

theorem atanPart_zero : atanPart 0 = -(Real.pi / 6) := by
  unfold atanPart
  have : (2 * (0 : ℝ) - 1) / Real.sqrt 3 = -(Real.sqrt 3)⁻¹ := by
    rw [neg_inv]; field_simp; ring
  rw [this, Real.arctan_neg, Real.arctan_inv_sqrt_three]

theorem logPart_zero : logPart 0 = 0 := by
  unfold logPart; norm_num

theorem atanPart_tendsto : Tendsto atanPart atTop (𝓝 (Real.pi / 2)) := by
  have h1 : Tendsto (fun x : ℝ => (2 * x - 1) / Real.sqrt 3) atTop atTop := by
    apply Tendsto.atTop_div_const sqrt3_pos
    have : Tendsto (fun x : ℝ => 2 * x) atTop atTop := tendsto_id.const_mul_atTop two_pos
    simpa [sub_eq_add_neg] using tendsto_atTop_add_const_right atTop (-1) this
  exact (Real.tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds).comp h1

theorem logPart_tendsto : Tendsto logPart atTop (𝓝 0) := by
  have ht : Tendsto (fun x : ℝ => x⁻¹) atTop (𝓝 0) := tendsto_inv_atTop_zero
  have hr : Tendsto (fun x : ℝ => (1 - x⁻¹ + x⁻¹ ^ 2) / (1 + x⁻¹) ^ 2) atTop
      (𝓝 ((1 - 0 + 0 ^ 2) / (1 + 0) ^ 2)) :=
    ((tendsto_const_nhds.sub ht).add (ht.pow 2)).div
      ((tendsto_const_nhds.add ht).pow 2) (by norm_num)
  have h1 : ((1 : ℝ) - 0 + 0 ^ 2) / (1 + 0) ^ 2 = 1 := by norm_num
  rw [h1] at hr
  have hlog := (Real.continuousAt_log one_ne_zero).tendsto.comp hr
  rw [Real.log_one] at hlog
  refine hlog.congr' ?_
  filter_upwards [eventually_gt_atTop (0 : ℝ)] with x hx
  have hx1 : 0 < x + 1 := by linarith
  have hq := quad_pos x
  unfold logPart
  have hratio : (1 - x⁻¹ + x⁻¹ ^ 2) / (1 + x⁻¹) ^ 2 = (x ^ 2 - x + 1) / (x + 1) ^ 2 := by
    field_simp
  simp only [Function.comp]
  rw [hratio, Real.log_div hq.ne' (by positivity), Real.log_pow]
  push_cast
  ring

/-- Antiderivative of `x / (x³ + 1)`. -/
noncomputable def specAnti (x : ℝ) : ℝ := logPart x / 6 + atanPart x / Real.sqrt 3

theorem hasDerivAt_logLin (x : ℝ) (hx1 : x + 1 ≠ 0) :
    HasDerivAt (fun y : ℝ => Real.log (y + 1)) (1 / (x + 1)) x :=
  (((hasDerivAt_id' x).add_const 1).log hx1).congr_deriv (by simp)

theorem hasDerivAt_logQuad (x : ℝ) :
    HasDerivAt (fun y : ℝ => Real.log (y ^ 2 - y + 1)) ((2 * x - 1) / (x ^ 2 - x + 1)) x := by
  have h1 : HasDerivAt (fun y : ℝ => y ^ 2 - y + 1) (2 * x - 1) x :=
    (((hasDerivAt_pow 2 x).sub (hasDerivAt_id' x)).add_const 1).congr_deriv (by norm_num)
  exact h1.log (quad_pos x).ne'

theorem hasDerivAt_atanPart (x : ℝ) :
    HasDerivAt atanPart (1 / (1 + ((2 * x - 1) / Real.sqrt 3) ^ 2) * (2 / Real.sqrt 3)) x :=
  ((((hasDerivAt_id' x).const_mul 2).sub_const 1).div_const (Real.sqrt 3)).arctan.congr_deriv
    (by ring)

theorem atan_deriv_eq (x : ℝ) :
    1 / (1 + ((2 * x - 1) / Real.sqrt 3) ^ 2) * (2 / Real.sqrt 3) / Real.sqrt 3 =
      1 / (2 * (x ^ 2 - x + 1)) := by
  have hs := sqrt3_sq
  have hs0 := sqrt3_pos
  have hq := quad_pos x
  have key : 1 + ((2 * x - 1) / Real.sqrt 3) ^ 2 = 4 * (x ^ 2 - x + 1) / 3 := by
    rw [div_pow, hs]; ring
  have hq' : x ^ 2 - x + 1 ≠ 0 := hq.ne'
  rw [key]
  field_simp
  linear_combination (-4 * (x ^ 2 - x + 1)⁻¹) * hs

theorem specAnti_hasDerivAt (x : ℝ) (hx : 0 ≤ x) :
    HasDerivAt specAnti (x / (x ^ 3 + 1)) x := by
  have hx1 : x + 1 ≠ 0 := by positivity
  have hq := quad_pos x
  have h := (((hasDerivAt_logQuad x).sub ((hasDerivAt_logLin x hx1).const_mul 2)).div_const 6).add
    ((hasDerivAt_atanPart x).div_const (Real.sqrt 3))
  refine h.congr_deriv ?_
  rw [atan_deriv_eq]
  have hx3 : x ^ 3 + 1 = (x + 1) * (x ^ 2 - x + 1) := by ring
  have hq' : x ^ 2 - x + 1 ≠ 0 := hq.ne'
  have hqinv : (x ^ 2 - x + 1) * (x ^ 2 - x + 1)⁻¹ = 1 := mul_inv_cancel₀ hq'
  rw [hx3]
  field_simp
  linear_combination 4 * hqinv

/-- **`∫₀^∞ x / (x³ + 1) dx = 2π / (3√3)`.** -/
theorem integral_x_div_cube_add_one :
    ∫ x in Ioi (0 : ℝ), x / (x ^ 3 + 1) = 2 * Real.pi / (3 * Real.sqrt 3) := by
  have hderiv : ∀ x ∈ Ici (0 : ℝ), HasDerivAt specAnti (x / (x ^ 3 + 1)) x :=
    fun x hx => specAnti_hasDerivAt x hx
  have hpos : ∀ x ∈ Ioi (0 : ℝ), 0 ≤ x / (x ^ 3 + 1) := by
    intro x hx
    have : (0 : ℝ) < x := hx
    positivity
  have hlim : Tendsto specAnti atTop (𝓝 (0 / 6 + Real.pi / 2 / Real.sqrt 3)) :=
    (logPart_tendsto.div_const 6).add (atanPart_tendsto.div_const (Real.sqrt 3))
  rw [integral_Ioi_of_hasDerivAt_of_nonneg' hderiv hpos hlim]
  unfold specAnti
  rw [logPart_zero, atanPart_zero]
  have hs0 := sqrt3_pos
  field_simp
  ring

/-- Antiderivative of `1 / (x³ + 1)`. -/
noncomputable def diffG (x : ℝ) : ℝ := -logPart x / 6 + atanPart x / Real.sqrt 3

theorem diffG_hasDerivAt (x : ℝ) (hx : 0 ≤ x) :
    HasDerivAt diffG (1 / (x ^ 3 + 1)) x := by
  have hx1 : x + 1 ≠ 0 := by positivity
  have hq := quad_pos x
  have h := ((((hasDerivAt_logQuad x).sub ((hasDerivAt_logLin x hx1).const_mul 2)).neg).div_const 6).add
    ((hasDerivAt_atanPart x).div_const (Real.sqrt 3))
  refine h.congr_deriv ?_
  rw [atan_deriv_eq]
  have hx3 : x ^ 3 + 1 = (x + 1) * (x ^ 2 - x + 1) := by ring
  have hq' : x ^ 2 - x + 1 ≠ 0 := hq.ne'
  have hqinv : (x ^ 2 - x + 1) * (x ^ 2 - x + 1)⁻¹ = 1 := mul_inv_cancel₀ hq'
  rw [hx3]
  field_simp
  linear_combination (-4) * hqinv

/-- Antiderivative of `log(1 + x⁻³)` on `(0, ∞)`. -/
noncomputable def diffAnti (x : ℝ) : ℝ := x * Real.log (1 + (x ^ 3)⁻¹) + 3 * diffG x

theorem diffAnti_hasDerivAt (x : ℝ) (hx : 0 < x) :
    HasDerivAt diffAnti (Real.log (1 + (x ^ 3)⁻¹)) x := by
  have hx3 : x ^ 3 ≠ 0 := by positivity
  have hpos : 1 + (x ^ 3)⁻¹ ≠ 0 := by positivity
  have hinv : HasDerivAt (fun y : ℝ => (y ^ 3)⁻¹) (-(3 * x ^ 2) / (x ^ 3) ^ 2) x :=
    ((hasDerivAt_pow 3 x).fun_inv hx3).congr_deriv (by norm_num)
  have hlog : HasDerivAt (fun y : ℝ => Real.log (1 + (y ^ 3)⁻¹))
      (-(3 * x ^ 2) / (x ^ 3) ^ 2 / (1 + (x ^ 3)⁻¹)) x :=
    (hinv.const_add 1).log hpos
  have h := ((hasDerivAt_id' x).mul hlog).add ((diffG_hasDerivAt x hx.le).const_mul 3)
  refine h.congr_deriv ?_
  have hx1 : x ^ 3 + 1 ≠ 0 := by positivity
  field_simp
  ring

theorem diffAnti_continuousWithinAt : ContinuousWithinAt diffAnti (Ici 0) 0 := by
  have hA : ContinuousAt (fun y : ℝ => y * Real.log (y ^ 3 + 1) - 3 * (y * Real.log y)) 0 := by
    have h1 : ContinuousAt (fun y : ℝ => y * Real.log (y ^ 3 + 1)) 0 :=
      continuousAt_id.mul (ContinuousAt.log (by fun_prop) (by norm_num))
    exact h1.sub (Real.continuous_mul_log.continuousAt.const_mul 3)
  have hG : ContinuousAt (fun y : ℝ => 3 * diffG y) 0 :=
    ((diffG_hasDerivAt 0 le_rfl).continuousAt).const_mul 3
  have hsum := (hA.add hG).continuousWithinAt (s := Ici (0 : ℝ))
  refine hsum.congr (fun y hy => ?_) ?_
  · change diffAnti y = (y * Real.log (y ^ 3 + 1) - 3 * (y * Real.log y)) + 3 * diffG y
    unfold diffAnti
    rcases (show (0 : ℝ) ≤ y from hy).eq_or_lt with h | h
    · subst h; simp
    · have hy3 : y ^ 3 ≠ 0 := by positivity
      have : 1 + (y ^ 3)⁻¹ = (y ^ 3 + 1) / y ^ 3 := by field_simp
      rw [this, Real.log_div (by positivity) hy3, Real.log_pow]
      push_cast
      ring
  · unfold diffAnti; simp

/-- The boundary term `x ln(1 + x⁻³)` vanishes at infinity: it is squeezed between `0` and
`x⁻²` by `ln(1 + t) ≤ t`. -/
theorem xlog_tendsto : Tendsto (fun x : ℝ => x * Real.log (1 + (x ^ 3)⁻¹)) atTop (𝓝 0) := by
  have ht : Tendsto (fun x : ℝ => x⁻¹ ^ 2) atTop (𝓝 0) := by
    simpa using (tendsto_inv_atTop_zero (𝕜 := ℝ)).pow 2
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds ht ?_ ?_
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with x hx
    have : 0 ≤ Real.log (1 + (x ^ 3)⁻¹) := Real.log_nonneg (by
      have : 0 ≤ (x ^ 3)⁻¹ := by positivity
      linarith)
    positivity
  · filter_upwards [eventually_gt_atTop (0 : ℝ)] with x hx
    have hl : Real.log (1 + (x ^ 3)⁻¹) ≤ (x ^ 3)⁻¹ := by
      have := Real.log_le_sub_one_of_pos (show 0 < 1 + (x ^ 3)⁻¹ by positivity)
      linarith
    calc x * Real.log (1 + (x ^ 3)⁻¹) ≤ x * (x ^ 3)⁻¹ :=
          mul_le_mul_of_nonneg_left hl hx.le
      _ = x⁻¹ ^ 2 := by field_simp

/-- **`∫₀^∞ log(1 + x⁻³) dx = 2π / √3`.** -/
theorem integral_log_one_add_inv_cube :
    ∫ x in Ioi (0 : ℝ), Real.log (1 + (x ^ 3)⁻¹) = 2 * Real.pi / Real.sqrt 3 := by
  have hpos : ∀ x ∈ Ioi (0 : ℝ), 0 ≤ Real.log (1 + (x ^ 3)⁻¹) := by
    intro x hx
    have : (0 : ℝ) < x := hx
    exact Real.log_nonneg (by have : 0 ≤ (x ^ 3)⁻¹ := by positivity
                              linarith)
  have hlimG : Tendsto diffG atTop (𝓝 (-0 / 6 + Real.pi / 2 / Real.sqrt 3)) :=
    ((logPart_tendsto.neg).div_const 6).add (atanPart_tendsto.div_const (Real.sqrt 3))
  have hlim : Tendsto diffAnti atTop (𝓝 (0 + 3 * (-0 / 6 + Real.pi / 2 / Real.sqrt 3))) :=
    xlog_tendsto.add (hlimG.const_mul 3)
  rw [integral_Ioi_of_hasDerivAt_of_nonneg diffAnti_continuousWithinAt
    (fun x hx => diffAnti_hasDerivAt x hx) hpos hlim]
  unfold diffAnti diffG
  rw [logPart_zero, atanPart_zero]
  have hs0 := sqrt3_pos
  simp
  field_simp
  ring

/-- **Specular-reflection penetration depth** of a transverse kernel `K`, in the
Reuter–Sondheimer form `(2/π) ∫₀^∞ dq / (q² + K(q))` (Gao 2008, Eq. 2.35; cited, used here as
the definition). -/
noncomputable def specularDepth (K : ℝ → ℝ) : ℝ :=
  2 / Real.pi * ∫ q in Ioi (0 : ℝ), 1 / (q ^ 2 + K q)

/-- **Diffuse-scattering penetration depth** of a transverse kernel `K`, in the
Reuter–Sondheimer form `π / ∫₀^∞ ln(1 + K(q)/q²) dq` (Gao 2008, Eqs. 2.36 and 2.39; cited,
used here as the definition). -/
noncomputable def diffuseDepth (K : ℝ → ℝ) : ℝ :=
  Real.pi / ∫ q in Ioi (0 : ℝ), Real.log (1 + K q / q ^ 2)

/-- The extreme-anomalous kernel tail `K(q) = 3π / (4 ξ L q)`: the large-`q` limit of
Pippard's kernel with coherence length `ξ` and `L = λ_L²` (cited; checked numerically in
this run, not proved). -/
noncomputable def pippardTail (ξ L : ℝ) : ℝ → ℝ := fun q => 3 * Real.pi / (4 * ξ * L) / q

/-- **The specular tail integral:** for every `k > 0`,
`∫₀^∞ dq / (q² + k³/q) = (2π/(3√3)) / k` (substitution `q = k x`). -/
theorem integral_specular_tail {k : ℝ} (hk : 0 < k) :
    ∫ q in Ioi (0 : ℝ), 1 / (q ^ 2 + k ^ 3 / q) = 2 * Real.pi / (3 * Real.sqrt 3) / k := by
  have hcomp := integral_comp_mul_left_Ioi (fun q : ℝ => 1 / (q ^ 2 + k ^ 3 / q)) 0 hk
  rw [mul_zero, smul_eq_mul] at hcomp
  have heq : ∫ x in Ioi (0 : ℝ), 1 / ((k * x) ^ 2 + k ^ 3 / (k * x)) =
      ∫ x in Ioi (0 : ℝ), (k ^ 2)⁻¹ * (x / (x ^ 3 + 1)) := by
    refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
    have hx0 : (0 : ℝ) < x := hx
    have : x ^ 3 + 1 ≠ 0 := by positivity
    field_simp
  rw [heq, integral_const_mul, integral_x_div_cube_add_one] at hcomp
  have hk0 : k ≠ 0 := hk.ne'
  set I := ∫ q in Ioi (0 : ℝ), 1 / (q ^ 2 + k ^ 3 / q)
  calc I = k * (k⁻¹ * I) := by field_simp
    _ = k * ((k ^ 2)⁻¹ * (2 * Real.pi / (3 * Real.sqrt 3))) := by rw [← hcomp]
    _ = 2 * Real.pi / (3 * Real.sqrt 3) / k := by field_simp

/-- **The diffuse tail integral:** for every `k > 0`,
`∫₀^∞ ln(1 + (k³/q)/q²) dq = k · 2π/√3` (substitution `q = k x`). -/
theorem integral_diffuse_tail {k : ℝ} (hk : 0 < k) :
    ∫ q in Ioi (0 : ℝ), Real.log (1 + k ^ 3 / q / q ^ 2) = k * (2 * Real.pi / Real.sqrt 3) := by
  have hcomp := integral_comp_mul_left_Ioi (fun q : ℝ => Real.log (1 + k ^ 3 / q / q ^ 2)) 0 hk
  rw [mul_zero, smul_eq_mul] at hcomp
  have heq : ∫ x in Ioi (0 : ℝ), Real.log (1 + k ^ 3 / (k * x) / (k * x) ^ 2) =
      ∫ x in Ioi (0 : ℝ), Real.log (1 + (x ^ 3)⁻¹) := by
    refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
    have hx0 : (0 : ℝ) < x := hx
    have hk0 : k ≠ 0 := hk.ne'
    congr 2
    field_simp
  rw [heq, integral_log_one_add_inv_cube] at hcomp
  have hk0 : k ≠ 0 := hk.ne'
  set I := ∫ q in Ioi (0 : ℝ), Real.log (1 + k ^ 3 / q / q ^ 2)
  calc I = k * (k⁻¹ * I) := by field_simp
    _ = k * (2 * Real.pi / Real.sqrt 3) := by rw [← hcomp]

theorem specularDepth_tail {k : ℝ} (hk : 0 < k) :
    specularDepth (fun q => k ^ 3 / q) = 2 / Real.pi * (2 * Real.pi / (3 * Real.sqrt 3)) / k := by
  unfold specularDepth
  rw [integral_specular_tail hk]
  ring

theorem diffuseDepth_tail {k : ℝ} (hk : 0 < k) :
    diffuseDepth (fun q => k ^ 3 / q) = Real.pi / (k * (2 * Real.pi / Real.sqrt 3)) := by
  unfold diffuseDepth
  rw [integral_diffuse_tail hk]

/-- For `ξ > 0` and `L > 0`, the tail constant `3π/(4 ξ L)` has a positive real cube root
`k`, so `pippardTail ξ L = k³/q` and `k³ · 4 ξ L = 3π`. -/
theorem tail_cube_root {ξ L : ℝ} (hξ : 0 < ξ) (hL : 0 < L) :
    ∃ k : ℝ, 0 < k ∧ pippardTail ξ L = (fun q => k ^ 3 / q) ∧
      k ^ 3 * (4 * ξ * L) = 3 * Real.pi := by
  have ha : 0 < 3 * Real.pi / (4 * ξ * L) := by positivity
  refine ⟨(3 * Real.pi / (4 * ξ * L)) ^ ((3 : ℕ) : ℝ)⁻¹, Real.rpow_pos_of_pos ha _, ?_, ?_⟩
  · rw [Real.rpow_inv_natCast_pow ha.le (by norm_num)]
    rfl
  · rw [Real.rpow_inv_natCast_pow ha.le (by norm_num)]
    field_simp

/-- **The specular coefficient, derived.** For every `ξ > 0` and `L > 0`, the specular depth
of the Pippard tail satisfies `λ³ = (8/9)³ (√3/(2π)) ξ L`. -/
theorem specularDepth_pippardTail_cube {ξ L : ℝ} (hξ : 0 < ξ) (hL : 0 < L) :
    specularDepth (pippardTail ξ L) ^ 3 = pippardSpecularCoeff * ξ * L := by
  obtain ⟨k, hk, hfun, hK⟩ := tail_cube_root hξ hL
  rw [hfun, specularDepth_tail hk]
  exact specular_cube_law hK

/-- **The diffuse coefficient, derived.** For every `ξ > 0` and `L > 0`, the diffuse depth of
the Pippard tail satisfies `λ³ = (√3/(2π)) ξ L`. -/
theorem diffuseDepth_pippardTail_cube {ξ L : ℝ} (hξ : 0 < ξ) (hL : 0 < L) :
    diffuseDepth (pippardTail ξ L) ^ 3 = pippardDiffuseCoeff * ξ * L := by
  obtain ⟨k, hk, hfun, hK⟩ := tail_cube_root hξ hL
  rw [hfun, diffuseDepth_tail hk]
  exact diffuse_cube_law hK

end TailIntegrals

/-! ## Aluminium from the depth formulas -/

/-- The diffuse depth of the extreme-anomalous tail for aluminium at coherence length `ξ`
(nm), with the free-electron `λ_L²` at the cited density. -/
noncomputable def aluminumDiffuseDepth (ξ : ℝ) : ℝ :=
  diffuseDepth (pippardTail ξ (londonDepthSqNm aluminumElectronDensity))

/-- The specular depth of the extreme-anomalous tail for aluminium at coherence length `ξ`
(nm), with the free-electron `λ_L²` at the cited density. -/
noncomputable def aluminumSpecularDepth (ξ : ℝ) : ℝ :=
  specularDepth (pippardTail ξ (londonDepthSqNm aluminumElectronDensity))

theorem londonDepthSqNm_pos : 0 < londonDepthSqNm aluminumElectronDensity := by
  linarith [londonDepthSqNm_bracket.1]

/-- **Aluminium, diffuse surface, from the depth formula.** For every `ξ₀` in the
coherence-length interval `[1500, 1700] nm` (Tinkham's effective-`v_F` value) with the
free-electron `λ_L²`, the diffuse depth of the extreme-anomalous tail lies in `[40, 42] nm`,
inside the `[30, 70] nm` band, and outside the recorded 1σ interval `[45, 55] nm`. The last
part holds for this mixed pair of inputs only; see `pippard_freeElectron_consistent`. The
cube coefficient is not an input here: `diffuseDepth_pippardTail_cube` derives it from the
depth formula. -/
theorem aluminumDiffuseDepth_mem {ξ : ℝ} (hξ : ξ ∈ aluminum_coherence_length.interval) :
    (40 : ℝ) ≤ aluminumDiffuseDepth ξ ∧ aluminumDiffuseDepth ξ ≤ 42 ∧
      aluminumDiffuseDepth ξ ∈
        TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      aluminumDiffuseDepth ξ ∉ london_penetration_al.interval := by
  have hξ0 : 0 < ξ := by linarith [(coherence_interval_bounds hξ).1]
  have hrel := diffuseDepth_pippardTail_cube hξ0 londonDepthSqNm_pos
  obtain ⟨h1, h2⟩ := pippardDiffuse_depth_mem hξ hrel
  obtain ⟨hb, -, -, hn⟩ := pippard_in_band_below_measurement
    ⟨pippardSpecularCoeff_le_diffuse, le_rfl⟩ hξ hrel
  exact ⟨h1, h2, hb, hn⟩

/-- **Aluminium, specular surface, from the depth formula.** For every `ξ₀` in the
coherence-length interval (Tinkham's effective-`v_F` value) with the free-electron `λ_L²`,
the specular depth of the extreme-anomalous tail lies in `[35.6, 37.3] nm`, inside the band,
and outside the recorded 1σ interval. -/
theorem aluminumSpecularDepth_mem {ξ : ℝ} (hξ : ξ ∈ aluminum_coherence_length.interval) :
    (356 / 10 : ℝ) ≤ aluminumSpecularDepth ξ ∧ aluminumSpecularDepth ξ ≤ 373 / 10 ∧
      aluminumSpecularDepth ξ ∈
        TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
      aluminumSpecularDepth ξ ∉ london_penetration_al.interval := by
  have hξ0 : 0 < ξ := by linarith [(coherence_interval_bounds hξ).1]
  have hrel := specularDepth_pippardTail_cube hξ0 londonDepthSqNm_pos
  obtain ⟨h1, h2⟩ := pippardSpecular_depth_mem hξ hrel
  obtain ⟨hb, -, -, hn⟩ := pippard_in_band_below_measurement
    ⟨le_rfl, pippardSpecularCoeff_le_diffuse⟩ hξ hrel
  exact ⟨h1, h2, hb, hn⟩

/-- **Specular is `8/9` of diffuse**, for every positive `ξ` and `L`, now for the depths
themselves: `specularDepth (pippardTail ξ L) = (8/9) · diffuseDepth (pippardTail ξ L)`. -/
theorem specularDepth_eq_eight_ninths_diffuseDepth {ξ L : ℝ} (hξ : 0 < ξ) (hL : 0 < L) :
    specularDepth (pippardTail ξ L) = 8 / 9 * diffuseDepth (pippardTail ξ L) :=
  specular_eq_eight_ninths_diffuse (specularDepth_pippardTail_cube hξ hL)
    (diffuseDepth_pippardTail_cube hξ hL)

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

/-- **Sensitivity of `λ < 45` to the coefficient.** With the coefficient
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

/-- **Sensitivity of `λ < 45` to the `λ_L` input.** With the literal `λ_L = 16 nm`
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

/-! ## The inputs come from two models

The theorems above pair the free-electron `λ_L` with the coherence-length interval of
`aluminum_coherence_length`. That record says its 1600 nm is Tinkham's empirical,
effective-`v_F` value (back-solved `v_F ≈ 1.37 × 10⁶ m/s`). It also says the free-electron
evaluation `ħ v_F / (π Δ₀)` with `v_F = 2.03 × 10⁶ m/s` and `Δ₀ = 0.18 meV` gives about
2363 nm, outside the band (`aluminum_coherence_free_electron_derivation_excluded`). So the
pair mixes two models. In the extreme-anomalous cube law only the product `ξ₀ λ_L²` enters,
and that product does not depend on the carrier mass when `v_F` and `λ_L` use the same mass
(`coherence_london_product_mass_free`). Taking both inputs from the free-electron model
moves the diffuse depth into the recorded interval and leaves the specular depth below it
(`pippard_freeElectron_consistent`). So only the claim that every surface convention stays
below `45 nm` comes from the mixed inputs. With one-model inputs the diffuse depth enters
`[45, 55]` (`46.6`–`46.8 nm`) while the specular depth stays below it (`41.4`–`41.6 nm`;
`42`–`43.9 nm` with Tinkham's 1600 ± 100 nm and the 16 nm literal, `pippard_with_literal_16nm`).
Whether a shortfall remains therefore depends on the surface convention, which is not
decided here. -/

/-- **The extreme-anomalous product does not depend on the carrier mass.** With the BCS
coherence length `ξ₀ = ħ v_F / (π Δ)`, the Fermi velocity `v_F = ħ k_F / m` of carriers of
mass `m`, and the London depth `λ_L² = m / (μ₀ n e²)` of the same carriers,
`ξ₀ λ_L² = ħ² k_F / (π Δ μ₀ n e²)` for every `m ≠ 0`. The hypothesis `m ≠ 0` is used; the
other factors need no sign or nonvanishing condition (both sides are `0` when a denominator
vanishes). The two BCS and London formulas are cited, not derived here. -/
theorem coherence_london_product_mass_free (hbar kF Δ μ0 n e : ℝ) {m : ℝ} (hm : m ≠ 0) :
    hbar * (hbar * kF / m) / (Real.pi * Δ) * londonDepthSq m μ0 n e =
      hbar ^ 2 * kF / (Real.pi * Δ * (μ0 * n * e ^ 2)) := by
  unfold londonDepthSq
  rw [div_mul_div_comm]
  congr 1
  field_simp

/-- **Two carrier masses, one product.** For every two nonzero masses `m₁` and `m₂`, the
product `ξ₀ λ_L²` of `coherence_london_product_mass_free` is the same, as long as `ξ₀` and
`λ_L` use the same mass. So a free-electron pair and an effective-mass pair with the same
`k_F`, `Δ` and `n` give the same Pippard depth. -/
theorem coherence_london_product_eq (hbar kF Δ μ0 n e : ℝ) {m₁ m₂ : ℝ}
    (h₁ : m₁ ≠ 0) (h₂ : m₂ ≠ 0) :
    hbar * (hbar * kF / m₁) / (Real.pi * Δ) * londonDepthSq m₁ μ0 n e =
      hbar * (hbar * kF / m₂) / (Real.pi * Δ) * londonDepthSq m₂ μ0 n e := by
  rw [coherence_london_product_mass_free _ _ _ _ _ _ h₁,
    coherence_london_product_mass_free _ _ _ _ _ _ h₂]

/-- **A mixed pair rescales the product by `m₂ / m₁`.** If `ξ₀` uses carriers of mass
`m₁` and `λ_L` uses mass `m₂`, the product `ξ₀ λ_L²` is `m₂ / m₁` times the single-mass
value of `coherence_london_product_mass_free`. This holds for all real inputs with no
hypothesis (both sides are `0` when `m₁ = 0` or a denominator vanishes). In the cube law
the depth then scales by `(m₂ / m₁)^{1/3}`. -/
theorem coherence_london_product_mixed (hbar kF Δ μ0 n e m₁ m₂ : ℝ) :
    hbar * (hbar * kF / m₁) / (Real.pi * Δ) * londonDepthSq m₂ μ0 n e =
      m₂ / m₁ * (hbar ^ 2 * kF / (Real.pi * Δ * (μ0 * n * e ^ 2))) := by
  unfold londonDepthSq
  simp only [div_eq_mul_inv, mul_inv]
  ring

/-- **The free-electron coherence length of aluminium, in nm:** `10⁹ · ħ v_F / (π Δ₀)`,
written with the in-tree BCS coherence length `cm_classics_s991_bcsCoherence`
(`CondensedMatterClassicsTest`) at exactly the inputs of
`aluminum_coherence_free_electron_derivation_excluded`: CODATA `ħ = 1.054571817 × 10⁻³⁴ J s`,
the Ashcroft–Mermin free-electron `v_F = 2.03 × 10⁶ m/s` and
`Δ₀ = 0.18 meV = 2.8839179412 × 10⁻²³ J` (all cited there). About 2362.9 nm. This is the
same number that `cm_classics_s991_bcs_pippard_coherence_and_helium_ratio_matches_derived`
brackets; it is not a second definition of the formula. -/
noncomputable def freeElectronCoherenceNm : ℝ :=
  10 ^ 9 * cm_classics_s991_bcsCoherence (1054571817 / 10 ^ 43) (203 * 10 ^ 4)
    (28839179412 / 10 ^ 33)

/-- **`2362 nm ≤ ξ₀(free electron) ≤ 2363 nm`**, taken from the bracket conjunct of
`cm_classics_s991_bcs_pippard_coherence_and_helium_ratio_matches_derived`. Not a new bound:
it restates the s991 result for `freeElectronCoherenceNm`. -/
theorem freeElectronCoherenceNm_mem_Icc :
    freeElectronCoherenceNm ∈ Set.Icc (2362 : ℝ) 2363 :=
  cm_classics_s991_bcs_pippard_coherence_and_helium_ratio_matches_derived.2.1

/-- **`2362 nm < ξ₀(free electron) < 2364 nm`**, outside the coherence-length interval
`[1500, 1700] nm` of `aluminum_coherence_length`. The upper end follows from the s991
bracket (`freeElectronCoherenceNm_mem_Icc`, `≤ 2363`). What this theorem adds is the strict
lower end and the exclusion from the measurement interval `[1500, 1700] nm`. The s991 result
excludes a different set, the band `[1400, 1800] nm` of `AluminumCoherenceTest`. -/
theorem freeElectronCoherenceNm_bracket :
    (2362 : ℝ) < freeElectronCoherenceNm ∧ freeElectronCoherenceNm < 2364 ∧
      freeElectronCoherenceNm ∉ aluminum_coherence_length.interval := by
  have hp2 := pi_lt_rat
  have hpi : 0 < Real.pi := Real.pi_pos
  have h1 : (2362 : ℝ) < freeElectronCoherenceNm := by
    unfold freeElectronCoherenceNm cm_classics_s991_bcsCoherence
    rw [mul_div_assoc', lt_div_iff₀ (by positivity)]
    nlinarith
  have h2 : freeElectronCoherenceNm < 2364 := by
    linarith [freeElectronCoherenceNm_mem_Icc.2]
  refine ⟨h1, h2, fun h => ?_⟩
  have := (coherence_interval_bounds h).2
  linarith

/-- **Pippard depth with all-free-electron inputs.** For every `ξ₀` in `[2350, 2370] nm`
(this window contains `freeElectronCoherenceNm ≈ 2362.9 nm`, and also `≈ 2356.4 nm`, the
value with `v_F = ħ (3π² n)^{1/3} / m_e` computed from the cited density instead of the
tabulated 2.03 × 10⁶ m/s; that second number is from `numeric_checks.py`, not Lean) and the
free-electron `λ_L²` at the cited density:
* every real diffuse solution lies in `[46.6, 46.8] nm`, inside the `[30, 70]` band and
  inside the recorded 1σ interval `[45, 55]` of `london_penetration_al`;
* every real specular solution lies in `[41.4, 41.6] nm`, inside the band and outside the
  recorded interval.
So with inputs from one model, whether the depth reaches the recorded interval depends on
the surface convention. Combined with `pippard_in_band_below_measurement`, this shows that
only the claim that every coefficient from specular to diffuse gives `λ < 45 nm` comes from
mixing Tinkham's effective-`v_F` `ξ₀` with the free-electron `λ_L`; the specular depth
stays below `45 nm` with one-model inputs too. Which convention fits is not decided here.
No agreement with the measurement is claimed; the formulas and inputs stay cited. -/
theorem pippard_freeElectron_consistent {ξ lamD lamS : ℝ}
    (hξ : 2350 ≤ ξ ∧ ξ ≤ 2370)
    (hD : lamD ^ 3 = pippardDiffuseCoeff * ξ * londonDepthSqNm aluminumElectronDensity)
    (hS : lamS ^ 3 = pippardSpecularCoeff * ξ * londonDepthSqNm aluminumElectronDensity) :
    ((466 / 10 : ℝ) ≤ lamD ∧ lamD ≤ 468 / 10 ∧
        lamD ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
        lamD ∈ london_penetration_al.interval) ∧
      ((414 / 10 : ℝ) ≤ lamS ∧ lamS ≤ 416 / 10 ∧
        lamS ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) ∧
        lamS ∉ london_penetration_al.interval) := by
  obtain ⟨hd1, hd2⟩ := pippardDiffuseCoeff_bracket
  obtain ⟨hs1, hs2⟩ := pippardSpecularCoeff_bracket
  obtain ⟨hL1, hL2⟩ := londonDepthSqNm_bracket
  have hbD := cube_bounds_of_product (c₀ := 27566 / 10 ^ 5) (c₁ := 27567 / 10 ^ 5)
    (ξ₀ := 2350) (ξ₁ := 2370) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (lo := 466 / 10) (hi := 468 / 10)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hd1.le, hd2.le⟩ hξ ⟨hL1.le, hL2.le⟩ (by norm_num) (by norm_num) hD
  have hbS := cube_bounds_of_product (c₀ := (8 / 9) ^ 3 * (27566 / 10 ^ 5))
    (c₁ := (8 / 9) ^ 3 * (27567 / 10 ^ 5))
    (ξ₀ := 2350) (ξ₁ := 2370) (L₀ := 15636 / 100) (L₁ := 15637 / 100)
    (lo := 414 / 10) (hi := 416 / 10)
    (by norm_num) (by norm_num) (by norm_num)
    ⟨hs1.le, hs2.le⟩ hξ ⟨hL1.le, hL2.le⟩ (by norm_num) (by norm_num) hS
  have hband : ∀ x : ℝ, 30 ≤ x → x ≤ 70 →
      x ∈ TestablePrediction.theoreticalBound (alpha := LondonPenetrationAlTest) := by
    intro x h1 h2
    change x ∈ Set.Icc (30 : ℝ) 70
    exact ⟨h1, h2⟩
  have hint : ∀ x : ℝ, x ∈ london_penetration_al.interval ↔ 45 ≤ x ∧ x ≤ 55 := by
    intro x
    rw [Measurement.interval, Set.mem_Icc]
    simp only [london_penetration_al]
    push_cast
    constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith
  refine ⟨⟨hbD.1, hbD.2, hband _ (by linarith [hbD.1]) (by linarith [hbD.2]),
      (hint _).2 ⟨by linarith [hbD.1], by linarith [hbD.2]⟩⟩,
    ⟨hbS.1, hbS.2, hband _ (by linarith [hbS.1]) (by linarith [hbS.2]),
      fun h => by linarith [((hint _).1 h).1, hbS.2]⟩⟩

/-- **The tree's free-electron coherence length itself**: the diffuse and specular cube-law
solutions at `ξ₀ = freeElectronCoherenceNm` satisfy the conclusions of
`pippard_freeElectron_consistent`. The diffuse one lies in the recorded 1σ interval. -/
theorem pippard_at_freeElectronCoherence {lamD lamS : ℝ}
    (hD : lamD ^ 3 = pippardDiffuseCoeff * freeElectronCoherenceNm *
      londonDepthSqNm aluminumElectronDensity)
    (hS : lamS ^ 3 = pippardSpecularCoeff * freeElectronCoherenceNm *
      londonDepthSqNm aluminumElectronDensity) :
    ((466 / 10 : ℝ) ≤ lamD ∧ lamD ≤ 468 / 10 ∧ lamD ∈ london_penetration_al.interval) ∧
      ((414 / 10 : ℝ) ≤ lamS ∧ lamS ≤ 416 / 10 ∧ lamS ∉ london_penetration_al.interval) := by
  obtain ⟨h1, h2, -⟩ := freeElectronCoherenceNm_bracket
  obtain ⟨⟨d1, d2, -, d4⟩, ⟨s1, s2, -, s4⟩⟩ :=
    pippard_freeElectron_consistent ⟨by linarith, by linarith⟩ hD hS
  exact ⟨⟨d1, d2, d4⟩, ⟨s1, s2, s4⟩⟩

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
#check @integral_x_div_cube_add_one
#check @integral_log_one_add_inv_cube
#check @integral_specular_tail
#check @integral_diffuse_tail
#check @specularDepth_pippardTail_cube
#check @diffuseDepth_pippardTail_cube
#check @specularDepth_eq_eight_ninths_diffuseDepth
#check @aluminumDiffuseDepth_mem
#check @aluminumSpecularDepth_mem
#check @coherence_london_product_mass_free
#check @coherence_london_product_eq
#check @coherence_london_product_mixed
#check @freeElectronCoherenceNm_mem_Icc
#check @freeElectronCoherenceNm_bracket
#check @pippard_freeElectron_consistent
#check @pippard_at_freeElectronCoherence

/-- One conduction electron per atom (`6.02 × 10²⁸ m⁻³`) still gives a local depth below
30 nm. -/
example : londonDepthNm (602 * 10 ^ 26) < 30 := londonDepthNm_lt_30 _ (by norm_num)

/-- The central coherence length `ξ₀ = 1600 nm` with the free-electron `λ_L` (the mixed
inputs), diffuse convention: the unique cube-law solution `pippardDepth` lies in
`[40, 42] nm`, inside the band, below the 1σ interval. -/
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

/-- The central coherence length `ξ₀ = 1600 nm`, from the depth formulas themselves: the
diffuse depth lies in `[40, 42] nm`, the specular depth in `[35.6, 37.3] nm`, and the specular
depth is `8/9` of the diffuse one. -/
example :
    ((40 : ℝ) ≤ aluminumDiffuseDepth 1600 ∧ aluminumDiffuseDepth 1600 ≤ 42) ∧
      ((356 / 10 : ℝ) ≤ aluminumSpecularDepth 1600 ∧ aluminumSpecularDepth 1600 ≤ 373 / 10) ∧
      aluminumSpecularDepth 1600 = 8 / 9 * aluminumDiffuseDepth 1600 := by
  have hξ : (1600 : ℝ) ∈ aluminum_coherence_length.interval := by
    have := aluminum_coherence_length.value_mem_interval
    simpa [aluminum_coherence_length] using this
  obtain ⟨d1, d2, -, -⟩ := aluminumDiffuseDepth_mem hξ
  obtain ⟨s1, s2, -, -⟩ := aluminumSpecularDepth_mem hξ
  exact ⟨⟨d1, d2⟩, ⟨s1, s2⟩,
    specularDepth_eq_eight_ninths_diffuseDepth (by norm_num) londonDepthSqNm_pos⟩

/-- All-free-electron inputs, from the depth formulas themselves: at
`ξ₀ = freeElectronCoherenceNm` the diffuse depth of the aluminium tail lies in the recorded
1σ interval and the specular depth does not. So `pippard_at_freeElectronCoherence` is not
vacuous. -/
example :
    diffuseDepth (pippardTail freeElectronCoherenceNm (londonDepthSqNm aluminumElectronDensity))
        ∈ london_penetration_al.interval ∧
      specularDepth (pippardTail freeElectronCoherenceNm
        (londonDepthSqNm aluminumElectronDensity)) ∉ london_penetration_al.interval := by
  have hξ0 : 0 < freeElectronCoherenceNm := by linarith [freeElectronCoherenceNm_bracket.1]
  obtain ⟨⟨-, -, d⟩, ⟨-, -, s⟩⟩ := pippard_at_freeElectronCoherence
    (diffuseDepth_pippardTail_cube hξ0 londonDepthSqNm_pos)
    (specularDepth_pippardTail_cube hξ0 londonDepthSqNm_pos)
  exact ⟨d, s⟩

/-- Mass cancellation on a concrete case: carriers of mass `1` and of mass `3/2` give the same
product `ξ₀ λ_L²` with every other input set to `1`. -/
example : (1 : ℝ) * (1 * 1 / 1) / (Real.pi * 1) * londonDepthSq 1 1 1 1 =
    1 * (1 * 1 / (3 / 2)) / (Real.pi * 1) * londonDepthSq (3 / 2) 1 1 1 :=
  coherence_london_product_eq 1 1 1 1 1 1 one_ne_zero (by norm_num)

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

assert_pure_kernel quad_pos
assert_pure_kernel sqrt3_sq
assert_pure_kernel sqrt3_pos
assert_pure_kernel atanPart_zero
assert_pure_kernel logPart_zero
assert_pure_kernel atanPart_tendsto
assert_pure_kernel logPart_tendsto
assert_pure_kernel hasDerivAt_logLin
assert_pure_kernel hasDerivAt_logQuad
assert_pure_kernel hasDerivAt_atanPart
assert_pure_kernel atan_deriv_eq
assert_pure_kernel specAnti_hasDerivAt
assert_pure_kernel integral_x_div_cube_add_one
assert_pure_kernel diffG_hasDerivAt
assert_pure_kernel diffAnti_hasDerivAt
assert_pure_kernel diffAnti_continuousWithinAt
assert_pure_kernel xlog_tendsto
assert_pure_kernel integral_log_one_add_inv_cube
assert_pure_kernel integral_specular_tail
assert_pure_kernel integral_diffuse_tail
assert_pure_kernel specularDepth_tail
assert_pure_kernel diffuseDepth_tail
assert_pure_kernel tail_cube_root
assert_pure_kernel specularDepth_pippardTail_cube
assert_pure_kernel diffuseDepth_pippardTail_cube
assert_pure_kernel londonDepthSqNm_pos
assert_pure_kernel aluminumDiffuseDepth_mem
assert_pure_kernel aluminumSpecularDepth_mem
assert_pure_kernel specularDepth_eq_eight_ninths_diffuseDepth
assert_pure_kernel coherence_london_product_mass_free
assert_pure_kernel coherence_london_product_eq
assert_pure_kernel coherence_london_product_mixed
assert_pure_kernel freeElectronCoherenceNm_mem_Icc
assert_pure_kernel freeElectronCoherenceNm_bracket
assert_pure_kernel pippard_freeElectron_consistent
assert_pure_kernel pippard_at_freeElectronCoherence
end PhysProof.AluminumPippardPenetration

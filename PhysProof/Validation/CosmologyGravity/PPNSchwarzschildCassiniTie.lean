/- @dashboard
id: ppn_schwarzschild_cassini_tie
label: Schwarzschild-forced PPN γ = β = 1 against Cassini and LLR, and the exact Brans–Dicke ω bound
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: schwarzschild_isotropic_ppn, precision_gr_test
desc: Routes the iff theorems of SchwarzschildPPN (the isotropic Schwarzschild expansion admits exactly γ = 1 and β = 1) into the Cassini and Lunar Laser Ranging measurement intervals of PrecisionGRTest: every admitted γ lies in ppn_gamma's 1σ interval [0.999998, 1.000044] and every admitted β in ppn_beta's [0.999963, 1.000119], both in the u = M/ρ → 0⁺ form and in the ρ → ∞ form at fixed M > 0 (γ read off g_ρρ, which carries Schwarzschild's g_rr = 1/f). Then solves the Brans–Dicke value γ(ω) = (1 + ω)/(2 + ω) against the same encoded interval in exact rationals: for ω > −2, γ(ω) is in the 1σ interval iff ω ≥ 499998 and in the 2σ interval iff ω ≥ 39998; over all real ω the exact sets are ω ≥ 499998 or ω ≤ −250022/11 (1σ) and ω ≥ 39998 or ω ≤ −1000134/67 (2σ).
relevance: PrecisionGRTest labels its γ and β nodes "GR: γ = 1" and "GR: β = 1" without deriving the 1; SchwarzschildPPN derives it from the Schwarzschild lapse but no Validation module imported it. This module connects the two and turns the Cassini node into the standard lower bound on the Brans–Dicke coupling, with the ω < −2 branch that the naive iff misses stated and refuted.
diffRationale: Rewrites with the cited iff theorems; the ω bounds are linear inequalities after clearing a denominator of known sign (le_div_iff₀ / le_div_iff_of_neg), split by trichotomy at ω = −2.
ref: C. H. Brans and R. H. Dicke, Phys. Rev. 124, 925 (1961); B. Bertotti, L. Iess, P. Tortora, Nature 425, 374 (2003); C. M. Will, Living Rev. Relativ. 17, 4 (2014)
url: https://doi.org/10.12942/lrr-2014-4
-/

/- PLAIN
Two numbers, **γ** and **β**, summarize how gravity stretches space and slows clocks near the Sun. An earlier file in the library proved that the Schwarzschild exterior, rewritten in the coordinates the solar-system tests use, leaves room for exactly one value of each: γ = 1 and β = 1. This file sets those forced values beside the measured windows the library already records, from the Cassini radio link (γ) and from lunar laser ranging (β), and checks that both land inside. Then it takes a rival theory, Brans–Dicke gravity, whose γ = (1 + ω)/(2 + ω) depends on a coupling knob ω, and asks how large ω must be before the rival's γ fits the Cassini window. The exact answer, from the window's own numbers, is ω ≥ 499,998 for the one-standard-deviation window and ω ≥ 39,998 for two standard deviations. The bound usually quoted for Cassini, ω above about 40,000, is the two-standard-deviation one; the one-standard-deviation number is larger because the measured centre sits 2.1 × 10⁻⁵ above 1, so that window's lower edge is only 2 × 10⁻⁶ below 1. One surprise: the formula also lands in the window for very negative ω (below about −22,729), because there γ sits just above 1, so the clean threshold needs ω > −2, which every physically sensible Brans–Dicke theory satisfies.
confidence: 80
breaks: The Schwarzschild metric, the PPN reading of its expansion and the Brans–Dicke formula for γ are cited, not derived. The windows are the library's encoded numbers (the β number's published source is flagged as unidentified in PrecisionGRTest). A window that contains 1 does not single out general relativity: Brans–Dicke with a large enough ω fits it too.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="16" width="70" height="7" stroke="var(--green)" fill="var(--green)" fill-opacity="0.15"/>
  <line x1="6" y1="20" x2="76" y2="20" stroke="var(--text2)" stroke-dasharray="2.5 2.5"/>
  <path d="M8 72 C 18 34, 34 25, 74 21" stroke="var(--amber)"/>
  <line x1="50" y1="14" x2="50" y2="74" stroke="var(--text2)"/>
  <circle cx="50" cy="22.6" r="2" fill="var(--amber)" stroke="var(--amber)"/>
  <text x="53" y="72" font-size="8" fill="var(--text2)" stroke="none">ω*</text>
  <text x="8" y="12" font-size="8" fill="var(--green)" stroke="none">γ=1</text>
</svg>
-/

/- REFERENCES
PAPER: C. H. Brans and R. H. Dicke, "Mach's Principle and a Relativistic Theory of Gravitation", Phys. Rev. 124, 925-935 (1961)
  url: https://doi.org/10.1103/PhysRev.124.925
  doi: 10.1103/PhysRev.124.925
  note: The scalar-tensor theory with coupling ω whose PPN parameters are γ = (1 + ω)/(2 + ω), β = 1 (cited, not derived here). DOI not re-fetched in this session.

PAPER: B. Bertotti, L. Iess, P. Tortora, "A test of general relativity using radio links with the Cassini spacecraft", Nature 425, 374-376 (2003)
  url: https://doi.org/10.1038/nature01997
  doi: 10.1038/nature01997
  note: γ − 1 = (2.1 ± 2.3) × 10⁻⁵, encoded as PrecisionGRTest.ppn_gamma; this module uses the encoded rationals only.

PAPER: C. M. Will, "The Confrontation between General Relativity and Experiment", Living Rev. Relativ. 17, 4 (2014)
  url: https://doi.org/10.12942/lrr-2014-4
  doi: 10.12942/lrr-2014-4
  note: PPN metric in the standard gauge and the scalar-tensor value γ = (1 + ω)/(2 + ω) (cited, not derived here).
-/

import PhysProof.Physics.Gravity.SchwarzschildPPN
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Util.AssertPureKernel

/-!
# Schwarzschild's forced PPN values against Cassini and LLR, and the exact Brans–Dicke ω bound

One-line answer: every γ (β) that the isotropic Schwarzschild expansion admits lies in the
Cassini (LLR) 1σ interval the library records, and the Brans–Dicke value
`γ(ω) = (1 + ω)/(2 + ω)` lies in the Cassini 1σ interval iff `ω ≥ 499998` (2σ iff
`ω ≥ 39998`) for `ω > −2`, with the exact all-`ω` sets also proved. Without `ω > −2` the
iff is false (the 1σ window also admits every `ω ≤ −250022/11`). The commonly quoted Cassini
bound `ω > 4 × 10⁴` (Will 2014, cited) matches the 2σ threshold here (`2 + ω ≥ 40000`), not
the 1σ one. The 1σ threshold is an order of magnitude larger because the encoded central
value `1.000021` sits `2.1 × 10⁻⁵` above 1, which leaves the 1σ lower edge only `2 × 10⁻⁶`
below 1.

## Main definitions

* `bransDickeGamma ω = (1 + ω)/(2 + ω)`, the Brans–Dicke PPN `γ` (cited formula).
* `cassiniTwoSigma`, the closed `2σ` interval of `ppn_gamma`, built the same way as
  `PrecisionGRTest.gr_prediction_mem_hulse_taylor_2sigma` builds its `2σ` interval.

## Main results

### A. The Schwarzschild-forced values against the measurement nodes

* `schwarzschild_gamma_mem_cassini`, `schwarzschild_beta_mem_llr`: for every real `γ` (`β`),
  if `B(u) − (1 + 2γu) = o(u)` (`A(u) − (1 − 2u + 2βu²) = o(u²)`) as `u → 0⁺`, then `γ`
  (`β`) lies in `ppn_gamma.interval = [0.999998, 1.000044]`
  (`ppn_beta.interval = [0.999963, 1.000119]`). Here `A(u) = ((1 − u/2)/(1 + u/2))²` and
  `B(u) = (1 + u/2)⁴` are `SchwarzschildPPN.ppnLapse` and `ppnSpatial`.
* `isotropic_grr_gamma_mem_cassini`, `isotropic_lapse_beta_mem_llr`: the same in the
  isotropic radius as `ρ → ∞` at fixed `M > 0`, with `γ` read off
  `g_ρρ = (dr/dρ)²/f(r(ρ))` (which carries Schwarzschild's `g_rr = 1/f`) and `β` off
  `−g_tt = f(r(ρ))`.
* `schwarzschild_admitted_gamma_eq_singleton`, `schwarzschild_admitted_beta_eq_singleton`:
  the admitted sets are exactly `{1}`, so the tie is not vacuous.
* `schwarzschild_gamma_mem_ppnGammaTest_bound`, `schwarzschild_beta_mem_ppnBetaTest_bound`:
  the admitted values also lie in the `[0.999, 1.001]` bands of the `PPNGammaTest` and
  `PPNBetaTest` instances, whose labels "GR: γ = 1" and "GR: β = 1" this derivation now
  backs.
* `schwarzschild_ppn_cassini_llr_tie`: the package.

### B. Brans–Dicke against the Cassini interval

* `bransDickeGamma_mem_cassini_iff`: for `−2 < ω`, `γ(ω) ∈ ppn_gamma.interval ↔ 499998 ≤ ω`.
* `bransDickeGamma_mem_cassiniTwoSigma_iff`: for `−2 < ω`, `γ(ω) ∈ cassiniTwoSigma ↔ 39998 ≤ ω`.
  In terms of `2 + ω` the thresholds are exactly `500000` and `40000`: the encoded lower
  edges are `1 − 1/500000` and `1 − 1/40000`.
* `bransDickeGamma_mem_cassini_iff_all`, `bransDickeGamma_mem_cassiniTwoSigma_iff_all`: over
  all real `ω` (Lean's `x/0 = 0` at `ω = −2`), the exact sets are
  `ω ≥ 499998 ∨ ω ≤ −250022/11` and `ω ≥ 39998 ∨ ω ≤ −1000134/67`.
* `bransDickeGamma_tendsto_one`: `γ(ω) → 1` as `ω → ∞`;
  `bransDicke_not_admitted_by_schwarzschild`: for every real `ω`, `γ(ω)` is not admitted by
  the Schwarzschild expansion. This extends `SchwarzschildPPN.brans_dicke_omega_zero_excluded`
  (the case `ω = 0`) to every `ω`.

### Controls (each a kernel-checked refutation of a nearby false claim)

* `bransDicke_cassini_iff_needs_domain`: the iff without `−2 < ω` is false; at `ω = −10⁶`,
  `γ = 999999/999998 ∈ [0.999998, 1.000044]` although `ω < 499998`.
* `bransDicke_omega_threshold_sharp`: `ω = 499998` is in and `499997` is out at 1σ;
  `39998` is in and `39997` is out at 2σ.
* `bransDicke_forty_thousand_two_sigma_only`: `ω = 40000` passes 2σ and fails 1σ, so for
  these numbers the round threshold `4 × 10⁴` matches the 2σ interval, not the 1σ one.
* `without_lapse_gamma_not_mem_cassini`: dropping Schwarzschild's `1/f` from `g_ρρ` forces
  `γ = 0` (`SchwarzschildPPN.isotropic_grr_without_lapse_gamma_iff`), which the Cassini
  interval excludes.
* `isotropic_beta_tie_needs_positive_mass`: without `0 < M` the `ρ → ∞` tie is false; at
  `M = 0` the gauge function `(M/ρ)²` is identically `0` and every `β` is admitted
  (`isotropic_beta_massless_admits_any`), including `β = 0 ∉ ppn_beta.interval`.
* `cassini_does_not_force_schwarzschild`: the converse of the tie is false; `γ(499998) =
  0.999998` lies in the Cassini interval and is not admitted by the Schwarzschild expansion.

## Why this matters

`PrecisionGRTest` compares the Cassini and LLR numbers with the value 1 labelled "GR".
`SchwarzschildPPN` derives that 1 from the Schwarzschild lapse as an iff, but nothing tied
the two. With the tie, the value the measurement nodes compare against is the one the
expansion forces, and the same Cassini interval becomes a quantitative bound on the leading
scalar-tensor alternative.

## Where it breaks (cited inputs and scope)

* Restated from `SchwarzschildPPN`: the Schwarzschild line element is **cited**
  (Schwarzschild 1916), not solved from Einstein's equations; the PPN identification
  `−g_tt = 1 − 2U + 2βU² + …`, `g_ij = (1 + 2γU)δ_ij + …` with `U = M/ρ` in the standard
  gauge is **cited** (Will 2014). The `u → 0⁺` γ theorem is a statement about
  `B(u) = (1 + u/2)⁴`. On the exterior `B(M/ρ)` equals both `g_θθ/ρ² = (r/ρ)²`, which the
  chart `r = ρ(1 + M/(2ρ))²` fixes alone, and `g_ρρ = (dr/dρ)²/f`, which carries
  Schwarzschild's `g_rr = 1/f` (`SchwarzschildPPN.isotropic_spatial_conformal`). The
  Schwarzschild input therefore enters the γ tie through `g_ρρ`, which is why part A also
  states the `ρ → ∞` γ tie on `g_ρρ`.
* The Brans–Dicke formula `γ = (1 + ω)/(2 + ω)` is **cited** (Brans–Dicke 1961; Will 2014),
  not derived from the Brans–Dicke field equations. Brans–Dicke also has `β = 1`, so LLR's
  `β` interval puts no bound on `ω`; no theorem here is stated about it.
* The intervals are the library's encoded rationals: Cassini `1.000021 ± 0.000023`
  (Bertotti, Iess, Tortora 2003) and LLR `1.000041 ± 0.000078`. The LLR value carries the
  s921 **citation defect** recorded in `PrecisionGRTest.ppn_beta` (the cited paper does not
  print it; the source is unidentified), so the β tie is a statement about the encoded
  interval, not about a verified publication. The `2σ` interval is `value ± 2·uncertainty`
  of the same record; no confidence level or likelihood is formalised.
* The tie runs one way: a value inside the interval need not be admitted
  (`cassini_does_not_force_schwarzschild`). The measurement does not single out the
  Schwarzschild values; it is consistent with them, and, for `ω > −2`, with Brans–Dicke
  exactly when `ω ≥ 499998` (1σ) or `ω ≥ 39998` (2σ).
* No `TestablePrediction` instance is added. `isConsistent` asks whether a measurement
  interval lies inside a theory band; the results here are about a predicted point lying
  inside the measurement interval, the form `PrecisionGRTest` uses for
  `gr_prediction_mem_ppn_gamma_interval`.

Provenance: session 1062, task `claude-ppn-cassini-brans-dicke-tie-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.PPNSchwarzschildCassiniTie

open PhysProof
open PhysProof.Physics.Gravity.SchwarzschildPPN
open PhysProof.Physics.Gravity.PhotonSphere
open Filter Topology Asymptotics

noncomputable section

/-! ## The encoded intervals in closed form -/

/-- Cassini's 1σ interval as encoded in `PrecisionGRTest.ppn_gamma`:
    `1.000021 ∓ 0.000023 = [0.999998, 1.000044] = [499999/500000, 250011/250000]`. -/
theorem cassini_interval_eq :
    ppn_gamma.interval = Set.Icc (499999 / 500000 : ℝ) (250011 / 250000) := by
  rw [Measurement.interval]
  congr 1 <;> simp [ppn_gamma] <;> norm_num

/-- The LLR 1σ interval as encoded in `PrecisionGRTest.ppn_beta` (citation defect s921, see
    the module header): `1.000041 ∓ 0.000078 = [0.999963, 1.000119]`. -/
theorem llr_interval_eq :
    ppn_beta.interval = Set.Icc (999963 / 1000000 : ℝ) (1000119 / 1000000) := by
  rw [Measurement.interval]
  congr 1 <;> simp [ppn_beta] <;> norm_num

/-- Cassini's closed `2σ` interval `[value − 2·uncertainty, value + 2·uncertainty]` of the
    same `ppn_gamma` record (no confidence level is formalised). -/
def cassiniTwoSigma : Set ℝ :=
  Set.Icc ((ppn_gamma.value : ℝ) - 2 * ppn_gamma.uncertainty)
    ((ppn_gamma.value : ℝ) + 2 * ppn_gamma.uncertainty)

/-- `cassiniTwoSigma = [0.999975, 1.000067] = [39999/40000, 1000067/1000000]`. -/
theorem cassiniTwoSigma_eq :
    cassiniTwoSigma = Set.Icc (39999 / 40000 : ℝ) (1000067 / 1000000) := by
  rw [cassiniTwoSigma]
  congr 1 <;> simp [ppn_gamma] <;> norm_num

/-! ## A. The Schwarzschild-forced PPN values lie in the measurement intervals -/

/-- **Every γ admitted by the isotropic Schwarzschild spatial factor lies in Cassini's 1σ
    interval.** For every real `γ`: if `(1 + u/2)⁴ − (1 + 2γu) = o(u)` as `u → 0⁺`, then
    `γ ∈ ppn_gamma.interval`. The hypothesis forces `γ = 1` (`ppn_gamma_iff`), and
    `1 ∈ [0.999998, 1.000044]` (`gr_prediction_mem_ppn_gamma_interval`). -/
theorem schwarzschild_gamma_mem_cassini (γ : ℝ)
    (h : (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)) :
    γ ∈ ppn_gamma.interval := by
  rw [(ppn_gamma_iff γ).mp h]
  exact gr_prediction_mem_ppn_gamma_interval

/-- **Every β admitted by the isotropic Schwarzschild lapse lies in the LLR 1σ interval.**
    For every real `β`: if `((1 − u/2)/(1 + u/2))² − (1 − 2u + 2βu²) = o(u²)` as `u → 0⁺`,
    then `β ∈ ppn_beta.interval` (the encoded interval, citation defect s921). -/
theorem schwarzschild_beta_mem_llr (β : ℝ)
    (h : (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2)) :
    β ∈ ppn_beta.interval := by
  rw [(ppn_beta_iff β).mp h]
  exact gr_prediction_mem_ppn_beta_interval

/-- **The γ tie in the isotropic radius, on the Schwarzschild radial component.** For every
    `M > 0` and every real `γ`: if `(dr/dρ)²/f(r(ρ)) − (1 + 2γ M/ρ) = o(M/ρ)` as `ρ → ∞`, then
    `γ ∈ ppn_gamma.interval`. The component `g_ρρ = (dr/dρ)²/f` carries Schwarzschild's
    `g_rr = 1/f`; dropping `1/f` gives `γ = 0` instead (`without_lapse_gamma_not_mem_cassini`). -/
theorem isotropic_grr_gamma_mem_cassini (M : ℝ) (hM : 0 < M) (γ : ℝ)
    (h : (fun ρ => deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ - (1 + 2 * γ * (M / ρ)))
        =o[atTop] (fun ρ => M / ρ)) :
    γ ∈ ppn_gamma.interval := by
  rw [(isotropic_ppn_gamma_iff_grr M hM γ).mp h]
  exact gr_prediction_mem_ppn_gamma_interval

/-- **The β tie in the isotropic radius.** For every `M > 0` and every real `β`: if
    `f(r(ρ)) − (1 − 2M/ρ + 2β(M/ρ)²) = o((M/ρ)²)` as `ρ → ∞`, then `β ∈ ppn_beta.interval`.
    `0 < M` is load-bearing (`isotropic_beta_tie_needs_positive_mass`). -/
theorem isotropic_lapse_beta_mem_llr (M : ℝ) (hM : 0 < M) (β : ℝ)
    (h : (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ) + 2 * β * (M / ρ) ^ 2)) =o[atTop]
        (fun ρ => (M / ρ) ^ 2)) :
    β ∈ ppn_beta.interval := by
  rw [(isotropic_ppn_beta_iff M hM β).mp h]
  exact gr_prediction_mem_ppn_beta_interval

/-- The set of `γ` admitted by the `u → 0⁺` spatial expansion is exactly `{1}`
    (non-vacuity of `schwarzschild_gamma_mem_cassini`). -/
theorem schwarzschild_admitted_gamma_eq_singleton :
    {γ : ℝ | (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)} = {1} :=
  Set.ext fun γ => ppn_gamma_iff γ

/-- The set of `β` admitted by the `u → 0⁺` lapse expansion is exactly `{1}`
    (non-vacuity of `schwarzschild_beta_mem_llr`). -/
theorem schwarzschild_admitted_beta_eq_singleton :
    {β : ℝ | (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2)} =
      {1} :=
  Set.ext fun β => ppn_beta_iff β

/-- Every admitted `γ` lies in the `[0.999, 1.001]` band of the `PPNGammaTest` instance,
    the band `PrecisionGRTest` labels "GR: γ = 1". -/
theorem schwarzschild_gamma_mem_ppnGammaTest_bound (γ : ℝ)
    (h : (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)) :
    γ ∈ TestablePrediction.theoreticalBound (alpha := PPNGammaTest) := by
  rw [(ppn_gamma_iff γ).mp h]
  show (1 : ℝ) ∈ Set.Icc (999 / 1000 : ℝ) (1001 / 1000)
  constructor <;> norm_num

/-- Every admitted `β` lies in the `[0.999, 1.001]` band of the `PPNBetaTest` instance,
    the band `PrecisionGRTest` labels "GR: β = 1". -/
theorem schwarzschild_beta_mem_ppnBetaTest_bound (β : ℝ)
    (h : (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0] (fun u => u ^ 2)) :
    β ∈ TestablePrediction.theoreticalBound (alpha := PPNBetaTest) := by
  rw [(ppn_beta_iff β).mp h]
  show (1 : ℝ) ∈ Set.Icc (999 / 1000 : ℝ) (1001 / 1000)
  constructor <;> norm_num

/-- **Package.** The admitted sets are `{1}`, they lie in the Cassini and LLR 1σ intervals,
    and for every `M > 0` the `ρ → ∞` readings (γ off `g_ρρ`, β off `−g_tt`) land in the same
    intervals. -/
theorem schwarzschild_ppn_cassini_llr_tie :
    {γ : ℝ | (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)} = {1} ∧
    {β : ℝ | (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0]
        (fun u => u ^ 2)} = {1} ∧
    {γ : ℝ | (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u)} ⊆
        ppn_gamma.interval ∧
    {β : ℝ | (fun u => ppnLapse u - (1 - 2 * u + 2 * β * u ^ 2)) =o[𝓝[>] 0]
        (fun u => u ^ 2)} ⊆ ppn_beta.interval ∧
    (∀ M : ℝ, 0 < M → ∀ γ : ℝ,
      (fun ρ => deriv (isotropicRadius M) ρ ^ 2 / isotropicLapse M ρ - (1 + 2 * γ * (M / ρ)))
        =o[atTop] (fun ρ => M / ρ) → γ ∈ ppn_gamma.interval) ∧
    (∀ M : ℝ, 0 < M → ∀ β : ℝ,
      (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ) + 2 * β * (M / ρ) ^ 2)) =o[atTop]
        (fun ρ => (M / ρ) ^ 2) → β ∈ ppn_beta.interval) :=
  ⟨schwarzschild_admitted_gamma_eq_singleton, schwarzschild_admitted_beta_eq_singleton,
    fun γ h => schwarzschild_gamma_mem_cassini γ h, fun β h => schwarzschild_beta_mem_llr β h,
    isotropic_grr_gamma_mem_cassini, isotropic_lapse_beta_mem_llr⟩

/-! ### Controls for part A -/

/-- **Control: Cassini rejects the radial component without `1/f`.** For every `M > 0` and
    every real `γ`: if `(dr/dρ)² − (1 + 2γ M/ρ) = o(M/ρ)` as `ρ → ∞` (flat `dr²` pulled back
    along the isotropic chart, Schwarzschild's `1/f` dropped), then `γ ∉ ppn_gamma.interval`.
    The hypothesis forces `γ = 0` (`isotropic_grr_without_lapse_gamma_iff`), below `0.999998`. -/
theorem without_lapse_gamma_not_mem_cassini (M : ℝ) (hM : 0 < M) (γ : ℝ)
    (h : (fun ρ => deriv (isotropicRadius M) ρ ^ 2 - (1 + 2 * γ * (M / ρ)))
        =o[atTop] (fun ρ => M / ρ)) :
    γ ∉ ppn_gamma.interval := by
  rw [(isotropic_grr_without_lapse_gamma_iff M hM γ).mp h, cassini_interval_eq, Set.mem_Icc]
  norm_num

/-- At `M = 0` the gauge `(M/ρ)²` is identically `0` and the lapse is `1`, so the `ρ → ∞`
    β expansion holds for **every** real `β`. -/
theorem isotropic_beta_massless_admits_any (β : ℝ) :
    (fun ρ => isotropicLapse 0 ρ - (1 - 2 * (0 / ρ) + 2 * β * (0 / ρ) ^ 2)) =o[atTop]
      (fun ρ => (0 / ρ) ^ 2) := by
  have h : (fun ρ : ℝ => isotropicLapse 0 ρ - (1 - 2 * (0 / ρ) + 2 * β * (0 / ρ) ^ 2)) =
      fun _ => 0 := by
    funext ρ
    simp [isotropicLapse, schwarzschildLapse]
  rw [h]
  exact isLittleO_zero _ _

/-- **Control: `0 < M` is load-bearing in `isotropic_lapse_beta_mem_llr`.** The statement
    with the mass hypothesis dropped is false: at `M = 0`, `β = 0` is admitted
    (`isotropic_beta_massless_admits_any`) and `0 ∉ [0.999963, 1.000119]`. -/
theorem isotropic_beta_tie_needs_positive_mass :
    ¬ ∀ M β : ℝ,
      (fun ρ => isotropicLapse M ρ - (1 - 2 * (M / ρ) + 2 * β * (M / ρ) ^ 2)) =o[atTop]
        (fun ρ => (M / ρ) ^ 2) → β ∈ ppn_beta.interval := by
  intro h
  have h0 := h 0 0 (isotropic_beta_massless_admits_any 0)
  rw [llr_interval_eq, Set.mem_Icc] at h0
  norm_num at h0

/-! ## B. Brans–Dicke `γ(ω)` against the Cassini interval -/

/-- The Brans–Dicke PPN parameter `γ(ω) = (1 + ω)/(2 + ω)` (cited: Brans–Dicke 1961,
    Will 2014). At `ω = −2` Lean's convention `x/0 = 0` gives `0`. -/
def bransDickeGamma (ω : ℝ) : ℝ := (1 + ω) / (2 + ω)

/-- `γ(ω) = 1 − 1/(2 + ω)` away from `ω = −2`. -/
theorem bransDickeGamma_eq (ω : ℝ) (hω : 2 + ω ≠ 0) :
    bransDickeGamma ω = 1 - 1 / (2 + ω) := by
  unfold bransDickeGamma
  field_simp
  ring

/-- For `ω > −2`, `γ(ω) < 1`. Through the cited PPN factor `(1 + γ)/2` of light deflection
    and Shapiro delay (not formalised here), Brans–Dicke in this range predicts less of both
    than the Schwarzschild value `γ = 1`. -/
theorem bransDickeGamma_lt_one (ω : ℝ) (hω : -2 < ω) : bransDickeGamma ω < 1 := by
  have h2 : 0 < 2 + ω := by linarith
  rw [bransDickeGamma, div_lt_one h2]
  linarith

/-- **Cassini 1σ bound on the Brans–Dicke coupling, exact.** For `−2 < ω`:
    `γ(ω) ∈ ppn_gamma.interval ↔ 499998 ≤ ω`, i.e. `2 + ω ≥ 500000`, because the encoded
    lower edge is `0.999998 = 1 − 1/500000`. The upper edge `1.000044` never binds here
    (`bransDickeGamma_lt_one`). The range `ω > −3/2` in which the Brans–Dicke scalar has
    positive kinetic energy (cited, not formalised) lies inside `ω > −2`. -/
theorem bransDickeGamma_mem_cassini_iff (ω : ℝ) (hω : -2 < ω) :
    bransDickeGamma ω ∈ ppn_gamma.interval ↔ 499998 ≤ ω := by
  have h2 : 0 < 2 + ω := by linarith
  rw [cassini_interval_eq, Set.mem_Icc, bransDickeGamma, le_div_iff₀ h2, div_le_iff₀ h2]
  constructor
  · rintro ⟨h1, -⟩
    linarith
  · intro h
    constructor <;> linarith

/-- **Cassini 2σ bound on the Brans–Dicke coupling, exact.** For `−2 < ω`:
    `γ(ω) ∈ cassiniTwoSigma ↔ 39998 ≤ ω`, i.e. `2 + ω ≥ 40000`, because the encoded
    `2σ` lower edge is `0.999975 = 1 − 1/40000`. -/
theorem bransDickeGamma_mem_cassiniTwoSigma_iff (ω : ℝ) (hω : -2 < ω) :
    bransDickeGamma ω ∈ cassiniTwoSigma ↔ 39998 ≤ ω := by
  have h2 : 0 < 2 + ω := by linarith
  rw [cassiniTwoSigma_eq, Set.mem_Icc, bransDickeGamma, le_div_iff₀ h2, div_le_iff₀ h2]
  constructor
  · rintro ⟨h1, -⟩
    linarith
  · intro h
    constructor <;> linarith

/-- **The exact 1σ set over all real `ω`.** `γ(ω) ∈ ppn_gamma.interval ↔
    ω ≥ 499998 ∨ ω ≤ −250022/11`. For `ω < −2`, `γ(ω) = 1 + 1/|2 + ω| > 1`, and the encoded
    upper edge `1.000044 = 1 + 11/250000` admits it once `|2 + ω| ≥ 250000/11`. At `ω = −2`,
    `γ = 0` (Lean's `x/0 = 0`), which is outside. -/
theorem bransDickeGamma_mem_cassini_iff_all (ω : ℝ) :
    bransDickeGamma ω ∈ ppn_gamma.interval ↔ 499998 ≤ ω ∨ ω ≤ -250022 / 11 := by
  rcases lt_trichotomy ω (-2) with hlt | heq | hgt
  · have h2 : 2 + ω < 0 := by linarith
    rw [cassini_interval_eq, Set.mem_Icc, bransDickeGamma, le_div_iff_of_neg h2,
      div_le_iff_of_neg h2]
    constructor
    · rintro ⟨-, h⟩
      right
      linarith
    · rintro (h | h)
      · exfalso
        linarith
      · constructor <;> linarith
  · subst heq
    rw [cassini_interval_eq, Set.mem_Icc, bransDickeGamma]
    norm_num
  · rw [bransDickeGamma_mem_cassini_iff ω hgt]
    constructor
    · exact Or.inl
    · rintro (h | h)
      · exact h
      · exfalso
        linarith

/-- **The exact 2σ set over all real `ω`.** `γ(ω) ∈ cassiniTwoSigma ↔
    ω ≥ 39998 ∨ ω ≤ −1000134/67` (upper `2σ` edge `1.000067 = 1 + 67/1000000`). -/
theorem bransDickeGamma_mem_cassiniTwoSigma_iff_all (ω : ℝ) :
    bransDickeGamma ω ∈ cassiniTwoSigma ↔ 39998 ≤ ω ∨ ω ≤ -1000134 / 67 := by
  rcases lt_trichotomy ω (-2) with hlt | heq | hgt
  · have h2 : 2 + ω < 0 := by linarith
    rw [cassiniTwoSigma_eq, Set.mem_Icc, bransDickeGamma, le_div_iff_of_neg h2,
      div_le_iff_of_neg h2]
    constructor
    · rintro ⟨-, h⟩
      right
      linarith
    · rintro (h | h)
      · exfalso
        linarith
      · constructor <;> linarith
  · subst heq
    rw [cassiniTwoSigma_eq, Set.mem_Icc, bransDickeGamma]
    norm_num
  · rw [bransDickeGamma_mem_cassiniTwoSigma_iff ω hgt]
    constructor
    · exact Or.inl
    · rintro (h | h)
      · exact h
      · exfalso
        linarith

/-- `γ(ω) ≠ 1` for every real `ω` (including `ω = −2`, where Lean gives `0`). -/
theorem bransDickeGamma_ne_one (ω : ℝ) : bransDickeGamma ω ≠ 1 := by
  unfold bransDickeGamma
  intro h
  by_cases h2 : 2 + ω = 0
  · rw [h2, div_zero] at h
    exact zero_ne_one h
  · rw [div_eq_one_iff_eq h2] at h
    linarith

/-- **No finite Brans–Dicke coupling fits the Schwarzschild expansion.** For every real `ω`,
    `(1 + u/2)⁴ − (1 + 2γ(ω)u)` is not `o(u)` as `u → 0⁺`. Extends
    `SchwarzschildPPN.brans_dicke_omega_zero_excluded` (`ω = 0`) to every `ω`. -/
theorem bransDicke_not_admitted_by_schwarzschild (ω : ℝ) :
    ¬ (fun u => ppnSpatial u - (1 + 2 * bransDickeGamma ω * u)) =o[𝓝[>] 0] (fun u => u) := by
  rw [ppn_gamma_iff]
  exact bransDickeGamma_ne_one ω

/-- `γ(ω) → 1` as `ω → ∞`: the Schwarzschild-forced value is the large-coupling limit. -/
theorem bransDickeGamma_tendsto_one : Tendsto bransDickeGamma atTop (𝓝 1) := by
  have h : Tendsto (fun ω : ℝ => 2 + ω) atTop atTop :=
    tendsto_atTop_add_const_left _ 2 tendsto_id
  have h2 : Tendsto (fun ω : ℝ => 1 - (2 + ω)⁻¹) atTop (𝓝 (1 - 0)) :=
    (tendsto_inv_atTop_zero.comp h).const_sub 1
  rw [sub_zero] at h2
  refine h2.congr' ?_
  filter_upwards [eventually_gt_atTop (-2)] with ω hω
  have hne : 2 + ω ≠ 0 := by linarith
  unfold bransDickeGamma
  field_simp
  ring

/-! ### Controls for part B -/

/-- **Control: the domain hypothesis `−2 < ω` is load-bearing.** The iff of
    `bransDickeGamma_mem_cassini_iff` stated for every real `ω` is false: at `ω = −10⁶`,
    `γ = 999999/999998 ≈ 1.000001` lies in `[0.999998, 1.000044]` although `ω < 499998`. -/
theorem bransDicke_cassini_iff_needs_domain :
    ¬ ∀ ω : ℝ, (bransDickeGamma ω ∈ ppn_gamma.interval ↔ 499998 ≤ ω) := by
  intro h
  have hmem : bransDickeGamma (-1000000) ∈ ppn_gamma.interval := by
    rw [bransDickeGamma_mem_cassini_iff_all]
    right
    norm_num
  have := (h (-1000000)).mp hmem
  norm_num at this

/-- **Control: the thresholds are sharp.** `ω = 499998` is in the 1σ interval and `499997`
    is not; `ω = 39998` is in the 2σ interval and `39997` is not. -/
theorem bransDicke_omega_threshold_sharp :
    bransDickeGamma 499998 ∈ ppn_gamma.interval ∧
    bransDickeGamma 499997 ∉ ppn_gamma.interval ∧
    bransDickeGamma 39998 ∈ cassiniTwoSigma ∧
    bransDickeGamma 39997 ∉ cassiniTwoSigma := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [bransDickeGamma_mem_cassini_iff _ (by norm_num)]
  · rw [bransDickeGamma_mem_cassini_iff _ (by norm_num)]
    norm_num
  · rw [bransDickeGamma_mem_cassiniTwoSigma_iff _ (by norm_num)]
  · rw [bransDickeGamma_mem_cassiniTwoSigma_iff _ (by norm_num)]
    norm_num

/-- **Control: `ω = 40000` passes 2σ and fails 1σ.** For these encoded numbers the round
    threshold `4 × 10⁴` matches the `2σ` interval (`2 + ω ≥ 40000`); a 1σ reading of it is
    false. -/
theorem bransDicke_forty_thousand_two_sigma_only :
    bransDickeGamma 40000 ∈ cassiniTwoSigma ∧ bransDickeGamma 40000 ∉ ppn_gamma.interval := by
  refine ⟨?_, ?_⟩
  · rw [bransDickeGamma_mem_cassiniTwoSigma_iff _ (by norm_num)]
    norm_num
  · rw [bransDickeGamma_mem_cassini_iff _ (by norm_num)]
    norm_num

/-- **Control: the tie runs one way.** Some `γ` in the Cassini interval is not admitted by
    the Schwarzschild expansion: `γ(499998) = 0.999998`. The measurement is consistent with
    the forced value without singling it out. -/
theorem cassini_does_not_force_schwarzschild :
    ∃ γ ∈ ppn_gamma.interval,
      ¬ (fun u => ppnSpatial u - (1 + 2 * γ * u)) =o[𝓝[>] 0] (fun u => u) :=
  ⟨bransDickeGamma 499998, bransDicke_omega_threshold_sharp.1,
    bransDicke_not_admitted_by_schwarzschild 499998⟩

/-! ## Checks and concrete instances -/

#check @schwarzschild_gamma_mem_cassini
#check @schwarzschild_beta_mem_llr
#check @isotropic_grr_gamma_mem_cassini
#check @isotropic_lapse_beta_mem_llr
#check @schwarzschild_ppn_cassini_llr_tie
#check @bransDickeGamma_mem_cassini_iff
#check @bransDickeGamma_mem_cassiniTwoSigma_iff
#check @bransDickeGamma_mem_cassini_iff_all
#check @bransDickeGamma_mem_cassiniTwoSigma_iff_all

/-- Concrete instance: `γ = 1` is admitted by the spatial expansion, hence lies in the
    Cassini interval through the tie (not through `gr_prediction_mem_ppn_gamma_interval`
    directly). -/
example : (1 : ℝ) ∈ ppn_gamma.interval :=
  schwarzschild_gamma_mem_cassini 1 ((ppn_gamma_iff 1).mpr rfl)

/-- Concrete instance: at `M = 1` the `ρ → ∞` β tie applies with `β = 1`. -/
example : (1 : ℝ) ∈ ppn_beta.interval :=
  isotropic_lapse_beta_mem_llr 1 one_pos 1 ((isotropic_ppn_beta_iff 1 one_pos 1).mpr rfl)

/-- Concrete instance: the Brans–Dicke value at `ω = 0` is `1/2`, far outside Cassini. -/
example : bransDickeGamma 0 = 1 / 2 ∧ bransDickeGamma 0 ∉ ppn_gamma.interval := by
  refine ⟨by norm_num [bransDickeGamma], ?_⟩
  rw [bransDickeGamma_mem_cassini_iff _ (by norm_num)]
  norm_num

/-- Concrete instance: `γ(499998) = 499999/500000`, exactly the encoded lower edge. -/
example : bransDickeGamma 499998 = 499999 / 500000 := by
  norm_num [bransDickeGamma]

/-- Concrete instance: the negative-branch witness `γ(−10⁶) = 999999/999998`. -/
example : bransDickeGamma (-1000000) = 999999 / 999998 := by
  norm_num [bransDickeGamma]

assert_pure_kernel cassini_interval_eq
assert_pure_kernel llr_interval_eq
assert_pure_kernel cassiniTwoSigma_eq
assert_pure_kernel schwarzschild_gamma_mem_cassini
assert_pure_kernel schwarzschild_beta_mem_llr
assert_pure_kernel isotropic_grr_gamma_mem_cassini
assert_pure_kernel isotropic_lapse_beta_mem_llr
assert_pure_kernel schwarzschild_admitted_gamma_eq_singleton
assert_pure_kernel schwarzschild_admitted_beta_eq_singleton
assert_pure_kernel schwarzschild_gamma_mem_ppnGammaTest_bound
assert_pure_kernel schwarzschild_beta_mem_ppnBetaTest_bound
assert_pure_kernel schwarzschild_ppn_cassini_llr_tie
assert_pure_kernel without_lapse_gamma_not_mem_cassini
assert_pure_kernel isotropic_beta_massless_admits_any
assert_pure_kernel isotropic_beta_tie_needs_positive_mass
assert_pure_kernel bransDickeGamma_eq
assert_pure_kernel bransDickeGamma_lt_one
assert_pure_kernel bransDickeGamma_mem_cassini_iff
assert_pure_kernel bransDickeGamma_mem_cassiniTwoSigma_iff
assert_pure_kernel bransDickeGamma_mem_cassini_iff_all
assert_pure_kernel bransDickeGamma_mem_cassiniTwoSigma_iff_all
assert_pure_kernel bransDickeGamma_ne_one
assert_pure_kernel bransDicke_not_admitted_by_schwarzschild
assert_pure_kernel bransDickeGamma_tendsto_one
assert_pure_kernel bransDicke_cassini_iff_needs_domain
assert_pure_kernel bransDicke_omega_threshold_sharp
assert_pure_kernel bransDicke_forty_thousand_two_sigma_only
assert_pure_kernel cassini_does_not_force_schwarzschild

end

end PhysProof.PPNSchwarzschildCassiniTie

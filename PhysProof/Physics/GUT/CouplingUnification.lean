/- @dashboard
id: gut_coupling
label: Coupling Unification
phase: 8
difficulty: hard
blocks: grand_unification
blockedBy: gut_georgi_glashow, sm_gauge_group, renormalization_group
desc: Running gauge coupling constants and the grand unification prediction — the three SM couplings converge at M_GUT
relevance: The most quantitative prediction of grand unification is that the three SM coupling constants (α₁, α₂, α₃) converge to a single value α_GUT at the unification scale M_GUT ∼ 10¹⁶ GeV. This is computed using the renormalization group equations with the one-loop β-function coefficients for each SM subgroup. The near-convergence of couplings in the SM (exact in SUSY) is considered the strongest quantitative evidence for grand unification.
diffRationale: Hard. Requires extending the existing RG infrastructure (RenormalizationGroup.lean) to handle multi-coupling running, the Dynkin index computation for SM representations, and the threshold correction analysis at the GUT scale. The one-loop β-coefficients are concrete numbers.
ref: Georgi, Quinn & Weinberg, PRL 33 (1974)
url: https://doi.org/10.1103/PhysRevLett.33.451
links:
  - Gauge coupling unification (nLab) | https://ncatlab.org/nlab/show/gauge+coupling+unification | nlab
  - Renormalization group (Wikipedia) | https://en.wikipedia.org/wiki/Renormalization_group | wiki
  - Asymptotic freedom (Wikipedia) | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Running coupling constant (Wikipedia) | https://en.wikipedia.org/wiki/Coupling_constant#Running_coupling | wiki
  - Georgi, Quinn & Weinberg (1974) | https://doi.org/10.1103/PhysRevLett.33.451 | paper
---
# Gauge Coupling Unification

## The one-loop running

The three Standard Model gauge couplings run according to:

    d(1/αᵢ)/d(ln μ) = bᵢ/(2π)     (equivalently dαᵢ/d(ln μ) = -(bᵢ/2π)·αᵢ²)

where the one-loop β-function coefficients for the SM (with N_gen = 3
generations and N_H = 1 Higgs doublet) are:

    b₁ = -4/3 · N_gen - 1/10 · N_H = -4 - 1/10 = -41/10
    b₂ = 22/3 - 4/3 · N_gen - 1/6 · N_H = 22/3 - 4 - 1/6 = 19/6
    b₃ = 11 - 4/3 · N_gen = 11 - 4 = 7

(Sign convention: bᵢ > 0 means asymptotic freedom.)

## The unification condition

At the GUT scale M_GUT, all three couplings meet:
    α₁(M_GUT) = α₂(M_GUT) = α₃(M_GUT) = α_GUT

The GUT normalization of U(1)_Y includes a factor 5/3:
    α₁ = (5/3) α'   where α' = g'²/(4π)

With this normalization, the SM couplings nearly converge at
∼ 10¹⁵⁻¹⁶ GeV — and provably never meet exactly
(`sm_couplings_do_not_unify`, crossing scales off by > 25%,
`sm_crossing_scales_disagree`). In the MSSM (minimal supersymmetric
SM) the crossing scales agree to better than 0.5% in the RG log-scale
variable `log(M/M_Z)/(2π)` (~17% in mass units — the log is the natural
RG coordinate; `mssm_crossing_scales_agree`; exact one-loop coincidence at the
rounded inputs is still false, `mssm_couplings_do_not_unify_exactly`)
— this asymmetry was historically the strongest evidence for SUSY
GUTs, and is now kernel-checked.

## Predictions

1. **Weinberg angle:** sin²θ_W = 3/8 at M_GUT, running down to ≈ 0.231 at M_Z
2. **GUT scale:** M_GUT ≈ 2 × 10¹⁶ GeV (from intersection of couplings)
3. **Proton lifetime:** τ_p ∝ M_GUT⁴ / α_GUT² ∼ 10³⁴⁻³⁵ years (SUSY SU(5))

## Main definitions

* `betaCoeff_SM` — one-loop β-function coefficients (b₁, b₂, b₃)
* `runningCoupling` — solution of the one-loop RG equation
* `unification_condition` — α₁(M) = α₂(M) = α₃(M)
* `weinbergAngle_running` — sin²θ_W(μ) from the running couplings

## References

* Georgi, Quinn & Weinberg, *PRL* 33 (1974) — first GUT RG analysis
* Dimopoulos, Raby & Wilczek, *Phys. Rev. D* 24 (1981) — SUSY unification
* Langacker & Luo, *Phys. Rev. D* 44 (1991) — precision unification analysis
-/

/- NARRATIVE
Coupling unification is the most quantitative prediction of grand unification: the
three Standard Model gauge couplings (alpha_1, alpha_2, alpha_3), which differ by
orders of magnitude at low energy, converge to a single value alpha_GUT at the
unification scale M_GUT ~ 10^16 GeV. This convergence is computed using one-loop
renormalization group equations with beta-function coefficients determined by the
particle content. The near-convergence in the SM (exact in SUSY extensions) is
considered the strongest empirical evidence for grand unification. This file defines
the one-loop beta coefficients, the running coupling solutions, and the unification
condition, connecting to the existing RG infrastructure in RenormalizationGroup.lean.
Session 708 gave the unification condition its first theorems: the SM couplings
provably never meet at any scale (sm_couplings_do_not_unify; crossing scales
disagree by >25%), while the MSSM crossing scales agree to better than 0.5%
(mssm_crossing_scales_agree) without exact one-loop coincidence at the rounded
inputs (mssm_couplings_do_not_unify_exactly) — the SM/MSSM asymmetry as
kernel-checked mathematics rather than prose.
-/

/- PLAIN
The strengths of nature's three non-gravity forces aren't fixed numbers: as you zoom to higher and higher energies they drift along three sloped lines that lean toward one another, like three differently-priced items whose prices creep together over the years. This file writes the drift rates as plain fractions and the exact rule for the drift, then checks the bookkeeping. One famous mixing ratio, the **Weinberg angle**, is the angle the lines make where they nearly meet: it is proved to be exactly 3/8 at that far-off meeting point and to sit right on the measured value back at ordinary energies.
confidence: 80
breaks: The drawn line slopes and starting heights are copied-in measured numerals, and the near-meeting is drawn schematically; what IS proved (s708) is the negative space — the plain-SM lines provably never share a point, while the SUSY variant's pairwise crossings agree to half a percent in the RG log-scale variable (a band, not an exact meeting; ~17% in raw mass units).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="10" x2="14" y2="66" stroke="var(--text2)"/>
  <line x1="14" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <polyline points="67,63 72,66 67,69" stroke="var(--text2)"/>
  <line x1="14" y1="14" x2="59" y2="45" stroke="var(--text2)"/>
  <line x1="14" y1="40" x2="61" y2="43" stroke="var(--text2)"/>
  <line x1="14" y1="62" x2="60" y2="46" stroke="var(--text2)"/>
  <circle cx="14" cy="14" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="14" cy="40" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="14" cy="62" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="60" cy="44.5" r="5" stroke="var(--amber)"/>
  <path d="M 51.7 39 A 10 10 0 0 0 50.6 48" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
PAPER: Georgi, Quinn & Weinberg, "Hierarchy of Interactions in Unified Gauge Theories", PRL 33 (1974) 451
  url: https://doi.org/10.1103/PhysRevLett.33.451
  doi: 10.1103/PhysRevLett.33.451
  cited_by: 2800
  "First calculation of gauge coupling running and GUT scale prediction"

PAPER: Dimopoulos, Raby & Wilczek, "Unification of Couplings", Phys. Lett. B 112 (1982) 133
  url: https://doi.org/10.1016/0370-2693(82)90313-6
  doi: 10.1016/0370-2693(82)90313-6
  cited_by: 1200
  "Precise coupling unification in supersymmetric GUTs"

PAPER: Langacker & Luo, "Implications of Precision Electroweak Experiments", PRD 44 (1991) 817
  url: https://doi.org/10.1103/PhysRevD.44.817
  doi: 10.1103/PhysRevD.44.817
  cited_by: 950
  "Precision analysis of coupling unification with LEP data"
-/

import Mathlib
import PhysProof.Physics.GUT.StandardModelGroup
import PhysProof.Physics.GUT.GeorgiGlashow
import PhysProof.Linter

noncomputable section

open Real

namespace PhysProof

/-!
### One-loop β-function coefficients

The one-loop β-function coefficient bᵢ for gauge group factor Gᵢ
with fermions in representations Rⱼ and scalars in representations Sₖ:

    bᵢ = (11/3) C₂(Gᵢ) - (4/3) Σⱼ T(Rⱼ) - (1/3) Σₖ T(Sₖ)

where C₂(G) is the quadratic Casimir of the adjoint and T(R) is
the Dynkin index of representation R.
-/

/-- The one-loop β-function coefficients for the three SM gauge groups.

    With 3 generations and 1 Higgs doublet:

    b₃ (SU(3)): (11/3)·3 - (4/3)·3·(1/2)·2 = 11 - 4 = 7
    b₂ (SU(2)): (11/3)·2 - (4/3)·3·(1/2)·4 - (1/3)·(1/2) = 22/3 - 4 - 1/6 = 19/6
    b₁ (U(1)):  0 - (4/3)·3·Σ Y² - (1/3)·Σ Y²_scalars = -41/10

    (b₁ uses the GUT-normalized hypercharge with factor 5/3.) -/
structure BetaCoefficients where
  b1 : ℚ  -- U(1)_Y (GUT normalized)
  b2 : ℚ  -- SU(2)_L
  b3 : ℚ  -- SU(3)_C

/-- The Standard Model one-loop β coefficients (3 generations, 1 Higgs doublet).

    These determine how the coupling constants run from low to high energy.
    The signs tell us:
    - b₃ = 7 > 0: SU(3) is asymptotically free (coupling decreases at high E)
    - b₂ = 19/6 > 0: SU(2) is asymptotically free
    - b₁ = -41/10 < 0: U(1) is NOT asymptotically free (coupling increases)

    Reference: Georgi, Quinn & Weinberg (1974) -/
def betaCoeff_SM : BetaCoefficients where
  b1 := -41/10  -- U(1)_Y
  b2 := 19/6    -- SU(2)_L
  b3 := 7       -- SU(3)_C

/-- SU(3) is asymptotically free (b₃ > 0).

    Construction-tautology disclosure: `betaCoeff_SM` is the hard-coded
    Georgi–Quinn–Weinberg literal defined just above, so this is a sign check
    of our own recorded constant (`simp` unfolds the record and sees `7 > 0`).
    The physics lives in the cited literal, not in this proof. -/
theorem su3_asymptotically_free : betaCoeff_SM.b3 > 0 := by
  simp [betaCoeff_SM]

/-- SU(2) is asymptotically free (b₂ > 0).

    Construction-tautology disclosure: as for `su3_asymptotically_free`, a
    sign check of the hard-coded `betaCoeff_SM` literal (`19/6 > 0` after
    unfolding). The content is the cited coefficient, not the proof. -/
theorem su2_asymptotically_free : betaCoeff_SM.b2 > 0 := by
  simp [betaCoeff_SM]

/-- U(1) is NOT asymptotically free (b₁ < 0). -/
theorem u1_not_asymptotically_free : betaCoeff_SM.b1 < 0 := by
  norm_num [betaCoeff_SM]

/-!
### The MSSM β-coefficients

In the Minimal Supersymmetric Standard Model (MSSM), each SM particle
gets a superpartner. The β-coefficients change to:

    b₃ᵐˢˢᵐ = 3,  b₂ᵐˢˢᵐ = -1,  b₁ᵐˢˢᵐ = -33/5

With THESE coefficients, the three pairwise crossing scales agree to
better than 0.5% (kernel-checked: `mssm_crossing_scales_agree`; exact
one-loop coincidence at the recorded rounded inputs remains false,
`mssm_couplings_do_not_unify_exactly`) — this was the strongest
quantitative evidence for SUSY GUTs.
-/

/-- The MSSM one-loop β coefficients.

    The key change from the SM: SUSY partners contribute additional
    fermion and scalar loops that reduce the β-coefficients. The
    crucial result: with MSSM coefficients, the three couplings
    converge to sub-percent agreement in the RG log-scale variable at
    M_GUT ≈ 2 × 10¹⁶ GeV (kernel-checked band:
    `mssm_crossing_scales_agree`; in mass units the two crossings sit
    ~17% apart — the log is the natural RG coordinate).

    Reference: Dimopoulos, Raby & Wilczek (1981) -/
def betaCoeff_MSSM : BetaCoefficients where
  b1 := -33/5   -- U(1)_Y (GUT normalized)
  b2 := -1      -- SU(2)_L (no longer AF!)
  b3 := 3       -- SU(3)_C (still AF, but weaker)

/-!
### Running coupling constants

The one-loop solution of the RG equation is:

    1/αᵢ(μ) = 1/αᵢ(μ₀) + bᵢ/(2π) · ln(μ/μ₀)

Starting from the measured values at μ₀ = M_Z ≈ 91.2 GeV:
    α₁⁻¹(M_Z) ≈ 59.0  (GUT normalized)
    α₂⁻¹(M_Z) ≈ 29.57
    α₃⁻¹(M_Z) ≈ 8.5
-/

/-- The one-loop running coupling at energy scale μ, given initial value at μ₀.

    1/α(μ) = 1/α(μ₀) + b/(2π) · ln(μ/μ₀)

    This is the exact solution of d(1/α)/d(ln μ) = b/(2π), equivalently
    dα/d(ln μ) = -(b/2π)·α². With this sign convention b > 0 means 1/α grows
    (α shrinks) as μ increases — asymptotic freedom, matching b₃ = 7 for SU(3). -/
def runningCouplingInverse (α_inv_0 : ℝ) (b : ℝ) (μ μ₀ : ℝ) : ℝ :=
  α_inv_0 + b / (2 * Real.pi) * Real.log (μ / μ₀)

/-- Measured values of the inverse coupling constants at M_Z ≈ 91.2 GeV.

    These are experimental inputs from precision electroweak measurements.
    The U(1) coupling uses the GUT normalization α₁ = (5/3)α'.

    **Provenance (corrected s889).** These are not PDG-tabulated numbers in
    any edition: α₁⁻¹ and α₂⁻¹ are DERIVED from PDG-2022-era electroweak inputs
    (α̂⁻¹(M_Z), sin²θ̂_W; LEP EWWG data) exactly as documented on the
    `alpha1_inv_mz` / `alpha2_inv_mz` records in
    `Validation/ParticlePhysics/AsymptoticFreedomTest.lean`, and α₃⁻¹ is the
    inverse of the PDG-2024 α_s(M_Z). Session 889 also corrected α₂⁻¹ from
    29.6 to 29.57: the old value sat OUTSIDE the landed measurement band
    [29.55, 29.59], a drift now caught by
    `measuredCouplings_inside_pdg_bands` in `FundamentalConstantsTest.lean`. -/
structure MeasuredCouplings where
  α1_inv : ℝ  -- 1/α₁(M_Z) ≈ 59.0 (GUT normalized)
  α2_inv : ℝ  -- 1/α₂(M_Z) ≈ 29.57 (PDG-2022-derived; see AsymptoticFreedomTest.alpha2_inv_mz)
  α3_inv : ℝ  -- 1/α₃(M_Z) ≈ 8.5
  M_Z    : ℝ  -- Z boson mass ≈ 91.19 GeV

/-- Approximate measured couplings at the Z mass. -/
def measuredCouplings : MeasuredCouplings where
  α1_inv := 59.0
  α2_inv := 29.57
  α3_inv := 8.5
  M_Z    := 91.19

/-- The grand unification condition: all three couplings meet at one scale.

    At the GUT scale M_GUT:
      α₁(M_GUT) = α₂(M_GUT) = α₃(M_GUT) = α_GUT

    This gives two equations (α₁ = α₂ and α₂ = α₃) in two unknowns
    (M_GUT and α_GUT), which is generically solvable. The fact that the
    solution is approximately consistent (near-convergence in SM, exact
    in MSSM) is the strongest quantitative evidence for grand unification.

    Reference: Georgi, Quinn & Weinberg (1974) -/
def unification_condition (betas : BetaCoefficients) (mc : MeasuredCouplings) (M_GUT : ℝ) : Prop :=
  let α1_inv_GUT := runningCouplingInverse mc.α1_inv betas.b1 M_GUT mc.M_Z
  let α2_inv_GUT := runningCouplingInverse mc.α2_inv betas.b2 M_GUT mc.M_Z
  let α3_inv_GUT := runningCouplingInverse mc.α3_inv betas.b3 M_GUT mc.M_Z
  α1_inv_GUT = α2_inv_GUT ∧ α2_inv_GUT = α3_inv_GUT

/-- The running Weinberg angle as a function of energy scale.

    sin²θ_W(μ) = g'²/(g² + g'²) = α'(μ) / (α'(μ) + α₂(μ)).

    With the GUT normalization α₁ = (5/3)·α' this becomes
        sin²θ_W(μ) = 3·α₁(μ) / (3·α₁(μ) + 5·α₂(μ)),
    or, in the inverse-coupling variables used throughout this file,
        sin²θ_W(μ) = 3·α₂⁻¹(μ) / (5·α₁⁻¹(μ) + 3·α₂⁻¹(μ)).

    At the GUT scale: α₁ = α₂, so sin²θ_W = 3/8 (see `weinbergAngle_at_GUT` —
    derived from this formula, not baked into a prefactor).
    At M_Z (α₁⁻¹ ≈ 59.0, α₂⁻¹ ≈ 29.57): sin²θ_W ≈ 0.2312, matching the
    measured 0.2312 (PDG 2024). Corrected in the s647 audit: the previous
    body `(3/8)·(α₂⁻¹/α₁⁻¹)` gave 0.188 at M_Z and agreed with this formula
    only at the unification point. -/
def weinbergAngle_running (α1_inv α2_inv : ℝ) : ℝ :=
  3 * α2_inv / (5 * α1_inv + 3 * α2_inv)

/-- At the GUT scale (where α₁ = α₂), the Weinberg angle is exactly 3/8:
    3·α⁻¹ / (5·α⁻¹ + 3·α⁻¹) = 3/8 for any α⁻¹ > 0. -/
theorem weinbergAngle_at_GUT (α_inv : ℝ) (hα : α_inv > 0) :
    weinbergAngle_running α_inv α_inv = 3 / 8 := by
  have hden : (5 : ℝ) * α_inv + 3 * α_inv ≠ 0 := by positivity
  unfold weinbergAngle_running
  rw [div_eq_div_iff hden (by norm_num : (8 : ℝ) ≠ 0)]
  ring

/-- **The running Weinberg angle at the measured M_Z couplings lands in the band
    `[0.231, 0.2315]`** — the OUTPUT of the in-house `weinbergAngle_running`
    formula (the same group-theory-weighted formula whose GUT limit `3/8` is
    derived in `weinbergAngle_at_GUT`), evaluated at `α₁⁻¹ = 59.0, α₂⁻¹ = 29.57`;
    `88.71/383.71 ≈ 0.23119`, matching the measured `sin²θ_W(M_Z) = 0.23121`.

    **Honest scope.** The input inverse-couplings `59.0, 29.57` and the underlying
    one-loop β-coefficients are *recorded experimental numerals*, not assembled
    from Dynkin/Casimir group theory. So this is the running formula's value at
    measured inputs — **not** an end-to-end first-principles running of `3/8`
    down to `M_Z` (that requires the K2 perturbative-loop stack: assembled `β₀`
    color factors + the unification-scale solve, which remain open). The genuine
    derived content is the *formula's structure* and its `3/8` GUT limit; this
    theorem lets the validation node cite the formula's output rather than a free
    literal. -/
theorem weinbergAngle_running_MZ_band :
    weinbergAngle_running 59.0 29.57 ∈ Set.Icc ((231 : ℝ) / 1000) ((2315 : ℝ) / 10000) := by
  rw [Set.mem_Icc]
  constructor <;> norm_num [weinbergAngle_running]

/-- Consistency with the static tree-level prediction `weinbergAngle_GUT`
    (defined as 3/8 : ℚ in `StandardModelGroup.lean`): at equal couplings the
    running formula reproduces it, connecting the two declarations. -/
theorem weinbergAngle_running_eq_GUT (α_inv : ℝ) (hα : α_inv > 0) :
    weinbergAngle_running α_inv α_inv = (weinbergAngle_GUT : ℝ) := by
  rw [weinbergAngle_at_GUT α_inv hα]
  norm_num [weinbergAngle_GUT]

/-!
### The unification scale

Solving the unification condition for the SM β-coefficients gives
M_GUT ∼ 10¹⁵ GeV (SM, approximate convergence) or
M_GUT ∼ 2 × 10¹⁶ GeV (MSSM, precise convergence).
-/

/-- The GUT scale is approximately 10¹⁵⁻¹⁶ GeV.

    The exact value depends on:
    - SM vs MSSM β-coefficients
    - Two-loop corrections
    - Threshold corrections at M_GUT (heavy particles integrated out)
    - Threshold corrections at M_SUSY (if SUSY exists)

    In the MSSM: M_GUT ≈ 2 × 10¹⁶ GeV, α_GUT⁻¹ ≈ 24.3. -/
def gutScale_estimate : ℝ := 2e16  -- GeV, MSSM value

/-- The proton lifetime prediction from coupling unification.

    τ_p ∝ M_GUT⁴ / (α_GUT² · m_p⁵)

    For MSSM SU(5): τ_p ∼ 10³⁴⁻³⁵ years
    For minimal SM SU(5): τ_p ∼ 10³⁰⁻³¹ years (ruled out by Super-K!)

    Current experimental bound (Super-Kamiokande, 2024):
    τ_p > 2.4 × 10³⁴ years (for p → e⁺π⁰)

    Reference: PDG 2024, Proton Decay review -/
def protonLifetime_from_gut (M_GUT α_GUT m_p : ℝ) : ℝ :=
  M_GUT ^ 4 / (α_GUT ^ 2 * m_p ^ 5)

/-- **Dedup lock: the two proton-lifetime scalings in this library are one formula.**

    `GeorgiGlashow.protonLifetime_scaling` and `protonLifetime_from_gut` above have
    syntactically identical bodies `M⁴/(α² m_p⁵)`; the former additionally carries three
    positivity hypotheses which its body never uses. Closing this by `rfl` means the
    duplication is now kernel-enforced: if either definition is edited — a different
    exponent, a prefactor, a change of variable — this theorem stops typechecking and the
    divergence is caught at build time rather than discovered later as two physics
    formulas that quietly disagree.

    `CouplingUnification` already imports `GeorgiGlashow`, so this adds no import edge. -/
theorem protonLifetime_scaling_eq_from_gut (M_X α_GUT m_p : ℝ)
    (hM : 0 < M_X) (hα : 0 < α_GUT) (hm : 0 < m_p) :
    protonLifetime_scaling M_X α_GUT m_p hM hα hm
      = protonLifetime_from_gut M_X α_GUT m_p := rfl

/-!
### Pass 23 (session 708): the unification condition finally has theorems

`unification_condition` was the file's central definition and carried ZERO
theorems anywhere in the repo — the quantitative claims ("SM couplings
nearly converge", "MSSM converges precisely") lived only in prose. The
four theorems below make the β-coefficients and measured couplings
load-bearing, and they make the famous SM/MSSM asymmetry *kernel-checked*:

* the SM couplings **provably never meet** at any scale (exact one-loop
  non-unification — a rational contradiction; `π` and the log atom
  eliminate),
* the two MSSM pairwise-crossing log-scales agree to better than **0.5%**
  (the honest quantitative form of "MSSM unifies"),
* while **exact** one-loop MSSM unification at these rounded inputs is
  also refuted (5.25 ≠ 5.275) — the band IS the maximal honest statement,
* and the SM crossing scales disagree by **more than 25%** — the contrast
  that made the MSSM agreement historically striking.

**Honest scope (all four):** one-loop RGE at the recorded central-value
numerals (`59.0, 29.57, 8.5` at `M_Z`; textbook β-coefficients) with no
uncertainty propagation — the formal claim is exact (non-)crossing at the
recorded inputs; the physical many-σ claim stays with the cited
literature. The β-coefficients are recorded textbook inputs, NOT
assembled from Dynkin/Casimir group theory (K2 stack, open). The MSSM
existence converse ("∃ M near 2×10¹⁶ GeV where the couplings agree to
0.5%") needs a transcendental witness and is not stated here. -/

/-- **The SM couplings never unify (one-loop, exact).** For EVERY scale
    `M`, the one-loop SM running couplings fail the unification condition:
    the `α₁=α₂` and `α₂=α₃` crossing equations demand
    `log(M/M_Z)/(2π) = 81/20 = 4.05` and `= 6321/1150 ≈ 5.497`
    simultaneously — a rational contradiction (eliminating the log atom
    forces `π = 0`). This is the Georgi-Quinn-Weinberg near-miss made
    exact: "nearly converge" is now a theorem about *failing* to converge.
    Robust at `M ≤ 0` too (that branch collapses to `59 = 29.57`). -/
theorem sm_couplings_do_not_unify :
    ∀ M : ℝ, ¬ unification_condition betaCoeff_SM measuredCouplings M := by
  intro M h
  unfold unification_condition runningCouplingInverse at h
  simp only [betaCoeff_SM, measuredCouplings] at h
  obtain ⟨h1, h2⟩ := h
  push_cast at h1 h2
  have h2π : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  field_simp at h1 h2
  nlinarith [Real.pi_pos, h1, h2]

/-- **Exact one-loop MSSM unification is ALSO false at the recorded
    (rounded) inputs.** The two crossing scales are `5.2554` and `5.2675` —
    close (see `mssm_crossing_scales_agree`) but not equal, so the literal
    `unification_condition` fails for every `M`. This kernel-checks the
    honesty caveat: with central-value inputs, "MSSM unifies" is a
    sub-percent *band* statement, never an exact one. -/
theorem mssm_couplings_do_not_unify_exactly :
    ∀ M : ℝ, ¬ unification_condition betaCoeff_MSSM measuredCouplings M := by
  intro M h
  unfold unification_condition runningCouplingInverse at h
  simp only [betaCoeff_MSSM, measuredCouplings] at h
  obtain ⟨h1, h2⟩ := h
  push_cast at h1 h2
  have h2π : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  field_simp at h1 h2
  nlinarith [Real.pi_pos, h1, h2]

/-- **The MSSM crossing scales agree to better than 0.5%.** The
    `α₁=α₂` crossing happens at `log(M/M_Z)/(2π) = (α₁⁻¹−α₂⁻¹)/(b₂−b₁) = 5.2554`
    and the `α₂=α₃` crossing at `(α₂⁻¹−α₃⁻¹)/(b₃−b₂) = 5.2675`; their gap
    is under `1/200` of the scale (actual: `1/434`). Stated over the
    STRUCTURE FIELDS so that flipping any β-coefficient or measured
    coupling breaks the build. This is the quantitative content behind
    "MSSM couplings converge" — the historically strongest numerical
    evidence for SUSY GUTs, as a band theorem. -/
theorem mssm_crossing_scales_agree :
    |(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        ((betaCoeff_MSSM.b2 : ℝ) - (betaCoeff_MSSM.b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_MSSM.b3 : ℝ) - (betaCoeff_MSSM.b2 : ℝ))| <
    (1 / 200) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_MSSM.b3 : ℝ) - (betaCoeff_MSSM.b2 : ℝ))) := by
  simp only [betaCoeff_MSSM, measuredCouplings]
  push_cast
  rw [abs_lt]
  constructor <;> norm_num

/-- **The SM crossing scales disagree by more than 25%** — the contrast
    band to `mssm_crossing_scales_agree` (`4.050` vs `5.497`; relative gap
    `26.3%`). Together the pair kernel-checks the SM/MSSM asymmetry that
    made one-loop unification the flagship quantitative argument for the
    MSSM. -/
theorem sm_crossing_scales_disagree :
    (1 / 4) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_SM.b3 : ℝ) - (betaCoeff_SM.b2 : ℝ))) <
    |(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        ((betaCoeff_SM.b2 : ℝ) - (betaCoeff_SM.b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_SM.b3 : ℝ) - (betaCoeff_SM.b2 : ℝ))| := by
  simp only [betaCoeff_SM, measuredCouplings]
  push_cast
  rw [lt_abs]
  right
  norm_num

#check betaCoeff_SM
#check betaCoeff_MSSM
#check runningCouplingInverse
#check unification_condition
#check weinbergAngle_at_GUT
#check sm_couplings_do_not_unify
#check mssm_couplings_do_not_unify_exactly
#check mssm_crossing_scales_agree
#check sm_crossing_scales_disagree

end PhysProof

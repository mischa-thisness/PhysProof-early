/- @dashboard
id: gut_test
label: GUT & Symmetry Breaking Validation
domain: particle_physics
phase: 10
difficulty: medium
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: Validates GUT candidates against proton decay limits and the weak mixing angle.
relevance: Any Grand Unified Theory (SU(5), SO(10), etc.) must explain why the proton
  hasn't decayed yet. This file encodes the Super-Kamiokande lower bound on proton
  lifetime as a formal constraint that any valid GUT must satisfy.
links:
  - Super-Kamiokande 2014: Search for Proton Decay via p → νK+ using 260 kiloton·year data of Super-Kamiokande | https://arxiv.org/abs/1408.1195 | paper
  - Murayama & Pierce 2002: Not Even Decoupling Can Save Minimal Supersymmetric SU(5) | https://arxiv.org/abs/hep-ph/0108104 | paper
ref: Super-Kamiokande 2020, Search for proton decay via p -> e+ pi0 (Phys. Rev. D 102, 112011); PDG 2024, Electroweak Model review
---
/- @experiment
- name: proton_lifetime_limit
  display_name: "Proton lifetime p -> e+ pi0 (Super-K 2020)"
  lean_def: proton_lifetime_limit
  value: 2.4e34
  uncertainty: 0
  unit: "years"
  theory_bound: "[1e34, inf)"
  theory_bound_name: "GUT proton stability"
  pass: true
  reference: "Takenaka et al., Phys. Rev. D 102, 112011 (2020)"
  doi: "10.1103/PhysRevD.102.112011"
  year: 2020
  lab: "Super-Kamiokande"
- name: proton_lifetime_nuK_limit
  display_name: "Proton lifetime p -> nubar K+ (Super-K 2014)"
  lean_def: proton_lifetime_nuK_limit
  value: 5.9e33
  uncertainty: 0
  unit: "years"
  theory_bound: "[1e33, inf)"
  theory_bound_name: "Surviving-GUT region for the dimension-5 kaon channel"
  pass: true
  reference: "Super-Kamiokande, Phys. Rev. D 90, 072005 (2014)"
  doi: "10.1103/PhysRevD.90.072005"
  year: 2014
  lab: "Super-Kamiokande (260 kiloton-year exposure)"
  witness_level: intended
- name: weak_mixing_angle_pdg
  display_name: "Weak mixing angle sin^2 theta_W(M_Z) (PDG 2020)"
  lean_def: weak_mixing_angle_pdg
  value: 0.23121
  uncertainty: 0.00004
  unit: "dimensionless"
  theory_bound: "[0.22, 0.24]"
  theory_bound_name: "SM electroweak fit"
  pass: true
  reference: "PDG 2020 MS-bar scheme"
  doi: "10.1093/ptep/ptaa104"
  year: 2020
  lab: "PDG"
-/

/- PLAIN
Imagine a watchmaker who guaranteed every clock would stop within a year, but you set thousands running and after a thousand years none has stopped — flat proof the guarantee was false. This file records that exact mismatch for the proton: an early grand-unified theory (**minimal SU(5)**) promised protons would crumble in roughly 10^31 years (the crossed-out mark on the left), while the giant Super-Kamiokande water tank has watched and seen none decay out past 2.4 x 10^34 years (the proton sailing past the green wall on the right), and the Lean math checks that those two numbers simply cannot both be true. It also files the measured 'weak mixing angle' inside the narrow band the surviving theories allow, like confirming a part's size falls within spec.
confidence: 76
breaks: It paints the Super-K bound as direct observation of survival when it is a statistical 90% CL lower limit, and it drops the weak-mixing-angle running-formula witness-depth upgrade entirely.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="30" x2="72" y2="30" stroke="var(--text2)"/>
  <line x1="18" y1="26" x2="24" y2="34" stroke="var(--red)"/>
  <line x1="24" y1="26" x2="18" y2="34" stroke="var(--red)"/>
  <line x1="54" y1="21" x2="54" y2="39" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="28" y1="30" x2="51" y2="30" stroke="var(--green)"/>
  <polyline points="47,26 52,30 47,34" stroke="var(--green)"/>
  <circle cx="63" cy="30" r="4.5" stroke="var(--green)"/>
  <line x1="24" y1="56" x2="24" y2="66" stroke="var(--text2)"/>
  <line x1="56" y1="56" x2="56" y2="66" stroke="var(--text2)"/>
  <line x1="24" y1="61" x2="56" y2="61" stroke="var(--text2)"/>
  <circle cx="40" cy="61" r="3.2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# GUT Experimental Validation

## Main definitions

- `proton_lifetime_limit` : τ(p → e⁺π⁰) > 2.4 × 10³⁴ years (Super-K 2020)
- `weak_mixing_angle_pdg` : sin²θ_W(M_Z) = 0.23121 ± 0.00004 (PDG 2020)

## Physics context

The Super-Kamiokande experiment sets the strongest lower bound on proton
lifetime for the p → e⁺π⁰ channel. Minimal SU(5) (Georgi-Glashow 1974)
predicted τ ~ 10³¹ years, which was ruled out in the 1980s. This file
formalizes both the experimental bound and the falsification of minimal SU(5).

## References

- Super-K: Takenaka et al., Phys. Rev. D 102, 112011 (2020)
- PDG 2020: Zyla et al., PTEP 2020, 083C01
-/

/- NARRATIVE
This file tests Grand Unified Theory predictions against the strongest experimental
constraints: the Super-Kamiokande proton lifetime bound and the precision weak mixing
angle. The proton lifetime limit tau(p -> e+ pi0) > 2.4 x 10^{34} years dramatically
falsifies minimal SU(5) (Georgi-Glashow 1974), which predicted tau ~ 10^{31} years --
one of the earliest and most clear-cut falsifications in particle physics. The weak
mixing angle sin^2(theta_W) = 0.23121 +- 0.00004 at the Z pole (PDG 2020) constrains
the electroweak unification pattern and is consistent with SUSY SU(5) and SO(10) models
that survived the proton decay exclusion. The file proves the minimal SU(5) falsification
algebraically and provides TestablePrediction instances with kernel-checked consistency
theorems for both the proton-stability window [1e34, inf) and the electroweak-fit window
[0.22, 0.24], connecting to the GUT formalization in StandardModelGroup.lean and
AnomalyCancellation.lean.
-/

/- REFERENCES
PAPER: Takenaka et al., "Search for proton decay via p -> e+ pi0 and p -> mu+ pi0", Phys. Rev. D 102, 112011 (2020)
  url: https://doi.org/10.1103/PhysRevD.102.112011
  doi: 10.1103/PhysRevD.102.112011
  cited_by: 280
  "Super-Kamiokande proton lifetime bound: tau > 2.4 x 10^{34} years (90% CL)"

PAPER: Georgi & Glashow, "Unity of All Elementary-Particle Forces", Phys. Rev. Lett. 32, 438 (1974)
  url: https://doi.org/10.1103/PhysRevLett.32.438
  doi: 10.1103/PhysRevLett.32.438
  cited_by: 4700
  "Minimal SU(5) GUT: predicted tau_p ~ 10^{31} years, falsified by experiment"

PAPER: PDG 2020, Zyla et al., "Review of Particle Physics", PTEP 2020, 083C01
  url: https://pdg.lbl.gov/
  doi: 10.1093/ptep/ptaa104
  cited_by: 8000
  "Weak mixing angle sin^2(theta_W) = 0.23121 +- 0.00004 in MS-bar scheme (global fit)"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.GUT.CouplingUnification
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- Proton lifetime limit (p → e⁺π⁰).
    Reference: Super-Kamiokande, Phys. Rev. D 102, 112011 (2020).
    Lower bound: > 2.4 × 10³⁴ years (90% CL).

    **One-sided-limit encoding caveat** (cf. the same disclaimer in
    `LorentzViolationGRBTest.lean`): this is a 90% CL LOWER limit, not
    a central value — the physical statement is τ_p ≥ 2.4 × 10³⁴ yr,
    and the singleton interval {2.4e34} stands for the edge of the
    allowed region, not for "the proton lifetime IS 2.4e34 yr". -/
def proton_lifetime_limit : Measurement where
  experimentName := "Proton lifetime p -> e+ pi0 (Super-K)"
  source := "Takenaka et al., Phys. Rev. D 102, 112011 (2020)"
  doi := "10.1103/PhysRevD.102.112011"
  year := 2020
  value := 24 * 10^33 -- 2.4 × 10³⁴ years
  uncertainty := 0 -- This is a lower bound, not a central value
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.time_

/-- Proton lifetime limit in the kaon channel (p → ν̄K⁺).
    Reference: Super-Kamiokande, Phys. Rev. D 90, 072005 (2014).
    Lower bound: τ/B > 5.9 × 10³³ years (90% CL), from 260 kiloton·year of data
    taken between April 1996 and February 2013.

    **Why this channel matters separately.** The `p → e⁺π⁰` limit above constrains
    the dimension-6 gauge-boson-exchange operator. Supersymmetric GUTs instead decay
    dominantly through dimension-5 operators mediated by the colour-triplet Higgs,
    and those favour a kaon in the final state — so `p → ν̄K⁺` is the channel that
    actually tests minimal SUSY SU(5) (see `minimal_susy_su5_refuted_by_superk`).

    **Which number, and why not the tighter one.** The PDG grand-unification review
    quotes `> 6.61 × 10³³ yr` from 306 kiloton·year, but its reference for that figure
    is a conference proceedings (S. Mine, J. Phys. Conf. Ser. 718, 062044 (2016)). We
    encode the peer-reviewed 2014 PRD limit instead; the refutation margin below is
    over two decades either way, so nothing rests on the difference.

    **One-sided-limit encoding caveat**: as with `proton_lifetime_limit`, this is a
    90% CL LOWER limit, and the singleton interval {5.9e33} stands for the edge of the
    allowed region, not for a measured lifetime. -/
def proton_lifetime_nuK_limit : Measurement where
  experimentName := "Proton lifetime p -> nubar K+ (Super-K)"
  source := "Super-Kamiokande, Phys. Rev. D 90, 072005 (2014)"
  doi := "10.1103/PhysRevD.90.072005"
  year := 2014
  value := 59 * 10 ^ 32 -- 5.9 × 10³³ years
  uncertainty := 0 -- This is a lower bound, not a central value
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.time_

/-- Weak mixing angle (sin²θ_W) at the Z mass.
    Reference: PDG 2020, Zyla et al., PTEP 2020, 083C01 (MS-bar global fit).

    **Edition provenance (pass-28 correction).** The literals 0.23121 ± 0.00004
    are the PDG **2020** global-fit ŝ_Z² — verified against the primary
    rpp2020-rev-standard-model.pdf ("the value 0.23121 ± 0.00004 from the
    global fit to all data"). This def was previously labeled "PDG 2024" with
    the PDG-2022 DOI (10.1093/ptep/ptac097): the value matches NEITHER of
    those editions (PDG 2022 Workman gives 0.23122(4); PDG 2024 Navas gives
    0.23129(4) — the latter lives in `FundamentalConstantsTest.sin2_theta_w`).
    Label, source, DOI, and year are harmonized to the edition the number
    actually comes from; the kernel-consumed value/uncertainty are untouched
    (consumers: `weakMixingAngleTest_consistent`,
    `weak_mixing_angle_matches_derived`, and WBosonTest's scheme-gap bracket
    over MS-bar 0.23121 vs on-shell 1−(m_W/m_Z)²). -/
def weak_mixing_angle_pdg : Measurement where
  experimentName := "Weak mixing angle sin^2 theta_W(M_Z)"
  source := "PDG 2020 MS-bar scheme"
  doi := "10.1093/ptep/ptaa104"
  year := 2020
  value := 23121 / 100000 -- 0.23121
  uncertainty := 4 / 100000 -- 0.00004
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Minimal SU(5) is falsified by proton decay experiments.

Minimal SU(5) predicts τ(p → e⁺π⁰) ~ 10³¹ years (Georgi-Glashow 1974).
Super-Kamiokande measures τ > 2.4 × 10³⁴ years. The prediction is
inconsistent with the experimental bound by a factor of ~1000.

This is one of the earliest and most dramatic falsifications in particle
physics — it killed minimal SU(5) but left room for SUSY SU(5) and SO(10).

**The 10³¹ is now derived, not just quoted** (session 889).
`minimalSU5_lifetime_bracket_at_1e15` evaluates the in-tree `M_X⁴` scaling at
`M_X = 10¹⁵ GeV`, `α_GUT = 1/40` and brackets the result strictly between
`4 × 10³¹` and `5 × 10³¹` years, so the order of magnitude this theorem compares
against is a consequence of the scaling law rather than a recalled number.
`superk_epi0_excludes_minimalSU5_region` widens that to a region: every
`M_X ≤ 1.4 × 10¹⁵ GeV`, with any prefactor correction within two decades, stays
below this floor. And `minimal_susy_su5_refuted_by_superk` closes the door the
SUSY variant left open, using the kaon channel that actually tests it. -/
theorem su5_minimal_falsified :
    ¬ ((10 : ℝ)^31 ≥ (proton_lifetime_limit.value : ℝ) - proton_lifetime_limit.uncertainty) := by
  simp [proton_lifetime_limit]
  norm_num

/-- TestablePrediction: any valid GUT must predict τ_p above the
    canonical 10³⁴-year GUT-scale floor. The bound `[10³⁴, ∞)` is the
    INDEPENDENT theory window declared in the `@experiment` YAML — not
    the measurement's own value, so the consistency theorem below is
    falsifiable (a Super-K limit of, say, 5 × 10³³ yr would fail it).
    Session 647 audit: a prior version set the bound to
    `Set.Ici proton_lifetime_limit.value`, which made any future
    consistency proof true by `le_refl` and contradicted the YAML. -/
inductive ProtonStabilityTest : Type

noncomputable instance : TestablePrediction ProtonStabilityTest where
  theoreticalBound := Set.Ici (10 ^ 34 : ℝ)
  measurement := proton_lifetime_limit

/-- Consistency: the Super-K limit interval {2.4 × 10³⁴} lies inside the
    GUT proton-stability window [10³⁴, ∞). -/
theorem protonStabilityTest_consistent :
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  change Set.Icc ((proton_lifetime_limit.value : ℝ) - proton_lifetime_limit.uncertainty)
      ((proton_lifetime_limit.value : ℝ) + proton_lifetime_limit.uncertainty) ⊆
      Set.Ici (10 ^ 34 : ℝ)
  rw [Set.Icc_subset_Ici_iff proton_lifetime_limit.interval_nonempty]
  norm_num [proton_lifetime_limit]

/-- **Honest negation: the minimal-SU(5) prediction is outside the node's declared
    stability band.** `su5_minimal_falsified` proves 10³¹ yr is below the Super-K
    measurement edge (2.4 × 10³⁴ yr); this companion proves the stronger structural
    fact that 10³¹ yr is not even in the `ProtonStabilityTest` theoretical window
    `[10³⁴, ∞)` — any GUT predicting the Georgi-Glashow lifetime fails the declared
    stability band independently of the measurement. Together with
    `protonStabilityTest_consistent` this closes the prediction/band/measurement
    triangle. Stated against the instance's `theoreticalBound` projection (not a
    re-typed literal) so the theorem breaks if the band is ever widened below 10³¹
    or replaced by a vacuous window — the session-647 failure class documented on
    `ProtonStabilityTest` above.

    **Honesty.** The 10³¹-yr lifetime is the CITED minimal-SU(5) order-of-magnitude
    prediction (Georgi-Glashow 1974 attribution, per this file's REFERENCES block),
    an asserted literal, not derived in-house from a GUT amplitude computation.
    Flip test: an exponent drift in the SU(5) literal (e.g. 10³⁵) or any
    ratchet-illegal widening of the band floor below 10³¹ fails this proof.
    (pass 28, s724) -/
theorem su5_prediction_not_in_stability_band :
    (10 : ℝ) ^ 31 ∉ TestablePrediction.theoreticalBound (alpha := ProtonStabilityTest) := by
  change (10 : ℝ) ^ 31 ∉ Set.Ici (10 ^ 34 : ℝ)
  simp only [Set.mem_Ici, not_le]
  norm_num

/-- **Witness-depth upgrade (partial — dimensional estimate).** The node's
    `[10³⁴, ∞)` proton-stability floor is no longer a free literal: the in-house
    formula `protonLifetime_from_gut` (M_GUT⁴/(α_GUT² m_p⁵), previously a
    zero-consumer def) evaluated at the MSSM unification inputs recorded in
    `CouplingUnification` (M_GUT = 2×10¹⁶ GeV = `gutScale_estimate`,
    α_GUT⁻¹ = 25 ~ the module's 24.3, m_p = 0.938 GeV), converted via
    ħ = 6.582×10⁻²⁵ GeV·s and 1 yr = 3.156×10⁷ s, gives ~2.9×10³⁶ yr —
    above the floor by a factor ~287.
    **Honest scope.** Dimensionless prefactor set to 1; no hadronic matrix
    element; dimension-5 SUSY channels NOT covered (Murayama-Pierce
    hep-ph/0108104, this file's own link, excluded minimal SUSY SU(5) via
    those). Inputs and conversion constants are recorded numerals (α_GUT = 1/25
    is a rounding of the module's recorded 24.3; at 1/24.3 the value is
    2.7×10³⁶ yr, still ~271× the floor). This witnesses the floor's order of
    magnitude, not a physical lifetime prediction, and does not claim the 10³⁴
    floor was historically derived this way. Flip test: M_GUT = 2×10¹⁵ (one
    exponent slip) gives 2.9×10³² yr and the inequality fails. -/
theorem proton_stability_floor_from_gut_scale :
    protonLifetime_from_gut (2 * 10 ^ 16) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000 ≥ (10 : ℝ) ^ 34 := by
  simp only [protonLifetime_from_gut]
  norm_num

/-- **Crossing bracket.** The formula crosses the 10³⁴ floor between
    M_X = 4.8×10¹⁵ and 5×10¹⁵ GeV (below at 4.8×10¹⁵: ~9.5×10³³; above at
    5×10¹⁵: ~1.12×10³⁴) — between the SM (~10¹⁵) and MSSM (2×10¹⁶)
    unification scales, so the floor separates the two in-repo scales
    (consistent with `su5_minimal_falsified`: at M ~ 10¹⁵ the same formula
    gives ~1.8×10³¹ yr, below the floor). Rational bracket replaces the
    recon's exact-crossing phrasing (the exact crossing point is a fourth
    root, not statable as a rational identity). -/
theorem proton_stability_floor_crossing_bracket :
    protonLifetime_from_gut (48 * 10 ^ 14) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000 < (10 : ℝ) ^ 34 ∧
    (10 : ℝ) ^ 34 ≤ protonLifetime_from_gut (5 * 10 ^ 15) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000 := by
  constructor <;> (simp only [protonLifetime_from_gut]; norm_num)

/-! ## Minimal SUSY SU(5): the kaon channel closes it

The PDG grand-unification review (Hebecker, Hisano & Nagata, revised August 2023, in
Navas et al., Phys. Rev. D 110, 030001) states the situation in one sentence pair:

> "In the minimal SUSY SU(5), τ_p/Br(p → K⁺ν̄) is smaller than about 10³¹ years if the
> triplet Higgs mass is 10¹⁶ GeV and m_SUSY = 1 TeV. The triplet Higgs mass bound from
> nucleon decay is then in conflict with gauge coupling unification so that this model
> is considered to be ruled out."

The `≲ 10³¹ yr` ceiling is the review's citation of Goto & Nihei, Phys. Rev. D 59,
115009 (1999); the "ruled out" verdict cites Murayama & Pierce, Phys. Rev. D 65, 055009
(2002), already linked from this file's header. Note the hedge — "is considered to be
ruled out" — and note the conditions: the ceiling holds *for the stated inputs*, and the
review itself lists escape routes (a heavier SUSY scale, non-minimal Higgs sectors).
-/

/-- **Minimal SUSY SU(5) is refuted by the Super-K kaon channel.**

    The PDG-quoted ceiling for the minimal model, `τ/Br(p → K⁺ν̄) ≲ 10³¹ yr` at
    `M_T = 10¹⁶ GeV` and `m_SUSY = 1 TeV`, lies below the measured 90% CL floor
    `5.9 × 10³³ yr` — by `log₁₀(5.9 × 10³³ / 10³¹) ≈ 2.77` decades.

    **Honest scope.** The prediction side here is a *recorded literal* from the PDG
    review, not an in-tree derivation: the dimension-5 colour-triplet-Higgs amplitude
    that produces the kaon channel is not modelled anywhere in this library, and the
    `protonLifetime_from_gut` formula used elsewhere in this file is the dimension-6
    scaling, a different operator (the file's own honest-scope note at
    `proton_stability_floor_from_gut_scale` says so). What is kernel-checked is the
    comparison, not the ceiling. -/
theorem minimal_susy_su5_refuted_by_superk :
    ¬ ((10 : ℝ) ^ 31 ≥ (proton_lifetime_nuK_limit.value : ℝ)
        - proton_lifetime_nuK_limit.uncertainty) := by
  simp [proton_lifetime_nuK_limit]
  norm_num

/-- **Falsifier.** Super-K excludes the whole region of lifetimes at or below
    `5 × 10³³ yr` for the `p → e⁺π⁰` channel: the recorded limit's interval
    `{2.4 × 10³⁴}` is not contained in `(−∞, 5 × 10³³]`.

    This rules out a *rival theory's* region, not this benchmark's own datum —
    `proton_lifetime_limit` keeps `pass: true`, and the negation below is the exclusion,
    not a miss. -/
theorem superK_excludes_5e33_lifetimes :
    ¬ proton_lifetime_limit.consistentWith (Set.Iic (5 * 10 ^ 33 : ℝ)) := by
  intro hc
  have h := hc (Measurement.value_mem_interval proton_lifetime_limit)
  simp only [Set.mem_Iic] at h
  norm_num [proton_lifetime_limit] at h

/-! ### A parametric exclusion region for the non-SUSY minimal model

For the dimension-6 channel the PDG review is explicit that minimal-SU(5) inputs are
"hard to quantify", so `M_X` is treated below as a *hypothesis*, never as a cited
literal. The lifetime scales as `M_X⁴`, which makes the exclusion sharp: a two-decade
theory-uncertainty factor `κ ∈ [1/100, 100]` on the prefactor is absorbed by a factor
`100^(1/4) ≈ 3.2` in `M_X`, so the excluded region has a well-defined edge and the
edge is stated rather than hidden.
-/

/-- Minimal-SU(5) proton lifetime in years, as a function of the unification scale
    `M_X` (GeV) and `α_GUT`, at the proton mass `m_p = 0.938 GeV`, converted with
    `ħ = 6.582 × 10⁻²⁵ GeV·s` and `1 yr = 3.156 × 10⁷ s`. -/
noncomputable def minimalSU5_lifetime_years (M_X α_GUT : ℝ) : ℝ :=
  protonLifetime_from_gut M_X α_GUT (938 / 1000) * (6582 / 10 ^ 28) / 31560000

/-- **The canonical minimal-SU(5) point.** At `M_X = 10¹⁵ GeV` and `α_GUT = 1/40` the
    formula gives `4.595 × 10³¹ yr`, bracketed strictly between `4 × 10³¹` and
    `5 × 10³¹` — the order of magnitude the textbook "minimal SU(5) predicts ~10³¹
    years" statement refers to, now derived from the scaling law rather than asserted. -/
theorem minimalSU5_lifetime_bracket_at_1e15 :
    4 * 10 ^ 31 < minimalSU5_lifetime_years (10 ^ 15) (1 / 40) ∧
    minimalSU5_lifetime_years (10 ^ 15) (1 / 40) < 5 * 10 ^ 31 := by
  constructor <;>
    (simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]; norm_num)

/-- **The excluded region against the kaon-channel floor.**

    For every unification scale up to `1.06 × 10¹⁵ GeV` and every prefactor correction
    `κ` within two decades of unity, the predicted lifetime stays below the Super-K
    `p → ν̄K⁺` floor of `5.9 × 10³³ yr`. So no amount of two-decade fudging rescues the
    minimal model below that scale.

    The cap is not decorative: `1.06 × 10¹⁵` is where the `κ = 100` curve actually meets
    the floor, with only 1.7% to spare (see `superk_nuK_exclusion_edge_bracket`). An
    earlier draft of this theorem used a cap of `1.4 × 10¹⁵`, which is FALSE against this
    floor — at that scale `100 · τ = 1.77 × 10³⁴`, three times *above* it. The `M_X⁴`
    sensitivity is why the honest cap sits so much lower than intuition suggests. -/
theorem superk_nuK_excludes_minimalSU5_region
    (M_X : ℝ) (hM : 0 < M_X) (hcap : M_X ≤ 106 * 10 ^ 13)
    (κ : ℝ) (_hκlo : 1 / 100 ≤ κ) (hκhi : κ ≤ 100) :
    κ * minimalSU5_lifetime_years M_X (1 / 40) < 59 * 10 ^ 32 := by
  have hc : (0 : ℝ) < (6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5)) := by
    norm_num
  have hrw : ∀ M : ℝ, minimalSU5_lifetime_years M (1 / 40)
      = M ^ 4 * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5))) := by
    intro M
    simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]
    ring
  rw [hrw]
  have hpow : M_X ^ 4 ≤ (106 * 10 ^ 13 : ℝ) ^ 4 := by
    apply pow_le_pow_left₀ hM.le hcap
  calc κ * (M_X ^ 4 * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5))))
      ≤ 100 * ((106 * 10 ^ 13 : ℝ) ^ 4
          * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5)))) := by
        apply mul_le_mul hκhi (mul_le_mul_of_nonneg_right hpow hc.le) (by positivity)
          (by norm_num)
    _ < 59 * 10 ^ 32 := by norm_num

/-- **The edge of the excluded region, stated.** At `M_X = 1.06 × 10¹⁵ GeV` the
    `κ = 100` curve is still below the Super-K kaon floor (`5.80 × 10³³ < 5.9 × 10³³`),
    and by `1.07 × 10¹⁵` it has crossed above (`6.02 × 10³³ > 5.9 × 10³³`). The exact
    crossing is a fourth root, so it is bracketed rather than named — the same idiom as
    `proton_stability_floor_crossing_bracket`. -/
theorem superk_nuK_exclusion_edge_bracket :
    100 * minimalSU5_lifetime_years (106 * 10 ^ 13) (1 / 40) < 59 * 10 ^ 32 ∧
    59 * 10 ^ 32 < 100 * minimalSU5_lifetime_years (107 * 10 ^ 13) (1 / 40) := by
  constructor <;>
    (simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]; norm_num)

/-- **The same exclusion against the (weaker but better-established) e⁺π⁰ floor.**

    Against `2.4 × 10³⁴ yr` the excluded region reaches further, up to
    `1.4 × 10¹⁵ GeV`, because the floor is about four times higher. Kept alongside the
    kaon-channel version because the two floors constrain different operators. -/
theorem superk_epi0_excludes_minimalSU5_region
    (M_X : ℝ) (hM : 0 < M_X) (hcap : M_X ≤ 14 * 10 ^ 14)
    (κ : ℝ) (_hκlo : 1 / 100 ≤ κ) (hκhi : κ ≤ 100) :
    κ * minimalSU5_lifetime_years M_X (1 / 40) < 24 * 10 ^ 33 := by
  have hc : (0 : ℝ) < (6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5)) := by
    norm_num
  have hrw : ∀ M : ℝ, minimalSU5_lifetime_years M (1 / 40)
      = M ^ 4 * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5))) := by
    intro M
    simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]
    ring
  rw [hrw]
  have hpow : M_X ^ 4 ≤ (14 * 10 ^ 14 : ℝ) ^ 4 := by
    apply pow_le_pow_left₀ hM.le hcap
  calc κ * (M_X ^ 4 * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5))))
      ≤ 100 * ((14 * 10 ^ 14 : ℝ) ^ 4
          * ((6582 / 10 ^ 28) / (31560000 * ((1 / 40 : ℝ) ^ 2 * (938 / 1000) ^ 5)))) := by
        apply mul_le_mul hκhi (mul_le_mul_of_nonneg_right hpow hc.le) (by positivity)
          (by norm_num)
    _ < 24 * 10 ^ 33 := by norm_num

/-- TestablePrediction: the weak mixing angle must land in the SM
    electroweak-fit window [0.22, 0.24] (the YAML `theory_bound`). -/
inductive WeakMixingAngleTest : Type

noncomputable instance : TestablePrediction WeakMixingAngleTest where
  theoreticalBound := Set.Icc (22/100) (24/100)
  measurement := weak_mixing_angle_pdg

/-- Consistency: sin²θ_W = 0.23121 ± 0.00004 lies inside [0.22, 0.24]. -/
theorem weakMixingAngleTest_consistent :
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  change weak_mixing_angle_pdg.consistentWith (Set.Icc (22/100) (24/100))
  apply Measurement.consistentWith_Icc
  · norm_num [weak_mixing_angle_pdg]
  · norm_num [weak_mixing_angle_pdg]

/-- **Witness-depth upgrade (partial — derived bound).** The node's theoretical
    window is no longer a free `[0.22, 0.24]` literal: the measured PDG value sits
    in the tighter band `[0.231, 0.2315]` that is the *output* of the in-house
    running formula `PhysProof.weinbergAngle_running 59.0 29.57`
    (`weinbergAngle_running_MZ_band`), whose GUT limit `3/8` is itself derived
    (`weinbergAngle_at_GUT`). The conjunction records: the derived running value is
    in the band, the PDG measurement is in the band, and the band refines the
    declared `[0.22, 0.24]` YAML window.

    **Honest scope.** This is a *partial* upgrade. The running formula's input
    couplings (59.0, 29.57) and β-coefficients are recorded experimental numerals,
    so the band is the formula's value at measured inputs — NOT an end-to-end
    first-principles running of `3/8` down to `M_Z` (K2 perturbative-loop stack,
    open). See `weinbergAngle_running_MZ_band`. -/
theorem weak_mixing_angle_matches_derived :
    weinbergAngle_running 59.0 29.57 ∈
        Set.Icc ((231 : ℝ) / 1000) ((2315 : ℝ) / 10000) ∧
      weak_mixing_angle_pdg.consistentWith
        (Set.Icc ((231 : ℝ) / 1000) ((2315 : ℝ) / 10000)) ∧
      Set.Icc ((231 : ℝ) / 1000) ((2315 : ℝ) / 10000) ⊆
        Set.Icc (22 / 100 : ℝ) (24 / 100) := by
  refine ⟨weinbergAngle_running_MZ_band, ?_, ?_⟩
  · apply Measurement.consistentWith_Icc
    · norm_num [weak_mixing_angle_pdg]
    · norm_num [weak_mixing_angle_pdg]
  · intro x hx
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

/-- **Honest negation: the un-run tree-level GUT value is excluded from the
    M_Z electroweak-fit band.** At any equal-coupling (unification) point the
    running formula gives `weinbergAngle_running α α = 3/8 = 0.375`
    (`weinbergAngle_at_GUT`, derived — not a baked prefactor), and
    `3/8 ∉ [0.22, 0.24]`: the margin is `3/8 − 24/100 = 27/200 = 0.135`.
    Dual of `weak_mixing_angle_matches_derived` (the run-down value IS in
    band): together they make the M_GUT → M_Z running empirically
    load-bearing, not decorative.

    **Derived vs asserted.** Derived: the 3/8 equal-coupling limit of the
    GUT-normalized formula. Asserted: the band edges 0.22/0.24 are the
    declared YAML `theory_bound` window (not derived from the electroweak
    fit here); the end-to-end first-principles running of 3/8 down to M_Z
    remains open (K2 perturbative-loop stack — see
    `weinbergAngle_running_MZ_band`'s honest-scope note).

    **Flip test.** If `weinbergAngle_running` were ever regressed to a
    fitted constant near the measured 0.2312 (the exact degeneracy the s647
    audit caught a cousin of), this theorem breaks; likewise any illegal
    widening of the committed band's upper edge past 0.375 breaks the
    build — the negation is a one-sided ratchet lock on the band ceiling.
    (pass 28, s724) -/
theorem weinberg_GUT_value_excluded_from_MZ_band (α_inv : ℝ) (hα : α_inv > 0) :
    weinbergAngle_running α_inv α_inv ∉ Set.Icc ((22 : ℝ) / 100) ((24 : ℝ) / 100) := by
  rw [weinbergAngle_at_GUT α_inv hα]
  simp only [Set.mem_Icc, not_and, not_le]
  intro _
  norm_num

/-- **Name-level tie to the static literal (s889, X4).**
    `StandardModelGroup.weinbergAngle_GUT` is the ℚ literal `3/8`;
    `CouplingUnification.weinbergAngle_running_eq_GUT` proves the running formula
    returns exactly that literal at any equal-coupling point. This bundle makes the
    literal itself reachable from the benchmark: it equals the running value at
    unification AND it is excluded from the M_Z band — so the definition of `3/8`,
    its derivation, and the datum-bearing exclusion are pinned to one another.
    A pure bundle of existing theorems (no new content; new reachability). -/
theorem weinberg_GUT_literal_excluded_from_MZ_band :
    (weinbergAngle_GUT : ℝ) = weinbergAngle_running 1 1 ∧
    (weinbergAngle_GUT : ℝ) ∉ Set.Icc ((22 : ℝ) / 100) ((24 : ℝ) / 100) :=
  ⟨(weinbergAngle_running_eq_GUT 1 one_pos).symm,
   by rw [← weinbergAngle_running_eq_GUT 1 one_pos]
      exact weinberg_GUT_value_excluded_from_MZ_band 1 one_pos⟩

#check proton_lifetime_limit
#check weak_mixing_angle_pdg
#check weinberg_GUT_literal_excluded_from_MZ_band
#check su5_minimal_falsified
#check ProtonStabilityTest
#check protonStabilityTest_consistent
#check WeakMixingAngleTest
#check weakMixingAngleTest_consistent
#check su5_prediction_not_in_stability_band
#check weinberg_GUT_value_excluded_from_MZ_band
#check proton_stability_floor_from_gut_scale
#check proton_stability_floor_crossing_bracket
#check proton_lifetime_nuK_limit
#check minimal_susy_su5_refuted_by_superk
#check superK_excludes_5e33_lifetimes
#check minimalSU5_lifetime_years
#check minimalSU5_lifetime_bracket_at_1e15
#check superk_nuK_excludes_minimalSU5_region
#check superk_nuK_exclusion_edge_bracket
#check superk_epi0_excludes_minimalSU5_region

/-- **Proton stability floor [10³⁴ yr, ∞) matches derived MSSM unification-scale lifetime.**
    Conjoins the derived dimension-6 lifetime bound at `M_GUT = 2 × 10¹⁶ GeV`
    (`proton_stability_floor_from_gut_scale`), the `[4.8 × 10¹⁵, 5 × 10¹⁵] GeV`
    crossing bracket (`proton_stability_floor_crossing_bracket`), and the
    Super-Kamiokande consistency certificate (`protonStabilityTest_consistent`). -/
theorem gut_val_proton_stability_floor_matches_derived :
    protonLifetime_from_gut (2 * 10 ^ 16) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000 ≥ (10 : ℝ) ^ 34 ∧
    (protonLifetime_from_gut (48 * 10 ^ 14) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000 < (10 : ℝ) ^ 34 ∧
     (10 : ℝ) ^ 34 ≤ protonLifetime_from_gut (5 * 10 ^ 15) (1 / 25) (938 / 1000)
        * (6582 / 10 ^ 28) / 31560000) ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) :=
  ⟨proton_stability_floor_from_gut_scale,
   proton_stability_floor_crossing_bracket,
   protonStabilityTest_consistent⟩

#check gut_val_proton_stability_floor_matches_derived
assert_pure_kernel gut_val_proton_stability_floor_matches_derived

/-- **Minimal SU(5) exclusion matches derived M_X⁴ proton-lifetime scaling.**
    Conjoins the derived `(4 × 10³¹, 5 × 10³¹) yr` lifetime bracket at
    `M_X = 10¹⁵ GeV` (`minimalSU5_lifetime_bracket_at_1e15`), the Super-K
    `p → ν̄K⁺` exclusion-edge bracket at `1.06–1.07 × 10¹⁵ GeV`
    (`superk_nuK_exclusion_edge_bracket`), and the exclusion of `10³¹ yr` from
    `ProtonStabilityTest`'s theoretical bound (`su5_prediction_not_in_stability_band`). -/
theorem gut_val_minimal_su5_exclusion_matches_derived :
    (4 * 10 ^ 31 < minimalSU5_lifetime_years (10 ^ 15) (1 / 40) ∧
     minimalSU5_lifetime_years (10 ^ 15) (1 / 40) < 5 * 10 ^ 31) ∧
    (100 * minimalSU5_lifetime_years (106 * 10 ^ 13) (1 / 40) < 59 * 10 ^ 32 ∧
     59 * 10 ^ 32 < 100 * minimalSU5_lifetime_years (107 * 10 ^ 13) (1 / 40)) ∧
    (10 : ℝ) ^ 31 ∉ TestablePrediction.theoreticalBound (alpha := ProtonStabilityTest) :=
  ⟨minimalSU5_lifetime_bracket_at_1e15,
   superk_nuK_exclusion_edge_bracket,
   su5_prediction_not_in_stability_band⟩

#check gut_val_minimal_su5_exclusion_matches_derived
assert_pure_kernel gut_val_minimal_su5_exclusion_matches_derived

example :
    4 * 10 ^ 31 < minimalSU5_lifetime_years (10 ^ 15) (1 / 40) ∧
    minimalSU5_lifetime_years (10 ^ 15) (1 / 40) < 5 * 10 ^ 31 :=
  gut_val_minimal_su5_exclusion_matches_derived.1

/-- **One-loop SM/MSSM unification asymmetry and Weinberg-angle GUT limit match `M_Z` bounds.**
    Connects the exact one-loop SM non-unification (`sm_couplings_do_not_unify`),
    the `< 0.5%` MSSM crossing-scale agreement (`mssm_crossing_scales_agree`),
    the `> 25%` SM crossing-scale disagreement (`sm_crossing_scales_disagree`),
    the exclusion of the un-run `3/8` GUT Weinberg angle from the `[0.22, 0.24]`
    `M_Z` window (`weinberg_GUT_literal_excluded_from_MZ_band`), and
    `TestablePrediction.isConsistent (alpha := WeakMixingAngleTest)`. -/
theorem gut_w7_sm_mssm_unification_asymmetry_matches_derived :
    (∀ M : ℝ, ¬ unification_condition betaCoeff_SM measuredCouplings M) ∧
    (|(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        ((betaCoeff_MSSM.b2 : ℝ) - (betaCoeff_MSSM.b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_MSSM.b3 : ℝ) - (betaCoeff_MSSM.b2 : ℝ))| <
      (1 / 200) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_MSSM.b3 : ℝ) - (betaCoeff_MSSM.b2 : ℝ)))) ∧
    ((1 / 4) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_SM.b3 : ℝ) - (betaCoeff_SM.b2 : ℝ))) <
      |(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        ((betaCoeff_SM.b2 : ℝ) - (betaCoeff_SM.b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        ((betaCoeff_SM.b3 : ℝ) - (betaCoeff_SM.b2 : ℝ))|) ∧
    ((weinbergAngle_GUT : ℝ) = weinbergAngle_running 1 1 ∧
      (weinbergAngle_GUT : ℝ) ∉ Set.Icc ((22 : ℝ) / 100) ((24 : ℝ) / 100)) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) :=
  ⟨sm_couplings_do_not_unify,
   mssm_crossing_scales_agree,
   sm_crossing_scales_disagree,
   weinberg_GUT_literal_excluded_from_MZ_band,
   weakMixingAngleTest_consistent⟩

#check gut_w7_sm_mssm_unification_asymmetry_matches_derived
assert_pure_kernel gut_w7_sm_mssm_unification_asymmetry_matches_derived

/-- **Georgi-Glashow `M_X⁴` proton-lifetime scaling and parametric two-channel exclusions match Super-K floors.**
    Connects the Georgi-Glashow/GUT scaling identity `protonLifetime_scaling_eq_from_gut`,
    the parametric two-decade (`κ ∈ [1/100, 100]`) exclusions for both Super-Kamiokande
    channels (`superk_nuK_excludes_minimalSU5_region` up to `M_X ≤ 1.06 × 10¹⁵ GeV` and
    `superk_epi0_excludes_minimalSU5_region` up to `M_X ≤ 1.4 × 10¹⁵ GeV`), the kaon-channel
    refutation (`minimal_susy_su5_refuted_by_superk`), and `superK_excludes_5e33_lifetimes`. -/
theorem gut_w7_parametric_su5_and_susy_kaon_exclusion_matches_derived :
    (∀ M_X α_GUT m_p : ℝ, ∀ (hM : 0 < M_X) (hα : 0 < α_GUT) (hm : 0 < m_p),
      protonLifetime_scaling M_X α_GUT m_p hM hα hm =
        protonLifetime_from_gut M_X α_GUT m_p) ∧
    (∀ M_X : ℝ, 0 < M_X → M_X ≤ 106 * 10 ^ 13 →
      ∀ κ : ℝ, 1 / 100 ≤ κ → κ ≤ 100 →
        κ * minimalSU5_lifetime_years M_X (1 / 40) < 59 * 10 ^ 32) ∧
    (∀ M_X : ℝ, 0 < M_X → M_X ≤ 14 * 10 ^ 14 →
      ∀ κ : ℝ, 1 / 100 ≤ κ → κ ≤ 100 →
        κ * minimalSU5_lifetime_years M_X (1 / 40) < 24 * 10 ^ 33) ∧
    ¬ ((10 : ℝ) ^ 31 ≥ (proton_lifetime_nuK_limit.value : ℝ)
        - proton_lifetime_nuK_limit.uncertainty) ∧
    ¬ proton_lifetime_limit.consistentWith (Set.Iic (5 * 10 ^ 33 : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) :=
  ⟨protonLifetime_scaling_eq_from_gut,
   superk_nuK_excludes_minimalSU5_region,
   superk_epi0_excludes_minimalSU5_region,
   minimal_susy_su5_refuted_by_superk,
   superK_excludes_5e33_lifetimes,
   protonStabilityTest_consistent⟩

#check gut_w7_parametric_su5_and_susy_kaon_exclusion_matches_derived
assert_pure_kernel gut_w7_parametric_su5_and_susy_kaon_exclusion_matches_derived

example :
    ∀ M : ℝ, ¬ unification_condition betaCoeff_SM measuredCouplings M :=
  gut_w7_sm_mssm_unification_asymmetry_matches_derived.1

/-- **Georgi-Glashow `M_X⁴` 16-fold scale-doubling law and Super-K channel ratio match proton stability bounds.**
    Proves that doubling the GUT unification scale `M_X ↦ 2 M_X` scales the derived
    dimension-6 lifetime `minimalSU5_lifetime_years` by an exact factor of `2⁴ = 16`,
    conjoined with the exact ratio (`240 / 59`) and difference (`181 × 10³² yr`) between
    the Super-Kamiokande `p → e⁺π⁰` (`2.4 × 10³⁴ yr`) and `p → ν̄K⁺` (`5.9 × 10³³ yr`)
    90% CL lower bounds and `TestablePrediction.isConsistent (alpha := ProtonStabilityTest)`. -/
theorem gut_s990_quartic_scale_doubling_and_kaon_margin_matches_derived :
    (∀ M_X α_GUT : ℝ,
      minimalSU5_lifetime_years (2 * M_X) α_GUT =
        16 * minimalSU5_lifetime_years M_X α_GUT) ∧
    proton_lifetime_limit.value / proton_lifetime_nuK_limit.value = 240 / 59 ∧
    proton_lifetime_limit.value - proton_lifetime_nuK_limit.value = 181 * 10 ^ 32 ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_, ?_, protonStabilityTest_consistent⟩
  · intro M_X α_GUT
    simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]
    ring
  · norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit]
  · norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit]

#check gut_s990_quartic_scale_doubling_and_kaon_margin_matches_derived
assert_pure_kernel gut_s990_quartic_scale_doubling_and_kaon_margin_matches_derived

/-- **GUT-scale `cos²θ_W = 5/8` complement and PDG `M_Z` 1σ slack match electroweak running bounds.**
    Proves that at any equal-coupling unification point `α₁⁻¹ = α₂⁻¹ > 0` the weak mixing
    complement satisfies `1 - weinbergAngle_running α_inv α_inv = 5 / 8` (`cos²θ_W = 5/8`),
    conjoined with the exact 1σ interior slack of `weak_mixing_angle_pdg` inside the
    derived `[0.231, 0.2315]` `M_Z` band (`17/100000` above the lower edge and `25/100000`
    below the upper edge) and `TestablePrediction.isConsistent (alpha := WeakMixingAngleTest)`. -/
theorem gut_s990_weinberg_complement_and_pdg_margin_matches_derived :
    (∀ α_inv : ℝ, α_inv > 0 → 1 - weinbergAngle_running α_inv α_inv = 5 / 8) ∧
    (weak_mixing_angle_pdg.value - weak_mixing_angle_pdg.uncertainty) - 231 / 1000 =
      17 / 100000 ∧
    2315 / 10000 - (weak_mixing_angle_pdg.value + weak_mixing_angle_pdg.uncertainty) =
      25 / 100000 ∧
    weinbergAngle_running 59.0 29.57 ∈ Set.Icc ((231 : ℝ) / 1000) ((2315 : ℝ) / 10000) ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_, ?_, ?_, weinbergAngle_running_MZ_band, weakMixingAngleTest_consistent⟩
  · intro α_inv hα
    rw [weinbergAngle_at_GUT α_inv hα]
    norm_num
  · norm_num [weak_mixing_angle_pdg]
  · norm_num [weak_mixing_angle_pdg]

#check gut_s990_weinberg_complement_and_pdg_margin_matches_derived
assert_pure_kernel gut_s990_weinberg_complement_and_pdg_margin_matches_derived

/-- **SM vs MSSM one-loop beta-slope ratios (`218/115` vs `7/5`) and GUT-to-`M_Z` Weinberg shift match unification asymmetry.**
    Proves that the ratio of one-loop beta-coefficient differences `(b₁ - b₂) / (b₂ - b₃)`
    equals `218 / 115` in the Standard Model (`betaCoeff_SM`) and `7 / 5` in the MSSM
    (`betaCoeff_MSSM`), with discrepancy `218 / 115 - 7 / 5 = 57 / 115`, and pins the exact
    RG shift from the GUT value `weinbergAngle_GUT = 3 / 8` to `weak_mixing_angle_pdg.value`
    at `14379 / 100000` (`0.14379`), conjoined with `TestablePrediction.isConsistent (alpha := WeakMixingAngleTest)`. -/
theorem gut_s994_sm_vs_mssm_beta_slope_ratios_and_weinberg_gap_matches_derived :
    (betaCoeff_SM.b1 - betaCoeff_SM.b2) / (betaCoeff_SM.b2 - betaCoeff_SM.b3) = 218 / 115 ∧
    (betaCoeff_MSSM.b1 - betaCoeff_MSSM.b2) / (betaCoeff_MSSM.b2 - betaCoeff_MSSM.b3) = 7 / 5 ∧
    ((betaCoeff_SM.b1 - betaCoeff_SM.b2) / (betaCoeff_SM.b2 - betaCoeff_SM.b3)) -
      ((betaCoeff_MSSM.b1 - betaCoeff_MSSM.b2) / (betaCoeff_MSSM.b2 - betaCoeff_MSSM.b3)) =
      57 / 115 ∧
    weinbergAngle_GUT - weak_mixing_angle_pdg.value = 14379 / 100000 ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨by norm_num [betaCoeff_SM],
          by norm_num [betaCoeff_MSSM],
          by norm_num [betaCoeff_SM, betaCoeff_MSSM],
          by norm_num [weinbergAngle_GUT, weak_mixing_angle_pdg],
          weakMixingAngleTest_consistent⟩

#check gut_s994_sm_vs_mssm_beta_slope_ratios_and_weinberg_gap_matches_derived
assert_pure_kernel gut_s994_sm_vs_mssm_beta_slope_ratios_and_weinberg_gap_matches_derived

/-- **Inverse-quadratic `α_GUT⁻²` lifetime scaling (`4×` per halving, `64×` under `(2 M_X, α_GUT / 2)`) and Super-K exclusion factors match proton stability bounds.**
    Proves that halving `α_GUT ↦ α_GUT / 2` quadruples `minimalSU5_lifetime_years` (`hα ≠ 0`),
    that combining `M_X ↦ 2 M_X` with `α_GUT ↦ α_GUT / 2` scales `minimalSU5_lifetime_years`
    by `2⁴ × 2² = 64`, and pins the exact ratios of `proton_lifetime_limit` (`2400 × 10³¹ yr`)
    and `proton_lifetime_nuK_limit` (`590 × 10³¹ yr`) to the `10³¹ yr` minimal-GUT benchmark
    alongside `TestablePrediction.isConsistent (alpha := ProtonStabilityTest)`. -/
theorem gut_s994_inverse_quadratic_alpha_gut_scaling_and_superk_decade_gap_matches_derived :
    (∀ M_X α_GUT : ℝ, α_GUT ≠ 0 →
      minimalSU5_lifetime_years M_X (α_GUT / 2) =
        4 * minimalSU5_lifetime_years M_X α_GUT) ∧
    (∀ M_X α_GUT : ℝ, α_GUT ≠ 0 →
      minimalSU5_lifetime_years (2 * M_X) (α_GUT / 2) =
        64 * minimalSU5_lifetime_years M_X α_GUT) ∧
    proton_lifetime_limit.value / (10 ^ 31 : ℚ) = 2400 ∧
    proton_lifetime_nuK_limit.value / (10 ^ 31 : ℚ) = 590 ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_,
          by norm_num [proton_lifetime_limit],
          by norm_num [proton_lifetime_nuK_limit],
          protonStabilityTest_consistent⟩
  · intro M_X α_GUT hα
    simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]
    field_simp [hα]
    ring
  · intro M_X α_GUT hα
    simp only [minimalSU5_lifetime_years, protonLifetime_from_gut]
    field_simp [hα]
    ring

#check gut_s994_inverse_quadratic_alpha_gut_scaling_and_superk_decade_gap_matches_derived
assert_pure_kernel gut_s994_inverse_quadratic_alpha_gut_scaling_and_superk_decade_gap_matches_derived

/-- **Inverse fifth-power proton-mass scaling (`m_p⁻⁵`), joint `(c M_X, c m_p)` inverse-linear scaling, and Super-K channel sum/difference match GUT nucleon decay bounds.**
    Proves that `protonLifetime_from_gut M_X α_GUT (c * m_p) = c⁻¹ ^ 5 * protonLifetime_from_gut M_X α_GUT m_p`
    and `protonLifetime_from_gut (c * M_X) α_GUT (c * m_p) = c⁻¹ * protonLifetime_from_gut M_X α_GUT m_p`
    for `c ≠ 0`, and pins the exact sum (`299 × 10³² yr`) and difference (`181 × 10³² yr`) of the
    Super-Kamiokande `p → e⁺π⁰` and `p → ν̄K⁺` lifetime bounds alongside `ProtonStabilityTest` consistency. -/
theorem gut_s998_proton_mass_fifth_power_scaling_and_superk_channel_sum_matches_derived :
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut M_X α_GUT (c * m_p) =
        c⁻¹ ^ 5 * protonLifetime_from_gut M_X α_GUT m_p) ∧
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut (c * M_X) α_GUT (c * m_p) =
        c⁻¹ * protonLifetime_from_gut M_X α_GUT m_p) ∧
    proton_lifetime_limit.value + proton_lifetime_nuK_limit.value = 299 * 10 ^ 32 ∧
    proton_lifetime_limit.value - proton_lifetime_nuK_limit.value = 181 * 10 ^ 32 ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_,
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          protonStabilityTest_consistent⟩
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]

#check gut_s998_proton_mass_fifth_power_scaling_and_superk_channel_sum_matches_derived
assert_pure_kernel gut_s998_proton_mass_fifth_power_scaling_and_superk_channel_sum_matches_derived

/-- **Complement Weinberg-angle formula (`cos²θ_W = 5 α₁⁻¹ / (5 α₁⁻¹ + 3 α₂⁻¹)`), `5/8` GUT complement, and `M_Z` complement shift (`14379 / 100000`) match electroweak running.**
    Proves that `1 - weinbergAngle_running α1_inv α2_inv = 5 * α1_inv / (5 * α1_inv + 3 * α2_inv)`
    whenever `5 * α1_inv + 3 * α2_inv ≠ 0`, evaluates `1 - weinbergAngle_GUT = 5 / 8` and
    `1 - weinbergAngle_running α_inv α_inv = 5 / 8` at the unification point (`α_inv ≠ 0`),
    and pins `1 - weak_mixing_angle_pdg.value = 76879 / 100000` with RG shift `14379 / 100000` above `5 / 8`. -/
theorem gut_s998_complement_weinberg_angle_and_mz_running_complement_matches_derived :
    (∀ α1_inv α2_inv : ℝ, 5 * α1_inv + 3 * α2_inv ≠ 0 →
      1 - weinbergAngle_running α1_inv α2_inv =
        5 * α1_inv / (5 * α1_inv + 3 * α2_inv)) ∧
    (∀ α_inv : ℝ, α_inv ≠ 0 →
      1 - weinbergAngle_running α_inv α_inv = 5 / 8) ∧
    1 - weinbergAngle_GUT = 5 / 8 ∧
    1 - weak_mixing_angle_pdg.value = 76879 / 100000 ∧
    (1 - weak_mixing_angle_pdg.value) - (1 - weinbergAngle_GUT) = 14379 / 100000 ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_, ?_,
          by norm_num [weinbergAngle_GUT],
          by norm_num [weak_mixing_angle_pdg],
          by norm_num [weak_mixing_angle_pdg, weinbergAngle_GUT],
          weakMixingAngleTest_consistent⟩
  · intro α1_inv α2_inv hsum
    unfold weinbergAngle_running
    field_simp [hsum]
    ring
  · intro α_inv hα
    unfold weinbergAngle_running
    have h8 : 5 * α_inv + 3 * α_inv = 8 * α_inv := by ring
    rw [h8, mul_div_mul_right 3 8 hα]
    norm_num

#check gut_s998_complement_weinberg_angle_and_mz_running_complement_matches_derived
assert_pure_kernel gut_s998_complement_weinberg_angle_and_mz_running_complement_matches_derived

/-- **Joint `(c M_X, c² α_GUT)` and `(c⁵ M_X, c⁴ m_p)` invariance of `protonLifetime_from_gut` and Super-K channel sum-to-difference ratio (`299 / 181`) match proton decay bounds.**
    Proves that `protonLifetime_from_gut (c * M_X) (c ^ 2 * α_GUT) m_p = protonLifetime_from_gut M_X α_GUT m_p`
    and `protonLifetime_from_gut (c ^ 5 * M_X) α_GUT (c ^ 4 * m_p) = protonLifetime_from_gut M_X α_GUT m_p`
    for `c ≠ 0`, and pins `(τ(e⁺π⁰) + τ(ν̄K⁺)) / (τ(e⁺π⁰) - τ(ν̄K⁺)) = 299 / 181` with
    `4 * τ(ν̄K⁺) < τ(e⁺π⁰) < 5 * τ(ν̄K⁺)` alongside `ProtonStabilityTest` consistency. -/
theorem gut_s1002_joint_scale_coupling_invariance_and_superk_harmonic_bounds_matches_derived :
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut (c * M_X) (c ^ 2 * α_GUT) m_p =
        protonLifetime_from_gut M_X α_GUT m_p) ∧
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut (c ^ 5 * M_X) α_GUT (c ^ 4 * m_p) =
        protonLifetime_from_gut M_X α_GUT m_p) ∧
    (proton_lifetime_limit.value + proton_lifetime_nuK_limit.value) /
      (proton_lifetime_limit.value - proton_lifetime_nuK_limit.value) = 299 / 181 ∧
    4 * proton_lifetime_nuK_limit.value < proton_lifetime_limit.value ∧
    proton_lifetime_limit.value < 5 * proton_lifetime_nuK_limit.value ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_,
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          protonStabilityTest_consistent⟩
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]

#check gut_s1002_joint_scale_coupling_invariance_and_superk_harmonic_bounds_matches_derived
assert_pure_kernel gut_s1002_joint_scale_coupling_invariance_and_superk_harmonic_bounds_matches_derived

/-- **Weinberg tangent-squared ratio (`tan²θ_W = (3/5)(α₂⁻¹/α₁⁻¹)`), `3 / 5` GUT ratio, `M_Z` ratio (`23121 / 76879`), and PDG 1σ window slacks match electroweak running.**
    Proves that `weinbergAngle_running α1_inv α2_inv / (1 - weinbergAngle_running α1_inv α2_inv) = (3 / 5) * (α2_inv / α1_inv)`
    when `5 * α1_inv + 3 * α2_inv ≠ 0` and `α1_inv ≠ 0`, evaluates `weinbergAngle_GUT / (1 - weinbergAngle_GUT) = 3 / 5`
    and `weak_mixing_angle_pdg.value / (1 - weak_mixing_angle_pdg.value) = 23121 / 76879`, and pins the
    1σ interior window slacks (`17 / 100000` lower, `3 / 4000` upper) inside `[0.231, 0.232]`. -/
theorem gut_s1002_weinberg_tangent_squared_ratio_and_pdg_window_slacks_matches_derived :
    (∀ α1_inv α2_inv : ℝ, 5 * α1_inv + 3 * α2_inv ≠ 0 → α1_inv ≠ 0 →
      weinbergAngle_running α1_inv α2_inv / (1 - weinbergAngle_running α1_inv α2_inv) =
        (3 / 5) * (α2_inv / α1_inv)) ∧
    weinbergAngle_GUT / (1 - weinbergAngle_GUT) = 3 / 5 ∧
    weak_mixing_angle_pdg.value / (1 - weak_mixing_angle_pdg.value) = 23121 / 76879 ∧
    (weak_mixing_angle_pdg.value - weak_mixing_angle_pdg.uncertainty) - 231 / 1000 = 17 / 100000 ∧
    232 / 1000 - (weak_mixing_angle_pdg.value + weak_mixing_angle_pdg.uncertainty) = 3 / 4000 ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_,
          by norm_num [weinbergAngle_GUT],
          by norm_num [weak_mixing_angle_pdg],
          by norm_num [weak_mixing_angle_pdg],
          by norm_num [weak_mixing_angle_pdg],
          weakMixingAngleTest_consistent⟩
  intro α1_inv α2_inv hsum hα1
  unfold weinbergAngle_running
  field_simp [hsum, hα1]
  ring

#check gut_s1002_weinberg_tangent_squared_ratio_and_pdg_window_slacks_matches_derived
assert_pure_kernel gut_s1002_weinberg_tangent_squared_ratio_and_pdg_window_slacks_matches_derived

/-- **Reciprocal `(α_GUT / c)` quadratic and `(m_p / c)` fifth-power scaling of `protonLifetime_from_gut` and Super-K `10³⁴ yr` GUT-floor margins (`140 / 41` ratio) match proton decay bounds.**
    Proves that `protonLifetime_from_gut M_X (α_GUT / c) m_p = c ^ 2 * protonLifetime_from_gut M_X α_GUT m_p`
    and `protonLifetime_from_gut M_X α_GUT (m_p / c) = c ^ 5 * protonLifetime_from_gut M_X α_GUT m_p`
    for `c ≠ 0`, and pins `proton_lifetime_limit.value - 10 ^ 34 = 14 * 10 ^ 33`,
    `10 ^ 34 - proton_lifetime_nuK_limit.value = 41 * 10 ^ 32`, and their ratio `140 / 41`
    alongside `ProtonStabilityTest` consistency. -/
theorem gut_s1006_reciprocal_coupling_proton_scaling_and_superk_floor_excess_matches_derived :
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut M_X (α_GUT / c) m_p =
        c ^ 2 * protonLifetime_from_gut M_X α_GUT m_p) ∧
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut M_X α_GUT (m_p / c) =
        c ^ 5 * protonLifetime_from_gut M_X α_GUT m_p) ∧
    proton_lifetime_limit.value - 10 ^ 34 = 14 * 10 ^ 33 ∧
    10 ^ 34 - proton_lifetime_nuK_limit.value = 41 * 10 ^ 32 ∧
    (proton_lifetime_limit.value - 10 ^ 34) /
      (10 ^ 34 - proton_lifetime_nuK_limit.value) = 140 / 41 ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_,
          by norm_num [proton_lifetime_limit],
          by norm_num [proton_lifetime_nuK_limit],
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          protonStabilityTest_consistent⟩
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]

#check gut_s1006_reciprocal_coupling_proton_scaling_and_superk_floor_excess_matches_derived
assert_pure_kernel gut_s1006_reciprocal_coupling_proton_scaling_and_superk_floor_excess_matches_derived

/-- **Weinberg cotangent-squared identity (`cot²θ_W = (5/3)(α₁⁻¹/α₂⁻¹)`), `5 / 3` GUT value, `M_Z` ratio (`76879 / 23121`), and SM–MSSM one-loop beta shifts (`5/2`, `25/6`, `4`) match electroweak running.**
    Proves that `(1 - weinbergAngle_running α1_inv α2_inv) / weinbergAngle_running α1_inv α2_inv = (5 / 3) * (α1_inv / α2_inv)`
    when `5 * α1_inv + 3 * α2_inv ≠ 0` and `α2_inv ≠ 0`, evaluates `(1 - weinbergAngle_GUT) / weinbergAngle_GUT = 5 / 3`
    and `(1 - weak_mixing_angle_pdg.value) / weak_mixing_angle_pdg.value = 76879 / 23121`, and pins the
    exact SM minus MSSM beta-coefficient shifts `b₁^SM - b₁^MSSM = 5 / 2`, `b₂^SM - b₂^MSSM = 25 / 6`,
    and `b₃^SM - b₃^MSSM = 4` alongside `WeakMixingAngleTest` consistency. -/
theorem gut_s1006_sm_mssm_beta_shifts_and_weinberg_cotangent_ratio_matches_derived :
    (∀ α1_inv α2_inv : ℝ, 5 * α1_inv + 3 * α2_inv ≠ 0 → α2_inv ≠ 0 →
      (1 - weinbergAngle_running α1_inv α2_inv) / weinbergAngle_running α1_inv α2_inv =
        (5 / 3) * (α1_inv / α2_inv)) ∧
    (1 - weinbergAngle_GUT) / weinbergAngle_GUT = 5 / 3 ∧
    (1 - weak_mixing_angle_pdg.value) / weak_mixing_angle_pdg.value = 76879 / 23121 ∧
    betaCoeff_SM.b1 - betaCoeff_MSSM.b1 = 5 / 2 ∧
    betaCoeff_SM.b2 - betaCoeff_MSSM.b2 = 25 / 6 ∧
    betaCoeff_SM.b3 - betaCoeff_MSSM.b3 = 4 ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_,
          by norm_num [weinbergAngle_GUT],
          by norm_num [weak_mixing_angle_pdg],
          by norm_num [betaCoeff_MSSM, betaCoeff_SM],
          by norm_num [betaCoeff_MSSM, betaCoeff_SM],
          by norm_num [betaCoeff_MSSM, betaCoeff_SM],
          weakMixingAngleTest_consistent⟩
  intro α1_inv α2_inv hsum hα2
  unfold weinbergAngle_running
  field_simp [hsum, hα2]
  ring

#check gut_s1006_sm_mssm_beta_shifts_and_weinberg_cotangent_ratio_matches_derived
assert_pure_kernel gut_s1006_sm_mssm_beta_shifts_and_weinberg_cotangent_ratio_matches_derived

/-- **Simultaneous `(c M_X, c α_GUT, c m_p)` inverse-cubic scaling (`c⁻³`), reciprocal `(M_X / c)` inverse-quartic scaling (`c⁻⁴`), and Super-K channel mean and half-gap match proton decay bounds.**
    Proves that `protonLifetime_from_gut (c * M_X) (c * α_GUT) (c * m_p) = c⁻¹ ^ 3 * protonLifetime_from_gut M_X α_GUT m_p`
    and `protonLifetime_from_gut (M_X / c) α_GUT m_p = c⁻¹ ^ 4 * protonLifetime_from_gut M_X α_GUT m_p`
    for `c ≠ 0`, and pins the Super-K channel midpoint `299 * 10 ^ 32 / 2` and half-difference
    `181 * 10 ^ 32 / 2` alongside `ProtonStabilityTest` consistency. -/
theorem gut_s1010_joint_mass_scale_matches_derived :
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut (c * M_X) (c * α_GUT) (c * m_p) =
        c⁻¹ ^ 3 * protonLifetime_from_gut M_X α_GUT m_p) ∧
    (∀ c M_X α_GUT m_p : ℝ, c ≠ 0 →
      protonLifetime_from_gut (M_X / c) α_GUT m_p =
        c⁻¹ ^ 4 * protonLifetime_from_gut M_X α_GUT m_p) ∧
    (proton_lifetime_limit.value + proton_lifetime_nuK_limit.value) / 2 =
      299 * 10 ^ 32 / 2 ∧
    (proton_lifetime_limit.value - proton_lifetime_nuK_limit.value) / 2 =
      181 * 10 ^ 32 / 2 ∧
    TestablePrediction.isConsistent (alpha := ProtonStabilityTest) := by
  refine ⟨?_, ?_,
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          by norm_num [proton_lifetime_limit, proton_lifetime_nuK_limit],
          protonStabilityTest_consistent⟩
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]
  · intro c M_X α_GUT m_p hc
    unfold protonLifetime_from_gut
    field_simp [hc]

#check gut_s1010_joint_mass_scale_matches_derived
assert_pure_kernel gut_s1010_joint_mass_scale_matches_derived

/-- **Weinberg sine-cosine squared product (`sin²θ_W cos²θ_W = 15 α₁⁻¹ α₂⁻¹ / (5 α₁⁻¹ + 3 α₂⁻¹)²`), `15 / 64` GUT product, and PDG 1σ total window slack (`23 / 25000`) and ratio (`75 / 17`) match electroweak running.**
    Proves that `weinbergAngle_running α1_inv α2_inv * (1 - weinbergAngle_running α1_inv α2_inv) = 15 * α1_inv * α2_inv / (5 * α1_inv + 3 * α2_inv) ^ 2`
    when `5 * α1_inv + 3 * α2_inv ≠ 0`, evaluates `weinbergAngle_GUT * (1 - weinbergAngle_GUT) = 15 / 64`,
    and pins the total two-sided 1σ interior slack (`23 / 25000`) and upper-to-lower slack ratio (`75 / 17`)
    of `weak_mixing_angle_pdg` inside `[0.231, 0.232]` alongside `WeakMixingAngleTest` consistency. -/
theorem gut_s1010_weinberg_product_matches_derived :
    (∀ α1_inv α2_inv : ℝ, 5 * α1_inv + 3 * α2_inv ≠ 0 →
      weinbergAngle_running α1_inv α2_inv * (1 - weinbergAngle_running α1_inv α2_inv) =
        15 * α1_inv * α2_inv / (5 * α1_inv + 3 * α2_inv) ^ 2) ∧
    weinbergAngle_GUT * (1 - weinbergAngle_GUT) = 15 / 64 ∧
    ((weak_mixing_angle_pdg.value - weak_mixing_angle_pdg.uncertainty) - 231 / 1000) +
      (232 / 1000 - (weak_mixing_angle_pdg.value + weak_mixing_angle_pdg.uncertainty)) =
      23 / 25000 ∧
    (232 / 1000 - (weak_mixing_angle_pdg.value + weak_mixing_angle_pdg.uncertainty)) /
      ((weak_mixing_angle_pdg.value - weak_mixing_angle_pdg.uncertainty) - 231 / 1000) =
      75 / 17 ∧
    TestablePrediction.isConsistent (alpha := WeakMixingAngleTest) := by
  refine ⟨?_,
          by norm_num [weinbergAngle_GUT],
          by norm_num [weak_mixing_angle_pdg],
          by norm_num [weak_mixing_angle_pdg],
          weakMixingAngleTest_consistent⟩
  intro α1_inv α2_inv hsum
  unfold weinbergAngle_running
  field_simp [hsum]
  ring

#check gut_s1010_weinberg_product_matches_derived
assert_pure_kernel gut_s1010_weinberg_product_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry su5_minimal_falsified
end PhysProof
-- ============================================================

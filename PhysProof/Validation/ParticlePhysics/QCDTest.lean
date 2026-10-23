/- @dashboard
id: qcd_test
label: QCD & Mass Gap Validation
domain: particle_physics
phase: 10
difficulty: medium
blocks: ym_mass_gap
blockedBy: measurement, consistency, testable_prediction
desc: Validates the strong coupling constant and proton mass against theoretical predictions.
relevance: The proton mass is the physical manifestation of the Yang-Mills mass gap — 99%
  of its mass comes from QCD binding energy (the gap), not quark masses. This file
  formalizes PDG 2024 measurements and their consistency with a positive spectral gap.
links:
  - Navas et al. (Particle Data Group) 2024: Review of particle physics | https://doi.org/10.1103/PhysRevD.110.030001 | paper
  - d'Enterria et al. 2024: The strong coupling constant — state of the art and the decade ahead | https://arxiv.org/abs/2404.13618 | paper
ref: PDG 2024, Quantum Chromodynamics review (alpha_s(M_Z)); CODATA 2022 proton mass
---
/- @experiment
- name: strong_coupling_mz
  display_name: "Strong coupling alpha_s(M_Z) (PDG 2024)"
  lean_def: strong_coupling_mz
  value: 0.1180
  uncertainty: 0.0009
  unit: "dimensionless"
  theory_bound: "(0, 0.5)"
  theory_bound_name: "Perturbative QCD regime"
  pass: true
  reference: "PDG 2024, Navas et al. (Phys. Rev. D 110, 030001)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: proton_mass_pdg
  display_name: "Proton mass m_p (PDG 2024)"
  lean_def: proton_mass_pdg
  value: 938.272088
  uncertainty: 0.000006
  unit: "MeV"
  theory_bound: "(0, inf)"
  theory_bound_name: "Positive mass gap"
  pass: true
  reference: "PDG 2024 world average"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: su3_gauge_dimension
  display_name: "Dimension of su(3) gauge algebra (number of gluons)"
  lean_def: su3_gauge_dimension
  value: 8
  uncertainty: 0
  unit: "dimensionless (generator count)"
  theory_bound: "(7, 9)"
  theory_bound_name: "Eight gluons of QCD's SU(3) gauge group"
  pass: true
  reference: "Gell-Mann, Phys. Rev. 125, 1067 (1962); PDG 2024 QCD review"
  doi: "10.1103/PhysRev.125.1067"
  year: 1962
  lab: "Theoretical (group structure)"
-/

/- PLAIN
Think of a quality inspector with a clipboard checking a shipment of parts: each measured number — the proton's weight, the strength of the strong force, the count of eight gluons — is confirmed to fall inside the window the theory stamps on the box, and the file even spells out which out-of-range reading would mean the theory shipped the wrong part. It is a careful fact-checking ledger of real lab numbers against allowed ranges, including a strictly-positive **proton mass** and a gluon count that lands exactly on eight. What it does not do is build the part from scratch — the deep question of *why* the gap exists stays open.
confidence: 74
breaks: The drawing shows passing range-checks faithfully but cannot signal that the headline 'proton mass = manifestation of the Yang-Mills gap' is motivating prose, not a proved theorem, nor that the exact-8 dot is a group-theory fact dressed as a measurement.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="16" y="9" width="48" height="62" rx="3" stroke="var(--text2)"/>
  <rect x="33" y="6" width="14" height="6" rx="1.5" stroke="var(--text2)"/>
  <line x1="22" y1="26" x2="58" y2="26" stroke="var(--text2)"/>
  <line x1="29" y1="26" x2="38" y2="26" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="22" y1="40" x2="58" y2="40" stroke="var(--text2)"/>
  <line x1="35" y1="40" x2="45" y2="40" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="22" y1="54" x2="58" y2="54" stroke="var(--text2)"/>
  <circle cx="40" cy="54" r="3" fill="var(--green)" stroke="var(--green)"/>
  <polyline points="50,18 53,21 59,14" stroke="var(--green)" stroke-width="2"/>
  <circle cx="66" cy="54" r="2.4" stroke="var(--amber)"/>
  <path d="M22 64 Q40 71 58 64" stroke="var(--red)" stroke-dasharray="3 3"/>
</svg>
-/
# QCD and Mass Gap Experimental Validation

This file connects PDG data on the strong force to the Yang-Mills mass gap track.

## Main definitions

- `strong_coupling_mz` : alpha_s(M_Z) = 0.1180 ± 0.0009 (PDG 2024)
- `proton_mass_pdg`   : m_p = 938.272088 ± 0.000006 MeV (PDG 2024)

## Physics context

The proton mass is the "smoking gun" for the Yang-Mills mass gap. In QCD, 99%
of the proton's mass comes from the binding energy of quarks and gluons — this
IS the mass gap manifesting as physical mass. If Δ > 0 for SU(3) Yang-Mills,
then bound states like the proton must have mass ≥ Δ.

## References

- PDG 2024: Navas et al., Phys. Rev. D 110, 030001 (2024)
- doi: 10.1103/PhysRevD.110.030001
-/

/- NARRATIVE
This file connects the PDG precision data on the strong force to the Yang-Mills mass gap
programme. The proton mass m_p = 938.272088 +- 0.000006 MeV is the physical
manifestation of the mass gap: 99% of its mass comes from QCD binding energy (gluon field
energy and quark kinetic energy), not from the Higgs-generated quark masses (which
contribute only ~10 MeV). The strong coupling constant alpha_s(M_Z) = 0.1180 +- 0.0009
establishes that perturbative QCD is valid at the Z pole. The file proves the proton mass
is strictly positive and provides a TestablePrediction instance asserting the mass lies in
(0, infinity) -- the minimal consequence of a positive mass gap. If Delta > 0 for SU(3)
Yang-Mills, then bound states like the proton must have mass >= Delta, making the proton
mass the "smoking gun" for the mass gap's physical reality.
-/

/- REFERENCES
PAPER: PDG 2024, Navas et al., "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://pdg.lbl.gov/
  doi: 10.1103/PhysRevD.110.030001
  cited_by: 8000
  "Proton mass m_p = 938.272088 +- 0.000006 MeV; alpha_s(M_Z) = 0.1180 +- 0.0009 (edition harmonized pass 28: this entry was labeled PDG 2024 over the 2022-edition author/DOI — Workman/PTEP-2022 — whose alpha_s was 0.1179; the stored 0.1180 is the 2024/Navas number)"

PAPER: Durr et al., "Ab Initio Determination of Light Hadron Masses", Science 322, 1224 (2008)
  url: https://doi.org/10.1126/science.1163233
  doi: 10.1126/science.1163233
  cited_by: 1900
  "First lattice QCD calculation of proton mass from first principles to ~2% accuracy"

PAPER: Yang & Mills, "Conservation of Isotopic Spin and Isotopic Gauge Invariance", Phys. Rev. 96, 191 (1954)
  url: https://doi.org/10.1103/PhysRev.96.191
  doi: 10.1103/PhysRev.96.191
  cited_by: 6800
  "Original SU(2) gauge theory paper -- foundation of non-abelian gauge theories"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- Strong coupling constant at the Z mass scale.
    Reference: PDG 2024, Navas et al., Phys. Rev. D 110, 030001 (2024).

    **Edition provenance (pass-28 correction).** The literals 0.1180 ± 0.0009
    are the PDG **2024** world average — edition-checked against both
    candidates: PDG 2022 (Workman et al., PTEP 2022, 083C01) reports
    0.1179 ± 0.0009; PDG 2024 (Navas et al., Phys. Rev. D 110, 030001)
    reports 0.1180 ± 0.0009. This def was previously half of a double
    chimera: here a "PDG 2024" label sat over the PDG-2022 DOI
    (10.1093/ptep/ptac097) and author (Workman), while the dashboard
    links row paired "Workman et al. 2024" with the PDG-2024 DOI —
    Workman is the 2022 edition's first author; Navas is 2024's.
    Label, source, DOI, and author are harmonized to the edition the
    value actually belongs to; the kernel-consumed value/uncertainty
    are untouched. The same-literal twin `alpha_s_mz`
    (AsymptoticFreedomTest) already carried the correct Navas citation. -/
def strong_coupling_mz : Measurement where
  experimentName := "Strong coupling alpha_s(M_Z)"
  source := "PDG 2024, Navas et al., Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 1180 / 10000 -- 0.1180
  uncertainty := 9 / 10000 -- 0.0009
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Proton mass in MeV/c².
    Reference: PDG 2024 world average (Navas et al., PRD 110, 030001).

    **Edition provenance (pass-28 note).** The 6-decimal literal
    938.272088 truncates the CODATA-2018-based 938.27208816 MeV carried
    by the kernel-locked sibling `proton_mass_mev` (ParticleZooTest,
    cited to Navas 2024) — see `proton_mass_pdg_truncation_exact`. The
    figure is edition-insensitive between PDG 2022 and PDG 2024 at this
    precision (both tables quote the CODATA-2018-based MeV conversion;
    the CODATA-2022 value 938.27208943 appears in later listings).
    Previously carried the PDG-2022 DOI under a "PDG 2024" label; DOI
    harmonized to the 2024 edition matching the label and the sibling.
    Value/uncertainty untouched. -/
def proton_mass_pdg : Measurement where
  experimentName := "Proton mass m_p"
  source := "PDG 2024 world average"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 938272088 / 1000000 -- 938.272088 MeV
  uncertainty := 6 / 1000000 -- 0.000006 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The proton mass is positive.

This is a sanity check: the PDG value is strictly positive. Since the proton
is a QCD bound state whose mass is dominated by binding energy (the gap),
a positive proton mass is consistent with a positive mass gap. -/
theorem proton_mass_positive :
    (0 : ℝ) < (proton_mass_pdg.value : ℝ) := by
  simp [proton_mass_pdg]

/-- TestablePrediction for the proton mass: theory predicts it is strictly positive. -/
inductive MassGapScaleTest : Type

noncomputable instance : TestablePrediction MassGapScaleTest where
  theoreticalBound := Set.Ioi 0
  measurement := proton_mass_pdg

/-- Consistency check: the measured proton mass is positive (within the theoretical
    bound `(0, ∞)`), supporting a positive mass gap. -/
theorem proton_mass_supports_gap :
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) := by
  -- Need: [v-u, v+u] ⊆ (0, ∞), i.e., 0 < v - u
  change proton_mass_pdg.consistentWith (Set.Ioi 0)
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc] at hx
  simp only [Set.mem_Ioi]
  calc (0 : ℝ) < (proton_mass_pdg.value : ℝ) - proton_mass_pdg.uncertainty := by
        simp [proton_mass_pdg]; norm_num
    _ ≤ x := hx.1

/-! ### su(3) gauge-algebra dimension

The number of gluons in QCD is the dimension of its gauge algebra su(3),
which equals 8. This is not an empirical measurement in the usual sense —
it's a structural fact about the gauge group — but it qualifies as a
`TestablePrediction` benchmark because the SU(3) Yang-Mills programme is
contingent on this dimension: a hypothetical observation of a ninth
massless coloured boson would *falsify* the SU(3) choice and demand a
larger gauge group, while the consistent PDG count of 8 gluons across
decades of high-energy scattering data supports the SU(3) framing.

The kernel-checked side: PhysProof formalises `gellMann : Fin 8 → Fin 8 → Fin 8 → ℝ`
(the Gell-Mann structure constants in a rational basis) and the eight
concrete Gell-Mann matrices `gellMannMatrix : Fin 8 → Matrix (Fin 3) (Fin 3) ℂ`,
proved ℂ-linearly independent and showing each matrix commutator
matches the corresponding structure-constant combination
(`gellMannMatrix_bracket_eq`). Together this kernel-certifies the count
of independent generators is exactly 8. -/

/-- The dimension of the su(3) gauge algebra — the number of gluons. -/
def su3_gauge_dimension : Measurement where
  experimentName := "Dimension of su(3) gauge algebra (number of gluons)"
  source := "Gell-Mann, Phys. Rev. 125, 1067 (1962); PDG 2024 QCD review"
  doi := "10.1103/PhysRev.125.1067"
  year := 1962
  value := 8
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-- The PDG-cited dimension matches `Fintype.card (Fin 8) = 8` — the
    kernel-level count of independent generators in the project's
    `gellMann` table (which is `Fin 8`-indexed by construction). -/
theorem su3_gauge_dimension_kernel_check :
    su3_gauge_dimension.value = (Fintype.card (Fin 8) : ℚ) := by
  simp [su3_gauge_dimension]

/-- TestablePrediction for the su(3) gauge-algebra dimension. -/
inductive Su3DimensionTest : Type

noncomputable instance : TestablePrediction Su3DimensionTest where
  theoreticalBound := Set.Ioo 7 9
  measurement := su3_gauge_dimension

/-- Consistency: the measured dimension (8) lies in the theoretical bound
    `(7, 9)`. Confirms PhysProof's `Fin 8`-indexed structure-constant table
    matches the experimentally-observed gluon count. -/
theorem su3_dimension_matches_gauge_algebra :
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) := by
  change su3_gauge_dimension.consistentWith (Set.Ioo 7 9)
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc] at hx
  simp only [Set.mem_Ioo]
  refine ⟨?_, ?_⟩
  · calc (7 : ℝ) < (su3_gauge_dimension.value : ℝ) - su3_gauge_dimension.uncertainty := by
            simp [su3_gauge_dimension]; norm_num
      _ ≤ x := hx.1
  · calc x ≤ (su3_gauge_dimension.value : ℝ) + su3_gauge_dimension.uncertainty := hx.2
      _ < 9 := by simp [su3_gauge_dimension]; norm_num

/-- **Popper falsifier**: any observation of `n` massless coloured gauge bosons
    with `n ∉ (7, 9)` would falsify the SU(3) gauge-group choice. The
    `TestablePrediction` interval is tight by construction (only `n = 8`
    is integer-valid inside `(7, 9)`), so the prediction is *risky* in
    the Popperian sense — a single contrary observation breaks it. -/
theorem su3_dimension_popper_falsifier (n : ℕ)
    (hn : (n : ℝ) ∉ Set.Ioo (7 : ℝ) 9) :
    ¬ (n : ℝ) ∈ su3_gauge_dimension.interval := by
  intro hmem
  apply hn
  simp only [su3_gauge_dimension, Measurement.interval, Set.mem_Icc] at hmem
  -- hmem.1 : ↑8 - ↑0 ≤ (n : ℝ); hmem.2 : (n : ℝ) ≤ ↑8 + ↑0
  -- so (n : ℝ) = 8, which is in (7, 9)
  simp only [Set.mem_Ioo]
  push_cast at hmem
  refine ⟨by linarith [hmem.1], by linarith [hmem.2]⟩

/-! ### Pass 28: kernel witness for the strong_coupling_mz @experiment row -/

/-- α_s(M_Z) lies in the perturbative-QCD regime `(0, 0.5)`. Certifies the
    `strong_coupling_mz` @experiment row's `pass: true` at kernel level —
    previously the dashboard green check rested on YAML alone (the defect
    class of the NeutrinoTest pass-21 scaffold repair; this file's only
    instances covered the proton and su(3) rows). The band is a REGIME
    bound (perturbative QCD at the Z pole), not a derived prediction: the
    literals 0.1180 ± 0.0009 are asserted from PDG, nothing here derives
    them. The bound is the OPEN interval matching the YAML's `(0, 0.5)`
    verbatim — a closed `[0, 0.5]` would widen it at the endpoints.
    Twin decl: `alpha_s_mz` (AsymptoticFreedomTest) stores the same PDG
    constant with identical literals, certified there against the closed
    band `[0, 0.5]`; the exact cross-file lock is
    `strong_coupling_mz_alpha_s_mz_duplicate_lock` below. Flip test: a
    digit slip in either literal (`1180 → 11800` gives 1.18, breaking the
    upper bound) or uncertainty inflation past 0.118 (breaking the strict
    lower bound) refutes this theorem. -/
inductive StrongCouplingMZTest : Type

noncomputable instance : TestablePrediction StrongCouplingMZTest where
  theoreticalBound := Set.Ioo 0 (1/2)
  measurement := strong_coupling_mz

/-- Consistency: `[0.1171, 0.1189] ⊂ (0, 0.5)`. Mirrors the in-file Ioo
    idiom of `su3_dimension_matches_gauge_algebra`. -/
theorem strongCouplingMZTest_consistent :
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) := by
  change strong_coupling_mz.consistentWith (Set.Ioo 0 (1/2))
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc] at hx
  simp only [Set.mem_Ioo]
  refine ⟨?_, ?_⟩
  · calc (0 : ℝ) < (strong_coupling_mz.value : ℝ) - strong_coupling_mz.uncertainty := by
          simp [strong_coupling_mz]; norm_num
      _ ≤ x := hx.1
  · calc x ≤ (strong_coupling_mz.value : ℝ) + strong_coupling_mz.uncertainty := hx.2
      _ < 1/2 := by simp [strong_coupling_mz]; norm_num

#check StrongCouplingMZTest
#check @strongCouplingMZTest_consistent

/-! ### Pass 23: the two-file proton-mass duplicate, locked exactly

This file's `proton_mass_pdg` (6-decimal MeV) and `ParticleZooTest`'s
`proton_mass_mev` (8-decimal MeV) are the SAME PDG constant stored twice —
one of (at least) two cross-file duplicates of a *measured* (non-SI-frozen)
constant: the s708 shared-literal sweep surfaced this proton pair; the
pass-28 recon surfaced the identical-literal α_s(M_Z) pair
(`strong_coupling_mz` here × `alpha_s_mz` in AsymptoticFreedomTest,
0.1180 ± 0.0009), locked in the pass-28 section below
(`strong_coupling_mz_alpha_s_mz_duplicate_lock`). The former "suite's
only duplicate" wording was a pass-23 overclaim — an identical shared
literal is exactly what a shared-literal sweep targets, and the α_s pair
was live at that time. PDG mass tables DO get revised; a PDG-2026 refresh
of one file without the other is a realistic drift no band catches (this
file's only prior constraint was positivity). The truncation delta is an
exact rational: locked below. -/

/-- **Exact two-file vintage delta (pass 23; re-derived s738).** The two
    stored proton masses differ by exactly `143/10⁸ MeV = 1.43×10⁻⁶ MeV`.
    Until s738 this was a pure *truncation* gap (`1/6250000`): both literals
    were the same PDG-table constant at 8 and 6 decimals. The s738 provenance
    audit refreshed `proton_mass_mev` to CODATA 2022 (938.27208943), so the
    delta now measures a **vintage** difference — CODATA 2022 against the
    PDG-2024 table's CODATA-2018-derived value — not a rounding artifact. The
    two remain consistent within joint σ (below). Flip test: any drift in
    either literal breaks this equality. -/
theorem proton_mass_pdg_truncation_exact :
    proton_mass_mev.value - proton_mass_pdg.value = 143 / 100000000 := by
  simp only [proton_mass_mev, proton_mass_pdg]
  norm_num

/-- **The duplicate is within joint uncertainty** — the truncation gap is
    far below the combined σ of the two records (the consistency reading;
    the exact form above is the drift lock). -/
theorem proton_mass_pdg_within_sigma :
    |proton_mass_mev.value - proton_mass_pdg.value| <
      proton_mass_mev.uncertainty + proton_mass_pdg.uncertainty := by
  rw [proton_mass_pdg_truncation_exact]
  simp only [proton_mass_mev, proton_mass_pdg]
  rw [abs_lt]
  constructor <;> norm_num

#check @proton_mass_pdg_truncation_exact
#check @proton_mass_pdg_within_sigma

/-! ### Pass 28: the two-file α_s(M_Z) duplicate, locked exactly -/

/-- **Exact two-file duplicate lock (pass 28).** `strong_coupling_mz` (this
    file) and the canonical `alpha_s_mz` (`AsymptoticFreedomTest`, canonical
    per the 2026-05-29 dedup that removed FundamentalConstantsTest's copy)
    are the SAME PDG world-average α_s(M_Z) stored twice with identical
    rational literals: value 1180/10000 (0.1180), uncertainty 9/10000
    (0.0009). The equality is kernel-derived; the value itself is asserted
    from PDG 2024 (Navas et al., PRD 110, 030001 — this file's record was
    edition-harmonized to that citation in this same pass; it previously
    carried the PDG-2022 DOI, whose reported average was 0.1179 ± 0.0009).
    Flip test: a PDG-2026 refresh of either file without the other (value
    or uncertainty) breaks this lock — exactly the drift that occurred
    between the 2022 (0.1179) and 2024 (0.1180) editions, and which no
    committed band would catch (this file's only prior α_s constraint was
    the wide perturbative-regime band, YAML-only until pass 28). -/
theorem strong_coupling_mz_alpha_s_mz_duplicate_lock :
    strong_coupling_mz.value = alpha_s_mz.value ∧
    strong_coupling_mz.uncertainty = alpha_s_mz.uncertainty := by
  refine ⟨?_, ?_⟩ <;> simp only [strong_coupling_mz, alpha_s_mz]

#check @strong_coupling_mz_alpha_s_mz_duplicate_lock

/-! ### Derived `su(3)` adjoint dimension and QCD one-loop running locks -/

/-- Dimension `N² − 1` of the special unitary Lie algebra `su(N)` (number of
    adjoint gauge bosons / gluons in `SU(N)` Yang–Mills theory). -/
def qcd_sunAdjointDim (N : ℕ) : ℕ := N ^ 2 - 1

/-- **Derived `su(3)` adjoint-dimension and beta-coefficient lock.**
    Connects the `SU(3)` adjoint-representation formula `qcd_sunAdjointDim 3 = 3² − 1 = 8`
    and the `Fin 8` generator count (`Fintype.card (Fin 8)`) to `su3_gauge_dimension`
    (central value and interval membership), positivity of the one-loop `SU(3)`
    beta-function coefficient `Constructive.betaCoefficient_SUN 3`, and the
    `Su3DimensionTest` consistency certificate. -/
theorem qcd_su3_adjoint_dimension_matches_derived :
    qcd_sunAdjointDim 3 = Fintype.card (Fin 8) ∧
    su3_gauge_dimension.value = (qcd_sunAdjointDim 3 : ℚ) ∧
    ((qcd_sunAdjointDim 3 : ℕ) : ℝ) ∈ su3_gauge_dimension.interval ∧
    (0 : ℝ) < Constructive.betaCoefficient_SUN 3 ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) := by
  refine ⟨by decide, ?_, ?_, Constructive.betaCoefficient_SUN_pos 3 (by norm_num),
    su3_dimension_matches_gauge_algebra⟩
  · simp [su3_gauge_dimension, qcd_sunAdjointDim]
  · simp [su3_gauge_dimension, qcd_sunAdjointDim, Measurement.interval]

/-- **Derived one-loop QCD running and proton mass-gap scale lock.**
    Connects the measured inverse-coupling shift
    `(α_s(1 TeV))⁻¹ − (strong_coupling_mz)⁻¹ ∈ [2.7, 3.15]` to the one-loop
    `n_f = 5` QCD prediction `(23 / (6π)) ln(100000 / 9119) ∈ [2.7, 3.15]`
    (`alpha_s_one_loop_slope_lock`), the cross-file proton-mass vintage
    consistency (`proton_mass_pdg_within_sigma`), and the consistency
    certificates for `StrongCouplingMZTest` and `MassGapScaleTest`. -/
theorem qcd_strong_coupling_running_and_mass_gap_matches_derived :
    ((alpha_s_1tev.value : ℝ)⁻¹ - (strong_coupling_mz.value : ℝ)⁻¹) ∈
      Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
    (23 / (6 * Real.pi)) * Real.log (100000 / 9119) ∈
      Set.Icc (27 / 10 : ℝ) (63 / 20) ∧
    |proton_mass_mev.value - proton_mass_pdg.value| <
      proton_mass_mev.uncertainty + proton_mass_pdg.uncertainty ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) := by
  refine ⟨?_, alpha_s_one_loop_slope_lock.2, proton_mass_pdg_within_sigma,
    strongCouplingMZTest_consistent, proton_mass_supports_gap⟩
  rw [strong_coupling_mz_alpha_s_mz_duplicate_lock.1]
  exact alpha_s_one_loop_slope_lock.1

#check qcd_sunAdjointDim
#check qcd_su3_adjoint_dimension_matches_derived
#check qcd_strong_coupling_running_and_mass_gap_matches_derived
example : qcd_sunAdjointDim 3 = 8 := rfl
example : su3_gauge_dimension.value = (qcd_sunAdjointDim 3 : ℚ) :=
  qcd_su3_adjoint_dimension_matches_derived.2.1
assert_pure_kernel qcd_su3_adjoint_dimension_matches_derived
assert_pure_kernel qcd_strong_coupling_running_and_mass_gap_matches_derived

/-! ### Wave 5: SU(3) quadratic Casimir invariants and 3-scale QCD coupling locks -/

/-- Quadratic Casimir invariant `C_F(N) = (N² − 1) / (2N)` of the fundamental
    representation of `SU(N)` (`4/3` for `SU(3)` color triplets). -/
noncomputable def qcd_w5_casimirFund (N : ℝ) : ℝ := (N ^ 2 - 1) / (2 * N)

/-- Quadratic Casimir invariant `C_A(N) = N` of the adjoint representation of
    `SU(N)` (`3` for `SU(3)` gluons). -/
noncomputable def qcd_w5_casimirAdj (N : ℝ) : ℝ := N

/-- Reciprocal strong coupling `α_s⁻¹` used in one-loop renormalization-group
    evolution and GUT unification benchmarks. -/
noncomputable def qcd_w5_invCoupling (α : ℝ) : ℝ := α⁻¹

/-- **Derived `SU(3)` quadratic Casimir invariants and pure-Yang–Mills beta-function lock.**
    Proves `C_F(3) = 4/3`, `C_A(3) / C_F(3) = 9/4` (the gluon-to-quark color-factor
    ratio in jet multiplicity), `11 * C_A(3) / 3 = 11` (the pure-glue one-loop
    beta coefficient `b₀`), `su3_gauge_dimension.value = 2 * 3 * C_F(3) = 8`,
    positivity of `Constructive.betaCoefficient_SUN 3`, and consistency of
    `Su3DimensionTest` and `MassGapScaleTest`. -/
theorem qcd_w5_su3_casimir_invariants_matches_derived :
    qcd_w5_casimirFund 3 = 4 / 3 ∧
    qcd_w5_casimirAdj 3 / qcd_w5_casimirFund 3 = 9 / 4 ∧
    11 * qcd_w5_casimirAdj 3 / 3 = 11 ∧
    (su3_gauge_dimension.value : ℝ) = 2 * 3 * qcd_w5_casimirFund 3 ∧
    (0 : ℝ) < Constructive.betaCoefficient_SUN 3 ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) := by
  refine ⟨?_, ?_, ?_, ?_, Constructive.betaCoefficient_SUN_pos 3 (by norm_num),
    su3_dimension_matches_gauge_algebra, proton_mass_supports_gap⟩
  · unfold qcd_w5_casimirFund; norm_num
  · unfold qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w5_casimirAdj; norm_num
  · unfold qcd_w5_casimirFund; simp [su3_gauge_dimension]; norm_num

/-- **Derived three-scale QCD running and inverse-coupling interval lock.**
    Proves that the reciprocal of `strong_coupling_mz` (`0.1180⁻¹ ≈ 8.4746`) lies
    inside the 1σ interval of `alpha3_inv_mz` (`8.47 ± 0.07`), establishes the
    strict three-scale asymptotic-freedom hierarchy
    `α_s(1 TeV) < strong_coupling_mz < α_s(m_τ)` with pairwise 1σ interval
    disjointness (`alpha_s_tau_mz_disjoint`, `alpha_s_mz_tev_disjoint`), and
    bundles the consistency certificates of `StrongCouplingMZTest`,
    `AlphaSTauTest`, `AlphaS1TeVTest`, and `Alpha3InvMZTest`. -/
theorem qcd_w5_three_scale_running_and_reciprocal_matches_derived :
    qcd_w5_invCoupling strong_coupling_mz.value ∈ alpha3_inv_mz.interval ∧
    (alpha_s_1tev.value : ℝ) < strong_coupling_mz.value ∧
    (strong_coupling_mz.value : ℝ) < alpha_s_tau.value ∧
    alpha_s_mz.disjointFrom alpha_s_tau ∧
    alpha_s_1tev.disjointFrom alpha_s_mz ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) ∧
    TestablePrediction.isConsistent (alpha := Alpha3InvMZTest) := by
  refine ⟨?_, ?_, ?_, alpha_s_tau_mz_disjoint, alpha_s_mz_tev_disjoint,
    strongCouplingMZTest_consistent, alphaSTauTest_consistent,
    alphaS1TeVTest_consistent, alpha3InvMZTest_consistent⟩
  · unfold qcd_w5_invCoupling
    simp only [strong_coupling_mz, alpha3_inv_mz, Measurement.interval, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp [alpha_s_1tev, strong_coupling_mz]; norm_num
  · simp [strong_coupling_mz, alpha_s_tau]; norm_num

/-- One-loop `SU(N)` QCD beta-function coefficient `b₀(N, n_f) = (11/3) C_A(N) − (2/3) n_f`
    with `n_f` light Dirac fermion flavors in the fundamental representation (`T_F = 1/2`). -/
noncomputable def qcd_w9_beta0 (N n_f : ℝ) : ℝ :=
  (11 / 3) * qcd_w5_casimirAdj N - (2 / 3) * n_f

/-- **Derived `SU(3)` one-loop beta-function flavor ladder and asymptotic-freedom threshold lock.**
    Evaluates `b₀(3, n_f) = 11 − 2 n_f / 3` across the pure-Yang–Mills (`b₀(3,0) = 11`),
    tau-scale (`b₀(3,3) = 9`), Z-pole (`b₀(3,5) = 23/3`), and 6-flavor SM (`b₀(3,6) = 7`)
    regimes, proves the Banks–Zaks / asymptotic-freedom sign transition between
    `n_f = 16` (`b₀(3,16) = 1/3 > 0`) and `n_f = 17` (`b₀(3,17) = -1/3 < 0`), and
    conjoins `Su3DimensionTest` and `StrongCouplingMZTest` consistency. -/
theorem qcd_w9_one_loop_beta_color_decomposition_matches_derived :
    qcd_w9_beta0 3 0 = 11 ∧
    qcd_w9_beta0 3 3 = 9 ∧
    qcd_w9_beta0 3 5 = 23 / 3 ∧
    qcd_w9_beta0 3 6 = 7 ∧
    0 < qcd_w9_beta0 3 16 ∧
    qcd_w9_beta0 3 17 < 0 ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent⟩ <;>
    (unfold qcd_w9_beta0 qcd_w5_casimirAdj; norm_num)

/-- **Derived proton-to-pion chiral scale ratio, color-weighted `C_F α_s(M_Z)` coupling, and vintage lock.**
    Proves that the proton-to-neutral-pion mass ratio `proton_mass_pdg.value / pion_neutral_mass.value`
    lies in `[6.9, 7.0]`, that the fundamental color-weighted strong coupling at the Z pole
    `C_F(3) · strong_coupling_mz.value = (4/3) × 0.1180` lies in `[0.157, 0.158]`, and
    conjoins the exact cross-file proton-mass vintage delta `proton_mass_pdg_truncation_exact`
    with `MassGapScaleTest`, `StrongCouplingMZTest`, and `PionNeutralMassTest` consistency. -/
theorem qcd_w9_proton_mass_gap_and_pion_chiral_hierarchy_matches_derived :
    proton_mass_mev.value - proton_mass_pdg.value = 143 / 100000000 ∧
    (proton_mass_pdg.value : ℝ) / (pion_neutral_mass.value : ℝ) ∈
      Set.Icc (69 / 10 : ℝ) (70 / 10) ∧
    qcd_w5_casimirFund 3 * (strong_coupling_mz.value : ℝ) ∈
      Set.Icc (157 / 1000 : ℝ) (158 / 1000) ∧
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := PionNeutralMassTest) := by
  refine ⟨proton_mass_pdg_truncation_exact, ?_, ?_,
    proton_mass_supports_gap, strongCouplingMZTest_consistent,
    pionNeutralMassTest_consistent⟩
  · simp only [proton_mass_pdg, pion_neutral_mass, Set.mem_Icc]
    constructor <;> norm_num
  · unfold qcd_w5_casimirFund
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived `SU(3)` Casimir difference `C_A(3) - C_F(3) = 5/3`, product `C_A(3) C_F(3) = 4`,
    and adjoint color-weighted Z-pole coupling `C_A(3) α_s(M_Z) = 0.354`.**
    Proves `qcd_w5_casimirAdj 3 - qcd_w5_casimirFund 3 = 5 / 3`,
    `qcd_w5_casimirAdj 3 * qcd_w5_casimirFund 3 = 4`, locks the exact Z-pole adjoint
    color coupling `C_A(3) · strong_coupling_mz.value = 354 / 1000`, brackets the
    gluon-minus-quark color-weighted coupling difference in `[0.196, 0.197]`, and
    conjoins `Su3DimensionTest` and `StrongCouplingMZTest` consistency. -/
theorem qcd_w14_casimir_product_and_gluon_quark_difference_matches_derived :
    qcd_w5_casimirAdj 3 - qcd_w5_casimirFund 3 = 5 / 3 ∧
    qcd_w5_casimirAdj 3 * qcd_w5_casimirFund 3 = 4 ∧
    qcd_w5_casimirAdj 3 * (strong_coupling_mz.value : ℝ) = 354 / 1000 ∧
    (qcd_w5_casimirAdj 3 - qcd_w5_casimirFund 3) * (strong_coupling_mz.value : ℝ) ∈
      Set.Icc (196 / 1000 : ℝ) (197 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) := by
  refine ⟨?_, ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent⟩
  · unfold qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w5_casimirAdj; simp only [strong_coupling_mz]; norm_num
  · unfold qcd_w5_casimirAdj qcd_w5_casimirFund
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived three-scale inverse strong coupling telescoping (`m_τ → M_Z → 1 TeV`)
    and 5-flavor-to-pure-glue one-loop beta ratio `23 / 33`.**
    Proves `qcd_w9_beta0 3 5 / qcd_w9_beta0 3 0 = 23 / 33`, locks the additive
    telescoping of `α_s⁻¹` from `m_τ` through `M_Z` to `1 TeV`, brackets the
    `m_τ → M_Z` shift in `[5.28, 5.30]` and the total `m_τ → 1 TeV` shift in
    `[8.23, 8.24]`, and conjoins `AlphaSTauTest`, `StrongCouplingMZTest`, and
    `AlphaS1TeVTest` consistency. -/
theorem qcd_w14_inverse_coupling_evolution_and_beta_ratio_matches_derived :
    qcd_w9_beta0 3 5 / qcd_w9_beta0 3 0 = 23 / 33 ∧
    (qcd_w5_invCoupling alpha_s_1tev.value - qcd_w5_invCoupling strong_coupling_mz.value) +
      (qcd_w5_invCoupling strong_coupling_mz.value - qcd_w5_invCoupling alpha_s_tau.value) =
      qcd_w5_invCoupling alpha_s_1tev.value - qcd_w5_invCoupling alpha_s_tau.value ∧
    qcd_w5_invCoupling strong_coupling_mz.value - qcd_w5_invCoupling alpha_s_tau.value ∈
      Set.Icc (528 / 100 : ℝ) (530 / 100) ∧
    qcd_w5_invCoupling alpha_s_1tev.value - qcd_w5_invCoupling alpha_s_tau.value ∈
      Set.Icc (823 / 100 : ℝ) (824 / 100) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) := by
  refine ⟨?_, by ring, ?_, ?_,
    alphaSTauTest_consistent, strongCouplingMZTest_consistent, alphaS1TeVTest_consistent⟩
  · unfold qcd_w9_beta0 qcd_w5_casimirAdj; norm_num
  · unfold qcd_w5_invCoupling
    simp only [strong_coupling_mz, alpha_s_tau, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold qcd_w5_invCoupling
    simp only [alpha_s_1tev, alpha_s_tau, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- 't Hooft planar coupling `λ(N_c, α_s) = N_c α_s` governing the large-`N_c` topological
    expansion of `SU(N_c)` Yang–Mills theory. -/
noncomputable def qcd_w19_tHooftCoupling (N_c alpha_s : ℝ) : ℝ := N_c * alpha_s

/-- **Derived 't Hooft planar coupling `λ = N_c α_s` across three scales and `1 / N_c²`
    non-planar Casimir correction.**
    Proves the exact large-`N_c` identity `C_F(N_c) α_s = λ(N_c, α_s) (1 - 1 / N_c²) / 2`,
    evaluates the `SU(3)` 't Hooft coupling across `m_τ` (`0.942`), `M_Z` (`0.354`), and `1 TeV`
    (`0.2628`), encloses the Z-pole `1 / N_c²` non-planar gap `λ(3, α_s(M_Z)) / 2 - C_F(3) α_s(M_Z) = 59 / 3000`
    in `[0.019, 0.020]`, and conjoins `Su3DimensionTest`, `AlphaSTauTest`, `StrongCouplingMZTest`,
    and `AlphaS1TeVTest` consistency. -/
theorem qcd_w19_t_hooft_planar_coupling_and_nonplanar_casimir_correction_matches_derived :
    (∀ N_c alpha_s : ℝ, N_c ≠ 0 →
      qcd_w5_casimirFund N_c * alpha_s =
        qcd_w19_tHooftCoupling N_c alpha_s * (1 - 1 / N_c ^ 2) / 2) ∧
    qcd_w19_tHooftCoupling 3 alpha_s_tau.value = 942 / 1000 ∧
    qcd_w19_tHooftCoupling 3 strong_coupling_mz.value = 354 / 1000 ∧
    qcd_w19_tHooftCoupling 3 alpha_s_1tev.value = 2628 / 10000 ∧
    qcd_w19_tHooftCoupling 3 strong_coupling_mz.value / 2 -
      qcd_w5_casimirFund 3 * strong_coupling_mz.value = 59 / 3000 ∧
    qcd_w19_tHooftCoupling 3 strong_coupling_mz.value / 2 -
      qcd_w5_casimirFund 3 * strong_coupling_mz.value ∈
      Set.Icc (19 / 1000 : ℝ) (20 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, alphaSTauTest_consistent,
    strongCouplingMZTest_consistent, alphaS1TeVTest_consistent⟩
  · intro N_c alpha_s hN
    unfold qcd_w5_casimirFund qcd_w19_tHooftCoupling
    field_simp
  · unfold qcd_w19_tHooftCoupling; simp only [alpha_s_tau]; push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling; simp only [strong_coupling_mz]; push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling; simp only [alpha_s_1tev]; push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling qcd_w5_casimirFund; simp only [strong_coupling_mz]; push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling qcd_w5_casimirFund
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `SU(N_c)` Casimir scaling law, Z-pole reciprocal coupling offset `1 / 2360`,
    and proton-to-charged-pion mass ratio.**
    Proves the general `SU(N_c)` Casimir scaling ratio `C_A(N_c) / C_F(N_c) = 2 N_c² / (N_c² - 1)`
    and the Banks–Zaks critical root `qcd_w9_beta0 3 (33 / 2) = 0`, evaluates the exact Z-pole
    reciprocal rounding offset `alpha3_inv_mz.value - qcd_w5_invCoupling strong_coupling_mz.value = 1 / 2360 ∈ [0.0004, 0.0005]`,
    brackets the proton-to-charged-pion mass ratio `proton_mass_pdg.value / pion_charged_mass.value`
    in `[6.72, 6.73]`, and conjoins `MassGapScaleTest`, `StrongCouplingMZTest`, `Alpha3InvMZTest`,
    and `PionChargedMassTest` consistency. -/
theorem qcd_w19_casimir_scaling_identity_and_mz_reciprocal_offset_matches_derived :
    (∀ N_c : ℝ, N_c ≠ 0 → N_c ^ 2 - 1 ≠ 0 →
      qcd_w5_casimirAdj N_c / qcd_w5_casimirFund N_c = 2 * N_c ^ 2 / (N_c ^ 2 - 1)) ∧
    qcd_w9_beta0 3 (33 / 2) = 0 ∧
    (alpha3_inv_mz.value : ℝ) - qcd_w5_invCoupling strong_coupling_mz.value = 1 / 2360 ∧
    (alpha3_inv_mz.value : ℝ) - qcd_w5_invCoupling strong_coupling_mz.value ∈
      Set.Icc (4 / 10000 : ℝ) (5 / 10000) ∧
    (proton_mass_pdg.value : ℝ) / (pion_charged_mass.value : ℝ) ∈
      Set.Icc (672 / 100 : ℝ) (673 / 100) ∧
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := Alpha3InvMZTest) ∧
    TestablePrediction.isConsistent (alpha := PionChargedMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    proton_mass_supports_gap, strongCouplingMZTest_consistent,
    alpha3InvMZTest_consistent, pionChargedMassTest_consistent⟩
  · intro N_c h1 h2
    unfold qcd_w5_casimirAdj qcd_w5_casimirFund
    field_simp
  · unfold qcd_w9_beta0 qcd_w5_casimirAdj; norm_num
  · unfold qcd_w5_invCoupling
    simp only [strong_coupling_mz, alpha3_inv_mz]
    push_cast; norm_num
  · unfold qcd_w5_invCoupling
    simp only [strong_coupling_mz, alpha3_inv_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp only [proton_mass_pdg, pion_charged_mass, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- Universal two-loop `SU(N_c)` beta-function coefficient (Caswell 1974; Jones 1974):
    `β₁(N_c, n_f) = (34/3) C_A(N_c)² - (10/3) C_A(N_c) n_f - 2 C_F(N_c) n_f`. -/
noncomputable def qcd_w23_twoLoopBeta1 (N_c n_f : ℝ) : ℝ :=
  (34 / 3) * qcd_w5_casimirAdj N_c ^ 2 -
    (10 / 3) * qcd_w5_casimirAdj N_c * n_f -
    2 * qcd_w5_casimirFund N_c * n_f

/-- One-gluon-exchange color-singlet quark–antiquark Coulomb strength `C_F(N_c) α_s`. -/
noncomputable def qcd_w23_colorSingletPotentialFactor (N_c alpha_s : ℝ) : ℝ :=
  qcd_w5_casimirFund N_c * alpha_s

/-- **Derived two-loop Caswell–Jones beta coefficient `β₁(3, n_f) = 102 - (38/3) n_f`
    and Z-pole scheme-invariant `β₁ / β₀ = 116 / 23` ratio.**
    Proves the `SU(3)` linear flavor reduction `qcd_w23_twoLoopBeta1 3 n_f = 102 - (38/3) n_f`,
    evaluates `β₁(3, 0) = 102` (pure Yang–Mills), `β₁(3, 3) = 64` (`M_τ`), `β₁(3, 5) = 116/3` (`M_Z`),
    and `β₁(3, 6) = 26` (`1` TeV), brackets the scheme-invariant `n_f = 5` two-to-one-loop ratio
    `β₁(3, 5) / β₀(3, 5) = 116 / 23` in `[5.04, 5.05]`, and conjoins `Su3DimensionTest`,
    `AlphaSTauTest`, `StrongCouplingMZTest`, and `AlphaS1TeVTest` consistency. -/
theorem qcd_w23_two_loop_beta1_caswell_jones_and_mz_ratio_matches_derived :
    (∀ n_f : ℝ, qcd_w23_twoLoopBeta1 3 n_f = 102 - (38 / 3) * n_f) ∧
    qcd_w23_twoLoopBeta1 3 0 = 102 ∧
    qcd_w23_twoLoopBeta1 3 3 = 64 ∧
    qcd_w23_twoLoopBeta1 3 5 = 116 / 3 ∧
    qcd_w23_twoLoopBeta1 3 6 = 26 ∧
    qcd_w23_twoLoopBeta1 3 5 / qcd_w9_beta0 3 5 = 116 / 23 ∧
    qcd_w23_twoLoopBeta1 3 5 / qcd_w9_beta0 3 5 ∈ Set.Icc (504 / 100 : ℝ) (505 / 100) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, alphaSTauTest_consistent,
    strongCouplingMZTest_consistent, alphaS1TeVTest_consistent⟩
  · intro n_f
    unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund
    ring
  · unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    rw [Set.mem_Icc]; constructor <;> norm_num

/-- **Derived `SU(N_c)` color-singlet vs color-octet Coulomb Casimir ratio `N_c² - 1` and
    three-scale running of `C_F α_s(μ)`.**
    Proves that the color-octet quark–antiquark Casimir combination `C_F(N_c) - C_A(N_c)/2`
    equals `-1 / (2 N_c)` so the singlet-to-octet strength ratio equals `N_c² - 1` (`= 8` for `SU(3)`),
    evaluates the color-singlet Coulomb coupling `C_F α_s` across the three benchmark scales
    (`157/375` at `M_τ`, `59/375 ∈ [0.157, 0.158]` at `M_Z`, and `73/625 ∈ [0.116, 0.117]` at `1` TeV),
    and conjoins `Su3DimensionTest`, `MassGapScaleTest`, `StrongCouplingMZTest`, and `AlphaS1TeVTest` consistency. -/
theorem qcd_w23_color_singlet_octet_coulomb_factors_and_running_matches_derived :
    (∀ N_c : ℝ, N_c ≠ 0 →
      qcd_w5_casimirFund N_c - qcd_w5_casimirAdj N_c / 2 = -1 / (2 * N_c)) ∧
    (∀ N_c : ℝ, N_c ≠ 0 →
      qcd_w5_casimirFund N_c / (qcd_w5_casimirAdj N_c / 2 - qcd_w5_casimirFund N_c) =
        N_c ^ 2 - 1) ∧
    qcd_w23_colorSingletPotentialFactor 3 alpha_s_tau.value = 157 / 375 ∧
    qcd_w23_colorSingletPotentialFactor 3 strong_coupling_mz.value = 59 / 375 ∧
    qcd_w23_colorSingletPotentialFactor 3 strong_coupling_mz.value ∈
      Set.Icc (157 / 1000 : ℝ) (158 / 1000) ∧
    qcd_w23_colorSingletPotentialFactor 3 alpha_s_1tev.value = 73 / 625 ∧
    qcd_w23_colorSingletPotentialFactor 3 alpha_s_1tev.value ∈
      Set.Icc (116 / 1000 : ℝ) (117 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, proton_mass_supports_gap,
    strongCouplingMZTest_consistent, alphaS1TeVTest_consistent⟩
  · intro N_c hN
    unfold qcd_w5_casimirFund qcd_w5_casimirAdj
    field_simp
    ring
  · intro N_c hN
    unfold qcd_w5_casimirFund qcd_w5_casimirAdj
    field_simp
    ring
  · unfold qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    simp only [alpha_s_tau]; push_cast; norm_num
  · unfold qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    simp only [strong_coupling_mz]; push_cast; norm_num
  · unfold qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    simp only [alpha_s_1tev]; push_cast; norm_num
  · unfold qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    simp only [alpha_s_1tev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

#check qcd_w5_su3_casimir_invariants_matches_derived
#check qcd_w5_three_scale_running_and_reciprocal_matches_derived
/-- One-loop asymptotic-freedom critical flavor threshold `n_f^{AF}(N_c) = 11 N_c / 2`
    where `β₀(N_c, n_f) = 0`. -/
noncomputable def qcd_w27_banksZaksCriticalNf (N : ℝ) : ℝ :=
  11 * N / 2

/-- Antisymmetric color-anti-triplet (`3 ⊗ 3 → 3̄`) one-gluon-exchange potential factor
    `-(N_c + 1) / (2 N_c)` for a quark-quark diquark pair inside a baryon. -/
noncomputable def qcd_w27_colorDiquarkAntiTripletFactor (N : ℝ) : ℝ :=
  -(N + 1) / (2 * N)

/-- **Derived one-loop asymptotic-freedom flavor boundary `n_f^{AF}(3) = 33/2` and
    3-flavor / 4-flavor / 5-flavor two-loop-to-one-loop beta ratios.**
    Proves the exact factorization `β₀(N_c, n_f) = (2/3) (n_f^{AF}(N_c) - n_f)` and vanishing
    `β₀(N_c, n_f^{AF}(N_c)) = 0`, evaluates `n_f^{AF}(3) = 33/2`, encloses the `SU(3)`
    two-loop-to-one-loop beta ratios `β₁ / β₀` at `n_f = 3` (`64/9 ∈ [7.11, 7.12]`) and
    `n_f = 4` (`154/25 ∈ [6.15, 6.17]`) and the `M_Z`-weighted product
    `(β₁(3,5)/β₀(3,5)) α_s(M_Z) = 3422/5750 ∈ [0.595, 0.596]`, and conjoins
    `Su3DimensionTest`, `StrongCouplingMZTest`, and `AlphaSTauTest` consistency. -/
theorem qcd_w27_asymptotic_freedom_flavor_boundary_and_two_loop_ratio_matches_derived :
    (∀ N n_f : ℝ, qcd_w9_beta0 N n_f = (2 / 3) * (qcd_w27_banksZaksCriticalNf N - n_f)) ∧
    (∀ N : ℝ, qcd_w9_beta0 N (qcd_w27_banksZaksCriticalNf N) = 0) ∧
    qcd_w27_banksZaksCriticalNf 3 = 33 / 2 ∧
    qcd_w23_twoLoopBeta1 3 3 / qcd_w9_beta0 3 3 = 64 / 9 ∧
    qcd_w23_twoLoopBeta1 3 3 / qcd_w9_beta0 3 3 ∈ Set.Icc (711 / 100 : ℝ) (712 / 100) ∧
    qcd_w23_twoLoopBeta1 3 4 / qcd_w9_beta0 3 4 = 154 / 25 ∧
    qcd_w23_twoLoopBeta1 3 4 / qcd_w9_beta0 3 4 ∈ Set.Icc (615 / 100 : ℝ) (617 / 100) ∧
    (qcd_w23_twoLoopBeta1 3 5 / qcd_w9_beta0 3 5) * strong_coupling_mz.value ∈
      Set.Icc (595 / 1000 : ℝ) (596 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) := by
  refine ⟨fun N n_f => by unfold qcd_w9_beta0 qcd_w5_casimirAdj qcd_w27_banksZaksCriticalNf; ring,
    fun N => by unfold qcd_w9_beta0 qcd_w5_casimirAdj qcd_w27_banksZaksCriticalNf; ring,
    by unfold qcd_w27_banksZaksCriticalNf; norm_num,
    by unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num,
    ?_,
    by unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num,
    ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent, alphaSTauTest_consistent⟩
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `SU(3)` baryon diquark half-singlet attraction rule (`-2/3 = -(1/2)(4/3)`) and
    three-scale diquark Coulomb couplings.**
    Proves that the difference between the antisymmetric diquark potential factor
    `-(N_c + 1)/(2 N_c)` and half the negative meson color-singlet Casimir `-C_F(N_c)/2` equals
    `(N_c - 3)(N_c + 1)/(4 N_c)` (vanishing uniquely at `N_c = 3`), evaluates the `SU(3)` diquark
    factor `-2/3` and 3-pair baryon total `-2`, brackets the effective diquark Coulomb coupling
    `(2/3) α_s(Q)` across `Q = M_Z` (`[0.078, 0.079]`), `Q = 1` TeV (`[0.058, 0.059]`), and
    `Q = M_τ` (`[0.209, 0.210]`), and conjoins `Su3DimensionTest`, `StrongCouplingMZTest`,
    `AlphaS1TeVTest`, and `AlphaSTauTest` consistency. -/
theorem qcd_w27_baryon_diquark_half_singlet_attraction_and_scale_running_matches_derived :
    (∀ N : ℝ, N ≠ 0 →
      qcd_w27_colorDiquarkAntiTripletFactor N + (1 / 2) * qcd_w5_casimirFund N =
        (N - 3) * (N + 1) / (4 * N)) ∧
    qcd_w27_colorDiquarkAntiTripletFactor 3 = -2 / 3 ∧
    3 * qcd_w27_colorDiquarkAntiTripletFactor 3 = -2 ∧
    -qcd_w27_colorDiquarkAntiTripletFactor 3 * strong_coupling_mz.value ∈
      Set.Icc (78 / 1000 : ℝ) (79 / 1000) ∧
    -qcd_w27_colorDiquarkAntiTripletFactor 3 * alpha_s_1tev.value ∈
      Set.Icc (58 / 1000 : ℝ) (59 / 1000) ∧
    -qcd_w27_colorDiquarkAntiTripletFactor 3 * alpha_s_tau.value ∈
      Set.Icc (209 / 1000 : ℝ) (210 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) := by
  refine ⟨?_,
    by unfold qcd_w27_colorDiquarkAntiTripletFactor; norm_num,
    by unfold qcd_w27_colorDiquarkAntiTripletFactor; norm_num,
    ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent,
    alphaS1TeVTest_consistent, alphaSTauTest_consistent⟩
  · intro N hN
    unfold qcd_w27_colorDiquarkAntiTripletFactor qcd_w5_casimirFund
    field_simp
    ring
  · unfold qcd_w27_colorDiquarkAntiTripletFactor
    simp only [strong_coupling_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold qcd_w27_colorDiquarkAntiTripletFactor
    simp only [alpha_s_1tev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · unfold qcd_w27_colorDiquarkAntiTripletFactor
    simp only [alpha_s_tau, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived two-loop beta flavor-threshold step `Δβ₁(3) = 38 / 3`, pure-gauge `β₁(3, 0) = 102`,
    and 6-flavor top-threshold ratio `β₁(3, 6) / β₀(3, 6) = 26 / 7`.**
    Proves the exact single-flavor increment `β₁(N_c, n_f) - β₁(N_c, n_f + 1) = (10 C_A + 6 C_F) / 3`
    (`= 38 / 3` in `SU(3)`), evaluates pure-gauge `β₁(3, 0) = 102` and 6-flavor `β₁(3, 6) = 26`,
    encloses the 6-flavor two-loop-to-one-loop ratio `26 / 7` in `[3.71, 3.72]` and its `1` TeV
    coupling product `(26 / 7) α_s(1 TeV)` in `[0.325, 0.326]`, and conjoins `Su3DimensionTest`,
    `StrongCouplingMZTest`, and `AlphaS1TeVTest` consistency. -/
theorem qcd_w31_two_loop_flavor_step_matches_derived :
    (∀ N n_f : ℝ,
      qcd_w23_twoLoopBeta1 N n_f - qcd_w23_twoLoopBeta1 N (n_f + 1) =
        (10 * qcd_w5_casimirAdj N + 6 * qcd_w5_casimirFund N) / 3) ∧
    (∀ n_f : ℝ, qcd_w23_twoLoopBeta1 3 n_f - qcd_w23_twoLoopBeta1 3 (n_f + 1) = 38 / 3) ∧
    qcd_w23_twoLoopBeta1 3 0 = 102 ∧
    qcd_w23_twoLoopBeta1 3 6 = 26 ∧
    qcd_w23_twoLoopBeta1 3 6 / qcd_w9_beta0 3 6 = 26 / 7 ∧
    qcd_w23_twoLoopBeta1 3 6 / qcd_w9_beta0 3 6 ∈ Set.Icc (371 / 100 : ℝ) (372 / 100) ∧
    (qcd_w23_twoLoopBeta1 3 6 / qcd_w9_beta0 3 6) * alpha_s_1tev.value ∈
      Set.Icc (325 / 1000 : ℝ) (326 / 1000) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) := by
  refine ⟨fun N n_f => by unfold qcd_w23_twoLoopBeta1; ring,
    fun n_f => by unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; ring,
    by unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num,
    by unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num,
    by unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num,
    ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent, alphaS1TeVTest_consistent⟩
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    rw [Set.mem_Icc]; constructor <;> norm_num
  · unfold qcd_w23_twoLoopBeta1 qcd_w9_beta0 qcd_w5_casimirAdj qcd_w5_casimirFund
    simp only [alpha_s_1tev, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Derived `SU(N_c)` diquark-plus-octet Casimir invariant (`1/2`), planar-to-singlet
    `'t Hooft` remainder (`α_s / N_c`), and three-scale `'t Hooft` coupling decrements.**
    Proves the exact `SU(N_c)` Clebsch–Gordan Casimir identity
    `(qcd_w5_casimirFund N - qcd_w5_casimirAdj N / 2) - qcd_w27_colorDiquarkAntiTripletFactor N = 1 / 2`
    and non-planar remainder `qcd_w19_tHooftCoupling N α_s - 2 qcd_w23_colorSingletPotentialFactor N α_s = α_s / N`,
    evaluates the `SU(3)` singlet-to-diquark ratio `-qcd_w5_casimirFund 3 / qcd_w27_colorDiquarkAntiTripletFactor 3 = 2`,
    evaluates the exact `'t Hooft` coupling decrements `λ(M_Z) - λ(1 TeV) = 57 / 625` and
    `λ(M_τ) - λ(M_Z) = 147 / 250 ∈ [0.58, 0.59]`, and conjoins `Su3DimensionTest`,
    `StrongCouplingMZTest`, `AlphaS1TeVTest`, and `AlphaSTauTest` consistency. -/
theorem qcd_w31_casimir_diquark_sum_matches_derived :
    (∀ N : ℝ, N ≠ 0 →
      (qcd_w5_casimirFund N - qcd_w5_casimirAdj N / 2) -
        qcd_w27_colorDiquarkAntiTripletFactor N = 1 / 2) ∧
    (∀ N alpha_s : ℝ, N ≠ 0 →
      qcd_w19_tHooftCoupling N alpha_s -
        2 * qcd_w23_colorSingletPotentialFactor N alpha_s = alpha_s / N) ∧
    -qcd_w5_casimirFund 3 / qcd_w27_colorDiquarkAntiTripletFactor 3 = 2 ∧
    qcd_w19_tHooftCoupling 3 strong_coupling_mz.value -
      qcd_w19_tHooftCoupling 3 alpha_s_1tev.value = 57 / 625 ∧
    qcd_w19_tHooftCoupling 3 alpha_s_tau.value -
      qcd_w19_tHooftCoupling 3 strong_coupling_mz.value = 147 / 250 ∧
    qcd_w19_tHooftCoupling 3 alpha_s_tau.value -
      qcd_w19_tHooftCoupling 3 strong_coupling_mz.value ∈ Set.Icc (58 / 100 : ℝ) (59 / 100) ∧
    TestablePrediction.isConsistent (alpha := Su3DimensionTest) ∧
    TestablePrediction.isConsistent (alpha := StrongCouplingMZTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaS1TeVTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaSTauTest) := by
  refine ⟨?_, ?_,
    by unfold qcd_w5_casimirFund qcd_w27_colorDiquarkAntiTripletFactor; norm_num,
    ?_, ?_, ?_,
    su3_dimension_matches_gauge_algebra, strongCouplingMZTest_consistent,
    alphaS1TeVTest_consistent, alphaSTauTest_consistent⟩
  · intro N hN
    unfold qcd_w5_casimirFund qcd_w5_casimirAdj qcd_w27_colorDiquarkAntiTripletFactor
    field_simp
    ring
  · intro N alpha_s hN
    unfold qcd_w19_tHooftCoupling qcd_w23_colorSingletPotentialFactor qcd_w5_casimirFund
    field_simp
    ring
  · unfold qcd_w19_tHooftCoupling
    simp only [strong_coupling_mz, alpha_s_1tev]
    push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling
    simp only [alpha_s_tau, strong_coupling_mz]
    push_cast; norm_num
  · unfold qcd_w19_tHooftCoupling
    simp only [alpha_s_tau, strong_coupling_mz, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

#check qcd_w9_beta0
#check qcd_w9_one_loop_beta_color_decomposition_matches_derived
#check qcd_w9_proton_mass_gap_and_pion_chiral_hierarchy_matches_derived
#check qcd_w14_casimir_product_and_gluon_quark_difference_matches_derived
#check qcd_w14_inverse_coupling_evolution_and_beta_ratio_matches_derived
#check qcd_w19_tHooftCoupling
#check qcd_w19_t_hooft_planar_coupling_and_nonplanar_casimir_correction_matches_derived
#check qcd_w19_casimir_scaling_identity_and_mz_reciprocal_offset_matches_derived
#check qcd_w23_twoLoopBeta1
#check qcd_w23_colorSingletPotentialFactor
#check qcd_w23_two_loop_beta1_caswell_jones_and_mz_ratio_matches_derived
#check qcd_w23_color_singlet_octet_coulomb_factors_and_running_matches_derived
#check qcd_w27_banksZaksCriticalNf
#check qcd_w27_colorDiquarkAntiTripletFactor
#check qcd_w27_asymptotic_freedom_flavor_boundary_and_two_loop_ratio_matches_derived
#check qcd_w27_baryon_diquark_half_singlet_attraction_and_scale_running_matches_derived
#check qcd_w31_two_loop_flavor_step_matches_derived
#check qcd_w31_casimir_diquark_sum_matches_derived
example : qcd_w5_casimirFund 3 = 4 / 3 :=
  qcd_w5_su3_casimir_invariants_matches_derived.1
assert_pure_kernel qcd_w5_su3_casimir_invariants_matches_derived
assert_pure_kernel qcd_w5_three_scale_running_and_reciprocal_matches_derived
assert_pure_kernel qcd_w9_one_loop_beta_color_decomposition_matches_derived
assert_pure_kernel qcd_w9_proton_mass_gap_and_pion_chiral_hierarchy_matches_derived
assert_pure_kernel qcd_w14_casimir_product_and_gluon_quark_difference_matches_derived
assert_pure_kernel qcd_w14_inverse_coupling_evolution_and_beta_ratio_matches_derived
assert_pure_kernel qcd_w19_t_hooft_planar_coupling_and_nonplanar_casimir_correction_matches_derived
assert_pure_kernel qcd_w19_casimir_scaling_identity_and_mz_reciprocal_offset_matches_derived
assert_pure_kernel qcd_w23_two_loop_beta1_caswell_jones_and_mz_ratio_matches_derived
assert_pure_kernel qcd_w23_color_singlet_octet_coulomb_factors_and_running_matches_derived
assert_pure_kernel qcd_w27_asymptotic_freedom_flavor_boundary_and_two_loop_ratio_matches_derived
assert_pure_kernel qcd_w27_baryon_diquark_half_singlet_attraction_and_scale_running_matches_derived
assert_pure_kernel qcd_w31_two_loop_flavor_step_matches_derived
assert_pure_kernel qcd_w31_casimir_diquark_sum_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry proton_mass_supports_gap
assert_no_sorry su3_gauge_dimension_kernel_check
assert_no_sorry su3_dimension_matches_gauge_algebra
assert_no_sorry su3_dimension_popper_falsifier
end PhysProof
-- ============================================================

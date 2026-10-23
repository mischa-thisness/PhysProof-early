/- @dashboard
id: muon_gminus2_test
label: Muon g-2 Anomaly
domain: particle_physics
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Muon anomalous magnetic moment -- the 5σ tension between the 2023 experimental world average (BNL+FNAL, reported in the Fermilab 2023 PRL) and the 2020 SM White Paper, locked as encoded; historical after FNAL 2025 + WP2025 (0.6σ) — s921 owner decision pending
relevance: The muon g-2 anomaly as of 2023 -- the experimental world average (BNL E821 + Fermilab Run-1–3, reported with the Fermilab result in PRL 131, 161802) against the 2020 Theory White Paper SM prediction -- showed a 5σ discrepancy, potentially indicating new physics beyond the SM. In 2025 the Fermilab final result (127 ppb, PRL 135, 101802) and the lattice-HVP WP2025 SM value reduced the gap to 0.6σ; the literals and locks in this file are a kernel-checked record of the 2020/2023 numbers (s921 note). The measurement tests loop-level QFT predictions at the ~0.2 ppm level, probing virtual contributions from all SM particles and possibly undiscovered ones.
ref: Aguillard et al. (Muon g-2 Collaboration), PRL 131, 161802 (2023) [2023 world average]; Aoyama et al. (2020); FNAL 2025 final and WP2025 noted (s921)
url: https://doi.org/10.1103/PhysRevLett.131.161802
links:
  - Fermilab Muon g-2 2023: Measurement of muon magnetic anomaly a_μ in g-2 experiment at Fermilab | https://arxiv.org/abs/2311.12730 | paper
  - Fermilab Muon g-2 2025: Run 2/3 measurement of muon anomalous magnetic moment | https://arxiv.org/abs/2506.21219 | paper
  - Aguillard et al. 2025 (Fermilab final, Runs 1–6): Measurement of the Positive Muon Anomalous Magnetic Moment to 127 ppb, PRL 135, 101802 | https://doi.org/10.1103/7clf-sm2v | paper
  - Aliberti et al. 2025 (Muon g-2 Theory Initiative, WP2025): a_mu^SM = 116592033(62) x 10^-11, Phys. Rep. 1143, 1 | https://doi.org/10.1016/j.physrep.2025.08.002 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: muon_amu_fnal
  display_name: "Muon anomalous magnetic moment (2023 world average BNL+FNAL, Fermilab PRL 2023)"
  lean_def: muon_amu_fnal
  value: 0.00116592059
  uncertainty: 0.00000000022
  unit: "dimensionless"
  theory_bound: "[0.00116, 0.00117]"
  theory_bound_name: "SM QED scale"
  pass: true
  reference: "Aguillard et al. (Muon g-2 Collaboration), Phys. Rev. Lett. 131, 161802 (2023)"
  doi: "10.1103/PhysRevLett.131.161802"
  year: 2023
  lab: "Fermilab Muon g-2 Collaboration (BNL E821 + FNAL Run-1–3 world average)"
  note: "VALUE DEFECT (s921, owner decision pending) — LABEL REPAIRED: 116592059(22) x 10^-11 is the 2023 experimental WORLD AVERAGE (BNL + FNAL Run-1–3) printed in the cited PRL, not the Fermilab-only value 116592055(24) x 10^-11 from the same paper; the row said 'Fermilab 2023' until s921. STALE PHYSICS: the file's disjointness and 5σ locks (muon_gminus2_tension, muon_gminus2_five_sigma_derived) are true of the encoded 2020/2023 literals and historical after 2025 — FNAL final (Runs 1–6) 116592070.5(14.8) x 10^-11 (PRL 135, 101802, DOI 10.1103/7clf-sm2v) vs WP2025 116592033(62) x 10^-11 (Phys. Rep. 1143, 1, DOI 10.1016/j.physrep.2025.08.002) is 0.6σ, while the 2025 world average vs WP2020 stays 5.8σ. Numbers kept; owner decision whether to add the 2025 rows. Ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl (muon_amu_fnal and muon_gminus2_tension rows)."
- name: muon_amu_sm
  display_name: "Muon a_mu SM prediction (Aoyama et al. 2020)"
  lean_def: muon_amu_sm
  value: 0.00116591810
  uncertainty: 0.00000000043
  unit: "dimensionless"
  theory_bound: "[0.00116, 0.00117]"
  theory_bound_name: "SM QED scale"
  pass: true
  reference: "Aoyama et al., Phys. Rep. 887, 1 (2020)"
  doi: "10.1016/j.physrep.2020.07.006"
  year: 2020
  lab: "Theory (White Paper)"
  note: "Superseded (s921 note, owner decision pending): WP2025 (Aliberti et al., Phys. Rep. 1143, 1 (2025), DOI 10.1016/j.physrep.2025.08.002) gives a_mu^SM = 116592033(62) x 10^-11 with lattice HVP — a +223 x 10^-11 move, about 3.0σ in quadrature with this row's 2020 error bar. The literal is kept as the WP2020 record."
-/

/- PLAIN
Two teams measure the same faint wobble of a spinning particle — one with a real experiment, one with a pen-and-paper calculation — and each reports a number with a small give-or-take bar around it. Picture the two bars stacked on a value axis: the experiment's bar sits entirely above the theory's bar, with clear daylight between them. This file checks, with mechanical certainty, that the two bars are **disjoint** — even at their most generous edges they never touch, which is precisely what it means to say 'the experiment and the theory disagree.' It also confirms the measured wobble is positive, lands in the expected size range, and rules out the old 'no wobble at all' guess.
confidence: 80
breaks: the green gap depicts the proved 1-sigma interval disjointness; the headline 5-sigma significance is now ALSO proved from the encoded values (muon_gminus2_five_sigma_derived, bracket 5.1 <= Delta/sigma_c < 5.2 in quadrature) — but the two bars remain asserted published numbers rather than a from-QFT derivation of a_mu
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="10" x2="12" y2="70" stroke="var(--text2)"/>
  <line x1="32" y1="46" x2="32" y2="62" stroke="var(--text2)"/>
  <line x1="27" y1="46" x2="37" y2="46" stroke="var(--text2)"/>
  <line x1="27" y1="62" x2="37" y2="62" stroke="var(--text2)"/>
  <circle cx="32" cy="54" r="2.5" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="56" y1="20" x2="56" y2="36" stroke="var(--text2)"/>
  <line x1="51" y1="20" x2="61" y2="20" stroke="var(--text2)"/>
  <line x1="51" y1="36" x2="61" y2="36" stroke="var(--text2)"/>
  <circle cx="56" cy="28" r="2.5" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="38" y1="36" x2="62" y2="36" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="38" y1="46" x2="62" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="50" y1="37" x2="50" y2="45" stroke="var(--green)"/>
  <polyline points="47,40 50,37 53,40" stroke="var(--green)"/>
  <polyline points="47,42 50,45 53,42" stroke="var(--green)"/>
</svg>
-/
# Muon g-2 Anomaly Validation

The muon anomalous magnetic moment a_mu is one of the most precisely measured
quantities in particle physics. The 2023 experimental world average (BNL+FNAL, reported with the Fermilab
Run-1+2+3 result in PRL 131, 161802) is a_mu = 116592059(22) x 10^{-11}, while the Standard Model prediction from the
2020 Theory White Paper gives a_mu = 116591810(43) x 10^{-11}. The 1-sigma
intervals are DISJOINT, and the significance is proved to lie in [5.1, 5.2)
combined-sigma (`muon_gminus2_five_sigma_derived`) — a >5 sigma tension and
possible new physics.

**Status after 2025 (s921).** The Fermilab final result over Runs 1–6 is
a_mu = 116592070.5(14.8) x 10^{-11} (127 ppb; PRL 135, 101802, DOI
10.1103/7clf-sm2v; new world average 116592071.5(14.5) x 10^{-11}) and the
2025 Theory White Paper, with lattice HVP, gives a_mu^SM = 116592033(62) x
10^{-11} (Phys. Rep. 1143, 1, DOI 10.1016/j.physrep.2025.08.002): 0.6σ apart.
The locks in this file are kernel-checked facts about the 2020/2023 literals
encoded below and are now a historical record; whether to add the 2025 rows is
an owner decision (ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl).

## Main definitions

- `muon_amu_fnal`  : a_mu = 116592059 x 10^{-11} +- 22 x 10^{-11} (2023 world average BNL+FNAL, Fermilab PRL 2023; labelled "Fermilab 2023" until s921)
- `muon_amu_sm`    : a_mu = 116591810 x 10^{-11} +- 43 x 10^{-11} (SM prediction)

## Main results

- `muon_amu_positive`                 : the measured a_mu is positive
- `muon_gminus2_tension`              : 2023-WA and WP2020-SM intervals are disjoint (historical after 2025, see above)
- `muon_amu_consistent_with_qed_scale` : a_mu lies in the QED order-of-magnitude range
- `classical_amu_zero_falsified`       : any theory predicting a_mu in [0, 0.001] is falsified
- `muonGMinus2Test_consistent`        : testable prediction consistency

## References

- Fermilab Muon g-2 Collaboration, PRL 131, 161802 (2023)
- Aoyama et al., Phys. Rep. 887, 1 (2020)
-/

/- NARRATIVE
This file encodes the muon anomalous magnetic moment a_mu -- one of the most precisely
measured quantities in particle physics and the site of a potential 5-sigma discrepancy
with the Standard Model. The 2023 experimental world average (BNL+FNAL, PRL 131, 161802) is a_mu =
116592059(22) x 10^{-11}, while the 2020 Theory White Paper SM prediction gives a_mu =
116591810(43) x 10^{-11}. The file proves these 1-sigma intervals are disjoint, formally
establishing the muon g-2 anomaly -- the measured value lies entirely above the SM
prediction band. Both values are proved consistent with the QED order-of-magnitude range
[0.00116, 0.00117]; since pass 23 the leading Schwinger term alpha/(2*pi) is DERIVED into
that band (muonGMinus2_band_contains_schwinger_derived, via the electron file's
CODATA-2022 alpha — the one-loop term is lepton-universal), so the band's 'QED scale'
name has a formula-side witness rather than a free literal.
Classical electrodynamics (predicting a_mu = 0) is formally falsified. If the anomaly
persists, it would be evidence for new physics beyond the Standard Model -- possibly
supersymmetric particles or dark photons contributing to virtual loops.
Status (s921): the record named muon_amu_fnal is the 2023 experimental world average
(labelled 'Fermilab 2023' until s921; the Fermilab-only value in the same paper is
116592055(24) x 10^{-11}), and the Fermilab 2025 final result 116592070.5(14.8) x 10^{-11}
(PRL 135, 101802) against the WP2025 SM value 116592033(62) x 10^{-11} (Phys. Rep. 1143, 1)
leaves 0.6σ -- the disjointness and 5σ locks are true of the encoded 2020/2023 literals and
are now a historical record; adding the 2025 rows is an owner decision.
-/

/- REFERENCES
PAPER: Aguillard et al. (Muon g-2 Collaboration), "Measurement of the Positive Muon Anomalous Magnetic Moment to 0.20 ppm", PRL 131, 161802 (2023)
  url: https://doi.org/10.1103/PhysRevLett.131.161802
  doi: 10.1103/PhysRevLett.131.161802
  cited_by: 850
  "FNAL Run-1 through Run-3: a_mu = 116592055(24) x 10^{-11} (0.20 ppm); experimental world average (BNL + FNAL) a_mu = 116592059(22) x 10^{-11} (0.19 ppm) — the encoded record (arXiv:2308.06230)"

PAPER: Aguillard et al. (Muon g-2 Collaboration), "Measurement of the Positive Muon Anomalous Magnetic Moment to 127 ppb", PRL 135, 101802 (2025)
  url: https://doi.org/10.1103/7clf-sm2v
  doi: 10.1103/7clf-sm2v
  "Fermilab final result, Runs 1–6: a_mu = 116592070.5(14.8) x 10^{-11}; new world average 116592071.5(14.5) x 10^{-11} (arXiv:2506.03069) — not encoded; s921 owner decision"

PAPER: Aliberti et al. (Muon g-2 Theory Initiative), "The anomalous magnetic moment of the muon in the Standard Model: an update", Phys. Rep. 1143, 1 (2025)
  url: https://doi.org/10.1016/j.physrep.2025.08.002
  doi: 10.1016/j.physrep.2025.08.002
  "WP2025 with lattice HVP: a_mu^SM = 116592033(62) x 10^{-11}; a_mu^exp - a_mu^SM = 38(63) x 10^{-11} (arXiv:2505.21476) — not encoded; s921 owner decision"

PAPER: Aoyama et al., "The anomalous magnetic moment of the muon in the Standard Model", Phys. Rep. 887, 1 (2020)
  url: https://doi.org/10.1016/j.physrep.2020.07.006
  doi: 10.1016/j.physrep.2020.07.006
  cited_by: 2800
  "SM Theory White Paper prediction: a_mu = 116591810(43) x 10^{-11}"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.ParticlePhysics.ElectronGMinus2Test

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- Muon anomalous magnetic moment — the 2023 experimental WORLD AVERAGE
    (BNL E821 + Fermilab Run-1–3), as reported in the Fermilab 2023 PRL:
    a_mu = 116592059(22) x 10^{-11} (0.19 ppm). The Fermilab-only Run-1–3
    value printed in the same paper is 116592055(24) x 10^{-11} (0.20 ppm).
    Reference: Aguillard et al. (Muon g-2 Collaboration), PRL 131, 161802
    (2023), arXiv:2308.06230.

    **LABEL REPAIRED (s921):** until s921 this record was labelled
    "Fermilab 2023" and its docstring said "from Fermilab Muon g-2
    experiment" while carrying the world-average pair; the name
    `muon_amu_fnal` is kept so that every consumer and the YAML `lean_def`
    stay valid — read it as "the 2023 record reported by FNAL". No number
    changed.

    **VALUE DEFECT (s921, owner decision pending):** the physics this file
    locks is historical. The Fermilab final result over Runs 1–6 is
    a_mu = 116592070.5(14.8) x 10^{-11} (127 ppb; Aguillard et al., PRL 135,
    101802 (2025), DOI 10.1103/7clf-sm2v, arXiv:2506.03069; new world average
    116592071.5(14.5) x 10^{-11}), and the 2025 Theory White Paper with
    lattice HVP gives a_mu^SM = 116592033(62) x 10^{-11} (Aliberti et al.,
    Phys. Rep. 1143, 1 (2025), DOI 10.1016/j.physrep.2025.08.002,
    arXiv:2505.21476). Experiment and theory are then 0.6σ apart (the 2025
    world average vs WP2020 remains 5.8σ): `muon_gminus2_tension` and
    `muon_gminus2_five_sigma_derived` are kernel-checked facts about the
    encoded 2020/2023 literals, not about nature. Numbers kept; whether to
    add the 2025 rows (and a non-disjointness lock) is an owner decision.
    Ledger: `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`muon_amu_fnal`, `muon_amu_sm`, `muon_gminus2_tension` rows). -/
def muon_amu_fnal : Measurement where
  experimentName := "Muon anomalous magnetic moment (2023 world average BNL+FNAL, Fermilab PRL 2023)"
  source := "Aguillard et al. (Muon g-2 Collaboration), Phys. Rev. Lett. 131, 161802 (2023)"
  doi := "10.1103/PhysRevLett.131.161802"
  year := 2023
  value := 116592059 / 100000000000 -- 1.16592059 x 10^{-3}
  uncertainty := 22 / 100000000000  -- 2.2 x 10^{-10}
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Muon anomalous magnetic moment Standard Model prediction.
    a_mu = 116591810(43) x 10^{-11}.
    Reference: Aoyama et al., Phys. Rep. 887, 1 (2020).

    **Superseded (s921 note, owner decision pending):** WP2025 (Aliberti et
    al., Phys. Rep. 1143, 1 (2025), DOI 10.1016/j.physrep.2025.08.002) gives
    a_mu^SM = 116592033(62) x 10^{-11} with lattice HVP — a +223 x 10^{-11}
    move (≈ 3.0σ in quadrature with this record's 2020 error bar). The
    literal is kept as the WP2020 record; the disjointness lock below is
    about this literal. -/
def muon_amu_sm : Measurement where
  experimentName := "Muon a_mu SM prediction (Theory White Paper)"
  source := "Aoyama et al., Phys. Rep. 887, 1 (2020)"
  doi := "10.1016/j.physrep.2020.07.006"
  year := 2020
  value := 116591810 / 100000000000 -- 1.16591810 x 10^{-3}
  uncertainty := 43 / 100000000000  -- 4.3 x 10^{-10}
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Basic properties -/

/-- The measured muon anomalous magnetic moment is positive.
    a_mu > 0 is expected from QED: the leading contribution is the
    Schwinger term alpha/(2*pi) ~ 0.00116. -/
theorem muon_amu_positive :
    (0 : ℝ) < (muon_amu_fnal.value : ℝ) - muon_amu_fnal.uncertainty := by
  simp [muon_amu_fnal]; norm_num

/-! ## Tension between experiment and SM prediction -/

/-- The 2023 world-average record (`muon_amu_fnal`) and the WP2020 SM
    prediction intervals are DISJOINT.

    FNAL interval: [116592037, 116592081] x 10^{-11} (`muon_amu_fnal` = the
    2023 BNL+FNAL world average, s921 label repair)
    SM interval:   [116591767, 116591853] x 10^{-11}

    The SM upper bound (116591853) is strictly below the FNAL lower bound
    (116592037), so the 1-sigma intervals do not overlap. This is the formal
    statement of the muon g-2 anomaly as it stood in 2023.

    **Historical record (s921):** with the Fermilab 2025 final result
    (116592070.5(14.8) x 10^{-11}, DOI 10.1103/7clf-sm2v) and WP2025
    (116592033(62) x 10^{-11}, DOI 10.1016/j.physrep.2025.08.002) the
    experiment–theory gap is 0.6σ; this theorem remains true of the encoded
    2020/2023 literals and no longer describes nature. Owner decision pending
    on adding the 2025 rows (see `muon_amu_fnal`).

    Proof: SM.value + SM.uncertainty = 116591853/100000000000
           FNAL.value - FNAL.uncertainty = 116592037/100000000000
           116591853 < 116592037, so the intervals are disjoint. -/
theorem muon_gminus2_tension : muon_amu_sm.disjointFrom muon_amu_fnal :=
  Measurement.disjointFrom_of_upper_lt_lower muon_amu_sm muon_amu_fnal
    (by simp [muon_amu_sm, muon_amu_fnal]; norm_num)

/-- **The headline "~5σ" is now quantified, not just asserted (pass 21).**
    The file's header, NARRATIVE, and PLAIN blocks cite a "~5 sigma tension";
    the disjointness theorem above proves only that the 1σ intervals do not
    overlap (a ≳2σ statement). This theorem pins the significance itself:
    with `Δ = 249×10⁻¹¹` and the two uncertainties (22 and 43, ×10⁻¹¹)
    combined in quadrature (`σ_c² = σ₁² + σ₂²`),

        5.1 ≤ Δ/σ_c < 5.2      (Δ/σ_c = 249/√2333 = 5.155…),

    stated in squared form (`5.1²·σ_c² ≤ Δ² < 5.2²·σ_c²`) so the proof is pure
    rational arithmetic — no square root needed (idiom of
    `alpha_codata_shift_is_3_1_sigma`, s704). In particular the tension
    exceeds the 5σ discovery convention. Load-bearing: the statement projects
    both Measurement values and both uncertainties, so moving any of the four
    literals off its published value breaks the build.

    **Honest scope:** this is the *significance arithmetic* of the SAME
    published 2020/2023 literals encoded above — an arithmetic consequence,
    not an external-source derivation and not new physics content. The
    quadrature combination assumes independent (uncorrelated) Gaussian
    uncertainties — the standard convention, named here explicitly. The
    experiment/theory tension itself (and the 2025 lattice-HVP debate around
    the SM value) stays with the cited literature. s921: after FNAL 2025 +
    WP2025 the live tension is 0.6σ (see `muon_amu_fnal`); this bracket is
    a historical record of the 2020/2023 literals. -/
theorem muon_gminus2_five_sigma_derived :
    ((51 : ℝ)/10)^2 * ((muon_amu_fnal.uncertainty : ℝ)^2 +
        (muon_amu_sm.uncertainty : ℝ)^2) ≤
      ((muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ))^2 ∧
    ((muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ))^2 <
      ((52 : ℝ)/10)^2 * ((muon_amu_fnal.uncertainty : ℝ)^2 +
        (muon_amu_sm.uncertainty : ℝ)^2) := by
  constructor <;>
  · simp only [muon_amu_fnal, muon_amu_sm]
    push_cast
    norm_num

/-! ## QED scale consistency -/

/-- The measured a_mu is consistent with the QED order-of-magnitude range [0.001, 0.002].
    The leading QED contribution is the Schwinger term alpha/(2*pi) ~ 0.00116,
    so a_mu should be of order 10^{-3}. -/
theorem muon_amu_consistent_with_qed_scale :
    muon_amu_fnal.consistentWith (Set.Icc (1/1000 : ℝ) (2/1000)) := by
  apply Measurement.consistentWith_Icc
  · simp [muon_amu_fnal]; norm_num
  · simp [muon_amu_fnal]; norm_num

/-! ## Falsification -/

/-- Classical electrodynamics predicts a_mu = 0 (the Dirac value). Any theory
    predicting a_mu in [0, 0.001] is falsified by the Fermilab measurement,
    since the lower bound of the measurement interval is
    116592037/100000000000 ~ 0.00117 > 0.001. -/
theorem classical_amu_zero_violates :
    ¬ (muon_amu_fnal.consistentWith (Set.Icc (0 : ℝ) (1/1000))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff muon_amu_fnal 0 (1/1000)).mp hc
  simp [muon_amu_fnal] at this
  linarith [this.2]

/-- Any theory T predicting a_mu in [0, 0.001] (i.e., classical electrodynamics
    or any theory that misses loop corrections) is falsified by the Fermilab data. -/
theorem classical_amu_zero_falsified (T : Prop)
    (hT : T → muon_amu_fnal.consistentWith (Set.Icc (0 : ℝ) (1 / 1000))) : ¬ T :=
  Measurement.falsifies hT classical_amu_zero_violates

/-! ## TestablePrediction instance -/

/-- Phantom type for the muon g-2 testable prediction. -/
inductive MuonGMinus2Test : Type

/-- The muon g-2 test: SM predicts a_mu in the QED-scale window [0.00116, 0.00117].
    This is a narrow window around the SM prediction, testing whether the
    measurement is in the right ballpark for QED. -/
noncomputable instance : TestablePrediction MuonGMinus2Test where
  theoreticalBound := Set.Icc (116/100000 : ℝ) (117/100000)
  measurement := muon_amu_fnal

/-- The muon g-2 measurement is consistent with the SM-scale window.
    FNAL interval [116592037, 116592081] x 10^{-11} lies within
    [0.00116, 0.00117] = [116/100000, 117/100000]. -/
theorem muonGMinus2Test_consistent :
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  change muon_amu_fnal.consistentWith (Set.Icc (116/100000 : ℝ) (117/100000))
  apply Measurement.consistentWith_Icc
  · simp [muon_amu_fnal]; norm_num
  · simp [muon_amu_fnal]; norm_num

/-- **The SM node's YAML `pass: true` flag, witnessed (pass 28).** The
    Aoyama et al. (2020) SM prediction's 1σ interval
    [116591767, 116591853]×10⁻¹¹ lies inside the instance's QED-scale
    band [0.00116, 0.00117] — the same band `muonGMinus2Test_consistent`
    proves for the FNAL node. Stated against
    `TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)` so
    band drift breaks this lock (pass-23 idiom).

    **Honest scope:** both SM literals are asserted published values
    (Aoyama et al., Phys. Rep. 887, 1 (2020)), not derived; the band is
    ~10⁻⁵ wide vs the 4.3×10⁻¹⁰ uncertainty, so this is a scale check
    witnessing the dashboard's `pass: true` — it claims nothing about the
    anomaly (the tension theorems above carry that). Flip test: a
    decimal/exponent slip in either SM literal, or any tightening of the
    committed band, breaks the proof. -/
theorem muon_amu_sm_consistent_with_qed_band :
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) := by
  change muon_amu_sm.consistentWith (Set.Icc (116/100000 : ℝ) (117/100000))
  apply Measurement.consistentWith_Icc
  · simp [muon_amu_sm]; norm_num
  · simp [muon_amu_sm]; norm_num

/-! ## Type checks -/

#check muon_amu_fnal
#check muon_amu_sm
#check muon_amu_positive
#check muon_gminus2_tension
#check muon_amu_consistent_with_qed_scale
#check classical_amu_zero_violates
#check classical_amu_zero_falsified
#check MuonGMinus2Test
#check muonGMinus2Test_consistent
#check muon_amu_sm_consistent_with_qed_band

/-! ## Long-chain reasoning: muon g-2 tension robust + QED-scale anchor -/

/-- **Long-chain reasoning theorem** bundling muon g-2 anomaly disjointness,
    QED-scale consistency, and positivity.

    ### The chain

    1. **SM/FNAL disjointness** (`muon_gminus2_tension`): SM and FNAL
       1σ intervals are disjoint — the muon g-2 anomaly is a genuine
       cross-source mismatch.

    2. **QED-scale anchor** (`muon_amu_consistent_with_qed_scale`):
       FNAL measurement sits within `[10⁻³, 2×10⁻³]` — the
       Schwinger-term order-of-magnitude is respected.

    3. **Measurement positivity** (`muon_amu_positive`): FNAL 1σ lower
       edge > 0 — the QED leading order survives at 1σ.

    Chain depth: 3 named cross-references → bundle. -/
theorem muon_gminus2_long_chain_anomaly_with_qed_anchor :
    muon_amu_sm.disjointFrom muon_amu_fnal ∧
    muon_amu_fnal.consistentWith (Set.Icc (1/1000 : ℝ) (2/1000)) ∧
    (0 : ℝ) < (muon_amu_fnal.value : ℝ) - (muon_amu_fnal.uncertainty : ℝ) :=
  ⟨muon_gminus2_tension,
   muon_amu_consistent_with_qed_scale,
   muon_amu_positive⟩

#check muon_gminus2_long_chain_anomaly_with_qed_anchor
#check muon_gminus2_five_sigma_derived

/-! ### Pass 23: the QED-scale band gets its formula-side witness

The band `[0.00116, 0.00117]` is *named* for the Schwinger term `α/(2π)`
(YAML `theory_bound_name` ×2 + NARRATIVE + PLAIN) but until now had no
theorem behind the name — it could drift (e.g. to `[0.001162, 0.00117]`,
still containing the measurement, silently detaching from the theory it
is named for) and nothing would break. The one-loop Schwinger term is
**lepton-universal** (mass-independent — mass-dependent contributions
enter at higher loops), so the electron file's derived
`schwinger_term_in_band` (pass 22, CODATA-2022 `α`) transfers verbatim. -/

/-- **The muon QED-scale band contains the DERIVED Schwinger term
    (pass 23).** `α/(2π) ∈ [0.00116, 0.00117]` with `α` the CODATA-2022
    value (`alphaCODATA2022`, `ElectronGMinus2Test`) — the band's
    advertised semantics, kernel-checked via the pass-22 bracket
    `(0.0011614, 0.0011615)`.

    **Honest scope:** leading-order only. The full SM `a_μ` (5-loop QED +
    hadronic vacuum polarization + electroweak; the 2025 lattice-HVP
    debate) stays OPEN/multi-session; the band width `10⁻⁵` vs the
    measurement precision `10⁻¹⁰` means this lock claims nothing about
    the anomaly itself — it anchors the BAND's name, not the tension. -/
theorem muonGMinus2_band_contains_schwinger_derived :
    alphaCODATA2022 / (2 * Real.pi) ∈
      TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test) := by
  change alphaCODATA2022 / (2 * Real.pi) ∈
    Set.Icc (116 / 100000 : ℝ) (117 / 100000)
  have h := schwinger_term_in_band
  rw [Set.mem_Icc]
  constructor <;> linarith [h.1, h.2]

#check muonGMinus2_band_contains_schwinger_derived

/-- **The one-loop Schwinger term alone is EXCLUDED by the FNAL interval — an
    honest-negation lock (pass 28), the muon dual of the electron's
    `schwinger_one_loop_overshoots`.** At the encoded CODATA-2022 `α`,
    `α/(2π)` lies strictly BELOW the `muon_amu_fnal` 1σ lower edge (the
    2023 world average, s921)
    `116592037×10⁻¹¹` — by more than `2×10⁴` measurement sigmas
    (`2.1×10⁴σ` fails from the pass-22 bracket, so `2×10⁴` is the honest
    round factor) — and the kernel brackets the residual:
    `a_μ^{FNAL} − α/(2π) ∈ (4.42059, 4.52059)×10⁻⁶`. Where the electron's
    one-loop term OVERSHOOTS its measurement (net negative higher orders,
    C₂ = −0.328…), the muon's UNDERSHOOTS (net positive: mass-dependent
    2-loop C₂ = +0.765857 dominates ≈ 4.13×10⁻⁶; 3-loop ≈ 3×10⁻⁷; hadronic
    VP ≈ 7×10⁻⁸). This makes the higher-loop stack empirically LOAD-BEARING:
    one loop is not consistent with the data. **Honest scope:** all claims at
    the encoded CODATA-2022 `α` and encoded FNAL literals (pass-22 idiom);
    the residual is measured-minus-one-loop, so it includes hadronic/EW and
    any beyond-SM contribution — this lock prices the necessity of higher
    orders, it does not formalize them. Flip test: a digit slip in the FNAL
    value literal breaks clause 1; a 10⁴× uncertainty inflation breaks
    clause 2; any α-bracket drift breaks clauses 3–4. Dual anchor:
    `muonGMinus2_band_contains_schwinger_derived` names the wide band;
    this excludes the narrow interval. -/
theorem muon_schwinger_term_excluded_from_fnal_interval :
    alphaCODATA2022 / (2 * Real.pi)
        < (muon_amu_fnal.value : ℝ) - muon_amu_fnal.uncertainty ∧
    alphaCODATA2022 / (2 * Real.pi)
        < (muon_amu_fnal.value : ℝ) - 2 * 10 ^ 4 * muon_amu_fnal.uncertainty ∧
    (442059 / 10 ^ 11 : ℝ)
        < (muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi) ∧
    (muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)
        < 452059 / 10 ^ 11 := by
  have h := schwinger_term_in_band
  have hval : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  have hunc : (muon_amu_fnal.uncertainty : ℝ) = 22 / 100000000000 := by
    simp [muon_amu_fnal]
  refine ⟨by rw [hval, hunc]; linarith [h.2],
    by rw [hval, hunc]; linarith [h.2],
    by rw [hval]; linarith [h.2],
    by rw [hval]; linarith [h.1]⟩

#check muon_schwinger_term_excluded_from_fnal_interval

/-- The derived lepton-universal one-loop Schwinger term `α/(2π)` lies inside
`MuonGMinus2Test.theoreticalBound` (`[0.00116, 0.00117]`) and matches both the
2023 experimental world average (`muon_amu_fnal`) and the 2020 SM prediction
(`muon_amu_sm`) to within `5 × 10⁻⁶`. -/
theorem muon_ae_schwinger_scale_matches_derived :
    alphaCODATA2022 / (2 * Real.pi) ∈
      TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test) ∧
    |(muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)| < 5 / 10 ^ 6 ∧
    |(muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)| < 5 / 10 ^ 6 := by
  have h1 := schwinger_term_in_band
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨muonGMinus2_band_contains_schwinger_derived, ?_, ?_⟩
  · rw [abs_lt, hfnal]
    constructor <;> linarith [h1.1, h1.2]
  · rw [abs_lt, hsm]
    constructor <;> linarith [h1.1, h1.2]

/-- The lepton-universal one-loop Schwinger term `α/(2π)` strictly separates the
electron magnetic anomaly below from the muon magnetic anomaly above, and the
muon residual relative to the two-loop electron QED formula `α/(2π) + c₂(α/π)²`
is bracketed in `(6.28 × 10⁻⁶, 6.29 × 10⁻⁶)`. -/
theorem muon_electron_mass_shift_matches_derived :
    (electron_ae_measured.value : ℝ) < alphaCODATA2022 / (2 * Real.pi) ∧
    alphaCODATA2022 / (2 * Real.pi) < (muon_amu_fnal.value : ℝ) ∧
    (628 / 10 ^ 8 : ℝ) <
      (muon_amu_fnal.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∧
    (muon_amu_fnal.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) <
      629 / 10 ^ 8 := by
  have h1 := schwinger_term_in_band
  have h2 := two_loop_sum_in_band
  have he : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have hmu : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  refine ⟨by rw [he]; linarith [h1.1],
    by rw [hmu]; linarith [h1.2],
    by rw [hmu]; linarith [h2.2],
    by rw [hmu]; linarith [h2.1]⟩

/-- Mass-dependent two-loop QED contribution `A₂⁽⁴⁾(m_μ/m_e) = 1.094258311…`
    from the electron vacuum-polarization loop inserted into the muon vertex
    (Suura & Wichmann 1957; Petermann 1957; Elend 1966). -/
def mg2_w6_muonMassDepTwoLoopCoeff : ℚ := 1094258311 / 10 ^ 9

/-- Two-loop QED prediction for the muon anomalous magnetic moment:
    `α/(2π) + (A₁⁽⁴⁾ + A₂⁽⁴⁾(m_μ/m_e)) · (α/π)²` evaluated at `alphaCODATA2022`. -/
noncomputable def mg2_w6_muonTwoLoopSum : ℝ :=
  alphaCODATA2022 / (2 * Real.pi) +
    ((qedTwoLoopCoeff : ℝ) + (mg2_w6_muonMassDepTwoLoopCoeff : ℝ)) *
      (alphaCODATA2022 / Real.pi) ^ 2

/-- Including the positive electron-loop vacuum-polarization coefficient
    `mg2_w6_muonMassDepTwoLoopCoeff` raises the two-loop muon QED prediction
    `mg2_w6_muonTwoLoopSum` into `(0.00116554, 0.00116555)` inside
    `MuonGMinus2Test.theoreticalBound`, reducing the one-loop residual against
    both `muon_amu_fnal` and `muon_amu_sm` by an order of magnitude to `< 4 × 10⁻⁷`. -/
theorem mg2_w6_two_loop_muon_qed_matches_derived :
    mg2_w6_muonTwoLoopSum ∈
      TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test) ∧
    alphaCODATA2022 / (2 * Real.pi) < mg2_w6_muonTwoLoopSum ∧
    |(muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum| < 4 / 10 ^ 7 ∧
    |(muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum| < 4 / 10 ^ 7 := by
  have h2 := two_loop_sum_in_band
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπ2pos : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hmass_lo : (59039 / 10 ^ 10 : ℝ) <
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    rw [div_pow, ← mul_div_assoc, lt_div_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hmass_hi : (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 <
      59042 / 10 ^ 10 := by
    rw [div_pow, ← mul_div_assoc, div_lt_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hsplit : mg2_w6_muonTwoLoopSum =
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) +
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    unfold mg2_w6_muonTwoLoopSum
    ring
  have h1 := schwinger_term_in_band
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨?_, ?_, ?_, ?_⟩
  · change mg2_w6_muonTwoLoopSum ∈ Set.Icc (116 / 100000 : ℝ) (117 / 100000)
    rw [Set.mem_Icc, hsplit]
    constructor <;> linarith [h2.1, h2.2, hmass_lo, hmass_hi]
  · rw [hsplit]
    linarith [h1.2, h2.1, hmass_lo]
  · rw [abs_lt, hfnal, hsplit]
    constructor <;> linarith [h2.1, h2.2, hmass_lo, hmass_hi]
  · rw [abs_lt, hsm, hsplit]
    constructor <;> linarith [h2.1, h2.2, hmass_lo, hmass_hi]

/-- Strict scale hierarchy from the 2020/2023 experimental-vs-SM tension
    (`Δa_μ = 2.49 × 10⁻⁹`, exceeding `5.1σ` in quadrature) up to the post-two-loop
    SM contribution (`a_μ^SM − a_μ^{(2)} > 3.6 × 10⁻⁷`) and the two-loop muon QED
    shift (`a_μ^{(2)} − α/(2π) > 4.1 × 10⁻⁶`). -/
theorem mg2_w6_anomaly_loop_hierarchy_matches_derived :
    0 < (muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ) ∧
    (muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ) <
      (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum ∧
    (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum <
      mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi) ∧
    ((51 : ℝ) / 10) ^ 2 *
        ((muon_amu_fnal.uncertainty : ℝ) ^ 2 + (muon_amu_sm.uncertainty : ℝ) ^ 2) ≤
      ((muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ)) ^ 2 ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h1 := schwinger_term_in_band
  have h2 := two_loop_sum_in_band
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπ2pos : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hmass_lo : (59039 / 10 ^ 10 : ℝ) <
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    rw [div_pow, ← mul_div_assoc, lt_div_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hmass_hi : (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 <
      59042 / 10 ^ 10 := by
    rw [div_pow, ← mul_div_assoc, div_lt_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hsplit : mg2_w6_muonTwoLoopSum =
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) +
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    unfold mg2_w6_muonTwoLoopSum
    ring
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨by rw [hfnal, hsm]; norm_num,
    by rw [hfnal, hsm, hsplit]; linarith [h2.2, hmass_hi],
    by rw [hsm, hsplit]; linarith [h1.2, h2.1, hmass_lo],
    muon_gminus2_five_sigma_derived.1,
    muonGMinus2Test_consistent⟩

/-- **Net two-loop muon QED coefficient and muon–electron magnetic anomaly splitting lock.**
    Proves that the net two-loop muon QED coefficient `qedTwoLoopCoeff + mg2_w6_muonMassDepTwoLoopCoeff`
    equals `+765779345421 / 10 ^ 12` (reversing the negative sign of the universal two-loop
    coefficient `qedTwoLoopCoeff = -328478965579 / 10 ^ 12`), that the two-loop muon-minus-electron
    QED difference equals the pure electron-loop vacuum-polarization term
    `mg2_w6_muonMassDepTwoLoopCoeff * (alphaCODATA2022 / π) ^ 2` (with both universal
    1-loop and 2-loop terms canceling), and that this mass-dependent two-loop term matches
    the measured difference `muon_amu_fnal.value - electron_ae_measured.value = 626840941 / 10 ^ 14`
    to within `5 × 10⁻⁷`. -/
theorem mg2_w9_net_two_loop_coeff_and_muon_electron_splitting_matches_derived :
    qedTwoLoopCoeff + mg2_w6_muonMassDepTwoLoopCoeff = 765779345421 / 10 ^ 12 ∧
    mg2_w6_muonTwoLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 ∧
    (muon_amu_fnal.value : ℝ) - (electron_ae_measured.value : ℝ) =
      626840941 / 10 ^ 14 ∧
    |((muon_amu_fnal.value : ℝ) - (electron_ae_measured.value : ℝ)) -
      (mg2_w6_muonTwoLoopSum -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2))| < 5 / 10 ^ 7 := by
  have hshift := muon_electron_mass_shift_matches_derived
  have hm2 := (abs_lt.mp mg2_w6_two_loop_muon_qed_matches_derived.2.2.1)
  have hdiff : (muon_amu_fnal.value : ℝ) - (electron_ae_measured.value : ℝ) =
      626840941 / 10 ^ 14 := by
    simp only [muon_amu_fnal, electron_ae_measured]
    norm_num
  refine ⟨?_, ?_, hdiff, ?_⟩
  · unfold qedTwoLoopCoeff mg2_w6_muonMassDepTwoLoopCoeff
    norm_num
  · unfold mg2_w6_muonTwoLoopSum
    ring
  · rw [abs_lt, hdiff]
    constructor <;> linarith [hshift.2.2.1, hshift.2.2.2, hm2.1, hm2.2]

/-- **Exact 2020/2023 experimental-vs-SM 1σ separation gap, quadrature variance, and SM post-Schwinger bracket.**
    Proves that the 1σ lower edge of `muon_amu_fnal` sits strictly above the 1σ upper edge
    of `muon_amu_sm` by `184 × 10⁻¹¹`, locks the central-value discrepancy `249 × 10⁻¹¹`
    and quadrature variance `2333 × 10⁻²²`, brackets the SM post-Schwinger higher-order
    contribution `muon_amu_sm.value - α/(2π)` in `(4.4181 × 10⁻⁶, 4.5181 × 10⁻⁶)`, and
    conjoins `muon_amu_sm_consistent_with_qed_band` and `muon_gminus2_tension`. -/
theorem mg2_w9_sm_discrepancy_and_schwinger_gap_matches_derived :
    ((muon_amu_fnal.value : ℝ) - muon_amu_fnal.uncertainty) -
      ((muon_amu_sm.value : ℝ) + muon_amu_sm.uncertainty) = 184 / 10 ^ 11 ∧
    (muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ) = 249 / 10 ^ 11 ∧
    (muon_amu_fnal.uncertainty : ℝ) ^ 2 + (muon_amu_sm.uncertainty : ℝ) ^ 2 =
      2333 / 10 ^ 22 ∧
    (44181 / 10 ^ 10 : ℝ) <
      (muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi) ∧
    (muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi) <
      45181 / 10 ^ 10 ∧
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) ∧
    muon_amu_sm.disjointFrom muon_amu_fnal := by
  have h1 := schwinger_term_in_band
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨?_, ?_, ?_, ?_, ?_, muon_amu_sm_consistent_with_qed_band, muon_gminus2_tension⟩
  · simp only [muon_amu_fnal, muon_amu_sm]; norm_num
  · simp only [muon_amu_fnal, muon_amu_sm]; norm_num
  · simp only [muon_amu_fnal, muon_amu_sm]; norm_num
  · rw [hsm]; linarith [h1.2]
  · rw [hsm]; linarith [h1.1]

/-- **Net two-loop muon QED shift `(4.1317 × 10⁻⁶, 4.1318 × 10⁻⁶)` and positive
    post-two-loop FNAL and SM residuals `(3.7 × 10⁻⁷, 3.9 × 10⁻⁷)`.**
    Proves the exact algebraic identity for `mg2_w6_muonTwoLoopSum - α/(2π)`,
    brackets this net two-loop muon QED shift in `(41317 / 10 ^ 10, 41318 / 10 ^ 10)`,
    brackets both `(muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum` and
    `(muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum` in `(37 / 10 ^ 8, 39 / 10 ^ 8)`,
    and conjoins `TestablePrediction.isConsistent (alpha := MuonGMinus2Test)`. -/
theorem mg2_w14_net_two_loop_shift_and_post_two_loop_residual_matches_derived :
    mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi) =
      ((qedTwoLoopCoeff : ℝ) + (mg2_w6_muonMassDepTwoLoopCoeff : ℝ)) *
        (alphaCODATA2022 / Real.pi) ^ 2 ∧
    (41317 / 10 ^ 10 : ℝ) <
      mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi) ∧
    mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi) <
      41318 / 10 ^ 10 ∧
    (37 / 10 ^ 8 : ℝ) < (muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum ∧
    (muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum < 39 / 10 ^ 8 ∧
    (37 / 10 ^ 8 : ℝ) < (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum ∧
    (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum < 39 / 10 ^ 8 ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h2 := two_loop_sum_in_band
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπ2pos : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hid : mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi) =
      ((qedTwoLoopCoeff : ℝ) + (mg2_w6_muonMassDepTwoLoopCoeff : ℝ)) *
        (alphaCODATA2022 / Real.pi) ^ 2 := by
    unfold mg2_w6_muonTwoLoopSum
    ring
  have hmass_lo : (59039 / 10 ^ 10 : ℝ) <
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    rw [div_pow, ← mul_div_assoc, lt_div_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hmass_hi : (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 <
      59042 / 10 ^ 10 := by
    rw [div_pow, ← mul_div_assoc, div_lt_iff₀ hπ2pos, hα]
    simp only [mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  have hsplit : mg2_w6_muonTwoLoopSum =
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) +
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 := by
    unfold mg2_w6_muonTwoLoopSum
    ring
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨hid, ?_, ?_, ?_, ?_, ?_, ?_, muonGMinus2Test_consistent⟩
  · rw [hid, div_pow, ← mul_div_assoc, lt_div_iff₀ hπ2pos, hα]
    simp only [qedTwoLoopCoeff, mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  · rw [hid, div_pow, ← mul_div_assoc, div_lt_iff₀ hπ2pos, hα]
    simp only [qedTwoLoopCoeff, mg2_w6_muonMassDepTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  · rw [hfnal, hsplit]; linarith [h2.2, hmass_hi]
  · rw [hfnal, hsplit]; linarith [h2.1, hmass_lo]
  · rw [hsm, hsplit]; linarith [h2.2, hmass_hi]
  · rw [hsm, hsplit]; linarith [h2.1, hmass_lo]

/-- **Sub-ppm relative uncertainties of `muon_amu_fnal` (`0.189` ppm) and
    `muon_amu_sm` (`0.369` ppm), plus `5.1σ` tension lock.**
    Brackets the FNAL relative uncertainty `σ_exp / a_μ^exp` in `(18 / 10 ^ 8, 19 / 10 ^ 8)`
    and the 2020 SM relative uncertainty `σ_SM / a_μ^SM` in `(36 / 10 ^ 8, 37 / 10 ^ 8)`,
    proves `σ_exp < σ_SM`, and conjoins `muon_gminus2_five_sigma_derived` and
    `muon_amu_sm_consistent_with_qed_band`. -/
theorem mg2_w14_fnal_sm_relative_precision_and_five_sigma_matches_derived :
    (18 / 10 ^ 8 : ℝ) < (muon_amu_fnal.uncertainty : ℝ) / muon_amu_fnal.value ∧
    (muon_amu_fnal.uncertainty : ℝ) / muon_amu_fnal.value < 19 / 10 ^ 8 ∧
    (36 / 10 ^ 8 : ℝ) < (muon_amu_sm.uncertainty : ℝ) / muon_amu_sm.value ∧
    (muon_amu_sm.uncertainty : ℝ) / muon_amu_sm.value < 37 / 10 ^ 8 ∧
    (muon_amu_fnal.uncertainty : ℝ) < muon_amu_sm.uncertainty ∧
    ((51 : ℝ) / 10) ^ 2 *
        ((muon_amu_fnal.uncertainty : ℝ) ^ 2 + (muon_amu_sm.uncertainty : ℝ) ^ 2) ≤
      ((muon_amu_fnal.value : ℝ) - (muon_amu_sm.value : ℝ)) ^ 2 ∧
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    muon_gminus2_five_sigma_derived.1, muon_amu_sm_consistent_with_qed_band⟩
  · simp only [muon_amu_fnal]; norm_num
  · simp only [muon_amu_fnal]; norm_num
  · simp only [muon_amu_sm]; norm_num
  · simp only [muon_amu_sm]; norm_num
  · simp only [muon_amu_fnal, muon_amu_sm]; norm_num

/-- **Derived 2-loop muon QED window `[116552810 × 10⁻¹¹, 116554810 × 10⁻¹¹]` and
    muon gyromagnetic factor shift `498 × 10⁻¹¹`.**
    Proves `eg2_electronGFactor muon_amu_fnal.value - eg2_electronGFactor muon_amu_sm.value = 2 * (muon_amu_fnal.value - muon_amu_sm.value) = 498 / 10 ^ 11`,
    encloses `mg2_w6_muonTwoLoopSum` in `[116552810 / 10 ^ 11, 116554810 / 10 ^ 11]`,
    encloses `g_μ^FNAL` and `g_μ^SM` in width-`10⁻¹⁰` rational intervals, and conjoins
    `MuonGMinus2Test` consistency. -/
theorem mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived :
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor muon_amu_sm.value =
      2 * ((muon_amu_fnal.value : ℝ) - muon_amu_sm.value) ∧
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor muon_amu_sm.value = 498 / 10 ^ 11 ∧
    mg2_w6_muonTwoLoopSum ∈
      Set.Icc (116552810 / 10 ^ 11 : ℝ) (116554810 / 10 ^ 11) ∧
    eg2_electronGFactor muon_amu_fnal.value ∈
      Set.Icc (20023318411 / 10 ^ 10 : ℝ) (20023318412 / 10 ^ 10) ∧
    eg2_electronGFactor muon_amu_sm.value ∈
      Set.Icc (20023318362 / 10 ^ 10 : ℝ) (20023318363 / 10 ^ 10) ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h14 := mg2_w14_net_two_loop_shift_and_post_two_loop_residual_matches_derived
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 100000000000 := by
    simp [muon_amu_sm]
  refine ⟨by unfold eg2_electronGFactor; ring,
    by unfold eg2_electronGFactor; simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    ?_,
    by unfold eg2_electronGFactor; rw [Set.mem_Icc]; simp [muon_amu_fnal]; norm_num,
    by unfold eg2_electronGFactor; rw [Set.mem_Icc]; simp [muon_amu_sm]; norm_num,
    muonGMinus2Test_consistent⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hsm, h14.2.2.2.2.2.1, h14.2.2.2.2.2.2.1]

/-- **Derived 2-loop reference cancellation in `a_μ^FNAL - a_μ^SM`, FNAL post-Schwinger
    window `[442059 × 10⁻¹¹, 452059 × 10⁻¹¹]`, and 3σ separation gap.**
    Proves that subtracting the 2-loop muon QED sum `mg2_w6_muonTwoLoopSum` from both
    `muon_amu_fnal.value` and `muon_amu_sm.value` preserves their exact discrepancy,
    encloses the FNAL post-Schwinger shift `muon_amu_fnal.value - α/(2π)` in
    `[442059 / 10 ^ 11, 452059 / 10 ^ 11]`, proves that the 3σ bands of `muon_amu_sm`
    and `muon_amu_fnal` remain separated by `54 × 10⁻¹¹`, and conjoins `muon_gminus2_tension`. -/
theorem mg2_w18_fnal_sm_discrepancy_identity_and_post_schwinger_fnal_matches_derived :
    ((muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum) -
      ((muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum) =
      (muon_amu_fnal.value : ℝ) - muon_amu_sm.value ∧
    (muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi) ∈
      Set.Icc (442059 / 10 ^ 11 : ℝ) (452059 / 10 ^ 11) ∧
    ((muon_amu_fnal.value : ℝ) - 3 * muon_amu_fnal.uncertainty) -
      ((muon_amu_sm.value : ℝ) + 3 * muon_amu_sm.uncertainty) = 54 / 10 ^ 11 ∧
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) ∧
    muon_amu_sm.disjointFrom muon_amu_fnal := by
  have h1 := schwinger_term_in_band
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 100000000000 := by
    simp [muon_amu_fnal]
  refine ⟨by ring, ?_,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    muon_amu_sm_consistent_with_qed_band,
    muon_gminus2_tension⟩
  rw [Set.mem_Icc, hfnal]
  constructor <;> linarith [h1.1, h1.2]

/-- **Derived FNAL post-2-loop residual `[37249 × 10⁻¹¹, 39249 × 10⁻¹¹]` and
    2-loop muon gyromagnetic factor window.**
    Proves the additive split
    `a_μ^FNAL - a_μ^{(2)} = (a_μ^FNAL - a_μ^SM) + (a_μ^SM - a_μ^{(2)})`,
    encloses `a_μ^FNAL - mg2_w6_muonTwoLoopSum` in `[37249 / 10 ^ 11, 39249 / 10 ^ 11]`,
    proves `eg2_electronGFactor mg2_w6_muonTwoLoopSum - 2 = 2 * mg2_w6_muonTwoLoopSum`,
    encloses `eg2_electronGFactor mg2_w6_muonTwoLoopSum` in
    `[20023310562 / 10 ^ 10, 20023310962 / 10 ^ 10]`, and conjoins `MuonGMinus2Test` consistency. -/
theorem mg2_w22_fnal_post_two_loop_residual_and_two_loop_gyromagnetic_matches_derived :
    (muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum =
      ((muon_amu_fnal.value : ℝ) - muon_amu_sm.value) +
        ((muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum) ∧
    (muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum ∈
      Set.Icc (37249 / 10 ^ 11 : ℝ) (39249 / 10 ^ 11) ∧
    eg2_electronGFactor mg2_w6_muonTwoLoopSum - 2 = 2 * mg2_w6_muonTwoLoopSum ∧
    eg2_electronGFactor mg2_w6_muonTwoLoopSum ∈
      Set.Icc (20023310562 / 10 ^ 10 : ℝ) (20023310962 / 10 ^ 10) ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h18 := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 10 ^ 11 := by
    simp [muon_amu_fnal]; norm_num
  refine ⟨by ring, ?_, by unfold eg2_electronGFactor; ring, ?_, muonGMinus2Test_consistent⟩
  · rw [Set.mem_Icc, hfnal]
    constructor <;> linarith [h18.1, h18.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [h18.1, h18.2]

/-- **Derived muon–electron 2-loop QED splitting `[589040 × 10⁻¹¹, 591090 × 10⁻¹¹]`
    and 2σ/4σ linear uncertainty margins between FNAL and SM.**
    Proves that `mg2_w6_muonTwoLoopSum - a_e^{(2)} = mg2_w6_muonMassDepTwoLoopCoeff · (α/π)²`,
    encloses this 2-loop lepton-mass splitting in `[589040 / 10 ^ 11, 591090 / 10 ^ 11]`,
    proves the 2σ linear gap `119 / 10 ^ 11` and 4σ linear overlap `11 / 10 ^ 11`
    between `muon_amu_fnal` and `muon_amu_sm`, and conjoins `muon_gminus2_tension`. -/
theorem mg2_w22_muon_electron_two_loop_splitting_and_multi_sigma_margins_matches_derived :
    mg2_w6_muonTwoLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 ∧
    mg2_w6_muonTwoLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (589040 / 10 ^ 11 : ℝ) (591090 / 10 ^ 11) ∧
    ((muon_amu_fnal.value : ℝ) - 2 * muon_amu_fnal.uncertainty) -
      ((muon_amu_sm.value : ℝ) + 2 * muon_amu_sm.uncertainty) = 119 / 10 ^ 11 ∧
    ((muon_amu_sm.value : ℝ) + 4 * muon_amu_sm.uncertainty) -
      ((muon_amu_fnal.value : ℝ) - 4 * muon_amu_fnal.uncertainty) = 11 / 10 ^ 11 ∧
    muon_amu_sm.disjointFrom muon_amu_fnal := by
  have hmu := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have he := two_loop_sum_in_band
  refine ⟨by unfold mg2_w6_muonTwoLoopSum; ring, ?_,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    muon_gminus2_tension⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hmu.1, hmu.2, he.1, he.2]

/-- **Derived SM post-2-loop residual `[37 × 10⁻⁸, 39 × 10⁻⁸]` and SM vs 2-loop
    muon gyromagnetic factor gap `[74 × 10⁻⁸, 78 × 10⁻⁸]`.**
    Proves `(muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum = ((muon_amu_sm.value : ℝ) - α/(2π)) - (mg2_w6_muonTwoLoopSum - α/(2π))`
    and `eg2_electronGFactor muon_amu_sm.value - eg2_electronGFactor mg2_w6_muonTwoLoopSum = 2 * ((muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum)`,
    encloses `(muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum` in `[37 / 10 ^ 8, 39 / 10 ^ 8]`
    and its gyromagnetic gap in `[74 / 10 ^ 8, 78 / 10 ^ 8]`, and conjoins
    `muon_amu_sm_consistent_with_qed_band`. -/
theorem mg2_w26_sm_post_two_loop_residual_and_gyromagnetic_gap_matches_derived :
    (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum =
      ((muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)) -
        (mg2_w6_muonTwoLoopSum - alphaCODATA2022 / (2 * Real.pi)) ∧
    eg2_electronGFactor muon_amu_sm.value -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum =
      2 * ((muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum) ∧
    (muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum ∈
      Set.Icc (37 / 10 ^ 8 : ℝ) (39 / 10 ^ 8) ∧
    eg2_electronGFactor muon_amu_sm.value -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum ∈
      Set.Icc (74 / 10 ^ 8 : ℝ) (78 / 10 ^ 8) ∧
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) := by
  have h18 := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 10 ^ 11 := by
    simp [muon_amu_sm]; norm_num
  refine ⟨by ring, by unfold eg2_electronGFactor; ring, ?_, ?_,
    muon_amu_sm_consistent_with_qed_band⟩
  · rw [Set.mem_Icc, hsm]
    constructor <;> linarith [h18.1, h18.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hsm]
    constructor <;> linarith [h18.1, h18.2]

/-- **Derived FNAL vs 2-loop muon gyromagnetic gap `[74498 × 10⁻¹¹, 78498 × 10⁻¹¹]`
    and SM post-Schwinger window `[441810 × 10⁻¹¹, 451810 × 10⁻¹¹]`.**
    Proves `eg2_electronGFactor muon_amu_fnal.value - eg2_electronGFactor mg2_w6_muonTwoLoopSum = 2 * ((muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum)`
    and encloses this gap in `[74498 / 10 ^ 11, 78498 / 10 ^ 11]`, proves the Schwinger
    reference cancellation `((muon_amu_fnal.value : ℝ) - α/(2π)) - ((muon_amu_sm.value : ℝ) - α/(2π)) = (muon_amu_fnal.value : ℝ) - muon_amu_sm.value`,
    encloses `(muon_amu_sm.value : ℝ) - α/(2π)` in `[441810 / 10 ^ 11, 451810 / 10 ^ 11]`,
    and conjoins `MuonGMinus2Test` consistency. -/
theorem mg2_w26_fnal_post_two_loop_gyromagnetic_gap_and_sm_schwinger_window_matches_derived :
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum =
      2 * ((muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum) ∧
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum ∈
      Set.Icc (74498 / 10 ^ 11 : ℝ) (78498 / 10 ^ 11) ∧
    ((muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)) -
      ((muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)) =
      (muon_amu_fnal.value : ℝ) - muon_amu_sm.value ∧
    (muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi) ∈
      Set.Icc (441810 / 10 ^ 11 : ℝ) (451810 / 10 ^ 11) ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h22 := Set.mem_Icc.mp
    mg2_w22_fnal_post_two_loop_residual_and_two_loop_gyromagnetic_matches_derived.2.1
  have h1 := schwinger_term_in_band
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 10 ^ 11 := by
    simp [muon_amu_sm]; norm_num
  refine ⟨by unfold eg2_electronGFactor; ring, ?_, by ring, ?_,
    muonGMinus2Test_consistent⟩
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [h22.1, h22.2]
  · rw [Set.mem_Icc, hsm]
    constructor <;> linarith [h1.1, h1.2]

/-- **Derived 2-loop muon post-Schwinger gyromagnetic shift `[805620 × 10⁻¹¹, 829620 × 10⁻¹¹]`
    and exact FNAL/SM anomaly and gyromagnetic midpoints.**
    Proves `g(a_μ^{(2)}) - g(α/(2π)) = 2 (C₂ + C₂^{mass}(μ/e)) (α/π)²`, encloses this
    gyromagnetic shift in `[805620 / 10 ^ 11, 829620 / 10 ^ 11]`, evaluates the exact
    FNAL/SM midpoint `(a_μ^FNAL + a_μ^SM) / 2 = 233183869 / (2 * 10 ^ 11)` and its
    `g`-factor `200233183869 / 10 ^ 11`, and conjoins `MuonGMinus2Test` consistency. -/
theorem mg2_w30_two_loop_post_schwinger_gyromagnetic_shift_and_fnal_sm_midpoint_matches_derived :
    eg2_electronGFactor mg2_w6_muonTwoLoopSum -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) =
      2 * ((qedTwoLoopCoeff + mg2_w6_muonMassDepTwoLoopCoeff : ℝ) *
        (alphaCODATA2022 / Real.pi) ^ 2) ∧
    eg2_electronGFactor mg2_w6_muonTwoLoopSum -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) ∈
      Set.Icc (805620 / 10 ^ 11 : ℝ) (829620 / 10 ^ 11) ∧
    ((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2 =
      233183869 / (2 * 10 ^ 11) ∧
    eg2_electronGFactor (((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) =
      200233183869 / 10 ^ 11 ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have hmu := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have h1 := schwinger_term_in_band
  refine ⟨by unfold eg2_electronGFactor mg2_w6_muonTwoLoopSum; ring, ?_,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    by unfold eg2_electronGFactor; simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    muonGMinus2Test_consistent⟩
  unfold eg2_electronGFactor
  rw [Set.mem_Icc]
  constructor <;> linarith [hmu.1, hmu.2, h1.1, h1.2]

/-- **Derived muon-minus-electron 2-loop gyromagnetic splitting
    `[1178080 × 10⁻¹¹, 1182180 × 10⁻¹¹]` and exact 1σ / 3σ FNAL–SM separation margins.**
    Proves `g(a_μ^{(2)}) - g(a_e^{(2)}) = 2 C₂^{mass}(μ/e) (α/π)²`, encloses this
    gyromagnetic splitting in `[1178080 / 10 ^ 11, 1182180 / 10 ^ 11]`, evaluates the
    exact 1σ separation `184 / 10 ^ 11` and 3σ separation `54 / 10 ^ 11` between
    `muon_amu_fnal` and `muon_amu_sm`, and conjoins `muon_amu_sm.disjointFrom muon_amu_fnal`. -/
theorem mg2_w30_muon_electron_gyromagnetic_two_loop_gap_and_three_sigma_separation_matches_derived :
    eg2_electronGFactor mg2_w6_muonTwoLoopSum -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      2 * ((mg2_w6_muonMassDepTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∧
    eg2_electronGFactor mg2_w6_muonTwoLoopSum -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (1178080 / 10 ^ 11 : ℝ) (1182180 / 10 ^ 11) ∧
    ((muon_amu_fnal.value : ℝ) - muon_amu_fnal.uncertainty) -
      ((muon_amu_sm.value : ℝ) + muon_amu_sm.uncertainty) = 184 / 10 ^ 11 ∧
    ((muon_amu_fnal.value : ℝ) - 3 * muon_amu_fnal.uncertainty) -
      ((muon_amu_sm.value : ℝ) + 3 * muon_amu_sm.uncertainty) = 54 / 10 ^ 11 ∧
    muon_amu_sm.disjointFrom muon_amu_fnal := by
  have hmu := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have he := two_loop_sum_in_band
  refine ⟨by unfold eg2_electronGFactor mg2_w6_muonTwoLoopSum; ring, ?_,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    by simp [muon_amu_fnal, muon_amu_sm]; norm_num,
    muon_gminus2_tension⟩
  unfold eg2_electronGFactor
  rw [Set.mem_Icc]
  constructor <;> linarith [hmu.1, hmu.2, he.1, he.2]

/-- **Derived FNAL and SM post-Schwinger gyromagnetic shifts `[884118 × 10⁻¹¹, 904118 × 10⁻¹¹]`
    and `[883620 × 10⁻¹¹, 903620 × 10⁻¹¹]`.**
    Proves `g(a_μ^FNAL) - g(α/(2π)) = 2 (a_μ^FNAL - α/(2π))` and
    `g(a_μ^SM) - g(α/(2π)) = 2 (a_μ^SM - α/(2π))`, encloses both post-Schwinger
    gyromagnetic gaps in explicit rational intervals, and conjoins `MuonGMinus2Test` consistency. -/
theorem mg2_w34_1loop_g_gaps_matches_derived :
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) =
      2 * ((muon_amu_fnal.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)) ∧
    eg2_electronGFactor muon_amu_sm.value -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) =
      2 * ((muon_amu_sm.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)) ∧
    eg2_electronGFactor muon_amu_fnal.value -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) ∈
      Set.Icc (884118 / 10 ^ 11 : ℝ) (904118 / 10 ^ 11) ∧
    eg2_electronGFactor muon_amu_sm.value -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) ∈
      Set.Icc (883620 / 10 ^ 11 : ℝ) (903620 / 10 ^ 11) ∧
    TestablePrediction.isConsistent (alpha := MuonGMinus2Test) := by
  have h1 := schwinger_term_in_band
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 10 ^ 11 := by
    simp [muon_amu_fnal]; norm_num
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 10 ^ 11 := by
    simp [muon_amu_sm]; norm_num
  refine ⟨by unfold eg2_electronGFactor; ring, by unfold eg2_electronGFactor; ring, ?_, ?_,
    muonGMinus2Test_consistent⟩
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hfnal]
    constructor <;> linarith [h1.1, h1.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hsm]
    constructor <;> linarith [h1.1, h1.2]

/-- **Derived FNAL/SM midpoint post-2-loop residual and gyromagnetic gap
    `[74249 × 10⁻¹¹, 78249 × 10⁻¹¹]`.**
    Proves that the FNAL/SM midpoint residual above `mg2_w6_muonTwoLoopSum` equals the
    average of the FNAL and SM post-2-loop residuals, encloses that midpoint residual in
    `[74249 / (2 * 10 ^ 11), 78249 / (2 * 10 ^ 11)]` and its gyromagnetic gap in
    `[74249 / 10 ^ 11, 78249 / 10 ^ 11]`, and conjoins `muon_amu_sm_consistent_with_qed_band`. -/
theorem mg2_w34_mid_2loop_gap_matches_derived :
    (((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) - mg2_w6_muonTwoLoopSum =
      (((muon_amu_fnal.value : ℝ) - mg2_w6_muonTwoLoopSum) +
        ((muon_amu_sm.value : ℝ) - mg2_w6_muonTwoLoopSum)) / 2 ∧
    eg2_electronGFactor (((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum =
      2 * ((((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) - mg2_w6_muonTwoLoopSum) ∧
    (((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) - mg2_w6_muonTwoLoopSum ∈
      Set.Icc (74249 / (2 * 10 ^ 11) : ℝ) (78249 / (2 * 10 ^ 11)) ∧
    eg2_electronGFactor (((muon_amu_fnal.value : ℝ) + muon_amu_sm.value) / 2) -
      eg2_electronGFactor mg2_w6_muonTwoLoopSum ∈
      Set.Icc (74249 / 10 ^ 11 : ℝ) (78249 / 10 ^ 11) ∧
    muon_amu_sm.consistentWith
      (TestablePrediction.theoreticalBound (alpha := MuonGMinus2Test)) := by
  have h18 := Set.mem_Icc.mp
    mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived.2.2.1
  have hfnal : (muon_amu_fnal.value : ℝ) = 116592059 / 10 ^ 11 := by
    simp [muon_amu_fnal]; norm_num
  have hsm : (muon_amu_sm.value : ℝ) = 116591810 / 10 ^ 11 := by
    simp [muon_amu_sm]; norm_num
  refine ⟨by ring, by unfold eg2_electronGFactor; ring, ?_, ?_,
    muon_amu_sm_consistent_with_qed_band⟩
  · rw [Set.mem_Icc, hfnal, hsm]
    constructor <;> linarith [h18.1, h18.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hfnal, hsm]
    constructor <;> linarith [h18.1, h18.2]

#check muon_ae_schwinger_scale_matches_derived
#check muon_electron_mass_shift_matches_derived
#check mg2_w6_muonMassDepTwoLoopCoeff
#check mg2_w6_muonTwoLoopSum
#check mg2_w6_two_loop_muon_qed_matches_derived
#check mg2_w6_anomaly_loop_hierarchy_matches_derived
#check mg2_w9_net_two_loop_coeff_and_muon_electron_splitting_matches_derived
#check mg2_w9_sm_discrepancy_and_schwinger_gap_matches_derived
#check mg2_w14_net_two_loop_shift_and_post_two_loop_residual_matches_derived
#check mg2_w14_fnal_sm_relative_precision_and_five_sigma_matches_derived
#check mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived
#check mg2_w18_fnal_sm_discrepancy_identity_and_post_schwinger_fnal_matches_derived
#check mg2_w22_fnal_post_two_loop_residual_and_two_loop_gyromagnetic_matches_derived
#check mg2_w22_muon_electron_two_loop_splitting_and_multi_sigma_margins_matches_derived
#check mg2_w26_sm_post_two_loop_residual_and_gyromagnetic_gap_matches_derived
#check mg2_w26_fnal_post_two_loop_gyromagnetic_gap_and_sm_schwinger_window_matches_derived
#check mg2_w30_two_loop_post_schwinger_gyromagnetic_shift_and_fnal_sm_midpoint_matches_derived
#check mg2_w30_muon_electron_gyromagnetic_two_loop_gap_and_three_sigma_separation_matches_derived
#check mg2_w34_1loop_g_gaps_matches_derived
#check mg2_w34_mid_2loop_gap_matches_derived

assert_pure_kernel muon_ae_schwinger_scale_matches_derived
assert_pure_kernel muon_electron_mass_shift_matches_derived
assert_pure_kernel mg2_w6_two_loop_muon_qed_matches_derived
assert_pure_kernel mg2_w6_anomaly_loop_hierarchy_matches_derived
assert_pure_kernel mg2_w9_net_two_loop_coeff_and_muon_electron_splitting_matches_derived
assert_pure_kernel mg2_w9_sm_discrepancy_and_schwinger_gap_matches_derived
assert_pure_kernel mg2_w14_net_two_loop_shift_and_post_two_loop_residual_matches_derived
assert_pure_kernel mg2_w14_fnal_sm_relative_precision_and_five_sigma_matches_derived
assert_pure_kernel mg2_w18_two_loop_sum_window_and_muon_gyromagnetic_shift_matches_derived
assert_pure_kernel mg2_w18_fnal_sm_discrepancy_identity_and_post_schwinger_fnal_matches_derived
assert_pure_kernel mg2_w22_fnal_post_two_loop_residual_and_two_loop_gyromagnetic_matches_derived
assert_pure_kernel mg2_w22_muon_electron_two_loop_splitting_and_multi_sigma_margins_matches_derived
assert_pure_kernel mg2_w26_sm_post_two_loop_residual_and_gyromagnetic_gap_matches_derived
assert_pure_kernel mg2_w26_fnal_post_two_loop_gyromagnetic_gap_and_sm_schwinger_window_matches_derived
assert_pure_kernel mg2_w30_two_loop_post_schwinger_gyromagnetic_shift_and_fnal_sm_midpoint_matches_derived
assert_pure_kernel mg2_w30_muon_electron_gyromagnetic_two_loop_gap_and_three_sigma_separation_matches_derived
assert_pure_kernel mg2_w34_1loop_g_gaps_matches_derived
assert_pure_kernel mg2_w34_mid_2loop_gap_matches_derived

end PhysProof


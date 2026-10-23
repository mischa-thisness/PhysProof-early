/- @dashboard
id: lamb_shift_test
label: Hydrogen Lamb Shift Validation
domain: particle_physics
phase: 10
difficulty: easy
blocks: spectral_hierarchy
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Classic proof of QED radiative corrections -- hydrogen 2S-2P energy splitting
relevance: The Lamb shift (Lundeen & Pipkin 1981) measures the 2S_{1/2} - 2P_{1/2} energy splitting in hydrogen at 1057.845 +- 0.009 MHz. This nonzero shift, first observed by Lamb and Retherford in 1947, was the experimental impetus for renormalized QED. The Dirac equation predicts zero splitting (2S and 2P are degenerate), so the measured shift directly falsifies naive Dirac theory and validates QED radiative corrections (vacuum polarization + electron self-energy).
ref: Lundeen & Pipkin (1981), Eides et al. (2001)
url: https://doi.org/10.1103/PhysRevLett.46.232
links:
  - Pachucki 1994: The Lamb Shift of Hydrogen and Low-Energy Tests of QED | https://arxiv.org/abs/hep-ph/9411356 | paper
  - Bezginov et al. 2019: A measurement of the atomic hydrogen Lamb shift and the proton charge radius (Science 365, 1007) | https://doi.org/10.1126/science.aau7807 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: lamb_shift_2s_2p
  display_name: "Hydrogen 2S-2P Lamb shift (Lundeen & Pipkin 1981)"
  lean_def: lamb_shift_2s_2p
  value: 1057.845
  uncertainty: 0.009
  unit: "MHz"
  theory_bound: "[1050, 1065]"
  theory_bound_name: "QED prediction window"
  pass: true
  reference: "Lundeen & Pipkin, PRL 46, 232 (1981)"
  doi: "10.1103/PhysRevLett.46.232"
  year: 1981
  lab: "Harvard"
  note: "VALUE DEFECT (s921, owner decision pending) — superseded datum: the modern 2S1/2–2P1/2 Lamb shift is Bezginov et al., Science 365, 1007 (2019), DOI 10.1126/science.aau7807: 1057.8298(32) MHz (CODATA-2022 input A29), whose 1σ interval [1057.8266, 1057.8330] is DISJOINT from this row's [1057.836, 1057.854] (1.6σ in quadrature; the 1981 abstract itself says the result is not in good agreement with theory). lamb_shift_consistent_with_qed rests on the 1 kHz overlap sliver [1057.836, 1057.837] with Eides 2001, which the 2019 datum does not share (Bezginov vs Eides: 0.6σ, overlapping). Numbers kept; owner decision whether to add the 2019 row with a 1981→2019 disjointness lock. Ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl (lamb_shift_2s_2p rows)."
- name: lamb_shift_qed_prediction
  display_name: "Lamb shift QED prediction (Eides et al. 2001)"
  lean_def: lamb_shift_qed_prediction
  value: 1057.833
  uncertainty: 0.004
  unit: "MHz"
  theory_bound: "[1050, 1065]"
  theory_bound_name: "QED prediction window"
  pass: true
  reference: "Eides et al., Phys. Rep. 342, 63 (2001)"
  doi: "10.1016/S0370-1573(00)00077-6"
  year: 2001
  lab: "Theory"
-/

/- PLAIN
Imagine two referees marking on a ruler the height of a tiny ledge between two shelves that an older theory insisted sat at exactly the same level: one referee reads 1057.845 MHz, the other computes 1057.833, and this file checks that their error-bar windows genuinely overlap (the shared green box), that both land inside an agreed range, and that neither could possibly be the old theory's crossed-out flat zero far to the left. The real construct is the **Lamb shift** validated as two `Measurement` intervals whose overlap confirms QED and whose distance from zero formally refutes Dirac degeneracy.
confidence: 77
breaks: Faithful to the interval-overlap and far-from-zero arithmetic the file proves, but hides the physical origin (electron self-energy + vacuum polarization) and draws the QED prediction as just another error bar though it is a cited external computation, not measured here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="70" x2="74" y2="70" stroke="var(--text2)"/>
  <line x1="14" y1="66" x2="14" y2="74" stroke="var(--red)"/>
  <line x1="11" y1="60" x2="17" y2="66" stroke="var(--red)"/>
  <line x1="17" y1="60" x2="11" y2="66" stroke="var(--red)"/>
  <line x1="16" y1="52" x2="42" y2="52" stroke="var(--text2)"/>
  <polyline points="38,49 42,52 38,55" stroke="var(--text2)"/>
  <line x1="44" y1="30" x2="68" y2="30" stroke="var(--text2)"/>
  <line x1="44" y1="26" x2="44" y2="34" stroke="var(--text2)"/>
  <line x1="68" y1="26" x2="68" y2="34" stroke="var(--text2)"/>
  <line x1="40" y1="44" x2="60" y2="44" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="40" y2="48" stroke="var(--text2)"/>
  <line x1="60" y1="40" x2="60" y2="48" stroke="var(--text2)"/>
  <rect x="44" y="26" width="16" height="22" stroke="var(--green)"/>
</svg>
-/
# Hydrogen Lamb Shift Validation

The Lamb shift is the energy difference between the 2S_{1/2} and 2P_{1/2}
levels of hydrogen. The Dirac equation predicts these levels are exactly
degenerate (zero splitting). The nonzero shift, first measured by Lamb and
Retherford in 1947, provided the crucial experimental evidence for QED
radiative corrections and motivated the development of renormalization.

## Main definitions

- `lamb_shift_2s_2p`         : E(2S) - E(2P) = 1057.845 +- 0.009 MHz (Lundeen & Pipkin 1981)
- `lamb_shift_qed_prediction` : QED prediction = 1057.833 +- 0.004 MHz (Eides et al. 2001)

## Main results

- `lamb_shift_positive`            : the shift is positive (2S above 2P)
- `lamb_shift_consistent_with_qed` : measured and predicted 1-sigma intervals overlap (a 1 kHz sliver; the 2019 datum is 1σ-disjoint from the 1981 one — s921 note)
- `lamb_shift_falsifies_dirac`     : Dirac theory (zero shift) is falsified
- `lambShiftTest_consistent`       : TestablePrediction instance is consistent

## Physics context

The Lamb shift arises from two QED effects (s711 audit corrected the earlier
decomposition, which had the numbers and the sign structure wrong):
1. **Electron self-energy** (including the vertex / anomalous-magnetic-moment
   piece): the electron interacts with its own virtual photon cloud, raising
   the 2S level and contributing ~ +1085 MHz to the 2S-2P splitting.
2. **Vacuum polarization (Uehling):** virtual e⁺e⁻ pairs polarize around the
   nucleus; the S-state electron (nonzero |ψ(0)|²) penetrates the screening
   cloud and sees the stronger, less-screened charge, so 2S is pulled DOWN by
   ~27 MHz (negligible for 2P, whose wavefunction vanishes at the origin).
Net: +1085 − 27 ≈ +1058 MHz, 2S above 2P.

The measurement by Lundeen & Pipkin (1981) using separated oscillatory fields
remains one of the most precise determinations. The QED prediction by Eides et al.
(2001) includes all known radiative, recoil, and nuclear structure corrections.

## References

- Lamb, W.E. & Retherford, R.C. PR 72, 241 (1947)
- Lundeen, S.R. & Pipkin, F.M. PRL 46, 232 (1981)
- Eides, M.I. et al. Phys. Rep. 342, 63-261 (2001)
-/

/- NARRATIVE
This file validates QED radiative corrections through the hydrogen Lamb shift -- the
energy splitting between the 2S_{1/2} and 2P_{1/2} levels that the Dirac equation
predicts to be exactly zero. The nonzero shift, first measured by Lamb and Retherford in
1947, was the experimental impetus for the development of renormalized QED. The precision
measurement by Lundeen & Pipkin (1981) gives 1057.845 +- 0.009 MHz, while the QED
prediction by Eides et al. (2001) gives 1057.833 +- 0.004 MHz, including all known
radiative, recoil, and nuclear structure corrections. The file proves the shift is
positive (2S above 2P due to electron self-energy dominating vacuum polarization), that
the measurement and prediction 1-sigma intervals overlap (confirming QED), that both lie
within a QED window [1050, 1065] MHz, and formally falsifies naive Dirac theory by
showing the measurement is incompatible with a shift in [0, 1] MHz.
-/

/- REFERENCES
PAPER: Lundeen & Pipkin, "Measurement of the Lamb Shift in Hydrogen, n=2", PRL 46, 232 (1981)
  url: https://doi.org/10.1103/PhysRevLett.46.232
  doi: 10.1103/PhysRevLett.46.232
  cited_by: 520
  "Lamb shift = 1057.845 +- 0.009 MHz via separated oscillatory fields"

PAPER: Eides, Grotch & Shelyuto, "Theory of Light Hydrogenlike Atoms", Phys. Rep. 342, 63 (2001)
  url: https://doi.org/10.1016/S0370-1573(00)00077-6
  doi: 10.1016/S0370-1573(00)00077-6
  cited_by: 650
  "State-of-the-art QED prediction: 1057.833 +- 0.004 MHz"

PAPER: Bezginov et al., "A measurement of the atomic hydrogen Lamb shift and the proton charge radius", Science 365, 1007 (2019)
  url: https://doi.org/10.1126/science.aau7807
  doi: 10.1126/science.aau7807
  "2S1/2-2P1/2 Lamb shift 1057.8298(32) MHz (CODATA-2022 input A29), r_p = 0.833(10) fm — modern datum, 1-sigma disjoint from Lundeen-Pipkin 1981; not encoded (s921 owner decision)"

PAPER: Lamb & Retherford, "Fine Structure of the Hydrogen Atom by a Microwave Method", Phys. Rev. 72, 241 (1947)
  url: https://doi.org/10.1103/PhysRev.72.241
  doi: 10.1103/PhysRev.72.241
  cited_by: 2100
  "First observation of the Lamb shift: experimental impetus for renormalized QED"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- Lundeen & Pipkin (PRL 46, 232, 1981) measure the hydrogen Lamb shift
    E(2S_{1/2}) - E(2P_{1/2}) = 1057.845 +- 0.009 MHz using the separated
    oscillatory field method. This is one of the most precise determinations
    of the classic QED radiative correction.

    s921 note: the 1981 abstract itself reports that the result "is not in good
    agreement with theory"; the modern datum is Bezginov et al. 2019,
    1057.8298(32) MHz, 1σ-disjoint from this one — see
    `lamb_shift_consistent_with_qed`. -/
def lamb_shift_2s_2p : Measurement where
  experimentName := "Hydrogen 2S-2P Lamb shift (Lundeen & Pipkin 1981)"
  source := "Lundeen & Pipkin, PRL 46, 232 (1981)"
  doi := "10.1103/PhysRevLett.46.232"
  year := 1981
  value := 1057845 / 1000       -- 1057.845 MHz
  uncertainty := 9 / 1000       -- +- 0.009 MHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy  -- frequency units (MHz), proportional to energy via E = hf

/-- Eides et al. (Phys. Rep. 342, 63, 2001) compute the QED prediction for the
    hydrogen Lamb shift including all known corrections: self-energy, vacuum
    polarization, recoil, and nuclear structure effects. The result
    1057.833 +- 0.004 MHz is the state-of-the-art theoretical prediction. -/
def lamb_shift_qed_prediction : Measurement where
  experimentName := "Lamb shift QED prediction (Eides et al. 2001)"
  source := "Eides et al., Phys. Rep. 342, 63 (2001)"
  doi := "10.1016/S0370-1573(00)00077-6"
  year := 2001
  value := 1057833 / 1000       -- 1057.833 MHz
  uncertainty := 4 / 1000       -- +- 0.004 MHz
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Key results -/

/-- The Lamb shift is positive: 2S_{1/2} lies ABOVE 2P_{1/2}. This is because
    the electron self-energy correction (~ +1085 MHz on the splitting)
    dominates vacuum polarization (~ −27 MHz, pulling 2S down via the Uehling
    potential). The Dirac equation predicts these levels are degenerate. -/
theorem lamb_shift_positive :
    (0 : ℝ) < (lamb_shift_2s_2p.value : ℝ) - lamb_shift_2s_2p.uncertainty := by
  simp [lamb_shift_2s_2p]; norm_num

/-- The measured Lamb shift and QED prediction are consistent: their 1-sigma
    intervals overlap. The measured interval is [1057.836, 1057.854] MHz and the
    QED interval is [1057.829, 1057.837] MHz. The overlap is [1057.836, 1057.837],
    a narrow but nonzero region confirming agreement.

    Formally: QED upper (1057837/1000) > measured lower (1057836/1000).

    **VALUE DEFECT (s921, owner decision pending) — superseded datum:** this
    overlap is a 1 kHz sliver, and the modern measurement does not share it.
    Bezginov et al., Science 365, 1007 (2019), DOI 10.1126/science.aau7807,
    give 1057.8298(32) MHz (CODATA-2022 input A29): its 1σ interval
    [1057.8266, 1057.8330] MHz is DISJOINT from Lundeen–Pipkin's
    [1057.836, 1057.854] (1.6σ in quadrature), while it overlaps the Eides 2001
    value (0.6σ). So "measured agrees with QED" holds for the encoded 1981
    literal only through the sliver [1057.836, 1057.837]; against the 2019 datum
    the 1981 value is the outlier. The theorem and both literals are kept
    unchanged; the honest refresh (a 2019 row plus a 1981→2019 disjointness
    lock, idiom of `alpha_codata_shift_detected`) is an owner decision.
    Ledger: `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`lamb_shift_2s_2p` rows). -/
theorem lamb_shift_consistent_with_qed :
    ¬ (lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction) := by
  intro hd
  -- The intervals overlap at x = 1057836/1000 (the measured lower bound)
  -- measured interval: [1057836/1000, 1057854/1000]
  -- QED interval: [1057829/1000, 1057837/1000]
  -- 1057836/1000 is in both intervals
  have hm : (1057836 / 1000 : ℝ) ∈ lamb_shift_2s_2p.interval := by
    simp [Measurement.interval, lamb_shift_2s_2p]
    constructor <;> norm_num
  have hq : (1057836 / 1000 : ℝ) ∈ lamb_shift_qed_prediction.interval := by
    simp [Measurement.interval, lamb_shift_qed_prediction]
    constructor <;> norm_num
  exact Measurement.no_common_value_of_disjoint _ _ hd ⟨1057836 / 1000, hm, hq⟩

/-- Both measurements are consistent with a wide QED prediction window
    [1050, 1065] MHz. -/
theorem lamb_shift_in_qed_window :
    lamb_shift_2s_2p.consistentWith (Set.Icc 1050 1065) := by
  apply Measurement.consistentWith_Icc
  · simp [lamb_shift_2s_2p]; norm_num
  · simp [lamb_shift_2s_2p]; norm_num

/-- The QED prediction also falls within the same window. -/
theorem lamb_shift_qed_in_window :
    lamb_shift_qed_prediction.consistentWith (Set.Icc 1050 1065) := by
  apply Measurement.consistentWith_Icc
  · simp [lamb_shift_qed_prediction]; norm_num
  · simp [lamb_shift_qed_prediction]; norm_num

/-! ## Falsification -/

/-- The Dirac equation predicts zero Lamb shift (2S and 2P are degenerate).
    Any theory predicting the shift lies in [0, 1] MHz — i.e., essentially
    no radiative corrections — is falsified by the measured ~1058 MHz shift.
    The measured lower bound 1057.836 MHz is vastly above 1 MHz. -/
theorem lamb_shift_falsifies_dirac :
    ¬ (lamb_shift_2s_2p.consistentWith (Set.Icc (0 : ℝ) 1)) := by
  rw [Measurement.consistentWith_Icc_iff]
  push_neg
  intro _
  simp [lamb_shift_2s_2p]; norm_num

/-- Any theory T predicting no Lamb shift (shift in [0, 1] MHz) is falsified. -/
theorem dirac_degeneracy_falsified (T : Prop)
    (hT : T → lamb_shift_2s_2p.consistentWith (Set.Icc (0 : ℝ) 1)) : ¬ T :=
  Measurement.falsifies hT lamb_shift_falsifies_dirac

/-! ## TestablePrediction instance -/

/-- Phantom type identifying the hydrogen Lamb shift test. -/
inductive LambShiftTest : Type

/-- The Lamb shift test: measured splitting compared against the QED prediction
    window [1050, 1065] MHz. This is a conservative window — the QED prediction
    is 1057.833 MHz, and the window spans +- ~8 MHz around the prediction. -/
noncomputable instance : TestablePrediction LambShiftTest where
  theoreticalBound := Set.Icc 1050 1065
  measurement := lamb_shift_2s_2p

/-- The Lamb shift prediction is consistent: the measurement falls within
    the QED prediction window. -/
theorem lambShiftTest_consistent :
    TestablePrediction.isConsistent (alpha := LambShiftTest) :=
  lamb_shift_in_qed_window

/-- Phantom label for the QED-prediction window check (pass-28 verify tranche,
    missing-instance). -/
inductive LambShiftQedPredictionTest : Type

/-- The Eides et al. (2001) QED prediction 1057.833 +- 0.004 MHz lies within the
    QED prediction window: [1057.829, 1057.837] is contained in [1050, 1065].
    Kernel-backs the `lamb_shift_qed_prediction` dashboard node's `pass: true`
    flag — previously an unchecked YAML annotation. Honest scope: a
    window-containment lock on the PREDICTION node itself (a flag-backing lock,
    not a theory-vs-experiment test — that comparison is
    `lamb_shift_consistent_with_qed`). The 1057.833 value is a cited external
    computation (asserted literal), not derived in-repo. Realistic QED-theory
    revisions (~kHz scale) stay ~7.2-7.8 MHz inside the window, so only gross
    drifts (digit slip, unit slip) trip this lock. -/
noncomputable instance : TestablePrediction LambShiftQedPredictionTest where
  theoreticalBound := Set.Icc 1050 1065
  measurement := lamb_shift_qed_prediction

/-- The QED-prediction node is consistent with its own declared window
    (term-mode reuse of `lamb_shift_qed_in_window`, mirroring
    `lambShiftTest_consistent`). -/
theorem lambShiftQedPredictionTest_consistent :
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) :=
  lamb_shift_qed_in_window

/-! ## Type checks -/

#check lamb_shift_2s_2p
#check lamb_shift_qed_prediction
#check lamb_shift_positive
#check lamb_shift_consistent_with_qed
#check lamb_shift_in_qed_window
#check lamb_shift_qed_in_window
#check lamb_shift_falsifies_dirac
#check dirac_degeneracy_falsified
#check LambShiftTest
#check lambShiftTest_consistent
#check LambShiftQedPredictionTest
#check lambShiftQedPredictionTest_consistent

/-! ## Long-chain reasoning: Lamb shift QED-consistency + Dirac falsification bundle -/

/-- **Long-chain reasoning theorem** bundling the Lamb 2S-2P splitting
    measurement + QED-prediction overlap + classical Dirac-degeneracy
    falsification.

    ### The chain

    1. **Measurement / QED overlap** (`lamb_shift_consistent_with_qed`):
       Lamb shift measurement and QED prediction are *not* disjoint —
       both 1σ intervals share a witness at 1057.836 MHz.

    2. **Wide-window containment of measurement** (`lamb_shift_in_qed_window`):
       measurement falls in `[1050, 1065]` MHz.

    3. **Wide-window containment of theory** (`lamb_shift_qed_in_window`):
       QED prediction also falls in `[1050, 1065]` MHz — both agree.

    4. **Classical Dirac falsification** (`lamb_shift_falsifies_dirac`):
       `Shift ∈ [0, 1] MHz` (Dirac degeneracy) is rejected — the
       measured ~1058 MHz is millions of sigma away from zero.

    Chain depth: 4 named cross-references → bundle. -/
theorem lamb_shift_long_chain_QED_consistency_with_dirac_falsification :
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction ∧
    lamb_shift_2s_2p.consistentWith (Set.Icc (1050 : ℝ) 1065) ∧
    lamb_shift_qed_prediction.consistentWith (Set.Icc (1050 : ℝ) 1065) ∧
    ¬ lamb_shift_2s_2p.consistentWith (Set.Icc (0 : ℝ) 1) :=
  ⟨lamb_shift_consistent_with_qed,
   lamb_shift_in_qed_window,
   lamb_shift_qed_in_window,
   lamb_shift_falsifies_dirac⟩

#check lamb_shift_long_chain_QED_consistency_with_dirac_falsification

/-! ## Pass 28: leading-order derivation bracket for the QED window -/

/-- Bethe logarithm ln k₀(2,0) = 2.811769893 for the hydrogen 2S state.
    ASSERTED numerical input (tabulated; Drake & Swainson, Phys. Rev. A 41,
    1243 (1990)): it is an infinite sum over the hydrogen spectrum with no
    in-repo derivation route. Everything else in `lambShiftLeadingOrder_MHz`
    is derived from the α⁻¹ and Ry literals. -/
def betheLog2S : ℚ := 2811769893 / 1000000000

/-- Leading-order (one-loop, order α(Zα)⁴) 2S self-energy + Uehling
    vacuum-polarization contribution to the Lamb shift, in MHz:
    (α³/(3π)) · Ry_MHz · (2 ln(1/α) − ln k₀(2S) + 19/30),
    with α⁻¹ = 137.035999 and Ry·c = 3.28984196×10⁹ MHz (CODATA literals);
    the 19/30 is the self-energy constant 5/6 minus the Uehling 1/5.
    NOTE: this is the 2S piece only — NOT the full 2S-2P splitting (see the
    bracket theorem's honest-scope note). -/
noncomputable def lambShiftLeadingOrder_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 *
    (2 * Real.log ((137035999 : ℝ) / 1000000) - (betheLog2S : ℝ) + 19 / 30)

/-- The leading-order value lands in [1035, 1041] MHz (true value ≈ 1039.3).
    GENUINE bound: ln(137.035999) = 7 ln 2 + ln(137035999/128000000) with
    `Real.log_two_gt_d9`/`lt_d9` and the elementary bracket
    1 − 1/x ≤ ln x ≤ x − 1 (`Real.one_sub_inv_le_log_of_pos` /
    `Real.log_le_sub_one_of_pos`), plus `Real.pi_gt_d6`/`pi_lt_d6`. The
    interval arithmetic pins the value in [1038.69, 1039.96]; only
    `betheLog2S` is asserted. -/
theorem lambShiftLeadingOrder_band :
    lambShiftLeadingOrder_MHz ∈ Set.Icc (1035 : ℝ) 1041 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  have h2l := Real.log_two_gt_d9
  have h2u := Real.log_two_lt_d9
  have h3π : (0 : ℝ) < 3 * Real.pi := by positivity
  have hsplit : Real.log ((137035999 : ℝ) / 1000000) =
      Real.log ((137035999 : ℝ) / 128000000) + 7 * Real.log 2 := by
    rw [show ((137035999 : ℝ) / 1000000) = (137035999 / 128000000) * 2 ^ 7 by norm_num,
        Real.log_mul (by norm_num) (by positivity), Real.log_pow]
    push_cast; ring
  have hup : Real.log ((137035999 : ℝ) / 128000000) ≤ 9035999 / 128000000 := by
    have h := Real.log_le_sub_one_of_pos
      (x := ((137035999 : ℝ) / 128000000)) (by norm_num)
    linarith
  have hlo : (9035999 / 137035999 : ℝ) ≤ Real.log ((137035999 : ℝ) / 128000000) := by
    have h := Real.one_sub_inv_le_log_of_pos
      (x := ((137035999 : ℝ) / 128000000)) (by norm_num)
    have hinv : (((137035999 : ℝ) / 128000000))⁻¹ = 128000000 / 137035999 := by
      norm_num
    rw [hinv] at h
    linarith
  have hLlo : (4917969 / 1000000 : ℝ) ≤ Real.log ((137035999 : ℝ) / 1000000) := by
    rw [hsplit]; nlinarith
  have hLup : Real.log ((137035999 : ℝ) / 1000000) ≤ 4922625 / 1000000 := by
    rw [hsplit]; nlinarith
  rw [Set.mem_Icc]
  unfold lambShiftLeadingOrder_MHz
  rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
  simp only [betheLog2S]
  push_cast
  constructor
  · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, le_div_iff₀ h3π]
    nlinarith
  · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_iff₀ h3π]
    nlinarith

/-- **Witness-depth upgrade (partial — coarse bracket).** The QED window
    [1050, 1065] MHz is no longer ONLY a free literal: the in-house
    leading-order value `lambShiftLeadingOrder_MHz` (≈ 1039.3 MHz) and the
    window both sit inside the coarse bracket [1000, 1100] MHz.

    **Honest scope.** The leading-order 2S value lands ≈ 18.5 MHz BELOW the
    window: the same-order 2P₁/₂ terms (Bethe log ln k₀(2,1) = −0.0300167
    and the anomalous-moment term, together ≈ +13 MHz — restoring the
    classic one-loop splitting ≈ 1052 MHz) and genuinely higher-order
    corrections (≈ +5.5 MHz) are NOT formalized here — the deficit is
    mostly SAME-order 2P physics, not "higher-order terms". The window
    itself remains the committed YAML literal; this theorem constrains it
    (drift outside [1000, 1100] now fails a kernel check) without deriving
    it — hence "bracket", not "*_matches_derived". DERIVED: conjuncts 1-2
    (band membership via `lambShiftLeadingOrder_band`; containment by
    arithmetic). COMMITTED: conjunct 3 reuses `lamb_shift_in_qed_window`.
    Flip test: relocating/widening the window past [1000, 1100], or any
    digit slip in α⁻¹, Ry, or the Bethe log, breaks a conjunct; a realistic
    CODATA update in α's 10th digit does not (correctly). -/
theorem lamb_shift_window_leading_order_bracket :
    lambShiftLeadingOrder_MHz ∈ Set.Icc (1000 : ℝ) 1100 ∧
      Set.Icc (1050 : ℝ) 1065 ⊆ Set.Icc (1000 : ℝ) 1100 ∧
      lamb_shift_2s_2p.consistentWith (Set.Icc 1050 1065) := by
  refine ⟨Set.Icc_subset_Icc (by norm_num) (by norm_num) lambShiftLeadingOrder_band,
    ?_, lamb_shift_in_qed_window⟩
  intro x hx
  rw [Set.mem_Icc] at hx ⊢
  exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

#check lambShiftLeadingOrder_band
#check lamb_shift_window_leading_order_bracket

/-- Bethe logarithm `ln k₀(2,1) = -0.030016709` for the hydrogen `2P` state
(Drake & Swainson, Phys. Rev. A 41, 1243 (1990)). -/
def betheLog2P : ℚ := -30016709 / 1000000000

/-- Same-order (`α(Zα)⁴ m c²`) `2P_{1/2}` radiative shift in MHz:
`(α³/(3π)) · Ry_MHz · (-ln k₀(2,1) - 1/8) ≈ -12.88 MHz`, combining the `2P`
Bethe logarithm and the `j = 1/2, l = 1` anomalous magnetic moment term `-1/8`. -/
noncomputable def lambShift2P12_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 *
    (-(betheLog2P : ℝ) - 1 / 8)

/-- Full one-loop (`α(Zα)⁴ m c²`) `2S_{1/2} - 2P_{1/2}` Lamb shift in MHz:
`E(2S_{1/2}) - E(2P_{1/2}) = lambShiftLeadingOrder_MHz - lambShift2P12_MHz ≈ 1052.2 MHz`. -/
noncomputable def lambShiftOneLoop2S2P_MHz : ℝ :=
  lambShiftLeadingOrder_MHz - lambShift2P12_MHz

/-- Leading-order `2S_{1/2}` electron self-energy contribution (constant `5/6`) in MHz. -/
noncomputable def lambShiftSelfEnergy2S_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 *
    (2 * Real.log ((137035999 : ℝ) / 1000000) - (betheLog2S : ℝ) + 5 / 6)

/-- Leading-order `2S_{1/2}` Uehling vacuum-polarization contribution (constant `-1/5`)
in MHz (`≈ -27.13 MHz`). -/
noncomputable def lambShiftUehling2S_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 3 / (3 * Real.pi) * 3289841960 * (-1 / 5)

/-- Including the same-order `2P_{1/2}` radiative shift (`lambShift2P12_MHz ∈ [-13, -12]` MHz)
places the derived one-loop `2S_{1/2} - 2P_{1/2}` splitting `lambShiftOneLoop2S2P_MHz`
directly inside `LambShiftTest.theoreticalBound` (`[1050, 1065]` MHz) and within
`8` MHz of both `lamb_shift_2s_2p` and `lamb_shift_qed_prediction`. -/
theorem lamb_shift_one_loop_window_matches_derived :
    lambShift2P12_MHz ∈ Set.Icc (-13 : ℝ) (-12) ∧
    lambShiftOneLoop2S2P_MHz ∈ TestablePrediction.theoreticalBound (alpha := LambShiftTest) ∧
    |(lamb_shift_2s_2p.value : ℝ) - lambShiftOneLoop2S2P_MHz| < 8 ∧
    |(lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz| < 8 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  have h2l := Real.log_two_gt_d9
  have h3π : (0 : ℝ) < 3 * Real.pi := by positivity
  have h2P : lambShift2P12_MHz ∈ Set.Icc (-13 : ℝ) (-12) := by
    rw [Set.mem_Icc]
    unfold lambShift2P12_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    simp only [betheLog2P]
    push_cast
    constructor
    · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, le_div_iff₀ h3π]
      nlinarith
    · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_iff₀ h3π]
      nlinarith
  have h2S_lo : (1038 : ℝ) ≤ lambShiftLeadingOrder_MHz := by
    have hsplit : Real.log ((137035999 : ℝ) / 1000000) =
        Real.log ((137035999 : ℝ) / 128000000) + 7 * Real.log 2 := by
      rw [show ((137035999 : ℝ) / 1000000) = (137035999 / 128000000) * 2 ^ 7 by norm_num,
          Real.log_mul (by norm_num) (by positivity), Real.log_pow]
      push_cast; ring
    have hlo : (9035999 / 137035999 : ℝ) ≤ Real.log ((137035999 : ℝ) / 128000000) := by
      have h := Real.one_sub_inv_le_log_of_pos
        (x := ((137035999 : ℝ) / 128000000)) (by norm_num)
      have hinv : (((137035999 : ℝ) / 128000000))⁻¹ = 128000000 / 137035999 := by norm_num
      rw [hinv] at h
      linarith
    have hLlo : (4917969 / 1000000 : ℝ) ≤ Real.log ((137035999 : ℝ) / 1000000) := by
      rw [hsplit]; nlinarith
    unfold lambShiftLeadingOrder_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    simp only [betheLog2S]
    push_cast
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, le_div_iff₀ h3π]
    nlinarith
  have h2S_hi : lambShiftLeadingOrder_MHz ≤ 1041 := lambShiftLeadingOrder_band.2
  have h1loop_lo : (1050 : ℝ) ≤ lambShiftOneLoop2S2P_MHz := by
    unfold lambShiftOneLoop2S2P_MHz
    linarith [h2S_lo, h2P.2]
  have h1loop_hi : lambShiftOneLoop2S2P_MHz ≤ 1054 := by
    unfold lambShiftOneLoop2S2P_MHz
    linarith [h2S_hi, h2P.1]
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨h2P, ?_, ?_, ?_⟩
  · change lambShiftOneLoop2S2P_MHz ∈ Set.Icc (1050 : ℝ) 1065
    rw [Set.mem_Icc]
    exact ⟨h1loop_lo, by linarith [h1loop_hi]⟩
  · rw [abs_lt, hmeas]
    constructor <;> linarith [h1loop_lo, h1loop_hi]
  · rw [abs_lt, hqed]
    constructor <;> linarith [h1loop_lo, h1loop_hi]

/-- Exact additive decomposition of the leading-order `2S_{1/2}` Lamb shift into
the positive electron self-energy piece (`lambShiftSelfEnergy2S_MHz ∈ [1062, 1069]` MHz)
and the negative Uehling vacuum-polarization piece (`lambShiftUehling2S_MHz ∈ [-28, -27]` MHz). -/
theorem lamb_shift_uehling_decomposition_matches_derived :
    lambShiftLeadingOrder_MHz =
      lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz ∧
    lambShiftUehling2S_MHz ∈ Set.Icc (-28 : ℝ) (-27) ∧
    lambShiftSelfEnergy2S_MHz ∈ Set.Icc (1062 : ℝ) 1069 := by
  have hπl := Real.pi_gt_d6
  have hπu := Real.pi_lt_d6
  have h3π : (0 : ℝ) < 3 * Real.pi := by positivity
  have hdecomp : lambShiftLeadingOrder_MHz =
      lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz := by
    unfold lambShiftLeadingOrder_MHz lambShiftSelfEnergy2S_MHz lambShiftUehling2S_MHz
    ring
  have hueh : lambShiftUehling2S_MHz ∈ Set.Icc (-28 : ℝ) (-27) := by
    rw [Set.mem_Icc]
    unfold lambShiftUehling2S_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    constructor
    · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, le_div_iff₀ h3π]
      nlinarith
    · rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_le_iff₀ h3π]
      nlinarith
  have hband := lambShiftLeadingOrder_band
  refine ⟨hdecomp, hueh, ?_⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hdecomp, hband.1, hband.2, hueh.1, hueh.2]

/-- Order-`α(Zα)⁵ m_e c²` relativistic binding correction to the `2S_{1/2}`
    Lamb shift (Baranger, Bethe & Feynman 1953; Karplus, Klein & Schwinger 1952;
    Wichmann & Kroll 1956):
    `α⁴ · Ry_MHz · (427/384 − (1/2) ln 2) ≈ +7.14 MHz`,
    where `π` cancels between the loop factor `α/π` and the `4π` relativistic
    wavefunction factor. -/
noncomputable def lamb_w6_bbfShift2S_MHz : ℝ :=
  ((137035999 : ℝ) / 1000000)⁻¹ ^ 4 * 3289841960 *
    (427 / 384 - Real.log 2 / 2)

/-- Two-term (`α(Zα)⁴ + α(Zα)⁵`) `2S_{1/2} - 2P_{1/2}` Lamb shift in MHz,
    combining `lambShiftOneLoop2S2P_MHz` with `lamb_w6_bbfShift2S_MHz`. -/
noncomputable def lamb_w6_twoTerm2S2P_MHz : ℝ :=
  lambShiftOneLoop2S2P_MHz + lamb_w6_bbfShift2S_MHz

/-- Adding the derived order-`α(Zα)⁵` Baranger-Bethe-Feynman shift
    (`lamb_w6_bbfShift2S_MHz ∈ [7, 7.5]` MHz) to `lambShiftOneLoop2S2P_MHz`
    places `lamb_w6_twoTerm2S2P_MHz` inside both `LambShiftTest.theoreticalBound`
    and `LambShiftQedPredictionTest.theoreticalBound` (`[1050, 1065]` MHz) and
    tightens the residual against both `lamb_shift_2s_2p` and
    `lamb_shift_qed_prediction` from `< 8` MHz to `< 4` MHz. -/
theorem lamb_w6_bbf_relativistic_shift_matches_derived :
    lamb_w6_bbfShift2S_MHz ∈ Set.Icc (7 : ℝ) (15 / 2) ∧
    lamb_w6_twoTerm2S2P_MHz ∈
      TestablePrediction.theoreticalBound (alpha := LambShiftTest) ∧
    |(lamb_shift_2s_2p.value : ℝ) - lamb_w6_twoTerm2S2P_MHz| < 4 ∧
    |(lamb_shift_qed_prediction.value : ℝ) - lamb_w6_twoTerm2S2P_MHz| < 4 := by
  have h2l := Real.log_two_gt_d9
  have h2u := Real.log_two_lt_d9
  have hbbf : lamb_w6_bbfShift2S_MHz ∈ Set.Icc (7 : ℝ) (15 / 2) := by
    rw [Set.mem_Icc]
    unfold lamb_w6_bbfShift2S_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    constructor <;> linarith
  have h1 := lamb_shift_one_loop_window_matches_derived
  have h2P := h1.1
  have h2S_lo : (1038 : ℝ) ≤ lambShiftLeadingOrder_MHz := by
    have hπu := Real.pi_lt_d6
    have h3π : (0 : ℝ) < 3 * Real.pi := by positivity
    have hsplit : Real.log ((137035999 : ℝ) / 1000000) =
        Real.log ((137035999 : ℝ) / 128000000) + 7 * Real.log 2 := by
      rw [show ((137035999 : ℝ) / 1000000) = (137035999 / 128000000) * 2 ^ 7 by norm_num,
          Real.log_mul (by norm_num) (by positivity), Real.log_pow]
      push_cast; ring
    have hlo : (9035999 / 137035999 : ℝ) ≤ Real.log ((137035999 : ℝ) / 128000000) := by
      have h := Real.one_sub_inv_le_log_of_pos
        (x := ((137035999 : ℝ) / 128000000)) (by norm_num)
      have hinv : (((137035999 : ℝ) / 128000000))⁻¹ = 128000000 / 137035999 := by norm_num
      rw [hinv] at h
      linarith
    have hLlo : (4917969 / 1000000 : ℝ) ≤ Real.log ((137035999 : ℝ) / 1000000) := by
      rw [hsplit]; nlinarith
    unfold lambShiftLeadingOrder_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    simp only [betheLog2S]
    push_cast
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, le_div_iff₀ h3π]
    nlinarith
  have h2S_hi : lambShiftLeadingOrder_MHz ≤ 1041 := lambShiftLeadingOrder_band.2
  have h1loop_lo : (1050 : ℝ) ≤ lambShiftOneLoop2S2P_MHz := by
    unfold lambShiftOneLoop2S2P_MHz
    linarith [h2S_lo, h2P.2]
  have h1loop_hi : lambShiftOneLoop2S2P_MHz ≤ 1054 := by
    unfold lambShiftOneLoop2S2P_MHz
    linarith [h2S_hi, h2P.1]
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨hbbf, ?_, ?_, ?_⟩
  · change lamb_w6_twoTerm2S2P_MHz ∈ Set.Icc (1050 : ℝ) 1065
    rw [Set.mem_Icc]
    unfold lamb_w6_twoTerm2S2P_MHz
    constructor <;> linarith [h1loop_lo, h1loop_hi, hbbf.1, hbbf.2]
  · rw [abs_lt, hmeas]
    unfold lamb_w6_twoTerm2S2P_MHz
    constructor <;> linarith [h1loop_lo, h1loop_hi, hbbf.1, hbbf.2]
  · rw [abs_lt, hqed]
    unfold lamb_w6_twoTerm2S2P_MHz
    constructor <;> linarith [h1loop_lo, h1loop_hi, hbbf.1, hbbf.2]

/-- The `2S_{1/2}` electron self-energy alone (`lambShiftSelfEnergy2S_MHz > 1065` MHz)
    overshoots the `LambShiftTest` window `[1050, 1065]` MHz, and the negative
    Uehling vacuum-polarization shift (`lambShiftUehling2S_MHz < -27` MHz)
    combined with `-lambShift2P12_MHz` restores the full one-loop splitting
    `lambShiftOneLoop2S2P_MHz = lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz - lambShift2P12_MHz`
    into `LambShiftQedPredictionTest.theoreticalBound`. -/
theorem lamb_w6_self_energy_uehling_window_matches_derived :
    lambShiftOneLoop2S2P_MHz =
      lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz - lambShift2P12_MHz ∧
    lambShiftSelfEnergy2S_MHz ∉
      TestablePrediction.theoreticalBound (alpha := LambShiftTest) ∧
    lambShiftOneLoop2S2P_MHz ∈
      TestablePrediction.theoreticalBound (alpha := LambShiftQedPredictionTest) ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have hdecomp := lamb_shift_uehling_decomposition_matches_derived
  have h1loop := lamb_shift_one_loop_window_matches_derived
  have hSE_gt : (1065 : ℝ) < lambShiftSelfEnergy2S_MHz := by
    have hπu := Real.pi_lt_d6
    have h2l := Real.log_two_gt_d9
    have h3π : (0 : ℝ) < 3 * Real.pi := by positivity
    have hsplit : Real.log ((137035999 : ℝ) / 1000000) =
        Real.log ((137035999 : ℝ) / 128000000) + 7 * Real.log 2 := by
      rw [show ((137035999 : ℝ) / 1000000) = (137035999 / 128000000) * 2 ^ 7 by norm_num,
          Real.log_mul (by norm_num) (by positivity), Real.log_pow]
      push_cast; ring
    have hlo : (9035999 / 137035999 : ℝ) ≤ Real.log ((137035999 : ℝ) / 128000000) := by
      have h := Real.one_sub_inv_le_log_of_pos
        (x := ((137035999 : ℝ) / 128000000)) (by norm_num)
      have hinv : (((137035999 : ℝ) / 128000000))⁻¹ = 128000000 / 137035999 := by norm_num
      rw [hinv] at h
      linarith
    have hLlo : (4917969 / 1000000 : ℝ) ≤ Real.log ((137035999 : ℝ) / 1000000) := by
      rw [hsplit]; nlinarith
    unfold lambShiftSelfEnergy2S_MHz
    rw [show ((137035999 : ℝ) / 1000000)⁻¹ = 1000000 / 137035999 by norm_num]
    simp only [betheLog2S]
    push_cast
    rw [div_mul_eq_mul_div, div_mul_eq_mul_div, lt_div_iff₀ h3π]
    nlinarith
  refine ⟨?_, ?_, h1loop.2.1, lambShiftQedPredictionTest_consistent⟩
  · unfold lambShiftOneLoop2S2P_MHz
    linarith [hdecomp.1]
  · change ¬ (lambShiftSelfEnergy2S_MHz ∈ Set.Icc (1050 : ℝ) 1065)
    rw [Set.mem_Icc]
    intro hmem
    linarith [hmem.2, hSE_gt]

/-- **Exact prefactor cancellation between the `2S` Uehling vacuum polarization
    shift and the `2P_{1/2}` radiative shift, plus net screening bracket.**
    Proves the exact polynomial identity
    `(-94983291 / 10 ^ 9) * lambShiftUehling2S_MHz = (-1 / 5) * lambShift2P12_MHz`
    (where `α⁻¹`, `π`, and `Ry_MHz` cancel out of the ratio), proves that the
    non-`2S`-self-energy remainder `lambShiftOneLoop2S2P_MHz - lambShiftSelfEnergy2S_MHz`
    equals `lambShiftUehling2S_MHz - lambShift2P12_MHz` and lies in `[-16, -14]` MHz,
    and conjoins `lamb_shift_consistent_with_qed` and `lambShiftTest_consistent`. -/
theorem lamb_w9_uehling_to_2p12_ratio_and_net_screening_matches_derived :
    (-94983291 / 1000000000 : ℝ) * lambShiftUehling2S_MHz =
      (-1 / 5 : ℝ) * lambShift2P12_MHz ∧
    lambShiftOneLoop2S2P_MHz - lambShiftSelfEnergy2S_MHz =
      lambShiftUehling2S_MHz - lambShift2P12_MHz ∧
    lambShiftUehling2S_MHz - lambShift2P12_MHz ∈ Set.Icc (-16 : ℝ) (-14) ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) := by
  have hdecomp := lamb_shift_uehling_decomposition_matches_derived
  have h1loop := lamb_shift_one_loop_window_matches_derived
  refine ⟨?_, ?_, ?_, lamb_shift_consistent_with_qed, lambShiftTest_consistent⟩
  · unfold lambShiftUehling2S_MHz lambShift2P12_MHz betheLog2P
    push_cast
    ring
  · unfold lambShiftOneLoop2S2P_MHz
    linarith [hdecomp.1]
  · rw [Set.mem_Icc]
    constructor <;> linarith [hdecomp.2.1.1, hdecomp.2.1.2, h1loop.1.1, h1loop.1.2]

/-- **Three-stage radiative ladder (`2S` leading order `<` full one-loop `2S–2P`
    `<` two-term with Baranger-Bethe-Feynman `α(Zα)⁵`) and total increment bracket.**
    Proves the strict monotone hierarchy
    `lambShiftLeadingOrder_MHz < lambShiftOneLoop2S2P_MHz < lamb_w6_twoTerm2S2P_MHz`,
    brackets the combined `2P_{1/2}` + `α(Zα)⁵` correction
    `lamb_w6_twoTerm2S2P_MHz - lambShiftLeadingOrder_MHz = -lambShift2P12_MHz + lamb_w6_bbfShift2S_MHz`
    in `[19, 20.5]` MHz, brackets `(lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz`
    in `[16.8, 22.9]` MHz, and conjoins `lamb_shift_falsifies_dirac`. -/
theorem lamb_w9_three_stage_radiative_ladder_matches_derived :
    lambShiftLeadingOrder_MHz < lambShiftOneLoop2S2P_MHz ∧
    lambShiftOneLoop2S2P_MHz < lamb_w6_twoTerm2S2P_MHz ∧
    lamb_w6_twoTerm2S2P_MHz - lambShiftLeadingOrder_MHz =
      -lambShift2P12_MHz + lamb_w6_bbfShift2S_MHz ∧
    lamb_w6_twoTerm2S2P_MHz - lambShiftLeadingOrder_MHz ∈
      Set.Icc (19 : ℝ) (41 / 2) ∧
    (lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz ∈
      Set.Icc (168 / 10 : ℝ) (229 / 10) ∧
    ¬ lamb_shift_2s_2p.consistentWith (Set.Icc (0 : ℝ) 1) := by
  have h2S := lambShiftLeadingOrder_band
  have h1loop := lamb_shift_one_loop_window_matches_derived
  have hbbf := lamb_w6_bbf_relativistic_shift_matches_derived
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨?_, ?_, ?_, ?_, ?_, lamb_shift_falsifies_dirac⟩
  · unfold lambShiftOneLoop2S2P_MHz
    linarith [h1loop.1.2]
  · unfold lamb_w6_twoTerm2S2P_MHz
    linarith [hbbf.1.1]
  · unfold lamb_w6_twoTerm2S2P_MHz lambShiftOneLoop2S2P_MHz
    ring
  · unfold lamb_w6_twoTerm2S2P_MHz lambShiftOneLoop2S2P_MHz
    rw [Set.mem_Icc]
    constructor <;> linarith [h1loop.1.1, h1loop.1.2, hbbf.1.1, hbbf.1.2]
  · rw [Set.mem_Icc, hqed]
    constructor <;> linarith [h2S.1, h2S.2]

/-- **Four-piece radiative decomposition of `lamb_w6_twoTerm2S2P_MHz` and net
    non-self-energy offset.**
    Proves the exact decomposition
    `lamb_w6_twoTerm2S2P_MHz = lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz - lambShift2P12_MHz + lamb_w6_bbfShift2S_MHz`,
    brackets the combined Uehling + `2P_{1/2}` + Baranger-Bethe-Feynman offset
    `lamb_w6_twoTerm2S2P_MHz - lambShiftSelfEnergy2S_MHz` in `[-9, -6.5]` MHz,
    and conjoins `LambShiftTest` and `LambShiftQedPredictionTest` consistency. -/
theorem lamb_w14_four_piece_two_term_decomposition_matches_derived :
    lamb_w6_twoTerm2S2P_MHz =
      lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz -
        lambShift2P12_MHz + lamb_w6_bbfShift2S_MHz ∧
    lamb_w6_twoTerm2S2P_MHz - lambShiftSelfEnergy2S_MHz =
      lambShiftUehling2S_MHz - lambShift2P12_MHz + lamb_w6_bbfShift2S_MHz ∧
    lamb_w6_twoTerm2S2P_MHz - lambShiftSelfEnergy2S_MHz ∈
      Set.Icc (-9 : ℝ) (-13 / 2) ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have h1 := lamb_w6_self_energy_uehling_window_matches_derived.1
  have hscr := lamb_w9_uehling_to_2p12_ratio_and_net_screening_matches_derived.2.2.1
  have hbbf := lamb_w6_bbf_relativistic_shift_matches_derived.1
  refine ⟨?_, ?_, ?_, lambShiftTest_consistent, lambShiftQedPredictionTest_consistent⟩
  · unfold lamb_w6_twoTerm2S2P_MHz
    linarith [h1]
  · unfold lamb_w6_twoTerm2S2P_MHz
    linarith [h1]
  · unfold lamb_w6_twoTerm2S2P_MHz
    rw [Set.mem_Icc]
    constructor <;> linarith [h1, hscr.1, hscr.2, hbbf.1, hbbf.2]

/-- **Exact `12` kHz central-value offset and `1` kHz 1σ overlap sliver between
    Lundeen–Pipkin (`1057.845 ± 0.009` MHz) and QED theory (`1057.833 ± 0.004` MHz).**
    Proves the central difference `12 / 1000` MHz, the overlap width `1 / 1000` MHz
    between `[1057.836, 1057.854]` and `[1057.829, 1057.837]`, that the midpoint
    `2115673 / 2000 = 1057.8365` MHz belongs to both intervals, and conjoins
    `¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction`. -/
theorem lamb_w14_experiment_theory_overlap_sliver_matches_derived :
    (lamb_shift_2s_2p.value : ℝ) - lamb_shift_qed_prediction.value = 12 / 1000 ∧
    ((lamb_shift_qed_prediction.value : ℝ) + lamb_shift_qed_prediction.uncertainty) -
      ((lamb_shift_2s_2p.value : ℝ) - lamb_shift_2s_2p.uncertainty) = 1 / 1000 ∧
    (2115673 / 2000 : ℝ) ∈ lamb_shift_2s_2p.interval ∧
    (2115673 / 2000 : ℝ) ∈ lamb_shift_qed_prediction.interval ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction := by
  refine ⟨?_, ?_, ?_, ?_, lamb_shift_consistent_with_qed⟩
  · simp only [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num
  · simp only [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num
  · simp only [Measurement.interval, lamb_shift_2s_2p, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [Measurement.interval, lamb_shift_qed_prediction, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived `2S` self-energy overshoot `[6.5, 9]` MHz above `lamb_w6_twoTerm2S2P_MHz`
    and tight `[1054, 1061.5]` MHz two-term Lamb shift enclosure.**
    Proves `lambShiftSelfEnergy2S_MHz - lamb_w6_twoTerm2S2P_MHz = -lambShiftUehling2S_MHz + lambShift2P12_MHz - lamb_w6_bbfShift2S_MHz`,
    brackets this net screening-minus-relativistic excess in `[13 / 2, 9]` MHz,
    encloses `lamb_w6_twoTerm2S2P_MHz` in `[1054, 2123 / 2]` MHz, and conjoins
    `LambShiftTest` consistency. -/
theorem lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived :
    lambShiftSelfEnergy2S_MHz - lamb_w6_twoTerm2S2P_MHz =
      -lambShiftUehling2S_MHz + lambShift2P12_MHz - lamb_w6_bbfShift2S_MHz ∧
    lambShiftSelfEnergy2S_MHz - lamb_w6_twoTerm2S2P_MHz ∈
      Set.Icc (13 / 2 : ℝ) 9 ∧
    lamb_w6_twoTerm2S2P_MHz ∈ Set.Icc (1054 : ℝ) (2123 / 2) ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) := by
  have h14 := lamb_w14_four_piece_two_term_decomposition_matches_derived
  have hscr := Set.mem_Icc.mp h14.2.2.1
  have h2S := lambShiftLeadingOrder_band
  have h9 := Set.mem_Icc.mp lamb_w9_three_stage_radiative_ladder_matches_derived.2.2.2.1
  refine ⟨by linarith [h14.1], ?_, ?_, lambShiftTest_consistent⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [hscr.1, hscr.2]
  · rw [Set.mem_Icc]
    constructor <;> linarith [h2S.1, h2S.2, h9.1, h9.2]

/-- **Derived `(1σ, √2 σ)` quadrature tension bracket and ppm relative uncertainties
    of Lundeen–Pipkin (`8.5` ppm) and QED theory (`3.8` ppm).**
    Proves that the squared difference `(L_exp - L_QED)² = 144 × 10⁻⁶` MHz² lies strictly
    between `1 × (σ_exp² + σ_QED²) = 97 × 10⁻⁶` MHz² and `2 × (σ_exp² + σ_QED²) = 194 × 10⁻⁶` MHz²,
    brackets `σ_exp / L_exp` in `[85 / 10 ^ 7, 86 / 10 ^ 7]` and `σ_QED / L_QED` in
    `[37 / 10 ^ 7, 38 / 10 ^ 7]`, and conjoins `¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction`. -/
theorem lamb_w18_quadrature_tension_and_ppm_precision_matches_derived :
    (lamb_shift_2s_2p.uncertainty : ℝ) ^ 2 +
      (lamb_shift_qed_prediction.uncertainty : ℝ) ^ 2 <
      ((lamb_shift_2s_2p.value : ℝ) - lamb_shift_qed_prediction.value) ^ 2 ∧
    ((lamb_shift_2s_2p.value : ℝ) - lamb_shift_qed_prediction.value) ^ 2 <
      2 * ((lamb_shift_2s_2p.uncertainty : ℝ) ^ 2 +
        (lamb_shift_qed_prediction.uncertainty : ℝ) ^ 2) ∧
    (lamb_shift_2s_2p.uncertainty : ℝ) / lamb_shift_2s_2p.value ∈
      Set.Icc (85 / 10 ^ 7 : ℝ) (86 / 10 ^ 7) ∧
    (lamb_shift_qed_prediction.uncertainty : ℝ) / lamb_shift_qed_prediction.value ∈
      Set.Icc (37 / 10 ^ 7 : ℝ) (38 / 10 ^ 7) ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction := by
  refine ⟨?_, ?_, ?_, ?_, lamb_shift_consistent_with_qed⟩
  · simp only [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num
  · simp only [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num
  · rw [Set.mem_Icc]; simp only [lamb_shift_2s_2p]; norm_num
  · rw [Set.mem_Icc]; simp only [lamb_shift_qed_prediction]; norm_num

/-- **Derived pure-`2S` two-term (`α(Zα)⁴ + α(Zα)⁵`) window `[1042, 1048.5]` MHz
    and isolation of the `-lambShift2P12_MHz ∈ [12, 13]` MHz `2P_{1/2}` contribution.**
    Proves `lamb_w6_twoTerm2S2P_MHz - (lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz) = -lambShift2P12_MHz`
    and `lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz = lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz`,
    encloses `lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz` in `[1042, 2097 / 2]` MHz
    and `-lambShift2P12_MHz` in `[12, 13]` MHz, and conjoins `LambShiftTest` consistency. -/
theorem lamb_w22_pure_2s_two_term_and_2p12_isolation_matches_derived :
    lamb_w6_twoTerm2S2P_MHz -
      (lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz) =
      -lambShift2P12_MHz ∧
    lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz =
      lambShiftSelfEnergy2S_MHz + lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz ∧
    lambShiftLeadingOrder_MHz + lamb_w6_bbfShift2S_MHz ∈
      Set.Icc (1042 : ℝ) (2097 / 2) ∧
    -lambShift2P12_MHz ∈ Set.Icc (12 : ℝ) 13 ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) := by
  have h2S := lambShiftLeadingOrder_band
  have hbbf := lamb_w6_bbf_relativistic_shift_matches_derived.1
  have h2P := lamb_shift_one_loop_window_matches_derived.1
  have hdecomp := lamb_shift_uehling_decomposition_matches_derived.1
  refine ⟨by unfold lamb_w6_twoTerm2S2P_MHz lambShiftOneLoop2S2P_MHz; ring,
    by linarith [hdecomp], ?_, ?_, lambShiftTest_consistent⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [h2S.1, h2S.2, hbbf.1, hbbf.2]
  · rw [Set.mem_Icc]
    constructor <;> linarith [h2P.1, h2P.2]

/-- **Derived two-term reference cancellation in `L_exp - L_QED = 12` kHz and explicit
    `[-3.655, 3.845]` MHz / `[-3.667, 3.833]` MHz post-two-term residual enclosures.**
    Proves that subtracting `lamb_w6_twoTerm2S2P_MHz` from both `lamb_shift_2s_2p.value`
    and `lamb_shift_qed_prediction.value` yields `12 / 1000` MHz, encloses
    `lamb_shift_2s_2p.value - lamb_w6_twoTerm2S2P_MHz` in `[-3655 / 1000, 3845 / 1000]` MHz
    and `lamb_shift_qed_prediction.value - lamb_w6_twoTerm2S2P_MHz` in
    `[-3667 / 1000, 3833 / 1000]` MHz, and conjoins `lamb_shift_consistent_with_qed`
    and `LambShiftQedPredictionTest` consistency. -/
theorem lamb_w22_two_term_residuals_and_experiment_theory_difference_matches_derived :
    ((lamb_shift_2s_2p.value : ℝ) - lamb_w6_twoTerm2S2P_MHz) -
      ((lamb_shift_qed_prediction.value : ℝ) - lamb_w6_twoTerm2S2P_MHz) =
      12 / 1000 ∧
    (lamb_shift_2s_2p.value : ℝ) - lamb_w6_twoTerm2S2P_MHz ∈
      Set.Icc (-3655 / 1000 : ℝ) (3845 / 1000) ∧
    (lamb_shift_qed_prediction.value : ℝ) - lamb_w6_twoTerm2S2P_MHz ∈
      Set.Icc (-3667 / 1000 : ℝ) (3833 / 1000) ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have h18 := Set.mem_Icc.mp
    lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived.2.2.1
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨by rw [hmeas, hqed]; ring, ?_, ?_,
    lamb_shift_consistent_with_qed,
    lambShiftQedPredictionTest_consistent⟩
  · rw [Set.mem_Icc, hmeas]
    constructor <;> linarith [h18.1, h18.2]
  · rw [Set.mem_Icc, hqed]
    constructor <;> linarith [h18.1, h18.2]

/-- **Derived unscreened `2S–2P_{1/2}` self-energy splitting `[1074, 1082]` MHz and
    net Uehling + Baranger–Bethe–Feynman shift `[-21, -19.5]` MHz.**
    Proves `lamb_w6_twoTerm2S2P_MHz - (lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz) = lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz`
    and `lambShiftOneLoop2S2P_MHz - lambShiftUehling2S_MHz = lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz`,
    encloses `lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz` in `[-21, -39 / 2]` MHz
    and `lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz` in `[1074, 1082]` MHz, and conjoins
    `LambShiftTest` and `LambShiftQedPredictionTest` consistency. -/
theorem lamb_w26_self_energy_plus_2p12_and_uehling_bbf_net_screening_matches_derived :
    lamb_w6_twoTerm2S2P_MHz -
      (lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz) =
      lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz ∧
    lambShiftOneLoop2S2P_MHz - lambShiftUehling2S_MHz =
      lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz ∧
    lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz ∈
      Set.Icc (-21 : ℝ) (-39 / 2) ∧
    lambShiftSelfEnergy2S_MHz - lambShift2P12_MHz ∈
      Set.Icc (1074 : ℝ) 1082 ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have h14 := lamb_w14_four_piece_two_term_decomposition_matches_derived.1
  have h6 := lamb_w6_self_energy_uehling_window_matches_derived.1
  have hdecomp := lamb_shift_uehling_decomposition_matches_derived
  have hueh := Set.mem_Icc.mp hdecomp.2.1
  have hse := Set.mem_Icc.mp hdecomp.2.2
  have hbbf := Set.mem_Icc.mp lamb_w6_bbf_relativistic_shift_matches_derived.1
  have h2P := lamb_shift_one_loop_window_matches_derived.1
  refine ⟨by linarith [h14], by linarith [h6], ?_, ?_,
    lambShiftTest_consistent, lambShiftQedPredictionTest_consistent⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [hueh.1, hueh.2, hbbf.1, hbbf.2]
  · rw [Set.mem_Icc]
    constructor <;> linarith [hse.1, hse.2, h2P.1, h2P.2]

/-- **Derived one-loop vs two-term residual reduction by `lamb_w6_bbfShift2S_MHz`,
    Lundeen–Pipkin post-leading-order excess `[16.845, 22.845]` MHz, and `14` kHz 2σ overlap.**
    Proves that subtracting the two-term residual from the one-loop residual for both
    `lamb_shift_2s_2p.value` and `lamb_shift_qed_prediction.value` isolates `lamb_w6_bbfShift2S_MHz`,
    encloses `(lamb_shift_2s_2p.value : ℝ) - lambShiftLeadingOrder_MHz` in
    `[16845 / 1000, 22845 / 1000]` MHz, proves the 2σ overlap width `14 / 1000` MHz
    between `lamb_shift_2s_2p` and `lamb_shift_qed_prediction`, and conjoins
    `lamb_shift_consistent_with_qed`. -/
theorem lamb_w26_one_loop_vs_two_term_experiment_residuals_and_shift_matches_derived :
    ((lamb_shift_2s_2p.value : ℝ) - lambShiftOneLoop2S2P_MHz) -
      ((lamb_shift_2s_2p.value : ℝ) - lamb_w6_twoTerm2S2P_MHz) =
      lamb_w6_bbfShift2S_MHz ∧
    ((lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz) -
      ((lamb_shift_qed_prediction.value : ℝ) - lamb_w6_twoTerm2S2P_MHz) =
      lamb_w6_bbfShift2S_MHz ∧
    (lamb_shift_2s_2p.value : ℝ) - lambShiftLeadingOrder_MHz ∈
      Set.Icc (16845 / 1000 : ℝ) (22845 / 1000) ∧
    ((lamb_shift_qed_prediction.value : ℝ) + 2 * lamb_shift_qed_prediction.uncertainty) -
      ((lamb_shift_2s_2p.value : ℝ) - 2 * lamb_shift_2s_2p.uncertainty) = 14 / 1000 ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction := by
  have h2S := lambShiftLeadingOrder_band
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  refine ⟨by unfold lamb_w6_twoTerm2S2P_MHz; ring,
    by unfold lamb_w6_twoTerm2S2P_MHz; ring,
    ?_,
    by simp [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num,
    lamb_shift_consistent_with_qed⟩
  rw [Set.mem_Icc, hmeas]
  constructor <;> linarith [h2S.1, h2S.2]

/-- **Derived positive `2S` radiative sum `lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz`
    in `[1069, 1076.5]` MHz and net screening-minus-`2P_{1/2}` isolation.**
    Proves `lamb_w6_twoTerm2S2P_MHz - (lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz) = lambShiftUehling2S_MHz - lambShift2P12_MHz`
    and `(lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz) - lambShiftLeadingOrder_MHz = -lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz`,
    encloses `lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz` in `[1069, 2153 / 2]` MHz
    and `-lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz` in `[34, 71 / 2]` MHz, and
    conjoins `LambShiftTest` and `LambShiftQedPredictionTest` consistency. -/
theorem lamb_w30_self_energy_plus_bbf_and_net_screening_isolation_matches_derived :
    lamb_w6_twoTerm2S2P_MHz -
      (lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz) =
      lambShiftUehling2S_MHz - lambShift2P12_MHz ∧
    (lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz) -
      lambShiftLeadingOrder_MHz =
      -lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz ∧
    lambShiftSelfEnergy2S_MHz + lamb_w6_bbfShift2S_MHz ∈
      Set.Icc (1069 : ℝ) (2153 / 2) ∧
    -lambShiftUehling2S_MHz + lamb_w6_bbfShift2S_MHz ∈
      Set.Icc (34 : ℝ) (71 / 2) ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have h14 := lamb_w14_four_piece_two_term_decomposition_matches_derived.1
  have hdecomp := lamb_shift_uehling_decomposition_matches_derived
  have hueh := Set.mem_Icc.mp hdecomp.2.1
  have hse := Set.mem_Icc.mp hdecomp.2.2
  have hbbf := Set.mem_Icc.mp lamb_w6_bbf_relativistic_shift_matches_derived.1
  refine ⟨by linarith [h14], by linarith [hdecomp.1], ?_, ?_,
    lambShiftTest_consistent, lambShiftQedPredictionTest_consistent⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [hse.1, hse.2, hbbf.1, hbbf.2]
  · rw [Set.mem_Icc]
    constructor <;> linarith [hueh.1, hueh.2, hbbf.1, hbbf.2]

/-- **Derived QED post-leading-order residual `[16.833, 22.833]` MHz, Lundeen–Pipkin
    post-one-loop residual `[3.845, 10.845]` MHz, and `1057.839` MHz / `27` kHz 3σ overlap.**
    Proves that subtracting the one-loop residual from the leading-order `2S` residual
    isolates `-lambShift2P12_MHz`, encloses `(lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz`
    in `[16833 / 1000, 22833 / 1000]` MHz and `(lamb_shift_2s_2p.value : ℝ) - lambShiftOneLoop2S2P_MHz`
    in `[3845 / 1000, 10845 / 1000]` MHz, evaluates the exact midpoint `1057839 / 1000` MHz
    and 3σ overlap width `27 / 1000` MHz, and conjoins `lamb_shift_consistent_with_qed`. -/
theorem lamb_w30_qed_post_leading_order_and_one_loop_residuals_plus_midpoint_matches_derived :
    ((lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz) -
      ((lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz) =
      -lambShift2P12_MHz ∧
    (lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz ∈
      Set.Icc (16833 / 1000 : ℝ) (22833 / 1000) ∧
    (lamb_shift_2s_2p.value : ℝ) - lambShiftOneLoop2S2P_MHz ∈
      Set.Icc (3845 / 1000 : ℝ) (10845 / 1000) ∧
    ((lamb_shift_2s_2p.value : ℝ) + lamb_shift_qed_prediction.value) / 2 =
      1057839 / 1000 ∧
    ((lamb_shift_qed_prediction.value : ℝ) + 3 * lamb_shift_qed_prediction.uncertainty) -
      ((lamb_shift_2s_2p.value : ℝ) - 3 * lamb_shift_2s_2p.uncertainty) = 27 / 1000 ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction := by
  have h2S := lambShiftLeadingOrder_band
  have h2P := Set.mem_Icc.mp lamb_shift_one_loop_window_matches_derived.1
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨by unfold lambShiftOneLoop2S2P_MHz; ring, ?_, ?_,
    by simp [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num,
    by simp [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num,
    lamb_shift_consistent_with_qed⟩
  · rw [Set.mem_Icc, hqed]
    constructor <;> linarith [h2S.1, h2S.2]
  · unfold lambShiftOneLoop2S2P_MHz
    rw [Set.mem_Icc, hmeas]
    constructor <;> linarith [h2S.1, h2S.2, h2P.1, h2P.2]

/-- **Derived one-loop and leading-order reference cancellations in `L_exp - L_QED = 12` kHz,
    QED post-one-loop residual `[3.833, 10.833]` MHz, and `40` kHz 4σ overlap.**
    Proves that subtracting either `lambShiftOneLoop2S2P_MHz` or `lambShiftLeadingOrder_MHz`
    from `lamb_shift_2s_2p.value` and `lamb_shift_qed_prediction.value` preserves their
    `12 / 1000` MHz difference, encloses `(lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz`
    in `[3833 / 1000, 10833 / 1000]` MHz, evaluates the 4σ overlap width `40 / 1000` MHz,
    and conjoins `lamb_shift_consistent_with_qed`. -/
theorem lamb_w34_qed_1loop_res_matches_derived :
    ((lamb_shift_2s_2p.value : ℝ) - lambShiftOneLoop2S2P_MHz) -
      ((lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz) =
      12 / 1000 ∧
    ((lamb_shift_2s_2p.value : ℝ) - lambShiftLeadingOrder_MHz) -
      ((lamb_shift_qed_prediction.value : ℝ) - lambShiftLeadingOrder_MHz) =
      12 / 1000 ∧
    (lamb_shift_qed_prediction.value : ℝ) - lambShiftOneLoop2S2P_MHz ∈
      Set.Icc (3833 / 1000 : ℝ) (10833 / 1000) ∧
    ((lamb_shift_qed_prediction.value : ℝ) + 4 * lamb_shift_qed_prediction.uncertainty) -
      ((lamb_shift_2s_2p.value : ℝ) - 4 * lamb_shift_2s_2p.uncertainty) = 40 / 1000 ∧
    ¬ lamb_shift_2s_2p.disjointFrom lamb_shift_qed_prediction := by
  have h2S := lambShiftLeadingOrder_band
  have h2P := Set.mem_Icc.mp lamb_shift_one_loop_window_matches_derived.1
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨by rw [hmeas, hqed]; ring, by rw [hmeas, hqed]; ring, ?_,
    by simp [lamb_shift_2s_2p, lamb_shift_qed_prediction]; norm_num,
    lamb_shift_consistent_with_qed⟩
  unfold lambShiftOneLoop2S2P_MHz
  rw [Set.mem_Icc, hqed]
  constructor <;> linarith [h2S.1, h2S.2, h2P.1, h2P.2]

/-- **Derived experiment–theory midpoint residuals above the two-term and one-loop
    QED sums `[-3.661, 3.839]` MHz and `[3.839, 10.839]` MHz.**
    Proves that the midpoint residual above `lamb_w6_twoTerm2S2P_MHz` equals the average
    of the Lundeen–Pipkin and QED two-term residuals, encloses that midpoint two-term
    residual in `[-3661 / 1000, 3839 / 1000]` MHz and the midpoint one-loop residual in
    `[3839 / 1000, 10839 / 1000]` MHz, and conjoins `LambShiftTest` and
    `LambShiftQedPredictionTest` consistency. -/
theorem lamb_w34_mid_residuals_matches_derived :
    (((lamb_shift_2s_2p.value : ℝ) + lamb_shift_qed_prediction.value) / 2) -
      lamb_w6_twoTerm2S2P_MHz =
      (((lamb_shift_2s_2p.value : ℝ) - lamb_w6_twoTerm2S2P_MHz) +
        ((lamb_shift_qed_prediction.value : ℝ) - lamb_w6_twoTerm2S2P_MHz)) / 2 ∧
    (((lamb_shift_2s_2p.value : ℝ) + lamb_shift_qed_prediction.value) / 2) -
      lamb_w6_twoTerm2S2P_MHz ∈
      Set.Icc (-3661 / 1000 : ℝ) (3839 / 1000) ∧
    (((lamb_shift_2s_2p.value : ℝ) + lamb_shift_qed_prediction.value) / 2) -
      lambShiftOneLoop2S2P_MHz ∈
      Set.Icc (3839 / 1000 : ℝ) (10839 / 1000) ∧
    TestablePrediction.isConsistent (alpha := LambShiftTest) ∧
    TestablePrediction.isConsistent (alpha := LambShiftQedPredictionTest) := by
  have h18 := Set.mem_Icc.mp
    lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived.2.2.1
  have h2S := lambShiftLeadingOrder_band
  have h2P := Set.mem_Icc.mp lamb_shift_one_loop_window_matches_derived.1
  have hmeas : (lamb_shift_2s_2p.value : ℝ) = 1057845 / 1000 := by
    simp [lamb_shift_2s_2p]
  have hqed : (lamb_shift_qed_prediction.value : ℝ) = 1057833 / 1000 := by
    simp [lamb_shift_qed_prediction]
  refine ⟨by ring, ?_, ?_, lambShiftTest_consistent, lambShiftQedPredictionTest_consistent⟩
  · rw [Set.mem_Icc, hmeas, hqed]
    constructor <;> linarith [h18.1, h18.2]
  · unfold lambShiftOneLoop2S2P_MHz
    rw [Set.mem_Icc, hmeas, hqed]
    constructor <;> linarith [h2S.1, h2S.2, h2P.1, h2P.2]

#check lamb_shift_one_loop_window_matches_derived
#check lamb_shift_uehling_decomposition_matches_derived
#check lamb_w6_bbfShift2S_MHz
#check lamb_w6_twoTerm2S2P_MHz
#check lamb_w6_bbf_relativistic_shift_matches_derived
#check lamb_w6_self_energy_uehling_window_matches_derived
#check lamb_w9_uehling_to_2p12_ratio_and_net_screening_matches_derived
#check lamb_w9_three_stage_radiative_ladder_matches_derived
#check lamb_w14_four_piece_two_term_decomposition_matches_derived
#check lamb_w14_experiment_theory_overlap_sliver_matches_derived
#check lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived
#check lamb_w18_quadrature_tension_and_ppm_precision_matches_derived
#check lamb_w22_pure_2s_two_term_and_2p12_isolation_matches_derived
#check lamb_w22_two_term_residuals_and_experiment_theory_difference_matches_derived
#check lamb_w26_self_energy_plus_2p12_and_uehling_bbf_net_screening_matches_derived
#check lamb_w26_one_loop_vs_two_term_experiment_residuals_and_shift_matches_derived
#check lamb_w30_self_energy_plus_bbf_and_net_screening_isolation_matches_derived
#check lamb_w30_qed_post_leading_order_and_one_loop_residuals_plus_midpoint_matches_derived
#check lamb_w34_qed_1loop_res_matches_derived
#check lamb_w34_mid_residuals_matches_derived

assert_pure_kernel lamb_shift_one_loop_window_matches_derived
assert_pure_kernel lamb_shift_uehling_decomposition_matches_derived
assert_pure_kernel lamb_w6_bbf_relativistic_shift_matches_derived
assert_pure_kernel lamb_w6_self_energy_uehling_window_matches_derived
assert_pure_kernel lamb_w9_uehling_to_2p12_ratio_and_net_screening_matches_derived
assert_pure_kernel lamb_w9_three_stage_radiative_ladder_matches_derived
assert_pure_kernel lamb_w14_four_piece_two_term_decomposition_matches_derived
assert_pure_kernel lamb_w14_experiment_theory_overlap_sliver_matches_derived
assert_pure_kernel lamb_w18_self_energy_screening_excess_and_two_term_window_matches_derived
assert_pure_kernel lamb_w18_quadrature_tension_and_ppm_precision_matches_derived
assert_pure_kernel lamb_w22_pure_2s_two_term_and_2p12_isolation_matches_derived
assert_pure_kernel lamb_w22_two_term_residuals_and_experiment_theory_difference_matches_derived
assert_pure_kernel lamb_w26_self_energy_plus_2p12_and_uehling_bbf_net_screening_matches_derived
assert_pure_kernel lamb_w26_one_loop_vs_two_term_experiment_residuals_and_shift_matches_derived
assert_pure_kernel lamb_w30_self_energy_plus_bbf_and_net_screening_isolation_matches_derived
assert_pure_kernel lamb_w30_qed_post_leading_order_and_one_loop_residuals_plus_midpoint_matches_derived
assert_pure_kernel lamb_w34_qed_1loop_res_matches_derived
assert_pure_kernel lamb_w34_mid_residuals_matches_derived

end PhysProof


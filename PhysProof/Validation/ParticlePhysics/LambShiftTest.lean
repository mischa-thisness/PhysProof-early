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
- `lamb_shift_consistent_with_qed` : measured and predicted 1-sigma intervals overlap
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

PAPER: Lamb & Retherford, "Fine Structure of the Hydrogen Atom by a Microwave Method", Phys. Rev. 72, 241 (1947)
  url: https://doi.org/10.1103/PhysRev.72.241
  doi: 10.1103/PhysRev.72.241
  cited_by: 2100
  "First observation of the Lamb shift: experimental impetus for renormalized QED"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction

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
    of the classic QED radiative correction. -/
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

    Formally: QED upper (1057837/1000) > measured lower (1057836/1000). -/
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

end PhysProof

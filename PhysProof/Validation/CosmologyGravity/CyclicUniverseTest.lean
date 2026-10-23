/- @dashboard
id: cyclic_universe_test
label: Quantum Cyclic Universe Validation
domain: cosmology_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction, cyclic_universe_bb_bound
desc: Empirical grounding of Carroll-Diachenko-Dulani (2026) finite-dimensional quantum cyclic cosmology — de Sitter entropy, de Sitter temperature, observable-universe entropy — plus the kernel-checked Boltzmann-Brain-avoidance window.
relevance: The Carroll-Diachenko-Dulani quantum cyclic universe (arXiv:2605.30405) is a finite-dimensional Hilbert-space cosmology whose Hilbert dimension is set by the de Sitter entropy, D ~ e^(S_dS), with S_dS ~ 10^122 fixed by the measured cosmological constant. This file grounds the model's three cosmological input scales in real measurements: the de Sitter (Gibbons-Hawking) entropy log10 S_dS ~ 122 (from Planck 2018 dark energy), the de Sitter temperature log10(T_dS/eV) ~ -33 (Gibbons-Hawking 1977 with the Planck Hubble rate), and the observable-universe entropy log10 S ~ 104 (Egan-Lineweaver 2010). It then proves the order hierarchy S_dS >> S_universe (the Hilbert space dwarfs everything we can see) and exhibits the kernel-checked Boltzmann-Brain-avoidance window 10^10 < e^(10^66) from CyclicUniverse.BoltzmannBrainBound. The paper's rigorous core (exact periodicity from a commensurable spectrum, the exact entropy excursion) is formalised in PhysProof/Physics/Cosmology/CyclicUniverse/; its conjectural reach (the de Sitter spacetime map, the origin of commensurability) is preserved as open.
diffRationale: Easy. Three Measurement definitions (log10-encoded cosmological scales) with norm_num consistency proofs, an order-hierarchy theorem, three TestablePrediction instances, and a combined theorem importing the already-proved CyclicUniverse.bb_window_nonempty. No new axioms, no sorrys.
ref: Planck Collaboration A&A 641 A6 (2020); Gibbons-Hawking Phys Rev D 15 (1977); Egan-Lineweaver ApJ 710 (2010); Carroll-Diachenko-Dulani arXiv:2605.30405 (2026)
url: https://arxiv.org/abs/2605.30405
links:
  - Carroll, Diachenko, Dulani 2026: Toward a Phenomenologically Acceptable Quantum Cyclic Universe | https://arxiv.org/abs/2605.30405 | paper
  - Gibbons, Hawking 1977: Cosmological event horizons, thermodynamics, and particle creation | https://doi.org/10.1103/PhysRevD.15.2738 | paper
  - Egan, Lineweaver 2010: A Larger Estimate of the Entropy of the Universe | https://arxiv.org/abs/0909.3983 | paper
  - Planck Collaboration 2020: Planck 2018 results. VI. Cosmological parameters | https://arxiv.org/abs/1807.06209 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: de_sitter_entropy_log10
  display_name: "de Sitter (Gibbons-Hawking) entropy, log10 S_dS/k_B"
  lean_def: de_sitter_entropy_log10
  value: 122.0
  uncertainty: 1.0
  unit: "log10(dimensionless)"
  theory_bound: "[118, 126]"
  theory_bound_name: "de Sitter entropy from measured Lambda"
  pass: true
  reference: "Planck Collaboration, A&A 641, A6 (2020); S_dS = 3 pi / (Lambda G hbar)"
  doi: "10.1051/0004-6361/201833910"
  year: 2020
  lab: "Planck"
- name: de_sitter_temperature_log10_eV
  display_name: "de Sitter (Gibbons-Hawking) temperature, log10(T_dS/eV)"
  lean_def: de_sitter_temperature_log10_eV
  value: -33.0
  uncertainty: 1.0
  unit: "log10(eV)"
  theory_bound: "[-35, -31]"
  theory_bound_name: "Gibbons-Hawking T = H/2pi (prose scale H0; kernel derivation at H_inf = sqrt(Lambda/3))"
  pass: true
  reference: "Gibbons & Hawking, Phys. Rev. D 15, 2738 (1977)"
  doi: "10.1103/PhysRevD.15.2738"
  year: 1977
  lab: "theory + Planck"
- name: observable_universe_entropy_log10
  display_name: "Observable-universe entropy, log10 S/k_B (Egan-Lineweaver 2010)"
  lean_def: observable_universe_entropy_log10
  value: 104.0
  uncertainty: 1.0
  unit: "log10(dimensionless)"
  theory_bound: "[100, 108]"
  theory_bound_name: "Egan-Lineweaver entropy budget (SMBH-dominated)"
  pass: true
  reference: "Egan & Lineweaver, ApJ 710, 1825 (2010)"
  doi: "10.1088/0004-637X/710/2/1825"
  year: 2010
  lab: "Egan-Lineweaver"
-/

/- PLAIN
Picture a library so vast that the number of different books it could ever shelve towers over every book that has actually been printed. This file writes down three measured numbers — how big the universe's full **de Sitter entropy** ('could-hold' shelf capacity) is, how cold its horizon is, and how much stuff we can actually see — checks each one falls inside its allowed range, proves the 'could-hold' number dwarfs the 'actually-printed' one, and then re-computes TWO of the three straight from physics formulas instead of trusting the typed-in figures: the towering shelf capacity AND the faint horizon temperature, both from the single measured cosmological constant.
confidence: 67
breaks: Bar heights flatten that these are log10 exponents (real gap ~18 orders of magnitude, and one scale is negative), and the picture drops the cyclic-universe and Boltzmann-Brain physics that motivates the comparison.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="70" x2="50" y2="70" stroke="var(--text2)"/>
  <rect x="12" y="12" width="14" height="58" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="12" y1="31" x2="26" y2="31" stroke="var(--green)" stroke-width="1.1"/>
  <line x1="12" y1="50" x2="26" y2="50" stroke="var(--green)" stroke-width="1.1"/>
  <line x1="15" y1="7" x2="23" y2="7" stroke="var(--green)"/>
  <circle cx="19" cy="4" r="1.3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="19" cy="10" r="1.3" fill="var(--green)" stroke="var(--green)"/>
  <rect x="34" y="54" width="12" height="16" stroke="var(--text2)"/>
  <line x1="34" y1="62" x2="46" y2="62" stroke="var(--text2)" stroke-width="1.1"/>
  <line x1="58" y1="19" x2="75" y2="19" stroke="var(--text2)"/>
  <circle cx="66" cy="19" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <line x1="58" y1="40" x2="75" y2="40" stroke="var(--text2)"/>
  <circle cx="70" cy="40" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <line x1="58" y1="61" x2="75" y2="61" stroke="var(--text2)"/>
  <circle cx="61" cy="61" r="1.7" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# Quantum Cyclic Universe Validation

Empirical grounding for the Carroll-Diachenko-Dulani (2026) finite-dimensional quantum
cyclic universe, plus the kernel-checked Boltzmann-Brain-avoidance window. The model's
rigorous mathematical core is formalised in `PhysProof/Physics/Cosmology/CyclicUniverse/`.

## References

- Carroll, Diachenko, Dulani, arXiv:2605.30405 [gr-qc] (2026)
- Planck Collaboration, A&A 641, A6 (2020) — cosmological constant / dark energy
- Gibbons & Hawking, Phys. Rev. D 15, 2738 (1977) — de Sitter temperature
- Egan & Lineweaver, ApJ 710, 1825 (2010) — entropy of the observable universe
-/

/- NARRATIVE
This file empirically grounds the three cosmological input scales of the Carroll-Diachenko-
Dulani quantum cyclic universe (arXiv:2605.30405). The model is a finite-dimensional Hilbert
space whose dimension is fixed by the de Sitter entropy, D ~ e^(S_dS) with S_dS ~ 10^122,
itself set by the measured cosmological constant (Planck 2018). We encode three scales in
log10 form: the de Sitter (Gibbons-Hawking) entropy (log10 ~ 122), the de Sitter temperature
(log10(T/eV) ~ -33, from the Gibbons-Hawking formula T = H/2pi with the Planck Hubble rate),
and the entropy of the observable universe (log10 ~ 104, Egan-Lineweaver 2010, dominated by
supermassive black holes). The central order hierarchy proved here is S_dS >> S_universe: the
Hilbert space dwarfs the entropy of everything we can observe by ~18 orders of magnitude. The
file then exhibits the kernel-checked Boltzmann-Brain-avoidance window 10^10 < e^(10^66),
imported from the formal capstone CyclicUniverse.bb_window_nonempty. The paper's rigorous
results (exact periodicity from a commensurable spectrum; the exact recurrence of the entropy
excursion) are theorems in PhysProof/Physics/Cosmology/CyclicUniverse/; the paper's
conjectural reach (the de Sitter spacetime map of §V, the unexplained origin of
commensurability) is preserved as open, never softened.
-/

/- REFERENCES
PAPER: Carroll, Diachenko, Dulani, "Toward a Phenomenologically Acceptable Quantum Cyclic Universe", arXiv:2605.30405 [gr-qc] (2026)
  url: https://arxiv.org/abs/2605.30405
  "Finite-dimensional Hilbert-space cosmology; commensurable spectrum gives exact periodicity; quantum Boltzmann entropy; Boltzmann-Brain-avoidance window."

PAPER: Gibbons, Hawking, "Cosmological event horizons, thermodynamics, and particle creation", Phys. Rev. D 15, 2738 (1977)
  url: https://doi.org/10.1103/PhysRevD.15.2738
  doi: 10.1103/PhysRevD.15.2738
  "de Sitter temperature T = H/2pi and horizon entropy S = A/4."

PAPER: Egan, Lineweaver, "A Larger Estimate of the Entropy of the Universe", ApJ 710, 1825 (2010)
  url: https://doi.org/10.1088/0004-637X/710/2/1825
  doi: 10.1088/0004-637X/710/2/1825
  cited_by: 400
  "Entropy of the observable universe ~ 3 x 10^104 k_B, dominated by supermassive black holes."
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.CosmologyGravity.CMBTest
import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannBrainBound
import PhysProof.Physics.Cosmology.CyclicUniverse.CommensurabilityOrigin
import PhysProof.Physics.Cosmology.CyclicUniverse.DeSitterConstraints
import PhysProof.Physics.Cosmology.CyclicUniverse.FineTuning
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false
namespace PhysProof

/-- de Sitter (Gibbons-Hawking) entropy of the observed universe, log10 of S_dS/k_B.
    `S_dS = 3π/(Λ G ℏ) ≈ 2.9 × 10^122`, set by the measured cosmological constant
    (Planck 2018). This is the exponent that fixes the Hilbert-space dimension `D ~ e^{S_dS}`
    of the Carroll-Diachenko-Dulani model. -/
def de_sitter_entropy_log10 : Measurement where
  experimentName := "de Sitter entropy (log10 S_dS/k_B)"
  source := "Planck Collaboration, A&A 641, A6 (2020); S_dS = 3π/(Λ G ℏ)"
  doi := "10.1051/0004-6361/201833910"
  year := 2020
  value := 122
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- de Sitter (Gibbons-Hawking) temperature, log10 of T_dS in eV.
    `T_dS = H₀/(2π) ≈ 10^-33 eV`, from the Gibbons-Hawking formula with the Planck Hubble
    rate. The fiducial energy scale `ω_*` of the model is bounded near this scale. -/
def de_sitter_temperature_log10_eV : Measurement where
  experimentName := "de Sitter temperature (log10 T_dS/eV)"
  source := "Gibbons & Hawking, Phys. Rev. D 15, 2738 (1977)"
  doi := "10.1103/PhysRevD.15.2738"
  year := 1977
  value := -33
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Entropy of the observable universe, log10 of S/k_B.
    `S ≈ 3.1 × 10^104 k_B`, dominated by supermassive black holes (Egan-Lineweaver 2010). -/
def observable_universe_entropy_log10 : Measurement where
  experimentName := "Observable-universe entropy (log10 S/k_B)"
  source := "Egan & Lineweaver, ApJ 710, 1825 (2010)"
  doi := "10.1088/0004-637X/710/2/1825"
  year := 2010
  value := 104
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key results -/

/-- The de Sitter entropy exponent is enormous: log10 S_dS > 100. -/
theorem de_sitter_entropy_huge :
    (100 : ℝ) < (de_sitter_entropy_log10.value : ℝ) := by
  norm_num [de_sitter_entropy_log10]

/-- The de Sitter temperature is far sub-eV: log10(T_dS/eV) < 0. -/
theorem de_sitter_temperature_subeV :
    (de_sitter_temperature_log10_eV.value : ℝ) < 0 := by
  norm_num [de_sitter_temperature_log10_eV]

/-- **The Hilbert space dwarfs the observable universe.** The de Sitter entropy exponent
    (~122) strictly exceeds the observable-universe entropy exponent (~104): the Hilbert-space
    dimension `D ~ e^{S_dS}` is larger than the entropy of everything we can see by ~18 orders
    of magnitude. This is the regime in which the Carroll-Diachenko-Dulani model lives. -/
theorem hilbert_dimension_dwarfs_universe :
    (observable_universe_entropy_log10.value : ℝ) < de_sitter_entropy_log10.value := by
  norm_num [observable_universe_entropy_log10, de_sitter_entropy_log10]

/-! ## Validation meets proof: the Boltzmann-Brain-avoidance window -/

/-- **The empirical scales and the kernel-checked Boltzmann-Brain window together.** The
    de Sitter entropy strictly exceeds the observable-universe entropy (measured scales), AND
    the Boltzmann-Brain-avoidance window `10^10 < e^{10^66}` is non-degenerate
    (`CyclicUniverse.bb_window_nonempty`, a kernel-checked theorem). The phenomenological
    viability the paper argues for — a period short enough to avoid Boltzmann-Brain
    domination, in a universe whose Hilbert dimension is fixed by the measured Λ — is thus
    both empirically grounded and formally certified. -/
theorem cyclic_universe_window_and_de_sitter_scale :
    ((10 : ℝ) ^ 10 < Real.exp ((10 : ℝ) ^ 66)) ∧
    (observable_universe_entropy_log10.value : ℝ) < de_sitter_entropy_log10.value := by
  exact ⟨CyclicUniverse.bb_window_nonempty, hilbert_dimension_dwarfs_universe⟩

/-! ## TestablePrediction instances -/

inductive DeSitterEntropyTest : Type

/-- de Sitter entropy test: a Hubble-volume de Sitter patch has log10 S in [118, 126]. -/
noncomputable instance : TestablePrediction DeSitterEntropyTest where
  theoreticalBound := Set.Icc 118 126
  measurement := de_sitter_entropy_log10

theorem deSitterEntropyTest_consistent :
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) := by
  change de_sitter_entropy_log10.consistentWith (Set.Icc 118 126)
  apply Measurement.consistentWith_Icc
  · simp [de_sitter_entropy_log10]; norm_num
  · simp [de_sitter_entropy_log10]; norm_num

inductive DeSitterTemperatureTest : Type

/-- de Sitter temperature test: log10(T_dS/eV) in [-35, -31]. -/
noncomputable instance : TestablePrediction DeSitterTemperatureTest where
  theoreticalBound := Set.Icc (-35) (-31)
  measurement := de_sitter_temperature_log10_eV

theorem deSitterTemperatureTest_consistent :
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  change de_sitter_temperature_log10_eV.consistentWith (Set.Icc (-35) (-31))
  apply Measurement.consistentWith_Icc
  · simp [de_sitter_temperature_log10_eV]; norm_num
  · simp [de_sitter_temperature_log10_eV]; norm_num

inductive UniverseEntropyTest : Type

/-- Observable-universe entropy test: log10 S in [100, 108] (Egan-Lineweaver). -/
noncomputable instance : TestablePrediction UniverseEntropyTest where
  theoreticalBound := Set.Icc 100 108
  measurement := observable_universe_entropy_log10

theorem universeEntropyTest_consistent :
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  change observable_universe_entropy_log10.consistentWith (Set.Icc 100 108)
  apply Measurement.consistentWith_Icc
  · simp [observable_universe_entropy_log10]; norm_num
  · simp [observable_universe_entropy_log10]; norm_num

/-! ## Type checks -/

#check de_sitter_entropy_log10
#check de_sitter_temperature_log10_eV
#check observable_universe_entropy_log10
#check de_sitter_entropy_huge
#check hilbert_dimension_dwarfs_universe
#check cyclic_universe_window_and_de_sitter_scale
#check deSitterEntropyTest_consistent
#check deSitterTemperatureTest_consistent
#check universeEntropyTest_consistent

/-! ## Evidential validation for the three open problems (s611)

    Each theorem below instantiates one of the open-problem attack modules on a representative
    or measured value, tying the kernel-checked partial results to the empirical regime. -/

open CyclicUniverse

/-- **de Sitter spacetime map — constraint validated.** A smaller cosmological constant yields
    a larger de Sitter entropy (`dS_entropy_strictAnti`): the observed tiny `Λ` forces the
    enormous `S_dS ~ 10^122` that fixes the model's Hilbert dimension `D ~ e^{S_dS}`. Here, at
    `G = 1`, halving `Λ` from `2` to `1` strictly raises the entropy. -/
theorem desitter_entropy_grows_as_Lambda_shrinks :
    dS_entropy 1 2 < dS_entropy 1 1 :=
  dS_entropy_strictAnti (by norm_num) (by norm_num) (by norm_num)

/-- **Origin of commensurability — evidence.** A representative generic spectrum with
    irrational ratios (`√2, π, √3`) is approximable to one part in a hundred by a commensurable
    spectrum (`commensurable_dense`). The exact-commensurability requirement is thus not a
    physical fine-tuning — at any finite resolution every spectrum is commensurable. -/
theorem generic_spectrum_is_approximately_commensurable :
    ∃ (E' : Fin 3 → ℝ) (ω : ℝ),
      Commensurable E' ω ∧
        ∀ k, |(![Real.sqrt 2, Real.pi, Real.sqrt 3] : Fin 3 → ℝ) k - E' k| < (1 / 100 : ℝ) :=
  commensurable_dense (![Real.sqrt 2, Real.pi, Real.sqrt 3] : Fin 3 → ℝ) (by norm_num)

/-- **Fine-tuned initial condition — Boltzmann-Brain threshold validated.** With fluctuation
    rate `Γ = e^{-S_BB}` and `S_BB = 10^66`, the safe-period threshold is `N_OO · e^{10^66}`
    (`bb_threshold_via_entropy`), astronomically large — so the short cyclic period defeats
    Boltzmann-Brain domination by an enormous margin. -/
theorem bb_threshold_is_exponential (Noo : ℝ) :
    Noo / (Real.exp (-(10 : ℝ) ^ 66) * 1) = Noo * Real.exp ((10 : ℝ) ^ 66) / 1 :=
  bb_threshold_via_entropy (by norm_num)

/-! ### The de Sitter entropy band, DERIVED from the Gibbons-Hawking law

The validation node `de_sitter_entropy_log10` asserts `log₁₀ S_dS ≈ 122 ∈ [118,126]`
as a free literal. Here that band is *derived*: we instantiate the symbolic
Gibbons-Hawking law `S_dS = 3π/(GΛ)` (`dS_entropy`, proved sorry-free/axiom-free in
`DeSitterConstraints.lean`) at the measured cosmological constant, and show its `log₁₀`
lands in `[120,125]` — a witness-depth upgrade from asserted to derived.

The honest scope: this derives **band membership**, not the exact literal `122`. The
literal `122.41`/`122` is the *cosmic-event-horizon* value (Egan-Lineweaver / Planck);
the pure de Sitter future-horizon `3π/(GΛ)` at the same Λ gives `log₁₀ ≈ 122.5`. Same
band, different horizon, so only `[120,125]` membership is claimed. The noncomputable
`Real.logb` is never evaluated to a decimal: the whole argument is a rational two-sided
bound `10¹²⁰ ≤ S_dS ≤ 10¹²⁵` (from `3 < π < 3.15`) lifted by `logb` monotonicity. -/

/-- The measured cosmological constant in Planck units (`G = ℏ = c = 1`).
    `Λ ≈ 1.1056×10⁻⁵² m⁻²` (Planck 2018) times `ℓ_P² = (1.616255×10⁻³⁵ m)²` gives the
    dimensionless `Λ_planck ≈ 2.888×10⁻¹²²`. -/
noncomputable def measuredLambdaPlanck : ℝ := 2888 / 10 ^ 125

theorem measuredLambdaPlanck_pos : 0 < measuredLambdaPlanck := by
  unfold measuredLambdaPlanck; positivity

/-- **The de Sitter entropy rational bracket.** At the measured `Λ`, the derived
    Gibbons-Hawking entropy `S_dS = 3π/(GΛ)` (with `G = 1`) is bracketed between
    `10¹²⁰` and `10¹²⁵`, using only `3 < π < 3.15`. No logarithm is evaluated here —
    this is pure rational/`π`-bound arithmetic. -/
theorem dS_entropy_measured_bracket :
    (10 : ℝ) ^ 120 ≤ dS_entropy 1 measuredLambdaPlanck ∧
      dS_entropy 1 measuredLambdaPlanck ≤ 10 ^ 125 := by
  have hval : dS_entropy 1 measuredLambdaPlanck = 3 * Real.pi / (2888 / 10 ^ 125) := by
    unfold dS_entropy measuredLambdaPlanck; rw [one_mul]
  rw [hval]
  refine ⟨?_, ?_⟩
  · calc (10 : ℝ) ^ 120 ≤ 9 / (2888 / 10 ^ 125 : ℝ) := by norm_num
      _ ≤ 3 * Real.pi / (2888 / 10 ^ 125) := by gcongr; linarith [Real.pi_gt_three]
  · calc 3 * Real.pi / (2888 / 10 ^ 125 : ℝ)
        ≤ (945 / 100) / (2888 / 10 ^ 125) := by gcongr; linarith [Real.pi_lt_d2]
      _ ≤ (10 : ℝ) ^ 125 := by norm_num

/-- **The de Sitter entropy band [120,125], DERIVED.** The `log₁₀` of the
    Gibbons-Hawking entropy at the measured `Λ` lands in `[120,125]`. The band edges are
    now *witnessed* by `S_dS = 3π/(GΛ)` evaluated at the measured cosmological constant,
    via `logb` monotonicity over the rational bracket — not asserted. -/
theorem dS_entropy_log10_band_derived :
    Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∈ Set.Icc (120 : ℝ) 125 := by
  obtain ⟨hlo, hhi⟩ := dS_entropy_measured_bracket
  have hSpos : 0 < dS_entropy 1 measuredLambdaPlanck := by
    have : (0 : ℝ) < 10 ^ 120 := by positivity
    linarith
  have h120 : Real.logb 10 ((10 : ℝ) ^ 120) = 120 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num : (1 : ℝ) < 10)]; norm_num
  have h125 : Real.logb 10 ((10 : ℝ) ^ 125) = 125 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num : (1 : ℝ) < 10)]; norm_num
  refine ⟨?_, ?_⟩
  · calc (120 : ℝ) = Real.logb 10 ((10 : ℝ) ^ 120) := h120.symm
      _ ≤ Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) :=
          Real.logb_le_logb_of_le (by norm_num) (by positivity) hlo
  · calc Real.logb 10 (dS_entropy 1 measuredLambdaPlanck)
        ≤ Real.logb 10 ((10 : ℝ) ^ 125) :=
          Real.logb_le_logb_of_le (by norm_num) hSpos hhi
      _ = 125 := h125

/-- **Wiring**: the validation node `de_sitter_entropy_log10`'s asserted band `[118,126]`
    *contains* the derived de Sitter entropy `log₁₀`, which the Gibbons-Hawking law pins
    to `[120,125]`. The node's theoretical band is thus witnessed by the derived law. -/
theorem de_sitter_entropy_log10_band_is_derived :
    Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∈ Set.Icc (118 : ℝ) 126 :=
  Set.Icc_subset_Icc (by norm_num) (by norm_num) dS_entropy_log10_band_derived

/-- **Witness-depth upgrade (derived bound, matches-derived idiom).** The node's
    theoretical `log₁₀` entropy window `[118,126]` is no longer a free literal: the
    Gibbons-Hawking law `S_dS = 3π/(GΛ)` (`dS_entropy`), evaluated at the measured `Λ`,
    *derives* `log₁₀ S_dS ∈ [120,125]` (`dS_entropy_log10_band_derived`); that derived band
    sits inside the node window; and the measured `de_sitter_entropy_log10` (122 ± 1, Planck
    2018) is consistent with it. Mirrors `bcs_gap_ratio_matches_derived`. Honest caveat: the
    band tests `log₁₀` *membership* in `[120,125]` (cosmic-event vs future-horizon differ by
    ~0.5 in log₁₀; see the module note), not the exact literal 122. -/
theorem de_sitter_entropy_log10_matches_derived :
    Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∈ Set.Icc (120 : ℝ) 125 ∧
      Set.Icc (120 : ℝ) 125 ⊆ Set.Icc (118 : ℝ) 126 ∧
      de_sitter_entropy_log10.consistentWith (Set.Icc (118 : ℝ) 126) := by
  refine ⟨dS_entropy_log10_band_derived, ?_, ?_⟩
  · intro x hx
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · apply Measurement.consistentWith_Icc
    · simp [de_sitter_entropy_log10]; norm_num
    · simp [de_sitter_entropy_log10]; norm_num

/-- **Derived hierarchy: the Gibbons-Hawking entropy exceeds the ENTIRE
    observable-universe band.** `hilbert_dimension_dwarfs_universe` proves the
    hierarchy literal-vs-literal (104 < 122). Here the same hierarchy is proved
    at derived witness depth: the law-derived `log₁₀ S_dS ≥ 120` (lower leg of
    `dS_entropy_log10_band_derived` — the Gibbons-Hawking `S_dS = 3π/(GΛ)` at
    the measured `Λ`) strictly exceeds the top `108` of the committed
    observable-universe band `[100, 108]` (`UniverseEntropyTest`,
    Egan-Lineweaver 2010), so the derived entropy lies outside the entire
    band, with 12 dex to spare.

    Honest scope: derived-vs-asserted — the `120` leg is DERIVED from the law
    at the `measuredLambdaPlanck` literal (itself ASSERTED, corner-bracketed
    cross-column by `measuredLambdaPlanck_flat_LCDM_corner_bracket`, NOT
    derived); the `108` top is the ASSERTED Egan-Lineweaver band edge.
    Band-vs-band comparison, never value equality.

    Flip test: an exponent slip in `measuredLambdaPlanck` (`10¹²⁵ → 10¹⁰⁵` or
    any shrinkage of the entropy by ≥ 12 dex) drops the derived `log₁₀`
    into/below the band and THIS theorem fails while the literal-vs-literal
    `hilbert_dimension_dwarfs_universe` still typechecks — the guard is
    exactly the derived chain the literal sibling cannot see. Widening the
    universe band top past 120 also breaks it (and would be an illegal
    ratchet). -/
theorem derived_dS_entropy_exceeds_universe_band :
    (108 : ℝ) < Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∧
      Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∉ Set.Icc (100 : ℝ) 108 := by
  have h120 : (120 : ℝ) ≤ Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) :=
    (Set.mem_Icc.mp dS_entropy_log10_band_derived).1
  refine ⟨by linarith, ?_⟩
  rw [Set.mem_Icc]
  rintro ⟨_, hup⟩
  linarith

#check desitter_entropy_grows_as_Lambda_shrinks
#check generic_spectrum_is_approximately_commensurable
#check bb_threshold_is_exponential
#check @dS_entropy_measured_bracket
#check @dS_entropy_log10_band_derived
#check @de_sitter_entropy_log10_band_is_derived
#check @derived_dS_entropy_exceeds_universe_band

/-! ### The de Sitter temperature band, DERIVED from the Gibbons-Hawking law (pass 26)

The validation node `de_sitter_temperature_log10_eV` asserts `log₁₀(T_dS/eV) ≈ -33 ∈
[-35,-31]` as a free literal. Here that band is *derived*: we instantiate the symbolic
Gibbons-Hawking law `T = H/(2π)` (`DeSitterPatch.temperature`, proved sorry-free/axiom-free
in `DeSitterConstraints.lean`) on the de Sitter patch whose Hubble rate is fixed by the
measured cosmological constant, `H = √(Λ/3)`, convert Planck units → eV via the CODATA
Planck energy, and show the `log₁₀` lands in `[-34,-33]` — a witness-depth upgrade from
asserted to derived, mirroring `de_sitter_entropy_log10_matches_derived` above.

The honest scope, stated up front (the s710 m87 lesson — name the constraint, don't let
the identifier overclaim): the Hubble rate used is the **asymptotic de Sitter rate**
`H_∞ = √(Λ/3)` (the ΛCDM attractor the paper's de Sitter interpretation targets), not
today's `H₀` (which the node's YAML prose names and which includes matter:
`H₀ = H_∞/√Ω_Λ ≈ 1.21 H_∞`). `T(H₀) ≈ 2.3×10⁻³⁴ eV` and `T(H_∞) ≈ 1.9×10⁻³⁴ eV` both
have `log₁₀` in `[-34,-33]`, so only **band membership** is claimed — never the literal
`-33`. As in the entropy sibling, the noncomputable `Real.logb`/`Real.sqrt` are never
evaluated to decimals: the whole argument is a rational two-sided bracket
(`√` bounded by squaring, `π` by `3 < π < 3.15`) lifted through `logb` monotonicity. -/

/-- The de Sitter patch fixed by the measured cosmological constant: `H = √(Λ/3)` (the
    asymptotic ΛCDM Hubble rate) at `G = 1` in Planck units. -/
noncomputable def measuredDeSitterPatch : DeSitterPatch where
  H := Real.sqrt (measuredLambdaPlanck / 3)
  G := 1
  H_pos := Real.sqrt_pos.mpr (div_pos measuredLambdaPlanck_pos (by norm_num))
  G_pos := one_pos

/-- **Wiring**: the patch's cosmological constant `Λ = 3H²` recovers exactly the measured
    `Λ` — the patch is *the* de Sitter geometry of the measured universe, so its
    `DeSitterPatch.temperature` is the derived Gibbons-Hawking temperature at measured `Λ`. -/
theorem measuredDeSitterPatch_cosmologicalConstant :
    measuredDeSitterPatch.cosmologicalConstant = measuredLambdaPlanck := by
  unfold DeSitterPatch.cosmologicalConstant measuredDeSitterPatch
  rw [Real.sq_sqrt (le_of_lt (div_pos measuredLambdaPlanck_pos (by norm_num))),
    mul_div_cancel₀ _ (by norm_num : (3 : ℝ) ≠ 0)]

/-- Planck energy in eV: `E_P = √(ℏc⁵/G) = 1.22089×10²⁸ eV` (CODATA 2018,
    `E_P = 1.956082×10⁹ J`, `1 eV = 1.602177×10⁻¹⁹ J`). The fixed Planck-units → eV
    conversion scale for the derived temperature. -/
noncomputable def planckEnergy_eV : ℝ := 122089 * 10 ^ 23

/-- The derived de Sitter temperature in eV: the Gibbons-Hawking `T = H/(2π)`
    (`DeSitterPatch.temperature`) on the measured-Λ patch, converted from Planck units
    to eV. Numerically `≈ 1.9×10⁻³⁴ eV`; only the `[10⁻³⁴, 10⁻³³]` bracket is proved. -/
noncomputable def derived_dS_temperature_eV : ℝ :=
  measuredDeSitterPatch.temperature * planckEnergy_eV

theorem derived_dS_temperature_eV_eq :
    derived_dS_temperature_eV
      = Real.sqrt (measuredLambdaPlanck / 3) / (2 * Real.pi) * planckEnergy_eV := rfl

/-- **The Hubble-rate rational bracket.** `√(Λ/3)` at the measured `Λ` is bracketed
    between `9.8×10⁻⁶²` and `9.9×10⁻⁶²`, by squaring both rational ends
    (`28812 ≤ 28880 ≤ 29403` after clearing powers of ten). No square root is
    evaluated — both directions ride `Real.sqrt_le_sqrt` + `Real.sqrt_sq`. -/
theorem measuredH_bracket :
    (98 : ℝ) / 10 ^ 63 ≤ Real.sqrt (measuredLambdaPlanck / 3) ∧
      Real.sqrt (measuredLambdaPlanck / 3) ≤ 99 / 10 ^ 63 := by
  constructor
  · rw [show (98 : ℝ) / 10 ^ 63 = Real.sqrt ((98 / 10 ^ 63) ^ 2) from
      (Real.sqrt_sq (by positivity)).symm]
    apply Real.sqrt_le_sqrt
    unfold measuredLambdaPlanck
    norm_num
  · rw [show (99 : ℝ) / 10 ^ 63 = Real.sqrt ((99 / 10 ^ 63) ^ 2) from
      (Real.sqrt_sq (by positivity)).symm]
    apply Real.sqrt_le_sqrt
    unfold measuredLambdaPlanck
    norm_num

/-- **The de Sitter temperature rational bracket.** At the measured `Λ`, the derived
    Gibbons-Hawking temperature converted to eV is bracketed between `10⁻³⁴` and `10⁻³³`,
    using only the `√` bracket above and `3 < π < 3.15`. Pure rational/`π`-bound
    arithmetic — no logarithm, no square root, no decimal is evaluated. -/
theorem derived_dS_temperature_eV_bracket :
    (1 : ℝ) / 10 ^ 34 ≤ derived_dS_temperature_eV ∧
      derived_dS_temperature_eV ≤ 1 / 10 ^ 33 := by
  obtain ⟨hlo, hhi⟩ := measuredH_bracket
  rw [derived_dS_temperature_eV_eq]
  unfold planckEnergy_eV
  constructor
  · calc (1 : ℝ) / 10 ^ 34
        ≤ (98 / 10 ^ 63) / (63 / 10) * (122089 * 10 ^ 23) := by norm_num
      _ ≤ Real.sqrt (measuredLambdaPlanck / 3) / (2 * Real.pi) * (122089 * 10 ^ 23) := by
          (gcongr; linarith [Real.pi_lt_d2, Real.pi_gt_three])
  · calc Real.sqrt (measuredLambdaPlanck / 3) / (2 * Real.pi) * (122089 * 10 ^ 23)
        ≤ (99 / 10 ^ 63) / (2 * 3) * (122089 * 10 ^ 23) := by
          (gcongr; linarith [Real.pi_lt_d2, Real.pi_gt_three])
      _ ≤ 1 / 10 ^ 33 := by norm_num

/-- **The de Sitter temperature band [-34,-33], DERIVED.** The `log₁₀` of the
    Gibbons-Hawking temperature (in eV) at the measured `Λ` lands in `[-34,-33]`. The
    band is *witnessed* by `T = H/(2π)` on the measured-Λ patch via `logb` monotonicity
    over the rational bracket — not asserted. -/
theorem dS_temperature_log10_band_derived :
    Real.logb 10 derived_dS_temperature_eV ∈ Set.Icc (-34 : ℝ) (-33) := by
  obtain ⟨hlo, hhi⟩ := derived_dS_temperature_eV_bracket
  have hTpos : 0 < derived_dS_temperature_eV :=
    lt_of_lt_of_le (by positivity) hlo
  have hlog : ∀ n : ℕ, Real.logb 10 ((1 : ℝ) / 10 ^ n) = -(n : ℝ) := by
    intro n
    rw [one_div, Real.logb_inv, Real.logb_pow,
      Real.logb_self_eq_one (by norm_num : (1 : ℝ) < 10)]
    ring
  refine ⟨?_, ?_⟩
  · calc (-34 : ℝ) = Real.logb 10 ((1 : ℝ) / 10 ^ 34) := by rw [hlog]; norm_num
      _ ≤ Real.logb 10 derived_dS_temperature_eV :=
          Real.logb_le_logb_of_le (by norm_num) (by positivity) hlo
  · calc Real.logb 10 derived_dS_temperature_eV
        ≤ Real.logb 10 ((1 : ℝ) / 10 ^ 33) :=
          Real.logb_le_logb_of_le (by norm_num) hTpos hhi
      _ = -33 := by rw [hlog]; norm_num

/-- **Witness-depth upgrade (derived bound, matches-derived idiom).** The node's
    theoretical `log₁₀` temperature window `[-35,-31]` is no longer a free literal: the
    Gibbons-Hawking law `T = H/(2π)` (`DeSitterPatch.temperature`), instantiated on the
    patch whose `Λ = 3H²` is the measured cosmological constant
    (`measuredDeSitterPatch_cosmologicalConstant`), *derives*
    `log₁₀(T/eV) ∈ [-34,-33]` (`dS_temperature_log10_band_derived`); that derived band
    sits inside the node window (strictly, in fact, though the conjunct certifies `⊆`);
    and the measured `de_sitter_temperature_log10_eV` (-33 ± 1) is consistent with it.
    Mirrors `de_sitter_entropy_log10_matches_derived`. Honest caveats (s711 audit):
    (a) the derivation fixes `H = H_∞ = √(Λ/3)` (asymptotic rate), not today's
    `H₀ ≈ 1.21 H_∞` named in the node prose — both give the same `log₁₀` band (see the
    module note), so band *membership* is the claim, never the literal `-33`;
    (b) unlike the BCS containment idiom (`bcs_gap_ratio_matches_derived`, which proves
    measurement ⊆ derived-band), here the measurement interval `[-34,-32]` is related
    only to the NODE window — the true derived value ≈ -33.72 sits away from the node
    literal -33, and measurement ⊆ [-34,-33] is false. RATCHET GUARD: tightening the
    derived bracket toward -33.7 (an honest improvement) would exclude the node literal
    while this theorem still typechecks — if the bracket is ever ratcheted, re-examine
    whether the node's `-33 ± 1` literal should be revised alongside. -/
theorem de_sitter_temperature_log10_matches_derived :
    Real.logb 10 derived_dS_temperature_eV ∈ Set.Icc (-34 : ℝ) (-33) ∧
      Set.Icc (-34 : ℝ) (-33) ⊆ Set.Icc (-35 : ℝ) (-31) ∧
      de_sitter_temperature_log10_eV.consistentWith (Set.Icc (-35 : ℝ) (-31)) := by
  refine ⟨dS_temperature_log10_band_derived, ?_, ?_⟩
  · intro x hx
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · apply Measurement.consistentWith_Icc
    · simp [de_sitter_temperature_log10_eV]; norm_num
    · simp [de_sitter_temperature_log10_eV]; norm_num

/-! ### Pass 28: the Λ literal corner-bracketed by the CMB Measurement literals -/

/-- One megaparsec in metres: `3.085677581×10²²` (IAU 2015 exact via the au). -/
def megaparsec_m : ℚ := 3085677581 * 10 ^ 13

/-- The CODATA Planck length in metres: `1.616255×10⁻³⁵`. -/
def planckLength_m : ℚ := 1616255 / 10 ^ 41

/-- **Internal-coherence CORNER-BRACKET lock for the `measuredLambdaPlanck`
    literal against the flat-ΛCDM closure** `Λ = 3Ω_Λ(H₀/c)²` (in Planck
    units, i.e. multiplied through by `l_P²`), evaluated at the 1σ corners
    of `hubble_planck` (67.36 ± 0.54) and `dark_energy_density`
    (0.6847 ± 0.0073) from `CMBTest`. Exact corners
    `[2.76985×10⁻¹²², 2.92176×10⁻¹²²]`; the literal `2.888×10⁻¹²²` lies
    inside (margins 4.09% / 1.17%).

    **NOT a derivation of the literal** (honest scope, per the pass-27
    verifier): the central closure of the two encoded literals is
    `2.845×10⁻¹²²`, 1.5% BELOW the literal. The literal `2888` traces to
    `Λ ≈ 1.1056×10⁻⁵² m⁻²` = the Planck 2018 TT,TE,EE+lowE+lensing+BAO
    column (`H₀ = 67.66`, `Ω_Λ = 0.6889`), whereas `hubble_planck` /
    `dark_energy_density` encode the Planck-alone column (67.36, 0.6847) —
    this theorem certifies cross-column 1σ-corner CONSISTENCY. The corner
    treatment assumes independent uncertainties, though `Ω_Λ` and `H₀` are
    correlated in the fit.

    Flip guard (honest sensitivity): this bracket alone tolerates Λ-literal
    drift within `[2770, 2921]`; the tight per-literal guard on `2888`
    remains `measuredH_bracket` (its lower leg `28812 ≤ 3Λ·10¹²⁶` fails
    already at `2880`). Kind: bracket-consistency, NOT exact-identity. -/
theorem measuredLambdaPlanck_flat_LCDM_corner_bracket :
    3 * ((dark_energy_density.value : ℝ) - dark_energy_density.uncertainty) *
        (((hubble_planck.value : ℝ) - hubble_planck.uncertainty) * 1000
          / megaparsec_m / 299792458 * planckLength_m) ^ 2
      ≤ measuredLambdaPlanck ∧
    measuredLambdaPlanck
      ≤ 3 * ((dark_energy_density.value : ℝ) + dark_energy_density.uncertainty) *
          (((hubble_planck.value : ℝ) + hubble_planck.uncertainty) * 1000
            / megaparsec_m / 299792458 * planckLength_m) ^ 2 := by
  unfold measuredLambdaPlanck megaparsec_m planckLength_m
  simp only [hubble_planck, dark_energy_density]
  push_cast
  constructor <;> norm_num

/-- Log-base-10 entropy hierarchy gap `Δ log₁₀ S = log₁₀ S_dS - log₁₀ S_obs`
    between the asymptotic de Sitter horizon entropy and the observable-universe
    entropy (in dex). -/
noncomputable def cyclic_w5_entropyGapDex (s_dS_log10 s_obs_log10 : ℝ) : ℝ :=
  s_dS_log10 - s_obs_log10

/-- Flat-ΛCDM cosmological constant in Planck units
    `Λ l_P² = 3 Ω_Λ (H₀ / c)² l_P²` as a function of `Ω_Λ` and `H₀` (in km s⁻¹ Mpc⁻¹). -/
noncomputable def cyclic_w5_flatLCDMLambdaPlanck (omega_lambda H0 : ℝ) : ℝ :=
  3 * omega_lambda * (H0 * 1000 / megaparsec_m / 299792458 * planckLength_m) ^ 2

/-- For every observable-universe log₁₀ entropy `s_obs ∈ observable_universe_entropy_log10.interval`
    (`[103, 105]`), the derived Gibbons-Hawking horizon entropy
    `Real.logb 10 (dS_entropy 1 measuredLambdaPlanck)` (`∈ [120, 125]`) exceeds `s_obs`
    by `cyclic_w5_entropyGapDex ∈ [15, 22]` dex (matching `18` dex at the central
    measurement literals), with both `UniverseEntropyTest` and `DeSitterEntropyTest`
    consistent. -/
theorem cyclic_w5_entropy_hierarchy_gap_matches_derived :
    cyclic_w5_entropyGapDex (de_sitter_entropy_log10.value : ℝ)
      (observable_universe_entropy_log10.value : ℝ) = 18 ∧
    (∀ s_obs ∈ observable_universe_entropy_log10.interval,
      cyclic_w5_entropyGapDex (Real.logb 10 (dS_entropy 1 measuredLambdaPlanck)) s_obs ∈
        Set.Icc (15 : ℝ) 22) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) := by
  refine ⟨?_, ?_, universeEntropyTest_consistent, deSitterEntropyTest_consistent⟩
  · unfold cyclic_w5_entropyGapDex
    simp [de_sitter_entropy_log10, observable_universe_entropy_log10]
    norm_num
  · intro s_obs hobs
    have hdS := dS_entropy_log10_band_derived
    rw [Set.mem_Icc] at hdS
    rw [Measurement.interval, Set.mem_Icc] at hobs
    simp only [observable_universe_entropy_log10] at hobs
    push_cast at hobs
    unfold cyclic_w5_entropyGapDex
    rw [Set.mem_Icc]
    constructor <;> linarith [hdS.1, hdS.2, hobs.1, hobs.2]

/-- Evaluating `cyclic_w5_flatLCDMLambdaPlanck` at the 1σ lower and upper corners of
    `dark_energy_density` and `hubble_planck` brackets `measuredLambdaPlanck`,
    which equals `measuredDeSitterPatch.cosmologicalConstant`, alongside
    `DeSitterTemperatureTest` consistency. -/
theorem cyclic_w5_lambda_planck_closure_matches_derived :
    cyclic_w5_flatLCDMLambdaPlanck
      ((dark_energy_density.value : ℝ) - dark_energy_density.uncertainty)
      ((hubble_planck.value : ℝ) - hubble_planck.uncertainty) ≤ measuredLambdaPlanck ∧
    measuredLambdaPlanck ≤
      cyclic_w5_flatLCDMLambdaPlanck
        ((dark_energy_density.value : ℝ) + dark_energy_density.uncertainty)
        ((hubble_planck.value : ℝ) + hubble_planck.uncertainty) ∧
    measuredDeSitterPatch.cosmologicalConstant = measuredLambdaPlanck ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  refine ⟨measuredLambdaPlanck_flat_LCDM_corner_bracket.1,
          measuredLambdaPlanck_flat_LCDM_corner_bracket.2,
          measuredDeSitterPatch_cosmologicalConstant,
          deSitterTemperatureTest_consistent⟩

/-- On the measured-Λ de Sitter static patch `measuredDeSitterPatch`, the
    Gibbons-Hawking patch entropy `measuredDeSitterPatch.entropy` equals
    `dS_entropy 1 measuredLambdaPlanck`, the horizon area `measuredDeSitterPatch.horizonArea`
    equals `4 * dS_entropy 1 measuredLambdaPlanck` and is bracketed in
    `[4 × 10¹²⁰, 4 × 10¹²⁵]`, and `Real.logb 10 measuredDeSitterPatch.entropy` lies
    inside `DeSitterEntropyTest.theoreticalBound` (`[118, 126]`). -/
theorem cyclic_s987_patch_entropy_and_area_matches_derived :
    measuredDeSitterPatch.entropy = dS_entropy 1 measuredLambdaPlanck ∧
    measuredDeSitterPatch.horizonArea = 4 * dS_entropy 1 measuredLambdaPlanck ∧
    measuredDeSitterPatch.horizonArea ∈
      Set.Icc (4 * (10 : ℝ) ^ 120) (4 * (10 : ℝ) ^ 125) ∧
    Real.logb 10 measuredDeSitterPatch.entropy ∈
      TestablePrediction.theoreticalBound (alpha := DeSitterEntropyTest) := by
  have hent : measuredDeSitterPatch.entropy = dS_entropy 1 measuredLambdaPlanck := by
    rw [measuredDeSitterPatch.entropy_eq_via_Lambda,
        measuredDeSitterPatch_cosmologicalConstant]
    rfl
  have harea : measuredDeSitterPatch.horizonArea = 4 * dS_entropy 1 measuredLambdaPlanck := by
    have h4 : measuredDeSitterPatch.entropy = measuredDeSitterPatch.horizonArea / 4 := by
      simpa [measuredDeSitterPatch] using measuredDeSitterPatch.entropy_eq_area_div_four
    linarith [hent, h4]
  obtain ⟨hlo, hhi⟩ := dS_entropy_measured_bracket
  refine ⟨hent, harea, ?_, ?_⟩
  · rw [harea, Set.mem_Icc]
    constructor <;> linarith
  · rw [hent]
    exact de_sitter_entropy_log10_band_is_derived

/-- On `measuredDeSitterPatch`, the Gibbons-Hawking entropy-temperature product
    `measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature` equals half
    the de Sitter horizon radius `measuredDeSitterPatch.horizonRadius / 2` and is
    bracketed in `[10⁶³ / 198, 10⁶³ / 196]` Planck units, while the derived log₁₀
    temperature in eV lies inside `DeSitterTemperatureTest.theoreticalBound` (`[-35, -31]`). -/
theorem cyclic_s987_entropy_temperature_product_matches_derived :
    measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature =
      measuredDeSitterPatch.horizonRadius / 2 ∧
    measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature ∈
      Set.Icc ((10 : ℝ) ^ 63 / 198) ((10 : ℝ) ^ 63 / 196) ∧
    Real.logb 10 derived_dS_temperature_eV ∈
      TestablePrediction.theoreticalBound (alpha := DeSitterTemperatureTest) := by
  have hprod :
      measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature =
        1 / (2 * Real.sqrt (measuredLambdaPlanck / 3)) := by
    simpa [measuredDeSitterPatch] using measuredDeSitterPatch.entropy_temperature_product
  have hrad :
      measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature =
        measuredDeSitterPatch.horizonRadius / 2 := by
    rw [hprod]
    unfold DeSitterPatch.horizonRadius measuredDeSitterPatch
    ring
  obtain ⟨hlo, hhi⟩ := measuredH_bracket
  have hpos : (0 : ℝ) < 2 * Real.sqrt (measuredLambdaPlanck / 3) := by linarith [hlo]
  refine ⟨hrad, ?_, ?_⟩
  · rw [hprod, Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hpos]; linarith [hhi]
    · rw [div_le_iff₀ hpos]; linarith [hlo]
  · exact de_sitter_temperature_log10_matches_derived.2.1 dS_temperature_log10_band_derived

example : cyclic_w5_entropyGapDex 122 104 = 18 := by
  unfold cyclic_w5_entropyGapDex; norm_num

#check measuredDeSitterPatch
#check @measuredDeSitterPatch_cosmologicalConstant
#check @measuredH_bracket
#check @derived_dS_temperature_eV_bracket
#check @dS_temperature_log10_band_derived
#check @de_sitter_temperature_log10_matches_derived
#check @measuredLambdaPlanck_flat_LCDM_corner_bracket
#check cyclic_w5_entropyGapDex
#check cyclic_w5_flatLCDMLambdaPlanck
#check cyclic_w5_entropy_hierarchy_gap_matches_derived
#check cyclic_w5_lambda_planck_closure_matches_derived
#check cyclic_s987_patch_entropy_and_area_matches_derived
#check cyclic_s987_entropy_temperature_product_matches_derived

/-- Logarithmic dynamic range `log₁₀ S_dS - log₁₀(T_dS / eV)` between the de Sitter
    horizon entropy and the Gibbons-Hawking horizon temperature in eV. -/
noncomputable def cyclic_s991_temperatureEntropyLogSpan (s_dS_log10 t_dS_log10 : ℝ) : ℝ :=
  s_dS_log10 - t_dS_log10

/-- **Derived de Sitter horizon radius bracket and Gibbons-Hawking Hubble reciprocity lock.**
    On `measuredDeSitterPatch`, proves `horizonRadius * H = 1`, `2 (entropy * temperature) = horizonRadius`,
    brackets `horizonRadius = 1 / √(Λ / 3)` in `[10⁶³ / 99, 10⁶³ / 98]` Planck lengths, and
    certifies `DeSitterEntropyTest` consistency. -/
theorem cyclic_s991_horizon_radius_and_hubble_reciprocity_matches_derived :
    measuredDeSitterPatch.horizonRadius * measuredDeSitterPatch.H = 1 ∧
    2 * (measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature) =
      measuredDeSitterPatch.horizonRadius ∧
    measuredDeSitterPatch.horizonRadius ∈
      Set.Icc ((10 : ℝ) ^ 63 / 99) ((10 : ℝ) ^ 63 / 98) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) := by
  have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
  have hrecip : measuredDeSitterPatch.horizonRadius * measuredDeSitterPatch.H = 1 := by
    unfold DeSitterPatch.horizonRadius
    exact one_div_mul_cancel hH_ne
  have h2prod : 2 * (measuredDeSitterPatch.entropy * measuredDeSitterPatch.temperature) =
      measuredDeSitterPatch.horizonRadius := by
    rw [cyclic_s987_entropy_temperature_product_matches_derived.1]
    ring
  obtain ⟨hlo, hhi⟩ := measuredH_bracket
  have hpos : (0 : ℝ) < Real.sqrt (measuredLambdaPlanck / 3) := by linarith [hlo]
  refine ⟨hrecip, h2prod, ?_, deSitterEntropyTest_consistent⟩
  unfold DeSitterPatch.horizonRadius measuredDeSitterPatch
  dsimp
  rw [Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ hpos]; linarith [hhi]
  · rw [div_le_iff₀ hpos]; linarith [hlo]

/-- **Derived Gibbons-Hawking `dS_entropy` inverse-Λ scaling and 155-dex entropy-temperature hierarchy lock.**
    Proves that `dS_entropy G (c Λ) = dS_entropy G Λ / c` and `dS_entropy G Λ · (G Λ) = 3π` for
    nonzero `G, Λ, c`, that `cyclic_s991_temperatureEntropyLogSpan` equals `155` dex at the
    central measurement literals (`122 - (-33)`) and lies in `[153, 159]` dex for the derived
    Gibbons-Hawking quantities, while `Real.logb 10 (dS_entropy 1 measuredLambdaPlanck)` exceeds
    the entire observable-universe band `[100, 108]`, with `DeSitterTemperatureTest` and
    `UniverseEntropyTest` consistent. -/
theorem cyclic_s991_dS_entropy_scaling_and_temperature_hierarchy_matches_derived :
    (∀ G L c : ℝ, c ≠ 0 → dS_entropy G (c * L) = dS_entropy G L / c) ∧
    (∀ G L : ℝ, G ≠ 0 → L ≠ 0 → dS_entropy G L * (G * L) = 3 * Real.pi) ∧
    cyclic_s991_temperatureEntropyLogSpan
      (de_sitter_entropy_log10.value : ℝ)
      (de_sitter_temperature_log10_eV.value : ℝ) = 155 ∧
    cyclic_s991_temperatureEntropyLogSpan
      (Real.logb 10 (dS_entropy 1 measuredLambdaPlanck))
      (Real.logb 10 derived_dS_temperature_eV) ∈ Set.Icc (153 : ℝ) 159 ∧
    Real.logb 10 (dS_entropy 1 measuredLambdaPlanck) ∉ Set.Icc (100 : ℝ) 108 ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  have hdS := dS_entropy_log10_band_derived
  have hT := dS_temperature_log10_band_derived
  rw [Set.mem_Icc] at hdS hT
  refine ⟨?_, ?_, ?_, ?_, derived_dS_entropy_exceeds_universe_band.2,
    deSitterTemperatureTest_consistent, universeEntropyTest_consistent⟩
  · intro G L c hc
    unfold dS_entropy
    ring
  · intro G L hG hL
    unfold dS_entropy
    have hGL : G * L ≠ 0 := mul_ne_zero hG hL
    exact div_mul_cancel₀ (3 * Real.pi) hGL
  · unfold cyclic_s991_temperatureEntropyLogSpan
    simp [de_sitter_entropy_log10, de_sitter_temperature_log10_eV]
    norm_num
  · unfold cyclic_s991_temperatureEntropyLogSpan
    rw [Set.mem_Icc]
    constructor <;> linarith [hdS.1, hdS.2, hT.1, hT.2]

#check cyclic_s991_temperatureEntropyLogSpan
#check cyclic_s991_horizon_radius_and_hubble_reciprocity_matches_derived
#check cyclic_s991_dS_entropy_scaling_and_temperature_hierarchy_matches_derived

/-- Gibbons–Hawking horizon temperature `T_dS = 1 / (2π R_H)` expressed as a function of the
    de Sitter horizon radius `R_H = H⁻¹` in Planck units. -/
noncomputable def cyclic_s995_gibbonsHawkingTempFromRadius (R_H : ℝ) : ℝ :=
  1 / (2 * Real.pi * R_H)

/-- Bekenstein–Hawking horizon area `A_dS = 4π R_H²` expressed as a function of the
    de Sitter horizon radius `R_H` in Planck units. -/
noncomputable def cyclic_s995_bekensteinAreaFromRadius (R_H : ℝ) : ℝ :=
  4 * Real.pi * R_H ^ 2

/-- Logarithmic span `log₁₀ S_obs - log₁₀(T_dS / eV)` between the observable-universe
    entropy and the Gibbons–Hawking horizon temperature in eV. -/
noncomputable def cyclic_s995_obsEntropyToTempLogSpan (s_obs_log10 t_dS_log10 : ℝ) : ℝ :=
  s_obs_log10 - t_dS_log10

/-- **Derived de Sitter area-temperature scale invariant `A_dS T_dS² = 1 / π` and surface-gravity bracket lock.**
    Proves that for every nonzero horizon radius `R_H`, `A_dS(R_H) · T_dS(R_H)² = 1 / π`
    (independent of `R_H`), verifies that `cyclic_s995_gibbonsHawkingTempFromRadius` and
    `cyclic_s995_bekensteinAreaFromRadius` evaluated at `measuredDeSitterPatch.horizonRadius`
    recover `measuredDeSitterPatch.temperature` and `measuredDeSitterPatch.horizonArea`, and
    brackets the horizon surface gravity `2π T_dS = H` in `[98 / 10⁶³, 99 / 10⁶³]` Planck units,
    with `DeSitterTemperatureTest` consistent. -/
theorem cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived :
    (∀ R_H : ℝ, R_H ≠ 0 →
      cyclic_s995_bekensteinAreaFromRadius R_H *
        (cyclic_s995_gibbonsHawkingTempFromRadius R_H) ^ 2 = 1 / Real.pi) ∧
    cyclic_s995_gibbonsHawkingTempFromRadius measuredDeSitterPatch.horizonRadius =
      measuredDeSitterPatch.temperature ∧
    cyclic_s995_bekensteinAreaFromRadius measuredDeSitterPatch.horizonRadius =
      measuredDeSitterPatch.horizonArea ∧
    2 * Real.pi * measuredDeSitterPatch.temperature ∈
      Set.Icc (98 / (10 : ℝ) ^ 63) (99 / (10 : ℝ) ^ 63) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
  refine ⟨?_, ?_, ?_, ?_, deSitterTemperatureTest_consistent⟩
  · intro R_H hR
    unfold cyclic_s995_bekensteinAreaFromRadius cyclic_s995_gibbonsHawkingTempFromRadius
    field_simp [hR, hpi_ne]
    ring
  · unfold cyclic_s995_gibbonsHawkingTempFromRadius DeSitterPatch.horizonRadius
      DeSitterPatch.temperature
    field_simp [hH_ne, hpi_ne]
  · unfold cyclic_s995_bekensteinAreaFromRadius DeSitterPatch.horizonRadius
      DeSitterPatch.horizonArea
    field_simp [hH_ne]
  · have h2piT : 2 * Real.pi * measuredDeSitterPatch.temperature =
        Real.sqrt (measuredLambdaPlanck / 3) := by
      unfold DeSitterPatch.temperature measuredDeSitterPatch
      dsimp
      field_simp [hpi_ne]
    rw [h2piT]
    exact measuredH_bracket

/-- **Derived three-scale logarithmic telescoping law, flat-ΛCDM `Λ` homogeneity, and 137-dex observable-to-temperature enclosure lock.**
    Proves that `cyclic_w5_entropyGapDex s_dS s_obs + cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS`
    telescopes to `cyclic_s991_temperatureEntropyLogSpan s_dS t_dS`, that `cyclic_w5_flatLCDMLambdaPlanck`
    scales linearly in `Ω_Λ` and quadratically in `H₀`, and that `cyclic_s995_obsEntropyToTempLogSpan`
    equals `137` dex at the central literals (`104 - (-33)`) and lies in `[136, 139]` dex across
    `observable_universe_entropy_log10.interval` against the derived Gibbons–Hawking temperature,
    with `UniverseEntropyTest` and `DeSitterEntropyTest` consistent. -/
theorem cyclic_s995_three_scale_log_telescoping_and_lambda_scaling_matches_derived :
    (∀ s_dS s_obs t_dS : ℝ,
      cyclic_w5_entropyGapDex s_dS s_obs +
        cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS =
        cyclic_s991_temperatureEntropyLogSpan s_dS t_dS) ∧
    (∀ omega_lambda H0 c : ℝ,
      cyclic_w5_flatLCDMLambdaPlanck (c * omega_lambda) H0 =
        c * cyclic_w5_flatLCDMLambdaPlanck omega_lambda H0 ∧
      cyclic_w5_flatLCDMLambdaPlanck omega_lambda (c * H0) =
        c ^ 2 * cyclic_w5_flatLCDMLambdaPlanck omega_lambda H0) ∧
    cyclic_s995_obsEntropyToTempLogSpan
      (observable_universe_entropy_log10.value : ℝ)
      (de_sitter_temperature_log10_eV.value : ℝ) = 137 ∧
    (∀ s_obs ∈ observable_universe_entropy_log10.interval,
      cyclic_s995_obsEntropyToTempLogSpan s_obs
        (Real.logb 10 derived_dS_temperature_eV) ∈ Set.Icc (136 : ℝ) 139) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) := by
  have hT := dS_temperature_log10_band_derived
  rw [Set.mem_Icc] at hT
  refine ⟨?_, ?_, ?_, ?_, universeEntropyTest_consistent, deSitterEntropyTest_consistent⟩
  · intro s_dS s_obs t_dS
    unfold cyclic_w5_entropyGapDex cyclic_s995_obsEntropyToTempLogSpan
      cyclic_s991_temperatureEntropyLogSpan
    ring
  · intro omega_lambda H0 c
    unfold cyclic_w5_flatLCDMLambdaPlanck
    constructor <;> ring
  · unfold cyclic_s995_obsEntropyToTempLogSpan
    simp [observable_universe_entropy_log10, de_sitter_temperature_log10_eV]
    norm_num
  · intro s_obs hobs
    rw [Measurement.interval, Set.mem_Icc] at hobs
    simp only [observable_universe_entropy_log10] at hobs
    push_cast at hobs
    unfold cyclic_s995_obsEntropyToTempLogSpan
    rw [Set.mem_Icc]
    constructor <;> linarith [hobs.1, hobs.2, hT.1, hT.2]

#check cyclic_s995_gibbonsHawkingTempFromRadius
#check cyclic_s995_bekensteinAreaFromRadius
#check cyclic_s995_obsEntropyToTempLogSpan
#check cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived
#check cyclic_s995_three_scale_log_telescoping_and_lambda_scaling_matches_derived

/-- Bekenstein–Hawking de Sitter entropy `S_dS(R_H) = π R_H²` expressed as a function of
    the de Sitter horizon radius `R_H` in Planck units (`G = 1`). -/
noncomputable def cyclic_s999_bekensteinEntropyFromRadius (R_H : ℝ) : ℝ :=
  Real.pi * R_H ^ 2

/-- Inverse Gibbons–Hawking relation `Λ(G, S) = 3π / (G S)` recovering the cosmological
    constant from Newton's constant `G` and de Sitter horizon entropy `S`. -/
noncomputable def cyclic_s999_lambdaFromEntropy (G S : ℝ) : ℝ :=
  3 * Real.pi / (G * S)

/-- **Derived de Sitter radius-entropy Smarr law `S_dS(R_H) T_dS(R_H) = R_H / 2`, scale invariant `S T² = 1/(4π)`, and patch entropy bracket lock.**
    Proves that `4 S_dS(R_H) = A_dS(R_H)`, `S_dS(R_H) T_dS(R_H) = R_H / 2`, and
    `S_dS(R_H) T_dS(R_H)² = 1 / (4π)` for every `R_H ≠ 0`, verifies that evaluating
    `cyclic_s999_bekensteinEntropyFromRadius` at `measuredDeSitterPatch.horizonRadius` recovers
    `measuredDeSitterPatch.entropy` inside `[10¹²⁰, 10¹²⁵]`, and certifies `DeSitterEntropyTest`
    consistency. -/
theorem cyclic_s999_bekenstein_entropy_radius_law_and_smarr_identity_matches_derived :
    (∀ R_H : ℝ,
      4 * cyclic_s999_bekensteinEntropyFromRadius R_H =
        cyclic_s995_bekensteinAreaFromRadius R_H) ∧
    (∀ R_H : ℝ, R_H ≠ 0 →
      cyclic_s999_bekensteinEntropyFromRadius R_H *
        cyclic_s995_gibbonsHawkingTempFromRadius R_H = R_H / 2 ∧
      cyclic_s999_bekensteinEntropyFromRadius R_H *
        (cyclic_s995_gibbonsHawkingTempFromRadius R_H) ^ 2 = 1 / (4 * Real.pi)) ∧
    cyclic_s999_bekensteinEntropyFromRadius measuredDeSitterPatch.horizonRadius =
      measuredDeSitterPatch.entropy ∧
    cyclic_s999_bekensteinEntropyFromRadius measuredDeSitterPatch.horizonRadius ∈
      Set.Icc ((10 : ℝ) ^ 120) ((10 : ℝ) ^ 125) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hent_eq :
      cyclic_s999_bekensteinEntropyFromRadius measuredDeSitterPatch.horizonRadius =
        measuredDeSitterPatch.entropy := by
    have hrad : cyclic_s999_bekensteinEntropyFromRadius measuredDeSitterPatch.horizonRadius =
        cyclic_s995_bekensteinAreaFromRadius measuredDeSitterPatch.horizonRadius / 4 := by
      unfold cyclic_s999_bekensteinEntropyFromRadius cyclic_s995_bekensteinAreaFromRadius
      ring
    have harea :=
      cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived.2.2.1
    have h4 : measuredDeSitterPatch.entropy = measuredDeSitterPatch.horizonArea / 4 := by
      simpa [measuredDeSitterPatch] using measuredDeSitterPatch.entropy_eq_area_div_four
    linarith [hrad, harea, h4]
  refine ⟨?_, ?_, hent_eq, ?_, deSitterEntropyTest_consistent⟩
  · intro R_H
    unfold cyclic_s999_bekensteinEntropyFromRadius cyclic_s995_bekensteinAreaFromRadius
    ring
  · intro R_H hR
    unfold cyclic_s999_bekensteinEntropyFromRadius cyclic_s995_gibbonsHawkingTempFromRadius
    constructor
    · field_simp [hR, hpi_ne]
    · field_simp [hR, hpi_ne]
      ring
  · rw [hent_eq, cyclic_s987_patch_entropy_and_area_matches_derived.1]
    exact dS_entropy_measured_bracket

/-- **Derived Gibbons–Hawking `Λ ↔ S_dS` involution, measured-patch `Λ` recovery, and 1σ entropy-gap enclosure lock.**
    Proves that `cyclic_s999_lambdaFromEntropy G` and `dS_entropy G` are two-sided inverses for
    all nonzero `G, Λ, S`, verifies that `cyclic_s999_lambdaFromEntropy 1 measuredDeSitterPatch.entropy`
    recovers `measuredLambdaPlanck` (`> 0`), and brackets `cyclic_w5_entropyGapDex s_dS s_obs ∈ [15, 21]` dex
    across `de_sitter_entropy_log10.interval` and `observable_universe_entropy_log10.interval`,
    with `DeSitterEntropyTest`, `DeSitterTemperatureTest`, and `UniverseEntropyTest` consistent. -/
theorem cyclic_s999_lambda_entropy_involution_and_interval_gap_matches_derived :
    (∀ G L : ℝ, G ≠ 0 → L ≠ 0 →
      cyclic_s999_lambdaFromEntropy G (dS_entropy G L) = L ∧
      dS_entropy G (cyclic_s999_lambdaFromEntropy G L) = L) ∧
    cyclic_s999_lambdaFromEntropy 1 measuredDeSitterPatch.entropy = measuredLambdaPlanck ∧
    (∀ s_dS ∈ de_sitter_entropy_log10.interval,
      ∀ s_obs ∈ observable_universe_entropy_log10.interval,
        cyclic_w5_entropyGapDex s_dS s_obs ∈ Set.Icc (15 : ℝ) 21) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hinv : ∀ G L : ℝ, G ≠ 0 → L ≠ 0 →
      cyclic_s999_lambdaFromEntropy G (dS_entropy G L) = L ∧
      dS_entropy G (cyclic_s999_lambdaFromEntropy G L) = L := by
    intro G L hG hL
    unfold cyclic_s999_lambdaFromEntropy dS_entropy
    constructor <;> field_simp [hG, hL, hpi_ne]
  refine ⟨hinv, ?_, ?_,
    deSitterEntropyTest_consistent, deSitterTemperatureTest_consistent,
    universeEntropyTest_consistent⟩
  · rw [cyclic_s987_patch_entropy_and_area_matches_derived.1]
    have hL_ne : measuredLambdaPlanck ≠ 0 := by
      unfold measuredLambdaPlanck
      norm_num
    exact (hinv 1 measuredLambdaPlanck one_ne_zero hL_ne).1
  · intro s_dS hdS s_obs hobs
    rw [Measurement.interval, Set.mem_Icc] at hdS hobs
    simp only [de_sitter_entropy_log10] at hdS
    simp only [observable_universe_entropy_log10] at hobs
    push_cast at hdS hobs
    unfold cyclic_w5_entropyGapDex
    rw [Set.mem_Icc]
    constructor <;> linarith [hdS.1, hdS.2, hobs.1, hobs.2]

#check cyclic_s999_bekensteinEntropyFromRadius
#check cyclic_s999_lambdaFromEntropy
#check cyclic_s999_bekenstein_entropy_radius_law_and_smarr_identity_matches_derived
#check cyclic_s999_lambda_entropy_involution_and_interval_gap_matches_derived

/-- Inverse Gibbons–Hawking relation `R_H(T_dS) = 1 / (2π T_dS)` recovering the de Sitter
    horizon radius from the horizon temperature `T_dS` in Planck units. -/
noncomputable def cyclic_s1003_horizonRadiusFromTemp (T_dS : ℝ) : ℝ :=
  1 / (2 * Real.pi * T_dS)

/-- Bekenstein–Hawking de Sitter entropy `S_dS(H) = π / H²` expressed as a function of
    the de Sitter Hubble expansion rate `H` in Planck units (`G = 1`). -/
noncomputable def cyclic_s1003_bekensteinEntropyFromHubble (H : ℝ) : ℝ :=
  Real.pi / H ^ 2

/-- **Derived Gibbons–Hawking `R_H ↔ T_dS` involution, inverse-square temperature entropy law, and horizon-radius bracket lock.**
    Proves that `cyclic_s1003_horizonRadiusFromTemp` and `cyclic_s995_gibbonsHawkingTempFromRadius`
    are mutual two-sided inverses for nonzero arguments, that
    `S_dS(R_H(T_dS)) = 1 / (4π T_dS²)`, and that evaluating `cyclic_s1003_horizonRadiusFromTemp`
    at `measuredDeSitterPatch.temperature` recovers `measuredDeSitterPatch.horizonRadius` inside
    `[10⁶³ / 99, 10⁶³ / 98]`, with `DeSitterTemperatureTest` consistent. -/
theorem cyclic_s1003_horizon_radius_temperature_involution_and_entropy_temp_law_matches_derived :
    (∀ R_H : ℝ, R_H ≠ 0 →
      cyclic_s1003_horizonRadiusFromTemp (cyclic_s995_gibbonsHawkingTempFromRadius R_H) = R_H ∧
      cyclic_s995_gibbonsHawkingTempFromRadius (cyclic_s1003_horizonRadiusFromTemp R_H) = R_H) ∧
    (∀ T_dS : ℝ, T_dS ≠ 0 →
      cyclic_s999_bekensteinEntropyFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS) =
        1 / (4 * Real.pi * T_dS ^ 2)) ∧
    cyclic_s1003_horizonRadiusFromTemp measuredDeSitterPatch.temperature =
      measuredDeSitterPatch.horizonRadius ∧
    cyclic_s1003_horizonRadiusFromTemp measuredDeSitterPatch.temperature ∈
      Set.Icc ((10 : ℝ) ^ 63 / 99) ((10 : ℝ) ^ 63 / 98) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hinv : ∀ R_H : ℝ, R_H ≠ 0 →
      cyclic_s1003_horizonRadiusFromTemp (cyclic_s995_gibbonsHawkingTempFromRadius R_H) = R_H ∧
      cyclic_s995_gibbonsHawkingTempFromRadius (cyclic_s1003_horizonRadiusFromTemp R_H) = R_H := by
    intro R_H hR
    unfold cyclic_s1003_horizonRadiusFromTemp cyclic_s995_gibbonsHawkingTempFromRadius
    constructor <;> field_simp [hR, hpi_ne]
  have hR_ne : measuredDeSitterPatch.horizonRadius ≠ 0 := by
    have hrec := cyclic_s991_horizon_radius_and_hubble_reciprocity_matches_derived.1
    intro h0
    rw [h0, zero_mul] at hrec
    exact zero_ne_one hrec
  have hrad_eq :
      cyclic_s1003_horizonRadiusFromTemp measuredDeSitterPatch.temperature =
        measuredDeSitterPatch.horizonRadius := by
    rw [← cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived.2.1]
    exact (hinv measuredDeSitterPatch.horizonRadius hR_ne).1
  refine ⟨hinv, ?_, hrad_eq, ?_, deSitterTemperatureTest_consistent⟩
  · intro T_dS hT
    unfold cyclic_s999_bekensteinEntropyFromRadius cyclic_s1003_horizonRadiusFromTemp
    field_simp [hT, hpi_ne]
    ring
  · rw [hrad_eq]
    exact cyclic_s991_horizon_radius_and_hubble_reciprocity_matches_derived.2.2.1

/-- **Derived de Sitter Hubble-entropy law `S_dS(H) = π / H²`, Friedmann `Λ = 3H²` closure, and 1σ log-span enclosure lock.**
    Proves that `S_dS(R_H = 1/H) = π / H²` with `S_dS(H) · H² = π`, that `dS_entropy G (3 H²) = S_dS(H) / G`
    for nonzero `G, H`, verifies `cyclic_s1003_bekensteinEntropyFromHubble measuredDeSitterPatch.H = measuredDeSitterPatch.entropy`,
    and across the 1σ intervals of `de_sitter_entropy_log10`, `de_sitter_temperature_log10_eV`, and
    `observable_universe_entropy_log10` brackets `cyclic_s991_temperatureEntropyLogSpan ∈ [153, 157]` dex
    and `cyclic_s995_obsEntropyToTempLogSpan ∈ [134, 140]` dex, with `DeSitterEntropyTest` and
    `UniverseEntropyTest` consistent. -/
theorem cyclic_s1003_hubble_entropy_scaling_and_three_band_log_span_matches_derived :
    (∀ H : ℝ, H ≠ 0 →
      cyclic_s999_bekensteinEntropyFromRadius (1 / H) =
        cyclic_s1003_bekensteinEntropyFromHubble H ∧
      cyclic_s1003_bekensteinEntropyFromHubble H * H ^ 2 = Real.pi) ∧
    (∀ G H : ℝ, G ≠ 0 → H ≠ 0 →
      dS_entropy G (3 * H ^ 2) = cyclic_s1003_bekensteinEntropyFromHubble H / G) ∧
    cyclic_s1003_bekensteinEntropyFromHubble measuredDeSitterPatch.H =
      measuredDeSitterPatch.entropy ∧
    (∀ s_dS ∈ de_sitter_entropy_log10.interval,
      ∀ t_dS ∈ de_sitter_temperature_log10_eV.interval,
        ∀ s_obs ∈ observable_universe_entropy_log10.interval,
          cyclic_s991_temperatureEntropyLogSpan s_dS t_dS ∈ Set.Icc (153 : ℝ) 157 ∧
          cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS ∈ Set.Icc (134 : ℝ) 140) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
  have hH_law : ∀ H : ℝ, H ≠ 0 →
      cyclic_s999_bekensteinEntropyFromRadius (1 / H) =
        cyclic_s1003_bekensteinEntropyFromHubble H ∧
      cyclic_s1003_bekensteinEntropyFromHubble H * H ^ 2 = Real.pi := by
    intro H hH
    unfold cyclic_s999_bekensteinEntropyFromRadius cyclic_s1003_bekensteinEntropyFromHubble
    constructor <;> field_simp [hH]
  refine ⟨hH_law, ?_, ?_, ?_,
    deSitterEntropyTest_consistent, universeEntropyTest_consistent⟩
  · intro G H hG hH
    unfold dS_entropy cyclic_s1003_bekensteinEntropyFromHubble
    field_simp [hG, hH]
  · have hrad : measuredDeSitterPatch.horizonRadius = 1 / measuredDeSitterPatch.H := rfl
    rw [← (hH_law measuredDeSitterPatch.H hH_ne).1, ← hrad]
    exact cyclic_s999_bekenstein_entropy_radius_law_and_smarr_identity_matches_derived.2.2.1
  · intro s_dS hdS t_dS ht s_obs hobs
    rw [Measurement.interval, Set.mem_Icc] at hdS ht hobs
    simp only [de_sitter_entropy_log10] at hdS
    simp only [de_sitter_temperature_log10_eV] at ht
    simp only [observable_universe_entropy_log10] at hobs
    push_cast at hdS ht hobs
    unfold cyclic_s991_temperatureEntropyLogSpan cyclic_s995_obsEntropyToTempLogSpan
    refine ⟨⟨by linarith [hdS.1, ht.2], by linarith [hdS.2, ht.1]⟩,
            ⟨by linarith [hobs.1, ht.2], by linarith [hobs.2, ht.1]⟩⟩

#check cyclic_s1003_horizonRadiusFromTemp
#check cyclic_s1003_bekensteinEntropyFromHubble
#check cyclic_s1003_horizon_radius_temperature_involution_and_entropy_temp_law_matches_derived
#check cyclic_s1003_hubble_entropy_scaling_and_three_band_log_span_matches_derived

/-- Bekenstein–Hawking de Sitter horizon area `A_dS(T_dS) = 1 / (π T_dS²)` expressed as a
    function of the Gibbons–Hawking horizon temperature `T_dS` in Planck units. -/
noncomputable def cyclic_s1007_bekensteinAreaFromTemp (T_dS : ℝ) : ℝ :=
  1 / (Real.pi * T_dS ^ 2)

/-- De Sitter Friedmann cosmological constant `Λ(H) = 3 H²` as a function of the de Sitter
    Hubble expansion rate `H` in Planck units. -/
noncomputable def cyclic_s1007_lambdaFromHubble (H : ℝ) : ℝ :=
  3 * H ^ 2

/-- **Derived de Sitter area-temperature law `A_dS(R_H(T_dS)) = 1 / (π T_dS²)`, quarter-area entropy relation, and patch area recovery lock.**
    Proves that composing `cyclic_s995_bekensteinAreaFromRadius` with `cyclic_s1003_horizonRadiusFromTemp`
    yields `cyclic_s1007_bekensteinAreaFromTemp T_dS = 4 S_dS(R_H(T_dS))` for `T_dS ≠ 0`, verifies that
    evaluating `cyclic_s1007_bekensteinAreaFromTemp` at `measuredDeSitterPatch.temperature` recovers
    `measuredDeSitterPatch.horizonArea`, and brackets its quarter-area `A_dS / 4 ∈ [10¹²⁰, 10¹²⁵]`,
    with `DeSitterEntropyTest` and `DeSitterTemperatureTest` consistent. -/
theorem cyclic_s1007_horizon_area_temperature_law_and_patch_area_recovery_matches_derived :
    (∀ T_dS : ℝ, T_dS ≠ 0 →
      cyclic_s995_bekensteinAreaFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS) =
        cyclic_s1007_bekensteinAreaFromTemp T_dS ∧
      cyclic_s1007_bekensteinAreaFromTemp T_dS =
        4 * cyclic_s999_bekensteinEntropyFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS)) ∧
    cyclic_s1007_bekensteinAreaFromTemp measuredDeSitterPatch.temperature =
      measuredDeSitterPatch.horizonArea ∧
    cyclic_s1007_bekensteinAreaFromTemp measuredDeSitterPatch.temperature / 4 ∈
      Set.Icc ((10 : ℝ) ^ 120) ((10 : ℝ) ^ 125) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hlaw : ∀ T_dS : ℝ, T_dS ≠ 0 →
      cyclic_s995_bekensteinAreaFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS) =
        cyclic_s1007_bekensteinAreaFromTemp T_dS ∧
      cyclic_s1007_bekensteinAreaFromTemp T_dS =
        4 * cyclic_s999_bekensteinEntropyFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS) := by
    intro T_dS hT
    unfold cyclic_s995_bekensteinAreaFromRadius cyclic_s1003_horizonRadiusFromTemp
      cyclic_s1007_bekensteinAreaFromTemp cyclic_s999_bekensteinEntropyFromRadius
    constructor
    · field_simp [hT, hpi_ne]
      ring
    · field_simp [hT, hpi_ne]
      ring
  have hT_ne : measuredDeSitterPatch.temperature ≠ 0 := by
    unfold DeSitterPatch.temperature
    have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
    positivity
  have harea_eq :
      cyclic_s1007_bekensteinAreaFromTemp measuredDeSitterPatch.temperature =
        measuredDeSitterPatch.horizonArea := by
    rw [← (hlaw measuredDeSitterPatch.temperature hT_ne).1,
        cyclic_s1003_horizon_radius_temperature_involution_and_entropy_temp_law_matches_derived.2.2.1]
    exact cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived.2.2.1
  refine ⟨hlaw, harea_eq, ?_, deSitterEntropyTest_consistent, deSitterTemperatureTest_consistent⟩
  have h4 : measuredDeSitterPatch.entropy = measuredDeSitterPatch.horizonArea / 4 := by
    simpa [measuredDeSitterPatch] using measuredDeSitterPatch.entropy_eq_area_div_four
  rw [harea_eq, ← h4, cyclic_s987_patch_entropy_and_area_matches_derived.1]
  exact dS_entropy_measured_bracket

/-- **Derived de Sitter Friedmann `Λ(H) = 3 H²` entropy roundtrip, measured-patch `Λ` recovery, and log-span difference invariance lock.**
    Proves that `cyclic_s999_lambdaFromEntropy 1 (cyclic_s1003_bekensteinEntropyFromHubble H) = cyclic_s1007_lambdaFromHubble H`
    and `dS_entropy 1 (cyclic_s1007_lambdaFromHubble H) = cyclic_s1003_bekensteinEntropyFromHubble H` for `H ≠ 0`,
    verifies `cyclic_s1007_lambdaFromHubble measuredDeSitterPatch.H = measuredLambdaPlanck`, and proves that
    `cyclic_s991_temperatureEntropyLogSpan s_dS t_dS - cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS = cyclic_w5_entropyGapDex s_dS s_obs`
    while bracketing `s_dS + s_obs ∈ [223, 229]` across the 1σ intervals, with `DeSitterEntropyTest`
    and `UniverseEntropyTest` consistent. -/
theorem cyclic_s1007_friedmann_lambda_hubble_closure_and_log_span_difference_matches_derived :
    (∀ H : ℝ, H ≠ 0 →
      cyclic_s999_lambdaFromEntropy 1 (cyclic_s1003_bekensteinEntropyFromHubble H) =
        cyclic_s1007_lambdaFromHubble H ∧
      dS_entropy 1 (cyclic_s1007_lambdaFromHubble H) =
        cyclic_s1003_bekensteinEntropyFromHubble H) ∧
    cyclic_s1007_lambdaFromHubble measuredDeSitterPatch.H = measuredLambdaPlanck ∧
    (∀ s_dS s_obs t_dS : ℝ,
      cyclic_s991_temperatureEntropyLogSpan s_dS t_dS -
        cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS =
        cyclic_w5_entropyGapDex s_dS s_obs) ∧
    (∀ s_dS ∈ de_sitter_entropy_log10.interval,
      ∀ s_obs ∈ observable_universe_entropy_log10.interval,
        s_dS + s_obs ∈ Set.Icc (223 : ℝ) 229) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
  have hround : ∀ H : ℝ, H ≠ 0 →
      cyclic_s999_lambdaFromEntropy 1 (cyclic_s1003_bekensteinEntropyFromHubble H) =
        cyclic_s1007_lambdaFromHubble H ∧
      dS_entropy 1 (cyclic_s1007_lambdaFromHubble H) =
        cyclic_s1003_bekensteinEntropyFromHubble H := by
    intro H hH
    unfold cyclic_s999_lambdaFromEntropy cyclic_s1003_bekensteinEntropyFromHubble
      cyclic_s1007_lambdaFromHubble dS_entropy
    constructor <;> field_simp [hH, hpi_ne]
  refine ⟨hround, ?_, ?_, ?_, deSitterEntropyTest_consistent, universeEntropyTest_consistent⟩
  · rw [← (hround measuredDeSitterPatch.H hH_ne).1,
        cyclic_s1003_hubble_entropy_scaling_and_three_band_log_span_matches_derived.2.2.1]
    exact cyclic_s999_lambda_entropy_involution_and_interval_gap_matches_derived.2.1
  · intro s_dS s_obs t_dS
    unfold cyclic_s991_temperatureEntropyLogSpan cyclic_s995_obsEntropyToTempLogSpan
      cyclic_w5_entropyGapDex
    ring
  · intro s_dS hdS s_obs hobs
    rw [Measurement.interval, Set.mem_Icc] at hdS hobs
    simp only [de_sitter_entropy_log10] at hdS
    simp only [observable_universe_entropy_log10] at hobs
    push_cast at hdS hobs
    rw [Set.mem_Icc]
    constructor <;> linarith [hdS.1, hdS.2, hobs.1, hobs.2]

/-- **Derived de Sitter Hubble-area law `A_dS(1/H) = 4 S_dS(H)`, linear Hubble temperature `T_dS(1/H) = H/(2π)`, and patch area bracket lock.**
    Proves that `cyclic_s995_bekensteinAreaFromRadius (1 / H) = 4 * cyclic_s1003_bekensteinEntropyFromHubble H`
    and `cyclic_s995_gibbonsHawkingTempFromRadius (1 / H) = H / (2 * Real.pi)` for `H ≠ 0`,
    verifies that evaluating both at `measuredDeSitterPatch.H` recovers `measuredDeSitterPatch.horizonArea`
    and `measuredDeSitterPatch.temperature`, and brackets `measuredDeSitterPatch.horizonArea ∈ [4 · 10¹²⁰, 4 · 10¹²⁵]`,
    with `DeSitterEntropyTest` and `DeSitterTemperatureTest` consistent. -/
theorem cyclic_s1011_area_hubble_matches_derived :
    (∀ H : ℝ, H ≠ 0 →
      cyclic_s995_bekensteinAreaFromRadius (1 / H) =
        4 * cyclic_s1003_bekensteinEntropyFromHubble H ∧
      cyclic_s995_gibbonsHawkingTempFromRadius (1 / H) = H / (2 * Real.pi)) ∧
    cyclic_s995_bekensteinAreaFromRadius (1 / measuredDeSitterPatch.H) =
      measuredDeSitterPatch.horizonArea ∧
    cyclic_s995_gibbonsHawkingTempFromRadius (1 / measuredDeSitterPatch.H) =
      measuredDeSitterPatch.temperature ∧
    measuredDeSitterPatch.horizonArea ∈
      Set.Icc (4 * (10 : ℝ) ^ 120) (4 * (10 : ℝ) ^ 125) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hrad : 1 / measuredDeSitterPatch.H = measuredDeSitterPatch.horizonRadius := rfl
  have hs995 := cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived
  have hs1007 := cyclic_s1007_horizon_area_temperature_law_and_patch_area_recovery_matches_derived
  refine ⟨?_, ?_, ?_, ?_, deSitterEntropyTest_consistent, deSitterTemperatureTest_consistent⟩
  · intro H hH
    unfold cyclic_s995_bekensteinAreaFromRadius cyclic_s1003_bekensteinEntropyFromHubble
      cyclic_s995_gibbonsHawkingTempFromRadius
    constructor
    · field_simp [hH]
    · field_simp [hH, hpi_ne]
  · rw [hrad]; exact hs995.2.2.1
  · rw [hrad]; exact hs995.2.1
  · have hq := hs1007.2.2.1
    rw [hs1007.2.1, Set.mem_Icc] at hq
    rw [Set.mem_Icc]
    constructor <;> linarith [hq.1, hq.2]

/-- **Derived de Sitter temperature-to-`Λ` law `Λ = 12 π² T_dS²`, patch `Λ` recovery, and combined log-span sum enclosure lock.**
    Proves that composing `cyclic_s999_lambdaFromEntropy 1` with `S_dS(R_H(T_dS))` yields
    `12 * Real.pi ^ 2 * T_dS ^ 2 = cyclic_s1007_lambdaFromHubble (2 * Real.pi * T_dS)` for `T_dS ≠ 0`,
    verifies that `12 * Real.pi ^ 2 * measuredDeSitterPatch.temperature ^ 2 = measuredLambdaPlanck`,
    and across the 1σ intervals brackets the combined logarithmic temperature span
    `cyclic_s991_temperatureEntropyLogSpan s_dS t_dS + cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS ∈ [287, 297]` dex,
    with `DeSitterEntropyTest`, `DeSitterTemperatureTest`, and `UniverseEntropyTest` consistent. -/
theorem cyclic_s1011_lambda_temp_matches_derived :
    (∀ T_dS : ℝ, T_dS ≠ 0 →
      cyclic_s999_lambdaFromEntropy 1
        (cyclic_s999_bekensteinEntropyFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS)) =
        12 * Real.pi ^ 2 * T_dS ^ 2 ∧
      12 * Real.pi ^ 2 * T_dS ^ 2 =
        cyclic_s1007_lambdaFromHubble (2 * Real.pi * T_dS)) ∧
    12 * Real.pi ^ 2 * measuredDeSitterPatch.temperature ^ 2 = measuredLambdaPlanck ∧
    (∀ s_dS ∈ de_sitter_entropy_log10.interval,
      ∀ s_obs ∈ observable_universe_entropy_log10.interval,
        ∀ t_dS ∈ de_sitter_temperature_log10_eV.interval,
          cyclic_s991_temperatureEntropyLogSpan s_dS t_dS +
            cyclic_s995_obsEntropyToTempLogSpan s_obs t_dS ∈ Set.Icc (287 : ℝ) 297) ∧
    TestablePrediction.isConsistent (alpha := DeSitterEntropyTest) ∧
    TestablePrediction.isConsistent (alpha := DeSitterTemperatureTest) ∧
    TestablePrediction.isConsistent (alpha := UniverseEntropyTest) := by
  have hpi_ne : Real.pi ≠ 0 := Real.pi_ne_zero
  have hT_ne : measuredDeSitterPatch.temperature ≠ 0 := by
    unfold DeSitterPatch.temperature
    have hH_ne : measuredDeSitterPatch.H ≠ 0 := ne_of_gt measuredDeSitterPatch.H_pos
    positivity
  have hlaw : ∀ T_dS : ℝ, T_dS ≠ 0 →
      cyclic_s999_lambdaFromEntropy 1
        (cyclic_s999_bekensteinEntropyFromRadius (cyclic_s1003_horizonRadiusFromTemp T_dS)) =
        12 * Real.pi ^ 2 * T_dS ^ 2 ∧
      12 * Real.pi ^ 2 * T_dS ^ 2 =
        cyclic_s1007_lambdaFromHubble (2 * Real.pi * T_dS) := by
    intro T_dS hT
    unfold cyclic_s999_lambdaFromEntropy cyclic_s999_bekensteinEntropyFromRadius
      cyclic_s1003_horizonRadiusFromTemp cyclic_s1007_lambdaFromHubble
    constructor
    · field_simp [hT, hpi_ne]
      ring
    · ring
  refine ⟨hlaw, ?_, ?_,
    deSitterEntropyTest_consistent, deSitterTemperatureTest_consistent,
    universeEntropyTest_consistent⟩
  · rw [← (hlaw measuredDeSitterPatch.temperature hT_ne).1,
        cyclic_s1003_horizon_radius_temperature_involution_and_entropy_temp_law_matches_derived.2.2.1,
        cyclic_s999_bekenstein_entropy_radius_law_and_smarr_identity_matches_derived.2.2.1]
    exact cyclic_s999_lambda_entropy_involution_and_interval_gap_matches_derived.2.1
  · intro s_dS hdS s_obs hobs t_dS ht
    rw [Measurement.interval, Set.mem_Icc] at hdS hobs ht
    simp only [de_sitter_entropy_log10] at hdS
    simp only [observable_universe_entropy_log10] at hobs
    simp only [de_sitter_temperature_log10_eV] at ht
    push_cast at hdS hobs ht
    unfold cyclic_s991_temperatureEntropyLogSpan cyclic_s995_obsEntropyToTempLogSpan
    rw [Set.mem_Icc]
    constructor <;> linarith [hdS.1, hdS.2, hobs.1, hobs.2, ht.1, ht.2]

#check cyclic_s1007_bekensteinAreaFromTemp
#check cyclic_s1007_lambdaFromHubble
#check cyclic_s1007_horizon_area_temperature_law_and_patch_area_recovery_matches_derived
#check cyclic_s1007_friedmann_lambda_hubble_closure_and_log_span_difference_matches_derived
#check cyclic_s1011_area_hubble_matches_derived
#check cyclic_s1011_lambda_temp_matches_derived

assert_pure_kernel de_sitter_entropy_log10_matches_derived
assert_pure_kernel de_sitter_temperature_log10_matches_derived
assert_pure_kernel cyclic_w5_entropy_hierarchy_gap_matches_derived
assert_pure_kernel cyclic_w5_lambda_planck_closure_matches_derived
assert_pure_kernel cyclic_s987_patch_entropy_and_area_matches_derived
assert_pure_kernel cyclic_s987_entropy_temperature_product_matches_derived
assert_pure_kernel cyclic_s991_horizon_radius_and_hubble_reciprocity_matches_derived
assert_pure_kernel cyclic_s991_dS_entropy_scaling_and_temperature_hierarchy_matches_derived
assert_pure_kernel cyclic_s995_horizon_temperature_area_law_and_planck_temp_bracket_matches_derived
assert_pure_kernel cyclic_s995_three_scale_log_telescoping_and_lambda_scaling_matches_derived
assert_pure_kernel cyclic_s999_bekenstein_entropy_radius_law_and_smarr_identity_matches_derived
assert_pure_kernel cyclic_s999_lambda_entropy_involution_and_interval_gap_matches_derived
assert_pure_kernel cyclic_s1003_horizon_radius_temperature_involution_and_entropy_temp_law_matches_derived
assert_pure_kernel cyclic_s1003_hubble_entropy_scaling_and_three_band_log_span_matches_derived
assert_pure_kernel cyclic_s1007_horizon_area_temperature_law_and_patch_area_recovery_matches_derived
assert_pure_kernel cyclic_s1007_friedmann_lambda_hubble_closure_and_log_span_difference_matches_derived
assert_pure_kernel cyclic_s1011_area_hubble_matches_derived
assert_pure_kernel cyclic_s1011_lambda_temp_matches_derived

end PhysProof



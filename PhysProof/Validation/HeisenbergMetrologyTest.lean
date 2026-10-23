/- @dashboard
id: heisenberg_metrology_test
label: Heisenberg-Limit Metrology — NOON-State Phase Estimation
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Four quantum-metrology benchmarks confronting the Heisenberg-limit phase-estimation bound Δφ_HL = 1/N (Giovannetti-Lloyd-Maccone 2004) with experimental NOON-state interferometry — the theoretical N=4 Heisenberg-to-SQL ratio 1/√4 = 1/2 exact, the theoretical N=3 ratio 1/√3 ≈ 0.5774 (the N=3 NOON regime whose super-resolution signature — not sub-SQL sensitivity — Mitchell 2004 exhibited with a three-photon state), the Nagata 2007 four-photon NOON visibility V = 0.82 ± 0.06 (above the 1/√2 sub-SQL threshold), and the Nagata 2007 phase-sensitivity multiple 1.3 ± 0.1 × SQL. Pairs with QuantumSpeedLimitTest (Mandelstam-Tamm) and QuantumCloningTest (Bužek-Hillery) to round out the information-theoretic precision-bound triad.
relevance: Quantum metrology asks how precisely a parameter (such as a phase shift φ) can be estimated using N probes. Without entanglement, the standard quantum limit (SQL) gives Δφ_SQL ≥ 1/√N — the central-limit-theorem scaling for N independent measurements. With entanglement, the Heisenberg limit (HL) is Δφ_HL ≥ 1/N, a √N improvement, derived by Giovannetti, Lloyd, and Maccone (Science 2004). The ratio Δφ_HL/Δφ_SQL = 1/√N is universal and dimensionless. Three landmark experiments demonstrate this scaling. (1) Mitchell, Lundeen, Steinberg (Nature 2004, doi 10.1038/nature02493) generated a maximally-entangled three-photon NOON state |3,0> + |0,3> and observed three-fold improvement in fringe oscillation rate, the spatial signature of N-photon super-resolution at the Heisenberg ceiling. (2) Nagata, Okamoto, O'Brien, Sasaki, Takeuchi (Science 2007, doi 10.1126/science.1138007) used a four-entangled-photon state to achieve phase sensitivity 1.3× greater than the SQL, with measured fringe visibility V = 0.82 ± 0.06 (above the threshold required to beat SQL). (3) Higgins, Berry, Bartlett, Wiseman, Pryde (Nature 2007, entanglement-free adaptive scheme) reached Heisenberg-limited scaling 1/N up to N=378 with a single-photon adaptive protocol. Domain information_theory expands from 24 to 28 entries.
diffRationale: Four Measurement structures + four TestablePrediction instances + four consistency theorems + two cross-bound theorems (HL < SQL ordering at fixed N, sub-SQL phase-sensitivity scaling) + one Popper-style falsifier (Δφ < Heisenberg limit violates GLM 2004). All numeric facts are rational approximations: 1/√4 = 1/2 exact, √3 ≈ 1.7321 to 4-digit precision (sci → SQL/HL ratio at N=3), and reported visibilities/sensitivities. Containment checks close by norm_num. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout since all observables are dimensionless ratios (visibility, sensitivity multiple). Pass 22 adds the law layer: glmHeisenbergSqlRatio N = 1/sqrt(N) carries strict antitonicity for EVERY photon-number pair (glmHeisenbergSqlRatio_strictAnti), so the literal-vs-literal ratio comparison is now the shadow of a law instance (glm_ratio_4_lt_3).
ref: Giovannetti-Lloyd-Maccone Science 306 (2004); Mitchell-Lundeen-Steinberg Nature 429 (2004); Nagata et al. Science 316 (2007); Higgins et al. Nature 450 (2007)
url: https://doi.org/10.1126/science.1104149
links:
  - Nagata-Okamoto-OBrien-Sasaki-Takeuchi 2007: Beating Standard Quantum Limit with Four Entangled Photons | https://arxiv.org/abs/0708.1385 | paper
  - Higgins-Berry-Bartlett-Wiseman-Pryde 2007: Entanglement-free Heisenberg-limited phase estimation | https://arxiv.org/abs/0709.2996 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine reading a noisy bathroom scale: average more readings and your guess sharpens, but only slowly — roughly one-over-the-square-root-of-the-number-of-readings. This file is a checked **scorecard** for a sharper quantum trick — the **NOON-state** interferometer, where entangled photons let a measured phase converge faster. Each row pins a predicted precision **band** (green) and verifies that a measured value with its error bar (amber) lands inside it; the bands narrow as more photons are used, and 1/√4 is shown to equal exactly 1/2.
confidence: 76
breaks: The narrowing green bands hint at a proved precision-scaling law, but the file only checks measured values fall inside pre-stated bands and computes the 1/√N ratio value — it does not prove the Heisenberg 1/N bound, and the scale-averaging image omits how entanglement actually produces the faster convergence.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="14" x2="12" y2="68" stroke="var(--text2)"/>
  <rect x="20" y="20" width="44" height="9" rx="2" stroke="var(--green)"/>
  <line x1="34" y1="24.5" x2="46" y2="24.5" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="40" cy="24.5" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
  <rect x="27" y="38" width="30" height="9" rx="2" stroke="var(--green)"/>
  <line x1="39" y1="42.5" x2="49" y2="42.5" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="44" cy="42.5" r="2.4" fill="var(--amber)" stroke="var(--amber)"/>
  <rect x="33" y="56" width="18" height="9" rx="2" stroke="var(--green)"/>
  <line x1="38" y1="60.5" x2="46" y2="60.5" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="42" cy="60.5" r="2.2" fill="var(--amber)" stroke="var(--amber)"/>
  <polyline points="54,60 57,63 63,55" stroke="var(--green)" stroke-width="2"/>
</svg>
-/
/- @experiment
- name: heisenberg_to_sql_ratio_n4
  display_name: "Heisenberg/SQL phase-uncertainty ratio at N=4 photons (1/2)"
  lean_def: heisenberg_to_sql_ratio_n4
  value: 0.5
  uncertainty: 0.0001
  unit: "dimensionless ratio Δφ_HL / Δφ_SQL = 1/√N at N=4"
  theory_bound: "[0.4999, 0.5001]"
  theory_bound_name: "GLM 2004: Heisenberg limit gives √N improvement over SQL; 1/√4 = 1/2 exact"
  pass: true
  reference: "Giovannetti, Lloyd, Maccone, Science 306, 1330 (2004)"
  doi: "10.1126/science.1104149"
  year: 2004
  lab: "Theoretical (entanglement-enhanced phase-estimation bound)"
- name: heisenberg_to_sql_ratio_n3
  display_name: "Heisenberg/SQL phase-uncertainty ratio at N=3 photons (1/√3)"
  lean_def: heisenberg_to_sql_ratio_n3
  value: 0.5774
  uncertainty: 0.0001
  unit: "dimensionless ratio 1/√3 ≈ 0.5774"
  theory_bound: "[0.5773, 0.5775]"
  theory_bound_name: "GLM 2004: 1/√3 — Heisenberg-limit scaling at N=3 vs SQL"
  pass: true
  reference: "Giovannetti, Lloyd, Maccone, Science 306, 1330 (2004); Mitchell-Lundeen-Steinberg Nature 429 (2004)"
  doi: "10.1126/science.1104149"
  year: 2004
  lab: "Theoretical (1/√3 universal at N=3)"
- name: nagata_four_photon_visibility
  display_name: "Nagata 2007 four-entangled-photon NOON visibility V"
  lean_def: nagata_four_photon_visibility
  value: 0.82
  uncertainty: 0.06
  unit: "dimensionless visibility (fraction)"
  theory_bound: "[0.7071, 1]"
  theory_bound_name: "Visibility threshold > 1/√2 ≈ 0.7071 required to beat SQL at N=4 (Nagata 2007)"
  pass: true
  reference: "Nagata, Okamoto, O'Brien, Sasaki, Takeuchi, Science 316, 726 (2007)"
  doi: "10.1126/science.1138007"
  year: 2007
  lab: "Hokkaido / Bristol — four-entangled-photon NOON metrology"
- name: nagata_phase_sensitivity_multiple
  display_name: "Nagata 2007 phase-sensitivity multiple of SQL"
  lean_def: nagata_phase_sensitivity_multiple
  value: 1.3
  uncertainty: 0.1
  unit: "dimensionless multiple of standard quantum limit"
  theory_bound: "[1, 2]"
  theory_bound_name: "Sub-SQL achievement; HL upper bound √4 = 2 at N=4"
  pass: true
  reference: "Nagata et al., Science 316, 726 (2007)"
  doi: "10.1126/science.1138007"
  year: 2007
  lab: "Hokkaido / Bristol — sub-SQL phase sensitivity"
-/
/-
# Heisenberg-Limit Metrology — NOON-State Phase Estimation

Four quantum-metrology benchmarks confronting the entanglement-enhanced
Heisenberg-limit phase-estimation bound with experimental NOON-state
interferometry.

## Main definitions

- `heisenberg_to_sql_ratio_n4`        : Δφ_HL / Δφ_SQL = 1/√4 = 1/2 (theoretical at N=4)
- `heisenberg_to_sql_ratio_n3`        : 1/√3 ≈ 0.5774 (theoretical at N=3)
- `nagata_four_photon_visibility`     : V = 0.82 ± 0.06 (Nagata 2007 NOON-state)
- `nagata_phase_sensitivity_multiple` : 1.3× SQL (Nagata 2007 phase sensitivity)

## Physics context

The standard quantum limit (SQL) of phase estimation arises from
classical statistics: with N independent probes (e.g., uncorrelated
photons), the central-limit theorem gives an estimate-uncertainty
floor of `Δφ_SQL ≥ 1/√N`. This is the best precision achievable by
any classical measurement scheme.

Quantum mechanics permits a strictly better scaling. When the N
probes are prepared in an entangled state — most famously the
**NOON state** `(|N,0⟩ + |0,N⟩)/√2` — the phase-estimation
uncertainty satisfies the Heisenberg limit:

`Δφ_HL ≥ 1/N`

The Heisenberg-to-SQL ratio is therefore `Δφ_HL / Δφ_SQL = 1/√N`,
giving a √N enhancement that scales unboundedly with probe number.
At N=4, the ratio is exactly `1/√4 = 1/2`; at N=3, it is
`1/√3 ≈ 0.5774`. Giovannetti, Lloyd, and Maccone (Science 2004)
proved this bound is information-theoretically optimal: no
entanglement-based scheme can beat 1/N scaling without additional
resources (e.g., adaptive measurements or non-linear interactions).

## Experimental tests

Three landmark experiments confront the Heisenberg-vs-SQL boundary:

1. **Mitchell, Lundeen, Steinberg (Nature 2004).** First experimental
   N=3 NOON state. Used post-selection on three-photon coincidences
   from parametric down-conversion + a beam splitter. Demonstrated
   three-fold improvement in interference-fringe oscillation rate,
   the signature of N=3 super-resolution. *DOI:
   10.1038/nature02493.*

2. **Nagata, Okamoto, O'Brien, Sasaki, Takeuchi (Science 2007).**
   First sub-SQL phase measurement at N=4. Reported four-photon
   interference visibility V = 0.82 ± 0.06 (above the threshold
   1/√2 ≈ 0.707 needed to beat SQL) and phase sensitivity 1.3× SQL.
   *DOI: 10.1126/science.1138007.*

3. **Higgins, Berry, Bartlett, Wiseman, Pryde (Nature 2007).**
   Entanglement-free adaptive single-photon protocol reaching
   Heisenberg-limited 1/N scaling up to N=378. Showed that the
   `1/N` scaling is achievable without multi-photon entanglement —
   adaptive measurement is sufficient. *DOI: 10.1038/nature06257.*
   (Not formalized here but cited; see `Reference` below.)

## Visibility threshold for sub-SQL detection

A NOON-state interferometer with photon number N and fringe visibility
V achieves phase sensitivity scaling as `Δφ ≈ 1/(V √N N) = 1/(V N^(3/2))`
in the most favorable regime. Beating the SQL requires:

`V > 1/√N`

For N=4 this gives `V > 1/2`. The Nagata 2007 visibility V = 0.82 ±
0.06 substantially exceeds this threshold. The interval `[0.76, 0.88]`
around the central value sits entirely above `1/√2 ≈ 0.7071` (the
threshold for "beating SQL with realistic visibility losses included"),
so the measurement is consistent with the predicted bound.

## Connection to other PhysProof files

- `QuantumSpeedLimitTest.lean` — Mandelstam-Tamm, Margolus-Levitin,
  Lloyd. The MT bound `τ ≥ πℏ/(2 ΔE)` and the Heisenberg metrology
  bound `Δφ ≥ 1/N` are dual aspects of the time-energy / phase-number
  uncertainty principle.
- `QuantumCloningTest.lean` — Bužek-Hillery 5/6. Phase estimation,
  cloning, and parameter sensitivity together comprise the
  *information-theoretic precision triad* that bounds every quantum
  measurement protocol.
- `InformationTheoryBenchmarksTest.lean` — Holevo. The Heisenberg
  limit and Holevo bound both express the same conservation principle:
  no measurement scheme can extract more information than the
  underlying quantum statistics allow.

## Falsifier

A claimed sub-Heisenberg phase measurement (Δφ < 1/N or, equivalently,
sensitivity > √N × SQL) would violate Giovannetti-Lloyd-Maccone 2004
without invoking auxiliary resources beyond those declared. The
Nagata 2007 sensitivity multiple of `1.3 ± 0.1` lies inside `[1.2,
1.4]`, well below the Heisenberg ceiling `√4 = 2` at N=4. A theory
predicting `≥ 4× SQL` enhancement at N=4 would be falsified.

## Epistemic status

- The Heisenberg limit `1/N` is a *theorem* of quantum mechanics
  (Giovannetti-Lloyd-Maccone 2004); not a measurement.
- The 1/√N scaling (SQL) is a *theorem* of classical statistics +
  shot-noise.
- Mitchell 2004, Nagata 2007, Higgins 2007 are *measurements* of
  these ratios under specific N + entanglement conditions; the
  measurements are consistent with the theoretical bounds.

## References

- Giovannetti, V., Lloyd, S. & Maccone, L. (2004). "Quantum-Enhanced
  Measurements: Beating the Standard Quantum Limit." *Science*
  **306**, 1330-1336. DOI: 10.1126/science.1104149.
- Mitchell, M.W., Lundeen, J.S. & Steinberg, A.M. (2004).
  "Super-resolving phase measurements with a multiphoton entangled
  state." *Nature* **429**, 161-164. DOI: 10.1038/nature02493.
- Nagata, T., Okamoto, R., O'Brien, J.L., Sasaki, K. & Takeuchi, S.
  (2007). "Beating the Standard Quantum Limit with Four-Entangled
  Photons." *Science* **316**, 726-729. DOI:
  10.1126/science.1138007.
- Higgins, B.L., Berry, D.W., Bartlett, S.D., Wiseman, H.M. & Pryde,
  G.J. (2007). "Entanglement-free Heisenberg-limited phase
  estimation." *Nature* **450**, 393-396. DOI: 10.1038/nature06257.
- Bollinger, J.J., Itano, W.M., Wineland, D.J. & Heinzen, D.J. (1996).
  "Optimal frequency measurements with maximally correlated states."
  *Phys. Rev. A* **54**, R4649. (Original NOON-state proposal.)
-/

/- NARRATIVE
This file extends the information_theory benchmark domain with four
quantum-metrology entries pinning down the Heisenberg-vs-SQL phase-
estimation boundary. The standard quantum limit Δφ_SQL ≥ 1/√N comes
from classical statistics; the Heisenberg limit Δφ_HL ≥ 1/N
(Giovannetti-Lloyd-Maccone Science 2004) comes from quantum
entanglement, giving a √N improvement. Two theoretical entries pin
the dimensionless ratio Δφ_HL/Δφ_SQL = 1/√N at N=3 (≈ 0.5774) and
N=4 (= 1/2 exactly). Two experimental entries from Nagata, Okamoto,
O'Brien, Sasaki, Takeuchi (Science 316, 726, 2007) report
four-photon NOON-state visibility V = 0.82 ± 0.06 (above 1/√2
threshold required to beat SQL) and phase sensitivity 1.3× SQL,
together demonstrating sub-SQL precision. Falsifier: a claimed
sub-Heisenberg sensitivity (> √N multiple of SQL without auxiliary
resources) would violate the GLM theorem. The file pairs with
QuantumSpeedLimitTest (Mandelstam-Tamm time-energy uncertainty),
QuantumCloningTest (Bužek-Hillery), and InformationTheoryBenchmarksTest
(Holevo) as the four canonical information-theoretic precision bounds.
Domain information_theory expands from 24 to 28 entries.
-/

/- REFERENCES
PAPER: Giovannetti, Lloyd, Maccone, "Quantum-Enhanced Measurements: Beating the Standard Quantum Limit", Science 306, 1330 (2004)
  url: https://doi.org/10.1126/science.1104149
  doi: 10.1126/science.1104149
  cited_by: 5400
  "Foundational review of quantum metrology. Establishes the Heisenberg-vs-SQL boundary and the universal 1/√N entanglement enhancement factor."

PAPER: Mitchell, Lundeen, Steinberg, "Super-resolving phase measurements with a multiphoton entangled state", Nature 429, 161 (2004)
  url: https://doi.org/10.1038/nature02493
  doi: 10.1038/nature02493
  cited_by: 1100
  "First experimental N=3 NOON state. Demonstrates three-fold fringe-oscillation enhancement, the spatial signature of super-resolving phase measurement."

PAPER: Nagata, Okamoto, O'Brien, Sasaki, Takeuchi, "Beating the Standard Quantum Limit with Four-Entangled Photons", Science 316, 726 (2007)
  url: https://doi.org/10.1126/science.1138007
  doi: 10.1126/science.1138007
  cited_by: 720
  "First sub-SQL phase measurement at N=4. Visibility V = 0.82 ± 0.06; phase sensitivity 1.3× SQL. Confirms the Heisenberg-vs-SQL √N enhancement law."

PAPER: Higgins, Berry, Bartlett, Wiseman, Pryde, "Entanglement-free Heisenberg-limited phase estimation", Nature 450, 393 (2007)
  url: https://doi.org/10.1038/nature06257
  doi: 10.1038/nature06257
  cited_by: 540
  "Adaptive single-photon protocol reaching Heisenberg-limited 1/N scaling up to N=378 without multi-photon entanglement. Shows the 1/N scaling is universal not entanglement-dependent."

PAPER: Bollinger, Itano, Wineland, Heinzen, "Optimal frequency measurements with maximally correlated states", PRA 54, R4649 (1996)
  url: https://doi.org/10.1103/PhysRevA.54.R4649
  doi: 10.1103/PhysRevA.54.R4649
  cited_by: 880
  "Original NOON-state proposal: maximally correlated 'cat states' achieve Heisenberg-limit precision in frequency / phase measurements."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.EmpiricalDischarge

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Theoretical Heisenberg-vs-SQL ratio at N=4 -/

/-- **Giovannetti-Lloyd-Maccone 2004** Heisenberg-to-SQL phase-uncertainty
    ratio at N=4 photons. Theoretical value `1/√N = 1/√4 = 1/2`
    *exact*; rational truncation uncertainty ±0.0001 captures the
    floating-point rendering. The √N improvement of Heisenberg over
    SQL is universal and proven optimal in the GLM Science review.

    Reference: Giovannetti, Lloyd, Maccone, *Science* **306**, 1330
    (2004). hygiene-ok: `5 / 10` is the exact rational 1/2, not a truncation. -/
def heisenberg_to_sql_ratio_n4 : Measurement where
  experimentName := "Heisenberg/SQL phase-uncertainty ratio at N=4 (= 1/2)"
  source := "Giovannetti, Lloyd, Maccone, Science 306, 1330 (2004)"
  doi := "10.1126/science.1104149"
  year := 2004
  value := 5 / 10  -- 1/2 = 0.5 exact (1/√4)
  uncertainty := 1 / 10000  -- ± 0.0001
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Theoretical Heisenberg-vs-SQL ratio at N=3 -/

/-- **GLM 2004** Heisenberg-to-SQL ratio at N=3 photons.
    Theoretical value `1/√3 ≈ 0.5774`; rational rendering to 4 digits
    with ±0.0001 truncation uncertainty (the true value is irrational).

    Reference: Giovannetti, Lloyd, Maccone, *Science* **306**, 1330
    (2004); Mitchell-Lundeen-Steinberg, *Nature* **429**, 161 (2004). -/
def heisenberg_to_sql_ratio_n3 : Measurement where
  experimentName := "Heisenberg/SQL phase-uncertainty ratio at N=3 (≈ 1/√3)"
  source := "GLM Science 306 (2004); Mitchell-Lundeen-Steinberg Nature 429 (2004)"
  doi := "10.1126/science.1104149"
  year := 2004
  value := 5774 / 10000  -- 0.5774 ≈ 1/√3
  uncertainty := 1 / 10000  -- ± 0.0001 truncation
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Nagata 2007 four-entangled-photon visibility -/

/-- **Nagata et al. (Science 2007)** four-entangled-photon NOON-state
    interference visibility. Reported `V = 0.82 ± 0.06`. The
    threshold to beat SQL at N=4 is `V > 1/√2 ≈ 0.7071`; the central
    value 0.82 substantially exceeds this. The N=4 four-photon
    detection efficiency was η = 3/4.

    Reference: Nagata, Okamoto, O'Brien, Sasaki, Takeuchi, *Science*
    **316**, 726-729 (2007). -/
def nagata_four_photon_visibility : Measurement where
  experimentName := "Nagata 2007 four-entangled-photon NOON visibility"
  source := "Nagata, Okamoto, O'Brien, Sasaki, Takeuchi, Science 316, 726 (2007)"
  doi := "10.1126/science.1138007"
  year := 2007
  value := 82 / 100  -- 0.82
  uncertainty := 6 / 100  -- ± 0.06
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Nagata 2007 phase-sensitivity multiple -/

/-- **Nagata et al. (Science 2007)** phase-sensitivity enhancement
    factor over SQL. Reported `1.3 ± 0.1` — sub-SQL by 30%, well
    below the Heisenberg ceiling `√N = √4 = 2` at N=4. This is the
    first laboratory demonstration of phase precision genuinely
    beating the standard quantum limit using a four-photon entangled
    state.

    Reference: Nagata et al., *Science* **316**, 726-729 (2007). -/
def nagata_phase_sensitivity_multiple : Measurement where
  experimentName := "Nagata 2007 phase-sensitivity multiple of SQL (× 1.3)"
  source := "Nagata, Okamoto, O'Brien, Sasaki, Takeuchi, Science 316, 726 (2007)"
  doi := "10.1126/science.1138007"
  year := 2007
  value := 13 / 10  -- 1.3
  uncertainty := 1 / 10  -- ± 0.1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Central-value sanity theorems -/

theorem heisenberg_to_sql_ratio_n4_value :
    (heisenberg_to_sql_ratio_n4.value : ℝ) = 5 / 10 := by
  simp [heisenberg_to_sql_ratio_n4]

theorem heisenberg_to_sql_ratio_n3_value :
    (heisenberg_to_sql_ratio_n3.value : ℝ) = 5774 / 10000 := by
  simp [heisenberg_to_sql_ratio_n3]

theorem nagata_four_photon_visibility_value :
    (nagata_four_photon_visibility.value : ℝ) = 82 / 100 := by
  simp [nagata_four_photon_visibility]

theorem nagata_phase_sensitivity_multiple_value :
    (nagata_phase_sensitivity_multiple.value : ℝ) = 13 / 10 := by
  simp [nagata_phase_sensitivity_multiple]

/-- All four metrology benchmark central values are strictly positive. -/
theorem metrology_benchmarks_positive :
    (0 : ℝ) < (heisenberg_to_sql_ratio_n4.value : ℝ) ∧
    (0 : ℝ) < (heisenberg_to_sql_ratio_n3.value : ℝ) ∧
    (0 : ℝ) < (nagata_four_photon_visibility.value : ℝ) ∧
    (0 : ℝ) < (nagata_phase_sensitivity_multiple.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [heisenberg_to_sql_ratio_n4]
  · simp [heisenberg_to_sql_ratio_n3]
  · simp [nagata_four_photon_visibility]
  · simp [nagata_phase_sensitivity_multiple]

/-- Heisenberg-vs-SQL ratio is monotonically decreasing in N: the ratio
    at N=4 (1/2) is strictly less than the ratio at N=3 (1/√3 ≈ 0.5774).
    Equivalently, more photons ⟹ larger √N enhancement ⟹ smaller HL/SQL
    ratio. -/
theorem heisenberg_ratio_decreasing :
    (heisenberg_to_sql_ratio_n4.value : ℝ) <
    (heisenberg_to_sql_ratio_n3.value : ℝ) := by
  simp [heisenberg_to_sql_ratio_n4, heisenberg_to_sql_ratio_n3]
  norm_num

/-! ## TestablePrediction instances -/

inductive HeisenbergSQLRatioN4Test : Type
inductive HeisenbergSQLRatioN3Test : Type
inductive NagataVisibilityTest : Type
inductive NagataSensitivityTest : Type

/-- Heisenberg/SQL ratio at N=4 sits in `[0.4999, 0.5001]` (1/2 to 4-digit
    precision). -/
noncomputable instance : TestablePrediction HeisenbergSQLRatioN4Test where
  theoreticalBound := Set.Icc (4999 / 10000) (5001 / 10000)
  measurement := heisenberg_to_sql_ratio_n4

/-- Heisenberg/SQL ratio at N=3 sits in `[0.5773, 0.5775]` (1/√3 ≈
    0.57735... to 4-digit precision). -/
noncomputable instance : TestablePrediction HeisenbergSQLRatioN3Test where
  theoreticalBound := Set.Icc (5773 / 10000) (5775 / 10000)
  measurement := heisenberg_to_sql_ratio_n3

/-- Nagata 2007 visibility V = 0.82 ± 0.06 sits above the SQL-beating
    threshold 1/√2 ≈ 0.7071. Bound `[0.7071, 1]` captures
    "experimentally above threshold" since 0.82 - 0.06 = 0.76 ≥ 0.7071. -/
noncomputable instance : TestablePrediction NagataVisibilityTest where
  theoreticalBound := Set.Icc (7071 / 10000) 1
  measurement := nagata_four_photon_visibility

/-- Nagata 2007 phase sensitivity multiple 1.3 ± 0.1 sits inside
    `[1, 2]` — strictly above SQL (= 1) and strictly below Heisenberg
    ceiling at N=4 (= √4 = 2). -/
noncomputable instance : TestablePrediction NagataSensitivityTest where
  theoreticalBound := Set.Icc 1 2
  measurement := nagata_phase_sensitivity_multiple

/-! ## Consistency proofs -/

theorem heisenbergSQLRatioN4Test_consistent :
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN4Test) := by
  change heisenberg_to_sql_ratio_n4.consistentWith
    (Set.Icc (4999 / 10000) (5001 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [heisenberg_to_sql_ratio_n4] <;> norm_num

theorem heisenbergSQLRatioN3Test_consistent :
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  change heisenberg_to_sql_ratio_n3.consistentWith
    (Set.Icc (5773 / 10000) (5775 / 10000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [heisenberg_to_sql_ratio_n3] <;> norm_num

/-! ## The GLM √N law, as a derived object

    The Giovannetti–Lloyd–Maccone (2004) result is that entanglement-enhanced
    interferometry reaches the *Heisenberg limit* `Δφ_HL ∝ 1/N`, a factor `√N`
    sharper than the *standard quantum limit* `Δφ_SQL ∝ 1/√N`. The ratio of the two
    scaling laws is therefore `Δφ_HL / Δφ_SQL = 1/√N`. We package that law as a Lean
    definition so the asserted node literals become the law *evaluated*, not free
    numbers. -/

/-- The GLM Heisenberg-to-SQL precision ratio `1/√N` (dimensionless). -/
noncomputable def glmHeisenbergSqlRatio (N : ℕ) : ℝ := 1 / Real.sqrt N

/-- **Asserted → derived (N = 4, exact).** The benchmark literal `1/2` for the
    Heisenberg-to-SQL ratio at `N = 4` photons IS the GLM `√N` law evaluated at
    `N = 4`: `1/√4 = 1/2` exactly (`√4 = 2`). This upgrades
    `heisenberg_to_sql_ratio_n4_value` (which only restated the literal) to a wiring
    against the named scaling law `glmHeisenbergSqlRatio`.

    Honest scope: derives the dimensionless *ratio value* from the `√N` law; it does
    NOT prove the GLM Heisenberg-limit inequality `Δφ_HL ≥ 1/N` itself (the
    entanglement-enhanced metrology bound enters as the cited premise). -/
theorem heisenberg_to_sql_ratio_n4_matches_derived :
    glmHeisenbergSqlRatio 4 = (heisenberg_to_sql_ratio_n4.value : ℝ) := by
  rw [heisenberg_to_sql_ratio_n4_value]
  simp only [glmHeisenbergSqlRatio, Nat.cast_ofNat]
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  norm_num

/-- **Asserted → derived (N = 3, band).** The benchmark band `[0.5773, 0.5775]` for
    the Heisenberg-to-SQL ratio at `N = 3` photons brackets the GLM `√N` law evaluated
    at `N = 3`: `1/√3 ≈ 0.57735` (`glmHeisenbergSqlRatio 3`), and the literal is
    consistent with the same band. The `√3` bound is hand-rolled from
    `(1.7320)² = 2.999824 ≤ 3 < 3.00017… = (1.7321)²`.

    Honest scope: same as the `N = 4` wiring — derives the ratio *value* from the law,
    not the GLM inequality. -/
theorem heisenberg_to_sql_ratio_n3_matches_derived :
    glmHeisenbergSqlRatio 3 ∈ Set.Icc (5773 / 10000 : ℝ) (5775 / 10000) ∧
      TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  refine ⟨?_, heisenbergSQLRatioN3Test_consistent⟩
  have hs : (0 : ℝ) < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
  have h_lo : (17320 / 10000 : ℝ) ≤ Real.sqrt 3 := Real.le_sqrt_of_sq_le (by norm_num)
  have h_hi : Real.sqrt 3 ≤ (17321 / 10000 : ℝ) :=
    le_of_lt ((Real.sqrt_lt' (by norm_num)).mpr (by norm_num))
  simp only [glmHeisenbergSqlRatio, Nat.cast_ofNat, Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ hs]; linarith [h_hi]
  · rw [div_le_iff₀ hs]; linarith [h_lo]

theorem nagataVisibilityTest_consistent :
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  change nagata_four_photon_visibility.consistentWith
    (Set.Icc (7071 / 10000) 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [nagata_four_photon_visibility] <;> norm_num

theorem nagataSensitivityTest_consistent :
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  change nagata_phase_sensitivity_multiple.consistentWith (Set.Icc 1 2)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [nagata_phase_sensitivity_multiple] <;> norm_num

/-! ## Cross-bound theorems -/

/-- **Sub-SQL achievement.** The Nagata 2007 phase-sensitivity multiple
    1.3 ± 0.1 lies strictly above 1 (the SQL baseline) at its lower
    edge: 1.3 - 0.1 = 1.2 > 1. The experiment genuinely beats the
    standard quantum limit. -/
theorem nagata_strictly_above_sql :
    (1 : ℝ) < (nagata_phase_sensitivity_multiple.value : ℝ) -
              nagata_phase_sensitivity_multiple.uncertainty := by
  simp [nagata_phase_sensitivity_multiple]
  norm_num

/-- **Sub-Heisenberg confinement.** The Nagata 2007 multiple 1.3 ± 0.1
    lies strictly below the Heisenberg ceiling √4 = 2 at its upper
    edge: 1.3 + 0.1 = 1.4 < 2. The experiment respects the
    Giovannetti-Lloyd-Maccone bound. -/
theorem nagata_strictly_below_heisenberg :
    (nagata_phase_sensitivity_multiple.value : ℝ) +
      nagata_phase_sensitivity_multiple.uncertainty < 2 := by
  simp [nagata_phase_sensitivity_multiple]
  norm_num

/-- **Visibility threshold beaten.** The Nagata 2007 visibility 0.82 ±
    0.06 sits above the threshold `1/√2 ≈ 0.7071` (rendered as
    7071/10000) required to beat SQL at N=4. Lower edge: 0.82 - 0.06
    = 0.76 ≥ 0.7071. -/
theorem nagata_visibility_above_threshold :
    (7071 / 10000 : ℝ) ≤
    (nagata_four_photon_visibility.value : ℝ) -
      nagata_four_photon_visibility.uncertainty := by
  simp [nagata_four_photon_visibility]
  norm_num

/-! ## Popper-style falsifier — sub-Heisenberg sensitivity rejected -/

/-- **Falsifier — supra-Heisenberg sensitivity rejected.** A claimed
    phase-sensitivity multiple ≥ 4 at N=4 (i.e., 4× SQL = 2× Heisenberg
    ceiling) would falsify the GLM 2004 bound. The Nagata 2007 interval
    `[1.2, 1.4]` is strictly disjoint from `[4, ∞)`, so the
    experimental data rejects any "sub-Heisenberg" theory predicting
    ≥ 4× enhancement at N=4 photons. -/
theorem supra_heisenberg_falsified :
    ¬ (nagata_phase_sensitivity_multiple.consistentWith
        (Set.Ici (4 : ℝ))) := by
  intro hc
  have hval : (nagata_phase_sensitivity_multiple.value : ℝ) ∈
      nagata_phase_sensitivity_multiple.interval :=
    nagata_phase_sensitivity_multiple.value_mem_interval
  have hin : (nagata_phase_sensitivity_multiple.value : ℝ) ∈
      Set.Ici (4 : ℝ) := hc hval
  simp [Set.mem_Ici, nagata_phase_sensitivity_multiple] at hin
  norm_num at hin

/-- **Falsifier — visibility-without-entanglement rejected.** A
    four-photon experiment at visibility V ≥ 0.99 would imply
    near-perfect entanglement, exceeding any documented experimental
    visibility (decoherence + detection imperfection put V < 0.95 even
    in best implementations). The Nagata 2007 interval `[0.76, 0.88]`
    is disjoint from `[0.99, ∞)`, providing a clean Popper falsifier
    for unrealistically perfect visibility claims at this experimental
    regime. -/
theorem perfect_visibility_falsified :
    ¬ (nagata_four_photon_visibility.consistentWith
        (Set.Ici (99 / 100 : ℝ))) := by
  intro hc
  have hval : (nagata_four_photon_visibility.value : ℝ) ∈
      nagata_four_photon_visibility.interval :=
    nagata_four_photon_visibility.value_mem_interval
  have hin : (nagata_four_photon_visibility.value : ℝ) ∈
      Set.Ici (99 / 100 : ℝ) := hc hval
  simp [Set.mem_Ici, nagata_four_photon_visibility] at hin
  norm_num at hin

/-! ## Type checks -/

#check heisenberg_to_sql_ratio_n4
#check heisenberg_to_sql_ratio_n3
#check nagata_four_photon_visibility
#check nagata_phase_sensitivity_multiple
#check heisenberg_to_sql_ratio_n4_value
#check heisenberg_to_sql_ratio_n3_value
#check nagata_four_photon_visibility_value
#check nagata_phase_sensitivity_multiple_value
#check metrology_benchmarks_positive
#check heisenberg_ratio_decreasing
#check HeisenbergSQLRatioN4Test
#check HeisenbergSQLRatioN3Test
#check NagataVisibilityTest
#check NagataSensitivityTest
#check heisenbergSQLRatioN4Test_consistent
#check heisenbergSQLRatioN3Test_consistent
#check nagataVisibilityTest_consistent
#check nagataSensitivityTest_consistent
#check nagata_strictly_above_sql
#check nagata_strictly_below_heisenberg
#check nagata_visibility_above_threshold
#check supra_heisenberg_falsified
#check perfect_visibility_falsified

/-! ## Long-chain reasoning: Nagata 2007 quantum-metrology 1σ-corner witness -/

/-- **Long-chain reasoning theorem** bundling all four quantum-metrology
    cross-references for the Nagata 2007 / Giovannetti-Lloyd-Maccone 2004
    four-photon NOON-state demonstration into a single 1σ-corner statement.

    ### The chain

    1. **Nagata 1σ lower beats SQL** (existing `nagata_strictly_above_sql`):
       `1.3 − 0.1 = 1.2 > 1`. Phase-sensitivity multiple of SQL is
       strictly super-classical at the worst 1σ corner.

    2. **Nagata 1σ upper respects Heisenberg ceiling** (existing
       `nagata_strictly_below_heisenberg`): `1.3 + 0.1 = 1.4 < 2 = √4`.
       The Giovannetti-Lloyd-Maccone 2004 universal bound holds at the
       worst 1σ corner.

    3. **Nagata visibility 1σ lower above threshold** (existing
       `nagata_visibility_above_threshold`): `0.82 − 0.06 = 0.76 ≥ 0.7071 = 1/√2`.
       The visibility threshold to beat SQL at N = 4 is met at the
       worst 1σ corner.

    4. **GLM N = 4 Heisenberg/SQL ratio exact** (existing
       `heisenberg_to_sql_ratio_n4_value`): `1/√4 = 1/2` rendered as
       `5/10` exactly. The theoretical universal ratio anchor.

    5. **Composition (this theorem)**: all four named cross-references
       hold simultaneously — Nagata 2007 demonstrates QUANTUM metrology
       at every 1σ corner of every uncertain measurement while staying
       under the universal GLM 2004 Heisenberg bound. This is the
       four-corner robustness statement the file's existing
       cross-references state piecewise.

    ### Why the long chain matters

    `nagata_strictly_above_sql`, `nagata_strictly_below_heisenberg`,
    `nagata_visibility_above_threshold`, and `heisenberg_to_sql_ratio_n4`
    each capture one corner of the metrology-validity rectangle. This
    theorem composes all four into a single conjunction that exhibits
    the entire 1σ-corner-of-the-rectangle simultaneously. The
    composition is the *meta-cross-reference*: any future change to
    one of the four sub-theorems will surface here as a failure.

    Chain depth: 4 named cross-reference theorems folded into one. -/
theorem nagata_long_chain_quantum_metrology_1sigma_rectangle :
    (1 : ℝ) < (nagata_phase_sensitivity_multiple.value : ℝ) -
      (nagata_phase_sensitivity_multiple.uncertainty : ℝ) ∧
    (nagata_phase_sensitivity_multiple.value : ℝ) +
      (nagata_phase_sensitivity_multiple.uncertainty : ℝ) < 2 ∧
    (7071 / 10000 : ℝ) ≤
      (nagata_four_photon_visibility.value : ℝ) -
      (nagata_four_photon_visibility.uncertainty : ℝ) ∧
    (heisenberg_to_sql_ratio_n4.value : ℝ) = 5 / 10 :=
  ⟨nagata_strictly_above_sql,
   nagata_strictly_below_heisenberg,
   nagata_visibility_above_threshold,
   heisenberg_to_sql_ratio_n4_value⟩

#check nagata_long_chain_quantum_metrology_1sigma_rectangle

/-! ## Pass 22: the GLM √N law gets its monotonicity — the literal comparison
becomes the law's shadow

`heisenberg_ratio_decreasing` compares two 4-digit rational renderings by
`norm_num`; the physics claim "more photons ⟹ smaller HL/SQL ratio" lived
only in its docstring. The law object `glmHeisenbergSqlRatio` now carries
strict antitonicity for EVERY pair, and the `N = 3,4` corollary connects the
law to the literal comparison through the existing `_matches_derived` locks. -/

/-- **Strict antitonicity of the GLM ratio law:** for `0 < m < n`,
    `1/√n < 1/√m` — more photons, strictly smaller Heisenberg-to-SQL ratio,
    for the whole family (not just the file's `N = 3, 4` pair). -/
theorem glmHeisenbergSqlRatio_strictAnti {m n : ℕ} (hm : 0 < m) (h : m < n) :
    glmHeisenbergSqlRatio n < glmHeisenbergSqlRatio m := by
  unfold glmHeisenbergSqlRatio
  have hm' : (0 : ℝ) < Real.sqrt m := Real.sqrt_pos.mpr (by exact_mod_cast hm)
  have hsqrt : Real.sqrt m < Real.sqrt n := by
    apply Real.sqrt_lt_sqrt (by positivity)
    exact_mod_cast h
  exact one_div_lt_one_div_of_lt hm' hsqrt

/-- **The law-level instance behind `heisenberg_ratio_decreasing`:**
    `glm(4) < glm(3)` — the `m = 3, n = 4` case of the antitonicity. Combined
    with the existing exact lock at `N = 4` (`heisenberg_to_sql_ratio_n4_matches_derived`,
    `glm(4) = 1/2` = the literal) and the band lock at `N = 3`
    (`heisenberg_to_sql_ratio_n3_matches_derived`,
    `glm(3) ∈ [0.5773, 0.5775]` containing the literal), the file's
    literal-vs-literal comparison is now the rendering shadow of this law
    instance. **Honest scope:** the literal comparison remains a 4-digit
    rendering shadow — the `N = 3` connection runs through a band, not an
    equality; and the GLM Heisenberg-limit inequality itself stays the cited
    premise. -/
theorem glm_ratio_4_lt_3 :
    glmHeisenbergSqlRatio 4 < glmHeisenbergSqlRatio 3 :=
  glmHeisenbergSqlRatio_strictAnti (by norm_num) (by norm_num)

#check glmHeisenbergSqlRatio_strictAnti
#check glm_ratio_4_lt_3

/-! ## Pass 28: the visibility threshold's free literal wired to `1/√2`

The `NagataVisibilityTest` bound's lower edge `7071/10000` was the file's last
free 4-digit rendering: the N=3 and N=4 ratio nodes were locked to the GLM law
in pass 22, but nothing tied `0.7071` to the exact threshold `1/√2`. The
committed band `[0.7071, 1]` is slightly WIDER than the exact band
`[1/√2, 1]` (`0.7071 < 0.70710678…`), so a hypothetical visibility whose lower
edge landed in `[0.7071, 1/√2)` would pass the committed instance while
failing the true SQL-beating threshold — the exact analogue of the
`(ln 2, 0.7]` blind spot that s704 closed in `InformationEngineTest`. The lock
below closes it with the s704 exact-band idiom. -/

/-- **Exact-threshold lock (pass 28): the Nagata visibility clears `1/√2`
    itself, and the committed `[0.7071, 1]` band is a proved outer relaxation.**
    Four conjuncts: (1) the Nagata 2007 measurement interval `[0.76, 0.88]` is
    consistent with the EXACT band `[1/√2, 1]` — the true SQL-beating
    threshold, not its 4-digit rendering; (2) the exact band is contained in
    the committed `[0.7071, 1]` bound, so the committed instance is an outer
    relaxation of the exact one (and `nagataVisibilityTest_consistent` follows
    from conjunct 1 via `consistentWith_mono` — no blind spot remains);
    (3)–(4) the two-sided bracket `0.7071 ≤ 1/√2 < 0.7072` that pins the
    4-digit rendering: the committed lower edge is the exact constant's
    truncation, kernel-checked via the 6-digit `√2` bracket
    `1.41421 ≤ √2 ≤ 1.41422` (the 5-digit bracket is not tight enough on the
    low side: `1/1.4143 ≈ 0.70706 < 0.7071`).

    **Honest scope** (per `szilard_ceiling_matches_derived` /
    `toyabe_koski_exact_szilard_band_matches_derived`): the `1/√2` threshold
    formula itself is the cited Nagata 2007 scheme-specific premise — the
    naive visibility criterion `V > 1/√N` would give `1/2` at `N = 4`; the
    file's §Visibility-threshold prose calls `1/√2` the threshold "with
    realistic visibility losses included". This theorem derives the
    exact-constant wiring of the 4-digit rendering and exhibits the committed
    band as a proved outer relaxation — it does NOT derive the threshold law
    or the GLM inequality. The committed `NagataVisibilityTest` instance is
    deliberately unmodified.

    Flip test: a drift of the visibility literal or an uncertainty inflation
    pushing `V − σ` below `0.7072` breaks conjunct 1's lower leg; any edit of
    the committed band edge `7071/10000` breaks conjuncts 2–4. -/
theorem nagata_visibility_exact_threshold_matches_derived :
    nagata_four_photon_visibility.consistentWith (Set.Icc (1 / Real.sqrt 2) 1) ∧
    Set.Icc (1 / Real.sqrt 2) (1 : ℝ) ⊆ Set.Icc (7071 / 10000 : ℝ) 1 ∧
    (7071 / 10000 : ℝ) ≤ 1 / Real.sqrt 2 ∧
    1 / Real.sqrt 2 < 7072 / 10000 := by
  have hs : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h_lo : (141421 / 100000 : ℝ) ≤ Real.sqrt 2 :=
    Real.le_sqrt_of_sq_le (by norm_num)
  have h_hi : Real.sqrt 2 ≤ (141422 / 100000 : ℝ) :=
    le_of_lt ((Real.sqrt_lt' (by norm_num)).mpr (by norm_num))
  have h3 : (7071 / 10000 : ℝ) ≤ 1 / Real.sqrt 2 := by
    rw [le_div_iff₀ hs]
    -- 7071 · 141422 = 999,994,962 ≤ 10⁹
    linarith [h_hi]
  have h4 : (1 : ℝ) / Real.sqrt 2 < 7072 / 10000 := by
    rw [div_lt_iff₀ hs]
    -- 7072 · 141421 = 1,000,129,312 > 10⁹
    linarith [h_lo]
  refine ⟨?_, Set.Icc_subset_Icc h3 le_rfl, h3, h4⟩
  rw [Measurement.consistentWith_Icc_iff]
  constructor
  · -- 1/√2 < 0.7072 ≤ 0.76 = 0.82 − 0.06
    simp only [nagata_four_photon_visibility]; push_cast; linarith [h4]
  · -- 0.82 + 0.06 = 0.88 ≤ 1
    simp only [nagata_four_photon_visibility]; push_cast; norm_num

#check nagata_visibility_exact_threshold_matches_derived


/-! ## Empirical discharge certificate (Nagata 2007 four-photon visibility)

The metrology counterpart of `junLandauerDischarge` (LandauerTest.lean). Every
other theorem in this file runs the negative / consistency direction; this one
runs `EmpiricalDischarge`'s positive direction: an unconditional,
hypothesis-free, axiom-free physical claim about a cited measurement.

**Theory window `[71/100, 1]`, fixed with the datum out of scope.**

* Lower edge — the sub-SQL visibility threshold at `N = 4` is `V > 1/√2`
  (Nagata et al. 2007; the same scheme-specific criterion this file already
  pins in `nagata_visibility_exact_threshold_matches_derived`). `1/√2 =
  0.70710678…` is IRRATIONAL, so the rational edge is its two-digit
  *over*-approximation `71/100`: `lo ≤ q` then really does deliver
  `1/√2 < q`, and the enclosure has to be PROVED
  (`inv_sqrt_two_lt_rat`), never asserted.
* Upper edge — `1`, the visibility ceiling of any interferometer.

**Honest scope, inherited verbatim from
`nagata_visibility_exact_threshold_matches_derived`:** the `1/√2`
threshold formula is Nagata 2007's CITED, scheme-specific premise (realistic
visibility losses included) — the naive criterion `V > 1/√N` would give
`1/2` at `N = 4`. This certificate does not derive that threshold, nor the GLM
Heisenberg inequality. What the kernel supplies is the `√2` enclosure and
the interval arithmetic.

**Honest scope of the upper conjunct:** `q ≤ 1` IS the window's upper edge,
so only the lower conjunct is non-degenerate. `notTheWindow` is therefore
witnessed BELOW `lo`, at `V = 0.708` — a slightly worse but entirely realizable
four-photon source that still clears `1/√2`.
-/

/-- **Rational enclosure of `1/√2` from above.** For any rational `r` with
    `141421 * r > 100000`, `1/√2 < r`. Proved from the six-digit bracket
    `1.41421 ≤ √2` — the same bracket
    `nagata_visibility_exact_threshold_matches_derived` uses. The hypothesis is
    decidable rational arithmetic, so call sites close it with
    `norm_num` / `linarith`. -/
theorem inv_sqrt_two_lt_rat {r : ℚ} (h : (100000 : ℚ) < 141421 * r) :
    1 / Real.sqrt 2 < (r : ℝ) := by
  have hs : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h_lo : (141421 / 100000 : ℝ) ≤ Real.sqrt 2 :=
    Real.le_sqrt_of_sq_le (by norm_num)
  have hr : (100000 : ℝ) < 141421 * (r : ℝ) := by exact_mod_cast h
  have hrpos : (0 : ℝ) < (r : ℝ) := by linarith
  have hstep : (r : ℝ) * (141421 / 100000) ≤ (r : ℝ) * Real.sqrt 2 :=
    mul_le_mul_of_nonneg_left h_lo (le_of_lt hrpos)
  rw [div_lt_iff₀ hs]
  linarith

/-- `1/2 ≤ 1/√2`: the naive `1/√N` criterion at `N = 4` does NOT
    clear the scheme threshold. Proved from `√2 ≤ 1.41422 < 2`. -/
theorem half_le_inv_sqrt_two : (1 : ℝ) / 2 ≤ 1 / Real.sqrt 2 := by
  have hs : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h_hi : Real.sqrt 2 ≤ (141422 / 100000 : ℝ) :=
    le_of_lt ((Real.sqrt_lt' (by norm_num)).mpr (by norm_num))
  exact one_div_le_one_div_of_le hs (by linarith)

/-- **Sub-SQL certification at `N = 4`.** The fringe visibility strictly exceeds
    the `1/√2` threshold (so the four-photon NOON interferometer beats the
    standard quantum limit) and does not exceed the interferometric ceiling `1`. -/
def beatsSubSQLThresholdN4 (q : ℚ) : Prop :=
  1 / Real.sqrt 2 < (q : ℝ) ∧ (q : ℝ) ≤ 1

/-- **The certificate**, over Nagata et al. 2007 (Science 316, 726):
    `V = 0.82 ± 0.06`. `slackFactor 5/2`; the tight requirement is
    `29/12 ≈ 2.417`. -/
def nagataSubSQLDischarge : EmpiricalDischarge beatsSubSQLThresholdN4 where
  lo := 71 / 100
  hi := 1
  derivation := by
    intro q hlo hhi
    unfold beatsSubSQLThresholdN4
    refine ⟨inv_sqrt_two_lt_rat (by linarith), ?_⟩
    exact_mod_cast hhi
  refutable := ⟨1 / 2, by
    unfold beatsSubSQLThresholdN4
    rintro ⟨h, -⟩
    have hcast : ((1 / 2 : ℚ) : ℝ) = 1 / 2 := by norm_num
    rw [hcast] at h
    linarith [half_le_inv_sqrt_two]⟩
  notTheWindow := ⟨177 / 250, Or.inl (by norm_num), by
    unfold beatsSubSQLThresholdN4
    refine ⟨inv_sqrt_two_lt_rat (by norm_num), ?_⟩
    push_cast
    norm_num⟩
  datum := nagata_four_photon_visibility
  cited := by unfold nagata_four_photon_visibility; simp
  resolved := by unfold nagata_four_photon_visibility; norm_num
  evidence := by
    unfold Measurement.withinBandQ nagata_four_photon_visibility; norm_num
  slackFactor := 5 / 2
  discriminating := by unfold nagata_four_photon_visibility; norm_num

/-- **The discharge.** Unconditional, hypothesis-free, axiom-free: the Nagata
    2007 four-photon visibility beats the `1/√2` sub-SQL threshold and
    respects the interferometric ceiling. The DOI carries the empirical
    warrant; the kernel carries the inference (including the `√2`
    enclosure). Contrast `nagata_visibility_exact_threshold_matches_derived`
    above, which states CONSISTENCY of the same datum with `[1/√2, 1]`. -/
theorem nagata_beats_subSQL_threshold :
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value :=
  nagataSubSQLDischarge.discharge

/-- Read off concretely: the Nagata central visibility strictly exceeds
    `1/√2`. -/
example : 1 / Real.sqrt 2 < (nagata_four_photon_visibility.value : ℝ) :=
  nagata_beats_subSQL_threshold.1

#check inv_sqrt_two_lt_rat
#check half_le_inv_sqrt_two
#check nagataSubSQLDischarge
#check nagata_beats_subSQL_threshold

/-- **Nagata phase-sensitivity multiple matches derived GLM SQL baseline and N=4 Heisenberg ceiling.**
    Proves that the SQL baseline is `glmHeisenbergSqlRatio 1 = 1` and the `N = 4`
    Heisenberg enhancement ceiling is `(glmHeisenbergSqlRatio 4)⁻¹ = 2`, and that
    `nagata_phase_sensitivity_multiple` (`1.3 ± 0.1`) is consistent with
    `[glmHeisenbergSqlRatio 1, (glmHeisenbergSqlRatio 4)⁻¹]` with strict 1σ margins
    `1/5` above SQL and `3/5` below the Heisenberg ceiling. -/
theorem nagata_sensitivity_glm_ceiling_matches_derived :
    glmHeisenbergSqlRatio 1 = 1 ∧
    (glmHeisenbergSqlRatio 4)⁻¹ = 2 ∧
    nagata_phase_sensitivity_multiple.consistentWith
      (Set.Icc (glmHeisenbergSqlRatio 1) (glmHeisenbergSqlRatio 4)⁻¹) ∧
    (nagata_phase_sensitivity_multiple.value - nagata_phase_sensitivity_multiple.uncertainty) - 1 =
      1 / 5 ∧
    2 - (nagata_phase_sensitivity_multiple.value + nagata_phase_sensitivity_multiple.uncertainty) =
      3 / 5 := by
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by
    simp [glmHeisenbergSqlRatio]
  have h4 : (glmHeisenbergSqlRatio 4)⁻¹ = 2 := by
    rw [heisenberg_to_sql_ratio_n4_matches_derived, heisenberg_to_sql_ratio_n4_value]
    norm_num
  refine ⟨h1, h4, ?_,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num⟩
  rw [h1, h4]
  exact nagataSensitivityTest_consistent

/-- **GLM scaling chain across N = 1, 2, 3, 4 and disjoint N=3/N=4 benchmark intervals match derived law.**
    Connects `glmHeisenbergSqlRatio` across `N = 1, 2, 3, 4` (`glm(4) < glm(3) < glm(2) < glm(1) = 1`),
    proves that the `N = 4` and `N = 3` benchmark intervals are mutually disjoint
    (`heisenberg_to_sql_ratio_n4.disjointFrom heisenberg_to_sql_ratio_n3`), and shows that
    `nagata_four_photon_visibility` is consistent with `[glmHeisenbergSqlRatio 2, glmHeisenbergSqlRatio 1]`. -/
theorem glm_scaling_chain_and_disjoint_ratios_matches_derived :
    glmHeisenbergSqlRatio 4 < glmHeisenbergSqlRatio 3 ∧
    glmHeisenbergSqlRatio 3 < glmHeisenbergSqlRatio 2 ∧
    glmHeisenbergSqlRatio 2 < glmHeisenbergSqlRatio 1 ∧
    heisenberg_to_sql_ratio_n4.disjointFrom heisenberg_to_sql_ratio_n3 ∧
    nagata_four_photon_visibility.consistentWith
      (Set.Icc (glmHeisenbergSqlRatio 2) (glmHeisenbergSqlRatio 1)) := by
  refine ⟨glmHeisenbergSqlRatio_strictAnti (by norm_num) (by norm_num),
          glmHeisenbergSqlRatio_strictAnti (by norm_num) (by norm_num),
          glmHeisenbergSqlRatio_strictAnti (by norm_num) (by norm_num),
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [heisenberg_to_sql_ratio_n4, heisenberg_to_sql_ratio_n3]; norm_num),
          ?_⟩
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by simp [glmHeisenbergSqlRatio]
  have h2 : glmHeisenbergSqlRatio 2 = 1 / Real.sqrt 2 := by simp [glmHeisenbergSqlRatio]
  rw [h1, h2]
  exact nagata_visibility_exact_threshold_matches_derived.1

/-- **GLM squared phase-variance ratio law `1/N` matches derived N=2, 3, 4 values and N=3 benchmark square.**
    Proves that `(glmHeisenbergSqlRatio N) ^ 2 = 1 / N` for every `N : ℕ`, that
    `glmHeisenbergSqlRatio 4 ^ 2 = (heisenberg_to_sql_ratio_n4.value : ℝ) ^ 2 = 1/4`,
    `glmHeisenbergSqlRatio 3 ^ 2 = 1/3`, `glmHeisenbergSqlRatio 2 ^ 2 = 1/2`, and that
    the squared `N = 3` benchmark value `(0.5774)²` matches `1/3` within `6 × 10⁻⁵`. -/
theorem glm_variance_ratio_law_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio N ^ 2 = 1 / (N : ℝ)) ∧
    glmHeisenbergSqlRatio 4 ^ 2 = (heisenberg_to_sql_ratio_n4.value : ℝ) ^ 2 ∧
    glmHeisenbergSqlRatio 3 ^ 2 = 1 / 3 ∧
    glmHeisenbergSqlRatio 2 ^ 2 = 1 / 2 ∧
    |(heisenberg_to_sql_ratio_n3.value : ℝ) ^ 2 - glmHeisenbergSqlRatio 3 ^ 2| < 6 / 100000 := by
  have hsq : ∀ N : ℕ, glmHeisenbergSqlRatio N ^ 2 = 1 / (N : ℝ) := by
    intro N
    unfold glmHeisenbergSqlRatio
    rw [div_pow, one_pow, Real.sq_sqrt (Nat.cast_nonneg N)]
  refine ⟨hsq, ?_, by rw [hsq]; norm_num, by rw [hsq]; norm_num, ?_⟩
  · rw [heisenberg_to_sql_ratio_n4_matches_derived]
  · rw [hsq 3, heisenberg_to_sql_ratio_n3_value, abs_lt]
    constructor <;> norm_num

/-- **Nagata empirical discharge 1-sigma corners, slack ratio, and GLM N=2 threshold match derived bounds.**
    Connects `nagataSubSQLDischarge` via `empirical_discharge_window_consistency_matches_derived`
    to certify `beatsSubSQLThresholdN4` at the central value `0.82` and both 1σ endpoints
    `0.76` and `0.88`, pins the exact slack ratio `(hi - lo) / (2 * uncertainty) = 29/12`,
    and proves `glmHeisenbergSqlRatio 2 < 0.82 - 0.06`. -/
theorem nagata_discharge_corners_and_slack_matches_derived :
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value ∧
    beatsSubSQLThresholdN4
      (nagata_four_photon_visibility.value - nagata_four_photon_visibility.uncertainty) ∧
    beatsSubSQLThresholdN4
      (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) ∧
    (nagataSubSQLDischarge.hi - nagataSubSQLDischarge.lo) /
      (2 * nagata_four_photon_visibility.uncertainty) = 29 / 12 ∧
    glmHeisenbergSqlRatio 2 <
      (nagata_four_photon_visibility.value : ℝ) - nagata_four_photon_visibility.uncertainty := by
  have h := empirical_discharge_window_consistency_matches_derived nagataSubSQLDischarge
  refine ⟨h.2.1, h.2.2.1, h.2.2.2.1,
          by unfold nagataSubSQLDischarge nagata_four_photon_visibility; norm_num,
          ?_⟩
  have hlo := h.2.2.1.1
  simp only [glmHeisenbergSqlRatio, Nat.cast_ofNat]
  push_cast at hlo
  exact hlo

/-- **GLM four-fold photon-number halving law and N=3/N=4 benchmark ratio and gap match derived scaling.**
    Proves that quadrupling the photon number halves the Heisenberg-to-SQL ratio
    (`glmHeisenbergSqlRatio (4 * N) = (1 / 2) * glmHeisenbergSqlRatio N`), instantiates
    `N = 1` and `N = 2`, and pins the exact ratio (`2887 / 2500`) and 1σ inter-band gap
    (`193 / 2500`) between `heisenberg_to_sql_ratio_n3` and `heisenberg_to_sql_ratio_n4`. -/
theorem glm_quadruple_photon_halving_and_n4_n3_ratio_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio (4 * N) = (1 / 2) * glmHeisenbergSqlRatio N) ∧
    glmHeisenbergSqlRatio 4 = (1 / 2) * glmHeisenbergSqlRatio 1 ∧
    glmHeisenbergSqlRatio 8 = (1 / 2) * glmHeisenbergSqlRatio 2 ∧
    heisenberg_to_sql_ratio_n3.value / heisenberg_to_sql_ratio_n4.value = 2887 / 2500 ∧
    (heisenberg_to_sql_ratio_n3.value - heisenberg_to_sql_ratio_n3.uncertainty) -
      (heisenberg_to_sql_ratio_n4.value + heisenberg_to_sql_ratio_n4.uncertainty) = 193 / 2500 := by
  have hquad : ∀ N : ℕ, glmHeisenbergSqlRatio (4 * N) = (1 / 2) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    rw [Nat.cast_mul, Nat.cast_ofNat, Real.sqrt_mul (by norm_num)]
    have h4 : Real.sqrt 4 = 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
    rw [h4, ← one_div_mul_one_div]
  refine ⟨hquad, hquad 1, hquad 2,
          by simp [heisenberg_to_sql_ratio_n3, heisenberg_to_sql_ratio_n4]; norm_num,
          by simp [heisenberg_to_sql_ratio_n3, heisenberg_to_sql_ratio_n4]; norm_num⟩

/-- **Nagata four-photon visibility and phase-sensitivity separation, ceiling slack, and GLM fraction match derived bounds.**
    Proves that `nagata_four_photon_visibility` (`0.82 ± 0.06`) and `nagata_phase_sensitivity_multiple`
    (`1.3 ± 0.1`) have disjoint 1σ intervals with exact gap `8/25` (`0.32`), that the visibility
    1σ upper edge has exact interferometric ceiling slack `3/25 = 2 * σ_V`, and that the observed
    phase-sensitivity enhancement `1.3` equals `13/20` of the ideal `N = 4` Heisenberg ceiling
    `(glmHeisenbergSqlRatio 4)⁻¹ = 2`. -/
theorem nagata_visibility_and_sensitivity_combined_margins_matches_derived :
    nagata_four_photon_visibility.disjointFrom nagata_phase_sensitivity_multiple ∧
    (nagata_phase_sensitivity_multiple.value - nagata_phase_sensitivity_multiple.uncertainty) -
      (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) = 8 / 25 ∧
    1 - (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) =
      2 * nagata_four_photon_visibility.uncertainty ∧
    (nagata_phase_sensitivity_multiple.value : ℝ) / (glmHeisenbergSqlRatio 4)⁻¹ = 13 / 20 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [nagata_four_photon_visibility, nagata_phase_sensitivity_multiple]; norm_num),
          by simp [nagata_four_photon_visibility, nagata_phase_sensitivity_multiple]; norm_num,
          by simp [nagata_four_photon_visibility]; norm_num,
          ?_,
          nagataVisibilityTest_consistent,
          nagataSensitivityTest_consistent⟩
  rw [nagata_sensitivity_glm_ceiling_matches_derived.2.1]
  simp [nagata_phase_sensitivity_multiple]
  norm_num

/-- **Ninefold photon-number trisection (`N ↦ 9N` scales `Δφ_H / Δφ_SQL` by `1/3`), `N = 9` / `N = 36` GLM ratios, and `N = 3` vs `N = 4` step match derived bounds.**
    Proves that `glmHeisenbergSqlRatio (9 * N) = (1 / 3) * glmHeisenbergSqlRatio N` for all `N : ℕ`,
    instantiates `glmHeisenbergSqlRatio 9 = 1 / 3` and `glmHeisenbergSqlRatio 36 = 1 / 6`,
    and pins `heisenberg_to_sql_ratio_n4.value - 1 / 3 = 1 / 6` and
    `heisenberg_to_sql_ratio_n3.value - heisenberg_to_sql_ratio_n4.value = 387 / 5000`
    alongside `HeisenbergSQLRatioN4Test` and `HeisenbergSQLRatioN3Test` consistency. -/
theorem glm_s998_nine_photon_trisection_and_n9_ratio_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio (9 * N) = (1 / 3 : ℝ) * glmHeisenbergSqlRatio N) ∧
    glmHeisenbergSqlRatio 9 = 1 / 3 ∧
    glmHeisenbergSqlRatio 36 = 1 / 6 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 3 = 1 / 6 ∧
    heisenberg_to_sql_ratio_n3.value - heisenberg_to_sql_ratio_n4.value = 387 / 5000 ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN4Test) ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  have h9 : Real.sqrt 9 = 3 := by
    have : (9 : ℝ) = 3 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have htri : ∀ N : ℕ, glmHeisenbergSqlRatio (9 * N) = (1 / 3 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 9), h9, ← one_div_mul_one_div]
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by
    unfold glmHeisenbergSqlRatio
    simp
  have h9_val : glmHeisenbergSqlRatio 9 = 1 / 3 := by
    have h := htri 1
    simpa [h1] using h
  have h36_val : glmHeisenbergSqlRatio 36 = 1 / 6 := by
    have h := htri 4
    norm_num at h
    rw [h, heisenberg_to_sql_ratio_n4_matches_derived]
    simp [heisenberg_to_sql_ratio_n4]
    norm_num
  refine ⟨htri, h9_val, h36_val,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          by simp [heisenberg_to_sql_ratio_n3, heisenberg_to_sql_ratio_n4]; norm_num,
          heisenbergSQLRatioN4Test_consistent,
          heisenbergSQLRatioN3Test_consistent⟩

/-- **Nagata four-photon visibility-to-threshold ratio (`82 / 71`), phase-sensitivity band midpoint offset (`2σ`), and uncertainty ratio (`5 / 3`) match derived metrology bounds.**
    Proves that `nagata_four_photon_visibility.value / nagataSubSQLDischarge.lo = 82 / 71` with
    excess `11 / 100` above the rationalized sub-SQL threshold `71 / 100`, that the `NagataSensitivityTest`
    window midpoint `3 / 2` lies `2 * σ` above `nagata_phase_sensitivity_multiple.value` (`1.3 ± 0.1`),
    and that `σ_sens / σ_vis = 5 / 3`, conjoined with `beatsSubSQLThresholdN4` and both Nagata consistency proofs. -/
theorem nagata_s998_visibility_to_threshold_ratio_and_sensitivity_midpoint_matches_derived :
    nagata_four_photon_visibility.value / nagataSubSQLDischarge.lo = 82 / 71 ∧
    nagata_four_photon_visibility.value - nagataSubSQLDischarge.lo = 11 / 100 ∧
    (3 / 2 : ℚ) - nagata_phase_sensitivity_multiple.value =
      2 * nagata_phase_sensitivity_multiple.uncertainty ∧
    nagata_phase_sensitivity_multiple.uncertainty /
      nagata_four_photon_visibility.uncertainty = 5 / 3 ∧
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨by simp [nagata_four_photon_visibility, nagataSubSQLDischarge]; norm_num,
          by simp [nagata_four_photon_visibility, nagataSubSQLDischarge]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          by simp [nagata_phase_sensitivity_multiple, nagata_four_photon_visibility]; norm_num,
          nagata_beats_subSQL_threshold,
          nagataVisibilityTest_consistent,
          nagataSensitivityTest_consistent⟩

/-- **GLM 16-photon quartering (`1/√(16N) = (1/4)/√N`) and 25-photon fifth-scaling (`1/√(25N) = (1/5)/√N`) laws with `N = 16, 25` ratios match derived metrology bounds.**
    Proves that `glmHeisenbergSqlRatio (16 * N) = (1 / 4) * glmHeisenbergSqlRatio N` and
    `glmHeisenbergSqlRatio (25 * N) = (1 / 5) * glmHeisenbergSqlRatio N` for all `N : ℕ`,
    evaluates `glmHeisenbergSqlRatio 16 = 1 / 4` and `glmHeisenbergSqlRatio 25 = 1 / 5`, and pins
    `heisenberg_to_sql_ratio_n4.value - 1 / 4 = 1 / 4` and `heisenberg_to_sql_ratio_n4.value - 1 / 5 = 3 / 10`
    alongside both `N = 4` and `N = 3` consistency proofs. -/
theorem glm_s1002_sixteen_photon_quartering_and_n16_n25_ratios_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio (16 * N) = (1 / 4 : ℝ) * glmHeisenbergSqlRatio N) ∧
    (∀ N : ℕ, glmHeisenbergSqlRatio (25 * N) = (1 / 5 : ℝ) * glmHeisenbergSqlRatio N) ∧
    glmHeisenbergSqlRatio 16 = 1 / 4 ∧
    glmHeisenbergSqlRatio 25 = 1 / 5 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 4 = 1 / 4 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 5 = 3 / 10 ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN4Test) ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  have h16 : Real.sqrt 16 = 4 := by
    have : (16 : ℝ) = 4 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have h25 : Real.sqrt 25 = 5 := by
    have : (25 : ℝ) = 5 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have hquar : ∀ N : ℕ, glmHeisenbergSqlRatio (16 * N) = (1 / 4 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 16), h16, ← one_div_mul_one_div]
  have hfifth : ∀ N : ℕ, glmHeisenbergSqlRatio (25 * N) = (1 / 5 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 25), h25, ← one_div_mul_one_div]
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by
    unfold glmHeisenbergSqlRatio
    simp
  have h16_val : glmHeisenbergSqlRatio 16 = 1 / 4 := by
    have h := hquar 1
    simpa [h1] using h
  have h25_val : glmHeisenbergSqlRatio 25 = 1 / 5 := by
    have h := hfifth 1
    simpa [h1] using h
  refine ⟨hquar, hfifth, h16_val, h25_val,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          heisenbergSQLRatioN4Test_consistent,
          heisenbergSQLRatioN3Test_consistent⟩

/-- **Nagata sub-SQL discharge span-to-`2σ` ratio (`29 / 12`) with slack margin (`1 / 12`) and phase-sensitivity SQL excess (`3σ`) vs GLM ceiling margin (`7σ`) match derived metrology bounds.**
    Proves that `(nagataSubSQLDischarge.hi - nagataSubSQLDischarge.lo) / (2 * nagata_four_photon_visibility.uncertainty) = 29 / 12`
    with slack margin `nagataSubSQLDischarge.slackFactor - 29 / 12 = 1 / 12`, and that
    `nagata_phase_sensitivity_multiple.value - 1 = 3 * nagata_phase_sensitivity_multiple.uncertainty`
    while `2 - nagata_phase_sensitivity_multiple.value = 7 * nagata_phase_sensitivity_multiple.uncertainty`,
    conjoined with `beatsSubSQLThresholdN4` and both Nagata consistency proofs. -/
theorem nagata_s1002_visibility_discharge_span_ratio_and_sensitivity_zscore_matches_derived :
    (nagataSubSQLDischarge.hi - nagataSubSQLDischarge.lo) /
      (2 * nagata_four_photon_visibility.uncertainty) = 29 / 12 ∧
    nagataSubSQLDischarge.slackFactor - 29 / 12 = 1 / 12 ∧
    nagata_phase_sensitivity_multiple.value - 1 =
      3 * nagata_phase_sensitivity_multiple.uncertainty ∧
    2 - nagata_phase_sensitivity_multiple.value =
      7 * nagata_phase_sensitivity_multiple.uncertainty ∧
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨by simp [nagataSubSQLDischarge, nagata_four_photon_visibility]; norm_num,
          by simp [nagataSubSQLDischarge]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          nagata_beats_subSQL_threshold,
          nagataVisibilityTest_consistent,
          nagataSensitivityTest_consistent⟩

/-- **Thirty-six-photon sixth-scaling (`1 / 6`), forty-nine-photon seventh-scaling (`1 / 7`), and `N = 36, 49` GLM ratios match Heisenberg metrology.**
    Proves that `glmHeisenbergSqlRatio (36 * N) = (1 / 6) * glmHeisenbergSqlRatio N` and
    `glmHeisenbergSqlRatio (49 * N) = (1 / 7) * glmHeisenbergSqlRatio N` for all `N : ℕ`,
    evaluates `glmHeisenbergSqlRatio 36 = 1 / 6` and `glmHeisenbergSqlRatio 49 = 1 / 7`, and pins
    `heisenberg_to_sql_ratio_n4.value - 1 / 6 = 1 / 3` and `heisenberg_to_sql_ratio_n4.value - 1 / 7 = 5 / 14`
    alongside both `N = 4` and `N = 3` consistency proofs. -/
theorem glm_s1006_thirty_six_photon_sixth_and_n36_n49_ratios_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio (36 * N) = (1 / 6 : ℝ) * glmHeisenbergSqlRatio N) ∧
    (∀ N : ℕ, glmHeisenbergSqlRatio (49 * N) = (1 / 7 : ℝ) * glmHeisenbergSqlRatio N) ∧
    glmHeisenbergSqlRatio 36 = 1 / 6 ∧
    glmHeisenbergSqlRatio 49 = 1 / 7 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 6 = 1 / 3 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 7 = 5 / 14 ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN4Test) ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  have h36 : Real.sqrt 36 = 6 := by
    have : (36 : ℝ) = 6 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have h49 : Real.sqrt 49 = 7 := by
    have : (49 : ℝ) = 7 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have hsixth : ∀ N : ℕ, glmHeisenbergSqlRatio (36 * N) = (1 / 6 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 36), h36, ← one_div_mul_one_div]
  have hseventh : ∀ N : ℕ, glmHeisenbergSqlRatio (49 * N) = (1 / 7 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 49), h49, ← one_div_mul_one_div]
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by
    unfold glmHeisenbergSqlRatio
    simp
  have h36_val : glmHeisenbergSqlRatio 36 = 1 / 6 := by
    have h := hsixth 1
    simpa [h1] using h
  have h49_val : glmHeisenbergSqlRatio 49 = 1 / 7 := by
    have h := hseventh 1
    simpa [h1] using h
  refine ⟨hsixth, hseventh, h36_val, h49_val,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          heisenbergSQLRatioN4Test_consistent,
          heisenbergSQLRatioN3Test_consistent⟩

/-- **Nagata visibility center-to-edge asymmetry (`18 / 11`) and phase-sensitivity 1σ corner ratio (`7 / 6`) and product (`42 / 25`) match derived metrology bounds.**
    Proves that `nagataSubSQLDischarge.hi - nagata_four_photon_visibility.value = 3 * nagata_four_photon_visibility.uncertainty`
    and `nagata_four_photon_visibility.value - nagataSubSQLDischarge.lo = (11 / 6) * nagata_four_photon_visibility.uncertainty`
    with ratio `18 / 11`, and that the 1σ corner ratio and product of `nagata_phase_sensitivity_multiple`
    equal `7 / 6` and `42 / 25`, conjoined with `beatsSubSQLThresholdN4` and both Nagata consistency proofs. -/
theorem nagata_s1006_visibility_window_asymmetry_and_sensitivity_corner_ratios_matches_derived :
    nagataSubSQLDischarge.hi - nagata_four_photon_visibility.value =
      3 * nagata_four_photon_visibility.uncertainty ∧
    nagata_four_photon_visibility.value - nagataSubSQLDischarge.lo =
      (11 / 6) * nagata_four_photon_visibility.uncertainty ∧
    (nagataSubSQLDischarge.hi - nagata_four_photon_visibility.value) /
      (nagata_four_photon_visibility.value - nagataSubSQLDischarge.lo) = 18 / 11 ∧
    (nagata_phase_sensitivity_multiple.value + nagata_phase_sensitivity_multiple.uncertainty) /
      (nagata_phase_sensitivity_multiple.value - nagata_phase_sensitivity_multiple.uncertainty) =
      7 / 6 ∧
    (nagata_phase_sensitivity_multiple.value - nagata_phase_sensitivity_multiple.uncertainty) *
      (nagata_phase_sensitivity_multiple.value + nagata_phase_sensitivity_multiple.uncertainty) =
      42 / 25 ∧
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨by simp [nagataSubSQLDischarge, nagata_four_photon_visibility]; norm_num,
          by simp [nagataSubSQLDischarge, nagata_four_photon_visibility]; norm_num,
          by simp [nagataSubSQLDischarge, nagata_four_photon_visibility]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          by simp [nagata_phase_sensitivity_multiple]; norm_num,
          nagata_beats_subSQL_threshold,
          nagataVisibilityTest_consistent,
          nagataSensitivityTest_consistent⟩

/-- **Sixty-four-photon eighth-scaling (`1 / 8`), eighty-one-photon ninth-scaling (`1 / 9`), and `N = 64, 81` GLM ratios match Heisenberg metrology.**
    Proves that `glmHeisenbergSqlRatio (64 * N) = (1 / 8) * glmHeisenbergSqlRatio N` and
    `glmHeisenbergSqlRatio (81 * N) = (1 / 9) * glmHeisenbergSqlRatio N` for all `N : ℕ`,
    evaluates `glmHeisenbergSqlRatio 64 = 1 / 8` and `glmHeisenbergSqlRatio 81 = 1 / 9`, and pins
    `heisenberg_to_sql_ratio_n4.value - 1 / 8 = 3 / 8` and `heisenberg_to_sql_ratio_n4.value - 1 / 9 = 7 / 18`
    alongside both `N = 4` and `N = 3` consistency proofs. -/
theorem glm_s1010_n64_n81_scaling_matches_derived :
    (∀ N : ℕ, glmHeisenbergSqlRatio (64 * N) = (1 / 8 : ℝ) * glmHeisenbergSqlRatio N) ∧
    (∀ N : ℕ, glmHeisenbergSqlRatio (81 * N) = (1 / 9 : ℝ) * glmHeisenbergSqlRatio N) ∧
    glmHeisenbergSqlRatio 64 = 1 / 8 ∧
    glmHeisenbergSqlRatio 81 = 1 / 9 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 8 = 3 / 8 ∧
    heisenberg_to_sql_ratio_n4.value - 1 / 9 = 7 / 18 ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN4Test) ∧
    TestablePrediction.isConsistent (alpha := HeisenbergSQLRatioN3Test) := by
  have h64 : Real.sqrt 64 = 8 := by
    have : (64 : ℝ) = 8 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have h81 : Real.sqrt 81 = 9 := by
    have : (81 : ℝ) = 9 ^ 2 := by norm_num
    rw [this, Real.sqrt_sq (by norm_num)]
  have heighth : ∀ N : ℕ, glmHeisenbergSqlRatio (64 * N) = (1 / 8 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 64), h64, ← one_div_mul_one_div]
  have hninth : ∀ N : ℕ, glmHeisenbergSqlRatio (81 * N) = (1 / 9 : ℝ) * glmHeisenbergSqlRatio N := by
    intro N
    unfold glmHeisenbergSqlRatio
    push_cast
    rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 81), h81, ← one_div_mul_one_div]
  have h1 : glmHeisenbergSqlRatio 1 = 1 := by
    unfold glmHeisenbergSqlRatio
    simp
  have h64_val : glmHeisenbergSqlRatio 64 = 1 / 8 := by
    have h := heighth 1
    simpa [h1] using h
  have h81_val : glmHeisenbergSqlRatio 81 = 1 / 9 := by
    have h := hninth 1
    simpa [h1] using h
  refine ⟨heighth, hninth, h64_val, h81_val,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          by simp [heisenberg_to_sql_ratio_n4]; norm_num,
          heisenbergSQLRatioN4Test_consistent,
          heisenbergSQLRatioN3Test_consistent⟩

/-- **Nagata four-photon visibility 1σ corner ratio (`22 / 19`), product (`418 / 625`), and interior window slack ratio (`12 / 5`) match derived metrology bounds.**
    Proves that the 1σ corner ratio and product of `nagata_four_photon_visibility` equal `22 / 19`
    and `418 / 625`, and that its lower (`1 / 20`) and upper (`3 / 25`) 1σ interior slacks inside
    `[nagataSubSQLDischarge.lo, nagataSubSQLDischarge.hi]` have ratio `12 / 5`, conjoined with
    `beatsSubSQLThresholdN4` and both Nagata consistency proofs. -/
theorem nagata_s1010_corner_ratios_matches_derived :
    (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) /
      (nagata_four_photon_visibility.value - nagata_four_photon_visibility.uncertainty) =
      22 / 19 ∧
    (nagata_four_photon_visibility.value - nagata_four_photon_visibility.uncertainty) *
      (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) =
      418 / 625 ∧
    (nagata_four_photon_visibility.value - nagata_four_photon_visibility.uncertainty) -
      nagataSubSQLDischarge.lo = 1 / 20 ∧
    nagataSubSQLDischarge.hi -
      (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty) =
      3 / 25 ∧
    (nagataSubSQLDischarge.hi -
      (nagata_four_photon_visibility.value + nagata_four_photon_visibility.uncertainty)) /
      ((nagata_four_photon_visibility.value - nagata_four_photon_visibility.uncertainty) -
        nagataSubSQLDischarge.lo) = 12 / 5 ∧
    beatsSubSQLThresholdN4 nagata_four_photon_visibility.value ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨by simp [nagata_four_photon_visibility]; norm_num,
          by simp [nagata_four_photon_visibility]; norm_num,
          by simp [nagata_four_photon_visibility, nagataSubSQLDischarge]; norm_num,
          by simp [nagata_four_photon_visibility, nagataSubSQLDischarge]; norm_num,
          by simp [nagata_four_photon_visibility, nagataSubSQLDischarge]; norm_num,
          nagata_beats_subSQL_threshold,
          nagataVisibilityTest_consistent,
          nagataSensitivityTest_consistent⟩

#check nagata_sensitivity_glm_ceiling_matches_derived
#check glm_scaling_chain_and_disjoint_ratios_matches_derived
#check glm_variance_ratio_law_matches_derived
#check nagata_discharge_corners_and_slack_matches_derived
#check glm_quadruple_photon_halving_and_n4_n3_ratio_matches_derived
#check nagata_visibility_and_sensitivity_combined_margins_matches_derived
#check glm_s998_nine_photon_trisection_and_n9_ratio_matches_derived
#check nagata_s998_visibility_to_threshold_ratio_and_sensitivity_midpoint_matches_derived
#check glm_s1002_sixteen_photon_quartering_and_n16_n25_ratios_matches_derived
#check nagata_s1002_visibility_discharge_span_ratio_and_sensitivity_zscore_matches_derived
#check glm_s1006_thirty_six_photon_sixth_and_n36_n49_ratios_matches_derived
#check nagata_s1006_visibility_window_asymmetry_and_sensitivity_corner_ratios_matches_derived
#check glm_s1010_n64_n81_scaling_matches_derived
#check nagata_s1010_corner_ratios_matches_derived

assert_pure_kernel heisenberg_to_sql_ratio_n4_matches_derived
assert_pure_kernel heisenberg_to_sql_ratio_n3_matches_derived
assert_pure_kernel nagata_visibility_exact_threshold_matches_derived
assert_pure_kernel nagata_sensitivity_glm_ceiling_matches_derived
assert_pure_kernel glm_scaling_chain_and_disjoint_ratios_matches_derived
assert_pure_kernel glm_variance_ratio_law_matches_derived
assert_pure_kernel nagata_discharge_corners_and_slack_matches_derived
assert_pure_kernel glm_quadruple_photon_halving_and_n4_n3_ratio_matches_derived
assert_pure_kernel nagata_visibility_and_sensitivity_combined_margins_matches_derived
assert_pure_kernel glm_s998_nine_photon_trisection_and_n9_ratio_matches_derived
assert_pure_kernel nagata_s998_visibility_to_threshold_ratio_and_sensitivity_midpoint_matches_derived
assert_pure_kernel glm_s1002_sixteen_photon_quartering_and_n16_n25_ratios_matches_derived
assert_pure_kernel nagata_s1002_visibility_discharge_span_ratio_and_sensitivity_zscore_matches_derived
assert_pure_kernel glm_s1006_thirty_six_photon_sixth_and_n36_n49_ratios_matches_derived
assert_pure_kernel nagata_s1006_visibility_window_asymmetry_and_sensitivity_corner_ratios_matches_derived
assert_pure_kernel glm_s1010_n64_n81_scaling_matches_derived
assert_pure_kernel nagata_s1010_corner_ratios_matches_derived

end PhysProof

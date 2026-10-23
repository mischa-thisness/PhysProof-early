/- @dashboard
id: super_dense_coding_test
label: Superdense Coding — Channel Capacity Beyond the Classical Limit
domain: quantum_info
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: An imported operator proof establishes a sharp four-message single-use zero-error limit for arbitrary finite shared states and deterministic local CPTP encoders, with an explicit Bell decoder attaining it. Three superdense-coding benchmark values testing whether a single qubit + prior entanglement can carry more than 1 classical bit — Barreiro 2008 (Nature Physics 4, 282) experimental 1.63 ± 0.006 bits/qubit via hyperentanglement-assisted Bell-state measurement, classical linear-optics bound log2(3) ≈ 1.585 bits/qubit (three outcome classes in a restricted Bell-state analyzer), and the quantum theoretical maximum 2 bits/qubit (perfect 4-state Bell-state measurement). A separate refutation shows that the encoded Barreiro interval is not contained in the rival band [2.1, infinity).
relevance: Superdense coding (Bennett-Wiesner 1992) is one of the simplest quantum-information protocols: one shared Bell pair lets Alice send 2 classical bits to Bob while physically transmitting only 1 qubit. The trick is that Alice applies one of 4 Pauli operators to her half of a Bell pair, which rotates the joint state to one of 4 orthogonal Bell states; Bob then performs a Bell-state measurement to recover 2 bits. The classical capacity of a 1-qubit channel is 1 bit (Holevo bound for a qubit alone), so superdense coding doubles it via entanglement. Experimentally the catch is Bell-state measurement: in linear optics, a Bell-state analyzer using only beamsplitters and detectors resolves two Bell states and groups the other two into a third outcome class (the conventional restricted analyzer described by Barreiro et al.), capping the capacity at log2(3) ≈ 1.585 bits/qubit. Barreiro, Wei, and Kwiat (2008) circumvented this by encoding in two degrees of freedom (polarization + orbital angular momentum, a.k.a. hyperentanglement) to achieve a 1.630 ± 0.006 bits/qubit capacity, beating the linear-optics bound and approaching the full quantum max of 2 bits/qubit. This file publishes the three key numbers as rational literals with appropriate theoretical bounds.
diffRationale: Preserves three measurements, three TestablePrediction instances, numeric comparisons and the fixed-datum rival-band refutation. Adds an operational bridge from the exact two-bit benchmark to normalized Bell encoding/decoding and the arbitrary-code upper bound. The imported derivation uses a Pauli twirl, local CPTP marginal preservation and positive trace pairing; strict pure-kernel guards check the new results. No noisy asymptotic capacity or restricted-analyzer no-go is inferred. All recorded values and bands remain unchanged.
ref: Bennett & Wiesner PRL 69 (1992); Lütkenhaus et al. PRA 59 (1999); Barreiro et al. Nature Physics 4 (2008)
url: https://doi.org/10.1038/nphys919
links:
  - Bennett-Wiesner 1992: Communication via EPR states (Phys Rev Lett 69, 2881) | https://doi.org/10.1103/PhysRevLett.69.2881 | paper
  - Barreiro-Wei-Kwiat 2008: Beating the channel capacity limit for linear photonic superdense coding | https://arxiv.org/abs/1009.5128 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine you and a friend each tore off half of a matching ticket stub in advance; later you mail only your half, but by flipping it one of four ways first you let your friend read off two letters instead of one. This file is the **record book** for that trick, drawn here as a rising scale of bits-per-qubit: it pins three exact marks in order — the restricted-analyzer reference (1.585), one lab result (1.63) sitting just above it, and the ideal two-qubit protocol reference (2) — and proves they line up that way, with a check that a reported interval above the ceiling would require revisiting the model or measurement assumptions.
confidence: 80
breaks: The rising scale compares distinct resource models. A separate imported operator proof now constructs the four-message Bell protocol and derives its sharp single-use zero-error limit for arbitrary finite shared states and local quantum channels. The measured noisy capacity, detector assumptions and restricted linear-optics no-go remain external to that theorem.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="16" y1="66" x2="16" y2="18" stroke="var(--text2)"/>
  <line x1="12" y1="62" x2="20" y2="62" stroke="var(--text2)"/>
  <line x1="12" y1="46" x2="20" y2="46" stroke="var(--amber)"/>
  <line x1="10" y1="20" x2="46" y2="20" stroke="var(--text2)" stroke-width="2.4"/>
  <line x1="30" y1="60" x2="30" y2="44" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="26,48 30,43 34,48" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="30" cy="40" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="8" x2="34" y2="16" stroke="var(--red)"/>
  <line x1="34" y1="8" x2="24" y2="16" stroke="var(--red)"/>
  <rect x="50" y="56" width="8" height="9" rx="1" stroke="var(--text2)"/>
  <rect x="64" y="56" width="8" height="9" rx="1" stroke="var(--text2)"/>
  <line x1="58" y1="60.5" x2="64" y2="60.5" stroke="var(--text2)" stroke-dasharray="2 2"/>
</svg>
-/
/- @experiment
- name: barreiro_2008_sdc_capacity
  display_name: "Barreiro 2008 superdense coding capacity via hyperentanglement"
  lean_def: barreiro_2008_sdc_capacity
  value: 1.63
  uncertainty: 0.006
  unit: "bits per transmitted qubit"
  theory_bound: "[1.585, 2]"
  theory_bound_name: "Beats linear-optics bound log2(3) ≈ 1.585; stays under quantum max 2"
  pass: true
  reference: "Barreiro, Wei & Kwiat, Nature Physics 4, 282 (2008); Bennett & Wiesner PRL 69, 2881 (1992)"
  doi: "10.1038/nphys919"
  note: "Measured 1.630(6), distinct from modeled 1.64(2); source errors use Monte Carlo propagation, with Fig. 4 defining statistical ±1 standard deviation. Hyperentanglement adds polarization and orbital-angular-momentum resources beyond the restricted analyzer."
  year: 2008
  lab: "University of Illinois at Urbana-Champaign"
- name: sdc_linear_optics_classical_bound
  display_name: "Superdense coding linear-optics bound log2(3) ≈ 1.585"
  lean_def: sdc_linear_optics_classical_bound
  value: 1.585
  uncertainty: 0.001
  unit: "bits per transmitted qubit"
  theory_bound: "[1.584, 1.586]"
  theory_bound_name: "Restricted conventional Bell analyzer: two resolved states plus one unresolved pair"
  witness_level: definitional
  pass: true
  reference: "Lütkenhaus, Calsamiglia & Suominen, PRA 59, 3295 (1999); Vaidman & Yoran PRA 59, 116 (1999)"
  doi: "10.1103/PhysRevA.59.3295"
  year: 1999
  lab: "Theoretical (linear-optics no-go theorem)"
- name: sdc_quantum_theoretical_maximum
  display_name: "Superdense coding quantum maximum 2 bits/qubit (Bennett-Wiesner 1992)"
  lean_def: sdc_quantum_theoretical_maximum
  value: 2
  uncertainty: 0
  unit: "bits per transmitted qubit"
  theory_bound: "[2, 2]"
  theory_bound_name: "Bennett-Wiesner: perfect 4-outcome Bell-state measurement saturates 2 bits/qubit"
  witness_level: definitional
  pass: true
  reference: "Bennett & Wiesner, PRL 69, 2881 (1992)"
  doi: "10.1103/PhysRevLett.69.2881"
  year: 1992
  lab: "Theoretical (protocol definitional maximum)"
-/
/-
# Superdense Coding — Beating the Classical Qubit Channel Capacity

Three benchmark values quantifying how much classical information a
single qubit can carry when Alice and Bob share entanglement. The
Holevo bound for a bare qubit channel is 1 bit/qubit; superdense
coding (Bennett-Wiesner 1992) doubles this to 2 bits/qubit via
entanglement, and experimental realizations sit in between depending
on the Bell-state-measurement technology available.

## Main definitions

- `barreiro_2008_sdc_capacity`          : 1.63 ± 0.006 bits/qubit (experimental, hyperentanglement)
- `sdc_linear_optics_classical_bound`   : log2(3) ≈ 1.585 bits/qubit (linear-optics BSM limit)
- `sdc_quantum_theoretical_maximum`     : 2 bits/qubit (perfect-BSM Bennett-Wiesner max)

## Physics context

Bennett and Wiesner's 1992 protocol: Alice and Bob share one EPR pair
`|Φ+⟩ = (|00⟩+|11⟩)/√2`. Alice applies one of four Pauli operators
`I, X, Z, XZ` to her qubit, rotating the joint state to one of the
four orthogonal Bell states `|Φ+⟩, |Ψ+⟩, |Φ-⟩, |Ψ-⟩`. She then sends
her qubit to Bob, who performs a Bell-state measurement and recovers
2 classical bits. The protocol doubles the Holevo-bound capacity of
1 bit/qubit by exploiting prior entanglement as a resource.

The experimental catch: not all Bell-state measurements are equally
easy. The conventional restricted analyzer described by Barreiro et al.
resolves two Bell states and groups the other two into one outcome
class, giving three distinguishable messages and a capacity reference at `log₂(3) ≈ 1.585` bits/qubit. Barreiro, Wei,
and Kwiat (Nature Physics 2008) used additional resources beyond that restriction by
encoding each photon in **two** degrees of freedom simultaneously
(polarization × orbital angular momentum), yielding hyperentangled
states that permit complete Bell-state analysis. They reached `1.630 ± 0.006` bits/qubit, exceeding the restricted analyzer reference and approaching the quantum max.

## Relation to other PhysProof validation files

- `BellTest.lean` — CHSH inequality (tests local realism, not channel
  capacity).
- `TeleportationTest.lean` — reverse direction: sending a qubit via
  2 classical bits + shared entanglement.
- `InformationTheoryBenchmarksTest.lean` — Holevo qubit bound (1
  bit/qubit without entanglement; this file shows the 2× boost with
  entanglement).

Together these formalize the information-theoretic basics of
entanglement as a communication resource.

## References

- Bennett, C. H. & Wiesner, S. J. (1992). "Communication via one- and
  two-particle operators on Einstein-Podolsky-Rosen states."
  *Phys. Rev. Lett.* **69**, 2881-2884.
- Lütkenhaus, N., Calsamiglia, J. & Suominen, K.-A. (1999). "Bell
  measurements for teleportation." *Phys. Rev. A* **59**, 3295-3300.
- Vaidman, L. & Yoran, N. (1999). "Methods for reliable teleportation."
  *Phys. Rev. A* **59**, 116-125.
- Mattle, K., Weinfurter, H., Kwiat, P. G. & Zeilinger, A. (1996).
  "Dense coding in experimental quantum communication."
  *Phys. Rev. Lett.* **76**, 4656-4659.
- Barreiro, J. T., Wei, T.-C. & Kwiat, P. G. (2008). "Beating the
  channel capacity limit for linear photonic superdense coding."
  *Nature Physics* **4**, 282-286.
-/

/- NARRATIVE
This file formalizes three superdense-coding benchmark values as
rational literals with appropriate theoretical bounds. The Barreiro
2008 experimental value (1.63 ± 0.006 bits/qubit) demonstrates that
hyperentanglement can surpass the linear-optics bound log₂(3) ≈ 1.585
bits/qubit (Lütkenhaus-Calsamiglia-Suominen 1999) and approach the
Bennett-Wiesner quantum maximum of 2 bits/qubit. A rival-band refutation proves that the encoded Barreiro interval is not
contained in [2.1, infinity); that comparison is a fixed-datum refutation. The imported SuperdenseCoding theorem now proves at most four perfectly decoded messages for arbitrary finite shared states and deterministic local CPTP encoders, with a Bell protocol attaining four. Noisy/asymptotic capacities and analyzer applicability remain external. Zero sorrys, zero project axioms. Domain: quantum_info.
-/

/- REFERENCES
PAPER: Bennett & Wiesner, "Communication via one- and two-particle operators on EPR states", PRL 69, 2881 (1992)
  url: https://doi.org/10.1103/PhysRevLett.69.2881
  doi: 10.1103/PhysRevLett.69.2881
  cited_by: 4200
  "Invented superdense coding: 2 classical bits can be sent via 1 qubit + 1 shared EPR pair. Doubles the Holevo qubit-channel capacity from 1 to 2 bits/qubit."

PAPER: Lütkenhaus, Calsamiglia & Suominen, "Bell measurements for teleportation", Phys. Rev. A 59, 3295 (1999)
  url: https://arxiv.org/abs/quant-ph/9809016
  doi: 10.1103/PhysRevA.59.3295
  cited_by: 350
  Resource-restricted Bell measurement result. The conventional analyzer used for the three-message reference resolves two Bell states and groups the remaining pair; hyperentanglement adds a resource outside that model.

PAPER: Mattle, Weinfurter, Kwiat & Zeilinger, "Dense coding in experimental quantum communication", PRL 76, 4656 (1996)
  url: https://doi.org/10.1103/PhysRevLett.76.4656
  doi: 10.1103/PhysRevLett.76.4656
  cited_by: 1500
  "First experimental realization of superdense coding. Used linear-optics BSM, reaching ~1.13 bits/qubit (limited by the three-outcome analyzer reference + detector inefficiency)."

PAPER: Barreiro, Wei & Kwiat, "Beating the channel capacity limit for linear photonic superdense coding", Nature Physics 4, 282 (2008)
  url: https://doi.org/10.1038/nphys919
  doi: 10.1038/nphys919
  cited_by: 480
  "Beat the linear-optics bound log₂(3) ≈ 1.585 via hyperentanglement: photons encode information simultaneously in polarization and orbital angular momentum. Achieved 1.630 ± 0.006 bits/qubit, a clear sub-2-bits/qubit but super-classical-bound demonstration."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.MerminGHZ
import PhysProof.Physics.Quantum.SuperdenseCoding
import Mathlib.Analysis.SpecialFunctions.Log.Base

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof

/-! ## Superdense-coding self-measurements -/

/-- **Barreiro 2008** hyperentanglement-assisted superdense coding:
    capacity `1.63 ± 0.006` bits per transmitted qubit, beating the
    linear-optics bound `log₂(3) ≈ 1.585` bits/qubit. Published in
    *Nature Physics* **4**, 282 (2008). -/
-- NOTE (s936): primary arXiv:1009.5128 p. 3 gives measured 1.630(6), not
-- the modeled 1.64(2). Fig. 4 specifies statistical one-standard-deviation errors.
def barreiro_2008_sdc_capacity : Measurement where
  experimentName := "Barreiro 2008 SDC capacity via hyperentanglement (bits/qubit)"
  source := "Barreiro, Wei & Kwiat, Nature Physics 4, 282 (2008)"
  doi := "10.1038/nphys919"
  year := 2008
  value := 163 / 100
  uncertainty := 6 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Lütkenhaus-Calsamiglia-Suominen 1999** no-go theorem: linear-optics
    conventional Bell-state analyzer has three outcome classes (two
    resolved states plus one unresolved pair), giving a reference at `log₂(3) ≈ 1.585` bits/qubit
    in the linear-optics regime. Rational approximation to 3-digit
    precision with `±0.001` truncation uncertainty. -/
def sdc_linear_optics_classical_bound : Measurement where
  experimentName := "SDC linear-optics no-go log₂(3) ≈ 1.585 (bits/qubit)"
  source := "Lütkenhaus, Calsamiglia & Suominen, PRA 59, 3295 (1999)"
  doi := "10.1103/PhysRevA.59.3295"
  year := 1999
  value := 1585 / 1000
  uncertainty := 1 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Bennett-Wiesner 1992** superdense-coding theoretical maximum:
    perfect 4-outcome Bell-state measurement saturates `2` bits per
    transmitted qubit. Exact integer value — no experimental
    uncertainty since this is a definitional protocol bound. -/
def sdc_quantum_theoretical_maximum : Measurement where
  experimentName := "SDC quantum maximum 2 bits/qubit (Bennett-Wiesner 1992)"
  source := "Bennett & Wiesner, PRL 69, 2881 (1992)"
  doi := "10.1103/PhysRevLett.69.2881"
  year := 1992
  value := 2
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-! ## Key value theorems -/

/-- Barreiro 2008 central value equals 1.63 (= 163/100). -/
theorem barreiro_2008_sdc_capacity_value :
    (barreiro_2008_sdc_capacity.value : ℝ) = 163 / 100 := by
  simp [barreiro_2008_sdc_capacity]

/-- Linear-optics bound central value equals 1.585 (= 1585/1000). -/
theorem sdc_linear_optics_classical_bound_value :
    (sdc_linear_optics_classical_bound.value : ℝ) = 1585 / 1000 := by
  simp [sdc_linear_optics_classical_bound]

/-- Quantum max equals exactly 2. -/
theorem sdc_quantum_theoretical_maximum_value :
    (sdc_quantum_theoretical_maximum.value : ℝ) = 2 := by
  simp [sdc_quantum_theoretical_maximum]

/-- Barreiro 2008 is strictly above the linear-optics classical bound
    (central value 1.63 > 1.585): the experimental demonstration
    exceeds the restricted analyzer reference. -/
theorem barreiro_beats_linear_optics_bound :
    (sdc_linear_optics_classical_bound.value : ℝ) <
      (barreiro_2008_sdc_capacity.value : ℝ) := by
  simp [barreiro_2008_sdc_capacity, sdc_linear_optics_classical_bound]; norm_num

/-- Barreiro 2008 is strictly below the Bennett-Wiesner quantum max
    (central value 1.63 < 2): the central value is below the ideal four-message reference. -/
theorem barreiro_below_quantum_maximum :
    (barreiro_2008_sdc_capacity.value : ℝ) <
      (sdc_quantum_theoretical_maximum.value : ℝ) := by
  simp [barreiro_2008_sdc_capacity, sdc_quantum_theoretical_maximum]; norm_num

/-- Linear-optics bound is strictly below the Bennett-Wiesner max
    (central value 1.585 < 2): the no-go theorem constrains below the
    theoretical ceiling. -/
theorem linear_optics_below_quantum_maximum :
    (sdc_linear_optics_classical_bound.value : ℝ) <
      (sdc_quantum_theoretical_maximum.value : ℝ) := by
  simp [sdc_linear_optics_classical_bound, sdc_quantum_theoretical_maximum]
  norm_num

/-! ## TestablePrediction instances -/

inductive Barreiro2008SDCTest : Type
inductive SDCLinearOpticsBoundTest : Type
inductive SDCQuantumMaxTest : Type

/-- Barreiro 1.63 ± 0.006 ∈ [1.585, 2]: lower edge = the linear-optics
    classical bound log₂(3) truncated to 1585/1000 (Lütkenhaus 1999, cited
    via `sdc_linear_optics_classical_bound`), upper edge = the
    Bennett-Wiesner quantum max. Both edges are ASSERTED rational literals
    at principled theoretical values; the band is CLOSED, so band-membership
    alone is not strict — strictness of the measurement is separately
    kernel-proved: the 1σ interval [1.624, 1.636] is strictly interior
    (`barreiro_long_chain_strict_between_bounds`). Tightened from [1.5, 2]
    (whose lower edge sat 0.085 BELOW the classical bound, making the
    "super-classical" label false); ratchet: bands may not widen. Flip
    test: a Barreiro re-measurement drifting below 1.591 central (interval
    lower edge < 1.585) now fails containment — under the old band it would
    have passed silently. -/
noncomputable instance : TestablePrediction Barreiro2008SDCTest where
  theoreticalBound := Set.Icc (1585/1000) 2
  measurement := barreiro_2008_sdc_capacity

/-- Linear-optics bound 1.585 ± 0.001 ∈ [1.584, 1.586] (tight log₂(3)
    band). -/
noncomputable instance : TestablePrediction SDCLinearOpticsBoundTest where
  theoreticalBound := Set.Icc (1584/1000) (1586/1000)
  measurement := sdc_linear_optics_classical_bound

/-- Quantum max 2 ± 0 ∈ [2, 2] (exact saturation). -/
noncomputable instance : TestablePrediction SDCQuantumMaxTest where
  theoreticalBound := Set.Icc 2 2
  measurement := sdc_quantum_theoretical_maximum

/-! ## Consistency proofs -/

theorem barreiro2008SDCTest_consistent :
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  change barreiro_2008_sdc_capacity.consistentWith (Set.Icc (1585/1000) 2)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [barreiro_2008_sdc_capacity] <;> norm_num

theorem sdcLinearOpticsBoundTest_consistent :
    TestablePrediction.isConsistent (alpha := SDCLinearOpticsBoundTest) := by
  change sdc_linear_optics_classical_bound.consistentWith
         (Set.Icc (1584/1000) (1586/1000))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [sdc_linear_optics_classical_bound] <;> norm_num

theorem sdcQuantumMaxTest_consistent :
    TestablePrediction.isConsistent (alpha := SDCQuantumMaxTest) := by
  change sdc_quantum_theoretical_maximum.consistentWith (Set.Icc 2 2)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [sdc_quantum_theoretical_maximum]

/-! ## Popper-style falsifier -/

/-- **Rival-band refutation.** The encoded Barreiro interval is not contained
    in the band [2.1, infinity), since its central value is 1.63. This is a
    comparison with that datum, not a theorem that any apparatus reporting
    more than two bits per transmitted system contradicts quantum mechanics.
    Operational capacity bounds require an explicit resource and channel model. -/
theorem trans_quantum_sdc_rate_falsified :
    ¬ (barreiro_2008_sdc_capacity.consistentWith (Set.Ici (21/10 : ℝ))) := by
  intro h
  have hval : (barreiro_2008_sdc_capacity.value : ℝ) ∈
      barreiro_2008_sdc_capacity.interval :=
    barreiro_2008_sdc_capacity.value_mem_interval
  have hin : (barreiro_2008_sdc_capacity.value : ℝ) ∈ Set.Ici (21/10 : ℝ) :=
    h hval
  simp [Set.mem_Ici, barreiro_2008_sdc_capacity] at hin
  norm_num at hin

/-! ## Cross-reference: strict hierarchy -/

/-- The three encoded central values are strictly ordered. This numeric
    comparison does not establish an operational capacity bound for an
    arbitrary resource model. -/
theorem sdc_capacity_hierarchy :
    (sdc_linear_optics_classical_bound.value : ℚ) <
      barreiro_2008_sdc_capacity.value ∧
    (barreiro_2008_sdc_capacity.value : ℚ) <
      sdc_quantum_theoretical_maximum.value := by
  refine ⟨?_, ?_⟩
  · simp [sdc_linear_optics_classical_bound, barreiro_2008_sdc_capacity]
    norm_num
  · simp [barreiro_2008_sdc_capacity, sdc_quantum_theoretical_maximum]
    norm_num

#check barreiro_2008_sdc_capacity
#check sdc_linear_optics_classical_bound
#check sdc_quantum_theoretical_maximum
#check barreiro_2008_sdc_capacity_value
#check sdc_linear_optics_classical_bound_value
#check sdc_quantum_theoretical_maximum_value
#check barreiro_beats_linear_optics_bound
#check barreiro_below_quantum_maximum
#check linear_optics_below_quantum_maximum
#check Barreiro2008SDCTest
#check SDCLinearOpticsBoundTest
#check SDCQuantumMaxTest
#check barreiro2008SDCTest_consistent
#check sdcLinearOpticsBoundTest_consistent
#check sdcQuantumMaxTest_consistent
#check trans_quantum_sdc_rate_falsified
#check sdc_capacity_hierarchy

/-! ## Long-chain reasoning: Barreiro 1σ band strictly between two theoretical bounds -/

/-- The whole measured Barreiro interval [1.624, 1.636] is strictly above
    the rounding enclosure [1.584, 1.586] for the three-message reference
    and below the ideal four-message reference 2. The measured width is
    statistical one standard deviation; the reference width is a rounding
    enclosure. These intervals are not assigned a joint confidence level.
    The applicability of either operational resource model remains an
    external modeling premise. -/
theorem barreiro_long_chain_strict_between_bounds :
    (sdc_linear_optics_classical_bound.value : ℝ) +
      (sdc_linear_optics_classical_bound.uncertainty : ℝ) <
    (barreiro_2008_sdc_capacity.value : ℝ) -
      (barreiro_2008_sdc_capacity.uncertainty : ℝ) ∧
    (barreiro_2008_sdc_capacity.value : ℝ) +
      (barreiro_2008_sdc_capacity.uncertainty : ℝ) <
    (sdc_quantum_theoretical_maximum.value : ℝ) := by
  -- Chain step 1: linear-optics central = 1.585 (named lemma)
  have h_lo_val := sdc_linear_optics_classical_bound_value
  -- Chain step 2: Barreiro central = 1.63 (named lemma)
  have h_bar_val := barreiro_2008_sdc_capacity_value
  -- Chain step 3: Bennett-Wiesner central = 2 (named lemma)
  have h_bw_val := sdc_quantum_theoretical_maximum_value
  -- Chain step 4: linear-optics uncertainty = 0.001
  have h_lo_unc :
      (sdc_linear_optics_classical_bound.uncertainty : ℝ) = 1 / 1000 := by
    simp [sdc_linear_optics_classical_bound]
  -- Chain step 5: Barreiro uncertainty = 0.006
  have h_bar_unc : (barreiro_2008_sdc_capacity.uncertainty : ℝ) = 6 / 1000 := by
    simp [barreiro_2008_sdc_capacity]
  -- Chain step 6: rewrite + compare 1.586 < 1.624 and 1.636 < 2
  rw [h_lo_val, h_bar_val, h_bw_val, h_lo_unc, h_bar_unc]
  refine ⟨?_, ?_⟩
  · norm_num -- 1.585 + 0.001 = 1.586 < 1.624 = 1.63 − 0.006
  · norm_num -- 1.63 + 0.006 = 1.636 < 2

#check barreiro_long_chain_strict_between_bounds

/-! ## Operator-level cross-reference: 2 bits = log₂(4 distinguishable Bell states)

The Bennett–Wiesner quantum maximum `2` bits/qubit is the channel capacity of a
perfect 4-outcome Bell-state measurement: `log₂ 4 = 2`. The `4` is not asserted —
it is the number of *mutually orthogonal* states Alice reaches by the four local
Pauli corrections `{I, X, Y, Z} ⊗ 1` on the shared pair `|Φ⁺⟩`, computed in the
Pauli–Kronecker operator algebra (`MerminGHZ.sdc_correction_{I,X,Y,Z}`,
`MerminGHZ.bell_basis_pairwise_orthogonal`). The theorems below tie the benchmark
literal to that derivation — the fifth `TestablePrediction` scaffold part
(cross-reference), and the operator companion of the rational-inequality chain
above. -/

open scoped Matrix

/-- `log₂ 4 = 2`: two bits resolve four equally-likely messages. -/
theorem log2_four_eq_two : Real.logb 2 4 = 2 := by
  have h2 : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  rw [Real.logb, show (4 : ℝ) = 2 ^ (2 : ℕ) by norm_num, Real.log_pow, Nat.cast_ofNat,
    mul_div_assoc, div_self h2, mul_one]

/-- The encoded value equals log₂ four, and the four explicitly constructed
Bell states are pairwise orthogonal. The equality and matrix facts are
kernel checked. This older conjunction alone is not an operational upper
bound; `sdc_quantum_max_operational_matches_derived` below adds a normalized
decoder and the sharp single-use bound from `SuperdenseCoding`. -/
theorem sdc_quantum_max_matches_derived :
    (sdc_quantum_theoretical_maximum.value : ℝ) = Real.logb 2 4
    ∧ ( (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPsiPlus = 0 ∧
        (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
        (star Quantum.MerminGHZ.bellPhiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
        (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.bellPhiMinus = 0 ∧
        (star Quantum.MerminGHZ.bellPsiPlus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ∧
        (star Quantum.MerminGHZ.bellPhiMinus) ⬝ᵥ Quantum.MerminGHZ.singletState = 0 ) := by
  refine ⟨?_, Quantum.MerminGHZ.bell_basis_pairwise_orthogonal⟩
  rw [sdc_quantum_theoretical_maximum_value, log2_four_eq_two]

#check log2_four_eq_two
#check sdc_quantum_max_matches_derived

assert_no_sorry log2_four_eq_two
assert_no_sorry sdc_quantum_max_matches_derived

/-! ## Cross-reference: the linear-optics bound literal is log₂ 3, kernel-bracketed

`sdc_linear_optics_classical_bound.value = 1.585` was a free literal for
`log₂ 3 ≈ 1.58496`. The bracket pins `log₂ 3` inside the committed band
`[1.584, 1.586]` from two pure integer power sandwiches — `2¹⁹⁸ < 3¹²⁵`
(lower edge: `198/125 = 1.584` exactly) and `3⁴¹ < 2⁶⁵` (upper edge:
`65/41 ≈ 1.58537 < 1.586`, a continued-fraction convergent of `log₂ 3`) —
no transcendental decimal estimates (sibling idiom:
`shannon_hartley_log_bracket`, `InformationTheoryBenchmarksTest.lean`;
`norm_num`'s power-literal size cap rules out the single-sandwich
`2¹⁵⁸⁴ < 3¹⁰⁰⁰ < 2¹⁵⁸⁶` form, so the two edges use separate exponent pairs). -/

/-- `1.584 < log₂ 3 < 1.586`, from `2¹⁹⁸ < 3¹²⁵` (lower: taking `log₂` gives
    `198 < 125·log₂ 3`, and `198/125 = 1.584` exactly) and `3⁴¹ < 2⁶⁵`
    (upper: `41·log₂ 3 < 65`, and `65/41 ≈ 1.58537 < 1.586` by exact rational
    arithmetic). Both sandwiches are exact integer comparisons
    (`3¹²⁵/2¹⁹⁸ ≈ 1.087`, `2⁶⁵/3⁴¹ ≈ 1.0115` — strict with room, and
    exactness is binary: the kernel checks the full integers). -/
theorem sdc_log2_three_bracket :
    (1584 / 1000 : ℝ) < Real.logb 2 3 ∧ Real.logb 2 3 < 1586 / 1000 := by
  have hpow3_125 : Real.logb 2 ((3 : ℝ) ^ (125 : ℕ)) = 125 * Real.logb 2 3 := by
    rw [Real.logb_pow]; norm_num
  have hpow3_41 : Real.logb 2 ((3 : ℝ) ^ (41 : ℕ)) = 41 * Real.logb 2 3 := by
    rw [Real.logb_pow]; norm_num
  have hlo : Real.logb 2 ((2 : ℝ) ^ (198 : ℕ)) = 198 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num)]; norm_num
  have hhi : Real.logb 2 ((2 : ℝ) ^ (65 : ℕ)) = 65 := by
    rw [Real.logb_pow, Real.logb_self_eq_one (by norm_num)]; norm_num
  constructor
  · have h : Real.logb 2 ((2 : ℝ) ^ (198 : ℕ)) < Real.logb 2 ((3 : ℝ) ^ (125 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    rw [hlo, hpow3_125] at h; linarith
  · have h : Real.logb 2 ((3 : ℝ) ^ (41 : ℕ)) < Real.logb 2 ((2 : ℝ) ^ (65 : ℕ)) :=
      Real.logb_lt_logb (by norm_num) (by positivity) (by norm_num)
    rw [hhi, hpow3_41] at h; linarith

/-- **Cross-reference: the linear-optics bound literal is pinned to log₂ 3.**
    Containment grade (per the pass-28 `shannon_ratio_matches_derived`
    precedent), NOT pinpoint equality: `log₂ 3` is irrational; the stored
    `1.585` is its 3-digit rounding, and
    `|1.585 − log₂ 3| ≈ 3.7×10⁻⁵ ≤ rounding width 0.001`.

    **HONEST SCOPE:** what is DERIVED in-house is the logarithm bracket
    (`sdc_log2_three_bracket`, integer power sandwich). The argument `3` —
    three outcome classes in the restricted conventional analyzer — remains a
    CITED analyzer description (Barreiro et al. 2008), unlike the
    quantum-max companion `sdc_quantum_max_matches_derived` whose `4` is
    operator-derived from `bell_basis_pairwise_orthogonal`.

    **FLIP TEST:** a coordinated value+band drift (e.g. 1.585→1.59 with band
    [1.589, 1.591]) passes `sdcLinearOpticsBoundTest_consistent` but breaks
    this; so do uncertainty deflation below 3.8×10⁻⁵ and any band-edge edit.
    Widening the band is ratchet-illegal. -/
theorem sdc_linear_optics_bound_matches_derived :
    |(sdc_linear_optics_classical_bound.value : ℝ) - Real.logb 2 3| ≤
      (sdc_linear_optics_classical_bound.uncertainty : ℝ) ∧
    Real.logb 2 3 ∈
      TestablePrediction.theoreticalBound (alpha := SDCLinearOpticsBoundTest) := by
  obtain ⟨h1, h2⟩ := sdc_log2_three_bracket
  constructor
  · have hunc : (sdc_linear_optics_classical_bound.uncertainty : ℝ) = 1 / 1000 := by
      simp [sdc_linear_optics_classical_bound]
    rw [abs_sub_le_iff, sdc_linear_optics_classical_bound_value, hunc]
    constructor <;> linarith
  · change Real.logb 2 3 ∈ Set.Icc (1584/1000 : ℝ) (1586/1000)
    exact ⟨le_of_lt h1, le_of_lt h2⟩

#check sdc_log2_three_bracket
#check sdc_linear_optics_bound_matches_derived

assert_no_sorry sdc_log2_three_bracket
assert_no_sorry sdc_linear_optics_bound_matches_derived


/-- The measured Barreiro interval uses the primary 1.630(6) error bar and lies
strictly above the derived logarithm of three and below log₂ four. This does
not derive the applicability of the restricted analyzer model to all devices. -/
theorem barreiro2008_window_matches_derived :
    barreiro_2008_sdc_capacity.consistentWith
      (Set.Ioc (Real.logb 2 3) (Real.logb 2 4)) := by
  intro v hv
  norm_num [Measurement.interval, barreiro_2008_sdc_capacity] at hv
  rw [Set.mem_Ioc, log2_four_eq_two]
  have h := sdc_log2_three_bracket.2
  constructor <;> linarith [hv.1, hv.2]

#check barreiro2008_window_matches_derived

example : (barreiro_2008_sdc_capacity.value : ℝ) > Real.logb 2 3 :=
  (barreiro2008_window_matches_derived barreiro_2008_sdc_capacity.value_mem_interval).1

assert_no_sorry barreiro2008_window_matches_derived

/-! ## Sharp single-use operational benchmark

The new model quantifies over arbitrary finite shared states, local CPTP
encoders producing one transmitted qubit, and arbitrary joint POVMs. Its
perfect-transmission alphabet has at most four messages, and the Bell code
attains four. No noisy asymptotic capacity or hyperentangled apparatus model
is inferred from this single-use theorem.
-/

/-- Every perfectly decoded common-marginal code carries at most the encoded
two-bit ideal reference. The physical local-CPTP subclass is constructed in
`SuperdenseCoding.channelCode`; its marginal premise is derived there. -/
theorem sdc_perfect_code_bits_le_derived {B : Type*} [Fintype B] [DecidableEq B]
    (C : Quantum.SuperdenseCoding.Code B) (hpos : 0 < C.messages)
    (hperfect : ∀ a, (C.decoding a * C.encoding a).trace.re = 1) :
    Real.logb 2 (C.messages : ℝ) ≤ (sdc_quantum_theoretical_maximum.value : ℝ) := by
  have hm : (C.messages : ℝ) ≤ 4 := by
    exact_mod_cast Quantum.SuperdenseCoding.perfect_messages_le_four C hperfect
  have hl := Real.logb_le_logb_of_le (by norm_num : (1 : ℝ) < 2)
    (by exact_mod_cast hpos : (0 : ℝ) < C.messages) hm
  simpa only [log2_four_eq_two, sdc_quantum_theoretical_maximum_value] using hl

/-- The stored two-bit value equals the size of an explicitly encoded,
perfectly decoded alphabet, with a matching arbitrary-code upper bound. -/
theorem sdc_quantum_max_operational_matches_derived :
    (sdc_quantum_theoretical_maximum.value : ℝ) =
      Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ) ∧
    (∀ a, (Quantum.SuperdenseCoding.bellCode.decoding a *
      Quantum.SuperdenseCoding.bellCode.encoding a).trace.re = 1) ∧
    (∀ (B : Type) [Fintype B] [DecidableEq B] (C : Quantum.SuperdenseCoding.Code B),
      (∀ a, (C.decoding a * C.encoding a).trace.re = 1) → C.messages ≤ 4) := by
  refine ⟨?_, Quantum.SuperdenseCoding.bellCode_perfect,
    fun _ _ _ C h ↦ Quantum.SuperdenseCoding.perfect_messages_le_four C h⟩
  change (sdc_quantum_theoretical_maximum.value : ℝ) = Real.logb 2 4
  rw [sdc_quantum_theoretical_maximum_value, log2_four_eq_two]

#check sdc_quantum_max_operational_matches_derived
example : Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ) =
    (sdc_quantum_theoretical_maximum.value : ℝ) :=
  sdc_quantum_max_operational_matches_derived.1.symm

assert_pure_kernel sdc_perfect_code_bits_le_derived
assert_pure_kernel sdc_quantum_max_operational_matches_derived
#print axioms sdc_quantum_max_operational_matches_derived

/-- Local Pauli unitarity, Bell codeword preparation `localConj (pauliEncoding s) (bellDensity 0) = bellCode.encoding s`,
common maximally mixed Bob marginal `(1/2) • 1`, Kronecker-delta POVM orthodecoding across all 16
message pairs, and impossibility of any 5-message zero-error single-use code, bundled with
`SDCQuantumMaxTest` consistency and rival-band refutation `trans_quantum_sdc_rate_falsified`. -/
theorem sdc_s989_local_pauli_encoding_and_five_message_nogo_matches_derived :
    (∀ s : Fin 4,
      (Quantum.SuperdenseCoding.pauliEncoding s)ᴴ *
        Quantum.SuperdenseCoding.pauliEncoding s = 1) ∧
    (∀ s : Fin 4,
      Quantum.SuperdenseCoding.localConj (Quantum.SuperdenseCoding.pauliEncoding s)
        (Quantum.SuperdenseCoding.bellDensity 0) =
        Quantum.SuperdenseCoding.bellCode.encoding s) ∧
    (∀ s : Fin 4,
      (Quantum.SuperdenseCoding.bellDensity s).traceLeft =
        (1 / 2 : ℂ) • (1 : Matrix Quantum.SuperdenseCoding.Qubit Quantum.SuperdenseCoding.Qubit ℂ)) ∧
    (∀ s t : Fin 4,
      (Quantum.SuperdenseCoding.bellDensity s *
        Quantum.SuperdenseCoding.bellDensity t).trace.re = if s = t then 1 else 0) ∧
    (∀ (B : Type) [Fintype B] [DecidableEq B] (C : Quantum.SuperdenseCoding.Code B),
      C.messages = 5 → ¬ (∀ a, (C.decoding a * C.encoding a).trace.re = 1)) ∧
    TestablePrediction.isConsistent (alpha := SDCQuantumMaxTest) ∧
    ¬ barreiro_2008_sdc_capacity.consistentWith (Set.Ici (21 / 10 : ℝ)) :=
  ⟨Quantum.SuperdenseCoding.pauliEncoding_unitary,
   Quantum.SuperdenseCoding.bell_encoding_local,
   Quantum.SuperdenseCoding.bellDensity_marginal,
   Quantum.SuperdenseCoding.bell_decoding_probability,
   fun _ _ _ C hM => Quantum.SuperdenseCoding.five_messages_rejected C hM,
   sdcQuantumMaxTest_consistent,
   trans_quantum_sdc_rate_falsified⟩

/-- Entanglement-assisted doubling `sdc_quantum_theoretical_maximum.value = 2 * log₂ 2` over the
1-bit unassisted qubit capacity `log₂ 2 = 1`, 1σ interval disjointness of `barreiro_2008_sdc_capacity`
from both `sdc_linear_optics_classical_bound` and `sdc_quantum_theoretical_maximum`, and explicit
excess/deficit bounds `0.038 < x - log₂ 3` and `0.364 ≤ log₂ 4 - x` across `barreiro_2008_sdc_capacity.interval`. -/
theorem sdc_s989_entanglement_doubling_and_barreiro_margins_matches_derived :
    Real.logb 2 2 = 1 ∧
    (sdc_quantum_theoretical_maximum.value : ℝ) = 2 * Real.logb 2 2 ∧
    sdc_linear_optics_classical_bound.disjointFrom barreiro_2008_sdc_capacity ∧
    barreiro_2008_sdc_capacity.disjointFrom sdc_quantum_theoretical_maximum ∧
    (∀ x ∈ barreiro_2008_sdc_capacity.interval,
      38 / 1000 < x - Real.logb 2 3 ∧
      364 / 1000 ≤ Real.logb 2 4 - x) ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) ∧
    TestablePrediction.isConsistent (alpha := SDCLinearOpticsBoundTest) ∧
    TestablePrediction.isConsistent (alpha := SDCQuantumMaxTest) := by
  have hlog2 : Real.logb 2 2 = 1 := Real.logb_self_eq_one (by norm_num)
  refine ⟨hlog2,
          by rw [sdc_quantum_theoretical_maximum_value, hlog2, mul_one],
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [sdc_linear_optics_classical_bound, barreiro_2008_sdc_capacity]; norm_num),
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [barreiro_2008_sdc_capacity, sdc_quantum_theoretical_maximum]; norm_num),
          ?_,
          barreiro2008SDCTest_consistent,
          sdcLinearOpticsBoundTest_consistent,
          sdcQuantumMaxTest_consistent⟩
  intro x hx
  rw [Measurement.interval, Set.mem_Icc] at hx
  simp only [barreiro_2008_sdc_capacity] at hx
  push_cast at hx
  have h3 := sdc_log2_three_bracket.2
  rw [log2_four_eq_two]
  constructor <;> linarith [hx.1, hx.2, h3]

/-- Establishes the high-precision rational convergent sandwich `198/125 < log₂ 3 < 65/41`
(via `3^125 < 2^198` and `2^65 < 3^41`), derives the resulting narrow excess bracket
`41/65600 < barreiro_2008_sdc_capacity.value - log₂ 3 < 46/1000` and normalized quantum-ceiling
efficiency `barreiro_2008_sdc_capacity.value / sdc_quantum_theoretical_maximum.value = 163/200`,
and pairs with `TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest)`. -/
theorem sdc_w15_convergent_log3_sandwich_and_barreiro_ratio_matches_derived :
    (198 / 125 : ℝ) < Real.logb 2 3 ∧
    Real.logb 2 3 < 65 / 41 ∧
    (41 / 65600 : ℝ) < (barreiro_2008_sdc_capacity.value : ℝ) - Real.logb 2 3 ∧
    (barreiro_2008_sdc_capacity.value : ℝ) - Real.logb 2 3 < 46 / 1000 ∧
    (barreiro_2008_sdc_capacity.value : ℝ) / (sdc_quantum_theoretical_maximum.value : ℝ) =
      163 / 200 ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  have hlog2_pos : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have hlo : (198 / 125 : ℝ) < Real.logb 2 3 := by
    rw [Real.logb, lt_div_iff₀ hlog2_pos]
    have hpow : (2 : ℝ) ^ (198 : ℕ) < (3 : ℝ) ^ (125 : ℕ) := by norm_num
    have hlog := Real.log_lt_log (by positivity) hpow
    rw [Real.log_pow, Real.log_pow] at hlog
    push_cast at hlog
    linarith
  have hhi : Real.logb 2 3 < 65 / 41 := by
    rw [Real.logb, div_lt_iff₀ hlog2_pos]
    have hpow : (3 : ℝ) ^ (41 : ℕ) < (2 : ℝ) ^ (65 : ℕ) := by norm_num
    have hlog := Real.log_lt_log (by positivity) hpow
    rw [Real.log_pow, Real.log_pow] at hlog
    push_cast at hlog
    linarith
  refine ⟨hlo, hhi, ?_, ?_, ?_, barreiro2008SDCTest_consistent⟩
  · rw [barreiro_2008_sdc_capacity_value]
    linarith
  · rw [barreiro_2008_sdc_capacity_value]
    linarith
  · rw [barreiro_2008_sdc_capacity_value, sdc_quantum_theoretical_maximum_value]
    norm_num

/-- Proves that the canonical Bell superdense code `Quantum.SuperdenseCoding.bellCode` achieves
`bellCode.messages = 4` and `log₂(bellCode.messages) = sdc_quantum_theoretical_maximum.value`,
while every positive integer message count `m ≤ 3` has rate `log₂ m` strictly below every point of
`barreiro_2008_sdc_capacity.interval` (and excluded from `barreiro_2008_sdc_capacity.interval`),
paired with `TestablePrediction.isConsistent (alpha := SDCQuantumMaxTest)`. -/
theorem sdc_w15_bell_code_saturation_and_suboptimal_message_gaps_matches_derived :
    Quantum.SuperdenseCoding.bellCode.messages = 4 ∧
    Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ) =
      (sdc_quantum_theoretical_maximum.value : ℝ) ∧
    (∀ m : ℕ, 0 < m → m ≤ 3 →
      Real.logb 2 (m : ℝ) ∉ barreiro_2008_sdc_capacity.interval ∧
      ∀ x ∈ barreiro_2008_sdc_capacity.interval, Real.logb 2 (m : ℝ) < x) ∧
    TestablePrediction.isConsistent (alpha := SDCQuantumMaxTest) := by
  have hbell4 : Quantum.SuperdenseCoding.bellCode.messages = 4 := by
    simp [Quantum.SuperdenseCoding.bellCode]
  refine ⟨hbell4, ?_, ?_, sdcQuantumMaxTest_consistent⟩
  · rw [hbell4]
    push_cast
    rw [log2_four_eq_two, sdc_quantum_theoretical_maximum_value]
  · intro m hpos hm3
    have hlog : Real.logb 2 (m : ℝ) ≤ Real.logb 2 3 :=
      Real.logb_le_logb_of_le (by norm_num : (1 : ℝ) < 2)
        (by exact_mod_cast hpos : (0 : ℝ) < m) (by exact_mod_cast hm3 : (m : ℝ) ≤ 3)
    have hlt : ∀ x ∈ barreiro_2008_sdc_capacity.interval, Real.logb 2 (m : ℝ) < x := by
      intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      simp only [barreiro_2008_sdc_capacity] at hx
      push_cast at hx
      linarith [hlog, sdc_log2_three_bracket.2, hx.1]
    refine ⟨fun hmem => lt_irrefl _ (hlt _ hmem), hlt⟩

/-- Wave 19 derived interpolation of `barreiro_2008_sdc_capacity` (`1.630`) across the interval from
`sdc_linear_optics_classical_bound` (`1.585`) to `sdc_quantum_theoretical_maximum` (`2.000`):
fractional gain `9/83`, remaining headroom fraction `74/83`, excess envelope `[39/1000, 51/1000]`
over `sdc_linear_optics_classical_bound.value`, and `Barreiro2008SDCTest` 1σ consistency. -/
theorem sdc_w19_linear_optics_to_quantum_max_interpolation_matches_derived :
    ((barreiro_2008_sdc_capacity.value : ℝ) - (sdc_linear_optics_classical_bound.value : ℝ)) /
      ((sdc_quantum_theoretical_maximum.value : ℝ) -
        (sdc_linear_optics_classical_bound.value : ℝ)) = 9 / 83 ∧
    ((sdc_quantum_theoretical_maximum.value : ℝ) - (barreiro_2008_sdc_capacity.value : ℝ)) /
      ((sdc_quantum_theoretical_maximum.value : ℝ) -
        (sdc_linear_optics_classical_bound.value : ℝ)) = 74 / 83 ∧
    (∀ x ∈ barreiro_2008_sdc_capacity.interval,
      x - (sdc_linear_optics_classical_bound.value : ℝ) ∈
        Set.Icc (39 / 1000 : ℝ) (51 / 1000)) ∧
    barreiro_2008_sdc_capacity.consistentWith (Set.Icc (1624 / 1000 : ℝ) (1636 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  refine ⟨by norm_num [barreiro_2008_sdc_capacity, sdc_linear_optics_classical_bound,
      sdc_quantum_theoretical_maximum],
    by norm_num [barreiro_2008_sdc_capacity, sdc_linear_optics_classical_bound,
      sdc_quantum_theoretical_maximum],
    ?_, ?_, barreiro2008SDCTest_consistent⟩
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [barreiro_2008_sdc_capacity, sdc_linear_optics_classical_bound] at hx ⊢
    push_cast at hx ⊢
    rw [Set.mem_Icc]
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [barreiro_2008_sdc_capacity]

/-- Wave 19 derived Bell density-matrix purity `Tr(ρ_s²) = 1` for all `s : Fin 4`, four-message
decoding trace sum `∑ a, Tr(D_a E_a) = 4`, logarithmic recovery of
`sdc_quantum_theoretical_maximum.value = 2`, and 1σ consistency of
`sdc_linear_optics_classical_bound` and `sdc_quantum_theoretical_maximum`. -/
theorem sdc_w19_bell_density_purity_and_trace_sum_matches_derived :
    (∀ s : Fin 4,
      (Quantum.SuperdenseCoding.bellDensity s *
        Quantum.SuperdenseCoding.bellDensity s).trace.re = 1) ∧
    (∑ a : Fin Quantum.SuperdenseCoding.bellCode.messages,
      (Quantum.SuperdenseCoding.bellCode.decoding a *
        Quantum.SuperdenseCoding.bellCode.encoding a).trace.re) = 4 ∧
    Real.logb 2 (∑ a : Fin Quantum.SuperdenseCoding.bellCode.messages,
      (Quantum.SuperdenseCoding.bellCode.decoding a *
        Quantum.SuperdenseCoding.bellCode.encoding a).trace.re) =
      (sdc_quantum_theoretical_maximum.value : ℝ) ∧
    sdc_linear_optics_classical_bound.consistentWith (Set.Icc (1584 / 1000 : ℝ) (1586 / 1000)) ∧
    sdc_quantum_theoretical_maximum.consistentWith (Set.Icc (2 : ℝ) 2) := by
  have hsum :
      (∑ a : Fin Quantum.SuperdenseCoding.bellCode.messages,
        (Quantum.SuperdenseCoding.bellCode.decoding a *
          Quantum.SuperdenseCoding.bellCode.encoding a).trace.re) = 4 := by
    simp only [Quantum.SuperdenseCoding.bellCode_perfect, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin]
    simp [Quantum.SuperdenseCoding.bellCode]
  refine ⟨fun s => by simpa using Quantum.SuperdenseCoding.bell_decoding_probability s s,
    hsum, ?_, ?_, sdcQuantumMaxTest_consistent⟩
  · rw [hsum, log2_four_eq_two, sdc_quantum_theoretical_maximum_value]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [sdc_linear_optics_classical_bound]

/-- Wave 23 derived composite logarithm decompositions `log₂ 6 = 1 + log₂ 3` and
`log₂ 12 = sdc_quantum_theoretical_maximum.value + log₂ 3`, together with the exact
`[364/1000, 376/1000]` two-bit quantum headroom band across `barreiro_2008_sdc_capacity.interval`
and `Barreiro2008SDCTest` consistency. -/
theorem sdc_w23_log2_six_decomposition_and_barreiro_quantum_headroom_band_matches_derived :
    Real.logb 2 6 = 1 + Real.logb 2 3 ∧
    Real.logb 2 12 = (sdc_quantum_theoretical_maximum.value : ℝ) + Real.logb 2 3 ∧
    (∀ x ∈ barreiro_2008_sdc_capacity.interval,
      (sdc_quantum_theoretical_maximum.value : ℝ) - x ∈
        Set.Icc (364 / 1000 : ℝ) (376 / 1000)) ∧
    barreiro_2008_sdc_capacity.consistentWith (Set.Icc (1624 / 1000 : ℝ) (1636 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  refine ⟨?_, ?_, ?_, ?_, barreiro2008SDCTest_consistent⟩
  · rw [show (6 : ℝ) = 2 * 3 by norm_num, Real.logb_mul (by norm_num) (by norm_num),
      Real.logb_self_eq_one (by norm_num)]
  · rw [show (12 : ℝ) = 4 * 3 by norm_num, Real.logb_mul (by norm_num) (by norm_num),
      log2_four_eq_two, sdc_quantum_theoretical_maximum_value]
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [barreiro_2008_sdc_capacity, sdc_quantum_theoretical_maximum] at hx ⊢
    push_cast at hx ⊢
    rw [Set.mem_Icc]
    exact ⟨by linarith [hx.2], by linarith [hx.1]⟩
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [barreiro_2008_sdc_capacity]

/-- Wave 23 derived inclusion of the `[198/125, 65/41]` rational convergent sandwich for `log₂ 3`
inside `sdc_linear_optics_classical_bound.interval` (`[1584/1000, 1586/1000]`), together with the
unit row sums `∑ t, Tr(ρ_s ρ_t) = 1` of the 4×4 Bell decoding confusion matrix and 1σ consistency
of `sdc_linear_optics_classical_bound` and `sdc_quantum_theoretical_maximum`. -/
theorem sdc_w23_linear_optics_convergent_inclusion_and_bell_row_sums_matches_derived :
    Real.logb 2 3 ∈ Set.Icc (198 / 125 : ℝ) (65 / 41) ∧
    Set.Icc (198 / 125 : ℝ) (65 / 41) ⊆ sdc_linear_optics_classical_bound.interval ∧
    (∀ s : Fin 4,
      (∑ t : Fin 4,
        (Quantum.SuperdenseCoding.bellDensity s *
          Quantum.SuperdenseCoding.bellDensity t).trace.re) = 1) ∧
    sdc_linear_optics_classical_bound.consistentWith (Set.Icc (1584 / 1000 : ℝ) (1586 / 1000)) ∧
    sdc_quantum_theoretical_maximum.consistentWith (Set.Icc (2 : ℝ) 2) := by
  have h15 := sdc_w15_convergent_log3_sandwich_and_barreiro_ratio_matches_derived
  refine ⟨⟨le_of_lt h15.1, le_of_lt h15.2.1⟩, ?_, ?_, ?_, sdcQuantumMaxTest_consistent⟩
  · intro x hx
    rw [Set.mem_Icc] at hx
    rw [Measurement.interval, Set.mem_Icc]
    simp only [sdc_linear_optics_classical_bound]
    push_cast
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · intro s
    simp [Quantum.SuperdenseCoding.bell_decoding_probability]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [sdc_linear_optics_classical_bound]

/-- Wave 27 derived composite logarithm identities `log₂ 9 = 2 log₂ 3` and
`log₂ 24 = 3 + log₂ 3`, together with the exact `[203/250, 409/500]` fraction band of the
2-bit quantum maximum achieved across `barreiro_2008_sdc_capacity.interval` and
`Barreiro2008SDCTest` consistency. -/
theorem sdc_w27_log2_nine_and_twentyfour_decompositions_and_barreiro_ratio_band_matches_derived :
    Real.logb 2 9 = 2 * Real.logb 2 3 ∧
    Real.logb 2 24 = 3 + Real.logb 2 3 ∧
    (∀ x ∈ barreiro_2008_sdc_capacity.interval,
      x / (sdc_quantum_theoretical_maximum.value : ℝ) ∈
        Set.Icc (203 / 250 : ℝ) (409 / 500)) ∧
    barreiro_2008_sdc_capacity.consistentWith (Set.Icc (1624 / 1000 : ℝ) (1636 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  have h23 := sdc_w23_log2_six_decomposition_and_barreiro_quantum_headroom_band_matches_derived
  refine ⟨?_, ?_, ?_, h23.2.2.2.1, barreiro2008SDCTest_consistent⟩
  · rw [show (9 : ℝ) = 3 * 3 by norm_num, Real.logb_mul (by norm_num) (by norm_num)]
    ring
  · rw [show (24 : ℝ) = 2 * 12 by norm_num, Real.logb_mul (by norm_num) (by norm_num),
      Real.logb_self_eq_one (by norm_num), h23.2.1, sdc_quantum_theoretical_maximum_value]
    ring
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [barreiro_2008_sdc_capacity, sdc_quantum_theoretical_maximum] at hx ⊢
    push_cast at hx ⊢
    rw [Set.mem_Icc]
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

/-- Wave 27 derived pairwise advantage band `b - l ∈ [19/500, 13/250]` (`[0.038, 0.052]` bits) of
Barreiro et al. (2008) over the linear-optics 3-group bound `sdc_linear_optics_classical_bound`,
together with off-diagonal Hilbert-Schmidt orthogonality `Tr(ρ_s ρ_t) = 0` for `s ≠ t` of the
Bell states and 1σ consistency of `sdc_linear_optics_classical_bound` and
`sdc_quantum_theoretical_maximum`. -/
theorem sdc_w27_linear_optics_to_barreiro_gap_band_and_bell_off_diagonal_orthogonality_matches_derived :
    (∀ l ∈ sdc_linear_optics_classical_bound.interval,
      ∀ b ∈ barreiro_2008_sdc_capacity.interval,
        b - l ∈ Set.Icc (19 / 500 : ℝ) (13 / 250)) ∧
    (∀ s t : Fin 4, s ≠ t →
      (Quantum.SuperdenseCoding.bellDensity s *
        Quantum.SuperdenseCoding.bellDensity t).trace.re = 0) ∧
    sdc_linear_optics_classical_bound.consistentWith (Set.Icc (1584 / 1000 : ℝ) (1586 / 1000)) ∧
    sdc_quantum_theoretical_maximum.consistentWith (Set.Icc (2 : ℝ) 2) := by
  have h23 := sdc_w23_linear_optics_convergent_inclusion_and_bell_row_sums_matches_derived
  refine ⟨?_, ?_, h23.2.2.2.1, sdcQuantumMaxTest_consistent⟩
  · intro l hl b hb
    rw [Measurement.interval, Set.mem_Icc] at hl hb
    simp only [sdc_linear_optics_classical_bound] at hl
    simp only [barreiro_2008_sdc_capacity] at hb
    push_cast at hl hb
    rw [Set.mem_Icc]
    exact ⟨by linarith [hb.1, hl.2], by linarith [hb.2, hl.1]⟩
  · intro s t hst
    rw [Quantum.SuperdenseCoding.bell_decoding_probability s t, if_neg hst]

/-- Wave 31 derived composite logarithm decomposition `log₂ 18 = 1 + 2 log₂ 3` and dyadic step
`log₂ 24 - log₂ 6 = sdc_quantum_theoretical_maximum.value`, together with the exact
`[3208/1000, 3222/1000]` joint sum band `l + b` across `sdc_linear_optics_classical_bound.interval`
and `barreiro_2008_sdc_capacity.interval` and `Barreiro2008SDCTest` consistency. -/
theorem sdc_w31_log2_eighteen_gap_matches_derived :
    Real.logb 2 18 = 1 + 2 * Real.logb 2 3 ∧
    Real.logb 2 24 - Real.logb 2 6 = (sdc_quantum_theoretical_maximum.value : ℝ) ∧
    (∀ l ∈ sdc_linear_optics_classical_bound.interval,
      ∀ b ∈ barreiro_2008_sdc_capacity.interval,
        l + b ∈ Set.Icc (3208 / 1000 : ℝ) (3222 / 1000)) ∧
    barreiro_2008_sdc_capacity.consistentWith (Set.Icc (1624 / 1000 : ℝ) (1636 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := Barreiro2008SDCTest) := by
  have h23 := sdc_w23_log2_six_decomposition_and_barreiro_quantum_headroom_band_matches_derived
  have h27 := sdc_w27_log2_nine_and_twentyfour_decompositions_and_barreiro_ratio_band_matches_derived
  refine ⟨?_, ?_, ?_, h27.2.2.2.1, barreiro2008SDCTest_consistent⟩
  · rw [show (18 : ℝ) = 2 * 9 by norm_num, Real.logb_mul (by norm_num) (by norm_num),
      Real.logb_self_eq_one (by norm_num), h27.1]
  · rw [h27.2.1, h23.1, sdc_quantum_theoretical_maximum_value]
    ring
  · intro l hl b hb
    rw [Measurement.interval, Set.mem_Icc] at hl hb
    simp only [sdc_linear_optics_classical_bound] at hl
    simp only [barreiro_2008_sdc_capacity] at hb
    push_cast at hl hb
    rw [Set.mem_Icc]
    exact ⟨by linarith [hl.1, hb.1], by linarith [hl.2, hb.2]⟩

/-- Wave 31 derived full 4×4 Bell confusion-matrix double sum
`∑ s, ∑ t, Tr(ρ_s ρ_t) = 4 = 2 * sdc_quantum_theoretical_maximum.value`, together with the exact
`[414/1000, 416/1000]` linear-optics shortfall band `2 - l` across
`sdc_linear_optics_classical_bound.interval` and 1σ consistency of
`sdc_linear_optics_classical_bound` and `sdc_quantum_theoretical_maximum`. -/
theorem sdc_w31_bell_matrix_sum_matches_derived :
    (∑ s : Fin 4, ∑ t : Fin 4,
      (Quantum.SuperdenseCoding.bellDensity s *
        Quantum.SuperdenseCoding.bellDensity t).trace.re) =
      2 * (sdc_quantum_theoretical_maximum.value : ℝ) ∧
    (∀ l ∈ sdc_linear_optics_classical_bound.interval,
      (sdc_quantum_theoretical_maximum.value : ℝ) - l ∈
        Set.Icc (414 / 1000 : ℝ) (416 / 1000)) ∧
    sdc_linear_optics_classical_bound.consistentWith (Set.Icc (1584 / 1000 : ℝ) (1586 / 1000)) ∧
    sdc_quantum_theoretical_maximum.consistentWith (Set.Icc (2 : ℝ) 2) := by
  have h23 := sdc_w23_linear_optics_convergent_inclusion_and_bell_row_sums_matches_derived
  refine ⟨?_, ?_, h23.2.2.2.1, sdcQuantumMaxTest_consistent⟩
  · simp only [h23.2.2.1, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      sdc_quantum_theoretical_maximum_value]
    norm_num
  · intro l hl
    rw [Measurement.interval, Set.mem_Icc] at hl
    simp only [sdc_linear_optics_classical_bound, sdc_quantum_theoretical_maximum] at hl ⊢
    push_cast at hl ⊢
    rw [Set.mem_Icc]
    exact ⟨by linarith [hl.2], by linarith [hl.1]⟩

#check sdc_s989_local_pauli_encoding_and_five_message_nogo_matches_derived
#check sdc_s989_entanglement_doubling_and_barreiro_margins_matches_derived
#check sdc_w15_convergent_log3_sandwich_and_barreiro_ratio_matches_derived
#check sdc_w15_bell_code_saturation_and_suboptimal_message_gaps_matches_derived
#check sdc_w19_linear_optics_to_quantum_max_interpolation_matches_derived
#check sdc_w19_bell_density_purity_and_trace_sum_matches_derived
#check sdc_w23_log2_six_decomposition_and_barreiro_quantum_headroom_band_matches_derived
#check sdc_w23_linear_optics_convergent_inclusion_and_bell_row_sums_matches_derived
#check sdc_w27_log2_nine_and_twentyfour_decompositions_and_barreiro_ratio_band_matches_derived
#check sdc_w27_linear_optics_to_barreiro_gap_band_and_bell_off_diagonal_orthogonality_matches_derived
#check sdc_w31_log2_eighteen_gap_matches_derived
#check sdc_w31_bell_matrix_sum_matches_derived
assert_pure_kernel sdc_s989_local_pauli_encoding_and_five_message_nogo_matches_derived
assert_pure_kernel sdc_s989_entanglement_doubling_and_barreiro_margins_matches_derived
assert_pure_kernel sdc_w15_convergent_log3_sandwich_and_barreiro_ratio_matches_derived
assert_pure_kernel sdc_w15_bell_code_saturation_and_suboptimal_message_gaps_matches_derived
assert_pure_kernel sdc_w19_linear_optics_to_quantum_max_interpolation_matches_derived
assert_pure_kernel sdc_w19_bell_density_purity_and_trace_sum_matches_derived
assert_pure_kernel sdc_w23_log2_six_decomposition_and_barreiro_quantum_headroom_band_matches_derived
assert_pure_kernel sdc_w23_linear_optics_convergent_inclusion_and_bell_row_sums_matches_derived
assert_pure_kernel sdc_w27_log2_nine_and_twentyfour_decompositions_and_barreiro_ratio_band_matches_derived
assert_pure_kernel sdc_w27_linear_optics_to_barreiro_gap_band_and_bell_off_diagonal_orthogonality_matches_derived
assert_pure_kernel sdc_w31_log2_eighteen_gap_matches_derived
assert_pure_kernel sdc_w31_bell_matrix_sum_matches_derived

end PhysProof

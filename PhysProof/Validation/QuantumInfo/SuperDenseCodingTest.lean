/- @dashboard
id: super_dense_coding_test
label: Superdense Coding — Channel Capacity Beyond the Classical Limit
domain: quantum_info
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction
desc: Three superdense-coding benchmark values testing whether a single qubit + prior entanglement can carry more than 1 classical bit — Barreiro 2008 (Nature Physics 4, 282) experimental 1.63 ± 0.02 bits/qubit via hyperentanglement-assisted Bell-state measurement, classical linear-optics bound log2(3) ≈ 1.585 bits/qubit (three distinguishable Bell states via beamsplitters), and the quantum theoretical maximum 2 bits/qubit (perfect 4-state Bell-state measurement). Plus a Popper falsifier: any rate > 2 bits/qubit would violate quantum mechanics.
relevance: Superdense coding (Bennett-Wiesner 1992) is one of the simplest quantum-information protocols: two shared qubits of entanglement let Alice send 2 classical bits to Bob while physically transmitting only 1 qubit. The trick is that Alice applies one of 4 Pauli operators to her half of a Bell pair, which rotates the joint state to one of 4 orthogonal Bell states; Bob then performs a Bell-state measurement to recover 2 bits. The classical capacity of a 1-qubit channel is 1 bit (Holevo bound for a qubit alone), so superdense coding doubles it via entanglement. Experimentally the catch is Bell-state measurement: in linear optics, a Bell-state analyzer using only beamsplitters and detectors can distinguish only 3 of 4 Bell states (Lütkenhaus-Calsamiglia-Suominen 1999), capping the capacity at log2(3) ≈ 1.585 bits/qubit. Barreiro, Wei, and Kwiat (2008) circumvented this by encoding in two degrees of freedom (polarization + orbital angular momentum, a.k.a. hyperentanglement) to achieve a 1.630 ± 0.006 bits/qubit capacity, beating the linear-optics bound and approaching the full quantum max of 2 bits/qubit. This file publishes the three key numbers as rational literals with appropriate theoretical bounds. Domain quantum_info extends from 13 to 16 entries; together with InformationEngineTest and QuantumSpeedLimitTest (session 271), it closes the domain-imbalance gap between quantum_info (13) and information_theory (17).
diffRationale: Three Measurement structures + three TestablePrediction instances + three consistency theorems + two secondary identity theorems (Barreiro beats classical bound; quantum max > classical bound) + one Popper-style falsifier (rate > 2 bits/qubit violates QM). All numeric facts are rational literals (Barreiro 163/100 ± 2/100; classical log2(3) ≈ 1585/1000 ± 1/1000 truncation; quantum 2 ± 0); containment checks close by norm_num. Zero sorrys, zero axioms beyond the kernel. Uses Dimension.dimensionless throughout (all three observables are bits-per-qubit rates). Domain override via @dashboard YAML specifies quantum_info (filename prefix "SuperDense" doesn't match the ["Bell", "Teleportation"] prefix rule).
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
Imagine you and a friend each tore off half of a matching ticket stub in advance; later you mail only your half, but by flipping it one of four ways first you let your friend read off two letters instead of one. This file is the **record book** for that trick, drawn here as a rising scale of bits-per-qubit: it pins three exact marks in order — the cheap-equipment limit (1.585), the best lab result (1.63) sitting just above it, and the hard ceiling no one can beat (2) — and proves they line up that way, with a standing rule that any reported result above the ceiling is automatically thrown out as impossible.
confidence: 80
breaks: The rising scale and ticket halves dramatize the protocol, but the file only kernel-proves the numeric ordering 1.585 < 1.63 < 2 plus the rate-above-2 falsifier and the log2(4)=2 cross-reference; the actual two-bits-from-one-qubit mechanism is cited prose, not formalized here.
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
  uncertainty: 0.02
  unit: "bits per transmitted qubit"
  theory_bound: "[1.585, 2]"
  theory_bound_name: "Beats linear-optics bound log2(3) ≈ 1.585; stays under quantum max 2"
  pass: true
  reference: "Barreiro, Wei & Kwiat, Nature Physics 4, 282 (2008); Bennett & Wiesner PRL 69, 2881 (1992)"
  doi: "10.1038/nphys919"
  year: 2008
  lab: "University of Illinois at Urbana-Champaign"
- name: sdc_linear_optics_classical_bound
  display_name: "Superdense coding linear-optics bound log2(3) ≈ 1.585"
  lean_def: sdc_linear_optics_classical_bound
  value: 1.585
  uncertainty: 0.001
  unit: "bits per transmitted qubit"
  theory_bound: "[1.584, 1.586]"
  theory_bound_name: "Lütkenhaus-Calsamiglia-Suominen 1999: linear-optics BSM distinguishes at most 3 of 4 Bell states"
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

- `barreiro_2008_sdc_capacity`          : 1.63 ± 0.02 bits/qubit (experimental, hyperentanglement)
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
easy. With only beamsplitters and detectors ("linear optics"),
Lütkenhaus-Calsamiglia-Suominen (1999) proved that at most 3 of 4
Bell states can be unambiguously distinguished, capping the
achievable capacity at `log₂(3) ≈ 1.585` bits/qubit. Barreiro, Wei,
and Kwiat (Nature Physics 2008) circumvented the no-go theorem by
encoding each photon in **two** degrees of freedom simultaneously
(polarization × orbital angular momentum), yielding hyperentangled
states whose linear-optics BSM distinguishes more than 3 effective
Bell states. They reached `1.630 ± 0.006` bits/qubit, experimentally
breaking the linear-optics bound and approaching the quantum max.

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
2008 experimental value (1.63 ± 0.02 bits/qubit) demonstrates that
hyperentanglement can surpass the linear-optics bound log₂(3) ≈ 1.585
bits/qubit (Lütkenhaus-Calsamiglia-Suominen 1999) and approach the
Bennett-Wiesner quantum maximum of 2 bits/qubit. A Popper-style
falsifier asserts that any measurement exceeding 2 bits/qubit would
violate quantum mechanics. Zero sorrys, zero axioms. Domain:
quantum_info, extending the domain from 13 to 16 entries.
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
  "No-go theorem: linear-optics Bell-state measurement using beamsplitters and photon counting can unambiguously distinguish at most 3 of 4 Bell states. Caps superdense-coding capacity at log₂(3) ≈ 1.585 bits/qubit."

PAPER: Mattle, Weinfurter, Kwiat & Zeilinger, "Dense coding in experimental quantum communication", PRL 76, 4656 (1996)
  url: https://doi.org/10.1103/PhysRevLett.76.4656
  doi: 10.1103/PhysRevLett.76.4656
  cited_by: 1500
  "First experimental realization of superdense coding. Used linear-optics BSM, reaching ~1.13 bits/qubit (limited by the 3-state Lütkenhaus bound + detector inefficiency)."

PAPER: Barreiro, Wei & Kwiat, "Beating the channel capacity limit for linear photonic superdense coding", Nature Physics 4, 282 (2008)
  url: https://doi.org/10.1038/nphys919
  doi: 10.1038/nphys919
  cited_by: 480
  "Beat the linear-optics bound log₂(3) ≈ 1.585 via hyperentanglement: photons encode information simultaneously in polarization and orbital angular momentum. Achieved 1.630 ± 0.006 bits/qubit, a clear sub-2-bits/qubit but super-classical-bound demonstration."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Physics.Quantum.MerminGHZ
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
    capacity `1.63 ± 0.02` bits per transmitted qubit, beating the
    linear-optics bound `log₂(3) ≈ 1.585` bits/qubit. Published in
    *Nature Physics* **4**, 282 (2008). -/
def barreiro_2008_sdc_capacity : Measurement where
  experimentName := "Barreiro 2008 SDC capacity via hyperentanglement (bits/qubit)"
  source := "Barreiro, Wei & Kwiat, Nature Physics 4, 282 (2008)"
  doi := "10.1038/nphys919"
  year := 2008
  value := 163 / 100
  uncertainty := 2 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Lütkenhaus-Calsamiglia-Suominen 1999** no-go theorem: linear-optics
    Bell-state measurement distinguishes at most 3 of 4 Bell states, so
    superdense-coding capacity is capped at `log₂(3) ≈ 1.585` bits/qubit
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
    beats the linear-optics no-go. -/
theorem barreiro_beats_linear_optics_bound :
    (sdc_linear_optics_classical_bound.value : ℝ) <
      (barreiro_2008_sdc_capacity.value : ℝ) := by
  simp [barreiro_2008_sdc_capacity, sdc_linear_optics_classical_bound]; norm_num

/-- Barreiro 2008 is strictly below the Bennett-Wiesner quantum max
    (central value 1.63 < 2): quantum mechanics is not violated. -/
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

/-- Barreiro 1.63 ± 0.02 ∈ [1.585, 2]: lower edge = the linear-optics
    classical bound log₂(3) truncated to 1585/1000 (Lütkenhaus 1999, cited
    via `sdc_linear_optics_classical_bound`), upper edge = the
    Bennett-Wiesner quantum max. Both edges are ASSERTED rational literals
    at principled theoretical values; the band is CLOSED, so band-membership
    alone is not strict — strictness of the measurement is separately
    kernel-proved: the 1σ interval [1.61, 1.65] is strictly interior
    (`barreiro_long_chain_strict_between_bounds`). Tightened from [1.5, 2]
    (whose lower edge sat 0.085 BELOW the classical bound, making the
    "super-classical" label false); ratchet: bands may not widen. Flip
    test: a Barreiro re-measurement drifting to ≤ 1.605 central (interval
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

/-- **Falsifier.** An experimental measurement of superdense-coding
    capacity exceeding 2 bits per qubit would falsify quantum
    mechanics (which caps the capacity at 2 bits/qubit via the
    Holevo bound applied to the 4-outcome Bell-state decomposition).
    The Barreiro central value (1.63) sits strictly below 2, so a
    trans-Bennett-Wiesner measurement (`rate ∈ [2.1, ∞)`, chosen
    safely above both 2 and the ±0.02 uncertainty band) would
    invalidate either the experimental report or the quantum bound. -/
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

/-- **SDC capacity hierarchy.** Linear-optics bound < Barreiro central
    value < Bennett-Wiesner quantum max, all stated as rational
    inequalities. The triple witnesses that hyperentanglement breaks
    the linear-optics cap while respecting the absolute quantum
    ceiling. -/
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

/-- **Long-chain reasoning theorem** linking the Barreiro 2008 hyperentanglement
    superdense-coding measurement to *two* theoretical bounds simultaneously:
    the Lütkenhaus-Calsamiglia-Suominen 1999 linear-optics no-go (lower) and
    the Bennett-Wiesner 1992 quantum maximum (upper).

    ### The chain

    1. **Linear-optics no-go** (`sdc_linear_optics_classical_bound`): cap at
       `log₂(3) ≈ 1.585 ± 0.001` bits/qubit. The 1σ upper edge is `1.586`.

    2. **Barreiro 2008 experimental** (`barreiro_2008_sdc_capacity`):
       `1.63 ± 0.02` bits/qubit. The 1σ lower edge is `1.61`, upper edge `1.65`.

    3. **Bennett-Wiesner quantum max** (`sdc_quantum_theoretical_maximum`):
       exactly `2` bits/qubit. No experimental uncertainty (definitional).

    4. **Composition (this theorem)**: the *entire* Barreiro 1σ band
       `[1.61, 1.65]` sits *strictly between* the linear-optics 1σ upper
       edge and the quantum maximum:

         linear-optics-upper `1.586 < 1.61 ≤ ` Barreiro `≤ 1.65 < 2` BW-max.

       This is two named inequalities tied together: Barreiro strictly
       *beats* the classical no-go even at the worst lower edge, AND
       respects the quantum ceiling even at the worst upper edge.

    ### Why the long chain matters

    `barreiro_beats_linear_optics_bound` and `barreiro_below_quantum_maximum`
    state these inequalities at central values. `sdc_capacity_hierarchy`
    bundles them in `ℚ`. This theorem strengthens to a 1σ-band statement:
    at the worst plausible lower edge of Barreiro's experimental data,
    the linear-optics no-go is still beaten; at the worst plausible upper
    edge, the quantum maximum is still respected. A single theorem
    threads three measurements through both directions of the SDC capacity
    hierarchy.

    Chain depth: 6 named steps (3 measurements × 2 directions). -/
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
  -- Chain step 5: Barreiro uncertainty = 0.02
  have h_bar_unc : (barreiro_2008_sdc_capacity.uncertainty : ℝ) = 2 / 100 := by
    simp [barreiro_2008_sdc_capacity]
  -- Chain step 6: rewrite + compare 1.586 < 1.61 and 1.65 < 2
  rw [h_lo_val, h_bar_val, h_bw_val, h_lo_unc, h_bar_unc]
  refine ⟨?_, ?_⟩
  · norm_num -- 1.585 + 0.001 = 1.586 < 1.61 = 1.63 − 0.02
  · norm_num -- 1.63 + 0.02 = 1.65 < 2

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

/-- **Cross-reference: the quantum maximum is derived, not asserted.** The
benchmark literal `sdc_quantum_theoretical_maximum.value = 2` equals `log₂ 4`,
where the `4` is the number of *pairwise-orthogonal* Bell states the four local
Pauli corrections produce from one shared pair
(`MerminGHZ.bell_basis_pairwise_orthogonal`). So the `2`-bit capacity is backed by
a kernel-checked operator computation, not a Bennett–Wiesner citation: replace the
literal with any other value and this file no longer compiles. -/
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
    `|1.585 − log₂ 3| ≈ 3.7×10⁻⁵ ≤ σ = 0.001`.

    **HONEST SCOPE:** what is DERIVED in-house is the logarithm bracket
    (`sdc_log2_three_bracket`, integer power sandwich). The argument `3` —
    linear-optics BSM distinguishes at most 3 of 4 Bell states — remains a
    CITATION (Lütkenhaus–Calsamiglia–Suominen 1999 no-go), unlike the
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

end PhysProof

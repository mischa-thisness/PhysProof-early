/- @dashboard
id: magic_state_distillation_threshold
label: Bravyi–Kitaev 15-to-1 distillation threshold as the root of an explicit sextic
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: quantum_algorithm_benchmarks_test
desc: Takes the Bravyi–Kitaev output-error map of the 15-to-1 magic-state distillation protocol, epsOut(ε) = (1 − 15y⁷ + 15y⁸ − y¹⁵)/(2(1 + 15y⁸)) with y = 1 − 2ε (their eq. 36), rederives it from the weight distribution of the 15-bit Hamming code (counted in the kernel; which error patterns the protocol accepts and which it lets through is the paper's analysis, taken as given), and proves that one round lowers the error exactly when y(1 − y²)q(y²) < 0 for the palindromic sextic q(z) = 1 + z + z² − 14z³ + z⁴ + z⁵ + z⁶. q has exactly one root in (0, 1); the matching error rate ε* is the unique fixed point of the map in (0, 1/2), lies in [0.1414802, 0.1414803], and has a closed form in radicals. Iterating the map drives the error to 0 when ε < ε* and to 1/2 when ε > ε*. The in-tree literal 0.1415 is ε* rounded to four digits but lies above it, so one round at ε = 0.1415 raises the error.
relevance: The 0.8585 fidelity band edge of the magic-state benchmark was a four-digit number attributed to Bravyi–Kitaev, who print only ε₀ ≈ 0.141 and the root fidelity F_H ≈ 0.927. It now sits next to a kernel-proved root, and the comparison shows the attributed edge lies 1.97×10⁻⁵ to 1.98×10⁻⁵ on the non-distilling side. The H-type fidelities reported by the experiment the node cites (Ye et al., PRL 131, 210603 (2023), reporting 0.8771 ± 0.0009 and 0.9090 ± 0.0009) clear the derived edge, and the threshold Ye et al. quote, 0.859, is 1 − ε* to three digits. The node's own record of that experiment (0.95 ± 0.01) does not match the paper (audit U62__empirical-008).
diffRationale: Polynomial identities closed by ring and field_simp, exact rational evaluations by norm_num, existence by the intermediate value theorem, uniqueness by reducing the palindromic sextic to a cubic in z + 1/z, the code's weight distribution by a kernel-evaluated recursive count bridged to a Finset cardinality. No project axioms.
ref: Bravyi & Kitaev, Phys. Rev. A 71, 022316 (2005), arXiv:quant-ph/0403025, eqs. (35)–(36) and Lemma 1
-/

/- NARRATIVE
Magic-state distillation turns many noisy copies of a non-Clifford resource state
into fewer, cleaner copies. In the Bravyi–Kitaev 15-to-1 protocol, fifteen copies
that each carry a phase error with probability ε go through the 15-qubit
Reed–Muller code; the round is kept only if the error pattern is a codeword of the
15-bit Hamming code, and the kept output is wrong exactly when that codeword has
odd weight (their analysis of the code, taken as given here). Bravyi and Kitaev turn this into the rational map of their eq. (36) and
solve epsOut(ε) = ε numerically, quoting 0.141. This module counts the Hamming
code's weight distribution in the kernel (1, 35, 105, 168, 280, 435, 435, 280, 168,
105, 35, 1 at weights 0, 3, 4, …, 12 and 15), rederives eq. (36) from it, and then studies the
map exactly. The difference epsOut(ε) − ε factors as y(1 − y²)q(y²) over a positive
denominator, with y = 1 − 2ε and q a palindromic sextic. Dividing q(z) by z³ leaves
a cubic in w = z + 1/z, w³ + w² − 2w − 16, which increases for w ≥ 1, while z + 1/z
decreases on (0, 1]. So q has one root in (0, 1), the map has one fixed point in
(0, 1/2), and the sign of epsOut(ε) − ε changes there and nowhere else. The
intermediate value theorem on exact rational endpoints brackets the fixed point in
[0.1414802, 0.1414803], and Cardano's formula gives it in radicals. Iterating the map
sends every error rate below the threshold to 0 and every rate above it to 1/2,
the maximally mixed value, which is the convergence dichotomy Bravyi and Kitaev
state in words. Set against the benchmark node, the comparison has one sharp
result: the literal 0.1415 rounds the threshold correctly but is not itself a
distilling error rate.
-/

/- PLAIN
Picture a water filter that takes fifteen glasses of slightly dirty water and pours
out one glass. If the input is clean enough, the output is cleaner than any input,
and running the filter again and again makes it as clean as you like. If the input
is too dirty, every pass makes things worse. The break-even dirtiness is a single
number. The paper found it by trial on a computer, about 0.141. Here the exact
recipe is turned into one polynomial equation whose root is that break-even point.
The root is trapped between 0.1414802 and 0.1414803 using exact fractions, written out
with cube roots and square roots, and shown to be the only break-even point. The
project's stored number 0.1415 is the right rounding, but it sits a hair on the
dirty side: at exactly 0.1415, one pass makes the water slightly worse.
confidence: 82
breaks: The filter image treats each pass as always producing a glass; the real protocol throws away failed rounds and needs fresh inputs for each one. It also hides that the recipe itself (which error patterns the code catches) is the paper's quantum-circuit analysis, taken as given here.
-/

import PhysProof.Validation.QuantumInfo.QuantumAlgorithmBenchmarksTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Data.Nat.Bitwise
import Mathlib.Algebra.Group.Nat.Range
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! # Bravyi–Kitaev 15-to-1 distillation threshold as a kernel-bracketed root

One-line answer: for the Bravyi–Kitaev output-error map
`epsOut ε = (1 − 15y⁷ + 15y⁸ − y¹⁵)/(2(1 + 15y⁸))`, `y = 1 − 2ε`, one round lowers the
error iff `y(1 − y²)·q(y²) < 0` with `q z = 1 + z + z² − 14z³ + z⁴ + z⁵ + z⁶`; on
`(0, 1/2)` this happens iff `ε < ε*`, where `ε*` is the unique fixed point there, lies in
`[0.14147, 0.14149]` (tightened to `[0.1414802, 0.1414803]`), equals an explicit
expression in radicals, and is the dividing
line between iterates tending to `0` and to `1/2`. The in-tree literal `0.1415` is `ε*`
to four digits but lies above it.

## Main definitions

* `epsOut` — Bravyi–Kitaev eq. (36), the error rate after one accepted round.
* `successProb` — Bravyi–Kitaev eq. (35), the probability that a round is accepted.
* `hammingSyndrome`, `bitWeight`, `hammingCode`, `hammingWeightCount` — the 15-bit
  Hamming code as bitmasks `m < 2¹⁵` whose set positions `i` carry labels `i + 1` that
  XOR to zero (Bravyi–Kitaev's `L₁⊥`), and its weight distribution.
* `thresholdSextic` (`q`), `thresholdCubic` (`g w = w³ + w² − 2w − 16`), `signFunction`.
* `bkThreshold` — the fixed point of `epsOut` in `(0, 1/2)`, chosen from the existence
  proof; uniqueness is `eq_bkThreshold_of_fixedPoint`.
* `cardanoEps` — the closed form `(1 − √z*)/2`, `z* = (w* − √(w*² − 4))/2`,
  `w* = (∛(206 + 3√4677) + ∛(206 − 3√4677) − 1)/3`.

## Main results

* `hammingWeightCount_values` — the code has `1, 35, 105, 168, 280, 435, 435, 280, 168,
  105, 35, 1` words of weight `0, 3, 4, …, 12, 15` and none of weight `1, 2, 13, 14`
  (counted in the kernel).
* `successProb_eq_code_sum`, `epsOut_eq_code_ratio` — eqs. (35) and (36) are the
  codeword mass and the odd-weight fraction of it, for the product error distribution.
* `epsOut_sub_self`, `epsOut_lt_iff` — the factorization and the sign criterion, for
  every real `ε`.
* `thresholdSextic_eq_cube_mul` — `q z = z³ · g (z + z⁻¹)`.
* `existsUnique_fixedPoint`, `existsUnique_sextic_root` — one fixed point in `(0, 1/2)`,
  one root of `q` in `(0, 1)`.
* `bkThreshold_mem_Icc` — `ε* ∈ [0.14147, 0.14149]`; `bkThreshold_mem_Icc_tight` —
  `ε* ∈ [0.1414802, 0.1414803]`; `thresholdRoot_mem_Icc` — the root `z* = (1 − 2ε*)²` lies
  in `[0.5141, 0.5142]`.
* `epsOut_lt_self_iff`, `self_lt_epsOut_iff` — on `(0, 1/2)`, one round helps iff
  `ε < ε*` and hurts iff `ε > ε*`.
* `bkThreshold_eq_cardanoEps` — the closed form in radicals.
* `iterate_tendsto_zero_iff`, `iterate_tendsto_half` — repeated rounds drive the error
  to `0` iff `ε < ε*`; above `ε*` they drive it to `1/2`.
* `tendsto_epsOut_div_leadingOrder` — `epsOut ε / (35ε³) → 1` as `ε → 0`, tying the map
  to the in-tree leading-order `qalgo_bk15to1OutputError`.
* `bkThreshold_near_literal`, `bkThreshold_lt_literal`, `literal_sub_bkThreshold_mem`,
  `literal_does_not_distill` — `|ε* − 0.1415| < 5×10⁻⁵`, `ε* < 0.1415` with
  `0.1415 − ε* ∈ [1.97, 1.98]×10⁻⁵`, and `epsOut 0.1415 > 0.1415`.
* `magic_state_input_fidelity_consistent_derived` — the node's recorded
  `magic_state_input_fidelity` (`0.95 ± 0.01`, attributed to Ye 2023; audit
  U62__empirical-008 found that the value, DOI and journal do not match that paper) is
  consistent with the derived band `[1 − ε*, 1]`. This is a fact about the in-tree record.
* `ye2023_Htype_intervals_in_derived_band`, `ye2023_Htype_intervals_distill`,
  `ye2023_quoted_threshold_near` — the 1σ intervals Ye et al. (PRL 131, 210603 (2023))
  report for their two H-type states (`0.8771 ± 0.0009`, `0.9090 ± 0.0009`) lie inside
  `[1 − ε*, 1]`, every fidelity in them distills under the exact map, and their quoted
  H-type threshold `0.859` is `1 − ε*` to three digits (and, by
  `ye2023_quoted_threshold_not_four_digits`, not to four).
* `node_record_interval_misses_ye2023_values` — the node record's interval `[0.94, 0.96]`
  contains none of the three values the paper reports.
* Negative controls: `leadingOrder_criterion_false` (the `35ε³ < ε` criterion disagrees
  with the exact one at `ε = 0.15`), `bkThreshold_lt_leadingOrder_fixedPoint` (the
  leading-order fixed point `1/√35 ≈ 0.169` misses the threshold by more than `0.025`) and
  `epsOut_lt_self_iff_needs_range` (without `ε ∈ (0, 1/2)` the criterion fails at
  `ε = −0.1`).

## Why this matters

`QuantumAlgorithmBenchmarksTest` encodes the magic-state band as `[0.8585, 1]` and the
error-rate threshold as the literal `magicStateErrorRateThreshold = 0.1415`, both
attributed to Bravyi–Kitaev. The paper prints only `ε₀ ≈ 0.141` and the root fidelity
`F_H ≈ 0.927` (Theorem 3), so the four-digit `0.1415` and `0.8585` are not theirs; a closed
form tried in the node earlier was wrong and removed. This module
makes the threshold a proved object with a bracket, a closed form and a uniqueness
statement, so the literal now has a kernel-checked relation to what it rounds.
The comparison also finds that the literal lies on the non-distilling side of `ε*`.

## Where it breaks

* The quantum-circuit analysis is cited, not formalized: that after Bravyi–Kitaev's
  dephasing each input is `(1 − ε)|A₀⟩⟨A₀| + ε|A₁⟩⟨A₁|` with `|A₁⟩ = σᶻ|A₀⟩`, that the
  15 phase-error bits are independent, that the round is accepted iff the error pattern
  lies in `L₁⊥` (the Hamming code), and that the output is `|A₁⟩` iff that pattern has
  odd weight. From that description on, everything is proved: the weight distribution is
  counted in the kernel, and eqs. (35)–(36) follow from it.
* Ideal Clifford operations and measurements are assumed, as in the paper. Fidelity here
  is the squared overlap `⟨A₀|ρ|A₀⟩ = 1 − ε`; Bravyi–Kitaev's `F_H` is its square root,
  so their Theorem 3 quotes `F_H ≈ 0.927` for the same threshold.
* The dynamics iterate the one-round map on the error rate. They ignore the acceptance
  probability and the number of input copies each level consumes (the yield), which
  Bravyi–Kitaev treat separately.
* The threshold is for this protocol and this noise model only. Other protocols have
  other thresholds (the paper's 5-qubit protocol for T-type states has `≈ 0.173`).
* `QuantumAlgorithmBenchmarksTest` is unchanged: its literal, its band and its prose
  are untouched. The finding that `0.1415 > ε*` is recorded here, not acted on.
* The node's measurement record `magic_state_input_fidelity` (`0.95 ± 0.01`) is attributed
  to Ye et al. 2023, but audit finding U62__empirical-008 (META/audit-2026-09-03, raised to
  critical by its verifier) found that the value, the DOI and the journal do not match that
  paper. Theorems here that use the record are facts about the record, not about an
  experiment. The paper's own values are compared separately, as literals typed from the
  arXiv abstract of arXiv:2305.15972; nothing in the build checks those literals against
  the paper. That comparison reads the paper's "logical fidelity" as the overlap
  `1 − ε`, which its quoted thresholds (`0.859 ≈ 1 − 0.141`, `0.827 ≈ 1 − 0.173`) indicate.
* The node calls the distilled states "T-states" in today's usage; Bravyi–Kitaev call
  this protocol H-type distillation. The state is the same:
  `|A₀⟩ = (|0⟩ + e^{iπ/4}|1⟩)/√2`.

Provenance: session 1062, task `claude-magic-state-15to1-threshold-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.MagicStateDistillation

open Filter Topology Set

/-! ## The one-round map -/

/-- **Bravyi–Kitaev eq. (36).** The error rate of the output of one accepted round of the
15-to-1 protocol, for input error rate `ε`, written with `y = 1 − 2ε`:
`epsOut ε = (1 − 15y⁷ + 15y⁸ − y¹⁵) / (2(1 + 15y⁸))`.
The formula is the paper's; `epsOut_eq_code_ratio` rederives it from the Hamming code. -/
noncomputable def epsOut (ε : ℝ) : ℝ :=
  (1 - 15 * (1 - 2 * ε) ^ 7 + 15 * (1 - 2 * ε) ^ 8 - (1 - 2 * ε) ^ 15) /
    (2 * (1 + 15 * (1 - 2 * ε) ^ 8))

/-- **Bravyi–Kitaev eq. (35).** The probability that a round is accepted:
`(1 + 15(1 − 2ε)⁸)/16`. -/
noncomputable def successProb (ε : ℝ) : ℝ := (1 + 15 * (1 - 2 * ε) ^ 8) / 16

/-- The denominator of `epsOut` is positive for every real `ε`. -/
theorem epsOut_denom_pos (ε : ℝ) : 0 < 2 * (1 + 15 * (1 - 2 * ε) ^ 8) := by positivity

/-- The acceptance probability is positive for every real `ε`. -/
theorem successProb_pos (ε : ℝ) : 0 < successProb ε := by
  unfold successProb; positivity

/-! ## The 15-bit Hamming code and its weight distribution

Bravyi–Kitaev index the 15 qubits by the nonzero vectors of `F₂⁴`, in the order
`0001, 0010, …, 1111`, and accept a phase-error pattern iff it is orthogonal to the four
coordinate functions (`L₁⊥`, the Hamming code). Here a pattern is a bitmask `m < 2¹⁵`;
bit `i` sits at the position labelled `i + 1`, and orthogonality to the four coordinate
functions says that the labels of the set bits XOR to zero. -/

/-- XOR of the labels `i + 1` over the set bits `i < k` of `m`. -/
def hammingSyndrome (m : ℕ) : ℕ → ℕ
  | 0 => 0
  | i + 1 => hammingSyndrome m i ^^^ (if m.testBit i then i + 1 else 0)

/-- The number of set bits of `m` below position `k`. -/
def bitWeight (m : ℕ) : ℕ → ℕ
  | 0 => 0
  | i + 1 => bitWeight m i + (if m.testBit i then 1 else 0)

/-- The syndrome reads only the bits below `k`. -/
theorem hammingSyndrome_congr {m m' : ℕ} :
    ∀ k, (∀ i < k, m.testBit i = m'.testBit i) → hammingSyndrome m k = hammingSyndrome m' k
  | 0, _ => rfl
  | k + 1, h => by
    simp only [hammingSyndrome]
    rw [hammingSyndrome_congr k (fun i hi => h i (by omega)), h k (by omega)]

/-- The weight reads only the bits below `k`. -/
theorem bitWeight_congr {m m' : ℕ} :
    ∀ k, (∀ i < k, m.testBit i = m'.testBit i) → bitWeight m k = bitWeight m' k
  | 0, _ => rfl
  | k + 1, h => by
    simp only [bitWeight]
    rw [bitWeight_congr k (fun i hi => h i (by omega)), h k (by omega)]

/-- At most `k` bits are set below position `k`. -/
theorem bitWeight_le (m : ℕ) : ∀ k, bitWeight m k ≤ k
  | 0 => le_rfl
  | k + 1 => by
    simp only [bitWeight]
    have := bitWeight_le m k
    split <;> omega

/-- The words `m < 2^k` with syndrome `s` and weight `w` (over the first `k` positions). -/
def swSet (k s w : ℕ) : Finset ℕ :=
  (Finset.range (2 ^ k)).filter (fun m => hammingSyndrome m k = s ∧ bitWeight m k = w)

/-- A recursive counter for `swSet`, splitting on the top bit; `countSW_eq_card` proves it
counts `swSet`, and the kernel evaluates it in `hammingWeightCount_values`. -/
def countSW : ℕ → ℕ → ℕ → ℕ
  | 0, s, w => if s = 0 ∧ w = 0 then 1 else 0
  | k + 1, s, w =>
    if k + 1 < w then 0
    else countSW k s w + (if w = 0 then 0 else countSW k (s ^^^ (k + 1)) (w - 1))

theorem xor_eq_iff {a b c : ℕ} : a ^^^ b = c ↔ a = c ^^^ b := by
  constructor
  · rintro rfl
    rw [Nat.xor_assoc, Nat.xor_self, Nat.xor_zero]
  · rintro rfl
    rw [Nat.xor_assoc, Nat.xor_self, Nat.xor_zero]

/-- Words below `2^k` have top bit `k` clear, so position `k + 1` adds nothing. -/
theorem swSet_succ_low (k s w : ℕ) :
    (Finset.range (2 ^ k)).filter
        (fun m => hammingSyndrome m (k + 1) = s ∧ bitWeight m (k + 1) = w) =
      swSet k s w := by
  unfold swSet
  apply Finset.filter_congr
  intro m hm
  have hb : m.testBit k = false := Nat.testBit_lt_two_pow (Finset.mem_range.1 hm)
  simp [hammingSyndrome, bitWeight, hb]

/-- Words `2^k + m` with `m < 2^k` have bit `k` set: the syndrome gains label `k + 1` and
the weight gains `1`. -/
theorem swSet_succ_high (k s w : ℕ) :
    ((Finset.range (2 ^ k)).map (addLeftEmbedding (2 ^ k))).filter
        (fun m => hammingSyndrome m (k + 1) = s ∧ bitWeight m (k + 1) = w) =
      ((swSet k (s ^^^ (k + 1)) (w - 1)).filter (fun _ => w ≠ 0)).map
        (addLeftEmbedding (2 ^ k)) := by
  rw [Finset.filter_map, swSet, Finset.filter_filter]
  congr 1
  apply Finset.filter_congr
  intro m hm
  have hlt : m < 2 ^ k := Finset.mem_range.1 hm
  have hb : (2 ^ k + m).testBit k = true := by
    rw [Nat.testBit_two_pow_add_eq, Nat.testBit_lt_two_pow hlt]; rfl
  have hlow : ∀ i < k, (2 ^ k + m).testBit i = m.testBit i :=
    fun i hi => Nat.testBit_two_pow_add_gt hi m
  simp only [Function.comp, addLeftEmbedding_apply, hammingSyndrome, bitWeight, hb,
    ↓reduceIte]
  rw [hammingSyndrome_congr k hlow, bitWeight_congr k hlow, xor_eq_iff]
  omega

/-- **The recursive counter counts.** `countSW k s w` is the number of words `m < 2^k`
with syndrome `s` and weight `w`. -/
theorem countSW_eq_card : ∀ k s w, countSW k s w = (swSet k s w).card
  | 0, s, w => by
    unfold countSW swSet
    simp only [pow_zero, Finset.range_one]
    by_cases h : s = 0 ∧ w = 0
    · obtain ⟨rfl, rfl⟩ := h
      simp [hammingSyndrome, bitWeight]
    · simp only [h, ↓reduceIte]
      symm
      rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
      intro m hm
      rw [Finset.mem_singleton] at hm
      subst hm
      simp only [hammingSyndrome, bitWeight]
      omega
  | k + 1, s, w => by
    unfold countSW
    by_cases hw : k + 1 < w
    · simp only [hw, ↓reduceIte]
      symm
      rw [Finset.card_eq_zero, swSet, Finset.filter_eq_empty_iff]
      intro m _ h
      have := bitWeight_le m (k + 1)
      omega
    · simp only [hw, ↓reduceIte]
      rw [countSW_eq_card k s w]
      have hsplit : Finset.range (2 ^ (k + 1)) =
          Finset.range (2 ^ k) ∪ (Finset.range (2 ^ k)).map (addLeftEmbedding (2 ^ k)) := by
        rw [← Finset.range_add, pow_succ, mul_two]
      have hdef : swSet (k + 1) s w = (Finset.range (2 ^ (k + 1))).filter
          (fun m => hammingSyndrome m (k + 1) = s ∧ bitWeight m (k + 1) = w) := rfl
      rw [hdef, hsplit, Finset.filter_union, Finset.card_union_of_disjoint]
      · rw [swSet_succ_low, swSet_succ_high, Finset.card_map]
        by_cases hw0 : w = 0
        · subst hw0; simp
        · simp only [hw0, ↓reduceIte]
          rw [countSW_eq_card k _ _]
          congr 1
          rw [Finset.filter_true_of_mem (fun _ _ => hw0)]
      · apply Finset.disjoint_filter_filter
        rw [Finset.disjoint_left]
        intro a ha hb
        rw [Finset.mem_map] at hb
        obtain ⟨b, _, rfl⟩ := hb
        have := Finset.mem_range.1 ha
        simp only [addLeftEmbedding_apply] at this
        omega

/-- **The 15-bit Hamming code** (`L₁⊥` in Bravyi–Kitaev): the patterns `m < 2¹⁵` whose
set-bit labels XOR to zero. -/
def hammingCode : Finset ℕ :=
  (Finset.range (2 ^ 15)).filter (fun m => hammingSyndrome m 15 = 0)

/-- The number of codewords of weight `w`. -/
def hammingWeightCount (w : ℕ) : ℕ :=
  (hammingCode.filter (fun m => bitWeight m 15 = w)).card

theorem hammingWeightCount_eq_countSW (w : ℕ) : hammingWeightCount w = countSW 15 0 w := by
  rw [countSW_eq_card, hammingWeightCount, hammingCode, swSet, Finset.filter_filter]

/-- **Weight distribution of the 15-bit Hamming code**, counted in the kernel: weights
`0, …, 15` occur `1, 0, 0, 35, 105, 168, 280, 435, 435, 280, 168, 105, 35, 0, 0, 1`
times. -/
theorem hammingWeightCount_values :
    hammingWeightCount 0 = 1 ∧ hammingWeightCount 1 = 0 ∧ hammingWeightCount 2 = 0 ∧
    hammingWeightCount 3 = 35 ∧ hammingWeightCount 4 = 105 ∧ hammingWeightCount 5 = 168 ∧
    hammingWeightCount 6 = 280 ∧ hammingWeightCount 7 = 435 ∧ hammingWeightCount 8 = 435 ∧
    hammingWeightCount 9 = 280 ∧ hammingWeightCount 10 = 168 ∧ hammingWeightCount 11 = 105 ∧
    hammingWeightCount 12 = 35 ∧ hammingWeightCount 13 = 0 ∧ hammingWeightCount 14 = 0 ∧
    hammingWeightCount 15 = 1 := by
  simp only [hammingWeightCount_eq_countSW]
  decide +kernel

/-- The same distribution as a list. -/
theorem hammingWeightDistribution :
    (List.range 16).map hammingWeightCount =
      [1, 0, 0, 35, 105, 168, 280, 435, 435, 280, 168, 105, 35, 0, 0, 1] := by
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15⟩ :=
    hammingWeightCount_values
  rw [show List.range 16 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15] from rfl]
  simp only [List.map_cons, List.map_nil, h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11,
    h12, h13, h14, h15]

theorem bitWeight_mem_range (m : ℕ) : bitWeight m 15 ∈ Finset.range 16 :=
  Finset.mem_range.2 (Nat.lt_succ_of_le (bitWeight_le m 15))

/-- Summing a function of the weight over the code groups by weight. -/
theorem sum_hammingCode_by_weight (f : ℕ → ℝ) :
    ∑ m ∈ hammingCode, f (bitWeight m 15) =
      ∑ w ∈ Finset.range 16, (hammingWeightCount w : ℝ) * f w := by
  rw [← Finset.sum_fiberwise_of_maps_to' (fun m _ => bitWeight_mem_range m) f]
  refine Finset.sum_congr rfl (fun w _ => ?_)
  rw [Finset.sum_const, nsmul_eq_mul]
  rfl

/-- The weight-grouped sum with the kernel-counted multiplicities substituted. -/
theorem sum_hammingCode_by_weight_explicit (f : ℕ → ℝ) :
    ∑ m ∈ hammingCode, f (bitWeight m 15) =
      f 0 + 35 * f 3 + 105 * f 4 + 168 * f 5 + 280 * f 6 + 435 * f 7 + 435 * f 8 +
        280 * f 9 + 168 * f 10 + 105 * f 11 + 35 * f 12 + f 15 := by
  rw [sum_hammingCode_by_weight]
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15⟩ :=
    hammingWeightCount_values
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, h0, h1, h2, h3, h4, h5, h6, h7,
    h8, h9, h10, h11, h12, h13, h14, h15]
  push_cast
  ring

/-- The code has `2¹¹ = 2048` words. -/
theorem hammingCode_card : (hammingCode.card : ℝ) = 2 ^ 11 := by
  have h := sum_hammingCode_by_weight_explicit (fun _ => (1 : ℝ))
  simp only [Finset.sum_const, nsmul_eq_mul, mul_one] at h
  rw [h]
  norm_num

/-- The probability of the phase-error pattern `m` when each of the 15 bits is flipped
independently with probability `ε`. -/
noncomputable def patternProb (ε : ℝ) (m : ℕ) : ℝ :=
  ε ^ bitWeight m 15 * (1 - ε) ^ (15 - bitWeight m 15)

/-- The total probability of the odd-weight codewords (the accepted rounds whose output
is wrong), with the kernel-counted multiplicities. -/
noncomputable def oddWeightMass (ε : ℝ) : ℝ :=
  35 * ε ^ 3 * (1 - ε) ^ 12 + 168 * ε ^ 5 * (1 - ε) ^ 10 + 435 * ε ^ 7 * (1 - ε) ^ 8 +
    280 * ε ^ 9 * (1 - ε) ^ 6 + 105 * ε ^ 11 * (1 - ε) ^ 4 + ε ^ 15

/-- The total probability of the even-weight codewords (accepted, output correct). -/
noncomputable def evenWeightMass (ε : ℝ) : ℝ :=
  (1 - ε) ^ 15 + 105 * ε ^ 4 * (1 - ε) ^ 11 + 280 * ε ^ 6 * (1 - ε) ^ 9 +
    435 * ε ^ 8 * (1 - ε) ^ 7 + 168 * ε ^ 10 * (1 - ε) ^ 5 + 35 * ε ^ 12 * (1 - ε) ^ 3

/-- **Eq. (35) from the code.** The probability that the error pattern is a Hamming
codeword equals `successProb ε`. -/
theorem successProb_eq_code_sum (ε : ℝ) :
    ∑ m ∈ hammingCode, patternProb ε m = successProb ε := by
  have h := sum_hammingCode_by_weight_explicit (fun w => ε ^ w * (1 - ε) ^ (15 - w))
  simp only [patternProb]
  rw [h, successProb]
  norm_num
  ring

/-- The odd-weight part of the code sum is `oddWeightMass`. -/
theorem oddWeightMass_eq_code_sum (ε : ℝ) :
    ∑ m ∈ hammingCode.filter (fun m => Odd (bitWeight m 15)), patternProb ε m =
      oddWeightMass ε := by
  rw [Finset.sum_filter]
  have h := sum_hammingCode_by_weight_explicit
    (fun w => if Odd w then ε ^ w * (1 - ε) ^ (15 - w) else 0)
  simp only [patternProb]
  rw [h, oddWeightMass]
  simp only [Nat.odd_iff]
  norm_num
  ring

/-- `successProb` splits into the even- and odd-weight masses. -/
theorem successProb_eq_weightMass (ε : ℝ) :
    successProb ε = evenWeightMass ε + oddWeightMass ε := by
  unfold successProb evenWeightMass oddWeightMass
  ring

/-- `epsOut` is the odd-weight mass divided by the acceptance probability. -/
theorem epsOut_eq_oddWeightMass_div (ε : ℝ) :
    epsOut ε = oddWeightMass ε / successProb ε := by
  have h := (epsOut_denom_pos ε).ne'
  have h2 := (successProb_pos ε).ne'
  rw [epsOut, div_eq_div_iff h h2]
  unfold successProb oddWeightMass
  ring

/-- **Eq. (36) from the code.** The output error rate is the probability of an odd-weight
codeword given that the pattern is a codeword. -/
theorem epsOut_eq_code_ratio (ε : ℝ) :
    epsOut ε =
      (∑ m ∈ hammingCode.filter (fun m => Odd (bitWeight m 15)), patternProb ε m) /
        ∑ m ∈ hammingCode, patternProb ε m := by
  rw [oddWeightMass_eq_code_sum, successProb_eq_code_sum, epsOut_eq_oddWeightMass_div]

/-! ## The factorization of `epsOut ε − ε` -/

/-- **The threshold sextic** `q z = 1 + z + z² − 14z³ + z⁴ + z⁵ + z⁶`. -/
noncomputable def thresholdSextic (z : ℝ) : ℝ :=
  1 + z + z ^ 2 - 14 * z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6

/-- **The reduced cubic** `g w = w³ + w² − 2w − 16`, with `q z = z³ g (z + z⁻¹)`. -/
noncomputable def thresholdCubic (w : ℝ) : ℝ := w ^ 3 + w ^ 2 - 2 * w - 16

/-- **Factorization.** For every real `ε`, with `y = 1 − 2ε`,
`epsOut ε − ε = y (1 − y²) q(y²) / (2(1 + 15y⁸))`. -/
theorem epsOut_sub_self (ε : ℝ) :
    epsOut ε - ε =
      (1 - 2 * ε) * (1 - (1 - 2 * ε) ^ 2) * thresholdSextic ((1 - 2 * ε) ^ 2) /
        (2 * (1 + 15 * (1 - 2 * ε) ^ 8)) := by
  have h := (epsOut_denom_pos ε).ne'
  rw [epsOut, thresholdSextic, eq_div_iff h, sub_mul, div_mul_cancel₀ _ h]
  ring

/-- **Sign criterion.** For every real `ε`, one round lowers the error iff
`y (1 − y²) q(y²) < 0`, `y = 1 − 2ε`. -/
theorem epsOut_lt_iff (ε : ℝ) :
    epsOut ε < ε ↔
      (1 - 2 * ε) * (1 - (1 - 2 * ε) ^ 2) * thresholdSextic ((1 - 2 * ε) ^ 2) < 0 := by
  rw [← sub_neg, epsOut_sub_self, div_lt_iff₀ (epsOut_denom_pos ε), zero_mul]

/-- **Palindromic reduction.** `q z = z³ · g (z + z⁻¹)` for `z ≠ 0`. -/
theorem thresholdSextic_eq_cube_mul (z : ℝ) (hz : z ≠ 0) :
    thresholdSextic z = z ^ 3 * thresholdCubic (z + z⁻¹) := by
  rw [thresholdSextic, thresholdCubic]
  field_simp
  ring

/-- `g` is strictly increasing on `[1, ∞)`: `g b − g a = (b − a)(a² + ab + b² + a + b − 2)`. -/
theorem thresholdCubic_strictMonoOn : StrictMonoOn thresholdCubic (Ici 1) := by
  intro a ha b hb hab
  simp only [mem_Ici] at ha hb
  have hfac : thresholdCubic b - thresholdCubic a =
      (b - a) * (a ^ 2 + a * b + b ^ 2 + a + b - 2) := by
    rw [thresholdCubic, thresholdCubic]; ring
  have h2 : 0 < a ^ 2 + a * b + b ^ 2 + a + b - 2 := by nlinarith
  have := mul_pos (sub_pos.2 hab) h2
  linarith

/-- `z ↦ z + z⁻¹` is strictly decreasing on `(0, 1]`. -/
theorem add_inv_strictAntiOn : StrictAntiOn (fun z : ℝ => z + z⁻¹) (Ioc 0 1) := by
  intro s hs t ht hst
  simp only [mem_Ioc] at hs ht
  have hs0 := hs.1
  have ht0 := ht.1
  have hkey : s + s⁻¹ - (t + t⁻¹) = (t - s) * (1 - s * t) / (s * t) := by
    field_simp
    ring
  have hst1 : s * t < 1 := by nlinarith
  have : 0 < (t - s) * (1 - s * t) / (s * t) := by
    apply div_pos
    · exact mul_pos (sub_pos.2 hst) (sub_pos.2 hst1)
    · exact mul_pos hs0 ht0
  show t + t⁻¹ < s + s⁻¹
  linarith

theorem one_le_add_inv {z : ℝ} (hz : 0 < z) : 1 ≤ z + z⁻¹ := by
  have : z + z⁻¹ - 2 = (z - 1) ^ 2 / z := by field_simp; ring
  have : 0 ≤ (z - 1) ^ 2 / z := div_nonneg (sq_nonneg _) hz.le
  linarith

/-- For `ε ∈ (0, 1/2)`, `z = (1 − 2ε)² ∈ (0, 1)`. -/
theorem sq_mem_Ioo {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    (1 - 2 * ε) ^ 2 ∈ Ioo (0 : ℝ) 1 := by
  obtain ⟨h0, h1⟩ := hε
  constructor
  · have : 0 < 1 - 2 * ε := by linarith
    positivity
  · have ha : 0 < 1 - 2 * ε := by linarith
    have hb : 1 - 2 * ε < 1 := by linarith
    nlinarith

/-- `G ε = g (z + z⁻¹)` with `z = (1 − 2ε)²`; on `(0, 1/2)` it has the sign of
`epsOut ε − ε`. -/
noncomputable def signFunction (ε : ℝ) : ℝ :=
  thresholdCubic ((1 - 2 * ε) ^ 2 + ((1 - 2 * ε) ^ 2)⁻¹)

/-- `G` is strictly increasing on `(0, 1/2)`. -/
theorem signFunction_strictMonoOn : StrictMonoOn signFunction (Ioo 0 (1 / 2)) := by
  intro a ha b hb hab
  have hza := sq_mem_Ioo ha
  have hzb := sq_mem_Ioo hb
  have hlt : (1 - 2 * b) ^ 2 < (1 - 2 * a) ^ 2 := by
    have h1 : 0 < 1 - 2 * b := by linarith [hb.2]
    have h2 : 1 - 2 * b < 1 - 2 * a := by linarith
    nlinarith
  have hw : (1 - 2 * a) ^ 2 + ((1 - 2 * a) ^ 2)⁻¹ < (1 - 2 * b) ^ 2 + ((1 - 2 * b) ^ 2)⁻¹ :=
    add_inv_strictAntiOn ⟨hzb.1, hzb.2.le⟩ ⟨hza.1, hza.2.le⟩ hlt
  exact thresholdCubic_strictMonoOn (one_le_add_inv hza.1) (one_le_add_inv hzb.1) hw

/-- On `(0, 1/2)`, `epsOut ε − ε` is a positive multiple of `G ε`. -/
theorem epsOut_sub_self_eq_mul_sign (ε : ℝ) (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    epsOut ε - ε =
      ((1 - 2 * ε) * (1 - (1 - 2 * ε) ^ 2) * ((1 - 2 * ε) ^ 2) ^ 3 /
        (2 * (1 + 15 * (1 - 2 * ε) ^ 8))) * signFunction ε := by
  have hz := sq_mem_Ioo hε
  rw [epsOut_sub_self, thresholdSextic_eq_cube_mul _ hz.1.ne', signFunction]
  ring

theorem prefactor_pos (ε : ℝ) (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    0 < (1 - 2 * ε) * (1 - (1 - 2 * ε) ^ 2) * ((1 - 2 * ε) ^ 2) ^ 3 /
        (2 * (1 + 15 * (1 - 2 * ε) ^ 8)) := by
  have hz := sq_mem_Ioo hε
  have hy : 0 < 1 - 2 * ε := by linarith [hε.2]
  apply div_pos _ (epsOut_denom_pos ε)
  have h1 : 0 < 1 - (1 - 2 * ε) ^ 2 := by linarith [hz.2]
  have h2 : 0 < ((1 - 2 * ε) ^ 2) ^ 3 := pow_pos hz.1 3
  positivity

theorem epsOut_lt_self_iff_sign {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    epsOut ε < ε ↔ signFunction ε < 0 := by
  rw [← sub_neg, epsOut_sub_self_eq_mul_sign ε hε]
  have hp := prefactor_pos ε hε
  constructor
  · intro h
    by_contra hc
    rw [not_lt] at hc
    nlinarith [mul_nonneg hp.le hc]
  · intro h
    nlinarith [mul_pos hp (neg_pos.2 h)]

theorem self_lt_epsOut_iff_sign {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    ε < epsOut ε ↔ 0 < signFunction ε := by
  rw [← sub_pos, epsOut_sub_self_eq_mul_sign ε hε]
  have hp := prefactor_pos ε hε
  constructor
  · intro h
    by_contra hc
    rw [not_lt] at hc
    nlinarith [mul_nonneg hp.le (neg_nonneg.2 hc)]
  · intro h
    exact mul_pos hp h

theorem epsOut_eq_self_iff_sign {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    epsOut ε = ε ↔ signFunction ε = 0 := by
  rw [← sub_eq_zero, epsOut_sub_self_eq_mul_sign ε hε]
  have hp := prefactor_pos ε hε
  constructor
  · intro h
    rcases mul_eq_zero.1 h with h | h
    · exact absurd h hp.ne'
    · exact h
  · intro h
    rw [h, mul_zero]

/-! ## The threshold -/

/-- `q` evaluated at `(1 − 2ε)²`, a polynomial in `ε`. -/
noncomputable def sexticInEps (ε : ℝ) : ℝ := thresholdSextic ((1 - 2 * ε) ^ 2)

theorem sexticInEps_lo : sexticInEps (14147 / 100000) < 0 := by
  norm_num [sexticInEps, thresholdSextic]

theorem sexticInEps_hi : 0 < sexticInEps (14149 / 100000) := by
  norm_num [sexticInEps, thresholdSextic]

/-- **Bracketed root (intermediate value theorem).** `q((1 − 2ε)²)` vanishes somewhere in
`[0.14147, 0.14149]`. -/
theorem exists_root_bracket :
    ∃ ε ∈ Icc (14147 / 100000 : ℝ) (14149 / 100000), sexticInEps ε = 0 := by
  have hcont : ContinuousOn sexticInEps (Icc (14147 / 100000 : ℝ) (14149 / 100000)) := by
    apply Continuous.continuousOn
    unfold sexticInEps thresholdSextic
    fun_prop
  obtain ⟨c, hc, hc0⟩ := intermediate_value_Icc (by norm_num) hcont
    ⟨sexticInEps_lo.le, sexticInEps_hi.le⟩
  exact ⟨c, hc, hc0⟩

theorem sexticInEps_eq_zero_iff {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    sexticInEps ε = 0 ↔ signFunction ε = 0 := by
  have hz := sq_mem_Ioo hε
  rw [sexticInEps, thresholdSextic_eq_cube_mul _ hz.1.ne', signFunction]
  constructor
  · intro h
    rcases mul_eq_zero.1 h with h | h
    · exact absurd h (pow_pos hz.1 3).ne'
    · exact h
  · intro h
    rw [h, mul_zero]

theorem mem_Ioo_of_mem_bracket {ε : ℝ} (h : ε ∈ Icc (14147 / 100000 : ℝ) (14149 / 100000)) :
    ε ∈ Ioo (0 : ℝ) (1 / 2) :=
  ⟨by linarith [h.1], by linarith [h.2]⟩

/-- `epsOut` has a fixed point in `(0, 1/2)`. -/
theorem exists_fixedPoint : ∃ ε, ε ∈ Ioo (0 : ℝ) (1 / 2) ∧ epsOut ε = ε := by
  obtain ⟨c, hc, hc0⟩ := exists_root_bracket
  have hmem := mem_Ioo_of_mem_bracket hc
  exact ⟨c, hmem, (epsOut_eq_self_iff_sign hmem).2 ((sexticInEps_eq_zero_iff hmem).1 hc0)⟩

/-- Any two fixed points of `epsOut` in `(0, 1/2)` coincide. -/
theorem fixedPoint_unique {a b : ℝ} (ha : a ∈ Ioo (0 : ℝ) (1 / 2))
    (hb : b ∈ Ioo (0 : ℝ) (1 / 2)) (hfa : epsOut a = a) (hfb : epsOut b = b) : a = b := by
  apply signFunction_strictMonoOn.injOn ha hb
  rw [(epsOut_eq_self_iff_sign ha).1 hfa, (epsOut_eq_self_iff_sign hb).1 hfb]

/-- **Exactly one fixed point in `(0, 1/2)`.** -/
theorem existsUnique_fixedPoint : ∃! ε, ε ∈ Ioo (0 : ℝ) (1 / 2) ∧ epsOut ε = ε := by
  obtain ⟨c, hc, hfc⟩ := exists_fixedPoint
  exact ⟨c, ⟨hc, hfc⟩, fun b hb => fixedPoint_unique hb.1 hc hb.2 hfc⟩

/-- **The 15-to-1 threshold `ε*`**: the fixed point of `epsOut` in `(0, 1/2)`, taken from
`exists_fixedPoint`. It is the only one (`eq_bkThreshold_of_fixedPoint`). -/
noncomputable def bkThreshold : ℝ := Classical.choose exists_fixedPoint

theorem bkThreshold_mem_Ioo : bkThreshold ∈ Ioo (0 : ℝ) (1 / 2) :=
  (Classical.choose_spec exists_fixedPoint).1

theorem epsOut_bkThreshold : epsOut bkThreshold = bkThreshold :=
  (Classical.choose_spec exists_fixedPoint).2

/-- Every fixed point of `epsOut` in `(0, 1/2)` is `bkThreshold`. -/
theorem eq_bkThreshold_of_fixedPoint {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2))
    (hf : epsOut ε = ε) : ε = bkThreshold :=
  fixedPoint_unique hε bkThreshold_mem_Ioo hf epsOut_bkThreshold

/-- **Bracketing by a sign change.** If `q((1 − 2ε)²)` is `≤ 0` at `a` and `≥ 0` at `b`,
with `0 < a ≤ b < 1/2`, then `ε* ∈ [a, b]`. -/
theorem bkThreshold_mem_of_sign_change {a b : ℝ} (hab : a ≤ b) (ha : 0 < a) (hb : b < 1 / 2)
    (hqa : sexticInEps a ≤ 0) (hqb : 0 ≤ sexticInEps b) : bkThreshold ∈ Icc a b := by
  have hcont : ContinuousOn sexticInEps (Icc a b) := by
    apply Continuous.continuousOn
    unfold sexticInEps thresholdSextic
    fun_prop
  obtain ⟨c, hc, hc0⟩ := intermediate_value_Icc hab hcont ⟨hqa, hqb⟩
  have hmem : c ∈ Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc.1], by linarith [hc.2]⟩
  have hfc := (epsOut_eq_self_iff_sign hmem).2 ((sexticInEps_eq_zero_iff hmem).1 hc0)
  rw [← eq_bkThreshold_of_fixedPoint hmem hfc]
  exact hc

/-- **Bracket.** `0.14147 ≤ ε* ≤ 0.14149`. -/
theorem bkThreshold_mem_Icc : bkThreshold ∈ Icc (14147 / 100000 : ℝ) (14149 / 100000) :=
  bkThreshold_mem_of_sign_change (by norm_num) (by norm_num) (by norm_num)
    sexticInEps_lo.le sexticInEps_hi.le

/-- **Tight bracket.** `0.1414802 ≤ ε* ≤ 0.1414803`. -/
theorem bkThreshold_mem_Icc_tight :
    bkThreshold ∈ Icc (1414802 / 10000000 : ℝ) (1414803 / 10000000) :=
  bkThreshold_mem_of_sign_change (by norm_num) (by norm_num) (by norm_num)
    (by norm_num [sexticInEps, thresholdSextic]) (by norm_num [sexticInEps, thresholdSextic])

theorem signFunction_bkThreshold : signFunction bkThreshold = 0 :=
  (epsOut_eq_self_iff_sign bkThreshold_mem_Ioo).1 epsOut_bkThreshold

/-- **One round helps iff `ε < ε*`** (for `ε ∈ (0, 1/2)`). -/
theorem epsOut_lt_self_iff {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    epsOut ε < ε ↔ ε < bkThreshold := by
  rw [epsOut_lt_self_iff_sign hε, ← signFunction_bkThreshold]
  exact signFunction_strictMonoOn.lt_iff_lt hε bkThreshold_mem_Ioo

/-- **One round hurts iff `ε > ε*`** (for `ε ∈ (0, 1/2)`). -/
theorem self_lt_epsOut_iff {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    ε < epsOut ε ↔ bkThreshold < ε := by
  rw [self_lt_epsOut_iff_sign hε, ← signFunction_bkThreshold]
  exact signFunction_strictMonoOn.lt_iff_lt bkThreshold_mem_Ioo hε

/-! ## The root of the sextic -/

/-- `z* = (1 − 2ε*)²`, the root of `q` in `(0, 1)`. -/
noncomputable def thresholdRoot : ℝ := (1 - 2 * bkThreshold) ^ 2

theorem thresholdSextic_eq_zero_iff {z : ℝ} (hz : 0 < z) :
    thresholdSextic z = 0 ↔ thresholdCubic (z + z⁻¹) = 0 := by
  rw [thresholdSextic_eq_cube_mul _ hz.ne']
  constructor
  · intro h
    rcases mul_eq_zero.1 h with h | h
    · exact absurd h (pow_pos hz 3).ne'
    · exact h
  · intro h
    rw [h, mul_zero]

/-- **`q` has exactly one root in `(0, 1)`**, namely `thresholdRoot`. -/
theorem existsUnique_sextic_root : ∃! z, z ∈ Ioo (0 : ℝ) 1 ∧ thresholdSextic z = 0 := by
  have hz := sq_mem_Ioo bkThreshold_mem_Ioo
  have hq : thresholdSextic thresholdRoot = 0 :=
    (sexticInEps_eq_zero_iff bkThreshold_mem_Ioo).2 signFunction_bkThreshold
  refine ⟨thresholdRoot, ⟨hz, hq⟩, ?_⟩
  rintro z ⟨hz', hqz⟩
  have h1 := (thresholdSextic_eq_zero_iff hz'.1).1 hqz
  have h2 := (thresholdSextic_eq_zero_iff hz.1).1 hq
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have hw := add_inv_strictAntiOn ⟨hz'.1, hz'.2.le⟩ ⟨hz.1, hz.2.le⟩ hlt
    have := thresholdCubic_strictMonoOn (one_le_add_inv hz.1) (one_le_add_inv hz'.1) hw
    rw [h1] at this
    exact absurd h2 (ne_of_lt this)
  · have hw := add_inv_strictAntiOn ⟨hz.1, hz.2.le⟩ ⟨hz'.1, hz'.2.le⟩ hgt
    have := thresholdCubic_strictMonoOn (one_le_add_inv hz'.1) (one_le_add_inv hz.1) hw
    rw [h1] at this
    exact absurd h2 (ne_of_gt this)

/-- `z* ∈ [0.5141, 0.5142]`. -/
theorem thresholdRoot_mem_Icc : thresholdRoot ∈ Icc (5141 / 10000 : ℝ) (5142 / 10000) := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc
  unfold thresholdRoot
  constructor <;> nlinarith

/-! ## A closed form in radicals

`q z = z³ g(z + 1/z)` reduces the threshold to the real root of the cubic
`w³ + w² − 2w − 16`, which has one real root (discriminant `−6236`). Cardano's formula
with `w = s/3 − 1/3` gives `s³ = 21s + 412`, solved by `s = ∛(206 + 3√4677) + ∛(206 − 3√4677)`
because the two cube roots multiply to `∛343 = 7`. -/

/-- The real cube root of a nonnegative real, as `x ^ (1/3)`. -/
noncomputable def cubeRoot (x : ℝ) : ℝ := x ^ ((3 : ℝ)⁻¹)

theorem cubeRoot_pow_three {x : ℝ} (hx : 0 ≤ x) : cubeRoot x ^ 3 = x := by
  have := Real.rpow_inv_natCast_pow hx (n := 3) (by norm_num)
  simpa [cubeRoot] using this

theorem cubeRoot_nonneg {x : ℝ} (hx : 0 ≤ x) : 0 ≤ cubeRoot x := Real.rpow_nonneg hx _

theorem cubeRoot_mul {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    cubeRoot (x * y) = cubeRoot x * cubeRoot y :=
  Real.mul_rpow hx hy

theorem cubeRoot_of_pow_three {x : ℝ} (hx : 0 ≤ x) : cubeRoot (x ^ 3) = x := by
  have := Real.pow_rpow_inv_natCast hx (n := 3) (by norm_num)
  simpa [cubeRoot] using this

/-- `s = ∛(206 + 3√4677) + ∛(206 − 3√4677)`. -/
noncomputable def cardanoSum : ℝ :=
  cubeRoot (206 + 3 * Real.sqrt 4677) + cubeRoot (206 - 3 * Real.sqrt 4677)

/-- `w* = (s − 1)/3`. -/
noncomputable def cardanoW : ℝ := (cardanoSum - 1) / 3

/-- `z* = (w* − √(w*² − 4))/2`, the root of `z + 1/z = w*` in `(0, 1)`. -/
noncomputable def cardanoZ : ℝ := (cardanoW - Real.sqrt (cardanoW ^ 2 - 4)) / 2

/-- `ε* = (1 − √z*)/2`. -/
noncomputable def cardanoEps : ℝ := (1 - Real.sqrt cardanoZ) / 2

theorem cardanoSum_cubic : cardanoSum ^ 3 = 21 * cardanoSum + 412 := by
  have hr : Real.sqrt 4677 ^ 2 = 4677 := Real.sq_sqrt (by norm_num)
  have hr0 : 0 ≤ Real.sqrt 4677 := Real.sqrt_nonneg _
  have hA : 0 ≤ 206 + 3 * Real.sqrt 4677 := by positivity
  have hB : 0 ≤ 206 - 3 * Real.sqrt 4677 := by nlinarith
  have hu := cubeRoot_pow_three hA
  have hv := cubeRoot_pow_three hB
  have huv : cubeRoot (206 + 3 * Real.sqrt 4677) * cubeRoot (206 - 3 * Real.sqrt 4677) = 7 := by
    rw [← cubeRoot_mul hA hB]
    have : (206 + 3 * Real.sqrt 4677) * (206 - 3 * Real.sqrt 4677) = 7 ^ 3 := by
      nlinarith [hr]
    rw [this, cubeRoot_of_pow_three (by norm_num)]
  unfold cardanoSum
  linear_combination hu + hv +
    3 * (cubeRoot (206 + 3 * Real.sqrt 4677) + cubeRoot (206 - 3 * Real.sqrt 4677)) * huv

theorem seven_lt_cardanoSum : 7 < cardanoSum := by
  have hr0 : 0 ≤ Real.sqrt 4677 := Real.sqrt_nonneg _
  have hr : Real.sqrt 4677 ^ 2 = 4677 := Real.sq_sqrt (by norm_num)
  have hB : 0 ≤ 206 - 3 * Real.sqrt 4677 := by nlinarith
  have h0 : 0 ≤ cardanoSum := add_nonneg (cubeRoot_nonneg (by positivity)) (cubeRoot_nonneg hB)
  have h3 := cardanoSum_cubic
  nlinarith [sq_nonneg cardanoSum, sq_nonneg (cardanoSum - 7)]

theorem two_lt_cardanoW : 2 < cardanoW := by
  unfold cardanoW; linarith [seven_lt_cardanoSum]

/-- `w*` is a root of the reduced cubic. -/
theorem thresholdCubic_cardanoW : thresholdCubic cardanoW = 0 := by
  unfold thresholdCubic cardanoW
  linear_combination (1 / 27 : ℝ) * cardanoSum_cubic

theorem cardanoZ_mem_Ioo : cardanoZ ∈ Ioo (0 : ℝ) 1 := by
  have hw := two_lt_cardanoW
  have hpos : 0 ≤ cardanoW ^ 2 - 4 := by nlinarith
  have hr := Real.sq_sqrt hpos
  have hr0 := Real.sqrt_nonneg (cardanoW ^ 2 - 4)
  unfold cardanoZ
  constructor
  · nlinarith
  · nlinarith

theorem cardanoZ_add_inv : cardanoZ + cardanoZ⁻¹ = cardanoW := by
  have hz := cardanoZ_mem_Ioo
  have hw := two_lt_cardanoW
  have hpos : 0 ≤ cardanoW ^ 2 - 4 := by nlinarith
  have hr := Real.sq_sqrt hpos
  have hz0 : cardanoZ ≠ 0 := hz.1.ne'
  field_simp
  unfold cardanoZ at hz0 ⊢
  linear_combination (1 / 4 : ℝ) * hr

/-- The root of the sextic is `z*` from Cardano's formula. -/
theorem thresholdRoot_eq_cardanoZ : thresholdRoot = cardanoZ := by
  have hz := cardanoZ_mem_Ioo
  have hq : thresholdSextic cardanoZ = 0 := by
    rw [thresholdSextic_eq_zero_iff hz.1, cardanoZ_add_inv, thresholdCubic_cardanoW]
  have hroot : thresholdRoot ∈ Ioo (0 : ℝ) 1 ∧ thresholdSextic thresholdRoot = 0 :=
    ⟨sq_mem_Ioo bkThreshold_mem_Ioo,
      (sexticInEps_eq_zero_iff bkThreshold_mem_Ioo).2 signFunction_bkThreshold⟩
  exact existsUnique_sextic_root.unique hroot ⟨hz, hq⟩

/-- **Closed form.** `ε* = (1 − √z*)/2` with `z* = (w* − √(w*² − 4))/2` and
`w* = (∛(206 + 3√4677) + ∛(206 − 3√4677) − 1)/3`. -/
theorem bkThreshold_eq_cardanoEps : bkThreshold = cardanoEps := by
  have hy : 0 ≤ 1 - 2 * bkThreshold := by linarith [bkThreshold_mem_Ioo.2]
  have h := thresholdRoot_eq_cardanoZ
  unfold thresholdRoot at h
  unfold cardanoEps
  rw [← h, Real.sqrt_sq hy]
  ring

/-! ## Repeated rounds -/

theorem oddWeightMass_pos {ε : ℝ} (h0 : 0 < ε) (h1 : ε < 1) : 0 < oddWeightMass ε := by
  have h1' : 0 < 1 - ε := by linarith
  unfold oddWeightMass
  positivity

theorem epsOut_pos {ε : ℝ} (h0 : 0 < ε) (h1 : ε < 1) : 0 < epsOut ε := by
  rw [epsOut_eq_oddWeightMass_div]
  exact div_pos (oddWeightMass_pos h0 h1) (successProb_pos ε)

theorem epsOut_lt_half {ε : ℝ} (h : ε < 1 / 2) : epsOut ε < 1 / 2 := by
  have hy : 0 < 1 - 2 * ε := by linarith
  have hd := epsOut_denom_pos ε
  rw [epsOut, div_lt_iff₀ hd]
  have : 0 < (1 - 2 * ε) ^ 7 := pow_pos hy 7
  have : 0 < (1 - 2 * ε) ^ 15 := pow_pos hy 15
  nlinarith

/-- `epsOut ε = ε³ · epsOutRatio ε`, with `epsOutRatio 0 = 35`. -/
noncomputable def epsOutRatio (ε : ℝ) : ℝ :=
  (35 * (1 - ε) ^ 12 + 168 * ε ^ 2 * (1 - ε) ^ 10 + 435 * ε ^ 4 * (1 - ε) ^ 8 +
    280 * ε ^ 6 * (1 - ε) ^ 6 + 105 * ε ^ 8 * (1 - ε) ^ 4 + ε ^ 12) / successProb ε

theorem epsOut_eq_cube_mul_ratio (ε : ℝ) : epsOut ε = ε ^ 3 * epsOutRatio ε := by
  rw [epsOut_eq_oddWeightMass_div, epsOutRatio, mul_div_assoc']
  congr 1
  unfold oddWeightMass
  ring

theorem epsOutRatio_zero : epsOutRatio 0 = 35 := by
  norm_num [epsOutRatio, successProb]

theorem continuous_successProb : Continuous successProb := by
  unfold successProb; fun_prop

theorem continuous_epsOutRatio : Continuous epsOutRatio := by
  unfold epsOutRatio
  exact Continuous.div (by fun_prop) continuous_successProb (fun x => (successProb_pos x).ne')

theorem continuous_epsOut : Continuous epsOut := by
  have : epsOut = fun ε => ε ^ 3 * epsOutRatio ε := funext epsOut_eq_cube_mul_ratio
  rw [this]
  exact (continuous_pow 3).mul continuous_epsOutRatio

theorem iterate_mem_below {ε : ℝ} (h0 : 0 < ε) (hε : ε < bkThreshold) (n : ℕ) :
    epsOut^[n] ε ∈ Ioo 0 bkThreshold ∧ epsOut^[n + 1] ε < epsOut^[n] ε := by
  have hT := bkThreshold_mem_Ioo
  induction n with
  | zero =>
    have hm : ε ∈ Ioo (0 : ℝ) (1 / 2) := ⟨h0, by linarith [hT.2]⟩
    refine ⟨⟨h0, hε⟩, ?_⟩
    simp only [Function.iterate_zero, id]
    exact (epsOut_lt_self_iff hm).2 hε
  | succ n ih =>
    obtain ⟨⟨ha, hb⟩, hlt⟩ := ih
    have hpos : 0 < epsOut^[n + 1] ε := by
      rw [Function.iterate_succ_apply']
      exact epsOut_pos ha (by linarith [hT.2])
    have hm : epsOut^[n + 1] ε ∈ Ioo (0 : ℝ) (1 / 2) := ⟨hpos, by linarith [hT.2]⟩
    refine ⟨⟨hpos, by linarith⟩, ?_⟩
    rw [Function.iterate_succ_apply' epsOut (n + 1)]
    exact (epsOut_lt_self_iff hm).2 (by linarith)

/-- **Below threshold, repeated rounds drive the error to `0`.** -/
theorem iterate_tendsto_zero {ε : ℝ} (h0 : 0 < ε) (hε : ε < bkThreshold) :
    Tendsto (fun n => epsOut^[n] ε) atTop (𝓝 0) := by
  set x : ℕ → ℝ := fun n => epsOut^[n] ε with hx
  have hanti : Antitone x :=
    antitone_nat_of_succ_le (fun n => (iterate_mem_below h0 hε n).2.le)
  have hbdd : BddBelow (range x) :=
    ⟨0, by rintro _ ⟨n, rfl⟩; exact (iterate_mem_below h0 hε n).1.1.le⟩
  have hL := tendsto_atTop_ciInf hanti hbdd
  set L := ⨅ n, x n with hLdef
  have hL0 : 0 ≤ L := le_ciInf (fun n => (iterate_mem_below h0 hε n).1.1.le)
  have hLle : L ≤ ε := ciInf_le hbdd 0
  have hshift : Tendsto (fun n => x (n + 1)) atTop (𝓝 L) := hL.comp (tendsto_add_atTop_nat 1)
  have hcomp : Tendsto (fun n => epsOut (x n)) atTop (𝓝 (epsOut L)) :=
    (continuous_epsOut.tendsto L).comp hL
  have hfix : epsOut L = L := by
    refine tendsto_nhds_unique hcomp ?_
    refine hshift.congr (fun n => ?_)
    simp only [hx]
    rw [Function.iterate_succ_apply']
  rcases hL0.lt_or_eq with hpos | hzero
  · exfalso
    have hm : L ∈ Ioo (0 : ℝ) (1 / 2) := ⟨hpos, by linarith [bkThreshold_mem_Ioo.2]⟩
    have := (epsOut_lt_self_iff hm).2 (by linarith)
    linarith
  · rw [hzero]; exact hL

theorem iterate_mem_above {ε : ℝ} (hε : bkThreshold < ε) (h1 : ε < 1 / 2) (n : ℕ) :
    epsOut^[n] ε ∈ Ioo bkThreshold (1 / 2) ∧ epsOut^[n] ε < epsOut^[n + 1] ε := by
  have hT := bkThreshold_mem_Ioo
  induction n with
  | zero =>
    have hm : ε ∈ Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hT.1], h1⟩
    refine ⟨⟨hε, h1⟩, ?_⟩
    simp only [Function.iterate_zero, id]
    exact (self_lt_epsOut_iff hm).2 hε
  | succ n ih =>
    obtain ⟨⟨ha, hb⟩, hlt⟩ := ih
    have hhalf : epsOut^[n + 1] ε < 1 / 2 := by
      rw [Function.iterate_succ_apply']
      exact epsOut_lt_half hb
    have hm : epsOut^[n + 1] ε ∈ Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hT.1], hhalf⟩
    refine ⟨⟨by linarith, hhalf⟩, ?_⟩
    rw [Function.iterate_succ_apply' epsOut (n + 1)]
    exact (self_lt_epsOut_iff hm).2 (by linarith)

/-- **Above threshold, repeated rounds drive the error to `1/2`** (the maximally mixed
value along the magic axis). -/
theorem iterate_tendsto_half {ε : ℝ} (hε : bkThreshold < ε) (h1 : ε < 1 / 2) :
    Tendsto (fun n => epsOut^[n] ε) atTop (𝓝 (1 / 2)) := by
  set x : ℕ → ℝ := fun n => epsOut^[n] ε with hx
  have hmono : Monotone x :=
    monotone_nat_of_le_succ (fun n => (iterate_mem_above hε h1 n).2.le)
  have hbdd : BddAbove (range x) :=
    ⟨1 / 2, by rintro _ ⟨n, rfl⟩; exact (iterate_mem_above hε h1 n).1.2.le⟩
  have hL := tendsto_atTop_ciSup hmono hbdd
  set L := ⨆ n, x n with hLdef
  have hLhalf : L ≤ 1 / 2 := ciSup_le (fun n => (iterate_mem_above hε h1 n).1.2.le)
  have hLge : ε ≤ L := le_ciSup hbdd 0
  have hshift : Tendsto (fun n => x (n + 1)) atTop (𝓝 L) := hL.comp (tendsto_add_atTop_nat 1)
  have hcomp : Tendsto (fun n => epsOut (x n)) atTop (𝓝 (epsOut L)) :=
    (continuous_epsOut.tendsto L).comp hL
  have hfix : epsOut L = L := by
    refine tendsto_nhds_unique hcomp ?_
    refine hshift.congr (fun n => ?_)
    simp only [hx]
    rw [Function.iterate_succ_apply']
  rcases hLhalf.lt_or_eq with hlt | heq
  · exfalso
    have hm : L ∈ Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [bkThreshold_mem_Ioo.1], hlt⟩
    have := (self_lt_epsOut_iff hm).2 (by linarith)
    linarith
  · rw [← heq]; exact hL

/-- At the threshold every round returns `ε*`. -/
theorem iterate_bkThreshold (n : ℕ) : epsOut^[n] bkThreshold = bkThreshold :=
  Function.iterate_fixed epsOut_bkThreshold n

/-- **Convergence dichotomy.** For `ε ∈ (0, 1/2)`, repeated rounds drive the error to `0`
iff `ε < ε*`. -/
theorem iterate_tendsto_zero_iff {ε : ℝ} (hε : ε ∈ Ioo (0 : ℝ) (1 / 2)) :
    Tendsto (fun n => epsOut^[n] ε) atTop (𝓝 0) ↔ ε < bkThreshold := by
  constructor
  · intro h
    by_contra hc
    rw [not_lt] at hc
    rcases hc.lt_or_eq with hlt | heq
    · have := tendsto_nhds_unique h (iterate_tendsto_half hlt hε.2)
      norm_num at this
    · subst heq
      have hconst : Tendsto (fun n => epsOut^[n] bkThreshold) atTop (𝓝 bkThreshold) := by
        simp only [iterate_bkThreshold]; exact tendsto_const_nhds
      have := tendsto_nhds_unique h hconst
      linarith [bkThreshold_mem_Ioo.1]
  · exact iterate_tendsto_zero hε.1

/-! ## Leading order: `35 ε³` -/

/-- **Leading order.** `epsOut ε / (35 ε³) → 1` as `ε → 0` (`ε ≠ 0`), where `35 ε³` is the
in-tree `qalgo_bk15to1OutputError`; the `35` is the number of weight-3 codewords. -/
theorem tendsto_epsOut_div_leadingOrder :
    Tendsto (fun ε => epsOut ε / qalgo_bk15to1OutputError ε) (𝓝[≠] 0) (𝓝 1) := by
  have hlim : Tendsto (fun ε => epsOutRatio ε / 35) (𝓝 (0 : ℝ)) (𝓝 1) := by
    have := (continuous_epsOutRatio.div_const 35).tendsto 0
    simpa [epsOutRatio_zero] using this
  refine (hlim.mono_left nhdsWithin_le_nhds).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have hε' : ε ≠ 0 := hε
  rw [epsOut_eq_cube_mul_ratio, qalgo_bk15to1OutputError]
  field_simp

/-! ## Against the benchmark node -/

theorem magicStateErrorRateThreshold_real :
    (magicStateErrorRateThreshold : ℝ) = 1415 / 10000 := by
  simp only [magicStateErrorRateThreshold]; push_cast; norm_num

/-- **The literal is `ε*` to four digits.** `|ε* − 0.1415| < 5×10⁻⁵`. -/
theorem bkThreshold_near_literal :
    |bkThreshold - (magicStateErrorRateThreshold : ℝ)| < 5 / 100000 := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc
  rw [magicStateErrorRateThreshold_real, abs_lt]
  constructor <;> linarith

/-- **The literal lies above `ε*`.** -/
theorem bkThreshold_lt_literal : bkThreshold < (magicStateErrorRateThreshold : ℝ) := by
  rw [magicStateErrorRateThreshold_real]
  linarith [bkThreshold_mem_Icc.2]

/-- **Size of the gap.** `0.1415 − ε* ∈ [1.97×10⁻⁵, 1.98×10⁻⁵]`. -/
theorem literal_sub_bkThreshold_mem :
    (magicStateErrorRateThreshold : ℝ) - bkThreshold ∈ Icc (197 / 10000000 : ℝ) (198 / 10000000) := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc_tight
  rw [magicStateErrorRateThreshold_real]
  constructor <;> linarith

/-- **At the literal, one round raises the error**: `epsOut 0.1415 > 0.1415`, by exact
rational evaluation of eq. (36). -/
theorem literal_does_not_distill :
    (magicStateErrorRateThreshold : ℝ) < epsOut (magicStateErrorRateThreshold : ℝ) := by
  rw [magicStateErrorRateThreshold_real]
  norm_num [epsOut]

/-- The fidelity threshold `1 − ε*` lies in `[0.8585197, 0.8585198]`. -/
theorem fidelityThreshold_mem :
    1 - bkThreshold ∈ Icc (8585197 / 10000000 : ℝ) (8585198 / 10000000) := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc_tight
  constructor <;> linarith

/-- The node's band edge `0.8585` lies strictly below the fidelity threshold `1 − ε*`. -/
theorem node_band_edge_lt_fidelityThreshold : (8585 / 10000 : ℝ) < 1 - bkThreshold := by
  linarith [bkThreshold_mem_Icc.2]

/-- The derived band `[1 − ε*, 1]` sits inside the node's band `[0.8585, 1]`. -/
theorem derived_band_subset_node_band :
    Icc (1 - bkThreshold) 1 ⊆
      TestablePrediction.theoreticalBound (alpha := MagicStateFidelityTest) := by
  change Icc (1 - bkThreshold) 1 ⊆ Icc ((8585 : ℝ) / 10000) 1
  exact Icc_subset_Icc node_band_edge_lt_fidelityThreshold.le le_rfl

/-- **The node record passes the derived band.** The node's recorded
`magic_state_input_fidelity` interval `0.95 ± 0.01` lies inside `[1 − ε*, 1]`. The record is
attributed to Ye 2023, but audit U62__empirical-008 found that the value, DOI and journal do
not match that paper, so this is a fact about the in-tree record, not about an experiment;
`ye2023_Htype_intervals_in_derived_band` compares the paper's own values. -/
theorem magic_state_input_fidelity_consistent_derived :
    magic_state_input_fidelity.consistentWith (Icc (1 - bkThreshold) 1) := by
  rw [Measurement.consistentWith_Icc_iff]
  have h1 := bkThreshold_mem_Icc.1
  constructor
  · simp only [magic_state_input_fidelity]
    push_cast
    linarith
  · simp only [magic_state_input_fidelity]
    norm_num

/-- At the 1σ lower edge of the node record (fidelity `0.94`, so `ε₁ = 0.06`), the exact map
lowers the error. Like the theorem above, this is about the in-tree record. -/
theorem worst_case_input_distills :
    epsOut (1 - ((magic_state_input_fidelity.value : ℝ) - magic_state_input_fidelity.uncertainty)) <
      1 - ((magic_state_input_fidelity.value : ℝ) - magic_state_input_fidelity.uncertainty) := by
  have h : 1 - ((magic_state_input_fidelity.value : ℝ) - magic_state_input_fidelity.uncertainty) =
      6 / 100 := by
    simp only [magic_state_input_fidelity]; push_cast; norm_num
  rw [h]
  have hmem : (6 / 100 : ℝ) ∈ Ioo (0 : ℝ) (1 / 2) := by constructor <;> norm_num
  exact (epsOut_lt_self_iff hmem).2 (by linarith [bkThreshold_mem_Icc.1])

/-! ## Against the values Ye et al. report

Ye et al., "Logical magic state preparation with fidelity beyond the distillation threshold
on a superconducting quantum processor", Phys. Rev. Lett. 131, 210603 (2023),
arXiv:2305.15972, report logical fidelities `0.8771 ± 0.0009` for `|A^{π/4}⟩_L`,
`0.9090 ± 0.0009` for `|H⟩_L` and `0.8890 ± 0.0010` for `|T⟩_L`, and quote the
distillation thresholds `0.859` (H-type) and `0.827` (T-type). These literals are typed
from the arXiv abstract (v2); nothing in the build checks them against the paper.
`|A^{π/4}⟩_L` and `|H⟩_L` are H-type states, the kind the 15-to-1 protocol distills;
`|T⟩_L` is T-type, governed by a different protocol, and is not compared here. Reading the
paper's "logical fidelity" as the overlap `1 − ε` is an interpretation, supported by the
thresholds it quotes (`0.859 ≈ 1 − 0.141`, `0.827 ≈ 1 − 0.173`). The node record
`magic_state_input_fidelity` (`0.95 ± 0.01`) is not these values; see the module header.
-/

/-- **Ye et al.'s quoted H-type threshold is `1 − ε*` to three digits:**
`|(1 − ε*) − 0.859| < 5×10⁻⁴`. -/
theorem ye2023_quoted_threshold_near : |(1 - bkThreshold) - 859 / 1000| < 5 / 10000 := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc
  rw [abs_lt]
  constructor <;> linarith

/-- **Control: the agreement is three digits, not four.** `|(1 − ε*) − 0.859| ≥ 4.8×10⁻⁴`, so
`0.859` is a three-digit rounding of `1 − ε*` and not a closer value. -/
theorem ye2023_quoted_threshold_not_four_digits :
    ¬ |(1 - bkThreshold) - 859 / 1000| < 48 / 100000 := by
  obtain ⟨h1, h2⟩ := bkThreshold_mem_Icc_tight
  rw [abs_lt, not_and_or, not_lt, not_lt]
  left
  linarith

/-- **The paper's two H-type intervals lie in the derived band.** `0.8771 ± 0.0009`
(`|A^{π/4}⟩_L`) and `0.9090 ± 0.0009` (`|H⟩_L`) both lie inside `[1 − ε*, 1]`; the lower one
clears the edge `1 − ε* ≈ 0.85852` by about `0.0177`. -/
theorem ye2023_Htype_intervals_in_derived_band :
    Icc ((8771 - 9) / 10000 : ℝ) ((8771 + 9) / 10000) ⊆ Icc (1 - bkThreshold) 1 ∧
      Icc ((9090 - 9) / 10000 : ℝ) ((9090 + 9) / 10000) ⊆ Icc (1 - bkThreshold) 1 := by
  obtain ⟨h1, _⟩ := bkThreshold_mem_Icc
  constructor <;> exact Icc_subset_Icc (by linarith) (by norm_num)

/-- **Every fidelity in the paper's two H-type intervals distills.** If `F` lies in
`0.8771 ± 0.0009` or in `0.9090 ± 0.0009`, then one round of the exact map lowers the error
`1 − F`. -/
theorem ye2023_Htype_intervals_distill {F : ℝ}
    (hF : F ∈ Icc ((8771 - 9) / 10000 : ℝ) ((8771 + 9) / 10000) ∪
      Icc ((9090 - 9) / 10000 : ℝ) ((9090 + 9) / 10000)) :
    epsOut (1 - F) < 1 - F := by
  have hT := bkThreshold_mem_Icc
  have hF' : (8771 - 9) / 10000 ≤ F ∧ F ≤ (9090 + 9) / 10000 := by
    rcases hF with ⟨ha, hb⟩ | ⟨ha, hb⟩ <;> constructor <;> linarith
  have hmem : 1 - F ∈ Ioo (0 : ℝ) (1 / 2) := by constructor <;> linarith [hF'.1, hF'.2]
  exact (epsOut_lt_self_iff hmem).2 (by linarith [hT.1, hF'.1])

/-- **Check: the node record's interval meets none of the paper's values.** Every fidelity in
the three intervals Ye et al. report lies outside the record's interval `[0.94, 0.96]`,
whose lower edge is above all three upper edges (`0.8780`, `0.9099`, `0.8900`). This is the
numerical half of audit finding U62__empirical-008, checked in the kernel. -/
theorem node_record_interval_misses_ye2023_values :
    ∀ F ∈ Icc ((8771 - 9) / 10000 : ℝ) ((8771 + 9) / 10000) ∪
        Icc ((9090 - 9) / 10000 : ℝ) ((9090 + 9) / 10000) ∪
        Icc ((8890 - 10) / 10000 : ℝ) ((8890 + 10) / 10000),
      F ∉ magic_state_input_fidelity.interval := by
  intro F hF hmem
  have hlo : ((magic_state_input_fidelity.value : ℝ) - magic_state_input_fidelity.uncertainty) ≤ F :=
    hmem.1
  have hrec : ((magic_state_input_fidelity.value : ℝ) - magic_state_input_fidelity.uncertainty) =
      94 / 100 := by
    simp only [magic_state_input_fidelity]; push_cast; norm_num
  rw [hrec] at hlo
  rcases hF with (⟨_, hb⟩ | ⟨_, hb⟩) | ⟨_, hb⟩ <;> linarith

/-! ## Negative controls: the leading-order map gives the wrong threshold -/

/-- The leading-order map `35ε³` has its fixed point at `1/√35`. -/
theorem leadingOrder_fixedPoint :
    qalgo_bk15to1OutputError (1 / Real.sqrt 35) = 1 / Real.sqrt 35 := by
  have hs : Real.sqrt 35 ^ 2 = 35 := Real.sq_sqrt (by norm_num)
  have hpos : 0 < Real.sqrt 35 := Real.sqrt_pos.2 (by norm_num)
  unfold qalgo_bk15to1OutputError
  field_simp
  linarith [hs]

/-- **Mutant 1 misses.** The leading-order fixed point `1/√35 ≈ 0.169` exceeds `ε*` by
more than `0.025`. -/
theorem bkThreshold_lt_leadingOrder_fixedPoint : bkThreshold + 1 / 40 < 1 / Real.sqrt 35 := by
  have hlt : Real.sqrt 35 < 6 := by
    rw [show (6 : ℝ) = Real.sqrt 36 by
      rw [show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have hpos : 0 < Real.sqrt 35 := Real.sqrt_pos.2 (by norm_num)
  have : (1 : ℝ) / 6 < 1 / Real.sqrt 35 := one_div_lt_one_div_of_lt hpos hlt
  linarith [bkThreshold_mem_Icc.2]

/-- At `ε = 0.15` the leading-order map says one round helps, the exact map says it hurts. -/
theorem leadingOrder_misjudges :
    qalgo_bk15to1OutputError (15 / 100) < 15 / 100 ∧ (15 / 100 : ℝ) < epsOut (15 / 100) := by
  constructor
  · norm_num [qalgo_bk15to1OutputError]
  · norm_num [epsOut]

/-- **Mutant 2 fails.** "One round helps iff `35ε³ < ε`" is false on `(0, 1/2)`. -/
theorem leadingOrder_criterion_false :
    ¬ ∀ ε ∈ Ioo (0 : ℝ) (1 / 2), (epsOut ε < ε ↔ qalgo_bk15to1OutputError ε < ε) := by
  intro h
  have h1 := (h (15 / 100) (by constructor <;> norm_num)).2 leadingOrder_misjudges.1
  linarith [leadingOrder_misjudges.2]

/-- **Mutant 3 fails: the range hypothesis is load-bearing.** Without `ε ∈ (0, 1/2)` the
criterion "one round helps iff `ε < ε*`" is false: at `ε = −0.1` (outside the physical
range) `ε < ε*` but `epsOut ε > ε`. -/
theorem epsOut_lt_self_iff_needs_range :
    ¬ ∀ ε : ℝ, (epsOut ε < ε ↔ ε < bkThreshold) := by
  intro h
  have hlt : (-1 / 10 : ℝ) < bkThreshold := by linarith [bkThreshold_mem_Icc.1]
  have h1 := (h (-1 / 10)).2 hlt
  have h2 : (-1 / 10 : ℝ) < epsOut (-1 / 10) := by norm_num [epsOut]
  linarith

/-! ## Inline checks -/

#check @epsOut_lt_iff
#check @epsOut_eq_code_ratio
#check existsUnique_fixedPoint
#check existsUnique_sextic_root
#check bkThreshold_mem_Icc
#check bkThreshold_mem_Icc_tight
#check bkThreshold_eq_cardanoEps
#check @iterate_tendsto_zero_iff
#check literal_does_not_distill

/-- Both ends of `[0, 1/2]` are fixed: a perfect input stays perfect, a fully mixed one
stays fully mixed. -/
example : epsOut 0 = 0 ∧ epsOut (1 / 2) = 1 / 2 := by
  constructor <;> norm_num [epsOut]

/-- At the node record's central value `ε = 0.05` one round gives `≈ 0.00514`, exactly this
rational. -/
example : epsOut (1 / 20) = 76663517905351 / 14914016300000000 := by
  norm_num [epsOut]

/-- The leading-order value at `ε = 0.05` is `0.004375`, below the exact `0.00514`. -/
example : qalgo_bk15to1OutputError (1 / 20) < epsOut (1 / 20) := by
  norm_num [qalgo_bk15to1OutputError, epsOut]

/-- A clean input is always accepted; a fully mixed one is accepted with probability `1/16`. -/
example : successProb 0 = 1 ∧ successProb (1 / 2) = 1 / 16 := by
  constructor <;> norm_num [successProb]

/-- The reduced cubic changes sign between `w = 2` and `w = 3`. -/
example : thresholdCubic 2 < 0 ∧ 0 < thresholdCubic 3 := by
  constructor <;> norm_num [thresholdCubic]

/-- One round at `ε = 0.1` helps and at `ε = 0.2` hurts, by the characterization. -/
example : epsOut (1 / 10) < 1 / 10 ∧ (1 / 5 : ℝ) < epsOut (1 / 5) := by
  have hT := bkThreshold_mem_Icc
  constructor
  · exact (epsOut_lt_self_iff (by constructor <;> norm_num)).2 (by linarith [hT.1])
  · exact (self_lt_epsOut_iff (by constructor <;> norm_num)).2 (by linarith [hT.2])

assert_pure_kernel hammingSyndrome_congr
assert_pure_kernel bitWeight_congr
assert_pure_kernel bitWeight_le
assert_pure_kernel xor_eq_iff
assert_pure_kernel swSet_succ_low
assert_pure_kernel swSet_succ_high
assert_pure_kernel countSW_eq_card
assert_pure_kernel hammingWeightCount_eq_countSW
assert_pure_kernel hammingWeightCount_values
assert_pure_kernel hammingWeightDistribution
assert_pure_kernel sum_hammingCode_by_weight
assert_pure_kernel sum_hammingCode_by_weight_explicit
assert_pure_kernel hammingCode_card
assert_pure_kernel successProb_eq_code_sum
assert_pure_kernel oddWeightMass_eq_code_sum
assert_pure_kernel successProb_eq_weightMass
assert_pure_kernel epsOut_eq_oddWeightMass_div
assert_pure_kernel epsOut_eq_code_ratio
assert_pure_kernel epsOut_sub_self
assert_pure_kernel epsOut_lt_iff
assert_pure_kernel thresholdSextic_eq_cube_mul
assert_pure_kernel thresholdCubic_strictMonoOn
assert_pure_kernel add_inv_strictAntiOn
assert_pure_kernel signFunction_strictMonoOn
assert_pure_kernel epsOut_lt_self_iff_sign
assert_pure_kernel self_lt_epsOut_iff_sign
assert_pure_kernel epsOut_eq_self_iff_sign
assert_pure_kernel exists_root_bracket
assert_pure_kernel exists_fixedPoint
assert_pure_kernel fixedPoint_unique
assert_pure_kernel existsUnique_fixedPoint
assert_pure_kernel bkThreshold
assert_pure_kernel eq_bkThreshold_of_fixedPoint
assert_pure_kernel bkThreshold_mem_of_sign_change
assert_pure_kernel bkThreshold_mem_Icc
assert_pure_kernel bkThreshold_mem_Icc_tight
assert_pure_kernel epsOut_lt_self_iff
assert_pure_kernel self_lt_epsOut_iff
assert_pure_kernel existsUnique_sextic_root
assert_pure_kernel thresholdRoot_mem_Icc
assert_pure_kernel cardanoSum_cubic
assert_pure_kernel thresholdCubic_cardanoW
assert_pure_kernel cardanoZ_add_inv
assert_pure_kernel thresholdRoot_eq_cardanoZ
assert_pure_kernel bkThreshold_eq_cardanoEps
assert_pure_kernel epsOut_pos
assert_pure_kernel epsOut_lt_half
assert_pure_kernel continuous_epsOut
assert_pure_kernel iterate_tendsto_zero
assert_pure_kernel iterate_tendsto_half
assert_pure_kernel iterate_tendsto_zero_iff
assert_pure_kernel tendsto_epsOut_div_leadingOrder
assert_pure_kernel bkThreshold_near_literal
assert_pure_kernel bkThreshold_lt_literal
assert_pure_kernel literal_sub_bkThreshold_mem
assert_pure_kernel literal_does_not_distill
assert_pure_kernel fidelityThreshold_mem
assert_pure_kernel node_band_edge_lt_fidelityThreshold
assert_pure_kernel derived_band_subset_node_band
assert_pure_kernel magic_state_input_fidelity_consistent_derived
assert_pure_kernel worst_case_input_distills
assert_pure_kernel leadingOrder_fixedPoint
assert_pure_kernel bkThreshold_lt_leadingOrder_fixedPoint
assert_pure_kernel leadingOrder_misjudges
assert_pure_kernel leadingOrder_criterion_false
assert_pure_kernel epsOut_lt_self_iff_needs_range
assert_pure_kernel ye2023_quoted_threshold_near
assert_pure_kernel ye2023_quoted_threshold_not_four_digits
assert_pure_kernel ye2023_Htype_intervals_in_derived_band
assert_pure_kernel ye2023_Htype_intervals_distill
assert_pure_kernel node_record_interval_misses_ye2023_values

-- Helper lemmas, guarded so that every theorem in the module carries a guard.
assert_pure_kernel bitWeight_mem_range
assert_pure_kernel bkThreshold_mem_Ioo
assert_pure_kernel cardanoZ_mem_Ioo
assert_pure_kernel continuous_epsOutRatio
assert_pure_kernel continuous_successProb
assert_pure_kernel cubeRoot_mul
assert_pure_kernel cubeRoot_nonneg
assert_pure_kernel cubeRoot_of_pow_three
assert_pure_kernel cubeRoot_pow_three
assert_pure_kernel epsOut_bkThreshold
assert_pure_kernel epsOut_denom_pos
assert_pure_kernel epsOut_eq_cube_mul_ratio
assert_pure_kernel epsOutRatio_zero
assert_pure_kernel epsOut_sub_self_eq_mul_sign
assert_pure_kernel iterate_bkThreshold
assert_pure_kernel iterate_mem_above
assert_pure_kernel iterate_mem_below
assert_pure_kernel magicStateErrorRateThreshold_real
assert_pure_kernel mem_Ioo_of_mem_bracket
assert_pure_kernel oddWeightMass_pos
assert_pure_kernel one_le_add_inv
assert_pure_kernel prefactor_pos
assert_pure_kernel seven_lt_cardanoSum
assert_pure_kernel sexticInEps_eq_zero_iff
assert_pure_kernel sexticInEps_hi
assert_pure_kernel sexticInEps_lo
assert_pure_kernel signFunction_bkThreshold
assert_pure_kernel sq_mem_Ioo
assert_pure_kernel successProb_pos
assert_pure_kernel thresholdSextic_eq_zero_iff
assert_pure_kernel two_lt_cardanoW

end PhysProof.MagicStateDistillation

/- @dashboard
id: source_coding
label: Noiseless Source-Coding Theorem
phase: 9
difficulty: hard
blocks:
blockedBy: shannon_entropy, cross_entropy_kl
domain: information_theory
witness_level: intended
desc: Shannon's noiseless source-coding theorem in bits — H ≤ L < H+1 — PLUS (s735, Part 2) the mismatched-code bracket H_b(p,q) ≤ L(p, code_q) < H_b(p,q)+1 that makes cross-entropy's operational definition a theorem, the wasted-bits identity D_KL/log 2 = H_b(p,q) − H_b(p), and the video's robot walk verified exactly (21/8 bits cross-entropy, 7/4 floor, 7/8 wasted). Achievability is constructive (Shannon code ℓᵢ = ⌈-log₂ pᵢ⌉, Kraft-admissible); the converse comes from the in-house discrete Gibbs inequality.
relevance: The keystone the 3Blue1Brown lessons build to. Part 1 — "entropy is the minimum bits per symbol; no code beats it." Part 2 — "cross-entropy is what the wrong code costs", now exact: coding p-data with the q-code lands within one bit of H_b(p,q), the per-symbol form of running a predictor as a compressor. Anchors §2 and §6 of the Compression-Is-Intelligence paper.
diffRationale: Hard. The Shannon-code Kraft-admissibility needs rpow/ceil manipulation ((1/2)^⌈-log₂ p⌉ ≤ p); the converse builds a sub-distribution from the code lengths and invokes klDivD_nonneg. Zero axioms, zero sorry.
ref: Shannon, Bell Syst. Tech. J. 27 (1948), §1.9 (noiseless coding theorem); 3Blue1Brown, "Reinventing Entropy" (2026)
url: https://en.wikipedia.org/wiki/Shannon%27s_source_coding_theorem
links:
  - Shannon's source coding theorem (Wikipedia) | https://en.wikipedia.org/wiki/Shannon%27s_source_coding_theorem | wiki
  - Shannon–Fano coding (Wikipedia) | https://en.wikipedia.org/wiki/Shannon%E2%80%93Fano_coding | wiki
  - Compression Is Intelligence, Compiled (paper) | https://physproof.thisness.us/compression-intelligence | paper
  - 3Blue1Brown, Reinventing Entropy (video, Part 1) | https://www.youtube.com/watch?v=l6DKRf-fAAM | video
  - 3Blue1Brown, But what is cross-entropy? (video, Part 2) | https://www.youtube.com/watch?v=GlYgs6v2YfU | video
  - Shannon 1948: A Mathematical Theory of Communication | https://doi.org/10.1002/j.1538-7305.1948.tb01338.x | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-08
-/

/- NARRATIVE
The keystone of the 3Blue1Brown lesson, proved in full: entropy is the limit of
compression. For a finite source p, the optimal expected code length in bits is
bracketed by the entropy, H ≤ L < H+1, and this module proves BOTH halves. The
achievability half (source_coding_theorem) is constructive: the Shannon code
ℓᵢ = ⌈-log₂ pᵢ⌉ is Kraft-admissible (∑ 2^(-ℓᵢ) ≤ 1, because (1/2)^⌈-log₂ p⌉ ≤ p)
and always lands within one bit of the entropy. The converse half
(entropy_le_expected_length) is the deeper "no encoding can beat this limit"
direction: the code lengths induce a sub-distribution qᵢ = 2^(-ℓᵢ)/Z, and then
L·log 2 = H(p) + D_KL(p‖q) - log Z, where both correction terms have the right sign
(D_KL ≥ 0 by the in-house Gibbs inequality, log Z ≤ 0 by Kraft). The proof reuses
the new discrete Gibbs (CrossEntropyKL.klDivD_nonneg); the Kraft budget
(kraftAdmissible) restates, for finite alphabets, the same ∑2^(-ℓ) ≤ 1 condition
as the project's existing KraftInequalityHolds (AlgorithmicProbability.lean) —
defined fresh here, no code shared — the classical-Shannon middle threading
It-from-Bit and the Solomonoff/Born-rule arc. It anchors §2 of "Compression Is
Intelligence, Compiled". Genuine, sorry-free, axiom-clean; the headline theorems
are assert_pure_kernel guarded.
-/

/- PLAIN
Imagine packing belongings into boxes whose sizes you choose: rare items get roomy boxes while frequent ones get snug ones (the tall and short bars), but your total box-space is capped. This file proves there is an exact **minimum** total that any honest packing needs — the green floor (the entropy H) — and gives a concrete recipe, the Shannon code, that always lands within one box of that ideal (the amber ceiling, one bit up), while proving no clever scheme can ever dip below the floor.
confidence: 80
breaks: the boxes-and-floor image shows the H ≤ L < H+1 sandwich and rare→long codewords, but hides that the budget is the Kraft sum ∑ 2^(-ℓ) ≤ 1, that lengths are ⌈-log₂ p⌉, and that L is a frequency-weighted average, not a literal box count.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="62" x2="50" y2="62" stroke="var(--text2)"/>
  <rect x="10" y="50" width="7" height="12" stroke="var(--text2)"/>
  <rect x="20" y="44" width="7" height="18" stroke="var(--text2)"/>
  <rect x="30" y="36" width="7" height="26" stroke="var(--text2)"/>
  <rect x="40" y="24" width="7" height="38" stroke="var(--text2)"/>
  <line x1="62" y1="20" x2="62" y2="64" stroke="var(--text2)"/>
  <line x1="57" y1="48" x2="73" y2="48" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="57" y1="32" x2="73" y2="32" stroke="var(--amber)"/>
  <circle cx="66" cy="42" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="77" y1="32" x2="77" y2="48" stroke="var(--amber)"/>
  <line x1="75" y1="32" x2="77" y2="32" stroke="var(--amber)"/>
  <line x1="75" y1="48" x2="77" y2="48" stroke="var(--amber)"/>
</svg>
-/

/-
# Shannon's noiseless source-coding theorem (in-house, bits)

The keystone of the 3Blue1Brown lesson: **entropy is the limit of
compression**.  For a finite source `p`, the optimal expected code length
(in bits) is bracketed by the entropy:

`H_bits(p) ≤ L < H_bits(p) + 1`.

## What is proved here (all genuine, sorry-free, axiom-free)
* `L`, `kraftAdmissible`, `shannonCode` — expected length, the Kraft
  budget `∑ 2^(-ℓᵢ) ≤ 1`, and the Shannon code `ℓᵢ = ⌈-log₂ pᵢ⌉`.
* `shannonCode_kraft_admissible` — the Shannon code is a real prefix-code
  budget (`(1/2)^⌈-log₂ pᵢ⌉ ≤ pᵢ`, so the lengths sum-bound to 1).
* `shannon_length_ge`, `shannon_length_lt` — the witness brackets:
  `H_bits ≤ L(shannonCode) < H_bits + 1`.
* `source_coding_theorem` — **achievability**: a Kraft-admissible code
  within one bit of the entropy exists (witness = the Shannon code).
* `entropy_le_expected_length` — **the converse / limit**: *no*
  Kraft-admissible code beats the entropy, via the discrete Gibbs
  inequality (`CrossEntropyKL.klDivD_nonneg`) on the code's induced
  sub-distribution.

The connection to the project's existing Kraft inequality
(`AlgorithmicInfo/AlgorithmicProbability.lean`, `KraftInequalityHolds`):
`kraftAdmissible` is its `Fintype` specialization — both assert the budget
`∑ 2^(-ℓ) ≤ 1` that a prefix-free code must respect.
-/

import PhysProof.Foundations.InformationTheory.ShannonEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.Order.Floor.Defs
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {α : Type*} [Fintype α]

/-- Expected code length (in bits) of a length assignment `ℓ : α → ℕ`. -/
noncomputable def L (d : FinDist α) (ℓ : α → ℕ) : ℝ := ∑ i, d.prob i * (ℓ i : ℝ)

/-- A length assignment is **Kraft-admissible** if its codeword-space
    budget does not overflow: `∑ (1/2)^(ℓ i) ≤ 1`.  (The `Fintype`
    specialization of `KraftInequalityHolds`.) -/
def kraftAdmissible (ℓ : α → ℕ) : Prop := (∑ i, (1 / 2 : ℝ) ^ (ℓ i)) ≤ 1

/-- The **Shannon code**: assign symbol `i` a length `⌈-log₂ pᵢ⌉` bits. -/
noncomputable def shannonCode (d : FinDist α) (i : α) : ℕ := ⌈- Real.logb 2 (d.prob i)⌉₊

/-- Bits-entropy as an explicit weighted sum of `-log₂ pᵢ`. -/
theorem Hb_eq_sum (d : FinDist α) :
    Hb d = ∑ i, d.prob i * (- Real.logb 2 (d.prob i)) := by
  unfold Hb H
  rw [Finset.sum_div]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Real.negMulLog, Real.logb]
  ring

/-- **The Shannon code is Kraft-admissible.**
    Key step: `(1/2)^⌈-log₂ pᵢ⌉ ≤ pᵢ`, so the budget sums to `≤ ∑ pᵢ = 1`. -/
theorem shannonCode_kraft_admissible (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    kraftAdmissible (shannonCode p) := by
  unfold kraftAdmissible
  have hterm : ∀ i, (1 / 2 : ℝ) ^ (shannonCode p i) ≤ p.prob i := by
    intro i
    have hhalf : (1 / 2 : ℝ) ^ (shannonCode p i) = (2 : ℝ) ^ (-(shannonCode p i : ℝ)) := by
      rw [Real.rpow_neg (by norm_num : (0 : ℝ) ≤ 2), Real.rpow_natCast, one_div, inv_pow]
    have hexp : (-(shannonCode p i : ℝ)) ≤ Real.logb 2 (p.prob i) := by
      simp only [shannonCode]
      linarith [Nat.le_ceil (-(Real.logb 2 (p.prob i)))]
    calc (1 / 2 : ℝ) ^ (shannonCode p i)
        = (2 : ℝ) ^ (-(shannonCode p i : ℝ)) := hhalf
      _ ≤ (2 : ℝ) ^ Real.logb 2 (p.prob i) :=
          Real.rpow_le_rpow_of_exponent_le (by norm_num) hexp
      _ = p.prob i := Real.rpow_logb (by norm_num) (by norm_num) (hp i)
  calc (∑ i, (1 / 2 : ℝ) ^ (shannonCode p i))
      ≤ ∑ i, p.prob i := Finset.sum_le_sum (fun i _ => hterm i)
    _ = 1 := p.sum_one

/-- **Lower bracket: `H_bits ≤ L(shannonCode)`** — the Shannon code never
    spends fewer than the entropy, since `⌈x⌉ ≥ x`. -/
theorem shannon_length_ge (p : FinDist α) : Hb p ≤ L p (shannonCode p) := by
  rw [Hb_eq_sum]
  unfold L
  refine Finset.sum_le_sum (fun i _ => ?_)
  refine mul_le_mul_of_nonneg_left ?_ (p.nonneg i)
  simp only [shannonCode]
  exact Nat.le_ceil _

/-- **Upper bracket: `L(shannonCode) < H_bits + 1`** — the Shannon code
    spends fewer than one extra bit per symbol, since `⌈x⌉ < x + 1`. -/
theorem shannon_length_lt (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    L p (shannonCode p) < Hb p + 1 := by
  haveI : Nonempty α := Fintype.card_pos_iff.mp p.card_pos
  have hne : (Finset.univ : Finset α).Nonempty := Finset.univ_nonempty
  rw [Hb_eq_sum]
  have hcombine : (∑ i, p.prob i * (- Real.logb 2 (p.prob i))) + 1
      = ∑ i, p.prob i * ((- Real.logb 2 (p.prob i)) + 1) := by
    have h : ∑ i, p.prob i * ((- Real.logb 2 (p.prob i)) + 1)
        = (∑ i, p.prob i * (- Real.logb 2 (p.prob i))) + ∑ i, p.prob i := by
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl (fun i _ => by ring)
    rw [h, p.sum_one]
  rw [hcombine]
  unfold L
  refine Finset.sum_lt_sum_of_nonempty hne (fun i _ => ?_)
  have hnn : (0 : ℝ) ≤ - Real.logb 2 (p.prob i) := by
    have := Real.logb_nonpos (by norm_num : (1 : ℝ) < 2) (le_of_lt (hp i)) (p.prob_le_one i)
    linarith
  have hceil : ((shannonCode p i : ℕ) : ℝ) < (- Real.logb 2 (p.prob i)) + 1 := by
    simp only [shannonCode]
    exact Nat.ceil_lt_add_one hnn
  exact mul_lt_mul_of_pos_left hceil (hp i)

/-- **Shannon's noiseless source-coding theorem — achievability.**
    A Kraft-admissible prefix code exists whose expected length is within
    one bit of the source entropy; the witness is the explicit Shannon
    code `ℓᵢ = ⌈-log₂ pᵢ⌉`.  (Non-vacuous: a concrete code, a genuine
    numeric sandwich.) -/
theorem source_coding_theorem (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧ Hb p ≤ L p ℓ ∧ L p ℓ < Hb p + 1 :=
  ⟨shannonCode p, shannonCode_kraft_admissible p hp,
    shannon_length_ge p, shannon_length_lt p hp⟩

/-- **The converse / compression limit: no Kraft-admissible code beats the
    entropy.**  `H_bits(p) ≤ L` for every admissible `ℓ`.

    Proof: the code lengths induce a sub-distribution `qᵢ = (1/2)^ℓᵢ / Z`
    (`Z = ∑ 2^(-ℓⱼ) ≤ 1`).  Then `L·log 2 = crossEntropy(p,q) − log Z`,
    and `crossEntropy(p,q) = H(p) + D_KL(p‖q)` with `D_KL ≥ 0` (the
    in-house Gibbs inequality) and `log Z ≤ 0` (Kraft), so `L·log 2 ≥ H(p)`. -/
theorem entropy_le_expected_length (p : FinDist α) (ℓ : α → ℕ)
    (hadm : kraftAdmissible ℓ) : Hb p ≤ L p ℓ := by
  haveI : Nonempty α := Fintype.card_pos_iff.mp p.card_pos
  set Z : ℝ := ∑ j, (1 / 2 : ℝ) ^ (ℓ j) with hZdef
  have hZpos : 0 < Z := Finset.sum_pos (fun j _ => by positivity) Finset.univ_nonempty
  have hZne : Z ≠ 0 := hZpos.ne'
  have hrpos : ∀ i, (0 : ℝ) < (1 / 2 : ℝ) ^ (ℓ i) := fun i => by positivity
  let q : FinDist α :=
    { prob := fun i => (1 / 2 : ℝ) ^ (ℓ i) / Z
      nonneg := fun i => by positivity
      sum_one := by rw [← Finset.sum_div]; exact div_self hZne }
  have hqval : ∀ i, q.prob i = (1 / 2 : ℝ) ^ (ℓ i) / Z := fun _ => rfl
  have hqpos : ∀ i, 0 < q.prob i := fun i => by rw [hqval]; positivity
  have hlog2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  -- Per-symbol identity assembling L·log2 = crossEntropy(p,q) − log Z.
  have hper : ∀ i ∈ (Finset.univ : Finset α),
      p.prob i * (ℓ i : ℝ) * Real.log 2
        = - (p.prob i * Real.log (q.prob i)) - p.prob i * Real.log Z := by
    intro i _
    rcases (p.nonneg i).eq_or_lt with hpi | hpi
    · rw [← hpi]; ring
    · have hlogq : Real.log (q.prob i)
          = Real.log ((1 / 2 : ℝ) ^ (ℓ i)) - Real.log Z := by
        rw [hqval, Real.log_div (hrpos i).ne' hZne]
      have hloghalf : Real.log ((1 / 2 : ℝ) ^ (ℓ i)) = -((ℓ i : ℝ) * Real.log 2) := by
        rw [Real.log_pow, one_div, Real.log_inv]; ring
      rw [hlogq, hloghalf]; ring
  have hkey : L p ℓ * Real.log 2 = crossEntropy p q - Real.log Z := by
    unfold L crossEntropy
    rw [Finset.sum_mul, ← Finset.sum_neg_distrib]
    have hlogZ_sum : Real.log Z = ∑ i, p.prob i * Real.log Z := by
      rw [← Finset.sum_mul, p.sum_one, one_mul]
    rw [hlogZ_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl hper
  -- Close with Gibbs (D_KL ≥ 0) and the Kraft bound (log Z ≤ 0).
  rw [crossEntropy_eq_H_add_kl p q hqpos] at hkey
  have hkl := klDivD_nonneg p q hqpos
  have hlogZle : Real.log Z ≤ 0 := Real.log_nonpos hZpos.le (by rw [hZdef]; exact hadm)
  show H p / Real.log 2 ≤ L p ℓ
  rw [div_le_iff₀ hlog2, hkey]
  linarith [hkl, hlogZle]

/-! ## Part 2 additions (session 735): the mismatched-code bracket

3Blue1Brown's *But what is cross-entropy?* (Part 2, 2026-07-16) DEFINES
cross-entropy operationally (05:41–08:08): keep the code optimized for the
old distribution `q`, feed it data from the new distribution `p`, and ask
"how inefficient exactly?" This section proves that reading is exact for
the Shannon code: the expected length of `q`'s code on `p`-data is bracketed
by the bits cross-entropy, `H_b(p,q) ≤ L < H_b(p,q) + 1`, and the code is a
genuine Kraft-admissible prefix budget. It is also the per-symbol form of
the video's "turn a predictor into a compressor" (29:10–29:51): a model `q`,
used as a code, pays the cross-entropy — so minimizing cross-entropy IS
minimizing the compressed size, symbol by symbol. (The video's stronger
sequence-level construction, arithmetic coding over whole messages, is
Part 3 material — an in-house build-queue target, not claimed here.) -/

/-- **Cross-entropy in bits**: `H_b(p,q) = H(p,q) / log 2`. -/
noncomputable def crossEntropyB (p q : FinDist α) : ℝ :=
  crossEntropy p q / Real.log 2

/-- Bits cross-entropy as the `p`-weighted sum of the `q`-code ideal
    lengths `-log₂ qᵢ` — the video's weighted-sum diagram, with widths `pᵢ`
    and heights `-log₂ qᵢ` (07:47–08:08). -/
theorem crossEntropyB_eq_sum (p q : FinDist α) :
    crossEntropyB p q = ∑ i, p.prob i * (- Real.logb 2 (q.prob i)) := by
  unfold crossEntropyB crossEntropy
  rw [neg_div, Finset.sum_div, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Real.logb]
  ring

/-- **Lower bracket, mismatched**: the `q`-optimized Shannon code on
    `p`-data never beats the cross-entropy, `H_b(p,q) ≤ L(p, code_q)` —
    `⌈x⌉ ≥ x` weighted by the nonnegative masses. -/
theorem mismatched_length_ge (p q : FinDist α) :
    crossEntropyB p q ≤ L p (shannonCode q) := by
  rw [crossEntropyB_eq_sum]
  unfold L
  refine Finset.sum_le_sum fun i _ => ?_
  refine mul_le_mul_of_nonneg_left ?_ (p.nonneg i)
  simp only [shannonCode]
  exact Nat.le_ceil _

/-- **Upper bracket, mismatched**: the `q`-optimized Shannon code on
    `p`-data wastes less than one bit over the cross-entropy,
    `L(p, code_q) < H_b(p,q) + 1` — `⌈x⌉ < x + 1` per symbol, made strict
    at a positive-mass symbol (`FinDist.exists_pos`). -/
theorem mismatched_length_lt (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    L p (shannonCode q) < crossEntropyB p q + 1 := by
  rw [crossEntropyB_eq_sum]
  have hcombine : (∑ i, p.prob i * (- Real.logb 2 (q.prob i))) + 1
      = ∑ i, p.prob i * ((- Real.logb 2 (q.prob i)) + 1) := by
    have h : ∑ i, p.prob i * ((- Real.logb 2 (q.prob i)) + 1)
        = (∑ i, p.prob i * (- Real.logb 2 (q.prob i))) + ∑ i, p.prob i := by
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl (fun i _ => by ring)
    rw [h, p.sum_one]
  rw [hcombine]
  unfold L
  have hnn : ∀ i, (0 : ℝ) ≤ - Real.logb 2 (q.prob i) := fun i => by
    have := Real.logb_nonpos (by norm_num : (1 : ℝ) < 2)
      (le_of_lt (hq i)) (q.prob_le_one i)
    linarith
  obtain ⟨j, hj⟩ := p.exists_pos
  refine Finset.sum_lt_sum (fun i _ => ?_) ⟨j, Finset.mem_univ j, ?_⟩
  · refine mul_le_mul_of_nonneg_left ?_ (p.nonneg i)
    simp only [shannonCode]
    exact le_of_lt (Nat.ceil_lt_add_one (hnn i))
  · refine mul_lt_mul_of_pos_left ?_ hj
    simp only [shannonCode]
    exact Nat.ceil_lt_add_one (hnn j)

/-- **The mismatched-code theorem — cross-entropy's operational meaning.**
    For any full-support model `q`, there is a genuine Kraft-admissible
    prefix code (the `q`-Shannon code) whose expected length on `p`-data is
    within one bit of the cross-entropy:

    `H_b(p,q) ≤ L < H_b(p,q) + 1`.

    Specializing `q := p` recovers `source_coding_theorem` (since
    `H_b(p,p) = H_b(p)`). This makes the video's DEFINITION of
    cross-entropy ("how well does a code optimized for one setting perform
    in a different setting?", 06:23) a theorem rather than a gloss, and is
    the per-symbol form of "a predictor can be run as a compressor". -/
theorem crossEntropy_coding_theorem (p q : FinDist α)
    (hq : ∀ i, 0 < q.prob i) :
    ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧
      crossEntropyB p q ≤ L p ℓ ∧ L p ℓ < crossEntropyB p q + 1 :=
  ⟨shannonCode q, shannonCode_kraft_admissible q hq,
    mismatched_length_ge p q, mismatched_length_lt p q hq⟩

/-- **KL divergence in bits is the wasted bits per symbol** (video
    31:57–32:17: "how many bits per symbol are you wasting by using a
    poorly optimized code"): `D_KL(p‖q)/log 2 = H_b(p,q) − H_b(p)`. -/
theorem klDivD_div_log_two (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    klDivD p q / Real.log 2 = crossEntropyB p q - Hb p := by
  unfold crossEntropyB Hb
  rw [klDivD_eq_crossEntropy_sub_H p q hq, sub_div]

/-! ### The robot walk, exactly (video 05:20–06:23 and 32:17)

The Part-2 setup: the mission changes so that (up, down, left, right) are
now sampled with probabilities `(1/8, 1/8, 1/4, 1/2)`, but the encoder
stays hard-coded for the old `(1/2, 1/4, 1/8, 1/8)`. The video computes
"an average of 2.625 bits per message"; the kernel here confirms
`H_b(new, old) = 21/8` exactly, with entropy floor `H_b(new) = 7/4` and
wasted bits `D_KL/log 2 = 7/8`. All dyadic, so the arithmetic is exact. -/

/-- The NEW mission distribution `(up, down, left, right) = (1/8, 1/8, 1/4, 1/2)`. -/
noncomputable def robotNew : FinDist (Fin 4) where
  prob := ![1/8, 1/8, 1/4, 1/2]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by
    rw [Fin.sum_univ_four]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons]
    norm_num

/-- The OLD distribution `(1/2, 1/4, 1/8, 1/8)` the hard-coded encoder was
    optimized for. -/
noncomputable def robotOld : FinDist (Fin 4) where
  prob := ![1/2, 1/4, 1/8, 1/8]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by
    rw [Fin.sum_univ_four]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons]
    norm_num

private lemma log_half : Real.log ((1 : ℝ) / 2) = -Real.log 2 := by
  rw [one_div, Real.log_inv]

private lemma log_quarter : Real.log ((1 : ℝ) / 4) = -(2 * Real.log 2) := by
  rw [one_div, Real.log_inv, show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
  push_cast; ring

private lemma log_eighth : Real.log ((1 : ℝ) / 8) = -(3 * Real.log 2) := by
  rw [one_div, Real.log_inv, show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]
  push_cast; ring

/-- The robot cross-entropy in nats: `H(new, old) = (21/8)·log 2`. -/
theorem robot_crossEntropy :
    crossEntropy robotNew robotOld = (21 / 8) * Real.log 2 := by
  unfold crossEntropy robotNew robotOld
  rw [Fin.sum_univ_four]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons]
  rw [log_half, log_quarter, log_eighth]
  ring

/-- **"An average of 2.625 bits per message"** (video 06:01–06:23), exact:
    `H_b(new, old) = 21/8`. -/
theorem robot_crossEntropyB : crossEntropyB robotNew robotOld = 21 / 8 := by
  unfold crossEntropyB
  rw [robot_crossEntropy, mul_div_assoc,
    div_self (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne', mul_one]

/-- The robot entropy in nats: `H(new) = (7/4)·log 2`. -/
theorem robot_H : H robotNew = (7 / 4) * Real.log 2 := by
  unfold H robotNew
  rw [Fin.sum_univ_four]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.cons_val_three, Matrix.head_cons, Matrix.tail_cons, Real.negMulLog]
  rw [log_half, log_quarter, log_eighth]
  ring

/-- The optimal floor for the new mission is `7/4` bits per symbol. -/
theorem robot_Hb : Hb robotNew = 7 / 4 := by
  unfold Hb
  rw [robot_H, mul_div_assoc,
    div_self (Real.log_pos (by norm_num : (1 : ℝ) < 2)).ne', mul_one]

/-- **The robot's wasted bits are exactly `7/8` per symbol** (video 32:17:
    "that difference gives you the KL divergence between the two
    distributions ... telling you how wasteful you are"):
    `2.625 - 1.75 = 0.875`. -/
theorem robot_wasted_bits :
    klDivD robotNew robotOld / Real.log 2 = 7 / 8 := by
  have hq : ∀ i, 0 < robotOld.prob i := by
    intro i; fin_cases i <;> norm_num [robotOld]
  rw [klDivD_div_log_two robotNew robotOld hq, robot_crossEntropyB, robot_Hb]
  norm_num

/-! ### Inline tests (CLAUDE.md principle 6) -/

example (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    ∃ ℓ : α → ℕ, Hb p ≤ L p ℓ ∧ L p ℓ < Hb p + 1 := by
  obtain ⟨ℓ, _, h1, h2⟩ := source_coding_theorem p hp
  exact ⟨ℓ, h1, h2⟩

-- The mismatched bracket instantiates on the robot pair: the old code on the
-- new mission is admissible and lands in [21/8, 21/8 + 1).
example : ∃ ℓ : Fin 4 → ℕ, kraftAdmissible ℓ ∧
    (21 / 8 : ℝ) ≤ L robotNew ℓ ∧ L robotNew ℓ < 21 / 8 + 1 := by
  have hq : ∀ i, 0 < robotOld.prob i := by
    intro i; fin_cases i <;> norm_num [robotOld]
  simpa [robot_crossEntropyB] using
    crossEntropy_coding_theorem robotNew robotOld hq

#check @source_coding_theorem
#check @shannonCode_kraft_admissible
#check @crossEntropy_coding_theorem
#check @robot_wasted_bits

/-! ### Honesty guards — genuine, sorry-free, axiom-free. -/

assert_no_sorry shannonCode_kraft_admissible
assert_no_sorry shannon_length_ge
assert_no_sorry shannon_length_lt
assert_no_sorry source_coding_theorem
assert_no_sorry entropy_le_expected_length

-- Part 2 layer (session 735)
assert_no_sorry crossEntropyB_eq_sum
assert_no_sorry mismatched_length_ge
assert_no_sorry mismatched_length_lt
assert_no_sorry crossEntropy_coding_theorem
assert_no_sorry klDivD_div_log_two
assert_no_sorry robot_crossEntropyB
assert_no_sorry robot_Hb
assert_no_sorry robot_wasted_bits

assert_pure_kernel shannonCode_kraft_admissible
assert_pure_kernel source_coding_theorem
assert_pure_kernel entropy_le_expected_length
assert_pure_kernel crossEntropy_coding_theorem
assert_pure_kernel robot_crossEntropyB
assert_pure_kernel robot_wasted_bits

end PhysProof.InformationTheory

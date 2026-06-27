/- @dashboard
id: cross_entropy_kl
label: Cross-Entropy & KL Divergence
phase: 9
difficulty: medium
blocks: source_coding
blockedBy: shannon_entropy
domain: information_theory
witness_level: intended
desc: Discrete cross-entropy H(p,q) and KL divergence D_KL(p‖q), with the Gibbs inequality D_KL ≥ 0 (hence H(p) ≤ H(p,q)) proved from Real.log_le_sub_one_of_pos. Mathlib's KL is measure-theoretic only — this is the finite/Fintype layer, built fresh.
relevance: The mathematical heart of "the LLM pre-training loss is cross-entropy, and its floor is the true entropy." Gibbs (D_KL ≥ 0) is what makes cross-entropy ≥ entropy, with equality when the model matches the data (crossEntropy_self; converse classical). Anchors §3 of the Compression-Is-Intelligence paper.
diffRationale: Medium. The Gibbs core is the standard log x ≤ x-1 argument summed over the alphabet (≈25 lines), handling the p=0 support edge cleanly. Zero axioms, zero sorry.
ref: Cover & Thomas, Elements of Information Theory (2006); Gibbs' inequality; 3Blue1Brown, "Reinventing Entropy" (2026)
url: https://en.wikipedia.org/wiki/Gibbs%27_inequality
links:
  - Gibbs' inequality (Wikipedia) | https://en.wikipedia.org/wiki/Gibbs%27_inequality | wiki
  - Kullback–Leibler divergence (Wikipedia) | https://en.wikipedia.org/wiki/Kullback%E2%80%93Leibler_divergence | wiki
  - Compression Is Intelligence, Compiled (paper) | https://physproof.thisness.us/compression-intelligence | paper
  - 3Blue1Brown, Reinventing Entropy (video) | https://www.youtube.com/watch?v=l6DKRf-fAAM | video
  - Kullback & Leibler 1951: On Information and Sufficiency | https://doi.org/10.1214/aoms/1177729694 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-06-08
-/

/- NARRATIVE
The mathematical heart of "the LLM pre-training loss is cross-entropy, and its
floor is the true entropy." This module defines discrete cross-entropy
H(p,q) = -Σ pᵢ log qᵢ and the Kullback–Leibler divergence D_KL(p‖q) = Σ pᵢ log(pᵢ/qᵢ)
over finite distributions, and proves the Gibbs inequality D_KL ≥ 0. A notable
build choice: Mathlib's KullbackLeibler is measure-theoretic only (klDiv via
Radon–Nikodym derivatives), with no discrete Fintype sum and no discrete Gibbs —
so the finite layer is built fresh on the elementary bound log x ≤ x - 1
(Real.log_le_sub_one_of_pos), applied pointwise and summed over the alphabet,
handling the zero-probability support edge cleanly. The consequences are the
decomposition H(p,q) = H(p) + D_KL(p‖q) and gibbs_inequality H(p) ≤ H(p,q), with
equality when the model matches the source (the converse is classical, not
formalized). This is what makes
cross-entropy bottom out at the entropy: a model minimising next-token
cross-entropy is driving D_KL toward zero against an irreducible floor H(p). It
anchors §3 of "Compression Is Intelligence, Compiled". The genuine theorems are
assert_pure_kernel guarded; the honest precondition (q has full support) is a real
hypothesis, not a smuggled conclusion.
-/

/- PLAIN
Imagine packing your luggage using a sizing guide written for *someone else's* wardrobe — you always waste some space, and you waste the least only when the guide happens to match your own clothes. This file proves exactly that for **information**: the bits you must spend to describe real data split into a fixed floor (the data's own true unpredictability, the entropy) plus a waste stacked on top that is **never negative** and collapses to zero only when your predictive model matches the data. Describing real data with a slightly-wrong model always costs at least that floor.
confidence: 82
breaks: The two-bar floor-plus-waste split faithfully shows H(p,q)=H(p)+D_KL with D_KL≥0, but not the logarithmic, summed-per-symbol structure that produces those quantities.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="68" x2="66" y2="68" stroke="var(--text2)"/>
  <line x1="14" y1="40" x2="62" y2="40" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <rect x="18" y="40" width="12" height="28" fill="var(--green)" stroke="var(--green)"/>
  <rect x="50" y="40" width="12" height="28" fill="var(--green)" stroke="var(--green)"/>
  <rect x="50" y="24" width="12" height="16" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="68" y1="24" x2="68" y2="40" stroke="var(--amber)"/>
  <line x1="65" y1="24" x2="71" y2="24" stroke="var(--amber)"/>
  <line x1="65" y1="40" x2="71" y2="40" stroke="var(--amber)"/>
</svg>
-/

/-
# Cross-entropy and KL divergence (in-house, discrete)

Mathlib's `InformationTheory.KullbackLeibler` is measure-theoretic
(`klDiv μ ν` via Radon–Nikodym derivatives); there is no finite
`Fintype`-sum discrete KL and no discrete Gibbs inequality.  This module
builds the finite layer fresh on the elementary inequality
`Real.log x ≤ x - 1` (`Real.log_le_sub_one_of_pos`).

* `crossEntropy p q = -∑ pᵢ log qᵢ` — the cost (nats) of coding source `p`
  with a code optimal for `q`.
* `klDivD p q = ∑ pᵢ log (pᵢ / qᵢ)` — the discrete Kullback–Leibler divergence.
* `klDivD_nonneg` — **Gibbs' inequality** `0 ≤ D_KL(p‖q)`.
* `crossEntropy_eq_H_add_kl` — `H(p,q) = H(p) + D_KL(p‖q)`.
* `gibbs_inequality` — `H(p) ≤ H(p,q)`, equality morally iff `p = q`.

All theorems take a genuine full-support hypothesis on `q`
(`∀ i, 0 < q.prob i`) — without it `log qᵢ` is `log 0 = 0` junk and the
identities are false.  This is an honest precondition, not a smuggled
conclusion.
-/

import PhysProof.Foundations.InformationTheory.ShannonEntropy
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {α : Type*} [Fintype α]

/-- **Cross-entropy** (nats): `H(p,q) = -∑ pᵢ log qᵢ`. -/
noncomputable def crossEntropy (p q : FinDist α) : ℝ :=
  - ∑ i, p.prob i * Real.log (q.prob i)

/-- **Discrete Kullback–Leibler divergence**: `D_KL(p‖q) = ∑ pᵢ log (pᵢ/qᵢ)`.
    (In-house; distinct from Mathlib's measure-theoretic `klDiv`.) -/
noncomputable def klDivD (p q : FinDist α) : ℝ :=
  ∑ i, p.prob i * Real.log (p.prob i / q.prob i)

/-- **Gibbs' inequality: `0 ≤ D_KL(p‖q)`** for a full-support `q`.

    Per-symbol, `pᵢ - qᵢ ≤ pᵢ log (pᵢ/qᵢ)` (from `log x ≤ x - 1` applied to
    `qᵢ/pᵢ`, flipped via `log (qᵢ/pᵢ) = -log (pᵢ/qᵢ)`); summing gives
    `0 = ∑ (pᵢ - qᵢ) ≤ ∑ pᵢ log (pᵢ/qᵢ) = D_KL`. -/
theorem klDivD_nonneg (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    0 ≤ klDivD p q := by
  have key : ∀ i ∈ (Finset.univ : Finset α),
      p.prob i - q.prob i ≤ p.prob i * Real.log (p.prob i / q.prob i) := by
    intro i _
    rcases (p.nonneg i).eq_or_lt with hpi | hpi
    · -- p.prob i = 0:  -qᵢ ≤ 0
      rw [← hpi]; simp only [zero_sub, zero_mul]
      linarith [(hq i).le]
    · have hpne : p.prob i ≠ 0 := hpi.ne'
      have hqne : q.prob i ≠ 0 := (hq i).ne'
      have hlog := Real.log_le_sub_one_of_pos (div_pos (hq i) hpi)
      have hflip : Real.log (q.prob i / p.prob i)
          = - Real.log (p.prob i / q.prob i) := by
        rw [Real.log_div hqne hpne, Real.log_div hpne hqne]; ring
      have hcancel : p.prob i * (q.prob i / p.prob i) = q.prob i := by
        rw [← mul_div_assoc, mul_div_cancel_left₀ _ hpne]
      rw [hflip] at hlog
      have hmul := mul_le_mul_of_nonneg_left hlog hpi.le
      nlinarith [hmul, hcancel]
  calc (0 : ℝ) = ∑ i, (p.prob i - q.prob i) := by
              rw [Finset.sum_sub_distrib, p.sum_one, q.sum_one]; norm_num
    _ ≤ ∑ i, p.prob i * Real.log (p.prob i / q.prob i) := Finset.sum_le_sum key
    _ = klDivD p q := rfl

/-- **`H(p,q) = H(p) + D_KL(p‖q)`** — cross-entropy decomposes into the
    source entropy plus the divergence of the model from the source. -/
theorem crossEntropy_eq_H_add_kl (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    crossEntropy p q = H p + klDivD p q := by
  have hterm : ∀ i ∈ (Finset.univ : Finset α),
      - (p.prob i * Real.log (q.prob i))
        = Real.negMulLog (p.prob i) + p.prob i * Real.log (p.prob i / q.prob i) := by
    intro i _
    rcases (p.nonneg i).eq_or_lt with hpi | hpi
    · rw [← hpi]; simp [Real.negMulLog]
    · have hpne : p.prob i ≠ 0 := hpi.ne'
      have hqne : q.prob i ≠ 0 := (hq i).ne'
      rw [Real.negMulLog, Real.log_div hpne hqne]; ring
  unfold crossEntropy H klDivD
  rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
  exact Finset.sum_congr rfl hterm

/-- **Gibbs' inequality, entropy form: `H(p) ≤ H(p,q)`.**
    Coding the source `p` with any model `q` costs at least the source's
    own entropy; the slack is exactly `D_KL(p‖q) ≥ 0`. -/
theorem gibbs_inequality (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) :
    H p ≤ crossEntropy p q := by
  rw [crossEntropy_eq_H_add_kl p q hq]
  linarith [klDivD_nonneg p q hq]

/-- **Self cross-entropy is entropy**: `H(p,p) = H(p)` (full-support `p`). -/
theorem crossEntropy_self (p : FinDist α) (hp : ∀ i, 0 < p.prob i) :
    crossEntropy p p = H p := by
  rw [crossEntropy_eq_H_add_kl p p hp]
  have : klDivD p p = 0 := by
    unfold klDivD
    refine Finset.sum_eq_zero (fun i _ => ?_)
    rw [div_self (hp i).ne', Real.log_one, mul_zero]
  rw [this, add_zero]

/-! ### Inline tests (CLAUDE.md principle 6) -/

example (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : H p ≤ crossEntropy p q :=
  gibbs_inequality p q hq

#check @klDivD_nonneg
#check @crossEntropy_eq_H_add_kl

/-! ### Honesty guards — genuine, sorry-free, axiom-free core. -/

assert_no_sorry klDivD_nonneg
assert_no_sorry crossEntropy_eq_H_add_kl
assert_no_sorry gibbs_inequality
assert_no_sorry crossEntropy_self

assert_pure_kernel klDivD_nonneg
assert_pure_kernel crossEntropy_eq_H_add_kl
assert_pure_kernel gibbs_inequality

end PhysProof.InformationTheory

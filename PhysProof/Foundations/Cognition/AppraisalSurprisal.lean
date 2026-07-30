/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: sigma_appraisal_surprisal
label: Appraisal as unexpectedness: the Shannon clause and Sigma's own measure
phase: 10
difficulty: medium
blocks:
blockedBy: cmc_awareness_bridge
desc: The CMCB emotion program's expectedness appraisal, kernel-checked in two honestly separated clauses. Shannon clause: appraisal-as-surprisal re-clothes the in-house H_eq_expected_surprisal at the appraisal interface (expected appraisal IS entropy; zero at certainty; antitone in probability). Sigma clause: the architecture's DOCUMENTED apparatus is distribution comparison, not -log p — the Bhattacharyya coefficient and squared Hellinger distance, with their kernel facts proved in-house (self-similarity 1, bounds via discrete Cauchy-Schwarz, zero self-surprise).
relevance: Larue et al. name expectedness as an appraisal dimension of the Common Model's emotion program; Rosenbloom-Gratch-Ustun implement appraisal in Sigma with the Hellinger distance as the difference measure and the Bhattacharyya coefficient replacing the dot product for desirability. This module proves the mathematics both accounts stand on, over the same FinDist vocabulary as the in-house Shannon subtree — and its scope notes say exactly which formula belongs to whom: the -log p clause is Shannon's account of unexpectedness (Tribus's surprisal), NOT attributed to Sigma; Sigma's clause is the BC/Hellinger pair its papers document.
diffRationale: The Shannon clause is a re-clothing of proved theorems (H_eq_expected_surprisal; log monotonicity). The Sigma clause's one real inequality is BC <= 1 by discrete Cauchy-Schwarz (Finset.sum_mul_sq_le_sq_mul_sq with sqrt weights); BC(p,p)=1 telescopes through sqrt_mul_self and sum_one. Probed to completion in a throwaway file before integration (pexp-763 discipline). Zero axioms, zero sorrys.
ref: PhysProof/Foundations/InformationTheory/ShannonEntropy.lean, PhysProof/Foundations/Cognition/AwarenessBridge.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Larue, West, Rosenbloom, Dancy, Samsonovich, Petters & Juvina, Emotion in the Common Model of Cognition, Proc. ICCM / BICA (2018) | https://doi.org/10.1016/j.procs.2018.11.109 | paper
  - Rosenbloom, Gratch & Ustun, Towards Emotion in Sigma: From Appraisal to Attention, AGI 2015, LNCS 9205 | https://doi.org/10.1007/978-3-319-21365-1_15 | paper
  - Bhattacharyya, On a measure of divergence between two statistical populations, Bull. Calcutta Math. Soc. 35 (1943) | https://www.jstor.org/stable/25047882 | paper
  - Tribus, Thermostatics and Thermodynamics (surprisal), Van Nostrand (1961) | https://archive.org/details/thermostaticsthe0000trib | source
---
# Appraisal as unexpectedness — two clauses, honestly separated

The Common Model's emotion program names *expectedness* as an appraisal
dimension. Two mathematical accounts of its inverse (surprise) exist side by
side: Shannon's surprisal `−log p`, and Sigma's implemented distribution
comparison (Hellinger / Bhattacharyya). This module proves both clauses over
the in-house `FinDist` vocabulary and never conflates them.
-/

/- PLAIN
How surprised should a mind be? Two rulers, both proved here. The first
scores a single outcome: rare things score high, certainties score zero, and
your AVERAGE surprise across all outcomes is exactly the **entropy** ruler
the compression paper already built. The second — the one the Sigma
architecture actually ships — compares two whole expectation-maps at once:
overlap 1 means your prediction matched perfectly (no surprise), and the
overlap can never exceed 1, by the same inequality that says a shadow is
never longer than the stick and the sun-angle allow.
confidence: 80
breaks: the shadow image gestures at Cauchy-Schwarz but carries none of its
content; and "expectation-maps" hides that both rulers live on finite
probability distributions, while a mind's real predictions are neither
finite nor cleanly distributional.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 30 C 18 14, 30 14, 38 30" stroke="var(--green)"/>
  <path d="M22 30 C 30 18, 42 18, 50 30" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <rect x="10" y="34" width="40" height="8" fill="var(--green)" opacity="0.2" stroke="none"/>
  <text x="54" y="24" font-size="7" fill="var(--text2)" stroke="none">overlap</text>
  <text x="54" y="33" font-size="7" fill="var(--green)" stroke="none">BC = 1 iff</text>
  <text x="54" y="42" font-size="7" fill="var(--green)" stroke="none">same map</text>
  <line x1="10" y1="56" x2="70" y2="56" stroke="var(--text3)"/>
  <path d="M12 54 C 30 40, 52 40, 68 54" stroke="var(--text2)"/>
  <text x="12" y="68" font-size="7" fill="var(--text2)" stroke="none">-log p: rare = loud</text>
  <text x="12" y="77" font-size="7" fill="var(--green)" stroke="none">mean = entropy, proved</text>
</svg>
-/

import PhysProof.Foundations.InformationTheory.ShannonEntropy

namespace PhysProof

namespace Cognition

open PhysProof.InformationTheory

variable {α : Type*} [Fintype α]

/-! ### Clause 1 — the Shannon account, at the appraisal interface

Standard information theory (Tribus's *surprisal*), re-clothed where the
CMCB emotion program can read it. NOT attributed to Sigma: these are the
facts the `−log p` account provides, whoever adopts it. -/

/-- **Expected appraisal is entropy.** If unexpectedness is scored as
surprisal, the mean score across outcomes is exactly `H` — the in-house
`H_eq_expected_surprisal`, read in the appraisal direction. -/
theorem expected_appraisal_eq_entropy (d : FinDist α) :
    ∑ i, d.prob i * infoContent d i = H d :=
  (H_eq_expected_surprisal d).symm

/-- **Certainty is unsurprising**: an outcome carrying full mass has zero
surprisal. -/
theorem appraisal_zero_at_certainty (d : FinDist α) {i : α}
    (hi : d.prob i = 1) : infoContent d i = 0 := by
  unfold infoContent
  rw [hi, Real.log_one, neg_zero]

/-- **Rarer is louder**: surprisal is antitone in probability (on positive
mass). The monotone knob the appraisal dimension needs. -/
theorem appraisal_antitone (d e : FinDist α) {i j : α}
    (hp : 0 < d.prob i) (hpq : d.prob i ≤ e.prob j) :
    infoContent e j ≤ infoContent d i := by
  unfold infoContent
  exact neg_le_neg (Real.log_le_log hp hpq)

/-! ### Clause 2 — Sigma's documented apparatus

Rosenbloom–Gratch–Ustun (AGI 2015): appraisal in Sigma compares whole
distributions — the Hellinger distance as the difference measure, the
Bhattacharyya coefficient replacing the dot product. These are the kernel
facts that apparatus stands on. -/

/-- The **Bhattacharyya coefficient**: the overlap `∑ √(pᵢ qᵢ)` of two
finite distributions. -/
noncomputable def bhattacharyya (p q : FinDist α) : ℝ :=
  ∑ i, Real.sqrt (p.prob i * q.prob i)

/-- **Perfect prediction has overlap 1**: `BC(p, p) = 1`. -/
theorem bhattacharyya_self (p : FinDist α) : bhattacharyya p p = 1 := by
  unfold bhattacharyya
  have h : ∀ i, Real.sqrt (p.prob i * p.prob i) = p.prob i := fun i =>
    Real.sqrt_mul_self (p.nonneg i)
  simp only [h]
  exact p.sum_one

/-- The overlap is nonnegative. -/
theorem bhattacharyya_nonneg (p q : FinDist α) : 0 ≤ bhattacharyya p q :=
  Finset.sum_nonneg fun _i _ => Real.sqrt_nonneg _

/-- **The overlap never exceeds 1** — discrete Cauchy–Schwarz with square-root
weights: `(∑ √pᵢ √qᵢ)² ≤ (∑ pᵢ)(∑ qᵢ) = 1`. -/
theorem bhattacharyya_le_one (p q : FinDist α) : bhattacharyya p q ≤ 1 := by
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun i => Real.sqrt (p.prob i)) (fun i => Real.sqrt (q.prob i))
  have hsq : ∀ i, Real.sqrt (p.prob i) * Real.sqrt (q.prob i)
      = Real.sqrt (p.prob i * q.prob i) := fun i =>
    (Real.sqrt_mul (p.nonneg i) _).symm
  have hp2 : ∑ i, Real.sqrt (p.prob i) ^ 2 = 1 := by
    have h : ∀ i, Real.sqrt (p.prob i) ^ 2 = p.prob i := fun i =>
      Real.sq_sqrt (p.nonneg i)
    simp only [h]; exact p.sum_one
  have hq2 : ∑ i, Real.sqrt (q.prob i) ^ 2 = 1 := by
    have h : ∀ i, Real.sqrt (q.prob i) ^ 2 = q.prob i := fun i =>
      Real.sq_sqrt (q.nonneg i)
    simp only [h]; exact q.sum_one
  rw [hp2, hq2] at hcs
  simp only [hsq] at hcs
  have hbc := bhattacharyya_nonneg p q
  unfold bhattacharyya at hbc ⊢
  nlinarith [hcs, hbc]

/-- **Sigma's difference measure**: the squared Hellinger distance
`H²(p, q) = 1 − BC(p, q)` — the surprise scale the AGI-2015 implementation
reads. -/
noncomputable def hellingerSq (p q : FinDist α) : ℝ :=
  1 - bhattacharyya p q

/-- **Zero surprise at a perfect prediction**: `H²(p, p) = 0`. -/
theorem hellingerSq_self (p : FinDist α) : hellingerSq p p = 0 := by
  unfold hellingerSq
  rw [bhattacharyya_self]
  ring

/-- The surprise scale is bounded: `0 ≤ H²(p, q) ≤ 1`. -/
theorem hellingerSq_mem_Icc (p q : FinDist α) :
    hellingerSq p q ∈ Set.Icc (0 : ℝ) 1 := by
  unfold hellingerSq
  constructor
  · linarith [bhattacharyya_le_one p q]
  · linarith [bhattacharyya_nonneg p q]

/-! ### Inline probes (CLAUDE.md core principle 6) -/

section Probes

-- Expected appraisal is entropy, at any distribution.
example (d : FinDist α) : ∑ i, d.prob i * infoContent d i = H d :=
  expected_appraisal_eq_entropy d

-- Perfect prediction: overlap one, surprise zero.
example (p : FinDist α) : bhattacharyya p p = 1 ∧ hellingerSq p p = 0 :=
  ⟨bhattacharyya_self p, hellingerSq_self p⟩

end Probes

end Cognition

end PhysProof

/-! ## Certificates -/

assert_no_sorry PhysProof.Cognition.expected_appraisal_eq_entropy
assert_no_sorry PhysProof.Cognition.appraisal_zero_at_certainty
assert_no_sorry PhysProof.Cognition.appraisal_antitone
assert_no_sorry PhysProof.Cognition.bhattacharyya_self
assert_no_sorry PhysProof.Cognition.bhattacharyya_le_one
assert_no_sorry PhysProof.Cognition.hellingerSq_self
assert_no_sorry PhysProof.Cognition.hellingerSq_mem_Icc

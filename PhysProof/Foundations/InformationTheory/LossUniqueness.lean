/- @dashboard
id: loss_uniqueness
label: Only Logarithms (Forced Loss)
phase: 9
difficulty: hard
blocks:
blockedBy: cross_entropy_kl
domain: information_theory
witness_level: intended
desc: The "what makes this loss function best?" chapter of 3Blue1Brown's Part 2 (20:38-26:13), kernel-checked. If a differentiable per-example loss F makes matching-the-data stationary-optimal against every two-coordinate reallocation (the video's Lagrange-multiplier scene), then F(x) = c·log x + d on (0,1) — loss_forced_to_log. Strict monotonicity ("punish low probabilities") forces c < 0, so F IS the negative log up to positive scale and shift — loss_forced_to_neg_log. Converse included (negLog_chordMinAtTruth, via log t ≤ t−1), so the characterization is exact, and expected_loss_eq_crossEntropy lands the forced form back on the cross-entropy formula.
relevance: Closes the loop on WHY cross-entropy trains language models. The video's claim "your hand is forced ... you actually have to use the negative log" (25:36) is now a two-direction theorem, not a plausibility argument. Combined with CrossEntropyKL's s735 equality case, the story is complete - only -a·log q + d makes truth the unique optimum, and under that form the per-context expected loss IS an affine image of cross-entropy.
diffRationale: Hard. The forward direction extracts stationarity from IsLocalMin via HasDerivAt chord compositions (comp_const_add/comp_const_sub), propagates x·F'(x) = const through a third-coordinate pivot z = min(1-x,1-y)/2, and integrates F' = c/x by the MVT constancy theorem on the convex Ioo. Zero axioms, zero sorry.
ref: 3Blue1Brown, "But what is cross-entropy?" (2026), 20:38-26:13; Good (1952), Rational Decisions (the log score); Cover & Thomas (2006)
url: https://physproof.thisness.us/compression-intelligence
links:
  - Compression Is Intelligence, Compiled (paper) | https://physproof.thisness.us/compression-intelligence | paper
  - 3Blue1Brown, But what is cross-entropy? (video, Part 2) | https://www.youtube.com/watch?v=GlYgs6v2YfU | video
  - Scoring rule (Wikipedia) | https://en.wikipedia.org/wiki/Scoring_rule | wiki
  - Good 1952: Rational Decisions | https://doi.org/10.1111/j.2517-6161.1952.tb00104.x | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-23
-/

/- NARRATIVE
The centerpiece derivation of 3Blue1Brown's Part 2 video, made kernel-checkable.
The video asks: among all decreasing functions F that could turn a predicted
probability into a loss, what is special about the negative logarithm? Its answer
(20:38-26:13) is a Lagrange-multiplier sketch: if you demand that the total
average loss over repeated contexts ("my name is ___") be minimized exactly when
the model's distribution q matches the data's distribution p, then F' must be
proportional to 1/q, "and only logarithms have that property." This module proves
that argument. ChordMinAtTruth F is the faithful finite-dimensional form of the
demand: for every interior pair of coordinates, reallocating probability mass
epsilon from one symbol to another (holding the rest fixed) never improves the
p-weighted loss at q = p. loss_forced_to_log shows a differentiable F with this
property satisfies x·F'(x) = c for a single constant across all of (0,1) — the
video's "derivative of F with respect to q has to look like some constant over q"
— and integrates it: F = c·log + d on (0,1), via the mean-value constancy theorem
on the convex open interval. loss_forced_to_neg_log adds the video's qualitative
constraint (the loss punishes low probabilities, i.e. F strictly decreasing) and
concludes c < 0: F IS -a·log + d with a > 0. The converse
negLog_chordMinAtTruth closes the characterization: every such F does have the
chord-min property, by the elementary bound log t ≤ t - 1 — the same bound that
powers the in-house Gibbs inequality. Finally expected_loss_eq_crossEntropy
computes that under the forced form, the per-context expected loss is exactly
a·H(p,q) + d — the video's "the formula for cross-entropy just naturally pops
right out in front of you" (23:49). Zero axioms, zero sorrys; every headline
theorem is assert_pure_kernel guarded. Honest scope note: ChordMinAtTruth
quantifies over two-coordinate chords, which is what the video's stationarity
argument actually uses; a full-simplex IsLocalMin hypothesis implies it by
restriction, and the chord form is the weakest hypothesis for which the
conclusion holds, i.e. the strongest form of the theorem.
-/

/- PLAIN
A teacher wants a grading rule: the lower the probability you gave to the right
answer, the more points you lose. Any downward-sloping curve seems usable. But
add one fairness demand — "a student who reports exactly the true frequencies of
the world must get the best possible average grade, and any tilt away from the
truth must never help" — and suddenly there is no freedom left: the only grading
curves are "minus the logarithm, times a positive constant, plus a constant."
This file proves that in both directions: every fair rule is a scaled negative
log, and every scaled negative log is fair. That is why the loss function
training large language models is not a fashion choice.
confidence: 88
breaks: the grading story hides two technical fine-prints — the rule must be smooth (differentiable, so the tangent argument applies), and "any tilt away from the truth" is tested along two-answer reallocations (the chord form), which is exactly what the tangency argument uses but sounds broader in prose.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="70" x2="74" y2="70" stroke="var(--text2)"/>
  <line x1="10" y1="70" x2="10" y2="8" stroke="var(--text2)"/>
  <path d="M14 12 C 22 40, 40 56, 72 62" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <path d="M14 22 C 30 44, 48 54, 72 56" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <path d="M14 8 C 18 34, 30 52, 72 66" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="34" cy="49" r="3" fill="var(--green)" stroke="var(--green)"/>
  <line x1="22" y1="45" x2="46" y2="53" stroke="var(--amber)"/>
</svg>
-/

/-
# Only logarithms: the forced loss function (in-house)

3Blue1Brown, *But what is cross-entropy? | Compression is Intelligence
Part 2* (2026), 20:38–26:13. The video's claim:

> "If you want a loss function with the property that it's minimized only
> when the model matches the statistics of the data, your hand is forced.
> You actually have to use the negative log." (25:36–25:58)

## What is proved here (all genuine, sorry-free, axiom-free)

* `ChordMinAtTruth` — the property, in its faithful finite form: at `q = p`,
  every two-coordinate reallocation of probability mass is a local minimum
  of the `p`-weighted loss.
* `loss_forced_to_log` — **the forward direction**: any differentiable `F`
  with the property is `c·log x + d` on `(0,1)`.
* `loss_forced_to_neg_log` — with `F` strictly decreasing ("punish low
  probabilities"), `c < 0`: the loss IS `-a·log x + d`, `a > 0`.
* `negLog_chordMinAtTruth` — **the converse**: every `-a·log + d` (`a ≥ 0`)
  has the property, via `log t ≤ t - 1`. The characterization is exact.
* `expected_loss_eq_crossEntropy` — under the forced form the per-context
  expected loss equals `a·H(p,q) + d`: the cross-entropy formula "naturally
  pops right out" (23:49).
-/

import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Shift
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

namespace PhysProof.InformationTheory

open Real Set Filter Topology

/-- **The chord-minimality property** (the video's stationarity demand in
    faithful finite form). A loss `F` is *chord-minimal at the truth* when,
    for every pair of coordinates of an interior distribution — masses
    `x, y > 0` with `x + y < 1`, the rest held fixed — reallocating `ε` of
    mass from the second to the first can never beat reporting the truth:
    `ε = 0` is a local minimum of `ε ↦ x·F(x+ε) + y·F(y-ε)`.

    A model distribution `q` minimizing the full `p`-weighted loss
    `∑ pᵢ F(qᵢ)` over the simplex at `q = p` (the video's demand) restricts,
    along each chord `p + ε(eᵢ - eⱼ)`, to exactly this condition — so this
    is the weakest hypothesis the Lagrange scene uses, hence the strongest
    theorem statement. -/
def ChordMinAtTruth (F : ℝ → ℝ) : Prop :=
  ∀ x y : ℝ, x ∈ Ioo (0:ℝ) 1 → y ∈ Ioo (0:ℝ) 1 → x + y < 1 →
    IsLocalMin (fun ε : ℝ => x * F (x + ε) + y * F (y - ε)) 0

/-- **First-order balance**: at an interior chord, local minimality forces
    the weighted marginal losses to agree, `x·F'(x) = y·F'(y)` — the
    video's "setting a pair of gradient values equal to each other"
    (25:15–25:36). -/
theorem ChordMinAtTruth.deriv_balance {F F' : ℝ → ℝ}
    (hmin : ChordMinAtTruth F)
    (hF : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt F (F' x) x)
    {x y : ℝ} (hx : x ∈ Ioo (0:ℝ) 1) (hy : y ∈ Ioo (0:ℝ) 1)
    (hxy : x + y < 1) :
    x * F' x = y * F' y := by
  have hgx : HasDerivAt (fun ε : ℝ => F (x + ε)) (F' x) 0 := by
    have h0 : HasDerivAt F (F' x) (x + 0) := by simpa using hF x hx
    exact h0.comp_const_add x 0
  have hgy : HasDerivAt (fun ε : ℝ => F (y - ε)) (-(F' y)) 0 := by
    have h0 : HasDerivAt F (F' y) (y - 0) := by simpa using hF y hy
    exact h0.comp_const_sub y 0
  have hg : HasDerivAt (fun ε : ℝ => x * F (x + ε) + y * F (y - ε))
      (x * F' x + y * -(F' y)) 0 :=
    (hgx.const_mul x).add (hgy.const_mul y)
  have h0 := (hmin x y hx hy hxy).hasDerivAt_eq_zero hg
  linear_combination h0

/-- **The balance globalizes**: pivoting through a small third coordinate
    `z = min(1-x, 1-y)/2` removes the `x + y < 1` restriction, so
    `x·F'(x)` is one constant across ALL of `(0,1)` — "the derivative of
    our function F with respect to q has to look like some constant
    over q" (25:36). -/
theorem ChordMinAtTruth.mul_deriv_const {F F' : ℝ → ℝ}
    (hmin : ChordMinAtTruth F)
    (hF : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt F (F' x) x)
    {x y : ℝ} (hx : x ∈ Ioo (0:ℝ) 1) (hy : y ∈ Ioo (0:ℝ) 1) :
    x * F' x = y * F' y := by
  have hx1 : 0 < 1 - x := by linarith [hx.2]
  have hy1 : 0 < 1 - y := by linarith [hy.2]
  set z : ℝ := min (1 - x) (1 - y) / 2 with hzdef
  have hm_le_x : min (1 - x) (1 - y) ≤ 1 - x := min_le_left _ _
  have hm_le_y : min (1 - x) (1 - y) ≤ 1 - y := min_le_right _ _
  have hm_pos : 0 < min (1 - x) (1 - y) := lt_min hx1 hy1
  have hz0 : 0 < z := by rw [hzdef]; linarith
  have hz1 : z < 1 := by rw [hzdef]; linarith [hx.1]
  have hxz : x + z < 1 := by rw [hzdef]; linarith
  have hyz : y + z < 1 := by rw [hzdef]; linarith
  have e1 := hmin.deriv_balance hF hx ⟨hz0, hz1⟩ hxz
  have e2 := hmin.deriv_balance hF hy ⟨hz0, hz1⟩ hyz
  linarith [e1, e2]

/-- **"Your hand is forced": only logarithms** (video 25:36–25:58). A
    differentiable loss that is chord-minimal at the truth is
    `F(x) = c·log x + d` on `(0,1)`: the balance gives `x·F'(x) = c`
    everywhere, and the mean-value constancy theorem on the convex `Ioo`
    integrates `F' = c/x` to `c·log + d`. -/
theorem loss_forced_to_log (F F' : ℝ → ℝ)
    (hF : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt F (F' x) x)
    (hmin : ChordMinAtTruth F) :
    ∃ c d : ℝ, ∀ x ∈ Ioo (0:ℝ) 1, F x = c * Real.log x + d := by
  have hhalf : (1/2 : ℝ) ∈ Ioo (0:ℝ) 1 := by constructor <;> norm_num
  set c : ℝ := (1/2 : ℝ) * F' (1/2) with hcdef
  have hc : ∀ x ∈ Ioo (0:ℝ) 1, x * F' x = c := fun x hx =>
    hmin.mul_deriv_const hF hx hhalf
  set G : ℝ → ℝ := fun t => F t - c * Real.log t with hGdef
  have hG : ∀ t ∈ Ioo (0:ℝ) 1, HasDerivAt G 0 t := by
    intro t ht
    have htne : t ≠ 0 := ht.1.ne'
    have hlog : HasDerivAt (fun s : ℝ => c * Real.log s) (c * t⁻¹) t :=
      (Real.hasDerivAt_log htne).const_mul c
    have hsub := (hF t ht).sub hlog
    have hzero : F' t - c * t⁻¹ = 0 := by
      have hct := hc t ht
      field_simp
      linear_combination hct
    convert hsub using 1 <;> first | rfl | exact hzero.symm
  have hconst : ∀ t ∈ Ioo (0:ℝ) 1, G t = G (1/2) := by
    intro t ht
    have hdiff : DifferentiableOn ℝ G (Ioo (0:ℝ) 1) := fun s hs =>
      (hG s hs).differentiableAt.differentiableWithinAt
    have hfd : ∀ s ∈ Ioo (0:ℝ) 1, fderivWithin ℝ G (Ioo (0:ℝ) 1) s = 0 := by
      intro s hs
      have huniq : UniqueDiffWithinAt ℝ (Ioo (0:ℝ) 1) s :=
        isOpen_Ioo.uniqueDiffWithinAt hs
      have h1 : fderivWithin ℝ G (Ioo (0:ℝ) 1) s = fderiv ℝ G s :=
        ((hG s hs).differentiableAt).fderivWithin huniq
      have h2 : fderiv ℝ G s = ContinuousLinearMap.smulRight
          (1 : ℝ →L[ℝ] ℝ) (0 : ℝ) := ((hG s hs).hasFDerivAt).fderiv
      have h3 : ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) (0 : ℝ)
          = 0 := by ext v; simp
      rw [h1, h2, h3]
    exact (convex_Ioo (0:ℝ) 1).is_const_of_fderivWithin_eq_zero
      hdiff hfd ht hhalf
  refine ⟨c, G (1/2), fun x hx => ?_⟩
  have hcx := hconst x hx
  have hGx : G x = F x - c * Real.log x := rfl
  linarith [hcx, hGx]

/-- **The negative log, exactly** (video 25:36: "you actually have to use
    the negative log"). Adding the video's qualitative demand — the loss
    *punishes* low probabilities, i.e. `F` is strictly decreasing — pins
    the sign: `F(x) = -a·log x + d` with `a > 0`. (If `c = 0`, `F` would be
    constant; if `c > 0`, `F = c·log + d` would be strictly increasing —
    both contradict strict decrease.) -/
theorem loss_forced_to_neg_log (F F' : ℝ → ℝ)
    (hF : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt F (F' x) x)
    (hmin : ChordMinAtTruth F)
    (hanti : StrictAntiOn F (Ioo (0:ℝ) 1)) :
    ∃ a d : ℝ, 0 < a ∧ ∀ x ∈ Ioo (0:ℝ) 1, F x = -a * Real.log x + d := by
  obtain ⟨c, d, hcd⟩ := loss_forced_to_log F F' hF hmin
  have h14 : (1/4 : ℝ) ∈ Ioo (0:ℝ) 1 := by constructor <;> norm_num
  have h12 : (1/2 : ℝ) ∈ Ioo (0:ℝ) 1 := by constructor <;> norm_num
  have hlt : F (1/2) < F (1/4) := hanti h14 h12 (by norm_num)
  rw [hcd _ h14, hcd _ h12] at hlt
  have hl2 : Real.log ((1:ℝ)/2) = -Real.log 2 := by
    rw [one_div, Real.log_inv]
  have hl4 : Real.log ((1:ℝ)/4) = -(2 * Real.log 2) := by
    rw [one_div, Real.log_inv, show (4:ℝ) = 2^2 by norm_num, Real.log_pow]
    push_cast; ring
  rw [hl2, hl4] at hlt
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have ht : c * Real.log 2 < 0 := by linarith [hlt]
  have hc0 : c < 0 := by
    by_contra hge
    push_neg at hge
    linarith [mul_nonneg hge hlog2.le, ht]
  refine ⟨-c, d, by linarith, fun x hx => ?_⟩
  have := hcd x hx
  linear_combination this

/-- **The converse: the negative log DOES have the property.** For any
    `a ≥ 0` and shift `d`, the loss `-a·log + d` is chord-minimal at the
    truth — per chord, `log t ≤ t - 1` gives
    `x·log((x+ε)/x) ≤ ε` and `y·log((y-ε)/y) ≤ -ε`, which cancel. Together
    with `loss_forced_to_log` this makes the characterization exact: the
    chord-min property holds **iff** `F` is `c·log + d` with `c ≤ 0`
    (on the differentiable class). -/
theorem negLog_chordMinAtTruth (a d : ℝ) (ha : 0 ≤ a) (F : ℝ → ℝ)
    (hFeq : ∀ x ∈ Ioo (0:ℝ) 1, F x = -a * Real.log x + d) :
    ChordMinAtTruth F := by
  intro x y hx hy _
  unfold IsLocalMin IsMinFilter
  have hmin1 : (0:ℝ) < min x (1 - y) := lt_min hx.1 (by linarith [hy.2])
  have hmin2 : (0:ℝ) < min y (1 - x) := lt_min hy.1 (by linarith [hx.2])
  have hnhds : Ioo (-(min x (1 - y))) (min y (1 - x)) ∈ 𝓝 (0:ℝ) :=
    Ioo_mem_nhds (by linarith) hmin2
  filter_upwards [hnhds] with ε hε
  obtain ⟨hε1, hε2⟩ := hε
  have hxε : x + ε ∈ Ioo (0:ℝ) 1 := by
    constructor
    · have := min_le_left x (1 - y); linarith
    · have := min_le_right y (1 - x); linarith
  have hyε : y - ε ∈ Ioo (0:ℝ) 1 := by
    constructor
    · have := min_le_left y (1 - x); linarith
    · have := min_le_right x (1 - y); linarith
  simp only [add_zero, sub_zero]
  rw [hFeq (x + ε) hxε, hFeq (y - ε) hyε, hFeq x hx, hFeq y hy]
  -- Per-chord bounds from log t ≤ t - 1:
  have hb1 : x * (Real.log (x + ε) - Real.log x) ≤ ε := by
    have hlx : Real.log (x + ε) - Real.log x = Real.log ((x + ε) / x) :=
      (Real.log_div hxε.1.ne' hx.1.ne').symm
    rw [hlx]
    have hle := Real.log_le_sub_one_of_pos (div_pos hxε.1 hx.1)
    have heq : (x + ε) / x - 1 = ε / x := by
      rw [div_sub_one hx.1.ne']
      congr 1
      ring
    rw [heq] at hle
    calc x * Real.log ((x + ε) / x) ≤ x * (ε / x) :=
          mul_le_mul_of_nonneg_left hle hx.1.le
      _ = ε := by rw [mul_comm, div_mul_cancel₀ ε hx.1.ne']
  have hb2 : y * (Real.log (y - ε) - Real.log y) ≤ -ε := by
    have hly : Real.log (y - ε) - Real.log y = Real.log ((y - ε) / y) :=
      (Real.log_div hyε.1.ne' hy.1.ne').symm
    rw [hly]
    have hle := Real.log_le_sub_one_of_pos (div_pos hyε.1 hy.1)
    have heq : (y - ε) / y - 1 = -ε / y := by
      rw [div_sub_one hy.1.ne']
      congr 1
      ring
    rw [heq] at hle
    calc y * Real.log ((y - ε) / y) ≤ y * (-ε / y) :=
          mul_le_mul_of_nonneg_left hle hy.1.le
      _ = -ε := by rw [mul_comm, div_mul_cancel₀ (-ε) hy.1.ne']
  have hsum : x * Real.log (x + ε) + y * Real.log (y - ε)
      ≤ x * Real.log x + y * Real.log y := by nlinarith [hb1, hb2]
  have hmul := mul_le_mul_of_nonneg_left hsum ha
  nlinarith [hmul]

/-- **The cross-entropy formula "naturally pops right out"** (video 23:49):
    under the forced form `F = -a·log + d`, the `p`-weighted expected loss
    of a model `q` is exactly `a·H(p,q) + d` — an affine image of the
    cross-entropy. Minimizing expected loss IS minimizing cross-entropy,
    whose unique full-support minimum is `q = p`
    (`crossEntropy_eq_H_iff`). -/
theorem expected_loss_eq_crossEntropy {α : Type*} [Fintype α]
    (a d : ℝ) (p q : FinDist α) :
    ∑ i, p.prob i * (-a * Real.log (q.prob i) + d)
      = a * crossEntropy p q + d := by
  have hsplit : ∑ i, p.prob i * (-a * Real.log (q.prob i) + d)
      = -a * (∑ i, p.prob i * Real.log (q.prob i)) + d * ∑ i, p.prob i := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hsplit, p.sum_one, mul_one]
  unfold crossEntropy
  ring

/-! ### Inline tests (CLAUDE.md principle 6) -/

-- The two directions compose: -log itself is chord-minimal, ...
example : ChordMinAtTruth (fun t => -Real.log t) := by
  have h := negLog_chordMinAtTruth 1 0 (by norm_num) (fun t => -Real.log t)
    (fun x _ => by ring)
  exact h

-- ... and with a = 1, d = 0 the expected loss IS the cross-entropy.
example {α : Type*} [Fintype α] (p q : FinDist α) :
    ∑ i, p.prob i * (-1 * Real.log (q.prob i) + 0) = crossEntropy p q := by
  rw [expected_loss_eq_crossEntropy 1 0 p q]
  ring

#check @loss_forced_to_log
#check @loss_forced_to_neg_log
#check @negLog_chordMinAtTruth
#check @expected_loss_eq_crossEntropy

/-! ### Honesty guards — genuine, sorry-free, axiom-free. -/

assert_no_sorry ChordMinAtTruth.deriv_balance
assert_no_sorry ChordMinAtTruth.mul_deriv_const
assert_no_sorry loss_forced_to_log
assert_no_sorry loss_forced_to_neg_log
assert_no_sorry negLog_chordMinAtTruth
assert_no_sorry expected_loss_eq_crossEntropy

assert_pure_kernel loss_forced_to_log
assert_pure_kernel loss_forced_to_neg_log
assert_pure_kernel negLog_chordMinAtTruth
assert_pure_kernel expected_loss_eq_crossEntropy

end PhysProof.InformationTheory

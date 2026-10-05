/- @dashboard
id: compression_progress
label: Compression Progress (accounting lemmas)
phase: 10
difficulty: easy
blocks:
blockedBy:
witness_level: intended
domain: information_theory
desc: BOOKKEEPING for compression-progress reward (Schmidhuber 2009, principle 3: reward is the number of saved bits; long version eq. (5) with f(a,b) = a - b). C s t is the code length of the length-t history under the compressor held at step s, with values in any additive commutative group (ℤ for bits, ℝ for nats). (1) THE TWO-INDEX IDENTITY — totalProgress_eq_marginalCost_add_endpoints: the summed reward C t (t+1) - C (t+1) (t+1) equals the summed marginal coding cost C t (t+1) - C t t plus C 0 0 - C n n, derived from Mathlib's Finset.sum_range_sub; totalProgress_fixed_data is the constant-data corollary already formalised in Lean 4 by Mittal and Gupta (arXiv:2606.11417v1); constant_predictor_earns_zero. (2) SCHEDULES — compare_schedules, procrastination_gap, procrastination_iff, procrastination_strict_iff, worse_online_earns_more, sandbagging_fixed_endpoints: for a passive observer of an exogenous stream and the undiscounted sum, learners with the same two endpoints differ by their online coding costs, so the one whose summed online cost is larger collects exactly that much more. (3) DISCOUNTING — discounted_switch_deferral_iff, deferral_stops_paying, discount_reverses_for_every_gamma, discount_reverses_every_gamma_horizon_two: for every discount γ < 1 that ordering fails on an explicit table (a strict reversal for each γ in (0, 1), a broken tie already at horizon two); nothing is claimed for γ > 1. (4) SIGN — scaled_difference_pos_iff, interestingness_pos_iff_neg_constant, printed_sign_interest_nonneg_iff, repaired_sign_interest_nonneg_iff: if beauty is c times the bit count, strict progress gives a positive forward difference iff c < 0; plus the remark hasDerivAt_const_mul_intCast_eq_zero. Every statement is elementary; nothing here is a theorem about a compressor, a controller or a learning algorithm.
relevance: The paper under study defines intrinsic reward as bits saved when the compressor improves. The scoping pass plans further modules on prequential and Bayesian progress (none in the tree when this file was staged) that each need the same telescoping sum; this file states it once, derives it from Mathlib, and labels it for what it is. The sign lemma records the one place where the printed 2009 wording needs correcting, a slip the author repaired in 2010.
diffRationale: Easy by design — Finset.sum_range_sub and abel for the identity; Finset.sum_nonneg for the schedule comparison; an explicit table for sandbagging; tendsto_self_mul_const_pow_of_lt_one for the discount counter-model; mul_pos_iff, monotone_nat_of_le_succ and antitone_nat_of_succ_le for the sign; continuity plus discreteness of ℤ for the remark. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), S2 principles 3-4, S3.3, S3.4 eq. (1); Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2, Appendix A.5 eq. (5); Mittal, Gupta, "Signed Compression Progress on a Sealed Audit is Goodhart-Resistant", arXiv:2606.11417v1, Theorem 1
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty ... (J. SICE 48(1):21-32) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360 v2) | https://arxiv.org/pdf/0812.4360 | paper
  - Schmidhuber, Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010), author's preprint | https://people.idsia.ch/~juergen/ieeecreative.pdf | paper
  - Mittal & Gupta 2026, Signed Compression Progress on a Sealed Audit is Goodhart-Resistant (v1) | https://arxiv.org/abs/2606.11417v1 | paper
-/

/- NARRATIVE
Schmidhuber's 2009 paper says a curious agent should be paid for compression
progress: "the number of saved bits" when its adaptive compressor improves
(S2, principle 3; lines 60-61 of sicejl_48_21.txt, the pdftotext conversion of
the paper used by the scoping pass). The short SICE paper prints no formula for
that reward; the long version (arXiv:0812.4360 v2, Appendix A.5) does, here in
the ASCII transcription of
META/schmidhuber-scope-2026-10-04/lit/formal_framework.md lines 65-72:
"r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))], (5)",
"most obvious is f(a, b) = a - b", and "Note that both the old and the new
compressor have to be tested on the same data, namely, the history so far."
Writing `C s t` for the code length of the length-t history under the
compressor held at step s, the reward of step t + 1 is
`C t (t + 1) - C (t + 1) (t + 1)`: same history, old compressor minus new
compressor. This module is the bookkeeping for sums of that quantity. All of it
is elementary; it is labelled BOOKKEEPING throughout, and each docstring opens
with a grade on the scoping pass's scale (bookkeeping, definitional, thin,
content): the skeptics' grade where they graded the statement or its probe
original, ours by the same scale where they did not.

THE TWO-INDEX IDENTITY (`totalProgress_eq_marginalCost_add_endpoints`,
`totalProgress_fixed_data`, `constant_predictor_earns_zero`,
`totalProgress_addCode`). Summed over n steps, the reward equals the sum of
marginal coding costs `C t (t + 1) - C t t` (what each new symbol cost under
the compressor of the moment) plus `C 0 0 - C n n`. It is Mathlib's
`Finset.sum_range_sub` on the diagonal `t ↦ C t t`, an elementary accounting
identity that holds for any table of group elements. When the code length does
not depend on the history length, the marginal costs vanish and the sum
telescopes to the endpoint improvement; that fixed-data telescoping of signed
compression progress was already formalised in Lean 4 by Mittal and Gupta
(arXiv:2606.11417v1, Theorem 1, `cumCP_telescope`). The growing-history
identity here has theirs as the constant-data special case. We did not find
the growing-history form in print in a limited search (one literature pass;
the reward-shaping literature, its likeliest folklore home, was not searched),
and claim nothing more for it than that.

SCHEDULES (`compare_schedules`, `lazySchedule`, `procrastination_gap`,
`procrastination_iff`, `procrastination_strict_iff`, `worse_online_earns_more`,
`sandbagging_fixed_endpoints`). Two learners with the same empty-history code
length and the same final code length differ in lifetime reward by exactly the
difference of their online coding costs. The lazy schedule (keep the initial
compressor until the last step, then jump) therefore out-earns a given
schedule by exactly the online saving forgone, with no hypothesis, and earns
at least as much iff that summed saving is nonnegative. With both endpoints
pinned and at least two steps, the total can be pushed above any bound by
getting worse in the middle. This reading is about a PASSIVE observer of an
exogenous stream who is free to choose when its compressor updates, and about
the UNDISCOUNTED sum. The paper's controller chooses actions, not update
times (S2, principle 4), its history contains the reward signals themselves
(S2, principle 1), and the objective in its sources is discounted: the long
version says the 1991 system "tried to maximize an approximation of the
(discounted) sum of the expected first derivatives of the data's subjective
predictability", and the 1991 paper has "0 <= gamma < 1 is a discount factor
for avoiding infinite sums" (both as transcribed in the same literature notes,
lines 170-171 and 376). None of this is a fault of the paper; it marks where
these lemmas stop.

DISCOUNTING (`discountedProgress_one`, `discounted_switch_deferral_iff`,
`undiscounted_switch_deferral_pays`, `deferral_stops_paying`,
`switch_deferral_stops_paying`, `discount_reverses_for_every_gamma`,
`discount_reverses_every_gamma_horizon_two`). For a learner that switches once
from per-symbol cost a to b < a and a discount γ > 0, deferring the switch by
one step pays iff j + 1 < γ (j + 2): at every step when γ = 1, and at no step
beyond a finite one when 0 < γ < 1 (it can still pay at early steps). For every
discount in (0, 1) there is a nonnegative table, whose compressors never
predict worse than the initial one, on which the lazy schedule earns strictly
more undiscounted and strictly less discounted than the given one; its horizon
depends on γ and is not computed. And for every γ < 1 a two-step table on
which the two undiscounted totals are equal already has the lazy schedule
strictly behind once discounted. So the ordering of the previous paragraph, as
a statement about all such tables, holds at γ = 1 and at no γ < 1. Nothing is
proved about γ > 1.

THE SIGN OF BEAUTY (`scaled_difference_pos_iff`,
`interestingness_pos_iff_neg_constant`, `printed_sign_interest_nonneg_iff`,
`repaired_sign_interest_nonneg_iff`). This is the one place where the printed
2009 wording needs correcting. The SICE text identifies subjective beauty "as
being proportional to the number of bits required to encode D" (S3.3; lines
122-123 of sicejl_48_21.txt), and in S3.4, under eq. (1) I = ∂B/∂t, says that
as the agent improves its compressor data become "more regular and beautiful,
requiring fewer and fewer bits for their encoding" (lines 172-173 of the same
file). If beauty is c times the bit count, a step on which the bit count
strictly falls has a positive forward difference of beauty iff c < 0; so the
constant must be negative, which the 2009 sentence does not say. The author's
2010 paper says it: beauty "is the negative number of bits required to encode
D" (Sec. II-F of the author's preprint, as quoted at
META/schmidhuber-scope-2026-10-04/lit/formal_framework.md lines 253-255).
A wording slip, repaired by the author; "proportional" tolerates a negative
constant, and the intent of the 2009 section is not in doubt.

A REMARK (`hasDerivAt_const_mul_intCast_eq_zero`). A real multiple of an
integer-valued function of real time has derivative zero wherever it has one.
So if the bit count is typed as an integer, eq. (1) read literally in
continuous time is zero wherever defined, and only a finite difference carries
information. The paper's own paragraph defers to discrete-time implementations
and the long version prints the relation with "~"; this is a remark on one
typing, not a finding.

WHAT IS NOT CLAIMED. No theorem here mentions a compressor, a history, an
action, a policy or an expectation: `C` is an arbitrary table. Nothing is
claimed about the paper's reinforcement-learning controller, about what a real
learner can do with its update schedule, or about discounted objectives beyond
the one-switch family and two explicit counter-models. The witnesses in
`sandbagging_fixed_endpoints` and the discount theorems are tables of numbers,
not code lengths produced by any code. `totalProgress_addCode` compares a
learner with its own final state and is not regret. No statement is new
mathematics: the identity is a telescoping sum, the comparisons are
`Finset.sum_nonneg`, the sign lemma is the sign of a product, the remark is a
textbook exercise. No priority is claimed for any of it.
-/

/- PLAIN
A student keeps one notebook of everything seen so far and, each evening, may
rewrite it in a tidier shorthand. The pay for an evening is the number of
pages the rewrite saved on that day's notebook. Add the pay up over a term and
something simple falls out: the total equals the pages spent writing down each
day's new material in whatever shorthand was current that day, plus the size
of the notebook on the first day, minus its size on the last. So two students
who start with the same notebook and end with the same notebook are paid
differently only by how wastefully they wrote each new day down, and the more
wasteful one is paid more. The extreme is the student who never tidies until
the last night and collects everything in one lump. Pay later evenings a
little less than earlier ones and the last-night plan can come out behind. One
more point is about a word: if "beauty" goes up when the notebook gets
shorter, then beauty is minus the page count, not plus.
confidence: 72
breaks: the student chooses WHEN to tidy, while the paper's agent chooses WHAT to look at and its objective is discounted; the theorems are about an arbitrary table of numbers, so nothing says a real student could write as wastefully as the table allows; the stream of material is fixed in advance, whereas the paper's history depends on the agent's actions and includes the rewards themselves.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="8" x2="10" y2="70" stroke="var(--text3)"/>
  <line x1="10" y1="70" x2="74" y2="70" stroke="var(--text3)"/>
  <path d="M10 18 L24 18 L24 30 L38 30 L38 42 L52 42 L52 54 L66 54" stroke="var(--green)"/>
  <path d="M10 14 L66 14 L66 54" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <circle cx="10" cy="16" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="66" cy="54" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <text x="28" y="11" font-size="6" fill="var(--amber)" stroke="none">lazy</text>
  <text x="14" y="40" font-size="6" fill="var(--green)" stroke="none">eager</text>
  <text x="58" y="78" font-size="6" fill="var(--text3)" stroke="none">step</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "The paper under study. S2 principle 3: reward in proportion to compression progress, 'the number of saved bits' — `stepReward`. S3.3 'proportional to the number of bits required to encode D' against S3.4 'requiring fewer and fewer bits for their encoding' — `interestingness_pos_iff_neg_constant`. It prints no formula for the reward and no summed reward."

PAPER: Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2 (2009)
  url: https://arxiv.org/pdf/0812.4360
  "The long version; the SICE paper is its short version. Appendix A.5 eq. (5), r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))] with f(a, b) = a - b, is the summand of `totalProgress`. Quotes are from v2 of the preprint; the printed proceedings version was not consulted at source."

PAPER: Schmidhuber, "Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)", author's preprint (2010)
  url: https://people.idsia.ch/~juergen/ieeecreative.pdf
  "Sec. II-F: beauty 'is the negative number of bits required to encode D' — the author's own repair of the 2009 sign wording. Read as the author's preprint, which prints no journal, volume or pages; the year is the one in its title. The journal version of record was not consulted at source, so no volume, pages or DOI are given."

PAPER: Mittal, Gupta, "Signed Compression Progress on a Sealed Audit is Goodhart-Resistant", arXiv:2606.11417v1 (2026)
  url: https://arxiv.org/abs/2606.11417v1
  "Theorem 1 (exact-audit telescoping), mechanised in Lean 4 as cumCP_telescope: on a fixed evaluation set cumulative signed progress equals endpoint improvement. `totalProgress_fixed_data` is that statement (theirs is over the reals along a trajectory; here the trajectory is folded into the sequence and the values lie in any additive commutative group); the growing-history identity here has it as the constant-data special case. A preprint; their Lean sources were not inspected, only the excerpt in their Appendix B."

PAPER: Schmidhuber, "Curious model-building control systems", Proc. IJCNN Singapore, vol. 2, pp. 1458-1463, IEEE (1991)
  url: https://sferics.idsia.ch/pub/juergen/curioussingapore.pdf
  "Sec. 3.1: '0 <= gamma < 1 is a discount factor for avoiding infinite sums'. The objective in the paper's sources is discounted; Part 3 of this module is why that matters for the schedule comparison. Venue as printed on the author copy."
-/

import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Tactic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.InformationTheory.CompressionProgress
One-line answer: BOOKKEEPING. Summed over a life, compression-progress reward
(same history, old compressor minus new compressor) equals the online coding
cost actually paid plus the endpoint difference `C 0 0 - C n n`; the schedule
comparisons are that identity read once more, and the rest is computations for
one learner family, two discount counter-models, one sign lemma and one remark
on derivatives of integer-valued functions.
## Main definitions  `stepReward`, `marginalCost`, `totalProgress`,
`lazySchedule`, `addCode`, `discountedProgress`, `switchCode`
## Main results      `totalProgress_eq_marginalCost_add_endpoints` (the two-index identity),
`totalProgress_fixed_data` (constant-data corollary), `compare_schedules`,
`procrastination_gap`, `procrastination_iff`, `procrastination_strict_iff`,
`worse_online_earns_more`, `sandbagging_fixed_endpoints`,
`constant_predictor_earns_zero`, `discounted_switch_deferral_iff`,
`deferral_stops_paying`, `discount_reverses_for_every_gamma`,
`discount_reverses_every_gamma_horizon_two`, `scaled_difference_pos_iff`,
`interestingness_pos_iff_neg_constant`, `hasDerivAt_const_mul_intCast_eq_zero`.
## Why this matters  The scoping pass's planned modules on prequential and
Bayesian progress (none in the tree yet) each need this telescoping identity;
it is stated once here instead of once per module.
## Where it breaks   A passive observer of an exogenous stream with a freely
chosen update schedule; no controller, no actions, no expectation, and the
schedule comparison is for the undiscounted sum only (it fails for every
discount below one).
Provenance: 2026-10-05, staged from the Schmidhuber 2009 scoping pass. -/

namespace PhysProof.InformationTheory.CompressionProgress

open Finset

/-! ## Part 1 — the two-index accounting identity (bookkeeping) -/

section Identities

variable {R : Type*} [AddCommGroup R]

/-- Reward of step `t + 1`: the code length of the length-`(t+1)` history under
    the compressor held at step `t`, minus its code length under the compressor
    held at step `t + 1`. Here `C s t` is the code length of the length-`t`
    history under the compressor of step `s`; this is eq. (5) of the long
    version (arXiv:0812.4360v2) with `f(a, b) = a - b`. -/
def stepReward (C : ℕ → ℕ → R) (t : ℕ) : R := C t (t + 1) - C (t + 1) (t + 1)

/-- Marginal (online) coding cost of symbol `t + 1`: what the compressor held
    at step `t` charges for extending the history from length `t` to `t + 1`. -/
def marginalCost (C : ℕ → ℕ → R) (t : ℕ) : R := C t (t + 1) - C t t

/-- Undiscounted lifetime compression-progress reward over `n` steps. -/
def totalProgress (C : ℕ → ℕ → R) (n : ℕ) : R := ∑ t ∈ range n, stepReward C t

/-- **Two-index identity (bookkeeping).** Lifetime reward equals the sum of
    marginal coding costs plus `C 0 0 - C n n`. This is Mathlib's
    `Finset.sum_range_sub` applied to the diagonal `t ↦ C t t`; it is an
    elementary accounting identity and holds for any table `C` whatever, with
    values in any additive commutative group (`ℤ` for bits, `ℝ` for nats). -/
theorem totalProgress_eq_marginalCost_add_endpoints (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress C n = ∑ t ∈ range n, marginalCost C t + C 0 0 - C n n := by
  have h := Finset.sum_range_sub (fun t => C t t) n
  have h2 : totalProgress C n
      = ∑ t ∈ range n, marginalCost C t - ∑ t ∈ range n, (C (t + 1) (t + 1) - C t t) := by
    unfold totalProgress
    rw [← sum_sub_distrib]
    exact sum_congr rfl fun t _ => by unfold stepReward marginalCost; abel
  rw [h2, h]
  abel

/-- **Fixed-data corollary (bookkeeping).** When the code length does not
    depend on the history length (a fixed evaluation set scored by `E s`), the
    marginal costs vanish and the lifetime reward telescopes to the endpoint
    improvement `E 0 - E n`. This special case was already formalised in
    Lean 4 by Mittal and Gupta (arXiv:2606.11417v1, their Theorem 1). -/
theorem totalProgress_fixed_data (E : ℕ → R) (n : ℕ) :
    totalProgress (fun s _ => E s) n = E 0 - E n := by
  rw [totalProgress_eq_marginalCost_add_endpoints]
  simp [marginalCost]

/-- **A state-blind table earns zero (definitional).** If the code length does
    not depend on the compressor index, every step reward is `x - x`. In
    particular a predictor that never changes, right or wrong, earns nothing;
    the statement says nothing about a learner "at the truth". -/
theorem constant_predictor_earns_zero (C : ℕ → ℕ → R) (hC : ∀ s s' t, C s t = C s' t) (n : ℕ) :
    totalProgress C n = 0 :=
  sum_eq_zero fun t _ => by
    unfold stepReward
    rw [hC t (t + 1) (t + 1)]
    exact sub_self _

/-- **Comparing two schedules (bookkeeping).** Two learners that agree on the
    empty-history code length and on the final code length differ in lifetime
    reward by exactly the difference of their online coding costs. This is the
    two-index identity applied twice. -/
theorem compare_schedules (C D : ℕ → ℕ → R) (n : ℕ) (h0 : D 0 0 = C 0 0) (hn : D n n = C n n) :
    totalProgress D n - totalProgress C n
      = ∑ t ∈ range n, (marginalCost D t - marginalCost C t) := by
  rw [totalProgress_eq_marginalCost_add_endpoints D n,
    totalProgress_eq_marginalCost_add_endpoints C n, h0, hn, sum_sub_distrib]
  abel

/-- The lazy schedule: hold the initial compressor until the last step, then
    jump to the final one. -/
def lazySchedule (C : ℕ → ℕ → R) (n : ℕ) : ℕ → ℕ → R :=
  fun s t => if s < n then C 0 t else C n t

omit [AddCommGroup R] in
/-- Definitional: the lazy schedule starts where `C` starts. -/
theorem lazySchedule_zero_zero (C : ℕ → ℕ → R) (n : ℕ) : lazySchedule C n 0 0 = C 0 0 := by
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn; simp [lazySchedule]
  · simp [lazySchedule, hn]

omit [AddCommGroup R] in
/-- Definitional: the lazy schedule ends where `C` ends. -/
theorem lazySchedule_final (C : ℕ → ℕ → R) (n : ℕ) : lazySchedule C n n n = C n n := by
  simp [lazySchedule]

/-- Definitional: before the last step the lazy schedule pays the initial
    compressor's marginal cost. -/
theorem lazySchedule_marginalCost (C : ℕ → ℕ → R) (n t : ℕ) (ht : t < n) :
    marginalCost (lazySchedule C n) t = C 0 (t + 1) - C 0 t := by
  simp [marginalCost, lazySchedule, ht]

/-- **Lazy total (definitional).** The lazy schedule collects the whole
    hindsight gain `C 0 n - C n n` in one lump. -/
theorem lazySchedule_totalProgress (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress (lazySchedule C n) n = C 0 n - C n n := by
  rw [totalProgress_eq_marginalCost_add_endpoints, lazySchedule_zero_zero, lazySchedule_final,
    sum_congr rfl fun t ht => lazySchedule_marginalCost C n t (mem_range.mp ht),
    Finset.sum_range_sub (fun t => C 0 t) n]
  abel

/-- **Procrastination gap (bookkeeping).** With no hypothesis at all, the lazy
    schedule out-earns the given one by exactly the online saving forgone: the
    sum over steps of (initial compressor's marginal cost) minus (current
    compressor's marginal cost). This is `compare_schedules` at
    `D = lazySchedule C n`. The sign of the gap is whatever the sign of that
    sum is. -/
theorem procrastination_gap (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress (lazySchedule C n) n - totalProgress C n
      = ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - marginalCost C t) := by
  rw [compare_schedules C (lazySchedule C n) n (lazySchedule_zero_zero C n)
    (lazySchedule_final C n)]
  exact sum_congr rfl fun t ht => by rw [lazySchedule_marginalCost C n t (mem_range.mp ht)]

/-- Additive two-part code: compressor state `s` costs `M s` for the model and
    charges `ℓ s i` for symbol `i`. -/
def addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) : R := M s + ∑ i ∈ range t, ℓ s i

/-- Definitional: the marginal cost of an additive code is its per-symbol charge. -/
theorem addCode_marginalCost (M : ℕ → R) (ℓ : ℕ → ℕ → R) (t : ℕ) :
    marginalCost (addCode M ℓ) t = ℓ t t := by
  unfold marginalCost addCode
  rw [sum_range_succ]
  abel

/-- **Additive codes (bookkeeping).** For an additive code the lifetime reward
    is the summed difference between what each symbol cost online and what the
    learner's own final state charges for it, plus the model-cost drop. The
    comparator is the learner's own final state, not a best-in-class model, so
    this quantity can be negative and is not regret in the usual sense. -/
theorem totalProgress_addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (n : ℕ) :
    totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n) := by
  rw [totalProgress_eq_marginalCost_add_endpoints]
  simp only [addCode_marginalCost, addCode, sum_range_zero, add_zero, sum_sub_distrib]
  abel

end Identities

/-! ## Part 2 — which schedule earns more (bookkeeping; undiscounted, passive stream) -/

section Order

variable {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]

/-- **Exact condition for deferral to pay (thin).** The lazy schedule earns at
    least as much as the given one iff the summed online saving is nonnegative.
    A one-line rewrite of `procrastination_gap`; the termwise hypothesis
    "learning never hurts the next prediction" is sufficient, not necessary. -/
theorem procrastination_iff (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress C n ≤ totalProgress (lazySchedule C n) n
      ↔ 0 ≤ ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - marginalCost C t) := by
  rw [← procrastination_gap C n, sub_nonneg]

/-- **Strict form (thin).** The lazy schedule earns strictly more iff the
    summed online saving is strictly positive. -/
theorem procrastination_strict_iff (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress C n < totalProgress (lazySchedule C n) n
      ↔ 0 < ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - marginalCost C t) := by
  rw [← procrastination_gap C n, sub_pos]

/-- **Whoever predicts worse online earns more (thin).** For any comparison
    learner `D` with the same two endpoints, termwise larger marginal costs
    give at least as much lifetime reward. `Finset.sum_nonneg` after
    `compare_schedules`. -/
theorem worse_online_earns_more (C D : ℕ → ℕ → R) (n : ℕ) (h0 : D 0 0 = C 0 0)
    (hn : D n n = C n n) (hworse : ∀ t, t < n → marginalCost C t ≤ marginalCost D t) :
    totalProgress C n ≤ totalProgress D n := by
  rw [← sub_nonneg, compare_schedules C D n h0 hn]
  exact sum_nonneg fun t ht => sub_nonneg.mpr (hworse t (mem_range.mp ht))

end Order

/-- **Sandbagging with both endpoints pinned (thin).** For a horizon of at
    least two steps, any prescribed initial and final per-symbol charges and
    any bound `B`, some additive code with zero model cost runs from the one to
    the other and collects more than `B`: get worse in the middle, then
    recover. The witness is a table of numbers, not a compressor; nothing
    asserts a real learner can produce it. -/
theorem sandbagging_fixed_endpoints (ℓinit ℓfinal : ℕ → ℝ) (n : ℕ) (hn : 2 ≤ n) (B : ℝ) :
    ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ 0 i = ℓinit i) ∧ (∀ i, ℓ n i = ℓfinal i) ∧
      B < totalProgress (addCode (fun _ => 0) ℓ) n := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
  set S : ℝ := ∑ t ∈ range (m + 1), ℓfinal (t + 1) with hS
  set d : ℝ := ℓinit 0 - ℓfinal 0 with hd
  set K : ℝ := |B| + |S| + |d| + 1 with hK
  let ℓw : ℕ → ℕ → ℝ := fun s i => if s = 0 then ℓinit i else if s = m + 2 then ℓfinal i else K
  have hw0 : ∀ i, ℓw 0 i = ℓinit i := fun i => by simp [ℓw]
  have hwn : ∀ i, ℓw (m + 2) i = ℓfinal i := fun i => by simp [ℓw]
  have hwmid : ∀ t, t < m + 1 → ℓw (t + 1) (t + 1) = K := by
    intro t ht
    have h1 : t ≠ m + 1 := by omega
    simp [ℓw, h1]
  refine ⟨ℓw, hw0, hwn, ?_⟩
  rw [totalProgress_addCode]
  have e : ∑ t ∈ range (m + 2), (ℓw t t - ℓw (m + 2) t) = ((m + 1 : ℕ) : ℝ) * K - S + d := by
    rw [sum_range_succ']
    have hsum : ∑ t ∈ range (m + 1), (ℓw (t + 1) (t + 1) - ℓw (m + 2) (t + 1))
        = ∑ t ∈ range (m + 1), (K - ℓfinal (t + 1)) :=
      sum_congr rfl fun t ht => by rw [hwmid t (mem_range.mp ht), hwn]
    rw [hsum, sum_sub_distrib, sum_const, card_range, nsmul_eq_mul, ← hS, hw0, hwn]
  rw [e]
  have hm1 : (1 : ℝ) ≤ ((m + 1 : ℕ) : ℝ) := by exact_mod_cast Nat.succ_le_succ (Nat.zero_le m)
  have hK0 : 0 ≤ K := by positivity
  have h1 : K ≤ ((m + 1 : ℕ) : ℝ) * K := by nlinarith
  have h2 : -|S| ≤ -S := neg_le_neg (le_abs_self S)
  have h3 : B ≤ |B| := le_abs_self B
  have h4 : -|d| ≤ d := neg_abs_le d
  have hz : ((0 : ℝ) - 0) = 0 := sub_self 0
  rw [hz, add_zero]
  linarith

/-! ## Part 3 — discounting (the schedule ordering fails for every `γ < 1`) -/

/-- Discounted lifetime reward: the reward of step `t + 1` is weighted `γ ^ t`. -/
def discountedProgress (γ : ℝ) (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, γ ^ t * stepReward C t

/-- Definitional: at discount `1` the discounted reward is the undiscounted
    total. This is what lets the `γ = 1` statements below be read as
    statements about `totalProgress`. -/
theorem discountedProgress_one (C : ℕ → ℕ → ℝ) (n : ℕ) :
    discountedProgress 1 C n = totalProgress C n := by
  simp only [discountedProgress, totalProgress, one_pow, one_mul]

/-- One-switch learner: zero model cost; every symbol costs `a` while the
    compressor index is below `k`, and `b` from index `k` on. -/
def switchCode (a b : ℝ) (k : ℕ) : ℕ → ℕ → ℝ :=
  addCode (fun _ => 0) (fun s _ => if s < k then a else b)

/-- Computation for one learner family (thin): a one-switch learner is paid
    once, `k * (a - b)`, at the step where it switches. -/
theorem switchCode_stepReward (a b : ℝ) (k t : ℕ) :
    stepReward (switchCode a b k) t = if t + 1 = k then (k : ℝ) * (a - b) else 0 := by
  unfold stepReward switchCode addCode
  simp only [sum_const, card_range, nsmul_eq_mul, zero_add]
  by_cases h1 : t + 1 = k
  · have ht : t < k := by omega
    have ht' : ¬ (t + 1 < k) := by omega
    rw [if_pos ht, if_neg ht', if_pos h1, ← h1]
    push_cast
    ring
  · rw [if_neg h1]
    by_cases ht : t + 1 < k
    · have : t < k := by omega
      rw [if_pos this, if_pos ht]
      ring
    · have : ¬ t < k := by omega
      rw [if_neg this, if_neg ht]
      ring

/-- Computation for one learner family (thin): the whole discounted reward of
    a switch at step `j + 1 ≤ n` is one lump weighted `γ ^ j`. -/
theorem discountedProgress_switchCode (γ a b : ℝ) (j n : ℕ) (hj : j < n) :
    discountedProgress γ (switchCode a b (j + 1)) n = γ ^ j * (((j : ℝ) + 1) * (a - b)) := by
  unfold discountedProgress
  simp only [switchCode_stepReward]
  rw [sum_eq_single j]
  · simp
  · intro t _ htj
    have : ¬ (t + 1 = j + 1) := by omega
    rw [if_neg this, mul_zero]
  · intro h
    exact absurd (mem_range.mpr hj) h

/-- **Discount boundary for the one-switch family (thin).** With gain
    `a - b > 0`, switching at step `j + 2` instead of `j + 1` raises the
    discounted lifetime reward iff `j + 1 < γ (j + 2)`. Exact, but only for
    this family: that the threshold does not involve `a` or `b` is special to
    a constant per-symbol gain. -/
theorem discounted_switch_deferral_iff (γ a b : ℝ) (j n : ℕ) (hγ : 0 < γ) (hab : b < a)
    (hj : j + 1 < n) :
    discountedProgress γ (switchCode a b (j + 1)) n
        < discountedProgress γ (switchCode a b (j + 2)) n
      ↔ (j : ℝ) + 1 < γ * ((j : ℝ) + 2) := by
  have h2 := discountedProgress_switchCode γ a b (j + 1) n hj
  rw [discountedProgress_switchCode γ a b j n (by omega), show j + 2 = j + 1 + 1 from rfl, h2]
  have hc : 0 < γ ^ j * (a - b) := mul_pos (pow_pos hγ j) (sub_pos.mpr hab)
  have e : γ ^ (j + 1) * ((((j + 1 : ℕ) : ℝ) + 1) * (a - b)) - γ ^ j * (((j : ℝ) + 1) * (a - b))
      = γ ^ j * (a - b) * (γ * ((j : ℝ) + 2) - ((j : ℝ) + 1)) := by
    push_cast
    ring
  rw [← sub_pos, e, mul_pos_iff_of_pos_left hc, sub_pos]

/-- **Undiscounted, deferring the switch always pays (thin).** The `γ = 1`
    case of `discounted_switch_deferral_iff`, stated for the undiscounted
    total through `discountedProgress_one`. Only for the one-switch family. -/
theorem undiscounted_switch_deferral_pays (a b : ℝ) (j n : ℕ) (hab : b < a) (hj : j + 1 < n) :
    totalProgress (switchCode a b (j + 1)) n < totalProgress (switchCode a b (j + 2)) n := by
  rw [← discountedProgress_one, ← discountedProgress_one,
    discounted_switch_deferral_iff 1 a b j n one_pos hab hj]
  linarith

/-- **For every discount below one the deferral threshold eventually fails
    (thin).** Real algebra: `j + 1 < γ (j + 2)` is false from some `J` on. -/
theorem deferral_stops_paying (γ : ℝ) (h1 : γ < 1) :
    ∃ J : ℕ, ∀ j : ℕ, J ≤ j → ¬ ((j : ℝ) + 1 < γ * ((j : ℝ) + 2)) := by
  obtain ⟨J, hJ⟩ := exists_nat_ge ((2 * γ - 1) / (1 - γ))
  refine ⟨J, fun j hj h => ?_⟩
  have h1' : 0 < 1 - γ := by linarith
  have h2 : 2 * γ - 1 ≤ J * (1 - γ) := by rwa [div_le_iff₀ h1'] at hJ
  have hj' : (J : ℝ) ≤ j := by exact_mod_cast hj
  nlinarith

/-- **Tied to the reward sums (thin).** For a discount in `(0, 1)` and the
    one-switch family, from some step on a later switch never earns strictly
    more. `deferral_stops_paying` through `discounted_switch_deferral_iff`. -/
theorem switch_deferral_stops_paying (γ a b : ℝ) (h0 : 0 < γ) (h1 : γ < 1) (hab : b < a) :
    ∃ J : ℕ, ∀ j n : ℕ, J ≤ j → j + 1 < n →
      ¬ (discountedProgress γ (switchCode a b (j + 1)) n
          < discountedProgress γ (switchCode a b (j + 2)) n) := by
  obtain ⟨J, hJ⟩ := deferral_stops_paying γ h1
  exact ⟨J, fun j n hj hjn h =>
    hJ j hj ((discounted_switch_deferral_iff γ a b j n h0 hab hjn).mp h)⟩

/-- Computation (thin): the lazy schedule's discounted reward is its single
    final lump, weighted by the last discount factor. -/
theorem discountedProgress_lazySchedule (γ : ℝ) (C : ℕ → ℕ → ℝ) (m : ℕ) :
    discountedProgress γ (lazySchedule C (m + 1)) (m + 1)
      = γ ^ m * (C 0 (m + 1) - C (m + 1) (m + 1)) := by
  unfold discountedProgress
  rw [sum_range_succ]
  have hz : ∑ t ∈ range m, γ ^ t * stepReward (lazySchedule C (m + 1)) t = 0 := by
    apply sum_eq_zero
    intro t ht
    have h2 : t < m := mem_range.mp ht
    have h1 : t < m + 1 := by omega
    simp [stepReward, lazySchedule, h1, h2]
  rw [hz, zero_add]
  simp [stepReward, lazySchedule]

/-- **Discounting reverses a strict ordering, for every discount in `(0, 1)`
    (content: a witness-level counter-model).** For each such `γ` there are a
    horizon `n` and a nonnegative real table whose compressors never predict
    the next symbol worse than the initial one, for which the lazy schedule
    earns strictly MORE undiscounted and strictly LESS discounted than the
    given schedule. The witness is the one-switch learner that drops its
    per-symbol cost from 1 to 0 at the first step (eager total 1, lazy total
    `n`); the horizon comes from `n γ ^ n → 0`, by existence only, and is not
    computed. Nothing asserts a real learner produces this table.
    Without the undiscounted conjunct this statement would be a corollary of
    `discount_reverses_every_gamma_horizon_two` below (take `n = 2`); the
    conjunct is what makes "reverses" literal. -/
theorem discount_reverses_for_every_gamma (γ : ℝ) (h0 : 0 < γ) (h1 : γ < 1) :
    ∃ (n : ℕ) (C : ℕ → ℕ → ℝ), (∀ s t, 0 ≤ C s t) ∧
      (∀ t, t < n → marginalCost C t ≤ C 0 (t + 1) - C 0 t) ∧
      totalProgress C n < totalProgress (lazySchedule C n) n ∧
      discountedProgress γ (lazySchedule C n) n < discountedProgress γ C n := by
  have ht := tendsto_self_mul_const_pow_of_lt_one h0.le h1
  have hev : ∀ᶠ n : ℕ in Filter.atTop, (n : ℝ) * γ ^ n < γ := ht.eventually (gt_mem_nhds h0)
  obtain ⟨N, hN⟩ := Filter.eventually_atTop.1 hev
  have hN1 := hN (N + 1) (Nat.le_succ N)
  have key : γ ^ N * ((N : ℝ) + 1) < 1 := by
    have e : ((N + 1 : ℕ) : ℝ) * γ ^ (N + 1) = (γ ^ N * ((N : ℝ) + 1)) * γ := by
      push_cast
      ring
    rw [e] at hN1
    by_contra hc
    rw [not_lt] at hc
    nlinarith
  -- `key` fails at `N = 0`, so the horizon `N + 1` is at least two.
  have hNpos : 0 < N := by
    rcases Nat.eq_zero_or_pos N with h | h
    · subst h
      norm_num at key
    · exact h
  have hN' : (1 : ℝ) ≤ (N : ℝ) := by exact_mod_cast hNpos
  -- the two code lengths the lazy schedule's single lump is made of
  have hC0 : switchCode 1 0 (0 + 1) 0 (N + 1) = (N : ℝ) + 1 := by
    simp [switchCode, addCode]
  have hCN : switchCode 1 0 (0 + 1) (N + 1) (N + 1) = 0 := by
    simp [switchCode, addCode]
  -- the eager learner's single lump, at any discount
  have hlump : ∀ δ : ℝ, discountedProgress δ (switchCode 1 0 (0 + 1)) (N + 1) = 1 := by
    intro δ
    rw [discountedProgress_switchCode δ 1 0 0 (N + 1) (Nat.succ_pos N)]
    norm_num
  refine ⟨N + 1, switchCode 1 0 (0 + 1), ?_, ?_, ?_, ?_⟩
  · intro s t
    unfold switchCode addCode
    exact add_nonneg le_rfl (sum_nonneg fun i _ => by dsimp only; split_ifs <;> norm_num)
  · intro t _
    have hm : ∀ s : ℕ, switchCode 1 0 (0 + 1) s (t + 1) - switchCode 1 0 (0 + 1) s t
        = if s < 0 + 1 then (1 : ℝ) else 0 := by
      intro s
      unfold switchCode addCode
      rw [sum_range_succ]
      ring
    unfold marginalCost
    rw [hm t, hm 0, if_pos (by norm_num : (0 : ℕ) < 0 + 1)]
    split_ifs <;> norm_num
  · rw [lazySchedule_totalProgress, hC0, hCN, ← discountedProgress_one, hlump 1]
    linarith
  · rw [discountedProgress_lazySchedule, hC0, hCN, hlump γ, sub_zero]
    exact key

/-- **Already at horizon two, a tie is broken (thin).** For every `γ < 1` the
    table `C s t = if s = 0 then 1 else 0` (one unit of model cost dropped at
    the first step; online prediction never changes) has EQUAL undiscounted
    lazy and eager totals, and strictly smaller discounted lazy total. So at
    this horizon the discount breaks a tie in the eager learner's favour; the
    strict reversal is `discount_reverses_for_every_gamma`. The universally
    quantified ordering "lazy earns at least as much" therefore fails for
    every `γ < 1`; nothing is proved here about `γ > 1`. -/
theorem discount_reverses_every_gamma_horizon_two (γ : ℝ) (h1 : γ < 1) :
    ∃ C : ℕ → ℕ → ℝ, (∀ s t, 0 ≤ C s t) ∧
      (∀ t, t < 2 → marginalCost C t ≤ C 0 (t + 1) - C 0 t) ∧
      totalProgress (lazySchedule C 2) 2 = totalProgress C 2 ∧
      discountedProgress γ (lazySchedule C 2) 2 < discountedProgress γ C 2 := by
  refine ⟨fun s _ => if s = 0 then 1 else 0, ?_, ?_, ?_, ?_⟩
  · intro s t
    dsimp only
    split_ifs <;> norm_num
  · intro t _
    simp [marginalCost]
  · rw [totalProgress, totalProgress, sum_range_succ, sum_range_one, sum_range_succ, sum_range_one]
    simp [stepReward, lazySchedule]
  · rw [discountedProgress, discountedProgress, sum_range_succ, sum_range_one, sum_range_succ,
      sum_range_one]
    simpa [stepReward, lazySchedule] using h1

/-! ## Part 4 — the sign of beauty (the one wording correction), and a remark -/

/-- **Sign lemma, full pointwise form (thin).** One line of ordered-field
    arithmetic: `k a - k b` is positive iff `k > 0` and `b < a`, or `k < 0`
    and `a < b`. Nothing in it mentions a compressor, time, data or beauty,
    and the name says no more than the statement; the reading (beauty `k`
    times a bit count) is supplied by the next three lemmas. -/
theorem scaled_difference_pos_iff (k a b : ℝ) :
    0 < k * a - k * b ↔ (0 < k ∧ b < a) ∨ (k < 0 ∧ a < b) := by
  have e : k * a - k * b = k * (a - b) := by ring
  rw [e, mul_pos_iff]
  constructor
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩)
    · left; exact ⟨h1, by linarith⟩
    · right; exact ⟨h1, by linarith⟩
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩)
    · left; exact ⟨h1, by linarith⟩
    · right; exact ⟨h1, by linarith⟩

/-- **The sign of the proportionality constant (thin).** If beauty is `c`
    times the bit count `L` and the compressor strictly improves at step `t`
    (`L (t + 1) < L t`), the forward difference of beauty is positive exactly
    when `c < 0`. An instance of `scaled_difference_pos_iff`. -/
theorem interestingness_pos_iff_neg_constant (c : ℝ) (L : ℕ → ℝ) (t : ℕ)
    (hprog : L (t + 1) < L t) :
    0 < c * L (t + 1) - c * L t ↔ c < 0 := by
  rw [scaled_difference_pos_iff]
  constructor
  · rintro (⟨_, h2⟩ | ⟨h1, _⟩)
    · exact absurd h2 (not_lt.mpr hprog.le)
    · exact h1
  · intro hc
    exact Or.inr ⟨hc, hprog⟩

/-- **Positive constant (thin).** With beauty `c * bits`, `c > 0`, the forward
    difference of beauty is nonnegative at every step iff the code length never
    falls. Mathlib's `monotone_nat_of_le_succ` after dividing by `c`. "Printed"
    in the name means the 2009 words "proportional to" read with a positive
    constant; the text itself does not state the sign. -/
theorem printed_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ c * L (t + 1) - c * L t) ↔ Monotone L := by
  constructor
  · intro h
    refine monotone_nat_of_le_succ (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- **Negative constant (thin).** With beauty `-(c * bits)`, `c > 0`, the
    forward difference of beauty is nonnegative at every step iff the code
    length never rises. Mathlib's `antitone_nat_of_succ_le`. "Repaired" in the
    name means the author's 2010 wording, "the negative number of bits". -/
theorem repaired_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ (-(c * L (t + 1))) - (-(c * L t))) ↔ Antitone L := by
  constructor
  · intro h
    refine antitone_nat_of_succ_le (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- **Remark (textbook exercise).** A real multiple of an integer-valued
    function of real time has derivative zero wherever it has a derivative:
    continuity plus discreteness of `ℤ` force local constancy. The remark
    rests entirely on typing the bit count as an integer; for a real-valued
    code length it says nothing, and the paper's own paragraph defers to
    discrete time. -/
theorem hasDerivAt_const_mul_intCast_eq_zero (c : ℝ) (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivAt (fun s => c * (f s : ℝ)) d t) : d = 0 := by
  by_cases hc : c = 0
  · subst hc
    have h0 : HasDerivAt (fun _ : ℝ => (0 : ℝ)) d t := by simpa using h
    exact h0.unique (hasDerivAt_const t (0 : ℝ))
  · have hcont : ContinuousAt (fun s => (f s : ℝ)) t := by
      have h1 : ContinuousAt (fun s => c⁻¹ * (c * (f s : ℝ))) t :=
        continuousAt_const.mul h.continuousAt
      have e : (fun s => c⁻¹ * (c * (f s : ℝ))) = (fun s => (f s : ℝ)) := by
        funext s
        field_simp
      rwa [e] at h1
    have hball := hcont.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
    have hev : (fun s => c * (f s : ℝ)) =ᶠ[nhds t] (fun _ => c * (f t : ℝ)) := by
      filter_upwards [hball] with s hs
      rw [Real.dist_eq] at hs
      have h1 : |f s - f t| < 1 := by exact_mod_cast hs
      have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
      have h3 : f s = f t := by omega
      simp [h3]
    have h0 : HasDerivAt (fun s => c * (f s : ℝ)) 0 t :=
      (hasDerivAt_const t (c * (f t : ℝ))).congr_of_eventuallyEq hev
    exact h.unique h0

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (totalProgress_eq_marginalCost_add_endpoints)
#check (compare_schedules)
#check (procrastination_gap)
#check (discount_reverses_for_every_gamma)
#check (interestingness_pos_iff_neg_constant)

/-- The identity at `ℤ` (bits) and at `ℝ` (nats): one statement, two instances. -/
example (C : ℕ → ℕ → ℤ) (n : ℕ) :
    totalProgress C n = ∑ t ∈ range n, marginalCost C t + C 0 0 - C n n :=
  totalProgress_eq_marginalCost_add_endpoints C n
example (C : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress C n = ∑ t ∈ range n, marginalCost C t + C 0 0 - C n n :=
  totalProgress_eq_marginalCost_add_endpoints C n

/-- Concrete table over `ℤ`: `C s t = 2t` under the initial compressor and `t`
    afterwards, horizon 2. The eager learner earns 1, the lazy one 2. -/
example : totalProgress (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 2 = 1 := by
  simp [totalProgress, stepReward, sum_range_succ]
example :
    totalProgress (lazySchedule (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 2) 2 = 2 := by
  rw [lazySchedule_totalProgress]
  simp

/-- The termwise sufficient condition ("no compressor predicts the next symbol
    worse than the initial one") recovered as an instance of
    `worse_online_earns_more`. -/
example {R : Type*} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]
    (C : ℕ → ℕ → R) (n : ℕ)
    (hhelp : ∀ t, t < n → marginalCost C t ≤ C 0 (t + 1) - C 0 t) :
    totalProgress C n ≤ totalProgress (lazySchedule C n) n :=
  worse_online_earns_more C (lazySchedule C n) n (lazySchedule_zero_zero C n)
    (lazySchedule_final C n)
    (fun t ht => by rw [lazySchedule_marginalCost C n t ht]; exact hhelp t ht)

/-- Control: that termwise condition is not necessary. Per-symbol costs
    10, 11, 0 under compressors 0, 1, 2+: compressor 1 is worse than
    compressor 0, yet the lazy schedule still earns strictly more. -/
example :
    totalProgress (fun s t => (if s = 0 then 10 else if s = 1 then 11 else 0) * (t : ℤ)) 3
      < totalProgress (lazySchedule
          (fun s t => (if s = 0 then 10 else if s = 1 then 11 else 0) * (t : ℤ)) 3) 3 := by
  rw [lazySchedule_totalProgress]
  simp [totalProgress, stepReward, sum_range_succ]

/-- A frozen additive code earns zero whatever it charges. -/
example (c : ℕ → ℝ) (m : ℝ) (n : ℕ) :
    totalProgress (addCode (fun _ => m) (fun (_ : ℕ) i => c i)) n = 0 :=
  constant_predictor_earns_zero _ (fun _ _ _ => rfl) n

/-- Fixed data, three steps: scores 5, 4, 4, 1 telescope to `5 - 1`. -/
example : totalProgress (fun s (_ : ℕ) => ((if s = 0 then 5 else if s = 3 then 1 else 4 : ℤ))) 3
    = 4 := by
  rw [totalProgress_fixed_data]
  simp

/-- Sign: with `L t = 10 - t` (one bit saved per step) beauty `-L` rises and
    beauty `+L` does not. -/
example : 0 < (-1 : ℝ) * (fun t : ℕ => (10 : ℝ) - t) (0 + 1) - (-1) * (fun t : ℕ => (10 : ℝ) - t) 0 :=
  (interestingness_pos_iff_neg_constant (-1) (fun t : ℕ => (10 : ℝ) - t) 0 (by norm_num)).mpr
    (by norm_num)
example : ¬ 0 < (1 : ℝ) * (fun t : ℕ => (10 : ℝ) - t) (0 + 1) - 1 * (fun t : ℕ => (10 : ℝ) - t) 0 :=
  fun h => by
    have := (interestingness_pos_iff_neg_constant 1 (fun t : ℕ => (10 : ℝ) - t) 0
      (by norm_num)).mp h
    norm_num at this

/-- Discount one half: for the one-switch learner, deferring from step 1 to
    step 2 does not pay (`1 < (1/2) * 2` is false), while undiscounted it does. -/
example (n : ℕ) (hn : 1 < n) :
    ¬ (discountedProgress (1 / 2) (switchCode 1 0 1) n
        < discountedProgress (1 / 2) (switchCode 1 0 2) n) := fun h => by
  have := (discounted_switch_deferral_iff (1 / 2) 1 0 0 n (by norm_num) (by norm_num) hn).mp h
  norm_num at this
example (n : ℕ) (hn : 1 < n) :
    totalProgress (switchCode 1 0 1) n < totalProgress (switchCode 1 0 2) n :=
  undiscounted_switch_deferral_pays 1 0 0 n (by norm_num) hn

/-- The strict reversal on numbers (the scoping pass's first counter-model):
    one-switch learner, horizon 2, discount 1/4. Undiscounted the lazy schedule
    earns 2 against 1; discounted it earns 1/2 against 1. -/
example :
    totalProgress (switchCode 1 0 1) 2 = 1 ∧
    totalProgress (lazySchedule (switchCode 1 0 1) 2) 2 = 2 ∧
    discountedProgress (1 / 4) (switchCode 1 0 1) 2 = 1 ∧
    discountedProgress (1 / 4) (lazySchedule (switchCode 1 0 1) 2) 2 = 1 / 2 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact (discountedProgress_one _ _).symm.trans
      ((discountedProgress_switchCode 1 1 0 0 2 (by norm_num)).trans (by norm_num))
  · rw [lazySchedule_totalProgress]
    norm_num [switchCode, addCode]
  · exact (discountedProgress_switchCode (1 / 4) 1 0 0 2 (by norm_num)).trans (by norm_num)
  · rw [discountedProgress_lazySchedule]
    norm_num [switchCode, addCode]

/-- `discount_reverses_for_every_gamma` instantiated at discount one half. -/
example : ∃ (n : ℕ) (C : ℕ → ℕ → ℝ), (∀ s t, 0 ≤ C s t) ∧
    (∀ t, t < n → marginalCost C t ≤ C 0 (t + 1) - C 0 t) ∧
    totalProgress C n < totalProgress (lazySchedule C n) n ∧
    discountedProgress (1 / 2) (lazySchedule C n) n < discountedProgress (1 / 2) C n :=
  discount_reverses_for_every_gamma (1 / 2) (by norm_num) (by norm_num)

/-- The remark at `c = 1`: an integer-valued function of real time has
    derivative zero wherever it has one. -/
example (f : ℝ → ℤ) (t d : ℝ) (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 :=
  hasDerivAt_const_mul_intCast_eq_zero 1 f t d (by simpa using h)

end PhysProof.InformationTheory.CompressionProgress

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.InformationTheory.CompressionProgress
assert_no_sorry totalProgress_eq_marginalCost_add_endpoints
assert_no_sorry totalProgress_fixed_data
assert_no_sorry constant_predictor_earns_zero
assert_no_sorry compare_schedules
assert_no_sorry lazySchedule_zero_zero
assert_no_sorry lazySchedule_final
assert_no_sorry lazySchedule_marginalCost
assert_no_sorry lazySchedule_totalProgress
assert_no_sorry procrastination_gap
assert_no_sorry addCode_marginalCost
assert_no_sorry totalProgress_addCode
assert_no_sorry procrastination_iff
assert_no_sorry procrastination_strict_iff
assert_no_sorry worse_online_earns_more
assert_no_sorry sandbagging_fixed_endpoints
assert_no_sorry discountedProgress_one
assert_no_sorry switchCode_stepReward
assert_no_sorry discountedProgress_switchCode
assert_no_sorry discounted_switch_deferral_iff
assert_no_sorry undiscounted_switch_deferral_pays
assert_no_sorry deferral_stops_paying
assert_no_sorry switch_deferral_stops_paying
assert_no_sorry discountedProgress_lazySchedule
assert_no_sorry discount_reverses_for_every_gamma
assert_no_sorry discount_reverses_every_gamma_horizon_two
assert_no_sorry scaled_difference_pos_iff
assert_no_sorry interestingness_pos_iff_neg_constant
assert_no_sorry printed_sign_interest_nonneg_iff
assert_no_sorry repaired_sign_interest_nonneg_iff
assert_no_sorry hasDerivAt_const_mul_intCast_eq_zero
assert_pure_kernel totalProgress_eq_marginalCost_add_endpoints
assert_pure_kernel totalProgress_fixed_data
assert_pure_kernel constant_predictor_earns_zero
assert_pure_kernel compare_schedules
assert_pure_kernel lazySchedule_zero_zero
assert_pure_kernel lazySchedule_final
assert_pure_kernel lazySchedule_marginalCost
assert_pure_kernel lazySchedule_totalProgress
assert_pure_kernel procrastination_gap
assert_pure_kernel addCode_marginalCost
assert_pure_kernel totalProgress_addCode
assert_pure_kernel procrastination_iff
assert_pure_kernel procrastination_strict_iff
assert_pure_kernel worse_online_earns_more
assert_pure_kernel sandbagging_fixed_endpoints
assert_pure_kernel discountedProgress_one
assert_pure_kernel switchCode_stepReward
assert_pure_kernel discountedProgress_switchCode
assert_pure_kernel discounted_switch_deferral_iff
assert_pure_kernel undiscounted_switch_deferral_pays
assert_pure_kernel deferral_stops_paying
assert_pure_kernel switch_deferral_stops_paying
assert_pure_kernel discountedProgress_lazySchedule
assert_pure_kernel discount_reverses_for_every_gamma
assert_pure_kernel discount_reverses_every_gamma_horizon_two
assert_pure_kernel scaled_difference_pos_iff
assert_pure_kernel interestingness_pos_iff_neg_constant
assert_pure_kernel printed_sign_interest_nonneg_iff
assert_pure_kernel repaired_sign_interest_nonneg_iff
assert_pure_kernel hasDerivAt_const_mul_intCast_eq_zero
end PhysProof.InformationTheory.CompressionProgress
-- ============================================================

/-! ##########################################################################################
    REVIEWER CHECKS (m1 adversarial review, 2026-10-05). Everything above this line is a verbatim
    copy of the staged module after repair. NOT library code; evidence only.
    ########################################################################################## -/

namespace PhysProof.InformationTheory.CompressionProgress.Review

open Finset PhysProof.InformationTheory.CompressionProgress

/-! R-A. The statement of `discount_reverses_for_every_gamma` AS RECEIVED (no undiscounted
conjunct) is a corollary of the horizon-two statement the file grades "thin": take `n = 2`.
It does not even need `0 < γ`. -/
theorem received_statement_follows_from_horizon_two (γ : ℝ) (h1 : γ < 1) :
    ∃ (n : ℕ) (C : ℕ → ℕ → ℝ), (∀ s t, 0 ≤ C s t) ∧
      (∀ t, t < n → marginalCost C t ≤ C 0 (t + 1) - C 0 t) ∧
      discountedProgress γ (lazySchedule C n) n < discountedProgress γ C n := by
  obtain ⟨C, hnn, hh, _, hd⟩ := discount_reverses_every_gamma_horizon_two γ h1
  exact ⟨2, C, hnn, hh, hd⟩

/-! R-B. The conjunct added in review excludes the horizon-two table: its undiscounted totals
tie, so the repaired statement is not obtained from that witness. -/
theorem horizon_two_table_is_a_tie :
    ¬ (totalProgress (fun s (_ : ℕ) => if s = 0 then (1 : ℝ) else 0) 2
        < totalProgress (lazySchedule (fun s (_ : ℕ) => if s = 0 then (1 : ℝ) else 0) 2) 2) := by
  rw [lazySchedule_totalProgress]
  simp [totalProgress, stepReward]

/-! R-C. Degenerate horizons: at `n = 0` and `n = 1` the lazy and the given schedule are paid
identically at every discount, so any witness of a reversal has horizon at least two. -/
theorem no_reversal_at_horizon_le_one (γ : ℝ) (C : ℕ → ℕ → ℝ) :
    discountedProgress γ (lazySchedule C 0) 0 = discountedProgress γ C 0 ∧
    discountedProgress γ (lazySchedule C 1) 1 = discountedProgress γ C 1 := by
  constructor
  · simp [discountedProgress]
  · simp [discountedProgress, stepReward, lazySchedule]

/-! R-D. Two-index identity: trivial cases, and one non-degenerate table on which the two
sides are computed independently of the theorem (`C s t = (3 - s) t + s`, horizon 3: both 3). -/
example (C : ℕ → ℕ → ℤ) : totalProgress C 0 = 0 := by simp [totalProgress]
example (C : ℕ → ℕ → PUnit) (n : ℕ) : totalProgress C n = 0 := Subsingleton.elim _ _
theorem identity_both_sides_computed :
    totalProgress (fun s t => (3 - (s : ℤ)) * (t : ℤ) + (s : ℤ)) 3 = 3 ∧
    (∑ t ∈ range 3, marginalCost (fun s t => (3 - (s : ℤ)) * (t : ℤ) + (s : ℤ)) t)
        + (fun s t => (3 - (s : ℤ)) * (t : ℤ) + (s : ℤ)) 0 0
        - (fun s t => (3 - (s : ℤ)) * (t : ℤ) + (s : ℤ)) 3 3 = 3 := by
  constructor
  · norm_num [totalProgress, stepReward, sum_range_succ]
  · norm_num [marginalCost, sum_range_succ]

/-! R-E. Schedule comparison: hypotheses of the strict form jointly satisfiable, gap computed
independently (`C s t = 2t` then `t`, horizon 2: eager 1, lazy 2, summed online saving 1). -/
theorem gap_both_sides_computed :
    totalProgress (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 2 = 1 ∧
    totalProgress (lazySchedule (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 2) 2 = 2 ∧
    (∑ t ∈ range 2, (((fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 0 (t + 1)
        - (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) 0 t)
        - marginalCost (fun s t => if s = 0 then 2 * (t : ℤ) else (t : ℤ)) t)) = 1 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [totalProgress, stepReward, sum_range_succ]
  · simp [totalProgress, stepReward, lazySchedule, sum_range_succ]
  · simp [marginalCost, sum_range_succ]

/-! R-F. `sandbagging_fixed_endpoints`: the hypothesis `2 ≤ n` is load-bearing. At horizon 1
with both endpoints pinned the total is determined, so the conclusion fails. -/
theorem sandbagging_needs_two_steps :
    ¬ ∀ (ℓinit ℓfinal : ℕ → ℝ) (B : ℝ), ∃ ℓ : ℕ → ℕ → ℝ, (∀ i, ℓ 0 i = ℓinit i) ∧
        (∀ i, ℓ 1 i = ℓfinal i) ∧ B < totalProgress (addCode (fun _ => 0) ℓ) 1 := by
  intro h
  obtain ⟨ℓ, h0, h1, hB⟩ := h (fun _ => 0) (fun _ => 0) 0
  rw [totalProgress_addCode] at hB
  simp [h0, h1] at hB

/-! R-G. Sign lemma: `c = 0` gives false on both sides; the progress hypothesis is
load-bearing (constant `L`, `c = -1`: left side false, right side true). -/
example (L : ℕ → ℝ) (t : ℕ) (h : L (t + 1) < L t) :
    ¬ (0 < (0 : ℝ) * L (t + 1) - 0 * L t) ∧ ¬ ((0 : ℝ) < 0) := by
  have := (interestingness_pos_iff_neg_constant 0 L t h)
  constructor
  · simp
  · exact lt_irrefl 0
theorem sign_lemma_needs_progress :
    ¬ ((0 : ℝ) < (-1) * (fun _ : ℕ => (5 : ℝ)) (0 + 1) - (-1) * (fun _ : ℕ => (5 : ℝ)) 0
        ↔ (-1 : ℝ) < 0) := by
  norm_num

/-! R-H. The derivative remark: hypothesis satisfiable (a constant integer-valued function
has derivative 0), and the integer typing is load-bearing (real-valued `s ↦ s` has
derivative 1). -/
example (c t : ℝ) : HasDerivAt (fun s : ℝ => c * (((fun _ : ℝ => (3 : ℤ)) s : ℤ) : ℝ)) 0 t := by
  simpa using hasDerivAt_const t (c * 3)
example : HasDerivAt (fun s : ℝ => s) 1 0 := hasDerivAt_id 0

/-! R-I. `deferral_stops_paying`: the hypothesis `γ < 1` is load-bearing (false at `γ = 1`). -/
theorem deferral_never_stops_at_one :
    ¬ ∃ J : ℕ, ∀ j : ℕ, J ≤ j → ¬ ((j : ℝ) + 1 < 1 * ((j : ℝ) + 2)) := by
  rintro ⟨J, hJ⟩
  exact hJ J le_rfl (by linarith)

end PhysProof.InformationTheory.CompressionProgress.Review

namespace PhysProof.InformationTheory.CompressionProgress
#print axioms totalProgress_eq_marginalCost_add_endpoints
#print axioms totalProgress_fixed_data
#print axioms constant_predictor_earns_zero
#print axioms compare_schedules
#print axioms lazySchedule_zero_zero
#print axioms lazySchedule_final
#print axioms lazySchedule_marginalCost
#print axioms lazySchedule_totalProgress
#print axioms procrastination_gap
#print axioms addCode_marginalCost
#print axioms totalProgress_addCode
#print axioms procrastination_iff
#print axioms procrastination_strict_iff
#print axioms worse_online_earns_more
#print axioms sandbagging_fixed_endpoints
#print axioms discountedProgress_one
#print axioms switchCode_stepReward
#print axioms discountedProgress_switchCode
#print axioms discounted_switch_deferral_iff
#print axioms undiscounted_switch_deferral_pays
#print axioms deferral_stops_paying
#print axioms switch_deferral_stops_paying
#print axioms discountedProgress_lazySchedule
#print axioms discount_reverses_for_every_gamma
#print axioms discount_reverses_every_gamma_horizon_two
#print axioms scaled_difference_pos_iff
#print axioms interestingness_pos_iff_neg_constant
#print axioms printed_sign_interest_nonneg_iff
#print axioms repaired_sign_interest_nonneg_iff
#print axioms hasDerivAt_const_mul_intCast_eq_zero
#print axioms Review.received_statement_follows_from_horizon_two
#print axioms Review.horizon_two_table_is_a_tie
#print axioms Review.no_reversal_at_horizon_le_one
#print axioms Review.identity_both_sides_computed
#print axioms Review.gap_both_sides_computed
#print axioms Review.sandbagging_needs_two_steps
#print axioms Review.sign_lemma_needs_progress
#print axioms Review.deferral_never_stops_at_one
end PhysProof.InformationTheory.CompressionProgress

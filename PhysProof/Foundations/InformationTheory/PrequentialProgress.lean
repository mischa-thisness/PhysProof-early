/- @dashboard
id: prequential_progress
label: Prequential Progress (per-symbol codes, dark room)
phase: 10
difficulty: easy
blocks:
blockedBy: compression_progress, bayes_mixture, info_joint_distribution, cross_entropy_kl, shannon_entropy
witness_level: intended
domain: information_theory
desc: Compression-progress reward for a learner that codes its own growing history symbol by symbol. ONE definition set — symCount, empirical (the type of a history), codeLen (code length of the first t symbols under the model held at step s) — with the reward and the total taken from CompressionProgress (stepReward (codeLen q x), totalProgress); total_reward_eq (online code length minus final-model code length) is derived from its two-index identity. (1) METHOD OF TYPES: codeLen_eq_mul_crossEntropy and stepReward_eq_crossEntropy_drop (the reward is t + 1 times a cross-entropy drop, no hypothesis); the KL form only under absolute continuity. (2) MAXIMUM LIKELIHOOD: stepReward_genuine_ml — at a step whose newest symbol was seen before, the reward of the empirical-law learner is (t + 1) · KL(new estimate ‖ old estimate); controls show it fails at a first-seen symbol and for the Laplace learner, and that the reward is signed. (3) REGRET: under absolute continuity the total is at most the regret against the best static code, with equality iff the final model is the empirical law. (4) COUNTS: the reward is a |α|-term sum over symbol counts. (5) THE DARK ROOM AS A TABLE OF CONVENTIONS for the Laplace learner on the all-zeros stream, its code derived from codeLen: real-valued uncharged lengths pay between (t+1)/(t+2)^2 and 1/(t+3) per step, total in [log(n+1) - 1, log(n+1)]; whole bits pay exactly 0 at every t ≥ 3 (the rewards of step 4 on); charging the learner's counter makes the net negative at every step, total in [-1, 0]. The joke count law is well-foundedness of ℕ. Textbook throughout; no correction of the paper.
relevance: Schmidhuber's 2009 paper pays a curious agent the "number of saved bits" (S2) and leaves open how to compute progress "without frequent expensive compressor performance evaluations on the entire history" (S6). For per-symbol codes this module gives the exact answer (counts suffice), relates the long version's eq. (5) reward to the 1995 Kullback-Leibler reward at steps whose new model is the empirical law (for the maximum-likelihood plug-in, every repeat-symbol step) and shows the relation fails for the Laplace learner, and replaces the scoping pass's "the dark room pays at every step" with a statement about conventions under which the paper's sentence that the dark room is boring holds. A later module imports symCount, empirical and codeLen.
diffRationale: Easy. The method of types is a fiberwise regrouping (Finset.card_eq_sum_card_fiberwise, Finset.sum_fiberwise_of_maps_to); the total is the CompressionProgress identity; the KL and regret forms are the in-tree Gibbs lemmas extended to absolute continuity (klDivD_nonneg_of_absolutelyContinuous, Bayes.klDivD_eq_zero_iff_of_ac); the dark-room bounds are log x ≤ x - 1 and 1 - 1/x ≤ log x; the whole-bit statement uses the nine-digit bounds on log 2. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), S2, S3.5, S3.13, S4.3, S5, S6; Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2, Appendix A.5 eq. (5); Storck, Hochreiter, Schmidhuber, "Reinforcement Driven Information Acquisition in Nondeterministic Environments", Proc. ICANN'95, vol. 2, pages 159-164. EC2 & CIE, Paris, 1995
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, ... (J. SICE 48(1)) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360 v2) | https://arxiv.org/pdf/0812.4360 | paper
  - Storck, Hochreiter & Schmidhuber 1995, Reinforcement Driven Information Acquisition in Nondeterministic Environments (author copy) | https://people.idsia.ch/~juergen/icann95new.pdf | paper
-/

/- NARRATIVE
Schmidhuber's 2009 paper pays a curious agent for compression progress, "the
number of saved bits" (S2). The long version prints the reward as eq. (5) of
its Appendix A.5 (arXiv:0812.4360 v2):
"r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))]",
"most obvious is f(a, b) = a - b", and "both the old and the new compressor
have to be tested on the same data, namely, the history so far". (Quotations
of the 2009 paper in this file omit its numeric reference markers.) This module reads that reward on the agent's own growing
history for one model class: per-symbol codes. A learner is a sequence of
laws `q s` on a finite alphabet, the data is a stream `x`, and `codeLen q x s
t` is the code length, in nats, of the first `t` symbols when each is coded at
`-log q_s`. The reward of step `t + 1` is `stepReward (codeLen q x) t` and the
lifetime total is `totalProgress (codeLen q x) n`, both from
`CompressionProgress`; `total_reward_eq` is that module's two-index identity
read for this code: the total is the online ("prequential", in Dawid's term;
not consulted at source) code length `∑ -log q_t(x t)` minus the code length
of the whole history under the final model. The long version's own primary
measure is the length of a program (its eq. (3)), which charges the model; a
per-symbol code charges nothing for it. That choice is this module's, and the
third column of the dark-room table below is what changes when the model is
charged.

THE CROSS-ENTROPY DROP. `codeLen_eq_mul_crossEntropy` is the method of types
(textbook; Cover and Thomas, Elements of Information Theory, not consulted at
source): under one fixed model a history costs its length times the cross
entropy of its empirical law against the model. So the reward of step `t + 1`
is `t + 1` times the drop of that cross entropy from the old model to the new
one (`stepReward_eq_crossEntropy_drop`), for every learner and every history.
That is a rewrite of a textbook identity, not a new fact. The entropy of the
empirical law cancels from the difference, which gives the
Kullback-Leibler form `stepReward_eq_kl_drop_of_ac`. That form needs absolute
continuity, because the tree's `log 0 = 0` arithmetic would otherwise make the
cancellation false, and its divergence is of the empirical law against the
model.

THE MAXIMUM-LIKELIHOOD PLUG-IN. S4.3 describes the 1995 variant whose reward is
the Kullback-Leibler distance "between the learning predictor's subjective
probability distributions before and after new observations", and S5 lists it
beside the saved number of bits as examples of a learning-progress measure
("for example ... or ... or something similar"). The 1995 paper (Storck,
Hochreiter and Schmidhuber) takes maximum-likelihood estimates of a transition
row and, in its Kullback-Leibler variant, sums `p*(t+1) ln(p*(t+1) / p*(t))`
with the terms where either estimate is zero set to zero. For the learner whose
model is always the empirical law, `stepReward_genuine_ml` says that at a step
whose newest symbol was seen before, the saved-bits reward is exactly `t + 1`
times the divergence of the new estimate from the old. Three controls bound
that identity. At a first-seen symbol it fails
(`genuine_ml_identity_fails_at_first_seen_symbol`): the true divergence is
infinite and the tree's arithmetic gives a junk value. For the Laplace learner
it fails (`laplace_reward_ne_history_times_kl_new_old`). And the saved-bits
reward is signed while a divergence is not
(`reward_negative_while_models_differ`). So in this file "the two measures
differ by the history length" is proved only at a step whose new model is the
empirical law of the history and whose old model rules out none of its symbols
(`stepReward_eq_mul_kl_of_new_model_empirical`); for the maximum-likelihood
plug-in that covers every repeat-symbol step (`stepReward_genuine_ml`).
`per_symbol_gain_and_history_saving_disagree` is a hand-built witness that
per-symbol log-probability gain and whole-history saving can rank two steps in
opposite orders; in the paper's own currency (bits saved on the history) the
later step really does save more.

REGRET. `total_reward_le_static_regret_of_ac` and
`total_reward_eq_static_regret_iff_of_ac`: if the final model rules out no
observed symbol, the lifetime reward is at most the online code length minus
`n` times the empirical entropy (the regret against the best static code in
hindsight), with equality exactly when the final model is the empirical law.
Textbook individual-sequence coding. The two controls show the support
hypothesis cannot simply be dropped.

COUNTS. Among its outlook items S6 asks how "learning progress measures can be
computed both accurately and efficiently, without frequent expensive compressor
performance evaluations on the entire history so far". For per-symbol codes
`stepReward_eq_sum_counts` answers exactly: the reward is a sum of `|α|` terms,
each a symbol count times a surprisal drop, and
`stepReward_depends_only_on_counts` makes the counts a sufficient statistic.
The same fact says that nothing here sees the order of the data.

THE DARK ROOM IS A STATEMENT ABOUT CONVENTIONS. S3.5: "A vision-based agent
that always stays in the dark will experience an extremely compressible, soon
totally predictable history of unchanging visual inputs", and "In both cases
the data is boring as it does not allow for further compression progress." The
paper fixes no compressor. Take the Laplace (add-one) learner on the all-zeros
binary stream; its dark-room code `darkCode` is `codeLen` of that learner, with
the closed form `t · log((s+2)/(s+1))` proved (`darkCode_eq`). This learner
never assigns the seen symbol probability one, so it never becomes "totally
predictable", and the answer depends on how lengths are counted:

  (i) real-valued lengths, model uncharged: the reward is positive at every
      step, between `(t+1)/(t+2)^2` and `1/(t+3)` nats
      (`dark_real_reward_pos`, `dark_real_reward_ge`, `dark_real_reward_le`),
      and the total is `log(n+1) - n log((n+2)/(n+1))`, in
      `[log(n+1) - 1, log(n+1)]` (`dark_real_total`,
      `dark_real_total_bracket`): a harmonic rate;
  (ii) whole bits: for every `t ≥ 3` the length-`(t+1)` history costs 2 bits
      under both the old and the new model, so the reward is exactly 0 for
      every `t ≥ 3`, i.e. from step 4 on (`dark_integer_bits_eq_two`,
      `dark_integer_bits_zero`); in the paper's unit the sentence holds for
      this learner from step 4 on;
  (iii) two-part code, the learner's counter charged `log(s+1)` nats: the net
      reward is negative at every step and the lifetime net lies in `[-1, 0]`
      (`dark_two_part_net_neg`, `dark_two_part_total`); the upper bound
      `log(n+1)` of column (i) is exactly the charge for the final counter.

None of the three columns corrects the paper; they say which conventions make
the dark room pay a vanishing rate, nothing, or a loss.

THE KNOWN JOKE. S3.13: "Once a joke is known, however, it is not funny any
more, because additional compression progress is impossible." For whole-bit
code lengths of a fixed datum that never increase, `card_strict_descents_add_le`
and `nat_code_eventually_constant` say there are finitely many strict descents
and the length is eventually constant: well-foundedness of `ℕ`, with "known"
meaning "past the last strict descent". The Laplace learner retelling one
symbol has real-valued progress at every retelling
(`laplace_joke_real_progress_pos`) that sums to less than `log 2`
(`laplace_joke_real_total`), and zero whole-bit progress at every retelling
(`laplace_joke_whole_bit_reward_zero`).

WHAT IS NOT CLAIMED. (1) No novelty and no priority: the method of types, the
regret identity, the maximum-likelihood divergence and the logarithmic
redundancy of the Laplace estimator are textbook (the last from the
universal-coding literature, not consulted at source); the dark-room table is
arithmetic on one learner. (2) No correction of the paper: the paper never says
its two measures are interchangeable, and its dark-room sentence holds in whole
bits for the learner used here from step 4 on. (3) One model class: memoryless
per-symbol codes, where only symbol counts matter; nothing about sequence
prediction, programs, Kolmogorov complexity, actions, control or expectations.
(4) One learner on one stream for the dark room; `log(s+1)` in column (iii) is
not itself a prefix-code length for the natural numbers; "whole bits" rounds
the whole history's code length up, not each symbol's; and of the whole-bit
rewards for `t < 3` only the one at `t = 1` (one bit, an inline example) is
stated. (5) `lateLearner` and `awayLearner` are hand-built tables, not learning
rules. (6) Natural logarithms throughout except where a statement divides by
`log 2`; the tree's `klDivD` and `infoContent` use `log 0 = 0`, and every
identity that would be false under that junk value carries an
absolute-continuity or repeat-symbol hypothesis, with a control showing the
hypothesis is needed.
-/

/- PLAIN
A weather watcher keeps a diary and a forecasting rule, and each evening may
improve the rule. Her pay for the evening is how much shorter the whole diary
gets when every past day is rewritten in the improved shorthand. For this kind
of diary the pay never needs the diary itself, only a tally of how many sunny,
rainy and cloudy days it holds. Now lock her in a cellar where every day reads
"dark". Her rule "dark again, with odds (days+1) in (days+2)" keeps getting
surer and never certain. Count the diary in fractions of a page and she earns
a sliver every night, slivers that shrink like one over the number of days.
Count it in whole pages and from the fourth night the diary is two pages under
the old rule and two under the new, so she earns nothing. Make her pay for the
chalk tally on the wall that her rule depends on and every night is a small
loss. The cellar is "boring" or "faintly rewarding" depending on the
accountant's rules, not on the cellar.
confidence: 70
breaks: real code lengths here are in nats and the "pages" are bits rounded up, so the 2-page figure is specific to this rule from day 4 on; the tally-on-the-wall charge log(days+1) is not a genuine prefix code; the forecaster codes every day independently, so the order of the days never matters, which is not true of real forecasting.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="8" x2="8" y2="72" stroke="var(--text3)"/>
  <line x1="8" y1="40" x2="76" y2="40" stroke="var(--text3)"/>
  <path d="M10 14 Q22 30 36 34 T74 38" stroke="var(--green)"/>
  <path d="M10 26 L24 26 L24 40 L74 40" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <path d="M10 52 Q24 46 40 45 T74 43" stroke="var(--red)"/>
  <text x="56" y="30" font-size="6" fill="var(--green)" stroke="none">real</text>
  <text x="50" y="36" font-size="6" fill="var(--amber)" stroke="none">bits</text>
  <text x="44" y="55" font-size="6" fill="var(--red)" stroke="none">charged</text>
  <text x="62" y="78" font-size="6" fill="var(--text3)" stroke="none">step</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "The paper under study. S2: reward is 'the number of saved bits' — `stepReward (codeLen q x)`. S3.5: the dark room — the three-convention table. S3.13: the known joke — `nat_code_eventually_constant` and the Laplace joke pair. S4.3 and S5: the Kullback-Leibler reward and the 'for example ... or' list — `stepReward_genuine_ml` and its controls. S6: 'a computable measure of the compressor's progress' and progress 'without frequent expensive compressor performance evaluations on the entire history so far' — `stepReward_eq_sum_counts`."

PAPER: Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2 (2009)
  url: https://arxiv.org/pdf/0812.4360
  "The long version. Appendix A.5 eq. (5), r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))] with f(a, b) = a - b, is the reward `stepReward` read with C = `codeLen q x`. Its eq. (3) measures a compressor by its program length, which charges the model; the per-symbol code here does not. Quotes are from v2 of the preprint; the printed proceedings version was not consulted at source."

PAPER: Storck, Hochreiter, Schmidhuber, "Reinforcement Driven Information Acquisition in Nondeterministic Environments", Proc. ICANN'95, vol. 2, pages 159-164. EC2 & CIE, Paris, 1995
  url: https://people.idsia.ch/~juergen/icann95new.pdf
  "The 1995 work S4.3 cites (author copy; the venue line is the paper's own footnote). Maximum-likelihood estimates p*_ijk(t) = c_ijk(t) / c_ij(t) of a transition row; the Kullback-Leibler variant sums p*_ijk(t + 1) ln(p*_ijk(t + 1) / p*_ijk(t)) and sets a term to zero when either estimate is zero. `stepReward_genuine_ml` relates the saved-bits reward to that divergence (for one row, at repeat-symbol steps, scaled by the history length). No DOI found; none asserted."
-/

import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.InformationTheory.JointDistribution
import PhysProof.Foundations.InformationTheory.BayesMixture
import PhysProof.Foundations.InformationTheory.CompressionProgress

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.InformationTheory.PrequentialProgress
One-line answer: for a learner that codes its own growing history symbol by
symbol, the compression-progress reward is `t + 1` times a cross-entropy drop,
is computable from symbol counts, equals `t + 1` times the divergence between
successive maximum-likelihood estimates at repeat-symbol steps, and in the dark
room pays a harmonic rate, nothing, or a loss depending on the length
convention.
## Main definitions  `symCount`, `empirical`, `codeLen`, `laplaceLearner`,
`darkStream`, `lapLoss`, `darkCode`, `darkTwoPartCode`
## Main results      `total_reward_eq` (derived from the `CompressionProgress`
identity); `codeLen_eq_mul_crossEntropy`, `stepReward_eq_crossEntropy_drop`,
`stepReward_eq_kl_drop_of_ac`; `stepReward_genuine_ml` with its three controls;
`total_reward_le_static_regret_of_ac`, `total_reward_eq_static_regret_iff_of_ac`;
`stepReward_eq_sum_counts`, `stepReward_depends_only_on_counts`;
`darkCode_eq`, `dark_real_reward_le`, `dark_real_reward_ge`,
`dark_real_total_bracket`, `dark_integer_bits_zero`, `dark_two_part_net_neg`,
`dark_two_part_total`; `nat_code_eventually_constant`,
`laplace_joke_real_progress_pos`, `laplace_joke_whole_bit_reward_zero`.
## Why this matters  It compiles the saved-bits reward of Schmidhuber 2009 for
per-symbol codes, answers the paper's S6 question about computing progress
without re-evaluating the whole history for that class, and states the dark
room as a table of conventions.
## Where it breaks   Memoryless per-symbol codes only (order of the data is
invisible); one learner on one stream for the dark room; textbook mathematics
throughout; no controller, no actions, no expectation.
Provenance: 2026-10-05, staged from the Schmidhuber 2009 scoping pass. -/

namespace PhysProof.InformationTheory.PrequentialProgress

open Real Finset
open scoped BigOperators
open PhysProof.InformationTheory.CompressionProgress
  (stepReward marginalCost totalProgress totalProgress_eq_marginalCost_add_endpoints
    totalProgress_fixed_data)

/-! ## Part 1 — symbol counts, the empirical law, and the code length -/

section Types

variable {α : Type*} [DecidableEq α]

/-- Number of occurrences of the symbol `a` among the first `n` data points
    `x 0, …, x (n - 1)`. -/
def symCount (x : ℕ → α) (n : ℕ) (a : α) : ℕ :=
  ((range n).filter (fun i => x i = a)).card

variable [Fintype α]

/-- **Bookkeeping.** The symbol counts of a length-`n` history add up to `n`. -/
theorem sum_symCount (x : ℕ → α) (n : ℕ) : ∑ a, symCount x n a = n := by
  unfold symCount
  have h := Finset.card_eq_sum_card_fiberwise (s := range n)
    (t := (Finset.univ : Finset α)) (f := x) (fun i _ => Finset.mem_univ _)
  rw [← h, card_range]

/-- Empirical law (the type) of the first `n` data points: symbol `a` gets
    weight `symCount x n a / n`. Defined only for a nonempty history. -/
noncomputable def empirical (x : ℕ → α) (n : ℕ) (hn : 0 < n) : FinDist α where
  prob := fun a => (symCount x n a : ℝ) / n
  nonneg := fun a => by positivity
  sum_one := by
    rw [← Finset.sum_div]
    have h : (∑ a, (symCount x n a : ℝ)) = n := by exact_mod_cast sum_symCount x n
    rw [h]
    exact div_self (by exact_mod_cast hn.ne')

/-- **Bookkeeping.** A sum along the first `n` data points, regrouped by
    symbol: each symbol contributes its count times its value. -/
theorem sum_range_eq_sum_symCount (x : ℕ → α) (n : ℕ) (g : α → ℝ) :
    ∑ i ∈ range n, g (x i) = ∑ a, (symCount x n a : ℝ) * g a := by
  rw [← Finset.sum_fiberwise_of_maps_to (s := range n) (t := Finset.univ) (g := x)
    (fun i _ => Finset.mem_univ _) (fun i => g (x i))]
  refine Finset.sum_congr rfl fun a _ => ?_
  have hc : ∀ i ∈ (range n).filter (fun i => x i = a), g (x i) = g a :=
    fun i hi => by rw [(Finset.mem_filter.mp hi).2]
  rw [Finset.sum_congr rfl hc, Finset.sum_const, nsmul_eq_mul]
  rfl

end Types

section Code

variable {α : Type*} [Fintype α]

/-- Code length, in nats, of the first `t` data points under the model held
    at step `s` used as a per-symbol code: `∑_{i < t} -log q_s(x i)`. With
    `C := codeLen q x`, `C s t` is the table that `CompressionProgress` calls
    "the code length of the length-`t` history under the compressor held at
    step `s`", so `stepReward (codeLen q x) t` is the long version's eq. (5)
    for this code. If `q s` gives a symbol of the history probability zero,
    the tree's `infoContent` prices it at `-log 0 = 0` nats, so the value is
    then a junk value (the honest code length is infinite); every identity
    below that the junk value would falsify carries a support hypothesis or
    concerns a learner of full support, and the controls of Part 5 use the
    junk value on purpose. -/
noncomputable def codeLen (q : ℕ → FinDist α) (x : ℕ → α) (s t : ℕ) : ℝ :=
  ∑ i ∈ range t, infoContent (q s) (x i)

/-- Definitional: the empty history costs nothing. -/
theorem codeLen_zero_length (q : ℕ → FinDist α) (x : ℕ → α) (s : ℕ) :
    codeLen q x s 0 = 0 := by
  simp [codeLen]

/-- Definitional: the marginal cost of symbol `t + 1` under the per-symbol code
    is the surprisal of that symbol under the model of the moment. -/
theorem marginalCost_codeLen (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) :
    marginalCost (codeLen q x) t = infoContent (q t) (x t) := by
  unfold marginalCost codeLen
  rw [sum_range_succ]
  ring

/-- **Total reward = online log-loss minus final log-loss (bookkeeping).**
    Summed over `n` steps, the reward equals the prequential (online) code
    length `∑_{t<n} -log q_t(x t)` minus the code length of the whole history
    under the final model. Derived from the two-index identity
    `totalProgress_eq_marginalCost_add_endpoints` of `CompressionProgress`;
    there is no probability in it. -/
theorem total_reward_eq (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) :
    totalProgress (codeLen q x) n
      = ∑ t ∈ range n, infoContent (q t) (x t) - codeLen q x n n := by
  rw [totalProgress_eq_marginalCost_add_endpoints, codeLen_zero_length]
  simp only [marginalCost_codeLen, add_zero]

/-- Definitional rewrite used by the constant-data witnesses: on a constant
    stream the step reward is (history length) times the gain in
    log-probability of the repeated symbol. -/
theorem stepReward_const_data (q : ℕ → FinDist α) (a : α) (t : ℕ) :
    stepReward (codeLen q (fun _ => a)) t
      = ((t : ℝ) + 1) * (Real.log ((q (t + 1)).prob a) - Real.log ((q t).prob a)) := by
  unfold stepReward codeLen infoContent
  simp only [Finset.sum_const, card_range, nsmul_eq_mul]
  push_cast
  ring

end Code

/-! ## Part 2 — the cross-entropy drop (method of types) and the KL forms -/

section CrossEntropy

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Method of types (content, textbook).** The code length of a nonempty
    history under one fixed model is the history length times the cross
    entropy of the history's empirical law against that model. -/
theorem codeLen_eq_mul_crossEntropy (q : ℕ → FinDist α) (x : ℕ → α) (s n : ℕ) (hn : 0 < n) :
    codeLen q x s n = n * crossEntropy (empirical x n hn) (q s) := by
  unfold codeLen
  rw [sum_range_eq_sum_symCount x n (fun a => infoContent (q s) a)]
  unfold crossEntropy
  rw [mul_neg, Finset.mul_sum, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun a _ => ?_
  change (symCount x n a : ℝ) * (- Real.log ((q s).prob a))
      = -((n : ℝ) * ((symCount x n a : ℝ) / n * Real.log ((q s).prob a)))
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  field_simp

/-- **Step reward = history length × cross-entropy drop (thin).** For every
    learner and every history, the reward of step `t + 1` is `t + 1` times the
    drop, from the old model to the new one, of the cross entropy of the
    history's empirical law against the model. No hypothesis; a two-line
    corollary of `codeLen_eq_mul_crossEntropy`. -/
theorem stepReward_eq_crossEntropy_drop (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) :
    stepReward (codeLen q x) t
      = ((t : ℝ) + 1) * (crossEntropy (empirical x (t + 1) t.succ_pos) (q t)
          - crossEntropy (empirical x (t + 1) t.succ_pos) (q (t + 1))) := by
  unfold stepReward
  rw [codeLen_eq_mul_crossEntropy q x t (t + 1) t.succ_pos,
    codeLen_eq_mul_crossEntropy q x (t + 1) (t + 1) t.succ_pos]
  push_cast
  ring

omit [DecidableEq α] in
/-- **Gibbs decomposition under absolute continuity (thin).** `H(p, q) =
    H(p) + KL(p ‖ q)` whenever `q` vanishes only where `p` does. The in-tree
    `crossEntropy_eq_H_add_kl` asks for full support of `q`. -/
theorem crossEntropy_eq_H_add_kl_of_ac (p q : FinDist α)
    (hac : ∀ i, q.prob i = 0 → p.prob i = 0) :
    crossEntropy p q = H p + klDivD p q := by
  have hterm : ∀ i ∈ (Finset.univ : Finset α),
      - (p.prob i * Real.log (q.prob i))
        = Real.negMulLog (p.prob i) + p.prob i * Real.log (p.prob i / q.prob i) := by
    intro i _
    rcases (p.nonneg i).eq_or_lt with hpi | hpi
    · rw [← hpi]; simp [Real.negMulLog]
    · have hpne : p.prob i ≠ 0 := hpi.ne'
      have hqne : q.prob i ≠ 0 := fun h0 => hpne (hac i h0)
      rw [Real.negMulLog, Real.log_div hpne hqne]; ring
  unfold crossEntropy H klDivD
  rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
  exact Finset.sum_congr rfl hterm

/-- **KL form, under absolute continuity (thin).** If neither model rules out
    a symbol that occurs in the history, the step reward is `t + 1` times the
    drop of `KL(empirical ‖ model)`. The entropy of the empirical law cancels;
    the hypotheses only make the cancellation legitimate in the tree's
    `log 0 = 0` arithmetic. The KL here is of the empirical law against the
    model, not of the new model against the old one. -/
theorem stepReward_eq_kl_drop_of_ac (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h0 : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0)
    (h1 : ∀ i, (q (t + 1)).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
    stepReward (codeLen q x) t
      = ((t : ℝ) + 1) * (klDivD (empirical x (t + 1) t.succ_pos) (q t)
          - klDivD (empirical x (t + 1) t.succ_pos) (q (t + 1))) := by
  rw [stepReward_eq_crossEntropy_drop,
    crossEntropy_eq_H_add_kl_of_ac _ _ h0, crossEntropy_eq_H_add_kl_of_ac _ _ h1]
  ring

/-- **New model = empirical law (thin).** If the model after step `t + 1` is
    the empirical law of the length-`(t+1)` history and the old model rules
    out no symbol in it, the reward is `(t + 1) · KL(empirical ‖ old model)`,
    hence nonnegative. Only the new model is constrained; the old one is
    arbitrary, so this is not by itself a statement about a
    maximum-likelihood learner (that is `stepReward_genuine_ml`). -/
theorem stepReward_eq_mul_kl_of_new_model_empirical (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (hnew : q (t + 1) = empirical x (t + 1) t.succ_pos)
    (hac : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
    stepReward (codeLen q x) t
        = ((t : ℝ) + 1) * klDivD (empirical x (t + 1) t.succ_pos) (q t) ∧
      0 ≤ stepReward (codeLen q x) t := by
  have hEq : stepReward (codeLen q x) t
      = ((t : ℝ) + 1) * klDivD (empirical x (t + 1) t.succ_pos) (q t) := by
    rw [stepReward_eq_crossEntropy_drop, hnew, crossEntropy_self',
      crossEntropy_eq_H_add_kl_of_ac _ _ hac]
    ring
  refine ⟨hEq, ?_⟩
  rw [hEq]
  exact mul_nonneg (by positivity) (klDivD_nonneg_of_absolutelyContinuous _ _ hac)

/-- **The maximum-likelihood plug-in at a repeat-symbol step (content).** For
    the learner whose model at every step `s ≥ 1` is the empirical law of the
    first `s` symbols, and every `t ≥ 1` such that the newest symbol `x t` of
    the length-`(t+1)` history already occurs among the first `t`, the
    eq.-(5) reward of step `t + 1` is `(t + 1) · KL(new model ‖ old model)`,
    the Kullback-Leibler divergence between successive maximum-likelihood
    estimates, scaled by the history length. At a step whose newest symbol
    is seen for the first time the identity fails
    (`genuine_ml_identity_fails_at_first_seen_symbol`); there the true
    divergence is infinite and the tree's `log 0 = 0` arithmetic gives a finite
    junk value. -/
theorem stepReward_genuine_ml (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) (ht : 0 < t)
    (hml : ∀ s (hs : 0 < s), q s = empirical x s hs)
    (hseen : ∃ j < t, x j = x t) :
    stepReward (codeLen q x) t
        = ((t : ℝ) + 1) * klDivD (empirical x (t + 1) t.succ_pos) (empirical x t ht) ∧
      0 ≤ stepReward (codeLen q x) t := by
  have := stepReward_eq_mul_kl_of_new_model_empirical q x t (hml _ _) ?_
  · rwa [hml t ht] at this
  · intro i hi
    rw [hml t ht] at hi
    have hc : symCount x t i = 0 := by
      have : (symCount x t i : ℝ) / t = 0 := hi
      have ht' : (t : ℝ) ≠ 0 := by exact_mod_cast ht.ne'
      have := (div_eq_zero_iff.mp this).resolve_right ht'
      exact_mod_cast this
    have hc1 : symCount x (t + 1) i = 0 := by
      unfold symCount at hc ⊢
      rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff] at hc ⊢
      intro j hj
      rcases Nat.lt_succ_iff_lt_or_eq.mp (Finset.mem_range.mp hj) with h | h
      · exact hc (Finset.mem_range.mpr h)
      · obtain ⟨k, hk, hkx⟩ := hseen
        rw [h, ← hkx]; exact hc (Finset.mem_range.mpr hk)
    change (symCount x (t + 1) i : ℝ) / ((t + 1 : ℕ) : ℝ) = 0
    rw [hc1]; simp

end CrossEntropy

/-! ## Part 3 — exact progress from symbol counts (S6, outlook item (2)) -/

section Counts

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Exact progress from counts (thin).** For a per-symbol code the reward of
    step `t + 1` is a sum of `|α|` terms, one per symbol: its count in the
    history times the drop of its surprisal from the old model to the new one.
    No pass over the history is needed once the counts are kept. This is
    `sum_range_eq_sum_symCount` read as an answer, for this model class only,
    to the paper's S6 question of computing progress "without frequent
    expensive compressor performance evaluations on the entire history". -/
theorem stepReward_eq_sum_counts (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) :
    stepReward (codeLen q x) t
      = ∑ a, (symCount x (t + 1) a : ℝ)
          * (infoContent (q t) a - infoContent (q (t + 1)) a) := by
  unfold stepReward codeLen
  rw [sum_range_eq_sum_symCount x (t + 1) (fun a => infoContent (q t) a),
    sum_range_eq_sum_symCount x (t + 1) (fun a => infoContent (q (t + 1)) a),
    ← Finset.sum_sub_distrib]
  exact Finset.sum_congr rfl fun a _ => by ring

/-- **The counts suffice (thin).** Two histories with the same symbol counts
    earn the same reward under the same pair of models, whatever the order of
    the symbols. So nothing in this module models the order of a sequence. -/
theorem stepReward_depends_only_on_counts (q : ℕ → FinDist α) (x x' : ℕ → α) (t : ℕ)
    (hcount : ∀ a, symCount x (t + 1) a = symCount x' (t + 1) a) :
    stepReward (codeLen q x) t = stepReward (codeLen q x') t := by
  rw [stepReward_eq_sum_counts, stepReward_eq_sum_counts]
  exact Finset.sum_congr rfl fun a _ => by rw [hcount a]

end Counts

/-! ## Part 4 — static regret (absolute continuity) -/

section Regret

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Total reward ≤ regret against the best static code (content,
    textbook).** If the final model rules out no symbol that occurs in the
    history, the lifetime reward is at most the online code length minus `n`
    times the entropy of the history's empirical law, i.e. at most the regret
    of the learner against the best fixed per-symbol code chosen in
    hindsight. -/
theorem total_reward_le_static_regret_of_ac (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (hac : ∀ i, (q n).prob i = 0 → (empirical x n hn).prob i = 0) :
    totalProgress (codeLen q x) n
      ≤ ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn) := by
  rw [total_reward_eq, codeLen_eq_mul_crossEntropy q x n n hn,
    crossEntropy_eq_H_add_kl_of_ac _ _ hac]
  have h3 := klDivD_nonneg_of_absolutelyContinuous _ _ hac
  have h4 : (0 : ℝ) ≤ n := by positivity
  nlinarith

/-- **Equality case (content, textbook).** Under the same absolute-continuity
    hypothesis the bound of `total_reward_le_static_regret_of_ac` is attained
    exactly when the final model is the empirical law of the history. Uses the
    equality case of Gibbs under absolute continuity,
    `Bayes.klDivD_eq_zero_iff_of_ac`. -/
theorem total_reward_eq_static_regret_iff_of_ac (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (hac : ∀ i, (q n).prob i = 0 → (empirical x n hn).prob i = 0) :
    totalProgress (codeLen q x) n
        = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)
      ↔ empirical x n hn = q n := by
  rw [total_reward_eq, codeLen_eq_mul_crossEntropy q x n n hn,
    crossEntropy_eq_H_add_kl_of_ac _ _ hac, ← Bayes.klDivD_eq_zero_iff_of_ac _ _ hac]
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  constructor
  · intro h
    have h2 : (n : ℝ) * klDivD (empirical x n hn) (q n) = 0 := by linarith
    exact (mul_eq_zero.mp h2).resolve_left hn'
  · intro h
    rw [h]
    ring

end Regret

/-! ## Part 5 — witnesses on a binary alphabet -/

/-- A coin on `Fin 2` giving outcome `0` probability `p`. -/
noncomputable def biasCoin (p : ℝ) (h0 : 0 ≤ p) (h1 : p ≤ 1) : FinDist (Fin 2) where
  prob := ![p, 1 - p]
  nonneg := fun i => by fin_cases i <;> simp <;> linarith
  sum_one := by rw [Fin.sum_univ_two]; simp

/-- The dark room: the all-zeros stream on a binary alphabet. -/
def darkStream : ℕ → Fin 2 := Function.const ℕ 0

/-- Definitional (`rfl`): every symbol of the dark room is `0`. -/
theorem darkStream_apply (i : ℕ) : darkStream i = 0 := rfl

/-- The data string `0, 1, 1, 1, …`. -/
def x01 : ℕ → Fin 2 := fun i => if i = 0 then 0 else 1

/-- **Control, thin (the counts matter).** Same pair of models, same history length,
    different counts, different reward: the sufficient statistic of
    `stepReward_depends_only_on_counts` is not trivially sufficient. The two
    histories are the constant streams `0, 0, …` and `1, 1, …` by design; the
    degenerate-witness detector's constant-lambda check flags `fun _ => 1`
    here, but a constant stream is ordinary data, and a degenerate choice
    cannot meet the conclusion (a learner that never changes earns `0` on
    every history). -/
-- degenerate-by-design: `fun _ => 1` is a constant DATA stream (one of the two
-- histories being compared), not a degenerate model; see the docstring.
theorem stepReward_counts_matter :
    ∃ (q : ℕ → FinDist (Fin 2)) (x x' : ℕ → Fin 2),
      stepReward (codeLen q x) 0 ≠ stepReward (codeLen q x') 0 := by
  let q : ℕ → FinDist (Fin 2) := fun s => if s = 0 then biasCoin (1 / 2) (by norm_num) (by norm_num)
      else biasCoin (3 / 4) (by norm_num) (by norm_num)
  have p00 : (q 0).prob 0 = 1 / 2 := by simp [q, biasCoin]
  have p01 : (q 0).prob 1 = 1 / 2 := by simp [q, biasCoin]; norm_num
  have p10 : (q (0 + 1)).prob 0 = 3 / 4 := by simp [q, biasCoin]
  have p11 : (q (0 + 1)).prob 1 = 1 / 4 := by simp [q, biasCoin]; norm_num
  refine ⟨q, darkStream, fun _ => 1, ?_⟩
  change stepReward (codeLen q (fun _ => (0 : Fin 2))) 0 ≠ _
  rw [stepReward_const_data, stepReward_const_data, p00, p01, p10, p11]
  intro h
  push_cast at h
  have h1 : Real.log (3 / 4) = Real.log (1 / 4) := by linarith
  have h2 : (3 / 4 : ℝ) = 1 / 4 :=
    Real.log_injOn_pos (by norm_num : (0 : ℝ) < 3 / 4) (by norm_num : (0 : ℝ) < 1 / 4) h1
  norm_num at h2

/-- Definitional computation for the witnesses: the empirical law of the
    first symbol of `x01` puts weight `1` on `0`. -/
lemma empirical_x01_one_zero : (empirical x01 1 one_pos).prob 0 = 1 := by
  have h : symCount x01 1 0 = 1 := by decide
  change (symCount x01 1 0 : ℝ) / ((1 : ℕ) : ℝ) = 1
  rw [h]; norm_num

/-- Definitional computation for the witnesses: the empirical law of the
    first symbol of `x01` puts weight `0` on `1`. -/
lemma empirical_x01_one_one : (empirical x01 1 one_pos).prob 1 = 0 := by
  have h : symCount x01 1 1 = 0 := by decide
  change (symCount x01 1 1 : ℝ) / ((1 : ℕ) : ℝ) = 0
  rw [h]; norm_num

/-- Definitional computation for the witnesses: the empirical law of the
    first two symbols of `x01` is uniform. -/
lemma empirical_x01_two (a : Fin 2) : (empirical x01 2 two_pos).prob a = 1 / 2 := by
  have h : symCount x01 2 a = 1 := by fin_cases a <;> decide
  change (symCount x01 2 a : ℝ) / ((2 : ℕ) : ℝ) = 1 / 2
  rw [h]; norm_num

/-- **Control, thin (the repeat-symbol hypothesis is load-bearing).** The genuine
    maximum-likelihood learner on the data `0, 1, 1, …` at the step where `1`
    is first seen: every hypothesis of `stepReward_genuine_ml` holds except
    `hseen`, and the reward is negative and differs from `(t + 1) · KL(new ‖
    old)`. The failure is the tree's junk arithmetic `log 0 = 0`, which prices
    a symbol the old model calls impossible at zero nats. -/
theorem genuine_ml_identity_fails_at_first_seen_symbol :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (t : ℕ) (ht : 0 < t),
      (∀ s (hs : 0 < s), q s = empirical x s hs) ∧ ¬ (∃ j < t, x j = x t) ∧
      stepReward (codeLen q x) t < 0 ∧
      stepReward (codeLen q x) t
        ≠ ((t : ℝ) + 1) * klDivD (empirical x (t + 1) t.succ_pos) (empirical x t ht) := by
  let q : ℕ → FinDist (Fin 2) := fun s =>
    if h : 0 < s then empirical x01 s h else empirical x01 1 one_pos
  have hq : ∀ s (hs : 0 < s), q s = empirical x01 s hs := fun s hs => by simp [q, hs]
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hR : stepReward (codeLen q x01) 1 = -(2 * Real.log 2) := by
    unfold stepReward codeLen infoContent
    rw [hq 1 one_pos, hq (1 + 1) (Nat.succ_pos 1)]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add]
    have e2 : ∀ a, (empirical x01 (1 + 1) (Nat.succ_pos 1)).prob a = 1 / 2 := empirical_x01_two
    rw [e2, e2]
    simp only [x01, if_true, show (1 : ℕ) ≠ 0 from one_ne_zero, if_false,
      empirical_x01_one_zero, empirical_x01_one_one]
    simp [Real.log_inv]
    ring
  have hK : klDivD (empirical x01 (1 + 1) (Nat.succ_pos 1)) (empirical x01 1 one_pos)
      = -(1 / 2 * Real.log 2) := by
    unfold klDivD
    rw [Fin.sum_univ_two, empirical_x01_two, empirical_x01_two, empirical_x01_one_zero,
      empirical_x01_one_one]
    simp [Real.log_inv]
  refine ⟨q, x01, 1, one_pos, hq, ?_, ?_, ?_⟩
  · rintro ⟨j, hj, hjx⟩
    have : j = 0 := by omega
    subst this
    simp [x01] at hjx
  · rw [hR]; linarith
  · rw [hR, hK]; intro h; push_cast at h; linarith

/-- **Control, thin (a support hypothesis is needed for the regret bound).** Data
    `0, 1`, a learner frozen at the point mass on `0`: the total reward is `0`
    while the claimed bound is `-2 log 2`, because the tree's `log 0 = 0`
    charges nothing for the impossible symbol. -/
theorem static_regret_bound_fails_without_support :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (n : ℕ) (hn : 0 < n),
      ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)
        < totalProgress (codeLen q x) n := by
  refine ⟨fun _ => biasCoin 1 (by norm_num) (by norm_num), x01, 2, two_pos, ?_⟩
  have hH : H (empirical x01 2 two_pos) = Real.log 2 := by
    unfold H; rw [Fin.sum_univ_two, empirical_x01_two, empirical_x01_two]
    simp [Real.negMulLog, Real.log_inv]; ring
  have hzero : totalProgress (codeLen (fun _ => biasCoin 1 (by norm_num) (by norm_num)) x01) 2
      = 0 :=
    CompressionProgress.constant_predictor_earns_zero _ (fun _ _ _ => rfl) 2
  rw [hH, hzero]
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  simp [Finset.sum_range_succ, infoContent, biasCoin, x01]
  linarith

/-- **Control, thin (absolute continuity is needed for the equality case).** One
    observed `0`, a learner frozen at the point mass on `1`: the two sides of
    `total_reward_eq_static_regret_iff_of_ac` agree (`0 = 0`, again through
    `log 0 = 0`) while the final model is not the empirical law. -/
theorem static_regret_iff_fails_without_ac :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (n : ℕ) (hn : 0 < n),
      totalProgress (codeLen q x) n
          = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn) ∧
        empirical x n hn ≠ q n := by
  let x : ℕ → Fin 2 := darkStream
  let q : ℕ → FinDist (Fin 2) := fun _ => biasCoin 0 (by norm_num) (by norm_num)
  have he0 : (empirical x 1 one_pos).prob 0 = 1 := by
    have h : symCount x 1 0 = 1 := by decide
    change (symCount x 1 0 : ℝ) / ((1 : ℕ) : ℝ) = 1
    rw [h]; norm_num
  have he1 : (empirical x 1 one_pos).prob 1 = 0 := by
    have h : symCount x 1 1 = 0 := by decide
    change (symCount x 1 1 : ℝ) / ((1 : ℕ) : ℝ) = 0
    rw [h]; norm_num
  refine ⟨q, x, 1, one_pos, ?_, ?_⟩
  · have hH : H (empirical x 1 one_pos) = 0 := by
      unfold H; rw [Fin.sum_univ_two, he0, he1]; simp
    have hzero : totalProgress (codeLen q x) 1 = 0 :=
      CompressionProgress.constant_predictor_earns_zero _ (fun _ _ _ => rfl) 1
    rw [hH, hzero]
    simp [q, x, darkStream_apply, infoContent, biasCoin]
  · intro h
    have := congrArg (fun d => d.prob 0) h
    simp only [he0] at this
    simp [q, biasCoin] at this

/-- A hand-built learner on the all-zeros stream: probability `1/8` on `0`,
    then `1/2` from step 1 to step 9, then `3/4` from step 10 on. -/
noncomputable def lateLearner : ℕ → FinDist (Fin 2) := fun t =>
  if t = 0 then biasCoin (1 / 8) (by norm_num) (by norm_num)
  else if t ≤ 9 then biasCoin (1 / 2) (by norm_num) (by norm_num)
  else biasCoin (3 / 4) (by norm_num) (by norm_num)

/-- **Per-symbol gain and history saving rank steps differently (hand-built
    witness, thin).** On the all-zeros stream, the per-symbol log-probability
    gain of `lateLearner` is larger at step 1 (`log 4`) than at step 10
    (`log (3/2)`), while the eq.-(5) reward, which re-encodes the whole stored
    history, is larger at step 10 (`10 log (3/2)` against `log 4`). Two
    measures of improvement, two orders; in the paper's own currency (bits
    saved on the history) the later step does save more. Arithmetic on one
    hand-built learner, not a maximum-likelihood or Bayes learner. -/
theorem per_symbol_gain_and_history_saving_disagree :
    (Real.log ((lateLearner 10).prob 0) - Real.log ((lateLearner 9).prob 0)
      < Real.log ((lateLearner 1).prob 0) - Real.log ((lateLearner 0).prob 0)) ∧
    stepReward (codeLen lateLearner (fun _ => (0 : Fin 2))) 0
      < stepReward (codeLen lateLearner (fun _ => (0 : Fin 2))) 9 := by
  have e0 : (lateLearner 0).prob 0 = 1 / 8 := by simp [lateLearner, biasCoin]
  have e1 : (lateLearner 1).prob 0 = 1 / 2 := by simp [lateLearner, biasCoin]
  have e9 : (lateLearner 9).prob 0 = 1 / 2 := by simp [lateLearner, biasCoin]
  have e10 : (lateLearner 10).prob 0 = 3 / 4 := by simp [lateLearner, biasCoin]
  have hA : Real.log (1 / 2 : ℝ) - Real.log (1 / 8) = Real.log 4 := by
    rw [← Real.log_div (by norm_num) (by norm_num)]; norm_num
  have hB : Real.log (3 / 4 : ℝ) - Real.log (1 / 2) = Real.log (3 / 2) := by
    rw [← Real.log_div (by norm_num) (by norm_num)]; norm_num
  have h32 : Real.log (3 / 2 : ℝ) < Real.log 4 :=
    Real.log_lt_log (by norm_num) (by norm_num)
  have h4 : Real.log 4 < 10 * Real.log (3 / 2 : ℝ) := by
    have : (10 : ℝ) * Real.log (3 / 2) = Real.log ((3 / 2 : ℝ) ^ 10) := by
      rw [Real.log_pow]; push_cast; ring
    rw [this]
    exact Real.log_lt_log (by norm_num) (by norm_num)
  refine ⟨?_, ?_⟩
  · rw [e0, e1, e9, e10, hA, hB]; exact h32
  · rw [stepReward_const_data, stepReward_const_data]
    have e1' : (lateLearner (0 + 1)).prob 0 = 1 / 2 := by simpa using e1
    have e10' : (lateLearner (9 + 1)).prob 0 = 3 / 4 := by simpa using e10
    rw [e1', e0, e10', e9, hA, hB]
    push_cast
    linarith

/-- A hand-built learner on the all-zeros stream that moves away from the
    data: probability `1/2` on `0`, then `1/4`. -/
noncomputable def awayLearner : ℕ → FinDist (Fin 2) := fun t =>
  if t = 0 then biasCoin (1 / 2) (by norm_num) (by norm_num)
  else biasCoin (1 / 4) (by norm_num) (by norm_num)

/-- **The eq.-(5) reward is signed (hand-built witness, thin).** A learner
    whose model changes, with a strictly positive Kullback-Leibler divergence
    `KL(new model ‖ old model)` (both models have full support, so the tree's
    `klDivD` is the honest divergence here), earns a strictly negative reward
    when it moves away from the data. A divergence between successive models
    of full support is never negative (`klDivD_nonneg_of_absolutelyContinuous`),
    so the two rewards are not related by a positive factor in general. -/
theorem reward_negative_while_models_differ :
    stepReward (codeLen awayLearner (fun _ => (0 : Fin 2))) 0 < 0 ∧
      awayLearner 1 ≠ awayLearner 0 ∧ 0 < klDivD (awayLearner 1) (awayLearner 0) := by
  have e0 : (awayLearner 0).prob 0 = 1 / 2 := by simp [awayLearner, biasCoin]
  have e1 : (awayLearner (0 + 1)).prob 0 = 1 / 4 := by simp [awayLearner, biasCoin]
  refine ⟨?_, ?_, ?_⟩
  · rw [stepReward_const_data, e1, e0]
    have : Real.log ((1 : ℝ) / 4) < Real.log (1 / 2) :=
      Real.log_lt_log (by norm_num) (by norm_num)
    push_cast; linarith
  · intro h
    have := congrArg (fun d => d.prob 0) h
    simp only at this
    rw [e0] at this
    have e1' : (awayLearner 1).prob 0 = 1 / 4 := by simpa using e1
    rw [e1'] at this; norm_num at this
  · have f0 : (awayLearner 0).prob 1 = 1 / 2 := by simp [awayLearner, biasCoin]; norm_num
    have e1' : (awayLearner 1).prob 0 = 1 / 4 := by simp [awayLearner, biasCoin]
    have f1 : (awayLearner 1).prob 1 = 3 / 4 := by simp [awayLearner, biasCoin]; norm_num
    unfold klDivD
    rw [Fin.sum_univ_two, e0, f0, e1', f1]
    have h1 : Real.log ((1 / 4 : ℝ) / (1 / 2)) = - Real.log 2 := by
      rw [← Real.log_inv]; norm_num
    have h2 : Real.log ((3 / 4 : ℝ) / (1 / 2)) = Real.log (3 / 2) := by norm_num
    have h3 : Real.log 2 < 3 * Real.log (3 / 2) := by
      have : (3 : ℝ) * Real.log (3 / 2) = Real.log ((3 / 2) ^ 3) := by
        rw [Real.log_pow]; norm_num
      rw [this]; exact Real.log_lt_log (by norm_num) (by norm_num)
    rw [h1, h2]; linarith

/-! ## Part 6 — the Laplace learner and the dark room: three conventions -/

section Laplace

variable {α : Type*} [Fintype α] [DecidableEq α] [Nonempty α]

/-- The Laplace (add-one, rule-of-succession) learner: after the first `s`
    data points it predicts symbol `a` with probability
    `(symCount x s a + 1) / (s + |α|)`. Its model at step `s` depends on the
    data, so `codeLen (laplaceLearner x) x` is a code table produced by an
    actual learning rule, not a free table. -/
noncomputable def laplaceLearner (x : ℕ → α) (s : ℕ) : FinDist α where
  prob := fun a => ((symCount x s a : ℝ) + 1) / ((s : ℝ) + Fintype.card α)
  nonneg := fun a => by positivity
  sum_one := by
    have hc : (0 : ℝ) < Fintype.card α := by exact_mod_cast Fintype.card_pos
    have hs : (0 : ℝ) ≤ s := Nat.cast_nonneg s
    rw [← Finset.sum_div, Finset.sum_add_distrib]
    have h : (∑ a, (symCount x s a : ℝ)) = s := by exact_mod_cast sum_symCount x s
    rw [h, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]
    exact div_self (by linarith)

end Laplace

/-- Definitional: after `s` steps of the dark room the Laplace learner gives
    the seen symbol probability `(s + 1) / (s + 2)`. -/
theorem laplaceLearner_dark_prob_zero (s : ℕ) :
    (laplaceLearner darkStream s).prob 0 = ((s : ℝ) + 1) / ((s : ℝ) + 2) := by
  have h : symCount darkStream s 0 = s := by
    simp [symCount, darkStream_apply]
  change ((symCount darkStream s 0 : ℝ) + 1) / ((s : ℝ) + Fintype.card (Fin 2)) = _
  rw [h, Fintype.card_fin]
  norm_num

/-- Definitional: after `s` steps of the dark room the Laplace learner gives
    the unseen symbol probability `1 / (s + 2)`. -/
theorem laplaceLearner_dark_prob_one (s : ℕ) :
    (laplaceLearner darkStream s).prob 1 = 1 / ((s : ℝ) + 2) := by
  have h : symCount darkStream s 1 = 0 := by
    simp [symCount, darkStream_apply]
  change ((symCount darkStream s 1 : ℝ) + 1) / ((s : ℝ) + Fintype.card (Fin 2)) = _
  rw [h, Fintype.card_fin]
  norm_num

/-- Code length, in nats, of one more `0` for the Laplace learner after `s`
    zeros: `log ((s + 2) / (s + 1))` (see `infoContent_laplace_dark`). -/
noncomputable def lapLoss (s : ℕ) : ℝ := Real.log (((s : ℝ) + 2) / ((s : ℝ) + 1))

/-- Definitional: `lapLoss s` is the in-tree surprisal of the symbol `0` under
    the Laplace learner after `s` zeros. -/
theorem infoContent_laplace_dark (s : ℕ) :
    infoContent (laplaceLearner darkStream s) 0 = lapLoss s := by
  unfold infoContent lapLoss
  rw [laplaceLearner_dark_prob_zero, ← Real.log_inv, inv_div]

/-- The dark-room code table: the Laplace learner's per-symbol code on the
    all-zeros stream, `darkCode s t = codeLen (laplaceLearner darkStream)
    darkStream s t`. The closed form is a theorem (`darkCode_eq`), not a
    definition. -/
noncomputable def darkCode : ℕ → ℕ → ℝ := codeLen (laplaceLearner darkStream) darkStream

/-- **Closed form of the dark-room code (bookkeeping).** The all-zeros history
    of length `t` under the Laplace model of step `s` costs `t · lapLoss s`
    nats. -/
theorem darkCode_eq (s t : ℕ) : darkCode s t = t * lapLoss s := by
  unfold darkCode codeLen
  simp only [darkStream_apply, infoContent_laplace_dark, Finset.sum_const, card_range, nsmul_eq_mul]

/-- Bookkeeping: `lapLoss s = log (s + 2) - log (s + 1)`. -/
theorem lapLoss_eq (s : ℕ) : lapLoss s = Real.log ((s : ℝ) + 2) - Real.log ((s : ℝ) + 1) := by
  unfold lapLoss
  rw [Real.log_div (by positivity) (by positivity)]

/-- Thin: `lapLoss s > 0`; the Laplace learner never makes the seen symbol
    certain, so it never becomes "totally predictable". -/
theorem lapLoss_pos (s : ℕ) : 0 < lapLoss s := by
  unfold lapLoss
  apply Real.log_pos
  rw [lt_div_iff₀ (by positivity)]
  linarith

/-- Thin: `lapLoss` is strictly decreasing. -/
theorem lapLoss_strictAnti : StrictAnti lapLoss := by
  apply strictAnti_nat_of_succ_lt
  intro s
  unfold lapLoss
  have hs : (0 : ℝ) ≤ s := Nat.cast_nonneg s
  apply Real.log_lt_log (by positivity)
  push_cast
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  nlinarith

/-- Bookkeeping: the dark-room reward of step `t + 1` is `(t + 1)` times the
    one-symbol saving `lapLoss t - lapLoss (t + 1)`. -/
theorem dark_stepReward_eq (t : ℕ) :
    stepReward darkCode t = ((t : ℝ) + 1) * (lapLoss t - lapLoss (t + 1)) := by
  unfold stepReward
  rw [darkCode_eq, darkCode_eq]
  push_cast
  ring

/-! ### Convention (i): real-valued lengths, model uncharged -/

/-- **Real-valued, uncharged: the dark room pays at every step (thin).** For
    this learner, which never reaches certainty, the real-valued reward is
    strictly positive at every step. -/
theorem dark_real_reward_pos (t : ℕ) : 0 < stepReward darkCode t := by
  rw [dark_stepReward_eq]
  have h := lapLoss_strictAnti (Nat.lt_succ_self t)
  have ht : (0 : ℝ) < (t : ℝ) + 1 := by positivity
  nlinarith

/-- **Real-valued, uncharged: upper rate (content, modest).** The real-valued
    reward of step `t + 1` is at most `1 / (t + 3)` nats. -/
theorem dark_real_reward_le (t : ℕ) : stepReward darkCode t ≤ 1 / ((t : ℝ) + 3) := by
  rw [dark_stepReward_eq]
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have e : lapLoss t - lapLoss (t + 1)
      = Real.log ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))) := by
    unfold lapLoss
    push_cast
    exact (Real.log_div (by positivity) (by positivity)).symm
  have hx : (((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))
      = 1 + 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by
    field_simp
    ring
  have hlog : lapLoss t - lapLoss (t + 1) ≤ 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by
    rw [e, hx]
    have hpos : (0 : ℝ) < 1 + 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by positivity
    have := Real.log_le_sub_one_of_pos hpos
    linarith
  have hmul : ((t : ℝ) + 1) * (lapLoss t - lapLoss (t + 1))
      ≤ ((t : ℝ) + 1) * (1 / (((t : ℝ) + 1) * ((t : ℝ) + 3))) :=
    mul_le_mul_of_nonneg_left hlog (by positivity)
  have hsimp : ((t : ℝ) + 1) * (1 / (((t : ℝ) + 1) * ((t : ℝ) + 3))) = 1 / ((t : ℝ) + 3) := by
    field_simp
  linarith

/-- **Real-valued, uncharged: lower rate (content, modest).** The real-valued
    reward of step `t + 1` is at least `(t + 1) / (t + 2)²` nats, which is
    `1 - 1 / (t + 2)²` times the upper bound `1 / (t + 3)` of
    `dark_real_reward_le`. -/
theorem dark_real_reward_ge (t : ℕ) : ((t : ℝ) + 1) / ((t : ℝ) + 2) ^ 2 ≤ stepReward darkCode t := by
  rw [dark_stepReward_eq]
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have e : lapLoss t - lapLoss (t + 1)
      = Real.log ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))) := by
    unfold lapLoss
    push_cast
    exact (Real.log_div (by positivity) (by positivity)).symm
  have hpos : (0 : ℝ) < (((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1)) := by
    positivity
  have h := Real.one_sub_inv_le_log_of_pos hpos
  have hx : 1 - ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1)))⁻¹
      = 1 / ((t : ℝ) + 2) ^ 2 := by
    field_simp
    ring
  rw [hx, ← e] at h
  have hmul := mul_le_mul_of_nonneg_left h (show (0 : ℝ) ≤ (t : ℝ) + 1 by positivity)
  have hs : ((t : ℝ) + 1) * (1 / ((t : ℝ) + 2) ^ 2) = ((t : ℝ) + 1) / ((t : ℝ) + 2) ^ 2 := by
    ring
  rw [hs] at hmul
  linarith

/-- **Real-valued, uncharged: closed form of the total (bookkeeping).** Over
    `n` steps the reward sums to `log (n + 1) - n · lapLoss n`: the online
    code length of `n` zeros under the Laplace learner, `log (n + 1)`, minus
    their code length under the final model. Derived from `total_reward_eq`. -/
theorem dark_real_total (n : ℕ) :
    totalProgress darkCode n = Real.log ((n : ℝ) + 1) - (n : ℝ) * lapLoss n := by
  have h := total_reward_eq (laplaceLearner darkStream) darkStream n
  have hon : ∑ t ∈ range n, infoContent (laplaceLearner darkStream t) (darkStream t)
      = Real.log ((n : ℝ) + 1) := by
    simp only [darkStream_apply, infoContent_laplace_dark]
    have hs : ∀ t ∈ range n, lapLoss t
        = Real.log (((t + 1 : ℕ) : ℝ) + 1) - Real.log ((t : ℝ) + 1) := by
      intro t _
      rw [lapLoss_eq]
      push_cast
      ring_nf
    rw [Finset.sum_congr rfl hs, Finset.sum_range_sub (fun t : ℕ => Real.log ((t : ℝ) + 1)) n]
    simp
  change totalProgress (codeLen (laplaceLearner darkStream) darkStream) n = _
  rw [h, hon]
  change Real.log ((n : ℝ) + 1) - darkCode n n = _
  rw [darkCode_eq]

/-- Thin: the hindsight term `n · lapLoss n` is at most one nat. -/
theorem dark_hindsight_le_one (n : ℕ) : (n : ℝ) * lapLoss n ≤ 1 := by
  unfold lapLoss
  have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have hpos : (0 : ℝ) < ((n : ℝ) + 2) / ((n : ℝ) + 1) := by positivity
  have h := Real.log_le_sub_one_of_pos hpos
  have e : ((n : ℝ) + 2) / ((n : ℝ) + 1) - 1 = 1 / ((n : ℝ) + 1) := by
    field_simp; ring
  rw [e] at h
  have h2 : (n : ℝ) * Real.log (((n : ℝ) + 2) / ((n : ℝ) + 1)) ≤ (n : ℝ) * (1 / ((n : ℝ) + 1)) :=
    mul_le_mul_of_nonneg_left h hn
  have h3 : (n : ℝ) * (1 / ((n : ℝ) + 1)) ≤ 1 := by
    rw [mul_one_div, div_le_one (by positivity)]
    linarith
  linarith

/-- **Real-valued, uncharged: logarithmic bracket (content, modest).** The
    real-valued lifetime reward lies in `[log (n + 1) - 1, log (n + 1)]`:
    unbounded, but only logarithmically. -/
theorem dark_real_total_bracket (n : ℕ) :
    Real.log ((n : ℝ) + 1) - 1 ≤ totalProgress darkCode n
      ∧ totalProgress darkCode n ≤ Real.log ((n : ℝ) + 1) := by
  rw [dark_real_total]
  have h1 := dark_hindsight_le_one n
  have h2 : 0 ≤ (n : ℝ) * lapLoss n := mul_nonneg (Nat.cast_nonneg n) (lapLoss_pos n).le
  constructor <;> linarith

/-! ### Convention (ii): whole bits -/

/-- **Whole bits: both code lengths are two bits for every `t ≥ 3` (thin).**
    For `t ≥ 3` the dark history of length `t + 1` costs, with its whole code
    length rounded up to whole bits, exactly 2 bits under the old Laplace model
    (of step `t`) and 2 bits under the new one (of step `t + 1`). -/
theorem dark_integer_bits_eq_two (t : ℕ) (ht : 3 ≤ t) :
    ⌈darkCode t (t + 1) / Real.log 2⌉₊ = 2 ∧ ⌈darkCode (t + 1) (t + 1) / Real.log 2⌉₊ = 2 := by
  have hl2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have hl2u : Real.log 2 < 0.6931471808 := Real.log_two_lt_d9
  have hl2l : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have htr : (3 : ℝ) ≤ t := by exact_mod_cast ht
  have hup : darkCode t (t + 1) ≤ 2 * (1 / 2 : ℝ) + (0.3 : ℝ) := by
    rw [darkCode_eq]
    have h1 := dark_hindsight_le_one t
    have h2 : lapLoss t ≤ 1 / ((t : ℝ) + 1) := by
      unfold lapLoss
      have hpos : (0 : ℝ) < ((t : ℝ) + 2) / ((t : ℝ) + 1) := by positivity
      have h := Real.log_le_sub_one_of_pos hpos
      have e : ((t : ℝ) + 2) / ((t : ℝ) + 1) - 1 = 1 / ((t : ℝ) + 1) := by field_simp; ring
      linarith
    have h3 : 1 / ((t : ℝ) + 1) ≤ 1 / 4 := by
      apply one_div_le_one_div_of_le (by norm_num); linarith
    push_cast
    nlinarith
  have hlo : Real.log 2 < darkCode (t + 1) (t + 1) := by
    rw [darkCode_eq]
    unfold lapLoss
    rcases Nat.eq_or_lt_of_le ht with h3 | h4
    · subst h3
      have : (((3 + 1 : ℕ) : ℝ)) * Real.log ((((3 + 1 : ℕ) : ℝ) + 2) / (((3 + 1 : ℕ) : ℝ) + 1))
          = Real.log (((6 : ℝ) / 5) ^ 4) := by
        rw [Real.log_pow]; norm_num
      rw [this]
      exact Real.log_lt_log (by norm_num) (by norm_num)
    · have h4r : (4 : ℝ) ≤ t := by exact_mod_cast h4
      have hpos : (0 : ℝ) < ((((t + 1 : ℕ) : ℝ)) + 2) / ((((t + 1 : ℕ) : ℝ)) + 1) := by positivity
      have h := Real.one_sub_inv_le_log_of_pos hpos
      have hx : 1 - (((((t + 1 : ℕ) : ℝ)) + 2) / ((((t + 1 : ℕ) : ℝ)) + 1))⁻¹
          = 1 / ((t : ℝ) + 3) := by
        push_cast; field_simp; ring
      rw [hx] at h
      have hm := mul_le_mul_of_nonneg_left h (show (0 : ℝ) ≤ ((t + 1 : ℕ) : ℝ) by positivity)
      have hfrac : (5 : ℝ) / 7 ≤ ((t + 1 : ℕ) : ℝ) * (1 / ((t : ℝ) + 3)) := by
        push_cast
        rw [mul_one_div, div_le_div_iff₀ (by norm_num) (by positivity)]
        linarith
      linarith
  have hnew_le : darkCode (t + 1) (t + 1) ≤ darkCode t (t + 1) := by
    rw [darkCode_eq, darkCode_eq]
    exact mul_le_mul_of_nonneg_left (lapLoss_strictAnti (Nat.lt_succ_self t)).le (by positivity)
  have key : ∀ x : ℝ, Real.log 2 < x → x ≤ 1.3 → ⌈x / Real.log 2⌉₊ = 2 := by
    intro x hx1 hx2
    rw [Nat.ceil_eq_iff (by norm_num)]
    constructor
    · rw [lt_div_iff₀ hl2]; push_cast; linarith
    · rw [div_le_iff₀ hl2]; push_cast; linarith
  exact ⟨key _ (lt_of_lt_of_le hlo hnew_le) (by linarith), key _ hlo (by linarith)⟩

/-- **Whole bits: the dark-room reward is exactly zero for every `t ≥ 3`
    (thin).** With code lengths rounded up to whole bits, the eq.-(5) reward
    of step `t + 1` of the same Laplace learner on the same stream is `0` at
    every `t ≥ 3`, i.e. from step 4 on (the threshold is not idle: the
    whole-bit reward at `t = 1` is one bit). In this convention the paper's
    sentence that the dark room "does not allow for further compression
    progress" holds for this learner from step 4 on. -/
theorem dark_integer_bits_zero (t : ℕ) (ht : 3 ≤ t) :
    stepReward (fun s u => (⌈darkCode s u / Real.log 2⌉₊ : ℤ)) t = 0 := by
  obtain ⟨h1, h2⟩ := dark_integer_bits_eq_two t ht
  unfold stepReward
  beta_reduce
  rw [h1, h2]
  simp

/-! ### Convention (iii): two-part code, the learner's counter charged -/

/-- Two-part dark-room code: the Laplace code of the history plus
    `log (s + 1)` nats for writing down the learner's own state, the count `s`
    of zeros seen. (`log (s + 1)` is not itself a prefix-code length for the
    natural numbers; it is the simplest charge that grows with the count.) -/
noncomputable def darkTwoPartCode (s t : ℕ) : ℝ := darkCode s t + Real.log ((s : ℝ) + 1)

/-- **Two-part: the net reward is negative at every step (thin).** Once the
    counter is charged, the growth of its charge, `lapLoss t`, strictly exceeds
    the real-valued saving at every step. -/
theorem dark_two_part_net_neg (t : ℕ) : stepReward darkTwoPartCode t < 0 := by
  have hst : stepReward darkTwoPartCode t = stepReward darkCode t - lapLoss t := by
    unfold stepReward darkTwoPartCode
    rw [lapLoss_eq]
    push_cast
    ring_nf
  rw [hst]
  have h1 := dark_real_reward_le t
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have hpos : (0 : ℝ) < ((t : ℝ) + 2) / ((t : ℝ) + 1) := by positivity
  have h2 := Real.one_sub_inv_le_log_of_pos hpos
  have hx : 1 - (((t : ℝ) + 2) / ((t : ℝ) + 1))⁻¹ = 1 / ((t : ℝ) + 2) := by
    field_simp; ring
  rw [hx] at h2
  have h3 : 1 / ((t : ℝ) + 3) < 1 / ((t : ℝ) + 2) := by
    apply one_div_lt_one_div_of_lt (by positivity); linarith
  unfold lapLoss
  linarith

/-- **Two-part: the lifetime net lies in `[-1, 0]` (thin).** The two-part
    total over `n` steps is `-(n · lapLoss n)`; the real-valued total's upper
    bound `log (n + 1)` is exactly the charge for the final counter. -/
theorem dark_two_part_total (n : ℕ) :
    totalProgress darkTwoPartCode n = -((n : ℝ) * lapLoss n)
      ∧ -1 ≤ totalProgress darkTwoPartCode n ∧ totalProgress darkTwoPartCode n ≤ 0 := by
  have hsplit : totalProgress darkTwoPartCode n
      = totalProgress darkCode n - Real.log ((n : ℝ) + 1) := by
    unfold totalProgress stepReward darkTwoPartCode
    have e : ∀ t ∈ range n,
        darkCode t (t + 1) + Real.log ((t : ℝ) + 1)
          - (darkCode (t + 1) (t + 1) + Real.log (((t + 1 : ℕ) : ℝ) + 1))
        = (darkCode t (t + 1) - darkCode (t + 1) (t + 1))
          + (Real.log ((t : ℝ) + 1) - Real.log (((t + 1 : ℕ) : ℝ) + 1)) :=
      fun t _ => by ring
    rw [Finset.sum_congr rfl e, Finset.sum_add_distrib,
      Finset.sum_range_sub' (fun t : ℕ => Real.log ((t : ℝ) + 1)) n]
    simp only [Nat.cast_zero, zero_add, Real.log_one, zero_sub]
    ring
  have h := dark_real_total n
  have h1 := dark_hindsight_le_one n
  have h2 : 0 ≤ (n : ℝ) * lapLoss n := mul_nonneg (Nat.cast_nonneg n) (lapLoss_pos n).le
  rw [hsplit, h]
  refine ⟨by ring, by linarith, by linarith⟩

/-! ### The known joke: a fixed datum retold -/

/-- **Real-valued: the retold one-symbol joke is "funny" at every retelling
    (thin).** Code the fixed one-symbol datum `0` with the Laplace model of
    step `s` (`darkCode s 1 = lapLoss s`); with real-valued lengths its
    progress is strictly positive at every step. A statement about
    real-valued, unrounded code lengths only; see
    `laplace_joke_whole_bit_reward_zero` for whole bits. -/
theorem laplace_joke_real_progress_pos (t : ℕ) :
    0 < stepReward (fun s (_ : ℕ) => darkCode s 1) t := by
  unfold stepReward
  simp only [darkCode_eq, Nat.cast_one, one_mul]
  have := lapLoss_strictAnti (Nat.lt_succ_self t)
  linarith

/-- **Real-valued: the joke's total progress is below one bit (thin).** The
    progress on the fixed datum telescopes (`totalProgress_fixed_data`) to
    `log 2 - lapLoss n < log 2`. -/
theorem laplace_joke_real_total (n : ℕ) :
    totalProgress (fun s (_ : ℕ) => darkCode s 1) n = Real.log 2 - lapLoss n
      ∧ totalProgress (fun s (_ : ℕ) => darkCode s 1) n < Real.log 2 := by
  have h0 : lapLoss 0 = Real.log 2 := by unfold lapLoss; norm_num
  have h := totalProgress_fixed_data (fun s => darkCode s 1) n
  simp only [darkCode_eq, Nat.cast_one, one_mul] at h ⊢
  rw [h, h0]
  exact ⟨rfl, by linarith [lapLoss_pos n]⟩

/-- **Whole bits: the retold joke costs one bit at every retelling, so its
    whole-bit progress is zero at every step (thin).** The integer-bits
    counterpart of `laplace_joke_real_progress_pos`. -/
theorem laplace_joke_whole_bit_reward_zero (t : ℕ) :
    ⌈darkCode t 1 / Real.log 2⌉₊ = 1
      ∧ stepReward (fun s (_ : ℕ) => (⌈darkCode s 1 / Real.log 2⌉₊ : ℤ)) t = 0 := by
  have hl2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have h0 : lapLoss 0 = Real.log 2 := by unfold lapLoss; norm_num
  have hone : ∀ s, ⌈darkCode s 1 / Real.log 2⌉₊ = 1 := by
    intro s
    have hle : lapLoss s ≤ Real.log 2 := by
      rw [← h0]; exact lapLoss_strictAnti.antitone (Nat.zero_le s)
    rw [darkCode_eq, Nat.cast_one, one_mul, Nat.ceil_eq_iff (by norm_num)]
    constructor
    · simpa using div_pos (lapLoss_pos s) hl2
    · rw [div_le_iff₀ hl2]; simpa using hle
  refine ⟨hone t, ?_⟩
  unfold stepReward
  beta_reduce
  rw [hone t, hone (t + 1)]
  simp

/-- **The count law for whole-bit code lengths (thin: well-foundedness of
    `ℕ`).** For a natural-number code length of a fixed datum that never
    increases, the number of strict-progress steps plus the remaining length
    never exceeds the initial length. -/
theorem card_strict_descents_add_le (L : ℕ → ℕ) (hL : Antitone L) (n : ℕ) :
    ((range n).filter (fun t => L (t + 1) < L t)).card + L n ≤ L 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hstep : L (n + 1) ≤ L n := hL (Nat.le_succ n)
    rw [range_add_one, filter_insert]
    split_ifs with h
    · rw [card_insert_of_notMem (by simp)]
      omega
    · omega

/-- **A whole-bit joke stops being funny (thin: well-foundedness of `ℕ`).** A
    natural-number code length that never increases is eventually constant.
    Here "the joke is known" means "past the last strict descent"; the content
    is that a non-increasing sequence of natural numbers stabilises, which is
    also Mathlib's `WellFoundedGT.monotone_chain_condition` read on `ℕᵒᵈ`. -/
theorem nat_code_eventually_constant (L : ℕ → ℕ) (hL : Antitone L) :
    ∃ T, ∀ t, T ≤ t → L (t + 1) = L t := by
  obtain ⟨T, hT⟩ := Nat.sInf_mem (Set.range_nonempty L)
  refine ⟨T, fun t ht => ?_⟩
  have h1 : L (t + 1) ≤ L T := hL (by omega)
  have h2 : L t ≤ L T := hL ht
  have h3 : L T ≤ L (t + 1) := by rw [hT]; exact Nat.sInf_le ⟨t + 1, rfl⟩
  have h4 : L T ≤ L t := by rw [hT]; exact Nat.sInf_le ⟨t, rfl⟩
  omega

/-- **Control, thin (the count law needs monotonicity).** A code length alternating
    `1, 0, 1, 0, …` has two strict descents in four steps but initial length
    `1`. -/
theorem card_strict_descents_needs_antitone :
    ¬ (∀ (f : ℕ → ℕ) (n : ℕ),
        ((range n).filter (fun s => f (s + 1) < f s)).card + f n ≤ f 0) := by
  intro h
  have := h (fun s => if s % 2 = 0 then 1 else 0) 4
  revert this
  decide

/-- **The Laplace non-example (control, thin).** For the Laplace learner on the
    dark room at the first step, the eq.-(5) reward `log (4/3)` is not `(t + 1)
    · KL(new model ‖ old model)` (here `(2/3) log (4/3) + (1/3) log (2/3)`). So
    the identity of `stepReward_genuine_ml` is special to the
    maximum-likelihood plug-in and does not extend to this learner. -/
theorem laplace_reward_ne_history_times_kl_new_old :
    stepReward darkCode 0
      ≠ ((0 : ℕ) + 1 : ℝ) * klDivD (laplaceLearner darkStream 1) (laplaceLearner darkStream 0) := by
  have e0 : (laplaceLearner darkStream 0).prob 0 = 1 / 2 := by
    rw [laplaceLearner_dark_prob_zero]; norm_num
  have e1 : (laplaceLearner darkStream 1).prob 0 = 2 / 3 := by
    rw [laplaceLearner_dark_prob_zero]; norm_num
  have f0 : (laplaceLearner darkStream 0).prob 1 = 1 / 2 := by
    rw [laplaceLearner_dark_prob_one]; norm_num
  have f1 : (laplaceLearner darkStream 1).prob 1 = 1 / 3 := by
    rw [laplaceLearner_dark_prob_one]; norm_num
  have l0 : lapLoss 0 = Real.log 2 := by unfold lapLoss; norm_num
  have l1 : lapLoss (0 + 1) = Real.log (3 / 2) := by unfold lapLoss; norm_num
  have hR : stepReward darkCode 0 = Real.log (4 / 3) := by
    rw [dark_stepReward_eq, l1, l0, ← Real.log_div (by norm_num) (by norm_num)]
    norm_num
  have hK : klDivD (laplaceLearner darkStream 1) (laplaceLearner darkStream 0)
      = 2 / 3 * Real.log (4 / 3) + 1 / 3 * Real.log (2 / 3) := by
    unfold klDivD
    rw [Fin.sum_univ_two, e1, e0, f1, f0]
    norm_num
  rw [hR, hK]
  have hp : 0 < Real.log (4 / 3) := Real.log_pos (by norm_num)
  have hn : Real.log (2 / 3) < 0 := Real.log_neg (by norm_num) (by norm_num)
  intro h
  norm_num at h
  linarith

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (total_reward_eq)
#check (stepReward_eq_crossEntropy_drop)
#check (stepReward_genuine_ml)
#check (stepReward_eq_sum_counts)
#check (dark_real_total_bracket)
#check (dark_integer_bits_zero)

/-- The maximum-likelihood identity on the data `0, 1, 1, …` at the step that
    adds the third symbol: its newest symbol `1` already occurred. -/
example (q : ℕ → FinDist (Fin 2)) (hml : ∀ s (hs : 0 < s), q s = empirical x01 s hs) :
    stepReward (codeLen q x01) 2
      = (((2 : ℕ) : ℝ) + 1) * klDivD (empirical x01 (2 + 1) (Nat.succ_pos 2))
          (empirical x01 2 two_pos) :=
  (stepReward_genuine_ml q x01 2 two_pos hml ⟨1, by norm_num, by decide⟩).1

/-- Order is invisible: the histories `0, 1` and `1, 0` earn the same reward
    under any learner. -/
example (q : ℕ → FinDist (Fin 2)) :
    stepReward (codeLen q (fun i => if i = 0 then 0 else 1)) 1
      = stepReward (codeLen q (fun i => if i = 0 then 1 else 0)) 1 :=
  stepReward_depends_only_on_counts q _ _ 1 (fun a => by fin_cases a <;> decide)

/-- Real-valued convention, first step: the dark-room reward lies in
    `[1/4, 1/3]` nats. -/
example : 1 / 4 ≤ stepReward darkCode 0 ∧ stepReward darkCode 0 ≤ 1 / 3 :=
  ⟨le_trans (by norm_num) (dark_real_reward_ge 0), le_trans (dark_real_reward_le 0) (by norm_num)⟩

/-- Whole-bit convention at `t = 3` (the reward of step 4): the dark-room
    reward is zero. -/
example : stepReward (fun s u => (⌈darkCode s u / Real.log 2⌉₊ : ℤ)) 3 = 0 :=
  dark_integer_bits_zero 3 le_rfl

/-- Whole-bit convention at `t = 1` (the reward of step 2): the reward is one
    bit, so the whole-bit table is not identically zero and the threshold
    `t ≥ 3` of `dark_integer_bits_zero` is not idle. The old model codes the
    two zeros in `2 log (3/2) / log 2 ≈ 1.17` bits (2 whole bits), the new one
    in `2 log (4/3) / log 2 ≈ 0.83` bits (1 whole bit). -/
example : stepReward (fun s u => (⌈darkCode s u / Real.log 2⌉₊ : ℤ)) 1 = 1 := by
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have l1 : lapLoss 1 = Real.log (3 / 2) := by unfold lapLoss; norm_num
  have l2 : lapLoss (1 + 1) = Real.log (4 / 3) := by unfold lapLoss; norm_num
  have two : Real.log ((2 : ℝ) ^ 2) = 2 * Real.log 2 := by rw [Real.log_pow]; norm_num
  have a : ⌈darkCode 1 (1 + 1) / Real.log 2⌉₊ = 2 := by
    rw [darkCode_eq, l1, Nat.ceil_eq_iff (by norm_num)]
    have e : ((1 + 1 : ℕ) : ℝ) * Real.log (3 / 2) = Real.log ((3 / 2) ^ 2) := by
      rw [Real.log_pow]
    have hx1 : Real.log 2 < Real.log ((3 / 2 : ℝ) ^ 2) :=
      Real.log_lt_log (by norm_num) (by norm_num)
    have hx2 : Real.log ((3 / 2 : ℝ) ^ 2) ≤ 2 * Real.log 2 := by
      rw [← two]; exact Real.log_le_log (by norm_num) (by norm_num)
    rw [e]
    constructor
    · rw [lt_div_iff₀ hl2]; push_cast; linarith
    · rw [div_le_iff₀ hl2]; push_cast; linarith
  have b : ⌈darkCode (1 + 1) (1 + 1) / Real.log 2⌉₊ = 1 := by
    rw [darkCode_eq, l2, Nat.ceil_eq_iff (by norm_num)]
    have e : ((1 + 1 : ℕ) : ℝ) * Real.log (4 / 3) = Real.log ((4 / 3) ^ 2) := by
      rw [Real.log_pow]
    have hx1 : 0 < Real.log ((4 / 3 : ℝ) ^ 2) := Real.log_pos (by norm_num)
    have hx2 : Real.log ((4 / 3 : ℝ) ^ 2) ≤ Real.log 2 :=
      Real.log_le_log (by norm_num) (by norm_num)
    rw [e]
    constructor
    · rw [lt_div_iff₀ hl2]; push_cast; linarith
    · rw [div_le_iff₀ hl2]; push_cast; linarith
  unfold stepReward
  beta_reduce
  rw [a, b]
  norm_num

/-- Two-part convention over three steps: the net lifetime reward lies in
    `[-1, 0]`. -/
example : -1 ≤ totalProgress darkTwoPartCode 3 ∧ totalProgress darkTwoPartCode 3 ≤ 0 :=
  (dark_two_part_total 3).2

end PhysProof.InformationTheory.PrequentialProgress

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.InformationTheory.PrequentialProgress
assert_no_sorry sum_symCount
assert_no_sorry sum_range_eq_sum_symCount
assert_no_sorry codeLen_zero_length
assert_no_sorry marginalCost_codeLen
assert_no_sorry total_reward_eq
assert_no_sorry stepReward_const_data
assert_no_sorry codeLen_eq_mul_crossEntropy
assert_no_sorry stepReward_eq_crossEntropy_drop
assert_no_sorry crossEntropy_eq_H_add_kl_of_ac
assert_no_sorry stepReward_eq_kl_drop_of_ac
assert_no_sorry stepReward_eq_mul_kl_of_new_model_empirical
assert_no_sorry stepReward_genuine_ml
assert_no_sorry stepReward_eq_sum_counts
assert_no_sorry stepReward_depends_only_on_counts
assert_no_sorry total_reward_le_static_regret_of_ac
assert_no_sorry total_reward_eq_static_regret_iff_of_ac
assert_no_sorry darkStream_apply
assert_no_sorry stepReward_counts_matter
assert_no_sorry empirical_x01_one_zero
assert_no_sorry empirical_x01_one_one
assert_no_sorry empirical_x01_two
assert_no_sorry genuine_ml_identity_fails_at_first_seen_symbol
assert_no_sorry static_regret_bound_fails_without_support
assert_no_sorry static_regret_iff_fails_without_ac
assert_no_sorry per_symbol_gain_and_history_saving_disagree
assert_no_sorry reward_negative_while_models_differ
assert_no_sorry laplaceLearner_dark_prob_zero
assert_no_sorry laplaceLearner_dark_prob_one
assert_no_sorry infoContent_laplace_dark
assert_no_sorry darkCode_eq
assert_no_sorry lapLoss_eq
assert_no_sorry lapLoss_pos
assert_no_sorry lapLoss_strictAnti
assert_no_sorry dark_stepReward_eq
assert_no_sorry dark_real_reward_pos
assert_no_sorry dark_real_reward_le
assert_no_sorry dark_real_reward_ge
assert_no_sorry dark_real_total
assert_no_sorry dark_hindsight_le_one
assert_no_sorry dark_real_total_bracket
assert_no_sorry dark_integer_bits_eq_two
assert_no_sorry dark_integer_bits_zero
assert_no_sorry dark_two_part_net_neg
assert_no_sorry dark_two_part_total
assert_no_sorry laplace_joke_real_progress_pos
assert_no_sorry laplace_joke_real_total
assert_no_sorry laplace_joke_whole_bit_reward_zero
assert_no_sorry card_strict_descents_add_le
assert_no_sorry nat_code_eventually_constant
assert_no_sorry card_strict_descents_needs_antitone
assert_no_sorry laplace_reward_ne_history_times_kl_new_old
assert_pure_kernel sum_symCount
assert_pure_kernel sum_range_eq_sum_symCount
assert_pure_kernel codeLen_zero_length
assert_pure_kernel marginalCost_codeLen
assert_pure_kernel total_reward_eq
assert_pure_kernel stepReward_const_data
assert_pure_kernel codeLen_eq_mul_crossEntropy
assert_pure_kernel stepReward_eq_crossEntropy_drop
assert_pure_kernel crossEntropy_eq_H_add_kl_of_ac
assert_pure_kernel stepReward_eq_kl_drop_of_ac
assert_pure_kernel stepReward_eq_mul_kl_of_new_model_empirical
assert_pure_kernel stepReward_genuine_ml
assert_pure_kernel stepReward_eq_sum_counts
assert_pure_kernel stepReward_depends_only_on_counts
assert_pure_kernel total_reward_le_static_regret_of_ac
assert_pure_kernel total_reward_eq_static_regret_iff_of_ac
assert_pure_kernel darkStream_apply
assert_pure_kernel stepReward_counts_matter
assert_pure_kernel empirical_x01_one_zero
assert_pure_kernel empirical_x01_one_one
assert_pure_kernel empirical_x01_two
assert_pure_kernel genuine_ml_identity_fails_at_first_seen_symbol
assert_pure_kernel static_regret_bound_fails_without_support
assert_pure_kernel static_regret_iff_fails_without_ac
assert_pure_kernel per_symbol_gain_and_history_saving_disagree
assert_pure_kernel reward_negative_while_models_differ
assert_pure_kernel laplaceLearner_dark_prob_zero
assert_pure_kernel laplaceLearner_dark_prob_one
assert_pure_kernel infoContent_laplace_dark
assert_pure_kernel darkCode_eq
assert_pure_kernel lapLoss_eq
assert_pure_kernel lapLoss_pos
assert_pure_kernel lapLoss_strictAnti
assert_pure_kernel dark_stepReward_eq
assert_pure_kernel dark_real_reward_pos
assert_pure_kernel dark_real_reward_le
assert_pure_kernel dark_real_reward_ge
assert_pure_kernel dark_real_total
assert_pure_kernel dark_hindsight_le_one
assert_pure_kernel dark_real_total_bracket
assert_pure_kernel dark_integer_bits_eq_two
assert_pure_kernel dark_integer_bits_zero
assert_pure_kernel dark_two_part_net_neg
assert_pure_kernel dark_two_part_total
assert_pure_kernel laplace_joke_real_progress_pos
assert_pure_kernel laplace_joke_real_total
assert_pure_kernel laplace_joke_whole_bit_reward_zero
assert_pure_kernel card_strict_descents_add_le
assert_pure_kernel nat_code_eventually_constant
assert_pure_kernel card_strict_descents_needs_antitone
assert_pure_kernel laplace_reward_ne_history_times_kl_new_old
end PhysProof.InformationTheory.PrequentialProgress
-- ============================================================

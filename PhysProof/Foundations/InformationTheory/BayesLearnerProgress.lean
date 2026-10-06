/- @dashboard
id: bayes_learner_progress
label: Bayes Learner Progress (mixture code minus final plug-in code)
phase: 10
difficulty: easy
blocks:
blockedBy: prequential_progress, bayes_mixture, compression_progress, info_joint_distribution, cross_entropy_kl
witness_level: intended
domain: information_theory
desc: Compression-progress reward of the Bayes plug-in learner over a finite class of i.i.d. models, on every individual data string. ONE definition set — lik, seqEvidence, bayesPred, bayesLearner (indexed by evidence positivity, not by a hypothesis), postWeight, seqPosterior — tied to BayesMixture (the predictive is Bayes.evidence under the running posterior; the sequential posterior is iterated Bayes.bayesUpdate) and scored with PrequentialProgress.codeLen and CompressionProgress.totalProgress. (1) HEADLINE, thin: bayes_total_reward_eq — the summed eq.-(5) reward equals -log(seqEvidence n) minus the code length of the history under the final predictive (telescoping plus the chain rule for mixture evidence). (2) LOWER BOUND, content: netInfoGain_le_total_reward — KL(posterior_n ‖ prior) ≤ total, with no support hypothesis on the other hypotheses (one Jensen step restricted to the posterior's support); hence bayes_total_reward_nonneg. (3) UPPER BOUND, content: bayes_total_reward_le_prior_surprisal_add_kl_gap — total ≤ -log w θ + n·(KL(emp ‖ k θ) - KL(emp ‖ final predictive)); at a time n whose empirical law is k θ this reads total ≤ -log w θ. (4) LIMIT: on the alternating string 0,1,0,1,… with the coins {1/4, 3/4} and a uniform prior the total after 2m symbols is exactly m·log(4/3) while the posterior is back at the prior (alt_total_reward, alt_seqPosterior_even_eq_prior), so the total is unbounded (alt_total_reward_unbounded) and exceeds every prior surprisal after six symbols. The θ-ledger is kept only as a corollary labelled "Bayes' rule added and subtracted; θ cancels". Textbook components throughout.
relevance: Schmidhuber's 2009 paper says of a known joke that "additional compression progress is impossible" (S3.13) and asks experimenters "Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?" (S6). For one instantiation of the long version's eq. (5) — a Bayes plug-in learner over a finite i.i.d. class re-coding its whole history — this module says exactly what the summed reward is (mixture code length minus final plug-in code length), bounds it below by the net information gain and above by the prior surprisal of any class member plus a KL gap, and shows by a kernel-checked two-coin example, whose alternating data lie off class, that for that class and prior no data-independent bound on the summed reward exists. In class, the EXPECTED summed reward under i.i.d. data from a class member is at most log (1 / w θ) + (A - 1) at every horizon (expected_total_reward_le_card, s918); the budget term is necessary (expected_total_exceeds_prior_surprisal) and, numerically, loose.
diffRationale: Easy. The headline is two rewrites (PrequentialProgress.total_reward_eq and the chain rule for mixture evidence by induction); the lower bound is ConcaveOn.le_map_sum for log on the posterior's support; the upper bound is Finset.single_le_sum dominance plus the method of types (PrequentialProgress.codeLen_eq_mul_crossEntropy) and the in-tree Gibbs decomposition; the two-coin witness is exact arithmetic with (3/16)^m. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), S3.13, S4.3, S6; Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2, Appendix A.5 eq. (5); Hutter, "On Universal Prediction and Bayesian Confirmation", arXiv:0709.1516, eqs. (2) and (5); Bellemare, Srinivasan, Ostrovski, Schaul, Saxton, Munos, "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2, Theorem 1 and Lemma 1
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, ... (J. SICE 48(1)) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360 v2) | https://arxiv.org/pdf/0812.4360 | paper
  - Hutter, On Universal Prediction and Bayesian Confirmation (arXiv:0709.1516) | https://arxiv.org/abs/0709.1516 | paper
  - Bellemare et al., Unifying Count-Based Exploration and Intrinsic Motivation (arXiv:1606.01868v2) | https://arxiv.org/abs/1606.01868 | paper
-/

/- NARRATIVE
The long version of Schmidhuber's 2009 paper prints the compression-progress
reward as eq. (5) of its Appendix A.5 (arXiv:0812.4360 v2):
"r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))]", with
"most obvious is f(a, b) = a - b"; the 2009 journal paper itself has no
eq. (5). `PrequentialProgress` reads that reward for per-symbol codes:
`stepReward (codeLen q x) t` is the drop in the code length of the whole
length-`(t+1)` history when the model of step `t` is replaced by the model of
step `t + 1`, and `totalProgress (codeLen q x) n` is its sum over `n` steps.
This module puts one learner into that slot: the Bayes plug-in learner over a
finite class of i.i.d. models. A prior `w` on hypotheses `Θ` and a likelihood
`k θ` on a finite alphabet give the likelihood `lik` of a prefix, the mixture
evidence `seqEvidence`, the posterior `seqPosterior`, and the posterior
predictive `bayesPred`, which the learner uses at step `t` as a per-symbol code
for the whole history. That plug-in reading is this module's choice; the long
version's own primary measure is program length (its eq. (3)). Code lengths are
in nats.

ONE DEFINITION SET, TIED TO `BayesMixture`. The predictive is the mixture of the
likelihoods under the running posterior, `Bayes.evidence (seqPosterior …) k`
(`bayesPred_prob_eq_evidence`); the posterior after `t + 1` symbols is the
one-observation `Bayes.bayesUpdate` of the posterior after `t`
(`seqPosterior_succ_eq_bayesUpdate`), so on the hypothesis-space
(Bayesian-surprise) reading of S4.3, "the relative entropy between its prior
and posterior", the stepwise quantity is `Bayes.infoGain` of the running
posterior (`infoGain_seqPosterior_eq_klDivD_succ`). The learner
`bayesLearner w k x hev` is indexed by a proof `hev` that every prefix has
positive evidence, not by a hypothesis; `seqEvidence_pos_of_full_support`
supplies `hev` from any hypothesis of positive weight and full support.

THE HEADLINE IS AN IDENTITY WITH NO θ IN IT. `bayes_total_reward_eq`:
the summed reward is `-log (seqEvidence n)`, the code length of the data under
the Bayes mixture, minus the code length of the same data under the final
predictive. Its only premise is the evidence positivity `hev` that the learner
itself needs. Two facts make it: the summed reward of any per-symbol learner is
its online code length minus its final code length
(`PrequentialProgress.total_reward_eq`, telescoping), and the online code length
of the Bayes learner is the mixture code length (`online_codeLen_bayesLearner`,
the chain rule for mixture evidence). It is a short consequence of textbook
facts. A decomposition of the same total into "information gain about θ" plus
"loss of θ minus loss of the final predictive" is kept only as
`bayes_total_reward_theta_split`: it is Bayes' rule in log form
(`bayes_rule_log_form`) added and subtracted, θ cancels, and in the two-coin
witness below the "information gain about θ" entry is `0` at every even time
while the total grows.

THE LOWER BOUND. `netInfoGain_le_total_reward`: the net information gain
`KL(posterior_n ‖ prior)` is at most the summed reward, on every data string,
with no support hypothesis on any hypothesis except that the evidence is
positive. One Jensen step for `log` on the posterior's support
(`weighted_log_le_log_sum`) compares the posterior-averaged log-likelihood with
the log of the final predictive. It is a cumulative, whole-history relative
of Bellemare et al. 2016, Theorem 1 (information gain ≤ prediction gain for a
mixture), whose prediction gain is measured on the single new datum, not on the
whole history; there the inequality comes with an exact decomposition (their
Lemma 1), here with one Jensen step. The divergence here is one divergence
across the whole run, not the sum of the stepwise S4.3 divergences. Corollary:
the summed reward is never negative (`bayes_total_reward_nonneg`). The sign of
a single step reward of this learner is not studied here; for a general
learner the eq.-(5) step reward is signed
(`PrequentialProgress.reward_negative_while_models_differ`).

THE UPPER BOUND. `bayes_total_reward_le_prior_surprisal_add_kl_gap`: for any
hypothesis `θ` of positive prior weight and full support,
`total ≤ -log w θ + n · (KL(emp ‖ k θ) - KL(emp ‖ q_n))`, with `emp` the empirical
law of the `n` symbols and `q_n` the final predictive. The `-log w θ` is the
textbook regret bound of a Bayes mixture against one of its components on every
sequence, a one-line consequence of dominance (Hutter 2007 records dominance as
eq. (2) and the bound in expectation in eq. (5);
`online_codeLen_bayesLearner_le`); the KL terms are the method of types. The
second divergence is the gap that a looser bound would discard; with all
hypotheses equal the total is `0` (`bayes_total_reward_zero_of_hypotheses_equal`)
while the looser bound still charges `n · KL(emp ‖ k θ)`. At a time `n` whose
empirical law equals `k θ`, the bound reads `total ≤ -log w θ`
(`bayes_total_reward_le_prior_surprisal_of_empirical_eq`), whatever the entropy
of `k θ`; `empirical_eq_hypothesis_satisfiable` shows that hypothesis can hold.

THE KNOWN JOKE, AND THE LIMIT OF THE CLAIM. S3.13: "Once a joke is known,
however, it is not funny any more, because additional compression progress is
impossible." Among questions for experiments with test subjects, S6 asks:
"Does the intrinsic reward indeed vanish as the predictions become perfect or
do not improve any more?" One reading of these sentences for this learner is
that the summed reward on fixed data stays within a budget. The paper asserts no such budget, and S6's
sentence is a question for experimenters. For this learner such a budget is
proved pointwise, in class, only at a time whose empirical law is a class
member, where it is `log (1 / w θ)`; off class it can fail pointwise, as one
kernel-checked instance shows. On the string
`0, 1, 0, 1, …` with hypotheses `P(0) = 1/4` and `P(0) = 3/4` and a uniform
prior, the empirical law (a fair coin) is in no hypothesis, both likelihoods of
the first `2m` symbols are `(3/16)^m`, the posterior is back at the prior at
every even time (`alt_seqPosterior_even_eq_prior`, so the net information gain
there is `0`), and the summed reward is exactly `m · log (4/3)`
(`alt_total_reward`). So it exceeds the prior surprisal of every hypothesis
after six symbols (`alt_total_reward_exceeds_prior_surprisal`) and is unbounded
along this one string (`alt_total_reward_unbounded`). The plug-in model
oscillates and every re-coding of the whole history is paid for; this is a
fact about this instantiation of eq. (5), not about the paper.

WHAT IS NOT CLAIMED. (1) No novelty and no priority: the Bayes-mixture regret
bound `log (1 / w θ)` is textbook (Hutter 2007 records the dominance, eq. (2),
it follows from in one line, and its in-expectation form, eq. (5); the original
Solomonoff work was not consulted at source); the method of types is textbook
(Cover and Thomas, Elements of Information Theory, not consulted at source);
the lower bound is a whole-history relative of Bellemare et al. 2016,
Theorem 1; the headline identity is two rewrites. (2) The in-class EXPECTED
lifetime budget was the open target of this line through s917. Since s918 it is
proved (Part 9): for data drawn i.i.d. from a class member `k θ` of positive
weight and full support, the expected summed reward is at most
`log (1 / w θ) + n log (1 + (A - 1)/n) ≤ log (1 / w θ) + (A - 1)` at every
horizon `n` (`expected_total_reward_le`, `expected_total_reward_le_card`). It is
textbook (dominance regret, the method of types, a chi-square bound), it bounds
`E[total_n]` at each fixed `n` and not `E[sup_n total_n]`, and it is loose:
only the necessity of some positive budget term is kernel-checked
(`expected_total_exceeds_prior_surprisal`); the true constant is not claimed. (3) The in-class
pointwise bound is stated at one time `n` whose empirical law is a class
member; no monotonicity of the summed reward in `n` is proved, so nothing
follows for other times, and an all-times reading is neither proved nor
refuted. (4) Off class the upper bound can grow linearly in `n` (its
divergence gap is multiplied by `n`); it is not a lifetime bound. No statement
here says the two-coin family attains its slope. (5) The θ-split is Bayes'
rule, not a decomposition of where reward comes from. (6) One instantiation: a
finite class of i.i.d. models, the posterior predictive used as a per-symbol
code for the whole history, natural logarithms, individual data strings; no
expectations over data, no actions, no programs, no Kolmogorov complexity.
(7) The full-support hypothesis on `k θ` in the upper bounds is not shown to be
necessary, and no weaker form is stated or proved; positive evidence `hev`
alone is not offered as a replacement. (8) No correction of the paper.
-/

/- PLAIN
A panel of forecasters each has a fixed theory of how a coin behaves, and a
manager trusts each theory a little at the start. Every evening the manager
blends the theories by how well they have done, and is paid for how much
shorter the whole logbook of tosses gets when rewritten with tonight's blend
instead of yesterday's. Add up the pay over a season and it is exactly the
length of the logbook written by the running blend, minus its length written
with the final blend. If one forecaster's theory matches the logbook's tallies
on some evening, the season's pay up to that evening is capped by how little
the manager trusted that forecaster at the start. If the coin simply
alternates heads and tails and every theory says "biased", the blend tips one
way after each toss and back after the next, the manager's trust returns to
where it began every other evening, and the season's total pay grows without
limit.
confidence: 66
breaks: the "pay" is in nats; the cap is proved only on an evening whose tallies exactly match a theory, not over the whole season; only the season's total is pinned down, not the sign of a single evening's pay; the forecasters treat tosses as independent, so the order of the tosses never matters to any theory, only to the evening-by-evening blend.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="8" x2="8" y2="72" stroke="var(--text3)"/>
  <line x1="8" y1="72" x2="76" y2="72" stroke="var(--text3)"/>
  <line x1="8" y1="44" x2="76" y2="44" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <line x1="8" y1="72" x2="72" y2="24" stroke="var(--red)"/>
  <line x1="60" y1="72" x2="60" y2="52" stroke="var(--green)" stroke-dasharray="2 2"/>
  <circle cx="60" cy="52" r="2.4" stroke="var(--green)"/>
  <text x="10" y="40" font-size="6" fill="var(--amber)" stroke="none">log 1/w</text>
  <text x="62" y="66" font-size="6" fill="var(--green)" stroke="none">type n</text>
  <text x="38" y="24" font-size="6" fill="var(--red)" stroke="none">off class</text>
  <text x="62" y="79" font-size="6" fill="var(--text3)" stroke="none">time</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "The paper under study. S3.13: 'Once a joke is known, however, it is not funny any more, because additional compression progress is impossible.' S6: 'Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?' (a question for experimenters). S4.3: 'the relative entropy between its prior and posterior' — read stepwise as `infoGain_seqPosterior_eq_klDivD_succ`, and across the run as the net information gain of `netInfoGain_le_total_reward`. The paper asserts no lifetime budget; `alt_total_reward_unbounded` bounds what one reading of S3.13 can mean for this learner."

PAPER: Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2 (2009)
  url: https://arxiv.org/pdf/0812.4360
  "The long version. Appendix A.5 eq. (5), r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))] with f(a, b) = a - b, read with C = `codeLen` of the Bayes plug-in learner; summed in `bayes_total_reward_eq`. Its eq. (3) measures a compressor by program length; the plug-in code here charges nothing for the model."

PAPER: Hutter, "On Universal Prediction and Bayesian Confirmation", arXiv:0709.1516
  url: https://arxiv.org/abs/0709.1516
  "Eq. (2), dominance 'ξ(x) ≥ w_ν ν(x) ∀x and ∀ν ∈ M', whose log form is the pointwise regret bound `online_codeLen_bayesLearner_le` and the `-log w θ` term in the upper bounds; eq. (5) bounds the expected cumulative divergence D_n(µ||ξ) by ln w_µ^{-1}, the in-expectation form not proved here. Journal reference not checked; the arXiv identifier is cited."

PAPER: Bellemare, Srinivasan, Ostrovski, Schaul, Saxton, Munos, "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2
  url: https://arxiv.org/abs/1606.01868
  "Theorem 1, 'IG_n(x) ≤ PG_n(x)', and Lemma 1 for a Bayes mixture: information gain is at most prediction gain on the single new datum. `netInfoGain_le_total_reward` is a cumulative, whole-history relative, proved here by one Jensen step rather than by their decomposition."
-/

import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.InformationTheory.BayesMixture
import PhysProof.Foundations.InformationTheory.PrequentialProgress

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.InformationTheory.BayesLearnerProgress
One-line answer: for the Bayes plug-in learner over a finite class of i.i.d.
models, the summed compression-progress reward is the mixture code length of
the data minus its code length under the final predictive; it lies between the
net information gain `KL(posterior ‖ prior)` and `-log w θ` plus a KL gap, and
in one off-class two-coin instance it is unbounded along a single string.
## Main definitions  `lik`, `seqEvidence`, `bayesPred`, `bayesLearner`,
`postWeight`, `seqPosterior`; witnesses `twoCoins`, `altData`,
`fairOrBiasedCoins` (the prior of the witnesses is the in-tree `uniformDist (Fin 2)`)
## Main results      `bayes_total_reward_eq` (headline identity);
`netInfoGain_le_total_reward`, `bayes_total_reward_nonneg`;
`bayes_total_reward_le_prior_surprisal_add_kl_gap`,
`bayes_total_reward_le_prior_surprisal_of_empirical_eq`;
`alt_total_reward`, `alt_seqPosterior_even_eq_prior`,
`alt_total_reward_unbounded`; in class and in expectation (s918)
`expected_total_reward_le`, `expected_total_reward_le_card`,
`expected_total_exceeds_prior_surprisal`; bridges `bayesPred_prob_eq_evidence`,
`seqPosterior_succ_eq_bayesUpdate`; corollary `bayes_total_reward_theta_split`
(Bayes' rule added and subtracted).
## Why this matters  It says exactly what the long version's eq.-(5) reward sums
to for a Bayes learner, and where a "finite budget" reading of the paper's
known-joke sentence is proved (pointwise, in class, at one time) and where it
can fail (pointwise, off class, one kernel-checked instance).
## Where it breaks   Finite i.i.d. class, plug-in reading, individual strings,
nats; the in-class expected budget (Part 9, s918) is a fixed-horizon bound
`E[total_n] ≤ log (1 / w θ) + (A - 1)`, loose and textbook; textbook components.
Provenance: 2026-10-05, staged from the Schmidhuber 2009 scoping pass. -/

namespace PhysProof.InformationTheory.BayesLearnerProgress

open Real Finset
open scoped BigOperators
open PhysProof.InformationTheory.CompressionProgress (stepReward totalProgress)
open PhysProof.InformationTheory.PrequentialProgress
  (symCount empirical codeLen total_reward_eq codeLen_eq_mul_crossEntropy biasCoin)

/-! ## Part 1 — the Bayes plug-in learner over a finite i.i.d. class -/

section Learner

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- Likelihood of the first `n` data points `x 0, …, x (n - 1)` under the i.i.d.
    hypothesis `θ`: `∏_{i < n} k_θ(x i)`. -/
noncomputable def lik (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) : ℝ :=
  ∏ i ∈ range n, (k θ).prob (x i)

/-- Mixture evidence (marginal likelihood) of the first `n` data points under the
    prior `w`: `∑_θ w(θ) · lik θ n`. -/
noncomputable def seqEvidence (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (n : ℕ) : ℝ :=
  ∑ θ, w.prob θ * lik k x θ n

omit [Fintype Θ] in
/-- Bookkeeping: a likelihood is a product of probabilities, so nonnegative. -/
theorem lik_nonneg (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) : 0 ≤ lik k x θ n :=
  Finset.prod_nonneg fun _ _ => (k θ).nonneg _

omit [Fintype Θ] in
/-- Bookkeeping: a hypothesis of full support gives every prefix positive likelihood. -/
theorem lik_pos (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ)
    (hk : ∀ a, 0 < (k θ).prob a) : 0 < lik k x θ n :=
  Finset.prod_pos fun _ _ => hk _

omit [Fintype Θ] in
/-- Definitional: one more symbol multiplies the likelihood by its probability. -/
theorem lik_succ (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) :
    lik k x θ (n + 1) = lik k x θ n * (k θ).prob (x n) :=
  Finset.prod_range_succ _ _

omit [Fintype Θ] in
/-- Bookkeeping: a positive likelihood of a prefix makes every factor in it positive. -/
theorem lik_factor_pos (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ)
    (h : 0 < lik k x θ n) (i : ℕ) (hi : i < n) : 0 < (k θ).prob (x i) :=
  lt_of_le_of_ne ((k θ).nonneg _)
    (Ne.symm ((Finset.prod_ne_zero_iff.mp h.ne') i (Finset.mem_range.mpr hi)))

/-- **Dominance (bookkeeping).** The evidence is at least the weighted likelihood of
    any single hypothesis: one term of a sum of nonnegative terms. -/
theorem seqEvidence_ge (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) :
    w.prob θ * lik k x θ n ≤ seqEvidence w k x n :=
  Finset.single_le_sum (f := fun θ' => w.prob θ' * lik k x θ' n)
    (fun θ' _ => mul_nonneg (w.nonneg _) (lik_nonneg k x θ' n)) (Finset.mem_univ θ)

/-- Bookkeeping: one hypothesis of positive prior weight and full support makes the
    evidence of every prefix positive. This supplies the argument `hev` of
    `bayesLearner`. -/
theorem seqEvidence_pos_of_full_support (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) :
    ∀ n, 0 < seqEvidence w k x n := fun n =>
  lt_of_lt_of_le (mul_pos hw (lik_pos k x θ n hk)) (seqEvidence_ge w k x θ n)

/-- Bookkeeping: the empty history has evidence `1`. -/
theorem seqEvidence_zero (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) :
    seqEvidence w k x 0 = 1 := by
  simp [seqEvidence, lik, w.sum_one]

/-- Bayes posterior-predictive law of the next symbol after `t` data points:
    `a ↦ ∑_θ w(θ) · lik θ t · k_θ(a) / seqEvidence t`. -/
noncomputable def bayesPred (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h : 0 < seqEvidence w k x t) : FinDist α where
  prob := fun a => (∑ θ, w.prob θ * lik k x θ t * (k θ).prob a) / seqEvidence w k x t
  nonneg := fun _ => div_nonneg
    (Finset.sum_nonneg fun θ _ =>
      mul_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ t)) ((k θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div, Finset.sum_comm]
    have : ∀ θ ∈ (Finset.univ : Finset Θ),
        ∑ a, w.prob θ * lik k x θ t * (k θ).prob a = w.prob θ * lik k x θ t := by
      intro θ _
      rw [← Finset.mul_sum, (k θ).sum_one, mul_one]
    rw [Finset.sum_congr rfl this]
    exact div_self h.ne'

/-- The Bayes plug-in learner: its model at step `t` is the posterior predictive
    after `t` data points. It is indexed by a proof that every prefix has positive
    evidence, not by a hypothesis; `seqEvidence_pos_of_full_support` supplies one.
    Used with `PrequentialProgress.codeLen`, each model is a per-symbol code for
    the whole history (the plug-in reading). -/
noncomputable def bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) : ℕ → FinDist α :=
  fun t => bayesPred w k x t (hev t)

/-- Posterior weight of hypothesis `θ` after `n` data points:
    `w(θ) · lik θ n / seqEvidence n` (Bayes' rule). -/
noncomputable def postWeight (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (n : ℕ) : ℝ :=
  w.prob θ * lik k x θ n / seqEvidence w k x n

/-- The posterior over hypotheses after `n` data points, as a distribution. -/
noncomputable def seqPosterior (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (n : ℕ)
    (h : 0 < seqEvidence w k x n) : FinDist Θ where
  prob := fun θ => postWeight w k x θ n
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ n)) h.le
  sum_one := by
    unfold postWeight
    rw [← Finset.sum_div]
    exact div_self h.ne'

end Learner

/-! ## Part 2 — the same objects in `BayesMixture`'s terms -/

section Bridge

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- Bookkeeping: before any data the posterior is the prior. -/
theorem seqPosterior_zero (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (h : 0 < seqEvidence w k x 0) : seqPosterior w k x 0 h = w := by
  refine FinDist.ext fun θ => ?_
  change postWeight w k x θ 0 = w.prob θ
  simp [postWeight, seqEvidence_zero, lik]

/-- **The predictive is the mixture under the running posterior (bookkeeping).**
    The posterior predictive after `t` symbols is `Bayes.evidence` of the
    likelihood under `seqPosterior` after `t` symbols. -/
theorem bayesPred_prob_eq_evidence (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h : 0 < seqEvidence w k x t) (a : α) :
    (bayesPred w k x t h).prob a = Bayes.evidence (seqPosterior w k x t h) k a := by
  change (∑ θ, w.prob θ * lik k x θ t * (k θ).prob a) / seqEvidence w k x t
    = ∑ θ, postWeight w k x θ t * (k θ).prob a
  rw [Finset.sum_div]
  refine Finset.sum_congr rfl fun θ _ => ?_
  unfold postWeight
  ring

/-- **One-step chain rule (bookkeeping).** The running posterior gives the next
    data point the evidence ratio `seqEvidence (t + 1) / seqEvidence t`. -/
theorem evidence_seqPosterior (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h : 0 < seqEvidence w k x t) :
    Bayes.evidence (seqPosterior w k x t h) k (x t)
      = seqEvidence w k x (t + 1) / seqEvidence w k x t := by
  change ∑ θ, postWeight w k x θ t * (k θ).prob (x t) = _
  have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
      postWeight w k x θ t * (k θ).prob (x t)
        = w.prob θ * lik k x θ (t + 1) / seqEvidence w k x t := by
    intro θ _
    unfold postWeight
    rw [lik_succ]
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div]
  rfl

/-- Bookkeeping: positive evidence after `t + 1` symbols makes the running
    posterior give the next data point positive evidence, so the hypothesis of
    `seqPosterior_succ_eq_bayesUpdate` is satisfiable. -/
theorem evidence_seqPosterior_pos (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h0 : 0 < seqEvidence w k x t) (h1 : 0 < seqEvidence w k x (t + 1)) :
    0 < Bayes.evidence (seqPosterior w k x t h0) k (x t) := by
  rw [evidence_seqPosterior]
  exact div_pos h1 h0

/-- **The sequential posterior is iterated one-observation updating (bookkeeping).**
    The posterior after `t + 1` symbols is `Bayes.bayesUpdate` of the posterior
    after `t` symbols on the data point `x t`. -/
theorem seqPosterior_succ_eq_bayesUpdate (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (t : ℕ) (h0 : 0 < seqEvidence w k x t) (h1 : 0 < seqEvidence w k x (t + 1))
    (hE : 0 < Bayes.evidence (seqPosterior w k x t h0) k (x t)) :
    seqPosterior w k x (t + 1) h1 = Bayes.bayesUpdate (seqPosterior w k x t h0) k (x t) hE := by
  refine FinDist.ext fun θ => ?_
  change postWeight w k x θ (t + 1)
    = postWeight w k x θ t * (k θ).prob (x t) / Bayes.evidence (seqPosterior w k x t h0) k (x t)
  rw [evidence_seqPosterior]
  unfold postWeight
  rw [lik_succ]
  field_simp

/-- **A Bayesian-surprise reading of S4.3, stepwise (definitional, given the
    bridge).** On the hypothesis-space reading, `Bayes.infoGain` of the running
    posterior on the next data point is the divergence of the next posterior
    from the current one. -/
theorem infoGain_seqPosterior_eq_klDivD_succ (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (t : ℕ) (h0 : 0 < seqEvidence w k x t) (h1 : 0 < seqEvidence w k x (t + 1))
    (hE : 0 < Bayes.evidence (seqPosterior w k x t h0) k (x t)) :
    Bayes.infoGain (seqPosterior w k x t h0) k (x t) hE
      = klDivD (seqPosterior w k x (t + 1) h1) (seqPosterior w k x t h0) := by
  rw [seqPosterior_succ_eq_bayesUpdate w k x t h0 h1 hE]
  rfl

end Bridge

/-! ## Part 3 — the online code length is the mixture code length -/

section Online

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- Bookkeeping: one online step of the Bayes learner costs
    `log (seqEvidence t) - log (seqEvidence (t + 1))` nats. -/
theorem infoContent_bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (t : ℕ) :
    infoContent (bayesLearner w k x hev t) (x t)
      = Real.log (seqEvidence w k x t) - Real.log (seqEvidence w k x (t + 1)) := by
  have hnum : ∑ θ, w.prob θ * lik k x θ t * (k θ).prob (x t) = seqEvidence w k x (t + 1) := by
    unfold seqEvidence
    refine Finset.sum_congr rfl fun θ _ => ?_
    rw [lik_succ]
    ring
  change - Real.log ((∑ θ, w.prob θ * lik k x θ t * (k θ).prob (x t))
      / seqEvidence w k x t) = _
  rw [hnum, Real.log_div (hev (t + 1)).ne' (hev t).ne']
  ring

/-- **Chain rule for mixture evidence (thin).** The online (prequential) code length
    of the Bayes learner on the first `n` symbols is the mixture code length
    `-log (seqEvidence n)`. -/
theorem online_codeLen_bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (n : ℕ) :
    ∑ t ∈ range n, infoContent (bayesLearner w k x hev t) (x t)
      = - Real.log (seqEvidence w k x n) := by
  induction n with
  | zero => simp [seqEvidence_zero]
  | succ n ih => rw [sum_range_succ, ih, infoContent_bayesLearner]; ring

/-- **Pointwise regret of a Bayes mixture (thin, textbook).** On every data
    string the online code length of the Bayes learner is at most the code length
    under any full-support hypothesis `θ` plus `log (1 / w θ)`. Dominance
    (Hutter 2007, eq. (2)) in log form, one line after
    `online_codeLen_bayesLearner`. -/
theorem online_codeLen_bayesLearner_le (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, infoContent (bayesLearner w k x hev t) (x t)
      ≤ ∑ t ∈ range n, infoContent (k θ) (x t) + (- Real.log (w.prob θ)) := by
  rw [online_codeLen_bayesLearner]
  have hl := lik_pos k x θ n hk
  have hlog := Real.log_le_log (mul_pos hw hl) (seqEvidence_ge w k x θ n)
  rw [Real.log_mul hw.ne' hl.ne'] at hlog
  have hprod : Real.log (lik k x θ n) = ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold lik
    exact Real.log_prod (fun i _ => (hk (x i)).ne')
  have hsum : ∑ t ∈ range n, infoContent (k θ) (x t)
      = - ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold infoContent; rw [Finset.sum_neg_distrib]
  rw [hsum, ← hprod]
  linarith

end Online

/-! ## Part 4 — the headline identity, and the θ-split as Bayes' rule -/

section Headline

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- **Headline (thin): summed reward = mixture code length − final plug-in code
    length.** On every data string, the summed eq.-(5) reward of the Bayes plug-in
    learner over `n` steps is `-log (seqEvidence n)` minus the code length of the
    first `n` symbols under the final predictive. No class member `θ` appears;
    the only premise is the positivity `hev` the learner itself needs. Two
    rewrites: `PrequentialProgress.total_reward_eq` (telescoping) and
    `online_codeLen_bayesLearner` (chain rule). -/
theorem bayes_total_reward_eq (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (n : ℕ) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      = - Real.log (seqEvidence w k x n) - codeLen (bayesLearner w k x hev) x n n := by
  rw [total_reward_eq, online_codeLen_bayesLearner]

/-- **Bayes' rule in log form (bookkeeping).** For every hypothesis `θ` of positive
    weight and full support, `log (postWeight θ n / w θ)` plus the code length of
    the data under `θ` is `-log (seqEvidence n)`. `postWeight` is defined as
    `w · lik / seqEvidence`, so this is that definition with logarithms taken. -/
theorem bayes_rule_log_form (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + ∑ i ∈ range n, infoContent (k θ) (x i)
      = - Real.log (seqEvidence w k x n) := by
  have hl := lik_pos k x θ n hk
  have hev := seqEvidence_pos_of_full_support w k x θ hw hk n
  have hprod : Real.log (lik k x θ n) = ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold lik
    exact Real.log_prod (fun i _ => (hk (x i)).ne')
  have hsum : ∑ i ∈ range n, infoContent (k θ) (x i)
      = - ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold infoContent; rw [Finset.sum_neg_distrib]
  unfold postWeight
  rw [hsum, ← hprod, Real.log_div (mul_pos hw hl).ne' hev.ne', Real.log_mul hw.ne' hl.ne']
  ring

/-- **The θ-split (bookkeeping): Bayes' rule added and subtracted; θ cancels.** For
    any hypothesis `θ` of positive weight and full support, the summed reward
    equals `log (posterior / prior)` of `θ` plus (code length under `θ` minus code
    length under the final predictive). The left side does not depend on `θ`; the
    two `θ`-entries add up to `-log (seqEvidence n)` for every `θ`
    (`bayes_rule_log_form`). It is not a decomposition of where reward comes
    from: on the two-coin string the first entry is `0` at every even time
    (`alt_seqPosterior_even_eq_prior`) while the total grows. -/
theorem bayes_total_reward_theta_split (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      = (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + (∑ i ∈ range n, infoContent (k θ) (x i) - codeLen (bayesLearner w k x hev) x n n) := by
  have h1 := bayes_total_reward_eq w k x hev n
  have h2 := bayes_rule_log_form w k x θ hw hk n
  linarith

end Headline

/-! ## Part 5 — the lower bound: net information gain ≤ summed reward -/

/-- **Jensen for `log`, weights allowed to vanish (thin).** For a probability
    vector `p` and points `y` positive wherever `p` is, `∑ p_i log y_i ≤ log ∑ p_i y_i`.
    `ConcaveOn.le_map_sum` restricted to the support of `p`. -/
theorem weighted_log_le_log_sum {ι : Type*} [Fintype ι] (p y : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hs : ∑ i, p i = 1) (hy : ∀ i, 0 < p i → 0 < y i) :
    ∑ i, p i * Real.log (y i) ≤ Real.log (∑ i, p i * y i) := by
  classical
  have hne : ∀ i, p i ≠ 0 → 0 < p i := fun i h => lt_of_le_of_ne (hp i) (Ne.symm h)
  have e1 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i = 1 := by
    rw [Finset.sum_filter_of_ne (fun i _ h => hne i h)]; exact hs
  have e2 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i * Real.log (y i)
      = ∑ i, p i * Real.log (y i) :=
    Finset.sum_filter_of_ne (fun i _ h => hne i (left_ne_zero_of_mul h))
  have e3 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i * y i = ∑ i, p i * y i :=
    Finset.sum_filter_of_ne (fun i _ h => hne i (left_ne_zero_of_mul h))
  have := strictConcaveOn_log_Ioi.concaveOn.le_map_sum
    (t := Finset.univ.filter (fun i => 0 < p i)) (w := p) (p := y)
    (fun i _ => hp i) e1 (fun i hi => hy i (Finset.mem_filter.mp hi).2)
  simp only [smul_eq_mul] at this
  rw [e2, e3] at this
  exact this

section Lower

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- **Net information gain ≤ summed reward (content).** On every data string, the
    divergence `KL(posterior_n ‖ prior)` is at most the summed eq.-(5) reward of
    the Bayes plug-in learner over `n` steps. No support hypothesis on any
    hypothesis: only positive evidence. One Jensen step on the posterior's
    support, on top of `bayes_total_reward_eq`; the whole-history relative of
    Bellemare et al. 2016, Theorem 1. The divergence is one divergence across the
    run, not the sum of the stepwise ones. -/
theorem netInfoGain_le_total_reward (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (n : ℕ) :
    klDivD (seqPosterior w k x n (hev n)) w
      ≤ totalProgress (codeLen (bayesLearner w k x hev) x) n := by
  rw [total_reward_eq, online_codeLen_bayesLearner]
  have hevn := hev n
  have hpostpos : ∀ θ', 0 < postWeight w k x θ' n → 0 < lik k x θ' n := by
    intro θ' h
    refine lt_of_le_of_ne (lik_nonneg k x θ' n) (Ne.symm ?_)
    intro h0
    unfold postWeight at h
    rw [h0] at h
    simp at h
  have hKL : klDivD (seqPosterior w k x n hevn) w
      = ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
        - Real.log (seqEvidence w k x n) := by
    unfold klDivD
    have hterm : ∀ θ' ∈ (Finset.univ : Finset Θ),
        (seqPosterior w k x n hevn).prob θ'
            * Real.log ((seqPosterior w k x n hevn).prob θ' / w.prob θ')
          = postWeight w k x θ' n * Real.log (lik k x θ' n)
            - postWeight w k x θ' n * Real.log (seqEvidence w k x n) := by
      intro θ' _
      change postWeight w k x θ' n * Real.log (postWeight w k x θ' n / w.prob θ') = _
      rcases (w.nonneg θ').eq_or_lt with h0 | _
      · have hz : postWeight w k x θ' n = 0 := by
          unfold postWeight; rw [← h0]; simp
        rw [hz]; simp
      · rcases (lik_nonneg k x θ' n).eq_or_lt with hl0 | hl
        · have hz : postWeight w k x θ' n = 0 := by
            unfold postWeight; rw [← hl0]; simp
          rw [hz]; simp
        · have hq : postWeight w k x θ' n / w.prob θ'
              = lik k x θ' n / seqEvidence w k x n := by
            unfold postWeight; field_simp
          rw [hq, Real.log_div hl.ne' hevn.ne']
          ring
    rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.sum_mul]
    have hs : ∑ θ', postWeight w k x θ' n = 1 := (seqPosterior w k x n hevn).sum_one
    rw [hs, one_mul]
  have hpred : ∀ a, (bayesLearner w k x hev n).prob a
      = ∑ θ', postWeight w k x θ' n * (k θ').prob a := by
    intro a
    change (∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a) / seqEvidence w k x n = _
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    unfold postWeight; ring
  have hJ : ∀ i, i < n → ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob (x i))
      ≤ Real.log ((bayesLearner w k x hev n).prob (x i)) := by
    intro i hi
    rw [hpred (x i)]
    exact weighted_log_le_log_sum _ _ (fun θ' => (seqPosterior w k x n hevn).nonneg θ')
      (seqPosterior w k x n hevn).sum_one
      (fun θ' h => lik_factor_pos k x θ' n (hpostpos θ' h) i hi)
  have hswap : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      = ∑ i ∈ range n, ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob (x i)) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    rcases ((seqPosterior w k x n hevn).nonneg θ').eq_or_lt with h0 | hpos
    · have hz : postWeight w k x θ' n = 0 := h0.symm
      rw [hz]; simp
    · have hl := hpostpos θ' hpos
      have : Real.log (lik k x θ' n) = ∑ i ∈ range n, Real.log ((k θ').prob (x i)) := by
        unfold lik
        exact Real.log_prod
          (fun i hi => (lik_factor_pos k x θ' n hl i (Finset.mem_range.mp hi)).ne')
      rw [this, Finset.mul_sum]
  have hcode : codeLen (bayesLearner w k x hev) x n n
      = - ∑ i ∈ range n, Real.log ((bayesLearner w k x hev n).prob (x i)) := by
    unfold codeLen infoContent; rw [Finset.sum_neg_distrib]
  have hle : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      ≤ ∑ i ∈ range n, Real.log ((bayesLearner w k x hev n).prob (x i)) := by
    rw [hswap]
    exact Finset.sum_le_sum fun i hi => hJ i (Finset.mem_range.mp hi)
  rw [hKL, hcode]
  linarith

/-- **The summed reward is never negative (content, corollary).** On every data
    string, the summed eq.-(5) reward of the Bayes plug-in learner is `≥ 0`; the
    sign of single step rewards is not studied here. The posterior is absolutely continuous
    with respect to the prior, so the in-tree `klDivD` in
    `netInfoGain_le_total_reward` is a true divergence, hence `≥ 0`. -/
theorem bayes_total_reward_nonneg (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (n : ℕ) :
    0 ≤ totalProgress (codeLen (bayesLearner w k x hev) x) n := by
  refine le_trans ?_ (netInfoGain_le_total_reward w k x hev n)
  refine klDivD_nonneg_of_absolutelyContinuous _ _ ?_
  intro θ' h0
  change postWeight w k x θ' n = 0
  unfold postWeight
  rw [h0]
  simp

end Lower

/-! ## Part 6 — the upper bound: prior surprisal plus a KL gap -/

section Upper

variable {α Θ : Type*} [Fintype α] [DecidableEq α] [Fintype Θ]

omit [DecidableEq α] in
/-- Bookkeeping: one hypothesis of positive weight and full support gives every
    model of the Bayes learner full support. -/
theorem bayesLearner_full_support (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (a : α) :
    0 < (bayesLearner w k x hev n).prob a := by
  have hterm : 0 < w.prob θ * lik k x θ n * (k θ).prob a :=
    mul_pos (mul_pos hw (lik_pos k x θ n hk)) (hk a)
  have hsum : 0 < ∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a :=
    lt_of_lt_of_le hterm
      (Finset.single_le_sum
        (f := fun θ' => w.prob θ' * lik k x θ' n * (k θ').prob a)
        (fun θ' _ => mul_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ' n))
          ((k θ').nonneg _)) (Finset.mem_univ θ))
  exact div_pos hsum (hev n)

/-- **Upper bound: prior surprisal plus a KL gap (content).** For any hypothesis
    `θ` of positive prior weight and full support and every nonempty prefix,
    the summed reward is at most `-log w θ + n · (KL(emp ‖ k θ) - KL(emp ‖ q_n))`,
    with `emp` the empirical law of the first `n` symbols and `q_n` the final
    predictive. Mixture regret (`online_codeLen_bayesLearner_le`) plus the method
    of types. Off class the bound can grow linearly in `n`; it is not a lifetime
    bound. -/
theorem bayes_total_reward_le_prior_surprisal_add_kl_gap (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      ≤ - Real.log (w.prob θ)
        + n * (klDivD (empirical x n hn) (k θ)
               - klDivD (empirical x n hn) (bayesLearner w k x hev n)) := by
  rw [total_reward_eq]
  have h1 := online_codeLen_bayesLearner_le w k x hev θ hw hk n
  have hs : ∑ t ∈ range n, infoContent (k θ) (x t)
      = n * crossEntropy (empirical x n hn) (k θ) :=
    codeLen_eq_mul_crossEntropy (fun _ => k θ) x 0 n hn
  rw [crossEntropy_eq_H_add_kl _ _ hk, mul_add] at hs
  have hc : codeLen (bayesLearner w k x hev) x n n
      = n * crossEntropy (empirical x n hn) (bayesLearner w k x hev n) :=
    codeLen_eq_mul_crossEntropy _ x n n hn
  rw [crossEntropy_eq_H_add_kl _ _ (bayesLearner_full_support w k x hev θ hw hk n),
    mul_add] at hc
  rw [mul_sub]
  linarith

/-- **In class, at one time (thin).** At a time `n` whose empirical law equals the
    hypothesis `k θ` (positive weight, full support), the summed reward up to `n`
    is at most `log (1 / w θ)`, whatever the entropy of `k θ`. The hypothesis fixes
    the type at that `n` only, and no monotonicity in `n` is proved, so nothing
    follows for other times. Satisfiable: `empirical_eq_hypothesis_satisfiable`. -/
theorem bayes_total_reward_le_prior_surprisal_of_empirical_eq (w : FinDist Θ)
    (k : Θ → FinDist α) (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n)
    (htype : empirical x n hn = k θ) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n ≤ - Real.log (w.prob θ) := by
  have h := bayes_total_reward_le_prior_surprisal_add_kl_gap w k x hev θ hw hk n hn
  rw [htype, klDivD_self] at h
  have hkl : 0 ≤ klDivD (k θ) (bayesLearner w k x hev n) :=
    klDivD_nonneg_of_absolutelyContinuous _ _
      (fun i h0 => absurd h0 (bayesLearner_full_support w k x hev θ hw hk n i).ne')
  have hn' : (0 : ℝ) ≤ n := by positivity
  nlinarith

omit [DecidableEq α] in
/-- **Control (degenerate class, thin).** If every hypothesis has the same law, the
    learner never moves and the summed reward is `0` on every string. Inside the
    proof every model of the learner is `k θ`, so the KL gap of
    `bayes_total_reward_le_prior_surprisal_add_kl_gap` is exactly the term that a
    looser bound `-log w θ + n · KL(emp ‖ k θ)` would leave out. -/
theorem bayes_total_reward_zero_of_hypotheses_equal (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hdeg : ∀ θ', k θ' = k θ)
    (n : ℕ) : totalProgress (codeLen (bayesLearner w k x hev) x) n = 0 := by
  have hconst : ∀ t, bayesLearner w k x hev t = k θ := by
    intro t
    refine FinDist.ext fun a => ?_
    change (∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob a) / seqEvidence w k x t
      = (k θ).prob a
    have : ∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob a
        = seqEvidence w k x t * (k θ).prob a := by
      unfold seqEvidence
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun θ' _ => ?_
      rw [hdeg θ']
    rw [this]
    field_simp [(hev t).ne']
  exact CompressionProgress.constant_predictor_earns_zero _
    (fun s s' t => by unfold codeLen; rw [hconst, hconst]) n

end Upper

/-! ## Part 7 — off class: two biased coins on alternating data -/

/-- Two-hypothesis class on `Fin 2`: `P(0) = 1/4` (hypothesis `0`) and
    `P(0) = 3/4` (hypothesis `1`). -/
noncomputable def twoCoins : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (1 / 4) (by norm_num) (by norm_num)
  else biasCoin (3 / 4) (by norm_num) (by norm_num)

/-- The alternating data string `0, 1, 0, 1, …`. Its empirical law at every even
    time is the fair coin, which is in neither hypothesis of `twoCoins`. -/
def altData : ℕ → Fin 2 := fun i => if i % 2 = 0 then 0 else 1

/-- Definitional: even positions of `altData` carry `0`. -/
theorem altData_even (m : ℕ) : altData (2 * m) = 0 := by simp [altData]

/-- Definitional: odd positions of `altData` carry `1`. -/
theorem altData_odd (m : ℕ) : altData (2 * m + 1) = 1 := by
  have : (2 * m + 1) % 2 = 1 := by omega
  simp [altData, this]

/-- Bookkeeping: both hypotheses give the first `2m` alternating symbols
    likelihood `(3/16)^m`. -/
theorem lik_alt (θ : Fin 2) (m : ℕ) : lik twoCoins altData θ (2 * m) = (3 / 16 : ℝ) ^ m := by
  induction m with
  | zero => simp [lik]
  | succ m ih =>
    have h2 : 2 * (m + 1) = 2 * m + 1 + 1 := by ring
    rw [h2, lik_succ, lik_succ, ih, altData_even, altData_odd, pow_succ]
    fin_cases θ <;> simp [twoCoins, biasCoin] <;> ring

/-- Bookkeeping: the in-tree uniform prior `uniformDist (Fin 2)` gives each of the
    two hypotheses positive weight. -/
theorem uniformDist_fin_two_prob_pos (i : Fin 2) : 0 < (uniformDist (Fin 2)).prob i := by
  simp [uniformDist]

/-- Bookkeeping: hypothesis `0` of `twoCoins` has full support. -/
theorem twoCoins_zero_full_support : ∀ a, 0 < (twoCoins 0).prob a := by
  intro a; fin_cases a <;> norm_num [twoCoins, biasCoin]

/-- Bookkeeping: every prefix of `altData` has positive evidence under
    `uniformDist (Fin 2)` and `twoCoins`; the argument `hev` of the witnesses. -/
theorem alt_seqEvidence_pos : ∀ t, 0 < seqEvidence (uniformDist (Fin 2)) twoCoins altData t :=
  seqEvidence_pos_of_full_support (uniformDist (Fin 2)) twoCoins altData 0 (uniformDist_fin_two_prob_pos 0)
    twoCoins_zero_full_support

/-- Bookkeeping: the evidence of the first `2m` alternating symbols is `(3/16)^m`. -/
theorem alt_seqEvidence_even (m : ℕ) :
    seqEvidence (uniformDist (Fin 2)) twoCoins altData (2 * m) = (3 / 16 : ℝ) ^ m := by
  unfold seqEvidence
  rw [Fin.sum_univ_two, lik_alt, lik_alt]
  simp [uniformDist]
  ring

/-- **The posterior returns to the prior (thin).** After every even number of
    alternating symbols the posterior is the uniform prior again, so the net
    information gain there is `0` (`alt_netInfoGain_even_eq_zero`). -/
theorem alt_seqPosterior_even_eq_prior (m : ℕ) :
    seqPosterior (uniformDist (Fin 2)) twoCoins altData (2 * m) (alt_seqEvidence_pos _) = uniformDist (Fin 2) := by
  refine FinDist.ext fun θ => ?_
  change postWeight (uniformDist (Fin 2)) twoCoins altData θ (2 * m) = (uniformDist (Fin 2)).prob θ
  unfold postWeight
  rw [alt_seqEvidence_even, lik_alt]
  have hc : (0 : ℝ) < (3 / 16) ^ m := by positivity
  field_simp

/-- Bookkeeping: on the alternating string the net information gain
    `KL(posterior ‖ prior)` is `0` at every even time, so the lower bound
    `netInfoGain_le_total_reward` is `0 ≤ total` there. -/
theorem alt_netInfoGain_even_eq_zero (m : ℕ) :
    klDivD (seqPosterior (uniformDist (Fin 2)) twoCoins altData (2 * m) (alt_seqEvidence_pos _))
      (uniformDist (Fin 2)) = 0 := by
  rw [alt_seqPosterior_even_eq_prior, klDivD_self]

/-- **Exact summed reward off class (content, one instance).** On the alternating
    string, the summed eq.-(5) reward of the Bayes plug-in learner over `2m` steps
    is exactly `m · log (4/3)`. -/
theorem alt_total_reward (m : ℕ) :
    totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos)
      altData) (2 * m) = m * Real.log (4 / 3) := by
  rw [bayes_total_reward_eq]
  have hpred : ∀ a,
      (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos (2 * m)).prob a = 1 / 2 := by
    intro a
    change (∑ θ', (uniformDist (Fin 2)).prob θ' * lik twoCoins altData θ' (2 * m) * (twoCoins θ').prob a)
        / seqEvidence (uniformDist (Fin 2)) twoCoins altData (2 * m) = 1 / 2
    have hc : (0 : ℝ) < (3 / 16) ^ m := by positivity
    rw [alt_seqEvidence_even, Fin.sum_univ_two, lik_alt, lik_alt]
    fin_cases a <;> simp [uniformDist, twoCoins, biasCoin] <;> field_simp <;> ring
  have hcode : codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos) altData
      (2 * m) (2 * m) = 2 * m * Real.log 2 := by
    unfold codeLen infoContent
    simp only [hpred]
    rw [Finset.sum_const, card_range, nsmul_eq_mul, one_div, Real.log_inv]
    push_cast
    ring
  have h16 : Real.log (16 : ℝ) = 4 * Real.log 2 := by
    have : (16 : ℝ) = 2 ^ 4 := by norm_num
    rw [this, Real.log_pow]; push_cast; ring
  have h4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    have : (4 : ℝ) = 2 ^ 2 := by norm_num
    rw [this, Real.log_pow]; push_cast; ring
  rw [alt_seqEvidence_even, hcode, Real.log_pow, Real.log_div (by norm_num) (by norm_num),
    Real.log_div (by norm_num) (by norm_num), h16, h4]
  ring

/-- **Nonvacuity (thin).** On the alternating string the summed reward after two
    symbols is already strictly positive, so `bayes_total_reward_eq` is not
    `0 = 0` there. -/
theorem alt_total_reward_pos :
    0 < totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos)
      altData) (2 * 1) := by
  rw [alt_total_reward]
  have : 0 < Real.log (4 / 3 : ℝ) := Real.log_pos (by norm_num)
  simpa using this

/-- **The in-class hypothesis cannot be dropped (content, one instance).** On the
    alternating string the summed reward after six symbols exceeds the prior
    surprisal `-log (w θ)` of every hypothesis in the class. -/
theorem alt_total_reward_exceeds_prior_surprisal (θ : Fin 2) :
    - Real.log ((uniformDist (Fin 2)).prob θ)
      < totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos)
          altData) (2 * 3) := by
  rw [alt_total_reward]
  have hw : (uniformDist (Fin 2)).prob θ = 1 / 2 := by
    fin_cases θ <;> norm_num [uniformDist, biasCoin]
  rw [hw, one_div, Real.log_inv, neg_neg]
  have : (3 : ℝ) * Real.log (4 / 3) = Real.log ((4 / 3 : ℝ) ^ 3) := by
    rw [Real.log_pow]; push_cast; ring
  push_cast
  rw [this]
  exact Real.log_lt_log (by norm_num) (by norm_num)

/-- **No data-independent bound on the summed reward (content, one instance; the
    limit of the claim).** For this fixed finite class and prior, the summed
    eq.-(5) reward of the Bayes plug-in learner is unbounded along the single
    alternating string. -/
theorem alt_total_reward_unbounded (B : ℝ) :
    ∃ n, B < totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData
      alt_seqEvidence_pos) altData) n := by
  have hpos : 0 < Real.log (4 / 3 : ℝ) := Real.log_pos (by norm_num)
  obtain ⟨m, hm⟩ := exists_nat_gt (B / Real.log (4 / 3))
  refine ⟨2 * m, ?_⟩
  rw [alt_total_reward]
  exact (div_lt_iff₀ hpos).mp hm

/-! ## Part 8 — the in-class hypothesis is satisfiable -/

/-- Two-hypothesis class on `Fin 2` containing the fair coin (hypothesis `0`) and
    `P(0) = 3/4` (hypothesis `1`). -/
noncomputable def fairOrBiasedCoins : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (1 / 2) (by norm_num) (by norm_num)
  else biasCoin (3 / 4) (by norm_num) (by norm_num)

/-- **Witness (thin).** The hypotheses of
    `bayes_total_reward_le_prior_surprisal_of_empirical_eq` hold together: the
    empirical law of `0, 1` is the fair coin, hypothesis `0` of
    `fairOrBiasedCoins`, which has full support and positive weight under
    `uniformDist (Fin 2)`. -/
theorem empirical_eq_hypothesis_satisfiable :
    empirical altData 2 two_pos = fairOrBiasedCoins 0 ∧ (∀ a, 0 < (fairOrBiasedCoins 0).prob a)
      ∧ 0 < (uniformDist (Fin 2)).prob 0 := by
  refine ⟨?_, ?_, uniformDist_fin_two_prob_pos 0⟩
  · refine FinDist.ext fun a => ?_
    have h0 : symCount altData 2 (0 : Fin 2) = 1 := by decide
    have h1 : symCount altData 2 (1 : Fin 2) = 1 := by decide
    fin_cases a
    · change ((symCount altData 2 (0 : Fin 2) : ℝ)) / ((2 : ℕ) : ℝ) = (fairOrBiasedCoins 0).prob 0
      rw [h0]; simp [fairOrBiasedCoins, biasCoin]
    · change ((symCount altData 2 (1 : Fin 2) : ℝ)) / ((2 : ℕ) : ℝ) = (fairOrBiasedCoins 0).prob 1
      rw [h1]; simp [fairOrBiasedCoins, biasCoin]; norm_num
  · intro a; fin_cases a <;> norm_num [fairOrBiasedCoins, biasCoin]

/-! ## Part 9 — the in-class EXPECTED budget (s918)

The open target named in this file's NARRATIVE item (2) through s917, proved in s918.
For a finite class, prior `w`, and a truth `θ` of positive weight and full support,
the expected summed eq.-(5) reward of `bayesLearner` under `(k θ)^n` satisfies
`E[total_n] ≤ log (1 / w θ) + n · log (1 + (A - 1)/n) ≤ log (1 / w θ) + (A - 1)` for every
horizon `n` (`expected_total_reward_le`, `expected_total_reward_le_card`). The other
hypotheses need no support condition.

**Conventions (stated because heartbeat 686 found that the essay's exciting readings
lean on them).** Nats (`infoContent = -Real.log`); real-valued code lengths; the
plug-in model is not charged; the reward is undiscounted (`totalProgress`). "Expected"
means the exact finite sum over `Fin n → α` weighted by `∏ i, (k θ).prob (y i)` at one
fixed horizon `n`: a bound on `sup_n E[total_n]`, not on `E[sup_n total_n]`, and not an
almost-sure statement. Pointwise the total still grows linearly on atypical strings.
The whole-bit (integer code length) convention is not examined.

**Proof.** The pointwise bound drops the `- KL(emp ‖ q_n)` term of
`bayes_total_reward_le_prior_surprisal_add_kl_gap`. One Jensen step at the final time
(`weighted_log_le_log_sum`) and the chi-square identity
`E[∑_a emp(a)²/p(a)] = 1 + (A - 1)/n` (binomial second moment, by induction through
`Fin.consEquiv`) give `E[KL(emp ‖ k θ)] ≤ log (1 + (A - 1)/n)`, and then
`n log (1 + c/n) ≤ c`.

**What this is and is not.** Textbook content: mixture dominance regret, the method of
types, and a chi-square bound on the expected divergence of the empirical law. No
novelty is claimed. The budget is loose. Exact enumeration on small classes (s918
scope, `META/s918-scope/bayes-budget/check_tight.out`, numeric only) found a largest
excess `E[total] - log (1 / w θ)` of about `0.12` for `A = 2` and `0.18` for `A = 3`,
against budgets of `1` and `2`. Only the necessity of some positive term is
kernel-checked (`expected_total_exceeds_prior_surprisal`). Strings are padded to
streams by a default symbol; `totalOn_indep_pad` shows the padding is cosmetic. -/

/-! ### Part 9a — the i.i.d. law on strings of length `n`, as finite sums -/

section IID

variable {α : Type*} [Fintype α]

/-- i.i.d. weight of a length-`n` string under `p`: `∏ i, p (y i)`. -/
noncomputable def iidWeight (p : FinDist α) {n : ℕ} (y : Fin n → α) : ℝ :=
  ∏ i, p.prob (y i)

/-- Expectation under `p^n` of a function of length-`n` strings (a finite sum). -/
noncomputable def iidExp (p : FinDist α) (n : ℕ) (f : (Fin n → α) → ℝ) : ℝ :=
  ∑ y : Fin n → α, iidWeight p y * f y

theorem iidWeight_nonneg (p : FinDist α) {n : ℕ} (y : Fin n → α) : 0 ≤ iidWeight p y :=
  Finset.prod_nonneg fun _ _ => p.nonneg _

/-- The weights sum to one: `Fintype.prod_sum` read backwards. -/
theorem iidWeight_sum_one (p : FinDist α) (n : ℕ) : ∑ y : Fin n → α, iidWeight p y = 1 := by
  unfold iidWeight
  rw [← Fintype.prod_sum (fun (_ : Fin n) (a : α) => p.prob a)]
  simp [p.sum_one]

theorem iidExp_mono (p : FinDist α) (n : ℕ) (f g : (Fin n → α) → ℝ) (h : ∀ y, f y ≤ g y) :
    iidExp p n f ≤ iidExp p n g :=
  Finset.sum_le_sum fun y _ => mul_le_mul_of_nonneg_left (h y) (iidWeight_nonneg p y)

theorem iidExp_const (p : FinDist α) (n : ℕ) (c : ℝ) : iidExp p n (fun _ => c) = c := by
  unfold iidExp
  rw [← Finset.sum_mul, iidWeight_sum_one, one_mul]

theorem iidExp_add (p : FinDist α) (n : ℕ) (f g : (Fin n → α) → ℝ) :
    iidExp p n (fun y => f y + g y) = iidExp p n f + iidExp p n g := by
  unfold iidExp
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_const_mul (p : FinDist α) (n : ℕ) (c : ℝ) (f : (Fin n → α) → ℝ) :
    iidExp p n (fun y => c * f y) = c * iidExp p n f := by
  unfold iidExp
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_sum {ι : Type*} [Fintype ι] (p : FinDist α) (n : ℕ) (f : ι → (Fin n → α) → ℝ) :
    iidExp p n (fun y => ∑ i, f i y) = ∑ i, iidExp p n (f i) := by
  unfold iidExp
  simp_rw [Finset.mul_sum]
  exact Finset.sum_comm

/-- One more symbol: peel the first coordinate (`Fin.consEquiv`). Engine of both moments. -/
theorem iidExp_succ (p : FinDist α) (n : ℕ) (F : (Fin (n + 1) → α) → ℝ) :
    iidExp p (n + 1) F = ∑ b, p.prob b * iidExp p n (fun y => F (Fin.cons b y)) := by
  unfold iidExp
  rw [← Fintype.sum_equiv (Fin.consEquiv (fun _ : Fin (n + 1) => α))
    (fun q => iidWeight p (Fin.cons q.1 q.2 : Fin (n + 1) → α) * F (Fin.cons q.1 q.2)) _
    (fun q => rfl)]
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  simp only [iidWeight, Fin.prod_univ_succ, Fin.cons_zero, Fin.cons_succ]
  ring

end IID

section Counts

variable {α : Type*} [DecidableEq α]

/-- Count of symbol `a` in a finite string, as a real indicator sum. -/
noncomputable def finCount {n : ℕ} (y : Fin n → α) (a : α) : ℝ :=
  ∑ i, if y i = a then (1 : ℝ) else 0

theorem finCount_cons {n : ℕ} (b : α) (y : Fin n → α) (a : α) :
    finCount (Fin.cons b y : Fin (n + 1) → α) a = (if b = a then 1 else 0) + finCount y a := by
  unfold finCount
  rw [Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ]

theorem finCount_zero (y : Fin 0 → α) (a : α) : finCount y a = 0 := by simp [finCount]

/-- Extend a length-`n` string to a stream by a default symbol (only the first `n`
    symbols are ever read by the total at horizon `n`). -/
def padString {n : ℕ} (a0 : α) (y : Fin n → α) : ℕ → α :=
  fun i => if h : i < n then y ⟨i, h⟩ else a0

/-- Bridge to `PrequentialProgress.symCount`. -/
theorem symCount_padString {n : ℕ} (a0 : α) (y : Fin n → α) (a : α) :
    (symCount (padString a0 y) n a : ℝ) = finCount y a := by
  unfold symCount finCount padString
  rw [← Finset.sum_boole, Finset.sum_range]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp [i.isLt]

end Counts

section Moments

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- First moment of a count: `E[N_a] = n p(a)`. -/
theorem iidExp_finCount (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => finCount y a) = n * p.prob a := by
  induction n with
  | zero => simp [finCount_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    simp_rw [finCount_cons, iidExp_add, iidExp_const, ih]
    simp_rw [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, p.sum_one]
    simp [Finset.sum_ite_eq']
    ring

/-- Second moment of a count: `E[N_a²] = n p(a) + n (n-1) p(a)²`. -/
theorem iidExp_finCount_sq (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => finCount y a ^ 2) = n * p.prob a + n * (n - 1) * p.prob a ^ 2 := by
  induction n with
  | zero => simp [finCount_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    have hsq : ∀ b (y : Fin n → α), finCount (Fin.cons b y : Fin (n + 1) → α) a ^ 2
        = (if b = a then 1 else 0) + (2 * (if b = a then 1 else 0)) * finCount y a
          + finCount y a ^ 2 := by
      intro b y
      rw [finCount_cons]
      split_ifs <;> ring
    simp_rw [hsq, iidExp_add, iidExp_const, iidExp_const_mul, iidExp_finCount, ih]
    simp_rw [mul_add, Finset.sum_add_distrib]
    have e1 : ∑ b, p.prob b * (if b = a then (1 : ℝ) else 0) = p.prob a := by simp
    have e2 : ∑ b, p.prob b * (2 * (if b = a then (1 : ℝ) else 0) * (n * p.prob a))
        = 2 * p.prob a * (n * p.prob a) := by
      simp [Finset.sum_ite_eq']; ring
    have e3 : ∀ c : ℝ, ∑ b, p.prob b * c = c := fun c => by
      rw [← Finset.sum_mul, p.sum_one, one_mul]
    rw [e1, e2, e3, e3]
    push_cast; ring

/-- Chi-square identity: `E[∑_a emp(a)² / p(a)] = 1 + (A - 1)/n` (full support, `n > 0`). -/
theorem iidExp_chiSq (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (n : ℕ) (hn : 0 < n) :
    iidExp p n (fun y => ∑ a, (finCount y a / n) ^ 2 / p.prob a)
      = 1 + ((Fintype.card α : ℝ) - 1) / n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  rw [iidExp_sum]
  have hterm : ∀ a, iidExp p n (fun y => (finCount y a / n) ^ 2 / p.prob a)
      = 1 / n + ((n : ℝ) - 1) / n * p.prob a := by
    intro a
    have hpa := (hp a).ne'
    have : (fun y : Fin n → α => (finCount y a / n) ^ 2 / p.prob a)
        = fun y => (1 / ((n : ℝ) ^ 2 * p.prob a)) * finCount y a ^ 2 := by
      funext y; field_simp
    rw [this, iidExp_const_mul, iidExp_finCount_sq]
    field_simp
  simp_rw [hterm]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, p.sum_one, Finset.sum_const, Finset.card_univ,
    nsmul_eq_mul]
  field_simp
  ring

end Moments

/-! ### Part 9b — the expected divergence of the empirical law -/

section KL

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Jensen step (the mid form).** `E[KL(emp ‖ p)] ≤ log (1 + (A-1)/n)`. Weights
    `iidWeight y * emp_y(a)` on `(Fin n → α) × α`, points `emp_y(a) / p(a)`; the in-tree
    `weighted_log_le_log_sum` (BayesLearnerProgress.lean:546) does the concavity. -/
theorem iidExp_kl_empirical_le (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (a0 : α) (n : ℕ)
    (hn : 0 < n) :
    iidExp p n (fun y => klDivD (empirical (padString a0 y) n hn) p)
      ≤ Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  have he' : ∀ (y : Fin n → α) a, (empirical (padString a0 y) n hn).prob a = finCount y a / n :=
    fun y a => by
      change (symCount (padString a0 y) n a : ℝ) / n = _
      rw [symCount_padString]
  have hJ := weighted_log_le_log_sum (ι := (Fin n → α) × α)
    (fun q => iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2)
    (fun q => (empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2)
    (fun q => mul_nonneg (iidWeight_nonneg p q.1) ((empirical _ n hn).nonneg _))
    (by
      rw [Fintype.sum_prod_type]
      simp_rw [← Finset.mul_sum, (empirical _ n hn).sum_one, mul_one]
      exact iidWeight_sum_one p n)
    (fun q hq => div_pos (pos_of_mul_pos_right hq (iidWeight_nonneg p q.1)) (hp q.2))
  have hL : iidExp p n (fun y => klDivD (empirical (padString a0 y) n hn) p)
      = ∑ q : (Fin n → α) × α, iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2
          * Real.log ((empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2) := by
    rw [Fintype.sum_prod_type]
    unfold iidExp klDivD
    simp_rw [Finset.mul_sum, mul_assoc]
  have hR : ∑ q : (Fin n → α) × α, iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2
          * ((empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2)
      = iidExp p n (fun y => ∑ a, (finCount y a / n) ^ 2 / p.prob a) := by
    rw [Fintype.sum_prod_type]
    unfold iidExp
    simp_rw [Finset.mul_sum, he']
    refine Finset.sum_congr rfl fun y _ => Finset.sum_congr rfl fun a _ => ?_
    ring
  rw [hL]
  rw [hR, iidExp_chiSq p hp n hn] at hJ
  exact hJ

omit [DecidableEq α] in
/-- **Chi-square step (cheaper alternative, no Jensen).** Pointwise
    `KL(q ‖ p) ≤ ∑ q²/p - 1` from `log t ≤ t - 1`; then `n E[KL] ≤ A - 1` directly. -/
theorem klDivD_le_chiSq (q p : FinDist α) (hp : ∀ a, 0 < p.prob a) :
    klDivD q p ≤ (∑ a, q.prob a ^ 2 / p.prob a) - 1 := by
  have h : ∀ a, q.prob a * Real.log (q.prob a / p.prob a)
      ≤ q.prob a ^ 2 / p.prob a - q.prob a := by
    intro a
    rcases (q.nonneg a).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have h1 := mul_le_mul_of_nonneg_left
        (Real.log_le_sub_one_of_pos (div_pos hpos (hp a))) hpos.le
      have h2 : q.prob a * (q.prob a / p.prob a - 1) = q.prob a ^ 2 / p.prob a - q.prob a := by
        field_simp
      linarith
  unfold klDivD
  calc ∑ a, q.prob a * Real.log (q.prob a / p.prob a)
      ≤ ∑ a, (q.prob a ^ 2 / p.prob a - q.prob a) := Finset.sum_le_sum fun a _ => h a
    _ = _ := by rw [Finset.sum_sub_distrib, q.sum_one]

/-- `n log (1 + c/n) ≤ c`, from `log t ≤ t - 1`. -/
theorem nat_mul_log_one_add_div_le (c : ℝ) (hc : 0 ≤ c) (n : ℕ) :
    (n : ℝ) * Real.log (1 + c / n) ≤ c := by
  rcases Nat.eq_zero_or_pos n with h0 | hpos
  · subst h0; simpa using hc
  · have hn : (0 : ℝ) < n := by exact_mod_cast hpos
    have h1 : 0 < 1 + c / n := by positivity
    have := Real.log_le_sub_one_of_pos h1
    have h2 : (n : ℝ) * Real.log (1 + c / n) ≤ n * (1 + c / n - 1) :=
      mul_le_mul_of_nonneg_left this hn.le
    have h3 : (n : ℝ) * (1 + c / n - 1) = c := by field_simp; ring
    linarith

end KL

/-! ### Part 9c — the pointwise bound, the target, and the assembly -/

section Target

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- **Pointwise (the critic's `bayes_lifetime_curiosity_le`, not in tree at HEAD).** Drops
    the `- KL(emp ‖ q_n)` term of the landed sharp bound. -/
theorem bayes_total_reward_le_prior_surprisal_add_kl [DecidableEq α] (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      ≤ - Real.log (w.prob θ) + n * klDivD (empirical x n hn) (k θ) := by
  have h := bayes_total_reward_le_prior_surprisal_add_kl_gap w k x hev θ hw hk n hn
  have hkl : 0 ≤ klDivD (empirical x n hn) (bayesLearner w k x hev n) :=
    klDivD_nonneg _ _ (bayesLearner_full_support w k x hev θ hw hk n)
  have hn' : (0 : ℝ) ≤ n := by positivity
  nlinarith

/-- The summed reward of the Bayes plug-in learner on the extended string `y`, horizon `n`. -/
noncomputable def totalOn (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) {n : ℕ} (y : Fin n → α) : ℝ :=
  totalProgress (codeLen (bayesLearner w k (padString a0 y)
    (seqEvidence_pos_of_full_support w k (padString a0 y) θ hw hk)) (padString a0 y)) n

/-- **TARGET (mid form).** For a finite class, prior `w`, truth `θ` of positive weight and
    full support (no support hypothesis on the other hypotheses), and every horizon `n`, the
    expected summed eq.-(5) reward under `(k θ)^n` is at most
    `log (1 / w θ) + n log (1 + (A - 1)/n)`. -/
theorem expected_total_reward_le (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
      ≤ - Real.log (w.prob θ) + n * Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  classical
  rcases Nat.eq_zero_or_pos n with h0 | hn
  · subst h0
    have hz : ∀ y : Fin 0 → α, totalOn w k θ hw hk a0 y = 0 := fun y => by
      simp [totalOn, totalProgress]
    have hlog : Real.log (w.prob θ) ≤ 0 := Real.log_nonpos (w.nonneg θ) (w.prob_le_one θ)
    simp only [hz, iidExp_const]
    simp only [CharP.cast_eq_zero, zero_mul, add_zero]
    linarith
  · have hpt : ∀ y : Fin n → α, totalOn w k θ hw hk a0 y
        ≤ - Real.log (w.prob θ) + n * klDivD (empirical (padString a0 y) n hn) (k θ) :=
      fun y => bayes_total_reward_le_prior_surprisal_add_kl w k (padString a0 y) _ θ hw hk n hn
    have h1 := iidExp_mono (k θ) n _ _ hpt
    rw [iidExp_add, iidExp_const, iidExp_const_mul] at h1
    have h2 := iidExp_kl_empirical_le (k θ) hk a0 n hn
    have hn' : (0 : ℝ) ≤ n := by positivity
    nlinarith

/-- **TARGET (decision-record form).** `E[total] ≤ log (1 / w θ) + (A - 1)`, every `n`. -/
theorem expected_total_reward_le_card (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
      ≤ - Real.log (w.prob θ) + ((Fintype.card α : ℝ) - 1) := by
  have h := expected_total_reward_le w k θ hw hk a0 n
  have hA : (0 : ℝ) ≤ (Fintype.card α : ℝ) - 1 := by
    have := (k θ).card_pos
    have : (1 : ℝ) ≤ Fintype.card α := by exact_mod_cast this
    linarith
  have := nat_mul_log_one_add_div_le _ hA n
  linarith

/-- The total at horizon `n` reads only `x 0, …, x (n-1)`. Via the headline identity. -/
theorem total_reward_congr (w : FinDist Θ) (k : Θ → FinDist α) (x x' : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (hev' : ∀ t, 0 < seqEvidence w k x' t) (n : ℕ)
    (h : ∀ i, i < n → x i = x' i) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      = totalProgress (codeLen (bayesLearner w k x' hev') x') n := by
  have hlik : ∀ θ', lik k x θ' n = lik k x' θ' n := fun θ' =>
    Finset.prod_congr rfl fun i hi => by rw [h i (Finset.mem_range.mp hi)]
  have hev_eq : seqEvidence w k x n = seqEvidence w k x' n := by
    unfold seqEvidence; simp_rw [hlik]
  have hq : bayesLearner w k x hev n = bayesLearner w k x' hev' n := by
    refine FinDist.ext fun a => ?_
    change (∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a) / seqEvidence w k x n
      = (∑ θ', w.prob θ' * lik k x' θ' n * (k θ').prob a) / seqEvidence w k x' n
    simp_rw [hlik, hev_eq]
  rw [bayes_total_reward_eq, bayes_total_reward_eq, hev_eq]
  congr 1
  unfold codeLen
  rw [hq]
  exact Finset.sum_congr rfl fun i hi => by rw [h i (Finset.mem_range.mp hi)]

/-- **Default-symbol irrelevance (meaning check).** The padding symbol `a0` is cosmetic, so
    the expectation is of the learner's reward, not of an artefact of the padding. -/
theorem totalOn_indep_pad (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 a1 : α) {n : ℕ} (y : Fin n → α) :
    totalOn w k θ hw hk a0 y = totalOn w k θ hw hk a1 y := by
  unfold totalOn
  exact total_reward_congr w k _ _ _ _ n fun i hi => by simp [padString, hi]

end Target

/-! ### Part 9d — the budget term is necessary: `E[total] > log (1 / w θ)` at `n = 1` -/

section Witness

open PhysProof.InformationTheory.PrequentialProgress (biasCoin)

/-- Prior `(9/10, 1/10)` on two hypotheses. -/
noncomputable def budgetWitnessPrior : FinDist (Fin 2) :=
  biasCoin (9 / 10) (by norm_num) (by norm_num)

/-- Truth `0`: `P(0) = 9/10`; alternative `1`: `P(0) = 1/100`. Both full support. -/
noncomputable def budgetWitnessModels : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (9 / 10) (by norm_num) (by norm_num)
  else biasCoin (1 / 100) (by norm_num) (by norm_num)

theorem budgetWitnessPrior_pos : 0 < budgetWitnessPrior.prob 0 := by
  norm_num [budgetWitnessPrior, biasCoin]

theorem budgetWitnessModels_full : ∀ a, 0 < (budgetWitnessModels 0).prob a := by
  intro a; fin_cases a <;> norm_num [budgetWitnessModels, biasCoin]

/-- The witness learner's summed reward on a padded string (an abbreviation for
    `totalOn` at the witness class, truth `0`, padding symbol `0`). -/
noncomputable abbrev budgetWitnessTotal {n : ℕ} (y : Fin n → Fin 2) : ℝ :=
  totalOn budgetWitnessPrior budgetWitnessModels 0 budgetWitnessPrior_pos
    budgetWitnessModels_full 0 y

theorem iidExp_zero {α : Type*} [Fintype α] (p : FinDist α)
    (f : (Fin 0 → α) → ℝ) : iidExp p 0 f = f Fin.elim0 := by
  unfold iidExp iidWeight
  rw [Fintype.sum_unique]
  simp only [Finset.univ_eq_empty, Finset.prod_empty, one_mul]
  congr 1

/-- The total at horizon 1 on a string whose first symbol is `b`:
    `log (∑_θ w θ k_θ(b)² / ξ(b)²)`. -/
theorem total_reward_one {α Θ : Type*} [Fintype α] [Fintype Θ]
    (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) :
    totalProgress (codeLen (bayesLearner w k x hev) x) 1
      = - Real.log (∑ θ, w.prob θ * (k θ).prob (x 0))
        + Real.log ((∑ θ, w.prob θ * (k θ).prob (x 0) * (k θ).prob (x 0))
            / ∑ θ, w.prob θ * (k θ).prob (x 0)) := by
  rw [bayes_total_reward_eq]
  have hs : seqEvidence w k x 1 = ∑ θ, w.prob θ * (k θ).prob (x 0) := by
    unfold seqEvidence lik; simp
  have hc : codeLen (bayesLearner w k x hev) x 1 1
      = - Real.log ((∑ θ, w.prob θ * (k θ).prob (x 0) * (k θ).prob (x 0))
            / ∑ θ, w.prob θ * (k θ).prob (x 0)) := by
    unfold codeLen infoContent
    simp only [Finset.sum_range_one]
    change - Real.log ((∑ θ, w.prob θ * lik k x θ 1 * (k θ).prob (x 0)) / seqEvidence w k x 1) = _
    rw [hs]
    unfold lik; simp
  rw [hs, hc]; ring

/-- **Necessity witness (kernel-checked).** In this in-class instance the expected summed
    reward after ONE symbol already exceeds the prior surprisal `log (1 / w θ)`; so the
    `(A - 1)`-type term of the target cannot be dropped. -/
theorem expected_total_exceeds_prior_surprisal :
    - Real.log (budgetWitnessPrior.prob 0)
      < iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y) := by
  rw [iidExp_succ]
  simp only [iidExp_zero]
  unfold budgetWitnessTotal totalOn
  simp only [total_reward_one]
  have hx : ∀ b : Fin 2, padString (0 : Fin 2) (Fin.cons b Fin.elim0 : Fin 1 → Fin 2) 0 = b := by
    intro b; simp [padString]
  simp only [hx, Fin.sum_univ_two]
  norm_num [budgetWitnessPrior, budgetWitnessModels, biasCoin]
  have h1 : Real.log ((72901 / 81100 : ℝ) ^ 9 * (1189 / 2100) * (9 / 10) ^ 10
        / ((811 / 1000) ^ 9 * (189 / 1000)))
      = 9 * Real.log (72901 / 81100) + Real.log (1189 / 2100) + 10 * Real.log (9 / 10)
        - (9 * Real.log (811 / 1000) + Real.log (189 / 1000)) := by
    rw [Real.log_div (by norm_num) (by norm_num), Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num), Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    push_cast; ring
  have h2 : 0 < Real.log ((72901 / 81100 : ℝ) ^ 9 * (1189 / 2100) * (9 / 10) ^ 10
        / ((811 / 1000) ^ 9 * (189 / 1000))) := Real.log_pos (by norm_num)
  linarith

/-- Sandwich at the witness: `log (10/9) < E[total_1] ≤ log (10/9) + 1`. The target applies
    to the witness class (its hypotheses are instantiated, not vacuous). -/
example : - Real.log (budgetWitnessPrior.prob 0)
      < iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y)
    ∧ iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y)
      ≤ - Real.log (budgetWitnessPrior.prob 0) + ((Fintype.card (Fin 2) : ℝ) - 1) :=
  ⟨expected_total_exceeds_prior_surprisal,
    expected_total_reward_le_card budgetWitnessPrior budgetWitnessModels 0
      budgetWitnessPrior_pos budgetWitnessModels_full 0 1⟩

/-- Mutation control: the target with the `(A - 1)` budget deleted is kernel-refuted. -/
example : ¬ (∀ n, iidExp (budgetWitnessModels 0) n (fun y => budgetWitnessTotal y)
    ≤ - Real.log (budgetWitnessPrior.prob 0)) := fun h =>
  absurd (h 1) (not_le.mpr expected_total_exceeds_prior_surprisal)

end Witness

/-! ## Inline tests -/

#check @bayes_total_reward_eq
#check @netInfoGain_le_total_reward
#check @bayes_total_reward_le_prior_surprisal_add_kl_gap
#check @alt_total_reward_unbounded

/-- The in-class bound on a concrete instance: with the fair coin in the class and
    data `0, 1`, the summed reward over two steps is at most `log 2`. -/
example :
    totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) fairOrBiasedCoins altData
      (seqEvidence_pos_of_full_support (uniformDist (Fin 2)) fairOrBiasedCoins altData 0 (uniformDist_fin_two_prob_pos 0)
        empirical_eq_hypothesis_satisfiable.2.1)) altData) 2
      ≤ - Real.log ((uniformDist (Fin 2)).prob 0) :=
  bayes_total_reward_le_prior_surprisal_of_empirical_eq _ _ _ _ 0 (uniformDist_fin_two_prob_pos 0)
    empirical_eq_hypothesis_satisfiable.2.1 2 two_pos empirical_eq_hypothesis_satisfiable.1

/-- Off class, after four symbols: the summed reward is `2 · log (4/3)`. -/
example :
    totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos)
      altData) (2 * 2) = 2 * Real.log (4 / 3) := by
  rw [alt_total_reward]; norm_num

/-- The lower bound on the alternating string at an even time reads `0 ≤ total`. -/
example (m : ℕ) :
    0 ≤ totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos)
      altData) (2 * m) := by
  have h := netInfoGain_le_total_reward (uniformDist (Fin 2)) twoCoins altData alt_seqEvidence_pos (2 * m)
  rwa [alt_netInfoGain_even_eq_zero] at h

/-- The lower bound is not always `0 ≤ total`: after one alternating symbol the
    posterior has moved off the prior, so the net information gain is positive. -/
example :
    0 < klDivD (seqPosterior (uniformDist (Fin 2)) twoCoins altData 1 (alt_seqEvidence_pos 1))
      (uniformDist (Fin 2)) := by
  have hac : ∀ i, (uniformDist (Fin 2)).prob i = 0 →
      (seqPosterior (uniformDist (Fin 2)) twoCoins altData 1 (alt_seqEvidence_pos 1)).prob i = 0 :=
    fun i h => absurd h (uniformDist_fin_two_prob_pos i).ne'
  have hne : seqPosterior (uniformDist (Fin 2)) twoCoins altData 1 (alt_seqEvidence_pos 1)
      ≠ uniformDist (Fin 2) := by
    intro h
    have h0 := congrArg (fun d => d.prob 0) h
    change postWeight (uniformDist (Fin 2)) twoCoins altData 0 1 = (uniformDist (Fin 2)).prob 0 at h0
    simp [postWeight, seqEvidence, lik, altData, twoCoins, biasCoin, uniformDist,
      Fin.sum_univ_two] at h0
    norm_num at h0
  exact lt_of_le_of_ne (klDivD_nonneg_of_absolutelyContinuous _ _ hac)
    (fun h => hne ((Bayes.klDivD_eq_zero_iff_of_ac _ _ hac).mp h.symm))

/-- Before any data the posterior of the two-coin class is the uniform prior. -/
example : seqPosterior (uniformDist (Fin 2)) twoCoins altData 0 (alt_seqEvidence_pos 0) = uniformDist (Fin 2) :=
  seqPosterior_zero _ _ _ _

end PhysProof.InformationTheory.BayesLearnerProgress

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.InformationTheory.BayesLearnerProgress
assert_no_sorry lik_nonneg
assert_no_sorry lik_pos
assert_no_sorry lik_succ
assert_no_sorry lik_factor_pos
assert_no_sorry seqEvidence_ge
assert_no_sorry seqEvidence_pos_of_full_support
assert_no_sorry seqEvidence_zero
assert_no_sorry seqPosterior_zero
assert_no_sorry bayesPred_prob_eq_evidence
assert_no_sorry evidence_seqPosterior
assert_no_sorry evidence_seqPosterior_pos
assert_no_sorry seqPosterior_succ_eq_bayesUpdate
assert_no_sorry infoGain_seqPosterior_eq_klDivD_succ
assert_no_sorry infoContent_bayesLearner
assert_no_sorry online_codeLen_bayesLearner
assert_no_sorry online_codeLen_bayesLearner_le
assert_no_sorry bayes_total_reward_eq
assert_no_sorry bayes_rule_log_form
assert_no_sorry bayes_total_reward_theta_split
assert_no_sorry weighted_log_le_log_sum
assert_no_sorry netInfoGain_le_total_reward
assert_no_sorry bayes_total_reward_nonneg
assert_no_sorry bayesLearner_full_support
assert_no_sorry bayes_total_reward_le_prior_surprisal_add_kl_gap
assert_no_sorry bayes_total_reward_le_prior_surprisal_of_empirical_eq
assert_no_sorry bayes_total_reward_zero_of_hypotheses_equal
assert_no_sorry altData_even
assert_no_sorry altData_odd
assert_no_sorry lik_alt
assert_no_sorry uniformDist_fin_two_prob_pos
assert_no_sorry twoCoins_zero_full_support
assert_no_sorry alt_seqEvidence_pos
assert_no_sorry alt_seqEvidence_even
assert_no_sorry alt_seqPosterior_even_eq_prior
assert_no_sorry alt_netInfoGain_even_eq_zero
assert_no_sorry alt_total_reward
assert_no_sorry alt_total_reward_pos
assert_no_sorry alt_total_reward_exceeds_prior_surprisal
assert_no_sorry alt_total_reward_unbounded
assert_no_sorry empirical_eq_hypothesis_satisfiable
assert_pure_kernel lik_nonneg
assert_pure_kernel lik_pos
assert_pure_kernel lik_succ
assert_pure_kernel lik_factor_pos
assert_pure_kernel seqEvidence_ge
assert_pure_kernel seqEvidence_pos_of_full_support
assert_pure_kernel seqEvidence_zero
assert_pure_kernel seqPosterior_zero
assert_pure_kernel bayesPred_prob_eq_evidence
assert_pure_kernel evidence_seqPosterior
assert_pure_kernel evidence_seqPosterior_pos
assert_pure_kernel seqPosterior_succ_eq_bayesUpdate
assert_pure_kernel infoGain_seqPosterior_eq_klDivD_succ
assert_pure_kernel infoContent_bayesLearner
assert_pure_kernel online_codeLen_bayesLearner
assert_pure_kernel online_codeLen_bayesLearner_le
assert_pure_kernel bayes_total_reward_eq
assert_pure_kernel bayes_rule_log_form
assert_pure_kernel bayes_total_reward_theta_split
assert_pure_kernel weighted_log_le_log_sum
assert_pure_kernel netInfoGain_le_total_reward
assert_pure_kernel bayes_total_reward_nonneg
assert_pure_kernel bayesLearner_full_support
assert_pure_kernel bayes_total_reward_le_prior_surprisal_add_kl_gap
assert_pure_kernel bayes_total_reward_le_prior_surprisal_of_empirical_eq
assert_pure_kernel bayes_total_reward_zero_of_hypotheses_equal
assert_pure_kernel altData_even
assert_pure_kernel altData_odd
assert_pure_kernel lik_alt
assert_pure_kernel uniformDist_fin_two_prob_pos
assert_pure_kernel twoCoins_zero_full_support
assert_pure_kernel alt_seqEvidence_pos
assert_pure_kernel alt_seqEvidence_even
assert_pure_kernel alt_seqPosterior_even_eq_prior
assert_pure_kernel alt_netInfoGain_even_eq_zero
assert_pure_kernel alt_total_reward
assert_pure_kernel alt_total_reward_pos
assert_pure_kernel alt_total_reward_exceeds_prior_surprisal
assert_pure_kernel alt_total_reward_unbounded
assert_pure_kernel empirical_eq_hypothesis_satisfiable
-- Part 9 (s918): the in-class expected budget and its necessity witness.
assert_no_sorry expected_total_reward_le
assert_no_sorry expected_total_reward_le_card
assert_pure_kernel iidExp_chiSq
assert_pure_kernel iidExp_kl_empirical_le
assert_pure_kernel bayes_total_reward_le_prior_surprisal_add_kl
assert_pure_kernel expected_total_reward_le
assert_pure_kernel expected_total_reward_le_card
assert_pure_kernel totalOn_indep_pad
assert_pure_kernel expected_total_exceeds_prior_surprisal
end PhysProof.InformationTheory.BayesLearnerProgress
-- ============================================================

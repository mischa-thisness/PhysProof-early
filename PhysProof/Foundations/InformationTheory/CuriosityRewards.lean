/- @dashboard
id: curiosity_rewards
label: Curiosity Rewards (past and future, prediction gain, the known joke)
phase: 10
difficulty: easy
blocks:
blockedBy: bayes_mixture
witness_level: intended
domain: information_theory
desc: Textbook Bayesian information theory for the curiosity rewards of Schmidhuber 2009, over the BayesMixture definition set. Past and future: for a past X and a future X' that are conditionally independent given the hypothesis, I(X;Θ) − I(X;X') is the expected conditional information gain (expected_infoGain_sub_predictiveInfo), so 0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X) (predictiveInfo_chain), strict on one instance (predictiveInfo_chain_strict_witness). I(X;X') is the expected out-of-sample log-loss saving from updating on the past, expectation under the learner's own mixture (predictiveInfo_eq_expected_logLoss_saving), so in the learner's own prior expectation updating cannot hurt prediction (expected_logLoss_saving_bounds); under a fixed true hypothesis inside the prior's support the expected saving is strictly negative (saving_negative_under_truth). Additivity: E[KL(post‖v)] = E[KL(post‖w)] + KL(w‖v) under absolute continuity (expected_klPostTo_split), which is necessary (split_fails_without_ac); iterated, the expected total step-wise information gain over any horizon with history-dependent experiments equals the expected net divergence and lies in [0, H w] for a finite hypothesis class (totalGain_le_prior_entropy); pointwise along a path the gains do not add (infoGain_path_not_additive). One observation: prediction gain = information gain + KL(posterior ‖ twice-updated posterior) (predictionGain_eq_infoGain_add_kl, Bellemare et al. 2016, Lemma 1), the chain 0 ≤ infoGain ≤ predictionGain ≤ surprisal (reward_ladder, strict on one instance), the pointwise decomposition of surprisal, local noise separation, opposite rankings of two channels by expected surprisal and expected information gain, and S3.13's "Once a joke is known, however, it is not funny any more" exactly for a deterministic punchline in the S4.3 measure (known_joke_not_funny) with a noisy-retelling control.
relevance: Schmidhuber's 2009 paper names three curiosity signals in S4 (prediction error, predictor improvement, prior-to-posterior relative entropy) and, in S2.1, the assumption that "a better explanation of the past can only help to better predict the future". On one finite Bayes mixture this module states what is true of those objects and where: the first half of the S2.1 sentence, read for an exact Bayes learner, holds in the learner's own prior expectation and fails under a fixed true hypothesis inside the prior's support, both kernel-checked; the expected S4.3 reward summed over any finite horizon is bounded by the entropy of the starting belief for a finite hypothesis class; the S3.13 joke sentence holds exactly for a deterministic punchline and fails on a noisy retelling (one kernel-checked control). Every general statement is textbook or published (Lindley 1956; the data-processing inequality; Bellemare et al. 2016; Sun, Gomez and Schmidhuber 2011; Orseau, Lattimore and Hutter 2013); the module adds kernel-checked finite statements, small witness computations, and the controls that show which hypotheses are load-bearing. Reuses mixJoint, evidence, bayesUpdate, infoGain, H_mixJoint, H_fst_mixJoint_eq_mutualInfo_add_condEntropy, mutualInfo_eq_zero_iff_indep, interesting_iff_live_hypotheses_disagree, bayesUpdate_eq_prior_of_const_on_support, mutualInfo_mixJoint_const, mutualInfo_reveal and fst_reveal from BayesMixture, and infoContent, H, klDivD, crossEntropy, mutualInfo, uniformDist, dirac, skewCoin and their lemmas from the in-tree Shannon subtree; no in-tree definition is re-declared.
diffRationale: Easy. The data-processing gap is the chain rule H_mixJoint applied twice through the Bayes factorisation of the (past, future) joint; the additivity identity is one log_div expansion per term; the n-step forms are inductions on the horizon; the gap identity is the probe-verified per-term log algebra over the posterior's support. The witnesses are small rational computations on Fin 2 and Fin 3 plus monotonicity of log. Several statements are thin, definitional or bookkeeping and their docstrings say so in the first sentence. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), S2.1, S3.13, S4.1-S4.3; Lindley, "On a Measure of the Information Provided by an Experiment", The Annals of Mathematical Statistics 27(4), 986-1005 (1956), Theorem 2; Bellemare, Srinivasan, Ostrovski, Schaul, Saxton, Munos, "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2 (2016), Theorem 1 and Lemma 1; Sun, Gomez, Schmidhuber, "Planning to Be Surprised: Optimal Bayesian Exploration in Dynamic Environments", arXiv:1103.5708 (2011), eq. (2)
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, ... (J. SICE 48(1)) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Lindley 1956, On a Measure of the Information Provided by an Experiment | https://doi.org/10.1214/aoms/1177728069 | paper
  - Bellemare et al. 2016, Unifying Count-Based Exploration and Intrinsic Motivation (v2) | https://arxiv.org/abs/1606.01868v2 | paper
  - Sun, Gomez & Schmidhuber 2011, Planning to Be Surprised | https://arxiv.org/abs/1103.5708 | paper
  - Orseau, Lattimore & Hutter 2013, Universal Knowledge-Seeking Agents for Stochastic Environments (author copy) | https://hutter1.net/publ/ksaprob.pdf | paper
-/

/- NARRATIVE
This module is textbook Bayesian information theory, stated over the in-house
finite distributions and the definition set of BayesMixture, and read against
three passages of Schmidhuber's 2009 paper. (Quotations of the paper in this
file omit its numeric reference markers.)

PAST AND FUTURE. A learner holds a prior `w` over finitely many hypotheses. A
past outcome is drawn from `K₁`, a future one from `K₂`, conditionally
independent given the hypothesis; `predJoint` is their joint law under the
learner's mixture. `expected_infoGain_sub_predictiveInfo` is the exact
data-processing gap: the information the past carries about the hypothesis,
minus the information it carries about the future, is the expected conditional
information gain, so `0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X)` (`predictiveInfo_chain`;
the outer links are in-tree lemmas, the middle one is the textbook
data-processing inequality for the chain `X — Θ — X'`).
`predictiveInfo_chain_strict_witness` makes all three links strict on one
instance. `predictiveInfo_eq_expected_logLoss_saving` identifies `I(X;X')` with
the expected out-of-sample log-loss saving: the code length of the future under
the prior predictive minus its code length under the posterior predictive,
averaged over (past, future) drawn from the learner's OWN mixture.

S2.1. The paper says: "An inherent assumption of this approach is that in
realistic worlds a better explanation of the past can only help to better
predict the future, and to accelerate the search for solutions to externally
given tasks, ignoring the possibility that curiosity may actually be harmful
and 'kill the cat.'" The first half of that sentence, read for an exact Bayes
learner, holds in the learner's own prior expectation
(`expected_logLoss_saving_bounds`: the saving lies in `[0, I(X;Θ)]`) and fails
under a fixed true hypothesis inside the prior's support
(`saving_negative_under_truth`: a fair coin among {fair, always 0, always 1}
under a uniform prior gives the expected saving `(1/2) log (5/9) < 0`). Both
are kernel-checked. The paper flags the sentence as an assumption, and nothing
here corrects it; the second half (external tasks, curiosity that "kills the
cat") is not touched.

ADDITIVITY AND THE BUDGET. `expected_klPostTo_split` is the one-step identity
`E[KL(post ‖ v)] = E[KL(post ‖ w)] + KL(w ‖ v)`, the form that Sun, Gomez and
Schmidhuber (2011) state as "the information gain is additive in expectation";
its absolute-continuity hypothesis is necessary under the in-tree convention
`log (p/0) = 0` (`split_fails_without_ac`). Iterated over any horizon, with an
experiment that may depend on the history seen so far,
`netGain_eq_totalGain_add` is Lindley's chain rule (1956, Theorem 2) in the
learner's own expectation, and `totalGain_le_prior_entropy` bounds the expected
total S4.3 reward by the entropy of the starting belief. The bound needs a
finite hypothesis class; Lindley's own normal-mean example has expected
information that "increases without limit". Pointwise along a path the gains
do not add (`infoGain_path_not_additive`).

THE THREE S4 SIGNALS ON ONE MIXTURE. S4.1 rewards "predictor errors", S4.2
"improvements", S4.3 "surprise / information gain ... the relative entropy
between its prior and posterior". The paper describes three different systems,
uses "surprise" and "information gain" interchangeably in S4.3, and never
orders the three signals. Here the S4.1 signal is read as the surprisal of the
outcome (in-tree `infoContent` of the evidence; the S4.1 systems were rewarded
for the prediction errors of a neural network, which need not be a log-loss, so
the identification is a modelling choice), the S4.2 signal as Bellemare et al.'s `predictionGain`, which
they call "a variant of Schmidhuber's compression progress" (it re-scores the
newest datum only, not the whole history), and the S4.3 signal as `infoGain`.
`predictionGain_eq_infoGain_add_kl` is Bellemare et al. 2016, Lemma 1
(non-adaptive case), and `infoGain_le_predictionGain` is the left inequality of
their Theorem 1. `reward_ladder`, `0 ≤ infoGain ≤ predictionGain ≤ surprisal`,
is therefore a statement about this framework, not a claim of the paper; its
outer links are Gibbs and "the log of a probability is at most 0".
`infoContent_eq_infoGain_add_posterior_infoContent` is the single-observation
form of `H(X) = I(X;Θ) + H(X|Θ)`. `infoGain_predictionGain_zero_of_const_on_support`
is the local form of noise separation (only the likelihood of the one outcome
on the prior's support matters), and
`zero_gains_with_hypothesis_dependent_likelihood` shows that "the likelihood
ignores the hypothesis" is sufficient, not necessary.
`expected_surprisal_and_expected_infoGain_rank_oppositely` is a finite
one-shot illustration of the S4.2 remark that error-driven curiosity "will
concentrate its search on those parts of the environment where it can always
get high prediction errors due to noise or randomness": a pure-noise channel
beats an informative one on expected surprisal and loses on expected
information gain. The remark is about where a controller searches; here no
agent chooses anything (the agent-level result is Orseau, Lattimore and Hutter
2013).

S3.13. "Once a joke is known, however, it is not funny any more, because
additional compression progress is impossible." In the S4.3 measure
(`known_joke_not_funny`), for a punchline that every hypothesis treats
deterministically and that was not already certain, the first telling pays
exactly its surprisal, which is strictly positive, and the second telling pays
exactly zero, in real numbers with no rounding or model-cost convention; the
posterior is a fixed point of a further update on the same punchline
(`retold_posterior_fixed`). The
statement is thin: it is the deterministic collapse of the pointwise
decomposition plus local noise separation on the posterior. Determinism is
load-bearing: a noisy retelling still pays (`retold_noisy_still_informative`).
Lindley (1956) already notes that "an independent repeat of the same
experiment is less informative, on the average, than the original experiment".

WHAT IS NOT CLAIMED. (1) No novelty, no priority and no correction of the
paper: every statement is textbook or published (Lindley 1956; the
data-processing inequality, e.g. Cover and Thomas, Elements of Information
Theory, not consulted at source; Bellemare et al. 2016; Sun, Gomez and
Schmidhuber 2011; Orseau, Lattimore and Hutter 2013); Mathlib's measure-level
`klDiv_compProd_eq_add` is the Kullback-Leibler chain rule in kernel form, of
which `expected_klPostTo_split` is a finite real-valued relative (no transport
between the two is attempted here). (2) Every
expectation is under the agent's own mixture; the only true-world statement is
the counter-model `saving_negative_under_truth`, and nothing is claimed about
misspecified learners in general. (3) Finite hypothesis and outcome spaces,
natural logarithms, exact Bayes updating; nothing here is about the paper's
program-space compressors, Kolmogorov complexity or computation time. (4) No
agent chooses actions to maximise reward: the n-step forms take the experiment
as a given function of the history, and the ranking compares two one-shot
channels, so the paper's control-problem definition of curiosity is not
formalised. (5) The ordering of the three S4 signals, and the identification of
S4.1 with surprisal and of S4.2 with single-datum prediction gain, are readings
of this module, not statements of the paper. (6) `totalGain` is a recursive
expectation; no joint law over histories is built, so `I(history; Θ)` is not
stated. (7) The raw in-tree `klDivD` returns a finite number off absolute
continuity; every use here is on the absolutely continuous side except the
control `split_fails_without_ac`, which exhibits exactly that convention.
-/

/- PLAIN
Picture a reader of a detective story who keeps a short list of suspects. Each
new page can be scored three ways: how unexpected it was, how much better the
reader would now guess that same page, and how far the suspect list moved. The
three scores always come in that order, from largest to smallest. A smudged page
of random ink is very unexpected but moves no suspect, which is why a reader
paid for being surprised rates a smudged page above a real clue, while a reader
paid for moving the suspect list rates them the other way. If the twist depends only on
who did it, the first reading pays in full and a second reading pays exactly
nothing: a known twist is not exciting any more. And the reader's belief that
"understanding the earlier chapters can only help me guess the next one" is
right on average by the reader's own lights, but it can be wrong about the
actual book: if the book really is a coin-flip story and the reader also
entertained "always heads" and "always tails", then reading one page makes the
next page harder to guess, on average over the actual book.
confidence: 70
breaks: the reader is an exact Bayes updater over a fixed finite list of suspects, every "on average" is over the reader's own beliefs rather than the actual book except in the one coin-flip counter-model, a page is a single observation, no reader chooses which page to read (the two rankings compare two page sources once; that a surprise-paid reader ends up seeking smudges is the agent-level result of Orseau, Lattimore and Hutter, not proved here), and "unexpected", "better guess" and "suspect list moved" are three specific numbers (surprisal, prediction gain, Kullback-Leibler divergence of the new list from the old), not the paper's compression progress or any felt surprise.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="12" x2="44" y2="12" stroke="var(--text2)" stroke-width="3"/>
  <line x1="8" y1="22" x2="32" y2="22" stroke="var(--amber)" stroke-width="3"/>
  <line x1="8" y1="32" x2="22" y2="32" stroke="var(--green)" stroke-width="3"/>
  <text x="48" y="14" font-size="6" fill="var(--text3)" stroke="none">-log ξ</text>
  <text x="36" y="24" font-size="6" fill="var(--text3)" stroke="none">PG</text>
  <text x="26" y="34" font-size="6" fill="var(--text3)" stroke="none">IG</text>
  <line x1="8" y1="72" x2="72" y2="72" stroke="var(--text3)"/>
  <line x1="20" y1="72" x2="20" y2="46" stroke="var(--green)" stroke-width="4"/>
  <line x1="36" y1="72" x2="36" y2="71" stroke="var(--green)" stroke-width="4"/>
  <text x="16" y="79" font-size="6" fill="var(--text3)" stroke="none">1st</text>
  <text x="31" y="79" font-size="6" fill="var(--text3)" stroke="none">2nd</text>
  <line x1="54" y1="72" x2="54" y2="56" stroke="var(--amber)" stroke-width="4"/>
  <line x1="66" y1="72" x2="66" y2="62" stroke="var(--amber)" stroke-width="4"/>
  <text x="50" y="79" font-size="6" fill="var(--text3)" stroke="none">noisy</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "S2.1: 'a better explanation of the past can only help to better predict the future' — holds in the learner's own prior expectation (`expected_logLoss_saving_bounds`), fails under a fixed true hypothesis (`saving_negative_under_truth`). S4.1-S4.3: the three signals, read as surprisal, prediction gain and information gain (`reward_ladder`; the ordering is this module's, not the paper's). S3.13: 'Once a joke is known, however, it is not funny any more' — `known_joke_not_funny`, deterministic punchline only."

PAPER: Lindley, "On a Measure of the Information Provided by an Experiment", The Annals of Mathematical Statistics 27(4), 986-1005 (1956)
  url: https://doi.org/10.1214/aoms/1177728069
  doi: 10.1214/aoms/1177728069
  "Theorem 2: 'I(E_1) + I(E_2|E_1) = I(E)' — the chain rule behind `netGain_eq_totalGain_add`. 'an independent repeat of the same experiment is less informative, on the average, than the original experiment' — the expectation-level neighbour of `known_joke_not_funny`. Normal-mean example: 'Notice that j_n increases without limit in this situation' — why `totalGain_le_prior_entropy` needs a finite hypothesis class. Read through OCR of the scanned PDF; glyph errors possible."

PAPER: Bellemare, Srinivasan, Ostrovski, Schaul, Saxton, Munos, "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2 (2016)
  url: https://arxiv.org/abs/1606.01868v2
  "'a variant of Schmidhuber's compression progress we call prediction gain', PG_n(x) := log ρ'_n(x) − log ρ_n(x) — `predictionGain`. Lemma 1, non-adaptive case: 'PG_n(x) = KL(w'_n || w_n) + KL(w'_n || w''_n) = IG_n(x) + KL(w'_n || w''_n)' — `predictionGain_eq_infoGain_add_kl`. Theorem 1: 'IG_n(x) ≤ PG_n(x) ≤ N̂_n(x)^{-1}' — the left inequality is `infoGain_le_predictionGain`; the right one is not formalised. Quoted from the arXiv v2 text; venue not checked."

PAPER: Sun, Gomez, Schmidhuber, "Planning to Be Surprised: Optimal Bayesian Exploration in Dynamic Environments", arXiv:1103.5708 (2011)
  url: https://arxiv.org/abs/1103.5708
  "Eq. (2): 'That is, the information gain is additive in expectation' — `expected_klPostTo_split`; 'they are additive only in expectation' — `infoGain_path_not_additive`. Read as the arXiv v1 text; venue not checked."

PAPER: Orseau, Lattimore, Hutter, "Universal Knowledge-Seeking Agents for Stochastic Environments" (2013)
  url: https://hutter1.net/publ/ksaprob.pdf
  "Agents that maximise Bayes-expected entropy of their observations end up 'preferring to observe coin flips rather than explore a more informative part of their environment'; the information-gain agent 'does not consider noise to be information'. The agent-level result of which `expected_surprisal_and_expected_infoGain_rank_oppositely` is a finite one-shot instance. Author copy; the venue (ALT 2013) is from a secondary citation and was not checked."
-/

import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.InformationTheory.BayesMixture

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.InformationTheory.CuriosityRewards
One-line answer: for an exact Bayes learner over a finite hypothesis class,
updating on the past cannot hurt prediction of the future in the learner's own
expectation and can hurt it under a fixed true hypothesis; the expected
information gain summed over any finite horizon is at most the entropy of the
starting belief; and a retold deterministic punchline pays exactly zero.
## Main definitions  `predJoint`, `condPast`, `condInfoGain`, `predAfter`,
`klPostTo`, `totalGain`, `netGain`, `predictionGain`
## Main results      `expected_infoGain_sub_predictiveInfo`, `predictiveInfo_chain`;
`expected_logLoss_saving_bounds` against `saving_negative_under_truth`;
`expected_klPostTo_split` against `split_fails_without_ac`;
`totalGain_le_prior_entropy`; `predictionGain_eq_infoGain_add_kl`, `reward_ladder`;
`expected_surprisal_and_expected_infoGain_rank_oppositely`;
`known_joke_not_funny` against `retold_noisy_still_informative`.
## Why this matters  It states, for one finite Bayesian reading of the curiosity
rewards of Schmidhuber 2009, which of the paper's sentences hold, in which
expectation, and which hypotheses are load-bearing.
## Where it breaks   Textbook throughout; finite spaces; exact Bayes updating;
expectations under the learner's own mixture except in one counter-model; no
control problem; nothing about compression by programs.
Provenance: 2026-10-05, consolidated from the scoping probes for Schmidhuber 2009
(candidates on prediction and on the three S4 signals, with their skeptic and
critic files). -/

namespace PhysProof.InformationTheory.CuriosityRewards

open Real Finset
open PhysProof.InformationTheory.Bayes
open scoped BigOperators

variable {X X' Θ : Type*} [Fintype X] [Fintype X'] [Fintype Θ]

/-! ## Part 1 — new definitions -/

/-- **Joint law of a past and a future observation** under the learner's own
    mixture: `P(x, x') = ∑_θ w(θ) K₁_θ(x) K₂_θ(x')`. The past `x` is drawn from
    `K₁`, the future `x'` from `K₂`, and the two are conditionally independent
    given the hypothesis `θ`. -/
noncomputable def predJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    FinDist (X × X') where
  prob := fun p => ∑ θ, w.prob θ * (K₁ θ).prob p.1 * (K₂ θ).prob p.2
  nonneg := fun p => Finset.sum_nonneg fun θ _ =>
    mul_nonneg (mul_nonneg (w.nonneg _) ((K₁ θ).nonneg _)) ((K₂ θ).nonneg _)
  sum_one := by
    rw [Finset.sum_comm, Fintype.sum_congr _ (fun θ => w.prob θ) ?_]
    · exact w.sum_one
    · intro θ
      rw [Fintype.sum_prod_type]
      have : ∀ x ∈ (Finset.univ : Finset X),
          ∑ x', w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x' = w.prob θ * (K₁ θ).prob x := by
        intro x _
        rw [← Finset.mul_sum, (K₂ θ).sum_one, mul_one]
      rw [Finset.sum_congr rfl this, ← Finset.mul_sum, (K₁ θ).sum_one, mul_one]

/-- **Predictive law of the past given the future** `x'`: the outcome marginal of
    the channel `K₁` under the posterior after `x'`. Total by convention: at a
    future of zero evidence it falls back to the prior predictive (such futures
    carry weight zero in every expectation below). -/
noncomputable def condPast (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : FinDist X :=
  if h : 0 < evidence w K₂ x' then (mixJoint (bayesUpdate w K₂ x' h) K₁).fst
  else (mixJoint w K₁).fst

/-- **Conditional information gain** at future `x'`: the mutual information between
    the past and the hypothesis under the posterior after `x'`, that is
    `I(X;Θ | X' = x')` for conditionally independent `X` and `X'`. Total by
    convention: `0` at a future of zero evidence. -/
noncomputable def condInfoGain (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : ℝ :=
  if h : 0 < evidence w K₂ x' then mutualInfo (mixJoint (bayesUpdate w K₂ x' h) K₁)
  else 0

/-- **Posterior predictive probability** of future `x'` after updating on past `x`.
    Total by convention: at a past of zero evidence it falls back to the prior
    predictive `evidence w K₂ x'` (such pasts carry weight zero below). -/
noncomputable def predAfter (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x : X) (x' : X') : ℝ :=
  if h : 0 < evidence w K₁ x then evidence (bayesUpdate w K₁ x h) K₂ x'
  else evidence w K₂ x'

/-- **Divergence of the posterior from a reference belief** `v`:
    `klDivD (posterior after x) v`, total by the convention `0` at zero evidence.
    With `v = w` it is the information gain (`klPostTo_self_eq`). The in-tree
    `klDivD` is a raw sum, so this is a divergence only when the posterior is
    absolutely continuous with respect to `v`; `split_fails_without_ac` shows
    what goes wrong otherwise. -/
noncomputable def klPostTo (w v : FinDist Θ) (K : Θ → FinDist X) (x : X) : ℝ :=
  if h : 0 < evidence w K x then klDivD (bayesUpdate w K x h) v else 0

/-- **Expected total step-wise information gain** over `n` further observations,
    in recursive (tree) form. `K hist` is the observation kernel in force after
    the history `hist`, so the choice of experiment may depend on what was seen
    (a deterministic history-dependent policy). Every expectation is under the
    learner's own mixture. No joint law over histories is built. -/
noncomputable def totalGain (K : List X → Θ → FinDist X) : ℕ → List X → FinDist Θ → ℝ
  | 0, _, _ => 0
  | n + 1, hist, w => ∑ x, evidence w (K hist) x *
      (klPostTo w w (K hist) x +
        (if h : 0 < evidence w (K hist) x then
          totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0))

/-- **Expected net divergence from a reference belief** `v` of the belief held after
    `n` further observations, in the same recursive form as `totalGain`. -/
noncomputable def netGain (K : List X → Θ → FinDist X) (v : FinDist Θ) :
    ℕ → List X → FinDist Θ → ℝ
  | 0, _, w => klDivD w v
  | n + 1, hist, w => ∑ x, evidence w (K hist) x *
      (if h : 0 < evidence w (K hist) x then
        netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)

/-- **Prediction gain** of outcome `x` (Bellemare et al. 2016): the log-probability
    the updated predictor gives to the SAME `x`, minus the log-probability the
    old predictor gave it. It re-scores the newest datum only; it is not the
    whole-history compression progress of Schmidhuber 2009, principle 3. -/
noncomputable def predictionGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : ℝ :=
  Real.log (evidence (bayesUpdate w K x h) K x) - Real.log (evidence w K x)

/-! ## Part 2 — bookkeeping -/

/-- Bookkeeping: at an outcome whose evidence is not positive, every term of the
    evidence sum is zero. -/
theorem mul_eq_zero_of_not_evidence_pos (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : ¬ 0 < evidence w K x) : ∀ θ, w.prob θ * (K θ).prob x = 0 := by
  have h0 : evidence w K x = 0 := le_antisymm (not_lt.mp h) (evidence_nonneg w K x)
  have hall := (Finset.sum_eq_zero_iff_of_nonneg
    (fun θ _ => mul_nonneg (w.nonneg θ) ((K θ).nonneg x))).mp h0
  exact fun θ => hall θ (Finset.mem_univ θ)

/-- Thin: the conditional information gain is nonnegative (in-tree `mutualInfo_nonneg`,
    or `0` by convention). -/
theorem condInfoGain_nonneg (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : 0 ≤ condInfoGain w K₁ K₂ x' := by
  unfold condInfoGain
  split
  · exact mutualInfo_nonneg _
  · exact le_refl _

/-- Bookkeeping: the (past, future) joint is the channel joint with the future's
    evidence as "prior" and `condPast` as "likelihood" (Bayes' rule, with the
    zero-evidence futures handled by the convention of `condPast`). -/
theorem predJoint_eq_mixJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    predJoint w K₁ K₂ = mixJoint (mixJoint w K₂).fst (condPast w K₁ K₂) := by
  refine FinDist.ext fun p => ?_
  obtain ⟨x, x'⟩ := p
  change ∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
      = evidence w K₂ x' * (condPast w K₁ K₂ x').prob x
  unfold condPast
  by_cases h : 0 < evidence w K₂ x'
  · rw [dif_pos h]
    change _ = evidence w K₂ x'
        * ∑ θ, (w.prob θ * (K₂ θ).prob x' / evidence w K₂ x') * (K₁ θ).prob x
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun θ _ => ?_
    field_simp
  · rw [dif_neg h]
    have hz := mul_eq_zero_of_not_evidence_pos w K₂ x' h
    have h0 : evidence w K₂ x' = 0 := by
      unfold evidence; exact Finset.sum_eq_zero fun θ _ => hz θ
    rw [h0, zero_mul]
    refine Finset.sum_eq_zero fun θ _ => ?_
    calc w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
        = (w.prob θ * (K₂ θ).prob x') * (K₁ θ).prob x := by ring
      _ = 0 := by rw [hz θ, zero_mul]

/-- Bookkeeping: the past marginal of the (past, future) joint is the outcome
    marginal of the channel `K₁`. -/
theorem fst_predJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    (predJoint w K₁ K₂).fst = (mixJoint w K₁).fst := by
  refine FinDist.ext fun x => ?_
  change ∑ x', ∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x'
      = ∑ θ, w.prob θ * (K₁ θ).prob x
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun θ _ => ?_
  rw [← Finset.mul_sum, (K₂ θ).sum_one, mul_one]

/-- Bookkeeping: the future marginal of the (past, future) joint is the outcome
    marginal of the channel `K₂`. -/
theorem snd_predJoint (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    (predJoint w K₁ K₂).snd = (mixJoint w K₂).fst := by
  rw [predJoint_eq_mixJoint, snd_mixJoint]

/-- Definitional (`rfl` after `fst_predJoint`): past marginal, pointwise. -/
theorem fst_predJoint_prob (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x : X) : (predJoint w K₁ K₂).fst.prob x = evidence w K₁ x := by
  rw [fst_predJoint]; rfl

/-- Definitional (`rfl` after `snd_predJoint`): future marginal, pointwise. -/
theorem snd_predJoint_prob (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X')
    (x' : X') : (predJoint w K₁ K₂).snd.prob x' = evidence w K₂ x' := by
  rw [snd_predJoint]; rfl

/-! ## Part 3 — data processing: past, future and hypothesis -/

/-- **Exact data-processing gap** (textbook chain rule). For a past `X` and a future
    `X'` that are conditionally independent given the hypothesis,
    `I(X;Θ) − I(X;X') = ∑_{x'} P(x') · I(X;Θ | X' = x')`. "expected_infoGain" in the
    name is `I(X;Θ)`, the evidence-weighted mean of the pointwise `infoGain`
    (`expected_infoGain_eq_mutualInfo`); "predictiveInfo" is `I(X;X')`. Every
    expectation is under the learner's own mixture. -/
theorem expected_infoGain_sub_predictiveInfo (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (mixJoint w K₁) - mutualInfo (predJoint w K₁ K₂)
      = ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x' := by
  have hA := H_fst_mixJoint_eq_mutualInfo_add_condEntropy w K₁
  have hB : mutualInfo (predJoint w K₁ K₂)
      = H (mixJoint w K₁).fst
        - ∑ x', evidence w K₂ x' * H (condPast w K₁ K₂ x') := by
    unfold mutualInfo
    rw [fst_predJoint, snd_predJoint]
    have hH : H (predJoint w K₁ K₂)
        = H (mixJoint w K₂).fst
          + ∑ x', evidence w K₂ x' * H (condPast w K₁ K₂ x') := by
      rw [predJoint_eq_mixJoint, H_mixJoint]
      rfl
    rw [hH]; ring
  have hC : ∀ x' ∈ (Finset.univ : Finset X'),
      evidence w K₂ x' * H (condPast w K₁ K₂ x')
        = evidence w K₂ x' * condInfoGain w K₁ K₂ x'
          + ∑ θ, w.prob θ * (K₂ θ).prob x' * H (K₁ θ) := by
    intro x' _
    unfold condPast condInfoGain
    by_cases h : 0 < evidence w K₂ x'
    · rw [dif_pos h, dif_pos h, H_fst_mixJoint_eq_mutualInfo_add_condEntropy, mul_add,
        Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun θ _ => ?_
      change evidence w K₂ x' * (w.prob θ * (K₂ θ).prob x' / evidence w K₂ x' * H (K₁ θ))
          = w.prob θ * (K₂ θ).prob x' * H (K₁ θ)
      field_simp
    · rw [dif_neg h, dif_neg h]
      have hz := mul_eq_zero_of_not_evidence_pos w K₂ x' h
      have h0 : evidence w K₂ x' = 0 := by
        unfold evidence; exact Finset.sum_eq_zero fun θ _ => hz θ
      rw [h0, zero_mul, zero_mul, zero_add]
      symm
      exact Finset.sum_eq_zero fun θ _ => by rw [hz θ, zero_mul]
  have hD : ∑ x', ∑ θ, w.prob θ * (K₂ θ).prob x' * H (K₁ θ)
      = ∑ θ, w.prob θ * H (K₁ θ) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun θ _ => ?_
    rw [← Finset.sum_mul, ← Finset.mul_sum, (K₂ θ).sum_one, mul_one]
  rw [hB, Finset.sum_congr rfl hC, Finset.sum_add_distrib, hD]
  linarith [hA]

/-- **Data processing: predictive information ≤ expected information gain**,
    `I(X;X') ≤ I(X;Θ)` for a past and a future conditionally independent given the
    hypothesis (textbook data-processing inequality for the chain `X — Θ — X'`).
    A corollary of `expected_infoGain_sub_predictiveInfo` and `condInfoGain_nonneg`. -/
theorem predictiveInfo_le_expected_infoGain (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (mixJoint w K₁) := by
  have h := expected_infoGain_sub_predictiveInfo w K₁ K₂
  have hnn : 0 ≤ ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x' :=
    Finset.sum_nonneg fun x' _ =>
      mul_nonneg (evidence_nonneg w K₂ x') (condInfoGain_nonneg w K₁ K₂ x')
  linarith

/-- Thin: **the chain** `0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X)`. The outer two links are the
    in-tree `mutualInfo_nonneg` and `mutualInfo_le_H_left`; only the middle link,
    `predictiveInfo_le_expected_infoGain`, is proved in this file. Strictness of
    all three links on one instance is `predictiveInfo_chain_strict_witness`. -/
theorem predictiveInfo_chain (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    0 ≤ mutualInfo (predJoint w K₁ K₂) ∧
    mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (mixJoint w K₁) ∧
    mutualInfo (mixJoint w K₁) ≤ H (mixJoint w K₁).fst :=
  ⟨mutualInfo_nonneg _, predictiveInfo_le_expected_infoGain w K₁ K₂, mutualInfo_le_H_left _⟩

/-- Thin (degenerate model): a future whose law ignores the hypothesis carries zero
    predictive information, whatever the past teaches about the hypothesis (in-tree
    `mutualInfo_prod` after one rewrite). -/
theorem predictiveInfo_const_future (w : FinDist Θ) (K₁ : Θ → FinDist X) (k : FinDist X') :
    mutualInfo (predJoint w K₁ (fun _ => k)) = 0 := by
  have hprod : predJoint w K₁ (fun _ => k) = (mixJoint w K₁).fst.prod k := by
    refine FinDist.ext fun p => ?_
    obtain ⟨x, x'⟩ := p
    change ∑ θ, w.prob θ * (K₁ θ).prob x * k.prob x'
        = (∑ θ, w.prob θ * (K₁ θ).prob x) * k.prob x'
    rw [Finset.sum_mul]
  rw [hprod, mutualInfo_prod]

/-! ## Part 4 — the S2.1 sentence in the learner's own expectation -/

/-- **Predictive information is the expected out-of-sample log-loss saving.**
    `I(X;X')` equals the expectation, over (past, future) drawn from the learner's
    OWN mixture, of the code length of the future under the prior predictive minus
    its code length under the posterior predictive. The expectation is not over any
    true source; `saving_negative_under_truth` shows the sign can flip under one. -/
theorem predictiveInfo_eq_expected_logLoss_saving (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    mutualInfo (predJoint w K₁ K₂)
      = ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2))) := by
  rw [mutualInfo_eq_klDivD_prod]
  unfold klDivD
  refine Finset.sum_congr rfl fun p _ => ?_
  obtain ⟨x, x'⟩ := p
  have hprod : ((predJoint w K₁ K₂).fst.prod (predJoint w K₁ K₂).snd).prob (x, x')
      = evidence w K₁ x * evidence w K₂ x' := by
    rw [← fst_predJoint_prob w K₁ K₂ x, ← snd_predJoint_prob w K₁ K₂ x']; rfl
  rw [hprod]
  rcases ((predJoint w K₁ K₂).nonneg (x, x')).eq_or_lt with h0 | hpos
  · rw [← h0, zero_mul, zero_mul]
  · have h1 : 0 < evidence w K₁ x := by
      rw [← fst_predJoint_prob w K₁ K₂ x]
      exact lt_of_lt_of_le hpos ((predJoint w K₁ K₂).prob_le_fst x x')
    have h2 : 0 < evidence w K₂ x' := by
      rw [← snd_predJoint_prob w K₁ K₂ x']
      exact lt_of_lt_of_le hpos ((predJoint w K₁ K₂).prob_le_snd x x')
    have hpa : predAfter w K₁ K₂ x x' = (predJoint w K₁ K₂).prob (x, x') / evidence w K₁ x := by
      unfold predAfter
      rw [dif_pos h1]
      change ∑ θ, (w.prob θ * (K₁ θ).prob x / evidence w K₁ x) * (K₂ θ).prob x'
          = (∑ θ, w.prob θ * (K₁ θ).prob x * (K₂ θ).prob x') / evidence w K₁ x
      rw [Finset.sum_div]
      refine Finset.sum_congr rfl fun θ _ => ?_
      ring
    rw [hpa, Real.log_div hpos.ne' (mul_pos h1 h2).ne', Real.log_mul h1.ne' h2.ne',
      Real.log_div hpos.ne' h1.ne']
    ring

/-- Thin (a corollary of `predictiveInfo_eq_expected_logLoss_saving` and
    `predictiveInfo_chain`): **in the learner's own prior expectation, updating on the
    past cannot hurt prediction of the future, and helps by at most the expected
    information gain.**
    The expected out-of-sample log-loss saving, with (past, future) drawn from the
    learner's own mixture, lies in `[0, I(X;Θ)]`. This is the textbook nonnegativity
    of the expected value of information; it is NOT a statement about a true world:
    `saving_negative_under_truth` is a strictly negative saving under a fixed true
    hypothesis inside the prior's support. -/
theorem expected_logLoss_saving_bounds (w : FinDist Θ) (K₁ : Θ → FinDist X)
    (K₂ : Θ → FinDist X') :
    0 ≤ ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2))) ∧
    ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2)))
      ≤ mutualInfo (mixJoint w K₁) := by
  rw [← predictiveInfo_eq_expected_logLoss_saving]
  exact ⟨mutualInfo_nonneg _, predictiveInfo_le_expected_infoGain w K₁ K₂⟩

/-! ## Part 5 — additivity in expectation, and the n-step budget -/

/-- Definitional: with the prior itself as reference, `klPostTo` is the information
    gain wherever that is defined. -/
theorem klPostTo_self_eq (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : klPostTo w w K x = infoGain w K x h := by
  unfold klPostTo infoGain
  rw [dif_pos h]

/-- **One-step additivity in expectation** (textbook; the same identity is eq. (2) of
    Sun, Gomez and Schmidhuber 2011, "the information gain is additive in
    expectation"). For any reference belief `v` with respect to which the current
    belief `w` is absolutely continuous,
    `E_x[KL(post_x ‖ v)] = E_x[KL(post_x ‖ w)] + KL(w ‖ v)`, the expectation under the
    learner's own mixture. The hypothesis `hac` is necessary:
    `split_fails_without_ac`. -/
theorem expected_klPostTo_split (w v : FinDist Θ) (K : Θ → FinDist X)
    (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
    ∑ x, evidence w K x * klPostTo w v K x
      = ∑ x, evidence w K x * klPostTo w w K x + klDivD w v := by
  have hx : ∀ x ∈ (Finset.univ : Finset X),
      evidence w K x * klPostTo w v K x
        = evidence w K x * klPostTo w w K x
          + ∑ θ, w.prob θ * (K θ).prob x * Real.log (w.prob θ / v.prob θ) := by
    intro x _
    unfold klPostTo
    by_cases h : 0 < evidence w K x
    · rw [dif_pos h, dif_pos h]
      unfold klDivD
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun θ _ => ?_
      change evidence w K x * (w.prob θ * (K θ).prob x / evidence w K x
            * Real.log (w.prob θ * (K θ).prob x / evidence w K x / v.prob θ))
          = evidence w K x * (w.prob θ * (K θ).prob x / evidence w K x
            * Real.log (w.prob θ * (K θ).prob x / evidence w K x / w.prob θ))
            + w.prob θ * (K θ).prob x * Real.log (w.prob θ / v.prob θ)
      rcases (mul_nonneg (w.nonneg θ) ((K θ).nonneg x)).eq_or_lt with h0 | hpos
      · rw [← h0]; simp
      · have hw : 0 < w.prob θ := by
          rcases (w.nonneg θ).eq_or_lt with hz | hp
          · rw [← hz, zero_mul] at hpos; exact absurd hpos (lt_irrefl _)
          · exact hp
        have hv : 0 < v.prob θ := by
          rcases (v.nonneg θ).eq_or_lt with hz | hp
          · exact absurd (hac θ hz.symm) hw.ne'
          · exact hp
        have hpost : 0 < w.prob θ * (K θ).prob x / evidence w K x := div_pos hpos h
        rw [Real.log_div hpost.ne' hv.ne', Real.log_div hpost.ne' hw.ne',
          Real.log_div hw.ne' hv.ne']
        field_simp
        ring
    · rw [dif_neg h, dif_neg h]
      have hz := mul_eq_zero_of_not_evidence_pos w K x h
      rw [mul_zero, zero_add]
      symm
      exact Finset.sum_eq_zero fun θ _ => by rw [hz θ, zero_mul]
  rw [Finset.sum_congr rfl hx, Finset.sum_add_distrib, Finset.sum_comm]
  congr 1
  unfold klDivD
  refine Finset.sum_congr rfl fun θ _ => ?_
  rw [← Finset.sum_mul, ← Finset.mul_sum, (K θ).sum_one, mul_one]

/-- Bookkeeping: if the current belief is absolutely continuous with respect to `v`,
    so is every posterior. -/
theorem bayesUpdate_ac (w v : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
    ∀ θ, v.prob θ = 0 → (bayesUpdate w K x h).prob θ = 0 := by
  intro θ hv
  change w.prob θ * (K θ).prob x / evidence w K x = 0
  rw [hac θ hv, zero_mul, zero_div]

/-- Thin: `klPostTo w w` is nonnegative (in-tree Gibbs under absolute continuity, or
    `0` by convention). -/
theorem klPostTo_self_nonneg (w : FinDist Θ) (K : Θ → FinDist X) (x : X) :
    0 ≤ klPostTo w w K x := by
  unfold klPostTo
  split
  · next h =>
    exact klDivD_nonneg_of_absolutelyContinuous _ _ (bayesUpdate_ac w w K x h fun _ h => h)
  · exact le_refl _

/-- **n-step additivity in expectation** (the one-step identity
    `expected_klPostTo_split` iterated; the chain rule of Lindley 1956, Theorem 2), for any
    history-dependent choice of experiments and any reference belief `v` with respect
    to which the starting belief is absolutely continuous: the expected net divergence
    from `v` after `n` steps is the expected sum of the step-wise information gains
    plus `KL(w ‖ v)`. Pointwise along a path the gains do not add
    (`infoGain_path_not_additive`). -/
theorem netGain_eq_totalGain_add (K : List X → Θ → FinDist X) (v : FinDist Θ) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ),
      (∀ θ, v.prob θ = 0 → w.prob θ = 0) →
      netGain K v n hist w = totalGain K n hist w + klDivD w v := by
  intro n
  induction n with
  | zero => intro hist w _; simp [netGain, totalGain]
  | succ n ih =>
    intro hist w hac
    have hsplit := expected_klPostTo_split w v (K hist) hac
    have hx : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (if h : 0 < evidence w (K hist) x then
            netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
        = evidence w (K hist) x *
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
          + evidence w (K hist) x * klPostTo w v (K hist) x := by
      intro x _
      unfold klPostTo
      by_cases h : 0 < evidence w (K hist) x
      · rw [dif_pos h, dif_pos h, dif_pos h,
          ih (x :: hist) _ (bayesUpdate_ac w v (K hist) x h hac)]
        ring
      · rw [dif_neg h, dif_neg h, dif_neg h]; ring
    have hy : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (klPostTo w w (K hist) x +
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0))
        = evidence w (K hist) x * klPostTo w w (K hist) x
          + evidence w (K hist) x *
            (if h : 0 < evidence w (K hist) x then
              totalGain K n (x :: hist) (bayesUpdate w (K hist) x h) else 0) :=
      fun x _ => mul_add _ _ _
    change ∑ x, _ = ∑ x, _ + klDivD w v
    rw [Finset.sum_congr rfl hx, Finset.sum_congr rfl hy, Finset.sum_add_distrib,
      Finset.sum_add_distrib, hsplit]
    ring

/-- Thin: on a finite type the raw `klDivD` never exceeds the cross-entropy. No support
    hypothesis: the convention `log 0 = 0` makes both sides agree off the support of
    `v`, and on it the difference is `∑ p log p ≤ 0`. -/
theorem klDivD_le_crossEntropy (w v : FinDist Θ) : klDivD w v ≤ crossEntropy w v := by
  unfold klDivD crossEntropy
  rw [← Finset.sum_neg_distrib]
  refine Finset.sum_le_sum fun θ _ => ?_
  rcases (w.nonneg θ).eq_or_lt with hw | hw
  · rw [← hw]; simp
  · rcases (v.nonneg θ).eq_or_lt with hv | hv
    · rw [← hv]; simp
    · rw [Real.log_div hw.ne' hv.ne']
      have : w.prob θ * Real.log (w.prob θ) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hw.le (Real.log_nonpos hw.le (w.prob_le_one θ))
      linarith

/-- **The expected net divergence is capped by the cross-entropy** of the starting
    belief to the reference, for any horizon and any history-dependent experiments
    (the belief is a martingale under the learner's own mixture and cross-entropy is
    linear in its first argument). -/
theorem netGain_le_crossEntropy (K : List X → Θ → FinDist X) (v : FinDist Θ) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ), netGain K v n hist w ≤ crossEntropy w v := by
  intro n
  induction n with
  | zero => intro hist w; exact klDivD_le_crossEntropy w v
  | succ n ih =>
    intro hist w
    have hx : ∀ x ∈ (Finset.univ : Finset X),
        evidence w (K hist) x *
          (if h : 0 < evidence w (K hist) x then
            netGain K v n (x :: hist) (bayesUpdate w (K hist) x h) else 0)
        ≤ ∑ θ, w.prob θ * ((K hist) θ).prob x * (- Real.log (v.prob θ)) := by
      intro x _
      by_cases h : 0 < evidence w (K hist) x
      · rw [dif_pos h]
        refine le_trans (mul_le_mul_of_nonneg_left (ih (x :: hist) _) h.le) (le_of_eq ?_)
        unfold crossEntropy
        rw [← Finset.sum_neg_distrib, Finset.mul_sum]
        refine Finset.sum_congr rfl fun θ _ => ?_
        change evidence w (K hist) x *
            -(w.prob θ * ((K hist) θ).prob x / evidence w (K hist) x * Real.log (v.prob θ)) = _
        field_simp
      · rw [dif_neg h, mul_zero]
        have hz := mul_eq_zero_of_not_evidence_pos w (K hist) x h
        exact le_of_eq (Finset.sum_eq_zero fun θ _ => by rw [hz θ, zero_mul]).symm
    change ∑ x, _ ≤ _
    refine le_trans (Finset.sum_le_sum hx) (le_of_eq ?_)
    rw [Finset.sum_comm]
    unfold crossEntropy
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun θ _ => ?_
    rw [← Finset.sum_mul, ← Finset.mul_sum, ((K hist) θ).sum_one, mul_one, mul_neg]

/-- Thin: the expected total step-wise information gain is nonnegative. -/
theorem totalGain_nonneg (K : List X → Θ → FinDist X) :
    ∀ (n : ℕ) (hist : List X) (w : FinDist Θ), 0 ≤ totalGain K n hist w := by
  intro n
  induction n with
  | zero => intro hist w; exact le_refl _
  | succ n ih =>
    intro hist w
    change 0 ≤ ∑ x, _
    refine Finset.sum_nonneg fun x _ => mul_nonneg (evidence_nonneg _ _ _)
      (add_nonneg (klPostTo_self_nonneg _ _ _) ?_)
    split
    · exact ih _ _
    · exact le_refl _

/-- **The finite curiosity budget.** For any horizon `n`, any history-dependent choice
    of experiments `K` and any current belief `w` over a FINITE hypothesis class, the
    expected total step-wise information gain (the S4.3 reward summed over `n` steps,
    in the learner's own expectation) equals the expected net divergence from `w` and
    lies in `[0, H w]`. Finiteness of the class is load-bearing: for a continuous
    parameter the analogous sum grows without bound (Lindley 1956, normal-mean
    example; not formalised here). -/
theorem totalGain_le_prior_entropy (K : List X → Θ → FinDist X) (n : ℕ) (hist : List X)
    (w : FinDist Θ) :
    0 ≤ totalGain K n hist w ∧
    totalGain K n hist w = netGain K w n hist w ∧
    totalGain K n hist w ≤ H w := by
  have heq := netGain_eq_totalGain_add K w n hist w (fun _ h => h)
  rw [klDivD_self, add_zero] at heq
  refine ⟨totalGain_nonneg K n hist w, heq.symm, ?_⟩
  rw [← heq, ← crossEntropy_self']
  exact netGain_le_crossEntropy K w n hist w

/-! ## Part 6 — the gap identity and the pointwise decomposition (one observation) -/

/-- **Gap identity** (Bellemare et al. 2016, Lemma 1, non-adaptive case): prediction
    gain = information gain + `KL(posterior ‖ twice-updated posterior)`, where the
    twice-updated posterior updates the posterior on the same `x` again. No support
    hypothesis beyond positive evidence. -/
theorem predictionGain_eq_infoGain_add_kl (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    predictionGain w K x h
      = infoGain w K x h
        + klDivD (bayesUpdate w K x h)
            (bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h)) := by
  set post := bayesUpdate w K x h with hpost
  have h' := evidence_bayesUpdate_pos w K x h
  set ξ := evidence w K x with hξ
  set ξ' := evidence post K x with hξ'
  unfold predictionGain infoGain klDivD
  rw [← Finset.sum_add_distrib]
  have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
      post.prob θ * Real.log (post.prob θ / w.prob θ)
        + post.prob θ * Real.log (post.prob θ / (bayesUpdate post K x h').prob θ)
        = post.prob θ * (Real.log ξ' - Real.log ξ) := by
    intro θ _
    rcases (post.nonneg θ).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have hpdef : post.prob θ = w.prob θ * (K θ).prob x / ξ := rfl
      obtain ⟨hw, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hpos
      have e1 : post.prob θ / w.prob θ = (K θ).prob x / ξ := by
        rw [hpdef]; field_simp
      have e2 : post.prob θ / (bayesUpdate post K x h').prob θ = ξ' / (K θ).prob x := by
        change post.prob θ / (post.prob θ * (K θ).prob x / ξ') = ξ' / (K θ).prob x
        field_simp
      rw [e1, e2, Real.log_div hK.ne' h.ne', Real.log_div h'.ne' hK.ne']
      ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_mul, post.sum_one, one_mul]

/-- Thin corollary of `predictionGain_eq_infoGain_add_kl`: **information gain ≤
    prediction gain** (Bellemare et al. 2016, Theorem 1, left inequality). The gap
    there is a divergence of an absolutely continuous pair, hence nonnegative. -/
theorem infoGain_le_predictionGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) : infoGain w K x h ≤ predictionGain w K x h := by
  rw [predictionGain_eq_infoGain_add_kl]
  have h' := evidence_bayesUpdate_pos w K x h
  have hkl : 0 ≤ klDivD (bayesUpdate w K x h)
      (bayesUpdate (bayesUpdate w K x h) K x h') := by
    refine klDivD_nonneg_of_absolutelyContinuous _ _ fun θ hθ => ?_
    have hθ' : (bayesUpdate w K x h).prob θ * (K θ).prob x
        / evidence (bayesUpdate w K x h) K x = 0 := hθ
    rcases div_eq_zero_iff.mp hθ' with hz | hz
    · rcases mul_eq_zero.mp hz with hz1 | hz2
      · exact hz1
      · change w.prob θ * (K θ).prob x / evidence w K x = 0
        rw [hz2, mul_zero, zero_div]
    · exact absurd hz h'.ne'
  linarith

/-- Definitional (unfold and `ring`): surprisal minus prediction gain is the surprisal
    of the same `x` under the updated predictor. The surprisal of `x` is the in-tree
    `infoContent` of the outcome marginal, `-log evidence`. -/
theorem infoContent_sub_predictionGain (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    infoContent (mixJoint w K).fst x - predictionGain w K x h
      = - Real.log (evidence (bayesUpdate w K x h) K x) := by
  change - Real.log (evidence w K x) - predictionGain w K x h = _
  unfold predictionGain; ring

/-- Thin: **the three single-observation signals in one chain**,
    `0 ≤ infoGain ≤ predictionGain ≤ surprisal`. The bottom link is Gibbs
    (`infoGain_nonneg`), the top link is "the log of a probability is `≤ 0`"
    (`infoContent_sub_predictionGain`); only the middle link,
    `infoGain_le_predictionGain`, has content. The ordering is a statement about
    this Bayesian framework: the 2009 paper never orders its S4 signals. Strictness
    of all three links on one instance is `reward_ladder_strict_witness`. -/
theorem reward_ladder (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) :
    0 ≤ infoGain w K x h ∧
    infoGain w K x h ≤ predictionGain w K x h ∧
    predictionGain w K x h ≤ infoContent (mixJoint w K).fst x := by
  refine ⟨infoGain_nonneg w K x h, infoGain_le_predictionGain w K x h, ?_⟩
  have htop := infoContent_sub_predictionGain w K x h
  have hle : Real.log (evidence (bayesUpdate w K x h) K x) ≤ 0 :=
    Real.log_nonpos (evidence_nonneg _ K x) (evidence_le_one _ K x)
  linarith

/-- **Pointwise decomposition of surprisal** (folklore; the single-observation form of
    `H(X) = I(X;Θ) + H(X|Θ)`): the surprisal of `x` is its information gain plus the
    posterior-weighted surprisal of `x` under the hypotheses' own likelihoods. -/
theorem infoContent_eq_infoGain_add_posterior_infoContent (w : FinDist Θ) (K : Θ → FinDist X)
    (x : X) (h : 0 < evidence w K x) :
    infoContent (mixJoint w K).fst x
      = infoGain w K x h + ∑ θ, (bayesUpdate w K x h).prob θ * infoContent (K θ) x := by
  set post := bayesUpdate w K x h with hpost
  change - Real.log (evidence w K x) = klDivD post w + ∑ θ, post.prob θ * (- Real.log ((K θ).prob x))
  unfold klDivD
  rw [← Finset.sum_add_distrib]
  have hterm : ∀ θ ∈ (Finset.univ : Finset Θ),
      post.prob θ * Real.log (post.prob θ / w.prob θ)
        + post.prob θ * (- Real.log ((K θ).prob x))
        = post.prob θ * (- Real.log (evidence w K x)) := by
    intro θ _
    rcases (post.nonneg θ).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have hpdef : post.prob θ = w.prob θ * (K θ).prob x / evidence w K x := rfl
      obtain ⟨hw, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hpos
      have e1 : post.prob θ / w.prob θ = (K θ).prob x / evidence w K x := by
        rw [hpdef]; field_simp
      rw [e1, Real.log_div hK.ne' h.ne']
      ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_mul, post.sum_one, one_mul]

/-- Thin: **deterministic collapse.** If every hypothesis gives `x` probability `0` or
    `1`, the posterior-weighted term of
    `infoContent_eq_infoGain_add_posterior_infoContent` vanishes, so information gain
    and prediction gain both equal the surprisal of `x`. -/
theorem infoGain_eq_infoContent_of_deterministic (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    infoGain w K x h = infoContent (mixJoint w K).fst x ∧
    predictionGain w K x h = infoContent (mixJoint w K).fst x := by
  have hIG : infoGain w K x h = infoContent (mixJoint w K).fst x := by
    rw [infoContent_eq_infoGain_add_posterior_infoContent w K x h]
    have hz : ∑ θ, (bayesUpdate w K x h).prob θ * infoContent (K θ) x = 0 := by
      refine Finset.sum_eq_zero fun θ _ => ?_
      unfold infoContent
      rcases hdet θ with h0 | h1
      · rw [h0, Real.log_zero, neg_zero, mul_zero]
      · rw [h1, Real.log_one, neg_zero, mul_zero]
    rw [hz, add_zero]
  obtain ⟨-, h2, h3⟩ := reward_ladder w K x h
  exact ⟨hIG, le_antisymm h3 (hIG ▸ h2)⟩

/-- Thin: **local noise separation.** If the likelihood of THIS outcome `x` is one
    number `c` on the prior's support, the posterior is the prior, so information gain
    and prediction gain are both zero, whatever the surprisal of `x`. Only the one
    outcome and only the hypotheses of positive prior weight matter, so a likelihood
    may depend on the hypothesis and still pay nothing at `x`
    (`zero_gains_with_hypothesis_dependent_likelihood`). The posterior half is
    `bayesUpdate_eq_prior_of_const_on_support`. -/
theorem infoGain_predictionGain_zero_of_const_on_support (w : FinDist Θ) (K : Θ → FinDist X)
    (x : X) (h : 0 < evidence w K x) (c : ℝ) (hc : ∀ θ, 0 < w.prob θ → (K θ).prob x = c) :
    infoGain w K x h = 0 ∧ predictionGain w K x h = 0 := by
  have hb := bayesUpdate_eq_prior_of_const_on_support w K x h c hc
  refine ⟨?_, ?_⟩
  · unfold infoGain; rw [hb, klDivD_self]
  · unfold predictionGain
    have hev : evidence (bayesUpdate w K x h) K x = evidence w K x := by rw [hb]
    rw [hev, sub_self]

/-! ## Part 7 — S3.13, "Once a joke is known, however, it is not funny any more" -/

/-- Thin: after an outcome that every hypothesis treats deterministically, the
    posterior is a fixed point of updating on that outcome again. -/
theorem retold_posterior_fixed (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h)
      = bayesUpdate w K x h := by
  refine bayesUpdate_eq_prior_of_const_on_support (bayesUpdate w K x h) K x
    (evidence_bayesUpdate_pos w K x h) 1 ?_
  intro θ hθ
  obtain ⟨-, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hθ
  rcases hdet θ with h0 | h1
  · rw [h0] at hK; exact absurd hK (lt_irrefl _)
  · exact h1

/-- Thin: the retelling of a deterministic outcome carries zero information gain and
    zero prediction gain (`infoGain_predictionGain_zero_of_const_on_support` at
    `c = 1`, on the posterior). -/
theorem retold_deterministic_zero (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) :
    infoGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 ∧
    predictionGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 := by
  refine infoGain_predictionGain_zero_of_const_on_support (bayesUpdate w K x h) K x
    (evidence_bayesUpdate_pos w K x h) 1 ?_
  intro θ hθ
  obtain ⟨-, hK⟩ := pos_of_bayesUpdate_pos w K x h θ hθ
  rcases hdet θ with h0 | h1
  · rw [h0] at hK; exact absurd hK (lt_irrefl _)
  · exact h1

/-- Thin: **a known joke is not funny**, in the S4.3 measure (the information gain of a
    Bayes mixture). For a punchline `x` that every hypothesis treats deterministically
    and that the learner did not already expect with certainty, the first telling pays
    strictly positive reward equal to its surprisal `-log evidence`, and the second
    telling pays exactly zero, in real numbers, with no rounding or model-cost
    convention. A corollary of `infoGain_eq_infoContent_of_deterministic` and
    `retold_deterministic_zero`. Determinism is load-bearing:
    `retold_noisy_still_informative`. -/
theorem known_joke_not_funny (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1)
    (hnew : evidence w K x < 1) :
    0 < infoGain w K x h ∧
    infoGain w K x h = - Real.log (evidence w K x) ∧
    infoGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0 := by
  obtain ⟨hIG, -⟩ := infoGain_eq_infoContent_of_deterministic w K x h hdet
  have hs : infoContent (mixJoint w K).fst x = - Real.log (evidence w K x) := rfl
  have hneg : Real.log (evidence w K x) < 0 := Real.log_neg h hnew
  refine ⟨?_, by rw [hIG, hs], (retold_deterministic_zero w K x h hdet).1⟩
  rw [hIG, hs]; linarith

/-- Thin: an outcome that was already certain (evidence `1`) pays nothing even on its
    first telling, deterministic or not; this is the case that the hypothesis `hnew` of
    `known_joke_not_funny` excludes. Evidence `1` forces every hypothesis of positive
    prior weight to give `x` probability `1`, and
    `infoGain_predictionGain_zero_of_const_on_support` at `c = 1` applies. -/
theorem certain_observation_zero (w : FinDist Θ) (K : Θ → FinDist X) (x : X)
    (h : 0 < evidence w K x) (hold : evidence w K x = 1) : infoGain w K x h = 0 := by
  refine (infoGain_predictionGain_zero_of_const_on_support w K x h 1 fun θ hθ => ?_).1
  have hsum : ∑ θ', w.prob θ' * (1 - (K θ').prob x) = 0 := by
    have e : ∑ θ', w.prob θ' * (1 - (K θ').prob x) = ∑ θ', w.prob θ' - evidence w K x := by
      unfold evidence; rw [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun θ' _ => by ring
    rw [e, w.sum_one, hold, sub_self]
  have hnn : ∀ θ' ∈ (Finset.univ : Finset Θ), 0 ≤ w.prob θ' * (1 - (K θ').prob x) :=
    fun θ' _ => mul_nonneg (w.nonneg _) (sub_nonneg.mpr ((K θ').prob_le_one x))
  have h0 := (Finset.sum_eq_zero_iff_of_nonneg hnn).mp hsum θ (Finset.mem_univ θ)
  rcases mul_eq_zero.mp h0 with h1 | h1
  · exact absurd h1 hθ.ne'
  · linarith

/-! ## Part 8 — concrete witnesses and controls -/

/-- Bookkeeping: the in-tree uniform law on `Fin 2` gives each point `1/2`. -/
theorem uniformDist_fin_two_prob (i : Fin 2) : (uniformDist (Fin 2)).prob i = 1 / 2 := by
  change (1 : ℝ) / Fintype.card (Fin 2) = 1 / 2
  rw [Fintype.card_fin]; norm_num

/-- Bookkeeping: the in-tree uniform law on `Fin 3` gives each point `1/3`. -/
theorem uniformDist_fin_three_prob (i : Fin 3) : (uniformDist (Fin 3)).prob i = 1 / 3 := by
  change (1 : ℝ) / Fintype.card (Fin 3) = 1 / 3
  rw [Fintype.card_fin]; norm_num

/-- Witness data: the coin law `(3/4, 1/4)` on `Fin 2`, the mirror image of the
    in-tree `skewCoin = (1/4, 3/4)`. -/
noncomputable def leanZero : FinDist (Fin 2) where
  prob := ![3/4, 1/4]
  nonneg := fun i => by fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

/-- Witness data: two hypotheses about one binary outcome, `(3/4, 1/4)` and the in-tree
    `skewCoin = (1/4, 3/4)`. -/
noncomputable def swingK : Fin 2 → FinDist (Fin 2) := ![leanZero, skewCoin]

/-- Witness data: three hypotheses about one binary outcome: hypothesis `0` is a fair
    coin (the in-tree `uniformDist (Fin 2)`), hypothesis `1` always gives `0`,
    hypothesis `2` always gives `1`. -/
noncomputable def fairOrConstK : Fin 3 → FinDist (Fin 2) :=
  ![uniformDist (Fin 2), dirac 0, dirac 1]

/-- Bookkeeping (a computation): under the uniform prior, outcome `0` of `swingK` has
    evidence `1/2`. -/
theorem swing_ev0 : evidence (uniformDist (Fin 2)) swingK 0 = 1 / 2 := by
  simp only [evidence, Fin.sum_univ_two, uniformDist_fin_two_prob, swingK, leanZero, skewCoin,
    Matrix.cons_val_zero, Matrix.cons_val_one]
  norm_num

/-- Bookkeeping: the evidence of `swing_ev0` is positive. -/
theorem swing_ev0_pos : 0 < evidence (uniformDist (Fin 2)) swingK 0 := by
  rw [swing_ev0]; norm_num

/-- Bookkeeping (a computation): after outcome `0` the uniform prior over `swingK`
    becomes `leanZero = (3/4, 1/4)`. -/
theorem swing_post0 (h : 0 < evidence (uniformDist (Fin 2)) swingK 0) :
    bayesUpdate (uniformDist (Fin 2)) swingK 0 h = leanZero := by
  refine FinDist.ext fun θ => ?_
  change (uniformDist (Fin 2)).prob θ * (swingK θ).prob 0
      / evidence (uniformDist (Fin 2)) swingK 0 = leanZero.prob θ
  rw [swing_ev0, uniformDist_fin_two_prob]
  fin_cases θ <;> simp [swingK, leanZero, skewCoin] <;> norm_num

/-- Bookkeeping (a computation): under the belief `leanZero`, outcome `0` of `swingK`
    has evidence `5/8`. -/
theorem swing_ev0_retold : evidence leanZero swingK 0 = 5 / 8 := by
  simp only [evidence, Fin.sum_univ_two, swingK, leanZero, skewCoin,
    Matrix.cons_val_zero, Matrix.cons_val_one]
  norm_num

/-- Bookkeeping (a computation): under the belief `leanZero`, outcome `1` of `swingK`
    has evidence `3/8`. -/
theorem swing_ev1 : evidence leanZero swingK 1 = 3 / 8 := by
  simp only [evidence, Fin.sum_univ_two, swingK, leanZero, skewCoin,
    Matrix.cons_val_zero, Matrix.cons_val_one]
  norm_num

/-- Bookkeeping (a computation): from the belief `leanZero`, outcome `1` of `swingK`
    brings the learner back to the uniform belief. -/
theorem swing_post1 (h : 0 < evidence leanZero swingK 1) :
    bayesUpdate leanZero swingK 1 h = uniformDist (Fin 2) := by
  refine FinDist.ext fun θ => ?_
  change leanZero.prob θ * (swingK θ).prob 1 / evidence leanZero swingK 1
      = (uniformDist (Fin 2)).prob θ
  rw [swing_ev1, uniformDist_fin_two_prob]
  fin_cases θ <;> simp [swingK, leanZero, skewCoin] <;> norm_num

/-- Bookkeeping: `leanZero` is not the uniform law. -/
theorem leanZero_ne_uniform : leanZero ≠ uniformDist (Fin 2) := by
  intro h
  have h0 : leanZero.prob 0 = (uniformDist (Fin 2)).prob 0 := by rw [h]
  rw [uniformDist_fin_two_prob] at h0
  change (3 / 4 : ℝ) = 1 / 2 at h0
  norm_num at h0

/-- Bookkeeping: the two hypotheses of `swingK` have different laws. -/
theorem swingK_zero_ne_one : swingK 0 ≠ swingK 1 := by
  intro h
  have h0 : (swingK 0).prob 0 = (swingK 1).prob 0 := by rw [h]
  change (3 / 4 : ℝ) = 1 / 4 at h0
  norm_num at h0

/-- Thin, a calculus fact: `negMulLog x = -x log x` is strictly positive on `(0, 1)`. -/
theorem negMulLog_pos_of_pos_of_lt_one {x : ℝ} (h0 : 0 < x) (h1 : x < 1) : 0 < Real.negMulLog x := by
  have hl : Real.log x < 0 := Real.log_neg h0 h1
  rw [Real.negMulLog]
  nlinarith

/-- Bookkeeping (a computation): the in-tree `skewCoin` has positive entropy. -/
theorem H_skewCoin_pos : 0 < H skewCoin := by
  unfold H
  rw [Fin.sum_univ_two]
  have a : skewCoin.prob 0 = 1 / 4 := rfl
  have b : skewCoin.prob 1 = 3 / 4 := rfl
  rw [a, b]
  have ha := negMulLog_pos_of_pos_of_lt_one (x := 1 / 4) (by norm_num) (by norm_num)
  have hb := negMulLog_pos_of_pos_of_lt_one (x := 3 / 4) (by norm_num) (by norm_num)
  linarith

/-- Bookkeeping (in-tree strict Gibbs against the uniform code): the in-tree
    `skewCoin` has entropy strictly below `log 2`. -/
theorem H_skewCoin_lt_log_two : H skewCoin < Real.log 2 := by
  have hfull : ∀ i, 0 < (uniformDist (Fin 2)).prob i := fun i => by
    rw [uniformDist_fin_two_prob]; norm_num
  have hne : skewCoin ≠ uniformDist (Fin 2) := by
    intro h
    have h0 : skewCoin.prob 0 = (uniformDist (Fin 2)).prob 0 := by rw [h]
    rw [uniformDist_fin_two_prob] at h0
    change (1 / 4 : ℝ) = 1 / 2 at h0
    norm_num at h0
  have := gibbs_strict skewCoin (uniformDist (Fin 2)) hfull hne
  rwa [crossEntropy_skew_flat] at this

/-! ### Witness: the past/future chain is strict -/

/-- **The chain `0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X)` is strict on one instance**: uniform
    prior over the two hypotheses of `swingK`, past and future both drawn from
    `swingK`. Each link is shown strict through a structural fact rather than by
    evaluating logarithms: the (past, future) joint is not a product (its `(0, 0)`
    entry is `5/16`, against `1/4` for the product of marginals), the posterior after
    future `0` keeps two live hypotheses that disagree, and the likelihoods have
    positive entropy. -/
theorem predictiveInfo_chain_strict_witness :
    0 < mutualInfo (predJoint (uniformDist (Fin 2)) swingK swingK) ∧
    mutualInfo (predJoint (uniformDist (Fin 2)) swingK swingK)
      < mutualInfo (mixJoint (uniformDist (Fin 2)) swingK) ∧
    mutualInfo (mixJoint (uniformDist (Fin 2)) swingK)
      < H (mixJoint (uniformDist (Fin 2)) swingK).fst := by
  refine ⟨?_, ?_, ?_⟩
  · refine lt_of_le_of_ne (mutualInfo_nonneg _) (fun h0 => ?_)
    have hind := (mutualInfo_eq_zero_iff_indep _).mp h0.symm
    have h00 := congrArg (fun q => q.prob (0, 0)) hind
    simp only [FinDist.prod_prob] at h00
    rw [fst_predJoint_prob, snd_predJoint_prob, swing_ev0] at h00
    have hval : (predJoint (uniformDist (Fin 2)) swingK swingK).prob (0, 0) = 5 / 16 := by
      change ∑ θ, (uniformDist (Fin 2)).prob θ * (swingK θ).prob 0 * (swingK θ).prob 0 = 5 / 16
      simp only [Fin.sum_univ_two, uniformDist_fin_two_prob, swingK, leanZero, skewCoin,
        Matrix.cons_val_zero, Matrix.cons_val_one]
      norm_num
    rw [hval] at h00
    norm_num at h00
  · have hgap := expected_infoGain_sub_predictiveInfo (uniformDist (Fin 2)) swingK swingK
    have hterm : 0 < evidence (uniformDist (Fin 2)) swingK 0
        * condInfoGain (uniformDist (Fin 2)) swingK swingK 0 := by
      refine mul_pos swing_ev0_pos ?_
      unfold condInfoGain
      rw [dif_pos swing_ev0_pos, swing_post0]
      refine (interesting_iff_live_hypotheses_disagree _ _).mpr
        ⟨0, 1, ?_, ?_, swingK_zero_ne_one⟩
      · change (0 : ℝ) < 3 / 4; norm_num
      · change (0 : ℝ) < 1 / 4; norm_num
    have hsum : evidence (uniformDist (Fin 2)) swingK 0
          * condInfoGain (uniformDist (Fin 2)) swingK swingK 0
        ≤ ∑ x', evidence (uniformDist (Fin 2)) swingK x'
          * condInfoGain (uniformDist (Fin 2)) swingK swingK x' :=
      Finset.single_le_sum
        (f := fun x' => evidence (uniformDist (Fin 2)) swingK x'
          * condInfoGain (uniformDist (Fin 2)) swingK swingK x')
        (fun x' _ => mul_nonneg (evidence_nonneg _ _ _) (condInfoGain_nonneg _ _ _ _))
        (Finset.mem_univ 0)
    linarith
  · have hH := H_fst_mixJoint_eq_mutualInfo_add_condEntropy (uniformDist (Fin 2)) swingK
    have hpos : 0 < ∑ θ, (uniformDist (Fin 2)).prob θ * H (swingK θ) := by
      rw [Fin.sum_univ_two, uniformDist_fin_two_prob, uniformDist_fin_two_prob]
      have h1 : 0 ≤ H (swingK 0) := H_nonneg _
      have h2 : 0 < H (swingK 1) := H_skewCoin_pos
      linarith
    linarith

/-! ### Witness: information gain is additive only in expectation -/

/-- **Information gain is not additive along a path**: under the uniform prior over
    `swingK`, observe `0` and then `1`. The belief goes `(1/2, 1/2) → (3/4, 1/4) →
    (1/2, 1/2)`, so the net divergence from the start is `0` while each step-wise
    information gain is strictly positive. `netGain_eq_totalGain_add` is therefore a
    statement about expectations only (as Sun, Gomez and Schmidhuber 2011 also say). -/
theorem infoGain_path_not_additive :
    ∃ (h0 : 0 < evidence (uniformDist (Fin 2)) swingK 0)
      (h1 : 0 < evidence (bayesUpdate (uniformDist (Fin 2)) swingK 0 h0) swingK 1),
      klDivD (bayesUpdate (bayesUpdate (uniformDist (Fin 2)) swingK 0 h0) swingK 1 h1)
          (uniformDist (Fin 2)) = 0 ∧
      0 < infoGain (uniformDist (Fin 2)) swingK 0 h0 ∧
      0 < infoGain (bayesUpdate (uniformDist (Fin 2)) swingK 0 h0) swingK 1 h1 := by
  have hfullU : ∀ i, 0 < (uniformDist (Fin 2)).prob i := fun i => by
    rw [uniformDist_fin_two_prob]; norm_num
  have hfullZ : ∀ i, 0 < leanZero.prob i := fun i => by
    fin_cases i
    · change (0 : ℝ) < 3 / 4; norm_num
    · change (0 : ℝ) < 1 / 4; norm_num
  have key : ∀ q : FinDist (Fin 2), q = leanZero → ∀ h1 : 0 < evidence q swingK 1,
      klDivD (bayesUpdate q swingK 1 h1) (uniformDist (Fin 2)) = 0 ∧
        0 < infoGain q swingK 1 h1 := by
    rintro q rfl h1
    refine ⟨by rw [swing_post1, klDivD_self], ?_⟩
    unfold infoGain
    rw [swing_post1]
    exact klDivD_pos _ _ hfullZ (Ne.symm leanZero_ne_uniform)
  have h1 : 0 < evidence (bayesUpdate (uniformDist (Fin 2)) swingK 0 swing_ev0_pos) swingK 1 := by
    rw [swing_post0, swing_ev1]; norm_num
  obtain ⟨hnet, hstep2⟩ := key _ (swing_post0 _) h1
  refine ⟨swing_ev0_pos, h1, hnet, ?_, hstep2⟩
  unfold infoGain
  rw [swing_post0]
  exact klDivD_pos _ _ hfullU leanZero_ne_uniform

/-! ### Witness: the S2.1 reading fails under a fixed true hypothesis -/

/-- Bookkeeping (a computation): under the uniform prior every outcome of
    `fairOrConstK` has evidence `1/2`. -/
theorem fairOrConst_ev (x : Fin 2) : evidence (uniformDist (Fin 3)) fairOrConstK x = 1 / 2 := by
  fin_cases x <;>
    simp [evidence, Fin.sum_univ_three, uniformDist_fin_three_prob, fairOrConstK,
      uniformDist_fin_two_prob, dirac_prob] <;> norm_num

/-- Bookkeeping: the evidence of `fairOrConst_ev` is positive. -/
theorem fairOrConst_ev_pos (x : Fin 2) : 0 < evidence (uniformDist (Fin 3)) fairOrConstK x := by
  rw [fairOrConst_ev]; norm_num

/-- Bookkeeping (a computation): after one outcome, the uniform prior over
    `fairOrConstK` predicts a repeat with probability `5/6`. -/
theorem fairOrConst_predAfter (x x' : Fin 2) :
    predAfter (uniformDist (Fin 3)) fairOrConstK fairOrConstK x x'
      = if x = x' then 5 / 6 else 1 / 6 := by
  unfold predAfter
  rw [dif_pos (fairOrConst_ev_pos x)]
  change ∑ θ, ((uniformDist (Fin 3)).prob θ * (fairOrConstK θ).prob x
      / evidence (uniformDist (Fin 3)) fairOrConstK x) * (fairOrConstK θ).prob x' = _
  rw [fairOrConst_ev]
  fin_cases x <;> fin_cases x' <;>
    simp [Fin.sum_univ_three, uniformDist_fin_three_prob, fairOrConstK,
      uniformDist_fin_two_prob, dirac_prob] <;> norm_num

/-- **Under a fixed true hypothesis inside the prior's support, the expected
    out-of-sample log-loss saving from Bayesian updating is strictly negative.**
    Hypotheses: a fair coin (hypothesis `0`), always `0`, always `1`; uniform prior;
    past and future drawn i.i.d. from the TRUE hypothesis `0`. The prior predictive
    is already the truth, and every observation moves it away; the value is
    `(1/2) log (5/9)`. So `expected_logLoss_saving_bounds` holds in the learner's own
    expectation and not in this world, although the world is in the model. -/
theorem saving_negative_under_truth :
    ∑ p : Fin 2 × Fin 2, (fairOrConstK 0).prob p.1 * (fairOrConstK 0).prob p.2 *
        ((- Real.log (evidence (uniformDist (Fin 3)) fairOrConstK p.2))
          - (- Real.log (predAfter (uniformDist (Fin 3)) fairOrConstK fairOrConstK p.1 p.2)))
      < 0 := by
  rw [Fintype.sum_prod_type]
  simp only [Fin.sum_univ_two, fairOrConst_ev, fairOrConst_predAfter]
  have h56 : Real.log (5 / 6) + (Real.log 2 + Real.log 2) < Real.log 6 := by
    rw [← Real.log_mul (by norm_num) (by norm_num),
      ← Real.log_mul (by norm_num) (by norm_num)]
    exact Real.log_lt_log (by norm_num) (by norm_num)
  simp [fairOrConstK, uniformDist_fin_two_prob]
  linarith [h56]

/-! ### Control: absolute continuity is necessary in `expected_klPostTo_split` -/

/-- Bookkeeping (a computation): under the uniform prior over two point-mass
    hypotheses, each outcome has evidence `1/2`. -/
theorem dirac_ev (x : Fin 2) :
    evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x = 1 / 2 := by
  fin_cases x <;> simp [evidence, uniformDist_fin_two_prob, dirac_prob]

/-- **Control: the hypothesis `hac` of `expected_klPostTo_split` cannot be dropped.**
    Reference `v = dirac 0`, current belief uniform on two point-mass hypotheses, a
    fully revealing observation: the left side is `0` and the right side is
    `(1/2) log 2`. The failure comes from the in-tree convention `log (p/0) = 0` in the
    raw `klDivD`, which off absolute continuity is not a divergence. -/
theorem split_fails_without_ac :
    ∑ x, evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
        * klPostTo (uniformDist (Fin 2)) (dirac 0) (fun θ : Fin 2 => dirac θ) x
      ≠ ∑ x, evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
          * klPostTo (uniformDist (Fin 2)) (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
        + klDivD (uniformDist (Fin 2)) (dirac 0) := by
  have hk : ∀ (v : FinDist (Fin 2)) (x : Fin 2),
      klPostTo (uniformDist (Fin 2)) v (fun θ : Fin 2 => dirac θ) x
        = ∑ θ, ((uniformDist (Fin 2)).prob θ * (dirac θ : FinDist (Fin 2)).prob x / (1 / 2)) *
            Real.log ((uniformDist (Fin 2)).prob θ * (dirac θ : FinDist (Fin 2)).prob x
              / (1 / 2) / v.prob θ) := by
    intro v x
    unfold klPostTo
    rw [dif_pos (by rw [dirac_ev]; norm_num)]
    change ∑ θ, ((uniformDist (Fin 2)).prob θ * (dirac θ : FinDist (Fin 2)).prob x
          / evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x) *
          Real.log ((uniformDist (Fin 2)).prob θ * (dirac θ : FinDist (Fin 2)).prob x
          / evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x / v.prob θ) = _
    rw [dirac_ev]
  have hL : ∑ x, evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
      * klPostTo (uniformDist (Fin 2)) (dirac 0) (fun θ : Fin 2 => dirac θ) x = 0 := by
    simp only [Fin.sum_univ_two, dirac_ev, hk]
    simp [uniformDist_fin_two_prob, dirac_prob]
  have hR : ∑ x, evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
      * klPostTo (uniformDist (Fin 2)) (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) x
        + klDivD (uniformDist (Fin 2)) (dirac 0) = 1 / 2 * Real.log 2 := by
    simp only [Fin.sum_univ_two, dirac_ev, hk, klDivD]
    simp [uniformDist_fin_two_prob, dirac_prob]
  rw [hL, hR]
  have := Real.log_pos (show (1 : ℝ) < 2 by norm_num)
  linarith

/-! ### Witness: the single-observation chain is strict -/

/-- Bookkeeping (a computation): the information gain of outcome `0` under the
    uniform prior over `swingK` is `(3/4) log 3 - log 2`. -/
theorem swing_infoGain :
    infoGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos = 3 / 4 * Real.log 3 - Real.log 2 := by
  unfold infoGain
  rw [swing_post0]
  unfold klDivD
  rw [Fin.sum_univ_two, uniformDist_fin_two_prob, uniformDist_fin_two_prob]
  have a0 : leanZero.prob 0 = 3 / 4 := rfl
  have a1 : leanZero.prob 1 = 1 / 4 := rfl
  have l32 : Real.log (3 / 2) = Real.log 3 - Real.log 2 :=
    Real.log_div (by norm_num) (by norm_num)
  have l12 : Real.log (1 / 2) = - Real.log 2 := by rw [one_div, Real.log_inv]
  rw [a0, a1, show (3 / 4 : ℝ) / (1 / 2) = 3 / 2 by norm_num,
    show (1 / 4 : ℝ) / (1 / 2) = 1 / 2 by norm_num, l32, l12]
  ring

/-- Bookkeeping (a computation): the prediction gain of outcome `0` under the uniform
    prior over `swingK` is `log 5 - 2 log 2`. -/
theorem swing_predictionGain :
    predictionGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos
      = Real.log 5 - 2 * Real.log 2 := by
  unfold predictionGain
  rw [swing_post0, swing_ev0_retold, swing_ev0]
  have l58 : Real.log (5 / 8) = Real.log 5 - 3 * Real.log 2 := by
    rw [Real.log_div (by norm_num) (by norm_num),
      show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]
    push_cast; ring
  have l12 : Real.log (1 / 2) = - Real.log 2 := by rw [one_div, Real.log_inv]
  rw [l58, l12]
  ring

/-- **The single-observation chain is strict on one instance**: uniform prior over the
    two hypotheses of `swingK`, outcome `0`. The values are
    `(3/4) log 3 - log 2 < log 5 - 2 log 2 < log 2`, that is `16 < 27`, `432 < 625` and
    `5 < 8` after exponentiating. So `reward_ladder` does not collapse in general. -/
theorem reward_ladder_strict_witness :
    0 < infoGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos ∧
    infoGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos
      < predictionGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos ∧
    predictionGain (uniformDist (Fin 2)) swingK 0 swing_ev0_pos
      < infoContent (mixJoint (uniformDist (Fin 2)) swingK).fst 0 := by
  have hs : infoContent (mixJoint (uniformDist (Fin 2)) swingK).fst 0 = Real.log 2 := by
    change - Real.log (evidence (uniformDist (Fin 2)) swingK 0) = Real.log 2
    rw [swing_ev0, one_div, Real.log_inv, neg_neg]
  rw [swing_infoGain, swing_predictionGain, hs]
  have l16 : Real.log 16 = 4 * Real.log 2 := by
    rw [show (16 : ℝ) = 2 ^ 4 by norm_num, Real.log_pow]; push_cast; ring
  have l27 : Real.log 27 = 3 * Real.log 3 := by
    rw [show (27 : ℝ) = 3 ^ 3 by norm_num, Real.log_pow]; push_cast; ring
  have l432 : Real.log 432 = 3 * Real.log 3 + 4 * Real.log 2 := by
    rw [show (432 : ℝ) = 27 * 16 by norm_num, Real.log_mul (by norm_num) (by norm_num),
      l27, l16]
  have l625 : Real.log 625 = 4 * Real.log 5 := by
    rw [show (625 : ℝ) = 5 ^ 4 by norm_num, Real.log_pow]; push_cast; ring
  have l8 : Real.log 8 = 3 * Real.log 2 := by
    rw [show (8 : ℝ) = 2 ^ 3 by norm_num, Real.log_pow]; push_cast; ring
  have i1 : Real.log 16 < Real.log 27 := Real.log_lt_log (by norm_num) (by norm_num)
  have i2 : Real.log 432 < Real.log 625 := Real.log_lt_log (by norm_num) (by norm_num)
  have i3 : Real.log 5 < Real.log 8 := Real.log_lt_log (by norm_num) (by norm_num)
  refine ⟨?_, ?_, ?_⟩ <;> linarith

/-! ### Witness: the surprisal reward and the information-gain reward rank two channels oppositely -/

/-- Bookkeeping: a channel whose law ignores the hypothesis has that law as its
    outcome marginal. -/
theorem fst_mixJoint_const (w : FinDist Θ) (k : FinDist X) :
    (mixJoint w (fun _ => k)).fst = k := by
  refine FinDist.ext fun x => ?_
  change ∑ θ, w.prob θ * k.prob x = k.prob x
  rw [← Finset.sum_mul, w.sum_one, one_mul]

/-- **Same prior, two channels, opposite rankings** (a finite one-shot instance of the
    noise attraction of the surprisal reward; Orseau, Lattimore and Hutter 2013 prove
    the agent-level version). Prior: the in-tree `skewCoin` over two hypotheses.
    Channel `KA` is a fair coin whatever the hypothesis; channel `KB` reads the
    hypothesis off. The expected surprisal (`H` of the outcome marginal, the mean of
    in-tree `infoContent`) ranks `KA` above `KB`; the expected information gain
    (`mutualInfo`, the mean of `infoGain` by `expected_infoGain_eq_mutualInfo`) ranks
    `KB` above `KA`. Two one-shot channels; no agent, policy or control problem. -/
theorem expected_surprisal_and_expected_infoGain_rank_oppositely :
    ∃ KA KB : Fin 2 → FinDist (Fin 2),
      H (mixJoint skewCoin KB).fst < H (mixJoint skewCoin KA).fst ∧
      mutualInfo (mixJoint skewCoin KA) < mutualInfo (mixJoint skewCoin KB) := by
  refine ⟨fun _ => uniformDist (Fin 2), fun θ => dirac θ, ?_, ?_⟩
  · rw [fst_mixJoint_const, H_uniform_eq_log_card]
    have hf : (mixJoint skewCoin (fun θ => dirac θ)).fst = skewCoin := fst_reveal skewCoin
    rw [hf, Fintype.card_fin]
    exact_mod_cast H_skewCoin_lt_log_two
  · rw [mutualInfo_mixJoint_const]
    have hm : mutualInfo (mixJoint skewCoin (fun θ => dirac θ)) = H skewCoin :=
      mutualInfo_reveal skewCoin
    rw [hm]
    exact H_skewCoin_pos

/-! ### Witness and control for the known joke -/

/-- Thin, a non-vacuity witness for `known_joke_not_funny`: two point-mass hypotheses
    under the uniform prior. The first telling of outcome `0` pays `log 2`, the second pays
    `0`. -/
theorem known_joke_witness :
    ∃ h : 0 < evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) 0,
      infoGain (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) 0 h = Real.log 2 ∧
      infoGain (bayesUpdate (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) 0 h)
        (fun θ : Fin 2 => dirac θ) 0
        (evidence_bayesUpdate_pos (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) 0 h) = 0 := by
  have hev := dirac_ev 0
  have h : 0 < evidence (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ) 0 := by
    rw [hev]; norm_num
  have hdet : ∀ θ : Fin 2, (dirac θ : FinDist (Fin 2)).prob 0 = 0
      ∨ (dirac θ : FinDist (Fin 2)).prob 0 = 1 := by
    intro θ; fin_cases θ <;> simp [dirac_prob]
  obtain ⟨-, h2, h3⟩ := known_joke_not_funny (uniformDist (Fin 2)) (fun θ : Fin 2 => dirac θ)
    0 h hdet (by rw [hev]; norm_num)
  refine ⟨h, ?_, h3⟩
  rw [h2, hev, one_div, Real.log_inv, neg_neg]

/-- **Control: determinism is load-bearing in `known_joke_not_funny`.** With the noisy
    hypotheses of `swingK`, a retelling of outcome `0` (an update on `0` a second time)
    still has strictly positive information gain. -/
theorem retold_noisy_still_informative :
    ∃ h : 0 < evidence (uniformDist (Fin 2)) swingK 0,
      0 < infoGain (bayesUpdate (uniformDist (Fin 2)) swingK 0 h) swingK 0
        (evidence_bayesUpdate_pos (uniformDist (Fin 2)) swingK 0 h) := by
  have key : ∀ q : FinDist (Fin 2), q = leanZero → ∀ h' : 0 < evidence q swingK 0,
      0 < infoGain q swingK 0 h' := by
    rintro q rfl h'
    unfold infoGain
    apply klDivD_pos
    · intro i
      fin_cases i
      · change (0 : ℝ) < 3 / 4; norm_num
      · change (0 : ℝ) < 1 / 4; norm_num
    · intro heq
      have h0 : (bayesUpdate leanZero swingK 0 h').prob 0 = leanZero.prob 0 := by rw [heq]
      have hdef : (bayesUpdate leanZero swingK 0 h').prob 0
          = leanZero.prob 0 * (swingK 0).prob 0 / evidence leanZero swingK 0 := rfl
      have a0 : leanZero.prob 0 = 3 / 4 := rfl
      have k0 : (swingK 0).prob 0 = 3 / 4 := rfl
      rw [hdef, swing_ev0_retold, a0, k0] at h0
      norm_num at h0
  exact ⟨swing_ev0_pos, key _ (swing_post0 _) _⟩

/-! ### Control: the local hypothesis of noise separation is strictly weaker -/

/-- Witness data: two hypotheses about a three-valued outcome that both give outcome
    `0` probability `1/2` and disagree elsewhere: `(1/2, 1/2, 0)` and `(1/2, 0, 1/2)`. -/
noncomputable def forkK : Fin 2 → FinDist (Fin 3) :=
  ![⟨![1/2, 1/2, 0], fun i => by fin_cases i <;> simp,
      by rw [Fin.sum_univ_three]; change (1 / 2 : ℝ) + 1 / 2 + 0 = 1; norm_num⟩,
    ⟨![1/2, 0, 1/2], fun i => by fin_cases i <;> simp,
      by rw [Fin.sum_univ_three]; change (1 / 2 : ℝ) + 0 + 1 / 2 = 1; norm_num⟩]

/-- Thin control: **a likelihood that depends on the hypothesis can pay zero at one
    outcome.** The two hypotheses of `forkK` have different laws, yet at outcome `0`
    the information gain and the prediction gain are both `0`
    (`infoGain_predictionGain_zero_of_const_on_support` at `c = 1/2`). So
    "the likelihood ignores the hypothesis" is sufficient for zero gain, not
    necessary; the exact pointwise condition is the in-tree `infoGain_eq_zero_iff`. -/
theorem zero_gains_with_hypothesis_dependent_likelihood :
    forkK 0 ≠ forkK 1 ∧ ∃ h : 0 < evidence (uniformDist (Fin 2)) forkK 0,
      infoGain (uniformDist (Fin 2)) forkK 0 h = 0 ∧
      predictionGain (uniformDist (Fin 2)) forkK 0 h = 0 := by
  have hc : ∀ θ : Fin 2, 0 < (uniformDist (Fin 2)).prob θ → (forkK θ).prob 0 = 1 / 2 := by
    intro θ _; fin_cases θ <;> rfl
  have hev : 0 < evidence (uniformDist (Fin 2)) forkK 0 := by
    have hval : evidence (uniformDist (Fin 2)) forkK 0 = 1 / 2 := by
      simp only [evidence, Fin.sum_univ_two, uniformDist_fin_two_prob]
      rw [hc 0 (by rw [uniformDist_fin_two_prob]; norm_num),
        hc 1 (by rw [uniformDist_fin_two_prob]; norm_num)]
      norm_num
    rw [hval]; norm_num
  refine ⟨?_, hev, infoGain_predictionGain_zero_of_const_on_support _ forkK 0 hev (1 / 2) hc⟩
  intro heq
  have h1 : (forkK 0).prob 1 = (forkK 1).prob 1 := by rw [heq]
  change (1 / 2 : ℝ) = 0 at h1
  norm_num at h1

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (expected_infoGain_sub_predictiveInfo)
#check (predictiveInfo_le_expected_infoGain)
#check (expected_logLoss_saving_bounds)
#check (saving_negative_under_truth)
#check (expected_klPostTo_split)
#check (split_fails_without_ac)
#check (totalGain_le_prior_entropy)
#check (predictionGain_eq_infoGain_add_kl)
#check (reward_ladder)
#check (known_joke_not_funny)

/-- Concrete instance (companion to `saving_negative_under_truth`): on the same model,
    with (past, future) drawn from the learner's OWN mixture instead of the true
    hypothesis, the expected saving is nonnegative. -/
example : 0 ≤ ∑ p : Fin 2 × Fin 2,
    (predJoint (uniformDist (Fin 3)) fairOrConstK fairOrConstK).prob p *
      ((- Real.log (evidence (uniformDist (Fin 3)) fairOrConstK p.2))
        - (- Real.log (predAfter (uniformDist (Fin 3)) fairOrConstK fairOrConstK p.1 p.2))) :=
  (expected_logLoss_saving_bounds (uniformDist (Fin 3)) fairOrConstK fairOrConstK).1

/-- Concrete instance (degenerate model): with a single hypothesis both learning
    signals are zero at every outcome of positive evidence; only the surprisal is left. -/
example (w : FinDist Unit) (K : Unit → FinDist X) (x : X) (h : 0 < evidence w K x) :
    infoGain w K x h = 0 ∧ predictionGain w K x h = 0 :=
  infoGain_predictionGain_zero_of_const_on_support w K x h ((K ()).prob x)
    (fun θ _ => by cases θ; rfl)

/-- Concrete instance, definitional: at horizon `0` the budget is `0`. This is a
    tautology of construction: the base case of `totalGain` is defined to be `0`, so
    the proof is `rfl`. -/
example : totalGain (fun _ => fairOrConstK) 0 [] (uniformDist (Fin 3)) = 0 := rfl

/-- Concrete instance: at every horizon the budget is at most the entropy of the
    starting belief, here `log 3` for the uniform prior over `fairOrConstK` with the
    same experiment at every step. -/
example (n : ℕ) : totalGain (fun _ => fairOrConstK) n [] (uniformDist (Fin 3)) ≤ Real.log 3 := by
  have h := (totalGain_le_prior_entropy (fun _ => fairOrConstK) n [] (uniformDist (Fin 3))).2.2
  rwa [H_uniform_eq_log_card, Fintype.card_fin, Nat.cast_ofNat] at h

/-- Concrete instance, non-degeneracy of `totalGain_le_prior_entropy`: the bound is
    attained. For the observer with one point-mass hypothesis per outcome (BayesMixture's
    `reveal`), the budget at horizon `1` is exactly the entropy of the starting belief. -/
example (w : FinDist (Fin 2)) :
    totalGain (fun _ θ => (dirac θ : FinDist (Fin 2))) 1 [] w = H w := by
  rw [← mutualInfo_reveal w]
  change _ = mutualInfo (mixJoint w fun θ => (dirac θ : FinDist (Fin 2)))
  rw [← expected_infoGain_eq_mutualInfo]
  change ∑ x, evidence w (fun θ => (dirac θ : FinDist (Fin 2))) x *
      (klPostTo w w (fun θ => (dirac θ : FinDist (Fin 2))) x +
        (if h : 0 < evidence w (fun θ => (dirac θ : FinDist (Fin 2))) x then
          totalGain (fun _ θ => (dirac θ : FinDist (Fin 2))) 0 [x]
            (bayesUpdate w (fun θ => (dirac θ : FinDist (Fin 2))) x h) else 0)) = _
  refine Finset.sum_congr rfl fun x _ => ?_
  by_cases h : 0 < evidence w (fun θ => (dirac θ : FinDist (Fin 2))) x
  · rw [dif_pos h, dif_pos h, klPostTo_self_eq _ _ x h]
    change _ * (_ + 0) = _
    rw [add_zero]
  · rw [dif_neg h, dif_neg h, mul_add, mul_zero, add_zero]
    unfold klPostTo; rw [dif_neg h, mul_zero]

/-- Concrete instance: a future that ignores the hypothesis (a fair coin) carries no
    predictive information, whatever the past was. -/
example : mutualInfo (predJoint (uniformDist (Fin 2)) swingK (fun _ => uniformDist (Fin 2))) = 0 :=
  predictiveInfo_const_future _ _ _

end PhysProof.InformationTheory.CuriosityRewards

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.InformationTheory.CuriosityRewards
assert_no_sorry mul_eq_zero_of_not_evidence_pos
assert_no_sorry condInfoGain_nonneg
assert_no_sorry predJoint_eq_mixJoint
assert_no_sorry fst_predJoint
assert_no_sorry snd_predJoint
assert_no_sorry fst_predJoint_prob
assert_no_sorry snd_predJoint_prob
assert_no_sorry expected_infoGain_sub_predictiveInfo
assert_no_sorry predictiveInfo_le_expected_infoGain
assert_no_sorry predictiveInfo_chain
assert_no_sorry predictiveInfo_const_future
assert_no_sorry predictiveInfo_eq_expected_logLoss_saving
assert_no_sorry expected_logLoss_saving_bounds
assert_no_sorry klPostTo_self_eq
assert_no_sorry expected_klPostTo_split
assert_no_sorry bayesUpdate_ac
assert_no_sorry klPostTo_self_nonneg
assert_no_sorry netGain_eq_totalGain_add
assert_no_sorry klDivD_le_crossEntropy
assert_no_sorry netGain_le_crossEntropy
assert_no_sorry totalGain_nonneg
assert_no_sorry totalGain_le_prior_entropy
assert_no_sorry predictionGain_eq_infoGain_add_kl
assert_no_sorry infoGain_le_predictionGain
assert_no_sorry infoContent_sub_predictionGain
assert_no_sorry reward_ladder
assert_no_sorry infoContent_eq_infoGain_add_posterior_infoContent
assert_no_sorry infoGain_eq_infoContent_of_deterministic
assert_no_sorry infoGain_predictionGain_zero_of_const_on_support
assert_no_sorry retold_posterior_fixed
assert_no_sorry retold_deterministic_zero
assert_no_sorry known_joke_not_funny
assert_no_sorry certain_observation_zero
assert_no_sorry uniformDist_fin_two_prob
assert_no_sorry uniformDist_fin_three_prob
assert_no_sorry swing_ev0
assert_no_sorry swing_ev0_pos
assert_no_sorry swing_post0
assert_no_sorry swing_ev0_retold
assert_no_sorry swing_ev1
assert_no_sorry swing_post1
assert_no_sorry leanZero_ne_uniform
assert_no_sorry swingK_zero_ne_one
assert_no_sorry negMulLog_pos_of_pos_of_lt_one
assert_no_sorry H_skewCoin_pos
assert_no_sorry H_skewCoin_lt_log_two
assert_no_sorry predictiveInfo_chain_strict_witness
assert_no_sorry infoGain_path_not_additive
assert_no_sorry fairOrConst_ev
assert_no_sorry fairOrConst_ev_pos
assert_no_sorry fairOrConst_predAfter
assert_no_sorry saving_negative_under_truth
assert_no_sorry dirac_ev
assert_no_sorry split_fails_without_ac
assert_no_sorry swing_infoGain
assert_no_sorry swing_predictionGain
assert_no_sorry reward_ladder_strict_witness
assert_no_sorry fst_mixJoint_const
assert_no_sorry expected_surprisal_and_expected_infoGain_rank_oppositely
assert_no_sorry known_joke_witness
assert_no_sorry retold_noisy_still_informative
assert_no_sorry zero_gains_with_hypothesis_dependent_likelihood
assert_pure_kernel predJoint
assert_pure_kernel condPast
assert_pure_kernel condInfoGain
assert_pure_kernel predAfter
assert_pure_kernel klPostTo
assert_pure_kernel totalGain
assert_pure_kernel netGain
assert_pure_kernel predictionGain
assert_pure_kernel leanZero
assert_pure_kernel swingK
assert_pure_kernel fairOrConstK
assert_pure_kernel forkK
assert_pure_kernel mul_eq_zero_of_not_evidence_pos
assert_pure_kernel condInfoGain_nonneg
assert_pure_kernel predJoint_eq_mixJoint
assert_pure_kernel fst_predJoint
assert_pure_kernel snd_predJoint
assert_pure_kernel fst_predJoint_prob
assert_pure_kernel snd_predJoint_prob
assert_pure_kernel expected_infoGain_sub_predictiveInfo
assert_pure_kernel predictiveInfo_le_expected_infoGain
assert_pure_kernel predictiveInfo_chain
assert_pure_kernel predictiveInfo_const_future
assert_pure_kernel predictiveInfo_eq_expected_logLoss_saving
assert_pure_kernel expected_logLoss_saving_bounds
assert_pure_kernel klPostTo_self_eq
assert_pure_kernel expected_klPostTo_split
assert_pure_kernel bayesUpdate_ac
assert_pure_kernel klPostTo_self_nonneg
assert_pure_kernel netGain_eq_totalGain_add
assert_pure_kernel klDivD_le_crossEntropy
assert_pure_kernel netGain_le_crossEntropy
assert_pure_kernel totalGain_nonneg
assert_pure_kernel totalGain_le_prior_entropy
assert_pure_kernel predictionGain_eq_infoGain_add_kl
assert_pure_kernel infoGain_le_predictionGain
assert_pure_kernel infoContent_sub_predictionGain
assert_pure_kernel reward_ladder
assert_pure_kernel infoContent_eq_infoGain_add_posterior_infoContent
assert_pure_kernel infoGain_eq_infoContent_of_deterministic
assert_pure_kernel infoGain_predictionGain_zero_of_const_on_support
assert_pure_kernel retold_posterior_fixed
assert_pure_kernel retold_deterministic_zero
assert_pure_kernel known_joke_not_funny
assert_pure_kernel certain_observation_zero
assert_pure_kernel uniformDist_fin_two_prob
assert_pure_kernel uniformDist_fin_three_prob
assert_pure_kernel swing_ev0
assert_pure_kernel swing_ev0_pos
assert_pure_kernel swing_post0
assert_pure_kernel swing_ev0_retold
assert_pure_kernel swing_ev1
assert_pure_kernel swing_post1
assert_pure_kernel leanZero_ne_uniform
assert_pure_kernel swingK_zero_ne_one
assert_pure_kernel negMulLog_pos_of_pos_of_lt_one
assert_pure_kernel H_skewCoin_pos
assert_pure_kernel H_skewCoin_lt_log_two
assert_pure_kernel predictiveInfo_chain_strict_witness
assert_pure_kernel infoGain_path_not_additive
assert_pure_kernel fairOrConst_ev
assert_pure_kernel fairOrConst_ev_pos
assert_pure_kernel fairOrConst_predAfter
assert_pure_kernel saving_negative_under_truth
assert_pure_kernel dirac_ev
assert_pure_kernel split_fails_without_ac
assert_pure_kernel swing_infoGain
assert_pure_kernel swing_predictionGain
assert_pure_kernel reward_ladder_strict_witness
assert_pure_kernel fst_mixJoint_const
assert_pure_kernel expected_surprisal_and_expected_infoGain_rank_oppositely
assert_pure_kernel known_joke_witness
assert_pure_kernel retold_noisy_still_informative
assert_pure_kernel zero_gains_with_hypothesis_dependent_likelihood
end PhysProof.InformationTheory.CuriosityRewards
-- ============================================================

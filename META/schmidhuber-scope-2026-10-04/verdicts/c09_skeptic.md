# c09 skeptic checkpoint (2026-10-04)

Role: mathematical skeptic for c09. Target file: META/schmidhuber-scope-2026-10-04/probes/c09.lean (396 lines read in full).

## 1. Recompile (reproduced)
- `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c09.lean` -> exit 0, 1.8 s wall, no error/warning lines; 18 `#print axioms` lines all `[propext, Classical.choice, Quot.sound]`. Output: probes/c09_skeptic_recompile.out. Prober status "proved" and axiom claim REPRODUCED.

## 2. Paper text checked (scratchpad sicejl_48_21.txt)
- S3.5 quote confirmed at txt lines 202-204 ("In both cases the data is boring ... as it does not allow for further compression progress").
- S3.8 quote confirmed at txt lines 219-221 ("any objective theory of what is good art must take the subjective observer as a parameter").
- S4.3 FULL sentence (txt lines 341-348): "The curiosity reward is again proportional to the predictor's surprise / information gain, this time measured as the Kullback-Leibler distance between the learning predictor's subjective probability distributions before and after new observations - the relative entropy between its prior and posterior."
  FINDING (interpretive, not Lean): the candidate quotes only the tail. The head says the two distributions are "the learning predictor's subjective probability distributions before and after new observations". That admits TWO readings: (R-hyp) KL over the hypothesis/parameter space (Itti-Baldi "Bayesian surprise"; what c09 formalises), (R-pred) KL between the predictor's PREDICTIVE distributions before and after. c09's kl_direction_trap flags the direction ambiguity but not this space ambiguity, and the two-observer witness exists ONLY under R-hyp (see section 5, kernel-checked).
- The SICE text (S2 item 3, txt lines 103-107) says reward when the compressor "learns to reduce the number of bits required to encode the historic data"; I found no sentence in this short paper charging the compressor's own size (grep for "size of the compressor"/"description of the compressor": no hit). Not checked against the long paper arXiv:0812.4360 (unfetched).


## 3. Second skeptic (2026-10-05, resumed run) — re-verification of predecessor leads
- Recompiled probes/c09.lean myself: exit 0, no error/warning lines, 18 `#print axioms` lines, all [propext, Classical.choice, Quot.sound]. grep for sorry / native_decide / ^axiom in c09.lean: no hit.
- Recompiled predecessor's probes/c09_skeptic_01_strengthen.lean (c09.lean lines 1-377 verbatim + additions): exit 0, 24 axioms lines, all standard; output probes/c09_skeptic_01_strengthen.rerun.out. So the predecessor's S1-S10 additions are KERNEL-CHECKED (they were never recorded in this checkpoint):
  - S1 `noise_boredom_no_deceq`: `[DecidableEq X]` and `X : Type` are unnecessary binders (Type*, `classical`).
  - S2 `surprise_range_any_law`: for EVERY law p there are two observers with marginal p and MI 0 resp. H p. Uniformity ("noise") plays no role in `noise_boredom_is_model_relative`.
  - S3 `boring_for_every_observer_iff`: (forall d, d.fst = p -> MI d = 0) <-> H p = 0. This is the sharp statement; the candidate's existential is its one-instance corollary.
  - S4 `max_surprise_forces_card`: MI d = log|alpha| forces |alpha| <= |beta| (memoriser forced); `one_hypothesis_bored`.
  - S6 `bayesSurprise_le_surprisal`: pointwise BS(a) <= -log p(a). S7 `bayesSurprise_eq_zero_iff` (row-product), `bayes_boring_iff_indep`, `mutualInfo_eq_zero_iff_indep`: third equivalent (independence) the candidate omits.
  - S5 `reveal_surprise_minus_model_cost`: the memoriser's surprise equals -log prior(theta = x): net two-part saving 0.
  - S8 `coin_learner_surprised`: general form of `noise_bayesSurprise_pos` (any prior, any two hypotheses with distinct coin laws and positive weight).
  - S9 `memoriser_hyp_surprise_max_predictive_surprise_zero`: on length-2 uniform noise the memoriser has hypothesis-space MI 2 log|X| and predictive surprise 0 at every x1. The two-observer separation exists ONLY on the hypothesis-space reading of S4.3.
  - S10 three mutants proved false (controls are real).
- My file probes/c09_skeptic_02_truthweights.lean (exit 0, lint warnings only, standard axioms; .out saved):
  - `expected_pos_any_weights`: a weighted sum of pointwise-positive terms is positive under ANY FinDist Bool. So `noise_expected_surprise_pos_under_truth` uses nothing about the fair coin; "under truth" in its name is decoration.
  - `kl_wrong_direction_value`: klDivD (uniformDist Bool) (dirac false) = -(log 2)/2 exactly; the second conjunct of `kl_direction_trap` is a fact about the in-tree junk convention (true value +infinity).

## 4. Per-theorem grades (statements as they stand)
- `bayes_boring_iff_mutualInfo_zero`: TRUE, hypothesis-free, non-vacuous (both sides inhabited: prod joints / noiseOrBias). THIN: it is "sum of nonnegative terms is 0 iff each is 0" applied to the textbook identity E[BS] = MI, with zero-evidence rows boring by the `dif_neg` convention of the file's own `bayesSurprise`. It mentions only the learner's joint d; no data source appears, so "property of the model class, not of the data" is docstring, not statement. Stronger true form exists (independence iff, row-wise iff; kernel-checked S7).
- `expected_bayesSurprise_eq_mutualInfo`: content (textbook, Lindley-type identity; unfetched citation), the real load-bearing lemma.
- `noise_boredom_is_model_relative`: TRUE; thin. Existential with two explicit witnesses; at card X = 1 both values are 0 (prober's own `no_separation_at_card_one`); "noise" is not used (S2); binder DecidableEq unnecessary. Name over-reaches: sharp statement is S3.
- `noise_boredom_is_model_relative_strict`, `noise_boredom_pointwise`: TRUE, content-light but honest; pointwise is the best of the three. Same "any law" caveat.
- `mutualInfo_reveal`: content (small): MI(reveal p) = H p, via the chain rule `expected_surprisal_eq_infoGain_add_noise` (which is c07's theorem, duplicated here).
- `noise_bayesSurprise_pos`: TRUE; thin: one numeric joint whose observation marginal is (5/8, 3/8), NOT noise (prober's `noiseOrBias_fst_ne_uniform`). Name says noise; object is not noise. General form S8.
- `noise_expected_surprise_pos_under_truth`: thin; weights irrelevant (my T1).
- `kl_direction_trap`: TRUE; definitional/computational: conjunct 1 is a 2-point KL evaluation, conjunct 2 is a junk-value fact about klDivD. Useful as a tripwire, not a result about the paper.
- `mutualInfo_le_log_card_fst`, `mutualInfo_eq_zero_of_card_fst_eq_one`, `no_separation_at_card_one`, `bayesSurprise_nonneg`, `bayesSurprise_prod`, `bayesSurprise_reveal(_uniform)`: supporting, true, thin-to-content.

## 5. Strongest objection (not a Lean falsity)
The candidate is filed against S3.5, but S3.5's "boring" is defined by compression progress (txt 195-204), not by Bayesian surprise; S4.3 names Bayesian surprise as a 1995 special case. The memoriser observer (a) has zero NET saving once the hypothesis is charged (S5), and (b) has zero predictive surprise on i.i.d. noise (S9). So the "log|X| observer" is surprised only under the uncharged hypothesis-space KL reading. The honest headline is: "Bayesian information gain, unlike compression progress, rewards memorising noise; observer-independence of boredom holds exactly for deterministic laws" — a scope condition on S4.3, not a counter-model to S3.5.
Not checked: sequential (n-flip) decay of noiseOrBias surprise; long paper arXiv:0812.4360 (unfetched); Lindley 1956 (unfetched); novelty against Mathlib/other Lean libraries.

Verdict: mixed (all statements true and kernel-checked; headline iff thin; names over-reach). refuted = false for the Lean statements; the informal "counter-model to S3.5" framing does not survive.
DONE

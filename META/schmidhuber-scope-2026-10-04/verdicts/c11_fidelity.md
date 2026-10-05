# c11 fidelity / duplication / novelty skeptic (2026-10-04)

## Fidelity: ADJACENT (the "correction" framing does not survive a charitable read)
Paper sentences (sicejl_48_21.txt):
- S3.5, lines 195-204: "A vision-based agent that always stays in the dark will experience an extremely
  compressible, soon totally predictable history of unchanging visual inputs. ... In both cases the data is
  boring as it does not allow for further compression progress."
- S3.13, lines 279-281: "Once a joke is known, however, it is not funny any more, because additional
  compression progress is impossible."
- S2 line 81-82: "A human lifetime rarely lasts much longer than 3 × 10^9 seconds."
Assessment:
- Dark room: the paper fixes NO compressor; it says "soon totally predictable". c11 picks one learner (binary
  Laplace, frozen-parameter plug-in code, no model cost) that by construction never becomes totally
  predictable (never assigns mass 1). So darkReward_pos is a fact about a learner that fails the paper's own
  premise, not a refutation of the sentence. For any learner that does reach a point mass the in-tree
  appraisal_zero_at_certainty (PhysProof/Foundations/Cognition/AppraisalSurprisal.lean:88) gives zero loss,
  hence zero progress. And c11's own integer-side theorem agrees with the paper for bit-count compressors
  (the paper's stated unit is "number of bits"). The paper itself leaves "Does the intrinsic reward indeed
  vanish as the predictions become perfect" as an experimental question (S6). Honest label: a quantified
  instance (harmonic rate, log total, < 22 nats per lifetime) that CONFIRMS the sentence in magnitude.
- Joke: nat_code_eventually_constant / joke_budget are a neighbour: the paper says "known" => no progress;
  the theorem says an antitone N-valued sequence is eventually constant, with "known" defined as "past the
  last strict step" (near-tautological). The real-valued counter-model again uses the non-saturating Laplace
  learner. The sentence is SICE-only (lit/formal_framework.md:180-182). Only the second half of S3.13.
- clipped_progress_unbounded, card_strict_descents_needs_antitone: about-the-framework, not in the paper
  (the paper never clips or discusses non-monotone compressors in these sections).

## Duplicate in tree: none found
Searches (git grep -i over PhysProof/): laplace | rule of succession | eventually_constant | strict_descent |
compression progress | dark room | prequential | harmonic | boredom | boring | curiosity | Schmidhuber |
"Antitone (x : N -> N" | "Real.log ((n : R) + 1)" | infoContent. Only neighbours:
AppraisalSurprisal.lean:88 appraisal_zero_at_certainty, :96 appraisal_antitone (surprisal antitone in prob).
Within the scoping set (must dedupe at landing): strict_steps_add_le in design_adversary_04; bitLen/Klen/
CanSimulateBits copied from design_algorithmic_core_05 / c02; dark_total is the Laplace instance of c06
total_reward_eq (per candidate self-check; not re-verified by me); c12 gives 0 for same learner (not re-verified).

## Mathlib overlap: heavy on the joke side (COMPILED probes/c11_fidelity_mathlib_overlap.lean, exit 0)
- nat_code_eventually_constant = WellFoundedGT.monotone_chain_condition' (Mathlib/Order/OrderIsoNat.lean:207)
  at N^od + omega: 9 lines.
- real_code_progress_tendsto_zero = tendsto_atTop_ciInf (Topology/Order/MonotoneConvergence.lean:136) + shift:
  2 lines.
- Laplace product prod_{t<n} (t+1)/(t+2) = 1/(n+1): 4-line induction (the log(n+1) online-loss term).
- darkReward_le / bracket rest on Real.log_le_sub_one_of_pos (Log/Basic.lean:294), Real.add_one_le_exp.
- card_strict_descents_add_le, joke_budget: no Mathlib lemma found with that shape (searched
  eventually_const, monotone_chain_condition, not_strictAnti_of_wellFoundedLT); elementary induction.

## Prior art: textbook core, new packaging
- log(n+1) cumulative log-loss / regret of the Laplace estimator on a constant sequence: textbook universal
  coding (Cover-Thomas ch. 13; Cesa-Bianchi-Lugosi 2006 ch. 9; Grunwald 2007) -- UNFETCHED, from memory.
- Clipped progress farms forget/relearn cycles: already in Mittal-Gupta arXiv:2606.11417 per
  lit/prior_art.md:221 (their excerpt fetched by the lit agent, not by me).
- Dark room zero-progress rated "elementary" in lit/prior_art.md:247; no formal statement in any Schmidhuber
  source (lit/formal_framework.md:468).
- N-vs-R split of the joke sentence: not found in the lit reports; plausibly unstated but it is
  well-foundedness of N vs density of R. Grade: new-packaging.

## Honest-count bucket: genuine (18 theorems, pure kernel axioms per c11.out; no hypothesis repackaging).
Witness-depth caveat: joke_budget non-vacuity witness is non-universal (onlyAt); dark room is ONE learner.
Register verdict: counter-model / worked instance, NOT "correction of the paper"; label joke core as
well-foundedness; clipped_progress_unbounded is a toy arithmetic identity (N truncated subtraction).

## Numbers
- 3e9 (range 3000000000): VERIFIED against the paper as "rarely lasts much longer than 3 × 10^9 seconds";
  it is a rough bound without uncertainty => prose only, not a Measurement. Steps = seconds is the prober's
  reading, not the paper's (the paper's rate is ~10^5 bits/s, so 1 obs/s is arbitrary).
- 22 nats: mathematical (log(3e9+1) ~ 21.82), kernel-checked, not empirical.
- 1/(t+3), log 2, log(4/3): exact mathematics, kernel-checked.
- "dark room pays about twice what noise pays": unverified, must not be cited.
DONE

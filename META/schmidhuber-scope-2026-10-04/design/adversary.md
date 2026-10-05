# Design slate, lens "adversary" (Schmidhuber 2009, SICE 48(1):21-32)

Scoping pass, 2026-10-04. Read-only on the tracked tree. Probes live in
`META/schmidhuber-scope-2026-10-04/probes/design_adversary_*.lean`.
Paper line numbers refer to the pdftotext file
`scratchpad/paper/sicejl_48_21.txt` (two-column layout; quotes re-joined across columns by hand).

Status words: COMPILED = `lake env lean` exit 0, no error lines, `#print axioms` read;
UNCOMPILED = statement written but not elaborated.

## A1. `interestingness_pos_iff_neg_constant` + `sign_trilemma` (S3.3-3.4) — COMPILED

Attacked sentences (txt lines 119-124, 137-141, 166-173):
- "we may identify the time-dependent, subjective beauty B(D | O, t) of a new observation D ... as being proportional to the number of bits required to encode D"
- "the subjectively most beautiful is the one with the simplest (shortest) description"
- "I(D | O, t) = dB(D | O, t)/dt, the first derivative of subjective beauty: ... formerly apparently random data parts become subjectively more regular and beautiful, requiring fewer and fewer bits for their encoding."

Finding: the three sentences are consistent only if the constant of proportionality is NEGATIVE.
Compiled in `probes/design_adversary_01_sign_derivative.lean` (exit 0, axioms propext/Classical.choice/Quot.sound):
- `interestingness_pos_iff_neg_constant (k) (L : ℕ → ℝ) (t) (hprog : L (t+1) < L t) : 0 < k * L (t+1) - k * L t ↔ k < 0`
- `literal_reading_interestingness_nonpos (f) (hf : Monotone f) ... : f (L (t+1)) - f (L t) ≤ 0`
- `corrected_reading_interestingness_pos_iff (f) (hf : StrictAnti f) ... : 0 < f (L (t+1)) - f (L t) ↔ L (t+1) < L t`
- `sign_trilemma : ¬ ∃ k L t, 0 < k ∧ L (t+1) < L t ∧ 0 < k * L (t+1) - k * L t`
Did the fault dissolve? Partly: "proportional" does not exclude a negative constant in mathematics, so the
paper is not refuted, it is under-specified. The lit digest (formal_framework, fetched) records that the
2010 paper prints "the negative number of bits". Register: correctedInHouse. Kind: definitional (elementary algebra);
the content is the documented wording defect, not the proof.

## A2. `hasDerivAt_intCast_eq_zero` (eq. (1) for an integer number of bits) — COMPILED

Attacked sentence (txt lines 157-169): "It makes sense to define the subjective Interestingness I(D | O, t) of data D
observed by observer O by I(D | O, t) = dB(D | O, t)/dt, the first derivative of subjective beauty".
Finding: if "number of bits" is an integer and t is real, eq. (1) is identically zero wherever it is defined:
- `hasDerivAt_intCast_eq_zero (f : ℝ → ℤ) (t d : ℝ) (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0`
- `hasDerivAt_natCast_eq_zero` (ℕ version), `differentiableAt_intCast_locally_const`.
Same file, exit 0, standard three axioms.
Did the fault dissolve? Partly: the same paragraph says "Appendices of previous papers describe details of discrete
time implementations of this concept", and the long version replaces the derivative by f(a,b) = a - b. So the printed
equation is ill-typed for bit counts, and repaired by the cited appendix. The repair is the forward difference used
in instrument_00. Kind: genuine-theorem (small real analysis), register correctedInHouse.

## A3. `memorizer_onePart_reward` / `memorizer_twoPart_reward` (S3.5 "noise is boring" needs the model charged) — COMPILED

Attacked sentence (txt lines 198-204): "In front of a screen full of white noise ... it will experience highly
unpredictable and fundamentally incompressible data. In both cases the data is boring as it does not allow for
further compression progress." Also S2 principle 3 (lines 103-108, 60-61): "whenever it learns to reduce the number of
bits required to encode the historic data, generate an intrinsic reward ... the number of saved bits" — the SICE
text never says whether the compressor's own size is among the bits.
Compiled in `probes/design_adversary_02_memorizer.lean` (exit 0; axioms propext, Quot.sound, plus Classical.choice on the sum):
real lossless codec on `List Bool` (`memEncode`/`memDecode`, `memDecode_memEncode`), learner memory = `seqPrefix x s`
(in-tree `PhysProof.seqPrefix`, MartinLofRandomness.lean:153).
- `memorizer_onePart_reward (x : InfSequence) (t) : (onePart (seqPrefix x t) (seqPrefix x (t+1)) : ℤ) - onePart (seqPrefix x (t+1)) (seqPrefix x (t+1)) = 1`
- `memorizer_twoPart_reward (x) (t) : (twoPart ... : ℤ) - twoPart ... = 0`
- `memorizer_totals`: n bits vs 0 bits over n steps, for EVERY stream x (so no randomness predicate is needed; `mlrandom_false` is avoided).
- `memorizer_onePart_hindsight = 1`, `memorizer_twoPart_hindsight = n + 1`.
Honest limit: this shows the ACCOUNTING decides, not that noise is special — under two-part charging the memorizer is
bored by every stream. The learner-general corrected statement is `noise_bounded_under_valid_codes` (file 03, COMPILED):
marginal cost ≤ 1 bit per new bit, final code ≥ floor F, n - c ≤ F ⟹ lifetime reward ≤ c + C 0 0. Its floor hypothesis
is abstract; a bit-unit counting lemma (at most 2^m - 1 histories have a description shorter than m bits) is UNCOMPILED, est 40-60 lines,
and the in-tree K is index-valued so it cannot serve as F.
Did the fault dissolve? Partly: the long version's C_l(p,h) = l(p) charges the model (lit digest, fetched). The SICE text
alone does not, and all three S4 implementations (error, predictor change, KL) are one-part measures.

## A4. `totalProgress_addCode` (reward = regret) + `procrastination_dominates` + `sandbagging_unbounded` + `discounted_deferral_pays_iff` — COMPILED

Attacked sentences: S2 principle 4 (txt lines 66-74) "maximize expected reward, including intrinsic curiosity reward ...
In other words, it will try to maximize the steepness of the compressor's learning curve"; S2.1 (lines 121-126)
"a better explanation of the past can only help to better predict the future ... ignoring the possibility that curiosity may
actually be harmful".
Compiled in `probes/design_adversary_03_regret.lean` (exit 0; all nine #print axioms = propext, Classical.choice, Quot.sound):
- `totalProgress_addCode (M) (ℓ) (n) : totalProgress (addCode M ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n)`
  — lifetime reward = online loss minus final-compressor loss on the same symbols (regret against the learner's own final
  compressor) minus model growth.
- `procrastination_gap`: (lazy total) - (eager total) = ∑ t<n, (ℓ 0 t - ℓ t t); `procrastination_dominates` under
  `hlearn : ∀ t < n, ℓ t t ≤ ℓ 0 t`; `procrastination_strictly_dominates`.
- `oracle_earns_zero`: a learner that codes each symbol on arrival as its final compressor does earns 0, however regular the data.
- `sandbagging_unbounded (ℓfinal) (n) (hn : 0 < n) (B) : ∃ ℓ, (∀ i, ℓ n i = ℓfinal i) ∧ B < totalProgress (addCode (fun _ => 0) ℓ) n`.
- `switch_reward`: one-switch learner gets one lump k*(a-b) at the switch step; `discounted_deferral_pays_iff (γ g k) : γ^k*(k*g) < γ^(k+1)*((k+1)*g) ↔ k < γ*(k+1)`;
  example: any γ > 1/2 makes learning at step 2 beat learning at step 1.
- `late_selfmodel_reward`: n - P for a P-bit self-model acquired at the last step over n raw action bits (S3.2 tie-in).
So "maximize expected reward" and "maximize steepness of the learning curve" are different objectives: undiscounted,
the total is maximised by the LATEST learner; discounted, the optimum deferral is about γ/(1-γ) steps.
Did the fault dissolve? No, but scope it: the theorem is about the reward definition on a passively received stream with
per-symbol codes. Whether a real agent can exploit it depends on whether its actions influence WHEN the compressor updates
(stockpiling data before the experiment that reveals the regularity is the natural route). Prior art (digest, prior_art):
slow-learner corollary "not found in print" (weak evidence); Mittal-Gupta 2026 has the fixed-audit telescoping in Lean 4 and
names stream scoring as the non-telescoping case.

## A5. `dark_total_bracket` / `dark_total_unbounded` (S3.5 dark room under cumulative reward) — COMPILED

Attacked sentence (txt lines 194-204): "A vision-based agent that always stays in the dark will experience an extremely
compressible, soon totally predictable history of unchanging visual inputs. ... the data is boring as it does not allow for
further compression progress."
Compiled in `probes/design_adversary_04_darkroom_joke.lean` (exit 0, standard three axioms). Laplace rule-of-succession learner,
frozen-parameter log-loss code `darkCode s t = t * log((s+2)/(s+1))` (nats):
- `darkReward_pos (t) : 0 < darkReward t` — the dark room pays at every step;
- `darkReward_le (t) : darkReward t ≤ 1/(t+3)` — harmonic decay;
- `dark_total (n) : ∑ t<n, darkReward t = log(n+1) - n*log((n+2)/(n+1))`;
- `dark_total_bracket (n) : log(n+1) - 1 ≤ total ≤ log(n+1)`; `dark_total_unbounded (B) : ∃ n, B < total`.
Did the fault dissolve? In magnitude yes: over 3e9 steps the total is under log(3e9+1) < 22 nats (my arithmetic, uncompiled).
As an exact claim ("does not allow for further compression progress") no: boredom is a statement about RATE (→ 0 like 1/t),
not about zero or bounded total. Convention risk: "old compressor on the longer history" is read as the frozen-parameter
plug-in code; a two-part code charging parameter precision changes the constants.

## A6. `strict_steps_add_le` / `nat_code_eventually_constant` vs `laplace_joke_always_funny` (S3.13) — COMPILED

Attacked sentence (txt lines 279-281): "Once a joke is known, however, it is not funny any more, because additional
compression progress is impossible."
Same file, exit 0, standard three axioms:
- integer bits (TRUE half): `strict_steps_add_le (L : ℕ → ℕ) (hL : Antitone L) (n) : #{t < n | L (t+1) < L t} + L n ≤ L 0`;
  `nat_code_eventually_constant : ∃ T, ∀ t ≥ T, L t - L (t+1) = 0`.
- real-valued codes (COUNTER-MODEL): `laplace_joke_always_funny (t) : 0 < lapLoss t - lapLoss (t+1)`;
  `laplace_joke_budget (n)`: total = log 2 - lapLoss n < log 2 (one bit of fun in total, never used up);
  `real_code_progress_tendsto_zero`: antitone + bounded below ⟹ progress → 0 (not = 0).
So the sentence is a theorem for integer code lengths with "known" := "past the last strict step", and false for
probabilistic (real-valued) codes such as the paper's own S4.3 measure. The hidden hypothesis is discreteness plus a
learner fixed point on that datum; "known" in the sense "heard once" does not suffice.

## A7. `insight_reward_eq_mutualInfo` + `subadditive_yet_no_fun` + `fun_without_subadditivity` (S3.12-3.13) — COMPILED

Attacked sentence (txt lines 254-259, 273-279): "the observer's subjective description of the result is shorter than the sum of
the lengths of the descriptions of the parts, due to some previously unnoticed regularity shared by the parts."
Compiled in `probes/design_adversary_05_shannon.lean` (exit 0, standard three axioms), against in-tree `FinDist`, `crossEntropy`,
`mutualInfo`, `skewCoin`:
- `whole_le_parts (d) : crossEntropy d d ≤ crossEntropy d.fst d.fst + crossEntropy d.snd d.snd` — for the observer holding the
  joint, EVERY pair is (weakly) subadditive, so the criterion discriminates nothing;
- `insight_reward_eq_mutualInfo (d) : crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = mutualInfo d`;
- `insight_reward_le_min (d) : ... ≤ min (H d.fst) (H d.snd)` — a combination cannot pay more than its simpler part is long;
- `subadditive_yet_no_fun`: concrete joint `noiseOrBias` with strict subadditivity and no rewarded update (counter-model 1);
- `fun_without_subadditivity`: two independent skew coins, whole = sum of parts exactly, yet uniform → true model is strictly
  rewarded (counter-model 2).
So "shorter than the sum of the parts" is neither sufficient nor necessary for reward. What the sentence needs is its own
qualifier "previously unnoticed": the reward is the TRANSITION from the parts-separately code to the joint code.
Did the fault dissolve? Mostly: the paper's wording contains the qualifier; the two counter-models bite only against the
static reading. Kind: genuine-theorem by reuse (three in-tree lemmas) + two counter-models; label the identity a re-clothing.
Not attempted: the Kolmogorov form (plain K is subadditive only up to a log term; in-tree K is index-valued).

## A8. `noise_bayesSurprise_pos` + `bayes_boring_iff_mutualInfo_zero` + `kl_direction_trap` (S3.5, S4.3) — COMPILED

Attacked sentences: S3.5 as in A3; S4.3 (txt lines 342-347) "The curiosity reward is again proportional to the predictor's
surprise / information gain, this time measured as the Kullback-Leibler distance between the learning predictor's subjective
probability distributions before and after new observations - the relative entropy between its prior and posterior."
Same file, exit 0, standard three axioms:
- `noise_bayesSurprise_pos (o : Bool) : 0 < bayesSurprise noiseOrBias o` — a learner that has not ruled out a biased coin is
  strictly surprised by either outcome, hence by every flip of a truly fair coin;
  `noise_expected_surprise_pos_under_truth` (expectation under the fair coin, not under the learner's mixture);
- `bayesSurprise_prod (p q a) : bayesSurprise (p.prod q) a = 0` (pointwise; the shannon map compiled only the expectation);
- `bayes_boring_iff_mutualInfo_zero (d) : (∀ a, bayesSurprise d a = 0) ↔ mutualInfo d = 0` — no support hypothesis;
- `kl_direction_trap : klDivD (dirac false) (uniformDist Bool) = log 2 ∧ klDivD (uniformDist Bool) (dirac false) < 0` —
  the phrase "between its prior and posterior" does not fix the direction; one direction is one bit, the other is +infinity
  in mathematics and NEGATIVE in the in-tree `klDivD` (x/0 = 0, log 0 = 0).
So "white noise is boring" is true exactly when the learner's own model already treats the stream as uninformative about every
hypothesis it holds; it is a property of the model class, not of the data.
Did the fault dissolve? Partly: S4.2 says "in the long run these signals did not change the adaptive predictor parameters much",
which is the eventual statement. The unqualified S3.5 sentence is the one that fails. "Distance" is a misnomer (in-tree
`klDivD_asymm_witness`, CrossEntropyKL.lean:486).

## A9. `order_observer_free_outside_band` + `order_reverses_inside_band` (S3.8) — COMPILED

Attacked sentence (txt lines 214-221): "Hence any objective theory of what is good art must take the subjective observer as a parameter".
Compiled in `probes/design_adversary_06_observer_band.lean` (exit 0, standard three axioms), against in-tree
`UniversalInterpreter`, `kolmogorovComplexity`, `CanSimulate`, `kolmogorov_simulate_le` (KolmogorovComplexity.lean:159, 176, 345, 356):
- `order_observer_free_outside_band (U₁ U₂) (c₁₂ c₂₁) (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁) (x y) (hx) (hy)
   (hgap : K U₁ x + c₁₂ + c₂₁ < K U₁ y) : K U₂ x < K U₂ y`;
- `order_reverses_inside_band`: concrete `obsA`, `obsB` simulating each other with overhead 1 rank `[0]`, `[1]` oppositely;
- `order_agrees_outside_band_witness`: the first theorem's hypotheses are inhabited on the same pair.
By-product: `obsA_sim_obsB` / `obsB_sim_obsA` is a non-trivial `CanSimulate` pair (the algoinfo map found none in-tree).
So the sentence is right inside the band and for learning dynamics, and over-broad for static beauty between mutually
simulating observers. Units: in-tree K is a program INDEX; the band is in index units.
Did the fault dissolve? Largely: the paper restricts itself to "limited" observers, where no simulation constant is available.

## A10. S2 storage arithmetic — suspected fault DISSOLVED; premise mismatch recorded — COMPILED (arithmetic only)

Attacked sentence (txt lines 80-88): "there is still enough capacity to encode the lifelong sensory input stream with a rate of
roughly 10^5 bits/s".
`probes/design_adversary_07_intree_ties.lean`: `storage_exact : ((10:ℚ)^10 * 10^4 * 6 / 2) / (3 * 10^9) = 10^5` (also compiled by
the idiom, thermo and validation map readers) — the arithmetic is exact. `raw_sensor_stream_exceeds_capacity (rate) (hrate : 10^9 ≤ rate) :
10^4 * capacity ≤ rate * lifetime` — IF the raw sensory stream is ≥ 10^9 bits/s (Zheng and Meister arXiv:2408.10234, an
order-of-magnitude estimate that fails the Measurement rule; lit/empirical.md), "store everything" misses by ≥ 10^4 at sensor level.
Hypothesis-form arithmetic, not a Measurement. Register: provenInHouse (arithmetic) + prose caveat. Not a slate candidate.

## A11. `three_conventions` / `same_predictions_two_rewards` (S2 principle 3 is not behaviourally defined) — COMPILED

Attacked sentence (txt lines 103-108, 60-61): "Monitor the improvements of the adaptive data compressor: whenever it learns to
reduce the number of bits required to encode the historic data, generate an intrinsic reward signal ... the number of saved bits."
Compiled in `probes/design_adversary_08_description.lean` (exit 0, standard three axioms). One learner `ℓ` (ℓ s i = cost of symbol i
under state s), three descriptions that charge the SAME amount `ℓ t t` for every symbol on arrival:
- `frozenView` (state s frozen, re-codes the whole history): lifetime reward = ∑ (ℓ t t - ℓ n t) (`frozenView_total`);
- `adaptiveView` (one fixed program containing the learning rule): lifetime reward = 0 (`adaptiveView_total`);
- `rawExtensionView` (program reproducing the first s symbols, later symbols raw): n*raw - ∑ ℓ t t (`rawExtensionView_total`).
- `views_agree_online`, `three_conventions`, `same_predictions_two_rewards` (13/12 vs 0 on ℓ s i = 1/(s+1), n = 3),
  `perfect_predictor_three_values` (0, 0, n*raw).
So the reward is not a function of what the agent predicts; it depends on where "compressor state" ends and "compressor program"
begins. A hard-wired good online learner earns nothing.
Did the fault dissolve? Partly: the 2010 preprint's wording ("the number of bits needed to specify both the predictor and the
deviations", lit/formal_framework.md:231) selects the frozen two-part view. The SICE text and the 2009 eq. (3)/(5) do not.
The raw-extension view is the least charitable reading; it follows the 2010 "trivial method" remark for halting programs.

## A12 (nit). `equal_temperament_interval_irrational` (S3.9) — COMPILED

Attacked sentence (txt lines 245-248): "frequency ratios of successive notes in twelve tone music often cannot be expressed as
fractions of very small integers."
Same file: `equal_temperament_interval_irrational (k) (hk0 : 0 < k) (hk : k < 12) : Irrational ((2:ℝ) ^ ((k:ℝ)/12))`.
In equal temperament no interval inside the octave is a ratio of integers, for pop tunes as much as for Schoenberg.
Did the fault dissolve? Yes under the charitable reading (approximation to small-integer ratios); literal reading is false.
Register: outOfScope / nit. Not a slate candidate.

## Controls — COMPILED (`probes/design_adversary_09_controls.lean`, exit 0, one unused-simp-arg linter warning)

- `procrastination_dominance_needs_hlearn`: the hypothesis-free version of A4's dominance is FALSE (kernel-checked refutation,
  witness ℓ s _ = if s = 1 then 5 else 0, n = 2: eager 5 > lazy 0). So `hlearn` is load-bearing and the mutant is proved false.
- `forget_relearn_net (a b) (F) (n) (hn : ¬ F n) : total = (a - b) * #{t < n | F t}` — on a GROWING history even signed progress
  is farmable by forgetting: each symbol that arrives while the compressor is in a forgotten state pays (a - b) at relearning.
  (Mittal-Gupta 2026 print the clipped-progress farm on a fixed audit and say stream scoring has "no fixed E to telescope";
  lit/prior_art.md:183. The signed growing-history farm was not found there; weak evidence.)
- Instrument sanity: during this pass files 01, 02, 03, 04, 05, 06, 07 each FAILED (exit 1, error lines) on a wrong proof step
  before being repaired, so a clean exit from this toolchain is not vacuous.

## Dispositions of the main-session seeds (adversary reading)

- s1: confirmed and sharpened (A4): exact gap, load-bearing hypothesis, discount threshold, forgetting farm, expected form
  (`expected_lifetime_reward_eq_cumulative_redundancy`, file 07).
- s2: half right. One-part ⟹ n bits on every stream (A3). Two-part alone does NOT give "bounded by a constant": the bound also
  needs marginal cost ≤ 1 bit per new bit (`noise_bounded_under_valid_codes`), else `sandbagging_unbounded` applies.
- s3: true for ℕ-valued code lengths on a FIXED datum (A6); false as "exactly zero eventually" for real-valued codes; and it
  does not transfer to the growing history (A5: the dark room pays at every step for ever, total ~ log n).
- s5: correct but conditional on the learner's model class; a learner with a non-noise hypothesis alive is surprised by noise (A8).
- s6: needs a discrete hypothesis space (Lindley's Gaussian example grows without limit; lit/prior_art.md). Not re-proved here.
- s8/s9: s8 is over-broad between mutually simulating observers (A9). s9 not pursued.
- s10: confirmed with the caveat that "proportional" admits a negative constant; the 2010 text adopts it (A1).
- s11: subadditivity is generic and neither sufficient nor necessary (A7); "known joke" is a fixed-point statement (A6).
- s14: arithmetic exact; sensor-rate mismatch is hypothesis-level only (A10).
- s4, s7, s12, s13, s15, s16: not this lens; not checked here.

## Faults hunted that dissolved

- S2 storage arithmetic: exact.
- S3.6 "bored by things that are currently incompressible but will apparently remain so": hedged by "apparently"; no false claim.
- S3.6 "bored by things that already are compressible": means already compressed by the current compressor; fine as a rate
  statement (but see A5 for the exact claim).
- S2.1 "curiosity may actually be harmful": the paper states its own assumption openly; nothing to refute. A4 shows the tension
  is internal (reward = regret), which is stronger than an external counter-example.
- S3.2 "could be called self-aware or conscious": stipulative wording; not attackable as false. See awareness map K4.
- S1 "no general way of finding the shortest program": true and cited; the in-tree `K_not_computable` is not that theorem
  (algoinfo map), which is a tree issue, not a paper fault.

## Not checked

- Whether Schmidhuber's 1991-2007 reports or the PowerPlay papers discuss deferral, sandbagging or description-dependence.
- The (1/2) log n lifetime reward of the Laplace learner on a balanced binary stream (hand estimate only; uncompiled).
- A bit-unit counting floor for A3 (uncompiled sketch).
- Any Kolmogorov-complexity form of A7.
- No tracked file was edited; no build, commit, emit or make target was run.

DONE

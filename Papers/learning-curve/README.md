# The Steepness of the Learning Curve, Compiled

**Status:** V1.0 · 2026-10-05 · session 917 · LIVE (deployed and read back 2026-10-05)
**Slug / URL:** `/learning-curve` → physproof.thisness.us/learning-curve
**Source essay:** J. Schmidhuber, *Simple Algorithmic Theory of Subjective Beauty,
Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science,
Music, Jokes*, Journal of the Society of Instrument and Control Engineers (計測と制御)
48(1):21–32 (2009), doi:10.11499/sicejl.48.21
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`)

The fifteenth companion paper.

## Thesis

The owner asked how Schmidhuber's 2009 essay should enter this library and which new
proofs it yields. The essay's three theses are:

1. beauty is tied to the bit count under the observer's current compressor, and
   interestingness is its first derivative;
2. the reward for improvement is proportional to the compression progress, "the
   number of saved bits";
3. curiosity is a reinforcement learner that maximises the expected future
   progress, "the steepness of the learning curve".

**Method.** Sixteen candidate theorems were stated against the tree and
kernel-checked. A mathematical skeptic, a fidelity skeptic and a completeness critic
then attacked each one. No Lean statement in the sixteen candidates was found false.
The skeptics graded **3 sound · 5 sound but trivial · 8 mixed**, and we report that
ratio as a finding. Four further candidates, added by the critic after the skeptics
had reported, met no skeptic and were reviewed adversarially only at landing.

**What the register says.** It sorts fifty checkable claims into ten verdicts:
**4 provenInHouse · 1 correctedInHouse · 6 definitionalReading · 17 scopeBoundary ·
1 citedTheorem · 0 empiricallyAnchored · 0 selfMeasured · 1 permanentGap ·
3 notFormalized · 17 outOfScope** as of session 918 (the V1.0 paper prints the
session-917 counts, 16 scopeBoundary and 4 notFormalized; s918 proved row 39's reading
and moved it, and the paper carries a post-publication note). The counts are checked by `schmidhuber_claims_audit`
(`decide`), in the register module, which lands with this paper. The classifier is a tautology of construction, and the paper discloses
this in §3. Nothing in it is new mathematics.

- **One family with content** (`KolmogorovUncomputable.lean`). Programs are code
  indices in Mathlib's `Nat.Partrec.Code` numbering. This numbering is not shown to be
  additively optimal, so `Kc` is the least-index complexity of one numbering.
  - The least index `Kc` is not computable (`Kc_not_computable`, from
    `no_computable_unbounded_lower_bound`).
  - No computable finder comes within any fixed number of bits of it
    (`no_computable_finder_up_to_additive_bits`).
  - The fuel-bounded search approaches it from above with no computable stopping rule
    (`no_computable_boredom_time_any_observer`, `permanent_not_re`).
  - Charging the bits of the fuel makes the minimum computable
    (`min_fuelCost_computable`, `KT_isLeast`).
  - All of this is textbook and new to this tree. We claim neither the first
    formalisation nor the first in Lean: HOL4 and Coq formalisations are reported, and
    a Lean 4 package on Reservoir advertises such results (statements not compared).
- **A Bayesian layer that is textbook** (`BayesMixture.lean`, `CuriosityRewards.lean`;
  Lindley 1956; Bellemare et al. 2016).
  - The expected S4.3 reward is a mutual information, and it is zero exactly when the
    live hypotheses agree (`boring_iff_live_hypotheses_agree`).
  - S2.1's "a better explanation of the past can only help to better predict the
    future" holds in the learner's own prior expectation
    (`expected_logLoss_saving_bounds`). It can fail under a fixed true hypothesis
    inside the prior's support (one kernel-checked counter-model,
    `saving_negative_under_truth`).
  - A retold deterministic joke pays exactly zero (`known_joke_not_funny`), and one
    noisy witness does not (`retold_noisy_still_informative`).
  - On one finite mixture, error-type and improvement-type rewards rank a noise
    channel and an informative channel in opposite orders
    (`expected_surprisal_and_expected_infoGain_rank_oppositely`, an existential; the
    register bridge `error_vs_improvement` writes both channels into its type).
- **Bookkeeping, labelled so** (`CompressionProgress.lean`, `PrequentialProgress.lean`,
  `BayesLearnerProgress.lean`).
  - The reward ledger is `Finset.sum_range_sub`.
  - Undiscounted summed reward favours deferring learning (`procrastination_gap`), but
    every discount below one reverses that (`discount_reverses_for_every_gamma`).
  - For per-symbol codes, progress is exact from symbol counts
    (`stepReward_eq_sum_counts`).
  - The dark room is a table of three conventions: a harmonic rate, zero in whole bits
    from step 4, and a loss once the counter is charged.
  - The Bayes learner's summed reward can be unbounded off its class: one instance,
    two coins and the alternating string (`alt_total_reward_unbounded`). The in-class
    *expected* budget, open at publication (decision `s917-inclass-expected-bayes-budget`),
    was proved in s918 (`expected_total_reward_le_card`: at most log(1/w θ) + (A − 1)
    at every horizon; textbook and loose).
- **Self-applied** (`ShortGapDetector.lean`). The gap verdict is a two-byte predicate
  of the unary encoding. A 19-instruction program decides it on encodings from fuel 19
  on (`it_from_bit_tiny_fuel_sharp`). The encoding does the work, and no minimality
  is claimed. The public "102-character" text is unchanged.
- **The one correction**: the 2009 sign of beauty ("proportional to the number of
  bits"). The author had already repaired it in 2010 ("the negative number of bits")
  (`repaired_sign_interest_nonneg_iff`).
- **Why the headlines deflated.** The exciting readings each leaned on a convention
  that the candidates' designers had left implicit: real-valued or whole-bit lengths, a
  charged or a free model, discounted or undiscounted reward. For model charging and
  discounting, the essay's own sources had already fixed the convention.
- **Not formalised.** The third thesis, curiosity as an agent that chooses actions, is
  formalised nowhere. Every formalisable sentence describes a passive observer. Whether
  to build an acting-agent layer is open decision `s917-curiosity-agent-thesis`, filed
  with this paper.
- **Empirical status.** This is prose only, and no `Measurement` was typed: apart from
  the NIPS 2005 proceedings PDF, whose printed figures do not meet the `Measurement`
  form, no study was read in its version of record. The evidence supports Bayesian surprise and
  gaze. "Reward vanishes once learning stops" is contested.
- **Found on the way.**
  - Grafted citation records in four modules were repaired (`59f70646a`). The two
    published module pages that render them still show the old records until the
    papers pipeline is re-run.
  - The in-tree Mercury Measurement (`mercury_perihelion_residual`, 42.9799 ± 0.0009
    ″/cy) turns out to be the computed gravitoelectric term of Park et al. 2017
    Table 3, in a PPN-fitted ephemeris. It is not a measured residual. Its
    descriptive repair lands with this paper, with no statement or name changed.

## Lean anchors

| File | Content |
|------|---------|
| `Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean` | least-index complexity, no computable finder, approximation from above, fuel-charged cost |
| `Foundations/InformationTheory/BayesMixture.lean` | mixture, posterior, information gain; Lindley's identity and zero condition |
| `Foundations/InformationTheory/CuriosityRewards.lean` | past-helps-future in two expectations, finite budget, known joke, signal ladder, two-channel ranking |
| `Foundations/InformationTheory/CompressionProgress.lean` | the reward ledger, schedules, discount reversal, sign of beauty |
| `Foundations/InformationTheory/PrequentialProgress.lean` | per-symbol reward, progress from counts, ML divergence, dark-room table |
| `Foundations/InformationTheory/BayesLearnerProgress.lean` | Bayes learner's summed reward, bounds, off-class unboundedness |
| `Foundations/ItFromBit/ShortGapDetector.lean` | two-byte law, 19-instruction detector, off-image control |
| `Foundations/Metatheory/SchmidhuberCompiled.lean` | 50 claims, 10 verdicts, 27 bridges by reuse, audit by `decide` (lands with this paper) |

The seven theorem modules come to 8,879 lines and 341 theorem or lemma declarations
(one of them private). They have no `sorry`
and no axiom, every theorem is guarded by `assert_no_sorry` and `assert_pure_kernel`,
and there is no `native_decide`. They landed in commits `58ea7ba6b`, `b2f27ced6` and
`847b3168f`. None of their declarations was ever a `sorry`, so no public count moves.

## Figures

The paper has five hand-authored inline SVG figures and no `figures/` directory. Each
figure is labelled with its tier:

1. the scoping pipeline and the skeptics' grades (ILLUSTRATION);
2. the fifty-claim sort (KERNEL-CHECKED counts);
3. the least index from above and the fuel-charged cost (ILLUSTRATION);
4. two channels with opposite rankings (KERNEL-CHECKED orderings);
5. the dark room under three conventions (KERNEL-CHECKED bounds and signs).

In figures 4 and 5, values that are our arithmetic rather than a theorem are marked as
such.

## Reproduction

```
bash scripts/lake-build.sh PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable
bash scripts/lake-build.sh PhysProof.Foundations.InformationTheory.BayesLearnerProgress
bash scripts/lake-build.sh PhysProof.Foundations.ItFromBit.ShortGapDetector
bash scripts/lake-build.sh PhysProof.Foundations.Metatheory.SchmidhuberCompiled
node scripts/bundle-learning-curve-paper.js   # writes dashboard/src/assets/learning-curve-paper.js
```

The bundler mirrors `scripts/bundle-extractable-fraction-paper.js`; only the source
directory and the export identifier differ. The register module must land before
deploy, because five names the paper cites exist only there.

The scoping evidence is in `META/schmidhuber-scope-2026-10-04/`: every probe with its
compiler output, plus the skeptic, fidelity and critic reports. Read `README.md`
there first, then `verdicts/critic.md`.

## What this paper does not claim

- No new mathematics and no priority. Uncomputability of Kolmogorov complexity is
  machine-checked elsewhere, and fixed-data telescoping of compression progress was
  mechanised in Lean 4 by Mittal and Gupta (2026), per their paper (their Lean source
  was not inspected).
- No claim that `Kc` is Kolmogorov complexity up to a constant, and no claim that fuel
  is running time.
- No claim that the essay is wrong beyond one sign wording, which its author had
  already fixed. Scope boundaries are not read as faults.
- No claim that the third thesis is false or unformalisable, only that no module
  states it.
- No claim about human beauty, music, humour, attention, art or science. No human
  study is a `Measurement`.
- No claim that the learner's own Bayesian expectation describes the world.
- No minimal gap detector and no description-length claim.
- No meaning claimed for the classifier: it is a tautology of construction.

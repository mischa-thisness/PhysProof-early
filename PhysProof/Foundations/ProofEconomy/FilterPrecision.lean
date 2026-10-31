/- @dashboard
id: filter_precision
label: Filter Precision (verification, reporting, curation)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy: proof_pipeline
witness_level: intended
domain: metamathematics
desc: One Bayes-precision identity read three ways, from Terence Tao's Math 2.0 lecture (Caltech, 2026-10-09), his AI-views summary page, and his 2026-08-27 Mastodon thread. A filter that accepts good items with probability c and bad items with probability ε, applied to a stream whose good fraction is p, accepts a fraction acceptRate = p·c + (1−p)·ε of the attempts and passes a stream of precision p·c / (p·c + (1−p)·ε). Read as VERIFICATION: a sound filter (ε = 0, c > 0) makes the accepted stream all good for every p > 0; for a base rate strictly between 0 and 1, a filter raises precision iff it discriminates (ε < c), lowers it iff it anti-discriminates (c < ε, when it accepts anything), and an undiscriminating one that accepts anything (c = ε ≠ 0) returns exactly p; retrying against a sound and complete verifier (c = 1) drives success to one and beats p from the second attempt on, a sound verifier of completeness c in (0, 1] still drives success to one (the comparison with p can then fail at small k), and one undiscriminating acceptance step at a nonzero rate stays at p. That is one mechanism (verifiability at use time, generator held fixed) for one of the three task features slide 7 names, not slide 6's training-and-investment account. Read as REPORTING (slide 10, "Reporting bias", and slide 11): success-only reporting returns the rate one for every nonzero true rate, so the reported share carries no information about the rate; for a true rate strictly between 0 and 1, the reported rate equals the true rate iff failures are reported in full; any known nonzero failure-reporting rate leaves the true rate recoverable. That is the negative-results half of slide 11's call. For its resource-consumption half, read as the number of independent attempts k against a sound verifier (the argument of searchSuccess being the per-attempt verified-success probability p·c), a success rate reported without k does not rank generators: for any budget k and any per-attempt rate p' < 1, a generator with any per-attempt rate p in (0, 1] succeeds more often at some budget k'; with k ≠ 0 known, the success rate determines p·c on (−∞, 1]. Read as CURATION (Tao's 2026-08-27 Simpson's-paradox toy model): Tao's own made-up numbers invert the well-written to poorly-written ratio from 9 to 1/9, so in this per-item model, which has no volume or capacity term, a journal's admissible false-pass rate becomes exactly 81 times smaller if its output precision is to stay fixed. The headline observation is elementary (x/x = 1): the property that makes a verifier useful is the property that erases the generator's base rate from its output's precision. The base rate survives in the acceptance rate per attempt (injective in p iff c ≠ ε), which can be read only against the number of attempts.
relevance: The AI-views summary page calls verification "the load-bearing idea across all of Tao's writing" (the page's own drafted wording) and, later in the same part under "Measure it honestly", calls for honest measurement and flags the reporting bias against negative results; slide 11 of the lecture asks that assessments "fully report key statistics such as resource consumption and negative results"; slide 10 is the reporting-bias slide (a survivorship-bias diagram above a caption) and slide 20 the stage-3-trial thought experiment. Writing the filter down shows the two demands are one formula pointed at two different questions, and turns the signal-to-noise part of the Simpson's-paradox thread into an exact per-item curation requirement.
diffRationale: One precision identity and five auxiliary definitions (acceptRate, the identity's denominator; reportedRate := precision p 1 q, its c = 1 case; and the standalone searchSuccess, share, snr), read three ways; proofs by field arithmetic (div_self, lt_div_iff₀, div_lt_iff₀, le_div_iff₀, mul_eq_zero), a limit through Tendsto.div, the geometric limit tendsto_pow_atTop_nhds_zero_of_lt_one (with an eventually-exists step for the compute comparison), and pow_left_inj₀ for recovering the per-attempt rate. Zero sorrys, zero axioms. Elementary by design: the content is the modelling and the identification of three readings, not the difficulty.
ref: Tao, "Math 2.0", AIM Public Lecture Series, Caltech, 2026-10-09 (slides 4, 6–7, 10–11, 18–20); Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, updated 2026-10-09; Tao, Mastodon thread on a variant of Simpson's paradox, 2026-08-27
url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Terence Tao on AI (living summary) | https://teorth.github.io/tao-web/ai-views.html | paper
  - Tao, a variant of Simpson's paradox (Mastodon, 2026-08-27) | https://mathstodon.xyz/@tao/117169038028698262 | paper
  - Proof Indigestion, Compiled (the ICM 2026 companion) | https://physproof.thisness.us/proof-indigestion | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
Terence Tao's AI-views summary page is an AI-drafted summary that he reviewed.
One of its section headings is "Verification is the filter that makes an
unreliable tool useful", and the page calls this "the load-bearing idea across
all of Tao's writing" (the page's own wording): an unreliable generator becomes
useful once a reliable verifier filters its output. Later in the same part,
under "Measure it honestly", the page asks for honest measurement of AI
capability and flags the reporting bias against negative results. Slide 11 of
his Caltech "Math 2.0" lecture asks that assessments "fully report key
statistics such as resource consumption and negative results". Slide 10,
titled "Reporting bias", sets the familiar survivorship-bias diagram (an
aircraft marked with the hits on the planes that returned) above the caption
"Wow, all the math problems I am seeing on social media are being solved by
AI!". This module observes that the two demands are one formula pointed at two
different questions.

A filter accepts a good item with probability c and a bad one with probability
ε. Applied to a stream whose good fraction is p, it accepts a fraction
p·c + (1−p)·ε of the attempts (`acceptRate`), and the accepted stream has
precision p·c / (p·c + (1−p)·ε). Six facts carry everything.

(1) A SOUND filter (ε = 0, c > 0) passes only good items, so its output
precision is 1 for EVERY p > 0 (`precision_sound`). That is why verification
makes an unreliable prover useful.

(2) The same fact, read the other way: the PRECISION of a sound filter's output
carries no information about p (`sound_filter_erases_base_rate`). Success-only
reporting is a sound filter (successes always reported, failures never), so the
reported success rate is 1 whatever the nonzero true rate is
(`success_only_reporting_uninformative`). The property that makes the filter
useful for consuming output is the property that makes the output's
composition useless for measuring the generator. The base rate is not erased
from everything: it survives in the acceptance rate per attempt, p·c, which
determines p once c is known (`sound_acceptRate_injective`; in general the
acceptance rate determines p iff c ≠ ε, `acceptRate_injective_iff`). A rate per
attempt can be read only against the number of attempts. So measuring
capability needs the denominator (the attempts, the failures, the compute), or
at least a known nonzero failure-reporting rate (`reportedRate_injOn`).

(3) For 0 < p < 1, a filter improves on the base rate iff it discriminates,
ε < c (`base_lt_precision_iff`); an undiscriminating filter that accepts
anything (c = ε ≠ 0) returns exactly the base rate
(`precision_uninformative`); and a filter that accepts
anything at all makes the stream worse iff it anti-discriminates, c < ε
(`precision_lt_base_iff`). A self-check whose acceptance of its own output does
not depend on whether the output is right is the c = ε case: it adds nothing
while appearing to be a check. A self-check that passes its own wrong output
more readily than its right output (c < ε; one modelling reading of
sycophancy) makes the accepted stream worse than the input. Together these make
one reading precise of Tao's caution, as the summary page quotes it: "Relying
on these tools to compensate for their own mistakes is quite risky and can
amplify the weaknesses of such tools, such as hallucination, sycophancy, or
lack of grounding." Whether real self-checks have c = ε or c < ε is an
empirical premise this module does not establish. Errors that compound over
repeated rounds of self-correction are outside this one-shot model.

(4) Precision collapses as good items become rare under any filter with fixed
ε > 0 (`precision_tendsto_zero_of_rare`). Slide 20 imagines an AI prompted to
"find a cure for cancer that passes a stage 3 clinical trial", and asks whether
the AI's solution could be "misaligned by exploiting a weakness in the trial
process". This limit makes one non-adversarial ingredient of that worry
precise. IF genuine cures are rare among the candidates a search draws from,
then almost everything that passes a trial with a fixed nonzero false-pass rate
is a non-cure that got through the trial's imperfection. That rarity is OUR
premise: the slide asks a question about one cocktail and states no base rate.
The slide's sharper worry, an AI optimising against the trial it was told to
pass, breaks this model's assumption that acceptance depends only on the class
(good or bad). It would show up here at best as a larger effective ε, and this
limit holds ε fixed. For proxy optimisation see `goodhart_decoupling`
(Goodhart.lean).

(5) Retrying against a verifier. `searchSuccess p k = 1 − (1−p)^k` is the
probability that at least one of k independent attempts is good. It is the
success probability of "retry until verified" only for a verifier that is
sound AND complete (c = 1). With completeness c it is `searchSuccess (p·c) k`,
which still tends to one for any c > 0 (`searchSuccess_incomplete_tendsto_one`)
but can trail the base rate at small k (p = 1/2, c = 1/4, k = 2 gives 15/64).
`jagged_capability` pairs the c = 1 case with one undiscriminating acceptance
step at a nonzero rate, which returns exactly p; no k-attempt selection is
modelled. Slide 7
contrasts mathematics with tasks "which are subjective, dependent on real world
interactions, or for which data is scarce". Slide 6 explains mathematics' lead
by its objective verifiability, digitizability and high-quality data making
problem solving "particularly amenable to the machine learning techniques that
power modern AI", and by frontier labs having "prioritized" it. In that account
the generator's capability itself differs between tasks. The theorem holds the
generator fixed and models one complementary mechanism, verifiability used at
inference time, for the first of slide 7's three features only. It does not
model training, investment, real-world interaction or data scarcity. Slide 7
also says the jaggedness holds "both within mathematics, and more broadly".
Verifiability itself varies within mathematics: slide 4 calls proofs
"objectively verifiable" but adds that mathematicians "may disagree on what
types of mathematics are interesting or fruitful", and slides 18 and 19 label
aligned applied math solutions "(requires subjective judgement)". Every
proof-finding task falls on the verifier side of the theorem's contrast, so
that contrast does not separate one proof-finding task from another, and
`jagged_capability` does not explain jaggedness within mathematics. The
module's wider model has two parameters that could vary between proof-finding
tasks, and `jagged_capability` holds both fixed. One is the base rate p. The
other is the verifier's
completeness c: slide 4 makes mechanical checking conditional, possible "if
they are written in an appropriate proof assistant language", and at finite k
the success probability `searchSuccess (p·c) k` depends on c (p = 1/2, k = 2:
3/4 at c = 1, 15/64 at c = 1/4). Whether real proof-finding tasks differ in
these ways is an empirical question this module does not settle. Tasks within
mathematics that need subjective judgement are a separate case; the model
reaches them only through the same reading as slide 7's first feature, as
tasks without a sound verifier.

(6) Compute, the other statistic slide 11 names. `reportedRate_eq_iff_full`
formalizes the negative-results half of slide 11's call. One formal reading of
its resource-consumption half takes compute to be the number k of independent
attempts against a sound verifier, with `searchSuccess`'s argument the
per-attempt verified-success probability (p·c for completeness c). In that
reading a success rate reported without k does not rank generators: for any
budget k and any per-attempt rate p' < 1, a generator with any per-attempt
rate p in (0, 1] succeeds more often at some budget k'
(`more_compute_beats_better`); applied with the roles swapped as well, it lets
either of two generators with rates in (0, 1) report the higher success rate.
With k ≠ 0 known, the success rate determines
the per-attempt rate on (−∞, 1] (`searchSuccess_injOn`); that rate is p·c, so
p itself only once c is known. Dollars per problem are not attempts, so this
reading applies to a cost figure only where more spending buys more
independent verified attempts. The summary page says capability "spans orders
of magnitude depending on compute, assistance, and how results are reported"
(the page's paraphrase, not Tao's words); this reading touches only the compute
strand of that sentence, and proves nothing about orders of magnitude.

The Simpson's-paradox toy model of 2026-08-27 ("a variant of Simpson's
paradox", Tao's wording) slots into the same identity. Tao's own numbers ("all
numbers here are made up to simplify the exposition"; later "artificial and
exaggerated") move a field from 90 well-written solutions in 100 to 500 in
5000. Each count rises; the well-written share falls from 9/10 to 1/10, and the
well-written to poorly-written ratio inverts exactly, 9 to 1/9
(`tao_toy_snr_inverts`). A journal that accepts every well-written paper and
false-passes a fraction ε of the rest delivers precision at least π iff
ε ≤ snr·(1−π)/π (`curation_requirement`). Within this model, keeping the
journal's output precision fixed therefore requires the largest admissible
false-pass rate to become exactly 81 times smaller (`tao_toy_curation_81`),
and meeting that threshold is both necessary and sufficient for the old
precision. The model is per-item: precision depends only
on W/T and ε, with no volume, throughput or reviewing-capacity term. Tao's
stated failure mode is that "traditional peer-review journals would become
overwhelmed and unable to fully convert this stream of results into the type of
high-quality curated content that they would have been able to do in the
past". That involves load as well as ratio (his totals rise from 100 to 5000),
and the load part is a capacity constraint this filter does not represent; the
in-tree capacity models are `Net.saturation` (Pipeline.lean) and
`dilution_iff_triage_binding` (RedBlueTeam.lean). So the 81-fold figure is a
necessary condition on discrimination, not a sufficient condition for a journal
to recover the curated stream. Tao himself says increased filtering "may help
somewhat". The "paradox" rests on an iff (`share_lt_iff`): a share
falls exactly when the total is multiplied by a larger factor than the count;
the paradox is the case where both grow and the total grows faster.

Everything here is elementary. The modelling choices are named in the module
docstring: two classes (good/bad); acceptance probabilities that depend on
nothing but the class, so a generator that adapts to the filter is not
represented; one-shot filtering, with no repeated rounds of self-correction;
independent attempts, with `searchSuccess p` as retry-until-verified only for a
complete verifier; no volume or capacity term for curators; and an
illustrative curator.
-/

/- PLAIN
Picture a sieve under a firehose of answers, most of them wrong. If the sieve only ever lets right answers through, what comes out is all right answers, which is what makes an unreliable answer-machine useful. But look at the same sieve from the other side: since what comes out is all right answers no matter how good the machine is, the share of right answers coming out tells you nothing about how good the machine is. A news feed that only shows successes is that sieve. What still carries the machine's hit rate is how much comes out for each answer that went in, and you can read that only if you count everything that went in, failures included. A sieve that can't tell right from wrong (it lets both through at the same rate, and does let some through) changes nothing at all; one that lets wrong answers through more easily than right ones makes things worse; and when right answers become very rare, even a good-but-imperfect sieve lets through mostly wrong ones.
confidence: 84
breaks: the sieve treats every answer as simply right or wrong, every pass as independent, and the sieve's leniency as fixed; real verification has partial credit, correlated failures, generators that learn to slip past a particular check, verifiers built by the people being checked, and journals that are swamped by volume as well as diluted by noise, none of which this two-class, per-item model represents.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 10 L 70 10" stroke="var(--text2)"/>
  <circle cx="18" cy="18" r="2.4" stroke="var(--red)"/>
  <circle cx="30" cy="16" r="2.4" stroke="var(--red)"/>
  <circle cx="42" cy="19" r="2.4" stroke="var(--green)"/>
  <circle cx="54" cy="16" r="2.4" stroke="var(--red)"/>
  <circle cx="64" cy="19" r="2.4" stroke="var(--red)"/>
  <path d="M12 28 L 68 28 L 52 44 L 28 44 Z" stroke="var(--text2)"/>
  <path d="M24 34 L 56 34" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <path d="M40 44 L 40 56" stroke="var(--green)"/>
  <circle cx="40" cy="62" r="2.6" stroke="var(--green)"/>
  <path d="M14 70 L 66 70" stroke="var(--amber)" stroke-dasharray="3 3"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "Slide 4: proofs are 'objectively verifiable', though mathematicians 'may disagree on what types of mathematics are interesting or fruitful'; proofs can be checked mechanically 'if they are written in an appropriate proof assistant language'. Slide 6: verifiability, digitizability and data made problem solving 'particularly amenable to the machine learning techniques that power modern AI', and frontier labs 'prioritized' it. Slide 7: given 'sufficient compute and access to frontier AI models', 'one can now obtain solutions to many open problems that were previously thought difficult', 'in stark contrast to current AI performance on tasks which are subjective, dependent on real world interactions, or for which data is scarce'; AI performance is 'thus extremely jagged', and this holds 'both within mathematics, and more broadly'. Slide 10, 'Reporting bias': a survivorship-bias diagram (an aircraft marked with the hits on returning planes) above the caption 'Wow, all the math problems I am seeing on social media are being solved by AI!'. Slide 11: assessments that 'fully report key statistics such as resource consumption and negative results' are 'urgently needed' (here the negative-results half is reportedRate_eq_iff_full; the resource-consumption half, read as the attempt budget against a sound verifier, is more_compute_beats_better and searchSuccess_injOn). Slides 18 and 19: aligned applied math solutions are labelled '(requires subjective judgement)', pure math solutions '(objectively verifiable)'. Slide 20: the stage-3-trial thought experiment, which asks whether the AI's solution could be 'misaligned by exploiting a weakness in the trial process'."

PAPER: Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, last updated 2026-10-09
  url: https://teorth.github.io/tao-web/ai-views.html
  "Part III, the section 'Verification is the filter that makes an unreliable tool useful' and, later in the same part, the section 'Measure it honestly'. The page is an AI-drafted summary reviewed by Tao. Of the page's text, only what it puts in quotation marks is Tao's own wording, and only that is attributed to Tao here. Slide and post quotations are Tao's directly. The section titles and the phrase 'the load-bearing idea across all of Tao's writing' (quoted in the relevance field and the NARRATIVE) are the page's own drafted wording. The sentence of Tao's this module quotes, in full: 'Relying on these tools to compensate for their own mistakes is quite risky and can amplify the weaknesses of such tools, such as hallucination, sycophancy, or lack of grounding.'"

PAPER: Tao, Mastodon thread on a variant of Simpson's paradox (2026-08-27, four posts)
  url: https://mathstodon.xyz/@tao/117169038028698262
  "The toy model: 100 solutions and 90 publication-quality writeups before; 5000 and 500 after. Tao: 'all numbers here are made up to simplify the exposition' (post 1/4) and 'These numbers were artificial and exaggerated' (post 3/4). They are recorded here as the toy model's constants, never as Measurements. Post 3/4 names the failure mode, journals that 'would become overwhelmed and unable to fully convert this stream of results into the type of high-quality curated content that they would have been able to do in the past'; post 4/4 says increased filtering 'may help somewhat'. The model here has no volume or capacity term and represents only the signal-to-noise strand."

PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "The second batch of First Proof, the project slide 11 cites as 'one effort in this direction' (the slide names no batch). Recorded in PhysProof/Validation/ProofEconomyTest.lean. It reports the problems no system solved alongside those solved, and per-submission compute costs, so it is an instance of full-denominator reporting, the regime in which this module's observed rate equals the true rate (reportedRate_eq_iff_full). Full reporting is sufficient, not necessary, for recovering the rate: a known nonzero failure-reporting rate also recovers it (reportedRate_injOn). Its per-submission compute costs are the resource statistic slide 11 also asks for; the recorded costs run from 8 to 951 USD per submission, and firstProof_cost_spread_two_orders (PhysProof/Validation/ProofEconomyTest.lean) checks that the dearest is at least 100 times the cheapest. Those are dollars across systems and problems, not the attempt count k of searchSuccess for one generator, so more_compute_beats_better bears on them only where more spending buys more independent verified attempts."
-/

import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.FilterPrecision

One identity, three readings, from Terence Tao's *Math 2.0* lecture
(Caltech, 2026-10-09), his AI-views summary page, and his 2026-08-27 thread on
a variant of Simpson's paradox. Companion paper: *Math 2.0, Compiled*
(`Papers/math-2-0/`, V1.0, `/math-2-0`).

## The identity

`precision p c ε = p·c / (p·c + (1−p)·ε)`: the good fraction of what a filter
accepts, when the stream's good fraction is `p`, the filter accepts a good
item with probability `c` and a bad one with probability `ε`. The denominator
is `acceptRate p c ε`, the fraction of attempts the filter accepts.

## Main results

| Theorem | Reading |
|---|---|
| `precision_sound` | a sound filter's output is all good, for every `p > 0` |
| `sound_filter_erases_base_rate` | …so its output PRECISION carries no information about `p` |
| `acceptRate_injective_iff`, `sound_acceptRate_injective` | the base rate survives in the acceptance rate per attempt iff `c ≠ ε` (read against the attempt count) |
| `base_lt_precision_iff` | for `0 < p < 1`, a filter beats the base rate iff it discriminates (`ε < c`) |
| `precision_lt_base_iff` | for `0 < p < 1` and `c + ε > 0`, a filter falls below the base rate iff it anti-discriminates (`c < ε`) |
| `precision_uninformative` | an undiscriminating filter that accepts anything (`c = ε ≠ 0`) returns exactly the base rate |
| `precision_tendsto_zero_of_rare` | with `ε > 0` fixed, precision → 0 as good items become rare |
| `precision_ge_iff` | the false-pass rate needed for target precision `π` |
| `searchSuccess_tendsto_one`, `base_lt_searchSuccess` | retries against a sound, complete verifier: success → 1, and beats `p` for `k ≥ 2` |
| `searchSuccess_incomplete_tendsto_one` | with completeness `c ∈ (0, 1]`, success still → 1 (the `k ≥ 2` comparison with `p` can fail) |
| `jagged_capability` | the sound, complete case paired with one undiscriminating acceptance step at a nonzero rate (precision exactly `p`) |
| `success_only_reporting_uninformative` | success-only reporting reads 1 for every nonzero true rate |
| `reportedRate_eq_iff_full` | for `0 < p < 1`, the reported rate is the true rate iff failures are reported in full (slide 11's negative-results half) |
| `reportedRate_injOn` | any known nonzero failure-reporting rate leaves the true rate recoverable |
| `more_compute_beats_better` | compute read as the attempt count: without its budget a success rate does not rank generators (one reading of slide 11's resource-consumption half) |
| `searchSuccess_injOn` | with the budget `k ≠ 0` known, the success rate determines the per-attempt verified rate (`p·c`, so `p` once `c` is known) |
| `share_lt_iff` | a share falls ⇔ the total is multiplied by a larger factor than the count |
| `tao_toy_snr_inverts`, `tao_toy_curation_81` | Tao's toy numbers: 9 → 1/9; the per-item false-pass threshold becomes 81× smaller |

## Modelling choices, named

Two classes (good/bad). Acceptance probabilities that depend on nothing but the
class, so a generator that adapts to the filter (exploits it) is not
represented. One-shot filtering, with no repeated rounds of self-correction.
Independent attempts in `searchSuccess`, whose argument is the per-attempt
probability of a VERIFIED good attempt: `searchSuccess p` is retry-until-verified
only for a sound and complete verifier (`c = 1`), and `searchSuccess (p * c)`
for completeness `c`. No volume, throughput or capacity term for curators:
precision depends only on `W / T` and `ε`. The curator in
`tao_toy_light_curation` (false-pass rate one half) is OUR illustration, not
Tao's; his numbers are the four constants `90, 100, 500, 5000`, which he calls
"artificial and exaggerated". No number in this file measures anything.
-/

namespace PhysProof.ProofEconomy

open Filter Topology

/-! ## The identity -/

/-- **Filter precision.** The good fraction of the accepted stream, when the
    input's good fraction is `p`, good items are accepted with probability `c`
    (completeness) and bad ones with probability `ε` (false-pass rate). -/
noncomputable def precision (p c ε : ℝ) : ℝ := p * c / (p * c + (1 - p) * ε)

/-- **Acceptance rate per attempt.** The fraction of attempts a filter accepts,
    when the input's good fraction is `p`, good items are accepted with
    probability `c` and bad ones with probability `ε`. It is the denominator of
    `precision`. Reading it needs the number of attempts, not only what was
    accepted. -/
noncomputable def acceptRate (p c ε : ℝ) : ℝ := p * c + (1 - p) * ε

/-- `precision` is the good part of the acceptance rate over the whole of it. -/
theorem precision_eq_div_acceptRate (p c ε : ℝ) :
    precision p c ε = p * c / acceptRate p c ε := rfl

/-- **A sound filter's output is all good.** With no false passes, the accepted
    stream has precision one, whatever the base rate `p > 0`. This is the sense
    in which verification makes an unreliable generator useful. -/
theorem precision_sound {p c : ℝ} (hp : 0 < p) (hc : 0 < c) : precision p c 0 = 1 := by
  unfold precision
  rw [mul_zero, add_zero, div_self (mul_pos hp hc).ne']

/-- **…so its precision carries no information about the base rate.** Two
    generators with different success rates produce output of identical
    precision through a sound filter. The base rate survives only in the
    acceptance rate `p·c` (`sound_acceptRate_injective`), which can be read
    only against the number of attempts. The filter's usefulness and the
    uselessness of its output's composition for measuring the generator are
    the same fact. -/
theorem sound_filter_erases_base_rate {p p' c : ℝ} (hp : 0 < p) (hp' : 0 < p') (hc : 0 < c) :
    precision p c 0 = precision p' c 0 := by
  rw [precision_sound hp hc, precision_sound hp' hc]

/-- **The acceptance rate determines the base rate iff the filter discriminates
    at all.** As a function of `p`, `acceptRate p c ε = ε + p·(c − ε)` is
    injective exactly when `c ≠ ε`. An undiscriminating filter (`c = ε`)
    accepts the same fraction of attempts whatever `p` is, so its acceptance
    rate carries no information about `p`. When the common rate is nonzero,
    its output precision is `p` itself (`precision_uninformative`). This is the
    mirror image of a sound filter (`ε = 0`, `c > 0`): its output precision is
    one for every `p > 0` (`precision_sound`), and its acceptance rate carries
    `p` (`sound_acceptRate_injective`). -/
theorem acceptRate_injective_iff {c ε : ℝ} :
    Function.Injective (fun p => acceptRate p c ε) ↔ c ≠ ε := by
  constructor
  · intro h hce
    have h01 : acceptRate 0 c ε = acceptRate 1 c ε := by
      simp [acceptRate, hce]
    exact zero_ne_one (h h01)
  · intro hce p₁ p₂ heq
    have heq' : acceptRate p₁ c ε = acceptRate p₂ c ε := heq
    have hprod : (p₁ - p₂) * (c - ε) = 0 := by
      have hexp : (p₁ - p₂) * (c - ε) = acceptRate p₁ c ε - acceptRate p₂ c ε := by
        unfold acceptRate; ring
      rw [hexp, heq', sub_self]
    rcases mul_eq_zero.1 hprod with h | h
    · exact sub_eq_zero.1 h
    · exact absurd (sub_eq_zero.1 h) hce

/-- **A sound filter's acceptance rate still carries the base rate.** With
    `ε = 0` and `c ≠ 0`, the fraction of attempts accepted, `p·c`, determines
    `p`. What a sound filter erases is the output's precision
    (`sound_filter_erases_base_rate`), not the base rate: the base rate
    survives in how much passes per attempt, which can be read only against
    the number of attempts (the denominator). -/
theorem sound_acceptRate_injective {c : ℝ} (hc : c ≠ 0) :
    Function.Injective (fun p => acceptRate p c 0) :=
  acceptRate_injective_iff.2 hc

/-- **An undiscriminating filter returns exactly the base rate.** If good and
    bad items are accepted at the same nonzero rate `a`, filtering changes
    nothing. (At `a = 0` nothing is accepted and `precision p 0 0 = 0`.)
    This models a self-check whose acceptance of its own output is independent
    of whether the output is right: it adds nothing. -/
theorem precision_uninformative (p : ℝ) {a : ℝ} (ha : a ≠ 0) : precision p a a = p := by
  unfold precision
  have h : p * a + (1 - p) * a = a := by ring
  rw [h, mul_div_assoc, div_self ha, mul_one]

/-- **A filter beats the base rate iff it discriminates.** For a base rate
    strictly between 0 and 1, the accepted stream is better than the input
    exactly when good items are accepted more readily than bad ones. -/
theorem base_lt_precision_iff {p c ε : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hc : 0 ≤ c) (hε : 0 ≤ ε) :
    p < precision p c ε ↔ ε < c := by
  unfold precision
  have hq : 0 < 1 - p := sub_pos.2 hp1
  have hD0 : 0 ≤ p * c + (1 - p) * ε := add_nonneg (mul_nonneg hp0.le hc) (mul_nonneg hq.le hε)
  rcases hD0.eq_or_lt with hD | hD
  · -- No item is ever accepted: both sides are false.
    have h1 : p * c = 0 ∧ (1 - p) * ε = 0 :=
      (add_eq_zero_iff_of_nonneg (mul_nonneg hp0.le hc) (mul_nonneg hq.le hε)).1 hD.symm
    have hc0 : c = 0 := by
      rcases mul_eq_zero.1 h1.1 with h | h
      · exact absurd h hp0.ne'
      · exact h
    have hε0 : ε = 0 := by
      rcases mul_eq_zero.1 h1.2 with h | h
      · exact absurd h hq.ne'
      · exact h
    rw [← hD, div_zero, hc0, hε0]
    constructor <;> intro h <;> linarith
  · rw [lt_div_iff₀ hD]
    have hk : 0 < p * (1 - p) := mul_pos hp0 hq
    have key : p * c - p * (p * c + (1 - p) * ε) = p * (1 - p) * (c - ε) := by ring
    constructor
    · intro h
      by_contra hne
      have : p * (1 - p) * (c - ε) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hk.le (sub_nonpos.2 (not_lt.1 hne))
      linarith
    · intro h
      have : 0 < p * (1 - p) * (c - ε) := mul_pos hk (sub_pos.2 h)
      linarith

/-- **A filter falls below the base rate iff it anti-discriminates.** For a
    base rate strictly between 0 and 1 and a filter that accepts something
    (`c + ε > 0`), the accepted stream is worse than the input exactly when bad
    items are accepted more readily than good ones (`c < ε`). This is the
    one-shot model's reading of a self-check that amplifies a weakness: one
    that passes its own wrong output more readily than its right output.
    Whether a real self-check behaves so is an empirical premise. The
    hypothesis `c + ε > 0` is needed: at `c = ε = 0` nothing is accepted,
    `precision p 0 0 = 0 < p`, and `c < ε` fails. -/
theorem precision_lt_base_iff {p c ε : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hc : 0 ≤ c) (hε : 0 ≤ ε)
    (hpos : 0 < c + ε) :
    precision p c ε < p ↔ c < ε := by
  unfold precision
  have hq : 0 < 1 - p := sub_pos.2 hp1
  have hD : 0 < p * c + (1 - p) * ε := by
    rcases hc.eq_or_lt with h | h
    · rw [← h, mul_zero, zero_add]
      exact mul_pos hq (by linarith)
    · exact add_pos_of_pos_of_nonneg (mul_pos hp0 h) (mul_nonneg hq.le hε)
  rw [div_lt_iff₀ hD]
  have hk : 0 < p * (1 - p) := mul_pos hp0 hq
  have key : p * (p * c + (1 - p) * ε) - p * c = p * (1 - p) * (ε - c) := by ring
  constructor
  · intro h
    by_contra hne
    have : p * (1 - p) * (ε - c) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos hk.le (sub_nonpos.2 (not_lt.1 hne))
    linarith
  · intro h
    have : 0 < p * (1 - p) * (ε - c) := mul_pos hk (sub_pos.2 h)
    linarith

/-- **Rare successes defeat any imperfect filter.** With a fixed nonzero
    false-pass rate, the precision of the accepted stream tends to zero as the
    base rate of good items tends to zero: when genuine solutions are rare
    among the candidates, almost everything an imperfect filter accepts is a
    false pass. This is one non-adversarial ingredient of slide 20's question;
    the rarity is a premise, not the slide's claim. The theorem holds `ε` fixed
    and does not model a generator that adapts to the filter (exploits it),
    which would break the class-only acceptance assumption. -/
theorem precision_tendsto_zero_of_rare (c : ℝ) {ε : ℝ} (hε : 0 < ε) :
    Tendsto (fun p => precision p c ε) (𝓝 0) (𝓝 0) := by
  have h1 : Tendsto (fun p : ℝ => p * c) (𝓝 0) (𝓝 (0 * c)) :=
    tendsto_id.mul tendsto_const_nhds
  have h2 : Tendsto (fun p : ℝ => p * c + (1 - p) * ε) (𝓝 0) (𝓝 (0 * c + (1 - 0) * ε)) :=
    (tendsto_id.mul tendsto_const_nhds).add
      ((tendsto_const_nhds.sub tendsto_id).mul tendsto_const_nhds)
  have hne : (0 * c + (1 - 0) * ε) ≠ 0 := by simpa using hε.ne'
  have h3 := h1.div h2 hne
  convert h3 using 1 <;> first | rfl | simp

/-- **The false-pass rate a target precision requires.** For a base rate
    strictly between 0 and 1, a filter with completeness `c > 0` delivers
    precision at least `π > 0` iff its false-pass rate is at most
    `p·c·(1−π) / ((1−p)·π)`. The requirement scales with the odds `p/(1−p)`:
    the rarer the good items, the stricter the filter must be. -/
theorem precision_ge_iff {p c ε π : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hc : 0 < c) (hε : 0 ≤ ε)
    (hπ : 0 < π) :
    π ≤ precision p c ε ↔ ε ≤ p * c * (1 - π) / ((1 - p) * π) := by
  unfold precision
  have hq : 0 < 1 - p := sub_pos.2 hp1
  have hD : 0 < p * c + (1 - p) * ε := add_pos_of_pos_of_nonneg (mul_pos hp0 hc) (mul_nonneg hq.le hε)
  rw [le_div_iff₀ hD, le_div_iff₀ (mul_pos hq hπ)]
  constructor <;> intro h <;> nlinarith

/-! ## Reading 1: verification and the jagged capability (slides 6–7) -/

/-- Probability that at least one of `k` independent attempts, each good with
    probability `p`, is good. With a sound AND complete verifier (it accepts
    exactly the good attempts: `ε = 0`, `c = 1`), this is the success
    probability of "retry until verified". With a sound verifier of
    completeness `c`, an attempt is verified with probability `p·c`, and the
    success probability is `searchSuccess (p * c) k`. -/
noncomputable def searchSuccess (p : ℝ) (k : ℕ) : ℝ := 1 - (1 - p) ^ k

/-- **Retries plus a sound, complete verifier drive success to one** for any
    nonzero base rate. For completeness `c ∈ (0, 1]` see
    `searchSuccess_incomplete_tendsto_one`. -/
theorem searchSuccess_tendsto_one {p : ℝ} (hp0 : 0 < p) (hp1 : p ≤ 1) :
    Tendsto (searchSuccess p) atTop (𝓝 1) := by
  have h := tendsto_pow_atTop_nhds_zero_of_lt_one (sub_nonneg.2 hp1) (by linarith : 1 - p < 1)
  have h' := (tendsto_const_nhds (x := (1 : ℝ))).sub h
  convert h' using 1 <;> first | rfl | simp

/-- **Completeness below one still drives success to one.** Retrying against
    a sound verifier that accepts each good attempt with probability
    `c ∈ (0, 1]` succeeds within `k` attempts with probability
    `searchSuccess (p * c) k`, which tends to one. The comparison with the
    single-shot base rate does not survive in general: at `p = 1/2`,
    `c = 1/4`, two attempts succeed with probability `15/64 < 1/2` (inline
    test below), while at `c = 9/10` two attempts still beat `1/2`. -/
theorem searchSuccess_incomplete_tendsto_one {p c : ℝ} (hp0 : 0 < p) (hp1 : p ≤ 1) (hc0 : 0 < c)
    (hc1 : c ≤ 1) : Tendsto (searchSuccess (p * c)) atTop (𝓝 1) :=
  searchSuccess_tendsto_one (mul_pos hp0 hc0) (by nlinarith)

/-- With two or more attempts and a sound and complete verifier (`c = 1`),
    success strictly exceeds the single-shot base rate. With completeness
    `c < 1` the success probability is `searchSuccess (p * c) k`, which can
    fall below `p` (`p = 1/2`, `c = 1/4`, `k = 2` gives `15/64`). -/
theorem base_lt_searchSuccess {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) {k : ℕ} (hk : 2 ≤ k) :
    p < searchSuccess p k := by
  unfold searchSuccess
  have hq0 : 0 < 1 - p := sub_pos.2 hp1
  have hq1 : 1 - p < 1 := by linarith
  have : (1 - p) ^ k < (1 - p) ^ 1 := pow_lt_pow_right_of_lt_one₀ hq0 hq1 (by omega)
  rw [pow_one] at this
  linarith

/-- **The jagged-capability mechanism (one mechanism, modelled).** The same
    generator, with the same base rate `p`, on two kinds of task. Where a sound
    and complete verifier exists, retries push success to one and beat the base
    rate from the second attempt on (first two conjuncts; for completeness
    `c < 1` the limit still holds, `searchSuccess_incomplete_tendsto_one`, but
    the comparison with `p` can fail: `p = 1/2`, `c = 1/4`, `k = 2` gives
    `15/64`).
    Where none exists, an acceptance step that cannot tell good from bad
    (acceptance rate `a ≠ 0` for both) passes a stream whose good fraction is
    exactly the base rate (third conjunct, `precision_uninformative`). The
    third conjunct is a single acceptance step: no attempt count appears in
    it, and no k-attempt selection rule is modelled.

    Slide 7 contrasts mathematics with tasks "which are subjective, dependent
    on real world interactions, or for which data is scarce". Slide 6 explains
    mathematics' lead by its verifiability, digitizability and data making
    problem solving "particularly amenable to the machine learning techniques
    that power modern AI", and by frontier labs having "prioritized" it; in
    that account the generator's capability itself differs between tasks.
    This result holds the generator fixed and models one complementary
    mechanism, verifiability used at inference time (consistent with slide
    7's "Given sufficient compute"), for the first of the three features
    only. It does not model training, investment, real-world interaction or
    data scarcity. Slide 7 also says the jaggedness holds "both within
    mathematics, and more broadly". Every proof-finding task, which slide 4
    calls "objectively verifiable", falls on the verifier side of this
    result's contrast, so the contrast does not separate one proof-finding
    task from another, and the result does not explain jaggedness within
    mathematics. The module's wider model has two parameters that could vary
    there, and this result holds both fixed. One is the base rate `p`. The other is the verifier's
    completeness `c`: slide 4 makes mechanical checking conditional, possible
    "if they are written in an appropriate proof assistant language", and at
    finite `k` the success probability `searchSuccess (p * c) k` depends on
    `c` (at `p = 1/2`, `k = 2`: `3/4` at `c = 1`, `15/64` at `c = 1/4`;
    inline tests below). Whether real proof-finding tasks differ in these ways
    is an empirical question this module does not settle. Tasks within
    mathematics that need subjective judgement (slide 4:
    mathematicians "may disagree on what types of mathematics are interesting
    or fruitful"; slides 18 and 19: "(requires subjective judgement)") are a
    separate case, reached only through the same reading as slide 7's first
    feature, as tasks without a sound verifier. -/
theorem jagged_capability {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) :
    Tendsto (searchSuccess p) atTop (𝓝 1) ∧
    (∀ k, 2 ≤ k → p < searchSuccess p k) ∧
    (∀ a : ℝ, a ≠ 0 → precision p a a = p) :=
  ⟨searchSuccess_tendsto_one hp0 hp1.le, fun _ hk => base_lt_searchSuccess hp0 hp1 hk,
   fun _ ha => precision_uninformative p ha⟩

/-! ## Reading 2: reporting bias (slides 10–11) -/

/-- The success rate an observer sees when every success is reported and each
    failure is reported with probability `q`. It is filter precision with
    `c = 1`, `ε = q`. -/
noncomputable def reportedRate (p q : ℝ) : ℝ := precision p 1 q

/-- **Success-only reporting reads one** for every nonzero true rate. -/
theorem success_only_reporting {p : ℝ} (hp : 0 < p) : reportedRate p 0 = 1 :=
  precision_sound hp one_pos

/-- **…so the reported share is uninformative.** Two nonzero true rates,
    however far apart, produce the same observed rate. This is
    `sound_filter_erases_base_rate` at `c = 1`. Slide 10's speaker learns
    nothing about the success rate from the share of successes in the feed,
    beyond that the rate is nonzero; the rate survives only in the number of
    successes per attempt, which needs the attempt count. -/
theorem success_only_reporting_uninformative {p p' : ℝ} (hp : 0 < p) (hp' : 0 < p') :
    reportedRate p 0 = reportedRate p' 0 := by
  rw [success_only_reporting hp, success_only_reporting hp']

/-- **Partial reporting biases the observed rate upward** (for a true rate
    strictly between 0 and 1). -/
theorem le_reportedRate {p q : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    p ≤ reportedRate p q := by
  rcases hq1.lt_or_eq with hq | hq
  · exact ((base_lt_precision_iff hp0 hp1 zero_le_one hq0).2 hq).le
  · rw [reportedRate, hq, precision_uninformative p one_ne_zero]

/-- **For a true rate strictly between 0 and 1, the observed rate is the true
    rate iff failures are reported in full.** (At `p = 1` every `q` gives the
    true rate, and so does every `q > 0` at `p = 0`. At `p = q = 0` nothing is
    reported, and Lean's value `reportedRate 0 0 = 0` is the `0/0 = 0`
    convention; inline tests below.) Slide 11 asks for assessments that "fully
    report key statistics such as resource consumption and negative results".
    This theorem formalizes the negative-results half only: `q` is the rate at
    which failures are reported. For one reading of the resource-consumption
    half, compute as the attempt budget against a sound verifier, see
    `more_compute_beats_better` and `searchSuccess_injOn`. Full reporting is
    sufficient for reading the rate directly; it is not necessary for
    recovering it (`reportedRate_injOn`). -/
theorem reportedRate_eq_iff_full {p q : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hq0 : 0 ≤ q) (hq1 : q ≤ 1) :
    reportedRate p q = p ↔ q = 1 := by
  constructor
  · intro h
    by_contra hne
    have hlt : q < 1 := lt_of_le_of_ne hq1 hne
    have := (base_lt_precision_iff hp0 hp1 zero_le_one hq0).2 hlt
    rw [← reportedRate] at this
    linarith
  · rintro rfl
    exact precision_uninformative p one_ne_zero

/-- **Any known nonzero reporting rate keeps the signal.** For `q > 0` the
    map from true rate to observed rate is injective on `[0, 1]`, so the true
    rate is recoverable from the observed one when `q` is known. Only `q = 0`
    destroys it (`success_only_reporting_uninformative`). -/
theorem reportedRate_injOn {q : ℝ} (hq : 0 < q) :
    Set.InjOn (fun p => reportedRate p q) (Set.Icc 0 1) := by
  intro p₁ h₁ p₂ h₂ heq
  simp only [reportedRate, precision, mul_one] at heq
  have hD : ∀ p ∈ Set.Icc (0 : ℝ) 1, 0 < p + (1 - p) * q := by
    intro p hp
    rcases hp.1.eq_or_lt with h0 | h0
    · rw [← h0]; simpa using hq
    · exact add_pos_of_pos_of_nonneg h0 (mul_nonneg (sub_nonneg.2 hp.2) hq.le)
  rw [div_eq_div_iff (hD p₁ h₁).ne' (hD p₂ h₂).ne'] at heq
  have : (p₁ - p₂) * q = 0 := by linarith
  rcases mul_eq_zero.1 this with h | h
  · linarith
  · exact absurd h hq.ne'

/-! ### Resource consumption, read as the attempt budget (slide 11's other half)

`reportedRate_eq_iff_full` formalizes the negative-results half of slide 11's
call. The two theorems below are one formal reading of its resource-consumption
half, inside the independent-retry model: compute is the number `k` of
independent attempts against a sound verifier, and the argument of
`searchSuccess` is the per-attempt probability of a VERIFIED good attempt
(`p * c` for completeness `c`). Dollars per problem are not attempts. -/

/-- **More compute beats a better generator.** For any budget `k` and any
    per-attempt verified-success probability `p' < 1`, a generator whose
    per-attempt probability is any `p ∈ (0, 1]`, however small, succeeds more
    often at some budget `k'`. Applied twice, with the roles swapped, to two
    rates strictly between 0 and 1, it shows that either generator can report
    the higher success rate, whichever has the higher per-attempt rate. So a
    success rate reported without the attempt budget behind it does not rank
    two generators by per-attempt rate: it is a property of the generator and
    the budget together. The argument is the
    per-attempt verified-success probability, `p * c` for a sound verifier of
    completeness `c`. Nothing here bounds how large `k'` must be. -/
theorem more_compute_beats_better {p p' : ℝ} (hp0 : 0 < p) (hp1 : p ≤ 1) (hp'1 : p' < 1)
    (k : ℕ) : ∃ k', searchSuccess p' k < searchSuccess p k' := by
  have hlt : searchSuccess p' k < 1 := by
    unfold searchSuccess
    have : 0 < (1 - p') ^ k := pow_pos (by linarith) k
    linarith
  exact ((searchSuccess_tendsto_one hp0 hp1).eventually (lt_mem_nhds hlt)).exists

/-- **With the budget known, the success rate determines the per-attempt
    rate.** For `k ≠ 0`, the map `x ↦ searchSuccess x k` is injective on
    `x ≤ 1`, so a success rate reported together with its attempt budget
    determines the per-attempt verified-success probability. That probability
    is `p * c` for a sound verifier of completeness `c`, so it determines the
    generator's base rate `p` only once `c` is known. -/
theorem searchSuccess_injOn {k : ℕ} (hk : k ≠ 0) :
    Set.InjOn (fun p => searchSuccess p k) (Set.Iic 1) := by
  intro p hp q hq h
  simp only [searchSuccess] at h
  have h' : (1 - p) ^ k = (1 - q) ^ k := by linarith
  have hp' : 0 ≤ 1 - p := by simp only [Set.mem_Iic] at hp; linarith
  have hq' : 0 ≤ 1 - q := by simp only [Set.mem_Iic] at hq; linarith
  have := (pow_left_inj₀ hp' hq' hk).1 h'
  linarith

/-! ## Reading 3: curation under abundance (the Simpson's-paradox toy model)

Tao, 2026-08-27: before AI, a field yields 100 solutions of which 90 get a
publication-quality writeup; after, 5000 solutions of which 500 do. "These
numbers were artificial and exaggerated". The curator below is a per-item
filter with no volume or capacity term. -/

/-- Share of well-written items. -/
noncomputable def share (W T : ℝ) : ℝ := W / T

/-- Well-written to poorly-written ratio (Tao's "signal-to-noise ratio"). -/
noncomputable def snr (W T : ℝ) : ℝ := W / (T - W)

/-- **The "paradox" rests on an iff.** With positive `W`, `T`, `T'`, the
    well-written share falls exactly when the total is multiplied by a larger
    factor than the well-written count. The paradox is the case where both
    counts grow and the total grows faster. Each author writing more and
    better papers is a statement about `W`; the aggregate deteriorating is a
    statement about `W / T`. -/
theorem share_lt_iff {W T W' T' : ℝ} (hW : 0 < W) (hT : 0 < T) (hT' : 0 < T') :
    share W' T' < share W T ↔ W' / W < T' / T := by
  unfold share
  rw [div_lt_div_iff₀ hT' hT, div_lt_div_iff₀ hW hT]
  constructor <;> intro h <;> linarith

/-- **Tao's toy numbers: both counts rise, the share falls from 9/10 to 1/10.** -/
theorem tao_toy_counts_rise_share_falls :
    (90 : ℝ) < 500 ∧ (100 : ℝ) < 5000 ∧
    share 90 100 = 9 / 10 ∧ share 500 5000 = 1 / 10 ∧ share 500 5000 < share 90 100 := by
  refine ⟨by norm_num, by norm_num, ?_, ?_, ?_⟩ <;> norm_num [share]

/-- **…and the signal-to-noise ratio inverts exactly, 9 → 1/9.** "whereas
    previously 90% of the extant literature was well-written, the situation is
    now completely reversed". -/
theorem tao_toy_snr_inverts :
    snr 90 100 = 9 ∧ snr 500 5000 = 1 / 9 ∧ snr 500 5000 = (snr 90 100)⁻¹ := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [snr]

/-- **A curator is a filter.** A journal that accepts every well-written paper
    and false-passes a fraction `ε` of the rest has output precision
    `W / (W + ε·(T − W))`. -/
theorem curation_precision_eq {W T ε : ℝ} (hW : 0 < W) (hTW : W < T) :
    precision (W / T) 1 ε = W / (W + ε * (T - W)) := by
  have hT : 0 < T := hW.trans hTW
  unfold precision
  rw [mul_one]
  have h1 : 1 - W / T = (T - W) / T := by field_simp
  rw [h1]
  field_simp

/-- **What a curator must achieve, per item.** For target precision `π > 0`,
    the journal's output precision is at least `π` iff its false-pass rate is
    at most `snr · (1 − π) / π`. The condition is per item: nothing in it
    depends on how many papers arrive. -/
theorem curation_requirement {W T ε π : ℝ} (hW : 0 < W) (hTW : W < T) (hε : 0 ≤ ε)
    (hπ : 0 < π) :
    π ≤ precision (W / T) 1 ε ↔ ε ≤ snr W T * ((1 - π) / π) := by
  have hT : 0 < T := hW.trans hTW
  have hp0 : 0 < W / T := div_pos hW hT
  have hp1 : W / T < 1 := (div_lt_one hT).2 hTW
  rw [precision_ge_iff hp0 hp1 one_pos hε hπ]
  have hTW' : 0 < T - W := sub_pos.2 hTW
  have : W / T * 1 * (1 - π) / ((1 - W / T) * π) = snr W T * ((1 - π) / π) := by
    unfold snr
    field_simp
  rw [this]

/-- **Tao's toy numbers demand a curator exactly 81 times stricter, per item.**
    For any target precision, the admissible false-pass rate after the change
    is one eighty-first of what it was before: the SNR fell by a factor of 81.
    Within this model that is necessary and sufficient for keeping the old
    precision. The model has no volume or capacity term, so it does not
    represent the overload ("overwhelmed") Tao names; the factor is a
    necessary condition on discrimination, not a sufficient condition for a
    journal to recover the curated stream. -/
theorem tao_toy_curation_81 (π : ℝ) :
    snr 500 5000 * ((1 - π) / π) = snr 90 100 * ((1 - π) / π) / 81 := by
  norm_num [snr]
  ring

/-- **The same light curator, before and after.** A curator that rejects half
    of the poorly-written papers (OUR illustrative choice, not Tao's) delivers
    precision 18/19 on the old stream and 2/11 on the new one. -/
theorem tao_toy_light_curation :
    precision (90 / 100) 1 (1 / 2) = 18 / 19 ∧ precision (500 / 5000) 1 (1 / 2) = 2 / 11 := by
  constructor <;> norm_num [precision]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (precision_sound)
#check (sound_filter_erases_base_rate)
#check (sound_acceptRate_injective)
#check (base_lt_precision_iff)
#check (precision_lt_base_iff)
#check (jagged_capability)
#check (searchSuccess_incomplete_tendsto_one)
#check (reportedRate_eq_iff_full)
#check (more_compute_beats_better)
#check (searchSuccess_injOn)
#check (tao_toy_curation_81)

/-- Concrete: a verifier that passes 90% of good and 10% of bad items lifts a
    1% stream to precision 1/12, an improvement and still mostly noise. -/
example : precision (1 / 100) (9 / 10) (1 / 10) = 1 / 12 := by norm_num [precision]

/-- Concrete: a self-check that passes a quarter of its right outputs and three
    quarters of its wrong ones halves a 50% stream to precision 1/4. -/
example : precision (1 / 2) (1 / 4) (3 / 4) = 1 / 4 := by norm_num [precision]

/-- Concrete: a sound, complete verifier gives precision 1 on both a 10% and a
    20% generator, but accepts 1 attempt in 10 from the first and 1 in 5 from
    the second. The rates differ only per attempt. -/
example : precision (1 / 10) 1 0 = precision (2 / 10) 1 0 ∧
    acceptRate (1 / 10) 1 0 = 1 / 10 ∧ acceptRate (2 / 10) 1 0 = 1 / 5 := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [precision, acceptRate]

/-- Concrete: reporting a quarter of failures turns a true 10% into an
    observed 4/13 ≈ 31%. -/
example : reportedRate (1 / 10) (1 / 4) = 4 / 13 := by norm_num [reportedRate, precision]

/-- At the edge `p = 1` the observed rate is the true rate for every `q`,
    which is why `reportedRate_eq_iff_full` assumes `p < 1`. -/
example (q : ℝ) : reportedRate 1 q = 1 := by norm_num [reportedRate, precision]

/-- At the edge `p = 0` every `q > 0` gives the true rate: the denominator,
    the fraction of attempts reported, is positive, and the observed rate is
    zero. -/
example {q : ℝ} (hq : 0 < q) : 0 < (0 : ℝ) * 1 + (1 - 0) * q ∧ reportedRate 0 q = 0 := by
  constructor
  · simpa using hq
  · norm_num [reportedRate, precision]

/-- At `p = q = 0` nothing is reported: the denominator is zero, and the value
    `0` is the `0/0 = 0` convention, not an observed rate. -/
example : (0 : ℝ) * 1 + (1 - 0) * 0 = 0 ∧ reportedRate 0 0 = 0 := by
  constructor <;> norm_num [reportedRate, precision]

/-- Concrete: a generator at one verified success in ten per attempt, given
    seven attempts, reports a higher success rate than a generator at one in
    two given one attempt (`more_compute_beats_better`). -/
example : searchSuccess (1 / 2) 1 < searchSuccess (1 / 10) 7 := by norm_num [searchSuccess]

/-- Concrete: three attempts at base rate one half, against a sound and
    complete verifier, succeed with probability 7/8. -/
example : searchSuccess (1 / 2) 3 = 7 / 8 := by norm_num [searchSuccess]

/-- Concrete: with completeness 1/4, two attempts at base rate one half succeed
    with probability 15/64, below the base rate. -/
example : searchSuccess ((1 / 2) * (1 / 4)) 2 = 15 / 64 ∧
    searchSuccess ((1 / 2) * (1 / 4)) 2 < 1 / 2 := by
  constructor <;> norm_num [searchSuccess]

/-- Concrete: at the same base rate one half and two attempts, completeness 1
    gives success 3/4, so completeness alone moves success at finite `k`. -/
example : searchSuccess ((1 / 2) * 1) 2 = 3 / 4 := by norm_num [searchSuccess]

/-- Concrete: with completeness 9/10, two attempts at base rate one half still
    beat the base rate (success 279/400), so for `c < 1` the comparison can
    hold as well as fail. -/
example : searchSuccess ((1 / 2) * (9 / 10)) 2 = 279 / 400 ∧
    (1 / 2 : ℝ) < searchSuccess ((1 / 2) * (9 / 10)) 2 := by
  constructor <;> norm_num [searchSuccess]

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry precision_eq_div_acceptRate
assert_no_sorry precision_sound
assert_no_sorry sound_filter_erases_base_rate
assert_no_sorry acceptRate_injective_iff
assert_no_sorry sound_acceptRate_injective
assert_no_sorry precision_uninformative
assert_no_sorry base_lt_precision_iff
assert_no_sorry precision_lt_base_iff
assert_no_sorry precision_tendsto_zero_of_rare
assert_no_sorry precision_ge_iff
assert_no_sorry searchSuccess_tendsto_one
assert_no_sorry searchSuccess_incomplete_tendsto_one
assert_no_sorry base_lt_searchSuccess
assert_no_sorry jagged_capability
assert_no_sorry success_only_reporting
assert_no_sorry success_only_reporting_uninformative
assert_no_sorry le_reportedRate
assert_no_sorry reportedRate_eq_iff_full
assert_no_sorry reportedRate_injOn
assert_no_sorry more_compute_beats_better
assert_no_sorry searchSuccess_injOn
assert_no_sorry share_lt_iff
assert_no_sorry tao_toy_counts_rise_share_falls
assert_no_sorry tao_toy_snr_inverts
assert_no_sorry curation_precision_eq
assert_no_sorry curation_requirement
assert_no_sorry tao_toy_curation_81
assert_no_sorry tao_toy_light_curation
assert_pure_kernel precision_eq_div_acceptRate
assert_pure_kernel precision_sound
assert_pure_kernel sound_filter_erases_base_rate
assert_pure_kernel acceptRate_injective_iff
assert_pure_kernel sound_acceptRate_injective
assert_pure_kernel precision_uninformative
assert_pure_kernel base_lt_precision_iff
assert_pure_kernel precision_lt_base_iff
assert_pure_kernel precision_tendsto_zero_of_rare
assert_pure_kernel precision_ge_iff
assert_pure_kernel searchSuccess_tendsto_one
assert_pure_kernel searchSuccess_incomplete_tendsto_one
assert_pure_kernel base_lt_searchSuccess
assert_pure_kernel jagged_capability
assert_pure_kernel success_only_reporting
assert_pure_kernel success_only_reporting_uninformative
assert_pure_kernel le_reportedRate
assert_pure_kernel reportedRate_eq_iff_full
assert_pure_kernel reportedRate_injOn
assert_pure_kernel more_compute_beats_better
assert_pure_kernel searchSuccess_injOn
assert_pure_kernel share_lt_iff
assert_pure_kernel tao_toy_counts_rise_share_falls
assert_pure_kernel tao_toy_snr_inverts
assert_pure_kernel curation_precision_eq
assert_pure_kernel curation_requirement
assert_pure_kernel tao_toy_curation_81
assert_pure_kernel tao_toy_light_curation
end PhysProof.ProofEconomy
-- ============================================================

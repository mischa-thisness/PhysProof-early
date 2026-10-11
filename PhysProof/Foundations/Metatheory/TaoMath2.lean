/- @dashboard
id: tao_math2_compiled
label: Tao Math 2.0 (Caltech 2026, compiled)
phase: 10
difficulty: medium
blocks:
blockedBy: tao_icm_compiled, filter_precision, red_blue_team, problem_renewal, problem_frontier, living_network, math2_test, honest_gaps
witness_level: intended
domain: metamathematics
desc: Terence Tao's "Math 2.0" public lecture (AIM Public Lecture Series, Caltech, 2026-10-09; 27 slides) and his AI-views living summary page (updated 2026-10-09) compiled into a register of twenty-eight claims across seven verdicts — 5 provenInHouse · 9 modelledInHouse · 1 provedEarlier · 2 empiricallyAnchored · 4 selfApplied · 4 permanentGap · 3 outOfScope (math2_claims_audit, by decide). Fourteen rows rest on theorems in this tree: five under a stated reading, nine only for a model whose decisive parameter is an empirical premise. Which sources supply rows is our choice: the slides, selected claims from Parts III and V of the summary page, and its header; not every section of those parts yields a row, Parts I, II and IV are not compiled, and, apart from citing the existing is→ought admission (stated over PhysicalAwareSystem), no AWARENESS or physics anchor is touched. The headline is structural, continues the ICM 2026 register, and has a scope. In the smallest model of Tao's renewable cycle, with renewal credited per solved problem and an undiscounted infinite-horizon total, the harvest speed (the quantity we take AI capability to raise: capability as speed, not reach) cancels out of a field's lifetime yield, which is P₀/(1−r), set by the initial stock and the renewal factor r. Discount the total (any factor 0 < δ < 1) and, for a positive stock and admissible speeds, speed strictly raises it (discounted_yield_strictMono_speed). Credit renewal to attempting, where slide 16 and the 2026-09-07 post locate the lessons (reading them as a > 0 follow-up problems per open problem per step is our step), and at a fixed r and a fixed attempt rate a, for a positive stock and speeds with 0 < s(1−r)−a < 2, speed strictly lowers the undiscounted lifetime sum (attempt_lifetime_yield_strictAnti_speed; the sums count problems solved only where 0 ≤ s ≤ 1 and s(1−r)−a ≤ 1, physicalA_iff in Renewal.lean). That result holds a fixed, as the cancellation holds r fixed: the closed form depends on speed only through a/s (attempt_effective_renewal), so an attempt rate proportional to speed would leave it unchanged. For the undiscounted total, where renewal comes from decides the sign of speed's effect. The cancellation is conservation (conservation, lifetime_yield_of_drain), and it holds because the model assumes every problem is eventually solved, a fixed stock with no inflow except the follow-ups of solved problems (no renewal from attempts), an infinite undiscounted horizon and a renewal factor independent of speed; with the stock fixed, renewal decides how many, and in the depleting case r < 1, where the faster harvester's pool stays non-negative, it is never behind at any step (faster_ahead_at_every_step; with a positive stock and s < s' it is strictly ahead from step 1, faster_strictly_ahead), the sense in which speed decides when. The second finding, close to definitional, is that Tao's two demands about AI output (verify it; measure capability honestly) are one Bayes-precision identity read in two directions: a sound filter makes its output's precision one for every nonzero base rate, so that precision says nothing about the base rate, which survives in the acceptance rate per attempt (sound_acceptRate_injective, for a known completeness c), read against the number of attempts; with failures reported at a known nonzero rate it is also recoverable from the reported share (reportedRate_injOn). That is the negative-results half of slide 11's call; its resource-consumption half, read as the attempt budget against a sound verifier, is that a success rate reported without its budget does not rank generators (more_compute_beats_better). Four rows point at the existing is→ought admission (HonestGaps.is_implies_ought_gap), a marker rather than a formal statement of these judgements: as its own CANDOR note records, its literal type is provable with degenerate witnesses. No new sorry is added. The classifier is a tautology of construction, as in every register-sort module.
relevance: The ICM 2026 lecture (TaoICM.lean, Proof Indigestion) analysed a pipeline; the Caltech lecture names its programme "Math 2.0" and, in place of a naive problems-to-solutions arrow (slide 17), draws a renewable cycle (slides 18–19). It does not withdraw the pipeline, which the summary page keeps in Part V beside the cycle. The lecture also adds reporting bias, unbounded difficulty, ablation and the living network, and the AI-views page supplies the red-team, verification and Simpson's-paradox arguments. Compiling them separates what is a theorem, what is a theorem about a model of our own, whose force as a reading depends on a named empirical premise, what was already proved in the tree, what is data, what is true of this repository, what is a value judgement, and what is not a mathematical claim at all.
diffRationale: Inductive Math2Claim (28) + Math2Verdict (7) + total classifier + 28 rfl exhibits + omnibus distribution by decide; bridge examples, each proving every clause its docstring names, typechecking against the theorems in Foundations/ProofEconomy/{FilterPrecision,RedBlueTeam,Renewal,Frontier,LivingNetwork} and the earlier Pipeline, Goodhart and Interpretability/VerificationAsymmetry; two headline theorems (capability_drops_out, one_filter_two_questions), guarded with assert_no_sorry and assert_pure_kernel. Zero axioms, zero sorrys.
ref: Tao, "Math 2.0", AIM Public Lecture Series, Caltech, 2026-10-09; Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, updated 2026-10-09; Tao, Mastodon threads 2025-07-25, 2026-08-27, 2026-09-02, 2026-09-07, 2026-09-08, 2026-10-06
url: https://physproof.thisness.us/math-2-0
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Terence Tao on AI (living summary) | https://teorth.github.io/tao-web/ai-views.html | paper
  - Proof Indigestion, Compiled (the ICM 2026 register) | https://physproof.thisness.us/proof-indigestion | paper
  - The In-Verse Elephant, Compiled (the is→ought admission) | https://physproof.thisness.us/in-verse | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
Eleven weeks after his ICM 2026 public lecture, Terence Tao gave the AIM public
lecture at Caltech under the title he now prefers, "Math 2.0" (2026-10-09). Its
frame: traditional mathematics "operated under the assumption of proof scarcity";
the "combination of objective verifiability, digitizability, and large,
high-quality data sets" led frontier labs to prioritize mathematics, so that "we
are now entering an era of proof abundance in mathematics"; problem solving is
"only a proxy for more valuable long-term goals", "largely accurate in the era of
proof scarcity, but has become misaligned in the era of proof abundance"; and
Math 2.0 "will require both expanding the research frontier, while simultaneously
decentering the traditional role of problem solving". His AI-views page, a living
summary that by its own account was "compiled and drafted by an AI assistant
(Claude)" and then "reviewed and corrected by him", folds the lecture in beside
his earlier arguments about verification, red teams, honest measurement and the
variant of Simpson's paradox.

This module compiles both into a register of twenty-eight claims, in the idiom
of `TaoICM`, `TegmarkIPAM` and `SchmidhuberCompiled`. As there, the CLASSIFIER
IS A TAUTOLOGY OF CONSTRUCTION; the content is in the exhibit docstrings, in
the bridge examples that typecheck against real theorems, and in what the
verdicts say about the argument. The selection is a choice of ours, not a
consequence of the sources: rows group the claims on the slides (a row may span
several slides, and a slide may give more than one row) and add selected claims
from Parts III and V of the summary page and from its header. The lecture does
not repeat several of the page arguments taken here (the red-team and
Simpson's-paradox ones among them), and slides 4–7 also echo the page's Part I;
Parts I, II and IV of the page are not compiled. Not every section of Parts III
and V yields a row; the module docstring names those that do not. Five kinds of
slide statement are not rows, each named in the module docstring: slide 9's
closing programme statement (quoted above); slide 12's forecast; the programme
proposals of slides 22–26 that are not registered; the claims about safe
transfer to applied problems (slides 18–19); and slide 27's note that "AI was
used to generate images and diagrams for this talk". Apart from citing the existing is→ought admission (stated over
`PhysicalAwareSystem`), no AWARENESS or physics anchor is touched: no claim in
either source bears on them without forcing.

Seven verdicts. `provenInHouse`: under the reading stated in the row, the claim
is a theorem in this tree. `modelledInHouse`: the theorem is about a model, or a
modelling choice, that Tao does not state, so its force as a reading of the
claim depends on an empirical premise, named in each row's exhibit (row 2, that
generation now outruns downstream capacity; row 5, that real tasks differ in
whether a sound verifier is available at use time; row 7, that real goals now
sit in the divergent regime; rows 8 and 12, that AI use lowers the renewal
factor, or, for row 12 alone, that renewal accrues from attempting at a rate
that stays fixed or grows less than in proportion to speed (the theorems hold
the attempt rate `a` fixed); row 11, that AI solving spoils other open
problems; row 14, that wide search makes genuine solutions rare; row 16, that a
real network has the support model's structure; row 21, that real self-checks
accept wrong outputs at least as readily as right ones). `provedEarlier`:
already a theorem from an earlier paper, under the reading stated in the row.
`empiricallyAnchored`: recorded data, compared by arithmetic. `selfApplied`:
true of this repository.
`permanentGap`: a value judgement, pointing at the existing
`HonestGaps.is_implies_ought_gap`. That declaration is the library's marker for
the admission, not a formal statement of these judgements: it is typed over a
`PhysicalAwareSystem`'s empirical anchoring and a moral-judgment benchmark, its
`sorry` is a permanent symbolic marker, and, as its own CANDOR note records,
its literal type is provable with degenerate witnesses. The admission itself is
the prose of that docstring and of *The In-Verse Elephant, Compiled*, §8.
`outOfScope`: not a mathematical claim.
Fourteen rows rest on theorems in this tree: five under a stated reading, nine
only for a model whose decisive parameter is an empirical premise. One more rests
on an earlier theorem under a stated reading; two rest on recorded data.

THE HEADLINE continues the ICM register's, and it has a scope. There, the
Working Hypothesis turned out to supply only the antecedent of the indigestion
argument. Here, in the smallest model of the renewable cycle of slides 17–19,
with renewal credited per solved problem and an undiscounted infinite-horizon
total, the quantity we take AI capability to raise, the harvest speed, cancels
out of the field's lifetime yield: P₀/(1−r), whatever the admissible speed
(`capability_drops_out`). Discount the total and speed helps: for any discount
factor 0 < δ < 1, a positive stock and admissible speeds s < s', the faster
harvester's discounted yield is strictly larger
(`discounted_yield_strictMono_speed`). Credit renewal to attempting and speed
hurts. Slide 16 places the value in "The lessons learned while attempting to
solve these problems", and the 2026-09-07 post says "it is usually the process
of solving the problem itself which naturally suggests what the next directions
will be"; reading those lessons as follow-up problems entering the pool at a
rate a per open problem per step is our modelling step. With a > 0, a positive
stock, a fixed r, a fixed attempt rate a (the same a at both speeds) and speeds
s < s' in the band 0 < s(1−r)−a < 2, the faster harvester's undiscounted
lifetime sum is strictly smaller (`attempt_lifetime_yield_strictAnti_speed`).
The inequality holds on the whole band; as for the per-solution formula, the
sums count problems solved only where harvests are non-negative and stay within
a non-negative pool, which for a positive stock means 0 ≤ s ≤ 1 and
s(1−r)−a ≤ 1 (`physicalA_iff`, `Renewal.lean`): with a unit stock, s = 3/2,
r = 0 and a = 1/10 lie in the band, but the first harvest, 3/2, exceeds the
pool, 1. For s ≠ 0 the lifetime yield is the per-solution formula at the
effective renewal factor r + a/s (`attempt_effective_renewal`), so it depends
on speed only through a/s. That result holds a fixed, the counterpart of the
cancellation's assumption that r does not depend on speed: an attempt rate
proportional to speed would leave r + a/s, and with it the closed form,
unchanged. For the undiscounted total, where renewal comes from decides the
sign of speed's effect.

The cancellation itself is conservation, not a property of proportional
harvesting: for any pool and harvest sequences obeying the update rule, (1−r)
times the cumulative harvest is the initial pool minus the current one
(`conservation`), so any schedule that drains the pool, at any speed, has
cumulative harvest tending to P₀/(1−r) (`lifetime_yield_of_drain`). Speed drops
out because the model assumes that every problem is eventually solved
(capability as speed, not reach), that nothing enters the pool except
follow-ups to solved problems (a fixed P₀, no inflow, and no renewal from time
spent on problems still open), that the horizon is infinite and undiscounted,
and that r does not depend on speed. Those assumptions carry the result: drop
the undiscounted horizon, or credit renewal to attempting at a fixed rate a,
and the sign of speed's effect changes (the two results above). Within them,
in the depleting case r < 1, where the faster harvester's pool stays
non-negative it is never behind at any step
(`faster_ahead_at_every_step`; with a positive stock and s < s', strictly ahead
from step 1, `faster_strictly_ahead`); in the alternating band it can be
strictly behind (`faster_behind_in_alternating_band`). Renewal decides how many.

So in the per-solution model with an undiscounted total, holding the initial
stock P₀ fixed with no inflow of new problems, every long-run effect of AI on a
field's lifetime yield runs through the renewal factor; with renewal from
attempting it runs through the effective factor r + a/s, in which the speed
appears. Of autonomously solved results, Tao's 2026-10-06 post reports that
"Many fewer seminars, workshops, collaborations, or other activities are being
generated from these results compared to traditional breakthroughs"; reading
that as a lower r is our modelling step. His sources also name a channel the
model does not have, enlarging the stock. Slide 12 expects imaginative AI use to
do it ("Once we adopt AI more imaginatively, the research frontier of
mathematics will expand significantly"); the 2026-09-08 thread names it for new
advances in general (a tool's ability to "enlarge the radius of the sphere of
results one can plausibly reach"), though he notes for the current AI era "the
absence of any definitive such boundaries". In the model's terms that channel
acts through P₀ (`lifetime_yield_strictMono_stock`) or an inflow term
(`conservation_with_inflow`).

THE SECOND FINDING joins two sections of Part III of the AI-views page, whose
own headings are "Verification is the filter that makes an unreliable tool
useful" and, later in the same part, "Measure it honestly". The two demands are
one Bayes-precision identity read in two directions, and the identity is close
to definitional (p·c over p·c). A sound filter's accepted output is all good for
every nonzero base rate, so the PRECISION of that output says nothing about the
base rate (`one_filter_two_questions`). The base rate is not erased from
everything: it survives in the acceptance rate per attempt, p·c, which
determines it when the completeness c is known (`sound_acceptRate_injective`)
and can be read only against the number of attempts. The observed success rate
equals the true rate exactly when failures are reported in full (for a true
rate strictly between 0 and 1,
`reportedRate_eq_iff_full`), which formalizes the negative-results half of
slide 11's call for assessments "that fully report key statistics such as
resource consumption and negative results"; any known nonzero reporting rate
still recovers it (`reportedRate_injOn`); success-only reporting makes it
unrecoverable from the reported share (`success_only_reporting_uninformative`).
One formal reading of the resource-consumption half takes compute to be the
number of independent attempts against a sound verifier, the argument of
`searchSuccess` being the per-attempt verified-success probability p·c. A
success rate reported without that budget does not rank two generators: for any
budget and any per-attempt rate below one, a generator with any positive
per-attempt rate succeeds more often at some budget
(`more_compute_beats_better`, applied twice with the roles swapped). With a
nonzero budget known, the success rate determines p·c (`searchSuccess_injOn`),
hence p once c is known. Dollars per problem are not attempts: First Proof's
second batch records per-submission costs from 8 to 951 USD across systems and
problems (`firstProof_cost_spread_two_orders`,
`Validation/ProofEconomyTest.lean`).

Four rows are value judgements and point at the existing is→ought admission
rather than adding sorrys. Four are self-applied, two unflatteringly (as
recorded 2026-07-26, this repository had upstreamed nothing to another library;
this compilation, like the summary page it reads, is AI-drafted, but unlike that
page it has not been reviewed by its subject).
-/

/- PLAIN
A famous mathematician gave a talk called "Math 2.0" about what happens when machines make proofs cheap. This file sorts twenty-eight of his points (from the talk and from his own summary page) into seven trays: proved here; proved only about a simple model we had to build, so whether it applies depends on facts about the world; proved in an earlier paper; backed by data; true of this project; a value judgement no fact can settle; and not a mathematical claim at all. Two things stand out. In a simple model of his "renewable cycle", where every solved problem brings new problems, how fast problems get solved does not change how many are ever solved; only the starting pile and how many new problems each solution brings back do. That happens because the model assumes every problem is eventually solved, nothing new arrives from outside, and new problems come only from solutions. If a solution sooner is worth more than one later, the faster harvester's total is worth more, though it solves no more problems; let new problems also come from the work of trying, at a rate that does not keep up as solving speeds up (our reading of the talk's remark that what is learned while attempting a problem is often worth more than its solution), and speed hurts. And the sieve that makes a sloppy answer-machine useful (keep only checked answers) is the sieve that hides how sloppy the machine is from anyone who looks only at what comes out; you can still tell by counting how many tries it took, if you know how often the sieve throws out a good answer.
confidence: 84
breaks: the trays make the twenty-eight points look like independent items; several are the same argument in different clothes, the classifier is defined to give these answers, the "simple model" results depend on modelling choices that are ours, not his, and the speed result rests on the model's assumptions that every problem eventually gets solved, no new problems arrive from outside, and new problems come only from solutions; discounting does not change the count, only what the count is worth. Reading his "lessons learned while attempting to solve these problems" as new problems is our step, not his, and the speed-hurts result also assumes that the new problems from trying do not grow as fast as solving speeds up.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="8" width="30" height="8" rx="1.5" stroke="var(--text2)"/>
  <rect x="6" y="20" width="30" height="8" rx="1.5" stroke="var(--text2)"/>
  <rect x="6" y="32" width="30" height="8" rx="1.5" stroke="var(--text2)"/>
  <path d="M36 12 L 50 12" stroke="var(--green)"/>
  <path d="M36 24 L 50 30" stroke="var(--amber)"/>
  <path d="M36 36 L 50 48" stroke="var(--red)" stroke-dasharray="2.5 2"/>
  <polyline points="52,6 52,18 70,18 70,6" stroke="var(--green)" stroke-width="2"/>
  <polyline points="52,24 52,36 70,36 70,24" stroke="var(--amber)"/>
  <polyline points="52,42 52,54 70,54 70,42" stroke="var(--red)"/>
  <ellipse cx="40" cy="68" rx="18" ry="6" stroke="var(--blue)"/>
  <path d="M58 66 C 66 60, 64 74, 56 72" stroke="var(--green)" stroke-dasharray="2 2"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "The compiled source, 27 slides; every claim below cites its slide number (the PDF's page number). PDF metadata records compilation on 2026-10-10, the day after the lecture; announced as 'Machine Assisted Proof', retitled 'Math 2.0' per the summary page."

PAPER: Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, last updated 2026-10-09
  url: https://teorth.github.io/tao-web/ai-views.html
  "The page states it was 'compiled and drafted by an AI assistant (Claude) from Terence Tao's public writing, talks, and interviews, then reviewed and corrected by him'. Rows are drawn only from its Parts III and V and this header, and not from every section of those parts (see the module docstring's scope section); Parts I, II and IV are not compiled. Positions are cited to the page's Part and section. Words attributed to Tao are his, as the page quotes them; the page's own wording (this header, its section headings, framing words) is attributed to the page, and its paraphrases are marked as such (see row 28). The Mastodon threads below were fetched to check the quotations the register leans on."

PAPER: Tao, Mastodon threads (2025-07-25 red/blue teams; 2026-08-27 Simpson's paradox; 2026-09-02 non-renewable resource; 2026-09-07 ETP case study; 2026-09-08 the drinking-water-and-ocean analogy; 2026-10-06 the Math 1.0 follow-up cycle)
  url: https://mathstodon.xyz/@tao
  "Fetched 2026-10-11 through the public Mastodon API; quotations checked against the posts themselves. The 2026-09-02 thread is dated as the summary page dates it; its posts carry 2026-09-03 UTC timestamps. 'Drinking water beside an ocean' is the summary page's label for the 2026-09-08 thread, not Tao's wording. The 2026-09-05 bounded-gaps thread was not fetched; it is known here only through the summary page's paraphrase."

TEXTBOOK: Hume, A Treatise of Human Nature, Book III, Part I, Section I (1739-40)
  "The is/ought gap. The four permanentGap rows below are value judgements; they point at HonestGaps.is_implies_ought_gap, the library's marker for the admission (its literal type is provable with degenerate witnesses, as its CANDOR note records), and add no sorry."
-/

import PhysProof.Foundations.ProofEconomy.FilterPrecision
import PhysProof.Foundations.ProofEconomy.RedBlueTeam
import PhysProof.Foundations.ProofEconomy.Renewal
import PhysProof.Foundations.ProofEconomy.Frontier
import PhysProof.Foundations.ProofEconomy.LivingNetwork
import PhysProof.Foundations.Metatheory.TaoICM
import PhysProof.Foundations.Interpretability.VerificationAsymmetry
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.TaoMath2

Terence Tao's *Math 2.0* lecture (Caltech, 2026-10-09) and his AI-views
summary page compiled into a register of twenty-eight claims. Companion paper:
*Math 2.0, Compiled* (`Papers/math-2-0/`, V1.0, `/math-2-0`). Predecessor register:
`TaoICM.lean` (*Proof Indigestion, Compiled*).

## The twenty-eight claims and their verdicts

| # | Claim | Source | Verdict | Anchor |
|---|-------|--------|---------|--------|
| 1 | AI is disrupting mathematics | s2 | `outOfScope` | — |
| 2 | proof scarcity → proof abundance | s3, s6 | `modelledInHouse` | `bottleneck_migrates` |
| 3 | proofs can be checked mechanically (read: step-bounded certificates) | s4 | `provedEarlier` | `certificate_check_computable` |
| 4 | three features steered lab investment | s5–6 | `outOfScope` | — |
| 5 | capability is jagged | s7 | `modelledInHouse` | `jagged_capability` |
| 6 | difficulty is unbounded; frontiers expand | s8 | `provenInHouse` | `difficulty_unbounded`, `reach_extends_without_end`, `difficulty_unbounded_iff_infinite` |
| 7 | problem solving is a misaligned proxy | s9 | `modelledInHouse` | `tao_divergence` |
| 8 | blind optimization is harmful | s9 | `modelledInHouse` | `fast_harvester_eventually_trails` |
| 9 | reporting bias; report negatives and resources | s10–11 | `provenInHouse` | `success_only_reporting_uninformative`, `reportedRate_eq_iff_full`, `reportedRate_injOn`, `more_compute_beats_better`, `searchSuccess_injOn` |
| 10 | population surveys (ETP, IGP24) | s13–15 | `empiricallyAnchored` | `etp_edges_are_ordered_pairs` (`Validation/Math2Test.lean`) |
| 11 | problems are lighthouses | s16 | `modelledInHouse` | `contamination_lifetime_yield_lt_stock` |
| 12 | the renewable cycle | s17–19 | `modelledInHouse` | `lifetime_yield_independent_of_speed`, `conservation`, `discounted_yield_strictMono_speed`, `attempt_lifetime_yield_strictAnti_speed` |
| 13 | aligned applied solutions need judgement | s18–19 | `permanentGap` | `HonestGaps.is_implies_ought_gap` |
| 14 | a passed trial is not alignment | s20 | `modelledInHouse` | `precision_tendsto_zero_of_rare` |
| 15 | AI should strengthen human understanding | s21 | `permanentGap` | `HonestGaps.is_implies_ought_gap` |
| 16 | the living network | s22, s24 | `modelledInHouse` | `retraction_iff`, `no_circular_support` |
| 17 | large formal libraries | s22 | `selfApplied` | `physproof_canonicalized_results` (`Validation/ProofEconomyTest.lean`) |
| 18 | ablation and the neighbourhood of a theorem | s25 | `selfApplied` | `harvest_summable_iff`, `summable_and_nonneg_iff`, `formula_outlives_physics` |
| 19 | the bottleneck is imagination | s26 | `outOfScope` | — |
| 20 | verification is the filter | page III | `provenInHouse` | `precision_sound`, `searchSuccess_tendsto_one` |
| 21 | self-correction is risky | page III | `modelledInHouse` | `precision_uninformative`, `precision_lt_base_iff` |
| 22 | red team over blue team | page III | `provenInHouse` | `red_blue_dual`, `blue_insert_residual_eq_iff'`, `blue_insert_safe_of_covered` |
| 23 | the Simpson's-paradox variant | page V | `provenInHouse` | `tao_toy_snr_inverts`, `tao_toy_curation_81` |
| 24 | verification certifies the statement, not intent | page III | `empiricallyAnchored` | `spec_failure_is_not_negligible` (`Validation/VericodingTest.lean`) |
| 25 | a run of easy successes is a warning | page III | `selfApplied` | `make exfalso`, `make conditional-form` |
| 26 | promising problems are scarce | page V | `permanentGap` | `HonestGaps.is_implies_ought_gap` |
| 27 | priority to the first exposition | page V | `permanentGap` | `HonestGaps.is_implies_ought_gap` |
| 28 | the summary page is AI-drafted | page header | `selfApplied` | this module |

Distribution: **5 provenInHouse · 9 modelledInHouse · 1 provedEarlier ·
2 empiricallyAnchored · 4 selfApplied · 4 permanentGap · 3 outOfScope**
(`math2_claims_audit`). Fourteen rows rest on theorems in this tree: five under
a stated reading (`provenInHouse`) and nine only for a model whose decisive
parameter is an empirical premise (`modelledInHouse`). One more rests on an
earlier theorem under a stated reading (`provedEarlier`), and two rest on
recorded data (`empiricallyAnchored`).

## Scope of the register

Which sources supply rows is our choice, not a consequence of the sources. Rows
group the claims on the slides (a row may span several slides, and a slide may
give more than one row) and add selected claims from Part III ("How to deploy
it well") and Part V ("The bigger picture") of the summary page, plus the
page's header. Part V is where the page folds in the lecture ("Math 1.0 and
Math 2.0"), and Part III holds the verification, red-team and measurement
arguments that the register joins to the slides; but the lecture does not
repeat several of the page arguments taken here (the red-team and
Simpson's-paradox ones among them), and slides 4–7 also echo the page's Part I,
for instance its sections "Why mathematics is where AI's successes are
clearest" and "Artificial general cleverness, not general intelligence" (the
latter describes fallible methods that "succeed at non-trivial rates when
coupled with strong verification", in the page's wording: the mechanism rows 5
and 20 model). Parts I, II and IV of the page are not compiled, so their claims
are not rows even where a theorem in the tree bears on them.

Not every section of Parts III and V yields a row. In Part V, these sections
have none: "The ICM 2026 argument: a crisis of values, not of capability" (the
ICM lecture, compiled separately in `TaoICM`), "The journey, not just the
destination", "A new way of doing mathematics — 'big mathematics'", "The human
place: what mathematics is for", "On AI risk", "The meta-question: rethink it
ourselves, or a company will" and "In closing — embrace the complexity"
(headings as the page gives them, inner quotation marks made single). Sections
that do have rows also contain claims that are not compiled: in Part III, the
de Bruijn factor, trustless collaboration and the "unit tests" practice of
"Formalization and 'trustless,' industrial-scale collaboration" (rows 17, 24
and 25 take other points from it), and the benchmark-design claims of "Measure
it honestly"; in Part V, the "up for adoption" proposal of "Proof abundance:
from generation, to verification, to digestion", and the "negatively
correlated" answers and insight of "Answers versus insight".

Five kinds of slide statement are not rows:

* slide 9's closing sentence, "The future of mathematics — “Math 2.0” — will
  require both expanding the research frontier, while simultaneously
  decentering the traditional role of problem solving": the lecture's
  programme statement, a prescription like the proposals of slides 22–26
  rather than a claim (registered, it would be a value judgement, like
  row 15). Rows 7 and 8 register only the slide's first three sentences;
* slide 12's forecast ("Once we adopt AI more imaginatively, the research
  frontier of mathematics will expand significantly"), which the renewal
  discussion cites as the stock channel its model lacks;
* the programme proposals listed below;
* the claims about safe transfer to applied problems: slide 18's "the insights
  gained from solving pure math problems can be safely transferred to applied
  problems", and the end of the slide 19 sentence that row 12 quotes, where
  indiscriminate use also damages "safe transfer to messier, real-world
  applications". The renewal model has no applied side, and row 13 registers
  only the diagram's labels;
* slide 27's note that "AI was used to generate images and diagrams for this
  talk", a disclosure that sits beside row 28 and is not assessed here.

Apart from citing the existing is→ought admission
`HonestGaps.is_implies_ought_gap`, which is stated over
`PhysProof.Awareness.PhysicalAwareSystem` (`Awareness.Core` is imported
transitively, through `TaoICM` and `HonestGaps`), no AWARENESS or physics
anchor is touched: no claim in either source bears on them without forcing.

Slides 22–26 list programme items, which are proposals rather than claims.
Three of them are registered because each admits a checkable reading: the living
network (row 16, a support model of our own, hence `modelledInHouse`), large
formal libraries (row 17, assessed against this repository) and ablation and the
neighbourhood of a theorem (row 18, performed on this paper's own headline). The
others are not rows: open exposition problems, with the Caltech Mathathon
(slides 22–23); using AI to find and highlight new principles, methods, or
insights rather than merely new proofs (slide 22); tailored open-source math
models (slide 25); interactive, well-organized texts (slide 26); and analysing
the failure modes of mathematical models applied to real-world problems
(slide 26).

## Reading guide

**Every `*_exhibit` is a tautology of construction** (`classifyMath2Claim` is
defined to produce these verdicts). What is not: the bridge `example`s, which
typecheck against real theorems and prove every clause their docstrings name;
the two headline theorems `capability_drops_out` and
`one_filter_two_questions`; and the scope notes in each exhibit's docstring.
Anchors are bare declaration names or `make` targets. Names from
`PhysProof.ProofEconomy` resolve here as written; `certificate_check_computable`
and `certificate_search_uncomputable` are in `PhysProof.Interpretability`
(`Interpretability/VerificationAsymmetry.lean`); names cited from modules this
file does not import (the three table anchors in `Validation/`, and the
`Validation/` names cited in rows 9 and 10) are in namespace `PhysProof` and
carry their `Validation/` file beside them. This module adds no sorry and no
axiom.
-/

namespace PhysProof.Metatheory.TaoMath2

open PhysProof.ProofEconomy
open Filter Topology

/-! ## The twenty-eight claims and the seven verdicts -/

/-- The claims, slide order first, then the summary page. Constructor
    docstrings carry the claim; the exhibits carry the scope. -/
inductive Math2Claim
  /-- "The advent of modern AI tools is disrupting many long-established
      professions. My own field of mathematical research … has proven to be
      particularly susceptible to this type of disruption" (slide 2). -/
  | disruptionOfMathematics
  /-- Math 1.0 "operated under the assumption of proof scarcity" (slide 3); "we
      are now entering an era of proof abundance in mathematics" (slide 6). -/
  | scarcityToAbundance
  /-- Proofs are "objectively verifiable"; "it is even possible to mechanically
      check proofs by computer, if they are written in an appropriate proof
      assistant language (e.g., Lean)" (slide 4). -/
  | proofsAreMechanicallyCheckable
  /-- Verifiability, digitizability and large high-quality data sets made
      mathematics amenable to machine learning, so "Frontier AI labs have thus
      prioritized advances in mathematical problem-solving capability, ahead of
      other applications which lack one or more of the above three features"
      (slides 5–6). -/
  | threeFeaturesSteeredInvestment
  /-- Given "sufficient compute and access to frontier AI models", "one can now
      obtain solutions to many open problems that were previously thought
      difficult", which is "in stark contrast to current AI performance on
      tasks which are subjective, dependent on real world interactions, or for
      which data is scarce"; "AI performance is thus extremely jagged:
      astounding in some directions, while inadequate in others. This is true
      both within mathematics, and more broadly" (slide 7). -/
  | capabilityIsJagged
  /-- "the space of mathematical problems remains infinite; and the difficulty
      level of such problems is unbounded. Because of this, the future
      frontiers of mathematics will always continue to expand" (slide 8). -/
  | difficultyIsUnbounded
  /-- Problem solving "is only a proxy for more valuable long-term goals. This
      proxy was largely accurate in the era of proof scarcity, but has become
      misaligned in the era of proof abundance" (slide 9). -/
  | problemSolvingIsAMisalignedProxy
  /-- "Further blind optimization of problem-solving alone is now actively
      harmful to the long-term health of mathematics" (slide 9). -/
  | blindOptimizationIsHarmful
  /-- Slide 10, titled "Reporting bias": a survivorship-bias diagram (an
      aircraft marked with the hits on planes that returned) above the caption
      "Wow, all the math problems I am seeing on social media are being solved
      by AI!". Slide 11 calls for assessments of AI capability "that fully
      report key statistics such as resource consumption and negative
      results", which "are urgently needed". -/
  | reportingBias
  /-- With large-scale data sets "one can perform new types of experimental
      mathematics: 'population surveys' rather than 'case studies'" (slide 13):
      the Equational Theories Project settled "over 22 million true/false
      statements" (slide 14), and IGP24 sought polynomials for "each of the
      25,000 possible Galois groups" at degree 24 (slide 15). -/
  | populationSurveys
  /-- Open problems serve as "lighthouses"; "reaching these lighthouses
      prematurely by automated tools can disrupt the exploration of the paths
      not taken, and sterilize the surrounding field" (slide 16). -/
  | problemsAreLighthouses
  /-- "Open problems are solved in a renewable cycle"; "Indiscriminate use of AI
      to solve problems in a non-renewable fashion damages the long-term health
      and progress of the field" (slides 17–19). -/
  | renewableCycle
  /-- The diagram's labels: pure math solutions are labelled "(objectively
      verifiable)"; aligned applied math solutions are labelled "(requires
      subjective judgement)" (slides 18–19; the label recurs on slide 21). -/
  | alignedAppliedNeedsJudgement
  /-- The thought experiment: an AI prompted to "find a cure for cancer that
      passes a stage 3 clinical trial" produces a cocktail whose model
      prediction "is confirmed in Lean" and which "indeed passes a stage 3
      trial" — "Could the AI solution to the prompt be somehow misaligned by
      exploiting a weakness in the trial process?" (slide 20). -/
  | trialPassingIsNotAlignment
  /-- "The more sustainable 'Math 2.0' use of AI would be to strengthen all the
      ways in which human understanding interacts with mathematics"
      (slide 21). -/
  | strengthenHumanUnderstanding
  /-- "Collating many research papers into a larger living network" (slide 22);
      the IEANTN as a living "spreadsheet" combining "a large number of
      interconnected results in explicit analytic number theory, that can be
      updated in real time by adding results to, or removing from, the
      network" (slide 24). -/
  | livingNetwork
  /-- "Creation of large, high-quality libraries of formal mathematics, such as
      Mathlib" (slide 22). -/
  | formalLibraries
  /-- "'Ablation studies': taking an already proved theorem and seeing whether
      it can still be proved after removing some key theories or inputs";
      "Automatically exploring the 'neighborhood of a theorem': seeing what
      conclusions one can still salvage when one modifies or drops hypotheses"
      (slide 25). -/
  | ablationAndNeighbourhood
  /-- "The primary bottleneck to achieving 'Math 2.0' is not technology, or
      even institutional culture. It is imagination" (slide 26). -/
  | imaginationIsTheBottleneck
  /-- Summary page, Part III, under its heading "Verification is the filter
      that makes an unreliable tool useful". In the page's framing, the most
      promising uses of AI, in Tao's words as the page quotes them, "come from
      combining them with more traditional and reliable verification methods,
      in order to filter out hallucinations that would otherwise render the AI
      output useless". -/
  | verificationIsTheFilter
  /-- Summary page, Part III, quoting Tao: "Relying on these tools to
      compensate for their own mistakes is quite risky and can amplify the
      weaknesses of such tools, such as hallucination, sycophancy, or lack of
      grounding." -/
  | selfCorrectionIsRisky
  /-- The 2025-07-25 thread, summarized in Part III of the page: "The output of
      a blue team is only as strong as its weakest link"; "the contributions to
      a red team can often be additive" (the page paraphrases this as "is
      additive"); "The nature of these teams mirror each other; mathematicians
      would call them 'dual'" (post 1/3); and "'blue team' AI use should only
      be permitted up to the capability of one's 'red team' to catch and
      correct any errors generated" (post 3/3). -/
  | redTeamOverBlueTeam
  /-- Summary page, Part V, and the 2026-08-27 thread: "a variant of Simpson's
      paradox" (Tao's wording): an advance can "improve the quality and volume
      of each individual's output, and yet the average quality
      (signal-to-noise ratio) of the aggregate output can deteriorate". -/
  | simpsonVariant
  /-- Summary page, Part III: "verification certifies the formal statement,
      not that it matches intent — so human review is reduced, not
      eliminated" (the page's paraphrase). -/
  | specCertifiedNotIntent
  /-- Summary page, Part III: models "will cheerfully prove spectacular results
      from a subtly mis-stated hypothesis, so a sudden run of easy successes is
      itself the warning sign" (the page's paraphrase of the May 2026 ICERM
      talk, from auto-generated captions). -/
  | easySuccessesAreAWarning
  /-- Summary page, Part V, and the 2026-09-08 thread: "a country or region can
      suffer a critical shortage of drinking water while simultaneously being
      surrounded by a massive ocean"; "it is now the identification of a
      promising problem which is the scarce and precious resource". -/
  | promisingProblemsAreScarce
  /-- Summary page, Part V: priority should go to the first "publicly available
      scientific exposition", the effective date being the latest of the
      preprint and exposition dates and, once autoformalization is routine,
      the formalization date (the page's paraphrase of the 2026-08-06
      posts). -/
  | priorityToFirstExposition
  /-- The summary page's own header: it "was compiled and drafted by an AI
      assistant (Claude) from Terence Tao's public writing, talks, and
      interviews, then reviewed and corrected by him". -/
  | summaryIsAIDrafted
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The seven registers. -/
inductive Math2Verdict
  /-- Under the reading stated in the exhibit, the claim is a theorem here. -/
  | provenInHouse
  /-- A theorem about a model, or a modelling choice, that Tao does not state;
      the claim's force depends on an empirical premise named in the exhibit. -/
  | modelledInHouse
  /-- Already a theorem in the tree, from an earlier companion paper, under the
      reading stated in the exhibit. -/
  | provedEarlier
  /-- Supported by recorded data, not proved. -/
  | empiricallyAnchored
  /-- True of this repository, recorded against its own record. -/
  | selfApplied
  /-- A value judgement: the existing is→ought admission, no new sorry. -/
  | permanentGap
  /-- Not a mathematical claim (sociology, forecast, diagnosis). -/
  | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The classifier. TAUTOLOGY OF CONSTRUCTION. -/
def classifyMath2Claim : Math2Claim → Math2Verdict
  | .disruptionOfMathematics           => .outOfScope
  | .scarcityToAbundance               => .modelledInHouse
  | .proofsAreMechanicallyCheckable    => .provedEarlier
  | .threeFeaturesSteeredInvestment    => .outOfScope
  | .capabilityIsJagged                => .modelledInHouse
  | .difficultyIsUnbounded             => .provenInHouse
  | .problemSolvingIsAMisalignedProxy  => .modelledInHouse
  | .blindOptimizationIsHarmful        => .modelledInHouse
  | .reportingBias                     => .provenInHouse
  | .populationSurveys                 => .empiricallyAnchored
  | .problemsAreLighthouses            => .modelledInHouse
  | .renewableCycle                    => .modelledInHouse
  | .alignedAppliedNeedsJudgement      => .permanentGap
  | .trialPassingIsNotAlignment        => .modelledInHouse
  | .strengthenHumanUnderstanding      => .permanentGap
  | .livingNetwork                     => .modelledInHouse
  | .formalLibraries                   => .selfApplied
  | .ablationAndNeighbourhood          => .selfApplied
  | .imaginationIsTheBottleneck        => .outOfScope
  | .verificationIsTheFilter           => .provenInHouse
  | .selfCorrectionIsRisky             => .modelledInHouse
  | .redTeamOverBlueTeam               => .provenInHouse
  | .simpsonVariant                    => .provenInHouse
  | .specCertifiedNotIntent            => .empiricallyAnchored
  | .easySuccessesAreAWarning          => .selfApplied
  | .promisingProblemsAreScarce        => .permanentGap
  | .priorityToFirstExposition         => .permanentGap
  | .summaryIsAIDrafted                => .selfApplied

/-! ## The two headline theorems -/

/-- **Capability drops out.** In our renewal model of the cycle on slides
    17–19, with renewal credited per solved problem and an undiscounted
    infinite-horizon total, the harvest speed — the quantity we take AI
    capability to raise (capability as speed, not reach) — cancels out of a
    field's lifetime yield: any two admissible speeds solve the same total, and
    that total is `P₀ / (1 − r)`.

    That is the headline's scope; outside it the sign of speed's effect
    changes (the row 12 scope bridges below). Discount the total and speed
    helps: for `0 < δ < 1`, a positive stock and admissible
    speeds `s < s'`, the faster harvester's discounted yield is strictly larger
    (`discounted_yield_strictMono_speed`). Credit renewal to attempting, `a > 0`
    follow-ups per open problem per step (our reading of slide 16's "The
    lessons learned while attempting to solve these problems" and of the
    2026-09-07 post), and speed hurts: at a fixed `r` and a fixed attempt rate
    `a`, for a positive stock and speeds `s < s'` in the band
    `0 < s(1−r) − a < 2`, the faster harvester's undiscounted lifetime sum is
    strictly smaller (`attempt_lifetime_yield_strictAnti_speed`; the sums count
    problems solved only where `0 ≤ s ≤ 1` and `s(1−r) − a ≤ 1`,
    `physicalA_iff` in `Renewal.lean`). That result holds `a` fixed, as the
    cancellation holds `r` fixed: by `attempt_effective_renewal` the closed
    form depends on speed only through `a/s`. For the undiscounted total,
    where renewal comes from decides the sign of speed's effect.

    The cancellation is conservation, not a property of proportional
    harvesting: (1 − r) times the cumulative harvest is the initial pool minus
    the current one for ANY harvest sequence obeying the update rule
    (`conservation`), so for `r ≠ 1` any schedule that drains the pool, at any
    speed, has cumulative harvest tending to `P₀ / (1 − r)`
    (`lifetime_yield_of_drain`). The result rests on the model's assumptions:
    every problem is eventually solved, the stock `P₀` is fixed with no inflow
    except the follow-ups of solved problems (no renewal from attempts), the
    horizon is infinite and undiscounted, and `r` does not depend on speed.
    With the stock fixed, renewal decides how many; for `r < 1`, where the
    faster harvester's pool stays non-negative, it is never behind at any step
    (`faster_ahead_at_every_step`), the sense in which speed decides when.

    The ICM register found that the Working Hypothesis supplies only the
    antecedent of the indigestion argument
    (`TaoICM.analysis_orthogonal_to_capability`); here the speed parameter does
    not appear in the value of the lifetime yield, `P₀ / (1 − r)`. -/
theorem capability_drops_out {P₀ s s' r : ℝ}
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t = P₀ / (1 - r) ∧
    ∑' t, harvest P₀ s' r t = ∑' t, harvest P₀ s r t :=
  ⟨lifetime_yield_eq h₀ h₂, (lifetime_yield_independent_of_speed h₀ h₂ h₀' h₂').symm⟩

/-- **One filter, two questions.** A sound verifier makes the accepted output
    of any generator with a nonzero success rate all good (the usefulness of
    verification, summary page Part III), and for the same reason the PRECISION
    of the accepted output is identical for every nonzero success rate, so it
    cannot measure capability (slides 10–11). The identity is close to
    definitional (`p·c / (p·c) = 1`).

    The base rate is erased from the output's precision, not from everything:
    for a known completeness `c`, the acceptance rate per attempt, `p·c`,
    determines it (third conjunct, `sound_acceptRate_injective`: injective in
    `p` at the fixed `c ≠ 0`), but reading it needs the attempt count, the
    denominator. With failure reports: for a true rate strictly between 0 and
    1, the observed rate equals the true rate exactly when failures are
    reported in full (fourth conjunct, `reportedRate_eq_iff_full`; slide 11's
    negative-results half, its resource-consumption half being row 9's
    `more_compute_beats_better`). Success-only reporting makes the rate
    unrecoverable from the reported share
    (`success_only_reporting_uninformative`); any known nonzero
    reporting rate still recovers it (`reportedRate_injOn`, row 9's bridge).
    Full reporting is the direct case, not the only one. -/
theorem one_filter_two_questions {p p' c : ℝ} (hp : 0 < p) (hp1 : p < 1) (hp' : 0 < p')
    (hc : 0 < c) :
    precision p c 0 = 1 ∧ precision p c 0 = precision p' c 0 ∧
    Function.Injective (fun x => acceptRate x c 0) ∧
    (∀ q, 0 ≤ q → q ≤ 1 → (reportedRate p q = p ↔ q = 1)) :=
  ⟨precision_sound hp hc, sound_filter_erases_base_rate hp hp' hc,
   sound_acceptRate_injective hc.ne',
   fun _ hq0 hq1 => reportedRate_eq_iff_full hp hp1 hq0 hq1⟩

/-! ## Bridges: the verdicts backed by theorems

Each bridge proves every clause its docstring names. -/

/-- Row 2 (modelledInHouse): what changes in throughput if generation outruns
    a fixed downstream capacity. Below the downstream capacity, throughput is
    generation's; at or above it, throughput is the downstream capacity however
    far generation rises (`bottleneck_migrates`, `Pipeline.lean`,
    *Proof Indigestion*). -/
example (g d : ℝ) :
    (g ≤ d → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = g) ∧
    (d ≤ g → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = d) ∧
    (∀ g' : ℝ, d ≤ g' →
      (Net.series (.stage "generation" g') (.stage "downstream" d)).capacity = d) :=
  bottleneck_migrates g d

/-- Row 3 (provedEarlier, under its stated reading): checking a step-bounded
    certificate for `Nat.Partrec.Code` (a fuel bound with the value of
    `evaln`) is computable (`Interpretability/VerificationAsymmetry.lean`,
    *The Extractable Fraction*). -/
example : Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ =>
    Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) :=
  PhysProof.Interpretability.certificate_check_computable

/-- Row 5 (modelledInHouse): with the generator fixed, retries against a sound
    and complete verifier (`searchSuccess`, completeness one) drive success to
    one and beat the base rate from the second attempt on; a single
    undiscriminating acceptance step returns the base rate exactly; against
    a sound verifier of completeness `c ∈ (0, 1]` the limit still holds; but
    the second-attempt comparison can fail: at `p = 1/2`, `c = 1/4`, two
    attempts succeed with probability 15/64, below the base rate. -/
example {p c : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hc0 : 0 < c) (hc1 : c ≤ 1) :
    (Tendsto (searchSuccess p) atTop (𝓝 1) ∧ (∀ k, 2 ≤ k → p < searchSuccess p k) ∧
      (∀ a : ℝ, a ≠ 0 → precision p a a = p)) ∧
    Tendsto (searchSuccess (p * c)) atTop (𝓝 1) ∧
    (searchSuccess (1 / 2 * (1 / 4)) 2 = 15 / 64 ∧ searchSuccess (1 / 2 * (1 / 4)) 2 < 1 / 2) :=
  ⟨jagged_capability hp0 hp1, searchSuccess_incomplete_tendsto_one hp0 hp1.le hc0 hc1,
   by constructor <;> norm_num [searchSuccess]⟩

/-- Row 6 (provenInHouse, for shortest-proof length over a finite alphabet):
    unbounded difficulty is equivalent to infinitely many provable statements,
    and then the reach extends without end; and the reach extending without
    end is itself equivalent to the same antecedent
    (`reach_extends_iff_infinite`). Under this reading, in which the budget
    stands in for time and "expand" means that beyond every budget there is
    something new to reach, the three clauses of slide 8 are mutually
    equivalent: one fact. Read in time, expansion adds a premise (the next
    bridge). -/
example {α S : Type*} [Finite α] {concl : List α → Option S} :
    ((∀ k, ∃ s, Provable concl s ∧ ¬ ProvableWithin concl k s) ↔
      {s | Provable concl s}.Infinite) ∧
    ({s | Provable concl s}.Infinite → ∀ k, ∃ k' > k, ∃ s,
      ProvableWithin concl k' s ∧ ¬ ProvableWithin concl k s) ∧
    ((∀ k, ∃ k' > k, ∃ s, ProvableWithin concl k' s ∧ ¬ ProvableWithin concl k s) ↔
      {s | Provable concl s}.Infinite) :=
  ⟨difficulty_unbounded_iff_infinite, fun hinf k => reach_extends_without_end hinf k,
   reach_extends_iff_infinite⟩

/-- Row 6, read in time: with the budget at time `t` given by a schedule, and a
    system proving infinitely many statements over a finite alphabet, the
    schedule reaches every provable statement exactly when it is unbounded
    (`schedule_reaches_all_iff_unbounded`), and under a schedule bounded by `B`
    infinitely many provable statements stay unreached at every time
    (`bounded_schedule_misses_infinitely_many`). That budgets grow without
    bound is a premise about future effort and capability, not derived. -/
example {α S : Type*} [Finite α] {concl : List α → Option S}
    (hinf : {s | Provable concl s}.Infinite) (budget : ℕ → ℕ) :
    ((∀ s, Provable concl s → ∃ t, ProvableWithin concl (budget t) s) ↔
      ∀ k, ∃ t, k ≤ budget t) ∧
    (∀ B : ℕ, (∀ t, budget t ≤ B) →
      {s | Provable concl s ∧ ∀ t, ¬ ProvableWithin concl (budget t) s}.Infinite) :=
  ⟨schedule_reaches_all_iff_unbounded hinf budget,
   fun B hB => bounded_schedule_misses_infinitely_many hinf budget B hB⟩

/-- Row 6, the limits of the reading: over an infinite alphabet a system can
    prove infinitely many statements with bounded difficulty (so infinite →
    unbounded, `difficulty_unbounded`, needs the finite alphabet, while
    unbounded → infinite holds over any alphabet, `unbounded_imp_infinite`,
    proved here for arbitrary `α` and `S` with no finiteness assumption); a
    system that satisfies the antecedent can reach nothing new at every odd
    budget; and the antecedent says only that the system has infinitely many
    distinct outputs, over any alphabet (`provable_infinite_iff_range_infinite`). -/
example {α S : Type*} :
    ({n | Provable natConcl n}.Infinite ∧
      ¬ ∀ k, ∃ n, Provable natConcl n ∧ ¬ ProvableWithin natConcl k n) ∧
    (∀ concl : List α → Option S,
      (∀ k, ∃ s, Provable concl s ∧ ¬ ProvableWithin concl k s) →
        {s | Provable concl s}.Infinite) ∧
    ({n | Provable evenConcl n}.Infinite ∧
      (∀ k, ∃ n, Provable evenConcl n ∧ ¬ ProvableWithin evenConcl k n) ∧
      ∀ m, {n | ProvableWithin evenConcl (2 * m + 1) n ∧
        ¬ ProvableWithin evenConcl (2 * m) n} = ∅) ∧
    (∀ concl : List α → Option S,
      {s | Provable concl s}.Infinite ↔ (Set.range concl).Infinite) :=
  ⟨natConcl_infinite_not_unbounded, fun _ h => unbounded_imp_infinite h,
   evenConcl_in_scope_but_stalls, provable_infinite_iff_range_infinite⟩

/-- Row 7 (modelledInHouse): one constructed witness. Two goals (a raw count
    and a tent-shaped value) share the maximizer 1 on the historical regime
    `[0, 1]`, and no faithful scalar proxy for the pair attains a maximum on
    the extended regime `[0, 2]` (`Goodhart.lean`, *Proof Indigestion*). -/
example :
    (∀ i, IsMaxOn (twoGoals i) naturalRegime 1) ∧
    (∀ p : ℝ → ℝ, FaithfulProxy p twoGoals extendedRegime →
      ¬ ∃ x ∈ extendedRegime, IsMaxOn p extendedRegime x) :=
  tao_divergence

/-- Row 8 (modelledInHouse): of two admissible harvesters, if the one that
    renews less (`r' < r`) is also faster (`s < s'`), it leads at the first
    step and trails in the lifetime total (`fast_low_renewal_crossover`; the
    speed ordering guards only this conjunct); and, with no speed ordering
    assumed, the one that renews less trails in the cumulative count from some
    step on, forever (`fast_harvester_eventually_trails`). -/
example {P₀ s s' r r' : ℝ} (hP : 0 < P₀) (hr : r' < r) (hr1 : r < 1)
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r')) (h₂' : s' * (1 - r') < 2) :
    (s < s' → harvest P₀ s r 0 < harvest P₀ s' r' 0 ∧
      ∑' t, harvest P₀ s' r' t < ∑' t, harvest P₀ s r t) ∧
    ∀ᶠ n in atTop, ∑ t ∈ Finset.range n, harvest P₀ s' r' t <
      ∑ t ∈ Finset.range n, harvest P₀ s r t :=
  ⟨fun hs => fast_low_renewal_crossover hP hs hr hr1 h₀ h₂ h₀' h₂',
   fast_harvester_eventually_trails hP hr hr1 h₀ h₂ h₀' h₂'⟩

/-- Row 9 (provenInHouse), negative results: success-only reporting reads one,
    hence the same, for every nonzero true rate; partial reporting never reads
    below the true rate; for a true rate strictly between 0 and 1 the observed
    rate is the true rate iff failures are reported in full; and any known
    nonzero reporting rate keeps the true rate recoverable. Resource
    consumption, read as the number of independent attempts against a sound
    verifier (the argument of `searchSuccess` is the per-attempt
    verified-success probability, `p·c` for completeness `c`): for any budget
    and any per-attempt rate below one, a generator with any per-attempt rate
    in `(0, 1]` succeeds more often at some budget
    (`more_compute_beats_better`); and with a nonzero budget known, the success
    rate determines the per-attempt rate on `(−∞, 1]` (`searchSuccess_injOn`). -/
example {p p' : ℝ} (hp : 0 < p) (hp1 : p < 1) (hp' : 0 < p') :
    (reportedRate p 0 = 1 ∧ reportedRate p 0 = reportedRate p' 0 ∧
      (∀ q, 0 ≤ q → q ≤ 1 → p ≤ reportedRate p q) ∧
      (∀ q, 0 ≤ q → q ≤ 1 → (reportedRate p q = p ↔ q = 1)) ∧
      (∀ q, 0 < q → Set.InjOn (fun x => reportedRate x q) (Set.Icc 0 1))) ∧
    (∀ x y : ℝ, 0 < x → x ≤ 1 → y < 1 → ∀ k : ℕ, ∃ k', searchSuccess y k < searchSuccess x k') ∧
    (∀ k : ℕ, k ≠ 0 → Set.InjOn (fun x => searchSuccess x k) (Set.Iic 1)) :=
  ⟨⟨success_only_reporting hp, success_only_reporting_uninformative hp hp',
    fun _ hq0 hq1 => le_reportedRate hp hp1 hq0 hq1,
    fun _ hq0 hq1 => reportedRate_eq_iff_full hp hp1 hq0 hq1,
    fun _ hq => reportedRate_injOn hq⟩,
   fun _ _ hx0 hx1 hy k => more_compute_beats_better hx0 hx1 hy k,
   fun _ hk => searchSuccess_injOn hk⟩

/-- Row 11 (modelledInHouse): with a renewal factor below zero (each solution
    also spoiling other open problems, our reading), an admissible harvester's
    lifetime yield is strictly below the initial stock; with pure mining
    (`r = 0`) it is exactly the stock. -/
example {P₀ s r : ℝ} (hP : 0 < P₀) (hr : r < 0)
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) (hs0 : 0 < s) (hs2 : s < 2) :
    ∑' t, harvest P₀ s r t < P₀ ∧ ∑' t, harvest P₀ s 0 t = P₀ :=
  ⟨contamination_lifetime_yield_lt_stock hP hr h₀ h₂, mining_lifetime_yield_eq_stock hs0 hs2⟩

/-- Row 12 (modelledInHouse): the cancellation is conservation. For any pool
    and harvest sequences obeying the update rule, (1 − r) times the cumulative
    harvest is the initial pool minus the current one, and if the pool drains,
    the cumulative harvest tends to `P 0 / (1 − r)`, whatever the schedule. -/
example {r : ℝ} (hr : r ≠ 1) (P h : ℕ → ℝ)
    (hrec : ∀ t, P (t + 1) = P t - h t + r * h t) :
    (∀ n, (1 - r) * ∑ t ∈ Finset.range n, h t = P 0 - P n) ∧
    (Tendsto P atTop (𝓝 0) →
      Tendsto (fun n => ∑ t ∈ Finset.range n, h t) atTop (𝓝 (P 0 / (1 - r)))) :=
  ⟨conservation P h hrec, lifetime_yield_of_drain hr P h hrec⟩

/-- Row 12, the sense in which speed decides "when": for `r < 1`, where the
    faster harvester's pool stays non-negative, it is never behind at any step, and
    with a positive stock and `s < s'` it is strictly ahead from step 1; in the
    alternating band it can be strictly behind (speed 3/2 against speed 1 at
    `r = 0`, after two steps). -/
example {P₀ s s' r : ℝ} (hP : 0 ≤ P₀) (hr : r < 1) (hss : s ≤ s')
    (h1' : s' * (1 - r) ≤ 1) :
    (∀ n, ∑ t ∈ Finset.range n, harvest P₀ s r t ≤ ∑ t ∈ Finset.range n, harvest P₀ s' r t) ∧
    (0 < P₀ → s < s' → ∀ n, 1 ≤ n →
      ∑ t ∈ Finset.range n, harvest P₀ s r t < ∑ t ∈ Finset.range n, harvest P₀ s' r t) ∧
    ∑ t ∈ Finset.range 2, harvest 1 (3 / 2) 0 t < ∑ t ∈ Finset.range 2, harvest 1 1 0 t :=
  ⟨faster_ahead_at_every_step hP hr hss h1',
   fun hP' hs _ hn => faster_strictly_ahead hP' hr hs h1' hn,
   faster_behind_in_alternating_band⟩

/-- Row 12, the headline's scope: discount the total and speed helps. For a
    discount factor `0 < δ < 1`, a positive stock and admissible speeds
    `s < s'`, the faster harvester's discounted lifetime yield is strictly
    larger (`discounted_yield_strictMono_speed`); undiscounted, the two totals
    are equal (`lifetime_yield_independent_of_speed`). -/
example {P₀ s s' r δ : ℝ} (hP : 0 < P₀) (hδ0 : 0 < δ) (hδ1 : δ < 1) (hss : s < s')
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, δ ^ t * harvest P₀ s r t < ∑' t, δ ^ t * harvest P₀ s' r t ∧
    ∑' t, harvest P₀ s' r t = ∑' t, harvest P₀ s r t :=
  ⟨discounted_yield_strictMono_speed hP hδ0 hδ1 hss h₀ h₂ h₀' h₂',
   (lifetime_yield_independent_of_speed h₀ h₂ h₀' h₂').symm⟩

/-- Row 12, the headline's scope: credit renewal to attempting and speed hurts.
    With `a > 0` follow-ups per open problem per step (our reading of slide 16
    and the 2026-09-07 post), a positive stock, a fixed `r`, a fixed attempt
    rate `a` (the same at both speeds) and speeds `s < s'` in the band
    `0 < s(1−r) − a < 2`, the faster harvester's lifetime sum is strictly
    smaller (`attempt_lifetime_yield_strictAnti_speed`; where these sums count
    problems solved is not proved here, see the row 12 exhibit); for `s ≠ 0`
    the closed form is the per-solution formula at the effective renewal
    factor `r + a/s` (`attempt_effective_renewal`), so speed enters it only
    through `a/s`; and at any speed `u` the attempt pool never shrinks iff
    `u(1−r) ≤ a` (`attempt_renewable_iff`), so at a fixed `r < 1` and `a > 0`
    the same field's pool never shrinks at low speed and shrinks at high
    speed. -/
example {P₀ s s' r a : ℝ} (hP : 0 < P₀) (ha : 0 < a) (hss : s < s')
    (h₀ : 0 < s * (1 - r) - a) (h₂ : s * (1 - r) - a < 2)
    (h₀' : 0 < s' * (1 - r) - a) (h₂' : s' * (1 - r) - a < 2) :
    ∑' t, harvestA P₀ s' r a t < ∑' t, harvestA P₀ s r a t ∧
    (s ≠ 0 → s * P₀ / (s * (1 - r) - a) = P₀ / (1 - (r + a / s))) ∧
    (∀ u : ℝ, (∀ t, poolA P₀ u r a t ≤ poolA P₀ u r a (t + 1)) ↔ u * (1 - r) ≤ a) :=
  ⟨attempt_lifetime_yield_strictAnti_speed hP ha hss h₀ h₂ h₀' h₂',
   fun hs => attempt_effective_renewal hs, fun _ => attempt_renewable_iff hP⟩

/-- Row 12, the channel the headline holds fixed: a larger initial stock gives
    a strictly larger lifetime yield at the same renewal factor `r < 1`,
    whatever the two admissible speeds. -/
example {P₀ P₀' s s' r : ℝ} (hr : r < 1) (hPP : P₀ < P₀')
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t < ∑' t, harvest P₀' s' r t :=
  lifetime_yield_strictMono_stock hr hPP h₀ h₂ h₀' h₂'

/-- Row 14 (modelledInHouse): if genuine cures become rare among the
    candidates (our premise), the share of genuine cures among the passers of a
    trial with a fixed nonzero false-pass rate tends to zero: the passes become
    almost all false passes. -/
example (c : ℝ) {ε : ℝ} (hε : 0 < ε) : Tendsto (fun p => precision p c ε) (𝓝 0) (𝓝 0) :=
  precision_tendsto_zero_of_rare c hε

/-- Row 16 (modelledInHouse): in the support model (one premise set per
    result, no negative information), adding results never removes support;
    removing `x` unsupports exactly the dependents of `x`; and no result on a
    cycle of premises is supported, whatever is present. -/
example {R : Type*} {deps : R → Set R} {A : Set R} {x r : R} :
    (∀ A' : Set R, A ⊆ A' → Supported deps A r → Supported deps A' r) ∧
    (Supported deps A r →
      (¬ Supported deps (A \ {x}) r ↔ Relation.ReflTransGen (DependsOn deps) r x)) ∧
    (Relation.TransGen (fun d r => DependsOn deps r d) r r → ¬ Supported deps A r) :=
  ⟨fun _ hA hs => Supported.mono hA hs, retraction_iff, no_circular_support⟩

/-- Row 18 (selfApplied): the neighbourhood exploration of this paper's own
    headline, in general. For a positive stock and a nonzero speed, the
    summability region `0 < s(1−r) < 2` is sharp, the pool stays non-negative
    exactly on `s(1−r) ≤ 1`, and the two regions meet exactly in
    `0 < s(1−r) ≤ 1`. -/
example {P₀ s r : ℝ} (hP : 0 < P₀) (hs : s ≠ 0) :
    (Summable (harvest P₀ s r) ↔ 0 < s * (1 - r) ∧ s * (1 - r) < 2) ∧
    ((∀ t, 0 ≤ pool P₀ s r t) ↔ s * (1 - r) ≤ 1) ∧
    ((Summable (harvest P₀ s r) ∧ ∀ t, 0 ≤ pool P₀ s r t) ↔
      0 < s * (1 - r) ∧ s * (1 - r) ≤ 1) :=
  ⟨harvest_summable_iff (mul_ne_zero hs hP.ne'), pool_nonneg_iff hP, summable_and_nonneg_iff hP hs⟩

/-- Row 18, the counter-models: the harvest fails to be summable at both edges
    of the summability region; at `s = 1, r = −1/2` (inside it, outside the
    non-negative-pool region) the formula still sums while the pool goes
    negative; and at `s = 1, r = 1` the pool stays non-negative with no finite
    total. Neither region contains the other. -/
example : ¬ Summable (harvest 1 1 1) ∧ ¬ Summable (harvest 1 1 (-1)) ∧
    (¬ (∀ t, 0 ≤ pool 1 1 (-1 / 2) t) ∧ HasSum (harvest 1 1 (-1 / 2)) (1 / (1 - (-1 / 2)))) ∧
    ((∀ t, 0 ≤ pool 1 1 1 t) ∧ ¬ Summable (harvest 1 1 1)) :=
  ⟨not_summable_at_lower_edge, not_summable_at_upper_edge, formula_outlives_physics,
   nonneg_pool_without_summability⟩

/-- Row 18, the two bands in general: for a positive stock, the band
    `1 < s(1−r) < 2` is summable, with sum `P₀ / (1 − r)`, while the pool goes
    negative; for a positive stock and a nonzero speed, `s(1−r) ≤ 0` gives a
    non-negative pool and no finite total; and at speed 0 the harvest sums to
    0, which is why the nonzero speed is needed. -/
example {P₀ s r : ℝ} (hP : 0 < P₀) (hs : s ≠ 0) :
    (1 < s * (1 - r) → s * (1 - r) < 2 →
      ¬ (∀ t, 0 ≤ pool P₀ s r t) ∧ HasSum (harvest P₀ s r) (P₀ / (1 - r))) ∧
    (s * (1 - r) ≤ 0 → (∀ t, 0 ≤ pool P₀ s r t) ∧ ¬ Summable (harvest P₀ s r)) ∧
    HasSum (harvest P₀ 0 r) 0 :=
  ⟨fun h₁ h₂ => summable_with_negative_pool hP h₁ h₂,
   fun h => nonneg_pool_not_summable_of_nonpos hP hs h, zero_speed_hasSum P₀ r⟩

/-- Row 18, a flagged binder the statement needs: `make unused-hyp` flags
    `hss : s ≤ s'` of `faster_ahead_at_every_step`, whose proof never names it
    (a tactic consumes it), yet without it the statement is false: at stock 1,
    `r = 0`, `s = 1` and `s' = 0` (which satisfy the other hypotheses), the
    first cumulative count after one step is 1 and the second is 0. -/
example : ¬ ∀ s s' : ℝ, s' * (1 - 0) ≤ 1 →
    ∑ t ∈ Finset.range 1, harvest 1 s 0 t ≤ ∑ t ∈ Finset.range 1, harvest 1 s' 0 t := by
  intro h
  have h1 := h 1 0 (by norm_num)
  norm_num [harvest, pool] at h1

/-- Row 20 (provenInHouse): a sound filter's accepted output is all good for
    every nonzero base rate, and retries against a sound and complete verifier
    drive success to one. -/
example {p c : ℝ} (hp0 : 0 < p) (hp1 : p ≤ 1) (hc : 0 < c) :
    precision p c 0 = 1 ∧ Tendsto (searchSuccess p) atTop (𝓝 1) :=
  ⟨precision_sound hp0 hc, searchSuccess_tendsto_one hp0 hp1⟩

/-- Row 21 (modelledInHouse): an undiscriminating check returns the base rate
    exactly ("quite risky", read as adding nothing); a check improves on the base
    rate iff it discriminates; and an anti-discriminating check (`c < ε`)
    pushes precision strictly below the base rate ("can amplify"). -/
example {p c ε a : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hc : 0 ≤ c) (hε : 0 ≤ ε)
    (hpos : 0 < c + ε) (ha : a ≠ 0) :
    precision p a a = p ∧ (p < precision p c ε ↔ ε < c) ∧ (precision p c ε < p ↔ c < ε) :=
  ⟨precision_uninformative p ha, base_lt_precision_iff hp0 hp1 hc hε,
   precision_lt_base_iff hp0 hp1 hc hε hpos⟩

/-- Row 22 (provenInHouse): one reading of Tao's "dual" (the residual is
    monotone in the blue team and antitone in the red team); a new builder
    leaves the residual unchanged iff the red team finds every flaw it adds
    beyond those already present; Tao's rule in its exact form (the red team
    catches all of the new builder's flaws) is the sufficient half; and with
    random-order triage, false reports dilute iff the new report total exceeds
    capacity. -/
example {ι F : Type*} (vuln finds : ι → Set F) (B R : Set ι) (x : ι) {K t f f' : ℝ}
    (hK : 0 < K) (ht : 0 < t) (hf : 0 ≤ f) (hf' : 0 < f') :
    (Monotone (fun B' => residual vuln finds B' R) ∧
      Antitone (fun R' => residual vuln finds B R')) ∧
    (residual vuln finds (insert x B) R = residual vuln finds B R ↔
      vuln x \ blueVuln vuln B ⊆ redFound finds R) ∧
    (vuln x ⊆ redFound finds R →
      residual vuln finds (insert x B) R = residual vuln finds B R) ∧
    (triageYield K t (f + f') < triageYield K t f ↔ K < t + (f + f')) :=
  ⟨red_blue_dual vuln finds B R, blue_insert_residual_eq_iff', blue_insert_safe_of_covered,
   dilution_iff_triage_binding hK ht hf hf'⟩

/-- Row 22, the De Morgan reading of "dual": blue-team strength (the
    complement of its flaws) is the meet of its builders' strengths, and the
    red team's findings over two groups of reviewers are the join of each
    group's findings. -/
example {ι F : Type*} (vuln finds : ι → Set F) (B R R' : Set ι) :
    (blueVuln vuln B)ᶜ = ⋂ i ∈ B, (vuln i)ᶜ ∧
    redFound finds (R ∪ R') = redFound finds R ∪ redFound finds R' :=
  ⟨blue_strength_eq_biInter vuln B, redFound_union finds R R'⟩

/-- Row 23 (provenInHouse): on Tao's made-up numbers both counts rise while the
    share falls from 9/10 to 1/10, the SNR inverts exactly from 9 to 1/9, and,
    in the per-item filter model (no capacity term), a journal that accepts
    every well-written paper keeps precision at least `π` on the old numbers
    iff its false-pass rate is at most a threshold, and on the new numbers iff
    it is at most one eighty-first of that same threshold. -/
example {ε π : ℝ} (hε : 0 ≤ ε) (hπ : 0 < π) :
    ((90 : ℝ) < 500 ∧ (100 : ℝ) < 5000 ∧
      share 90 100 = 9 / 10 ∧ share 500 5000 = 1 / 10 ∧ share 500 5000 < share 90 100) ∧
    (snr 90 100 = 9 ∧ snr 500 5000 = 1 / 9 ∧ snr 500 5000 = (snr 90 100)⁻¹) ∧
    (π ≤ precision (90 / 100) 1 ε ↔ ε ≤ snr 90 100 * ((1 - π) / π)) ∧
    (π ≤ precision (500 / 5000) 1 ε ↔ ε ≤ snr 90 100 * ((1 - π) / π) / 81) := by
  refine ⟨tao_toy_counts_rise_share_falls, tao_toy_snr_inverts,
    curation_requirement (by norm_num) (by norm_num) hε hπ, ?_⟩
  rw [← tao_toy_curation_81]
  exact curation_requirement (by norm_num) (by norm_num) hε hπ

/-- Row 27 (permanentGap; the arithmetic only): speeding up one date alone
    cannot bring a latest-of date earlier than the latest of the other dates,
    and speeding up a date that is not the latest leaves it unchanged. -/
example (a a' b c : ℝ) :
    max b c ≤ max a' (max b c) ∧
    (a ≤ max b c → a' ≤ max b c → max a' (max b c) = max a (max b c)) :=
  ⟨le_max_right _ _, fun ha ha' => by rw [max_eq_right ha, max_eq_right ha']⟩

/-! ## The twenty-eight exhibits (one `rfl` per claim; content in the docstrings) -/

/-- **Row 1 → outOfScope.** A report on a profession, not a mathematical
    claim. -/
theorem disruptionOfMathematics_exhibit :
    classifyMath2Claim .disruptionOfMathematics = .outOfScope := rfl

/-- **Row 2 → modelledInHouse.** That AI investment is now producing proof
    abundance ("we are now entering an era of proof abundance in mathematics",
    slide 6) is empirical and not recorded. `bottleneck_migrates`
    (*Proof Indigestion*) says only what changes in throughput if generation
    outruns a fixed downstream capacity: the binding constraint moves
    downstream. The empirical premise is that generation now does outrun it.
    The bottleneck reading is ours, carried over from the ICM register
    (`TaoICM` claim 9); slides 3 and 6 do not mention bottlenecks, the
    consequence this lecture draws from abundance is the misaligned proxy of
    row 7, and slide 26 places the bottleneck in imagination. The
    institutional half — that Math 1.0's "institutions, traditions,
    incentives, and stated objectives" were organized around scarcity — is
    history and is not claimed. -/
theorem scarcityToAbundance_exhibit :
    classifyMath2Claim .scarcityToAbundance = .modelledInHouse := rfl

/-- **Row 3 → provedEarlier, under a stated reading.** Read as "checking a
    step-bounded certificate is computable" (halting certificates for
    `Nat.Partrec.Code`, `certificate_check_computable`). That Lean checks
    proofs is a fact about software; this repository's kernel-checked closures
    are an instance of it; the theorem is not. The "broad consensus on what
    constitutes a correct and complete proof" is a sociological observation
    and is not claimed. -/
theorem proofsAreMechanicallyCheckable_exhibit :
    classifyMath2Claim .proofsAreMechanicallyCheckable = .provedEarlier := rfl

/-- **Row 4 → outOfScope.** A claim about why frontier labs prioritized
    mathematics. Plausible and important; not something a theorem settles. -/
theorem threeFeaturesSteeredInvestment_exhibit :
    classifyMath2Claim .threeFeaturesSteeredInvestment = .outOfScope := rfl

/-- **Row 5 → modelledInHouse.** `jagged_capability`: with the generator and
    its base rate fixed, retries against a sound and complete verifier
    (completeness one is built into `searchSuccess`) drive success to one and
    beat the base rate from the second attempt on, while a single
    undiscriminating acceptance step returns the base rate exactly; no
    k-attempt selection is modelled in that last clause. Against a sound
    verifier of completeness `c ∈ (0, 1]` the limit still holds
    (`searchSuccess_incomplete_tendsto_one`), but the second-attempt comparison
    can fail (at `p = 1/2`, `c = 1/4`, two attempts succeed with probability
    15/64, below the base rate: the row 5 bridge above). Slide 7 contrasts
    mathematics with tasks "which are subjective, dependent on real world
    interactions, or for which data is scarce", and
    slide 6 explains the gap by training amenability and lab prioritisation
    (mathematics became "particularly amenable to the machine learning
    techniques that power modern AI", and the labs "have thus prioritized"
    it). The theorem models one complementary mechanism, verifiability at use
    time, for the first of those features only. It is not the slides' account;
    it does not model the real-world-interaction and data-scarcity features;
    and it does not explain the jaggedness slide 7 also asserts within
    mathematics ("This is true both within mathematics, and more broadly"),
    since every proof-finding task sits on the verifier side of its contrast.
    The wider model has two parameters that could vary between such tasks, the
    base rate `p` and the completeness `c` (slide 4 makes mechanical checking
    conditional, "if they are written in an appropriate proof assistant
    language"), and the theorem holds both fixed; whether real tasks differ in
    these ways is empirical and not settled here. The empirical premise is
    that real tasks differ in whether a sound verifier is available and used
    when the tool is applied, so that this mechanism accounts for part of the
    jaggedness Tao observes; that capability is jagged at all is his
    observation, not the premise. -/
theorem capabilityIsJagged_exhibit :
    classifyMath2Claim .capabilityIsJagged = .modelledInHouse := rfl

/-- **Row 6 → provenInHouse, for one reading of difficulty.** With difficulty
    as shortest-proof length over a finite alphabet, a system proving
    infinitely many statements has provable statements beyond every budget
    (`difficulty_unbounded`), and every budget is eventually exceeded by a new
    reach (`reach_extends_without_end`). Under this reading, unbounded
    difficulty is EQUIVALENT to the system proving infinitely many statements
    (`difficulty_unbounded_iff_infinite`): unbounded → infinite holds over any
    alphabet (`unbounded_imp_infinite`), while infinite → unbounded
    (`difficulty_unbounded`) needs the finite alphabet
    (`natConcl_infinite_not_unbounded`). So the pigeonhole derives slide 8's
    second clause from the first and captures no further content of
    "unbounded". Likewise, read as `reach_extends_without_end`, "will always
    continue to expand" is equivalent to the same antecedent
    (`reach_extends_iff_infinite`). Over a finite alphabet, with the budget
    standing in for time, all three clauses of slide 8 are one fact (the row 6
    bridge above). Read in time, given the antecedent, a schedule reaches
    every provable statement exactly when its budget is unbounded
    (`schedule_reaches_all_iff_unbounded`), and under a bounded one infinitely
    many provable statements stay unreached at every time
    (`bounded_schedule_misses_infinitely_many`). That budgets grow without
    bound is a premise about future effort and capability that nothing here
    derives; the verdict covers the timeless reading. The antecedent itself says only that
    the system has infinitely many distinct outputs
    (`provable_infinite_iff_range_infinite`). In the bare model that is a
    hypothesis (a system with finitely many outputs fails it), but every proof
    system of mathematical interest meets it (one proving `n = n` for every
    numeral already does; that remark is prose, not a theorem here), and Tao
    treats this half as cheap: "One can easily generate any number of open
    problems in mathematics at will" (2026-09-08, post 1/4). So under this
    reading slide 8's second and third clauses hold for every such system over
    a finite alphabet, whatever the state of mathematics or of AI tools: the
    theorems carry no information about AI progress, and the timeless reading
    needs no empirical premise, which is why the row is `provenInHouse`. And
    unbounded difficulty can be nothing more than statement size (in the echo
    system every statement's shortest proof is its length plus one,
    `echo_provableWithin_iff`). What "expand" cannot mean: a system
    satisfying the antecedent can reach nothing new at a given budget
    (`evenConcl_in_scope_but_stalls`); the set `frontier_infinite` calls the
    frontier only shrinks as the budget grows (`frontier_antitone`), and what
    expands is the reach (`reach_mono`). Tao's "difficulty landscape"
    (slide 13; the 2026-09-08 thread), which flattens as tools improve, is not
    modelled: fixed shortest-proof length does not change with new tools. A
    parenthesis in the 2026-09-08 thread adds that difficulty levels "can even
    be undecidable"; that is not formalized here (read as "no algorithm
    decides whether a problem has any certificate", it is the halting problem,
    `certificate_search_uncomputable`: a reading, not an identity). The
    slide's first sentence ("most of the problems at the current frontier of
    mathematics remain unsolved, even with massive computational expenditure")
    is empirical and not recorded. -/
theorem difficultyIsUnbounded_exhibit :
    classifyMath2Claim .difficultyIsUnbounded = .provenInHouse := rfl

/-- **Row 7 → modelledInHouse.** `tao_divergence` (`ProofEconomy/Goodhart.lean`,
    *Proof Indigestion*) is one constructed witness: a raw count (the
    identity) and a tent-shaped value share the maximizer 1 on `[0, 1]` and
    have no common maximizer on `[0, 2]`, so no faithful scalar proxy for the
    pair attains a maximum there. It shows that slide 9's transition
    (accurate under scarcity, misaligned under abundance) can happen, not that
    it has; the goals and regimes are ours. That problem solving "has become
    misaligned in the era of proof abundance", i.e. that mathematics' real
    goals now sit in such a regime, is Tao's empirical observation and the
    premise on which the row's force depends. -/
theorem problemSolvingIsAMisalignedProxy_exhibit :
    classifyMath2Claim .problemSolvingIsAMisalignedProxy = .modelledInHouse := rfl

/-- **Row 8 → modelledInHouse.** In the renewal model, a harvester that is
    faster but renews less leads at the first step and trails in the lifetime
    total (`fast_low_renewal_crossover`); whichever of the two is faster, the
    one that renews less eventually trails in the cumulative count forever
    (`fast_harvester_eventually_trails`). The empirical premise is that
    autonomous solving lowers the renewal factor; that is our reading of the
    2026-10-06 thread, which reports that "Many fewer seminars, workshops,
    collaborations, or other activities are being generated from these results
    compared to traditional breakthroughs". The eventual-trailing result is
    the model's one-count temporal analogue of the 2026-09-05 bounded-gaps
    counterfactual, which was not fetched and is known here only through the
    summary page's paraphrase (a timeline that "ends 2026 with more numerical
    progress and far less mathematics", the page's words); the page's sentence
    is about two measures at one date, which a one-count model cannot
    represent. Without the premise, in the per-solution model with an
    undiscounted total and every problem eventually solved, the model says
    speed is harmless; credit renewal to attempting instead and, at a fixed
    `r` and a fixed attempt rate `a`, speed itself lowers the lifetime yield
    (`attempt_lifetime_yield_strictAnti_speed`, row 12). -/
theorem blindOptimizationIsHarmful_exhibit :
    classifyMath2Claim .blindOptimizationIsHarmful = .modelledInHouse := rfl

/-- **Row 9 → provenInHouse.** Slide 11 names two statistics, "resource
    consumption and negative results", and the row reads each.

    Negative results: read as the success share an observer sees
    when every success and a fraction `q` of failures are reported
    (`reportedRate p q = precision p 1 q`). Success-only reporting reads one
    for every nonzero true rate (`success_only_reporting`), hence the same for
    any two (`success_only_reporting_uninformative`); partial
    reporting never reads below the true rate (`le_reportedRate`); for a true
    rate strictly between 0 and 1 the observed rate is the true rate iff
    failures are reported in full (`reportedRate_eq_iff_full`); and any known
    nonzero reporting rate keeps the true rate recoverable
    (`reportedRate_injOn`), as does the acceptance rate per attempt for a
    known completeness, read against the attempt count
    (`sound_acceptRate_injective`). Full reporting is the direct case, not the
    only one.

    Resource consumption: read as the number of independent attempts against a
    sound verifier, the argument of `searchSuccess` being the per-attempt
    verified-success probability (`p·c` for completeness `c`). A success rate
    reported without its attempt budget does not rank two generators: for any
    budget and any per-attempt rate below one, a generator with any per-attempt
    rate in `(0, 1]` succeeds more often at some budget
    (`more_compute_beats_better`; applied twice with the roles swapped, either
    of two generators with rates strictly between 0 and 1 can report the higher
    success rate). With a nonzero budget known, the success rate determines the
    per-attempt rate `p·c` (`searchSuccess_injOn`), hence `p` only once `c` is
    known. Compute here is the attempt count; dollars per problem are not
    attempts. The page's "capability spans orders of magnitude depending on
    compute, assistance, and how results are reported" ("Measure it honestly")
    is the page's paraphrase, not Tao's words.

    That such assessments "are urgently needed" (slide 11) is a judgement and
    is not claimed. Slide 11 cites First Proof as "one effort in this
    direction"; its second batch (arXiv:2606.18119) is the full-denominator
    case, recorded in `Validation/ProofEconomyTest.lean`, and its per-submission
    compute costs, 8 to 951 USD with the dearest at least 100 times the
    cheapest (`firstProof_cost_spread_two_orders`), are the resource statistic
    the slide asks for: dollars across systems and problems, not one
    generator's attempt count. -/
theorem reportingBias_exhibit :
    classifyMath2Claim .reportingBias = .provenInHouse := rfl

/-- **Row 10 → empiricallyAnchored.** `Validation/Math2Test.lean`: the ETP's
    22,028,942 implications are exactly the 4694 × 4693 ordered pairs of
    distinct laws (`etp_edges_are_ordered_pairs`). The IGP24 count 25,000 is
    the number of transitive groups of degree 24 up to conjugacy, i.e. the
    candidate Galois groups of an irreducible degree-24 polynomial over ℚ,
    read from OEIS A002106 at n = 24; the classification is cited as Hulpke
    2005 (bibliographic record checked, paper not read), and
    `igp24_count_matches_slide` is a transcription check, true by `rfl`, not a
    kernel check of exactness. Whether each candidate occurs over ℚ is the
    inverse Galois problem at degree 24. For the solvable candidates it is a
    theorem, though not a constructive one: Shafarevich's theorem says every
    finite solvable group is a Galois group over ℚ (cited as background in
    `Validation/Math2Test.lean`, not formalized, its texts not read), and a
    transitive group of degree 24 occurs as the Galois group of an irreducible
    degree-24 polynomial over ℚ exactly when the abstract group occurs over ℚ
    (take the fixed field of a point stabiliser, which is core-free).
    Shafarevich's proof produces no polynomial. The cited sources do not settle
    the non-solvable candidates, and how many of the 25,000 are solvable was
    not checked. IGP24's objective was explicit polynomials ("to locate
    polynomials with specified Galois groups", the 2026-09-02 thread). Neither
    occurrence nor polynomials are claimed here. Tao's estimates for larger
    surveys (2026-09-07: order five "would be 3 billion implications rather
    than 22 million"; pairs of order-four laws "leading to about 40 billion implications") fit one
    reading of an exact Python enumeration that is not kernel-checked
    (`tao_order_five_estimate`, `tao_pairs_estimate`, arithmetic only). The ETP
    is a complete enumeration of truth values, not a full-denominator
    capability measurement in row 9's sense: a false implication is a settled
    negative answer, not a failed attempt. The methodological claim, that such
    data sets make "population surveys" possible rather than "case studies",
    is not a theorem. -/
theorem populationSurveys_exhibit :
    classifyMath2Claim .populationSurveys = .empiricallyAnchored := rfl

/-- **Row 11 → modelledInHouse.** Read as each premature solution also
    spoiling other open problems — a renewal factor below zero, our modelling
    assumption — an admissible harvester's lifetime yield falls strictly below
    the initial stock (`contamination_lifetime_yield_lt_stock`; the closed-form
    inequality alone is `contamination_yield_lt_stock`), while pure mining
    (`r = 0`) yields exactly the stock (`mining_lifetime_yield_eq_stock`). The
    reading `r < 0` rests on slide 16 ("sterilize the surrounding field") and
    the 2026-09-08 thread ("thus destroying the ability to locate promising
    new problems in that area"), and more ambiguously on the 2026-09-07 thread
    (early automated sweeps "may have accidentally obscured some potentially
    fruitful problems", with Tao's hedge "although we do not have the
    counterfactual data to confirm these suspicions definitively"; the
    obscured problems may be the very implications the sweeps resolved, a
    same-problem loss), as the docstring of
    `contamination_lifetime_yield_lt_stock` ranks them. Tao's "contaminated"
    (2026-09-02: a solved problem's reduced value for evaluating AI models) and
    "contaminates" (2026-10-06: knowing a solution exists hampers the search
    for alternate routes to the same problem) are same-problem effects; in the
    model they lower `r` toward 0, or the value of each solved problem, not
    below 0. That AI solving spoils other problems is an empirical premise.
    Slide 16 also admits a second reading, through attempting rather than
    spoiling: it places the value in "The lessons learned while attempting to
    solve these problems — whether they succeed, fail, or achieve partial
    progress". Read as follow-up problems entering the pool from attempts
    (row 12's attempt variant), speed, at a fixed `r` and a fixed attempt rate
    `a`, lowers the lifetime yield (`attempt_lifetime_yield_strictAnti_speed`),
    without needing `r < 0`, but with the premise that the attempt rate does
    not keep pace with speed (row 12); reading "prematurely" as speed is ours.
    The lighthouse image itself is about value and is not claimed. -/
theorem problemsAreLighthouses_exhibit :
    classifyMath2Claim .problemsAreLighthouses = .modelledInHouse := rfl

/-- **Row 12 → modelledInHouse.** The smallest model of the renewable cycle,
    with renewal credited per solved problem and an undiscounted
    infinite-horizon total, has lifetime yield `P₀ / (1 − r)` whatever the
    admissible harvest speed (`lifetime_yield_independent_of_speed`,
    `capability_drops_out`). The cancellation is conservation: (1 − r) times
    the cumulative harvest is the initial pool minus the current one for any
    harvest sequence (`conservation`), so for `r ≠ 1` any schedule that drains
    the pool has cumulative harvest tending to `P₀ / (1 − r)`
    (`lifetime_yield_of_drain`). Speed drops out because the model assumes
    every problem is eventually solved, no inflow except the follow-ups of
    solved problems (a fixed `P₀`, and no renewal from time spent on problems
    still open), an infinite undiscounted horizon and `r` independent of speed;
    those assumptions carry the result. Two of them are dropped by theorem, and
    the sign of speed's effect changes (the scope bridges above). Discount the
    total and speed strictly raises it (`discounted_yield_strictMono_speed`).
    Credit renewal to attempting, where slide 16 ("The lessons learned while
    attempting to solve these problems") and the 2026-09-07 post ("the process
    of solving the problem itself") locate the lessons, reading them as `a > 0`
    follow-up problems per open problem per step (our step), and, at a fixed
    `r` and a fixed attempt rate `a`, speed strictly lowers it
    (`attempt_lifetime_yield_strictAnti_speed`): the lifetime yield is the
    per-solution formula at the effective renewal factor `r + a/s`
    (`attempt_effective_renewal`), so speed enters only through `a/s`, and at
    a fixed `r < 1` the same field's pool never shrinks at low speed and
    shrinks at high speed (`attempt_renewable_iff`). The attempt result holds
    `a` fixed, as the cancellation holds `r` fixed: an attempt rate
    proportional to speed would leave `r + a/s`, and with it the closed form,
    unchanged. Its inequality holds on the whole band `0 < s(1−r) − a < 2`,
    but, as for the per-solution formula (row 18), the sums count problems
    solved only where harvests are non-negative and stay within a
    non-negative pool, which for a positive stock means `0 ≤ s ≤ 1` and
    `s(1−r) − a ≤ 1` (`physicalA_iff`, `Renewal.lean`): with a unit stock,
    `s = 3/2`, `r = 0` and `a = 1/10` lie in the band, but the first harvest,
    3/2, exceeds the pool, 1. For the undiscounted total, where renewal comes
    from decides the sign of speed's effect. At an admissible speed the pool
    tends to zero (`pool_tendsto_zero`), and at `r = 1`, for a positive stock
    and a positive
    speed, the cumulative harvest is unbounded
    (`renewable_cumulative_unbounded`). Tao's sources name a further channel
    the model holds fixed, enlarging the stock: slide 12 expects imaginative AI
    use to do it, and the 2026-09-08 thread names it for new advances in
    general (a tool's ability to "enlarge the radius of the sphere of results
    one can plausibly reach"), though he notes for the current AI era "the
    absence of any definitive such boundaries". In the model's terms it acts
    through `P₀`, where for `r < 1` a larger stock gives a strictly larger lifetime
    yield (`lifetime_yield_strictMono_stock`), or through an inflow term, whose
    bookkeeping is `conservation_with_inflow`. Tao draws a cycle; the
    parameters and the model are ours. The empirical premise is that
    indiscriminate AI use lowers the renewal factor (our reading of the
    2026-10-06 thread, as in row 8) or, in the attempt reading, that renewal
    accrues from attempting at a rate that stays fixed or grows less than in
    proportion to speed (the theorems hold `a` fixed). -/
theorem renewableCycle_exhibit :
    classifyMath2Claim .renewableCycle = .modelledInHouse := rfl

/-- **Row 13 → permanentGap.** Whether an applied solution is aligned with what
    its users intended is the judgement the slide's label says it is. No
    verification of the formal statement settles it; the existing admission is
    `HonestGaps.is_implies_ought_gap`. No new sorry. -/
theorem alignedAppliedNeedsJudgement_exhibit :
    classifyMath2Claim .alignedAppliedNeedsJudgement = .permanentGap := rfl

/-- **Row 14 → modelledInHouse.** A trial is a filter. If genuine cures are
    rare among a search's candidates (a premise that is ours, not the slide's),
    the passers of any trial with a fixed nonzero false-pass rate become, in
    the limit, almost all false passes (`precision_tendsto_zero_of_rare`). This
    makes one non-adversarial ingredient of slide 20's question precise. The
    slide's sharper worry, an AI that optimises against the trial itself
    ("exploiting a weakness in the trial process"), breaks the model's
    assumption that acceptance depends only on the class (good or bad) and is
    not captured; at most it is a larger effective false-pass rate, which the
    limit holds fixed. The other half, the questions the slide ends on
    (whether one would want "at least one human cancer expert who understands
    the mechanism behind this cure", or "a human mathematician who understands
    the mathematical model used to locate the cocktail"), are judgements; they
    set up slide 21's recommendation, which is row 15. -/
theorem trialPassingIsNotAlignment_exhibit :
    classifyMath2Claim .trialPassingIsNotAlignment = .modelledInHouse := rfl

/-- **Row 15 → permanentGap.** A recommendation about what AI use should
    serve. `HonestGaps.is_implies_ought_gap`; no new sorry. -/
theorem strengthenHumanUnderstanding_exhibit :
    classifyMath2Claim .strengthenHumanUnderstanding = .permanentGap := rfl

/-- **Row 16 → modelledInHouse.** Slide 22 proposes only collating research
    papers into a living network, and slide 24 says only that the IEANTN can
    be "updated in real time by adding results to, or removing from" it; Tao
    states no closure property. In a support model of our choosing
    (support as a least fixed point: derivability from what is present), support
    is monotone under adding results (`Supported.mono`), removing a result
    unsupports exactly its dependents (`retraction_iff`, `supported_diff_iff`;
    one direction is `retraction_local`), and no result on a cycle of premises
    is supported, whatever is present (`no_circular_support`). Modelling
    choices: one premise set per result (a result with a second, independent
    proof would survive a removal the model says kills it; the same choice
    makes cycle membership fatal, so a result on a cycle is unsupported even
    when its other premises are grounded, whereas with alternative derivations
    only support derived through the cycle would be excluded); no negative
    information (no result refutes
    another, so monotonicity under adding holds by construction, and a
    refutation must be modelled as a removal); no notion of proof strength;
    support is derivability from what is present, not truth. These properties
    make the support relation predictable under adding and removing; that a
    real network such as the IEANTN has this structure is the empirical
    premise. -/
theorem livingNetwork_exhibit :
    classifyMath2Claim .livingNetwork = .modelledInHouse := rfl

/-- **Row 17 → selfApplied, against us.** This repository is a large formal
    library built with heavy AI assistance, and by the summary page's own
    tiers (reusable, human-interpretable libraries at the top; bare
    formalizations that only certify a statement at the bottom; the page's
    paraphrase of the May 2026 ICERM talk) its standing is unestablished:
    as recorded on 2026-07-26, nothing in it had been upstreamed into another
    library (`physproof_canonicalized_results`, `Validation/ProofEconomyTest.lean`,
    value 0). -/
theorem formalLibraries_exhibit :
    classifyMath2Claim .formalLibraries = .selfApplied := rfl

/-- **Row 18 → selfApplied.** Performed on this paper's own headline. For a
    positive stock and a nonzero speed: the summability region
    `0 < s(1−r) < 2` is sharp (`harvest_summable_iff`, which needs only a
    nonzero first harvest `s·P₀`; counter-models at both edges,
    `not_summable_at_lower_edge` and `not_summable_at_upper_edge`). It is not
    nested with the non-negative-pool region `s(1−r) ≤ 1` (`pool_nonneg_iff`,
    which needs only the positive stock): the two meet exactly in
    `0 < s(1−r) ≤ 1` (`summable_and_nonneg_iff`); the band `1 < s(1−r) < 2` is
    summable with a negative pool (`summable_with_negative_pool`;
    `formula_outlives_physics` is the point `s = 1`, `r = −1/2`); and
    `s(1−r) ≤ 0` has a non-negative pool and no finite total
    (`nonneg_pool_not_summable_of_nonpos`; `nonneg_pool_without_summability`
    is the point `s = r = 1`, the renewable cycle). The nonzero speed is
    needed: at `s = 0`, where `s(1−r) = 0`, the harvest is identically zero
    and sums to 0 (`zero_speed_hasSum`). A physical reading needs
    `0 ≤ s ≤ 1` as well (`physical_iff`). The
    hypothesis that keeps the pool non-negative is not the one the conclusion
    needs. Beyond the hypotheses, two of the model's assumptions are varied by
    theorem, which changes the objective or the model rather than dropping a
    hypothesis of `capability_drops_out`: discounting the total makes speed
    strictly raise it (`discounted_yield_strictMono_speed`), and crediting
    renewal to attempting at a fixed rate `a` makes speed strictly lower the
    undiscounted total (`attempt_lifetime_yield_strictAnti_speed`); so the
    cancellation holds for
    renewal credited per solution and an undiscounted total (row 12). The
    repository's `make unused-hyp` detector is a static, text-level scan for
    explicit binders whose names never occur in the proof text. It removes
    nothing and re-proves nothing, so it supplies candidates for ablation, not
    an ablation: a binder consumed by a tactic such as `linarith` or `nlinarith`
    is flagged although the statement needs it, as with `hss` of
    `faster_ahead_at_every_step`, without which the statement is false (the
    bridge above). -/
theorem ablationAndNeighbourhood_exhibit :
    classifyMath2Claim .ablationAndNeighbourhood = .selfApplied := rfl

/-- **Row 19 → outOfScope.** A comparative diagnosis: the bottleneck to
    achieving "Math 2.0" is imagination, not technology or institutional
    culture. Sociology, not a mathematical claim; no theorem settles it. -/
theorem imaginationIsTheBottleneck_exhibit :
    classifyMath2Claim .imaginationIsTheBottleneck = .outOfScope := rfl

/-- **Row 20 → provenInHouse.** Read as Bayes precision of a two-class filter:
    a sound filter's accepted output is all good for every nonzero base rate
    (`precision_sound`), and retries against a sound and complete verifier
    drive success to one (`searchSuccess_tendsto_one`; against a sound
    verifier of positive completeness `c ≤ 1` the limit still holds,
    `searchSuccess_incomplete_tendsto_one`). The same fact makes the output's
    precision independent of the nonzero base rate (`one_filter_two_questions`);
    the base rate survives in the acceptance rate per attempt, which
    determines it for a known completeness (`sound_acceptRate_injective`). -/
theorem verificationIsTheFilter_exhibit :
    classifyMath2Claim .verificationIsTheFilter = .provenInHouse := rfl

/-- **Row 21 → modelledInHouse.** For a base rate strictly between 0 and 1, a
    check improves on it iff it discriminates (`base_lt_precision_iff`). An
    undiscriminating one that accepts anything returns the base rate exactly
    (`precision_uninformative`), which models "quite risky" in the sense of
    adding nothing. An anti-discriminating one, a
    self-check that accepts its own wrong outputs more readily than its right
    ones (one reading of sycophancy), pushes precision strictly below the base
    rate (`precision_lt_base_iff`, for `c + ε > 0`), which models "can
    amplify". Whether real
    self-checks have `c ≤ ε` is the empirical premise. Iterated
    self-correction, and trust beyond what the check delivers, are outside this
    one-shot model. -/
theorem selfCorrectionIsRisky_exhibit :
    classifyMath2Claim .selfCorrectionIsRisky = .modelledInHouse := rfl

/-- **Row 22 → provenInHouse.** Read as sets: the blue team's weakness is the
    union of its builders' flaws (`blueVuln`), the red team's findings the
    union of its reviewers' findings (`redFound`), and the residual
    (`residual`) the blue team's flaws that no reviewer found, a found flaw
    counting as fixed. The two unions are the same function, so the
    weakest-link and additivity laws hold for both and the model does not by
    itself tell them apart. The residual is monotone in blue and antitone in
    red (`red_blue_dual`): one formal reading of Tao's "dual", using only
    monotonicity (`dual_of_monotone`); a De Morgan reading (blue strength a
    meet, red findings a join) is `blue_strength_eq_biInter` with
    `redFound_union`. A new builder leaves the
    residual unchanged iff the red team finds every flaw it adds beyond those
    already present (`blue_insert_residual_eq_iff'`). Tao's rule from post 3/3,
    in its exact form, is the sufficient half (`blue_insert_safe_of_covered`);
    it is necessary for fresh flaws (`blue_insert_residual_eq_iff_of_fresh`)
    but not in general (`coverage_not_necessary`). Post 1/3's version
    ("provided that the red team is competent enough to catch almost all of
    the errors") is not formalized (`residual_insert` gives what partial
    coverage costs), and "catch" is modelled but "correct" is not (a found
    flaw counts as fixed). In the cost-free set model augmenting never
    enlarges the residual (`residual_antitone_red`, by construction:
    `false_findings_absorbed`) while replacing can (`replace_can_hurt`); with
    random-order triage, false reports dilute iff the new report total exceeds
    capacity (`dilution_iff_triage_binding`). That is one reading of "excessive
    low-quality reports can dilute attention from critical issues", with
    'low-quality' read as false and 'critical issues' as true findings; the
    parenthesis follows Tao's serious-versus-trivial example, the models have
    no severity, and the same iff covers a severity reading only with `t`
    reread as the reports of critical issues and `f` as all other reports.
    Tao's condition that unreliable
    output be "effectively filtered or triaged by more experienced red team
    members" is not modelled: random-order triage has no filtering skill. -/
theorem redTeamOverBlueTeam_exhibit :
    classifyMath2Claim .redTeamOverBlueTeam = .provenInHouse := rfl

/-- **Row 23 → provenInHouse, read as share arithmetic on Tao's toy
    numbers.** Tao's "average quality" is read as the well-written share
    `W / T` (and, in his terms, the signal-to-noise ratio `W / (T − W)`,
    computed alongside it); the improvement in "the quality and volume of
    each individual's output" is read only as the aggregate counts rising
    (the well-written count 90 → 500, the total 100 → 5000). The model has no
    individual authors, and nothing in it says that any one author's output
    improves. On Tao's own numbers ("all numbers here are made up to simplify
    the exposition"), both counts rise while the share
    falls from 9/10 to 1/10 (`tao_toy_counts_rise_share_falls`), and the SNR
    inverts exactly from 9 to 1/9 (`tao_toy_snr_inverts`). In a per-item
    filter model with no capacity or volume term, the largest false-pass rate
    that keeps the precision of a journal accepting every well-written paper
    at any target shrinks exactly 81-fold (`curation_requirement`,
    `tao_toy_curation_81`). That is a necessary
    condition on discrimination, not a sufficient condition for recovering the
    curated stream: Tao's stated failure mode, that "traditional peer-review
    journals would become overwhelmed and unable to fully convert this stream
    of results into the type of high-quality curated content that they would
    have been able to do in the past", is a capacity constraint the model does
    not represent (for capacity, `Net.saturation` and
    `dilution_iff_triage_binding`), and he says increased filtering "may help
    somewhat". A share falls iff the total grows by a larger factor than the
    count (`share_lt_iff`); the paradox is the case where both grow. -/
theorem simpsonVariant_exhibit :
    classifyMath2Claim .simpsonVariant = .provenInHouse := rfl

/-- **Row 24 → empiricallyAnchored.** *The Extractable Fraction, Compiled*
    recorded spec-level failure among kernel-accepted closures on two corpora:
    123/680 in this repository at commit 2a36cb2d5, of which 79 are axiom
    discharges (proofs relative to an assumption, a different failure mode
    from a statement that misses intent), and 24/100 (9% weak specifications
    plus 15% poor translations) in the vericoding paper's audit of successful
    outputs (Bursuc et al., arXiv:2509.22908). `spec_failure_is_not_negligible`
    (`Validation/VericodingTest.lean`) is rational arithmetic comparing those
    recorded rates with 15%. The claim itself, that verification certifies the
    formal statement and not its intent, is not a theorem here; nor is the
    page's "human review is reduced, not eliminated". -/
theorem specCertifiedNotIntent_exhibit :
    classifyMath2Claim .specCertifiedNotIntent = .empiricallyAnchored := rfl

/-- **Row 25 → selfApplied.** The repository's detectors exist for this:
    `make exfalso` (closures from an unsatisfiable hypothesis),
    `make conditional-form` (conclusions taken as inputs), and the s840
    decision to delete a jointly inconsistent axiom pair from which `False`
    was derivable (DIRECTIVES.md). The heuristic itself is empirical. -/
theorem easySuccessesAreAWarning_exhibit :
    classifyMath2Claim .easySuccessesAreAWarning = .selfApplied := rfl

/-- **Row 26 → permanentGap.** The infinitude half is not proved here: it is
    the hypothesis of row 6's theorems (`frontier_infinite`,
    `difficulty_unbounded` and `reach_extends_without_end` assume it), read as
    "the system proves infinitely many statements", which is narrower than
    Tao's "the set of possible problems one could ask is infinite" (2026-09-08,
    post 1/4), since a question need not have a proof. Which problems are
    promising is "a lengthy,
    deliberate, and subjective process" in Tao's own words (2026-09-08): a
    value judgement. `HonestGaps.is_implies_ought_gap`; no new sorry. -/
theorem promisingProblemsAreScarce_exhibit :
    classifyMath2Claim .promisingProblemsAreScarce = .permanentGap := rfl

/-- **Row 27 → permanentGap.** A proposed norm for assigning credit. Its
    arithmetic: the effective date is the latest of several dates (preprint and
    exposition, and, once autoformalization is routine, formalization: the
    page's paraphrase), so speeding up one stage alone cannot bring it earlier
    than the latest of the other dates, and speeding up a stage that is not the
    latest leaves it unchanged (the bridge above). These are the time-domain
    shapes of `Net.saturation` and `Net.nonbottleneck_speedup_useless`. The
    norm is a value judgement. No new sorry. -/
theorem priorityToFirstExposition_exhibit :
    classifyMath2Claim .priorityToFirstExposition = .permanentGap := rfl

/-- **Row 28 → selfApplied.** The source this register reads is AI-drafted and
    human-reviewed; this register is AI-drafted and has not been reviewed by
    its subject. Words attributed to Tao are his, from the slides, the posts,
    or the page's own quotation marks. Text quoted from the page itself is
    attributed to the page: its header (this row and REFERENCES), its section
    headings and part titles (NARRATIVE, module docstring), the framing
    words of row 20, and the Part I phrase quoted in the module docstring's
    scope section. Its paraphrases are marked as such (rows 24, 25 and 27,
    row 17's tiers, row 22's "is additive", row 8's bounded-gaps timeline,
    and row 9's "capability spans orders of magnitude"). -/
theorem summaryIsAIDrafted_exhibit :
    classifyMath2Claim .summaryIsAIDrafted = .selfApplied := rfl

/-! ## Omnibus distribution -/

/-- All twenty-eight claims, in register order. -/
def allMath2Claims : List Math2Claim :=
  [ .disruptionOfMathematics, .scarcityToAbundance, .proofsAreMechanicallyCheckable,
    .threeFeaturesSteeredInvestment, .capabilityIsJagged, .difficultyIsUnbounded,
    .problemSolvingIsAMisalignedProxy, .blindOptimizationIsHarmful, .reportingBias,
    .populationSurveys, .problemsAreLighthouses, .renewableCycle,
    .alignedAppliedNeedsJudgement, .trialPassingIsNotAlignment,
    .strengthenHumanUnderstanding, .livingNetwork, .formalLibraries,
    .ablationAndNeighbourhood, .imaginationIsTheBottleneck, .verificationIsTheFilter,
    .selfCorrectionIsRisky, .redTeamOverBlueTeam, .simpsonVariant,
    .specCertifiedNotIntent, .easySuccessesAreAWarning, .promisingProblemsAreScarce,
    .priorityToFirstExposition, .summaryIsAIDrafted ]

/-- **The distribution.** 5 provenInHouse · 9 modelledInHouse · 1 provedEarlier
    · 2 empiricallyAnchored · 4 selfApplied · 4 permanentGap · 3 outOfScope.

    Read: fourteen rows rest on theorems in this tree, five under a stated
    reading and nine only for a model whose decisive parameter is an empirical
    premise; one more rests on an earlier theorem under a stated reading; two
    rest on recorded data; four apply to this repository; four are value
    judgements that point at one existing admission, a marker rather than a
    formal statement of them; three are not
    mathematical claims. The counts are a tautology of construction: they
    restate `classifyMath2Claim`. -/
theorem math2_claims_audit :
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .provenInHouse)).length = 5 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .modelledInHouse)).length = 9 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .provedEarlier)).length = 1 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .empiricallyAnchored)).length = 2 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .selfApplied)).length = 4 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .permanentGap)).length = 4 ∧
    (allMath2Claims.filter (fun c => classifyMath2Claim c == .outOfScope)).length = 3 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyMath2Claim)
#check (math2_claims_audit)
#check (capability_drops_out)
#check (one_filter_two_questions)

/-- Regression: all twenty-eight claims are registered, without repeats. -/
example : allMath2Claims.length = 28 := rfl
example : allMath2Claims.Nodup := by decide

/-- Regression: every constructor is in the list. -/
example : ∀ c : Math2Claim, c ∈ allMath2Claims := by
  intro c; cases c <;> simp [allMath2Claims]

/-- Regression: the four reclassified rows carry their new verdicts. -/
example : classifyMath2Claim .scarcityToAbundance = .modelledInHouse ∧
    classifyMath2Claim .problemSolvingIsAMisalignedProxy = .modelledInHouse ∧
    classifyMath2Claim .livingNetwork = .modelledInHouse ∧
    classifyMath2Claim .specCertifiedNotIntent = .empiricallyAnchored :=
  ⟨rfl, rfl, rfl, rfl⟩

-- If Math2Claim gains a 29th constructor, `classifyMath2Claim` will not
-- typecheck until a 29th arm is added — a deliberate regression fence.

end PhysProof.Metatheory.TaoMath2

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Metatheory.TaoMath2
assert_no_sorry classifyMath2Claim
assert_no_sorry math2_claims_audit
assert_no_sorry capability_drops_out
assert_no_sorry one_filter_two_questions
assert_pure_kernel classifyMath2Claim
assert_pure_kernel math2_claims_audit
assert_pure_kernel capability_drops_out
assert_pure_kernel one_filter_two_questions
end PhysProof.Metatheory.TaoMath2
-- ============================================================

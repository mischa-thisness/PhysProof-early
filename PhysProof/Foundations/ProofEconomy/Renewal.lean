/- @dashboard
id: problem_renewal
label: Problem Renewal (the renewable cycle as a geometric series)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy: proof_pipeline
witness_level: intended
domain: metamathematics
desc: A model of Terence Tao's "renewable cycle" (Math 2.0, Caltech 2026-10-09, slides 17–19) and of his claim that open problems are being mined "as a non-renewable resource" (Mastodon, 2026-09-07; the 2026-09-02 thread's wording is that pre-AI-era problems "have become something resembling a non-renewable resource", as uncontaminated benchmarks). A pool of promising open problems is harvested at rate s per step; each solved problem returns r follow-up problems; nothing else enters the pool. The headline, with its scope: with renewal credited per solution and an undiscounted infinite-horizon total, speed cancels (the lifetime yield is exactly P₀/(1−r) whenever 0 < s(1−r) < 2, independent of the harvest speed s); discount the total (any factor 0 < δ < 1) and, for a positive stock and admissible speeds, speed strictly raises it; credit renewal to attempting, a follow-ups per open problem per step with a > 0 (our reading of slide 16's "The lessons learned while attempting to solve these problems" and of the 2026-09-07 post's "the process of solving the problem itself"), and at a fixed r and a fixed attempt rate a (the same a at both speeds: renewal from attempting that does not change with the harvest speed or with who or what is solving), for a positive stock and speeds with 0 < s(1−r)−a < 2, speed strictly lowers the lifetime sum, which becomes sP₀/(s(1−r)−a), the per-solution formula at the effective renewal factor r + a/s. The fixed a carries this result as a fixed r carries the cancellation: the closed form depends on speed and attempt rate only through a/s, for positive speeds the faster closed form is smaller iff its a/s is smaller, and an attempt rate in proportion to the speed cancels the speed again. The inequality between the sums holds on the whole band; it compares numbers of problems solved only where both speeds are physical, 0 ≤ s ≤ 1 and s(1−r)−a ≤ 1 (elsewhere in the band, e.g. s = 3/2, r = 0, a = 1/10, the first harvest exceeds the pool and, as for the per-solution formula on 1 < s(1−r) < 2, the sum no longer counts problems). For the undiscounted total, at a fixed r and a fixed a, where renewal comes from decides the sign of speed's effect. The cancellation is conservation: for any harvest sequence whatever, (1−r)·(harvest so far) = P₀ − (pool now), so any schedule that drains the pool, at any speed, has cumulative harvest tending to P₀/(1−r). Speed drops out because the model assumes every problem is eventually solved, no inflow besides the follow-ups of solved problems (a fixed P₀, no renewal from attempts), an infinite undiscounted horizon and a fixed r; these assumptions carry the result. With attempt renewal and a positive stock the pool never shrinks iff s(1−r) ≤ a, so at a fixed r < 1 and a fixed a > 0 the same field's pool never shrinks at low speed and shrinks at high speed. For r < 1 and a non-negative stock, a faster harvester whose pool stays non-negative (s ≤ s' and s'(1−r) ≤ 1) is never behind at any step, and with a positive stock and s < s' it is strictly ahead from step 1 on; in the alternating band 1 < s(1−r) < 2 it can be behind. Consequences, all theorems about the model with a positive stock: at admissible speeds a faster harvester with a lower renewal factor (r' < r < 1) leads at the first step and trails in the limit; with r' < r < 1 and any two admissible speeds (no speed ordering) the lower-renewal harvester's cumulative count is eventually below the other's forever, a one-count temporal analogue of the 2026-09-05 bounded-gaps counterfactual, which is known here only through the summary page's paraphrase ("more numerical progress and far less mathematics", two measures at one date, which one count cannot represent); with r < 0 (each solution also spoils other open problems, our reading of slide 16's "sterilize the surrounding field") an admissible harvester's lifetime yield is strictly below the initial stock; at r = 1 the pool is constant and, at any positive speed, the cumulative yield unbounded. A kernel-checked neighbourhood exploration (slide 25's "neighborhood of a theorem"), for a positive stock and a nonzero speed (so that the first harvest s·P₀ is nonzero), shows the summability region 0 < s(1−r) < 2 is sharp and is not nested with the non-negative-pool region s(1−r) ≤ 1: inside the summability region the pool stays non-negative exactly on 0 < s(1−r) ≤ 1, the band 1 < s(1−r) < 2 is summable with a negative pool, and s(1−r) ≤ 0 with s ≠ 0 (e.g. r = 1, s > 0) has a non-negative pool and no finite total (at s = 0 the harvest is identically 0 and sums to 0). A physical reading also needs 0 ≤ s ≤ 1 (and, in the attempt model, s(1−r)−a ≤ 1).
relevance: Tao's renewable-cycle diagram is qualitative. Writing the smallest model it suggests turns "Indiscriminate use of AI to solve problems in a non-renewable fashion damages the long-term health and progress of the field" into a statement with a precise core: for the undiscounted lifetime total, where renewal comes from decides the sign of speed's effect. Credited per solved problem, renewal gives a conservation identity: everything that enters the pool (P₀ plus r per solved problem) eventually leaves it (harvested, or for r < 0 spoiled), so harvest speed drops out of the lifetime total. Credited to attempting (our reading of slide 16 and the 2026-09-07 post), it makes speed strictly lower the lifetime total at a fixed r and a fixed attempt rate a; an attempt rate rising in proportion to the speed would cancel the speed again, so the fixed a carries that result. Discounting the total makes speed strictly raise it. In the per-solution model, holding the initial stock P₀ fixed, with no inflow of new problems and an undiscounted total, every long-run effect of AI on the lifetime yield therefore runs through the renewal factor; with attempt renewal it runs through the effective factor r + a/s, in which the speed appears. Tao's sources name a second channel the model does not have, which in the model's terms is enlarging the stock, by AI or by prospecting (slide 12: imaginative use of AI expands the research frontier; 2026-09-08: a new tool can "enlarge the radius of the sphere of results one can plausibly reach", though he adds that a notable feature of the current AI era is "the absence of any definitive such boundaries"; 2026-09-07: prospecting for new sources of problems, proposed there as one response to their depletion, not as something AI does). The model's assumptions (proportional harvest, deterministic fluid pool, constant r, renewal credited per solved problem, a closed pool, every problem eventually solved, an infinite undiscounted horizon) are ours, not Tao's, and are named; so is the attempt-renewal variant and its rate a, held fixed as the speed changes.
diffRationale: Geometric series via hasSum_geometric_of_abs_lt_one and summable_geometric_iff_norm_lt_one; the speed-independence by tsum uniqueness; conservation by induction on Finset.sum_range_succ for arbitrary sequences (with an optional inflow term); the drained-pool limit via Tendsto.div_const, upgraded to HasSum under a non-negative harvest by hasSum_iff_tendsto_nat_of_nonneg, with an alternating-harmonic counter-model (Antitone.tendsto_alternating_series_of_tendsto_zero, Real.not_summable_one_div_natCast) showing the upgrade needs a sign condition; the every-step speed comparison by pow_le_pow_left₀ (pow_lt_pow_left₀ for the strict form) on the conservation identity; the discounted and attempt-renewal variants by the same geometric series with ratios δ(1 − s(1−r)) and 1 − s(1−r) + a, compared by div_lt_div_iff₀ and nlinarith, and the effective renewal factor by field_simp; the eventual-trailing statement through HasSum.tendsto_sum_nat and Filter.Tendsto.eventually_lt; counter-models at the two boundary points of the summability region, in the alternating band, and at r = 1; the general non-nesting statements by combining harvest_summable_iff with pool_nonneg_iff. Zero sorrys, zero axioms.
ref: Tao, "Math 2.0", Caltech (2026-10-09), slides 8, 12, 16–19, 25; Tao, Mastodon threads of 2026-09-02, 2026-09-07, 2026-09-08, 2026-10-06 (as fetched); the 2026-09-05 bounded-gaps thread (mathstodon 117219548485446992) only through the AI-views summary page's paraphrase (not fetched); Tao, AI-views living summary, Part V
url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Tao, open problems as a non-renewable resource (Mastodon, 2026-09-02) | https://mathstodon.xyz/@tao/117204929023813310 | paper
  - Tao, the ETP as a case study (Mastodon, 2026-09-07) | https://mathstodon.xyz/@tao/117230983266837293 | paper
  - Tao, scarcity among infinitely many problems (Mastodon, 2026-09-08) | https://mathstodon.xyz/@tao/117237320796901560 | paper
  - Tao, what a Math 1.0 breakthrough generates (Mastodon, 2026-10-06) | https://mathstodon.xyz/@tao/117395267721642920 | paper
  - Terence Tao on AI (living summary) | https://teorth.github.io/tao-web/ai-views.html | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
Slide 18 of Tao's Caltech lecture draws the Math 1.0 "ecosystem" as a cycle:
"Open problems are solved in a renewable cycle; and the insights gained from
solving pure math problems can be safely transferred to applied problems."
Slide 19 adds the AI arrow and the warning: "Indiscriminate use of AI to solve
problems in a non-renewable fashion damages the long-term health and progress
of the field". The Mastodon posts behind it say what renews the cycle: a
breakthrough generates talks, workshops, collaborations, and "followup problems
are shared" (2026-10-06); "it is usually the process of solving the problem
itself which naturally suggests what the next directions will be" (2026-09-07).

The smallest model that diagram suggests has two numbers. Each step harvests a
fraction `s` of the pool of promising open problems; each solved problem
returns `r` follow-up problems; nothing else enters the pool. The pool is then
geometric with ratio `1 − s(1−r)`, and its total harvest is a geometric series.
The sum is the module's main fact:

  total ever solved = P₀ / (1 − r), whenever 0 < s(1−r) < 2,

and the harvest speed `s` has cancelled (`lifetime_yield_eq`,
`lifetime_yield_independent_of_speed`).

That headline has a scope, and the module proves its edges. With renewal
credited per solution and an undiscounted infinite-horizon total, speed
cancels. Discount the total and speed helps
(`discounted_yield_strictMono_speed`). Credit renewal to attempting, where
slide 16 and the 2026-09-07 post locate the lessons (reading those lessons as
follow-up problems is our step), at an attempt rate `a` that does not change
with the speed, and speed hurts (`attempt_renewal_speed_hurts`). For the
undiscounted total, at a fixed `r` and a fixed `a`, where renewal comes from
decides the sign of speed's effect.

The cancellation is bookkeeping, not a property of the geometric series. For
any pool and harvest sequences obeying the recurrence (next pool = pool −
harvest + r · harvest), `(1 − r) · (harvest so far) = P₀ − (pool now)`
(`conservation`). So any harvest schedule that drains the pool, at any speed
and with any time profile, has cumulative harvest tending to `P₀ / (1 − r)`
(`lifetime_yield_of_drain`; it is an unconditional sum when the harvest is
non-negative, `lifetime_yield_of_drain_hasSum`, and not in general,
`drain_without_hasSum`). Speed drops out because the model assumes that every
problem in the pool is eventually solved, that nothing enters the pool except
the follow-ups of solved problems (a fixed `P₀`, no exogenous inflow, and no
renewal from time spent on problems still open), that the horizon is infinite
and undiscounted, and that the comparison is at a fixed `r` (speed is not
allowed to change renewal; when it does, the total changes through `r`, which is
the case `fast_low_renewal_crossover` treats, and through the effective factor
`r + a/s` in the attempt variant below). These assumptions carry the
result; proportional harvesting only decides whether and when the pool drains.
The first of them models capability as speed and never as reach; slide 8
describes the present frontier otherwise: most of its problems "remain
unsolved, even with massive computational expenditure". With an inflow the same
bookkeeping adds the total inflow to the stock (`conservation_with_inflow`), and
at a finite horizon the count `(P₀ − pool n)/(1 − r)` does depend on `s`
(`cumulative_harvest_eq`).

Two of those assumptions are dropped here by theorem. Discounting first:
weight the harvest at step `t` by `δ^t`, and the discounted total is
`s·P₀ / (1 − δ(1 − s(1−r)))` (`discounted_hasSum`). For a discount factor
`0 < δ < 1`, a positive stock and two admissible speeds `s < s'`, the faster
harvester's discounted yield is strictly larger
(`discounted_yield_strictMono_speed`; after cross-multiplying the closed forms,
the gap is `P₀(s' − s)(1 − δ)`, `discounted_closed_strictMono_speed`). The
undiscounted totals are equal; any discount breaks the tie in favour of speed.

Then the source of renewal. The model credits renewal only to solved problems.
Slide 16 puts the value elsewhere: "The lessons learned while attempting to
solve these problems — whether they succeed, fail, or achieve partial
progress — are often more valuable than the final solution to the problem
itself", and "Reaching these lighthouses prematurely by automated tools can
disrupt the exploration of the paths not taken". The 2026-09-07 thread reports
"noticeable opportunity costs with moving too rapidly" and says "it is usually
the process of solving the problem itself which naturally suggests what the
next directions will be". Reading those lessons as follow-up problems that
enter the pool at a rate `a` per open problem per step, besides the `r` per
solved problem, is our modelling step (`poolA`, `poolA_succ`). The harvest
then sums to `s·P₀ / (s(1−r) − a)` whenever `0 < s(1−r) − a < 2`
(`harvestA_hasSum`), and with `a > 0` and a positive stock, at a fixed `r`, a
fixed attempt rate `a` and two speeds in that band, the sum is strictly lower
at the higher speed (`attempt_renewal_speed_hurts` for the closed forms,
`attempt_lifetime_yield_strictAnti_speed` for the sums; after
cross-multiplying, the gap is `P₀·a·(s' − s)`). The inequality holds on the
whole band. It compares numbers of problems solved only where both speeds are
physical, `0 ≤ s ≤ 1` and `s(1−r) − a ≤ 1` (`physicalA_iff`); elsewhere in
the band, as for the per-solution formula on `1 < s(1−r) < 2`, the sums no
longer count problems (at `s = 3/2`, `r = 0`, `a = 1/10` the first harvest
exceeds the pool). Equivalently, the closed form is the per-solution formula
`P₀ / (1 − r_eff)` at the effective renewal factor `r_eff = r + a/s`
(`attempt_effective_renewal`), in which the speed appears: in this reading
speed lowers the lifetime yield with no change in `r`, without the premise
that AI solutions return fewer follow-ups, but with a premise of its own. The
attempt rate `a` is the same at both speeds: the renewal from attempting, per
open problem per step, does not change with the harvest speed or with who or
what is solving. That fixed `a` carries the result, as the fixed `r` carries
the cancellation. The closed form depends on the speed and the attempt rate
only through `a/s`; with the rate allowed to differ between the speeds, the
faster closed form is smaller iff its `a/s` is smaller
(`attempt_closed_lt_iff`). An attempt rate in proportion to the speed cancels
the speed again (doubling both leaves the yield unchanged; inline test), and
one rising faster than in proportion makes the faster closed form larger. For
a positive stock the attempt pool never shrinks iff `s(1−r) ≤ a`
(`attempt_renewable_iff`), so at a fixed `r < 1` and a fixed `a > 0` the same
field's pool never shrinks at low speed and shrinks at high speed: one formal
reading of slide 19's "solve problems in a non-renewable fashion" in which
the speed, at a fixed `r` and a fixed `a`, makes the difference, not a lower
`r` (reading slide 16's "prematurely" as speed is ours).

Where the pool stays non-negative, speed moves solutions earlier: for `r < 1`,
a non-negative stock and `s ≤ s'` with `s'(1−r) ≤ 1`, the faster harvester's
cumulative count is at least the slower one's at every step
(`faster_ahead_at_every_step`; the case `r ≥ 1` is not proved here), and with
a positive stock and `s < s'` it is strictly larger from step 1 on
(`faster_strictly_ahead`). In the alternating band `1 < s(1−r) < 2` this can
fail (`faster_behind_in_alternating_band`). In the per-solution model with an
undiscounted total, only renewal, or the stock, changes how many solutions
there ever are. In that model, holding the initial stock `P₀` fixed, with no
inflow of new problems, every long-run effect of AI on the lifetime yield
therefore runs through `r`; with attempt renewal it runs through the effective
factor `r + a/s`, in which the speed appears. Tao's 2026-10-06 post reports that
autonomous solving generates less of the follow-on activity ("Many fewer
seminars, workshops, collaborations, or other activities are being
generated"); reading that as a lower `r` is our modelling step. Tao's sources
also name a channel the model does not have, which in this model's terms is
enlarging the stock, by AI or by prospecting. Slide 12: "Once we adopt AI more
imaginatively, the research frontier of mathematics will expand
significantly". The 2026-09-07 thread proposes prospecting for new sources of
problems as one response to their depletion (not as something AI does). The
2026-09-08 thread says the flattening a new tool causes is often counteracted
by its ability to "enlarge the radius of the sphere of results one can
plausibly reach", and then notes "the absence of any definitive such
boundaries" in the current AI era. The lifetime yield is strictly increasing
in `P₀` (`lifetime_yield_strictMono_stock`), and the speed cancellation says
nothing about that channel.

The corollaries below are each set beside a source: the summary page's
paraphrase of the 2026-09-05 bounded-gaps counterfactual (speed against
renewal), slide 16 and the 2026-09-08 thread (`r < 0`), Tao's 2026-09-07
sentence on mining (`r = 0`) and slide 18 (`r = 1`). A faster harvester with
lower renewal leads at the first step and trails in the lifetime total
(`fast_low_renewal_crossover`). With `r' < r < 1`, at any two
admissible speeds, the lower-renewal harvester's cumulative count is eventually
below the other's forever (`fast_harvester_eventually_trails`; no speed
ordering is needed). That is a one-count temporal analogue of the bounded-gaps
counterfactual of 2026-09-05, known here only through the summary page, whose
paraphrase says the AI-era timeline "ends 2026 with more numerical progress and
far less mathematics". The page's sentence is about two measures diverging at
one date; a model with one count cannot represent that.

With `r < 0`, our extrapolation in which each solution also spoils `|r|` other
open problems, an admissible harvester's lifetime yield is strictly below the
initial stock (`contamination_lifetime_yield_lt_stock`). Its nearest support in
the sources is slide 16 (reaching lighthouses prematurely can "sterilize the
surrounding field") and the 2026-09-08 thread (AI tools have flattened the
difficulty landscape, "thus destroying the ability to locate promising new
problems in that area"). The 2026-09-07 thread is more ambiguous support: early
automated sweeps "may have accidentally obscured some potentially fruitful
problems", which Tao says he lacks the counterfactual data to confirm, and the
obscured problems may be the very implications the sweeps resolved, a loss on
the same problems that would lower `r` rather than make it negative. Tao's
own "contaminated" (2026-09-02: a problem with a public solution is of reduced
use for evaluating AI models) and "contaminates" (2026-10-06: knowing that a
solution exists spoils the search for alternate routes to the same problem)
concern the solved problem itself; in this model they lower `r` toward 0, or
the value of each solved problem, and do not make `r` negative. Pure mining,
`r = 0`, yields exactly the stock (`mining_lifetime_yield_eq_stock`): the
model's reading of the 2026-09-07 sentence that open problems "are being mined
as a non-renewable resource". At `r = 1` the pool never shrinks and, for a
positive stock and a positive speed, the cumulative yield is unbounded
(`renewable_cumulative_unbounded`): the renewable cycle of slide 18.

The module also carries out slide 25's "neighborhood of a theorem" on its own
headline. Every region statement here is for a positive stock and a nonzero
speed, so that the first harvest `s·P₀` is nonzero. The summability region
`0 < s(1−r) < 2` is sharp: at either endpoint the harvest is not summable
(`harvest_summable_iff`, with counter-models at `s(1−r) = 0` and
`s(1−r) = 2`). The pool stays non-negative iff `s(1−r) ≤ 1`
(`pool_nonneg_iff`), and the two regions are not nested. Inside the
summability region the pool stays non-negative exactly on the band
`0 < s(1−r) ≤ 1` (`summable_and_nonneg_iff`); on `1 < s(1−r) < 2` the lifetime
formula holds with a negative pool (`summable_with_negative_pool`; the point
`s = 1`, `r = −1/2` is `formula_outlives_physics`); on `s(1−r) ≤ 0`, for
example `r = 1` at a positive speed, the pool is non-negative and the harvest
has no finite total (`nonneg_pool_not_summable_of_nonpos`; the point
`s = r = 1` is `nonneg_pool_without_summability`). The nonzero speed matters
there: at `s = 0` the harvest is identically 0 and sums to 0
(`zero_speed_hasSum`). A non-negative pool is not yet a physical reading:
that also needs `0 ≤ s ≤ 1`, so that harvests are non-negative and never
exceed the pool (`physical_iff`). The hypothesis that
keeps the pool non-negative is not the hypothesis the conclusion needs. The
attempt model has the same gap: its physical region is `0 ≤ s ≤ 1` and
`s(1−r) − a ≤ 1` (`physicalA_iff`), and the band `0 < s(1−r) − a < 2` of its
lifetime formula is not inside it.
Automatically exploring a theorem's neighbourhood is one of the Math 2.0 uses
of AI that slide 25 lists.

The model is ours: proportional harvesting, a deterministic fluid pool, a
constant renewal factor credited per solved problem, a closed pool (fixed
`P₀`, no inflow except the follow-ups of solved problems), no distinction
between problems, every problem eventually solved, an infinite undiscounted
horizon. So are its two variants, the discount factor `δ` and the attempt
renewal rate `a`, held fixed as the speed changes. Tao draws a cycle; he does
not write `P₀/(1−r)`.
-/

/- PLAIN
Think of a fishing lake that restocks itself only from its own catch: every fish caught brings in some number of new fish (here, every solved problem suggests follow-up problems), and no fish arrive from anywhere else. If each catch brings back fewer than one new fish, the lake slowly empties, and the total you will ever catch is a fixed amount set by how many fish the lake started with and how many new fish each catch brings back. How fast you fish does not change that total, because at any speed the lake empties sooner or later and the same fish leave it; speed only changes when. Fish stocked from outside on a fixed schedule do not change that either: they only add to the total. If a fish caught sooner is worth more than one caught later, the faster fleet's catch is worth more, though it is no larger. If the lake also restocks from the fish still swimming in it (time spent working on a problem suggests new ones, whether or not it gets solved), a faster fleet leaves less time for that, and, as long as that restocking rate does not grow with the fleet's speed, its lifetime catch is smaller. A faster fleet gets more fish this week, but if it scares away the restocking, it ends up with less over the lake's whole life. If catching a fish also kills others nearby (a solution that makes neighbouring problems no longer worth working on), you end up with fewer fish than were in the lake to begin with. And if every catch brings back exactly one, the lake never empties.
confidence: 80
breaks: real problems are not interchangeable fish, follow-ups are not a constant fraction, and the model has no notion of which problems matter; the total ignores speed under the model's assumptions that the pool drains, nothing enters it at a rate that depends on how long problems stay open, and the total is undiscounted (the module proves that renewal from attempts, at a rate that does not change with speed, makes speed lower the total and that a discount makes speed raise it), so it says nothing about AI opening new waters (a larger starting stock), which Tao expects from imaginative use; it captures the bookkeeping of renewal, not the judgement of which problems are worth having.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="40" cy="44" rx="28" ry="16" stroke="var(--blue)"/>
  <path d="M30 44 q 4 -4 8 0 q -4 4 -8 0 Z" stroke="var(--text2)"/>
  <path d="M44 48 q 4 -4 8 0 q -4 4 -8 0 Z" stroke="var(--text2)"/>
  <path d="M40 12 L 40 26" stroke="var(--text2)"/>
  <path d="M40 26 q 0 4 -4 4" stroke="var(--text2)"/>
  <path d="M64 30 C 74 20, 74 64, 60 60" stroke="var(--green)" stroke-dasharray="3 3"/>
  <path d="M62 56 L 60 60 L 64 62" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "Slide 8: most of the problems at the current frontier 'remain unsolved, even with massive computational expenditure'. Slide 12: 'Once we adopt AI more imaginatively, the research frontier of mathematics will expand significantly.' Slide 16: open problems as 'lighthouses'; reaching them prematurely 'can disrupt the exploration of the paths not taken, and sterilize the surrounding field'. Slide 18: 'Open problems are solved in a renewable cycle'. Slide 19: 'Indiscriminate use of AI to solve problems in a non-renewable fashion damages the long-term health and progress of the field'. Slide 25: automatically exploring the 'neighborhood of a theorem'."

PAPER: Tao, Mastodon thread, 2026-09-02 (posts 1/3 to 3/3; the summary page's date; the server timestamps are 2026-09-03 UTC)
  url: https://mathstodon.xyz/@tao/117204929023813310
  "Problems whose solutions are public are deemed 'contaminated' and 'of permanently reduced utility for evaluating such models'; pre-AI-era open problems 'have become something resembling a non-renewable resource'; solutions as spoilers; releasing the IGP24 polynomials 'permanently degraded the ability to crowdsource this type of difficulty map in the future' (the first-stage map itself is 'a valuable map', and the organizers judged the tradeoff worth making); with Duminil-Copin, a warning against the 'strip-mining of open problems'."

PAPER: Tao, Mastodon thread, 2026-09-07 (posts 1/3 to 3/3)
  url: https://mathstodon.xyz/@tao/117230983266837293
  "The ETP case study: an automated finite counterexample might have pre-empted a more interesting method; early automated sweeps 'may have accidentally obscured some potentially fruitful problems', 'although we do not have the counterfactual data to confirm these suspicions definitively'; 'there is no practical way to undo this'; open problems 'are being mined as a non-renewable resource'; prospecting for new sources of problems (Tao's spelling there is 'propspecting'); 'it is usually the process of solving the problem itself which naturally suggests what the next directions will be'."

PAPER: Tao, Mastodon thread, 2026-09-08 (posts 1/4 to 4/4)
  url: https://mathstodon.xyz/@tao/117237320796901560
  "A new tool can 'enlarge the radius of the sphere of results one can plausibly reach, creating new boundaries to fruitfully explore'; AI tools 'have flattened the difficulty landscape now in many areas of the subject, thus destroying the ability to locate promising new problems in that area'."

PAPER: Tao, Mastodon thread, 2026-10-06 (posts 1/4 to 4/4)
  url: https://mathstodon.xyz/@tao/117395267721642920
  "What renews the Math 1.0 cycle (talks, workshops, collaborations, 'followup problems are shared') and why autonomous solving generates less of it ('Many fewer seminars, workshops, collaborations, or other activities are being generated from these results compared to traditional breakthroughs'); 'a problem that has been "solved" cannot be somehow reverted to become "unsolved"'; the mere knowledge that a solution exists 'contaminates' efforts to find alternate routes to the same problem."

PAPER: Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, last updated 2026-10-09
  url: https://teorth.github.io/tao-web/ai-views.html
  "Part V, 'Answers versus insight' and 'Math 1.0 and Math 2.0'. The 2026-09-05 bounded-gaps counterfactual was not fetched; this module knows it only through the page's paraphrase, whose words (not Tao's) are that the timeline 'ends 2026 with more numerical progress and far less mathematics'. The page is AI-drafted and reviewed by Tao."
-/

import Mathlib.Analysis.PSeries
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Topology.Order.OrderClosed
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.Renewal

A two-parameter model of Tao's renewable cycle (Math 2.0, slides 16–19).
Companion paper: *Math 2.0, Compiled* (`Papers/math-2-0/`, V1.0, `/math-2-0`).

## The model

- `pool P₀ s r t = P₀ · (1 − s(1−r))^t` — open promising problems at step `t`
- `harvest P₀ s r t = s · pool P₀ s r t` — problems solved at step `t`
- `pool_succ`: next pool = pool − harvest + `r` · harvest; nothing else enters
- variant: `poolA P₀ s r a t = P₀ · (1 − s(1−r) + a)^t`, `harvestA = s · poolA`;
  `poolA_succ` adds `a` follow-ups per problem still open (renewal from
  attempting)

## The headline, with its scope

With renewal credited per solution and an undiscounted infinite-horizon total,
speed cancels (`lifetime_yield_independent_of_speed`). Discount the total and
speed helps (`discounted_yield_strictMono_speed`). Credit renewal to attempting
(our reading of slide 16 and the 2026-09-07 post), at an attempt rate `a` that
does not change with the speed, and speed hurts
(`attempt_renewal_speed_hurts`, `attempt_lifetime_yield_strictAnti_speed`;
the fixed `a` carries this as the fixed `r` carries the cancellation,
`attempt_closed_lt_iff`; the sums count problems only in the physical region
of `physicalA_iff`). For the undiscounted total, at a fixed `r` and a fixed
`a`, where renewal comes from decides the sign of speed's effect.

## Main results

| Theorem | Reading |
|---|---|
| `harvest_hasSum`, `lifetime_yield_eq` | total ever solved = `P₀ / (1 − r)` when `0 < s(1−r) < 2` |
| `lifetime_yield_independent_of_speed` | the harvest speed cancels (at a fixed `r`, renewal per solution, undiscounted total) |
| `conservation`, `conservation_with_inflow`, `cumulative_harvest_eq` | any harvest sequence: `(1 − r)·(harvest so far) = P₀ (+ inflow so far) − pool now`; the cancellation is this bookkeeping |
| `lifetime_yield_of_drain`, `lifetime_yield_of_drain_hasSum`, `drain_without_hasSum` | any schedule that drains the pool, at any speed: cumulative harvest → `P₀ / (1 − r)`; an unconditional sum for a non-negative harvest, not in general |
| `faster_ahead_at_every_step` | `r < 1`, `P₀ ≥ 0`, `s ≤ s'`, `s'(1−r) ≤ 1` (both pools non-negative): the faster harvester is never behind at any step (its cumulative count is at least the slower one's) |
| `faster_strictly_ahead` | the same with `P₀ > 0` and `s < s'`: strictly ahead from step 1 on |
| `faster_behind_in_alternating_band` | in `1 < s(1−r) < 2` the faster harvester can be behind |
| `discounted_hasSum` | discounted total `∑ δ^t · harvest = s·P₀ / (1 − δ(1 − s(1−r)))` when `δ(1 − s(1−r))` has absolute value below 1 |
| `discounted_closed_strictMono_speed`, `discounted_yield_strictMono_speed` | `0 < δ < 1`, `P₀ > 0`, admissible `s < s'`: speed strictly raises the discounted yield |
| `poolA_succ`, `harvestA_hasSum` | renewal from attempting (`a` follow-ups per open problem per step): lifetime yield `s·P₀ / (s(1−r) − a)` when `0 < s(1−r) − a < 2` |
| `attempt_effective_renewal` | for `s ≠ 0` that is `P₀ / (1 − (r + a/s))`: effective renewal `r + a/s` |
| `attempt_renewal_speed_hurts`, `attempt_lifetime_yield_strictAnti_speed` | `a > 0`, `P₀ > 0`, fixed `r`, one attempt rate `a` at both speeds, `s < s'` in the band: speed strictly lowers the lifetime sum (a count of problems where both speeds are physical, `physicalA_iff`) |
| `attempt_closed_lt_iff` | `P₀ > 0`, positive speeds, rates `a` at `s` and `a'` at `s'`: the closed form at `(s', a')` is smaller iff `a'/s' < a/s`; the fixed `a` carries the attempt result |
| `attempt_renewable_iff` | `P₀ > 0`: the attempt pool never shrinks iff `s(1−r) ≤ a` |
| `physicalA_iff` | `P₀ > 0`: non-negative attempt-model harvests never exceeding a non-negative pool iff `0 ≤ s ≤ 1` and `s(1−r) − a ≤ 1` |
| `renewal_beats_speed` | `r' < r < 1` ⇒ strictly lower closed-form yield; it is the lifetime yield at any admissible speeds |
| `lifetime_yield_strictMono_stock` | a larger initial stock gives a strictly larger lifetime yield (the channel the model holds fixed) |
| `fast_low_renewal_crossover` | faster + less renewal: ahead at step 0, behind in total |
| `fast_harvester_eventually_trails` | `P₀ > 0`, `r' < r < 1`, both speeds admissible, no speed ordering: behind in the cumulative count from some step on, forever |
| `contamination_yield_lt_stock` | closed form only: `r < 0` ⇒ `P₀ / (1 − r) < P₀` |
| `contamination_lifetime_yield_lt_stock` | `r < 0`, admissible speed: the lifetime yield is below the initial stock |
| `mining_yield_eq_stock`, `mining_lifetime_yield_eq_stock` | `r = 0`: the lifetime yield is the stock |
| `renewable_cumulative_unbounded` | `r = 1`: the pool never shrinks, cumulative yield unbounded |
| `harvest_summable_iff` | for a nonzero first harvest `s·P₀`, the summability region `0 < s(1−r) < 2` is sharp |
| `pool_nonneg_iff` | for `P₀ > 0`, the pool stays ≥ 0 iff `s(1−r) ≤ 1` (the non-negative-pool region) |
| `summable_and_nonneg_iff`, `summable_with_negative_pool`, `nonneg_pool_not_summable_of_nonpos` | for `P₀ > 0` and `s ≠ 0` the two regions are not nested: they share exactly `0 < s(1−r) ≤ 1`; `1 < s(1−r) < 2` is summable with a negative pool; `s(1−r) ≤ 0` has a non-negative pool and no finite total |
| `formula_outlives_physics`, `nonneg_pool_without_summability` | the same two facts at single points (`s = 1`, `r = −1/2`; `s = r = 1`) |
| `zero_speed_hasSum` | at `s = 0` the harvest is identically 0 and sums to 0, so `s ≠ 0` is needed above |
| `physical_iff` | non-negative harvests never exceeding a non-negative pool iff `0 ≤ s ≤ 1` and `s(1−r) ≤ 1` |

## Modelling choices, named

Proportional harvesting at a constant rate; a deterministic fluid pool; a
constant renewal factor; all problems interchangeable. None of this is Tao's;
it is the smallest model in which his diagram has a sum.

The speed-independence rests on further choices, which carry it more than
proportional harvesting does (`conservation`): a closed pool (a fixed initial
stock `P₀`, no inflow of new problems except the follow-ups of solved
problems, so no renewal accrues from time spent on problems still open; with
such renewal, at an attempt rate `a` that does not change with the speed,
speed lowers the lifetime yield, `attempt_renewal_speed_hurts`, and an
attempt rate in proportion to the speed would cancel it again,
`attempt_closed_lt_iff`);
every problem in the pool eventually solved, so capability is modelled as
speed and never as reach (slide 8's observation that most frontier problems
"remain unsolved, even with massive computational expenditure" is what this
leaves out); an infinite, undiscounted horizon (under any discount `0 < δ < 1`
speed raises the discounted yield, `discounted_yield_strictMono_speed`); and a
comparison at a fixed `r`, so that speed is not allowed to change renewal.
Enlarging the stock, by AI (slide 12's expanding frontier) or by prospecting
for new sources of problems (2026-09-07), would act through `P₀` or an inflow
term, which this model holds fixed or omits.
-/

namespace PhysProof.ProofEconomy

open Filter Topology

/-! ## The model -/

/-- The pool's per-step ratio: what remains after harvesting a fraction `s`
    and receiving `r` follow-ups per solved problem. -/
def renewalRatio (s r : ℝ) : ℝ := 1 - s * (1 - r)

/-- Open promising problems after `t` steps, starting from `P₀`. -/
noncomputable def pool (P₀ s r : ℝ) (t : ℕ) : ℝ := P₀ * renewalRatio s r ^ t

/-- Problems solved at step `t`. -/
noncomputable def harvest (P₀ s r : ℝ) (t : ℕ) : ℝ := s * pool P₀ s r t

/-- The pool starts at the initial stock. -/
theorem pool_zero (P₀ s r : ℝ) : pool P₀ s r 0 = P₀ := by simp [pool]

/-- **The model's defining recurrence.** The next pool is the current pool,
    minus what was harvested, plus `r` follow-ups per solved problem. Nothing
    else enters the pool. -/
theorem pool_succ (P₀ s r : ℝ) (t : ℕ) :
    pool P₀ s r (t + 1) = pool P₀ s r t - harvest P₀ s r t + r * harvest P₀ s r t := by
  simp only [harvest, pool, renewalRatio, pow_succ]
  ring

/-- The harvest as an explicit geometric sequence. -/
theorem harvest_eq (P₀ s r : ℝ) : harvest P₀ s r = fun t => (s * P₀) * renewalRatio s r ^ t := by
  funext t
  simp only [harvest, pool]
  ring

/-! ## The lifetime yield -/

/-- **The lifetime yield.** Whenever `0 < s(1−r) < 2`, the total number of
    problems ever solved is `P₀ / (1 − r)`. The geometric series supplies the
    summability and the drain of the pool; the value itself is forced by
    bookkeeping (`conservation`, `lifetime_yield_of_drain`). -/
theorem harvest_hasSum {P₀ s r : ℝ} (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    HasSum (harvest P₀ s r) (P₀ / (1 - r)) := by
  have habs : |renewalRatio s r| < 1 := by
    rw [abs_lt]; unfold renewalRatio; constructor <;> linarith
  have hg := (hasSum_geometric_of_abs_lt_one habs).mul_left (s * P₀)
  have hs : s ≠ 0 := by rintro rfl; simp at h₀
  have hr : 1 - r ≠ 0 := by intro h; rw [h, mul_zero] at h₀; exact lt_irrefl _ h₀
  rw [harvest_eq]
  convert hg using 1
  unfold renewalRatio
  field_simp
  ring

/-- The `∑'` form of `harvest_hasSum`. -/
theorem lifetime_yield_eq {P₀ s r : ℝ} (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t = P₀ / (1 - r) :=
  (harvest_hasSum h₀ h₂).tsum_eq

/-- **Harvest speed cancels from the lifetime yield.** Two harvesters with the
    same renewal factor, fishing at any two admissible speeds, solve the same
    total number of problems. The reason is `conservation`: both drain the same
    pool, and everything that enters it eventually leaves it (solved, or for
    `r < 0` spoiled). The comparison
    is at a fixed `r`, with renewal credited per solved problem and an
    undiscounted total; a discount makes speed help
    (`discounted_yield_strictMono_speed`), and renewal from attempting, at an
    attempt rate that does not change with the speed, makes it hurt
    (`attempt_renewal_speed_hurts`). -/
theorem lifetime_yield_independent_of_speed {P₀ s s' r : ℝ}
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t = ∑' t, harvest P₀ s' r t := by
  rw [lifetime_yield_eq h₀ h₂, lifetime_yield_eq h₀' h₂']

/-! ## Conservation: why the speed cancels

The cancellation does not come from the geometric series. It holds for any
harvest sequence obeying the recurrence, at any speed and with any time
profile, once the pool drains. -/

/-- **Conservation, with an inflow.** For any sequences `P` (pool), `h`
    (harvest) and `I` (exogenous inflow) with
    `P (t+1) = P t − h t + r · h t + I t`, after `n` steps
    `(1 − r) · ∑_{t<n} h t = P 0 + ∑_{t<n} I t − P n`. Nothing about the
    harvest rule is assumed. The renewal model has no inflow; an inflow of new
    problems would add its total to the stock. -/
theorem conservation_with_inflow {r : ℝ} (P h I : ℕ → ℝ)
    (hrec : ∀ t, P (t + 1) = P t - h t + r * h t + I t) (n : ℕ) :
    (1 - r) * ∑ t ∈ Finset.range n, h t = P 0 + ∑ t ∈ Finset.range n, I t - P n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ, Finset.sum_range_succ, mul_add, ih, hrec n]
    ring

/-- **The cancellation is conservation.** For any pool and harvest sequences
    obeying the model's recurrence (no inflow),
    `(1 − r) · ∑_{t<n} h t = P 0 − P n`: what has been harvested, net of the
    follow-ups it returned, is what has left the pool. The harvest rule, its
    speed and its time profile do not enter. -/
theorem conservation {r : ℝ} (P h : ℕ → ℝ)
    (hrec : ∀ t, P (t + 1) = P t - h t + r * h t) (n : ℕ) :
    (1 - r) * ∑ t ∈ Finset.range n, h t = P 0 - P n := by
  have := conservation_with_inflow (r := r) P h (fun _ => 0) (fun t => by rw [hrec t]; ring) n
  simpa using this

/-- The renewal model's instance of `conservation`: after `n` steps, `(1 − r)`
    times the cumulative harvest is `P₀ − pool n`. At a finite horizon this
    depends on `s` through `pool n`; only in the limit does `s` drop out. -/
theorem cumulative_harvest_eq (P₀ s r : ℝ) (n : ℕ) :
    (1 - r) * ∑ t ∈ Finset.range n, harvest P₀ s r t = P₀ - pool P₀ s r n := by
  rw [conservation (pool P₀ s r) (harvest P₀ s r) (pool_succ P₀ s r) n, pool_zero]

/-- **Any schedule that drains the pool yields `P₀ / (1 − r)`.** If the pool
    tends to 0 and `r ≠ 1`, the cumulative harvest tends to `P 0 / (1 − r)`,
    whatever the harvest rule and its speed. This is the content of the speed
    cancellation: once every problem is eventually solved and nothing enters
    the pool except the follow-ups of solved problems, the undiscounted total
    is fixed. -/
theorem lifetime_yield_of_drain {r : ℝ} (hr : r ≠ 1) (P h : ℕ → ℝ)
    (hrec : ∀ t, P (t + 1) = P t - h t + r * h t) (hP : Tendsto P atTop (𝓝 0)) :
    Tendsto (fun n => ∑ t ∈ Finset.range n, h t) atTop (𝓝 (P 0 / (1 - r))) := by
  have h1r : (1 - r) ≠ 0 := sub_ne_zero.mpr (Ne.symm hr)
  have hform : ∀ n, ∑ t ∈ Finset.range n, h t = (P 0 - P n) / (1 - r) := by
    intro n
    rw [eq_div_iff h1r, mul_comm]
    exact conservation P h hrec n
  simp_rw [hform]
  have : Tendsto (fun n => (P 0 - P n) / (1 - r)) atTop (𝓝 ((P 0 - 0) / (1 - r))) :=
    ((tendsto_const_nhds.sub hP).div_const (1 - r))
  simpa using this

/-- With a non-negative harvest, the drained-pool limit is an unconditional
    sum (`HasSum`). Without the sign condition it need not be
    (`drain_without_hasSum`). -/
theorem lifetime_yield_of_drain_hasSum {r : ℝ} (hr : r ≠ 1) (P h : ℕ → ℝ)
    (hrec : ∀ t, P (t + 1) = P t - h t + r * h t) (hP : Tendsto P atTop (𝓝 0))
    (hh : ∀ t, 0 ≤ h t) :
    HasSum h (P 0 / (1 - r)) :=
  (hasSum_iff_tendsto_nat_of_nonneg hh _).mpr (lifetime_yield_of_drain hr P h hrec hP)

/-- **A drained pool does not by itself give an unconditional sum.**
    Counter-model at `r = 0`: the harvest `h t = (−1)^t · 1/(t+1)` (the
    alternating harmonic series) with pool `P t = l − ∑_{k<t} h k`, where `l`
    is the alternating sum. The pool tends to 0, yet `h` is not summable in
    `ℝ`. So the `HasSum` form of `lifetime_yield_of_drain` needs a further
    hypothesis, such as a non-negative harvest (a negative harvest is
    unphysical in any case). -/
theorem drain_without_hasSum :
    ∃ P h : ℕ → ℝ, (∀ t, P (t + 1) = P t - h t + 0 * h t) ∧
      Tendsto P atTop (𝓝 0) ∧ ¬ Summable h := by
  set h : ℕ → ℝ := fun t => (-1) ^ t * (1 / ((t : ℝ) + 1)) with hh
  have hanti : Antitone (fun t : ℕ => 1 / ((t : ℝ) + 1)) := by
    intro a b hab
    apply one_div_le_one_div_of_le
    · positivity
    · exact_mod_cast Nat.add_le_add_right hab 1
  have hlim : Tendsto (fun t : ℕ => 1 / ((t : ℝ) + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  obtain ⟨l, hl⟩ := hanti.tendsto_alternating_series_of_tendsto_zero hlim
  refine ⟨fun n => l - ∑ t ∈ Finset.range n, h t, h, ?_, ?_, ?_⟩
  · intro t
    simp only [Finset.sum_range_succ]
    ring
  · have := (tendsto_const_nhds (x := l)).sub hl
    rw [sub_self] at this
    exact this
  · intro hs
    have habs := hs.abs
    have : Summable (fun t : ℕ => 1 / ((t : ℝ) + 1)) := by
      refine habs.congr (fun t => ?_)
      simp only [hh, abs_mul, abs_pow, abs_neg, abs_one, one_pow, one_mul]
      exact abs_of_pos (by positivity)
    have h3 : Summable (fun n : ℕ => 1 / (n : ℝ)) :=
      (summable_nat_add_iff 1).mp (by simpa [Nat.cast_add, Nat.cast_one] using this)
    exact Real.not_summable_one_div_natCast h3

/-! ## Speed: earlier, not more -/

/-- **Speed moves solutions earlier where the pool stays non-negative.** For
    `r < 1`, `s ≤ s'` and `s'(1−r) ≤ 1` (so both pools stay non-negative) and a
    non-negative stock, the faster harvester's cumulative count is at least the
    slower one's at every step. No lower bound on `s` is needed. By
    `cumulative_harvest_eq` the cumulative count is `(P₀ − P₀ q^n)/(1 − r)`
    with `q = 1 − s(1−r)`, and `0 ≤ q' ≤ q`. In the alternating band the
    comparison can fail (`faster_behind_in_alternating_band`). -/
theorem faster_ahead_at_every_step {P₀ s s' r : ℝ} (hP : 0 ≤ P₀) (hr : r < 1)
    (hss : s ≤ s') (h1' : s' * (1 - r) ≤ 1) (n : ℕ) :
    ∑ t ∈ Finset.range n, harvest P₀ s r t ≤ ∑ t ∈ Finset.range n, harvest P₀ s' r t := by
  have h1r : 0 < 1 - r := by linarith
  have hq' : 0 ≤ renewalRatio s' r := by unfold renewalRatio; linarith
  have hqq : renewalRatio s' r ≤ renewalRatio s r := by
    unfold renewalRatio; nlinarith
  have hpow : renewalRatio s' r ^ n ≤ renewalRatio s r ^ n := pow_le_pow_left₀ hq' hqq n
  have key : (1 - r) * ∑ t ∈ Finset.range n, harvest P₀ s r t ≤
      (1 - r) * ∑ t ∈ Finset.range n, harvest P₀ s' r t := by
    rw [cumulative_harvest_eq, cumulative_harvest_eq]
    simp only [pool]
    nlinarith [mul_le_mul_of_nonneg_left hpow hP]
  exact le_of_mul_le_mul_left key h1r

/-- **Strictly ahead from step 1.** Under the hypotheses of
    `faster_ahead_at_every_step`, with a positive stock and a strictly faster
    harvester (`s < s'`), the faster cumulative count is strictly larger at
    every step `n ≥ 1`. At `n = 0`, at `s = s'` and at `P₀ = 0` the two counts
    are equal, so the strict form needs each of those three hypotheses. -/
theorem faster_strictly_ahead {P₀ s s' r : ℝ} (hP : 0 < P₀) (hr : r < 1)
    (hss : s < s') (h1' : s' * (1 - r) ≤ 1) {n : ℕ} (hn : 1 ≤ n) :
    ∑ t ∈ Finset.range n, harvest P₀ s r t < ∑ t ∈ Finset.range n, harvest P₀ s' r t := by
  have h1r : 0 < 1 - r := by linarith [hr]
  have hq' : 0 ≤ renewalRatio s' r := by unfold renewalRatio; linarith [h1']
  have hqq : renewalRatio s' r < renewalRatio s r := by
    unfold renewalRatio; nlinarith [hss, h1r]
  have hpow : renewalRatio s' r ^ n < renewalRatio s r ^ n :=
    pow_lt_pow_left₀ hqq hq' (Nat.one_le_iff_ne_zero.mp hn)
  have key : (1 - r) * ∑ t ∈ Finset.range n, harvest P₀ s r t <
      (1 - r) * ∑ t ∈ Finset.range n, harvest P₀ s' r t := by
    rw [cumulative_harvest_eq, cumulative_harvest_eq]
    simp only [pool]
    nlinarith [mul_lt_mul_of_pos_left hpow hP]
  exact lt_of_mul_lt_mul_left key h1r.le

/-- **In the alternating band, faster can be behind.** With `r = 0` and stock
    1, speed `3/2` (`s(1−r) = 3/2`) has cumulative count `3/4` after two steps,
    while speed 1 has `1`. Both speeds are admissible for
    `lifetime_yield_independent_of_speed`. Speed `3/2` also harvests more than
    the pool at the first step and a negative amount at the second, so it lies
    outside the physical region of `physical_iff`. -/
theorem faster_behind_in_alternating_band :
    ∑ t ∈ Finset.range 2, harvest 1 (3 / 2) 0 t < ∑ t ∈ Finset.range 2, harvest 1 1 0 t := by
  simp [Finset.sum_range_succ, harvest, pool, renewalRatio]
  norm_num

/-! ## Discounting: speed helps

The cancellation needs an undiscounted total. Weight the harvest at step `t`
by `δ^t` and the total is another geometric series, in which the speed does
not cancel. -/

/-- **The discounted lifetime yield.** Weighting the harvest at step `t` by
    `δ^t`, the discounted total is `s·P₀ / (1 − δ·(1 − s(1−r)))` whenever
    `|δ·(1 − s(1−r))| < 1`. At `δ = 1` this is `harvest_hasSum`'s
    `P₀ / (1 − r)` (for `0 < s(1−r)`; see the inline test below). -/
theorem discounted_hasSum {P₀ s r δ : ℝ} (h : |δ * renewalRatio s r| < 1) :
    HasSum (fun t => δ ^ t * harvest P₀ s r t) (s * P₀ / (1 - δ * renewalRatio s r)) := by
  have hg := (hasSum_geometric_of_abs_lt_one h).mul_left (s * P₀)
  convert hg using 1
  · funext t; rw [harvest_eq]; simp only [mul_pow]; ring
  · exact div_eq_mul_inv _ _

/-- The discounted closed forms, compared. With `δ < 1`, a positive stock,
    `s < s'` and both denominators positive, the faster harvester's closed form
    is strictly larger: after cross-multiplying, the gap is
    `P₀ (s' − s)(1 − δ)`. No condition on `r` is needed. -/
theorem discounted_closed_strictMono_speed {P₀ s s' r δ : ℝ} (hP : 0 < P₀)
    (hδ1 : δ < 1) (hss : s < s')
    (hD : 0 < 1 - δ * renewalRatio s r) (hD' : 0 < 1 - δ * renewalRatio s' r) :
    s * P₀ / (1 - δ * renewalRatio s r) < s' * P₀ / (1 - δ * renewalRatio s' r) := by
  unfold renewalRatio at *
  rw [div_lt_div_iff₀ hD hD']
  nlinarith [mul_pos (mul_pos hP (sub_pos.2 hss)) (sub_pos.2 hδ1)]

/-- **Discount the total and speed helps.** For a discount factor
    `0 < δ < 1`, a positive stock and two admissible speeds `s < s'`
    (`0 < s(1−r) < 2`, likewise for `s'`), the faster harvester's discounted
    lifetime yield is strictly larger. Undiscounted, the two totals are equal
    (`lifetime_yield_independent_of_speed`): the cancellation needs the
    undiscounted horizon. The admissibility hypotheses keep both sides real
    sums (outside the summable region Lean's `∑'` is 0 by convention). -/
theorem discounted_yield_strictMono_speed {P₀ s s' r δ : ℝ} (hP : 0 < P₀)
    (hδ0 : 0 < δ) (hδ1 : δ < 1) (hss : s < s')
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, δ ^ t * harvest P₀ s r t < ∑' t, δ ^ t * harvest P₀ s' r t := by
  have hab : ∀ {u : ℝ}, 0 < u * (1 - r) → u * (1 - r) < 2 →
      |δ * renewalRatio u r| < 1 := by
    intro u hu0 hu2
    unfold renewalRatio
    rw [abs_mul, abs_of_pos hδ0]
    have hu : |1 - u * (1 - r)| < 1 := by rw [abs_lt]; constructor <;> linarith
    calc δ * |1 - u * (1 - r)| < 1 * 1 := mul_lt_mul'' hδ1 hu hδ0.le (abs_nonneg _)
      _ = 1 := by ring
  have hpos : ∀ {u : ℝ}, 0 < u * (1 - r) → u * (1 - r) < 2 →
      0 < 1 - δ * renewalRatio u r := by
    intro u hu0 hu2
    linarith [(abs_lt.mp (hab hu0 hu2)).2]
  rw [(discounted_hasSum (P₀ := P₀) (hab h₀ h₂)).tsum_eq,
    (discounted_hasSum (P₀ := P₀) (hab h₀' h₂')).tsum_eq]
  exact discounted_closed_strictMono_speed hP hδ1 hss (hpos h₀ h₂) (hpos h₀' h₂')

/-! ## Renewal from attempting: speed hurts, at a fixed attempt rate

The model above credits renewal only to solved problems. Slide 16 places the
value in "The lessons learned while attempting to solve these problems", and
the 2026-09-07 post in "the process of solving the problem itself". Reading
those lessons as follow-up problems that enter the pool at a rate `a` per open
problem per step, besides the `r` per solved problem, is our modelling step.

The comparisons below hold `a` fixed: both speeds share one attempt rate, so
the renewal from attempting does not change with the harvest speed or with who
or what is solving. That assumption carries the result, as a fixed `r` carries
the speed cancellation. The closed form depends on the speed only through
`a/s` (`attempt_effective_renewal`); with the attempt rate allowed to differ,
the faster closed form is smaller iff its `a/s` is smaller
(`attempt_closed_lt_iff`), so an attempt rate rising in proportion to the
speed cancels the speed again (inline test below). -/

/-- The pool with renewal from attempting: each step harvests a fraction `s`,
    returns `r` follow-ups per solved problem and adds `a` follow-ups per
    problem still open (`poolA_succ`). At `a = 0` it is `pool`. -/
noncomputable def poolA (P₀ s r a : ℝ) (t : ℕ) : ℝ := P₀ * (renewalRatio s r + a) ^ t

/-- Problems solved at step `t` with renewal from attempting. -/
noncomputable def harvestA (P₀ s r a : ℝ) (t : ℕ) : ℝ := s * poolA P₀ s r a t

/-- **The attempt model's recurrence.** Next pool = pool − harvest +
    `r` · harvest + `a` · pool. The last term is the renewal from attempting,
    an inflow proportional to the problems still open; in
    `conservation_with_inflow` it is the inflow `I t = a · poolA t`. -/
theorem poolA_succ (P₀ s r a : ℝ) (t : ℕ) :
    poolA P₀ s r a (t + 1) =
      poolA P₀ s r a t - harvestA P₀ s r a t + r * harvestA P₀ s r a t
        + a * poolA P₀ s r a t := by
  simp only [poolA, harvestA, renewalRatio, pow_succ]; ring

/-- **The lifetime yield with renewal from attempting.** Whenever
    `0 < s(1−r) − a < 2`, the harvest sums to `s·P₀ / (s(1−r) − a)`. It is a
    total number of problems solved only where the harvests are physical,
    `0 ≤ s ≤ 1` and `s(1−r) − a ≤ 1` (`physicalA_iff`). At `a = 0` this is
    `P₀ / (1 − r)` (see the inline test below); for a fixed `a > 0`, the same
    at both speeds, and a positive stock it falls with speed
    (`attempt_renewal_speed_hurts`). -/
theorem harvestA_hasSum {P₀ s r a : ℝ} (h₀ : 0 < s * (1 - r) - a)
    (h₂ : s * (1 - r) - a < 2) :
    HasSum (harvestA P₀ s r a) (s * P₀ / (s * (1 - r) - a)) := by
  have habs : |renewalRatio s r + a| < 1 := by
    rw [abs_lt]; unfold renewalRatio; constructor <;> linarith [h₀, h₂]
  have hg := (hasSum_geometric_of_abs_lt_one habs).mul_left (s * P₀)
  have hne : 1 - (renewalRatio s r + a) = s * (1 - r) - a := by unfold renewalRatio; ring
  rw [hne] at hg
  convert hg using 1
  · funext t; simp only [harvestA, poolA]; ring
  · exact div_eq_mul_inv _ _

/-- **Effective renewal.** For `s ≠ 0`, the attempt model's closed form is the
    per-solution model's closed form `P₀ / (1 − r_eff)` at the effective
    renewal factor `r_eff = r + a/s`: the renewal per solved problem now
    involves the speed, with `r` unchanged. The speed and the attempt rate
    enter only through `a/s`: at a fixed `a > 0` the effective factor falls as
    `s` rises, and with `a` proportional to `s` it does not change.
    (When `s(1−r) − a = 0` both sides are 0 by Lean's convention for division
    by 0.) -/
theorem attempt_effective_renewal {P₀ s r a : ℝ} (hs : s ≠ 0) :
    s * P₀ / (s * (1 - r) - a) = P₀ / (1 - (r + a / s)) := by
  have h2 : 1 - (r + a / s) = (s * (1 - r) - a) / s := by field_simp [hs]; ring
  rw [h2, div_div_eq_mul_div, mul_comm]

/-- **Credit renewal to attempting, and speed hurts.** With attempt renewal
    at a rate `a > 0`, a positive stock, a fixed `r`, and `s < s'` with both
    `s(1−r) − a` and `s'(1−r) − a` positive, the faster harvester's
    closed-form lifetime yield is strictly smaller: after cross-multiplying,
    the gap is `P₀ · a · (s' − s)`. One `a` serves both speeds: the theorem
    assumes the renewal from attempting per open problem per step does not
    change with the speed, and that fixed `a` carries the result, as the fixed
    `r` carries the speed cancellation. If the attempt rate may differ between
    the speeds, the faster closed form is smaller iff its `a/s` is smaller
    (`attempt_closed_lt_iff`). The closed forms are the lifetime yields
    when also below 2 (`harvestA_hasSum`);
    `attempt_lifetime_yield_strictAnti_speed` states the version about sums. -/
theorem attempt_renewal_speed_hurts {P₀ s s' r a : ℝ} (hP : 0 < P₀) (ha : 0 < a)
    (hss : s < s') (h₀ : 0 < s * (1 - r) - a) (h₀' : 0 < s' * (1 - r) - a) :
    s' * P₀ / (s' * (1 - r) - a) < s * P₀ / (s * (1 - r) - a) := by
  rw [div_lt_div_iff₀ h₀' h₀]
  nlinarith [mul_pos (mul_pos hP ha) (sub_pos.2 hss)]

/-- **The same, for the lifetime sums.** With attempt renewal at a rate
    `a > 0` shared by both speeds (it does not change with the speed; that
    fixed `a` carries the result), a positive stock, a fixed `r` and two
    speeds `s < s'` in the band `0 < s(1−r) − a < 2`, the faster harvester's
    lifetime sum is strictly smaller. The band hypotheses keep both sides real
    sums (outside the summable region Lean's `∑'` is 0 by convention).

    The inequality holds on the whole band. It compares numbers of problems
    solved only where both speeds are physical: `0 ≤ s ≤ 1` and
    `s(1−r) − a ≤ 1`, likewise for `s'` (`physicalA_iff`). Elsewhere in the
    band the sums, as for the per-solution formula on `1 < s(1−r) < 2`, no
    longer count problems: at `s' = 3/2`, `r = 0`, `a = 1/10`, which lies in
    the band, the first harvest exceeds the pool, and the theorem still
    applies against `s = 1` (inline test below). -/
theorem attempt_lifetime_yield_strictAnti_speed {P₀ s s' r a : ℝ} (hP : 0 < P₀)
    (ha : 0 < a) (hss : s < s')
    (h₀ : 0 < s * (1 - r) - a) (h₂ : s * (1 - r) - a < 2)
    (h₀' : 0 < s' * (1 - r) - a) (h₂' : s' * (1 - r) - a < 2) :
    ∑' t, harvestA P₀ s' r a t < ∑' t, harvestA P₀ s r a t := by
  rw [(harvestA_hasSum h₀' h₂').tsum_eq, (harvestA_hasSum h₀ h₂).tsum_eq]
  exact attempt_renewal_speed_hurts hP ha hss h₀ h₀'

/-- **The fixed attempt rate carries the result.** Let the two speeds have
    their own attempt rates, `a` at speed `s` and `a'` at speed `s'`. For a
    positive stock, positive speeds and both `s(1−r) − a` and `s'(1−r) − a'`
    positive, the closed form at `(s', a')` is strictly smaller than at
    `(s, a)` iff `a'/s' < a/s`: the closed forms depend on speed and attempt
    rate only through `a/s`. With one `a > 0` for both speeds and `s < s'`
    that holds (`attempt_renewal_speed_hurts`); with an attempt rate in
    proportion to the speed (`a'/s' = a/s`) the two closed forms are equal
    (`attempt_effective_renewal`; inline test below); with `a'/s' > a/s` (an
    attempt rate rising faster than in proportion to the speed) the faster
    closed form is larger (this theorem with the roles exchanged). -/
theorem attempt_closed_lt_iff {P₀ s s' r a a' : ℝ} (hP : 0 < P₀) (hs : 0 < s)
    (hs' : 0 < s') (h₀ : 0 < s * (1 - r) - a) (h₀' : 0 < s' * (1 - r) - a') :
    s' * P₀ / (s' * (1 - r) - a') < s * P₀ / (s * (1 - r) - a) ↔ a' / s' < a / s := by
  rw [div_lt_div_iff₀ h₀' h₀, div_lt_div_iff₀ hs' hs, ← sub_pos, ← sub_pos (a := a * s')]
  have hgap : s * P₀ * (s' * (1 - r) - a') - s' * P₀ * (s * (1 - r) - a) =
      P₀ * (a * s' - a' * s) := by ring
  rw [hgap]
  exact mul_pos_iff_of_pos_left hP

/-- **The pool's fate depends on speed.** With renewal from attempting and a
    positive stock, the pool never shrinks iff `s(1−r) ≤ a`. At a fixed
    `r < 1` and a fixed `a > 0` (an attempt rate that does not change with the
    speed) that is `s ≤ a/(1−r)`: the same field's pool never shrinks at low
    speed and shrinks at high speed. -/
theorem attempt_renewable_iff {P₀ s r a : ℝ} (hP : 0 < P₀) :
    (∀ t, poolA P₀ s r a t ≤ poolA P₀ s r a (t + 1)) ↔ s * (1 - r) ≤ a := by
  constructor
  · intro h
    have h0 := h 0
    simp only [poolA, pow_zero, zero_add, pow_one, mul_one, renewalRatio] at h0
    have : 0 ≤ P₀ * (a - s * (1 - r)) := by linarith [h0]
    have := nonneg_of_mul_nonneg_right this hP
    linarith
  · intro h t
    have hq : 1 ≤ renewalRatio s r + a := by unfold renewalRatio; linarith [h]
    have hpow : 0 ≤ P₀ * (renewalRatio s r + a) ^ t :=
      mul_nonneg hP.le (pow_nonneg (by linarith) t)
    simp only [poolA, pow_succ]
    nlinarith [hpow, hq]

/-- **The physical region of the attempt model.** For a positive stock,
    harvests are non-negative, never exceed the pool, and the pool stays
    non-negative, at every step, iff `0 ≤ s ≤ 1` and `s(1−r) − a ≤ 1`. The
    band `0 < s(1−r) − a < 2` of `harvestA_hasSum` and
    `attempt_lifetime_yield_strictAnti_speed` is not inside this region (at
    `s = 3/2`, `r = 0`, `a = 1/10` the first harvest exceeds the pool; inline
    test below); there the sums no longer count problems. At `a = 0` the
    attempt model is the per-solution model (inline test below) and the
    condition is that of `physical_iff`. -/
theorem physicalA_iff {P₀ s r a : ℝ} (hP : 0 < P₀) :
    (∀ t, 0 ≤ harvestA P₀ s r a t ∧ harvestA P₀ s r a t ≤ poolA P₀ s r a t ∧
      0 ≤ poolA P₀ s r a t) ↔
      0 ≤ s ∧ s ≤ 1 ∧ s * (1 - r) - a ≤ 1 := by
  constructor
  · intro h
    obtain ⟨h0, h1, _⟩ := h 0
    obtain ⟨_, _, hp1⟩ := h 1
    simp only [harvestA, poolA, pow_zero, mul_one, pow_one, renewalRatio] at h0 h1 hp1
    refine ⟨nonneg_of_mul_nonneg_left h0 hP, by nlinarith, ?_⟩
    have := nonneg_of_mul_nonneg_right hp1 hP
    linarith
  · rintro ⟨hs0, hs1, h⟩ t
    have hq : 0 ≤ renewalRatio s r + a := by unfold renewalRatio; linarith
    have hp : 0 ≤ poolA P₀ s r a t := mul_nonneg hP.le (pow_nonneg hq t)
    refine ⟨mul_nonneg hs0 hp, ?_, hp⟩
    simp only [harvestA]
    nlinarith

/-! ## Renewal and stock: how many -/

/-- **Renewal beats speed.** With a positive stock and `r' < r < 1`, the
    closed-form yield `P₀ / (1 − r')` is strictly below `P₀ / (1 − r)`. The
    statement mentions no harvest: by `lifetime_yield_eq` these closed forms
    are the lifetime yields of any two admissible harvesters
    (`0 < s(1−r) < 2` and `0 < s'(1−r') < 2`), whatever their speeds within
    those ranges; `fast_low_renewal_crossover` states the version about sums.
    Outside the admissible range the comparison of the sums can fail (at speed
    0 nothing is harvested). -/
theorem renewal_beats_speed {P₀ r r' : ℝ} (hP : 0 < P₀) (hr : r' < r) (hr1 : r < 1) :
    P₀ / (1 - r') < P₀ / (1 - r) :=
  div_lt_div_of_pos_left hP (by linarith) (by linarith)

/-- **The stock is the other channel.** At a fixed `r < 1` and any two
    admissible speeds, a strictly larger initial stock gives a strictly larger
    lifetime yield. AI enlarging the stock of promising problems (slide 12's
    expanding frontier) would act here; the model holds `P₀` fixed and has no
    inflow term (`conservation_with_inflow` gives the bookkeeping if one is
    added). -/
theorem lifetime_yield_strictMono_stock {P₀ P₀' s s' r : ℝ} (hr : r < 1) (hPP : P₀ < P₀')
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r)) (h₂' : s' * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t < ∑' t, harvest P₀' s' r t := by
  rw [lifetime_yield_eq h₀ h₂, lifetime_yield_eq h₀' h₂']
  exact div_lt_div_of_pos_right hPP (by linarith)

/-- **Ahead at the start, behind in total.** A harvester that is faster
    (`s < s'`) but renews less (`r' < r`) solves more at the first step and
    fewer over the field's lifetime. The step-0 lead uses `s < s'`; the
    lifetime deficit does not. -/
theorem fast_low_renewal_crossover {P₀ s s' r r' : ℝ} (hP : 0 < P₀) (hs : s < s')
    (hr : r' < r) (hr1 : r < 1)
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r')) (h₂' : s' * (1 - r') < 2) :
    harvest P₀ s r 0 < harvest P₀ s' r' 0 ∧
    ∑' t, harvest P₀ s' r' t < ∑' t, harvest P₀ s r t := by
  refine ⟨?_, ?_⟩
  · simp only [harvest, pool, pow_zero, mul_one]
    exact mul_lt_mul_of_pos_right hs hP
  · rw [lifetime_yield_eq h₀ h₂, lifetime_yield_eq h₀' h₂']
    exact renewal_beats_speed hP hr hr1

/-- **…and behind in the cumulative count, from some step on, forever.** No
    speed ordering is assumed: given `P₀ > 0`, `r' < r < 1` and both
    harvesters admissible, the `r'` harvester's cumulative count is eventually
    and permanently below the `r` harvester's, whichever of the two is faster.
    Together with the step-0 lead of `fast_low_renewal_crossover` (which does
    need `s < s'`) this is the model's one-count temporal analogue of the
    bounded-gaps counterfactual of 2026-09-05. That thread was not fetched; the
    summary page paraphrases it as a timeline that "ends 2026 with more
    numerical progress and far less mathematics" (the page's words, not
    Tao's). The page's sentence is about two measures diverging at one date;
    this model has one count per harvester and cannot represent that. -/
theorem fast_harvester_eventually_trails {P₀ s s' r r' : ℝ} (hP : 0 < P₀)
    (hr : r' < r) (hr1 : r < 1)
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2)
    (h₀' : 0 < s' * (1 - r')) (h₂' : s' * (1 - r') < 2) :
    ∀ᶠ n in atTop, ∑ t ∈ Finset.range n, harvest P₀ s' r' t <
      ∑ t ∈ Finset.range n, harvest P₀ s r t :=
  (harvest_hasSum h₀' h₂').tendsto_sum_nat.eventually_lt (harvest_hasSum h₀ h₂).tendsto_sum_nat
    (renewal_beats_speed hP hr hr1)

/-- **The closed form under spillover.** For `r < 0` and a positive stock,
    `P₀ / (1 − r) < P₀`. This is arithmetic about the closed form only; it is
    the lifetime yield `∑' harvest` when `0 < s(1−r) < 2` (`lifetime_yield_eq`),
    which `contamination_lifetime_yield_lt_stock` states. In the name,
    "contamination" labels the model's regime `r < 0`, in which each solution
    also spoils `|r|` other open problems. That regime is our extrapolation
    (nearest sources: slide 16 and the 2026-09-08 thread; more ambiguously the
    2026-09-07 thread), not
    Tao's sense of the word, which concerns the solved problem itself. -/
theorem contamination_yield_lt_stock {P₀ r : ℝ} (hP : 0 < P₀) (hr : r < 0) :
    P₀ / (1 - r) < P₀ := by
  rw [div_lt_iff₀ (by linarith)]
  nlinarith

/-- **Spillover: an admissible harvester's lifetime yield is below the stock.**
    If each solution also spoils `|r|` other open problems (`r < 0`) and the
    harvester is admissible (`0 < s(1−r) < 2`), the total ever solved is
    strictly less than the initial pool. The admissibility hypotheses are kept
    so that the statement is about a real sum: outside the summable region
    Lean's `∑'` is 0 by convention. Inside it the pool stays non-negative only
    for `s(1−r) ≤ 1` (`pool_nonneg_iff`).

    The reading of `r < 0` is ours. Slide 16 warns that reaching lighthouses
    prematurely can "sterilize the surrounding field"; the 2026-09-08 thread
    says AI tools have flattened the difficulty landscape, "thus destroying the
    ability to locate promising new problems in that area". More ambiguously,
    the 2026-09-07 thread suspects that early automated sweeps "may have
    accidentally obscured some potentially fruitful problems", without
    counterfactual data to confirm it; those problems may be the very
    implications the sweeps resolved, a same-problem loss. Tao's
    "contaminated" (2026-09-02) and "contaminates" (2026-10-06) concern the
    solved problem itself (its use as a benchmark; alternate routes to it); in
    this model they lower `r` toward 0, or the value of each solved problem,
    not below 0. -/
theorem contamination_lifetime_yield_lt_stock {P₀ s r : ℝ} (hP : 0 < P₀) (hr : r < 0)
    (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    ∑' t, harvest P₀ s r t < P₀ := by
  rw [lifetime_yield_eq h₀ h₂]
  exact contamination_yield_lt_stock hP hr

/-- The closed form at `r = 0` (pure mining, no follow-ups):
    `P₀ / (1 − 0) = P₀`. Arithmetic; the lifetime statement is
    `mining_lifetime_yield_eq_stock`. -/
theorem mining_yield_eq_stock (P₀ : ℝ) : P₀ / (1 - 0) = P₀ := by simp

/-- **Pure mining yields exactly the stock.** With no follow-ups (`r = 0`) and
    an admissible speed `0 < s < 2`, the total ever solved is the initial pool:
    the model's reading of Tao's 2026-09-07 sentence that open problems "are
    being mined as a non-renewable resource". -/
theorem mining_lifetime_yield_eq_stock {P₀ s : ℝ} (h₀ : 0 < s) (h₂ : s < 2) :
    ∑' t, harvest P₀ s 0 t = P₀ := by
  rw [lifetime_yield_eq (by rw [sub_zero, mul_one]; exact h₀) (by rw [sub_zero, mul_one]; exact h₂)]
  exact mining_yield_eq_stock P₀

/-- Depletion: in the summable region the pool tends to zero, so every problem
    eventually leaves it (harvested, or for `r < 0` spoiled). This is the drain `lifetime_yield_of_drain`
    needs. -/
theorem pool_tendsto_zero {P₀ s r : ℝ} (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    Tendsto (pool P₀ s r) atTop (𝓝 0) := by
  have habs : |renewalRatio s r| < 1 := by
    rw [abs_lt]; unfold renewalRatio; constructor <;> linarith
  have := (tendsto_pow_atTop_nhds_zero_of_abs_lt_one habs).const_mul P₀
  convert this using 1 <;> first | rfl | simp

/-! ## The renewable cycle (`r = 1`) -/

/-- At `r = 1` each solution returns exactly one follow-up, and the pool is
    constant. -/
theorem renewable_pool_constant (P₀ s : ℝ) (t : ℕ) : pool P₀ s 1 t = P₀ := by
  simp [pool, renewalRatio]

/-- **The renewable cycle never runs dry.** At `r = 1`, for a positive stock
    and a positive speed, the cumulative yield passes every bound. -/
theorem renewable_cumulative_unbounded {P₀ s : ℝ} (hP : 0 < P₀) (hs : 0 < s) (B : ℝ) :
    ∃ n : ℕ, B < ∑ t ∈ Finset.range n, harvest P₀ s 1 t := by
  have hsum : ∀ n : ℕ, ∑ t ∈ Finset.range n, harvest P₀ s 1 t = n * (s * P₀) := by
    intro n
    simp [harvest, renewable_pool_constant]
  obtain ⟨n, hn⟩ := exists_nat_gt (B / (s * P₀))
  refine ⟨n, ?_⟩
  rw [hsum]
  have hsP : 0 < s * P₀ := mul_pos hs hP
  rwa [div_lt_iff₀ hsP] at hn

/-! ## The neighbourhood of the headline (slide 25)

Drop or move each hypothesis of `harvest_hasSum` and see what survives. -/

/-- **The summability region is sharp.** For a nonzero first harvest, the
    harvest is summable iff `0 < s(1−r) < 2`. -/
theorem harvest_summable_iff {P₀ s r : ℝ} (hsP : s * P₀ ≠ 0) :
    Summable (harvest P₀ s r) ↔ 0 < s * (1 - r) ∧ s * (1 - r) < 2 := by
  rw [harvest_eq, summable_mul_left_iff hsP, summable_geometric_iff_norm_lt_one,
    Real.norm_eq_abs, abs_lt]
  unfold renewalRatio
  constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith

/-- Counter-model at the lower edge: no net depletion, no finite total. -/
theorem not_summable_at_lower_edge : ¬ Summable (harvest 1 1 1) := by
  rw [harvest_summable_iff (by norm_num)]
  norm_num

/-- Counter-model at the upper edge: the pool oscillates with constant size. -/
theorem not_summable_at_upper_edge : ¬ Summable (harvest 1 1 (-1)) := by
  rw [harvest_summable_iff (by norm_num)]
  norm_num

/-- **The non-negative-pool region.** For a positive stock, the pool stays
    non-negative at every step iff `s(1−r) ≤ 1`. This region is not nested
    with the summability region (`summable_and_nonneg_iff`,
    `formula_outlives_physics`, `nonneg_pool_without_summability`), and it is
    not yet the physical region, which also needs `0 ≤ s ≤ 1`
    (`physical_iff`). -/
theorem pool_nonneg_iff {P₀ s r : ℝ} (hP : 0 < P₀) :
    (∀ t, 0 ≤ pool P₀ s r t) ↔ s * (1 - r) ≤ 1 := by
  constructor
  · intro h
    have h1 := h 1
    simp only [pool, pow_one, renewalRatio] at h1
    have : 0 ≤ 1 - s * (1 - r) := nonneg_of_mul_nonneg_right (by linarith [h1]) hP
    linarith
  · intro h t
    exact mul_nonneg hP.le (pow_nonneg (by unfold renewalRatio; linarith) t)

/-- **Where the two regions meet.** For a positive stock and a nonzero speed,
    the harvest is summable and the pool stays non-negative iff
    `0 < s(1−r) ≤ 1`. This band is strictly smaller than the summability
    region (`formula_outlives_physics` lies outside it) and strictly smaller
    than the non-negative-pool region (`nonneg_pool_without_summability` lies
    outside it). -/
theorem summable_and_nonneg_iff {P₀ s r : ℝ} (hP : 0 < P₀) (hs : s ≠ 0) :
    (Summable (harvest P₀ s r) ∧ ∀ t, 0 ≤ pool P₀ s r t) ↔
      0 < s * (1 - r) ∧ s * (1 - r) ≤ 1 := by
  rw [harvest_summable_iff (mul_ne_zero hs hP.ne'), pool_nonneg_iff hP]
  constructor
  · rintro ⟨⟨h0, _⟩, h1⟩; exact ⟨h0, h1⟩
  · rintro ⟨h0, h1⟩; exact ⟨⟨h0, by linarith⟩, h1⟩

/-- **The formula outlives the non-negative pool.** At `s = 1`, `r = −1/2` the
    pool goes negative after one step, yet the lifetime formula still holds.
    The hypothesis that keeps the pool non-negative (`s(1−r) ≤ 1`) is not the
    hypothesis the conclusion needs (`0 < s(1−r) < 2`). -/
theorem formula_outlives_physics :
    ¬ (∀ t, 0 ≤ pool 1 1 (-1 / 2) t) ∧ HasSum (harvest 1 1 (-1 / 2)) (1 / (1 - (-1 / 2))) := by
  refine ⟨?_, harvest_hasSum (by norm_num) (by norm_num)⟩
  rw [pool_nonneg_iff one_pos]
  norm_num

/-- **A non-negative pool without a finite total.** At `s = 1`, `r = 1` (the
    renewable cycle) the pool is constant and non-negative, yet the harvest is
    not summable. So the non-negative-pool region is not contained in the
    summability region either. -/
theorem nonneg_pool_without_summability :
    (∀ t, 0 ≤ pool 1 1 1 t) ∧ ¬ Summable (harvest 1 1 1) :=
  ⟨(pool_nonneg_iff one_pos).mpr (by norm_num), not_summable_at_lower_edge⟩

/-- **The alternating band, in general.** For a positive stock and
    `1 < s(1−r) < 2`, the pool goes negative at some step, yet the lifetime
    formula holds. `formula_outlives_physics` is the point `s = 1`,
    `r = −1/2`. -/
theorem summable_with_negative_pool {P₀ s r : ℝ} (hP : 0 < P₀)
    (h₁ : 1 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    ¬ (∀ t, 0 ≤ pool P₀ s r t) ∧ HasSum (harvest P₀ s r) (P₀ / (1 - r)) := by
  refine ⟨?_, harvest_hasSum (by linarith) h₂⟩
  rw [pool_nonneg_iff hP]
  exact not_le.mpr h₁

/-- **No net depletion, in general.** For a positive stock and a nonzero speed,
    `s(1−r) ≤ 0` gives a pool that stays non-negative and a harvest with no
    finite total. `nonneg_pool_without_summability` is the point `s = r = 1`.
    The nonzero speed is needed (`zero_speed_hasSum`). -/
theorem nonneg_pool_not_summable_of_nonpos {P₀ s r : ℝ} (hP : 0 < P₀) (hs : s ≠ 0)
    (h : s * (1 - r) ≤ 0) :
    (∀ t, 0 ≤ pool P₀ s r t) ∧ ¬ Summable (harvest P₀ s r) := by
  refine ⟨(pool_nonneg_iff hP).mpr (by linarith), fun hsum => ?_⟩
  have h0 := ((harvest_summable_iff (mul_ne_zero hs hP.ne')).mp hsum).1
  linarith

/-- At speed 0 nothing is harvested: the harvest is identically 0 and sums to
    0, whatever `P₀` and `r`. This is why the region statements above assume
    `s ≠ 0`; at `s = 0`, `s(1−r) = 0 ≤ 0` and the harvest is summable. -/
theorem zero_speed_hasSum (P₀ r : ℝ) : HasSum (harvest P₀ 0 r) 0 := by
  have h0 : harvest P₀ 0 r = fun _ => 0 := by
    funext t
    simp only [harvest, zero_mul]
  rw [h0]
  exact hasSum_zero

/-- **The physical region.** For a positive stock, harvests are non-negative,
    never exceed the pool, and the pool stays non-negative, at every step, iff
    `0 ≤ s ≤ 1` and `s(1−r) ≤ 1`. A non-negative pool alone
    (`pool_nonneg_iff`) also admits negative harvests (`s < 0` with `r > 1`)
    and harvests larger than the pool (`s > 1`). -/
theorem physical_iff {P₀ s r : ℝ} (hP : 0 < P₀) :
    (∀ t, 0 ≤ harvest P₀ s r t ∧ harvest P₀ s r t ≤ pool P₀ s r t ∧ 0 ≤ pool P₀ s r t) ↔
      0 ≤ s ∧ s ≤ 1 ∧ s * (1 - r) ≤ 1 := by
  constructor
  · intro h
    obtain ⟨h0, h1, _⟩ := h 0
    simp only [harvest, pool_zero] at h0 h1
    refine ⟨nonneg_of_mul_nonneg_left h0 hP, ?_, (pool_nonneg_iff hP).mp fun t => (h t).2.2⟩
    nlinarith
  · rintro ⟨hs0, hs1, h⟩ t
    have hp : 0 ≤ pool P₀ s r t := (pool_nonneg_iff hP).mpr h t
    refine ⟨mul_nonneg hs0 hp, ?_, hp⟩
    simp only [harvest]
    nlinarith

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (lifetime_yield_independent_of_speed)
#check (conservation)
#check (fast_harvester_eventually_trails)
#check (harvest_summable_iff)
#check (discounted_yield_strictMono_speed)
#check (attempt_renewal_speed_hurts)
#check (attempt_closed_lt_iff)
#check (physicalA_iff)

/-- Concrete: with half the follow-ups (r = 1/2), a field of 100 problems
    yields 200 over its lifetime, at harvest speed 1/10 or 9/10 alike. -/
example : ∑' t, harvest 100 (1 / 10) (1 / 2) t = 200 ∧ ∑' t, harvest 100 (9 / 10) (1 / 2) t = 200 := by
  constructor
  · rw [lifetime_yield_eq (by norm_num) (by norm_num)]; norm_num
  · rw [lifetime_yield_eq (by norm_num) (by norm_num)]; norm_num

/-- Concrete: the same two harvesters after three steps; the faster one is
    not behind (its count is at least the slower one's), since
    `9/10 · (1 − 1/2) ≤ 1` keeps its pool non-negative. -/
example : ∑ t ∈ Finset.range 3, harvest 100 (1 / 10) (1 / 2) t ≤
    ∑ t ∈ Finset.range 3, harvest 100 (9 / 10) (1 / 2) t :=
  faster_ahead_at_every_step (by norm_num) (by norm_num) (by norm_num) (by norm_num) 3

/-- Concrete: with a positive stock and `1/10 < 9/10`, the faster one is
    strictly ahead after three steps (`faster_strictly_ahead`). -/
example : ∑ t ∈ Finset.range 3, harvest 100 (1 / 10) (1 / 2) t <
    ∑ t ∈ Finset.range 3, harvest 100 (9 / 10) (1 / 2) t :=
  faster_strictly_ahead (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Concrete: at `r = 0` and stock 1, speeds 1/2 and 1 both have undiscounted
    lifetime yield 1, but at discount `δ = 1/2` their discounted yields are
    `2/3` and `1`. -/
example : ∑' t, (1 / 2 : ℝ) ^ t * harvest 1 (1 / 2) 0 t = 2 / 3 ∧
    ∑' t, (1 / 2 : ℝ) ^ t * harvest 1 1 0 t = 1 ∧
    ∑' t, harvest 1 (1 / 2) 0 t = ∑' t, harvest 1 1 0 t := by
  refine ⟨?_, ?_, ?_⟩
  · rw [(discounted_hasSum (P₀ := 1) (s := 1 / 2) (r := 0) (δ := 1 / 2)
      (by norm_num [renewalRatio, abs_of_pos])).tsum_eq]
    norm_num [renewalRatio]
  · rw [(discounted_hasSum (P₀ := 1) (s := 1) (r := 0) (δ := 1 / 2)
      (by norm_num [renewalRatio])).tsum_eq]
    norm_num [renewalRatio]
  · exact lifetime_yield_independent_of_speed (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- At `δ = 1` the discounted closed form is the undiscounted `P₀ / (1 − r)`,
    in which `s` cancels. -/
example {P₀ s r : ℝ} (h : 0 < s * (1 - r)) :
    s * P₀ / (1 - 1 * renewalRatio s r) = P₀ / (1 - r) := by
  unfold renewalRatio
  have hs : s ≠ 0 := by rintro rfl; simp at h
  have h1 : (1 - r) ≠ 0 := by rintro h'; rw [h'] at h; simp at h
  field_simp
  ring

/-- At `a = 0` the attempt model is the per-solution model. -/
example (P₀ s r : ℝ) : poolA P₀ s r 0 = pool P₀ s r := by
  funext t; simp [poolA, pool]

/-- The attempt model obeys `conservation_with_inflow`, with the inflow
    `a · poolA` (renewal from attempting) at each step. -/
example (P₀ s r a : ℝ) (n : ℕ) :
    (1 - r) * ∑ t ∈ Finset.range n, harvestA P₀ s r a t =
      poolA P₀ s r a 0 + ∑ t ∈ Finset.range n, a * poolA P₀ s r a t - poolA P₀ s r a n :=
  conservation_with_inflow (poolA P₀ s r a) (harvestA P₀ s r a) (fun t => a * poolA P₀ s r a t)
    (poolA_succ P₀ s r a) n

/-- At `a = 0` the attempt model's closed form is `P₀ / (1 − r)`. -/
example {P₀ s r : ℝ} (h₀ : 0 < s * (1 - r)) :
    s * P₀ / (s * (1 - r) - 0) = P₀ / (1 - r) := by
  have hs : s ≠ 0 := by rintro rfl; simp at h₀
  have hr : 1 - r ≠ 0 := by intro h; rw [h, mul_zero] at h₀; exact lt_irrefl _ h₀
  field_simp
  ring

/-- Concrete: stock 1, `r = 0`, attempt renewal `a = 1/10`: speed 1/5 solves
    2 problems over the field's lifetime, speed 1/2 only 5/4. Both speeds are
    physical (next test), so these sums are counts of problems. -/
example : ∑' t, harvestA 1 (1 / 5) 0 (1 / 10) t = 2 ∧
    ∑' t, harvestA 1 (1 / 2) 0 (1 / 10) t = 5 / 4 := by
  constructor
  · rw [(harvestA_hasSum (P₀ := 1) (s := 1 / 5) (r := 0) (a := 1 / 10)
      (by norm_num) (by norm_num)).tsum_eq]
    norm_num
  · rw [(harvestA_hasSum (P₀ := 1) (s := 1 / 2) (r := 0) (a := 1 / 10)
      (by norm_num) (by norm_num)).tsum_eq]
    norm_num

/-- The two speeds of the previous test lie in the physical region of
    `physicalA_iff`. -/
example : (∀ t, 0 ≤ harvestA 1 (1 / 5) 0 (1 / 10) t ∧
      harvestA 1 (1 / 5) 0 (1 / 10) t ≤ poolA 1 (1 / 5) 0 (1 / 10) t ∧
      0 ≤ poolA 1 (1 / 5) 0 (1 / 10) t) ∧
    (∀ t, 0 ≤ harvestA 1 (1 / 2) 0 (1 / 10) t ∧
      harvestA 1 (1 / 2) 0 (1 / 10) t ≤ poolA 1 (1 / 2) 0 (1 / 10) t ∧
      0 ≤ poolA 1 (1 / 2) 0 (1 / 10) t) :=
  ⟨(physicalA_iff one_pos).mpr (by norm_num), (physicalA_iff one_pos).mpr (by norm_num)⟩

/-- In the band but not physical: at `r = 0`, `a = 1/10`, speed `3/2` has
    `s(1−r) − a = 7/5`, so `attempt_lifetime_yield_strictAnti_speed` applies
    against speed 1, yet its first harvest (3/2) exceeds the pool (1) and it
    fails the condition of `physicalA_iff`. The inequality between the sums
    holds; the sum at speed `3/2` counts no problems. -/
example : ∑' t, harvestA 1 (3 / 2) 0 (1 / 10) t < ∑' t, harvestA 1 1 0 (1 / 10) t ∧
    poolA 1 (3 / 2) 0 (1 / 10) 0 < harvestA 1 (3 / 2) 0 (1 / 10) 0 ∧
    ¬ (∀ t, 0 ≤ harvestA 1 (3 / 2) 0 (1 / 10) t ∧
      harvestA 1 (3 / 2) 0 (1 / 10) t ≤ poolA 1 (3 / 2) 0 (1 / 10) t ∧
      0 ≤ poolA 1 (3 / 2) 0 (1 / 10) t) := by
  refine ⟨attempt_lifetime_yield_strictAnti_speed (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num), ?_, ?_⟩
  · norm_num [harvestA, poolA]
  · rw [physicalA_iff one_pos]
    norm_num

/-- The fixed attempt rate is load-bearing: doubling the speed (1/5 to 2/5)
    while doubling the attempt rate (1/10 to 1/5) leaves the lifetime yield
    at 2. With an attempt rate in proportion to the speed, speed cancels
    again (`attempt_effective_renewal`, `attempt_closed_lt_iff`). -/
example : ∑' t, harvestA 1 (1 / 5) 0 (1 / 10) t = 2 ∧
    ∑' t, harvestA 1 (2 / 5) 0 (1 / 5) t = 2 := by
  constructor
  · rw [(harvestA_hasSum (P₀ := 1) (s := 1 / 5) (r := 0) (a := 1 / 10)
      (by norm_num) (by norm_num)).tsum_eq]
    norm_num
  · rw [(harvestA_hasSum (P₀ := 1) (s := 2 / 5) (r := 0) (a := 1 / 5)
      (by norm_num) (by norm_num)).tsum_eq]
    norm_num

/-- `lifetime_yield_of_drain` recovers the model's partial-sum limit from the
    drain alone, without the geometric series. -/
example {P₀ s r : ℝ} (h₀ : 0 < s * (1 - r)) (h₂ : s * (1 - r) < 2) :
    Tendsto (fun n => ∑ t ∈ Finset.range n, harvest P₀ s r t) atTop (𝓝 (P₀ / (1 - r))) := by
  have hr : r ≠ 1 := by rintro rfl; simp at h₀
  simpa [pool_zero] using
    lifetime_yield_of_drain hr (pool P₀ s r) (harvest P₀ s r) (pool_succ P₀ s r)
      (pool_tendsto_zero h₀ h₂)

/-- Regression: the recurrence at a concrete point. -/
example : pool 100 (1 / 2) (1 / 2) 1 = 75 := by norm_num [pool, renewalRatio]

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry pool_zero
assert_no_sorry pool_succ
assert_no_sorry harvest_eq
assert_no_sorry harvest_hasSum
assert_no_sorry lifetime_yield_eq
assert_no_sorry lifetime_yield_independent_of_speed
assert_no_sorry conservation_with_inflow
assert_no_sorry conservation
assert_no_sorry cumulative_harvest_eq
assert_no_sorry lifetime_yield_of_drain
assert_no_sorry lifetime_yield_of_drain_hasSum
assert_no_sorry drain_without_hasSum
assert_no_sorry faster_ahead_at_every_step
assert_no_sorry faster_strictly_ahead
assert_no_sorry faster_behind_in_alternating_band
assert_no_sorry discounted_hasSum
assert_no_sorry discounted_closed_strictMono_speed
assert_no_sorry discounted_yield_strictMono_speed
assert_no_sorry poolA_succ
assert_no_sorry harvestA_hasSum
assert_no_sorry attempt_effective_renewal
assert_no_sorry attempt_renewal_speed_hurts
assert_no_sorry attempt_lifetime_yield_strictAnti_speed
assert_no_sorry attempt_closed_lt_iff
assert_no_sorry attempt_renewable_iff
assert_no_sorry physicalA_iff
assert_no_sorry renewal_beats_speed
assert_no_sorry lifetime_yield_strictMono_stock
assert_no_sorry fast_low_renewal_crossover
assert_no_sorry fast_harvester_eventually_trails
assert_no_sorry contamination_yield_lt_stock
assert_no_sorry contamination_lifetime_yield_lt_stock
assert_no_sorry mining_yield_eq_stock
assert_no_sorry mining_lifetime_yield_eq_stock
assert_no_sorry pool_tendsto_zero
assert_no_sorry renewable_pool_constant
assert_no_sorry renewable_cumulative_unbounded
assert_no_sorry harvest_summable_iff
assert_no_sorry not_summable_at_lower_edge
assert_no_sorry not_summable_at_upper_edge
assert_no_sorry pool_nonneg_iff
assert_no_sorry summable_and_nonneg_iff
assert_no_sorry formula_outlives_physics
assert_no_sorry nonneg_pool_without_summability
assert_no_sorry summable_with_negative_pool
assert_no_sorry nonneg_pool_not_summable_of_nonpos
assert_no_sorry zero_speed_hasSum
assert_no_sorry physical_iff
assert_pure_kernel pool_zero
assert_pure_kernel pool_succ
assert_pure_kernel harvest_eq
assert_pure_kernel harvest_hasSum
assert_pure_kernel lifetime_yield_eq
assert_pure_kernel lifetime_yield_independent_of_speed
assert_pure_kernel conservation_with_inflow
assert_pure_kernel conservation
assert_pure_kernel cumulative_harvest_eq
assert_pure_kernel lifetime_yield_of_drain
assert_pure_kernel lifetime_yield_of_drain_hasSum
assert_pure_kernel drain_without_hasSum
assert_pure_kernel faster_ahead_at_every_step
assert_pure_kernel faster_strictly_ahead
assert_pure_kernel faster_behind_in_alternating_band
assert_pure_kernel discounted_hasSum
assert_pure_kernel discounted_closed_strictMono_speed
assert_pure_kernel discounted_yield_strictMono_speed
assert_pure_kernel poolA_succ
assert_pure_kernel harvestA_hasSum
assert_pure_kernel attempt_effective_renewal
assert_pure_kernel attempt_renewal_speed_hurts
assert_pure_kernel attempt_lifetime_yield_strictAnti_speed
assert_pure_kernel attempt_closed_lt_iff
assert_pure_kernel attempt_renewable_iff
assert_pure_kernel physicalA_iff
assert_pure_kernel renewal_beats_speed
assert_pure_kernel lifetime_yield_strictMono_stock
assert_pure_kernel fast_low_renewal_crossover
assert_pure_kernel fast_harvester_eventually_trails
assert_pure_kernel contamination_yield_lt_stock
assert_pure_kernel contamination_lifetime_yield_lt_stock
assert_pure_kernel mining_yield_eq_stock
assert_pure_kernel mining_lifetime_yield_eq_stock
assert_pure_kernel pool_tendsto_zero
assert_pure_kernel renewable_pool_constant
assert_pure_kernel renewable_cumulative_unbounded
assert_pure_kernel harvest_summable_iff
assert_pure_kernel not_summable_at_lower_edge
assert_pure_kernel not_summable_at_upper_edge
assert_pure_kernel pool_nonneg_iff
assert_pure_kernel summable_and_nonneg_iff
assert_pure_kernel formula_outlives_physics
assert_pure_kernel nonneg_pool_without_summability
assert_pure_kernel summable_with_negative_pool
assert_pure_kernel nonneg_pool_not_summable_of_nonpos
assert_pure_kernel zero_speed_hasSum
assert_pure_kernel physical_iff
end PhysProof.ProofEconomy
-- ============================================================

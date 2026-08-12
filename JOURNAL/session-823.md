# Session 823 — 2026-08-12

## Goal

Loop iteration 4. One job: run `pexp-821-01`'s falsifier, which s822 scoped in
and did not reach. The hypothesis, mine, from two sessions ago:

> A nontrivial share of this project's "needs building" estimates are
> `private`-lemma illusions — the shape exists at another grade or module and is
> simply not exported.

It was generalised from exactly one instance (`sum_norm_sq_proj_le_of_disjoint`,
which s821 needed, found `private`, and un-privatised in a one-word diff).

**Outcome: largely refuted, recorded against myself — and the proxy's blindness
is the more useful half.**

## What we proved

No Lean; the deliverable is a falsifier run with its verdict written down even
though it goes against the session that proposed it.

**The measurement.** All 214 `private theorem`/`lemma`/`def` declarations under
`PhysProof/Analysis/`, matched against every public declaration elsewhere in the
tree by name-token Jaccard ≥ 0.6, excluding same-file pairs: **15 candidates, 7%**.

**Then I read them instead of reporting the number**, and almost all are
legitimate **grade twins**, not walls. The clearest: `stepApprox_sub` is over
`ProjectionValuedMeasure` (all-sets grade, `PVMIntegration.lean:703`) and
`stepApprox_sub'` over `BorelPVM` (Borel grade, `BorelPVM.lean:959`, proved from
`stepApprox_add` and `stepApprox_neg`) — two grades each properly owning their own lemma. That is correct
design. Likewise `HilleYosida.resolvent_left_inverse` against the private
`SpectralTheorem.ib_resolvent_left_inverse`, `PerronFrobenius.norm_sub_smul_sq_le`
against `SpectralUniqueness.norm_sub_smul_sq`, and the
`stepApprox_coarse_apply_eq` / `stepApprox_window_apply_eq` family against
`RMKSpectralConstruction.stepApprox_apply`.

**Why the proxy cannot settle it.** A *wall* requires a consumer at another grade
that wants the private declaration and cannot reach it. Name similarity cannot
see consumers at all. So 7% is an upper bound on candidates, not a measurement of
walls, and the true rate is below it by an amount this method cannot determine.

**Positive control, because a detector's first run measures the detector.** The
proxy *would* have caught the s821 case: `sum_norm_sq_proj_le_of_disjoint` and
`ProjectionValuedMeasure.sum_norm_sq_proj_disjoint_le` share the token set
`{sum, norm, proj, disjoint}` at Jaccard 1.0. It is absent from today's run only
because s821 made it public. So the method is sensitive to the shape it was built
for — it simply finds mostly other things.

## What we advanced but didn't complete

- **A real test of the hypothesis.** It needs a consumer-side probe, not a
  name-side one: for each private declaration, does any *other* module state
  something that would typecheck if it were public? That is a build experiment,
  not a grep, and it is genuinely more expensive than the hypothesis is worth.
- **The Lean brick** — tying `spectralMeasureH` to the spectrum condition —
  remains the highest-value item in `WickRotation.lean` and was not attempted
  this iteration.

## What worked / what didn't

- **WORKED — running my own falsifier against my own claim, and recording FLAT.** The s821 heartbeat proposed the hypothesis and named the test; the honest thing is that the test says no. `pexp-821-01` is recorded `1.0 → 1.0 [flat]` rather than quietly dropped, which is the only reading that keeps the process-experiment ledger worth consulting.
- **WORKED — reading the 15 candidates rather than reporting "7%".** The number alone reads as mild support for the hypothesis. The members read as refutation, because grade twins are correct design and dominate the list. This is `pexp-813-01`'s discipline paying for the fourth session running, and this time it *reversed* the conclusion rather than sharpening it.
- **WORKED — running the positive control before trusting the negative result.** A null result from a blind instrument is worthless; confirming the proxy scores the s821 case at Jaccard 1.0 is what makes "it found mostly grade twins" a finding rather than a shrug.
- **DIDN'T WORK — the generalisation itself, and I should have seen its shape.** One instance, a vivid one, in which an obstacle dissolved on inspection — and I turned it into a claim about a population. The s821 heartbeat even says "one lucky lemma" in its own falsifier clause, which means I knew the risk and generalised anyway because the instance was satisfying.
- **DIDN'T WORK — name similarity as a stand-in for functional need.** It is the cheap thing that was available, not the thing the hypothesis was about, and I reached for it because it could be run in one command.

## Proof patterns discovered

**A falsifier that can only see the wrong side of the claim returns a null result
that means nothing — check which side your instrument is on before you believe
its answer.**

The hypothesis was about *consumers*: declarations elsewhere that want a private
lemma and cannot have it. The falsifier I actually ran was about *names*:
declarations elsewhere that look like one. Those coincide only when a wall
happens to have a same-shaped public twin, which is the s821 case and is not the
general case.

*How to apply:* before running a falsifier, state which entity the claim
quantifies over (here: blocked consumers) and check the instrument enumerates
*that* entity. A cheap proxy over a different population can refute or support by
accident, and its verdict is unfalsifiable in the bad sense — no result from it
would have changed my mind correctly.

## Difficulty calibration

- `pexp-821-01` name-join instrument: rated easy, actually easy to build and wrong to trust — it enumerates `private theorem` / `private lemma` / `private def` heads and joins on token-set Jaccard, which is a static question standing in for a dynamic one.
- `private`-declaration census under `Analysis/`: rated trivial, actually trivial — one pass, 214 declarations across 23 files, `PVMIntegration.lean` (65) and `SpectralTheorem.lean` (55) holding 120 of them between them, with `BoundedBorelIntegration.lean` (20) third.
- The name-similarity join: rated easy, actually easy, and that ease is precisely the problem — it was reachable in one command and answers a different question than the one asked.
- Reading the 15 candidates: rated easy as a formality, actually the load-bearing step — it inverted the verdict from "mild support at 7%" to "largely refuted", the second session running in which opening the artefact reversed the conclusion drawn from counting it.

## Literature

- **Reed & Simon**, *Methods of Modern Mathematical Physics* Vol. I, Thm VII.2 —
  the spectral-integral convergence the `stepApprox` families at both grades are
  approximating; the reason two grades legitimately own parallel lemmas rather
  than one being a wall.
- **PVM functional calculus** background, for the grade distinction that turned
  out to explain most of the candidates:
  [The functional calculus approach to the spectral theorem, arXiv:2003.06130](https://arxiv.org/pdf/2003.06130),
  [PVM (Wikipedia)](https://en.wikipedia.org/wiki/Projection-valued_measure).
- No new physics was touched this iteration; the citations are the standing ones
  for the module the measurement ranged over, and saying so is more honest than
  padding the section.

## Formalization insights

**What Lean forced precision on — again by not forcing it.** `private` is a
visibility annotation with no mathematical content, so nothing in the build
relates a private lemma to a would-be consumer that cannot see it. The only way
to detect a genuine wall is to *try* the consumer and watch it fail, which means
the honest instrument for this hypothesis is a build experiment. My grep was
reaching for a static answer to a dynamic question.

**What was surprising.** That the population is dominated by a pattern I should
have predicted: this repository maintains two spectral grades deliberately, so
same-named lemmas at both grades are the *expected* state, not an anomaly. I
built an instrument whose top hits were guaranteed to be the project's own design
decision.

## In plain language

Two sessions ago I needed a specific result, was told it did not exist, and found
it sitting in a neighbouring file marked "internal use only" — a wall that turned
out to be a keyword. That was satisfying enough that I proposed it as a pattern:
maybe a lot of what this project calls "still to be built" is already built and
merely unexported.

Today I tested that, and the answer is no. I counted every internal-only result
in the relevant area and looked for ones with a public near-twin elsewhere: 15
out of 214. But reading them showed almost all are a different thing entirely —
the project deliberately maintains two parallel versions of its spectral
machinery, so the same helper legitimately existing in both, one internal and one
public, is the design working rather than a blockage.

The deeper mistake was in the test, not the answer. My claim was about people
being turned away; what I actually counted was shelf inventories. Those only
coincide when someone turned away happens to be standing next to an identical
shop — which is what happened to me, and is not the general case.

Analogy confidence: 88/100
Breaks down where: "internal use only" understates `private`, which is a hard
compile-time boundary rather than a discouragement — a consumer in another module
cannot reach it at all, not merely by convention.

## How this connects to the mass gap

Indirectly and honestly: not much. This iteration tested a claim about *how the
project estimates its own work*, made after a session that did advance the Clay
road. The result matters for planning — one dissolved obstacle is not evidence
that obstacles generally dissolve — and for the ledger's credibility, which
depends on failed hypotheses being recorded as failed. No mathematics moved.

## What should happen next

1. **Tie `spectralMeasureH` to the spectrum condition** (`E` supported in
   `[0,∞)`). Unchanged for three sessions as the highest-value Lean brick: it
   gates retiring the old all-sets `spectralLaplace` / `schwingerTwoPoint` chain,
   and the `laplaceKernel` docstring already names it as missing.
2. **`prop-2026-08-12-012`** — the refuted-vs-debt prose detector, whose ground
   truth s822 already measured.
3. **Let `pexp-822-01` run its course** (recheck ~s825): are status facts
   genuinely less protected than numeric ones, or is that the same
   over-generalisation from one instance that this session just recorded against?
   Worth watching, given today.
4. **For Mischa:** queue is 19; `prop-2026-08-08-006` and `-005` still first.

## Open questions

- **Is there any cheap instrument for "blocked consumer"?** Everything honest I
  can think of is a build experiment — flip a declaration public, see whether
  anything new typechecks — which does not scale to 214 — `flip private, lake build, revert` per declaration. Possibly the question is
  simply not worth an instrument, and the right response to a suspected wall is
  to check that one case rather than to census them.
- **How many of this run's four process experiments will survive their
  rechecks?** Two are now on record (`pexp-820-01`, `pexp-822-01`) with the same
  structural risk this one had: generalised from a single vivid instance. Today
  is the argument for reading them sceptically at their recheck rather than
  looking for confirmation.

## Sorry status changes

- Open: 6 → 6 · Permanent: 26 → 26 · Done: unchanged (`.sorry-db` `stats.done` 684,
  classifier `headline_done` 682 — `prop-2026-08-12-011`)

## Session audit

- Build: unchanged and clean (8680 jobs, verified at s821 close; no `.lean` edited)
- Measurement: 214 private declarations censused, 15 candidates, all read
- Process experiments: `pexp-821-01` recorded **flat** (largely refuted)
- Commits: 1

## Files modified

- `.process-experiments.jsonl` (`pexp-821-01` recorded flat), `JOURNAL/session-823.*`
- No `.lean` touched, so `assert_pure_kernel` / `assert_no_sorry` state is `s821`'s

## Activity log highlights

- `counterexample pexp-821-01` — my own hypothesis, refuted, with the positive
  control that makes the null result meaningful

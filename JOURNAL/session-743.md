# Session 743 — 2026-07-27 (every part on the bench)

## Goal

The dyadic tie `stepApprox E id n x → T x` — the statement shape of
`spectralPVM_exists_axiom` and the only thing standing between s742's
constructed `spectralBorelPVM` and a genuine supersession. s742's §10.11
recorded the decomposition; the plan for today was to take its cheap terms
first and find out where the expensive one actually is.

**Outcome:** all three terms of the decomposition now exist at the grade the
tie needs. Two commits, +147 code LOC, sorry-free, axiom closure exactly
`{propext, Classical.choice, Quot.sound}`. Full build clean: 0 errors in 9245
declarations, 6 linters, 85 `assert_no_sorry` certificates.

**The tie itself is still not proved**, and Stage 1 is still not closed. What
remains is the dyadic bookkeeping — the `L²` algebra over the grid and the
tail `E([−n,n)) → I`. No supersession claimed; the
`assert_uses_axiom_matching` control pair remains withheld, as since s739.

Zero sorrys closed. Charter build-queue construction, as in s739–s742.

## What we proved

### §10.12 — two of the three terms, and the third isolated

- `norm_T_sq_eq_integral : ‖Tx‖² = ∫ t²·χ dμ_x`. This needed *no new work at
  all*: it is §10.1's isometry identity `‖f(T)x‖² = ∫ f²·χ dμ_x` at `f := id`,
  because `cfcApply_id` gives `id(T) = T`. Three lines.
- `dyadic_cell_disjoint` — distinct integer indices give disjoint half-open
  cells of width `2⁻ⁿ`, because a shared point forces `j < k+1` *and*
  `k < j+1` over `ℤ`.

Landing these first was the point of the session's plan: it left the third
term — the cross term `re⟨Sₙx, Tx⟩` — standing alone as the entire remaining
cost, with its two gaps against §10.11 named (Icc vs Ico, and compactly
supported `g` vs the identity).

### §10.13 — the symbol pairing at full Borel grade

`inner_cfc_specProj_borel : ⟨g(T)x, E(S)y⟩ = ∫ g·1_S dμ_{x,y}` for *every*
Borel `S` — the third and last Dynkin induction of the arc, and the gap that
mattered. Supporting: `integrable_of_bdd` (a bounded measurable symbol is
integrable against a finite diagonal measure) and
`formIntegralOf_symbol_setIntegral` (the polarization rewritten as four set
integrals, the shape Mathlib's API wants).

## What we advanced but didn't complete

The tie. Its decomposition is complete and every ingredient exists, but the
dyadic bookkeeping is untouched: the algebra
`Σ λ_k² μ(I_k) − 2 Σ λ_k ∫_{I_k} t dμ + ∫ t² dμ = ∫ (sₙ − t)² dμ ≤ 4⁻ⁿ‖x‖²`
over the grid, plus the tail `E([−n,n)) → I`. That is index arithmetic over
`stepApprox`'s `Finset.range (2 * n * 2^n)` indexing plus a monotone-limit
argument, and I have not started either.

The second of §10.12's two named gaps — the identity is not compactly
supported — also remains, though it is cosmetic: the identity agrees with a
`C_c` symbol on the ball carrying `μ_v`, and §10.4's cutoff-harmless machinery
is exactly the tool. Not done, because it is only worth doing against the
concrete symbol the tie uses.

## What worked / what didn't

- **Worked — taking the cheap terms first to isolate the expensive one.** This
  was the session's whole plan and it paid twice: `‖Tx‖²` turned out free, and
  finding that out immediately made the cross term the sole remaining cost,
  which made the next step obvious instead of a choice among three.
- **Worked — matching two convergences as limits of the same partial sums.**
  The `iUnion` λ-case has an operator side and an integral side. The integral
  side gives a `HasSum` (`hasSum_integral_iUnion`); the operator side gives
  only a `Tendsto` over `Finset.range` (§10.9's strong σ-additivity is stated
  that way, and rightly — a `HasSum` there would need summability I have not
  proved). Rather than manufacture the missing structure, I converted the
  `HasSum` down to a `Tendsto` with `tendsto_sum_nat` and used
  `tendsto_nhds_unique`. Comparing `tsum`s would have needed a summability
  proof that does not exist.
- **Didn't work — `Set.Ico_disjoint_Ico_consecutive`.** Guessed; does not
  exist. The direct proof (a shared point bounds the indices both ways) is
  eight lines and needed no search.
- **Didn't work — `div_add_div_same` as a rewrite target.** Not in scope under
  the module's opens. `rw [show ((k:ℝ)+1)/2^n = (k:ℝ)/2^n + 1/2^n by ring]` is
  immune to naming and reads better.
- **Rejected — starting the dyadic algebra today.** With all ingredients newly
  in place it was tempting, but the grid indexing is a separate kind of work
  (`Finset.range (2*n*2^n)` with `ik = -(n:ℤ)*2^n + k`), and beginning it at
  the end of a long arc is how index errors get written.

## Proof patterns discovered

- **Match limits, not sums, when only one side has a `HasSum`.** A `HasSum`
  can always be weakened to a `Tendsto` over `Finset.range`; the reverse needs
  summability. When two convergences must be equated and one side is
  structurally weaker, weaken the other rather than strengthening the weak one.
- **Point an existing lemma at the plainest possible input before writing a
  new one.** `‖Tx‖² = ∫ t² dμ_x` looked like a new theorem about `T`. It is
  `norm_cfcApply_sq_eq_integral` at `f := id`. The general lemma was written
  two sessions ago for a different purpose and already covered this.
- **Isolate before attacking.** Landing the two cheap terms of a three-term
  decomposition is not busywork: it converts "which of these three is the
  problem?" into "this one is the problem, and here are its two named gaps."

## Difficulty calibration

- `norm_T_sq_eq_integral`: rated easy, actually trivial — reason: expected to
  need a `C_c` approximation of the identity; `cfcApply_id` plus the existing
  isometry identity did it in three lines with no approximation at all.
- `dyadic_cell_disjoint`: rated trivial, actually easy — reason: I assumed
  Mathlib had a consecutive-`Ico` disjointness lemma in the shape I needed. It
  does not, and the direct argument (bounding the indices both ways from a
  shared point) took two iterations over division-lemma naming.
- `inner_cfc_specProj_borel`: rated hard, actually medium — reason: budgeted as
  a fresh induction; it is structurally §10.8's with the operator side swapped
  for a fixed symbol, and the only genuinely new work was the `iUnion` case's
  `HasSum`-to-`Tendsto` conversion. One error in the whole build, and it was a
  stray tactic line.
- `formIntegralOf_symbol_setIntegral`: rated easy, actually trivial —
  `g · 1_S = S.indicator g` plus `integral_indicator`, one `simp only`.

**Session-level.** No estimate was pre-registered for today beyond s742's
"300–500 LOC" for the whole tie; +147 LOC got all three ingredients in place
with the grid algebra untouched, which is consistent with that range holding
for the remainder.

**Pricing test (bank §6).** Stage 1 now stands at **2,307 LOC** across six
sessions (503 + 545 + 470 + 213 + 429 + 147) against (i) 1,200–1,800 / (ii)
700–1,100 — 28 % past the (i) ceiling, with the tie still open. The report
stays what it was at s742: *neither column*, and an overrun rather than a
track. Recording it again rather than letting it drop, since the pre-registered
rule asked for actuals at land time and Stage 1 has not landed.

## Literature

**The spectral theorem's reconstruction step** — Reed & Simon,
*Methods of Modern Mathematical Physics I*, Thm VII.7; Rudin,
*Functional Analysis*, 12.21–12.23; Schmüdgen, *Unbounded Self-adjoint
Operators*, Ch. 4. The classical statement `T = ∫ λ dE(λ)` is proved by
showing the Riemann–Stieltjes sums of the identity converge in norm, and the
estimate is always the same one: on a cell of width `δ` the sampled value
differs from `λ` by at most `δ`, so the error is `≤ δ‖x‖`. **What
formalization revealed:** the textbook proof quietly uses the *Borel* calculus
to write `Sₙ = sₙ(T)` for the step function `sₙ`, which makes the error
`‖(sₙ − id)(T)x‖` and the estimate immediate from the calculus's norm bound.
We do not have the Borel calculus — we reached the four PVM laws without it —
so our `Sₙ` is a finite sum of projections and nothing more, and the same
estimate has to be assembled from the three terms of the expansion. That is
why today's work was three lemmas rather than one, and it sharpens s742's open
question about whether avoiding the Borel calculus is a saving or a deferral.

**Dynkin's π-λ theorem, third application** — Dynkin (1961); Mathlib's
`MeasurableSpace.induction_on_inter`. Third use in three sessions (§10.8 twice,
§10.13 once). What formalization revealed, now with three data points: each
application's difficulty was determined entirely by whether the λ-conditions'
*dependencies* already existed. §10.8's first stage needed a predicate rewrite
to avoid circularity; §10.8's second and §10.13 needed nothing new, because by
then `specProj_compl` and `specProj_iUnion_disjoint` were available. The
theorem is cheap; its preconditions are the whole cost.

**Countable additivity of the integral over a disjoint family** —
`MeasureTheory.hasSum_integral_iUnion`, the measure-theoretic form of the
classical statement that `∫_{⋃ Aᵢ} f = Σ ∫_{Aᵢ} f` for integrable `f`. Standard
(Rudin, *Real and Complex Analysis*, 1.38). What formalization revealed: this
is the one place in the arc where Mathlib hands over a `HasSum` and the
project's own machinery only produces a `Tendsto`, and the asymmetry is
structural rather than incidental — a `HasSum` asserts unconditional
convergence over arbitrary finite subsets, which is more than strong
σ-additivity of projections gives you.

**Integrability of bounded measurable functions against finite measures** —
elementary (`Integrable.mono'` against a constant). Cited because it is the
reason `integral_add_compl` was free in the complement case, and because the
finiteness it relies on traces back to s738's spectral-ball support argument.
Three sessions of results now rest on that one lemma.

## Formalization insights

**1. The textbook estimate is one line because it uses a tool we do not have.**
`‖Sₙx − Tx‖ = ‖(sₙ − id)(T)x‖ ≤ sup|sₙ − λ| · ‖x‖` requires `Sₙ` to *be*
`sₙ(T)` — that is, the Borel functional calculus. Our `Sₙ` is a sum of
projections with no calculus behind it, so the same fact must be assembled
from a three-term expansion. This is the concrete cost of the reversal s742
noticed, and it is the first time in the arc that avoiding the Borel calculus
has made something harder rather than easier.

**2. Structural weakness is worth respecting rather than repairing.** §10.9
gives strong σ-additivity as a `Tendsto` over `Finset.range`, not a `HasSum`.
My first instinct was to upgrade it. The right move was to weaken the other
side instead — the integral's `HasSum` converts down for free. Upgrading would
have meant proving summability of a family of vectors, which is real work in
service of nothing.

**3. A lemma written for one purpose covered a different one exactly.**
`norm_cfcApply_sq_eq_integral` was written in s740 to feed the interval
approximations. At `f := id` it is the tie's `‖Tx‖²` term. I nearly wrote a new
theorem before checking. The habit worth keeping: before adding a lemma about a
specific object, ask whether an existing general one is already about it.

**4. Guessed Mathlib names cost a build in every session of this arc.**
`Set.Ico_disjoint_Ico_consecutive` today; `compl_mem_ae_iff` and
`ext_inner_map` in s740; three names in s739. Five sessions, five instances.
The `⇑(f * g)` coercion has now cost four. Both are recorded as carry-forward
and neither has been fixed, which is itself the finding.

## In plain language

Yesterday the collection of filters was finished as an object: every law such a
collection must obey was proved. What was left was the calibration statement —
that reassembling the original machine out of its own filters gives back the
machine.

Checking that means comparing three quantities: how big the reassembly is, how
big the original is, and how much they overlap. Today two of the three turned
out to be readable with tools already on the bench — one of them was literally
a lemma written two sessions ago, pointed at the plainest possible input. That
left the overlap term standing alone as the whole remaining cost, which is
exactly what taking the easy ones first is for.

The overlap term needed a way to pair a sharp frequency band against a smooth
tone, for *any* measurable band rather than just plain intervals. That is now
proved. So every part the calibration check needs is on the bench.

What is left is the arithmetic: actually laying out the grid of bands, adding
up the pieces, and showing the leftovers shrink. That is bookkeeping rather
than mathematics, but it is the bookkeeping that has not been done, and the
check is not finished until it is.

Analogy confidence: 87/100

Breaks down where: "how much they overlap" is an inner product, which can be
negative and is not overlap in any spatial sense; and "the arithmetic is
bookkeeping" undersells it — the shrinking-leftovers part is a genuine limit
argument, not just index-pushing.

## How this connects to the mass gap

A mass gap is a statement about where an operator's spectrum is *not*:
`E([0, Δ)) = 0`. That is only a statement about the operator if the projections
are the operator's own — and "the operator's own" is precisely what the tie
says. s742 built a family of projections satisfying every structural law;
without the tie, nothing yet rules out that family belonging to some entirely
different operator. This is the same gap as the s739 decorative-parameter
finding, seen from the constructive side, and today assembled the last
ingredient needed to close it.

The charter's Layer 1 remains the highest-leverage item in the build queue
because Layers 9–11 stand on it. Stage 1 closes when the tie lands.

## What should happen next

1. **The dyadic algebra and the tail.** Expand `‖Sₙx − Tx‖²` over
   `stepApprox`'s `Finset.range (2*n*2^n)` indexing with `ik = -(n:ℤ)*2^n + k`,
   apply §10.12's disjointness and §10.13's pairing termwise, and collapse to
   `∫ (sₙ − t)² dμ_x ≤ 4⁻ⁿ‖x‖²`. Then `E([−n,n)) → I` from monotone
   convergence of the masses. Estimated 300–500 LOC — s742's figure, unchanged,
   since none of it was spent today.
2. **The cutoff bridge for the identity symbol** — §10.12's second named gap;
   cosmetic, and worth doing against the concrete symbol the tie uses rather
   than in general.
3. **Then, and only then**, the `assert_uses_axiom_matching` control pair and
   the supersession claim.
4. **Mischa — seven open proposals**, unchanged since s739.
   `prop-2026-07-05-002` is at its 30-day horizon; `prop-2026-07-23-002` and
   `prop-2026-07-27-001` turn on the same `represents`-field design.
5. **Two carry-forwards now five and four sessions old**: a `@[simp]` bridge
   for the `⇑(f * g)` coercion, and the habit of grepping the pinned Mathlib
   before typing a lemma name. Both have cost a build every session of this arc.

**Prediction (calibration hook):** the tie lands in 1–2 sessions. Same
conditional discipline as s742: no named risk term, because the risk term has
missed five times running. If it walls, I expect it to wall on the grid
indexing rather than on the analysis — but s741's finding was that predictions
of this kind are the unreliable ones, and this is one.

## Open questions

- **Is avoiding the Borel functional calculus a saving or a deferral?** s742
  raised it; today gave the first evidence on the *cost* side. The textbook's
  one-line error estimate uses `Sₙ = sₙ(T)`, which needs the calculus we do not
  have, so our version is a three-term expansion. Every previous step was
  cheaper without the calculus; this one is dearer. Whether the balance stays
  favourable is now a live question rather than a rhetorical one.
- **Does anything else in the arc want strong σ-additivity as a `HasSum`?** I
  declined to upgrade §10.9 today. If a second consumer wants it, the upgrade
  becomes worth doing once rather than routing around twice.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged since s739. Both commits
are new declarations on the charter build-queue road.

## Session audit (22 dimensions)

Full `lake build` after each commit; final state **0 errors in 9245
declarations** (plus 11530 auto-generated), 6 linters passing.

`#print axioms` verified on `inner_cfc_specProj_borel` and
`norm_T_sq_eq_integral`: both `[propext, Classical.choice, Quot.sound]`.

85 `assert_no_sorry` certificates in the module (up from 80 at session start).

SVG smoke: `session-743.svg` and `session-743.mobile.svg` clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  +147 LOC (§10.12, §10.13)
JOURNAL/session-743.svg, session-743.mobile.svg                 new
```

Commits: `da08ad82d` (§10.12), `8dcd8777d` (§10.13).

## Activity log highlights

- `strategy` — objective, naming the two gaps against §10.11 up front and
  saying which one I did not yet know to be the real cost.
- `discovery` — §10.12: two terms free, third isolated, both gaps named.
- `milestone` — §10.13: the symbol pairing at full Borel grade, with the
  limits-not-tsums technique recorded in the emission.

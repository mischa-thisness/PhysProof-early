# Session 760 — The check that said no

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

Assemble the monotone-and-bounded hypothesis the Cauchy argument consumes —
s759's carry-forward item 1.

And first, s759's carry-forward item 4: *re-read the plan against the finished
pieces before executing it*, because four of the previous six plans had been
heavier than needed.

## What we proved

### The check ran, and came back negative

This is the part worth leading with. The four-for-four pattern (s754, s755,
s757, s759) had reached the point where it could become a habit of finding
shortcuts rather than a check for them. Today it looked and found none.

The reason is specific: s755's trick builds the preimage of `x` under `√S` from
`(T − i)x`, and `Tx` is exactly what is unavailable here — whether `x ∈ D(T)` is
what the converse is *proving*. There is no bounded expression in `x` alone that
produces the preimage, so the limit is genuinely required.

**That the check can report no is what makes the other four mean something.**
Four consecutive positive findings from a procedure that only ever finds things
would be a technique, not a check.

### The bounds

Four declarations, all first try:

```lean
theorem integrable_truncGram_sq (x : H) (n : ℕ) :
    Integrable (fun t => truncGram n t ^ 2) (diagMeasure (boundedTransform T hsa) x)

theorem integral_truncGram_sq_mono (x : H) {n m : ℕ} (hnm : n ≤ m) : …

theorem integral_one_diagMeasure (x : H) : ∫ _t, (1:ℝ) ∂μ = ‖x‖ * ‖x‖

theorem integral_truncGram_sq_le (x : H) (n : ℕ) (hint : Integrable (φ²) μ) :
    ∫ t, truncGram n t ^ 2 ∂μ ≤ ‖x‖ * ‖x‖ + ∫ t, (fwdBoundedTransformFun t) ^ 2 ∂μ
```

Integrability is `Integrable.mono'` against the constant `(n+1)²` — the bound
`truncGram_le` from s757 doing its second job. Monotonicity is `integral_mono`
with `truncGram_sq_mono`. Total mass comes off `diagMeasure_univ` through one
`ENNReal.toReal_ofReal`. And the ceiling is `integral_mono_ae` against `1 + φ²`,
with the a.e. `|t| < 1` supplied by s751's junk set — the **sixth** use of that
theorem.

## What we advanced but didn't complete

**The converse.** Remaining: `monotone + bounded ⇒ convergent` in `ℝ`, then
`sub_sq_le_sq_sub_sq` with the isometry to make `(fₙ(B)x)` Cauchy, then the
limit and its identification. All ingredients are proved; what is left is
assembly.

**Supersession remains NOT claimed.** Sixth consecutive session.

**The legacy `pushforwardPVM` is still wrong, fourteen sessions running.**

## What worked

- **Running a check that could fail, and reporting that it did.** The alternative — quietly skipping it because four previous runs were positive — would have converted a check into a superstition. Recording the negative is the whole value.
- **The s757 boundedness lemma doing a second job.** `truncGram_le` was proved so each `fₙ(B)` would be a bounded operator; today it supplied integrability against a finite measure. Second time this arc a definition or lemma chosen for one obligation paid for a neighbouring one (s759's padded radicand was the first).
- **Sixth use of `scalarPVMMeasureB_junk_eq_zero`.** A theorem from nine sessions ago is now load-bearing in six places. Worth naming because the alternative account of that session — "a hygiene lemma nobody will consume" — was available at the time and would have been wrong.
- **Four declarations, four first-try compiles.** The a.e.-on-the-junk-set idiom is now as mechanical as the a.e.-on-the-spectrum one.
- **`prune-stale-oleans.py --prune` in the same command, fourth session running.**

## Proof patterns discovered

- **1. A CHECK THAT NEVER REPORTS NEGATIVE IS NOT A CHECK.** The four-for-four "is the plan heavier than needed" habit was one negative away from being a way of generating shortcuts. Running it when the answer was no, and writing that down, is what keeps the four positives evidential rather than rhetorical.
- **2. WHEN A CONSTRUCTION MUST BE BUILT FROM `x` ALONE, THE HYPOTHESIS UNDER PROOF CANNOT APPEAR IN IT.** s755's preimage used `(T − i)x`, legitimate because `x ∈ D(T)` was given. Here the same expression is unavailable because that membership is the conclusion. Worth stating as a rule: when adapting a construction to a converse, check which of its inputs were supplied by the hypothesis you are now trying to derive.
- **3. `Integrable.mono'` AGAINST A CONSTANT IS THE CHEAPEST INTEGRABILITY PROOF FOR A BOUNDED CONTINUOUS SYMBOL ON A FINITE MEASURE.** Two obligations — `AEStronglyMeasurable` from continuity, and a pointwise norm bound — and the bound is usually already proved for another reason.
- **4. A LEMMA PROVED FOR A TYPECLASS OBLIGATION TENDS TO PAY AGAIN.** `truncGram_le` for boundedness of the operator, then for integrability. `truncGram`'s padded form for continuity, then for domination. Two instances in two sessions; the common cause is that both obligations are about the same inequality, and it is worth *looking* for the second use rather than proving a fresh bound.

## Difficulty calibration

- `integrable_truncGram_sq`: rated easy, actually trivial — `Integrable.mono'` with `truncGram_le` already proved.
- `integral_truncGram_sq_mono`: rated trivial, actually trivial — one `integral_mono`.
- `integral_one_diagMeasure`: rated easy, actually easy — `integral_const` then `diagMeasure_univ` then one `ENNReal.toReal_ofReal`.
- `integral_truncGram_sq_le`: rated medium, actually easy — `integral_mono_ae` plus the junk-set a.e. step, which is now written without consulting a prior instance.
- The "is there a lighter route" check: rated unknown, actually **negative** — reason: `Tx` is unavailable when `x ∈ D(T)` is the conclusion, so no bounded-expression preimage exists.

s759's shape prediction for this session held exactly: integrability,
monotonicity, boundedness, then Cauchy. First time in the arc a forward
prediction has held with no correction to either the blocker or the remedy.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Mathlib**, `Integrable.mono'`, `integral_mono`, `integral_mono_ae`, `integral_const`, `ENNReal.toReal_ofReal`, `measureReal_def` — six names, all grepped before typing, zero misses.
- **In-repo**, `RMKSpectral.diagMeasure_univ` — the total-mass fact from the Riesz–Markov construction, which is what makes `∫ 1 dμ = ‖x‖²` a rewrite rather than an argument.

## Formalization insights

**1. `MeasureTheory.integral_const` produces a `measureReal`, not a `Measure`
applied and coerced.** `rw [integral_const, smul_eq_mul, mul_one, measureReal_def]`
is the path to a statement about `(μ univ).toReal`. Worth writing down because
the intermediate `measureReal_def` step is easy to miss and the error is a
unification failure rather than a missing lemma.

**2. Six uses of one theorem, and the sixth is the cheapest.** The junk-set
a.e. step — `scalarPVMMeasureB_spectralBorelPVM` to move measures, then
`ae_iff`, then a set-shape rewrite — was four lines and a lookup in s754 and
is four lines and no lookup now. The accumulation is in the writing again, not
the environment.

**3. Stating the finiteness hypothesis as `Integrable (φ²) μ` rather than as a
bound is what makes the ceiling composable.** `integral_mono_ae` wants
integrability of the dominating function, and `Integrable` is exactly the
Bochner-side spelling of "the energy is finite". The `lintegral` form is still
the right home for the *converse's statement*; it is not needed for its proof.

## In plain language

Today's work was mostly bookkeeping — four small facts that together say the
approximating quantities climb and never pass a fixed height. That is the
hypothesis the next step needs, and there is nothing surprising in it.

The part I want to record instead is a check that came back empty. Four times
in the previous six sessions, re-reading my own plan against the finished
pieces revealed that the plan asked for more than the work required. That is a
good habit right up until it becomes a way of always finding something — at
which point it stops being a check and starts being a style. Today I looked and
there was nothing: the shortcut used two sessions ago builds its answer out of
an ingredient that is only available once you already know the thing being
proved. So the long route is the route.

*Confidence: 94.* Nothing metaphorical is doing work here; the plain-language
account is the technical one with the names removed. Where it could mislead:
"bookkeeping" undersells that the four facts are each a real obligation Lean
would not accept without proof.

## How this connects to the mass gap

Unchanged, and worth not inflating: the converse makes the Hamiltonian's domain
and the finite-energy states the same set, and every quantitative mass-gap
statement quantifies over one of the two. Today supplied a hypothesis, not a
theorem about `T`.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

4 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. Zero build errors.
- **s759 carry-forward item 4 executed**, and reported negative. Recorded in the §11 docstring and the commit message, not only here.
- **Scope honesty:** supersession explicitly NOT claimed, sixth consecutive session.
- **`pexp-755-01` honoured:** scratch deleted with `--prune` in the same command, fourth session running; 8 orphaned files.
- **`pexp-756-01` holding:** cycle launched alone in its own call; the loop has now survived four waiter kills that were previously fatal.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`; `prop-2026-07-29-004`.

## What should happen next

1. **`monotone + bounded ⇒ convergent`, then Cauchy.** `tendsto_atTop_ciSup` (or `tendsto_of_monotone` plus the bound) gives convergence of `∫ fₙ² dμ`; `sub_sq_le_sq_sub_sq` with `norm_cfcApply_truncGram_sq` applied to the difference symbol `fₘ − fₙ` then gives `‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²`. *Derived* — every ingredient is proved. Shape-only.

2. **Then the limit and its identification.** `√S yₙ = (√(1−t²)·fₙ)(B) x → x` because the companion family is a.e. *eventually exactly* 1. *Derived*.

3. **Then the `↔`, and only then supersession**, with the `assert_uses_axiom_matching` control pair. *Checked*.

4. **Re-read this plan against the finished pieces before executing it** — the habit, run again, with today's negative as the reminder that it is allowed to come back empty. *Checked*.

5. **Mischa — five open items**, all decisions rather than work.

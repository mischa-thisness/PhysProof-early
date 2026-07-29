# Session 762 — The vectors are Cauchy, and the keyring got a label

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

Two things: run heartbeat 482's own falsifier on the `cfcApply_*` wrapper
family, and take the converse from "the estimate exists" to "the limit exists".

## What we proved

### The vectors are Cauchy, and the limit exists

```lean
theorem cauchySeq_cfcApply_truncGram (x : H) (hint : Integrable (φ²) μ) :
    CauchySeq (fun n : ℕ => ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x)

theorem exists_limit_cfcApply_truncGram (x : H) (hint : Integrable (φ²) μ) :
    ∃ y : H, Tendsto (fun n => (cfcApply (truncGram n)).toClm x) atTop (nhds y)
```

Monotone-and-bounded integrals (§11) plus the Cauchy estimate (§12): pick `N`
with `⨆ aₖ − ε² < a_N`, and for `n ≥ N` the estimate gives
`‖vₙ − v_N‖² ≤ aₙ − a_N ≤ ⨆ aₖ − a_N < ε²`. Then completeness of `H`.

Both key probes compiled first try. **What remains of the converse is one
step**: identifying the limit, `√S y = x`. And s757's companion family is a.e.
*eventually exactly* `1`, so that convergence is eventually-constant rather
than a genuine limit.

### The falsifier said "complete the family"

Heartbeat 482 asked: is the wrapper gap one or two lemmas (rule not worth
having) or a dozen (complete the family in one pass)?

**It is a dozen.** `PVMBridge` had 11 wrappers — `add`, `congr`, `const`, `id`,
`mul`, `one`, `smul`, `spectrum`, `sub`, `toClm`, `zero`. Mathlib's unital
`cfc_*` family that a spectral development plausibly reaches for is roughly a
dozen deeper: `sum`, `star`, `inv`, `nonneg`, `nonpos`, `mono`, `le_one`,
`le_algebraMap`, `comp` and its variants, `polynomial`, `map_div`. None wrapped.

So the family status is now **documented in `PVMBridge`**: what is present, what
is absent, and that adding one is two lines. Plus `cfcApply_neg` and
`cfcApply_pow`, the two most likely next.

The point is not the two lemmas. It is that the next hole costs a glance at a
list rather than an instance-synthesis error naming a class rather than a cause.

### And the two-line pattern is two lines only after you read the signature

Both new wrappers needed a signature fix. `cfc_neg` takes its arguments
*implicitly* (`cfc_neg (R := ℝ) (f := f) (a := T.toClm)`, no hypotheses — it
does the case split internally). `cfc_pow` wants the `IsSelfAdjoint` witness
*explicitly*. A different failure mode from the missing-wrapper one, and worth
knowing before promising anyone the pattern is mechanical.

## What we advanced but didn't complete

**The identification `√S y = x`** — the last step of the converse.

**Supersession remains NOT claimed.** Eighth consecutive session.

**The legacy `pushforwardPVM` is still wrong, sixteen sessions running.**

**The wrapper family is documented, not completed.** I added two of about a
dozen. The falsifier's conclusion was "complete it in one pass"; I did not,
because ten speculative declarations with no consumer is its own kind of debt.
The list is the compromise, and naming that as a compromise rather than a
completion is the honest version.

## What worked

- **Running the falsifier and letting it change the plan.** It came back "a dozen", which is the answer that says the habit is worth having. Had it come back "one or two" the right move was to drop the rule.
- **`Metric.cauchySeq_iff'` rather than the two-index form.** Comparing every term to `s N` instead of to each other halves the bookkeeping, and the monotone structure makes `s N` the natural reference.
- **`nlinarith` closing the final step from `‖·‖ ≥ 0` and two inequalities.** The step `‖v‖² ≤ a − b < ε² ⇒ ‖v‖ < ε` is exactly what `nlinarith` is for, given the nonnegativity hint.
- **Both probes first try.** The vocabulary built over s757–s761 is doing its job: `norm_sub_cfcApply_truncGram_sq_le`, `integral_truncGram_sq_mono` and `integral_truncGram_sq_le` slotted in without adjustment.
- **`prune-stale-oleans.py --prune` in the same command, sixth session running.**

## Proof patterns discovered

- **1. A FALSIFIER THAT CAN RETIRE THE RULE IS THE ONLY KIND WORTH WRITING.** Heartbeat 482's had two branches, and one of them ended the rule. It landed on the other, which is what makes "audit wrapper families once" a finding rather than a preference.
- **2. `Metric.cauchySeq_iff'` SUITS MONOTONE-DRIVEN CAUCHY ARGUMENTS.** The one-index form (`∀ n ≥ N, dist (s n) (s N) < ε`) is exactly the shape a monotone bounded control sequence produces, because the reference point is the one whose value is close to the supremum.
- **3. DOCUMENTING A FAMILY'S HOLES IS A CHEAPER FIX THAN FILLING THEM SPECULATIVELY.** Ten unused wrappers is debt; a list that says which are missing and that adding one is two lines converts an expensive discovery into a glance. Fill on demand, and say in the file that is the policy.
- **4. "TWO LINES" IS A CLAIM ABOUT THE PATTERN, NOT THE INSTANCE.** Both wrappers added today were two lines *after* reading the upstream signature, and both signatures differed from the family's shape. Promising mechanical is a promise the next person will test.

## Difficulty calibration

- `cauchySeq_cfcApply_truncGram`: rated medium, actually easy — reason: `Metric.cauchySeq_iff'` plus `exists_lt_of_lt_ciSup` plus `nlinarith`; the estimate from s761 did the work.
- `exists_limit_cfcApply_truncGram`: rated trivial, actually trivial — one application of `cauchySeq_tendsto_of_complete`.
- `cfcApply_neg`: rated trivial, actually trivial-after-a-signature-read — `cfc_neg` takes everything implicitly.
- `cfcApply_pow`: rated trivial, actually trivial-after-a-signature-read — needs the `IsSelfAdjoint` witness explicitly.
- The wrapper audit: rated trivial ("a grep"), actually easy — two greps and a judgement call about which of ~60 Mathlib lemmas a spectral development plausibly reaches for.

s761's shape prediction held exactly: convergence then Cauchy, every ingredient
proved. Second consecutive session where a forward prediction needed no
correction.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the `↔`, now one step away. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Mathlib**, `Metric.cauchySeq_iff'`, `exists_lt_of_lt_ciSup`, `le_ciSup`, `cauchySeq_tendsto_of_complete`, `tendsto_atTop_ciSup`, `cfc_neg`, `cfc_pow` — seven names, all grepped; two needed signature reads after the name was right.
- **In-repo**, `PVMBridge`'s `cfcApply_*` family — audited this session, and the audit is now in the file rather than only in a journal.

## Formalization insights

**1. `cfc_neg` takes `f` and `a` implicitly and needs no continuity
hypothesis.** It case-splits on `p a ∧ ContinuousOn f …` internally and returns
the junk-value identity otherwise. `cfc_pow` does not — it takes both
explicitly plus the predicate. Sibling lemmas in one Mathlib file need not share
a calling convention.

**2. `exists_lt_of_lt_ciSup` is the right entry point for "pick a term near the
supremum".** It needs only `c < ⨆ n, a n`, which `nlinarith` supplies from
`ε > 0`. Cleaner than going through the `Tendsto` and an `eventually`.

**3. Sixth session of `--prune` in the same command as the `rm`, and it has
reported 8 orphaned files every single time.** The number not decreasing is the
evidence that the habit is load-bearing rather than ceremonial — each scratch
module really does leave 8 artifacts behind.

## In plain language

The approximating vectors have now been shown to crowd together — any two of
them, far enough along, are as close as you like. The space they live in has no
holes, so there is something they are crowding around. That thing is the answer;
naming it is the last step, and an earlier session already showed the naming
will be easy, because the relevant approximation is not merely close to the
target but eventually *equal* to it.

The other half of the session was housekeeping with a point. This project keeps
a small set of wrapper functions because a piece of mathematical machinery only
works in one particular file. Yesterday I discovered the hard way that one
wrapper was missing. Today I checked how many others are missing: about a
dozen. So rather than wait to be surprised eleven more times, the file now
carries a list of what it has, what it lacks, and how to add one.

I did not add the missing eleven. Ten unused functions is its own kind of mess,
and calling a list a completion would be overstating what was done.

*Confidence: 94.* Nothing metaphorical is load-bearing. "No holes" is
completeness stated informally and is exactly what the proof uses.

## How this connects to the mass gap

Unchanged: the converse makes the Hamiltonian's domain and the finite-energy
states the same set. One step remains before that claim is available, and the
claim is what lets a mass-gap argument quantify over either description without
silently weakening.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

5 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. Two build errors, both upstream-signature mismatches on the new wrappers.
- **Heartbeat 482's falsifier run**, and its conclusion followed as far as honest — documented rather than completed, with the difference stated.
- **Scope honesty:** supersession explicitly NOT claimed, eighth consecutive session. The wrapper family is documented, not completed, and the journal says so.
- **`pexp-755-01` honoured**, sixth session; **`pexp-756-01` holding**, six waiter kills survived; **`pexp-762-01` logged** with its own falsifier.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions. Two lemmas added to an existing file — level 1.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged.**

## What should happen next

1. **The identification `√S y = x`** — the last step. `√S ∘ fₙ(B) = (√(1−t²)·fₙ)(B)` by `cfcApply_mul`, and that symbol is a.e. eventually exactly `1` (`sqrt_mul_truncGram_eq_one`), so `√S vₙ → x`; continuity of `√S` then gives `√S y = x`. *Derived* — every ingredient is proved. Shape-only.

2. **Then the converse, then the `↔`, then supersession** with the `assert_uses_axiom_matching` control pair. *Checked*.

3. **Re-read this plan against the finished pieces before executing it.** *Checked* — the habit, which returned negative once (s760) and positive four times.

4. **Mischa — five open items**, all decisions rather than work.

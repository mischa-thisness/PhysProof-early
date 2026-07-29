# Session 757 — Padding the radicand, not the value

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

The converse: `x ∉ D(T) → ∫⁻ λ² dμ_x = ∞`. It is the single remaining item
before supersession of `constructSpectralPVM_domain_scalarMeasure_axiom` can be
claimed honestly.

Also, unplanned: diagnose a cycle death that turned out to be my own doing.

## What we proved

### The truncation family, and the choice that decides its shape

By `range_gramSqrt_eq_domain` (s755) the converse's contrapositive is *finite
energy produces a preimage under `√S`*, and that preimage is `(I − B²)^{-1/2}x`
— an **unbounded** symbol of `B`, so it has to be reached as a limit of bounded
ones. This session landed the vocabulary that limit needs, and only that.

The design choice is the content:

```lean
def truncGram (n : ℕ) (t : ℝ) : ℝ :=
  1 / Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2))
```

The obvious truncation clamps the **value** — `min ((1 − t²)^{-1/2}) n`. That
is *discontinuous* at `|t| = 1`: Lean's `√` of a negative is `0`, so the
function jumps from `n` to `0` there, and the isometry it has to feed
(`RMKSpectral.norm_cfcApply_sq_eq_integral`) wants a `C(ℝ, ℝ)`. Padding the
**radicand** instead keeps it continuous, because the `max` holds the radicand
at `1/(n+1)² > 0` and the square root never reaches zero.

Same truncation, opposite side of the fraction, and only one of them typechecks
into the lemma that needs it.

Seven declarations, sorry-free: `truncGram`, `continuous_truncGram`,
`truncGram_nonneg`, `truncGram_le` (bounded by `n+1`),
`sqrt_mul_truncGram_le_one`, `sqrt_mul_truncGram_eq_one`,
`exists_truncGram_exact`.

### The companion family is eventually *exact*, not merely convergent

```lean
theorem sqrt_mul_truncGram_eq_one (n : ℕ) {t : ℝ}
    (ht : 1 / ((n : ℝ) + 1) ^ 2 ≤ 1 - t ^ 2) :
    Real.sqrt (1 - t ^ 2) * truncGram n t = 1
```

Once `1/(n+1)² ≤ 1 − t²` the `max` selects the radicand and the product
telescopes to `1` **on the nose**. `exists_truncGram_exact` says every point of
the *open* window reaches that stage, and s751's junk-set theorem says the
closed complement carries no mass — so this is a.e. eventual exactness. An
eventually-constant sequence is a far cheaper limit than a general one, and
that is what the remaining steps will lean on.

### A cycle death that was mine

The 756→757 resume died inside `end-session.sh` at the same second the harness
killed my background waiter. Cause: I put the `nohup setsid` **launch** and the
**wait loop** in one Bash call. Detaching the child does not save it when the
harness stops the invocation the launch shares. The 755→756 cycle had survived
an identical kill purely because launch and wait were separate calls.

Relaunched with launch alone in its own call — and it then survived **two**
further waiter kills in this session, which is as close to a controlled
comparison as an infrastructure claim gets. Tracked as `pexp-756-01`; memory
`feedback_loop_resume_detached` corrected from "launch detached" to "launch
detached *in its own call*".

Collateral: three commits were stranded local-only until pushed by hand.
Checkpoint-before-launch is part of the same rule.

## What we advanced but didn't complete

**The converse itself.** Four steps remain, named in the §8 docstring rather
than implied: the per-truncation isometry `‖fₙ(B)x‖² = ∫ fₙ² dμ_x`, the
monotone-convergence passage `∫ fₙ² dμ_x ↗ ∫ (1 − t²)⁻¹ dμ_x`, the Cauchy
estimate turning a finite limit into a convergent sequence, and the
identification of that limit's image under `√S` with `x`.

**Supersession remains NOT claimed.** Third consecutive session saying so, and
the reason has not changed.

**The legacy `pushforwardPVM` is still wrong, eleven sessions running.**

## What worked

- **Landing the vocabulary as its own commit instead of holding it hostage to the argument.** s746's post-mortem said the argument gets priced and the vocabulary does not; this is the first session of the arc to land the vocabulary *first*, deliberately, with the argument's remaining steps named. If the next session prices the argument wrongly again, at least the vocabulary is not re-derived.
- **Writing the discontinuity down before hitting it.** I did not discover the value-clamp problem from a failed build. Lean's `√` of a negative is `0` is a fact this arc has used three times already (s751 projections, s752 integrals, s753 symbols), so the fourth appearance was predictable — and predicting it chose the definition rather than debugging it.
- **Five probes, each its own `example`, before any of it entered a real file.** Three compiled first try; two needed a Mathlib name (`Real.sqrt_sq` shape, `pow_le_pow_left₀`).
- **Deleting the scratch module and pruning its artifacts in the same command.** `pexp-755-01`'s discipline, one session after logging it. The prune reported 8 files across 1 source-less module — so it mattered.
- **Diagnosing the cycle death as mine rather than the loop's.** The tempting reading was "the lifecycle is flaky again". The evidence — same second as the waiter kill, previous cycle survived the same kill — pointed at the caller, and the relaunch confirmed it twice within the hour.

## Proof patterns discovered

- **1. WHEN TRUNCATING A BLOW-UP, PAD THE DENOMINATOR RATHER THAN CAPPING THE QUOTIENT.** `min (1/√r) n` and `1/√(max r (1/n²))` agree wherever it matters and only the second is continuous, because capping the quotient inherits the singularity's discontinuity while padding the radicand removes it. In Lean this is sharper than in prose, because junk values (`√` of a negative is `0`) make the capped version jump rather than merely fail to be defined.
- **2. AN EVENTUALLY-EXACT FAMILY BEATS A CONVERGENT ONE, AND PADDING BUYS IT FOR FREE.** `√(1−t²)·fₙ(t)` is not asymptotically 1; it *is* 1 for all `n` past a `t`-dependent threshold. That turns a limit argument into a "for large `n`" argument at every point, which is a different and much cheaper obligation.
- **3. A DETACHED CHILD IS ONLY AS DETACHED AS ITS LAUNCH SITE.** `nohup setsid … &` protects the child from the parent exiting; it does not protect it from the harness killing the invocation the launch shares with other work. Launch alone, wait separately. Confirmed twice in one session by the same kill producing opposite outcomes.
- **4. LAND THE VOCABULARY EVEN WHEN THE ARGUMENT ISN'T READY.** A truncation family with four proved properties is reusable whatever the argument turns out to be, and it is the part that historically gets under-priced. The alternative — hold it until the argument lands — risks re-deriving it under time pressure in a session that has already spent its budget on the argument.

## Difficulty calibration

- `truncGram` and its four properties: rated easy, actually easy — reason: the padding trick makes continuity a `fun_prop` with one discharge, and the bound is a two-step `calc`. Five probes, three clean first try.
- `sqrt_mul_truncGram_eq_one`: rated medium (expected a limit argument), actually trivial — reason: it is not a limit at all; `max_eq_left` plus `div_self` telescopes it exactly.
- The cycle-death diagnosis: rated unknown, actually easy — reason: the timestamp coincidence with the waiter kill plus the previous cycle's survival under the same kill localised it to the caller in one checkpoint.
- The converse as a whole: rated hard and **not completed** — no calibration data yet. Shape-only prediction recorded: four steps, two of them measure-theoretic plumbing (`lintegral_iSup`-style monotone convergence and a dominated-convergence Cauchy estimate), one isometry transport, one limit identification.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the `↔` this section is building toward. The textbook argument runs the same truncation, without needing to worry about junk values because on paper `(1−t²)^{-1/2}` simply is not defined off the window. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Mathlib**, `Real.sqrt_sq`, `pow_le_pow_left₀`, `div_le_iff₀` — the three names this session needed and two it got wrong first (`pow_le_pow_left` is unprimed in older Mathlib; the `₀` suffix is the `GroupWithZero` variant).
- **Reed & Simon** (1980), *Methods of Modern Mathematical Physics I*, Thm VIII.6 — the quantitative spectral theorem whose `↔` clause is the target. [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

## Formalization insights

**1. Lean's junk values turn "undefined" into "discontinuous", and that changes
which definition is correct.** On paper `(1−t²)^{-1/2}` is simply not defined
for `|t| ≥ 1`, so a truncation of it inherits no pathology there. In Lean it is
`0`, so the value-clamped truncation has a genuine jump. The fourth instance of
this class in this arc, and the first where predicting it *chose the
definition* instead of debugging one.

**2. `fun_prop (disch := …)` discharges side conditions inline.** Continuity of
`1 / √(max …)` needs the denominator nonzero at every point;
`fun_prop (disch := intro t; exact (Real.sqrt_pos.mpr (hpos t)).ne')` supplies
it without restructuring the proof.

**3. `pow_le_pow_left` is `pow_le_pow_left₀` here.** The `₀` suffix marks the
`GroupWithZero`/ordered-semiring variant. Seventh lemma-name miss of the arc,
and the second of the "the name exists but the variant is wrong" kind rather
than the "wrong namespace" kind.

**4. `prune-stale-oleans.py --prune` in the same command as the `rm` reported 8
orphaned files.** `pexp-755-01`'s discipline, applied one session after logging
it, and the number says the earlier sessions' scratch deletions were being
cleaned by luck.

## In plain language

The last piece of the puzzle needs a quantity that blows up at the edges of a
window, and the machinery can only handle well-behaved quantities. So you
approximate it by a family of tame ones and take a limit.

There are two ways to tame something that blows up: refuse to report a value
larger than *n*, or refuse to divide by anything smaller than *1/n*. On paper
they are the same idea. In a proof assistant they are not, because the assistant
insists on giving an answer even where the formula is nonsense — it returns
zero — and the first version therefore *jumps* at exactly the edge, from *n* to
nothing. The second stays smooth, because the thing being divided by is never
allowed near zero in the first place.

There is a bonus. The second version is not merely approximately right as *n*
grows: at any given point, once *n* is big enough, it is *exactly* right. And
the only places where "big enough" never arrives are the two edge points, which
an earlier session proved carry no weight at all.

*Confidence: 92.* The two-ways-to-tame framing is faithful and is literally the
choice made. Where it breaks: "the machinery can only handle well-behaved
quantities" compresses a specific typing requirement (a lemma wants `C(ℝ, ℝ)`)
into a vaguer claim about capability.

## How this connects to the mass gap

The `↔` this builds toward is what makes the lift a *characterisation* rather
than an implication: a state is in the Hamiltonian's domain **exactly when** its
energy integral is finite. A mass-gap argument that quantified over states with
finite energy, without knowing that is the same set as the domain, would be
proving something adjacent to what it claimed. The forward half landed in s755;
this is the vocabulary for the other.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

7 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed.
- **Scope honesty:** the four remaining steps of the converse are named in the §8 docstring. Supersession explicitly NOT claimed, third consecutive session.
- **`pexp-755-01` honoured:** scratch deleted with `prune-stale-oleans.py --prune` in the same command; it reported 8 orphaned files.
- **`pexp-756-01` logged and confirmed:** the relaunched cycle survived two further waiter kills that had previously been fatal. Memory `feedback_loop_resume_detached` corrected.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`; `prop-2026-07-29-004`.

## What should happen next

1. **The per-truncation isometry**, `‖fₙ(B)x‖² = ∫ fₙ² dμ_x`, via `RMKSpectral.norm_cfcApply_sq_eq_integral` at `⟨truncGram n, continuous_truncGram n⟩`. *Derived* — the family is continuous by construction and the isometry exists. The `cutoff` factor needs the same a.e.-on-the-spectrum step this arc has now done four times.

2. **Then monotone convergence** `∫ fₙ² dμ_x ↗ ∫ (1 − t²)⁻¹ dμ_x`, and the Cauchy estimate. *Assumed* to be the bulk. Shape-only, no LOC figure.

3. **Then the limit identification** — and here `sqrt_mul_truncGram_eq_one` should pay, because the companion family is eventually exact rather than merely convergent. *Derived*.

4. **Mischa — five open items**, all decisions rather than work.

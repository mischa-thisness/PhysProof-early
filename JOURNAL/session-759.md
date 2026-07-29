# Session 759 — Four times now, the plan was heavier than the thing

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Commits:** `eaaf935de` · **Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

The `lintegral` monotone-convergence passage — step 1 of the two s758's §9
docstring left for the converse.

It was not needed, and noticing that before writing it is the session.

## What we proved

### The plan asked for a limit; the argument wants a ceiling

§9 described the next step as: identify `⨆ₙ fₙ²` with `(1 − t²)⁻¹` and pass
the integral to the limit via `lintegral_iSup`. But the Cauchy argument
(`sub_sq_le_sq_sub_sq`, s758) needs only that the sequence of integrals is
**monotone and bounded**. The supremum never has to be identified. An upper
bound suffices.

And the upper bound is pointwise, on the open window, for a reason visible in
the definition:

```lean
theorem truncGram_sq_le (n : ℕ) {t : ℝ} (ht : |t| < 1) :
    truncGram n t ^ 2 ≤ 1 + (fwdBoundedTransformFun t) ^ 2
```

`fₙ² = 1/max(1 − t², 1/(n+1)²) ≤ 1/(1 − t²)` because the `max` is at least the
radicand — three rewrites. And `inv_one_sub_sq_eq` turns `(1 − t²)⁻¹` into
`1 + φ²`, whose integral is `‖x‖² + energy`: finite exactly when the energy is.
The junk set is null (§3), so a.e. is enough.

Four declarations, all first try after one `inv`-vs-`1/` mismatch:
`truncGram_sq_eq_of_le`, `inv_one_sub_sq_eq`, `truncGram_sq_le`,
`truncGram_sq_mono`.

### The pattern, now four-for-four

| session | the plan | what sufficed |
|---|---|---|
| s754 | a hand-built monotone-convergence ladder | `engine_eq`, already in the file |
| s755 | an unbounded functional calculus | the resolvent factors through bounded operators |
| s757 | a value-clamped truncation | padding the radicand instead |
| s759 | identify the supremum | an upper bound |

In every case **the plan was written before the surrounding pieces existed**.
That is the mechanism, not carelessness: a plan drafted while the vocabulary is
still missing describes the strongest step you can imagine needing, because you
cannot yet see which weaker one the finished pieces will make available.

## What we advanced but didn't complete

**The converse.** What remains is now smaller than s758 thought: assemble the
bound into "the integrals are bounded", apply `sub_sq_le_sq_sub_sq` to get a
Cauchy sequence, take the limit, and identify `√S y = x` using
`sqrt_mul_truncGram_eq_one`'s eventual exactness. No monotone-convergence
theorem is involved.

**Supersession remains NOT claimed.** Fifth consecutive session.

**The legacy `pushforwardPVM` is still wrong, thirteen sessions running.**

## What worked

- **Re-reading my own plan against the finished pieces before executing it.** The §9 docstring was written one session earlier by me, and it was wrong about what was needed. Fourth time this arc; the first time I checked before spending the session on it rather than after.
- **Letting the definition explain the bound.** `fₙ² ≤ (1 − t²)⁻¹` is not an estimate — it is `max ≥ radicand` read through a reciprocal. Choosing the padded-radicand form in s757 is what made it that cheap; the value-clamped form would have needed a case split.
- **Recording the eventual-exactness of the square even though the argument no longer needs it.** `truncGram_sq_eq_of_le` costs three lines and is the sharper true statement. Cheap true things are worth keeping when they are the *reason* the bound holds.
- **Naming the four-for-four pattern in the module docstring, not only the journal.** A journal is read by the next session; a docstring is read by whoever touches the file.
- **`prune-stale-oleans.py --prune` in the same command as the `rm`, third session running.** 8 orphaned files again.

## Proof patterns discovered

- **1. A PLAN WRITTEN WHILE THE PIECES ARE MISSING DESCRIBES THE STRONGEST STEP YOU CAN IMAGINE NEEDING.** Four instances in six sessions. The remedy is not "plan less" — the plans were useful, and three of the four correctly named the *blocker*. It is to re-read the plan against the finished vocabulary before executing it, because the vocabulary is what reveals the weaker sufficient step.
- **2. WHEN A CAUCHY ARGUMENT IS AVAILABLE, YOU NEED A CEILING, NOT A LIMIT.** Monotone-and-bounded is a much cheaper hypothesis than monotone-with-identified-supremum, and it is what completeness actually consumes. Reach for the bound first and only identify the limit if something downstream needs its value.
- **3. A DEFINITION CHOSEN FOR ONE PROPERTY OFTEN PAYS IN ANOTHER.** The padded radicand was chosen in s757 for *continuity*, because the isometry wanted a `C(ℝ, ℝ)`. Today it paid again for *domination*: `max ≥ radicand` gives the bound with no case split. Definitions that make one obligation trivial tend to make neighbouring ones trivial too, which is an argument for choosing them carefully rather than reaching for the first that typechecks.
- **4. KEEP THE SHARPER TRUE STATEMENT EVEN WHEN THE WEAKER ONE SUFFICES.** `truncGram_sq_eq_of_le` (eventually exact) is stronger than `truncGram_sq_le` (bounded) and costs three lines. It is also the reason the bound is true, so it documents the proof as well as extending it.

## Difficulty calibration

- `truncGram_sq_le`: rated medium (expected an estimate), actually trivial — reason: it is `max ≥ radicand` read through a reciprocal, three rewrites, no case split. The s757 definition choice is what made it that cheap.
- `inv_one_sub_sq_eq`: rated easy, actually easy — `div_pow`, `Real.sq_sqrt`, `field_simp`, `ring`.
- `truncGram_sq_eq_of_le`: rated easy, actually trivial — `max_eq_left` then three rewrites.
- The monotone-convergence passage: rated hard, actually **not needed** — reason: the Cauchy argument consumes monotone-and-bounded, not monotone-with-supremum, and I had written the heavier requirement into my own plan one session earlier.

s758's shape prediction — "two steps left, the `lintegral` passage and the
limit identification" — **was wrong about the first step**, which does not
exist. The blocker it named (getting from per-truncation integrals to a bound)
was real; the remedy it named was not.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the `↔`. The textbook proof does use monotone convergence, because on paper the truncation is the value-clamped one and the bound is not pointwise. The choice made in s757 is what removes the need. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **Mathlib**, `pow_le_pow_left₀`, `one_div_le_one_div_of_le`, `Real.sq_sqrt` — all three used, all three grepped before typing. Zero lemma-name misses this session.
- **In-repo**, `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean` (s731) — still the nearest prior art for the whole Cauchy shape, found in s758.

## Formalization insights

**1. `(1 - t^2)⁻¹` and `1 / (1 - t^2)` are not syntactically interchangeable in
a `rw` chain.** One `inv_eq_one_div` in the right place; the error is a type
mismatch showing two shapes that print almost identically. Fourth shape-mismatch
of this arc (s751 `‖t‖`/`|t|`, s752 set-builder, s753 scoped-notation, s759
`inv`/`one_div`) and the cheapest to fix.

**2. `field_simp` frequently leaves a `ring`-shaped residue.** `1 = 1 - t^2 + t^2`
after clearing denominators. Following `field_simp` with `ring` costs nothing
and removes a class of one-line failures.

**3. A definition chosen to satisfy a typeclass can silently improve the
proofs downstream of it.** The padded radicand was chosen so that `Continuous`
would hold; it also made the domination bound a one-liner. Worth noticing
because the reverse — a definition chosen for convenience that later becomes a
wall — is exactly the s748 `specRadius = ‖T‖ + 1` finding, and it is the same
lesson from the other side.

## In plain language

The plan for today said: show where the rising sequence ends up.

The argument only needs to know it does not go above the ceiling. A sequence
that climbs and never passes a fixed height has to settle somewhere — you do
not have to know where in order to know it settles. And the ceiling was one
line, because of a choice made two sessions ago for an unrelated reason: the
approximating quantities were built by padding a denominator rather than
capping a value, and a padded denominator is automatically at least the
original, which is exactly the inequality the ceiling needs.

That is now four times in six sessions where the written plan asked for more
than the finished work required. I do not think the plans were careless. They
were written before the parts existed, and before the parts exist you can only
describe the strongest step you can imagine needing.

*Confidence: 93.* The ceiling-versus-destination framing is exactly the
mathematical content. Where it breaks: "has to settle" is completeness of the
space doing the work, which is a property of where the sequence lives rather
than of the sequence.

## How this connects to the mass gap

Unchanged from s757 and s758: the converse is what makes the Hamiltonian's
domain and the set of finite-energy states the same set rather than nested, and
every quantitative mass-gap statement quantifies over one of the two. Today
shortened the remaining road rather than moving along it — which is worth
distinguishing, and is why this journal does not claim progress on the theorem
itself.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

4 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. One build error, a `(1-t^2)⁻¹` versus `1/(1-t^2)` mismatch.
- **Scope honesty:** supersession explicitly NOT claimed, fifth consecutive session. The remaining work is now *smaller* than s758 stated, and the §10 docstring says so rather than leaving the heavier plan standing.
- **`pexp-755-01` honoured:** scratch deleted with `--prune` in the same command; 8 orphaned files.
- **`pexp-756-01` holding:** cycle launched alone in its own call, no incident.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`; `prop-2026-07-29-004`.

## What should happen next

1. **Assemble the Cauchy sequence.** The integrals `∫ fₙ² dμ` are monotone (`truncGram_sq_mono` + `integral_mono`) and bounded by `‖x‖² + energy` (`truncGram_sq_le` a.e. + the junk set null), hence convergent; `sub_sq_le_sq_sub_sq` with the isometry then makes `(fₙ(B)x)` Cauchy. *Derived* — every ingredient is proved. Shape-only, no LOC figure.

2. **Then the limit identification**, `√S y = x`, where `sqrt_mul_truncGram_eq_one`'s eventual exactness should make the convergence a.e. eventually-constant. *Derived*.

3. **Then the `↔`, and only then supersession**, with the `assert_uses_axiom_matching` control pair. *Checked*.

4. **Re-read s758's §9 docstring against what s759 learned** before executing item 1 — the four-for-four pattern says the plan I just wrote in §10 is itself a candidate for being heavier than needed. *Checked* — it is a habit worth making explicit rather than a prediction.

5. **Mischa — five open items**, all decisions rather than work.

# Session 758 — The repository had already solved this shape once

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

The next three of the four steps s757's §8 docstring named for the converse:
the per-truncation isometry, and whatever the Cauchy argument turns out to
need.

## What we proved

Three declarations, all first try.

### The per-truncation isometry

```lean
theorem norm_cfcApply_truncGram_sq (x : H) (n : ℕ) :
    ‖((boundedTransform T hsa).cfcApply (truncGram n)).toClm x‖ ^ 2
      = ∫ t, (truncGram n t) ^ 2 ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x)
```

`RMKSpectral.norm_cfcApply_sq_eq_integral` with the `cutoff` cleared a.e. on
the spectrum. **Fifth run of that step in this arc** (s751 projections, s752
integrals, s753 symbols, s754 the energy chain, s758 here) and by now it is
mechanical: `diagMeasure_compl_spectrum` → `ae_iff` → `filter_upwards` →
`cutoff_eqOn_spectrum`. The first time it cost a build; this time it was
written straight through.

### Monotonicity, and the inequality that does the real work

```lean
theorem truncGram_mono {n m : ℕ} (hnm : n ≤ m) (t : ℝ) : truncGram n t ≤ truncGram m t
theorem sub_sq_le_sq_sub_sq {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) : (a - b) ^ 2 ≤ a ^ 2 - b ^ 2
```

Monotonicity is one line of reasoning: a smaller pad gives a smaller `max`,
hence a larger reciprocal.

The second is the load-bearing one. Applied to the isometry it reads
`‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²`, so **a bounded monotone sequence of norms
makes the vectors Cauchy with no ε-management at all.** The whole convergence
argument reduces to "the integrals are monotone and bounded".

### And the repository had already solved this shape

`ClampedIntegral.lean` (s731) makes exactly this move for a *different*
truncation family — its header records
`‖T_m x − T_n x‖² ≤ ‖T_m x‖² − ‖T_n x‖²` as what survives when exact
Pythagoras fails for clamps. Different family, different reason for
truncating, same inequality doing the same job. Nothing in either file pointed
at the other, and I found it only because I went looking for precedent after
writing the lemma.

That is the **third instance this arc** of the same class: two parts of the
repository that solve the same thing without meeting (s754's measure bridge,
s756's two-name pairs, s758's shared Cauchy move).

## What we advanced but didn't complete

**Two steps left on the converse**: the `lintegral` monotone-convergence
passage `∫⁻ fₙ² ↗ ‖x‖² + ∫⁻ φ² dμ`, and the identification of the limit's
image under `√S` with `x`. Both are written into the §9 docstring as shape,
not as intention.

**Supersession remains NOT claimed.** Fourth consecutive session.

**The legacy `pushforwardPVM` is still wrong, twelve sessions running.**

## What worked

- **Looking for in-repo precedent after writing the lemma, not before.** Searching first would have meant searching for something I could not yet name. Writing `(a − b)² ≤ a² − b²` and then asking "has anything here needed monotone-norms-implies-Cauchy?" found `ClampedIntegral.lean` in one grep.
- **The a.e.-on-the-spectrum step being mechanical by its fifth use.** It cost a build the first time and none of the last three. Worth recording as evidence that repetition of a *proof shape*, not just a lemma, is a real form of accumulation.
- **Landing three small declarations rather than holding for the whole argument.** Second session running of vocabulary-first, and the §9 docstring now carries the remaining shape precisely enough that the next session does not re-derive it.
- **Probing each of the three separately before any entered a real file.** All three first try, which is what probing buys — the failures happen in a file nobody will read.
- **Deleting the scratch with `--prune` in the same command again.** `pexp-755-01`, second consecutive session; it reported 8 orphaned files, same as last time, so the habit is doing real work rather than being ceremonial.

## Proof patterns discovered

- **1. A BOUNDED MONOTONE SEQUENCE OF NORMS IS A CAUCHY SEQUENCE OF VECTORS, VIA `(a − b)² ≤ a² − b²`.** When an isometry turns `‖vₙ‖²` into `∫ fₙ²` and the `fₙ` are monotone, this single real inequality removes the entire ε-argument. It is worth reaching for whenever an approximation family is monotone rather than merely convergent — which is a reason to *build* monotone families when there is a choice.
- **2. A PROOF SHAPE REPEATED FIVE TIMES IS INFRASTRUCTURE, EVEN WITHOUT A LEMMA.** "Clear the cutoff a.e. on the spectrum" has no name and no declaration; it is four tactic lines. By its fifth use it costs nothing. The accumulation is real and invisible to any metric the project has — `assert_no_sorry` counts declarations, not fluencies.
- **3. THE SAME MOVE IN TWO SUBTREES, WITH NOTHING POINTING BETWEEN THEM — THIRD TIME THIS ARC.** s754: two names for one measure. s756: three two-name pairs. s758: one inequality, solved twice for two families. The class is wider than "duplicate definitions" — it includes duplicate *arguments*, which no docstring-similarity sweep would ever catch.
- **4. SEARCH FOR PRECEDENT AFTER YOU CAN NAME THE THING.** Precedent-searching before writing means searching for a description you do not have yet. Writing the lemma first makes the grep trivial. The cost is a possible re-derivation; the benefit is that the search actually terminates.

## Difficulty calibration

- `norm_cfcApply_truncGram_sq`: rated easy, actually easy — reason: the isometry exists and the cutoff step is on its fifth run; the only content is matching `((f * f) • cutoff) t` to a product, which `rfl` does.
- `truncGram_mono`: rated easy, actually easy — reason: `max_le_max` plus two `one_div_le_one_div_of_le`, with `nlinarith` for the pad comparison.
- `sub_sq_le_sq_sub_sq`: rated trivial, actually trivial — `nlinarith`, one line.
- Finding the `ClampedIntegral.lean` precedent: rated not-attempted (I did not plan to look), actually easy and worth it — reason: one grep once the inequality had a shape to search for.

s757's shape prediction — "four steps, two of them measure-theoretic plumbing,
one isometry transport, one limit identification" — **held for the three
attempted**. The isometry transport was the isometry, and monotonicity plus the
Cauchy inequality are the vocabulary the plumbing will consume.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the `↔` being built toward. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **In-repo**, `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean` (s731) — the prior solution of the same Cauchy shape, for the clamp family `clampId`. Its header states the break/survive table explicitly: exact Pythagoras fails for clamps, and what survives is the inequality this session re-derived. Worth citing as literature because in a repository this size, prior in-house work is literature.
- **Reed & Simon** (1980), *Methods of Modern Mathematical Physics I*, Thm VIII.6. [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

## Formalization insights

**1. `((f * f) • g) t = (f t * f t) * g t` by `rfl`, for a `C(ℝ,ℝ)` acting on a
`C_c(ℝ,ℝ)`.** Third use of this idiom in the arc (s753, s754, s758). It
remains more robust than any `simp only` lemma list, because it does not break
when the ambient `open`s change — which is exactly what bit s753.

**2. `one_div_le_one_div_of_le` wants the *positivity of the smaller
denominator*, not of both.** Reading the argument order off the name is
unreliable here; the signature is `0 < a → a ≤ b → 1 / b ≤ 1 / a`.

**3. Fifth consecutive session with the a.e.-on-the-spectrum step, and the
first where I wrote it without consulting a previous instance.** No lemma was
added; the accumulation is in the writing, not the environment. This is the
kind of progress the project's honest-count framework cannot see, and saying
so is more useful than pretending the declaration count captures it.

## In plain language

To build something out of reach, you build a sequence of things that get closer
to it and take a limit. The risk is that the sequence wanders — that the pieces
get closer to the target but not to each other, so there is nothing to take a
limit of.

Today closes that risk with a single piece of school algebra: if two numbers
are both positive and one is at least the other, the gap between them, squared,
is no bigger than the difference of their squares. Translated through the
machinery that turns these approximations into vectors, it says the distance
between any two members of the sequence is bounded by how much progress was made
between them. A sequence that only ever improves, and improves by a bounded
total amount, therefore has to settle.

The part I did not expect: this project had already worked this out. A different
file, eleven months of sessions ago, needed the same trick for a different
family of approximations and recorded it as "what survives when the exact
version fails". Nothing connected the two. I found it because after writing the
inequality I had a name to search for — which I did not have before writing it.

*Confidence: 90.* The wandering-sequence picture is faithful to what Cauchy-ness
is for and to what the inequality provides. Where it breaks: "settle" glosses
completeness of the space, which is doing real work and is not a property of
the sequence at all.

## How this connects to the mass gap

The converse being built is what makes the domain of the Hamiltonian and the
set of finite-energy states the *same* set rather than merely nested. Every
quantitative mass-gap statement quantifies over one of those two; a proof that
silently swapped them would be proving something adjacent to its claim. Today's
three declarations are the machinery for the direction that is still open.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

3 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. Zero build errors this session.
- **Scope honesty:** the two remaining steps are named in the §9 docstring as shape. Supersession explicitly NOT claimed, fourth consecutive session.
- **`pexp-755-01` honoured:** scratch deleted with `prune-stale-oleans.py --prune` in the same command; 8 orphaned files reported.
- **`pexp-756-01` holding:** the cycle survived without incident, launch alone in its own call.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003`; `prop-2026-07-29-004`.

## What should happen next

1. **The `lintegral` monotone-convergence passage.** `fₙ²` is monotone with pointwise supremum `(1 − t²)⁻¹` on the open window and `∞` on the null junk set; `MeasureTheory.lintegral_iSup` gives `∫⁻ fₙ² ↗ ∫⁻ (1 − t²)⁻¹ dμ`, and `(1 − t²)⁻¹ = 1 + φ(t)²` a.e. makes the right side `‖x‖² + energy`. *Derived* — every ingredient is proved or in Mathlib. Shape-only, no LOC figure.

2. **Then the limit identification**, where `sqrt_mul_truncGram_eq_one` should pay: the companion family is eventually exact, so the convergence `√S yₙ → x` is a.e. eventually-constant rather than a genuine limit. *Derived*.

3. **Then the `↔`, and only then supersession**, with the `assert_uses_axiom_matching` control pair. *Checked* — not honest until 1 and 2 land.

4. **Consider whether the s731 Cauchy move should be a shared lemma.** It is now used by two families in two files. *Assumed* — worth a look, but the two live in different subtrees, which is the s756 pattern and probably a level-2 question rather than a lemma move.

5. **Mischa — five open items**, all decisions rather than work.

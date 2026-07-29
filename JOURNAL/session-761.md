# Session 761 — Composition, not cost, was the wall

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged

## Goal

The Cauchy estimate: `‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²`, which with s760's
monotone-and-bounded integrals makes `(fₙ(B)x)` a Cauchy sequence.

Habit first, per s760's item 4: re-read the plan against the finished pieces.
One simplification found — the difference step needs the *same* isometry at a
different symbol, not new machinery.

## What we proved

Six declarations, including one that belongs in a different file.

```lean
theorem norm_sub_cfcApply_truncGram_sq_le (x : H) {n m : ℕ} (hnm : n ≤ m) :
    ‖(cfcApply (truncGram m)).toClm x - (cfcApply (truncGram n)).toClm x‖ ^ 2
      ≤ (∫ t, truncGram m t ^ 2 ∂μ) - ∫ t, truncGram n t ^ 2 ∂μ
```

built from `norm_cfcApply_sq` (the isometry generalised to any continuous
symbol), `cfcApply_truncGram_sub`, `norm_sub_cfcApply_truncGram_sq`,
`integral_truncGram_sub_sq_le`, and `PVMBridge.cfcApply_sub`.

### The wrapper trap, documented and walked into anyway

The difference step needs `cfc_sub`. `PVMBridge.cfcApply_smul`'s docstring says
plainly:

> the raw lemma needs the `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H)
> IsSelfAdjoint` instance resolved in this file's context (where the
> `CStarAlgebra` instance is declared), so downstream files route through this
> wrapper.

I reached for raw `cfc_sub` from `BoundedTransformLift` and got exactly the
failure the docstring predicts. The wrapper family had `add`, `mul`, `smul`,
`congr`, `zero`, `one` — and no `sub`. The fix is to add the missing wrapper
where the instance lives, not to fight the instance where it does not.

**Third instance this arc of the repository already knowing something I then
learned the hard way** — and the first where the knowledge had a perfectly good
address (a docstring, in the file I was importing) and I simply did not read it.

### Composition, not cost, was the performance wall

The three pieces of the estimate each compile **well inside** the default
heartbeat budget. Assembled into one `calc`, the elaborator diverged at `whnf`.

The diagnostic that mattered: I raised `maxHeartbeats` to **four times** the
default and it still diverged. That is what distinguishes a pathology from an
expense — a merely expensive proof gets through at 4×. Then bisection: step 1
(the difference identity) compiles alone, step 2 (rewrite into the isometry)
compiles alone, step 3 (the integral comparison) compiles alone, and only the
`calc` chaining them diverges.

Stating them as named lemmas and composing with `.trans` costs nothing and
removes it. **Raising `maxHeartbeats` would have hidden a wall rather than
removed one**, and shipped a file that recompiles slowly forever.

## What we advanced but didn't complete

**The converse.** Remaining: `monotone + bounded ⇒ convergent` in `ℝ` (so the
estimate's right-hand side tends to `0`), the limit vector, and its
identification via `sqrt_mul_truncGram_eq_one`.

**Supersession remains NOT claimed.** Seventh consecutive session.

**The legacy `pushforwardPVM` is still wrong, fifteen sessions running.**

## What worked

- **The 4× heartbeat test as a diagnostic rather than a fix.** Raising the budget to see *whether* it helps is different from raising it to make the error go away. It answered "pathology or expense?" in one build and then I put it back.
- **Bisecting into three separate `example`s.** Each piece compiled; the composition did not. That located the problem precisely enough to fix it structurally rather than by tuning.
- **Adding the missing wrapper where the instance lives.** The alternative — importing more, or `set_option` gymnastics in the downstream file — would have fought an architecture the repository had deliberately chosen and documented.
- **Generalising the isometry rather than proving a second one.** `norm_cfcApply_sq` at an arbitrary continuous symbol subsumes s758's `norm_cfcApply_truncGram_sq` and is what the difference symbol needed. The plan-recheck caught that before I wrote a bespoke version.
- **`prune-stale-oleans.py --prune` in the same command, fifth session running.**

## Proof patterns discovered

- **1. RAISE THE HEARTBEAT BUDGET TO DIAGNOSE, NOT TO FIX.** A proof that fails at 1× and succeeds at 4× is expensive; a proof that fails at both is pathological, and the pathology has a structural cause worth finding. Shipping the 4× version conflates the two and leaves a slow file behind. The test costs one build.
- **2. PIECES THAT COMPILE SEPARATELY AND DIVERGE TOGETHER MEAN THE `calc` IS THE PROBLEM, NOT THE MATHEMATICS.** Naming each step as a lemma and composing with `.trans` or `.le.trans` gives the elaborator already-elaborated terms instead of re-deriving the shared context at every step. Cheap, and it makes the steps reusable.
- **3. WHEN A FILE DOCUMENTS AN ARCHITECTURAL CONSTRAINT, THE MISSING PIECE GOES WHERE THE CONSTRAINT LIVES.** The `cfcApply_*` wrappers exist because the CFC instance resolves only in `PVMBridge`. A downstream file that needs `sub` should add `cfcApply_sub` upstream, not work around the instance locally. The wrapper family being incomplete is a gap in a deliberate design, not an invitation to bypass it.
- **4. GENERALISE AN EXISTING LEMMA BEFORE PROVING ITS SIBLING.** `norm_cfcApply_truncGram_sq` (s758) and the difference version differ only in the symbol. One general statement replaces both and is what a later step will want anyway.

## Difficulty calibration

- `PVMBridge.cfcApply_sub`: rated trivial, actually trivial — two lines, following the existing wrapper pattern exactly.
- `norm_cfcApply_sq`: rated easy, actually easy — s758's proof with `truncGram n` replaced by a variable symbol.
- The Cauchy estimate as a single `calc`: rated easy, actually **failed** — a `whnf` divergence that survived 4× heartbeats.
- The Cauchy estimate as four named lemmas: rated unknown, actually easy — every piece compiled first try once separated.

s760's shape prediction held for the mathematics and said nothing about the
elaboration wall, which is fair: nothing in the plan could have anticipated it.
The plan-recheck habit found one simplification (generalise the isometry) and
correctly reported no larger one.

## Literature

- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)
- **In-repo**, `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` — the `cfcApply_*` wrapper family and, in `cfcApply_smul`'s docstring, the instance-resolution constraint that explains why it exists. Prior in-house documentation is literature in a repository this size, and this session is the argument for reading it.
- **Mathlib**, `cfc_sub`, `ContinuousLinearMap.sub_apply`, `Integrable.mono'`, `integral_mono`, `integral_sub` — five names, all grepped, zero misses.

## Formalization insights

**1. A `calc` chain re-elaborates its shared context at every step.** Four
occurrences of `RMKSpectral.diagMeasure (boundedTransform T hsa) x` in one
`calc` is four elaborations of a term whose head is a structure projection off
a `noncomputable def`. Named lemmas hand the elaborator finished terms.

**2. `set B := boundedTransform T hsa` helps inside a proof and can hurt in a
statement-heavy one.** Removing it did not fix this divergence, but it is worth
knowing the binding is not free: the `set μ := diagMeasure B x` variant made
things strictly worse and was the first thing I removed.

**3. The instance-resolution constraint is real and is why the wrapper family
exists.** `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H) IsSelfAdjoint` resolves
in `PVMBridge` because the `CStarAlgebra` instance is declared there. Any
downstream file wanting a new `cfc` fact needs a new wrapper upstream. Worth
having in mind before reaching for a Mathlib `cfc_*` lemma anywhere in
`SpectralTheory/`.

## In plain language

Today's mathematics was small: a bound saying the approximating vectors stop
moving, so they must be converging on something.

The interesting part was a failure that looked like the proof being too big and
was not. Assembled as one long chain of reasoning, the proof checker went into
a loop. The natural response is to give it more time — and it is the wrong one,
because a proof that is merely slow finishes when given four times as long, and
this one did not. That test, one run, says the problem is structural rather
than a matter of patience.

Splitting the chain into four named steps and referring to them by name fixed
it completely, and each step is now reusable. Giving the checker more time
would have left a file that recompiles slowly forever and a wall still standing
behind it.

There was also a small embarrassment worth recording. The file I was importing
contains a note explaining exactly which tools a downstream file may use and
why. I reached past it for the raw tool, got exactly the error the note
predicts, and only then read the note.

*Confidence: 93.* The slow-versus-looping distinction is exactly what the
diagnostic tests. Where it slightly overstates: "went into a loop" — the
elaborator was making progress, just on a term expansion that does not
terminate within any practical budget.

## How this connects to the mass gap

Unchanged: the converse makes the Hamiltonian's domain and the finite-energy
states the same set, and mass-gap statements quantify over one of the two.
Today supplied the estimate that makes the approximating sequence converge; it
did not produce the limit.

## Sorry status changes

None. Open 8, done 682. Charter build-queue construction; the Stage-2 arc has
been sorry-neutral by design throughout.

6 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. One elaboration divergence, diagnosed and fixed structurally rather than by raising the budget.
- **s760 carry-forward item 4 executed:** one simplification found (generalise the isometry), no larger one.
- **Scope honesty:** supersession explicitly NOT claimed, seventh consecutive session.
- **`pexp-755-01` honoured:** scratch deleted with `--prune` in the same command, fifth session running.
- **`pexp-756-01` holding:** the loop has now survived five waiter kills that were previously fatal.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone.
- **Autonomy:** no level-3 or level-4 actions. `PVMBridge.cfcApply_sub` is a lemma added to an existing file — level 1.
- **Emissions:** 3 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — five, unchanged.**

## What should happen next

1. **`monotone + bounded ⇒ convergent`, then Cauchy in `H`.** `tendsto_atTop_ciSup` on `n ↦ ∫ fₙ² dμ` (monotone by `integral_truncGram_sq_mono`, bounded by `integral_truncGram_sq_le`) gives convergence; the estimate then makes `(fₙ(B)x)` Cauchy via `Metric.cauchySeq_iff` or `cauchySeq_of_le_tendsto_0`. *Derived* — every ingredient is proved. Shape-only.

2. **Then the limit and its identification.** *Derived*.

3. **Then the `↔`, and only then supersession**, with the `assert_uses_axiom_matching` control pair. *Checked*.

4. **Consider a `cfcApply_*` wrapper-family audit.** `sub` was missing; `div`, `pow`, `abs` and `neg` may be too, and each will be discovered the same expensive way. *Assumed* — a grep of Mathlib's `cfc_*` family against `PVMBridge`'s wrappers is cheap and would front-load the gaps.

5. **Mischa — five open items**, all decisions rather than work.

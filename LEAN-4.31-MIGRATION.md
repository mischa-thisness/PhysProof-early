# Lean v4.30.0-rc1 → v4.31.0 migration notes

Status: **in progress.** `Proj.lean` and `LogExp.lean` now green too.
PhysProof is unaffected — it pins fork rev `c5b7505` (the 4.30 state) and still
builds green on v4.30.0-rc1.

## The dominant cause

Lean 4.31 made definitional-equality checking properly respect transparency.
This is **not** name churn. It changes *when `simpa`, `convert`, and `rfl`
succeed*, so each break needs individual reasoning about why two defeq terms
stopped being interchangeable.

## Reusable fix patterns

| Symptom | Cause | Fix |
|---|---|---|
| `simpa … using h` → "Type mismatch: After simplification" | `simpa` now closes at *reducible* transparency | `simpa … using! h` |
| `convert X; tac` → unsolved `case e'_N` / instance equality | `convert` now emits congruence goals for instances and coercions that defeq-at-reducible used to absorb | `convert X <;> first \| rfl \| tac` |
| `rfl` fails on an instance goal (e.g. `Real.instPreorder = …toPreorder`) | same | add an explicit `· rfl` bullet, or `case e'_N => rfl` |
| "has already been declared" | Mathlib upstreamed the lemma | delete the local duplicate |
| `rw [iInf, iSup]` fails | equation theorems no longer usable | `rw [← sInf_range, ← sSup_range]` |
| unqualified `mul_smul` / `smul_mul` / `mul_apply` resolve wrongly | name resolution changed | qualify: `Matrix.smul_mul`, `Module.End.mul_apply` |
| `(deterministic) timeout at whnf` | costlier defeq | `set_option maxHeartbeats N in` (place it **before** the docstring, not between docstring and declaration) |

## Renames encountered

- `Mathlib.Analysis.Matrix` — **deleted**, not merely deprecated → `Mathlib.Analysis.Matrix.Normed`
  (this one deletion cascaded into 29 "bad import" failures)
- `DFunLike.coe_injective'` → `coe_injective` (field renamed; old name survives only as a deprecated alias)
- `LinearOrderedCommMonoidWithZero.zero_le` → `isBot_zero` (now `IsBotZeroClass`)
- `Set.mem_diff` → `Set.mem_sdiff`; `Finset.sum_eq_add_sum_diff_singleton_of_mem` → `…_sdiff_…`
- `*_finset_sum` → `*_finsetSum` family (`AddSubgroup.val_`, `Polynomial.eval_`,
  `continuous_`, `MeasureTheory.integrable_`, `intervalIntegral.integral_`)
- `Real.finset_prod_rpow` → `Real.finsetProd_rpow`
- namespace `unitary` → `Unitary` (e.g. `Unitary.star_mul_self_of_mem`)
- `Matrix.IsHermitian.spectral_theorem` restated via `Unitary.conjStarAlgAut`
  (`conjStarAlgAut_apply` is a `@[simp]` `rfl` lemma)
- `@[gcongr]` lemmas that lack an `f ~ g` hypothesis must now be `@[gcongr only]`

## The hardest single site — `CFC.lean:858` (now fixed)

`typeclass instance problem is stuck: TopologicalSpace ?m` inside
`convert this.comp (show ContinuousWithinAt (fun p => (x₀, p)) T …) ?_ using 1`.

Annotating `p : ℝ` did **not** help. Annotating `x₀ : X` did **not** help. The
undetermined type was deeper inside `ContinuousWithinAt.comp`, reached only by
taking the `show …  from ?_` / `?_` placeholders out of the term entirely and
binding them as typed hypotheses first:

```lean
have hinner : ContinuousWithinAt (fun (p : ℝ) => ((x₀ : X), p)) T ((A x₀).H.eigenvalues i) :=
  ContinuousWithinAt.prodMk continuousWithinAt_const continuousWithinAt_id
have hmaps : Set.MapsTo (fun (p : ℝ) => ((x₀ : X), p)) T (S ×ˢ T) :=
  fun x hx => ⟨hx₀, hx⟩
convert this.comp hinner hmaps using 1 <;> rfl
```

**Generalisable lesson:** when 4.31 reports a stuck instance inside a `convert`
whose arguments are `?_` placeholders, adding type ascriptions *inside* the term
often will not reach the metavariable. Lift each placeholder into a `have` with a
fully written type. That both fixes the elaboration order and documents the proof.

`inner_eq_doubly_stochastic_sum` in `HermitianMat/Inner.lean` now needs
`maxHeartbeats 4000000` (was under the default 200000). Worth revisiting whether
the proof can be made cheaper rather than just given more budget.

## Untouched by design

`ForMathlib/ResourceTheory/SteinsLemma.lean` carries pre-existing uncommitted WIP
from the *previous* (4.30) upgrade — one sorry closed, two annotated with notes
about 4.30's `ring_nf` change. It is outside PhysProof's import closure and was
left exactly as found.

## The second-hardest site — `Proj.lean:108` (now fixed)

`simp +decide [Matrix.sum_apply, mul_comm]` reported "made no progress", with
4.31's note that the target is not type-correct at `instances` transparency.
The printed goal was trivial (`Matrix.sum_apply`, then `mul_comm` under a sum),
but doing those two steps explicitly failed too: the `rw` landed on a *different*
goal than the one printed.

The cause was **positional dispatch**. The preceding line is
`convert … using 1 <;> simp […]`, which fans over every goal the `convert`
produces; whatever survived was then met by a bare positional `simp`. Under 4.31
the `convert` produces a different number/order of goals than it used to, so the
positional tactic addressed the wrong one. Fix — dispatch per goal:

```lean
all_goals
  first
    | rfl
    | simp +decide [ Matrix.sum_apply, mul_comm ]
    | (rw [Matrix.sum_apply]; exact Finset.sum_congr rfl fun _ _ => mul_comm _ _)
    | (simp only [Matrix.sum_apply]; exact Finset.sum_congr rfl fun _ _ => mul_comm _ _)
```

**Generalisable lesson (the single most useful one here):** when a proof breaks
*after* a `convert`, suspect that the goal count or order changed, not that the
mathematics changed. A tactic that "makes no progress" or rewrites the wrong
term is usually addressing a goal that is no longer in that position. Replacing
positional tactics with `all_goals first | …` or named `case … =>` fixes a large
fraction of 4.31 breakage — and is more robust than the original either way.

## The single most useful lesson: positional tactics

By far the most common cause of breakage after the transparency change was not
the mathematics — it was **goal count and order changing after `convert`**.
A proof written as

```lean
convert foo using 1
tac_for_goal_1
tac_for_goal_2
```

breaks when `convert` starts producing an extra congruence goal, because every
subsequent positional tactic now addresses the wrong goal. The symptoms are
misleading: you get "simp made no progress", or a `rw` that reports it cannot
find a pattern that is plainly visible in the goal you were shown — because the
tactic is looking at a *different* goal.

The fix that works nearly every time, and is more robust than the original:

```lean
convert foo using 1
all_goals
  first
    | rfl
    | tac_for_goal_1
    | tac_for_goal_2
```

or name goals explicitly with `case e'_N =>` / `case convert_N =>`.

**And when `convert` exposes a metavariable as its own goal** (e.g. `case
convert_1` whose target is `Matrix d d 𝕜`, not a Prop), stop using `convert`:
state the missing argument as an explicit `have` and apply the lemma directly.
That is what `LogExp.lean`'s `add_posSemidef` site needed.

## Remaining work — `ForMathlib/HermitianMat/Schatten.lean` (2 errors)

This is the **only** file in PhysProof's import closure that is not green.

**`Schatten.lean:34`** — `schattenNorm_hermitian_pow` is a chain of five
consecutive `convert`s. `unfold HermitianMat.trace` fails because the goal
contains `?e'_2.convert_2`, i.e. an earlier `convert` in the chain left a
metavariable. Not yet attacked; the chain probably wants rewriting as explicit
`have`s (same medicine as `LogExp`'s `add_posSemidef` site).

**`Schatten.lean:214`** — a positional `rw [Finset.sum_comm]` that now lands on
an instance-equality goal (`Real.instLE = Real.instPreorder.toLE ↔ …`) emitted
by the preceding `simp`. Note that the *first* half of this site is already
fixed: the original `simp [← Finset.mul_sum, ← Finset.sum_comm]` rewrote
`sum_comm` right-to-left, which left the second `Finset` undetermined — it
surfaced as a bare `⊢ Finset d` goal and wedged `AddCommMonoid ?m` two lines
later. Splitting that into `simp [← Finset.mul_sum]` then a directed
`rw [Finset.sum_comm]` took the file from 5 errors to 2.

Things tried on 214 that made it **worse** (3 errors instead of 2), recorded so
they are not retried: `all_goals try rw [Finset.sum_comm]`;
`all_goals first | rfl | rw [Finset.sum_comm]`;
`all_goals first | rw [Finset.sum_comm] | rfl`. Each either skips the rewrite
where it is needed or closes a goal that needed it. **Next:** identify the
instance goal by name (`case … => rfl`) and leave the real goal to the rewrite.

**Caveat on a masking construct:** the `schattenNorm_trace_as_eigenvalue_sum`
site around line 137 currently ends with `... <;> first | rfl | skip`. The
`skip` is a no-op alternative; it is only safe because the enclosing block
would report unsolved goals if it fired. Worth replacing with something
positive before this is called done.

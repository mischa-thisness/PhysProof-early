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
It started at 5 errors; three are fixed.

### `Schatten.lean:34` — `schattenNorm_hermitian_pow` (**FIXED**)

Was a chain of five consecutive `convert`s whose `congr_arg _` metavariables
4.31 no longer resolves. Rewriting it as the actual argument took ~20 minutes
once the definitions were read rather than pattern-matched:

```lean
unfold schattenNorm
congr 1
rw [← Matrix.IsHermitian.cfc_eq]
have hmat : A.mat.conjTranspose * A.mat.conjTranspose.conjTranspose = (A ^ (2 : ℕ)).mat := by
  rw [HermitianMat.mat_pow, sq]
  rw [A.H, A.H]          -- two occurrences: the outer ᴴ and the one nested inside it
rw [hmat, ← HermitianMat.mat_cfc, HermitianMat.cfc_sq_rpow_eq_cfc_rpow A hA p hp,
  ← HermitianMat.trace_eq_re_trace]
rfl                       -- `A ^ p` is definitionally `A.cfc (Real.rpow · p)`
```

The four facts it needed, all of which are `rfl` or one-liners once located:
`Matrix.IsHermitian.cfc_eq : cfc f A = hA.cfc f` (Mathlib),
`HermitianMat.mat_pow : (A ^ n).mat = A.mat ^ n`,
`HermitianMat.mat_cfc : (A.cfc f).mat = cfc f A.mat`,
`HermitianMat.trace_eq_re_trace : A.trace = RCLike.re A.mat.trace`.

**Lesson:** the convert chain was never doing anything subtle — it was hiding a
four-step rewrite behind metavariable guessing. Writing the steps out is shorter,
faster to compile, and says what the proof means.

### `Schatten.lean:~226` — the last error in the fork (**fully diagnosed**)

`HermitianMat.trace_young`. The 4.30 script steers the tail positionally; 4.31
changes what the leading `convert`s produce. `trace_state` gives the real
picture, which is worth having written down:

**After the two leading `convert`s there are FIVE goals, two of which are bare
metavariables:**

| goal | target |
|---|---|
| *(untagged)* | `⟪A, B⟫_ℝ = ∑ x, λ x * ∑ i, μ i * ‖C x i‖ ^ 2` |
| `case e'_3` | same shape |
| `case e'_4` | `(A ^ p).trace / p + (B ^ q).trace / q = ∑ i ∑ j (λ i ^ p / p + μ j ^ q / q) * ‖C i j‖ ^ 2` |
| `case convert_1` | `Finset d` — the outer index set |
| `case convert_2` | `d → Finset d` — the inner index set |

**Landed:** the two metavariable goals are now supplied explicitly
(`case convert_1 => exact Finset.univ`, `case convert_2 => exact fun _ => Finset.univ`).
4.30 unified them silently. This is the same class of defect as the reversed
`sum_comm` rewrite — 4.31 stops guessing index sets.

**Verified to work but not landed** (it needs the `e'_4` block replaced in the
same edit, so the file would be temporarily worse):

```lean
case e'_3 =>
  refine (HermitianMat.inner_eq_doubly_stochastic_sum A B).trans ?_
  simp only [Finset.mul_sum, mul_assoc]
-- and the identical two lines for the untagged goal
```

That closes **both** `⟪A, B⟫` goals. Confirmed by build: with those in place the
only errors left are inside `e'_4`.

**What `e'_4` needs.** `congr! 2` no longer splits it — at depths 1, 2, 3, 4 and 5
it yields exactly one goal, so the 4.30 script's two bullets are simply wrong now.
The goal is an honest identity that should be proved directly:

    (A^p).trace/p + (B^q).trace/q = ∑ i ∑ j (λᵢ^p/p + μⱼ^q/q) ‖C i j‖²

Expand the RHS with `add_mul` + `Finset.sum_add_distrib`, then use that `C` is
unitary so its squared-norm row and column sums are 1:

- `HermitianMat.trace_rpow_eq_sum (A) (p) : (A ^ p).trace = ∑ i, A.H.eigenvalues i ^ p`
- `Matrix.unitary_row_sum_norm_sq (C) (hC : C * Cᴴ = 1) (i)` — row sums
- `Matrix.unitary_col_sum_norm_sq (C) (hC : Cᴴ * C = 1) (j)` — column sums

i.e. `∑ᵢ∑ⱼ (λᵢ^p/p)‖Cᵢⱼ‖² = ∑ᵢ (λᵢ^p/p) · 1` and symmetrically for the `μ` half
(that one wants `Finset.sum_comm` first — the *one* place in this proof where a
commutation genuinely is wanted).

Approaches ruled out on the `⟪A,B⟫` goal, recorded so they are not retried:
`simp only [Finset.mul_sum, mul_assoc]` alone; `rw [inner_eq_doubly_stochastic_sum]`
(does not fire — the lemma opens with `let C := …`); deleting the line;
pinning `sum_comm`'s Finsets *and* codomain (`(β := ℝ) (s := univ) (t := univ)`) —
the stuck `AddCommMonoid ?m` survives, proving that metavariable comes from the
`convert` chain, not from `sum_comm`.

### Cleanup done

The `schattenNorm_trace_as_eigenvalue_sum` site (~line 139) briefly ended
`… <;> first | rfl | skip`. The `skip` was dead — removing it changes nothing,
so `rfl` was closing that goal all along. It now reads `<;> rfl`. Worth the
check: a `| skip` alternative is exactly the shape that can silently hide an
unproved goal, and it should never be left in on the assumption that it is
harmless.

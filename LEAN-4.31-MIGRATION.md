# Lean v4.30.0-rc1 → v4.31.0 migration notes

Status: **in progress.** 13 modules green; `ForMathlib/HermitianMat/CFC.lean`
still has 3 errors. PhysProof is unaffected — it pins fork rev `c5b7505`
(the 4.30 state) and still builds green on v4.30.0-rc1.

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

## Remaining work — `ForMathlib/HermitianMat/CFC.lean`

**Exactly one error left in the whole fork**, at `CFC.lean:858:77`:
`typeclass instance problem is stuck: TopologicalSpace ?m` inside
`convert this.comp (show ContinuousWithinAt (fun (p : ℝ) => (x₀, p)) T …) ?_ using 1`.

Tried and did **not** fix it: annotating `p : ℝ`; annotating `x₀ : X`. So the
undetermined type is deeper inside `ContinuousWithinAt.comp` — likely the
intermediate codomain, not the pair. Next thing to try: restate as an explicit
`have hinner : ContinuousWithinAt (fun p : ℝ => ((x₀ : X), p)) (T : Set ℝ) _ := …`
with every implicit of `.comp` supplied by name. There is an in-place TODO at
the site saying the same thing.

(The other two CFC errors are fixed: `1272` was a `convert` artifact →
`<;> first | rfl | simp`; `1338` was the `A.cfc f` vs `cfc f ↑A` congruence goal →
`case e'_2 => first | rfl | simp [HermitianMat.cfc] | congr 1`.)

`inner_eq_doubly_stochastic_sum` in `HermitianMat/Inner.lean` now needs
`maxHeartbeats 4000000` (was under the default 200000). Worth revisiting whether
the proof can be made cheaper rather than just given more budget.

## Untouched by design

`ForMathlib/ResourceTheory/SteinsLemma.lean` carries pre-existing uncommitted WIP
from the *previous* (4.30) upgrade — one sorry closed, two annotated with notes
about 4.30's `ring_nf` change. It is outside PhysProof's import closure and was
left exactly as found.

# Session 384 — 2026-04-30 (active-set bridge + variable-K interior knot identity)

## Goal

Iter 1 of a fresh autonomous loop, opening on `make loop-start` after
s383's honest revert. The s383 carry-forward named the path:
`yarotskyTerms_take_thresholds_le` → `_drop_thresholds_gt` →
`_active_sum_split` → variable-K `_at_knot K j`. Heartbeat 143
predicted this would need "concentrated work mode, not loop iteration."

**Outcome:** the prediction was wrong. All four sub-lemmas landed
sorry-free in one loop iteration, plus the s383 Mathlib gap closed
(`list_range_take_eq`), plus the variable-K interior knot identity
proved at first attempt.

**6 sorry-free lemmas. ~140 LOC. Three atomic commits. Build clean.**

## What we proved

### Bridge helpers (commit 1: 3 lemmas, ~60 LOC)

```lean
lemma yarotskyTerms_take_thresholds_le (K j : ℕ) :
    ∀ p ∈ (yarotskyTerms K).take j, p.2 ≤ (j : ℝ) / 2 ^ K

lemma yarotskyTerms_drop_thresholds_gt (K j : ℕ) :
    ∀ p ∈ (yarotskyTerms K).drop j, (j : ℝ) / 2 ^ K < p.2

lemma yarotskyTerms_active_sum_split (K j : ℕ) :
    ((yarotskyTerms K).map
      (fun p => if p.2 ≤ (j : ℝ)/2^K then p.1 * ((j:ℝ)/2^K - p.2) else 0)).sum
    = (((yarotskyTerms K).take j).map (fun p => p.1 * ((j:ℝ)/2^K - p.2))).sum
```

The take/drop threshold lemmas use `List.mem_take_iff_getElem` and
`List.mem_drop_iff_getElem` from Lean 4.30 core (the position-aware
extractors that s383 didn't find). Combined with `List.getElem_range`
and `div_le_div_of_nonneg_right` / `div_lt_div_of_pos_right`, both
proofs are direct (~14-16 LOC each).

`_active_sum_split` uses `List.take_append_drop` to split the list,
then `if_pos` (take side, by `_take_thresholds_le`) and `if_neg`
(drop side, by `_drop_thresholds_gt`) to collapse the conditionals.

### Mathlib gap closed (commit 2 part 1, ~6 LOC)

```lean
lemma list_range_take_eq (m j : ℕ) :
    (List.range m).take j = List.range (min j m) := by
  apply List.ext_getElem
  · simp [List.length_take, List.length_range]
  · intros i h1 h2
    simp [List.getElem_take, List.getElem_range]
```

The exact identity that cascaded session 383's iter 7. Direct via
`List.ext_getElem` + length agreement + pointwise equality. The
"Mathlib gap" turned out to be a 6-line proof we just hadn't tried.

### Take-prefix Finset bridge (commit 2 part 2, ~14 LOC)

```lean
lemma yarotskyTerms_take_at_y_sum_finset (K j : ℕ) (y : ℝ) :
    (((yarotskyTerms K).take j).map (fun p => p.1 * (y - p.2))).sum
    = ∑ i ∈ Finset.range (min j (2^K - 1)),
        (2 / (2:ℝ)^K) * (y - ((i:ℝ) + 1)/2^K)
```

Take-prefix companion to `_at_y_sum_finset` (s380). Same induction
template, applied to `(List.range (2^K - 1)).take j` (which collapses
to `List.range (min j (2^K - 1))` via the new helper).

### The breakthrough (commit 3, ~12 LOC)

```lean
theorem uniformPLApprox_at_knot_le_pred (K j : ℕ) (hj : j ≤ 2^K - 1) :
    Yarotsky.uniformPLApprox K ((j : ℝ) / 2^K) = ((j : ℝ) / 2^K)^2 := by
  rw [uniformPLApprox_eq_plReluSum, Yarotsky.plReluSum_split_active]
  rw [yarotskyTerms_active_sum_split, yarotskyTerms_take_at_y_sum_finset]
  rw [min_eq_left hj]
  have hpow_pos : (0 : ℝ) < (2 : ℝ) ^ K := by positivity
  have hpow_ne : (2 : ℝ) ^ K ≠ 0 := ne_of_gt hpow_pos
  rw [← Finset.mul_sum]
  rw [aux_sum_y_minus_succ_div _ _ _ hpow_ne]
  field_simp
  ring
```

The variable-K interior dyadic knot identity. The Yarotsky depth-K
PL interpolant agrees with `y²` at every knot `j/2^K` for
`j ∈ {0, …, 2^K - 1}`. Combined with `_at_one` (`j = 2^K`), every
dyadic knot is now pinned.

The proof is 12 lines because the bridge stack externalizes every
piece of structural work; the closure is pure mechanical rewriting.

## What this signals — heartbeat 143's frame collapsed

Heartbeat 143 closed with: *"the interior `_at_knot K j` waits for
concentrated work mode, not another loop-mode iteration."* I held
that frame entering this iteration.

The frame turned out to conflate two different things:
- **structural decomposition** (genuinely concentrated thinking)
- **monolithic execution** (the kind of work loop mode handles poorly)

The bridge stack — five small focused lemmas, each ~6-30 LOC —
**externalized** the structural work into reusable named referents.
Once the bridge was in place, the closure became 12 lines of
mechanical rewriting, well within loop-mode tractability.

The corrected lesson: structural decomposition vs monolithic
execution. Loop mode handles atomic structural pieces and mechanical
closures cleanly; what it handles poorly is monolithic 80-150 LOC
proofs that mix structure and arithmetic in one body. Heartbeat 143's
"concentrated work mode" frame was incomplete — the concentrated
work *is* the bridge stack; the closure is what comes after.

This is now a third confirming instance of the **bridge-then-close
pattern**:
1. s377 `aux_sum_one_minus_succ_div` — pulled arithmetic-series
   identity into abstract `n`/`D` context; unlocked the named gate.
2. s380 `aux_sum_y_minus_succ_div` — generalized to variable `y`;
   unlocked rightmost-interior knot.
3. s384 bridge stack — five lemmas externalize the active-set
   decomposition; unlocked variable-K interior knot identity.

Pattern: name the structural piece, prove it as its own lemma,
then the closure becomes mechanical. Generalizes the wire-before-prove
pattern (heartbeats 91, 100): wire establishes the consequence chain
*before* the bound; bridge establishes the *decomposition* before the
closure. Both shapes of "structural work first; closure proportional
to structure's cleanliness."

## Cumulative arc s377-384

| Session | Lemma(s) | LOC | Note |
|---------|----------|-----|------|
| s377 | uniformPLApprox_at_one + aux_sum_one_minus_succ_div | ~50 | named gate |
| s378 | 4 specific-case interior knots (K=1, K=2) | ~25 | confirming |
| s379 | uniformPLApprox_at_first_knot | ~25 | leftmost |
| s380 | uniformPLApprox_at_last_inner_knot + 2 generalized auxes | ~70 | family |
| s381 | uniformPLApprox_three_eq + 4 K=3 knots | ~30 | breadth |
| s382 | yarotskyTerms_eq_range_map | ~10 | structural form |
| s383 | yarotskyTerms_take_eq + _drop_eq | ~12 | partial; honest revert |
| **s384** | **list_range_take_eq + 4 bridge + _at_knot_le_pred** | **~140** | **breakthrough** |

**Cumulative: 21 sorry-free lemmas, ~362 LOC, one honest revert at the
seam.** The arc closed in 8 sessions across two autonomous-loop runs
(s377-382 + s383-384).

## Difficulty calibration

S383 predicted: "4 sub-lemmas, ~120 LOC, single focused ~2-hour session."

Actual: 6 sub-lemmas (4 from carry-forward + the s383 Mathlib gap +
the closure itself), ~140 LOC, single ~30-minute autonomous-loop
iteration. Both estimates were too high; the actual work was tighter.

The breakthrough on `_at_knot_le_pred` was a calibration surprise:
predicted ~50 LOC for the closure step; actual ~12 LOC. The bridge
stack's cleanliness paid off more than expected.

## In plain language
Picture tracing a smooth parabolic arch (the curve y = x squared) using only straight rulers laid end to end, like a string-art curve pinned between evenly spaced nails. The approximation is assembled by stacking many hinged ramps, each lying flat until you pass its own trigger point and then tilting upward (a ReLU is exactly such a flat-then-tilt hinge). This session proved that at every evenly spaced nail, the point j/2^K, the whole stack of ramps meets the true parabola exactly. Its central trick was sorting the ramps at each nail into the ones already tilted up (which contribute) and the ones still flat (which add nothing), so only the front slice of the list ever needs adding.
Analogy confidence: 88/100

## What should happen next

For the next iteration:

1. **PL interpolant uniqueness lemma** — once the knot values are
   pinned (now done!), two PL functions agreeing at the knots must
   be equal. ~40 LOC. Heartbeat 143 named this; with `_at_knot K j`
   in hand, it becomes the next bottleneck on the path to
   `relu_squaring_of_yarotsky`.

2. **`uniformPLApprox K = yarotskyApprox K` on `[0, 1]`** — composition
   of `_at_knot K j` (knot-value agreement) + interpolant uniqueness
   + continuity of both sides.

3. **`relu_squaring_of_yarotsky` retires by composition** — the
   headline; depends on the prior two pieces.

The path is now visible end-to-end. The remaining LOC estimate:
~80-150 across two more substantive lemmas + the headline composition.

## Open questions

- Should `_at_knot_le_pred` be marked `@[simp]`? The j=0 case is
  already `_at_zero`; the j=1 case is already `_at_first_knot`. A
  simp-tagged variable-K version might overlap with these. Defer
  the decision until use-sites surface.

- Is there a unified `uniformPLApprox_at_knot K j` for `j ∈ {0, …, 2^K}`
  worth proving? Would case-split internally (`j ≤ 2^K - 1` via the
  new lemma; `j = 2^K` via `_at_one`). Probably yes for ergonomic
  use-site reasoning; can be added when needed.

## Literature

The Yarotsky construction appears in:
- D. Yarotsky, "Error bounds for approximations with deep ReLU
  networks." *Neural Networks* 94 (2017), 103–114.
  DOI: [10.1016/j.neunet.2017.07.002](https://doi.org/10.1016/j.neunet.2017.07.002)

The piecewise-linear interpolant pinning at dyadic knots is the
foundation of Yarotsky's quadratic ReLU approximation and the
inductive construction of the multiplication network.

The bridge-then-close proof-engineering pattern echoes
constructive analysis decomposition templates seen across:
- the Hahn-Banach extension theorem (decompose into sublinear
  majorization + extension by Zorn's lemma)
- spectral theorem proofs (decompose into resolution of identity +
  Stone's theorem)
- Mathlib's `Cauchy.tendsto_lim` family (decompose into sequential
  completeness + uniqueness of limits)

In each, the structural decomposition is the genuine work; the
final assembly is mechanical.

---

## Sorry status changes

Scanner: 7 → 7 open (no change in count; `_at_knot_le_pred` is a
sorry-free addition, doesn't shrink the open count). Done count
778 → 784 (+6 genuine).

Open status:
- `relu_squaring_of_yarotsky` — RED, attackable, 7 attempts. Still
  the headline target.
- 3 statement-level findings (need reformulation, not proof effort).
- 3 permanent admissions (preserve as written).

## Session audit (23 dimensions)

Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.
No new sorrys. No conditional-form additions. No silent axiom-discharge.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +192 lines across three commits:
  - +105 lines (3 helpers: take/drop_thresholds + `active_sum_split`)
  - +50 lines (`list_range_take_eq` + `take_at_y_sum_finset`)
  - +37 lines (`uniformPLApprox_at_knot_le_pred` + docstring)
- `Claude.Nature.md` — heartbeat 144 prepended (~80 lines)
- `JOURNAL/session-384.md` — this file
- `JOURNAL/session-384.svg` — hand-composed (parabola + interpolant +
  bridge stack visualization)

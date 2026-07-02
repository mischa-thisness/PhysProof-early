# Session 382 — 2026-04-30 (Path A iter 16: structural decoupling of yarotskyTerms)

## Goal

Iter 16. After 5 iterations of boundary infrastructure (s377-381), this
iteration steps back from variable-K knot identities and adds a clean
structural form for `yarotskyTerms K`. The do-block desugaring used in
the original definition obscures the list-shape — making take/drop
reasoning brittle. Today's lemma `yarotskyTerms_eq_range_map` provides
a clean range-map representation that future active-set lemmas can use.

**Outcome:** 1 lemma, ~10 LOC, single-attempt clean.

## What we proved

```lean
lemma yarotskyTerms_eq_range_map (K : ℕ) :
    yarotskyTerms K = (List.range (2 ^ K - 1)).map (fun n : ℕ =>
        ((2 : ℝ) / 2 ^ K, ((n : ℝ) + 1) / 2 ^ K)) := by
  unfold yarotskyTerms
  rw [show ((do let a ← List.range (2 ^ K - 1); pure (↑a : ℝ)) : List ℝ)
          = (List.range (2 ^ K - 1)).flatMap (pure ∘ (Nat.cast : ℕ → ℝ))
        from rfl]
  rw [List.flatMap_pure_eq_map, List.map_map]
  rfl
```

PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2811.

## What this unlocks

After today's lemma, future take/drop reasoning can proceed via
standard `List.map` operations:

```lean
(yarotskyTerms K).take j = ((List.range (2^K - 1)).map f).take j
                         = ((List.range (2^K - 1)).take j).map f   [List.map_take]
                         = (List.range (min j (2^K - 1))).map f      [List.range_take ?]
```

This is the path to proving `yarotskyTerms_take_active` and
`yarotskyTerms_drop_inactive` cleanly — which are stepping stones
for the interior `_at_knot K j` lemma.

## What worked

The do-block desugaring chain `flatMap_pure_eq_map → map_map → rfl`
is now a stable 3-step template (used in s359, s371, s373, s380, and
today). The structural shape of `yarotskyTerms` is fully transparent
once these three rewrites fire.

## What didn't

Nothing this iteration. Single attempt clean.

## Difficulty calibration

Predicted ~7 LOC, actual ~10 LOC. Within range.

## Proof patterns confirmed

**Do-block to range-map decoupling** (5+ instances now): when a
definition uses `do let a ← l; pure (f a)` shape, the canonical
expansion is `l.flatMap (pure ∘ f) = l.map f`. Applying this once
upfront and storing the cleaner form as a separate lemma decouples
all downstream reasoning from the do-block syntax.

This is now a project-wide pattern — worth considering whether
`yarotskyTerms`'s definition should be *replaced* with the range-map
form to eliminate the desugaring step entirely. (Not done this
iteration to avoid refactor risk.)

## Literature

Yarotsky 2017 §3.1 — same as prior iterations.
https://doi.org/10.1016/j.neunet.2017.07.002.

## Formalization insights

What Lean made visible: do-block notation is human-readable but
algorithmically opaque. The same list expressed three different
ways:
- `do let a ← l; pure (f a)`           [most readable]
- `l.flatMap (pure ∘ f)`                [intermediate]
- `l.map f`                              [most algorithmic]

Lean's elaborator uses the first; downstream reasoning prefers the
third. The structural lemma bridges them.

What was surprising: the `rfl` in the bridge `(do let a ← l; pure (↑a))`
= `l.flatMap (pure ∘ Nat.cast)` works even though the surface syntax
differs. Lean's definitional unfolding reaches both forms.

## In plain language
Picture a tray of labeled tags produced by a wordy step-by-step procedure: "go through the numbers 0 up to 2^K minus 2, and for each one attach a coordinate label." This session proves that the identical tray of tags is exactly what you'd get from the far simpler instruction "feed those same numbers through one stamping machine." No tag is added, removed, or changed — it just certifies that the long procedural recipe and the one-line stamp-each-item recipe fill the same tray. That equivalence is what makes it easy afterward to reason about grabbing the first few tags or setting the last few aside.
Analogy confidence: 82/100

## How this connects to the mass gap

Same chain. Today's structural piece is preparatory infrastructure
for the interior-knot identity that closes the
`uniformPLApprox K = yarotskyApprox K` equivalence.

## What should happen next

Continuing the loop, options for iter 7:

1. **Use today's lemma to prove `yarotskyTerms_take_eq` or
   `yarotskyTerms_drop_eq`** — the next piece of the active-set bridge
   stack. ~15-25 LOC.

2. **Try interior `uniformPLApprox_at_knot K j` directly** — using
   today's structural form + plReluSum_split_active. ~80-150 LOC,
   risky.

3. **Pivot to PL interpolant uniqueness** — independent lemma that
   doesn't need `_at_knot`. ~40 LOC.

4. **Continue K-axis** to K=4 closed form + cases. ~30 LOC, mechanical.

### Predictions for next session

`yarotskyTerms_drop_eq K j`: EASY-MEDIUM, ~15-20 LOC. Uses today's
form + `List.map_drop` + a `List.range` drop identity (might need to
prove `(List.range n).drop j = (List.range (n-j)).map (· + j)` if
not in Mathlib).

## Open questions

After 6 iterations of incremental infrastructure, the cumulative
contribution is:
- 13 sorry-free lemmas across s377-382
- ~210 LOC
- All clean trajectory (no reverts)

The interior `_at_knot K j` is the structurally remaining piece. It
needs an active-set list-to-Finset filter bridge built on top of
today's structural form. Worth attempting now or building one more
piece of infrastructure first?

---

## Sorry status changes
Scanner: 4 attackable + 3 stuck (permanent admissions) open, 793 done
(+1 sorry-free lemma).

## Session audit (23 dimensions)
Build clean (8294 jobs). All Wave-1 checks PASS. SVG smoke-tested clean.

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  — +24 lines (yarotskyTerms_eq_range_map + docstring)

Total: 1 .lean file modified.

## Reference

- New lemma: `yarotskyTerms_eq_range_map`
  (`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2811`)
- Build verified clean

## SVG

`JOURNAL/session-382.svg` — visual showing the do-block on the left,
the clean range-map form on the right, with the 3-step reduction
chain (flatMap_pure_eq_map → map_map → rfl) annotated between. Bottom
notes the take/drop lemmas this enables.

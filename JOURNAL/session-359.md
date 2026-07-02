# Session 359 — 2026-04-29 (Step A continuation: list-of-pairs → integer-indexed knots)

## Goal

Session 358 landed Step A: `uniformPLApprox_scaled_pos_neg` rewrites
`M² · uniformPLApprox K (|x|/M)` as a `List.sum` over `yarotskyTerms K` of
ReLU pos-neg pairs. The carry-forward (s358 prediction) named the next
target as **Step A continuation**: reshape the list-sum into a
`Finset.sum (Finset.range (2^K - 1))`. The Finset shape is the input shape
needed for matrix-form re-indexing via `finProdFinEquiv` in Step B (the
`yarotskyMLP K M` matrix definitions feeding `relu_squaring_of_yarotsky`).
Estimated ~50 LOC, EASY-MEDIUM.

**Outcome:** `uniformPLApprox_scaled_pos_neg_finset` landed sorry-free in
~33 LOC. Build clean. One commit on `main`.

## What we proved

- `uniformPLApprox_scaled_pos_neg_finset (M hM K x) :
   M² · Yarotsky.uniformPLApprox K (|x|/M)
   = (1/2^K) · M · (relu x + relu (-x))
     + ∑ j ∈ Finset.range (2^K - 1),
         M · (2/2^K) ·
           (relu (x − ((j+1)/2^K)·M) + relu (−x − ((j+1)/2^K)·M))`
  (lemma, ~33 LOC).

The proof has two structural moves:

- **Do-block bridge.** `yarotskyTerms K`'s definition uses a `do` block
   `do let a ← List.range _; pure (↑a : ℝ)` to coerce `ℕ → ℝ`. Convert it
   to a clean `(List.range _).map Nat.cast` via
   `List.flatMap_pure_eq_map`, then fuse with the outer pair-builder via
   `List.map_map`. The trick: explicitly `show ... = l.flatMap (pure ∘ Nat.cast)`
   to force the `pure ∘ f` shape that `flatMap_pure_eq_map` requires. The
   simp lemma `List.flatMap_singleton` was tried and is not the right
   lemma — it handles `[x].flatMap f`, not `l.flatMap (fun x => [f x])`.

- **List-to-Finset bridge by induction.** With the list now in clean
   `(List.range n).map clean_lambda` form (where `n = 2^K - 1`), generalize
   `n` and induct. Step-for-step alignment:
   - `List.range_succ` ↔ `Finset.sum_range_succ`
   - `List.map_append` + `List.sum_append` produce
     `(prev_sum) + (last_element)`
   - `Finset.sum_range_succ` produces `(prev_sum) + (f n)`
   - `ih` closes the `prev_sum` halves.

The total proof is ~33 LOC: 12 lines for the do-block bridge (`have h_terms`)
plus 8 lines for the induction. The structural claim — *list-of-pair sum and
integer-indexed Finset sum carry the same content under a clean re-indexing* —
is exactly what a future-Claude assembling matrix indices needs.

## Why it matters

The Finset form is the **input shape** for Step B. Step B needs to define
four explicit matrices `yarotskyMLP_W₁`, `yarotskyMLP_b₁`, `yarotskyMLP_W₂`,
`yarotskyMLP_b₂` indexed by `Fin (2 · 2^K)`, then prove
`reluMLP yarotskyMLP_W₁ ... = M² · uniformPLApprox K (|x|/M)`. The `Fin (2 · 2^K)`
index splits into `Fin (2^K) × Fin 2` via `finProdFinEquiv` — knot index ×
sign — and the `Fin 2` part collapses via `Fin.sum_univ_two`. With the
Finset form on the math side, the equivalence between the two finite sums
becomes a clean `Finset.sum_equiv`-style application.

Step A (s357 math identity → s358 list form → s359 Finset form) is now
complete. Step B (matrix-form encoding) is the next multi-iteration target.

## Patterns earned

- **do-block-pure-bridge.** When a definition uses `do { a ← l; pure (f a) }`,
  the natural simp shape is `l.map f`, but the elaborator produces
  `l.flatMap (fun a => [f a])`. To collapse: `show ... = l.flatMap (pure ∘ f)
  from rfl` (this is a no-op rewrite that just renames the shape), then
  `rw [List.flatMap_pure_eq_map]`. Reusable for any monad-laws ↔ map
  collapse in noncomputable List defs.

- **List-to-Finset bridge by induction.** When the function depends on outer
  variables (here `K`), generalize ONLY the index variable (here `2^K - 1 → n`),
  keep the function body, induct on `n`. The four lemmas
  `List.range_succ` + `List.map_append` + `List.sum_append` + `Finset.sum_range_succ`
  align step-for-step. Cleaner than searching Mathlib for a one-shot
  conversion lemma (which doesn't exist by an obvious name).

## Carry-forward to next session

**Step B: matrix-form encoding** (multi-iteration, MEDIUM, ~150-300 LOC).

Define four matrices indexed by `Fin (2 · 2^K)`:
- `yarotskyMLP_W₁ K M : Matrix (Fin (2 · 2^K)) (Fin 1) ℝ` — first weight,
  alternating `±1` per knot (or `M` scaled per knot). Use
  `finProdFinEquiv : Fin (2^K) × Fin 2 ≃ Fin (2 · 2^K)` to index by
  (knot, sign) pair.
- `yarotskyMLP_b₁ K M : Fin (2 · 2^K) → ℝ` — biases; for the slope-0 pair
  (knot j=0 in some convention) bias is 0, for offset pairs bias is
  `±((j+1)/2^K) · M`.
- `yarotskyMLP_W₂ K M : Matrix (Fin 1) (Fin (2 · 2^K)) ℝ` — output weights;
  slope-0 pair gets `M / 2^K`, offset pairs get `M · (2/2^K)`.
- `yarotskyMLP_b₂ K : Fin 1 → ℝ` — output bias = 0.

Then prove
`reluMLP yarotskyMLP_W₁ yarotskyMLP_b₁ yarotskyMLP_W₂ yarotskyMLP_b₂ (fun _ => x) 0
   = M² · Yarotsky.uniformPLApprox K (|x|/M)`
by composing s359's `uniformPLApprox_scaled_pos_neg_finset` with a
`Fin (2 · 2^K) ↔ Fin 2 + Fin (2 · (2^K - 1))` decomposition of the MLP sum,
or directly via `finProdFinEquiv` re-indexing.

Risk: `Fin` index manipulation may need several intermediate helper
lemmas. The first concrete step is to define the four matrices cleanly —
they should be one commit on their own (sorry-free defs, no theorem yet),
then the equivalence proof is the next iteration.

After Step B lands, the headline `relu_squaring_of_yarotsky` retirement
is `~30 LOC` of composition: pick `K`, instantiate the encoding, apply
the s348 `_k3`-style error bound (or the variable-`K` error bound which
doesn't exist yet — that's Step C, the error-bound theorem).

## Reference

- New lemma: `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:2352`
- s358 list-form companion: `uniformPLApprox_scaled_pos_neg` (line 2295)
- s357 math identity: `plReluSum_scaled_eq_pos_neg_form` (line 2147 area)
- Headline target: `relu_squaring_of_yarotsky` (line 1973, still open)
- Mathlib lemma used: `List.flatMap_pure_eq_map` (`Mathlib/Data/List/Basic.lean:678`)
- Build verified: `lake build PhysProof.Foundations.ComputableAnalysis.NeuralApproximation`
  → 0 errors, 1 sorry (the headline `relu_squaring_of_yarotsky`, unchanged).
- Full project build: 0 errors, 8529 jobs.

## SVG

`JOURNAL/session-359.svg` — three-band composition: List view (s358) on
the left, do-block bridge in the center, Finset view (s359) on the right.
The pos-neg ReLU pairs above each knot are the hidden units that Step B
will assemble into matrix form via `Fin (2·2ᴷ) ≃ Fin (2ᴷ) × Fin 2`.

## In plain language
Picture approximating a smooth curve with a zigzag line built from many little V-shaped notches, each notch made from a matched pair of up-and-down ramps (ReLU units) planted at an evenly spaced kink point. The previous session kept these notches in a loose, unnumbered pile (a list); this session sorts the very same pile into a numbered rack — slot 0, slot 1, ..., up to slot 2^K−2, one notch per position — and proves the numbered arrangement adds up to exactly the same zigzag as the loose pile. The renumbering changes nothing about the total; it just seats each notch in a labeled slot so a later step can drop them straight into the fixed grid of a neural network's weight table.
Analogy confidence: 80/100

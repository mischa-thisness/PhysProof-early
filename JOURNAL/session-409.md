# Session 409 — 2026-05-06

## Goal

Iter-9 of the autonomous loop. After iter-8 (session 408) closed the
positive-part construction with 4 sorry-free cone properties (nonneg,
le_norm, mono, scalar_homogeneous), the natural next step on the
Folland §7.3 path was additivity:
  φ⁺(f + g) = φ⁺(f) + φ⁺(g)  for f, g ≥ 0.

Plan: split into two directions. Backward (≥) direction is direct
(h₁ + h₂ admissible for f+g). Forward (≤) direction needs the
splitting lemma `h = (h ⊓ f) + (h - h ⊓ f)`, which depends on the
`Min C(K, ℝ)` instance from `Mathlib.Topology.ContinuousMap.Ordered`.

## What we landed

Three new sorry-free lemmas in `PhysProof/Analysis/Measure/SignedRiesz.lean`:

1. **`bddPosPart_superadditive`** (commit `d279a96e`, ~37 LOC).
   `φ⁺(f) + φ⁺(g) ≤ φ⁺(f + g)`. Proof via nested `csSup_le`:
   - For each y₁ ∈ S_f (witness h₁), reduce to
     `bddPosPart φ g ≤ bddPosPart φ (f + g) - φ h₁` via
     `le_sub_iff_add_le`.
   - For each y₂ ∈ S_g (witness h₂), the witness h₁+h₂ lands in
     `bddPosPartSet φ (f + g)` (admissibility direct from
     componentwise add_nonneg + add_le_add; φ-image via `map_add`).
   - Two `linarith` invocations close.

2. **`bddPosPart_subadditive`** (commit `0cd1e1d1`, ~50 LOC).
   `φ⁺(f + g) ≤ φ⁺(f) + φ⁺(g)`. The harder direction. Splitting:
   ```
   h₁ := h ⊓ f       (pointwise min)
   h₂ := h - h₁
   ```
   Pointwise admissibility:
   - `0 ≤ h₁ ≤ f`: `le_min (hh_nn x) (hf x)` + `min_le_right`.
   - `0 ≤ h₂`: from `min_le_left h x f x` + linarith.
   - `h₂ ≤ g`: case-split on `le_total (h x) (f x)`.
       - `h x ≤ f x` → `h₁ x = h x` (via `min_eq_left`) → `h₂ x = 0 ≤ g x`.
       - `f x ≤ h x` → `h₁ x = f x` (via `min_eq_right`) → `h₂ x = h x - f x ≤ g x` (using `h x ≤ f x + g x`).
   - `h = h₁ + h₂` definitionally (`ext` + `ring` on
     `h x = h₁ x + (h x - h₁ x)`).
   - `φ h = φ h₁ + φ h₂` via `map_add`.
   - Both bounds `φ h_i ≤ bddPosPart φ (...)` via `le_csSup`,
     `linarith` closes.

3. **`bddPosPart_add`** (same commit, 1-line glue).
   `φ⁺(f + g) = φ⁺(f) + φ⁺(g)` via `le_antisymm` on the two halves.

The iteration also added one import:
`Mathlib.Topology.ContinuousMap.Ordered` for the `Min C(K, ℝ)`
instance, which gives `(h ⊓ f) x = h x ⊓ f x` definitionally — the
`change` tactic on `h x ⊓ f x` worked first try.

## What we did NOT prove

- **`bddPosPart_extend_to_linear`**. The next Folland §7.3 step.
  Extends φ⁺ from the non-negative cone to all of `C(K, ℝ)` via the
  decomposition `f = f⁺ - f⁻` where `f⁺ := f ⊔ 0` and `f⁻ := (-f) ⊔ 0`
  (using `Sup C(K, ℝ)` from Ordered). The challenge: well-definedness.
  If `f = f₁ - f₂ = g₁ - g₂` with all four nonneg, must show
  `φ⁺(f₁) - φ⁺(f₂) = φ⁺(g₁) - φ⁺(g₂)`. Equivalently
  `φ⁺(f₁) + φ⁺(g₂) = φ⁺(f₂) + φ⁺(g₁)`, which by additivity is
  `φ⁺(f₁ + g₂) = φ⁺(f₂ + g₁)`, and `f₁ + g₂ = f₂ + g₁` since both
  equal `f + (g₁ + g₂) = f + (f₁ + f₂)`... wait, that's not quite
  right. Need to think again. Standard Folland trick: any two
  decompositions agree up to a common shift. A few-iteration arc.

- **The two scaffolding theorems** (`signed_riesz_representation`,
  `signed_riesz_nonzero_measure`) remain sorry'd. Their proof body
  needs the full Hahn-Jordan-of-functional decomposition, which
  requires extend_to_linear + the negative-part construction +
  Mathlib's `RealRMK.rieszMeasure` glue.

## Calibration

Predicted: 1 lemma (`bddPosPart_add` as a single statement, perhaps
1 hour of work). Actual: 3 lemmas (`super` + `sub` + `add` glue),
~25 minutes total wall-clock. The split into super/sub before
combining was load-bearing for both clarity and incremental commit
hygiene — committing `superadditive` separately let me move
forward without holding both pieces in head simultaneously.

The forward direction (subadditivity via splitting) was easier than
expected. I had budgeted potential build errors on the
`(h ⊓ f) x = h x ⊓ f x` definitional unfolding, but `change` worked
first try. Mathlib's `Min C(K, ℝ)` instance is well-aligned with
linear arithmetic — `linarith` closed the bound chains immediately.

Calibration adjustment: rated HARD, actually MEDIUM — the splitting construction is MEDIUM, not HARD. The complexity is in the case-split on `le_total (h x) (f x)`,
which is ~6 lines, not the structural barrier I had feared.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.7s incremental).
- 0 errors. Same 4 warnings as iter-8 (2 iter-7 unused-section-vars
  + 2 expected `sorry` warnings on the scaffolding theorems).
- Net effect on open-sorry count: 0 change (still 5 open: 2
  scaffolding + 3 permanent).
- Net effect on done count: +3 genuine.
- New import: `Mathlib.Topology.ContinuousMap.Ordered`.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3
  (signed measures, Hahn decomposition, Riesz representation for
  `C(K)*`). Today's lemmas correspond to the §7.3 step 1 sub-
  properties of φ⁺ — additivity is the most subtle of the cone
  properties because it requires a non-trivial witness construction
  (the splitting), unlike homogeneity (rescaling) and monotonicity
  (subset).
- Rudin, W. *Functional Analysis*. McGraw-Hill, 2nd ed., 1991. §6
  (Riesz–Markov–Kakutani). Rudin's account treats additivity via
  the same splitting `h = h ⊓ f + (h - h ⊓ f)`, framed as "the
  truncation of h at the level f, plus the excess."
- Mathlib v4.30:
  - `Mathlib.Topology.ContinuousMap.Ordered`: `Min C(α, β)` and
    `Max C(α, β)` instances; `(f ⊓ g) x = f x ⊓ g x` def-eq.
  - `Mathlib.Order.Lattice`: `min_le_left`, `min_le_right`,
    `le_min`, `min_eq_left`, `min_eq_right`.
  - `Mathlib.Algebra.Order.Sub.Basic`: `le_sub_iff_add_le` and
    `le_sub_iff_add_le'` (the two normal-form lemmas for the
    sub-into-add reflective rewrite).

## In plain language
Picture a wobbly ceiling whose height at each spot is given by a profile f, and imagine you score points by piling stuff up to but never above that ceiling; the value phi-plus(f) is the best score the ceiling allows. This session proves the scores add cleanly: raise the ceiling to f+g and the best score equals the best under f plus the best under g. The subtle half is a trimming trick — take any pile that fits under the raised ceiling f+g and slice it horizontally at the height of the f-ceiling; the bottom slice fits under f, the top slice fits exactly under g, and since a pile's score is just the sum of its two slices' scores, the combined best can be no more than the two separate bests.
Analogy confidence: 80/100

## Open questions

- **The well-definedness step in `extend_to_linear`.** If
  `f = f₁ - f₂ = g₁ - g₂` with four nonneg, then `f₁ + g₂ = g₁ + f₂`
  (rearranging the equality). Apply `bddPosPart_add` to both sides:
  `φ⁺(f₁ + g₂) = φ⁺(f₁) + φ⁺(g₂)` and `φ⁺(g₁ + f₂) = φ⁺(g₁) +
  φ⁺(f₂)`. Combined: `φ⁺(f₁) - φ⁺(f₂) = φ⁺(g₁) - φ⁺(g₂)`. So
  `bddPosPartExt φ f := bddPosPart φ (f⁺) - bddPosPart φ (f⁻)` is
  well-defined. This is straightforward — the harder part is
  showing it's linear (additivity + scalar homogeneity).

- **The `f⁺ - f⁻` decomposition.** ContinuousMap has positive part
  (`f⁺ := f ⊔ 0`) and negative part (`f⁻ := (-f) ⊔ 0`). Standard
  identity: `f = f⁺ - f⁻` and `|f| = f⁺ + f⁻`. Mathlib has these
  via `Mathlib.Algebra.Order.Group.PosPart` lifted through the
  Lattice structure, but the exact API names may need tracing.

- **Should `bddPosPartExt` be defined in this file or a successor?**
  Adding ~100 LOC for the extension feels in-scope for `SignedRiesz.lean`
  (it's still part of the φ⁺ construction). After that, the file
  will be ~600 LOC, which is approaching the upper edge of comfortable
  single-file size. Worth considering a split into
  `SignedRiesz/PositivePart.lean` (cone properties + extension) and
  `SignedRiesz/Riesz.lean` (the headline theorem).

## Strategic carry-forward

1. **Iter-10: well-definedness lemma.** Show that for any
   decomposition `f = f₁ - f₂` with `f₁, f₂ ≥ 0`, the value
   `φ⁺(f₁) - φ⁺(f₂)` is independent of the decomposition. Uses
   `bddPosPart_add` directly. ~30-40 LOC.

2. **Iter-11: define `bddPosPartExt φ f` for general f, prove
   linearity.** Use the canonical decomposition `f = f⁺ - f⁻`.
   Verify `bddPosPartExt φ (a • f) = a * bddPosPartExt φ f` (any
   scalar, not just non-negative — this requires both
   `bddPosPart_smul_nonneg` and a lemma about negation:
   `bddPosPartExt φ (-f) = -bddPosPartExt φ f`).
   Verify additivity: `bddPosPartExt φ (f + g) = bddPosPartExt φ f +
   bddPosPartExt φ g` for any f, g (use the well-definedness of
   the decomposition + cone additivity).
   Result: a `C(K, ℝ) →L[ℝ] ℝ`-valued positive linear functional.

3. **Iter-12: define `bddNegPartExt`** as `bddPosPartExt φ - φ`,
   verify it is positive (the Hahn-Jordan-of-functional payoff).

4. **Iter-13+: bridge to Mathlib `RealRMK.rieszMeasure`** to obtain
   positive Borel measures `μ⁺, μ⁻`, combine via
   `JordanDecomposition.toSignedMeasure_sub`, close
   `signed_riesz_representation`. Then `signed_riesz_nonzero_measure`
   closes by reduction.

5. **Active pillar remains `riemann`** (Track A in-house Mathlib-debt
   build for the spectral-bridge surface). Pillar rotation continues
   to be deferred until at least extend_to_linear lands.

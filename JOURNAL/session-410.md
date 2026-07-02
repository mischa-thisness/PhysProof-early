# Session 410 — 2026-05-06

## Goal

Iter-10 of the autonomous loop. Iter-9 closed the cone properties of
`bddPosPart` (nonneg, le_norm, mono, smul_nonneg, add). The next
Folland §7.3 step is extending φ⁺ from the non-negative cone to all
of `C(K, ℝ)` via the canonical decomposition `f = f⁺ - f⁻`.

This iteration sets up the two pieces needed for that extension:
1. **Well-definedness** — show that `φ⁺(f₁) - φ⁺(f₂)` is independent
   of how we write `f` as `f₁ - f₂`.
2. **Pos/neg parts** — define `posPart f := f ⊔ 0` and `negPart f :=
   (-f) ⊔ 0` for `f : C(K, ℝ)`, then prove `posPart f - negPart f = f`
   (the canonical decomposition).

Both pieces are prerequisites for the actual extension (`bddPosPartExt
φ f := bddPosPart φ (posPart f) - bddPosPart φ (negPart f)`) which
lands in iter-11.

## What we landed

Two commits in `PhysProof/Analysis/Measure/SignedRiesz.lean`:

1. **`bddPosPart_decomp_well_defined`** (commit `5451bd1e`, ~22 LOC).
   For non-negative `f₁, f₂, g₁, g₂` with `f₁ - f₂ = g₁ - g₂`,
   `φ⁺(f₁) - φ⁺(f₂) = φ⁺(g₁) - φ⁺(g₂)`. Proof: rearrange to
   `f₁ + g₂ = g₁ + f₂` via `linear_combination`, apply `bddPosPart_add`
   to both sums, `linarith` closes.

2. **`posPart`/`negPart` infrastructure** (commit `f2d3221f`, ~33 LOC).
   - `posPart f := f ⊔ 0` (noncomputable def).
   - `negPart f := (-f) ⊔ 0` (noncomputable def).
   - `posPart_apply`, `negPart_apply`: pointwise `rfl` lemmas
     unfolding `(posPart f) x = f x ⊔ 0` etc. The `Lattice C(K, ℝ)`
     instance from `Mathlib.Topology.ContinuousMap.Ordered` makes
     these hold definitionally.
   - `posPart_nonneg`, `negPart_nonneg`: `0 ≤ (posPart f) x` and
     `0 ≤ (negPart f) x` via `le_sup_right`.
   - `posPart_sub_negPart`: `posPart f - negPart f = f`. Proof:
     `ext` + `by_cases` on whether `0 ≤ f x`. Two branches close
     via `sup_eq_left.mpr` / `sup_eq_right.mpr` + `ring`.

Total iter-10: 1 lemma + 2 noncomputable defs + 5 helper lemmas = 8
sorry-free declarations across 2 atomic commits, ~55 LOC.

## What we did NOT prove

- **`bddPosPartExt`**: the actual extended functional. Requires
  defining the function and proving its linearity (additivity +
  scalar homogeneity for *any* scalar, not just nonneg). The
  scalar-homogeneity-for-negative-c step needs an additional lemma
  `bddPosPart φ (-f)⁺ = bddPosPart φ f⁻` or similar — this is
  iter-11 territory.

- **The two scaffolding theorems** (`signed_riesz_representation`,
  `signed_riesz_nonzero_measure`) remain sorry'd. Their proof body
  routes through `bddPosPartExt` + the negative-part construction +
  `RealRMK.rieszMeasure`.

## Calibration

Predicted: 1 lemma (well-definedness). Actual: 8 declarations
(well-definedness + pos/neg part full setup including the
decomposition).

The pos/neg part work was easier than expected. I had budgeted for a
struggle with the `Lattice C(K, ℝ)` API surface; in practice, the
fact that `(f ⊔ g) x = f x ⊔ g x` holds *definitionally* (rfl) made
the `posPart_apply`/`negPart_apply` lemmas trivial, and the
`posPart_sub_negPart` proof reduced to a 2-case split on the sign of
`f x` with `sup_eq_left`/`sup_eq_right` rewrites + `ring`.

One build-error iteration cost: `le_or_lt` is not a known identifier
in this Mathlib version; switched to `by_cases h : 0 ≤ f x`. One
deprecation warning fix: `push_neg at h` → `lt_of_not_ge h`.
Calibration: rated MEDIUM, actually EASY — MEDIUM target completed in EASY time.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.7s incremental).
- 0 errors. Same 4 baseline warnings + 2 new unused-section-var
  warnings on `posPart_apply` / `negPart_apply` (these don't use the
  full T2 + Borel + Measurable structure on K — they only need
  `TopologicalSpace K` which is implicit in `C(K, ℝ)`'s type). Same
  pattern as iter-7's two flagged lemmas. Not a regression.
- Net effect on open-sorry count: 0 change (still 5 open).
- Net effect on done count: +8 genuine.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3.
  Today's lemmas correspond to the §7.3 step 2 setup
  (decomposition well-definedness + canonical pos/neg parts).
- Mathlib v4.30:
  - `Mathlib.Topology.ContinuousMap.Ordered`: provides `Sup`/`Inf`
    instances on `C(α, β)` for `Lattice β`. Specifically:
    `(f ⊔ g) x = f x ⊔ g x` definitionally.
  - `Mathlib.Algebra.Order.Lattice`: `sup_eq_left`, `sup_eq_right`,
    `le_sup_right`.
  - `Mathlib.Tactic.LinearCombination`: `linear_combination`
    (used to derive `f₁ + g₂ = g₁ + f₂` from `f₁ - f₂ = g₁ - g₂`).

## In plain language
Picture any rolling landscape measured against sea level. This session builds two companion maps: a 'hills' map that keeps the ground wherever it rises above sea level and flattens everything else to zero, and a 'depths' map that records how far the ground dips below sea level as a positive depth, flattening the dry land to zero — and it proves that subtracting the depths map from the hills map rebuilds the original landscape exactly. It also proves a bookkeeping fact: if you appraise a landscape's worth as its hills-worth minus its depths-worth, you get the same number no matter which valid pair of above-and-below shapes you chose, as long as those two pieces subtract back to the same landscape.
Analogy confidence: 82/100

## Open questions

- **Scalar homogeneity for general c** (`bddPosPartExt φ (c • f) =
  c * bddPosPartExt φ f` for any `c : ℝ`). Splits into:
  - `c ≥ 0`: easy via `bddPosPart_smul_nonneg` + `posPart (c • f) =
    c • posPart f` + similar for negPart.
  - `c < 0`: requires `posPart (c • f) = (-c) • negPart f`, since
    multiplying by a negative swaps sign. The pointwise version:
    if `c < 0` then `(c • f) ⊔ 0 = max (c * f x) 0`. If `f x ≥ 0`,
    `c * f x ≤ 0`, so `(c • f) x ⊔ 0 = 0`. If `f x ≤ 0`,
    `c * f x ≥ 0`, so `(c • f) x ⊔ 0 = c * f x = (-c) * (-f x) =
    (-c) * (negPart f) x`. Either way, the pointwise identity holds.
    Encoding this in Lean is a non-trivial pointwise computation.

- **Bound on `bddPosPartExt`.** Each piece (`bddPosPart φ (posPart f)`,
  `bddPosPart φ (negPart f)`) is bounded by `‖φ‖ · ‖posPart f‖`,
  `‖φ‖ · ‖negPart f‖` respectively. Together: `|bddPosPartExt φ f| ≤
  ‖φ‖ · (‖posPart f‖ + ‖negPart f‖) ≤ 2 ‖φ‖ · ‖f‖`. Or, using
  `‖f‖ = ‖posPart f‖ ⊔ ‖negPart f‖` (norm of pointwise max =
  pointwise max of norms? Actually no — norm of f equals norm of
  max(f⁺, f⁻) only sometimes). Worth checking the cleanest bound.

## Strategic carry-forward

1. **Iter-11: `bddPosPartExt` definition + additivity.** Define
   the extended functional. Use `bddPosPart_decomp_well_defined` to
   verify additivity: for any `f, g`, `(f + g)⁺ - (f + g)⁻` is
   *another* decomposition of `f + g`, and via well-definedness
   it equals `(f⁺ + g⁺) - (f⁻ + g⁻)` (since `f⁺ + g⁺ - (f⁻ + g⁻) =
   (f⁺ - f⁻) + (g⁺ - g⁻) = f + g`). Then `bddPosPartExt φ (f + g) =
   bddPosPart φ ((f+g)⁺) - bddPosPart φ ((f+g)⁻) = bddPosPart φ
   (f⁺ + g⁺) - bddPosPart φ (f⁻ + g⁻) = (bddPosPart φ f⁺ +
   bddPosPart φ g⁺) - (bddPosPart φ f⁻ + bddPosPart φ g⁻) =
   bddPosPartExt φ f + bddPosPartExt φ g`. Estimated ~50-80 LOC.

2. **Iter-12: scalar homogeneity for general c.** Splits into
   `c ≥ 0` (easy) and `c < 0` (the lemma about negation flipping
   pos/neg parts). Estimated ~80-120 LOC.

3. **Iter-13: linearity → bounded linear functional.** Package
   `bddPosPartExt φ` as a `C(K, ℝ) →L[ℝ] ℝ`. Boundedness via the
   norm bound from iter-11 questions. Estimated ~30-50 LOC.

4. **Iter-14+: bridge to Mathlib `RealRMK.rieszMeasure`.** Apply
   to each of `bddPosPartExt φ` (positive) and `(bddPosPartExt φ -
   φ)` (the negative-part functional, also positive), obtain
   measures, combine. Then `signed_riesz_representation` follows.

5. **The pace is healthy.** Iter-7 through iter-10 (4 loop
   iterations across 3 sessions) added 17 sorry-free declarations
   to SignedRiesz — about 4-5 per iteration. The Folland §7.3
   construction is non-trivial but loop-tractable when the cone
   properties + decomposition setup are established as a stable
   foundation. iter-11+ continues building on this.

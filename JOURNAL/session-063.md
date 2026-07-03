# Session 063 — 2026-03-18

## Goal
Batch attack on easy/trivial sorrys. Priority targets: (1) finish the 2 regularity sorrys in
`first_variation_by_parts` (carry-over from session 062), (2) fix the `hodgeStar_hodgeStar`
statement bug, (3) batch easy targets from the session briefing.

## What we proved

### first_variation_by_parts (Lagrangian.lean) — NOW SORRY-FREE
Both remaining sorrys in the integration-by-parts theorem for the first variation
of the action functional were proved:

**`hp'_cont`** (line 422): Continuity of p' = deriv p, where p is the generalized
momentum ∂₂L(q(t), q'(t)). Strategy: show p is C¹ as a composition of C¹ functions:
- g(x) = fderiv ℝ Φ x ((0,1)) is C¹ (from Φ being C², via `contDiff_succ_iff_fderiv_apply`)
- h(s) = (q(s), v(s)) is C¹ (q is C², v = q' is C¹, composed via `ContDiff.prodMk`)
- p = g ∘ h is C¹, so p' = deriv p is continuous via `ContDiff.continuous_deriv`

**`hf_int`** (line 449): Interval integrability of ∂₁L(q(t), q'(t)) · η(t). Strategy:
- Established ∂₁L = fderiv ℝ Φ (q t, v t) ((1,0)) via chain rule using
  `hasFDerivAt_prodMk_left` (partial derivative w.r.t. first component)
- Showed continuity by composing: fderiv map is continuous (C² Lagrangian), trajectory
  (q,v) is continuous
- Used `Continuous.congr` to convert from fderiv form back to deriv form
- Continuous × continuous on compact interval → integrable

These were the last two sorrys in `first_variation_by_parts`. The theorem is now fully proved,
establishing the key integration-by-parts step in the Euler-Lagrange derivation.

### hodgeStar_hodgeStar (HodgeStar.lean) — STATEMENT BUG FIXED
Added the missing pure k-form hypothesis. The old statement claimed **ω = (-1)^{k(n-k)} ω
for ALL ω in the exterior algebra with k as a free parameter. This is mathematically false
for mixed-grade forms: if ω = ω₁ + ω₂ with ω₁ ∈ Λ¹ and ω₂ ∈ Λ², then **ω₁ = -ω₁ (in 4D)
but **ω₂ = ω₂, so no single k works for their sum.

Fix: added `(hω : ω ∈ (⋀[ℝ]^k V : Submodule ℝ (ExteriorAlgebra ℝ V)))` as hypothesis.
Also fixed `hodgeStar_squared_2forms_4d` to require `hω : ω ∈ ⋀[ℝ]^2 V`.

## What we advanced but didn't complete

### Survey of "easy/trivial" sorrys — many are mislabeled
Investigated all 16 easy/trivial targets from the session briefing:
- `instCompactSimpleLieGroupSU` (trivial → actually hard: SU(n) simplicity needs Lie algebra)
- `gribov_no_global_gauge` (trivial → actually very-hard: Singer's theorem)
- `stones_theorem_reverse` (easy → actually very-hard: D(A*) ⊆ D(A) via integral construction)
- `OS_timeSemigroup` (trivial → reverted, was proving True)
- `YMEuclideanMeasure` (easy → literally the millennium problem)
- FockSpace creation/annihilation (trivial → blocked by sorry'd sector maps)
- `lieDim_pos` (easy → blocked by sorry'd `lieDim` definition)
- Reconstruction.lean bilinearity sorrys → blocked by missing linearity axiom on `schwingerFn`

The sorry-db difficulty ratings need recalibration. Many "trivial" entries are hard or very-hard
when you actually read the sorry comments and understand the dependencies.

## Formalization insights
When Lean's type checker needs to verify that two functions are the same, it works by
"unfolding" definitions. But `set x := expr` in a proof creates a named abbreviation
that Lean doesn't always unfold during unification. The SAME expression
`contDiff_succ_iff_fderiv_apply.mp _hL` compiles at line 413 (where the `have` type
annotation mentions `Φ`, giving Lean a hint) but FAILS at line 466 (where no type
annotation is given). The type annotation acts as a "key" that unlocks the definitional
unfolding. Without it, Lean can't figure out that `2 = ?n + 1` in `WithTop ℕ∞`.

The lesson: in dependent type theory, NAMES matter. Not just for humans — for the
elaborator too. A type annotation that looks redundant to a mathematician is actually
essential information for the type checker.

## In plain language
The headline result finishes the integration-by-parts move at the heart of the calculus of variations: sliding a derivative off the little wiggle you add to a path and onto the momentum factor sitting beside it, the way you can hand the job of stirring from one hand to the other only if both hands keep moving smoothly. This session's real labor was the fine print of that hand-off, checking that the momentum's rate of change never jumps (continuity) and that the leftover piece can genuinely be summed across the whole time interval (integrability), so the swap is actually legal. A second fix patches a bookkeeping rule for the Hodge star: its sign-flip formula only applies to a single-grade form, like a discount that is valid only when every item in the basket is the same kind, never a mixed cart.
Analogy confidence: 80/100

## How this connects to the mass gap
`first_variation_by_parts` is now fully proved — the integration-by-parts step that
converts the first variation ∫(∂₁L·η + ∂₂L·η') into ∫(∂₁L - d/dt ∂₂L)·η. This is
the key analytical step in proving Hamilton's principle: a path is physical (satisfies
the Euler-Lagrange equations) if and only if the action is stationary. The Yang-Mills
equations ARE the Euler-Lagrange equations for the Yang-Mills action. Every step toward
making the variational calculus sorry-free is a step toward a formally verified derivation
of the Yang-Mills field equations from the action principle.

## It from Bit
The first variation formula converts a continuous question ("is this path a critical
point of a functional?") into a discrete test: does a certain integrand vanish
pointwise? The fundamental lemma of calculus of variations (already proved in session
058) says: if ∫ f·η = 0 for ALL test functions η, then f = 0. The continuous
infinity of test functions reduces the question to a single pointwise condition.
The "it" (stationarity of the action) is the "bit" (does ∂₁L = d/dt ∂₂L at each point?).

## Hypothesis annotations
No pending Hypothesis annotations tagged `phys`.

## Files modified
- PhysProof/Physics/Classical/Lagrangian.lean — `first_variation_by_parts` now sorry-free
  (proved `hp'_cont` and `hf_int` via C¹ composition and chain rule for partial fderiv)
- PhysProof/Geometry/Riemannian/HodgeStar.lean — fixed `hodgeStar_hodgeStar` and
  `hodgeStar_squared_2forms_4d` statements to require pure k-form hypothesis

## Sorry status changes
- `first_variation_by_parts`: open → **done** (2 inner sorrys proved, theorem now sorry-free)
- `hodgeStar_hodgeStar`: open → open (statement corrected, still sorry'd)
- `hodgeStar_squared_2forms_4d`: open → open (statement corrected, still sorry'd)

## What worked / what didn't
- **Worked**: Using `contDiff_one_iff_deriv.mpr` to construct ContDiff ℝ 1 q from
  differentiability + continuity of derivative, avoiding the `ContDiff.of_le` issue
  with `WithTop ℕ∞` numeral decomposition.
- **Worked**: Adapting `hp_eq` pattern (fderiv via `hasFDerivAt_prodMk_right`) to prove
  `hd1_eq` using `hasFDerivAt_prodMk_left` for the first partial derivative.
- **Worked**: `Continuous.congr` to convert between fderiv form and deriv form for
  the integrability proof.
- **Didn't work**: `ContDiff.of_le _hq one_le_two` — Lean can't decompose `(2 : WithTop ℕ∞)`
  as `?n + 1` without type hints from the expected type context.
- **Didn't work**: Using `contDiff_succ_iff_fderiv_apply.mp _hL` without a type annotation
  mentioning `Φ` — Lean needs the type annotation to guide metavariable resolution.
- **Key insight**: Type annotations on `have` statements serve as elaboration hints, not
  just documentation. Removing them can cause compilation failures even when the proof
  term is unchanged.

## What should happen next
1. Recalibrate sorry-db difficulty ratings (many "trivial" are actually hard)
2. Attack `liealgebra_dim` (SO(n): dim = n(n-1)/2) — clean linear algebra, basis construction
3. Attack `liealgebra_dim` (SU(n): dim = n²-1) — similar but over ℂ, needs real dimension
4. Consider defining `lieDim` via the DynkinType classification to unblock `lieDim_pos`
5. Look for sorrys in ItFromBit files (should be computable, possibly simpler)
6. Consider parallel session for medium-difficulty targets across multiple files

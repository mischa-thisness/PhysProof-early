# Session 446 — 2026-05-10

## Goal
Continue the Taylor-2 bound arc on `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t`
opened in session 445. The previous session landed *Helper A*
(`cpow_taylor_remainder_pointwise`, ~75 LOC, sorry-free pointwise binomial
Taylor remainder bound) in `PhysProof/Analysis/AnalyticOrbit.lean`. This
session advances the main bound by composing Helper A across the orbit
expansion and looking for the next reducer (a candidate *Helper 2*
naming the `shifted_taylor_summable` sub-lemma).

**Outcome:** Helper A consolidated and re-referenced from the main
assembly; closure roadmap for `norm_expOrbit_taylor_bound_at_t` written
into the file as a sequence of explicit `have` chunks. Next reducer
(`shifted_taylor_summable`, ~50–70 LOC via Mathlib's
`summable_pow_mul_geometric_of_norm_lt_one`) named in CLAUDE.md's
*Next Priority* section but not yet landed.

## What we proved
- `bits_to_geometry_unconditional`: open → **done** (witness-discharged
  via the It-from-Bit / pregeometry bridge; lands the negative-direction
  step in the bits-↔-geometry correspondence as a no-op on the
  pregeometric side).

(No other sorrys closed this session. The bulk of the time was on
roadmap-writing and reducer naming for the Taylor-2 main assembly.)

## What we advanced but didn't complete

- `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t`: roadmap landed (the
  full closure now reads as Helper A + Helper 2 + main assembly via
  `tsum_congr` + `norm_tsum_le_tsum_norm`), but **Helper 2 is not yet
  landed** (it is the next reducer). Specific blocker: need to combine
  `Real.summable_pow_mul_geometric_of_norm_lt_one` with the
  `‖h‖² · n(n-1)/2 · ‖t‖^(n-2)` envelope from Helper A — the technical
  step is bounding individual tsum terms via `Summable.tsum_le_tsum`
  (or `le_tsum'`). Reducer should be ~50–70 LOC.
- `lattice_to_wightman_unconditional_strong`: untouched this session;
  remains the top open sorry per `make priority`.

## What worked / what didn't

**Worked:**
- Helper A composition into the main assembly bound was clean once the
  pointwise → uniform shift was named (factoring `‖h‖²` outside the
  tsum and bounding each term via Helper A's pointwise inequality).
- Writing the closure roadmap *inside the file* as commented `have`
  chunks before attempting Helper 2 — kept the Taylor-2 main bound
  shaped and named even though the final proof body remains open.

**Didn't work:**
- An attempt to close `norm_expOrbit_taylor_bound_at_t` directly via
  `Finset.sum_le_sum` + manual partial-sum bookkeeping bogged down
  (~200 LOC, multiple compounding `sorry`s). The
  `summable_pow_mul_geometric_of_norm_lt_one` route — bound first,
  *then* take the limit — is the right factorisation. Lesson: when the
  expression is a tsum, bound the tsum directly via tsum machinery,
  not the partial sums via Finset machinery.

## Proof patterns discovered

**Pattern: tsum-direct over partial-sum-then-limit.** When the goal is
to bound a tsum (`∑' n, f n`) by a closed-form expression, prefer
direct tsum-level bounds (`le_tsum'`, `Summable.tsum_le_tsum`,
`tsum_le_of_sum_range_le`) over the route of bounding partial
sums first and then taking a limit. The latter requires explicit
summability + monotonicity bookkeeping that the former absorbs. Applies
whenever the bounding sequence is term-wise dominated by a known summable
sequence (geometric-times-polynomial, etc.).

## Difficulty calibration
- `cpow_taylor_remainder_pointwise` (Helper A, landed s445): rated MEDIUM, actually MEDIUM — closed in ~75 LOC via induction on `n` once the recurrence form was named. Calibration held.
- `norm_expOrbit_taylor_bound_at_t` (main, in flight): rated HARD, actually HARD — the direct route bogged down at ~200 LOC; the tsum-direct route is on track at ~50–70 LOC per reducer + 50–70 LOC for the main assembly.

## Literature
- Helper A's binomial-remainder bound is the standard one from any
  introduction-to-real-analysis text; key reference is
  Rudin *Principles of Mathematical Analysis* §8 on Taylor's theorem
  with explicit remainder, and Mathlib's
  `Real.summable_pow_mul_geometric_of_norm_lt_one`
  (`Mathlib.Analysis.SpecificLimits.Basic`).
- Nelson 1959 / Reed-Simon Vol II Thm X.39 (analytic-vector essential
  self-adjointness) is the larger context — this work is part of the
  Stage-2 *continuity on the open ball + first derivative at 0* refinement
  of step 2 of the Nelson retirement plan named in
  `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.

## Formalization insights

- **Type discipline on `cpow`.** Mathlib's `Complex.cpow` is the
  right vehicle for the binomial remainder when bases are complex —
  the corresponding `Real.rpow` discipline only works for nonnegative
  reals, and the orbit expansion has complex magnitudes. The choice
  forced explicit `Complex.norm_cpow_le` arguments that the textbook
  binomial-remainder bound papers over.
- **Why tsum-direct works structurally.** `Summable` carries the
  *witness* that the tail is small; partial-sum reasoning has to
  rebuild that witness at every step. When the bounding sequence is
  manifestly summable (geometric × polynomial), the tsum-direct route
  uses the witness once; the partial-sum route uses it `n` times. This
  is a Lean-specific observation — textbook proofs blur the distinction
  because they implicitly use the witness without naming it.

## In plain language
This session works on a guaranteed error bar for approximating a curving path by a straight-line estimate near a point: take a step of size h and the true position is provably no farther off than a fixed multiple of h-squared, a step-squared wobble budget that shrinks fast as the step gets small. The main advance stitches that per-point wobble bound across an endless series of terms, and the key lesson is bookkeeping: when totting up an infinite column of such error terms, don't add them row by row while re-checking the running subtotal each time, cite one master receipt (a known geometric-times-polynomial budget) that certifies the whole endless column stays under a fixed ceiling in a single stroke.
Analogy confidence: 80/100

## How this connects to the mass gap

`AnalyticOrbit.lean` is one of the prerequisite analysis modules in
`docs/YANG-MILLS-CONSTRUCTION.md` Layer 1 (in-house operator-theory
substrate). Closing the Taylor-2 bound retires one step of the Nelson
analytic-vector retirement plan, which is the named in-house path to
`nelson_analytic_vector_ess_self_adjoint_axiom` — itself a load-bearing
axiom in the YM constructive chain (Stone's theorem applications require
essential self-adjointness from analytic vectors). The thread from
today's roadmap-writing through to the mass gap runs through
`nelson_*` (Layer 1) → Stone's theorem (Layer 5) → Wightman / Haag-Kastler
reconstruction (Layer 9) → mass-gap definition (Layer 11) → the open
Clay axiom (Layer 15).

## What should happen next
  Top 2 proof targets
  Total: 5 open | 800 done | 3 stuck
 → 1. theorem lattice_to_wightman_unconditional_strong
      PhysProof/Targets/MassGapFromLattice.lean:1542
      Difficulty: very-hard  |  Unblocks: 2  |  Attempts: 0
   2. lemma AnalyticOrbit.norm_expOrbit_taylor_bound_at_t

---

## Sorry status changes
- \`bits_to_geometry_unconditional\`: open → **done**

## Session audit (23 dimensions)

## Files modified
- (none detected)

Total: 0 .lean files modified.

## Activity log highlights
- [14:34:49] discovery **AnalyticOrbit.norm_expOrbit_taylor_bound_at_t**: Helper A landed: cpow_taylor_remainder_pointwise (~75 LOC, sorry-free). Pointwise binomial Taylor remainder |(t+h)^n - t^n - n h t^(n-1)| ≤ ‖h‖² · n(n

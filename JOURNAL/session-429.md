# Session 429 — 2026-05-07

## Goal

Iter-8 of the autonomous loop. Briefing reported regime LAND
(unchanged from iters 2-7). Continue Nelson retirement: with step 1
(power-series convergence) landed iter-7, this iteration begins
step 2 (curve construction) by defining the candidate `e^{itT} x`
evolution as a tsum and proving its `HasSum` characterization.
Pure proof work, no new axioms, ~30 LOC.

## What we landed

One file extended (~30 new LOC), no new axioms, three new sorry-free
declarations.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.expOrbit` (noncomputable def, ~3 LOC):
  `o.expOrbit t : H := ∑' n : ℕ, (t^n / n.factorial) • o.seq n`.
  The candidate `e^{itT} x` evolution as the tsum of the Taylor
  series. Mathlib's tsum convention returns 0 outside the radius
  of convergence; inside `‖t‖ < o.radius`, it returns the
  legitimate analytic-vector evolution.
- `AnalyticOrbit.hasSum_expOrbit` (lemma, 3 LOC):
  for `‖t‖ < o.radius`, the partial-sum series converges to
  `o.expOrbit t`. Proof: `(o.summable_complex_smul t ht).hasSum`
  — direct application of step 1's summability.
- `AnalyticOrbit.expOrbit_zero` (`@[simp]` lemma, ~5 LOC):
  `o.expOrbit 0 = x`. The Taylor series at `t = 0` collapses to
  its `n = 0` term: `0^0 / 0! • seq 0 = 1 • seq 0 = seq 0 = x`.
  Higher-index terms vanish because `0^(n+1) = 0`. Proof via
  `tsum_eq_single 0` + `zero_pow` + `zero_div` + `zero_smul` for
  `n ≥ 1`, `simp [o.seq_zero]` for `n = 0`.

## What we did NOT prove

- **Differentiability of `t ↦ o.expOrbit t`** (the rest of step 2,
  ~80 LOC). The next iteration's natural target.
- **The derivative formula `(d/dt) expOrbit o t = i • T (expOrbit o t)`
  on the analytic-vector core**. Step 2's culminating identity;
  needs a Mathlib `HasDerivAt` proof + the action of `T` on the
  partial sums.
- **Steps 3-5 of the Nelson retirement plan**.

## Difficulty calibration

`AnalyticOrbit.expOrbit`: rated easy, actually easy — ~25 minutes
predicted for `expOrbit` def + HasSum + optional t=0 sanity; actual
~20 minutes including the t=0 sanity
which proved on the first attempt with `tsum_eq_single 0` + manual
discharge of the n=0 and n≥1 cases. Build clean on first try.

The `tsum_eq_single` lemma (Mathlib) takes `(b : ι)` plus
`(h : ∀ a ≠ b, f a = 0)` and returns `∑' = f b`. For my `b := 0`,
`f 0 = (0^0 / 0!) • seq 0 = (1/1) • seq 0 = seq 0`, and for `n ≠ 0`,
`f n = (0^n / n!) • seq n = 0` because `0^n = 0` (n ≥ 1) — closes
via `zero_pow h_n_pos.ne'`.

## What worked

- **The step-1 summability fact pays out immediately.** Defining
  `expOrbit` as a tsum and proving HasSum is a 3-line invocation
  of `summable_complex_smul`. Without iter-7's lemma, this would
  have required redoing the summability work inline — much messier.
- **`tsum_eq_single` for collapsing tsums to a finite computation.**
  When all terms but one vanish (here: at `t = 0`, all but the
  `n = 0` term are zero), the lemma directly extracts the surviving
  term. Standard Mathlib API for "tsum is concentrated at one
  index".
- **`Nat.pos_of_ne_zero` for the `n ≠ 0 → 0 < n` step.** The
  `tsum_eq_single` callback hands me `n ≠ 0`; converting this to
  `0 < n` (so `zero_pow` fires) is a one-liner.

## Proof patterns

- **Curve definition via tsum + HasSum bridge.** When the Taylor
  series of an operator-valued function is summable on a domain,
  define the function as `tsum` and provide a `HasSum`-flavoured
  lemma matching the partial-sum statement. The HasSum lemma is
  `Summable.hasSum`, one line. Reusable for any partial-sum-defined
  curve.
- **`tsum_eq_single` for boundary-value sanity.** When the curve
  evaluates trivially at a special point (here `t = 0`), the
  `tsum_eq_single b (fun n hn => ...)` recipe handles it: identify
  the surviving index, prove all others vanish.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+3 sorry-free declarations.

## What we proved

- `AnalyticOrbit.expOrbit` — the candidate `e^{itT} x` curve as tsum
- `AnalyticOrbit.hasSum_expOrbit` — partial-sum convergence inside
  the radius
- `AnalyticOrbit.expOrbit_zero` — `expOrbit o 0 = x` (boundary value)

## What we advanced

- Charter Layer 1: AnalyticVector.lean now has the candidate
  `e^{itT} x` map defined. Step 2 of the Nelson retirement plan
  is partially in progress (carrier definition + boundary value;
  differentiability remains).
- Nelson retirement progress: 1.5 of 5 steps. Step 1 fully landed
  iter-7, step 2's carrier landed iter-8.

## Formalization insights

The tsum-based definition of `expOrbit` lets the function exist
for all `t : ℂ` (returning 0 outside the radius by Mathlib
convention). This is convenient because it sidesteps subtype
gymnastics for the codomain. The cost: any property statement
about `expOrbit` for `t` outside the radius needs an explicit
`‖t‖ < o.radius` hypothesis.

`tsum_eq_single` requires the predicate's b-index to be exhibited
explicitly. It's not eta-friendly — passing `tsum_eq_single 0`
works, but `tsum_eq_single` alone needs Lean to unify the b. For
the t=0 boundary, the explicit `0 : ℕ` is unambiguous.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-7 (predecessor work).
- Mathlib's `tsum`, `Summable.hasSum`, `tsum_eq_single`, `zero_pow`,
  `RCLike.norm_natCast` (transitively from iter-7).

## In plain language
To predict where a moving object will be, you can add up an endless ladder of ever-smaller corrections: its starting spot, plus a term for how fast it is going, plus a smaller term for how that speed is changing, plus tinier and tinier refinements. This session wrote down that running total as the object's whole motion path and proved the sum actually settles to a real answer, as long as you don't peer too far ahead in time (staying inside a safe window). As a sanity check it showed that at the very first instant every correction term but the first is zero, so the recipe simply hands back the object's original position — no time elapsed means nothing has moved.
Analogy confidence: 78/100

## Open questions

- **What's the cleanest path for step 2's differentiability?**
  Options: (a) Mathlib's `HasDerivAt` with the partial-sum series'
  derivative being the same series shifted by one index;
  (b) `HasFPowerSeriesAt` if the Taylor series has a Mathlib formal-
  power-series interpretation; (c) direct epsilon-delta from
  uniform-on-compacts convergence. Option (a) feels most natural;
  option (b) might align with Mathlib's analytic-function infrastructure.
- **Does the radius-of-convergence story need to be made precise?**
  The orbit's `radius` is just one positive `r` with summability
  at `r`; the *true* radius of convergence might be larger.
  Currently we don't distinguish. The `expOrbit` value outside the
  orbit's `radius` is still 0 by tsum convention, so callers must
  check `‖t‖ < o.radius`. Probably fine for Nelson's purposes.
- **Should I keep iterating on Layer 1 or pivot?** Eight iterations,
  six on the same file. Token budget permits more (13% used).
  Continuing through step 2 differentiability would be the natural
  follow-on. Or pivot to Layer 7/Layer 6 for variety.

## Audience

What this iteration built: the candidate `e^{itT} x` map for the
analytic vector `x`, defined as the limit of the formal Taylor
series. Sanity check: at `t = 0`, the map returns the original
vector `x` (no time evolution = identity). Inside the radius of
convergence, the map is the legitimate analytic-vector evolution
under the Hamiltonian `T`.

The iteration is structurally small (~30 LOC) but on a critical
path: step 2 of the Nelson retirement is the most substantial
in the 5-step plan (~120 LOC estimated), and this iteration lays
the carrier definition + boundary-value sanity that the
differentiability proof in subsequent iterations will build on.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean on first try.
- File now: 1 axiom + 1 structure + 6 defs (one new) + 13 lemmas
  (two new, one `@[simp]`), ~547 LOC, sorry-free.

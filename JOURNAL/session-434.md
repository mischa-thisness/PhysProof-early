# Session 434 — 2026-05-08

## Goal

Continue the s422-433 autonomous-loop arc on the AnalyticVector charter
Layer 1 module. Briefing said regime LAND with zero attackable sorrys
and three permanent paper-§8 admissions. Per s397 charter, the iteration
redirects to the in-house build queue: continue closing Nelson's analytic-
vector retirement plan. The carry-forward from session 423 named step 2
(differentiability of `t ↦ expOrbit o t`) as the next lever, with step 1
(power-series convergence) and step 3 prerequisite (norm bound) already
landed in s422–432.

This session targeted step 2 — first the continuity-at-zero closure,
then continuity at any interior point, then the explicit derivative at 0.

## What we landed

Four iterations · seven new sorry-free lemmas · ~495 LOC across one
file (`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`) ·
zero new axioms · two new Mathlib imports (`Normed.Group.FunctionSeries`,
`Calculus.Deriv.Basic`).

### Iter-1 (~215 LOC)

- **`AnalyticOrbit.norm_expOrbit_sub_seq_zero_le`** — n≥1 tail bound:
  `‖expOrbit t - x‖ ≤ ∑' n, ‖seq(n+1)‖ · ‖t‖^(n+1) / (n+1)!`.
  Proof: split `expOrbit t = (n=0 term) + (n≥1 tsum)` via
  `Summable.tsum_eq_zero_add` on `summable_complex_smul`. The n=0
  term is `(t^0/0!) • seq 0 = x`. Apply `norm_tsum_le_tsum_norm` to
  the n≥1 tail with summability via `summable_nat_add_iff 1`.
- **`AnalyticOrbit.norm_expOrbit_sub_seq_zero_factor`** — Lipschitz
  factored form: `‖expOrbit t - x‖ ≤ ‖t‖ · ∑' n, ‖seq(n+1)‖ · ‖t‖^n / (n+1)!`.
  Direct algebraic rewrite via `pow_succ` term-wise + `tsum_mul_left`
  to extract the leading `‖t‖` factor.
- **`AnalyticOrbit.continuousAt_expOrbit_zero`** — Step-2 closure:
  `ContinuousAt o.expOrbit 0`. Squeeze on `0 ≤ ‖expOrbit t - x‖ ≤ ‖t‖ · K`
  where `K := ∑' n, ‖seq(n+1)‖ · r^n / (n+1)!` at safe radius
  `r := o.radius/2`. The constant `K` is summable via the algebraic
  identity `‖seq(n+1)‖ · r^n = (1/r) · ‖seq(n+1)‖ · r^(n+1)` and
  `Summable.mul_left` on the shifted summability.

### Iter-2 (~85 LOC)

- **`AnalyticOrbit.continuousOn_expOrbit_closedBall`** — workhorse:
  `ContinuousOn o.expOrbit (Metric.closedBall 0 r)` for `0 < r < o.radius`.
  Direct application of Mathlib's `continuousOn_tsum` (Weierstrass M-test):
  each summand is continuous in `t`, the dominating series at radius `r`
  is summable, and `pow_le_pow_left₀` gives the pointwise norm bound on
  the closed ball.
- **`AnalyticOrbit.continuousAt_expOrbit`** — pointwise generalization:
  `ContinuousAt o.expOrbit t₀` for any `‖t₀‖ < o.radius`. Pick `r ∈ (‖t₀‖, o.radius)`
  via `exists_between`, apply the closedBall lemma at radius `r`, lift to
  `ContinuousAt` via `ContinuousOn.continuousAt` after showing
  `closedBall 0 r ∈ nhds t₀` (the open ball of radius `r - ‖t₀‖` around
  `t₀` sits inside the closed ball).

### Iter-3 (~75 LOC)

- **`AnalyticOrbit.norm_expOrbit_sub_first_two_le`** — second-order remainder:
  `‖expOrbit t - x - t • seq 1‖ ≤ ∑' n, ‖seq(n+2)‖ · ‖t‖^(n+2) / (n+2)!`.
  Proof: peel off both n=0 (= x) and n=1 (= t • seq 1) terms in one
  step via `Summable.sum_add_tsum_nat_add` with `k = 2`. Apply
  `norm_tsum_le_tsum_norm` to the n≥2 tail with summability via
  `summable_nat_add_iff 2`.

### Iter-4 (~120 LOC, headline)

- **`AnalyticOrbit.hasDerivAt_expOrbit_zero`** — first derivative at zero:
  `HasDerivAt o.expOrbit (o.seq 1) 0`. Note `o.seq 1 = T(o.seq 0) = T x`
  by `o.seq_step 0`, so this witnesses the standard physics identity
  `(d/dt) e^{tT} x |_{t=0} = T x`.
  Proof: `hasDerivAt_iff_isLittleO` reduces to
  `(fun y => expOrbit y - x - y • seq 1) =o[𝓝 0] (fun y => y)`.
  Apply `Asymptotics.isLittleO_iff`; for any `ε > 0` the eventual bound
  follows from iter-3's `‖t‖²` factor + a Lipschitz-style argument.
  Set `r := o.radius/2`, `K := ∑' n, ‖seq(n+2)‖ · r^n / (n+2)!`. For
  `‖y‖ < min(r, ε/(K+1))`:
  - `‖f y‖ ≤ ‖y‖² · K` (term-wise comparison + `tsum_mul_left`).
  - `‖y‖² · K ≤ ‖y‖² · (K+1) = ‖y‖ · (‖y‖ · (K+1)) ≤ ‖y‖ · ε`.

## What we did NOT prove

- **Derivative at general t** (`HasDerivAt o.expOrbit ? t` for `‖t‖ < o.radius`)
  — needs the orbit-shift construction (`AnalyticOrbit.shift` for `seq 1`)
  to express the derivative as another expOrbit, multi-iteration arc.
- **C^∞-regularity** (iterated derivatives) — completes step 2's
  full statement.
- **Closability of partial sums on the dense core** (step 3 follow-on
  beyond the iter-1 norm bound).
- **Stone-flavour reconstruction** (step 4) and **finite-dim test
  instance** (step 5) of the Nelson retirement plan.

## Difficulty calibration

Predicted: 4 iterations of 30-80 LOC each (matching the s422-432 cadence).
Actual: 4 iterations totaling 495 LOC. Iter-1 was over budget at 215 LOC
because three lemmas landed together (the bound, its factored form, and
the continuity corollary all share infrastructure). Iter-4 was at
budget at 120 LOC despite being the most algebraically intricate (the
HasDerivAt little-o argument). Build clean on first try for iters 1 and 3;
iter-2 needed an `import Mathlib.Analysis.Normed.Group.FunctionSeries`,
iter-4 needed `import Mathlib.Analysis.Calculus.Deriv.Basic`. Both
imports were obvious in retrospect (Mathlib's standard places for the
named lemmas).

## What worked

- **Two-prong bound + continuity + derivative shape.** The structural
  pattern across all four iterations was: (1) prove a norm bound with
  `‖t‖^k` factor (k=1 for continuity, k=2 for first derivative); (2)
  apply Mathlib's standard squeeze/M-test/little-o machinery to lift
  the bound into the topological/analytic statement. The `norm_tsum_le_tsum_norm`
  + `Summable.tsum_eq_zero_add` / `Summable.sum_add_tsum_nat_add`
  pair worked cleanly for splitting the tsum at any small index `k`.
- **`tsum_mul_left` to extract `‖t‖` factors.** Once each term has
  the form `‖t‖^k · (...)`, factoring `‖t‖^k` out of the tsum is
  algebraic — no summability hypothesis needed.
- **`summable_nat_add_iff k` for shifted summability.** When the original
  series is summable, the shifted-by-k series is summable too; combined
  with `Summable.mul_left (1/r^k)`, this gives the `‖seq(n+k)‖ · r^n / (n+k)!`
  summability needed for the constant `K` in the squeeze.
- **`exists_between` for picking interior radii.** For `‖t₀‖ < o.radius`,
  picking `r ∈ (‖t₀‖, o.radius)` via `exists_between` cleanly handed
  the radius parameter to the closedBall continuity lemma; the
  `closedBall 0 r ∈ nhds t₀` membership followed by elementary
  triangle-inequality reasoning.

## Proof patterns

- **Tsum split at index k via `Summable.sum_add_tsum_nat_add`**: peel off
  the first `k` terms of an absolutely-summable series in one step,
  cleaner than iterated `tsum_eq_zero_add`. Recipe:
  `(h_summable.sum_add_tsum_nat_add k).symm` rewrites the tsum as
  `∑ i ∈ range k, f i + ∑' n, f (n+k)`. Applies to any normed-group
  series.
- **Lipschitz-from-norm-bound for `HasDerivAt`**: when the remainder
  `f(y) - f(0) - y • f'` is `O(‖y‖²)`, the resulting bound `‖y‖² · K`
  + the elementary algebra `‖y‖ · (K+1) ≤ ε ⇒ ‖y‖² · K ≤ ε · ‖y‖`
  closes the `=o[𝓝 0] (fun y => y)` little-o statement. Reusable
  for any first-derivative-at-zero on a normed-space-valued function
  whose Taylor remainder has explicit `‖y‖²` bound.
- **`continuousOn_tsum` for parameterized series**: when each summand
  is continuous in the parameter and the series is dominated uniformly
  on a compact set by a summable bound, the resulting tsum is
  continuous on that set. Reusable for any analytic-function-style
  parameterized series.

## Sorry status changes

None. Open count unchanged at 3 (the three paper-§8 permanent admissions).
Axiom count unchanged at 123. +7 sorry-free lemmas; 0 new axioms.

## Module status (`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`)

Now ~890 LOC total: 1 axiom (`nelson_analytic_vector_ess_self_adjoint_axiom`),
1 structure (`AnalyticOrbit`), 7 defs (incl. `AnalyticOrbit.smul`, `.add`,
`.zero`, `.expOrbit`, `analyticVectorSet`, `analyticSubmodule`,
`HasDenseAnalyticVectors`), 26 sorry-free lemmas. Charter Layer 1 build
target.

## What we advanced

- **Nelson retirement step 2 (continuity + first derivative at 0)**: from
  ◐ "carrier" at session 433 to ◕ "continuity on open ball + first
  derivative at 0 explicit". The remaining gap is the general-t derivative,
  which requires the orbit-shift construction.
- **Nelson plan structural completeness**: steps 1, 2 (partial), 3
  (prerequisite) all landed; steps 4, 5 still pending.
- **Charter Layer 1 progress**: the analytic-vector module continues
  to grow as the in-house build target named in `docs/YANG-MILLS-CONSTRUCTION.md` §1.

## Formalization insights

The `HasDerivAt.of_isLittleO` chain via `hasDerivAt_iff_isLittleO` plus
`Asymptotics.isLittleO_iff` is the cleanest path to a `HasDerivAt`
statement when an explicit `‖y‖²` bound is available — no need to
construct the `HasFDerivAt` directly. The little-o argument essentially
says "the remainder is asymptotically sub-linear in `‖y‖`", which is
exactly what the second-order Taylor remainder bound gives.

The `‖y‖² · K ≤ ε · ‖y‖` algebraic step deserves a name: it's the
"quadratic remainder beats linear ε" pattern. The constant `K` only
appears once, in `min(r, ε/(K+1))`, and the `+1` regularizes the
`K = 0` edge case. This is reusable for any `HasDerivAt`-from-`‖t‖²`
proof.

The `Summable.sum_add_tsum_nat_add` lemma is sharper than iterated
`tsum_eq_zero_add` for peeling off the first `k` terms — one
application instead of `k` applications, and the result is in
`Finset.range k` form which composes nicely with `Finset.sum_range_succ`
+ `Finset.sum_range_one` for explicit small-k cases like `k = 2`.

## Open questions

- **General-t derivative.** What's the cleanest formulation of
  `HasDerivAt o.expOrbit ? t` for `‖t‖ < o.radius`? The natural
  candidate is `expOrbit (o.shift) t` where `o.shift : AnalyticOrbit T (seq 1)`
  is the shifted orbit. But constructing `o.shift` requires summability
  of `‖seq(n+1)‖ · r^n / n!` at some radius `r' < o.radius`, which
  needs a careful comparison argument (the shifted series at `r'` is
  comparable to the original series at any `r'' ∈ (r', o.radius)`).
- **Iterated derivatives.** `IsCont`, `HasDerivAt^k`, or
  `ContDiff` hierarchy? Mathlib's `ContDiff` machinery may apply once
  the first-derivative formula generalizes.
- **Nelson axiom retirement timeline.** The original 5-step plan
  estimated ~360 LOC total. Through session 434, ~700 LOC of orbit
  + power-series infrastructure has landed. The remaining 4 work
  items (general-t derivative, C^∞, closability, Stone reconstruction,
  finite-dim test) likely add another ~400-600 LOC.

## Literature

The mathematical content tracks Reed & Simon Vol. II Theorem X.39
(Nelson 1959) for analytic vectors and essential self-adjointness.
The first-derivative formula `(d/dt) e^{tT} x |_{t=0} = T x` is
standard for the unitary one-parameter group generated by a
self-adjoint `T`. The analytic-vector framework is the standard
route to verify this without requiring `T` bounded — exactly the
case for the Yang-Mills Hamiltonian.

References:
- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II,
  Academic Press 1975. Theorem X.39 (Nelson's analytic-vector
  theorem). DOI: 10.1016/B978-0-12-585002-5.X5001-8
- Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959),
  572–615. DOI: 10.2307/1970331
- Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Springer 2012. Ch. 7. DOI: 10.1007/978-94-007-4753-1

## Session audit

Build clean: full `lake build` green, all 23 integrity dimensions
pass, no new axioms, no new sorrys. Sorry-db unchanged at 3 open
+ 785 done (now 7 more sorry-free lemmas in AnalyticVector.lean).
Axiom-discharge silent count: 0. Conditional-form: 20 (unchanged).
Vacuous: 1 (unchanged).

## In plain language
Picture a curve traced by adding up infinitely many ever-shrinking nudges — a first nudge proportional to the clock t, a second to t squared, a third to t cubed, and so on. This session proves two things about that curve near its starting point: it never jumps (dial the clock back toward zero and the position slides smoothly home to the start), and it leaves the gate at one definite initial speed, namely Tx, set entirely by the first nudge. The whole trick is to bundle all the higher-order nudges into one leftover lump and show that lump shrinks like the clock itself (enough for no-jumps) or like the clock squared (enough to pin down the starting speed), so it is swamped by the leading term.
Analogy confidence: 80/100

## What should happen next

The natural next iteration: prove `HasDerivAt o.expOrbit (?) t` for
general `t` with `‖t‖ < o.radius`. The candidate derivative is the
"shifted-orbit expOrbit" — but constructing the shifted orbit
itself requires non-trivial summability work. Alternative: prove
`HasDerivAt` directly via the binomial expansion of `(t + h)^n`
and re-summation, avoiding the explicit shifted-orbit construction.
Both paths are ~150-300 LOC.

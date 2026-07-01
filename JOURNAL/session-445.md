# Session 445 — 2026-05-10 — Helper A lands: pointwise binomial Taylor remainder

## Goal

Close `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — the Taylor-2 bound at general `t`
that is the s439-scaffolded sibling of the closed t=0 case (`norm_expOrbit_sub_first_two_le`).
The target sits at charter Layer 1 (functional analysis foundations) in the Nelson Step-2
arc, scaffolded since session 439 with the closure path documented inline. Strategy: split
the proof into three pieces — (1) a pointwise binomial Taylor remainder bound for complex
monomials, (2) summability of the weighted shifted series at sub-radius via
polynomial-times-geometric trick, (3) main assembly via tsum manipulation.

**Outcome:** 0/1 target proved fully; Helper 1 (pointwise bound) landed sorry-free as an
atomic sub-result; full proof closure routes through 2 remaining helpers + assembly.

## What we proved

- `cpow_taylor_remainder_pointwise` (private lemma, ~75 LOC) — For any `t h : ℂ` and `n : ℕ`,
  ```
  |(t+h)^n - t^n - n · h · t^(n-1)| ≤ ‖h‖² · n(n-1)/2 · (‖t‖+‖h‖)^(n-2).
  ```
  Proof by induction on n using the recurrence
  ```
  R_{n+1}(t, h) = (t+h) · R_n(t, h) + n · h² · t^(n-1)
  ```
  where `R_n(t, h) := (t+h)^n - t^n - n·h·t^(n-1)`. The recurrence is pure ring algebra (no
  ℂ-specific structure beyond commutativity); the inductive step combines triangle
  inequality on the recurrence + `pow_le_pow_left₀` for `‖t‖^(n-1) ≤ (‖t‖+‖h‖)^(n-1)` +
  the algebraic identity
  ```
  n(n-1)/2 + n = n(n+1)/2
  ```
  yielding the bound coefficient `((n+1)·n)/2 = ((n+1)·((n+1)-1))/2` for the successor.
  Case-split inside the succ branch: n=1 (degenerate, IH gives 0) handled via
  `push_cast; ring_nf; nlinarith`; n≥2 via `n = k+2` substitution and explicit subtraction
  resolution + `pow_succ` rewrite + `le_of_eq; ring`.

## What we advanced but didn't complete

- Main theorem `norm_expOrbit_taylor_bound_at_t` — Helper 1 landed; Helper 2 + assembly remain.
  Specific outstanding pieces (documented in the file's NOTE comment, lines 1562-1582):
  - **Helper 2 (`shifted_taylor_summable`)**: `∑ ‖seq(m+2)‖ · R^m / m!` summable for
    `R < o.radius`. **Cannot** route through `(o.shift.shift).summable_at_smaller_radius`
    (structural radius is o.radius/4 but R can be up to 3·radius/4). Closure path: pick
    `r0 ∈ (R, o.radius)`, let `q := R/r0 ∈ [0, 1)`, then
    ```
    ‖seq(m+2)‖ · R^m / m! = ((m+1)(m+2)·q^m / r0²) · ‖seq(m+2)‖ · r0^(m+2) / (m+2)!
    ```
    The right factor is summable (shifted r0 series via `summable_nat_add_iff 2`); the left
    factor `(m+1)(m+2)·q^m` is summable (polynomial × geometric via
    `summable_pow_mul_geometric_of_norm_lt_one`), hence bounded by tsum. Apply
    `Summable.of_nonneg_of_le`.
  - **Main assembly**: expand LHS as tsum, apply Helper 1 per-term, factor ‖h‖²,
    define C := (1/2) · tsum from Helper 2.
- Attempted Helper 2 in iter 2 but reverted: surface-level Lean tactics (`le_tsum` doesn't
  exist by that name; `div_le_div_iff` isn't quite the lemma; an embedded sorry remained for
  the inequality manipulation). Kept iter 1 (Helper A only) as the clean atomic landing.

## What worked / what didn't

**Worked.** The induction strategy on Helper A was much cleaner than the alternative I started with —
direct binomial expansion via `add_pow` + binomial coefficient inequality `C(n, m) ≤ n(n-1)/2 · C(n-2, m-2)`.
That earlier attempt accumulated ~200 LOC of `Finset.sum_range_succ_comm` + `Nat.choose` manipulations
that didn't simplify cleanly with `simp` or `ring`. The recurrence approach is ~75 LOC, mostly
mechanical, and the ring tactic handles the algebraic identity in one step.

**Didn't work** (and was instructive). Three failed sub-paths:
- **Path A: Translation orbit** — Build `o.translate t : AnalyticOrbit T (o.expOrbit t)` such that
   `o.translate.expOrbit h = o.expOrbit (t+h)`, then apply `norm_expOrbit_sub_first_two_le` to
   `o.translate` at `h`. **Rejected** because `o.expOrbit t` is generally NOT in `T.domain` (the
   submodule isn't closed in `H`), so the translate orbit's `seq_in_domain` field can't be filled.
- **Path B: Direct binomial bound, loose** — Use `(t+h)^n - t^n - n h t^(n-1) = ∑_{k≥2} C(n, k) h^k t^(n-k)`,
   bound via `|x^a y^b| ≤ (|x|+|y|)^(a+b)`. Yields `∑_{k≥2} C(n, k) · (‖t‖+‖h‖)^(n-2) = (2^n - 1 - n) · (‖t‖+‖h‖)^(n-2)`.
   **Rejected** because the `2^n` factor forces summability only at `2(‖t‖+‖h‖) < o.radius`, i.e.,
   `‖t‖+‖h‖ < o.radius/2` — fails under existing hypothesis allowing up to 3·radius/4.
- **Path C: Mathlib's Taylor.lean** — Use `taylor_mean_remainder_lagrange` for ℝ → ℝ. **Rejected**
   because adapting to ℂ → ℂ requires line restriction + Bochner integration setup.

**Why the tight `n(n-1)/2` bound matters.** The tight coefficient (vs. loose `2^n`) gives the
summability condition `‖t‖+‖h‖ < o.radius` (matching existing hypothesis) vs. the loose
`‖t‖+‖h‖ < o.radius/2` (would force tighter hypothesis). The tight bound comes from observing
`C(n, m) ≤ (n(n-1)/2) · C(n-2, m-2)` for `m ≥ 2` (since `m(m-1) ≥ 2`), then reorganizing the
m≥2 tail as `(n(n-1)/2) · (binomial sum)^(n-2)`. The recurrence proof bypasses this by
exhibiting the same coefficient directly via induction.

## Proof patterns discovered

**Pattern: recurrence-based Taylor remainder.** For bounding `f(t+h) - f(t) - h·f'(t)` where
`f(z) = z^n`, the algebraic recurrence
```
R_{n+1}(t, h) = (t+h) · R_n(t, h) + n · h² · t^(n-1)
```
combined with induction gives the tight `n(n-1)/2` coefficient without binomial expansion.
The recurrence is pure ring-arithmetic (derivable from `(t+h)^(n+1) = (t+h)·(t+h)^n + ring`).
**When to apply:** any time you need a Taylor remainder bound for monomials in a commutative
ring, and `add_pow` + binomial coefficient manipulation feels heavy. **Key step:** the
inductive coefficient sum `n(n-1)/2 + n = n(n+1)/2` is the critical algebraic identity.

**Pattern: substitute-to-eliminate-Nat-sub.** When a proof involves `n - 1`, `n - 2` etc. in
ℕ-subtraction (truncated to 0), explicit case splits + `obtain ⟨k, rfl⟩ : ∃ k, n = k + 2` make
all subtractions concrete (`(k+2)-1 = k+1`, etc.). Combined with `simp only [Nat.add_sub_cancel,
show ... from by omega]` + `push_cast`, the goal becomes pure polynomial arithmetic in `k`.

## Difficulty calibration

- `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t`: rated HARD, actual HARD across multiple sessions.
  Helper 1 alone took ~600k tokens this session (analysis + 5 build iterations to fix surface
  errors). Helper 2 + assembly estimated 100-150 LOC additional, similar difficulty tier.

## Literature

- **Nelson 1959** / **Reed-Simon Vol II Thm X.39** (analytic vectors, essential self-adjointness)
  — the broader retirement plan that `norm_expOrbit_taylor_bound_at_t` is Step 2 of.
- **Knuth, Concrete Mathematics** §5.1 (binomial coefficient identities) — the
  `C(n, m) ≤ (n(n-1)/2) · C(n-2, m-2)` inequality for `m ≥ 2` is standard.
- **Mathlib**: `Mathlib.Data.Nat.Choose.Sum.add_pow` (binomial theorem),
  `Mathlib.Analysis.SpecificLimits.Normed.summable_pow_mul_geometric_of_norm_lt_one`
  (polynomial × geometric summability — load-bearing for Helper 2).

## Formalization insights

The big surprise: Lean's `simp` and `ring` tactics handle the algebraic recurrence
cleanly but stumble on the binomial expansion path due to `Finset.sum` + `Nat.choose`
opacity. The recurrence approach is "shorter" not because the math is simpler (it isn't)
but because the proof has fewer rewriting hooks for the tactics to miss.

Second surprise: `ring` doesn't close `≤` goals even when LHS = RHS as polynomial
expressions. Need `apply le_of_eq; ring` pattern. (My initial `ring` invocation at the
end of the n≥2 case failed because the goal was `x ≤ x`, syntactically — `ring` only
closes equalities. The fix was explicit `le_of_eq`.)

Third: the existing `(o.shift.shift).radius = o.radius/4` is structurally HALF-of-HALF, not
the true radius of convergence. To extend summability beyond `o.radius/4`, must use
`o.summable_at_smaller_radius` at a deliberately-chosen `r0` and bridge via polynomial-times-
geometric. This is the same bridge Mathlib uses for derivatives of analytic series (e.g.,
`hasFPowerSeriesOnBall.hasDerivAt`); we're replicating it inline because our `AnalyticOrbit`
abstraction sits below `FormalMultilinearSeries`.

## In plain language
When a square's side grows from t to t+h, the tidy straight-line guess for the extra area is the two thin edge strips, but the true extra area also has a little corner tile of size h-squared that the guess quietly misses. This session nailed down a firm ceiling on that missed leftover for any power t-to-the-n, showing the gap between t^n and its linear estimate never exceeds a set amount that shrinks like the square of the small step h. And it built that ceiling rung by rung on a ladder (proof by induction), where each new rung reuses the leftover from the rung below plus one fixed extra tile.
Analogy confidence: 80/100

## How this connects to the mass gap

`AnalyticVector.lean` is charter Layer 1 (functional analysis foundations) and the in-house
build target for retiring `nelson_analytic_vector_ess_self_adjoint_axiom` — Nelson's theorem
that "symmetric on a dense set of analytic vectors → essentially self-adjoint." That's the
standard route from "field operators are symmetric on Schwartz states" to "field operators
have unique self-adjoint extensions," which then feeds Stone's theorem (unitary time
evolution) and the spectral theorem (mass gap predicate definition). Closing Step 2 (the
general-t first-derivative path) is a prerequisite for Step 3 (`e^{itT}` curve C^∞
differentiability), which is Step 4 (closability), which is Step 5 (Stone reconstruction).
Each step retires a sub-axiom of the Nelson plan.

## What should happen next

1. **Land Helper 2 (`shifted_taylor_summable`)** — `~50-70 LOC`. Use polynomial-times-geometric trick.
   Key Mathlib lemma: `summable_pow_mul_geometric_of_norm_lt_one`. Inequality `le_tsum'`
   (or `Summable.tsum_le_tsum` variant) for bounding individual terms by tsum.
2. **Land main assembly for `norm_expOrbit_taylor_bound_at_t`** — `~50-70 LOC` once Helper 2 is in.
   Expand LHS via `tsum_congr` + Helper 1 per-term + `norm_tsum_le_tsum_norm` + factor ‖h‖² out.
3. **Step 3 of Nelson plan**: `(d/dt)^k expOrbit = T^k expOrbit` (iterated derivative). With
   Step 2 closed, Step 3 follows by repeated application of `hasDerivAt_expOrbit_general`.

## Open questions

- The structural `(o.shift).radius = o.radius/2` is halve-each-time, but the *true* radius
  of convergence of the shifted series is the same as the original. Should `AnalyticOrbit`
  carry the "true" radius via an alternative constructor, to avoid the bridge-via-r0
  pattern? Probably YAGNI — the bridge is ~10 LOC each time and only appears in derivative
  proofs.

## Sorry status changes

- Open: 5 → 5 (unchanged; Helper A is a new sub-lemma, not a sorry-closer)
- Done: 800 (Helper 1 adds 1 sorry-free declaration; not yet counted as it's `private`)
- Stuck: 3 (paper-§8 permanent admissions, unchanged)

## Session audit

- Build: clean (8533 jobs)
- Integrity: 23 dimensions PASS expected per `make end`
- Honest-count: unchanged (Helper A is genuine, no axiom-discharge)

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (+118/-25 in iter 1, +22/-2 in iter 2)
  - Added `cpow_taylor_remainder_pointwise` (~75 LOC)
  - Updated `norm_expOrbit_taylor_bound_at_t` NOTE comment with closure roadmap (~22 LOC)

## Activity log highlights

- s445 iter 1 strategy event: "Attack Taylor-2 bound: helper A (pointwise binomial Taylor
  remainder) + helper B (summability) + main assembly"
- s445 iter 1 attempt log: statement verification ✓, decomposition strategy
- s445 iter 1 discovery event: Helper A landed sorry-free, ~75 LOC
- s445 iter 2: attempted Helper B, reverted due to surface bugs + embedded sorry

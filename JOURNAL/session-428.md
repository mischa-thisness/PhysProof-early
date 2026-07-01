# Session 428 — 2026-05-07

## Goal

Iter-7 of the autonomous loop. Briefing reported regime LAND
(unchanged from iters 2-6). With the AnalyticVector arc operationally
complete (s423-427), iter-7 *begins* the actual Nelson-axiom retirement
work — step 1 of the 5-step ~360 LOC plan documented in iter-2's
file docstring: power-series convergence on the orbit. ~30 LOC,
no new axioms, builds toward eventual discharge of the named axiom.

## What we landed

One file extended (~50 new LOC including docstring), no new axioms,
one new sorry-free lemma, plus a small API refactor (relax helper
to `0 ≤ r`).

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.summable_complex_smul` (lemma, ~15 LOC body):
  for `o : AnalyticOrbit T x` and `t : ℂ` with `‖t‖ < o.radius`,
  the formal series `∑ tⁿ / n! • o.seq n` is absolutely summable
  in `H`. Proof: `Summable.of_norm`, then unfold `norm_smul +
  norm_div + norm_pow + RCLike.norm_natCast` to reduce to
  `Summable (fun n => ‖seq n‖ * ‖t‖^n / n!)`, which closes by
  `summable_at_smaller_radius` at `r = ‖t‖` (using
  `‖t‖ ≥ 0` from `norm_nonneg` and `‖t‖ ≤ o.radius` from `ht.le`).
- API refactor of `summable_at_smaller_radius`: relaxed precondition
  `0 < r` → `0 ≤ r`. The helper's underlying proof
  (`pow_le_pow_left₀`, `Summable.of_nonneg_of_le`) works fine for
  `r = 0`, and the relaxation is needed for the `t = 0` edge case
  of the new partial-sum lemma. Updated the two call sites in
  `AnalyticOrbit.add` to use `hr_pos.le` instead of `hr_pos`.
- Removed `private` from the helper. Now publicly accessible as
  `AnalyticOrbit.summable_at_smaller_radius`. It's called by both
  `AnalyticOrbit.add` (iter-4) and `AnalyticOrbit.summable_complex_smul`
  (iter-7), so a public API entry is justified.

**This is step 1 of 5 in the Nelson retirement plan** documented
in iter-2's file docstring. The remaining steps:

1. ✓ **(this iter)** Power-series convergence on the orbit.
2. `e^{itT} x` curve `C^∞`-differentiable on the analytic-vector
   core (~120 LOC).
3. Closability/boundedness of partial sums on the dense core (~60 LOC).
4. Stone reconstruction → essentially self-adjoint (~80 LOC).
5. Finite-dim test instance (~20 LOC).

## What we did NOT prove

- **Steps 2-5 of the Nelson retirement plan**. Multi-iteration arc;
  step 2 alone is ~120 LOC of differentiable-curve construction.
- **Discharge of `nelson_analytic_vector_ess_self_adjoint_axiom`**.
  Still an axiom; this iteration produces one of the building
  blocks but not the retirement itself.

## Difficulty calibration

`AnalyticOrbit.summable_complex_smul`: rated easy, actually easy —
~25 minutes predicted for the partial-sum lemma plus the helper
relaxation; actual ~25 minutes including one small
elaborator friction — `t^n / fact_n • seq n` parses as `t^n / (fact_n • seq_n)`
because `•` has higher precedence than `/`. Fix: explicit parens
`(t^n / fact_n) • seq n`. 30-second fix once the error message
named the issue (`HDiv ℂ H` synthesis failure).

The helper relaxation was straightforward — `pow_le_pow_left₀` takes
`0 ≤ a`, so the proof works for any nonneg base. The two call sites
needed `hr_pos.le` instead of `hr_pos`.

## What worked

- **Relaxing the helper rather than case-splitting.** The natural
  way to handle the `t = 0` edge case in the partial-sum lemma is
  to allow `r = 0` in the helper. Cleaner than splitting `t = 0`
  vs `t ≠ 0` in the new lemma. The relaxation costs nothing — the
  underlying proof works for `0 ≤ r` directly.
- **`Summable.of_norm` as the entry point.** Reducing complex-vector
  summability to absolute summability of the norm is the standard
  recipe. Mathlib's `Summable.of_norm` handles the conversion;
  the rest of the proof works in ℝ where the helper applies.
- **`RCLike.norm_natCast` for the factorial cast.** The factorial
  enters as `(Nat.factorial n : ℂ)` in the summed term; the norm
  of this complex-cast natural is the real cast. Mathlib's
  `RCLike.norm_natCast` (registered for any RCLike instance,
  including ℂ) handles this in one rewrite.

## Proof patterns

- **Complex partial-sum summability via norm reduction.** For a
  complex-scalar power series `∑ aₙ • vₙ` with `aₙ : ℂ`, `vₙ : H`:
  (1) apply `Summable.of_norm`; (2) `norm_smul` the term to
  `‖aₙ‖ * ‖vₙ‖`; (3) compute `‖aₙ‖` for the specific scalar shape
  (here `tⁿ / n!` reduces to `|t|ⁿ / n!`); (4) compare against a
  known summable bound (here `summable_at_smaller_radius`).
- **Helper API relaxation when adding a downstream caller.** When
  a new caller needs slightly weaker preconditions than the
  existing helper, relax the helper's signature instead of
  case-splitting in the caller. The two existing call sites can
  usually upgrade trivially (`hr_pos.le` instead of `hr_pos`).
- **Operator precedence on `/` vs `•`.** `•` (`HSMul`, prec 73) is
  HIGHER than `/` (`HDiv`, prec 70). So `a / b • v` parses as
  `a / (b • v)`. Use explicit `(a / b) • v` to bind the division
  first. Reusable warning for any complex-scalar smul expression.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 sorry-free lemma.

## What we proved

- `AnalyticOrbit.summable_complex_smul` — step 1 of the Nelson
  retirement plan. The orbit's formal series converges absolutely
  in `H` for every complex scalar within the radius.

Plus an API refactor (helper relaxation, `private` → public)
that's behaviorally identical for existing callers.

## What we advanced

- Charter Layer 1: AnalyticVector.lean now has the first concrete
  building block of the Nelson axiom retirement. The 5-step plan
  is 1/5 done in terms of structurally-accessible steps.
- The orbit-data structure has now produced its third reusable
  consumer: `AnalyticOrbit.add` (iter-4), `analyticSubmodule`
  (iter-5), `AnalyticOrbit.summable_complex_smul` (iter-7). The
  abstract orbit-data choice is paying off — each new step uses
  the same data type without revisiting domain bookkeeping.

## Formalization insights

The `Summable.of_norm` reduction is a clean separator between the
"complex-vector" question (does the series converge?) and the
"real-scalar" question (does the absolute series converge?). The
absolute series after `norm_smul + norm_div + norm_pow +
RCLike.norm_natCast` is structurally identical to the orbit's
real-valued `series_summable` at the smaller radius. The bridge
from one to the other is a one-line `funext` rewrite + an
existing helper application.

The `(t^n / fact_n) • seq_n` vs `t^n / (fact_n • seq_n)` parsing
difference is a recurring footgun in Lean 4 formalizations of
power series. The error surfaces as `HDiv ℂ H` (Lean trying to
divide a complex scalar by a Hilbert-space vector), which is
sufficiently weird to identify the issue quickly. Worth knowing
as a precedence trap.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-6 (predecessor work).
- Mathlib's `Summable.of_norm`, `RCLike.norm_natCast`, `norm_smul`,
  `norm_div`, `norm_pow`.
- The Nelson retirement plan in AnalyticVector.lean's docstring
  (introduced iter-2 s423).

## In plain language
Imagine building a shape by laying down an endless string of nudges, one after another, where each nudge points some direction and each is much shorter than the last (a factorial in the denominator makes them shrink faster than the operator's reach can grow them). This session proves that this never-ending zig-zag actually settles at one definite spot instead of drifting off forever. The trick: throw away every nudge's direction and just add up their lengths like measuring out ribbon end to end — if the total ribbon is finite, the wandering path has to come to rest. And that pile of lengths lines up exactly with a slightly-shorter version of the walk already known to add up, so the whole thing lands.
Analogy confidence: 86/100

## Open questions

- **What's the right scope for step 2?** The retirement plan
  estimates step 2 (`e^{itT} x` curve `C^∞`-differentiable) at
  ~120 LOC. That's a multi-iteration arc by itself: define the
  partial-sum-as-function-of-`t`, prove pointwise convergence
  uniformly on compact sub-intervals, prove differentiability of
  the limit, identify the derivative. Could be split into (a)
  define the partial-sum function and prove it converges
  pointwise (~40 LOC), then (b) prove differentiability (~80 LOC).
- **Should I keep going or pivot?** Seven iterations on Layer 1
  this session, six of them on the same file. Token budget
  permits more, but variety might be worth pursuing — the
  directive-audit.py supersession-aware filter (5 lines, side-
  quest) or a different Layer entirely.

## Audience

What this iteration built: the first algebraic step toward proving
that a symmetric Hamiltonian with a dense core of analytic vectors
generates a one-parameter unitary group. The mathematical content
is short: given a vector `x` whose orbit norms grow slower than
`n!/r^n` for some `r > 0`, the partial sums of `e^{itT} x =
∑ (it)^n/n! T^n x` form a Cauchy sequence in `H` for any complex
`t` within `r`. The Lean content is ~30 LOC: reduce to absolute
summability, compute the norm, reduce to the orbit's existing
summability at a smaller radius, apply the helper.

This is the load-bearing summability fact at the head of the
Nelson retirement. Steps 2-5 will use it: step 2 builds the curve
`t ↦ U(t) x` from the partial sums; step 3 bounds `U(t)` to a
candidate unitary; step 4 invokes Stone's theorem on the resulting
one-parameter unitary group. None of the later steps work without
this iteration's summability — and now it's there.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean (one elaborator fix on `/` vs `•`
  precedence, 30 seconds).
- File now: 1 axiom + 1 structure + 5 defs + 11 lemmas (one new),
  ~514 LOC, sorry-free.

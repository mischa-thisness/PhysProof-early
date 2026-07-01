# Session 432 — 2026-05-07

## Goal

Iter-1 of the new autonomous-loop run after make loop-end + make
loop-start. Nelson retirement state at session start: step 1 ✓
(s428) + step 2 carrier/boundary/ℂ-linearity ✓ (s429-431);
remaining: step 2 differentiability + steps 3-5. This iteration
adds the *norm bound* on `expOrbit` — a step-3 prerequisite that
will be load-bearing for the closability argument. Pure proof
work, no new axioms, ~30 LOC.

## What we landed

One file extended, no new axioms, one new sorry-free lemma.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.norm_expOrbit_le` (lemma, ~30 LOC):
    For analytic orbit `o`, `t : ℂ` with `‖t‖ < o.radius`:
        `‖o.expOrbit t‖ ≤ ∑' n, ‖o.seq n‖ * ‖t‖^n / n!`
  Proof: `unfold expOrbit` to expose the tsum; build a
  `Summable (norm of summands)` witness via the
  `summable_at_smaller_radius` helper at `r := ‖t‖`; apply
  `norm_tsum_le_tsum_norm` to get `‖tsum f‖ ≤ tsum ‖f‖`;
  `funext` rewrite the absolute series into canonical form via
  `norm_smul + norm_div + norm_pow + RCLike.norm_natCast`.
  Calc-mode chain closes.

This is the load-bearing fact for step 3 (closability/boundedness).
The right-hand side `∑' n, ‖seq n‖ * ‖t‖^n / n!` is itself summable
(`summable_at_smaller_radius`), so the inequality bounds
`‖expOrbit o t‖` by a *finite* real number, exhibiting the
candidate `U(t)` family as norm-bounded on the dense analytic-vector
core. Future iterations refine this into a uniform-in-orbit bound
suitable for the bounded extension to all of H.

## What we did NOT prove

- **Differentiability of `t ↦ o.expOrbit t`** (rest of step 2).
- **Step 3 closability** — the bound proved here is the prerequisite,
  not the closability statement itself. Closability needs the
  candidate `U(t)` extended from the dense core to a bounded
  operator on H — that's where the inequality starts paying out.
- **Steps 4-5**.

## Difficulty calibration

Predicted: rated EASY (~25 minutes for the norm bound). Actual:
~20 minutes. Build clean on first try. The proof structure was
mechanical: tsum unfold → norm-of-summand rewrite → summability
witness → `norm_tsum_le_tsum_norm` → calc-chain close.

The main scaffolding decision: pull the `h_norm_eq` rewrite out
as a `have`-bound helper so it could be reused both for the
summability witness AND for the calc-chain closing step. Without
the shared helper, both occurrences would recompute the same
norm-equality.

## What worked

- **Reusing iter-7's `h_norm_eq` pattern.** Iter-7 (`summable_complex_smul`)
  computed `‖(t^n / n!) • seq n‖ = ‖seq n‖ * ‖t‖^n / n!` via
  `norm_smul + norm_div + norm_pow + RCLike.norm_natCast + ring`.
  Iter-1 of the new run uses the SAME computation in two places.
  Naming it as a `have h_norm_eq` and reusing it kept the proof
  clean.
- **`norm_tsum_le_tsum_norm` for the bound.** Mathlib's
  `norm_tsum_le_tsum_norm (hf : Summable fun i => ‖f i‖) :
  ‖∑' i, f i‖ ≤ ∑' i, ‖f i‖` — the direct API for "norm of a
  Hilbert-space-valued tsum is bounded by the tsum of norms",
  conditional on absolute summability. Single-line application.
- **Calc-mode for the inequality chain.** Two-step calc:
    `‖tsum f‖ ≤ ∑' ‖f n‖ := norm_tsum_le_tsum_norm`
    `_ = ∑' (canonical form) := by rw [h_norm_eq]`
  Cleaner than chaining `le_trans` + `Eq.le`.

## Proof patterns

- **Norm bound on a Hilbert-space-valued tsum.** When `expOrbit`-style
  function is defined as a tsum over a normed-vector-space target,
  the recipe for `‖f t‖ ≤ (real bound)` is:
  (1) absolute-summability witness via the orbit's smaller-radius
  helper;
  (2) `norm_tsum_le_tsum_norm` for `‖tsum f‖ ≤ tsum ‖f‖`;
  (3) funext rewrite of `‖f n‖` to the canonical form via the
  same `norm_smul + norm_div + norm_pow + norm_natCast` chain
  used in step 1's summability proof;
  (4) calc-chain close.
- **Shared `h_norm_eq` helper for double-use.** When the same
  norm-equality appears both in a summability hypothesis AND in
  the goal's RHS, define it once as a `have` and reuse via `rw`.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 sorry-free lemma.

## What we proved

- `AnalyticOrbit.norm_expOrbit_le` — the operator norm of
  `expOrbit o t` is dominated by the absolute-summable real series.

## What we advanced

- Charter Layer 1: AnalyticVector.lean now has the norm bound on
  `expOrbit` — the step-3 prerequisite. Combined with iter-9-10's
  ℂ-linearity in the orbit, the candidate `U(t) : H → H` (via
  orbit-mapping) has both linearity AND norm-bounded image. The
  next missing piece is the boundedness *constant* (uniform in
  the orbit at fixed `t`).
- Nelson retirement progress: step 1 ✓ + step 2 carrier ◐ + step 3
  prerequisite (norm bound) ✓.

## Formalization insights

The bound `‖expOrbit o t‖ ≤ ∑' n, ‖seq n‖ * ‖t‖^n / n!` is *not*
a uniform bound — it depends on the specific orbit's `seq` data.
For a uniform-in-orbit bound, we'd need to fix a global constant
related to the orbit's growth rate. Step 3 of the Nelson retirement
likely needs both the orbit-specific bound (this iteration) and
a uniform variant, plus a density argument that the dense core's
bounds extend to all of H by closability.

`norm_tsum_le_tsum_norm` requires `Summable (fun i => ‖f i‖)` —
absolute summability — not just `Summable f`. For `expOrbit`, the
absolute summability is exactly what `summable_complex_smul`
proves (it goes through `Summable.of_norm` and the norm equation).
So the absolute-summability witness can be reused.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-10 (predecessor work).
- Mathlib's `norm_tsum_le_tsum_norm`, `norm_smul`, `norm_div`,
  `norm_pow`, `RCLike.norm_natCast`.

## In plain language
Picture a walk stitched together from infinitely many little steps, each pointing in its own direction. This session proves the plain fact that the straight-line distance from where you started to where you finish can never be longer than the total amount of ground you actually covered, step by step. And because each step is dramatically shorter than the one before it (the step lengths are divided by ever-bigger factorials), that grand total of ground covered adds up to a single finite number — so however the directions twist and turn, you always end up within a fixed, computable radius of home.
Analogy confidence: 88/100

## Open questions

- **What's the right form of the uniform-in-orbit bound?** The
  current bound is orbit-specific. A uniform bound would say:
  for any analytic vector `x` in the dense core, `‖U(t) x‖ ≤
  C(t) · ‖x‖` for some constant `C(t)` depending only on `t` and
  the global growth rate of orbits. This is what closability
  needs. Probably ~50 LOC.
- **Differentiability vs closability — which next?** Both step
  2 (differentiability) and step 3 (closability) have prerequisites
  in place. They're somewhat independent — differentiability is
  the analytical structure of the curve; closability is the
  boundedness/extension structure. Picking one to push next.
- **Mathlib HasFPowerSeriesAt investigation still pending.** For
  differentiability, this might be the cleanest entry. ~80 LOC
  if the formal series fits Mathlib's `FormalMultilinearSeries`
  shape.

## Audience

What this iteration built: a quantitative bound on the candidate
`e^{itT} x` evolution. Take any analytic vector `x` and any
complex parameter `t` inside the radius of convergence; the norm
of `e^{itT} x` is bounded by an explicit, summable real number
(the absolute series of orbit norms times powers of `‖t‖`,
divided by factorials).

In physics: the candidate time-evolution operator `U(t)` has
finite norm on every analytic-vector input. This is the
prerequisite for arguing `U(t)` extends to a bounded operator on
the full Hilbert space (closability), which is the prerequisite
for invoking Stone's theorem to identify `U(t) = e^{itT̄}` for the
self-adjoint closure. The chain is: norm-bound → uniform-bound →
density-extension → closability → Stone → essentially-self-adjoint.
This iteration is link 1 in that chain.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean on first try.
- File now: 1 axiom + 1 structure + 6 defs + 16 lemmas (one new),
  ~660 LOC, sorry-free.

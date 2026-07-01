# Session 430 — 2026-05-07

## Goal

Iter-9 of the autonomous loop. Briefing reported regime LAND
(unchanged). Continue Nelson retirement step 2: with the carrier
definition `expOrbit` + boundary-value sanity (iter-8) in place,
this iteration adds an *additivity* compatibility lemma — the
evolution map plays well with the orbit-add operation. Pure proof
work, no new axioms, ~30 LOC.

## What we landed

One file extended (~30 new LOC), no new axioms, one new sorry-free
lemma.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.expOrbit_add` (lemma, ~25 LOC):
    For analytic orbits `a, b` and `t : ℂ` inside both convergence
    radii (`‖t‖ < a.radius` and `‖t‖ < b.radius`):
        `(a.add b).expOrbit t = a.expOrbit t + b.expOrbit t`.
  Proof: unfold `(a.add b).seq n = a.seq n + b.seq n` by definition,
  use `smul_add` to split the term-wise series into two summed
  series, apply `HasSum.add` on the two individual `hasSum_expOrbit`
  results, then `HasSum.tsum_eq` to discharge the tsum equality.

This shows the orbit-evolution map is a *homomorphism* with respect
to orbit addition (when the parameter `t` is inside both radii) —
a semi-group-flavored property. Sets up future iterations where
linearity properties of `t ↦ expOrbit o t` need to be combined with
the orbit-level subspace structure (iter-3-5's smul + add closures
+ Submodule lift).

## What we did NOT prove

- **Differentiability of `t ↦ o.expOrbit t`**. The remaining ~80 LOC
  of step 2. The natural next iteration target.
- **Derivative formula `(d/dt) expOrbit o t = T (expOrbit o t)`** —
  step 2's culminating identity. Needs the shifted-orbit construction
  (which has its own subtle radius-shrinkage issue) plus Mathlib's
  `HasDerivAt`-flavored differential calculus on tsums.
- **Steps 3-5 of the Nelson retirement plan**.

## Difficulty calibration

- `AnalyticOrbit.expOrbit_add`: rated EASY, actually EASY — ~25 minutes
including the `funext` + `smul_add` distribution step and the
`unfold expOrbit` + `HasSum.tsum_eq` discharge; build clean on first try.

The proof structure unfolded directly: (a) build a function-equality
witness via `smul_add`; (b) rewrite the goal's tsum function under
that equality; (c) the rewritten function has obvious `HasSum` from
`HasSum.add`; (d) `tsum_eq` closes.

## What worked

- **Reusing iter-4 + iter-8 results.** The `(a.add b).seq n =
  a.seq n + b.seq n` is `rfl` by `AnalyticOrbit.add`'s seq field
  definition (iter-4). The `hasSum_expOrbit` for each orbit is
  iter-8's lemma. Composing them with `HasSum.add` and
  `HasSum.tsum_eq` is the proof.
- **`show ...` for guiding `rfl`-equal subtype work.** When the goal
  involves `(a.add b).seq n` and I want to expose `a.seq n + b.seq n`,
  `show (...) • (a.seq n + b.seq n) = ...` makes the equality
  explicit. Lean's elaborator then matches up via the `add` def.

## Proof patterns

- **Tsum-additivity over an orbit-additive operation.** When two
  pieces of data combine via term-wise sum (here: orbit `seq` field),
  and each piece's tsum is known, the combined tsum equals the sum
  of individual tsums via:
    funext + smul_add (or the relevant distributive law)
    → HasSum.add on the rewritten function
    → HasSum.tsum_eq to close the goal.
  Reusable for any "tsum of a structurally additive sequence".

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 sorry-free lemma.

## What we proved

- `AnalyticOrbit.expOrbit_add` — `(a.add b).expOrbit t = a.expOrbit t
  + b.expOrbit t` for `‖t‖` inside both radii.

## What we advanced

- Charter Layer 1: AnalyticVector.lean now has the additivity
  compatibility for the orbit-evolution map. Combined with iter-8's
  `expOrbit` definition and `expOrbit_zero`, the API is taking
  shape: definition → boundary value → additivity. Linearity in
  the orbit (smul side) is naturally next, then differentiability
  in `t`.
- Nelson retirement progress: still 1.5 of 5 steps. The additivity
  lemma is auxiliary for step 2 but doesn't bring the differentiability
  fully into hand.

## Formalization insights

The `(a.add b).seq n = a.seq n + b.seq n` identity is `rfl` by
construction — iter-4's `AnalyticOrbit.add` defined `seq n :=
a.seq n + b.seq n`. So the `funext` + `show` chain in the proof
is just to expose the `rfl` to the elaborator. No real proof work
on the seq side; all the substance is on the tsum/HasSum side.

`HasSum.tsum_eq` is the standard "convert HasSum to tsum equality"
bridge. Combined with `unfold expOrbit` (which exposes the tsum
shape on the LHS), this is a one-line discharge after the function
equality is in place.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-8 (predecessor work).
- Mathlib's `HasSum.add`, `HasSum.tsum_eq`, `smul_add`.

## In plain language
Picture two separate audio tracks and one echo effect you dial in with a knob t. This session proved that mixing the two tracks together and then running the echo produces exactly the same output as running the echo on each track by itself and then mixing the results — the effect distributes cleanly over the mix. The one caveat, matching the math's "t inside both radii of convergence," is that the knob has to stay within each track's safe range for the guarantee to hold.
Analogy confidence: 80/100

## Open questions

- **Should I add `expOrbit_smul`** (orbit-smul compatibility,
  `(o.smul c).expOrbit t = c • o.expOrbit t`)? Symmetric to
  `expOrbit_add`. ~15 LOC. Not strictly needed for the Nelson
  proof, but completes the orbit-API symmetry. Could fit a
  ~10-minute iter-10 if I want to ship the symmetric pair.
- **Differentiability path**: Mathlib has `HasFPowerSeriesAt`
  for analytic functions defined by formal power series. For our
  `expOrbit`, the formal series is `∑ (t^n / n!) • seq n`. If
  this fits Mathlib's `FormalMultilinearSeries` shape, the
  analyticity-implies-differentiability chain might be a clean
  invocation. Worth investigating before attempting the manual
  proof.

## Audience

What this iteration built: the combined evolution of two analytic
vectors equals the sum of their individual evolutions, when the
parameter `t` is inside both radii of convergence. In physics
language: time-evolving the sum of two "well-behaved" states
gives the sum of the individually time-evolved states — the
basic linearity property the operator-exponential has to satisfy.

Mathematically simple, formally a clean composition of iter-4's
orbit-add construction, iter-8's `hasSum_expOrbit`, and Mathlib's
`HasSum.add` + `HasSum.tsum_eq`. The lemma is a building block
toward the full Nelson retirement: any algebraic property of
analytic-vector evolution will need this kind of compatibility
between orbit operations and the evolution map.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean on first try.
- File now: 1 axiom + 1 structure + 6 defs + 14 lemmas (one new),
  ~579 LOC, sorry-free.

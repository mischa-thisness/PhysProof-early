# Session 863 — 2026-08-20 (the timetable was the thing in the way)

## Goal

s862 proved that reparametrisation buys the endpoint-rest condition and then
said, loudly, that no `φ` in this tree satisfies the hypotheses at any `T > 0` —
the only inhabitant was `reparam_floor_witness` at `T = 0`, where the two
endpoint conditions collapse into a single proposition. Supplying that witness
was the single named brick left in s856's item, and it was this session's whole
target.

**Outcome:** built, unconditional, pure kernel. s856's item is closed across
s861–s863: the rest class is **stable** (s861) and **reachable** (s863). 8 new
declarations. Full build clean.

## What we proved

- `restSchedule T ε t = T * Real.smoothTransition ((t - ε) / (T - 2ε))` — the
  schedule, as **a single smooth expression with no case split at all**. The
  flat stretches at the two ends are not glued on; they are where the
  transition already is constant.
- `restSchedule_zero` / `restSchedule_end` — `φ 0 = 0` and `φ T = T`, from
  `smoothTransition.zero_of_nonpos` and `.one_of_one_le`.
- `restSchedule_mapsTo` — `[0, T] → [0, T]`, from `.nonneg` and `.le_one`.
- `restSchedule_hasDerivAt` — differentiable everywhere with the stated speed;
  the chain rule over one expression, with no seam and no one-sided cases.
- `restScheduleDeriv_restsAtEnds` — the schedule comes to rest at both ends,
  via `EventuallyEq.deriv_eq` on the two open rays.
- `exists_restSchedule` — the witness.
- `exists_reparam_into_restingCoeffs` — **the unconditional form: every
  connection can be put at rest without changing its transport.**
- `restSchedule_climbs` — at `T = 3`, `ε = 1` the schedule runs `0 → 3` and sits
  strictly between at the midpoint, so the witness is not a constant map and
  the s862 floor is a footnote rather than the only inhabitant.

## What we advanced but didn't complete

- **The `2ε < T` side condition earned its keep, and that is the session's
  nicest connection.** s862 proved it *necessary* (`restsAtEnds_covers_of_lt`:
  below it, the two rest windows cover `[0, T]` and the speed vanishes
  identically). Here it turns out to be exactly what makes the construction
  *work* — it puts both rest windows **strictly** outside `[0, 1]`. Strictness
  is the whole point: `smoothTransition` takes the *value* `0` at `x = 0` too,
  but only on the open ray is it locally constant, and local constancy is what
  makes the **derivative** vanish rather than merely the value. A constraint
  derived as an obstruction turned out to be the enabling hypothesis.
- **Ambrose–Singer and the algebra remain unbuilt.** This closes the *analysis*
  side of what a holonomy group needs. Collecting the transports into a group
  over the rest class is the algebra step; connecting curvature to holonomy is
  Ambrose–Singer. Neither was touched, and no curvature appears anywhere in
  this session.
- **`prop-2026-08-20-003` / `-004`** still await decisions.
- **`detect-kernel-trust-extension`'s import-graph fixture** is still the one
  `pexp-859-01` instance a fixture addition cannot fix.

## What worked / what didn't

**Worked: reading the obstruction as a specification, again.** s862 named two
candidate routes and their friction. Both were real: the bump-integral route
needs interval integrals and FTC, the piecewise flat–smoothstep–flat route
needs two corners where one-sided derivatives must agree. Neither is what
landed — `Real.smoothTransition` dissolves both problems — but knowing precisely
*why* the obvious routes were expensive is what made the search for a third one
targeted rather than hopeful.

**Worked: statement verification before writing any Lean.** Four checks, all
before the first build: does `t < ε` put the argument strictly below `0`
(yes, `t - ε < 0`); does `t > T - ε` put it strictly above `1`
(yes, `t - ε > T - 2ε`); is `(T - ε)/(T - 2ε) ≥ 1` (yes iff `ε ≥ 0`); is
`0 ≤ T·st ≤ T` (yes given `T > 0`). Every one held, and the file built with
three tactic-level fixes and no restatement.

**Didn't work: `ContDiff.differentiable` with `le_rfl`.** It wants `n ≠ 0`, not
`1 ≤ n` — a signature that reads oddly (differentiability from `n ≠ 0`?) until
you notice `n` ranges over `WithTop ℕ∞` where the ordering does the work.
`by norm_num` closes it.

**Didn't work: `simp` closing the endpoint lemmas.** It normalised `(0 - ε)` to
`-ε` and then could not match the hypothesis, leaving `T = 0 ∨ -ε/(T-2ε) ≤ 0`.
Replacing `simp [...]` with an explicit `show` + `rw` is both shorter and
immune — the same lesson `docs/COERCION-DISPLAY-PATTERNS.md` records for `rw`:
when the term you have and the term the tactic wants differ only in display,
name the goal.

## Proof patterns discovered

- **AN OBSTRUCTION AND AN ENABLING HYPOTHESIS CAN BE THE SAME INEQUALITY.** `2ε < T` was derived in s862 as a *necessary condition* — below it the rest windows cover the interval and nothing can climb. In s863 it is the *sufficient* condition that makes the construction go through, because it puts the transition's argument strictly outside `[0,1]` at both windows. When a side condition falls out of an impossibility argument, try it as the hypothesis of the construction before searching for a different one: the boundary of the obstruction is often exactly the boundary of the method.
- **PREFER A GLOBALLY-DEFINED FUNCTION THAT IS ALREADY CONSTANT WHERE YOU NEED FLATNESS.** The instinct for "flat, then climbing, then flat" is to define it piecewise, and then pay for the corners where one-sided derivatives must agree. `Real.smoothTransition` is `C^∞` on all of `ℝ` and *exactly* constant outside `[0,1]`, so composing it with an affine map gives all three regimes from one expression, with the chain rule and no seam. Before writing an `if`, check whether Mathlib has a function whose flat regions are already where you want them.
- **STRICT VERSUS NON-STRICT IS THE DIFFERENCE BETWEEN A VANISHING VALUE AND A VANISHING DERIVATIVE.** `smoothTransition 0 = 0` and `deriv smoothTransition 0` is a different question. The rest condition needs the *derivative* to vanish, which needs local constancy, which needs an open neighbourhood — so the argument has to be strictly outside `[0,1]`, not merely at its edge. Any "flat near the end" hypothesis has this shape, and the place it bites is the boundary point.
- **WHEN `simp` NORMALISES THE GOAL AWAY FROM YOUR HYPOTHESIS, `show` THE GOAL BACK.** `simp [restSchedule, h]` turned `(0 - ε)` into `-ε` and stranded the hypothesis stated with `(0 - ε)`. Writing `show T * smoothTransition ((0 - ε) / (T - 2*ε)) = 0` and then `rw` is two lines, obviously correct, and does not depend on what the simp set does this month.

## Difficulty calibration

- `restSchedule` + the endpoint lemmas: rated medium (a construction), actually easy — because `smoothTransition` had already done the hard part; the estimate was for the piecewise version I did not write.
- `restScheduleDeriv_restsAtEnds`: rated medium, actually easy — `EventuallyEq.deriv_eq` with `Iio_mem_nhds` / `Ioi_mem_nhds` is four lines per side once the strictness is in hand.
- `restSchedule_hasDerivAt`: rated easy, actually easy, with one signature surprise (`ContDiff.differentiable` wanting `n ≠ 0`).
- `restSchedule_climbs`: rated trivial, actually easy — `mul_lt_mul_left` is not the iff I assumed; `mul_lt_mul_of_pos_left` is.

## Literature

- **Kobayashi, S. & Nomizu, K., *Foundations of Differential Geometry*, Vol. I (Interscience, 1963), Ch. II §4**, [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584). Parallel displacement along piecewise-differentiable curves, and the convention of reparametrising loops to start and stop at rest so the class is closed under the group operations. `exists_reparam_into_restingCoeffs` is that convention as a theorem: the reparametrisation is always available, and it does not move the endpoints.
- **Lee, J. M., *Introduction to Smooth Manifolds*, 2nd ed. (Springer, 2012), Ch. 2**, [doi:10.1007/978-1-4419-9982-5](https://doi.org/10.1007/978-1-4419-9982-5). The smooth-cutoff toolkit — Lemma 2.22's transition function is precisely `Real.smoothTransition`, built from `exp(-1/x)` glued against its reflection, and the reason it is exactly constant outside the transition interval rather than merely asymptotically so.
- **Whitney, H., "Analytic extensions of differentiable functions defined in closed sets", *Trans. Amer. Math. Soc.* 36 (1934) 63–89**, [doi:10.1090/S0002-9947-1934-1501735-3](https://doi.org/10.1090/S0002-9947-1934-1501735-3). The origin of the flat-function technique this rests on: `exp(-1/x)` vanishing to infinite order at `0` is what allows a smooth function to be *exactly* zero on a set with nonempty interior, which is the property the piecewise route has to fake with corner conditions.
- **Hartman, P., *Ordinary Differential Equations*, 2nd ed. (SIAM Classics, 2002), Ch. V**, [doi:10.1137/1.9780898719222](https://doi.org/10.1137/1.9780898719222). Change of independent variable in a linear system, the classical form of s862's `matrixLift_reparam` that this session finally instantiates.

## Formalization insights

The whole session turns on one property of `Real.smoothTransition` that is easy
to read past: it is **exactly** `0` for `x ≤ 0` and **exactly** `1` for
`1 ≤ x`, not asymptotically. That is why composing it with an affine map yields
a function with genuinely flat stretches and no corner conditions — the flatness
is inherited, not imposed. A `tanh`-shaped transition would have given the same
picture and none of the theorems, because its derivative is nowhere zero.

The second insight is about where strictness lives. `RestsAtEnds` is stated with
`t < ε` and `T - ε < t`, both strict, and I had read those as a stylistic
choice. They are load-bearing in a way that only surfaces here: at `t = ε` the
argument is exactly `0`, where `smoothTransition` has the right *value* and an
unknown *derivative*, so the strict inequality in the definition is what lets
the proof reach for local constancy. The rest condition as originally written by
s856 is exactly strong enough for the construction s863 needed and no stronger —
which is a nice thing to discover about a definition three sessions after it was
written, and an argument for stating windows with strict inequalities by
default.

Third: `Real.smoothTransition.contDiff` is stated for every `n : ℕ∞`, so
`(n := 1)` is a legitimate instantiation and `ContDiff.differentiable` then wants
`(1 : WithTop ℕ∞) ≠ 0`. The signature reads strangely — differentiability from a
non-zero smoothness index — until you notice the index type is where the real
constraint lives. Mathlib's `ContDiff` API rewards reading the *type* of `n`
before the hypothesis about it.

## In plain language

The last two sessions showed that if you walk a path on a schedule that coasts
to a stop at each end, the awkwardness at the joins disappears — and that
joining or reversing such walks keeps the property. What was missing was any
proof that such a schedule *exists*. Last session was explicit about it: the
argument was sound and had nothing to apply to except a walk of zero length.

This session builds the schedule. The trick is not to construct it in three
pieces — stand still, climb, stand still — and then argue that the pieces match
where they meet. Mathematics already has a single smooth curve that is *exactly*
flat before one point and *exactly* flat after another, with a smooth climb
between, and it is flat because of how it is built rather than because someone
glued a flat bit on. Stretching that curve across the interval gives the
schedule in one line, and every property follows from properties the curve
already has.

The pleasing part is that a constraint discovered last session as a *limit* —
the two coasting stretches must not overlap — turns out to be exactly the
condition that makes this construction work. The boundary of what is impossible
was the boundary of what the method needs.

Analogy confidence: 88/100

Breaks down where: "stretching the curve across the interval" hides that the
speed, not the position, is what has to vanish — and the picture gives no sense
of why the endpoints being fixed is what keeps the transport unchanged, which is
a separate fact about where the walk ends rather than how it is paced.

## How this connects to the mass gap

s856's item is closed, and the honest description of what that buys is narrow.
Yang-Mills is a gauge theory; the object relating curvature to a connection's
global behaviour is the holonomy group; a group needs its defining class closed
under composition and inversion, and needs an arbitrary connection to be
*expressible* in that class. s861 gave closure. s863 gives expressibility, with
a witness rather than a hypothesis.

That is the analysis side complete for this one construction. It does not prove
Ambrose–Singer, does not collect the transports into a group, does not touch
curvature, and does not narrow the gauge group toward `SU(n)`. A precondition
moved, and the next steps on this road are algebra rather than analysis.
Charter Layer 7.

## What should happen next

1. **Collect the transports over the rest class into a group.** The analysis is
   now complete for it: closure under both laws (s861), reachability (s863), and
   `restTransportSubgroup` (s857/s858) is the algebra pattern to follow. This is
   the first point at which "the holonomy of an `su(n)`-valued connection is a
   subgroup of `SU(n)`" becomes statable without softening.
2. **Ambrose–Singer** is the destination and remains unbuilt. It needs curvature
   connected to holonomy, and nothing in this arc has touched curvature.
3. **`detect-kernel-trust-extension` needs an import-graph fixture** — the
   remaining `pexp-859-01` instance, and it backs a published number.
4. **`prop-2026-08-20-003` / `-004`** are decisions, not work.
5. **`pexp-861-01` rechecks at s865.**

## Open questions

- `RestingCoeffs T ε` is indexed by a *fixed* `ε`. `exists_restSchedule`
  produces a witness for any admissible `ε`, so every `ε` with `2ε < T` gives a
  different class — and a product of transports arriving from different
  constructions need not share one. Is the right object `⋃ ε, RestingCoeffs T ε`,
  and does closure survive the union, or does the union lose the uniformity the
  seam argument used? This was asked in s861 and the construction has now made
  it concrete rather than hypothetical.
- The rest condition is stated with strict inequalities and that strictness
  turned out to be exactly what the construction needed, three sessions after it
  was written. Was that foresight, or is a strict window simply the right
  default because it is the one that survives contact with derivatives?

## Sorry status changes

None. Open 8 (7 + 1 orphaned), permanent 26, done 677. Eight sorry-free
declarations added.

## Session audit (22 dimensions)

**16/22 PASS** | 6 warnings | 0 critical (unchanged from the s863 briefing)

Manual observations:

- Full build clean, six build-gated linters green.
- All eight new declarations `assert_pure_kernel`-guarded; `#print axioms` on
  the three headline ones confirms the standard three.
- One new Mathlib import (`Analysis.SpecialFunctions.SmoothTransition`); import
  hygiene otherwise unchanged.
- Translation fidelity: `restSchedule` is Kobayashi–Nomizu's start-and-stop-at-
  rest reparametrisation, realised with Lee Ch. 2's smooth transition rather
  than a piecewise gluing, so the flatness is a property of the function used
  rather than a condition imposed at corners.
- Non-degeneracy is proved, not asserted: `restSchedule_climbs` pins a
  strictly-interior midpoint value at a concrete `(T, ε) = (3, 1)`.

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean | 187 ++++++++++++++
```

## Activity log highlights

- `strategy session_863` — smoothTransition removes the corners the piecewise route pays for
- `proved exists_reparam_into_restingCoeffs` — every connection can be put at rest without changing its transport
- `milestone restSchedule` — s856's item closed: the rest class is stable and reachable

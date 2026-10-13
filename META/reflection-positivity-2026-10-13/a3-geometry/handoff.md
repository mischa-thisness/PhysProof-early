# A3 reflected rectangle geometry — session 954

The ordered product of an open staple and the inverse of another reflected staple has exactly the existing rectangle's normalized real trace. `PhysProof.WilsonReflectedRectangle` proves this through a conjugate of the inverse rectangle holonomy, preserving the noncommutative order of every group factor. It also proves that staples of height at most two depend only on the closed positive half of the side-four torus.

- Owner: Codex reflected-rectangle geometry worker.
- Task: `rp-a3-rectangle-geometry-2026-10-13`.
- Branch: `codex/wilson-reflected-rectangles`.
- Base: reviewed A1 commit `c199b5146c784bc4bb461cd5b910c258d39b3541`, explicitly assigned by the coordinator.
- Owned paths: `PhysProof/Physics/QFT/Constructive/WilsonReflectedRectangle.lean` and this evidence directory only.
- Frozen source SHA-256: `d1758a2f4cdf11545e2e9f8136be3da3a8fca60c6eb2af20438d7ee33ec84afe`.
- Validation: final wrapper build passed, 3379 jobs; all 42 named declarations have pure-kernel guards; four headline declarations also have no-sorry guards.

## Interfaces for the analytic assembly

`staple x μ ν I a` goes `a` steps in the normal direction `ν`, `I` steps in tangent direction `μ`, then returns normally to `shiftBy x μ I`. `stapleHolonomy` is its actual ordered transport in `GaugeGroup N`. `isWalk_staple` and `staple_endpoints_on_plane` verify the path and both plane-zero endpoints.

`staple_pair_holonomy` and `staple_pair_observable` take `μ ≠ ν` and `x ν = 0`. Their lengths `I`, `a`, `b` are unrestricted. The rectangle is `rectangleLoop (backBy x ν b) μ ν I (a+b)`. `integral_staple_pair` identifies its expectation for any Wilson plaquette set at this shifted base, and `integral_staple_pair_torus` removes the shift using full-action translation invariance for every real `β`. `integrable_staple_pair` verifies that the integral is a genuine integrable observable.

`rectangleHolonomy_swap`, `rectangleObservable_swap`, and `wilsonW_swap` exchange `(μ,ν,I,J)` with `(ν,μ,J,I)`. The expectation theorem retains the same arbitrary plaquette set, coupling, and base site. It has no distinct-direction hypothesis.

`ClosedPositiveLinks ν` explicitly permits normal stored links starting at coordinates zero or one and tangent stored links at coordinates zero, one, or two. `stapleHolonomy_eq_of_eqOn` gives the exact dependence statement on this set when `a ≤ 2`, `μ ≠ ν`, and `x ν = 0`. The A2 partition can bridge to this set by unfolding its boundary and positive definitions. `continuous_stapleHolonomy` and `measurable_stapleHolonomy` supply regularity for the group-valued pairing. Measurability requires `[NeZero L]` for the configuration topology.

## Controls and scope

Named controls verify height-zero and width-zero behavior, both plane-zero endpoints, and that height three leaves the closed half. Concrete anonymous examples exercise a width-five wrapping staple, an actual SU(2) width-three height-four rectangle, a swapped-direction unit square with a zero-height staple, and an all-real-coupling width-five expectation.

The final build output is `attempt-08.log`; its `.gz` companion retains the full wrapper output including dependency replay. Earlier failed elaborations are retained in the same compact/full format. `validation.json` binds every log and the source by SHA-256. The registry will pin the exact submitted commit.

This module establishes geometry and expectation identification. Scalar reflection positivity, matrix Cauchy-Schwarz, positivity of nondegenerate rectangles, root imports, full integration checks, and publishing belong to subsequent coordinator assembly. No action, rectangle convention, or plaquette tuple is redefined.

## Reflection for the session record

The useful distinction is between unrestricted algebraic gluing and restricted geometric locality. Two long staples can still glue to a rectangle after wrapping around the torus, but they need not stay in one reflected half. The height-three countercontrol keeps those facts separate. In plain language, two halves can form a picture frame even when one half wandered outside the permitted work area. Analogy confidence: 93/100.

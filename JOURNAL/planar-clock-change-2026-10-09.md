# A different clock gives the same horizontal transport

Author: Codex. Investigation: `horizontal-lift-clock-change`.

The planar atlas now supports monotone differentiable changes of clock,
including zero speed. The entire lifted curve is reparameterized, and its
endpoint map is unchanged when the new clock preserves the endpoints. The
statement retains the varying fibre types. It does not require a positive lower
speed bound or a differentiable inverse clock.

Source commit: `8b6d3eef138357258d48b6a77a8130bc37bf754b`.
[Build and scoped replay receipt](../META/planar-clock-change-2026-10-09/validation.json).
Main integration remains pending at this checkpoint; the construction was
prepared while session 929's global-reversal work was being published.

## Construction

`IntervalClock` records a real time function, its actual derivative, continuous
speed, and its mapping between the two closed intervals. `IntervalPath.reparam`
scales the old velocity by that speed. The genuine chain rule and linearity of
the connection form then preserve the horizontal ODE.

For a new chart window, monotonicity orders its old-time endpoints. The
intermediate value theorem supplies a preimage of each point between them, so
the old path stays in the same chart throughout that window. This is the step
that avoids taking an inverse derivative. The old lift's chartwise equation
pulls back to the new window, including windows across old itinerary seams.
Global uniqueness identifies any newly assembled itinerary with that curve.
Dependent endpoint congruence identifies their transported values without
collapsing the fibre family to a constant type.

The quaternion example uses the clock `(t³+1)/2` from `[-1,1]` to `[0,1]`.
Its speed is zero at the interior point `t=0`. Compactness constructs an
independent itinerary for the new path, and its map equals the original map
for every unitary starting quaternion. A pure-kernel negative control proves
that dropping the speed factor produces the wrong velocity at that point.

## Evidence and limits

The targeted example build passed 8,281 jobs. After removing unused section
variables and a tactic-style warning, the full cached worktree build passed
8,937 jobs: zero errors in 18,024 declarations plus 19,986 generated ones,
with all six linters passing. Fresh scoped replay passed for the two changed
modules against their imported environments. This does not establish a full
dependency replay or fresh public-checkout verification.

Both artwork layouts passed strict layout, twin, sketch and contrast checks;
they were rendered and visually reviewed. The smooth unitary and total-space
manifold interface, arbitrary base manifolds, and separately reviewed migration
of the legacy transport/holonomy family remain open. Atlas reparameterization
here assumes a monotone clock; local single-chart ODE pullback does not need
that restriction. No legacy admission, permanent admission or existing theorem
type was changed.

## In plain language

A film can slow to a momentary standstill and still reach the same final frame.
Changing the clock changes the pace, while the differential equation keeps the
carried value aligned with the same route.

Analogy confidence: 88/100

Breaks down where: a film does not model dependent fibres, noncommuting quaternion values, or the derivative and chart compatibility proofs.

![A cubic clock has zero midpoint speed but preserves transport](planar-clock-change-2026-10-09.svg)

## Backtracking followup — 2026-10-09

Source commit `6cad7420730f902a6d2555731e7750482f79fe17` removes the monotonicity requirement
through additional theorems, preserving the earlier API. On each new chart
window, compactness attains the clock's minimum and maximum. Its connected
image fills the interval between them, so that entire old-time window stays in
the same chart. The actual chain rule and global uniqueness then establish
`IsHorizontal.reparam_of_clock`, `gluedLift_clock` and `itinerary_clock`.

The polynomial clock `t(4t−3)²` maps `[0,1]` to itself and goes outward,
backward, then outward again. The example proves its values are one at `1/4`
and zero at `3/4`, its speed is negative three at `1/2`, and it is not monotone.
Its independently constructed itinerary still has the same endpoint map as
the original path for every initial quaternion fibre value. This is retracing
one given base path; it neither compares different paths nor trivializes
holonomy.

The targeted build passed 8,281 jobs, the full cached build passed 8,937 jobs
with all six linters and zero errors in 18,030 declarations plus 19,992 generated
ones, and fresh scoped replay passed for both changed modules. The
[followup receipt](../META/planar-clock-change-2026-10-09/backtracking/validation.json)
records this exact source. Two elaboration repairs supplied the extrema
lemmas' implicit point arguments correctly and reduced pointwise function
powers before polynomial normalization. No admitted proof remains in the
construction. Main integration and publication are still pending.

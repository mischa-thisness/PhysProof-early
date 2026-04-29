# `pathVelocity_const_coords` Retirement Plan

**Status (session 346, iter 20, 2026-04-28):** Already retired. Iter-18
completed the work this iteration was scoped to do. Iter-20 added Path β
endpoint/structural consequences for the value-level theorem.

## Pre-iter-20 state

`pathVelocity_const_coords` was **already a theorem** (not an axiom) as of
iter-18. The relevant declaration in
`PhysProof/Geometry/FiberBundle/Connection.lean`:

```
theorem pathVelocity_const_coords
    {P : Type*} [TopologicalSpace P]
    (p : P) (t : Set.Icc (0 : ℝ) 1) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t = fun _ => 0 :=
  (pathVelocity_coords_property P).constant_path p t
```

Iter-18 had already moved the axiom into the structural property
`PathVelocityCoordsProperty`, with the constant-path-vanishing constraint
folded into the property's existential. The standalone axiom
`pathVelocity_const_coords` was **already retired** at that time. The
project axiom count had already reflected the −1 delta from iter-18.

## What this iteration did

**Outcome (a) was already realized.** Per the iter-20 task brief:
> If yes — `pathVelocity_const_coords` retired via the property. Replace
> `axiom pathVelocity_const_coords` with `theorem pathVelocity_const_coords ... :=
>  pathVelocity_coords_property.constant_path`. **−1 axiom.**

The replacement was already in place from iter-18. There is no `axiom
pathVelocity_const_coords` to retire. Iter-19's report explicitly
confirmed this:

> "iter 18 already proved this as a theorem from
> `pathVelocity_coords_property.constant_path` (line 803), so no further
> action needed."

This iteration contributes **9 new Path β consequences** for the
value-level `pathVelocity_const_coords` theorem, mirroring iter-19's
endpoint/structural projection pattern for `HorizontalLiftOdeExistenceProperty`.
None introduce new axioms; all are pure-kernel consequences.

## Iter-20 Path β additions

```
theorem pathVelocity_const_coords_at_zero  -- t = 0 endpoint
theorem pathVelocity_const_coords_at_one   -- t = 1 endpoint
theorem pathVelocity_const_coords_apply    -- component-level vanishing
theorem pathVelocity_const_coords_sq       -- squared-component vanishing
theorem pathVelocity_const_coords_agree    -- two times share velocity
theorem pathVelocity_const_at_zero         -- pathVelocity at t = 0
theorem pathVelocity_const_at_one          -- pathVelocity at t = 1
theorem pathVelocity_const_basePoint       -- base-projection identity
theorem pathVelocity_const_coords_field    -- coords-field accessor bridge
```

These mirror iter-19's `HorizontalLiftOdeExistenceProperty.covers_at_zero`
/ `covers_at_one` / `proj_lift_zero` / etc. — endpoint specialization
plus structural composition. Each is non-vacuous (each statement is
capable of being false for ill-typed inputs; the proofs apply
the iter-18 theorem at concrete instances).

## Net axiom delta

**Iter-20 contribution: +0.** The −1 axiom delta was already counted in
iter-18.

## Stale entry note

`PhysProof/Axioms/MathLibDebt.lean:300` still lists
`pathVelocity_const_coords` as a Mathlib-debt axiom. This is a stale
entry — it is now a theorem. Per task brief, MathLibDebt.lean is
out-of-scope for this iteration; future Stream A axiom-retirement work
should clean up this entry.

## Effort log (session 346 iter 20)

* **Stage 0 (statement verification):** Read `pathVelocity_coords_property.constant_path`
  (line 664) and the `theorem pathVelocity_const_coords` declaration
  (line 803). Verified iter-18 had already done the retirement work.
* **Stage 1 (Mathlib search):** Confirmed no manifold-derivative
  Mathlib infrastructure has landed since iter-18 — the architectural
  blocker is unchanged.
* **Stage 2 (direct):** Added 9 Path β endpoint/structural consequences
  mirroring iter-19's pattern for the value-level theorem surface.
* **Stages 3-5:** N/A — no axiom to retire (already retired in iter-18).
* **Stage 6 (classify-and-retire):** N/A.

**Outcome:** Tier 3 (Path β surface expansion). **Net axiom delta: +0**
(the −1 was already in iter-18). Nine new pure-kernel theorems on the
value-level `pathVelocity_const_coords`, matching iter-19's structural
pattern.

## Bridge verification

`bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.Connection`
passes with the additions. No downstream consumer breaks (the additions
are pure consequences; existing surface API is unchanged).

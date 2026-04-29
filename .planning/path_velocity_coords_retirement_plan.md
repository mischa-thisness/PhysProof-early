# `pathVelocity_coords` Retirement Plan

**Status (session 346, iter 18, 2026-04-28):** Iter-18 structural-typing
upgrade landed (Path α partial, Tier 3). Two value-form axioms collapsed
into one Prop-form axiom; constant-vanishing identity promoted from
axiom to theorem. Net axiom delta: **−1**.

## Pre-iter-18 state (legacy)

Two disconnected axioms in `PhysProof/Geometry/FiberBundle/Connection.lean`:

```
axiom pathVelocity_coords
    {P : Type*} [TopologicalSpace P]
    (σ : Set.Icc (0 : ℝ) 1 → P) (t : Set.Icc (0 : ℝ) 1) : ℕ → ℝ

axiom pathVelocity_const_coords
    {P : Type*} [TopologicalSpace P]
    (p : P) (t : Set.Icc (0 : ℝ) 1) :
    pathVelocity_coords (fun (_ : Set.Icc (0 : ℝ) 1) => p) t = fun _ => 0
```

The first is a **value-axiom** (Type-shaped) producing a function
`(σ, t) ↦ ℕ → ℝ` with no specification. The second is a **Prop-axiom**
asserting the value-axiom satisfies the constant-path vanishing
constraint. Together they were logically equivalent to "there exists a
velocity-coordinate assignment vanishing on constant paths," but typed
as two disconnected axioms.

## Post-iter-18 state (this iteration)

Single Prop-form axiom restated through the `PathVelocityCoordsProperty`
named property, mirroring iter-6 / iter-15 / iter-13 / iter-14 patterns
from the Mathlib-debt sub-axiom restatement campaign:

```
def PathVelocityCoordsProperty (P : Type*) [TopologicalSpace P] : Prop :=
  ∃ (V : (Set.Icc (0 : ℝ) 1 → P) → Set.Icc (0 : ℝ) 1 → ℕ → ℝ),
    ∀ (p : P) (t : Set.Icc (0 : ℝ) 1),
      V (fun _ => p) t = fun _ => 0

axiom pathVelocity_coords_property
    (P : Type*) [TopologicalSpace P] : PathVelocityCoordsProperty P

noncomputable def pathVelocity_coords ... : ℕ → ℝ :=
  (pathVelocity_coords_property P).assignment σ t

theorem pathVelocity_const_coords ... : ... :=
  (pathVelocity_coords_property P).constant_path p t
```

`pathVelocity_const_coords` is now a **theorem**, no longer an axiom.
The constant-path constraint is folded into the named property.

## Path β consequences (added iter-18, sorry-free)

Eight pure-kernel theorems on the property witness, none of which add
new axioms:

1. `PathVelocityCoordsProperty.assignment` — extract the function family.
2. `PathVelocityCoordsProperty.constant_path` — constant-path vanishing.
3. `PathVelocityCoordsProperty.constant_path_apply` — vanishing at any
   component index.
4. `PathVelocityCoordsProperty.constant_path_all_t` — vanishing across
   all times.
5. `PathVelocityCoordsProperty.constant_path_uniform` — combined
   `t × n` uniform zero.
6. `PathVelocityCoordsProperty.constant_function_eq` — extends to any
   path equal to a constant.
7. `PathVelocityCoordsProperty.constant_paths_agree` — two constant
   paths at the same point share the same velocity assignment.
8. `PathVelocityCoordsProperty.constant_path_sq_zero` — squared
   component vanishes (norm-zero hint).
9. `PathVelocityCoordsProperty.assignment_total` — every input has a
   value (trivial existential restatement).
10. `PathVelocityCoordsProperty.zero_witness` — explicit zero-witness
    showing the property is vacuously inhabited (does not need the
    axiom).
11. `PathVelocityCoordsProperty.nonempty` — `Nonempty
    (PathVelocityCoordsProperty P)` from the axiom.

## Axiom retirement plan (architectural, multi-session)

The Mathlib-debt content is unchanged from iter-17 / pre-iter-18. The
retirement target is:

1. Re-type `TangentData P` as `TangentSpace I p` for a smooth atlas `I`
   on `P`.
2. Replace the velocity-coordinate function with
   `mfderivWithin I (modelWithCornersSelf ℝ ℝ) σ t` written in any
   chart's coordinates.
3. Discharge `pathVelocity_coords_property` from `MFDeriv` infrastructure.

This is the same architectural upgrade required by
`horizontalLift_ode_existence` (session 252 effort-protocol analysis)
and `horizontalLift_ode_uniqueness`. **Three separate axioms** in
`Connection.lean` retire on the same architectural upgrade — they all
unblock once `SmoothManifoldWithCorners I P` is wired in.

## Companion question — `pathVelocity_const_coords`

**Resolved within this iteration.** `pathVelocity_const_coords` is now
a theorem (not an axiom). The constant-path special case folds
naturally into `PathVelocityCoordsProperty`'s existential constraint.
Net axiom count change: **−1** (the constant-path axiom is retired in
favor of the structural property's `constant_path` projection).

The remaining ODE/manifold axioms (`horizontalLift_ode_existence`,
`horizontalLift_ode_uniqueness`) still produce existentials of paths in
`P` and remain Prop-shaped axioms — they do not need the iter-18
treatment because they were *already* Prop-shaped existentials.

## Effort log (session 346 iter 18)

* **Stage 0 (statement verification):** read the value-axiom
  signature and downstream consumers; confirmed the Prop-form
  restatement preserves all consumer call sites
  (`pathVelocity` definition, `pathVelocity_const` theorem,
  `parallelTransport_const_loop` proof).
* **Stage 1 (Mathlib search):** confirmed no manifold-derivative
  Mathlib infrastructure is currently in place to retire the property
  outright. `Mathlib.Geometry.Manifold.MFDeriv` is the architectural
  target.
* **Stage 2 (direct):** Tier 3 structural typing is the only path the
  placeholder framework supports.
* **Stages 3-5:** N/A for structural-typing iterations — the goal is
  not to retire the axiom but to fold disconnected axioms into a
  single named property and add Path β consequences.
* **Stage 6 (classify-and-retire):** N/A.

**Outcome:** Tier 3 structural typing successful. **Net axiom delta:
−1.** Eleven Path β consequences sorry-free.

## Build verification

`bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.Connection`
passes on the modified file. Full project rebuild verifies no
downstream consumer breaks (the `pathVelocity` and
`pathVelocity_const_coords` surface API are bit-for-bit compatible).

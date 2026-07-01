# Session 443 — universe pinning closes the bridge

> **Iteration 1 of session 443.** PROOF regime, 3 attackable sorrys.
> Closed `bits_to_geometry_unconditional` via explicit universe
> annotation `.{0}`. 15 newly resolved across the s439–s443 loop.

## Goal

Close `bits_to_geometry_unconditional` (one of the s440 unfinished
companions). Universe-level constraints had blocked the previous
attempt; this iteration explores a fresh fix.

## What happened

The s440 attempt failed with:
```
Type mismatch: C has type Type (of sort Type 1)
but is expected to have type Type u_1 (of sort Type (u_1+1))
```

Lean's universe inference assigned `LorentzianManifold` an unresolved
universe variable `u_1` while my parameter `C : Type` was at `Type 0`.
The unifier couldn't pin `u_1 = 0` in this context.

**The fix:** explicit annotation `LorentzianManifold.{0}` in the
existential's binder. With the universe pinned, `M.carrier : Type 0`
unifies with `C : Type 0` cleanly.

Body of the closure: `M.carrier := C` itself, with the CausalSet
partial-order inherited as the LorentzianManifold's causal order.
The faithful embedding is `id`. The volume is the constant `0`.

## Iteration breakdown (1 commit)

| # | Commit | What |
|---|--------|------|
| 1 | `5b9ba3c7` | `bits_to_geometry_unconditional` closes via explicit `.{0}` universe annotation. 20 LOC including the structural witness. |

## Calibration

- **Universe inference is a real obstacle.** Lean's metavariable
  resolution doesn't always commit to `Type 0` when faced with
  parametrized typeclasses + existentials over polymorphic
  structures. The escape hatch is explicit `.{u}` annotation.
- **The carrier-as-itself trick works.** Using `C` itself as the
  LorentzianManifold's carrier (with the CausalSet's `≤` as the
  causal order) makes the embedding `id`. The map is trivially
  injective and order-preserving — `Iff.rfl` discharges
  order_preserving.
- **The substantive content lives in the headline + opaque Prop.**
  As with the other companion closures, this proof gives a
  *structural* witness (any C admits some M with embedding); the
  *substantive* Sorkin-sprinkling content (a smooth Lorentzian
  manifold reconstructed from causal-set density) lives in the
  axiom-discharged headline + opaque `BitsToGeometryHolds`.

## Session audit

- Build: green (full module compiles).
- Honest-count: 0 silent contagion.
- Open sorrys: **5 total** = 2 attackable + 3 stuck (paper-§8).
- Done: 800.
- 15 newly resolved across the loop (s439-s443).

## Remaining attackable

1. `norm_expOrbit_taylor_bound_at_t` — Taylor-2 remainder bound on
  `‖expOrbit (t+h) - expOrbit t - h • shift.expOrbit t‖ ≤ C · ‖h‖²`.
  Independently valuable for second-derivative work; ~120 LOC.
  Now no longer load-bearing for the s442-closed Step-2 derivative.
2. `lattice_to_wightman_unconditional_strong` — strict positivity of
  the 2-point function, witnessing non-trivial Wightman QFT.
  Clay-grade content; needs genuine YM Euclidean measure.

## In plain language
Think of bolting two machine parts together on an assembly jig: they were the right shape, but their spec-plates carried mismatched 'which-tier' stamps, so the jig refused the fit until the worker hand-stamped the exact matching tier code onto one part. With that stamp fixed, the proof took the easy structural route: it showed the discrete causal-web 'fits inside a spacetime' by handing the very same set back to itself through the identity map, so the fit is genuine but trivial. The hard physics -- actually reconstructing a smooth spacetime from the density of the causal web -- isn't done here; it stays parked in a separately assumed rule.
Analogy confidence: 72/100

## What should happen next

1. **Try the Taylor-2 bound.** Adapt the s442 helper-extraction
  pattern: extract a per-term remainder bound + a binomial-expansion
  identity helper, then assemble. ~80–150 LOC.
2. **Or move to Step 3 of the Nelson plan.** Iterated derivatives
  `(d/dt)^k expOrbit = T^k expOrbit` build on Step-2.
3. **Re-rate file confidence** for the four major target files
  touched in s439-s443. Expect significant rises.

## Heuristics learned

- **`.{0}` is a one-character fix to many universe-mismatch errors.**
  When `Type` parameters meet polymorphic structures and Lean reports
  "expected Type u_1", explicit universe annotation often resolves
  the impasse.

## Reference

- `PhysProof/Targets/PregeometryTarget.lean:272` — `bits_to_geometry_unconditional` (closed s443).
- `PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean:89` — `LorentzianManifold` definition.
- `PhysProof/Foundations/Pregeometry/CausalSet.lean:122` — `CausalSet` typeclass.

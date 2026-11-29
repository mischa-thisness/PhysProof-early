---
name: Vacuous axiomatizations — bare Prop audit gap
description: Bare Prop fields pass all automated checks. 5 of 9 critical structures restructured (session 142). 4 remain. Now caught at compile-time by barePropField linter.
type: project
---

Structures with bare `Prop` fields (e.g., `field1 : Prop`) have no mathematical content but passed ALL automated checks prior to session 144. Example: JacobsonAxioms had 4 bare Props — trivially satisfiable.

**Session 142 (2026-04-03) restructured 5 of 9 critical structures:**
- LocCovQFTTheory → SpacelikeSeparated + IsCauchyMorphism conditions
- LatticeSymmetryStatus → parameterized with gauge invariance, rotation order, convergence
- QuantumToClassicalChain → PureDecoherenceModel, SchmidtDecomposition, Bell exclusion
- WheelerDeWittEquation → MinisuperspaceWDW, wave function, WDW ODE
- DigitalPhysicsDefense → BF gap detection type, convergence, Born dimension

**Session 144 (2026-04-03) — compile-time prevention:**
The `barePropField` linter in `Linter.lean` is now active. New bare Prop fields fail the build. Known cases are tracked with `@[nolint barePropField]`.

**Why:** Sorry scanners catch `sorry`. Vacuous scan catches `True`. Structure field audit catches `True := trivial`. But bare Props with no constraints were invisible until the barePropField linter.

**How to apply:** The compile-time linter now prevents new instances. For existing bare Prop structures, verify fields have actual mathematical content before attempting proofs. Try instantiating with `True` for every field — if it works, the structure is vacuous.

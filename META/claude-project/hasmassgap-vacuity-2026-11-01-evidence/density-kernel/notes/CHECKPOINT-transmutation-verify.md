# Leaf T independent re-verification, 2026-11-04. Work in scratch/transmutation-verify/.
- Rebuilt DensityDefs + DensityLeafTransmutation from source into scratch/transmutation-verify/build, with density/build off LEAN_PATH: exit 0, oleans byte-identical to build/.
- Retyped statement structurally equal to the leaf's (DensityStatementCheck.lean).
- Mutants: doubled kappa and wrong dispersion fail to compile; a planted sorry shows sorryAx.
- leanchecker exit 0 on DensityDefs, the leaf, FreeScalarKleinGordonRegularization, the control; negative module fails correctly.
- DensityTransmutationControl.lean: kappa uniqueness, doubled-mass law proved false, both integrands integrable, law not 0 = 0. Axioms clean. Not part of the chain.
- Leaf source not edited.
- Numerics: double-precision trapezoid missed at m=1.7, l=1 (relerr up to 2.2) because the time integral is ~1e-16 there; roundoff in the checker. Same parameters at 80 digits (trapezoid_hp.py, stdlib decimal): worst relerr 7.5e-70; mutants 2k and -k stay at >= 0.077.
- Scope limits: only this leaf was re-verified, not the whole chain. leanchecker replays named modules, not all of Mathlib. Numerics use a discrete shell measure, not massShellMeasure.

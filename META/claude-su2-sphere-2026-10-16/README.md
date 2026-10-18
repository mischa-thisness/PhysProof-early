# claude-su2-sphere-2026-10-16 — SU(2) ≃ₜ S³ and `SimplyConnectedSpace (SpecialUnitaryGroup 2)`

Receipt for the worker task `claude-su2-sphere-2026-10-16` on branch `claude/su2-sphere`
(base `f45cd1e00`). The only Lean file touched is
`PhysProof/Algebra/LieGroup/SU2Sphere.lean`.

## What is proved

The first row `(a, b)` of an element of the in-house `SpecialUnitaryGroup 2` determines the
matrix (`entries_of_mem`), satisfies `|a|² + |b|² = 1` (`sq_sum_row_zero`, `norm_toR4`), and
the coordinate map `toR4 : A ↦ (Re a, Im a, Re b, Im b)` is a continuous bijection from the
compact space `SU(2)` onto the unit sphere `S3 := SphereCover.Sphere (EuclideanSpace ℝ (Fin 4))`
(`continuous_toR4`, `toR4_injective`, `toR4_surjective_sphere`). Hence
`homeomorphSphere : SpecialUnitaryGroup 2 ≃ₜ S3` (`Continuous.homeoOfEquivCompactToT2`) and,
transporting the in-house pure-kernel theorem `SphereCover.sphere_three_simplyConnected`,
`simplyConnected : SimplyConnectedSpace (SpecialUnitaryGroup 2)`.

All 16 theorems and definitions carry `assert_no_sorry` and `assert_pure_kernel` pins and
depend only on `propext`, `Classical.choice`, `Quot.sound` (see `axioms` in `validation.json`).
Two `example` controls check that the identity maps to the north pole `(1, 0, 0, 0)` and that
the topology on `SpecialUnitaryGroup 2` is not discrete.

## What is not claimed

* `su_n_simply_connected_axiom` and `SpecialUnitaryGroup.simply_connected` in
  `MatrixLieGroup.lean` are untouched and not retired; `simply_connected` still routes through
  the axiom for every `n`, including `n = 2` (the control line in `axioms` shows this).
* No fibration argument for `n ≥ 3`, no group or smooth structure on `S³`, no
  `IsTopologicalGroup` instance.

## Verify

```
cd <checkout> && LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SU2Sphere
sha256sum META/claude-su2-sphere-2026-10-16/build-SU2Sphere.log.gz   # de605ef20e33670a07a7bef85fd9f5d74343881163ba7fb4c58db53849ee6370
```

Build exit 0, `Build completed successfully (8268 jobs).`, no diagnostics on the module beyond
three `#check` info lines; `sorry` count 0.

## Integrator request

Add `import PhysProof.Algebra.LieGroup.SU2Sphere` to `PhysProof.lean` next to
`import PhysProof.Algebra.LieGroup.MatrixLieGroup`; without it the module's guards never run
in the full build. This touch was outside the worker's surface and was not made.

## Provenance

Draft by an interrupted prover run (WIP commit `32aa24fef`, 17 wrapper-build errors);
repaired by the Claude Fable worker loop. The repair changed only proofs, linter forms and
guard pins, never a statement. Details in `validation.json` → `provenance`.

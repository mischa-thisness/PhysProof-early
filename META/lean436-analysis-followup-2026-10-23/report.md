# Downstream analysis compatibility follow-up

The five assigned modules now compile under the coordinator's Lean 4.36.0-rc1
pins: Hadamard `DivisorBasics` and `CartanBounds`,
`ResidueCalcOnRectangles`, `HydrogenDiracEnclosure` and `PositiveKernels`.
The final targeted wrapper build passed all 7,597 jobs. Existing declarations,
admissions and no-sorry/pure-kernel guards remain unchanged; the hydrogen guards
pass after fixing the upstream proof elaboration error.

Most repairs expose definitional function equalities explicitly and adopt
Mathlib's renamed `finsetProd`/`finsetSum` APIs. The constant interval-integrability
lemma now lives at the root namespace. The hydrogen containment proof no longer
runs `dsimp` after `constructor` has already unfolded its predicate.

The positive-kernel timeout had a specific API cause: the deprecated
`norm_le_norm_of_nonneg_of_le` name now aliases `norm_le_norm_of_le_of_nonneg`,
whose arguments are the order bound followed by nonnegativity. The previous
call supplied them in the reverse order. Using the new name and correct order
compiled the module in 15 seconds at the unchanged 500,000-heartbeat limit.
No resource increase or new backward compatibility option was introduced.

This task starts at submitted analysis commit
`4d89209fc0d1ca6ffcdad3ca970c1c00a06edea3`, whose product, rectangle and
Coulomb witness ports are direct dependencies of these targets. The work uses
an isolated branch and exact shared path claim. The private dependency cache
was reused for these targeted builds. Tested pin files and full build logs
are retained here; authoritative pin changes remain with the coordinator and
were restored out of the worker diff before commit.

The first run built the residue, hydrogen and positive-kernel modules, then
reported two remaining definitional conversion goals. The second run passed
all five targets. `validation.json` binds source and log hashes and records the
unchanged declaration headers and guards. This is compatibility build evidence,
not an independent six-kernel receipt or whole-project verification. No global
lifecycle, main integration or deployment ran.

# LimSupInf compatibility handoff

`QuantumInfo.ForMathlib.LimSupInf` passes a targeted Lean 4.36.0-rc1 build
after removing two obsolete explicit arguments to `zero_le`. The current
lemma takes the bound implicitly. The initial fresh module compilation failed
at those two proof terms; the corrected module completed successfully across
3,449 Lake jobs.

The signed source commit is
`b73b6cd301c8ebf64c89427898cd215d83d3a9ee`, pushed to
`git@git.sr.ht:~thisness-us/Lean-QuantumInfo` on
`codex/lean436-limsupinf`. It descends from the main QuantumInfo worker's signed
checkpoint `766a18dbcdf72f21eb965c1308e311070f4cb238`. The coordinator explicitly
assigned the frozen `QuantumInfo/ForMathlib/LimSupInf.lean` helper lane, and
confirmed the main worker's handoff. The registry task records the dependency
on `lean436-quantuminfo-2026-10-23`; all other QuantumInfo files remain with
that worker.

The helper used a private clone under this worker's `.lake/qi-limsupinf`, with
independent reflink copies of the main worker's completed dependency caches.
No files in that source checkout were changed. The cache audit found no shared
dependency or build-directory symlinks. The selected source file differs from
the authorized checkpoint by exactly the two `zero_le _` to `zero_le`
replacements. Its 13 named proof statements, imports, options and admissions
are preserved.

Both builds ran from the dependency root through the absolute PhysProof
`scripts/lake-build.sh` wrapper, using `LAKE_NO_EMIT=1`, two Lean threads and
explicit worker/investigation identity. No session number was borrowed.
`before.log`, `after.log`, their exit/target sidecars, `validation.json`, the
tested dependency pins and `source.patch` retain the evidence. Normal Git
hooks and signing ran for the source commit.

This is a targeted local build using copied caches, not a clean rebuild or
independent kernel certificate. Deprecation and legacy-module warnings remain.
The main worker owns integration of the fixed SHA and the full QuantumInfo
build; the coordinator owns the final PhysProof migration and verification.

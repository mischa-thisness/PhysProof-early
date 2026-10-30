# Lean 4.36 quantum follower compatibility ports

This worker owns six modules under `PhysProof/Physics/Quantum`: CoulombSchwartzOperator,
AttemptedMeasurementTrials, GridProductGround, GridLocalAction, PageWoottersClockPOVM,
and AharonovBohmPhaseChannel. All changes are proof repairs; the declaration headers,
computational definitions, existing options and source trust guards are preserved.

The branch starts at the reviewed combined migration checkpoint
`5da9df5c16e15178291ad98c77ab6ed5397c425d`. Its private preview was copied from the
parent's frozen combined working tree at HEAD
`5c79255e03100e7eae9dbfc7bcc2299566e06fc8`, including reviewed pending ports.
All 912 Lean/config inputs matched before and after the copy; all six owned source
files matched the worker's committed base. The copy record and baseline manifest
retain these exact source identities. The parent's `.lake` cache was privately
copied while its targeted build32 was running; worker Lake runs validate copied
artifacts against the private source inputs. No shared cache is mutated.

`targets.json` lists the six targets. Builds use the absolute
`scripts/lake-build.sh` in this worker checkout, with the working directory set to
`.lake/quantum-followers-preview`, and `LEAN_NUM_THREADS=4`, `LAKE_NO_EMIT=1`,
`LAKE_QUIET=1`, and an explicit scoped `LAKE_BUILD_LOG`.

`audit-source.py` reproduces the source-preservation census using the repository's
nested comment/string stripper and named-declaration matcher. This lexical audit
is complemented by the owner's source-diff review; it is not an independent
mathematical review or a Lean proof checker. The successful target build and
existing pure-kernel guards provide the separate elaboration/trust evidence.

This receipt does not establish full-project validation, an independent clean
build, external-kernel replay, canonical integration, or deployment. Those remain
separate parent-coordinator gates. Failed iteration logs are retained.

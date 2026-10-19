# Full standalone Minlos validation

Source commit: `af5b1c4f94b7b3b5befd7694529c40e6fefce31e`.
The source tree and all recorded Lean inputs remained unchanged throughout the run.

```text
LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh
Found 0 errors in 24738 declarations (plus 23979 automatically generated ones)
-- All linting checks passed!
Build completed successfully (9167 jobs).
exit code: 0
```

The private writable cache and worker identity were used. This full build started
after the ScalarField worker's full 9162-job build completed; it did not overlap
the canonical replay or that worker build. Existing style warnings remain.
The complete raw log, exact source/tree hashes and timestamps are retained in
`full-build-validation.json`. This validates the standalone Minlos branch only.

The separate ScalarField branch is now submitted at
`80a98a2b673b6d7a2f604c71af74a999d9a01e3b`; its Lean source remains identical to
`5d2b94f4aaf9e2c0f4e756c28e1741da0332cc1d`. Both branches have complete local
build evidence; their combined canonical integration is still pending.

An additional integrator follow-up surfaced during readback:
`PhysProof/Util/AxiomCarriers.lean` base lines 603–606 describes historical
`META/sturm-interlace-s906/probe_retired_negcontrol4.lean` as a live negative
control because it targets the then-axiomatic `minlos_extension_axiom`. That
control has now correctly decayed because Minlos was proved. Preserve the
historical probe, append a new negative control against a surviving live axiom,
and refresh the explanatory note. The pure-kernel guard on the original Minlos
declaration already prevents reintroduction of this retired axiom.

No main merge, canonical store regeneration, fresh independent kernel replay,
deployment or public verification is claimed. The old cached canonical replay
result must not be substituted for a fresh run; its observed later replay timed
out after 900 seconds. Gemini is the named owner of the next integration step.

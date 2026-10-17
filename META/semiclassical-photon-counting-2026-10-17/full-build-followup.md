# Full private-build follow-up — 2026-10-17

The complete private worker project build passed at submitted source commit
`59b4301982d097bb930e75f41a34ff37f5f03e60` (tree
`11803485a016ef145a8dceb84b64f0f964f1b0b6`). The wrapper finished at
2026-10-17 16:57:27 UTC with **9080 jobs**. Its final project linter reported
zero errors in 21891 declarations plus 22276 automatically generated declarations
across six linters. Existing warnings and admissions are retained in the complete
compressed log; there were no warnings in either changed Lean source.

This follows the earlier targeted build and adds whole-project compilation
evidence without changing any Lean file, declaration, measurement, metadata or
prior evidence. `full-build-followup.json` records exact before/after source hashes,
command and environment, timestamps, commit/tree and compressed/uncompressed log
hashes. The worker session remained unassigned and `LAKE_NO_EMIT=1` was set.
The wrapper used the existing private cache and its lock; canonical reports and
the Gemini lifecycle were untouched.

Reproduce from this fixed source commit using:

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT=codex \
  PHYSPROOF_INVESTIGATION_ID=semiclassical-photon-counting-2026-10-17 \
  PHYSPROOF_COORDINATION_ROLE=worker LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  bash scripts/lake-build.sh
```

The prior report accurately described the then-available targeted check. This
append-only follow-up supplies the subsequently requested full local build. It
does not claim a cold independent kernel replay, hosted CI, integration,
publication or new authentication of any experimental datum. The named integrator
still owns the combined final integration checks.

The full-build result closes the worker validation obligation. Its source
assumptions remain unchanged: conditional Poisson photodetection, strictly
positive mean where a physical correlation is asserted, and independent
justification of the fixed-window count-ratio versus zero-delay HBT estimator
connection. Formal compilation does not discharge those experimental obligations.

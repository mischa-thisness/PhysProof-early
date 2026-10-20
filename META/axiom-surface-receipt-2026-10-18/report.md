# Select the current verified build receipt

The dashboard verifier previously always read the October 13 publication receipt, so later source trees displayed verification unavailable even when a current full-build receipt existed. Publishers can now select an exact repository-relative receipt with `--receipt PATH` or `PHYSPROOF_SURFACE_RECEIPT=PATH`. The explicit option takes precedence; the historical default remains unchanged.

Every selected receipt still needs complete current Lean/configuration input hashes, a successful full-build log with its exact hash and job count, and valid provenance fields. A missing, malformed or stale selection fails closed; it never falls back to a different receipt. Unsafe paths and symlinks remain rejected. Historical receipts are unchanged.

Validation: JavaScript syntax passed; all 38 existing integrity fixture cases passed; 15 selection cases passed, including explicit/environment/default selection, precedence, read-only checks, generated-output agreement, invalid selection without fallback, path rejection and a real source mutation. Fixture logs are synthetic tests, not project build evidence. The cohort worker will additionally apply this change to the actual six-retirement preview and verify its real receipt, bundle and browser behavior.

Integrator usage after its exact-source full build: set `PHYSPROOF_SURFACE_RECEIPT` to the committed matching full-build receipt while running the ordinary dashboard build/deploy. The receipt and log must be present at their recorded repository-relative paths. This worker has not changed main, canonical generated records or the public dashboard.

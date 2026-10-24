# Lean 4.36 smooth geometry frontier

Task `lean436-smooth-frontier-2026-10-23`, owner Codex kernel verification worker. This is the coordinator-requested successor of signed/submitted `771338ee62167546e622f2ead29e35f38b90f3cc`, depending on `lean436-upgrade-2026-10-23`. No session was assigned; all builds used `LAKE_NO_EMIT=1`.

The patch affects three proof bodies only. `BracketExtraction.lean` explicitly identifies swapped uncurried functions. `CubicRateRefuted.lean` explicitly identifies the same shear continuity and constant-coefficient exponential transport functions. `SmoothPlanarConnection.lean` exposes the pointwise product-rule expression before additive commutativity, and closes definitional equality subgoals before the original rotating-frame derivative normalization.

All 72 declaration headers, variables, namespace boundaries and options are unchanged, as are all 11 `assert_no_sorry` and 38 `assert_pure_kernel` commands. None of these source files contains `sorry`, `admit`, `axiom`, `opaque`, `unsafe`, `partial`, or `native_decide` code tokens before or after. The counterexample, coefficient/field definitions and noncommutative factor order remain unchanged. Manual diff review supplements the source-level preservation checks.

`build02.log` is the passing combined three-target wrapper build: **18,145 jobs**, exit 0, using `leanprover/lean4:v4.36.0-rc1`. Build01 is retained as an intermediate failure in the continuous-linear-map product rule; its final pointwise conversion is verified by build02. The command and environment are in `validation.json`. All 906 recorded private-preview source/pin files stayed unchanged during the final build, and the three preview copies equal the owned source bytes. The source-scoped `git diff --check` passed. Raw compiler logs retain their emitted trailing whitespace; they are preserved byte-for-byte as evidence.

The private ignored preview retains the independently copied dependencies/caches and previously documented frozen coordinator prerequisites from the predecessor tasks. This task borrowed no new prerequisite source. Tested pins are included as evidence while checked-in pins remain coordinator-owned.

The result is a local cached targeted Lean build with the existing axiom guards, not a clean rebuild, whole-project validation, independent multi-kernel certificate, integration or publication. Final composition and migration validation remain coordinator work. No main checkout, lifecycle, catalogue, dashboard or publishing actions were taken.

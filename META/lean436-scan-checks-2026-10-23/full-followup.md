# Full ScanChecks target follow-up

The actual full `PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks`
target passed on Lean 4.36.0-rc1: **1,801 jobs, exit 0, 6,655.643 seconds**
(110 minutes 55.643 seconds). All **906 recorded source/configuration inputs**
were unchanged from before execution to after completion. This supersedes the
earlier probe-only validation status; the original probe report and failed
diagnostic attempt remain preserved.

The target source is the signed checkpoint
`a369a128bb43e71985160b2d1419c48641086c83`, SHA-256
`166c9ca804b23a41ae368eacabeb356bbfa2f248d2211006cb175b2ffc583461`.
Only the two previously reported compatibility proofs changed. Independent
source review preserves all 53 declaration headers, 19 actual `native_decide`
bodies, computational declarations, imports, options and the two explicit
guards. No admission or axiom was introduced. Historical prose mentioning
23/25 sites and a roughly 16-minute run was retained, not treated as a current
measurement.

Execution used the private copied `.lake/analysis-frontier-preview`, the
absolute owned `scripts/lake-build.sh`, explicit investigation identity,
`LAKE_NO_EMIT=1`, and `LEAN_NUM_THREADS=2`. The full command, environment,
timestamps, source inventory and log hash are in `full01-command.json`.
`full01.log` contains the actual target build and successful Lake conclusion.
There was no duplicate run, debugger attachment, interruption or source
mutation. The late read-only process sample showed one CPU-active worker;
it does not establish a compiler regression or a comparable benchmark against
the historical runtime. Resource sampling began after the build started, so
its maxima are sampled observations rather than lifetime peaks.

## Transfer evidence and scope

`full-validation.json` is the final coordinator-checkpoint comparison.
`full-validation-precheckpoint.json` preserves the earlier observation before
that checkpoint was finalized. The reviewed collector checks the exact run,
source inventory, target-specific log, setup identity, current source hashes,
actual import census, configuration and transfer files. Its source reviews
and fail-closed configuration mutation controls are retained beside it.

The target's **eight project source files**, **892 imported modules** and
**4,432 imported compiled artifacts** match the compared combined checkout.
The import-artifact baseline was taken during this run; this is explicitly
not a claim that those compiled files were hashed before the process began.
The copied source inventory was hashed before execution. This target reused
compiled dependencies and is not a clean rebuild of the entire repository.

The only parsed configuration difference is the recorded QuantumInfo revision:
the frozen preview uses `c5b75059d51f59d1e4ff6107ee1e6a35f0b17773`, while the
combined checkout uses `abd2e3686654ea4790e44209f53e0404e7414c1e`.
QuantumInfo is absent from the actual setup's import names and artifact paths.
All other parsed configuration fields agree; the collector compares value
types and rejects unrelated option, manifest-location and boolean/integer
changes. Raw configuration hashes are retained rather than equated.

The final receipt lists exactly eight transfer files under the preview's
`.lake/build/lib/lean` and `.lake/build/ir`, including the `.olean`, `.ilean`,
trace, generated C, setup and associated hashes. The coordinator may copy
these exact files into its own private `.lake` after checking hashes. **Lake
must independently accept the module/import traces**, followed by the
coordinator's complete project build; no stale-artifact override is authorized.
This worker does not write to the coordinator checkout.

The preserved `native_decide` checks still trust compiled evaluation. This
receipt certifies a successful local target compilation with the described
source and artifact comparisons, not strict six-checker verification of
ScanChecks, a complete project build, canonical integration or publication.
The separate selected four-theorem certificate at `e4036e684` and its
independent review remain separately scoped.

## Handoff

The full run ended at `2026-10-24T03:05:01.548789+00:00`.
Normal signing/hooks and a worker-branch push accompany the evidence
submission. The source checkpoint was previously shared as probe-only;
the appended full-run evidence now supplies the missing actual-target result.
The named coordinator retains responsibility for artifact reuse, full-project
validation, exact final-source correspondence and any later publication.

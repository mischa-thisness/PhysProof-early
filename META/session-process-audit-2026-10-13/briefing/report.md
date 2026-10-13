# Briefing pipeline audit — 2026-10-13

The briefing and its ingestion checks now expose missing or failed evidence instead of presenting it as a clean build, successful helper run, current-session event, or confirmed document read. The changes are local worker code, tested against disposable fixtures; no global lifecycle or publication was run.

Author: Codex briefing audit worker. Investigation: `session-briefing-audit-2026-10-13`. No session was assigned or borrowed. Branch: `codex/session-briefing-audit`. Fresh fetched base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`. Claims cover the five briefing scripts, dispatch hook, tests and this evidence directory. Lean declarations, scientific counts, admissions, pins, authored journals and policy documents are unchanged.

## Reproduced defects and repairs

| Surface | Reproduced behavior before repair | Result |
|---|---|---|
| Build capsule | Missing evidence printed a green “Project compiles cleanly” headline; an error-free unfinished log passed; disk reads could use another cwd; historical results were described as a verdict for current HEAD/time | Missing/incomplete evidence is UNVERIFIED; reads use the selected project; disk results are labelled historical and without established commit matching; harness/cached results explicitly describe their provenance |
| Helper execution | Nonzero helpers returning stdout lost their exit status and stderr; fallback generators swallowed failures/timeouts | Both helper paths retain exit status, stderr and partial stdout; timeouts and missing scripts are visible |
| Direct composition | Unspecified scanner directory defaulted to a shared `/tmp/physproof-session`, allowing another invocation's cached section to be read | Only an explicitly supplied startup directory is used for precomputed sections; direct integrity output says those scans did not run |
| Documentation inputs | `PROJECT_DIR`-selected fixture/project could report docs present from the script's original checkout | Selected manual list is shared, but file presence and sizes are checked in the selected project |
| Guidance | Closing instructions required 25–40 events and 12+ journal sections and implied every reader should run global closeout | Instructions follow the existing s916 continuity contract: meaningful updates, authored capsule/evidence, flexible journal, integrator-owned closeout |
| Lazy artifacts | Sidecar files were overwritten directly, unlike the main briefing | All three artifacts use per-file atomic replacement with unique temporary paths; failed writes preserve the existing file |
| Self-audit | JSON checks skipped `.sorry-db` and `.contagion-db`; carry-forward race clock started in the helper instead of at compose; success overstated checked coverage | Both stores are parsed, invalid scalars rejected, original compose-start time passed through, and mtime observations labelled local; startup governance failure marker is visible in the main capsule and audit |
| Composer doctor | Syntax errors without a Traceback heading were misclassified; trailing logs hid the exception; unknown stderr printed “composer ran clean” | Syntax/indentation/import cases are recognized, trailing chatter is excluded, and unknown output is explicitly unknown with exit 2 |
| Section manifest | AST extraction scanned unrelated functions; manifest count and documented count were ignored; malformed schema could traceback | Extraction is scoped to `compose()`, both count claims and ordered sections are checked, invalid manifest shape gets a diagnostic |
| Ingestion marker | `--verify` created directories, date-less peer events could satisfy it, midnight events failed, typo arguments invoked the writing path, explicit session attribution was ignored | Verification is read-only and uses dated same-session archived events; absent dates cannot establish freshness; argument/session/briefing mismatch fails before mutation; emitted identity follows the explicit session; marker remains a timestamp rather than read attestation |
| Dispatch hook | Missing caller path sampled the newest peer transcript; malformed/missing verifier and inconsistent exit could silently approve as measured | No caller path means no verifier invocation; exit must match `ok`/`incomplete`/`undetermined`, success requires coverage fields, errors/unknowns approve only with explicit UNVERIFIED under the existing advisory policy |
| Composition smoke | Test expected retired v3 sections/size/quotas and invoked the real composer, helpers and emitter against the working checkout | Disposable structural fixture checks current lazy/monolithic rendering, ordering, fingerprints, old-file preservation and authored heartbeat-marker preservation |

`before-regressions.txt` runs the new 27 behavioral tests against pristine versions of the five scripts from the base commit: 23 assertion failures and 3 errors; the existing unknown-topic rejection passes. These are regression cases, not a claim of 26 independent defects. `validation.txt` and `validation.json` record the repaired results and source hashes.

## Validation

- 27 briefing pipeline regressions pass.
- 3 isolated composition/carry-forward smoke tests pass.
- 10 isolated dispatch-hook tests pass.
- Existing 23 session-workflow tests pass.
- All 10 documentation verifier synthetic controls and 8 driverless-watchdog fixture checks pass.
- Section manifest check passes at 64 sections; no canonical manifest regeneration was needed.
- Python compilation, Bash syntax, Node syntax and `git diff --check` pass.

Tests create fixture files and tiny helper processes only. They do not certify that an actual session transcript has been read. The composition smoke stubs section-body producers and exercises assembly/persistence; pipeline tests exercise actual helper subprocess failure handling separately. Existing verifier self-tests cover full/tiled/truncated read interpretation. The hook tests exercise dispatch verdict wiring using a fixture verifier.

## Integration notes and limits

The parent audit should wire `tests/test-briefing-pipeline.py`, `tests/test-briefing-composition.py` and `tests/test-briefing-dispatch.py` into its session test target. Lifecycle's `.governance-open-incomplete` marker is consumed additively; absence remains compatible with the old startup. The verifier's existing undetermined/advisory policy is preserved, including its existing early advisory return before the stats gate. Changing that policy is separate from preventing false confirmed measurements.

Per-file atomic writes do not form a transaction across all three briefing files. A crash between sidecar replacement and main replacement can leave mixed generations; no stronger guarantee is claimed. Historical source stores still rely partly on local mtimes and producer contracts. This change labels that limit; it does not make all derived data commit-bound. Explicitly supplied scanner output is trusted to belong to its startup invocation. Hook adoption in already running sessions is separate from these source tests.

The main briefing's existing section-drift fingerprint calculation still only compares the main file; it does not compare historical sidecar fingerprints, despite an older comment promising lazy-section drift. That is a remaining feature limitation, not silently certified here. Full live `make session`/`make end`, Lean build, deployment, public readback, and actual hook adoption were not run by this worker. The named integrator must perform the appropriate combined checks before landing/publishing.

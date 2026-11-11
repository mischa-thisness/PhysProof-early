# Test hygiene: evidence, 2026-11-09

This is item 7 of the [honesty and validation menu](../claude-project/honesty-validation-lean436-2026-11-01.md),
done on Mischa's instruction of 2026-11-09 ("do what is best for the rest of the menu"). It stacks on
the compiler-trust branch, item 6.

## What changed

**`tests/emission-compliance-record-guard.sh` is hermetic.**
- The test copies the live compliance DB and plays sessions into the copy.
- It used sessions 999 and 998. It passed only because the live DB's 50-session window had moved past them.
- It now uses 9999999 and 9999998.
- It refuses to run if the copied DB already holds either number.
- A planted DB holding 9999999 makes it fail with "fixture session numbers collide with real records".

**`tests/test-doc-freshness-selftest.py` pins 24 companion-paper routes.**
- The test had pinned 23.
- There are 24 since the cluster-area-law paper (2026-11-06).
- A comment says when to bump the number.

**`tests/session-continuity-browser.js` no longer rewrites tracked data.**
- The test bundles the dashboard before serving it.
- The bundle ran the full prebuild, which regenerated `dashboard/src/html/glossary.js`, `docs/generated/dashboard-glossary.md` and `dashboard/src/data/unified-validation.json` on every `make test`.
- The test now bundles with `SKIP_PREBUILD=1`. `deploy-dashboard.sh` refuses such a bundle.
- A rerun leaves the tree clean.

**`tests/validation-evidence-sandbox.py` runs alone.**
- It had failed with `ModuleNotFoundError: _input_fingerprint`. `sandbox.py` imports that module from `scripts/`, which the test never put on the path.
- With that fixed and the evidence store current (`scripts/axiom-dependency-matrix.py`, 80 s), the test passes all five of its checks: [validation-evidence-sandbox-pass.json](validation-evidence-sandbox-pass.json).
- With a stale store it still stops, at the precondition its docstring states.

The kernel-trust self-test's first `decide +native` positive case landed with item 6.

## Left for others, with the reason

[make-test-lines-before.tsv](make-test-lines-before.tsv) records, for each `make test` line before
these changes, its exit code and the tracked files it dirtied.

- **`make honesty-self-test` rewrites `.honesty-self-test.json`.**
  - `refresh-dashboard-metrics.sh` requires a new `generated` stamp after each run, so the writer cannot simply skip unchanged reports.
  - The fix is a target-specific output path for `make test` in the Makefile. My item 1 branch still reserves the Makefile, so this waits until item 1 lands.
- **`make test-dashboard` is red on `build-glossary.py --check`.**
  - The generated glossary trails its sources, because the source reviews of entries citing `Soundness.lean` need renewal.
  - Regenerating it is right. `dashboard/` is reserved by a submitted Gemini task, so the integrator should regenerate it when that lands.
- **`tests/session-continuity-browser.js` still fails one assertion.**
  - On a 320 px viewport, the bottom "live" tab leaves `panel=journals` where the test expects `activity`.
  - That is a dashboard behaviour question for the dashboard's owner. It was failing before this change.
- **Four browser tests cannot find Chrome 131 on this machine.**
  - The tests are `svg-style-isolation`, `spa-header-browser`, `spa-a11y-browser` and `import-overlay-regression`; this is an environment matter, not a code one.
- **`build-unified-validation.py --check` is wired to nothing, and it is red only on `source_fingerprint`.**
  - Whether the committed catalogue stays in git is Mischa's decision.

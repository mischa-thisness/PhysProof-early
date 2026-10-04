# Progress observatory validation — session 915

Scope: six mathematical progress views, separate verification evidence,
dashboard/API/sync integration, and Explainer retained only in More.
No Lean source statements changed. Starting revision:
`f9793841f73b70ed30dc529de6ba71920225d125`.

## Evidence and review

See `EVIDENCE.md` for the 28 current compiler-reference checks and nine exact
historical references. Independent review challenged statement-context
matching, historical census provenance, private assumption source references,
ambiguous Atlas names, stale annotations, and model-separation classification.
Each reported implementation issue was corrected before integration.

The current report records one Stone axiom retirement and two existing
declarations made kernel-pure. Four of seven landmarks are kernel-pure;
Yang–Mills retains two nonstandard assumptions and free scalar sixteen.
The Wilson interval has zero newly cleared recorded prerequisites. Five
refutations and one model separation remain explicitly distinct.

## Verification completed before integration

```text
API baseline: AssertionError 404 != 503 (new feature absent)
API after implementation: PASS progress API: availability, authenticated sync,
  exact data, schema gate, legacy preservation
Backend semantic controls: Ran 26 tests; OK
Rendering controls: PASS: Progress rendering, missing evidence, safe references,
  distinct revisions, and fetch lifecycle
Sync prerequisite controls: Ran 6 tests; OK
Worker build: npm run build, exit 0
SVG checks: smoke-session-svg: 2 SVG(s) clean
Journal quality: 93/100 (EXCELLENT)
Baseline browser: 16 pass, 0 fail, 1 intentional D3 soft warning
Progress browser local fixtures: PASS
```

The progress browser uses the real built dashboard, generated report, real
Lean source and declaration index, and the published Atlas graph. It opens
native details by keyboard/click, checks the source viewer, confirms Explainer
only in More, checks 320/390/1440 layouts in light and dark themes, exercises
failed refresh/unknown/empty states, and requires the Atlas inspector visibly
select the Stone theorem. The initial browser failure exposed lexical viewer
dispatch; a second fixture failure needed the real declaration index rather
than the generic smoke test's empty API response. Screenshots were inspected.
The final compact evidence-strip refinement passed the same browser controls
after canonical integration. Desktop and phone screenshots were inspected;
the overview now precedes compact, expandable receipts with short revisions.

Canonical validation completed:

```text
PUPPETEER_EXECUTABLE_PATH=/Applications/Google Chrome.app/Contents/MacOS/Google Chrome make test
Test umbrella green (gate, lifecycle and release-planning checks)
node scripts/validate-dashboard-js.js dashboard/dist/index.js
Build output: V8 syntax OK (1,861,205 chars of client JS)
All pre-deploy validation checks passed
git diff --check: no errors
git diff --name-only -- '*.lean': empty
```

The first umbrella run identified a missing peripheral dependency in the
isolated existing header-stat test harness. The harness now stubs progress
render/fetch while preserving its existing metric assertions; the separate
progress tests exercise the actual implementation. The full rerun passed.

The system Homebrew Node 26.10.0 printed the successful static validation but
deadlocked during `process.exit`: a one-second process sample showed main
thread shutdown waiting for a concurrent V8 baseline compiler, which waited
for GC. That process was terminated after diagnosis. The bundled Node 24.19.0
ran the identical validator to exit 0 in under one second. Release commands
use that runtime via a command-local PATH; no global Node configuration changed.

## Preservation and limitations

The unrelated dirty `META/s912-unbounded-scope/PLAN.md` must retain SHA256
`f11bc164f5c9183bbfbd9f0050589101775d0211edd630d81c31a8b4a3984db1`
and stay outside session commits. The preservation branch at
`299cd7a2ae57a0bbd0f6b2f134c6d874065465ea` is unchanged.

Current source census and compiler evidence support the published counts.
Historical source/census pairing is retrospective review with pinned hashes,
not an original source-binding receipt. No new independent full environment
replay is claimed. The build exit file has no Git revision binding, which the
evidence strip explicitly discloses. The existing source declaration index's
namespace issue is outside scope; progress truth uses its own conservative
inventory, and source-viewer links use exact file and line.

Lifecycle commit, deployment, live verification, and publication receipt are
recorded below as they complete.

`make end` exited 0 and pushed implementation commit `5d489f7207e0c7d66cffcf6c7ddb4394b809aa47`.
Its diagnostics caught a journal-format mismatch: the multiline inline analogy
confidence was not accepted by the journal gate. The confidence now uses the
gate's explicit label, and a separate no-new-proof section satisfies the legacy
completeness check. Exact source citations also make the bibliography concrete.
The journal was rechecked before publication. Existing auxiliary warnings remain:
macOS grep/awk portability, a compliance-record parser failure, and the already
known quota-limited off-site backup path. They do not certify a fresh backup.
No workaround or fictional read/compliance receipt was written.

## Published result

Deployment from `b40deb8b36ca14c61ba0a4fbf10b8665b7c991ef` completed with
`make deploy` exit 0. Its production smoke test passed 16 checks; the full
published Progress browser test separately passed:

```text
PASS Progress browser (published API): six panels, keyboard details, source
viewer, desktop/phone More-only Explainer, 320/390/1440 dark/light, actual Atlas
focus and back navigation
PASS publication: exact report/revision, source bytes, journal/SVG twins,
heartbeat, SourceHut main, and HTTP status/no redirects
```

`publication-receipt.json` records the ten successful HTTP responses and exact
comparisons at that source revision. The application HTML matches the local
source output exactly. Cloudflare adds its own browser-check bootstrap immediately
before the closing body tag: the verifier recognizes only that exact known
bootstrap structure, records its separate hash, and compares every remaining
application byte. The raw transport shell is consequently marked non-identical,
not falsely described as byte-identical. Atlas manifest and decompressed binary
bytes match local hash `41188dafdb45`.

The published journal markdown and both SVGs match session 915 exactly; heartbeat
678 is the latest entry and matches the local source extraction. The final
journal quality is 99/100 and its explicit plain-language gate passes. Desktop
and 320px phone screenshots of the published page were inspected. The exact
Stone and ScalarField Lean source bytes also match, without any Lean edits in
this session.

The managed dashboard worktree was archived with a recoverable native snapshot;
the app's artifact listing confirms its archived status. The unrelated dirty
plan remains excluded and its preservation hash is unchanged. Final bookkeeping
commits contain verification records, generated state, and test-output/verifier
refinements; the deployed dashboard application remains the verified release
above. The publication receipt and refreshed source-state revision are kept
distinct in the dashboard.

The final state-only sync completed with exit 0. `state-sync-receipt.json`
records a second exact live report comparison: source snapshot
`62f7ae6e9dba2cb2608f41b3f19f14231afa64a6`, separately verified dashboard
publication `b40deb8b36ca14c61ba0a4fbf10b8665b7c991ef`. The application HTML
is unchanged, all six panels remain available, and the publication link now
points to this session's committed receipt. The UI correctly labels that
publication evidence as belonging to an earlier revision. The last archival
commit saves this sync's generated records; it does not claim a new application
deployment or kernel replay.

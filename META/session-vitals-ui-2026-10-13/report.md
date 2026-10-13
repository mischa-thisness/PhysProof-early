# Project session timing in dashboard vitals

This worker starts from freshly fetched `origin/main` at
`501f82d79826ff9e0852037e1668b2ec44fe2721`, in branch
`codex/session-vitals-ui`. Claim `session-vitals-ui-2026-10-13` owns only
`dashboard/src/html/client-app.js`, `tests/session-vitals-ui.mjs`, and this
evidence directory. It depends on `session-vitals-identity-2026-10-13`, whose
owner supplies the schema-2 producer and Make test wiring. No session number
was assigned to this investigation. No lifecycle, emitter, canonical report, main update or publication ran here.
The normal commit hook later regenerated scratch outputs under the integrator
exception documented below; none entered the submission.

## Behavior

The old live header displayed the vitals snapshot's conversation-derived age
as project elapsed and added transport receipt age. It could render missing
values as zero, keep ticking after completion, and show current metrics beside
a historical feed selection. Lite polls updated the payload but called an empty
widget renderer, leaving the elapsed header stale until a full Live render.

The new header identifies the project session explicitly. Timing requires the
schema-2 session identity to match the published project session, valid UTC
measurement and receipt timestamps no older than 30 minutes, dated session
start/end provenance, and an internally consistent elapsed snapshot. A matching
attributed dated startup event can identify a session before its journal/data
push, within the same bounded advance as the existing session odometer.
Active elapsed advances from the recorded start; completed duration freezes.
Unknown, invalid, future, stale and mismatched evidence displays “Elapsed
unavailable.” Historical session and investigation selections suppress these
current-session metrics. The existing age ticker refreshes the elapsed slot,
including on idle lite polls, without rebuilding the whole page.

The retained vitals renderer distinguishes unavailable proof counts/rates from
real zero values and labels recorded proof events accurately. Unverified
harness data displays “Agent metrics unavailable.” Independent project build
and sorry-count fields retain their meanings. No scientific counts or proof
classification changed.

## Evidence

`validation.json` binds the production source and test hashes to the commands
recorded in `validation.log`:

- 15 test groups execute the evaluated browser template, real Live renderer,
  retained vitals renderer and ticker. They cover active/completed clocks,
  queued snapshots, identity, startup before journal publication, malformed
  values, unknown versus zero, historical filtering and unavailable agents.
- All 29 existing header regressions pass.
- Six mutations each produce an assertion failure: completed clocks keep
  ticking; fresh delivery renews stale measurement; session mismatch ignored;
  historical selection inherits current metrics; unknown proofs become zero;
  ticker refresh removed. `verify-mutations.mjs` and `mutation-results.json`
  retain the reproducible controls.
- Module syntax, evaluated browser JavaScript, source validator and diff checks
  pass. The initial source validator reported no generated Worker bundle; the normal
  commit hook subsequently built one as described below.

`source-smoke.mjs` renders the source SPA without running asset generators. It
runs the existing dashboard smoke runner on both the original client from the
exact base commit and the candidate client. Both pass every hard assertion,
with no uncaught page errors. Both retain five expected soft warnings: the D3
fallback fixture and unserved Atlas route. These are source-shell checks, not
complete generated-Worker, route or public-deployment verification. The initial
fixture used a string replacement that interpreted replacement metacharacters;
it was corrected to callback replacement before the retained passing results.

A separate browser execution uses the real complete source SPA and isolated
in-memory synthetic measurements. `browser-controls.json` records Session 955
at 10 minutes, a completed duration fixed at 7 minutes, explicit unavailable
elapsed, and an empty current-metrics slot for a historical selection. Fixtures
are test inputs, not records of session 955 or evidence of real proof delivery.
The supplied dependency path in the smoke command points only at an existing
isolated Node dependency installation. It does not regenerate project assets.

`producer-compatibility.json` additionally binds a synthetic archive passed
through the actual backend collector at signed commit
`f1209b2da5ba459b8b4354b3d808c1c718ee74ef` into the evaluated client renderers.
It yields Session 955 at 10 minutes, two recorded proof events, 15.0/hour and
unavailable agent metrics. No real session archive was modified.

## Normal hook build and preservation

The first normal commit attempt stopped because the fresh worktree lacked
esbuild. After fixture dependencies were supplied, the named integrator
explicitly authorized a narrow scratch-output handoff for the normal hook.
Pre-hook bytes and hashes of all 19,799 unowned tracked files were saved
privately. The normal signed commit then passed secret scanning, bound checks,
source validation, the actual esbuild bundle build and prose freshness, with no
bypass flags. `hook-build.json` records the two generated deltas:
`dashboard/src/html/glossary.js` and `docs/generated/dashboard-glossary.md`.
Both were preserved privately and restored to their exact pre-hook bytes.
No unowned generated artifact was staged or committed. The generated bundle
is local build evidence for that hook run; combined canonical regeneration and
exact integrated-source verification still belong to the integrator.

The parent independently ran all 15 rendering groups and reviewed the source,
ticker, mutation results and browser evidence. Integration must take the backend
and frontend together; old producer payloads intentionally remain unverified.
The named integrator owns the combined full build, standard generated-Worker
smoke, glossary validation and any authorized public readback.

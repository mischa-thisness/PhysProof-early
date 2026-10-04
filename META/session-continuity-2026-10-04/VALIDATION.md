# Session continuity validation — session 916

Approved scope: all seven journal/heartbeat/activity recommendations plus
durable shared workflow for Claude Fable and Codex. No Lean changes.

Starting commit: `bcf4c0c76da233185b95d6eef50b6ba39ef5004e`.
Managed worktree: `/Users/m/.codex/worktrees/session-continuity/PhysProof-alpha`.
Existing dirty plan SHA256:
`f11bc164f5c9183bbfbd9f0050589101775d0211edd630d81c31a8b4a3984db1`.
Existing generated `.journal-quality.json` was also dirty; its opening hash is
`8b5e17b770a8fc5d99f570182a8a3943f5059386d311955870a67880cf449d0e`.

## Baseline

The isolated Worker build passed. The first browser attempt exited before
assertions because this new checkout had no test dependency link. Linking the
already installed canonical `tests/node_modules` resolved that setup condition;
no installation or dependency change was needed. The real browser baseline
then passed all hard assertions, with the existing intentional D3 soft warning.
Commands used bundled Node 24 and installed Google Chrome.

## Integration controls

New sync controls first failed twice as expected: the refresh pipeline did not
run the continuity builder, and no continuity-report loader existed. After
wiring those boundaries, all seven sync prerequisite tests passed. They cover
missing fields, malformed collection shapes, absent revision/time, unsupported
schema, and stopping publication when any refresh prerequisite fails.

Further test, review, preservation, and exact publication results are recorded
below as they are completed. Backend/UI/workflow detail lives in the sibling
package reports; a passing local check is not itself a deployment receipt.

## Regression and review

The first full regression run stopped at the existing freshness self-test:
the isolated checkout had no generated `heartbeats.json`, so the deliberately
stale heartbeat-count fixture had no reference count. Generating it from the
unchanged local heartbeat source made all 22 freshness fixtures pass. The next
`make test` run exited 0 and ended with `Test umbrella green (gate, lifecycle
and release-planning checks)`. Log: `/tmp/physproof-s916-umbrella.log`.

The Worker build passed using bundled Node 24. The session journal passes the
new content gate without a length or calibration-count requirement. Both
original session artworks pass strict SVG checks, including layout sketches,
contrast, the portrait twin, and text scaled to a 280px phone column.

Independent package review exercises the real record writer, lifecycle gate,
and Worker handler. It exposed original-event identity being compared only
after display truncation; the repaired API fingerprints the original payload
before normalization. Controls also cover UTC queue expiry and incompatible
versus compatible dated outcomes. Workflow review retained revised and
unverified decisions instead of silently dropping them from the next briefing.

The first complete browser fixture passed coordinated filtering, direct URLs,
history and reading-state preservation, source-viewer interaction, nonconsecutive
investigation grouping, dated warning and heartbeat follow-ups, one analogy per
event, existing activity lenses, missing-data fallback, keyboard interaction,
reduced motion, and 320/390/1440px light/dark layouts. Final review corrections
and their subsequent checks are recorded below before release.

Final UI review corrections passed both renderer controls and the real browser:
conflicting event IDs cannot be resolved; missing future capsules are distinct
from legacy records; investigation-specific decisions stay in their selected
investigation; proper titles appear in collapsed journal headers; and valid IDs
such as `constructor` do not collide with JavaScript object prototypes. SHA-256
checks compare the archived original payload with the API identity before
accepting normalized display text. Unavailable verification stays unverified.

The final 320px reader screenshot shows the title and opening outcome on the
first screen, with selection settings and context behind native disclosures.
Both light/dark modes and the desktop reader were visually inspected. The
browser regression is now part of `make test`, not an unwired one-off script.

Heartbeat 679 was saved successfully but its background synchronization did not
survive the caller lifetime: the public feed still lacked the entry and the
sync log had no corresponding run. Running `sync-heartbeats.sh` directly
completed successfully (HTTP 200, 2,679,176 bytes). The default heartbeat writer
now awaits that result for future agents; four isolated regression controls
pass for delayed acknowledgement, failure propagation, offline/nonacknowledged
publication and a missing sync script. Exact public readback of heartbeat 679
subsequently passed, with HTTP 200 and no redirects.

Two real staging controls first failed and then passed after adding the report
to the lifecycle's known database list and pre-staged keep-list. This prevents
the first `.session-continuity.json` from being silently dropped as foreign.
The fixtures use temporary repositories and execute the production staging
function and commit-boundary guard; they perform no publication.

The first canonical umbrella exposed a browser-harness prerequisite: Wrangler
serves the ignored `dashboard/dist/index.js`, and the canonical checkout still
had its prior release bundle even though the isolated build was current. The
page therefore lacked the new controls and correctly failed. The browser test
now builds its own checkout before launch, so a passing test cannot come from
a stale bundle. No product behavior was relaxed to make the test pass.

The final canonical `make test` exited 0 and ended with `Test umbrella green
(gate, lifecycle and release-planning checks)`. This run includes the repaired
browser prerequisite, 19 record tests, six event-identity tests, four heartbeat
publication tests, two staging tests, 23 workflow tests, the continuity API and
renderer controls, and the complete browser fixture. Log:
`/tmp/physproof-s916-final-umbrella.log`. Node's existing module-type warnings
are informational; no test failed. No Lean source changed and no new Lean build
or independent kernel replay is claimed by this result.

The managed worktree was archived after reviewed integration. Its two temporary
dependency symlinks were removed first. The foreign plan and preservation branch
remain outside the integration; the plan hash still matches the opening value.

Canonical `make end` exited 0 after 303 seconds, committed and pushed
`3a630b6bcd12e49627178334856f5995700f24c7`, and synchronized 847 journals.
The new capsule/content gate passed. The old closeout advisory still demanded
ten creative events and incorrectly printed zero after a GNU-awk-only parse;
it was removed in favor of the approved meaningful-update guidance. Bash syntax
and the workflow controls were rerun for that final lifecycle edit.

The closeout also reported existing emission-compliance recording and GNU grep
portability warnings, plus a nonblocking off-site backup failure because its
selected plan path does not exist. These are not claimed fixed or equivalent
to a new proof failure. SourceHut push succeeded; no fresh off-site backup or
fresh full document-read compliance is claimed. Full log:
`/tmp/physproof-s916-end.log`.

## Exact publication

`make deploy` exited 0: source-backed atlas preflight, Worker build and startup,
production JavaScript validation, all 16 production browser checks, required
data synchronization, and all six API probes passed. Log:
`/tmp/physproof-s916-deploy.log`. The paper bundler changed only source-mtime
comments in 23 generated assets; exact comparison after removing that one
comment confirmed no content change, and those incidental comments were restored.

`verify-publication.py` passed at 2026-10-04 23:26 UTC for application revision
`631aefbb923840a360d3ee9c0c7ffa8d7587349e`. The complete continuity report,
application HTML (excluding only the exact known Cloudflare bootstrap), journal
916 Markdown and SVG twins, heartbeat 679, and SourceHut main all matched.
Every HTTP request returned 200 with redirects disabled. See the immutable
release observation in `publication-receipt.json`; later metadata commits do
not constitute another application deployment.

Live browser inspection confirmed the readable capsule and expandable full
record, switching from reader focus to the three coordinated collections, and
session/investigation filtering. Session 915 shows its original heartbeat 678
beside the dated publication result and explicit date correction. Session 916
shows attributed investigation activity. Before data sync, the same page clearly
reported unavailable continuity data while retaining the original journal;
after sync and refresh the capsule appeared. Older activity outside the
available archive remains unavailable rather than receiving invented attribution.

Two create-only followups now bind heartbeat 679 and the session-continuity
investigation to the exact release receipt. Their publication is checked
separately by `verify-state-sync.py`, preserving application versus metadata
revisions. The journal and heartbeat originals are unchanged.

The final state-only sync exited 0. At 23:30 UTC, `verify-state-sync.py` passed
for source snapshot `89dc79c94a27d80edaf2bf729399596d19abba31`, retaining
application revision `631aefbb923840a360d3ee9c0c7ffa8d7587349e`. It compared
the complete report, both new followups, unchanged application HTML, journal,
artworks, heartbeat and SourceHut main. See `state-sync-receipt.json`.
The live browser independently showed both new dated outcomes and the final
attributed milestone. The pinned SourceHut receipt page loaded with the matching
JSON after its automatic browser challenge; a plain curl request received 418
and was not treated as evidence of success. No challenge was manually bypassed.

The final archival commit saves these observations and generated sync data. It
does not relabel either verified revision as the archival commit. The unrelated
plan remains byte-identical and excluded, the off-diagonal preservation branch
is unchanged, and the managed worktree is archived.

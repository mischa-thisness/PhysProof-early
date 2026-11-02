# Concurrent events share one committed ledger

Codex atomic live events worker; investigation
`codex-atomic-live-events-2026-11-02`, assigned session 1028.
Fresh fetched base: `4cee15d68151a8a7290cf94b5095858c4ecca05b`.
Branch: `codex/atomic-live-events-2026-11-02`.

Two concurrent event requests could each read the same KV ring, append their
own event, return success, and overwrite one another. A retained reproduction
against the exact predecessor demonstrates both distinct-ID loss and concurrent
same-ID conflict acceptance. This is a demonstrated failure mode, not proof of
the cause of any particular historical missing event or of deployed-source
equivalence.

The replacement gives the normal live-event ring one SQLite Durable Object.
Identity checking, insertion, retention and revision advancement commit in one
transaction. `/api/events` and event-bearing `/api/state` read a coherent event
snapshot; the state ETag uses that snapshot's revision. A delayed or failed KV
activity stamp cannot hide an event behind a stale 304. Gauge telemetry and
history remain separate KV-backed systems outside this repair.

## Behavior and compatibility

- Explicit IDs preserve exact retries and reject different content with 409.
  Legacy idless events retain the last-500-row deduplication rule, including its
  distinction from ID-bearing events.
- Successful writes retain the newest 1,000 events. Prepared serialized records
  are limited to 16 KiB UTF-8 each; oversized records receive a descriptive 413
  with no mutation. The existing raw request limit remains separate. A maximum
  ring fits below 16 MiB, so another within-limit record can replace its oldest
  member without an aggregate-capacity deadlock.
- Missing or unreachable event storage returns 503 for event writes and reads;
  unrelated state and gauges remain available. No unsafe KV fallback silently
  accepts new events.
- The store imports the available legacy ring once, preserves KV, rejects
  conflicting IDs and oversized legacy records, and checks actual serialized
  size as well as raw input size. Initialization persists across runtime restart.
  This does not recover events absent from the available legacy snapshot.
- The object uses the supported plain exported HTTP class, with explicit
  constructor context and `fetch`. It uses no RPC inheritance or external
  platform import, preserving existing Node imports of the built Worker.
- The primary Worker owns the namespace. Every configured secondary Worker
  binds to that primary script. All targets' current settings and migration
  states are validated before the first upload; unexpected tags fail closed.
  Initial deployment creates `live-events-v1`, and repeat deployment omits the
  creation migration. Existing bindings and secrets are inherited without
  printing secret-bearing metadata. An extra upload failure now fails the
  deployment verdict with an explicit incomplete-cutover message.

The initial public readback returned 1,000 events totaling 707,879 response
bytes, with a maximum serialized record of 4,716 bytes. Those observed records
fit the new limit. This is a dated public snapshot, not an atomic KV inventory
or evidence that no writer was in flight; see `public-ring-before-cutover.json`.

## Validation records

`runtime-final-validation.json` binds the final ordinary-class sources to
17 real SQLite/Miniflare scenarios, the continuity API suite, ten ETag cases,
four header cases, syntax checks, and the predecessor race reproduction.
The scenarios include parallel distinct IDs, identical retries, conflicting
content, auth and transformation preservation, legacy-window boundaries,
state/body revision coherence, restart migration, and a readable ring of
1,000 maximum-sized Unicode records. The capacity bound is not a universal
heap-usage proof for every deeply nested JSON shape.

`deployment-validation.json` and
`deployment-ordinary-class-followup.json` bind the deployment sources to 18
metadata/preflight controls, 33 verdict checks, nine teardown checks and 15
browser-gate checks. The followup records restoration of the esbuild and memo
fixture changes when the ordinary HTTP class removed the need for them.
`runtime-spa-validation.json` records the real-store binding added to the SPA
test harness, preserving all five original client-regression groups.

The first copied cache contained Wrangler 4.85.0 despite the 4.94.0 lockfile.
The final runtime tests use `npm ci` dependencies: Wrangler 4.94.0,
Miniflare 4.20260521.0, esbuild 0.25.12, on Node v26.12.1. Earlier exploratory
and intermediate source receipts remain attempt-specific. Failed regression
attempts are retained rather than overwritten. No dependency pin was changed.

The parent's combined bundle, browser, unchanged memoization checks, broader
dashboard suite, source review, artifact hashes and generated-input disposition
are recorded in `combined-validation.json` and `source-review-final.json`.
Browser smoke intercepts API responses and establishes shell behavior; the
separate real-storage tests establish the new event path. Neither establishes
production deployment or a distributed cutover.

## First-cutover handoff to the integrator

1. Review the fixed submitted commit and integrate it through the normal build
   and dashboard gates. Regenerate canonical outputs in the canonical checkout.
2. Arrange a brief quiet window for normal event writers across the configured
   public Workers, allow old in-flight requests to drain, and retain the current
   authored event archives and available legacy KV ring for reconciliation.
3. Use the canonical deployment path. The preflight validates every target,
   but the sequential uploads themselves are not an atomic multi-Worker switch.
   An incomplete extra upload must be repaired before claiming the cutover done.
4. Verify both Worker endpoints use the intended common namespace. Replay any
   legacy-only archived events through the authenticated normal endpoint with
   their original IDs and contents; verify exact-ID public payload readback and
   normal cache revalidation, then resume writers.
5. Record the actual integration/deployment revisions and close all three
   registry claims for this one logical change: the main task, the additional
   deployment-regression scope, and the SPA-regression scope.

The worker has not deployed, stopped another seat's process, modified canonical
lifecycle stores, or claimed live durability. Historical records and existing
Lean statements are preserved. The original route-snapshot utility still
models a KV-only environment; its event route correctly reports unavailable
without the newly required binding and is not a configured-deployment check.

## Source references

Cloudflare documents [HTTP Durable Object invocation](https://developers.cloudflare.com/durable-objects/best-practices/create-durable-object-stubs-and-send-requests/),
the [ordinary exported class template](https://raw.githubusercontent.com/cloudflare/durable-objects-template/master/src/index.mjs),
[SQL storage transactions](https://developers.cloudflare.com/durable-objects/api/sqlite-storage-api/),
and the [Worker upload metadata API](https://developers.cloudflare.com/api/resources/workers/subresources/scripts/methods/update/).
The installed Wrangler implementation supplies the service migration-tag shape;
the settings response alone is not treated as evidence of an absent migration.

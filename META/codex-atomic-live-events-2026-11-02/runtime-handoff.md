Runtime implementation handoff — Codex atomic live events worker, session 1028.

Base: `4cee15d68151a8a7290cf94b5095858c4ecca05b`. Task:
`codex-atomic-live-events-2026-11-02`. Runtime source is frozen at the hashes
in `runtime-final-validation.json`; no commit, lifecycle action, mailbox
operation, deployment, or live mutation was performed by this subagent.

The normal `/api/event` handler now sends prepared events to the single
`LIVE_EVENTS` Durable Object named `physproof-live-events-v1`. SQLite stores
one event per row. Identity comparison, append, 1000-row retention and revision
updates commit in one synchronous transaction. Exact ID retries preserve the
original event and revision; changed content under an existing ID returns 409.
Legacy text dedup still considers the last 500 rows, without confusing an
identified event with a legacy event containing the same text.

`/api/events` and events-bearing `/api/state` requests read the same authoritative
store. State obtains one snapshot before computing its conditional-response tag
and reuses that snapshot for the response body. Its tag includes the committed
revision, so an unchanged, failed or delayed KV activity stamp cannot conceal a
new event behind 304. The compatibility KV activity write is best effort after
commit. Missing or failed bindings return JSON 503 without a KV ring fallback.
Unrelated state selections and existing gauge handlers retain their behavior.

Each newly stored prepared event is limited to 16 KiB of serialized UTF-8,
including server metadata and the identity fingerprint. This is an additional
constraint on custom metadata beyond the existing request-length check and
presentation truncation. An oversized prepared event returns JSON 413 before
any event, activity or revision changes. The aggregate bound is literal
16 MiB, enough for 1000 records of 16 KiB plus 1001 array punctuation bytes.
Thus any valid replacement remains admissible under the existing count-based
retention rule. Payload fields are not silently removed to satisfy the limit.

On first access, the object imports the available legacy KV ring once. It
preserves event payloads and fingerprints, coalesces identical IDs, and rejects
conflicting IDs. Raw legacy size, actual serialized unique-row sizes, and the
aggregate size are checked; compact numeric JSON cannot bypass the serialized
limits. Invalid or oversized legacy data fails closed, leaving KV unchanged for
explicit reconciliation. The initialized flag and imported events persist
across an actual local workerd restart.

The class is a plain exported HTTP-only Durable Object, with its provided
context saved explicitly. It uses `fetch` and does not rely on Durable Object
RPC. This avoids a `cloudflare:workers` import in the built Worker and preserves
existing Node-imported Worker fixtures. Cloudflare documents this form in its
[Miniflare Durable Objects guide](https://developers.cloudflare.com/workers/testing/miniflare/storage/durable-objects/)
and [official Durable Object template](https://github.com/cloudflare/durable-objects-template/blob/main/src/index.mjs).

Final validation is recorded in `runtime-final-validation.json`, with commands,
source SHA-256 values, log SHA-256 values, actual versions and unchanged-source
verification. All checks exited 0:

- `node tests/live-event-store.mjs`: 17 cases using the production SQLite class
  inside real Miniflare/workerd. Includes concurrent distinct IDs, exact retries,
  conflicting IDs and legacy retries; mixed ID/legacy behavior; auth,
  transformations and structured payload readback; coherent state/ETag races;
  retention and filters; restart migration; exact 499/500-row dedup boundary;
  1000 maximum-sized Unicode records; atomic 413; valid maximum replacement;
  oversized and numerically expanding legacy data; unavailable bindings.
- `node tests/session-continuity-api.mjs`: existing identity, attribution,
  transformation and pre-write validation regressions, now using the real DO.
- `node tests/dashboard-etag-revalidation.mjs`: 10 cases covering state and
  telemetry validators, sync failures and weak conditional requests.
- `node tests/dashboard-api-headers.mjs`: 4 cases including unavailable-store
  JSON/CORS/cache headers.
- Eight JavaScript syntax checks and scoped `git diff --check`.
- `node META/codex-atomic-live-events-2026-11-02/runtime-race-reproduction.mjs`:
  deterministic read barrier against the exact predecessor handler reproduces
  two successful responses with only one distinct event retained, and two
  successful responses for conflicting content under one ID. It is a mechanism
  reproduction, not a diagnosis of a particular historical public event.

These final checks used Node v26.12.1, Wrangler 4.94.0, Miniflare 4.20260521.0
and esbuild 0.25.12 after the parent's private `npm ci`. Earlier exploratory
runs used Wrangler 4.85.0 and Miniflare 4.20260424.0; they are not lock-exact
evidence. `runtime-validation.json` preserves the passing lock-exact attempt
before the small change from the base class to the plain HTTP class. The
`runtime-final-*` receipt and logs are the final-source evidence.

Integration and deployment are owned by the parent/integrator. Local tests do
not establish a distributed legacy cutover, recover previously lost events,
or prove public presence. Available KV can omit old-deployment in-flight writes;
cutover requires archive reconciliation and exact-ID public readback. HTTP 200
must not be presented as public readback. All deployed dashboard Workers must
bind the same primary namespace. Sysmetrics and sync-history KV races are
outside this change. Normal 1000-row retention still bounds ID deduplication;
this is not an unbounded historical event ledger.

# Worker: sharded search index

Worker task `claude-search-index-shards-2026-10-25` (Claude Fable worker loop, worktree
`.worktrees/claude-updates-2026-10-25`, base `d57552c64`). Companion of `claude-deploy-index-argon-2026-10-25`.

## Why

`/api/search-index` stores the whole index as one KV value and refuses bodies over 24 MiB because a KV value is
capped at 25 MiB. On 2026-10-25 the index is 25,676,307 bytes (26,552 chunks over 957 Lean files), so the live
index can no longer be refreshed at all; raising the budget is impossible past the KV ceiling.

## What changes (`dashboard/src/api/routes.js`)

- New `POST /api/search-index-shard` (same `X-Sync-Key` auth and rate limit as the single-key route). Body:
  `{build, shard, shards, chunks}` with `build` a 12–64 hex id, `shards` ≤ 64, the same per-chunk validation
  as before and the same 24 MiB per-request budget. Each part is stored under
  `search-index-part-<build>-<i>` with a small `-meta` key. Only the final part switches readers: it verifies every
  earlier part of the build exists (409 "nothing switched" otherwise), writes `search-index-meta`
  `{build, shards, count, bytes, updated}`, deletes the previous build's parts and the legacy single key.
- `GET /api/search`: if `search-index-meta` carries `shards`, the parts are read one at a time and concatenated,
  and kept per isolate keyed by build id (the resident index is released before a different build is loaded,
  so an isolate never holds two parsed indexes); otherwise the legacy `search-index` key is read exactly as before.
- Propagation window (review fix-forward): KV is eventually consistent, so an edge may see the new meta before
  every new part. The commit keeps ONE previous generation (`meta.previous`) and the legacy key for one more
  generation, retiring only the generation before; the read path falls back to `meta.previous` when the newest
  generation is not fully visible, then to the legacy key.

## Verification

Committed test `tests/search-index-shards.mjs` (Node, in-memory KV stub against the built Worker `dashboard/dist/index.js`; exits non-zero on any failed check) covers:
legacy upload 200 and searchable; shard 0 of 2 → 200 `committed:false` and readers still see the legacy index;
shard 1 of 2 → 200 `committed:true`, search returns all chunks from both parts, the legacy key is retained for
one generation, the part keys plus meta are present; malformed build id → 400; shard index out of range → 400; final part without its earlier
part → 409 and the committed build still serves; no auth → 401; three generations in sequence keep one previous generation, retire the one before, and drop the legacy key after a sharded generation has been the fallback; hiding the newest generation's parts makes readers serve the previous one (propagation window). `node --check` passes; `npm run build` and
`node scripts/validate-dashboard-js.js` (src and dist) pass; `node tests/dashboard-smoke.js` passes
(1 pre-existing soft warning).

## Integrator requests

Land with the builder change and deploy; the builder refuses to shard against a Worker without this route, so
order does not matter for safety, only for when the live index refreshes.

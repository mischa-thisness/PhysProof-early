# TODO: Fix Live Dashboard Updates

The live feed at https://physproof.thisness.us/live is not being updated.

## Pipeline
`scripts/emit.sh` → `POST /api/event` (with X-Sync-Key) → Cloudflare KV → `/live` polls `/api/state`

## Things to check

1. **`.env` configuration** — `emit.sh` exits silently if `PHYSPROOF_DASH_URL` or `PHYSPROOF_SYNC_KEY` aren't set
2. **Cloudflare Worker `SYNC_KEY`** — must match the key in `.env`, otherwise POSTs return 401
3. **`emit.sh` not being called** — needs to be invoked during sessions: `./scripts/emit.sh TYPE TARGET MESSAGE`
4. **KV namespace binding** — `wrangler.toml` must bind `PHYSPROOF` KV namespace correctly
5. **Test with curl** — `curl -v -X POST $PHYSPROOF_DASH_URL/api/event -H "X-Sync-Key: $PHYSPROOF_SYNC_KEY" -H "Content-Type: application/json" -d '{"type":"test","target":"test","message":"ping"}'`

## Key files
- `scripts/emit.sh` — event emitter
- `dashboard/src/index.js` — Worker (lines 50-67: event endpoints, lines 1810-1919: live view render)
- `dashboard/wrangler.toml` — KV namespace config
- `.env` — dashboard URL and sync key

# Per-session-key refactor — implementation spec (the "deeper fix")

Session 576/577, 2026-05-30. Companion to `META/journal-push-500-diagnosis.md`.

**Status: SPEC ONLY — NOT IMPLEMENTED.** Authored because the user approved
"execute deeper fix," but the tool-output/Read channel was intermittently
TRUNCATING and CORRUPTING results during the work window (evidence: a `grep -n`
returned prose grep cannot emit; multiple 5-line Reads of routes.js / tmp files
truncated mid-line). A multi-region rewrite of the LIVE dashboard worker
(`dashboard/src/api/routes.js`) cannot be done safely without reliable reads —
the journal browser could break in a way the deploy's Puppeteer smoke (10 core
checks) does not cover, and it couldn't be visually verified on the bad channel.
Execute this in one clean pass when Read is reliable.

## What item 1 already fixed (DONE, do not redo)
- `scripts/push-dashboard.sh` `PARALLEL_WORKERS 8→1` (commit b5df08d51).
- Re-push done via `make sync`: **"✅ Pushed 501 session journals (34 chunks,
  1-way parallel)"**, 0 failed. The HTTP 500s are gone.
- Live `/api/sessions` count = **100** (NOT 501) because the server caps the
  single blob at `slice(-100)` (routes.js:457). **Lifting that 100-cap is the
  main user-visible win of this refactor** (the race-elimination is already
  achieved by workers=1).

## Confirmed facts (from clean reads)
- Storage today: ONE KV key `"sessions"` = JSON array of full entries
  `{id, summary, goal, result, markdown, svg, sorrys_proved, timestamp, pushed_at}`.
- **Client has NO on-demand fetch**: `grep -c "fetch('/api/session/'" shell.js`
  = 0; `.markdown` used 12×. So the client renders journal markdown EAGERLY from
  whatever `/api/state` and `/api/sessions` return. => **endpoint response
  shapes MUST be preserved exactly** or the journal browser breaks.
- Server consumers of `"sessions"` (routes.js):
  1. `/api/state` (~L70-89): returns `sessions: safeSessions.slice(-30)` (last
     30 FULL entries) when `include` has "sessions".
  2. `POST /api/session` (L406-458): read-modify-write, dedupe, sort,
     `put("sessions", JSON.stringify(sessions.slice(-100)))`. THE BUG SITE.
  3. `GET /api/sessions` (L461-468): returns `{sessions:[{id,goal,sorrys_proved}],
     count}` (summaries).
  4. `GET /api/session/:id` (L471-481): finds one entry in the blob.
  5. `DELETE /api/session/:id` (L490-~500): read-modify-write, removes one.

## Design — conservative per-key (preserves ALL response shapes)
Storage: one KV key per session, `session:<id>` → full entry JSON, with KV
**metadata** `{id, goal, sorrys_proved, timestamp}` (keep < 1024 B; truncate goal
to ~180 chars) so summaries can be served from `list()` WITHOUT value reads.

Rewrite the 5 sites:

1. **POST /api/session** — replace the blob read-modify-write with per-key writes:
   - Parse entries (same as now: `Array.isArray(body.sessions) ? body.sessions : [body]`).
   - For each item build the SAME `entry` object as today (preserve svg-carry-over:
     if `!item.svg`, first `get("session:"+sid,"json")` to keep existing svg).
   - `await env.PHYSPROOF.put("session:"+sid, JSON.stringify(entry), { metadata: {
     id: sid, goal: (entry.goal||"").slice(0,180), sorrys_proved: entry.sorrys_proved||0,
     timestamp: entry.timestamp } })`.
   - Do writes for the chunk with `Promise.all` (different keys → no contention).
   - Return `{ ok:true, count: entries.length }` (unchanged).
   - NO slice(-100). NO shared-key write. Race + cap both gone.

2. **GET /api/sessions** — list metadata, no value reads:
   - `const it = await env.PHYSPROOF.list({ prefix: "session:" });`
   - `let summary = it.keys.map(k => k.metadata || {}).filter(m=>m.id)
        .map(m => ({ id:m.id, goal:m.goal||"", sorrys_proved:m.sorrys_proved||0 }));`
   - sort by numeric id; `return Response.json({ sessions: summary, count: summary.length }, {headers})`.
   - FALLBACK: if `it.keys.length === 0`, read old `"sessions"` blob and map as today
     (zero-downtime until re-push populates per-key).
   - NOTE KV `list` caps at 1000 keys/call; 501 sessions fits. If it ever exceeds
     1000, page with `cursor`.

3. **GET /api/session/:id** — `const s = await env.PHYSPROOF.get("session:"+sid,"json");`
   if `s` return it; else FALLBACK to scanning the old blob; else 404. (Shape: same
   single-entry object as today.)

4. **DELETE /api/session/:id** — `await env.PHYSPROOF.delete("session:"+sid);`
   (also delete from old blob if present, for cleanliness). No race.

5. **/api/state sessions field** — must still return last-30 FULL entries (client
   eager-renders). Source from per-key:
   - `const it = await env.PHYSPROOF.list({ prefix:"session:" });`
   - take the last 30 keys by numeric id; `Promise.all(last30.map(k =>
     env.PHYSPROOF.get(k.name,"json")))`; that's 1 list + ≤30 gets, parallelized.
   - FALLBACK: if list empty, read old `"sessions"` blob `.slice(-30)` as today.
   - Cost: ~30 KV reads per `/api/state` (the hot bootstrap path). Acceptable
     (free tier 100k reads/day ≈ 3000 loads/day headroom; gets run in parallel).
     If cost matters later, keep a denormalized `sessions-recent` blob (last 30)
     updated serially on POST — but that reintroduces a (now serial, safe)
     shared-key write; only add if read cost proves real.

## Migration / cutover (zero-downtime)
1. Deploy the new code WITH the blob-fallbacks above. Live site keeps working off
   the old 100-entry blob (fallback) since per-key is empty.
2. `make sync` (re-push) → POST writes all 501 as `session:<id>` per-key.
3. Reads now hit per-key (501 available); fallbacks never fire.
4. Verify (below). Later, optionally `delete("sessions")` blob + drop fallbacks.

## Implementation mechanics on a FLAKY channel
- Use deterministic tools: `Edit` matches against the ON-DISK file (fail-loud, no
  silent corruption) — author each `old_string` from a CLEAN read of that exact
  region; if a read looks truncated/garbled, RE-READ until clean before editing.
- Hard gates that DON'T depend on reading large output:
  - Build: `cd dashboard && node esbuild.config.mjs; echo $?` must be 0.
  - Deploy: `make deploy` — its pre-deploy Worker-startup test + post-deploy
    Puppeteer Layer-3 must pass; the script refuses to ship a non-starting worker.
- Edit `routes.js` (src). Never edit `dist/index.js` (esbuild artifact).

## Verification recipe (numeric — trustworthy on a flaky channel)
- `curl -fsS $URL/api/sessions | python3 -c "import sys,json;print(json.load(sys.stdin)['count'])"`
  → should be ~501 (NOT 100) after re-push. (The cap-lift proof.)
- `curl -fsS "$URL/api/state?include=sessions" | python3 -c "import sys,json;d=json.load(sys.stdin);print(len(d['sessions']))"`
  → should be 30, and each element should still have a `markdown` field
  (`print('markdown' in d['sessions'][0])` → True). (The shape-preserved proof.)
- `curl -fsS $URL/api/session/575 | python3 -c "import sys,json;print('markdown' in json.load(sys.stdin))"`
  → True.
- Manually load the dashboard journal browser and confirm an OLD session (e.g.
  #200, previously beyond the 100-cap) now renders. THIS is the check the
  automated gates do not cover — do it on a clean channel.

## Rollback
`git revert <refactor-commit> && make deploy`. The old blob is untouched by the
new writes (new code writes `session:*` keys, leaves `"sessions"` as-is), so
revert restores the prior behavior immediately; per-key keys become orphaned but
harmless.

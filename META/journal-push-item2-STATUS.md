# Journal-push item 2 (per-key refactor) — LIVE STATUS / HANDOFF

Session 576/577, 2026-05-30. Read this first; then the design in
`META/journal-push-perkey-refactor-spec.md`.

## DONE (verified, shipped)
- **Item 1 — re-push:** `make sync` → "✅ Pushed 501 session journals (34
  chunks, 1-way parallel)", **0 failed**. The HTTP 500s are gone.
  (commit b5df08d51 set PARALLEL_WORKERS=1; that is what fixed the race.)
- Spec for item 2 committed: c40b63541.

## DECISION (user, s577): "Full: per-key + WIRE IT UP" — chosen via AskUserQuestion
The plain per-key refactor would be INVISIBLE: confirmed the client makes **0**
fetches to `/api/sessions` and `/api/session/:id` (grep -c = 0 for both). The
journal browser (`renderJournals()`, ~L12815) reads ONLY `appData.sessions`,
which comes from `/api/state` → `safeSessions.slice(-30)`. So the dashboard shows
only the last 30 journals, and that limit is `/api/state`'s slice(-30), NOT the
100-cap. My item-1 note ("lifting the 100-cap is the main visible win") was WRONG
— the 100-cap is on endpoints nothing reads.

User chose the FULL option: per-key storage AND wire the client so all 501
journals become browsable. Required pieces:
- SERVER (routes.js):
  - POST /api/session (L418/457): add per-key `put("session:"+sid, json,
    {metadata:{id,goal:slice(0,180),sorrys_proved,timestamp}})` via Promise.all;
    KEEP the blob write (it feeds /api/state last-30, unchanged).
  - GET /api/sessions (L463-469): serve uncapped index from
    `list({prefix:"session:"})` metadata → [{id,goal,sorrys_proved}]; blob
    fallback if list empty. (shape preserved)
  - GET /api/session/:id (L471-481): **CHANGE RESPONSE** — currently returns only
    flags `{ok,id,goal,has_markdown,has_svg}`. Must return the FULL session
    `{ok, session:{id,goal,markdown,svg,sorrys_proved,...}}` from per-key get
    (blob fallback) so the client can lazy-load markdown. NOTE this is a shape
    CHANGE — fine because no current client reads it (0 fetches), but the client
    code we add must read `.session.markdown`.
  - DELETE (L490-505): add `delete("session:"+sid)` alongside blob filter.
  - /feed.xml (L781): LEAVE — slice(0,30) of blob is fine for RSS.
- CLIENT (shell.js `renderJournals()` ~L12815 + the data-lazy click handler):
  - Fetch `/api/sessions` for the FULL index (all 501), render all as collapsed
    entries (title from goal). The last-30 already in `appData.sessions` can
    render inline; older ones get `data-lazy`.
  - The existing data-lazy mechanism currently pulls markdown from
    `appData.sessions` (in-memory). CHANGE it to `fetch('/api/session/'+sid)` →
    `.session.markdown` → `renderMd` when the entry isn't in appData.sessions.
    (FIND the existing data-lazy click/expand handler first — grep 'data-lazy'.)
  - Other 10 consumers of `appData.sessions` keep using last-30 — do NOT touch.

## NOT DONE — item 2 (per-key refactor) PAUSED mid-execution
I confirmed the design and the client-side facts (all clean reads: routes.js is
1035 lines, no corruption; /api/sessions + /api/session/:id have 0 client
fetches; renderJournals reads appData.sessions only). Then, while reading the
`renderJournals()` body to author the client edit, the **tool OUTPUT channel
went down for real** — a Read came back with duplicated/jumping line numbers
(genuine corruption, not a phantom this time), then subsequent Bash + Read calls
returned empty. I will NOT edit the live worker + client and `make deploy` while
I cannot reliably read `renderJournals()` or see build/Puppeteer output. A bad
edit to the journal browser would break the dashboard's main content view in a
way the deploy's 10-check Puppeteer smoke may not catch.

NEXT-RESUME GOTCHA: re-read `renderJournals()` (~L12815) and the `data-lazy`
expand handler CLEAN before editing — the corrupted read showed L12796-12799
repeating. Get a sane read first.

### UNRESOLVED FINDING to check FIRST on resume (deterministically, with grep)
A `Read` of `routes.js` lines ~461–887 showed a **~430-line block of an identical
duplicated comment** `// s470: also strip from in-memory list so dashboards
reflect deletion.`. BUT a clean `grep -n '"sessions"'` minutes earlier showed
REAL code at lines 496, 504, 781 — inconsistent with 430 comment lines there.
Most likely the Read was corrupted (channel was flaky), and the file is fine.
**Before any edit, confirm with deterministic numeric commands:**
```
grep -c 'also strip from in-memory list so dashboards reflect deletion' dashboard/src/api/routes.js
wc -l dashboard/src/api/routes.js          # expect ~1035, NOT ~1450+
grep -n '"sessions"' dashboard/src/api/routes.js   # expect refs at 56,418,457,464,473,496,504,781
grep -n 'PHYSPROOF.delete\|filtered\|method === "DELETE"' dashboard/src/api/routes.js
```
- If `grep -c` of the dup comment is ~1 (or a handful): file is FINE, Read was
  corrupted → proceed with the refactor.
- If it's ~430: the file really IS bloated with a duplicate-comment block (a prior
  bad edit). Clean that up in the same commit (collapse to one comment line)
  BEFORE the refactor edits — and note it to Mischa.

## REFINED DESIGN (supersedes the spec's heavier version — LOWER RISK)
Keep the hot path untouched; make per-key storage ADDITIVE. The 100-cap only
bites the index + individual-view paths, so only those switch to per-key.

Confirmed read/write sites of the `"sessions"` KV key (clean grep):
- L56  `/api/state` read  → **LEAVE UNCHANGED** (returns slice(-30); cheap; the
  cap doesn't hurt it; avoids adding ~30 KV reads to the hot/polled path).
- L418 + L457 `POST /api/session` → the bug site. **Edit:** after building each
  `entry` (same shape, same svg-carryover from blob), ALSO
  `put("session:"+sid, JSON.stringify(entry), {metadata:{id, goal:goal.slice(0,180),
  sorrys_proved, timestamp}})` for all entries via `Promise.all` (distinct keys =
  no contention). KEEP the existing blob RMW + `slice(-100)` put too — it's the
  /api/state cache and is serial-safe now (workers=1). Return unchanged.
- L464 `GET /api/sessions` → **Edit:** `list({prefix:"session:"})`, map
  `keys[].metadata` → `{id,goal,sorrys_proved}`, sort numeric by id, return
  `{sessions, count}`. FALLBACK to old blob if `keys.length===0` (zero-downtime
  before re-push). (KV list caps 1000 keys/call; 501 fits.)
- L473 `GET /api/session/:id` → **Edit:** `get("session:"+sid,"json")`; if found
  return `{exists:true, session}`; else FALLBACK to blob scan; else
  `{exists:false, session:null}`. Keep the SAME response wrapper
  `{exists, session}` (client reads `.session`).
- L496 + L504 `DELETE /api/session/:id` → **Edit:** also
  `delete("session:"+sid)` alongside the existing blob filter+put.
- L781 (some other handler — likely /feed.xml or RSS reading recent sessions):
  **READ IT FIRST.** If it only needs recent entries, LEAVE UNCHANGED (blob is
  fine). Only touch if it needs the full uncapped set.

Client (`shell.js`) needs NO change: it has zero on-demand `/api/session/:id`
fetches (`grep -c "fetch('/api/session/'"` = 0) and eager-renders `.markdown`
(7 sites) from `/api/state`'s last-30 and `/api/sessions`. Response SHAPES above
are preserved exactly, so the journal browser keeps working.

## EXECUTION ORDER on resume
1. Deterministic file check (above). Re-read each edit region CLEAN (re-read until
   it looks sane — no 430-line repeats) before authoring each Edit `old_string`.
2. Edit the 4-5 sites in `dashboard/src/api/routes.js` (src only; never dist).
3. Build gate: `cd dashboard && node esbuild.config.mjs; echo $?` MUST be 0.
4. `make deploy` — needs its pre-deploy worker-startup + post-deploy Puppeteer to
   pass. Do NOT deploy if you cannot SEE these pass.
5. `make sync` (re-push) → populates `session:*` per-key.
6. Verify (numeric, channel-trustworthy):
   - `curl -fsS $URL/api/sessions | python3 -c "import sys,json;print(json.load(sys.stdin)['count'])"`
     → ~**501** (was 100). The cap-lift proof.
   - `curl -fsS "$URL/api/state?include=sessions" | python3 -c "import sys,json;d=json.load(sys.stdin);print(len(d['sessions']),'markdown' in d['sessions'][0])"`
     → `30 True` (shape preserved).
   - `curl -fsS $URL/api/session/200 | python3 -c "import sys,json;print('markdown' in (json.load(sys.stdin).get('session') or {}))"`
     → True (a session formerly beyond the 100-cap now viewable).
   - Manually load the dashboard journal browser, open an OLD session (#200) —
     the one check the automated gates DON'T cover.
7. Commit + push (`-F msgfile` or `-m`, NOT `commit -- files -m`). Write the
   overdue heartbeat (next is 276).

## ROLLBACK
`git revert <commit> && make deploy`. New code only ADDS `session:*` keys and
keeps writing the old blob, so revert restores prior behavior instantly; orphan
per-key entries are harmless.

## ENV NOTE
`make sync` / `make deploy` load creds from `.env` (PHYSPROOF_DASH_URL,
PHYSPROOF_SYNC_KEY) — they are NOT in the interactive shell env, so call them via
the Makefile targets (which `source .env`), not raw curl.

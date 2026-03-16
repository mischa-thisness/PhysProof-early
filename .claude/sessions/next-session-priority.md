# Next Session Priority: Full Journal in Dashboard

## What
The SESSION JOURNAL panel on physproof.thisness.us shows only short summaries. It should show the **full content** of each `JOURNAL/session-*.md` file, rendered as markdown.

## Changes needed

### 1. `scripts/push-dashboard.sh`
- Read each `JOURNAL/session-*.md` file fully
- POST the entire markdown content to `/api/session` as a `content` field
- Fix `grep -P` → `grep -E` for macOS compatibility
- Push ALL session files, not just the latest

### 2. `dashboard/src/index.js`
- `/api/session` endpoint: store full `content` field in KV
- Session journal panel: render full markdown (convert to HTML)
- Add a simple markdown→HTML renderer (or use `<pre>` with whitespace)
- Make the panel scrollable per-session (collapsible sections?)
- Keep it synced: `make end` or `make deploy` should always push all journals

### 3. Sync strategy
- `push-dashboard.sh` should iterate ALL `JOURNAL/session-*.md` files
- Dashboard KV stores full content keyed by session ID
- Panel renders most recent sessions with full content, older ones collapsed

## User instruction
"always keep this frame in sync with /Users/m/projects/PhysProof/JOURNAL"

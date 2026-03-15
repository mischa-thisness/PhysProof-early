# Phase 1: Infrastructure Foundation - Research

**Researched:** 2026-03-14
**Domain:** Cloudflare Workers, Durable Objects WebSocket Hibernation, KV, Lean source scanning
**Confidence:** HIGH

## Summary

Phase 1 deploys a fully isolated Cloudflare Worker (`physproof-v2`) at `gsd.physproof.thisness.us` with Durable Objects for WebSocket real-time push, its own KV namespace (`PHYSPROOF_GSD`), an independent sorry/proof scanner, an event emission pipeline, and API token auth for writes. The v2 Worker shares zero code or infrastructure with the existing v1 dashboard at `physproof.thisness.us` -- the only shared artifact is the `PhysProof/*.lean` source files.

The technology stack is well-understood: Cloudflare Workers (ES modules), Durable Objects with the Hibernatable WebSocket API (SQLite storage backend), Workers KV for state persistence, and `wrangler deploy` for deployments. The project already has a working v1 dashboard deployed via curl API, but v2 uses `wrangler deploy` instead -- required because Durable Object migrations can only be applied through wrangler. Authentication uses `CLOUDFLARE_API_KEY` + `CLOUDFLARE_EMAIL` environment variables (Global API Key from 1Password), which wrangler supports natively.

**Primary recommendation:** Use TypeScript for the Worker + DO code (better DX with typed RPC methods and `DurableObject` base class), custom domain routing (`custom_domain = true` in wrangler.toml for automatic DNS), and the Hibernatable WebSocket API with `acceptWebSocket()` for cost-efficient real-time push. Events are persisted as individual KV keys (`event:{timestamp}`) for catch-up on reconnect. The sorry scanner should be a standalone script (Python or Node) that POSTs results to the v2 API.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Use `wrangler deploy` (not curl API) -- required for Durable Object migrations
- Auth via env vars from 1Password: `CLOUDFLARE_API_KEY` + `CLOUDFLARE_EMAIL` set via `op read` before `wrangler deploy`
- Worker name: `physproof-v2`
- Code lives in `dashboard-v2/` directory (sibling to `dashboard/`, same repo)
- Deploy script auto-seeds KV with current sorry-db + dependency data on first deploy
- Own subdomain: `gsd.physproof.thisness.us` (completely separate from v1)
- Workers route in `wrangler.toml`
- SPA model -- single HTML page with JS handling all views/tabs
- Cloudflare account: `0e9177e2217d7e43ef702b28ef906314` (thisness.us zone)
- Fine-grained events with full taxonomy (proof, session, solver events)
- Events persisted in KV as individual keys: `event:{timestamp}`
- Maximal retention -- keep all events, no cap
- New emit script at `dashboard-v2/scripts/emit.sh`
- Local scan + push pattern for sorry scanner
- Scanner extracts sorrys AND dependency edges (imports) AND proved theorem bodies
- Runs on demand + automatically on session end
- Completely independent of v1's sorry-scan.sh and .sorry-db
- KV namespace: `PHYSPROOF_GSD`
- Single `state` key for sorry-db data (JSON blob)
- Individual keys for events: `event:{timestamp}`
- Separate keys: `solver-queue`, `sessions`, `proofs`
- Same token value as v1 (`PHYSPROOF_SYNC_KEY`) -- one secret for both dashboards
- Stored in .env (local) and 1Password (source of truth)
- .env gets `PHYSPROOF_V2_URL=https://gsd.physproof.thisness.us`
- Subtle WebSocket status indicator (dot, green/amber/red), no intrusive overlay
- Auto-reconnect with exponential backoff
- On reconnect: client sends last-seen timestamp, server sends catch-up events
- Pre-seeded with sorry-db data from first deploy -- dashboard works immediately

### Claude's Discretion
- Exact Durable Object class structure and hibernation patterns
- WebSocket message format (JSON schema for events)
- Sorry scanner implementation language (Python like v1, or bash/node)
- KV key naming conventions beyond the decisions above
- Error handling and retry logic in the emit script
- wrangler.toml configuration details (compatibility date, etc.)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| INFRA-01 | Completely separate Cloudflare Worker (own name, own wrangler.toml, own deploy script) | Worker named `physproof-v2` in `dashboard-v2/`, custom domain routing, `wrangler deploy` with Global API Key auth |
| INFRA-02 | Own KV namespace (not sharing v1's `PHYSPROOF` namespace) | New `PHYSPROOF_GSD` KV namespace, created via `wrangler kv namespace create` |
| INFRA-03 | Own sorry/proof scanner that reads Lean source files directly | Independent scanner extracting sorrys + dependency edges + proof bodies from `PhysProof/*.lean` |
| INFRA-04 | Own event emission pipeline (independent of v1's emit.sh) | New `dashboard-v2/scripts/emit.sh` POSTing to v2 API endpoint |
| INFRA-05 | Deploy pipeline supports Durable Object bindings and migrations | `wrangler deploy` handles DO migrations via `[[migrations]]` in wrangler.toml |
| INFRA-06 | API token authentication for all write/control endpoints; reads are public | `X-Sync-Key` header auth, same token as v1, stored as Worker secret via `wrangler secret put` |
| INFRA-07 | Zero coupling to v1 dashboard code | Separate directory, separate Worker name, separate KV, separate scripts |
| RT-01 | Dashboard receives events via WebSocket push (Durable Objects), not polling | Durable Objects Hibernatable WebSocket API with `acceptWebSocket()` |
| RT-02 | Client auto-reconnects on WebSocket disconnect with exponential backoff | Client-side JS reconnection logic with exponential backoff |
| RT-03 | New event pipeline with enriched event types | Full taxonomy: sorry_start, tactic_attempt, tactic_fail, sorry_resolved, insight, session_start/end, build_start/complete, queue_updated, etc. |
| RT-04 | Event ingestion API endpoint accepts events and broadcasts to all connected clients | POST `/api/event` -> Worker -> Durable Object -> broadcast via `getWebSockets()` |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Cloudflare Workers | ES modules | Edge compute runtime | Only runtime for the project; v1 already deployed here |
| Durable Objects | Hibernatable WebSocket API | WebSocket server with state | Official CF solution for WS + state; hibernation cuts costs during idle |
| Workers KV | - | Key-value persistence | Already used by v1; simple, global, eventually consistent reads |
| Wrangler | ^4.72.0 (match v1) | CLI deploy/dev tool | Required for DO migrations; v1 already has this dependency |
| TypeScript | - | Worker source language | Better DX with typed RPC, `DurableObject` base class, env type safety |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| 1Password CLI (`op`) | system | Secret retrieval | Deploy script reads `CLOUDFLARE_API_KEY` from 1Password vault |
| Python 3 | system | Sorry scanner | Lean file parsing -- v1's parser is Python-embedded, proven regex patterns |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| KV for events | DO SQLite storage | SQLite is transactional but events need global reads; KV is simpler for catch-up pattern |
| Python scanner | Node/bash scanner | Python has proven regex patterns from v1; Node would add npm dependency to scripts |
| Custom domain routing | Workers route with zone_id | Custom domain auto-creates DNS; routes require manual DNS CNAME/A record |

**Installation:**
```bash
cd dashboard-v2
npm init -y
npm install --save-dev wrangler@^4.72.0
```

## Architecture Patterns

### Recommended Project Structure
```
dashboard-v2/
├── wrangler.toml              # Worker + DO config, KV binding, routes
├── package.json               # wrangler dev dependency
├── tsconfig.json              # TypeScript config
├── src/
│   ├── index.ts               # Worker entry: fetch handler, routing, auth
│   ├── durable-objects/
│   │   └── websocket-room.ts  # DO class: WebSocket hibernation, broadcast, catch-up
│   ├── api/
│   │   ├── events.ts          # POST /api/event, GET /api/events
│   │   ├── state.ts           # GET /api/state, POST /api/sync (scanner upload)
│   │   └── scan.ts            # POST /api/scan (trigger scanner)
│   ├── html/
│   │   └── spa.ts             # SPA HTML template (inline, no build step)
│   └── types.ts               # Env interface, event types, KV schemas
├── scripts/
│   ├── deploy.sh              # wrangler deploy with 1Password auth
│   ├── emit.sh                # Event emission (curl POST to v2 API)
│   ├── scan.sh                # Sorry scanner (reads PhysProof/*.lean, POSTs to v2)
│   └── seed.sh                # First-deploy KV seeding
└── node_modules/
```

### Pattern 1: Durable Object Hibernatable WebSocket Room
**What:** A single Durable Object instance (named "default" or "room") manages all WebSocket connections. Uses `acceptWebSocket()` for hibernation, `getWebSockets()` for broadcast, and `serializeAttachment()`/`deserializeAttachment()` for per-connection state.
**When to use:** Always -- this is the sole WebSocket server for the dashboard.
**Example:**
```typescript
// Source: Cloudflare Durable Objects docs - WebSocket Hibernation Server example
import { DurableObject } from 'cloudflare:workers';

export class WebSocketRoom extends DurableObject<Env> {
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    // Restore sessions from hibernation
    this.ctx.getWebSockets().forEach((ws) => {
      const attachment = ws.deserializeAttachment();
      // Restore per-connection state (e.g., lastSeenTimestamp)
    });
    // Auto-respond to ping/pong without waking the DO
    this.ctx.setWebSocketAutoResponse(
      new WebSocketRequestResponsePair('ping', 'pong')
    );
  }

  async fetch(request: Request): Promise<Response> {
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({ connectedAt: Date.now(), lastSeen: 0 });
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(ws: WebSocket, message: string | ArrayBuffer) {
    // Client sends: { type: "catch-up", lastSeen: timestamp }
    // Server responds with all events since that timestamp from KV
    const msg = JSON.parse(message as string);
    if (msg.type === 'catch-up') {
      const events = await this.getCatchUpEvents(msg.lastSeen);
      ws.send(JSON.stringify({ type: 'catch-up', events }));
      ws.serializeAttachment({ ...ws.deserializeAttachment(), lastSeen: Date.now() });
    }
  }

  async webSocketClose(ws: WebSocket, code: number, reason: string) {
    ws.close(code, reason);
  }

  // Called from Worker fetch handler when event is POSTed
  async broadcast(event: object) {
    const message = JSON.stringify(event);
    for (const ws of this.ctx.getWebSockets()) {
      ws.send(message);
    }
  }
}
```

### Pattern 2: Event Ingestion with KV Persistence + DO Broadcast
**What:** POST `/api/event` -> Worker validates auth -> stores event in KV as `event:{timestamp}` -> calls DO `broadcast()` method -> all connected clients receive the event instantly.
**When to use:** Every time an event is emitted from a Claude session.
**Example:**
```typescript
// Worker fetch handler
async function handleEventPost(request: Request, env: Env): Promise<Response> {
  const event = await request.json();
  event.received_at = new Date().toISOString();
  const key = `event:${event.received_at}`;

  // Persist to KV (individual key for catch-up reads)
  await env.PHYSPROOF_GSD.put(key, JSON.stringify(event));

  // Broadcast via Durable Object
  const stub = env.WEBSOCKET_ROOM.idFromName('default');
  const room = env.WEBSOCKET_ROOM.get(stub);
  await room.broadcast(event);

  return Response.json({ ok: true });
}
```

### Pattern 3: Custom Domain Routing
**What:** Use `custom_domain = true` in wrangler.toml to have Cloudflare automatically create the DNS record and certificate for `gsd.physproof.thisness.us`.
**When to use:** For the v2 subdomain setup.
**Example:**
```toml
# wrangler.toml
name = "physproof-v2"
main = "src/index.ts"
compatibility_date = "2025-12-01"
account_id = "0e9177e2217d7e43ef702b28ef906314"
workers_dev = false

[[routes]]
pattern = "gsd.physproof.thisness.us"
custom_domain = true

[[kv_namespaces]]
binding = "PHYSPROOF_GSD"
id = "<NAMESPACE_ID>"  # Created via: wrangler kv namespace create PHYSPROOF_GSD

[[durable_objects.bindings]]
name = "WEBSOCKET_ROOM"
class_name = "WebSocketRoom"

[[migrations]]
tag = "v1"
new_sqlite_classes = ["WebSocketRoom"]
```

### Pattern 4: Wrangler Deploy with Global API Key
**What:** Set `CLOUDFLARE_API_KEY` and `CLOUDFLARE_EMAIL` environment variables before running `wrangler deploy`. Wrangler reads these automatically.
**When to use:** Every deployment of v2.
**Example:**
```bash
#!/bin/bash
# dashboard-v2/scripts/deploy.sh
set -euo pipefail

# Get credentials from 1Password
export CLOUDFLARE_API_KEY=$(op read "op://OpenClaw/buzlgp6tlch7m26crxckb6kjcq/Global API Key")
export CLOUDFLARE_EMAIL="cloudflare+mischa@thisness.us"

cd "$(dirname "$0")/.."
npx wrangler deploy

# Set the sync key secret (only needed once, idempotent)
echo "$PHYSPROOF_SYNC_KEY" | npx wrangler secret put SYNC_KEY 2>/dev/null || true
```

### Pattern 5: Catch-Up on Reconnect
**What:** When a client reconnects, it sends its last-seen event timestamp. The server queries KV for all events after that timestamp using `list()` with prefix `event:` and returns them.
**When to use:** Every WebSocket reconnection.
**Example:**
```typescript
// Inside Durable Object
async getCatchUpEvents(lastSeen: number): Promise<object[]> {
  const prefix = 'event:';
  const list = await this.env.PHYSPROOF_GSD.list({ prefix });
  const events: object[] = [];
  for (const key of list.keys) {
    // Keys are event:{ISO timestamp}, lexicographic order = chronological
    const eventTimestamp = key.name.replace(prefix, '');
    if (eventTimestamp > new Date(lastSeen).toISOString()) {
      const val = await this.env.PHYSPROOF_GSD.get(key.name, 'json');
      if (val) events.push(val);
    }
  }
  return events;
}
```

### Anti-Patterns to Avoid
- **Sharing KV namespace with v1:** The `PHYSPROOF` namespace belongs to v1. V2 must use `PHYSPROOF_GSD`. Cross-contamination would violate INFRA-02 and INFRA-07.
- **Using `ws.accept()` instead of `ctx.acceptWebSocket()`:** The standard WebSocket API prevents hibernation, meaning the DO stays in memory (and billing) even when idle.
- **Modifying existing migrations:** Once a `[[migrations]]` tag is deployed, never change it. Always add new migrations with new tags.
- **Storing events in a single KV key (array append):** This creates a race condition on concurrent writes and a growing blob. Individual keys (`event:{timestamp}`) are the correct pattern per CONTEXT.md decisions.
- **Using `npx wrangler deploy` without env vars:** This would target the wrangler OAuth account instead of the thisness.us zone account. Always set `CLOUDFLARE_API_KEY` + `CLOUDFLARE_EMAIL` first.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| WebSocket server | Custom WS handling | Durable Objects Hibernatable API | Built-in hibernation, auto ping/pong, managed lifecycle |
| DNS record for subdomain | Manual Cloudflare API calls | `custom_domain = true` in wrangler.toml | Automatic DNS creation and certificate management |
| Secret management | .env checked into git | `wrangler secret put` + 1Password | Secrets are encrypted at rest, never in source |
| DO migrations | Manual API metadata upload | `wrangler deploy` with `[[migrations]]` | Migration state tracking is built into wrangler |
| Lean import parsing | Custom AST parser | Regex on `^import PhysProof\.` lines | Lean4 imports are single-line, deterministic format |
| Exponential backoff | Custom retry timer | Standard pattern: `Math.min(1000 * 2^attempt, 30000)` | Well-known, no library needed, just a few lines |

**Key insight:** The entire WebSocket lifecycle (connection, hibernation, reconnection, ping/pong) is managed by the Durable Objects runtime. The only custom logic needed is broadcast routing and catch-up event retrieval.

## Common Pitfalls

### Pitfall 1: Wrong Cloudflare Account for Deployment
**What goes wrong:** `wrangler deploy` targets the wrangler OAuth account instead of the `0e9177e2217d7e43ef702b28ef906314` zone account.
**Why it happens:** Wrangler defaults to its OAuth login account. The v1 dashboard explicitly warns "Do NOT use `npx wrangler deploy`" because of this.
**How to avoid:** Always set `CLOUDFLARE_API_KEY` and `CLOUDFLARE_EMAIL` environment variables before running `wrangler deploy`. The `account_id` in `wrangler.toml` is also required.
**Warning signs:** Worker deploys but `gsd.physproof.thisness.us` doesn't resolve, or the Worker appears under a different account in the Cloudflare dashboard.

### Pitfall 2: KV List Pagination for Catch-Up Events
**What goes wrong:** `KV.list()` returns at most 1000 keys per call. If there are more than 1000 events since the client's last-seen timestamp, the catch-up is incomplete.
**Why it happens:** KV list is paginated with a `cursor` field for continuation.
**How to avoid:** Implement cursor-based pagination in the catch-up logic. Loop until `list_complete` is true or a reasonable limit is reached.
**Warning signs:** Client reconnects but is missing events, especially after long disconnection periods.

### Pitfall 3: Durable Object Constructor Cost on Hibernation Wake
**What goes wrong:** Expensive constructor logic runs every time the DO wakes from hibernation (on every incoming message).
**Why it happens:** The runtime re-runs the constructor when waking from hibernation. Any heavy initialization (KV reads, complex state rebuilds) runs each time.
**How to avoid:** Keep the constructor lightweight. Use `getWebSockets()` + `deserializeAttachment()` only. Defer KV reads to when they're actually needed (in message handlers).
**Warning signs:** Slow WebSocket message handling, high duration billing despite low traffic.

### Pitfall 4: Event Timestamp Key Collisions
**What goes wrong:** Two events emitted in the same millisecond overwrite each other in KV.
**Why it happens:** Using `event:{ISO timestamp}` as the key, and ISO timestamps have millisecond resolution.
**How to avoid:** Append a random suffix or use a monotonic counter: `event:{ISO timestamp}-{random}`. Or use `event:{Date.now()}-${crypto.randomUUID().slice(0,8)}`.
**Warning signs:** Missing events in the catch-up feed, especially during bursts of activity.

### Pitfall 5: Deploying DO Code Changes Disconnects All WebSockets
**What goes wrong:** Every `wrangler deploy` restarts all Durable Object instances, disconnecting all active WebSocket clients.
**Why it happens:** Code deployments require DO instance restarts -- this is by design.
**How to avoid:** This cannot be avoided, but the client's exponential backoff reconnection logic (RT-02) handles it gracefully. The catch-up mechanism (last-seen timestamp) ensures no events are lost.
**Warning signs:** All clients briefly show disconnected state after deploy. This is expected behavior.

### Pitfall 6: Sorry Scanner Regex Edge Cases
**What goes wrong:** The scanner misses sorrys in nested structures, counts sorrys in comments, or misidentifies declaration boundaries.
**Why it happens:** Lean4 has block comments (`/- -/`), line comments (`--`), and sorrys can appear in tactic blocks, term-mode, or nested `where` clauses.
**How to avoid:** Reference v1's `sorry-scan.sh` Python parser which already handles comment filtering and declaration grouping. Test against all 35 current Lean files.
**Warning signs:** Sorry count doesn't match `lake build` warnings, or dependency edges are missing.

## Code Examples

### Complete wrangler.toml for v2
```toml
# Source: Cloudflare Workers Configuration docs
name = "physproof-v2"
main = "src/index.ts"
compatibility_date = "2025-12-01"
account_id = "0e9177e2217d7e43ef702b28ef906314"
workers_dev = false

[[routes]]
pattern = "gsd.physproof.thisness.us"
custom_domain = true

[[kv_namespaces]]
binding = "PHYSPROOF_GSD"
id = "<CREATED_BY_WRANGLER_KV_NAMESPACE_CREATE>"

[[durable_objects.bindings]]
name = "WEBSOCKET_ROOM"
class_name = "WebSocketRoom"

[[migrations]]
tag = "v1"
new_sqlite_classes = ["WebSocketRoom"]
```

### Env Type Definition
```typescript
// Source: Cloudflare Workers TypeScript patterns
interface Env {
  PHYSPROOF_GSD: KVNamespace;
  WEBSOCKET_ROOM: DurableObjectNamespace<WebSocketRoom>;
  SYNC_KEY: string;  // Set via: wrangler secret put SYNC_KEY
}
```

### Worker Fetch Handler with Auth and DO Routing
```typescript
// Source: v1 dashboard auth pattern + Cloudflare DO docs
export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const path = url.pathname;

    // CORS
    const cors = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, X-Sync-Key',
    };
    if (request.method === 'OPTIONS') return new Response(null, { headers: cors });

    // Auth helper
    function requireAuth(): Response | null {
      if (!env.SYNC_KEY) return Response.json({ error: 'SYNC_KEY not configured' }, { status: 500, headers: cors });
      if (request.headers.get('X-Sync-Key') !== env.SYNC_KEY) {
        return Response.json({ error: 'unauthorized' }, { status: 401, headers: cors });
      }
      return null;
    }

    // WebSocket upgrade -> Durable Object
    if (path === '/ws') {
      if (request.headers.get('Upgrade') !== 'websocket') {
        return new Response('Expected WebSocket', { status: 426, headers: cors });
      }
      const id = env.WEBSOCKET_ROOM.idFromName('default');
      const room = env.WEBSOCKET_ROOM.get(id);
      return room.fetch(request);
    }

    // Event ingestion (authed write -> KV + DO broadcast)
    if (path === '/api/event' && request.method === 'POST') {
      const authErr = requireAuth();
      if (authErr) return authErr;
      const event = await request.json() as Record<string, unknown>;
      event.received_at = new Date().toISOString();
      const key = `event:${event.received_at}-${crypto.randomUUID().slice(0, 8)}`;
      await env.PHYSPROOF_GSD.put(key, JSON.stringify(event));
      const id = env.WEBSOCKET_ROOM.idFromName('default');
      const room = env.WEBSOCKET_ROOM.get(id);
      await room.broadcast(event);
      return Response.json({ ok: true }, { headers: cors });
    }

    // State read (public)
    if (path === '/api/state') {
      const state = await env.PHYSPROOF_GSD.get('state', 'json');
      return Response.json(state || { sorry_db: { stats: {}, sorrys: [] } }, { headers: cors });
    }

    // SPA
    return new Response(SPA_HTML, { headers: { 'Content-Type': 'text/html; charset=utf-8' } });
  }
} satisfies ExportedHandler<Env>;
```

### Client WebSocket with Exponential Backoff
```typescript
// Source: standard WebSocket reconnection pattern
class DashboardWebSocket {
  private ws: WebSocket | null = null;
  private attempt = 0;
  private lastSeen = 0;
  private maxDelay = 30000;

  connect() {
    const wsUrl = `wss://${location.host}/ws`;
    this.ws = new WebSocket(wsUrl);

    this.ws.onopen = () => {
      this.attempt = 0;
      this.updateIndicator('green');
      // Request catch-up events
      if (this.lastSeen > 0) {
        this.ws!.send(JSON.stringify({ type: 'catch-up', lastSeen: this.lastSeen }));
      }
    };

    this.ws.onmessage = (e) => {
      const data = JSON.parse(e.data);
      this.lastSeen = Date.now();
      if (data.type === 'catch-up') {
        data.events.forEach((ev: any) => this.handleEvent(ev));
      } else {
        this.handleEvent(data);
      }
    };

    this.ws.onclose = () => {
      this.updateIndicator('amber');
      const delay = Math.min(1000 * Math.pow(2, this.attempt), this.maxDelay);
      this.attempt++;
      setTimeout(() => this.connect(), delay);
    };

    this.ws.onerror = () => {
      this.updateIndicator('red');
      this.ws?.close();
    };
  }

  private updateIndicator(color: 'green' | 'amber' | 'red') {
    // Update subtle dot indicator in header
  }

  private handleEvent(event: any) {
    // Process event and update UI
  }
}
```

### Sorry Scanner Dependency Edge Extraction
```python
# Source: Adaptation of v1's sorry-scan.sh import parsing
import re, os, glob, json

LEAN_DIR = 'PhysProof'
IMPORT_RE = re.compile(r'^import\s+PhysProof\.(.+)$', re.MULTILINE)

def extract_dependencies(lean_dir):
    """Extract import edges between PhysProof files."""
    edges = []
    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        with open(filepath) as f:
            content = f.read()
        rel_path = os.path.relpath(filepath, '.')
        # Convert file path to module path
        source_module = rel_path.replace('/', '.').replace('.lean', '')
        for m in IMPORT_RE.finditer(content):
            target_module = 'PhysProof.' + m.group(1)
            edges.append({'source': source_module, 'target': target_module})
    return edges
```

### Event Taxonomy Type Definition
```typescript
// Source: CONTEXT.md event taxonomy decisions
type EventType =
  // Core proof events
  | 'sorry_start'       // Claude begins working on a sorry
  | 'tactic_attempt'    // A specific tactic is tried
  | 'tactic_fail'       // A tactic attempt fails
  | 'sorry_resolved'    // A sorry is proved
  | 'insight'           // Claude discovers something useful
  // Session lifecycle
  | 'session_start'     // Session begins
  | 'session_end'       // Session ends
  | 'session_narrative' // What Claude is doing (natural language)
  | 'build_start'       // lake build started
  | 'build_complete'    // lake build finished (success or failure)
  // Solver control
  | 'queue_updated'     // Proof queue changed
  | 'target_assigned'   // Claude picks a sorry to work on
  | 'priority_changed'; // Queue priority reordered

interface DashboardEvent {
  type: EventType;
  target?: string;       // Sorry/theorem name
  message: string;       // Human-readable description
  timestamp: string;     // ISO 8601
  received_at?: string;  // Server-side receive time
  git_hash?: string;
  branch?: string;
  session_id?: string;
  metadata?: Record<string, unknown>;  // Type-specific extra data
}
```

## State of the Art

| Old Approach (v1) | Current Approach (v2) | When Changed | Impact |
|---|---|---|---|
| curl API deployment | `wrangler deploy` | v2 design decision | Required for DO migrations; simpler deploy flow |
| Single KV key for events array | Individual KV keys per event | v2 design decision | No race conditions, supports catch-up reads, no growing blob |
| Polling for live updates | WebSocket push via Durable Objects | v2 design decision | Real-time updates, lower latency, lower cost |
| Global API Key via curl headers | Global API Key via env vars to wrangler | v2 design decision | Same auth, different transport |
| JavaScript Worker | TypeScript Worker | v2 recommendation | Type safety for DO RPC, env bindings, event schemas |
| `new_classes` (KV storage) for DO | `new_sqlite_classes` (SQLite) for DO | Cloudflare recommendation 2025 | Better performance, SQL queries, PITR support |

**Deprecated/outdated:**
- `CF_API_TOKEN`, `CF_API_KEY`, `CF_EMAIL` env var names: Deprecated in favor of `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_API_KEY`, `CLOUDFLARE_EMAIL` (with `CLOUDFLARE_` prefix).
- `ws.accept()` for WebSockets in DO: Replaced by `ctx.acceptWebSocket()` for hibernation support. The standard API still works but prevents hibernation.
- `wrangler.toml` is still supported but Cloudflare now recommends `wrangler.jsonc` for new projects. Either works; TOML is fine and matches v1.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual verification + curl commands |
| Config file | None (no unit test framework for CF Workers in this project) |
| Quick run command | `npx wrangler dev` (local dev server) |
| Full suite command | `bash scripts/verify-phase1.sh` (custom verification script) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-01 | Separate Worker deployed | smoke | `curl -s https://gsd.physproof.thisness.us/ \| grep -q '<title>'` | No -- Wave 0 |
| INFRA-02 | Own KV namespace | smoke | `npx wrangler kv key list --namespace-id <ID> --prefix state \| jq length` | No -- Wave 0 |
| INFRA-03 | Independent scanner | integration | `bash dashboard-v2/scripts/scan.sh && curl -s https://gsd.physproof.thisness.us/api/state \| jq '.sorry_db.stats'` | No -- Wave 0 |
| INFRA-04 | Own event pipeline | integration | `bash dashboard-v2/scripts/emit.sh attempt test "test msg" && curl -s https://gsd.physproof.thisness.us/api/events \| jq '.[0].type'` | No -- Wave 0 |
| INFRA-05 | DO bindings + migrations | smoke | `npx wrangler deploy --dry-run 2>&1 \| grep -q 'WebSocketRoom'` | No -- Wave 0 |
| INFRA-06 | API token auth | integration | `curl -s -X POST https://gsd.physproof.thisness.us/api/event -d '{}' \| jq .error` (expect "unauthorized") | No -- Wave 0 |
| INFRA-07 | Zero coupling to v1 | manual-only | Verify no imports/references to `dashboard/` in `dashboard-v2/` | N/A |
| RT-01 | WebSocket push via DO | integration | `wscat -c wss://gsd.physproof.thisness.us/ws` (manual verification) | No -- Wave 0 |
| RT-02 | Auto-reconnect with backoff | manual-only | Deploy update, observe client reconnects in browser devtools | N/A |
| RT-03 | Enriched event types | integration | POST events of each type, verify broadcast | No -- Wave 0 |
| RT-04 | Event ingestion + broadcast | integration | POST event via curl, observe in wscat | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `npx wrangler dev` + manual curl smoke test
- **Per wave merge:** Full deploy + verification script
- **Phase gate:** All smoke tests pass on production URL

### Wave 0 Gaps
- [ ] `dashboard-v2/scripts/verify-phase1.sh` -- smoke test script for all INFRA/RT requirements
- [ ] `wscat` or equivalent WebSocket testing tool available locally
- [ ] KV namespace `PHYSPROOF_GSD` created via `wrangler kv namespace create`
- [ ] Worker secret `SYNC_KEY` set via `wrangler secret put`

## Open Questions

1. **KV namespace creation timing**
   - What we know: `wrangler kv namespace create PHYSPROOF_GSD` creates the namespace and returns an ID that goes into wrangler.toml
   - What's unclear: Whether this can be done before the first `wrangler deploy`, or if the account_id in wrangler.toml needs to exist first
   - Recommendation: Run `wrangler kv namespace create` as the first step of the deploy script, capture the ID, and update wrangler.toml. Or pre-create via Cloudflare dashboard.

2. **Custom domain vs routes for `gsd.physproof.thisness.us`**
   - What we know: `custom_domain = true` automatically creates DNS records. Routes with `zone_name` require a `/*` wildcard but don't auto-create DNS.
   - What's unclear: Whether `custom_domain` works correctly when `account_id` differs from the zone's account (though in this case they match -- same zone `thisness.us`)
   - Recommendation: Use `custom_domain = true` for simplicity. Fall back to routes with manual DNS if it doesn't work.

3. **Event key collision prevention**
   - What we know: ISO timestamps have millisecond resolution. Burst events during fast tactic attempts could collide.
   - What's unclear: Exact collision probability during real sessions
   - Recommendation: Use `event:{ISO}-{randomSuffix}` keys. This is cheap insurance.

## Sources

### Primary (HIGH confidence)
- [Cloudflare Durable Objects - WebSocket Hibernation Server example](https://developers.cloudflare.com/durable-objects/examples/websocket-hibernation-server/) - Complete DO + WebSocket code pattern
- [Cloudflare Durable Objects - WebSocket best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) - Hibernation API methods, broadcast, serialization
- [Cloudflare Workers - Wrangler configuration](https://developers.cloudflare.com/workers/wrangler/configuration/) - DO bindings, KV bindings, routes, account_id
- [Cloudflare Durable Objects - Migrations](https://developers.cloudflare.com/durable-objects/reference/durable-objects-migrations/) - Migration tags, new_sqlite_classes, rules
- [Cloudflare Workers - Custom domains](https://developers.cloudflare.com/workers/configuration/routing/custom-domains/) - Automatic DNS, wrangler.toml pattern
- [Cloudflare Workers - System environment variables](https://developers.cloudflare.com/workers/wrangler/system-environment-variables/) - CLOUDFLARE_API_KEY, CLOUDFLARE_EMAIL support

### Secondary (MEDIUM confidence)
- [Cloudflare Durable Objects - Getting started](https://developers.cloudflare.com/durable-objects/get-started/) - DurableObject base class, RPC pattern, SQLite storage
- [Cloudflare Workers KV - Commands](https://developers.cloudflare.com/kv/reference/kv-commands/) - `wrangler kv namespace create` syntax

### Tertiary (LOW confidence)
- None -- all findings verified against official Cloudflare documentation

### Project Sources (HIGH confidence)
- `dashboard/wrangler.toml` - v1 Worker configuration (reference for account_id, KV binding pattern)
- `dashboard/src/index.js` - v1 Worker code (reference for auth pattern, API structure)
- `scripts/deploy-dashboard.sh` - v1 deploy script (reference for 1Password integration, Cloudflare account details)
- `scripts/emit.sh` - v1 event emission (reference for emit script structure, .env loading)
- `scripts/sorry-scan.sh` - v1 sorry scanner (reference for Lean parsing regex, sorry grouping logic)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - All components are established Cloudflare services with mature documentation
- Architecture: HIGH - Patterns verified against official examples; v1 provides proven reference patterns
- Pitfalls: HIGH - Pitfalls derived from official docs warnings and v1 CLAUDE.md gotchas
- Validation: MEDIUM - Verification is integration-test-heavy since there's no unit test framework for Workers

**Research date:** 2026-03-14
**Valid until:** 2026-04-14 (stable platform, 30-day validity)

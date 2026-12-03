// CORS headers and auth helper
export const DEFAULT_ALLOWED_ORIGIN = "https://physproof.thisness.us";

export const ALLOWED_ORIGINS = new Set([
  "https://physproof.thisness.us",
  "https://physproof-argon.thisness.us",
]);

export const corsHeaders = {
  "Access-Control-Allow-Origin": DEFAULT_ALLOWED_ORIGIN,
  "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
};

export function resolveAllowedOrigin(request, env) {
  const reqOrigin = request && request.headers ? request.headers.get("Origin") : null;
  const envOrigins = env && typeof env.ALLOWED_ORIGIN === "string"
    ? env.ALLOWED_ORIGIN.split(",").map(s => s.trim()).filter(Boolean)
    : [];
  if (reqOrigin) {
    if (ALLOWED_ORIGINS.has(reqOrigin) || envOrigins.includes(reqOrigin)) {
      return reqOrigin;
    }
  }
  return envOrigins[0] || DEFAULT_ALLOWED_ORIGIN;
}

export function corsHeadersFor(request, env) {
  return {
    "Access-Control-Allow-Origin": resolveAllowedOrigin(request, env),
    "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
    "Vary": "Origin",
  };
}

// Constant-time string comparison. A plain !== short-circuits on the first
// differing character, so its timing leaks prefix-match length — and this is
// the single auth gate for every write endpoint. XOR-accumulate over the
// longer of the two byte arrays instead; only the *attacker-supplied* length
// affects timing, never the secret's content. Kept synchronous (no
// crypto.subtle) so checkAuth's 11 call sites stay non-awaited.
function timingSafeEqualStr(a, b) {
  const enc = new TextEncoder();
  const ab = enc.encode(a);
  const bb = enc.encode(b);
  let diff = ab.length ^ bb.length;
  const len = Math.max(ab.length, bb.length);
  for (let i = 0; i < len; i++) {
    diff |= (ab[i] | 0) ^ (bb[i] | 0); // out-of-range reads are undefined → 0
  }
  return diff === 0;
}

// Client address for rate limiting: Cloudflare's CF-Connecting-IP, else the
// first X-Forwarded-For hop, else one shared "anon" bucket.
export function extractClientIp(request) {
  if (!request || !request.headers || typeof request.headers.get !== "function") return "anon";
  const cfIp = request.headers.get("CF-Connecting-IP");
  if (cfIp && cfIp.trim()) return cfIp.trim().slice(0, 64);
  const xff = request.headers.get("X-Forwarded-For");
  if (xff && xff.trim()) return xff.split(",")[0].trim().slice(0, 64) || "anon";
  return "anon";
}

// Write keys. Each writer gets its own key and only the scopes it needs, so
// one seat or daemon can be revoked alone and every write is attributed.
//
// SYNC_KEYS (Worker secret) is JSON: {"<key id>": {"key": "<secret>",
// "scopes": ["event", ...]}, ...}. Scopes name write routes: sync, event,
// session, heartbeats, reports, diagrams, search-index, annotations,
// claude-nature, universe-metrics. "metrics" allows /api/event for gauge
// events only (context, limits, sysmetrics, vitals, inverter), for telemetry
// daemons. "telemetry:read" lets a reader see private telemetry and the
// briefing. "*" grants every scope except "sync:force", which must be listed
// on its own to let /api/sync skip its revision check.
//
// SYNC_KEY, the older single shared key, still works as key id "legacy" with
// scope "*" (no "sync:force"), so existing seats keep working while keys are
// issued; remove it once every writer has its own key.
export const WRITE_SCOPES = ["sync", "event", "session", "heartbeats", "reports", "diagrams", "search-index",
  "annotations", "claude-nature", "universe-metrics", "telemetry:read"];

let _keysCacheSrc = null;
let _keysCache = [];
function parseKeyring(env) {
  const out = [];
  const src = env && typeof env.SYNC_KEYS === "string" ? env.SYNC_KEYS : "";
  if (src) {
    if (src !== _keysCacheSrc) {
      _keysCacheSrc = src;
      _keysCache = [];
      try {
        const parsed = JSON.parse(src);
        if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
          for (const [id, rec] of Object.entries(parsed)) {
            // A key shorter than 16 characters is refused: these are bearer
            // secrets and must be random (openssl rand -hex 32).
            if (!rec || typeof rec.key !== "string" || rec.key.length < 16) continue;
            const scopes = Array.isArray(rec.scopes) ? rec.scopes.filter(x => typeof x === "string") : [];
            _keysCache.push({ id: String(id).slice(0, 64), key: rec.key, scopes: new Set(scopes) });
          }
        }
      } catch { /* malformed SYNC_KEYS: no keys from it */ }
    }
    out.push(..._keysCache);
  }
  if (env && typeof env.SYNC_KEY === "string" && env.SYNC_KEY) {
    out.push({ id: "legacy", key: env.SYNC_KEY, scopes: new Set(["*"]) });
  }
  return out;
}

export function hasScope(identity, scope) {
  if (!identity) return false;
  if (identity.scopes.has(scope)) return true;
  return scope !== "sync:force" && identity.scopes.has("*");
}

// The writer a request's X-Sync-Key belongs to, or null. Every configured key
// is compared (constant time each), so timing does not reveal which matched.
export function authenticate(request, env) {
  if (!request || !request.headers) return null;
  const key = request.headers.get("X-Sync-Key") || "";
  if (!key) return null;
  let found = null;
  for (const rec of parseKeyring(env)) {
    if (timingSafeEqualStr(key, rec.key) && !found) found = rec;
  }
  return found ? { id: found.id, scopes: found.scopes } : null;
}

// Failed write-key attempts per client address and minute, counted before
// any key is compared. Past the limit every write from that address gets 429
// until the oldest failure is a minute old, valid key or not.
export const AUTH_FAILURE_LIMIT = 30;
const _authFailures = new Map();
function recentFailures(ip, now) {
  const arr = _authFailures.get(ip);
  if (!arr) return null;
  while (arr.length > 0 && arr[0] <= now - 60000) arr.shift();
  if (arr.length === 0) { _authFailures.delete(ip); return null; }
  return arr;
}
function noteFailure(ip, now) {
  if (_authFailures.size >= 4096) _authFailures.delete(_authFailures.keys().next().value);
  const arr = recentFailures(ip, now) || [];
  arr.push(now);
  _authFailures.set(ip, arr);
}

// True when the request carries a valid key that may read private telemetry
// and the briefing. Read routes use it; it never answers on its own. A wrong
// key counts against the same per-address failure limit as writes, and a
// limited address is treated as anonymous, so read routes are no unlimited
// key oracle. A request without a key is never counted.
export function isAuthorized(request, env) {
  if (!request || !request.headers || !request.headers.get("X-Sync-Key")) return false;
  const ip = extractClientIp(request);
  const now = Date.now();
  const failures = recentFailures(ip, now);
  if (failures && failures.length >= AUTH_FAILURE_LIMIT) return false;
  const identity = authenticate(request, env);
  if (!identity) { noteFailure(ip, now); return false; }
  return hasScope(identity, "telemetry:read");
}

const _identities = new WeakMap();
// The identity checkAuth accepted for this request (for per-key checks
// inside a route, such as event types or force).
export function requestIdentity(request) {
  return _identities.get(request) || null;
}

// Gate for a write route. scope names the route (see SYNC_KEYS above).
// Returns null when the request may proceed, else the error Response.
export function checkAuth(request, env, scope) {
  const hdrs = { ...corsHeadersFor(request, env), "X-Content-Type-Options": "nosniff" };
  const keyring = parseKeyring(env || {});
  if (keyring.length === 0) {
    return Response.json(
      { error: "SYNC_KEY not configured -- set SYNC_KEYS (per-writer keys) or SYNC_KEY via: wrangler secret put" },
      { status: 500, headers: hdrs }
    );
  }
  const ip = extractClientIp(request);
  const now = Date.now();
  const failures = recentFailures(ip, now);
  if (failures && failures.length >= AUTH_FAILURE_LIMIT) {
    return Response.json({ error: "Rate limit exceeded" }, { status: 429, headers: hdrs });
  }
  const identity = authenticate(request, env);
  if (!identity) {
    noteFailure(ip, now);
    return Response.json({ error: "unauthorized" }, { status: 401, headers: hdrs });
  }
  const url = (() => { try { return new URL(request.url).pathname; } catch { return ""; } })();
  if (scope && !hasScope(identity, scope) && !(scope === "event" && identity.scopes.has("metrics"))) {
    console.log(JSON.stringify({ write: "forbidden", key_id: identity.id, scope, path: url, method: request.method }));
    return Response.json({ error: "forbidden: this key may not write " + scope }, { status: 403, headers: hdrs });
  }
  _identities.set(request, identity);
  // Every accepted write names its key, so a change can be attributed.
  console.log(JSON.stringify({ write: scope || "write", key_id: identity.id, path: url, method: request.method }));
  return null;
}

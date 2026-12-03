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

// True when the request carries a valid write key. Read routes use it to
// decide whether to serve private telemetry; it never answers on its own.
export function isAuthorized(request, env) {
  if (!env || !env.SYNC_KEY || !request || !request.headers) return false;
  const key = request.headers.get("X-Sync-Key") || "";
  return key !== "" && timingSafeEqualStr(key, env.SYNC_KEY);
}

export function checkAuth(request, env) {
  const hdrs = { ...corsHeadersFor(request, env), "X-Content-Type-Options": "nosniff" };
  if (!env.SYNC_KEY) {
    return Response.json(
      { error: "SYNC_KEY not configured -- set it via: wrangler secret put SYNC_KEY" },
      { status: 500, headers: hdrs }
    );
  }
  const key = request.headers.get("X-Sync-Key") || "";
  if (!timingSafeEqualStr(key, env.SYNC_KEY)) {
    return Response.json({ error: "unauthorized" }, { status: 401, headers: hdrs });
  }
  return null;
}

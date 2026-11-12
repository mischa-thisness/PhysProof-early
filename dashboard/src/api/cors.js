// CORS headers and auth helper
export const corsHeaders = {
  "Access-Control-Allow-Origin": "https://physproof.thisness.us",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
};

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

export function checkAuth(request, env) {
  if (!env.SYNC_KEY) {
    return Response.json(
      { error: "SYNC_KEY not configured -- set it via: wrangler secret put SYNC_KEY" },
      { status: 500, headers: corsHeaders }
    );
  }
  const key = request.headers.get("X-Sync-Key") || "";
  if (!timingSafeEqualStr(key, env.SYNC_KEY)) {
    return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
  }
  return null;
}

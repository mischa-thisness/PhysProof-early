// CORS headers and auth helper
export const corsHeaders = {
  "Access-Control-Allow-Origin": "https://physproof.thisness.us",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
};

export function checkAuth(request, env) {
  if (!env.SYNC_KEY) {
    return Response.json(
      { error: "SYNC_KEY not configured -- set it via: wrangler secret put SYNC_KEY" },
      { status: 500, headers: corsHeaders }
    );
  }
  const key = request.headers.get("X-Sync-Key");
  if (key !== env.SYNC_KEY) {
    return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
  }
  return null;
}

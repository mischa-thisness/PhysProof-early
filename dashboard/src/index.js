// PhysProof Dashboard — Cloudflare Worker (SPA)
// Serves a single-page app and accepts sync from local Claude Code sessions.
//
// Views (all served by SPA_HTML, routed client-side):
//   GET  /              → dependency graph (master view)
//   GET  /live          → live activity feed
//
// API:
//   GET  /api/state     → current sorry-db + metadata (public)
//   POST /api/sync      → push sorry-db from local (requires SYNC_KEY header)
//   POST /api/session   → push session journal (requires SYNC_KEY header)
//   GET  /api/history   → sorry count over time (public)
//   POST /api/event     → push live activity event (requires SYNC_KEY header)
//   GET  /api/events    → get recent events (public)
//   GET  /api/claude-md → synced CLAUDE.md (public)

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    const corsHeaders = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
    };

    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeaders });
    }

    // Auth helper — returns error Response or null if authorized
    function checkAuth() {
      if (!env.SYNC_KEY) {
        return Response.json(
          { error: "SYNC_KEY not configured — set it via: wrangler secret put SYNC_KEY" },
          { status: 500, headers: corsHeaders }
        );
      }
      const key = request.headers.get("X-Sync-Key");
      if (key !== env.SYNC_KEY) {
        return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
      }
      return null;
    }

    try {
      // === API Routes ===

      if (path === "/api/state") {
        const [state, sessions, history, events, lastSync, lastActivity] = await Promise.all([
          env.PHYSPROOF.get("current-state", "json"),
          env.PHYSPROOF.get("sessions", "json"),
          env.PHYSPROOF.get("history", "json"),
          env.PHYSPROOF.get("events", "json"),
          env.PHYSPROOF.get("last-sync"),
          env.PHYSPROOF.get("last-activity"),
        ]);
        const safeSessions = sessions || [];
        const safeHistory = history || [];
        const safeEvents = events || [];
        return Response.json({
          state: state || defaultState(),
          sessions: safeSessions.slice(-30),
          sessionCount: safeSessions.length,
          totalSessionProven: safeSessions.reduce((a, s) => a + (s.sorrys_proved || 0), 0),
          history: safeHistory.slice(-100),
          events: safeEvents.slice(-200),
          lastSync,
          lastActivity,
        }, { headers: corsHeaders });
      }

      if (path === "/api/event" && request.method === "POST") {
        const authErr = checkAuth();
        if (authErr) return authErr;
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const event = await request.json();
        event.received_at = new Date().toISOString();
        const events = await env.PHYSPROOF.get("events", "json") || [];
        events.push(event);
        await env.PHYSPROOF.put("events", JSON.stringify(events.slice(-500)));
        await env.PHYSPROOF.put("last-activity", event.received_at);
        return Response.json({ ok: true }, { headers: corsHeaders });
      }

      if (path === "/api/events") {
        const events = await env.PHYSPROOF.get("events", "json") || [];
        const limit = parseInt(url.searchParams.get("limit") || "50");
        return Response.json(events.slice(-limit), { headers: corsHeaders });
      }

      if (path === "/api/history") {
        const history = await env.PHYSPROOF.get("history", "json") || [];
        return Response.json(history, { headers: corsHeaders });
      }

      if (path === "/api/sync" && request.method === "POST") {
        const authErr = checkAuth();
        if (authErr) return authErr;
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = await request.json();
        const state = {
          sorry_db: body.sorry_db,
          build_status: body.build_status || "unknown",
          git_hash: body.git_hash || "",
          lessons: body.lessons || "",
          synced_at: new Date().toISOString(),
        };
        await env.PHYSPROOF.put("current-state", JSON.stringify(state));
        if (body.claude_md) await env.PHYSPROOF.put("claude-md", body.claude_md);
        await env.PHYSPROOF.put("last-sync", new Date().toISOString());
        const history = await env.PHYSPROOF.get("history", "json") || [];
        const stats = body.sorry_db?.stats || {};
        history.push({
          timestamp: new Date().toISOString(),
          total: stats.total || 0, done: stats.done || 0,
          ready: stats.ready || 0, blocked: stats.blocked || 0,
          stuck: stats.stuck || 0, git_hash: body.git_hash || "",
        });
        await env.PHYSPROOF.put("history", JSON.stringify(history.slice(-500)));
        return Response.json({ ok: true, timestamp: state.synced_at }, { headers: corsHeaders });
      }

      if (path === "/api/session" && request.method === "POST") {
        const authErr = checkAuth();
        if (authErr) return authErr;
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = await request.json();
        // Support bulk: { sessions: [...] } or single: { session_id, ... }
        const entries = Array.isArray(body.sessions) ? body.sessions : [body];
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        for (const item of entries) {
          const sid = String(item.session_id || item.id || sessions.length + 1);
          const idx = sessions.findIndex(s => String(s.id) === sid || String(s.session_id) === sid);
          const existing = idx >= 0 ? sessions[idx] : null;
          const entry = {
            id: sid,
            summary: item.summary || "",
            goal: item.goal || "",
            result: item.result || "",
            markdown: item.markdown || "",
            sorrys_proved: item.sorrys_proved || 0,
            timestamp: existing ? existing.timestamp : new Date().toISOString(),
          };
          if (idx >= 0) { sessions[idx] = entry; } else { sessions.push(entry); }
        }
        sessions.sort(function(a, b) { return String(a.id).localeCompare(String(b.id)); });
        await env.PHYSPROOF.put("sessions", JSON.stringify(sessions.slice(-100)));
        return Response.json({ ok: true, count: entries.length }, { headers: corsHeaders });
      }

      if (path === "/api/claude-md") {
        const claudeMd = await env.PHYSPROOF.get("claude-md") || "No CLAUDE.md synced yet.";
        return new Response(claudeMd, { headers: { ...corsHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/file") {
        const filePath = url.searchParams.get("path");
        if (!filePath) return new Response("Missing path", { status: 400, headers: corsHeaders });
        const content = await env.PHYSPROOF.get("lean-file:" + filePath);
        if (!content) return new Response("File not found", { status: 404, headers: corsHeaders });
        return new Response(content, { headers: { ...corsHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/blueprint") {
        const filePath = url.searchParams.get("path");
        if (!filePath) return new Response("Missing path", { status: 400, headers: corsHeaders });
        const content = await env.PHYSPROOF.get("blueprint:" + filePath);
        if (!content) return new Response("Blueprint not found", { status: 404, headers: corsHeaders });
        return new Response(content, { headers: { ...corsHeaders, "Content-Type": "text/html; charset=utf-8" } });
      }

      // === SPA — serve for all dashboard routes ===

      if (path === "/" || path === "/index.html" || path === "/live") {
        return new Response(SPA_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      return new Response("Not found", { status: 404, headers: corsHeaders });

    } catch (err) {
      return Response.json({ error: "Internal server error" }, { status: 500, headers: corsHeaders });
    }
  }
};

function defaultState() {
  return {
    sorry_db: { stats: { total: 0, done: 0, ready: 0, blocked: 0, stuck: 0, in_progress: 0 }, sorrys: [] },
    build_status: "no data",
    synced_at: null,
  };
}

// Logo SVG v2 (Wheeler U-loop + mass gap turnstile)
const LOGO_SVG = '<svg viewBox="0 0 108 108" width="88" height="85" fill="none" style="flex-shrink:0;overflow:visible">'
// Left vertical + right vertical
+ '<path d="M24 22V59" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M84 26V59" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
// Striated rainbow arch — 6 concentric arcs
+ '<path d="M21 61C21 69.7521 24.4768 78.1458 30.6655 84.3345C36.8542 90.5232 45.2479 94 54 94C62.7521 94 71.1458 90.5232 77.3345 84.3345C83.5232 78.1458 87 69.7521 87 61" stroke="#FF4444" stroke-width="1.8"/>'
+ '<path d="M22 61C22 69.4869 25.3714 77.6263 31.3726 83.6274C37.3737 89.6286 45.5131 93 54 93C62.4869 93 70.6263 89.6286 76.6274 83.6274C82.6286 77.6263 86 69.4869 86 61" stroke="#FF8822" stroke-width="1.8"/>'
+ '<path d="M23 61C23 69.2217 26.2661 77.1067 32.0797 82.9203C37.8933 88.7339 45.7783 92 54 92C62.2217 92 70.1067 88.7339 75.9203 82.9203C81.7339 77.1067 85 69.2217 85 61" stroke="#FFCC00" stroke-width="1.8"/>'
+ '<path d="M24 61C24 68.9565 27.1607 76.5871 32.7868 82.2132C38.4129 87.8393 46.0435 91 54 91C61.9565 91 69.5871 87.8393 75.2132 82.2132C80.8393 76.5871 84 68.9565 84 61" stroke="#22DD77" stroke-width="1.8"/>'
+ '<path d="M25 61C25 68.6913 28.0553 76.0675 33.4939 81.5061C38.9325 86.9447 46.3087 90 54 90C61.6913 90 69.0675 86.9447 74.5061 81.5061C79.9447 76.0675 83 68.6913 83 61" stroke="#3399FF" stroke-width="1.8"/>'
+ '<path d="M26 61C26 68.4261 28.95 75.548 34.201 80.799C39.452 86.05 46.5739 89 54 89C61.4261 89 68.548 86.05 73.799 80.799C79.05 75.548 82 68.4261 82 61" stroke="#AA55FF" stroke-width="1.8"/>'
// Turnstile bars
+ '<path d="M24 42H44" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M64 42H84" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
// Filled dot (bit) and hollow dot (it)
+ '<path d="M24 25C29.5228 25 34 20.5228 34 15C34 9.47715 29.5228 5 24 5C18.4772 5 14 9.47715 14 15C14 20.5228 18.4772 25 24 25Z" fill="#EEEEEE"/>'
+ '<path d="M84 6.25C88.8325 6.25 92.75 10.1675 92.75 15C92.75 19.8325 88.8325 23.75 84 23.75C79.1675 23.75 75.25 19.8325 75.25 15C75.25 10.1675 79.1675 6.25 84 6.25Z" stroke="#EEEEEE" stroke-width="2.5"/>'
// 4-pointed star sparks in turnstile gap (hidden, animated by JS)
+ '<g id="logo-sparks" style="opacity:0">'
+ '<path d="M50 42C50 40.5 51 39 51 39C51 39 52 40.5 52 42C52 43.5 51 45 51 45C51 45 50 43.5 50 42Z" fill="#FF4444" class="logo-spark" style="transform-origin:51px 42px"/>'
+ '<path d="M53 40C53 38.8 54 37.5 54 37.5C54 37.5 55 38.8 55 40C55 41.2 54 42.5 54 42.5C54 42.5 53 41.2 53 40Z" fill="#FFCC00" class="logo-spark" style="transform-origin:54px 40px"/>'
+ '<path d="M56 42.5C56 41 57 39.5 57 39.5C57 39.5 58 41 58 42.5C58 44 57 45.5 57 45.5C57 45.5 56 44 56 42.5Z" fill="#3399FF" class="logo-spark" style="transform-origin:57px 42.5px"/>'
+ '<path d="M53 44C53 43 54 41.5 54 41.5C54 41.5 55 43 55 44C55 45 54 46.5 54 46.5C54 46.5 53 45 53 44Z" fill="#22DD77" class="logo-spark" style="transform-origin:54px 44px"/>'
+ '</g>'
+ '</svg>';

// Alffa text mark
const ALFFA_SVG = '<svg viewBox="45 -8 230 72" height="14" style="opacity:0.55"><g fill="none" stroke="#c45" stroke-linecap="round" stroke-linejoin="round"><g transform="translate(11,0)"><path d="M 80 24 C 74 14, 55 15, 55 30 C 55 44, 68 49, 79 42 C 87 37, 84 27, 80 24" stroke-width="5"/><path d="M 82 14 C 81 26, 79 38, 85 54" stroke-width="5"/><path d="M 101 2 C 98 14, 100 34, 104 54" stroke-width="5"/><path d="M 134 -2 C 126 -5, 115 3, 118 17 C 120 31, 122 43, 124 56" stroke-width="5"/><path d="M 108 24 C 117 20, 130 21, 138 26" stroke-width="4.5"/><path d="M 166 1 C 158 -3, 147 5, 149 19 C 151 33, 153 44, 155 56" stroke-width="5"/><path d="M 141 26 C 150 22, 162 23, 170 28" stroke-width="4.5"/><path d="M 204 26 C 198 16, 179 17, 178 32 C 177 45, 189 51, 202 44 C 209 40, 207 30, 204 26" stroke-width="5"/><path d="M 206 16 C 205 28, 203 40, 208 55" stroke-width="5"/></g></svg>';

// ============================================================
// SPA — Single Page Application
// ============================================================

const SPA_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 88'><path d='M 20 18 V 60 A 30 30 0 0 0 80 60 V 22' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/><line x1='20' y1='40' x2='40' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><line x1='60' y1='40' x2='80' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><circle cx='20' cy='11' r='9' fill='white'/><circle cx='80' cy='11' r='9' fill='none' stroke='white' stroke-width='4'/></svg>">
<title>PhysProof — Dependency Graph</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css">
<style>
/* === Shared CSS === */
@import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&display=swap');
* { margin: 0; padding: 0; box-sizing: border-box; }
:root {
  --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a;
  --border: #222; --text: #ccc; --text2: #888; --text3: #555;
  --green: #1D9E75; --amber: #BA7517; --red: #E24B4A;
  --blue: #185FA5; --purple: #534AB7; --coral: #D85A30;
  --pink: #993556; --gray: #5F5E5A; --cyan: #06b6d4;
}
body {
  background: var(--bg); color: var(--text);
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  padding: 20px; min-height: 100vh;
}
.nav-link {
  font-size: 10px; color: #999; text-decoration: none;
  padding: 4px 12px; border-radius: 4px;
  display: inline-flex; align-items: center; justify-content: center;
  background: var(--bg2); border: 1px solid var(--border);
  cursor: pointer;
}
.nav-link:hover { color: var(--amber); border-color: var(--amber); }
.nav-link.active { color: var(--amber); border-color: var(--amber); background: #BA751711; }
@keyframes spark-in {
  0% { transform: scale(0); opacity: 0; }
  40% { transform: scale(1.3); opacity: 1; }
  60% { transform: scale(1); opacity: 1; }
  80% { transform: scale(1.1); opacity: 1; fill: #fff; }
  100% { transform: scale(0); opacity: 0; }
}
.logo-spark-active .logo-spark { animation: spark-in 0.6s ease-out forwards; }
.logo-spark-active .logo-spark:nth-child(1) { animation-delay: 0s; }
.logo-spark-active .logo-spark:nth-child(2) { animation-delay: 0.15s; }
.logo-spark-active .logo-spark:nth-child(3) { animation-delay: 0.3s; }
.logo-spark-active .logo-spark:nth-child(4) { animation-delay: 0.45s; }
.pp-header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 16px; }
.pp-header h1 { font-size: 28px; font-weight: 700; color: #eee; letter-spacing: -0.03em; }
.pp-subtitle { font-size: 11px; color: #999; margin-top: 4px; }
.pp-sync { font-size: 9px; color: #666; }
.srht-link { color: #999; text-decoration: none; transition: color 0.2s; }
.srht-link:hover { color: var(--amber); }
.claude-spinner { display: inline-block; width: 13px; text-align: center; font-weight: bold; line-height: 13px; vertical-align: middle; }
.pp-stats { display: flex; gap: 18px; margin-top: 8px; align-items: baseline; flex-wrap: wrap; }
.pp-stat { display: flex; align-items: baseline; gap: 5px; }
.pp-stat-value { font-size: 14px; font-weight: 700; }
.pp-stat-label { font-size: 9px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.04em; }
.pp-stat-sub { font-size: 10px; color: var(--text3); margin-left: 2px; }
.pp-stat-sep { color: var(--border); font-size: 12px; user-select: none; opacity: 0.5; }
.pp-progress { display: flex; align-items: center; gap: 8px; }
.pp-progress-bar { width: 80px; height: 4px; background: var(--border); border-radius: 2px; overflow: hidden; }
.pp-progress-fill { height: 100%; border-radius: 2px; transition: width .3s; }
.pp-progress-pct { font-size: 10px; color: var(--text2); font-weight: 600; }
@media (max-width: 640px) { .pp-stats { gap: 12px; } .pp-progress-bar { width: 50px; } }
@keyframes node-pulse { 0%,100% { opacity: 0.3; } 50% { opacity: 0.7; } }
@keyframes node-spin-color { 0% { fill:#FF4444; } 17% { fill:#FF8822; } 33% { fill:#FFCC00; } 50% { fill:#22DD77; } 67% { fill:#3399FF; } 83% { fill:#AA55FF; } }

/* === Logo Tooltip === */
.logo-wrap { position: relative; cursor: pointer; flex-shrink: 0; }
@keyframes rainbow-border {
  0% { border-color: #E24B4A; }
  16% { border-color: #D85A30; }
  33% { border-color: #BA7517; }
  50% { border-color: #1D9E75; }
  66% { border-color: #185FA5; }
  83% { border-color: #534AB7; }
  100% { border-color: #E24B4A; }
}
.logo-tooltip {
  display: none; position: absolute; top: 100%; left: 0; z-index: 1000;
  margin-top: 10px; width: 520px;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: 0 8px 32px rgba(0,0,0,0.6);
  animation: rainbow-border 4s linear infinite;
}
.logo-tooltip.visible { display: block; }
.logo-tooltip strong { color: #eee; }
.logo-tooltip p { margin-bottom: 12px; }
.logo-tooltip p:last-child { margin-bottom: 0; }
.tooltip-close { position: absolute; top: 8px; right: 10px; font-size: 16px; color: #666; cursor: pointer; background: none; border: none; font-family: inherit; z-index: 1; }
.tooltip-close:hover { color: var(--red); }
.strachey-wrap { position: relative; display: inline; cursor: pointer; }
.strachey-dots { color: var(--text3); letter-spacing: 2px; }
.strachey-dots:hover { color: var(--text2); }
.strachey-tooltip {
  display: none; position: absolute; top: 100%; left: 50%; transform: translateX(-50%); z-index: 1000;
  margin-top: 10px; width: 520px;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: 0 8px 32px rgba(0,0,0,0.6);
  animation: rainbow-border 4s linear infinite;
  font-style: italic;
}
.strachey-tooltip.visible { display: block; }
.strachey-tooltip .strachey-attr { font-style: normal; margin-top: 12px; color: var(--text2); }
.strachey-tooltip .strachey-attr a { color: var(--text2); text-decoration: none; border-bottom: 1px solid var(--border); }
@media(max-width:640px) { .strachey-tooltip { width: 300px; } }

/* === Alffa Video Popup === */
.alffa-wrap { cursor: pointer; display: inline-flex; }
.alffa-video-popup {
  display: none; position: fixed; z-index: 1000;
  width: 533px; aspect-ratio: 4/3;
  background: #000; border: 3px solid var(--amber); border-radius: 10px;
  overflow: hidden; box-shadow: 0 8px 32px rgba(0,0,0,0.6);
  animation: rainbow-border 4s linear infinite;
}
.alffa-video-popup.visible { display: block; }
#alffa-video-content, #wheeler-video-content { width: 100%; height: 100%; }
#alffa-video-content iframe, #wheeler-video-content iframe { width: 100%; height: 100%; border: none; }
.alffa-video-close {
  position: absolute; top: 6px; right: 6px; z-index: 1001;
  width: 26px; height: 26px; border-radius: 50%;
  background: rgba(0,0,0,0.7); border: 2px solid #999; color: #ccc;
  font-size: 14px; line-height: 22px; text-align: center;
  cursor: pointer;
}
.alffa-video-close:hover { border-color: var(--red); color: var(--red); }

/* === Graph View CSS === */
.header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 16px; }
h1 { font-size: 28px; font-weight: 700; color: #eee; letter-spacing: -0.03em; }
.subtitle { font-size: 11px; color: #999; margin-top: 4px; }
.last-sync { font-size: 9px; color: #666; margin-top: 4px; }

.stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; margin-bottom: 20px; }
.stat { background: var(--bg1); border-radius: 6px; padding: 10px 8px; text-align: center; border: 1px solid var(--border); }
.stat-value { font-size: 22px; font-weight: 700; }
.stat-label { font-size: 10px; color: #999; text-transform: uppercase; letter-spacing: 0.05em; margin-top: 2px; }

.main-3col { display: grid; grid-template-columns: 1fr 360px; gap: 12px; align-items: stretch; }
.right-sidebar { position: sticky; top: 20px; display: flex; flex-direction: column; gap: 12px; }
.lessons-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--bg2); padding: 12px; overflow-y: auto; flex: 1; min-height: 0; }
.panel-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; border-bottom: 1px solid var(--border); padding-bottom: 6px; }
.graph-wrap { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); overflow: hidden; }
.graph-wrap svg { width: 100%; display: block; }
.detail-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); flex-shrink: 0; overflow-y: auto; }
.detail-panel::-webkit-scrollbar { width: 4px; }
.detail-panel::-webkit-scrollbar-track { background: transparent; }
.detail-panel::-webkit-scrollbar-thumb { background: #333; border-radius: 2px; }
.detail-empty { padding: 16px; color: var(--text3); font-size: 13px; text-align: center; font-style: italic; height: 100%; display: flex; align-items: center; justify-content: center; }
.detail-content { padding: 16px; }
.detail-section { margin-bottom: 12px; }
.detail-section-title { font-size: 9px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 4px; padding-bottom: 3px; border-bottom: 1px solid #1a1a1a; }
.detail-section-body { font-size: 11px; color: #999; line-height: 1.55; }
.detail-link { display: flex; align-items: center; gap: 6px; font-size: 10px; margin-bottom: 3px; }
.detail-link a { color: var(--amber); text-decoration: none; line-height: 1.4; }
.detail-link a:hover { text-decoration: underline; }
.detail-link-badge { font-size: 8px; padding: 1px 4px; border-radius: 2px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.03em; flex-shrink: 0; }
.detail-link-badge.paper { background: #1a2a3a; color: #5b9bd5; }
.detail-link-badge.wiki { background: #1a2a1a; color: #6bbd6b; }
.detail-link-badge.mathlib { background: #2a1a2a; color: #bb7bdb; }
.detail-link-badge.lean { background: #2a2a1a; color: #dbbb5b; }
.detail-header { display: flex; align-items: center; gap: 8px; margin-bottom: 10px; flex-wrap: wrap; }
.detail-dot { width: 10px; height: 10px; border-radius: 50%; display: inline-block; }
.detail-name { font-size: 15px; font-weight: 700; color: #eee; }
.detail-badge { font-size: 9px; padding: 2px 6px; border-radius: 3px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; }
.detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-bottom: 12px; font-size: 11px; }
.detail-grid .k { color: var(--text3); }
.detail-grid .v { color: #aaa; }
.detail-file { font-size: 10px; color: #444; margin-bottom: 10px; word-break: break-all; }
.dep-title { font-size: 10px; font-weight: 600; margin-bottom: 3px; text-transform: uppercase; letter-spacing: 0.05em; }
.dep-item { font-size: 11px; color: var(--text2); display: flex; align-items: center; gap: 4px; margin-bottom: 2px; }
.millennium-box { margin-top: 12px; padding: 10px; border-radius: 6px; background: #99355611; border: 1px solid #99355633; font-size: 11px; color: #993556; line-height: 1.5; }

.legend { display: flex; gap: 14px; flex-wrap: wrap; margin-top: 12px; margin-bottom: 4px; justify-content: center; padding: 0 16px; }
.legend-item { display: flex; align-items: center; gap: 4px; font-size: 10px; color: var(--text3); }
.legend-dot { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
.legend-ms { width: 12px; height: 7px; border-radius: 2px; border: 1px dashed #99355688; display: inline-block; }

.critical-path { margin-top: 16px; }
.cp-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 8px; }
.cp-items { display: flex; gap: 2px; align-items: center; flex-wrap: wrap; }
.cp-node { font-size: 9px; padding: 3px 6px; border-radius: 3px; font-weight: 600; white-space: nowrap; }
.cp-arrow { color: #333; font-size: 10px; }

.modal-overlay { display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.8); z-index:100; align-items:center; justify-content:center; }
.modal-content { background:#111; border:1px solid #333; border-radius:8px; width:90%; max-width:800px; max-height:85vh; overflow-y:auto; padding:20px; position:relative; }
.modal-close { position:absolute; top:8px; right:12px; font-size:18px; color:#666; cursor:pointer; background:none; border:none; font-family:inherit; z-index:1; }
.modal-close:hover { color:#ccc; }
.lean-copy { font-size:12px; color:#666; cursor:pointer; background:none; border:1px solid var(--border); padding:2px 6px; border-radius:3px; font-family:inherit; }
.lean-copy:hover { color:var(--green); border-color:var(--green); }
#lean-file-body pre { background:var(--bg1) !important; border-radius:6px; padding:16px; overflow-x:auto; }
#lean-file-body code { background:none !important; }
.lean-file-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; padding-right:30px; }
.modal-body { font-size:11px; color:#bbb; line-height:1.7; white-space:pre-wrap; }
.modal-body h1,.modal-body h2,.modal-body h3 { color:#eee; margin:12px 0 4px; }
.bp-title { font-size:18px; color:#eee; font-weight:700; margin:0 0 8px; }
.bp-section { font-size:13px; color:var(--amber); font-weight:600; margin:16px 0 6px; text-transform:uppercase; letter-spacing:0.04em; }
.bp-text { font-size:11px; color:#bbb; line-height:1.6; margin:2px 0; white-space:normal; }
.bp-bullet { font-size:11px; color:#999; line-height:1.5; padding:2px 0 2px 12px; border-left:2px solid var(--border); margin:2px 0; white-space:normal; }
.bp-bullet .bp-name { color:var(--cyan); font-size:10px; }
.bp-inline { color:var(--cyan); font-size:10px; background:#1a1a1a; padding:1px 3px; border-radius:2px; }
.bp-spacer { height:6px; }
.bp-divider { border-top:1px solid var(--border); margin:16px 0; }
.bp-decl { margin:10px 0; padding:10px 12px; background:#0d0d0d; border-radius:6px; border-left:3px solid var(--border); }
.bp-decl-open { border-left-color:var(--amber); }
.bp-decl-head { display:flex; align-items:center; gap:8px; margin-bottom:6px; flex-wrap:wrap; }
.bp-kind { font-size:9px; font-weight:700; text-transform:uppercase; letter-spacing:0.04em; }
.bp-decl-name { font-size:13px; font-weight:600; color:#eee; font-family:monospace; }
.bp-proved { font-size:8px; padding:2px 6px; border-radius:3px; background:#22DD7722; color:#22DD77; font-weight:600; }
.bp-sorry { font-size:8px; padding:2px 6px; border-radius:3px; background:#FF882222; color:#FF8822; font-weight:600; }
.bp-complete { font-size:8px; padding:2px 6px; border-radius:3px; background:#55555522; color:#888; font-weight:600; }
.bp-doc { font-size:11px; color:#bbb; line-height:1.5; margin:4px 0; white-space:normal; }
.bp-doc-detail { font-size:10px; color:#888; margin:4px 0; }
.bp-sig { font-size:10px; color:#ccc; background:#0a0a0a; padding:8px 10px; border-radius:4px; overflow-x:auto; line-height:1.5; margin:6px 0; white-space:pre-wrap; word-break:break-word; }
.bp-open-box { margin:6px 0; padding:8px 10px; background:#FF882208; border:1px solid #FF882233; border-radius:4px; }
.bp-diff { font-size:9px; font-weight:600; }
.bp-strategy { font-size:10px; color:#22DD77cc; line-height:1.5; margin-top:4px; white-space:normal; }
.bp-ref { font-size:10px; color:var(--amber); line-height:1.4; margin-top:2px; white-space:normal; }
.bp-desc { font-size:10px; color:#999; line-height:1.4; margin-top:2px; white-space:normal; }
.modal-body code { color:var(--green); background:#1a1a1a; padding:1px 4px; border-radius:2px; }
.workflow { margin-top: 20px; padding: 12px 0; font-size: 10px; color: #444; line-height: 1.6; }
.workflow .wf-label { color: var(--text3); font-weight: 600; }

@media (max-width: 700px) {
  .main-3col { grid-template-columns: 1fr; }
  .stats { grid-template-columns: repeat(3, 1fr); }
}

.loading { text-align: center; padding: 60px; color: var(--text3); }
.error { text-align: center; padding: 60px; color: var(--red); }

/* === Live View CSS === */
.live-container { width: 100%; }

.main { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; height: calc(100vh - 60px); }
@media(max-width:800px) { .main { grid-template-columns: 1fr; } .journal-panel { display: none; } }

.journal-panel { display: flex; flex-direction: column; gap: 0; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; }
.journal-panel::-webkit-scrollbar { width: 4px; }
.journal-panel::-webkit-scrollbar-track { background: transparent; }
.journal-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.journal-header { padding: 12px 16px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; position: sticky; top: 0; background: var(--bg1); z-index: 1; }
.journal-entry { border-bottom: 1px solid #ffffff06; transition: background .15s; }
.journal-entry:last-child { border-bottom: none; }
.journal-entry-header { padding: 10px 16px; cursor: pointer; display: flex; align-items: center; gap: 8px; }
.journal-entry-header:hover { background: #ffffff06; }
.journal-chevron { font-size: 8px; color: var(--text3); transition: transform .2s; flex-shrink: 0; }
.journal-entry.open .journal-chevron { transform: rotate(90deg); }
.journal-id { font-size: 11px; font-weight: 600; color: var(--purple); }
.journal-goal-short { font-size: 10px; color: var(--text2); flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.journal-meta { display: flex; gap: 8px; align-items: center; font-size: 9px; color: var(--text3); flex-shrink: 0; }
.journal-badge { background: var(--green); color: #000; font-size: 8px; font-weight: 700; padding: 1px 5px; border-radius: 3px; }
.journal-content { display: none; padding: 0 16px 12px; font-size: 11px; line-height: 1.6; color: var(--text); }
.journal-entry.open .journal-content { display: block; }
.journal-content h1,.journal-content h2,.journal-content h3 { color: #eee; margin: 10px 0 4px; }
.journal-content ul,.journal-content ol { margin: 4px 0 4px 16px; }
.journal-content li { margin: 2px 0; }
.journal-content code { background: #1a1a1a; padding: 1px 4px; border-radius: 3px; font-size: 10px; }
.journal-content pre { background: #1a1a1a; border: 1px solid #333; border-radius: 4px; padding: 8px; overflow-x: auto; font-size: 10px; line-height: 1.4; margin: 6px 0; }
.journal-empty { padding: 20px 16px; font-size: 10px; color: var(--text3); text-align: center; line-height: 1.6; }

.feed { background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; }
.feed-header { padding: 12px 16px; border-bottom: 1px solid var(--border); display: flex; justify-content: space-between; align-items: center; position: sticky; top: 0; background: var(--bg1); z-index: 1; }
.feed-title { font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; }
.feed::-webkit-scrollbar { width: 4px; }
.feed::-webkit-scrollbar-track { background: transparent; }
.feed::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }

.event { padding: 10px 16px; border-bottom: 1px solid #ffffff06; transition: background .15s; }
.event:hover { background: #ffffff03; }
.event-top { display: flex; align-items: center; gap: 8px; margin-bottom: 4px; }
.event-icon { width: 18px; height: 18px; border-radius: 4px; display: flex; align-items: center; justify-content: center; font-size: 10px; flex-shrink: 0; }
.event-type { font-size: 9px; font-weight: 600; text-transform: uppercase; letter-spacing: .05em; }
.event-target { font-size: 11px; color: var(--text); font-weight: 500; }
.event-time { font-size: 9px; color: var(--text3); margin-left: auto; white-space: nowrap; }
.event-message { font-size: 11px; color: var(--text2); line-height: 1.5; padding-left: 26px; }
.event-code { font-size: 10px; color: var(--cyan); background: var(--bg); border: 1px solid var(--border); border-radius: 4px; padding: 8px 10px; margin: 6px 0 0 26px; white-space: pre-wrap; word-break: break-all; max-height: 120px; overflow-y: auto; }
.event-branch { font-size: 8px; color: var(--text3); padding-left: 26px; margin-top: 2px; }

.ev-attempt .event-icon { background: #185FA520; color: var(--blue); }
.ev-error .event-icon { background: #E24B4A20; color: var(--red); }
.ev-insight .event-icon { background: #534AB720; color: var(--purple); }
.ev-proved .event-icon { background: #1D9E7520; color: var(--green); }
.ev-stuck .event-icon { background: #BA751720; color: var(--amber); }
.ev-code .event-icon { background: #06b6d420; color: var(--cyan); }
.ev-strategy .event-icon { background: #99355620; color: var(--pink); }
.ev-milestone .event-icon { background: #D85A3020; color: var(--coral); }
.ev-build .event-icon { background: #55555520; color: var(--text2); }
.ev-session_start .event-icon { background: #534AB720; color: var(--purple); }
.ev-session_end .event-icon { background: #1D9E7520; color: var(--green); }
.ev-note .event-icon { background: #55555520; color: var(--text3); }

.ev-proved { background: #1D9E7508; border-left: 2px solid var(--green); }
.ev-milestone { background: #D85A3008; border-left: 2px solid var(--coral); }
.ev-error .event-message { color: #b91c1c; }

.sorry-item { padding: 8px 14px; border-bottom: 1px solid #ffffff04; display: grid; grid-template-columns: 8px 1fr auto; gap: 8px; align-items: center; font-size: 10px; }
.sorry-meta { color: var(--text3); font-size: 9px; }

.footer { margin-top: 20px; padding: 12px 16px; background: var(--bg1); border: 1px solid var(--border); border-radius: 6px; font-size: 10px; color: var(--text3); line-height: 1.7; }
.footer code { color: var(--green); }

.empty { padding: 40px; text-align: center; color: var(--text3); font-size: 11px; }
</style>
</head>
<body>

<!-- Static shell: header, stats, modal — never re-rendered on navigation -->
<div id="header"></div>
<div id="content"></div>

<div id="claude-md-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content">
    <button class="modal-close" onclick="document.getElementById('claude-md-modal').style.display='none'">&times;</button>
    <div class="modal-body" id="claude-md-body">Loading CLAUDE.md...</div>
  </div>
</div>

<div id="lean-file-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content" style="position:relative">
    <button class="modal-close" onclick="document.getElementById('lean-file-modal').style.display='none'">&times;</button>
    <div class="lean-file-header">
      <div id="lean-file-title" style="font-size:12px;color:var(--amber);font-weight:600"></div>
      <button class="lean-copy" id="lean-copy-btn" title="Copy to clipboard">Copy</button>
    </div>
    <div class="modal-body" id="lean-file-body" style="font-size:12px;line-height:1.6">Loading...</div>
  </div>
</div>

<div id="blueprint-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content" style="position:relative">
    <button class="modal-close" onclick="document.getElementById('blueprint-modal').style.display='none'">&times;</button>
    <div id="blueprint-title" style="font-size:14px;color:var(--amber);font-weight:600;margin-bottom:12px"></div>
    <div class="modal-body" id="blueprint-body" style="font-size:12px;line-height:1.6">Loading...</div>
  </div>
</div>

<div class="alffa-video-popup" id="alffa-video-popup"><button class="alffa-video-close" id="alffa-video-close">&times;</button><div id="alffa-video-content"></div></div>
<div class="alffa-video-popup" id="wheeler-video-popup"><button class="alffa-video-close" id="wheeler-video-close">&times;</button><div id="wheeler-video-content"></div></div>

<div id="journal-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content">
    <button class="modal-close" onclick="document.getElementById('journal-modal').style.display='none'">&times;</button>
    <div id="journal-modal-body"></div>
  </div>
</div>

<script>
// ============================================================
// Shared constants and helpers
// ============================================================

var STATUS_COLORS = {
  done: "#1D9E75", ready: "#BA7517", open: "#888780",
  blocked: "#5F5E5A", stuck: "#E24B4A", "in-progress": "#185FA5",
  planned: "#4A4A6A",
};
var PHASE_COLORS = { 0: "#C0C0C0", 1: "#FF4444", 2: "#FF8822", 3: "#FFCC00", 4: "#22DD77", 5: "#AA55FF" };
var PHASE_NAMES = { 0: "Primordial Computation", 1: "Foundations", 2: "Classical Gauge", 3: "Axiomatic QFT", 4: "Lattice", 5: "The Prize" };

function getPhase(file) {
  if (!file) return 1;
  var f = file.toLowerCase();
  if (f.includes("itfrombit")) return 0;
  if (f.includes("itfrombitbridge")) return 0;
  if (f.includes("target") || f.includes("massgap")) return 5;
  if (f.includes("lattice") || f.includes("continuum") || f.includes("transfer") || f.includes("wilson")) return 4;
  if (f.includes("qft") || f.includes("wightman") || f.includes("osterwalder") || f.includes("fock") || f.includes("freefield") || f.includes("free_field") || f.includes("brst") || f.includes("renorm") || f.includes("schrodinger")) return 3;
  if (f.includes("gauge") || f.includes("bundle") || f.includes("connection") || f.includes("curvature") || f.includes("hodge") || f.includes("lie") || f.includes("classical") || f.includes("lagrang") || f.includes("hamilton") || f.includes("noether") || f.includes("maxwell") || f.includes("yang")) return 2;
  return 1;
}
function relTime(iso) {
  if (!iso) return "never";
  var d = new Date(iso);
  var h = Math.floor((Date.now() - d) / 3600000);
  if (h >= 24) {
    var date = d.toLocaleDateString([], { month: 'short', day: 'numeric' });
    return date + " " + d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
  }
  return d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
}
function esc(s) { return (s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }

function toggleJournal(sid) {
  var el = document.getElementById('je-' + sid);
  if (el) el.classList.toggle('open');
}

function showSessionModal(idx) {
  var sessions = (appData && appData.sessions) || [];
  var s = sessions[idx];
  if (!s) return;
  var modal = document.getElementById('journal-modal');
  var body = document.getElementById('journal-modal-body');
  if (s.markdown) {
    body.innerHTML = '<div class="modal-body">' + renderMd(s.markdown) + '</div>';
  } else {
    var html = '<div style="margin-bottom:16px;display:flex;align-items:center;gap:10px">'
      + '<span style="font-size:16px;font-weight:700;color:var(--purple)">Session #' + esc(String(s.id || s.session_id || '?')) + '</span>'
      + (s.sorrys_proved ? '<span class="journal-badge" style="font-size:9px;padding:2px 7px">' + s.sorrys_proved + ' proved</span>' : '')
      + '<span style="font-size:10px;color:var(--text3);margin-left:auto">' + (s.timestamp ? new Date(s.timestamp).toLocaleString() : '') + '</span>'
      + '</div>';
    if (s.goal) {
      html += '<div style="margin-bottom:12px"><div style="font-size:9px;font-weight:600;color:var(--text3);text-transform:uppercase;letter-spacing:.05em;margin-bottom:4px">Goal</div>'
        + '<div style="font-size:12px;color:var(--text);line-height:1.6">' + esc(s.goal) + '</div></div>';
    }
    if (s.summary) {
      html += '<div style="margin-bottom:12px"><div style="font-size:9px;font-weight:600;color:var(--text3);text-transform:uppercase;letter-spacing:.05em;margin-bottom:4px">Summary</div>'
        + '<div style="font-size:12px;color:var(--text2);line-height:1.6">' + esc(s.summary) + '</div></div>';
    }
    body.innerHTML = html;
  }
  modal.style.display = 'flex';
}

var STATUS_ICONS = {
  done: "\\u2713", ready: "\\u25C9", open: "\\u25CB",
  blocked: "\\u23F8", stuck: "\\u2717", "in-progress": "\\u27F3",
  planned: "\\u25A1",
};

// ============================================================
// Global state
// ============================================================

var appData = null;
var currentView = 'graph';
var logoTooltipVisible = false;
var logoHoverTimer = null;
var stracheyVisible = false;
var stracheyHoverTimer = null;
var alffaVideoVisible = false;
var alffaVideoPinned = false;
var alffaHoverTimer = null;
var selectedNode = null;
var FOOTER_QUOTE = '<div style="text-align:justify;padding:24px 0 12px;font-size:10px;color:#555;font-style:italic;line-height:1.7">&ldquo;It has long been my personal view that the separation of practical and theoretical work is artificial and injurious. Much of the practical work done in computing, both in software and in hardware design, is unsound and clumsy because the people who do it have not any clear understanding of the fundamental design principles of their work. Most of the abstract mathematical and theoretical work is sterile because it has no point of contact with real computing. One of the central aims of the Programming Research Group as a teaching and research group has been to set up an atmosphere in which this separation cannot happen.&rdquo;<br>&mdash; <a href="https://www.cs.ox.ac.uk/activities/concurrency/courses/stracheys.html" target="_blank" style="color:#666;text-decoration:none;border-bottom:1px solid #444">Christopher Strachey</a></div>';
var WHEELER_QUOTE = '<div class="wheeler-quote-wrap" style="text-align:center;padding:32px 0 16px;font-size:11px;color:#555;font-style:italic;cursor:pointer">&ldquo;If you haven\\u2019t found something strange during the day, it hasn\\u2019t been much of a day.&rdquo;<br><span style="font-style:normal;color:#444">&mdash; John Archibald Wheeler</span></div>';
var claudeMdLoaded = false;

var VIEW_TITLES = {
  graph: 'PhysProof \\u2014 Dependency Graph',
  live: 'PhysProof \\u2014 Live Activity',
};
var VIEW_IDS = { '/': 'graph', '/live': 'live' };

// ============================================================
// Graph data (static node definitions)
// ============================================================

var NODES = [
  // Phase 0: Primordial Computation (It from Bit)
  { id:"bf_syntax", label:"BF Syntax & Semantics", phase:0, status:"open", difficulty:"medium", x:0, y:-3.5, blocks:["bf_interpreter","bf_turing_complete"], blockedBy:[], sorry:1, file:"Foundations/ItFromBit/Brainfuck.lean" },
  { id:"bf_interpreter", label:"BF Interpreter", phase:0, status:"done", difficulty:"medium", x:1, y:-3.5, blocks:["bf_gap_detector"], blockedBy:["bf_syntax"], sorry:0, file:"Foundations/ItFromBit/Interpreter.lean" },
  { id:"bf_gap_detector", label:"Gap Detector BF", phase:0, status:"open", difficulty:"hard", x:2, y:-3.5, blocks:["bf_gap_correctness"], blockedBy:["bf_interpreter"], sorry:4, file:"Foundations/ItFromBit/GapDetector.lean" },
  { id:"bf_turing_complete", label:"Turing Completeness", phase:0, status:"open", difficulty:"hard", x:1, y:-2.9, blocks:[], blockedBy:["bf_syntax"], sorry:2, file:"Foundations/ItFromBit/TuringComplete.lean" },
  { id:"bf_gap_correctness", label:"Gap Correctness", phase:0, status:"open", difficulty:"medium", x:3, y:-3.5, blocks:["bf_it_from_bit"], blockedBy:["bf_gap_detector"], sorry:3, file:"Foundations/ItFromBit/GapCorrectness.lean" },
  { id:"bf_it_from_bit", label:"It from Bit", phase:0, status:"open", difficulty:"medium", x:4, y:-3.5, blocks:["bf_bridge"], blockedBy:["bf_gap_correctness"], sorry:1, file:"Foundations/ItFromBit/ItFromBit.lean", milestone:true },
  { id:"bf_bridge", label:"It\u2194Bit Bridge", phase:0, status:"open", difficulty:"hard", x:5, y:-3.5, blocks:["ym_mass_gap"], blockedBy:["bf_it_from_bit","spectral_measure"], sorry:2, file:"Targets/ItFromBitBridge.lean", milestone:true },

  // Phase 1: Foundations & Analysis
  { id:"units", label:"Units & Dimensions", phase:1, status:"open", difficulty:"easy", x:0, y:0, blocks:["ym_action","phys_constants"], blockedBy:[], sorry:1, file:"Foundations/Units.lean" },
  { id:"phys_constants", label:"Physical Constants", phase:1, status:"open", difficulty:"easy", x:0, y:0.6, blocks:[], blockedBy:["units"], sorry:9, file:"Foundations/PhysicalConstants.lean" },
  { id:"convention", label:"Conventions", phase:1, status:"open", difficulty:"easy", x:0, y:1.2, blocks:[], blockedBy:[], sorry:2, file:"Foundations/Convention.lean" },
  { id:"unbounded_basic", label:"Unbounded Operators", phase:1, status:"open", difficulty:"hard", x:1, y:0, blocks:["adjoint","semigroup"], blockedBy:[], sorry:1, file:"Analysis/UnboundedOperator/Basic.lean" },
  { id:"adjoint", label:"Adjoint & Self-Adjoint", phase:1, status:"open", difficulty:"hard", x:2, y:0, blocks:["spectrum"], blockedBy:["unbounded_basic"], sorry:5, file:"Analysis/UnboundedOperator/Adjoint.lean" },
  { id:"spectrum", label:"Spectrum", phase:1, status:"open", difficulty:"medium", x:3, y:0, blocks:["pvm_bridge"], blockedBy:["adjoint"], sorry:5, file:"Analysis/UnboundedOperator/Spectrum.lean" },
  { id:"pvm_bridge", label:"PVM Bridge", phase:1, status:"planned", difficulty:"very-hard", x:4, y:0, blocks:["spectral_measure"], blockedBy:["spectrum"], sorry:0, file:"Analysis/SpectralTheory/PVMBridge.lean", milestone:true },
  { id:"spectral_measure", label:"Spectral Measures", phase:1, status:"open", difficulty:"very-hard", x:5, y:0, blocks:["spectral_thm"], blockedBy:["pvm_bridge"], sorry:7, file:"Analysis/UnboundedOperator/SpectralMeasure.lean" },
  { id:"spectral_thm", label:"Spectral Theorem", phase:1, status:"open", difficulty:"very-hard", x:6, y:0, blocks:["stones_thm","mass_gap_def"], blockedBy:["spectral_measure"], sorry:2, file:"Analysis/UnboundedOperator/SpectralTheorem.lean", milestone:true },
  { id:"stones_thm", label:"Stone\u2019s Theorem", phase:1, status:"open", difficulty:"hard", x:7, y:0, blocks:["schrodinger","ovd"], blockedBy:["spectral_thm"], sorry:8, file:"Analysis/UnboundedOperator/StonesTheorem.lean", milestone:true },
  { id:"semigroup", label:"C\u2080-Semigroups", phase:1, status:"open", difficulty:"hard", x:1, y:0.6, blocks:[], blockedBy:["unbounded_basic"], sorry:11, file:"Analysis/UnboundedOperator/Semigroup.lean" },
  { id:"schwartz", label:"Schwartz Space", phase:1, status:"planned", difficulty:"medium", x:3, y:1.3, blocks:["tempered_dist"], blockedBy:[], sorry:0, file:"Analysis/Distribution/SchwartzSpace.lean" },
  { id:"tempered_dist", label:"Tempered Distributions", phase:1, status:"planned", difficulty:"hard", x:4, y:1.3, blocks:["ovd"], blockedBy:["schwartz"], sorry:0, file:"Analysis/Distribution/TemperedDistribution.lean" },
  { id:"ovd", label:"Op-Valued Distributions", phase:1, status:"planned", difficulty:"very-hard", x:5.5, y:1.3, blocks:["wightman"], blockedBy:["stones_thm","tempered_dist"], sorry:0, file:"Analysis/Distribution/OperatorValuedDistribution.lean" },
  { id:"gaussian", label:"Gaussian Measures", phase:1, status:"planned", difficulty:"hard", x:1, y:1.3, blocks:["refl_pos"], blockedBy:[], sorry:0, file:"Analysis/FunctionalIntegral/GaussianMeasure.lean" },
  { id:"refl_pos", label:"Reflection Positivity", phase:1, status:"planned", difficulty:"hard", x:2, y:1.3, blocks:["os_axioms"], blockedBy:["gaussian"], sorry:0, file:"Analysis/FunctionalIntegral/ReflectionPositivity.lean" },
  { id:"poincare", label:"Poincar\u00e9 Group", phase:1, status:"planned", difficulty:"hard", x:0, y:1.9, blocks:["wightman"], blockedBy:[], sorry:0, file:"Physics/QFT/Axioms/PoincareGroup.lean" },

  // Phase 2: Classical Gauge
  { id:"matrix_lie", label:"Matrix Lie Groups", phase:2, status:"open", difficulty:"medium", x:0, y:3, blocks:["compact_simple","representations"], blockedBy:[], sorry:20, file:"Algebra/LieGroup/MatrixLieGroup.lean" },
  { id:"compact_simple", label:"Compact Simple Groups", phase:2, status:"open", difficulty:"medium", x:1, y:3, blocks:["principal_bundle","ym_mass_gap"], blockedBy:["matrix_lie"], sorry:28, file:"Algebra/LieGroup/CompactSimple.lean" },
  { id:"representations", label:"Representations", phase:2, status:"open", difficulty:"medium", x:1, y:4, blocks:[], blockedBy:["matrix_lie"], sorry:24, file:"Algebra/LieGroup/Representations.lean" },
  { id:"principal_bundle", label:"Principal G-Bundles", phase:2, status:"open", difficulty:"hard", x:2, y:3, blocks:["connection","associated_bundle"], blockedBy:["compact_simple"], sorry:5, file:"Geometry/FiberBundle/PrincipalBundle.lean", milestone:true },
  { id:"connection", label:"Connections", phase:2, status:"open", difficulty:"hard", x:3, y:3, blocks:["curvature","gauge_transform"], blockedBy:["principal_bundle"], sorry:8, file:"Geometry/FiberBundle/Connection.lean" },
  { id:"curvature", label:"Curvature 2-Form", phase:2, status:"open", difficulty:"medium", x:4, y:3, blocks:["ym_action"], blockedBy:["connection"], sorry:18, file:"Geometry/FiberBundle/Curvature.lean" },
  { id:"associated_bundle", label:"Associated Bundle", phase:2, status:"open", difficulty:"medium", x:2, y:4, blocks:[], blockedBy:["principal_bundle"], sorry:8, file:"Geometry/FiberBundle/AssociatedBundle.lean" },
  { id:"gauge_transform", label:"Gauge Transformations", phase:2, status:"open", difficulty:"hard", x:3, y:4, blocks:[], blockedBy:["connection"], sorry:16, file:"Geometry/FiberBundle/GaugeTransformation.lean" },
  { id:"hodge", label:"Hodge Star", phase:2, status:"planned", difficulty:"medium", x:4, y:4, blocks:["ym_action"], blockedBy:[], sorry:0, file:"Geometry/Riemannian/HodgeStar.lean" },
  { id:"ym_action", label:"Yang-Mills Action", phase:2, status:"open", difficulty:"hard", x:5, y:3, blocks:["ym_equations","maxwell"], blockedBy:["curvature","hodge","units"], sorry:7, file:"Physics/Classical/YangMillsClassical.lean", milestone:true },
  { id:"ym_equations", label:"Yang-Mills Equations", phase:2, status:"open", difficulty:"medium", x:6, y:3, blocks:["ym_mass_gap"], blockedBy:["ym_action"], sorry:0, file:"Physics/Classical/YangMillsClassical.lean" },
  { id:"lagrangian", label:"Lagrangian Mechanics", phase:2, status:"open", difficulty:"hard", x:0, y:5, blocks:["noether","hamiltonian"], blockedBy:[], sorry:3, file:"Physics/Classical/Lagrangian.lean" },
  { id:"hamiltonian", label:"Hamiltonian Mechanics", phase:2, status:"open", difficulty:"medium", x:1, y:6, blocks:[], blockedBy:["lagrangian"], sorry:4, file:"Physics/Classical/Hamiltonian.lean" },
  { id:"noether", label:"Noether\u2019s Theorem", phase:2, status:"open", difficulty:"medium", x:2, y:5, blocks:[], blockedBy:["lagrangian"], sorry:4, file:"Physics/Classical/Noether.lean" },
  { id:"maxwell", label:"Maxwell / U(1) Gauge", phase:2, status:"open", difficulty:"medium", x:5, y:5, blocks:[], blockedBy:["ym_action"], sorry:7, file:"Physics/Classical/Maxwell.lean" },

  // Phase 3: Axiomatic QFT
  { id:"hilbert_qm", label:"Hilbert Space QM", phase:3, status:"open", difficulty:"medium", x:6, y:6.0, blocks:["schrodinger","harmonic_osc"], blockedBy:[], sorry:10, file:"Physics/Quantum/HilbertSpaceQM.lean" },
  { id:"schrodinger", label:"Schr\u00f6dinger Eq.", phase:3, status:"open", difficulty:"medium", x:7, y:5.5, blocks:[], blockedBy:["stones_thm","hilbert_qm"], sorry:6, file:"Physics/Quantum/SchrodingerEquation.lean" },
  { id:"harmonic_osc", label:"Harmonic Oscillator", phase:3, status:"open", difficulty:"medium", x:7, y:6.0, blocks:[], blockedBy:["hilbert_qm"], sorry:10, file:"Physics/Quantum/HarmonicOscillator.lean" },
  { id:"wightman", label:"Wightman Axioms", phase:3, status:"open", difficulty:"very-hard", x:2, y:5.5, blocks:["free_field","mass_gap_def","os_recon","ym_mass_gap"], blockedBy:["ovd","poincare"], sorry:6, file:"Physics/QFT/Axioms/WightmanAxioms.lean", milestone:true },
  { id:"mass_gap_def", label:"Mass Gap Definition", phase:3, status:"open", difficulty:"medium", x:3, y:6.5, blocks:["ym_mass_gap"], blockedBy:["spectral_thm","wightman"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean" },
  { id:"os_axioms", label:"OS Axioms", phase:3, status:"open", difficulty:"hard", x:0, y:5.5, blocks:["os_recon"], blockedBy:["refl_pos"], sorry:3, file:"Physics/QFT/Axioms/OsterwalderSchrader.lean" },
  { id:"os_recon", label:"OS Reconstruction", phase:3, status:"open", difficulty:"very-hard", x:1, y:6.5, blocks:["continuum"], blockedBy:["os_axioms","wightman"], sorry:8, file:"Physics/QFT/Axioms/Reconstruction.lean", milestone:true },
  { id:"haag_kastler", label:"Haag-Kastler AQFT", phase:3, status:"open", difficulty:"hard", x:0, y:6.5, blocks:[], blockedBy:[], sorry:5, file:"Physics/QFT/Axioms/HaagKastler.lean" },
  { id:"fock", label:"Fock Space", phase:3, status:"open", difficulty:"hard", x:5, y:5.5, blocks:["free_field"], blockedBy:[], sorry:19, file:"Physics/QFT/FreeField/FockSpace.lean" },
  { id:"free_field", label:"Free Scalar Field", phase:3, status:"open", difficulty:"hard", x:4, y:5.5, blocks:[], blockedBy:["wightman","fock"], sorry:17, file:"Physics/QFT/FreeField/ScalarField.lean" },
  { id:"epstein_glaser", label:"Epstein-Glaser", phase:3, status:"planned", difficulty:"very-hard", x:5, y:6.5, blocks:[], blockedBy:[], sorry:0, file:"Physics/QFT/Renormalization/EpsteinGlaser.lean" },

  // Phase 4: Lattice & Targets
  { id:"lattice", label:"Lattice Gauge Theory", phase:4, status:"planned", difficulty:"hard", x:0, y:8, blocks:["wilson"], blockedBy:[], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean" },
  { id:"wilson", label:"Wilson Action", phase:4, status:"planned", difficulty:"medium", x:1, y:8, blocks:["transfer"], blockedBy:["lattice"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean" },
  { id:"transfer", label:"Transfer Matrix", phase:4, status:"planned", difficulty:"hard", x:2, y:8, blocks:["lattice_gap"], blockedBy:["wilson"], sorry:0, file:"Physics/QFT/Constructive/TransferMatrix.lean" },
  { id:"lattice_gap", label:"Lattice Mass Gap", phase:4, status:"planned", difficulty:"hard", x:3, y:8, blocks:["continuum"], blockedBy:["transfer","corr_decay"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", milestone:true },
  { id:"continuum", label:"Continuum Limit", phase:4, status:"planned", difficulty:"very-hard", x:4.5, y:8, blocks:["ym_mass_gap"], blockedBy:["lattice_gap","os_recon"], sorry:0, file:"Physics/QFT/Constructive/ContinuumLimit.lean" },
  { id:"mass_gap_lattice", label:"Lattice Strategy", phase:4, status:"open", difficulty:"hard", x:5.5, y:8, blocks:["ym_mass_gap"], blockedBy:[], sorry:10, file:"Targets/MassGapFromLattice.lean" },
  { id:"mass_gap_os", label:"Euclidean Strategy", phase:4, status:"open", difficulty:"hard", x:6.5, y:8, blocks:["ym_mass_gap"], blockedBy:[], sorry:14, file:"Targets/MassGapFromOS.lean" },

  // Phase 1: Condensed Matter & Spectral Gap
  { id:"crystal_lattice", label:"Crystal Lattice", phase:1, status:"open", difficulty:"medium", x:8, y:0, blocks:["tight_binding","bloch_theory"], blockedBy:[], sorry:3, file:"Physics/CondensedMatter/CrystalLattice.lean" },
  { id:"tight_binding", label:"Tight Binding", phase:1, status:"open", difficulty:"medium", x:9, y:0, blocks:["band_gap"], blockedBy:["crystal_lattice"], sorry:6, file:"Physics/CondensedMatter/TightBinding.lean" },
  { id:"bloch_theory", label:"Bloch Theory", phase:1, status:"open", difficulty:"medium", x:10, y:0, blocks:["band_gap"], blockedBy:["crystal_lattice"], sorry:2, file:"Physics/CondensedMatter/BlochTheory.lean" },
  { id:"band_gap", label:"Band Gap = Mass Gap", phase:1, status:"open", difficulty:"hard", x:11, y:0, blocks:["spectral_hierarchy"], blockedBy:["tight_binding","bloch_theory","bf_bridge"], sorry:3, file:"Physics/CondensedMatter/BandGap.lean", milestone:true },
  { id:"corr_decay", label:"Correlation Decay", phase:1, status:"open", difficulty:"hard", x:8, y:0.6, blocks:["lattice_gap"], blockedBy:["spectral_measure"], sorry:4, file:"Analysis/SpectralGap/CorrelationDecay.lean" },

  // Phase 4: Spectral Gap Undecidability
  { id:"gap_undecidability", label:"Gap Undecidability", phase:4, status:"open", difficulty:"very-hard", x:7.5, y:8, blocks:["spectral_hierarchy"], blockedBy:["bf_turing_complete","bf_it_from_bit"], sorry:3, file:"Targets/SpectralGapUndecidability.lean", milestone:true },

  // Phase 5: The Prize
  { id:"ym_mass_gap", label:"Yang-Mills Mass Gap", phase:5, status:"blocked", difficulty:"millennium", x:3, y:9.5, blocks:[], blockedBy:["wightman","mass_gap_def","ym_equations","compact_simple","continuum","bf_bridge"], sorry:5, file:"Targets/YangMillsMassGap.lean", milestone:true },
  { id:"spectral_hierarchy", label:"Spectral Hierarchy", phase:5, status:"open", difficulty:"hard", x:9, y:9.5, blocks:[], blockedBy:["band_gap","gap_undecidability"], sorry:2, file:"Targets/SpectralGapHierarchy.lean" },

  // Audit: LeanDojo comparison — Clay completeness gaps
  { id:"leandojo_audit", label:"LeanDojo Audit", phase:5, status:"done", difficulty:"easy", x:5.5, y:10.3, blocks:["clustering","stress_tensor","local_op_assign","short_distance","ope","finite_mass"], blockedBy:[], sorry:0, file:"Audit/LeanDojo/Comparison.lean", audit:true },
  { id:"clustering", label:"Clustering Property", phase:5, status:"planned", difficulty:"medium", x:1, y:10.3, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true },
  { id:"stress_tensor", label:"Stress-Energy Tensor", phase:5, status:"planned", difficulty:"medium", x:2.2, y:10.3, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true },
  { id:"local_op_assign", label:"Local Operator Map", phase:5, status:"planned", difficulty:"hard", x:3.4, y:10.5, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true },
  { id:"short_distance", label:"Short-Distance Agreement", phase:5, status:"planned", difficulty:"medium", x:5.5, y:11.2, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true },
  { id:"ope", label:"Operator Product Expansion", phase:5, status:"planned", difficulty:"medium", x:6.7, y:10.3, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true },
  { id:"finite_mass", label:"Finite Mass (m < \u221e)", phase:5, status:"planned", difficulty:"easy", x:4.5, y:11.2, blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Targets/YangMillsMassGap.lean", audit:true },
];

var NODE_REFS = {
  units: {
    desc: "Type-safe dimensional analysis preventing unit errors in physics formulas",
    relevance: "The Yang-Mills action S[A] = (1/4g\u00b2) \u222b Tr(F\u2227\u22c6F) involves coupling constants, field strengths, and integration measures that must be dimensionally consistent. Type-safe units prevent errors in the Lagrangian, Hamiltonian, and mass gap definition (\u0394 has dimensions of energy/mass).",
    diffRationale: "Lean4 already has lean-units on Reservoir and a formal arXiv paper proving dimensions form an abelian group. PhysLean defines SI base units with NormedSpace structure. This is mostly integration work, not new mathematics.",
    ref: "Buckingham pi theorem", url: "https://en.wikipedia.org/wiki/Buckingham_%CF%80_theorem",
    links: [
      { title: "Formalizing Dimensional Analysis in Lean (arXiv:2509.13142)", url: "https://arxiv.org/abs/2509.13142", type: "paper" },
      { title: "lean-units: Compile-time dimensional analysis for Lean 4", url: "https://reservoir.lean-lang.org/@ecyrbe/lean-units", type: "lean" },
      { title: "PhysLean: Digitalizing Physics in Lean 4", url: "https://physlean.com/", type: "lean" },
      { title: "Buckingham pi theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Buckingham_%CF%80_theorem", type: "wiki" },
    ]
  },
  unbounded_basic: {
    desc: "Linear operators not defined on the full Hilbert space; foundation of quantum mechanics",
    relevance: "Every physically meaningful quantum observable (position, momentum, Hamiltonian) is an unbounded operator. The Yang-Mills Hamiltonian H is unbounded and its spectral properties (mass gap = inf of positive spectrum) cannot even be stated without a rigorous unbounded operator theory.",
    diffRationale: "Mathlib has LinearPMap (partial linear maps) and basic adjoint theory, but no dedicated unbounded operator library with closed operators, cores, or graph norms. Domain management creates pervasive dependent-type challenges with no existing solution to build on.",
    ref: "Reed & Simon Vol. I, Ch. VIII", url: "https://en.wikipedia.org/wiki/Unbounded_operator",
    links: [
      { title: "Mathlib: InnerProductSpace.LinearPMap", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html", type: "mathlib" },
      { title: "Mathlib: LinearPMap (partial linear maps)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/LinearPMap.html", type: "mathlib" },
      { title: "Unbounded operator (Wikipedia)", url: "https://en.wikipedia.org/wiki/Unbounded_operator", type: "wiki" },
      { title: "Tao: Spectral theorem for unbounded symmetric operators", url: "https://terrytao.wordpress.com/2011/12/20/the-spectral-theorem-and-its-converses-for-unbounded-symmetric-operators/", type: "wiki" },
      { title: "Spectral Theory Lecture Notes (Schnaubelt, KIT)", url: "https://iana.math.kit.edu/downloads/iana3/schnaubelt/Skripten/st-skript.pdf", type: "paper" },
    ]
  },
  adjoint: {
    desc: "Self-adjointness ensures real eigenvalues and spectral decomposition; symmetric \u2260 self-adjoint for unbounded ops",
    relevance: "Self-adjointness of the Hamiltonian is the fundamental requirement for both the spectral theorem (needed to define the mass gap) and Stone\u2019s theorem (needed for unitary time evolution). The distinction between symmetric and self-adjoint is critical: only self-adjoint operators generate unitary groups and have unique spectral decompositions.",
    diffRationale: "Mathlib has LinearPMap.adjoint and IsFormalAdjoint with basic properties, but proving self-adjointness requires the Riesz representation theorem applied to adjoint domains, and the symmetric-vs-self-adjoint distinction creates subtle domain equality proofs notoriously difficult in dependent type theory.",
    ref: "Reed & Simon Vol. II, Ch. X", url: "https://en.wikipedia.org/wiki/Self-adjoint_operator",
    links: [
      { title: "Mathlib: InnerProductSpace.LinearPMap (adjoint)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html", type: "mathlib" },
      { title: "Self-adjoint operator (Wikipedia)", url: "https://en.wikipedia.org/wiki/Self-adjoint_operator", type: "wiki" },
      { title: "Mathlib: InnerProductSpace.Positive", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Positive.html", type: "mathlib" },
      { title: "nLab: self-adjoint operator", url: "https://ncatlab.org/nlab/show/self-adjoint+operator", type: "wiki" },
    ]
  },
  spectrum: {
    desc: "Resolvent set and spectral decomposition for unbounded operators",
    relevance: "The mass gap is defined spectrally: \u0394 > 0 means the Hamiltonian\u2019s spectrum is {0} \u222a [\u0394, \u221e). The resolvent set, spectral decomposition into point/continuous/residual spectrum, and reality of the spectrum for self-adjoint operators are all prerequisites for the millennium problem statement.",
    diffRationale: "Mathlib already has spectrum and resolventSet for Banach algebras with key results (resolvent set is open, spectrum is nonempty). Extending to unbounded operators requires defining the resolvent via (T - \u03bb)\u207b\u00b9 as a bounded operator, which is moderate since the algebraic framework exists.",
    ref: "Reed & Simon Vol. I, Thm VII.11", url: "https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)",
    links: [
      { title: "Mathlib: Spectrum.Basic (resolventSet, spectrum)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Algebra/Spectrum/Basic.html", type: "mathlib" },
      { title: "Mathlib: InnerProductSpace.Spectrum", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html", type: "mathlib" },
      { title: "Spectrum (functional analysis) \u2014 Wikipedia", url: "https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)", type: "wiki" },
      { title: "Mathlib: InnerProductSpace.Rayleigh", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Rayleigh.html", type: "mathlib" },
    ]
  },
  spectral_measure: {
    desc: "Projection-valued measures assigning orthogonal projections to Borel sets",
    relevance: "PVMs are the mathematical language of quantum measurement and key ingredient of the spectral theorem. The mass gap definition requires the spectral measure E of the Hamiltonian: \u0394 > 0 iff E((0, \u0394)) = 0. Without PVMs, neither the spectral theorem nor the mass gap can be formally stated.",
    diffRationale: "Mathlib has no projection-valued measures at all. Building PVMs requires: orthogonal projections as a Boolean algebra, \u03c3-additivity in the strong operator topology, multiplicativity E(A \u2229 B) = E(A)E(B), and integration of scalar functions against PVMs. This is foundational infrastructure that no proof assistant has formalized.",
    ref: "Reed & Simon Vol. I, Ch. VII", url: "https://en.wikipedia.org/wiki/Projection-valued_measure",
    links: [
      { title: "Projection-valued measure (Wikipedia)", url: "https://en.wikipedia.org/wiki/Projection-valued_measure", type: "wiki" },
      { title: "Spectral theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Spectral_theorem", type: "wiki" },
      { title: "Mathlib: MeasureSpaceDef (measure theory foundations)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpaceDef.html", type: "mathlib" },
      { title: "Spectral Theorem for Unbounded Self-Adjoint Operators (Springer)", url: "https://link.springer.com/chapter/10.1007/978-1-4614-7116-5_10", type: "paper" },
    ]
  },
  spectral_thm: {
    desc: "Every self-adjoint operator has a unique spectral decomposition T = \u222b \u03bb dE(\u03bb)",
    relevance: "THE foundational result connecting operator theory to quantum physics. It allows defining functions of the Hamiltonian (e\u207b\u2071\u1d57\u1d34 for time evolution, E([0,\u0394]) for mass gap projections), and is a hard prerequisite for both Stone\u2019s theorem and the mass gap definition.",
    diffRationale: "Mathlib has spectral theory for bounded self-adjoint operators but NOT the unbounded version. The proof requires either the bounded transform or Cayley transform, both needing PVMs (themselves unformalized). This is a ~1000-line textbook proof with no existing formalization in any proof assistant.",
    ref: "Reed & Simon Vol. I, Thm VIII.4", url: "https://en.wikipedia.org/wiki/Spectral_theorem",
    links: [
      { title: "Spectral theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Spectral_theorem", type: "wiki" },
      { title: "Tao: Spectral theorem for unbounded symmetric operators", url: "https://terrytao.wordpress.com/2011/12/20/the-spectral-theorem-and-its-converses-for-unbounded-symmetric-operators/", type: "wiki" },
      { title: "Mathlib: InnerProductSpace.Spectrum (bounded case)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html", type: "mathlib" },
      { title: "Stone\u2019s theorem and spectral theorem (lecture notes)", url: "https://math.ou.edu/~cremling/teaching/lecturenotes/fa-new/ln13.pdf", type: "paper" },
    ]
  },
  stones_thm: {
    desc: "Bijection between self-adjoint operators and strongly continuous unitary groups U(t) = e\u207b\u2071\u1d57\u1d2c",
    relevance: "Establishes the correspondence between self-adjoint operators (observables/Hamiltonians) and time evolution U(t) = e\u207b\u2071\u1d57\u1d2c. Essential for Yang-Mills because it connects the Hamiltonian\u2019s spectral gap (mass gap) to the dynamical time evolution of the quantum field theory.",
    diffRationale: "Forward direction follows from the spectral theorem via e\u207b\u2071\u1d57\u1d2c = \u222b e\u207b\u2071\u1d57\u03bb dE(\u03bb), inheriting its very-hard dependency. Reverse requires proving the generator is self-adjoint (not merely symmetric), involving graph closure arguments. No formalization exists in any proof assistant.",
    ref: "Reed & Simon Vol. I, Thm VIII.7", url: "https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups",
    links: [
      { title: "Stone\u2019s theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups", type: "wiki" },
      { title: "Stone\u2019s theorem lecture notes (OU)", url: "https://math.ou.edu/~cremling/teaching/lecturenotes/fa-new/ln13.pdf", type: "paper" },
      { title: "Mathlib overview: available analysis", url: "https://leanprover-community.github.io/mathlib-overview.html", type: "mathlib" },
    ]
  },
  schwartz: {
    desc: "Rapidly decreasing smooth functions; natural domain for Fourier transforms",
    relevance: "Schwartz space S(\u211d\u207f) is the test function space for tempered distributions. Quantum fields in the Wightman axioms are operator-valued tempered distributions taking Schwartz functions as inputs. Without formalized Schwartz space, the Wightman axioms cannot be stated.",
    diffRationale: "Mathlib ALREADY HAS SchwartzSpace with seminorms and locally convex topology. Moritz Doll\u2019s arXiv paper (2510.24060) further formalizes Schwartz functions and tempered distributions in Lean4 including the Fourier transform extension to L\u00b2. Primarily integration work on existing foundations.",
    ref: "Rudin, Functional Analysis Ch. 7", url: "https://en.wikipedia.org/wiki/Schwartz_space",
    links: [
      { title: "Mathlib: SchwartzSpace", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html", type: "mathlib" },
      { title: "Doll: Formalizing Schwartz functions (arXiv:2510.24060)", url: "https://arxiv.org/abs/2510.24060", type: "paper" },
      { title: "Schwartz space (Wikipedia)", url: "https://en.wikipedia.org/wiki/Schwartz_space", type: "wiki" },
      { title: "Doll\u2019s Lean4 formal_schwartz branch", url: "https://github.com/mcdoll/mathlib4/tree/formal_schwartz", type: "lean" },
    ]
  },
  tempered_dist: {
    desc: "Continuous linear functionals on Schwartz space; includes Dirac delta",
    relevance: "Quantum fields in the Wightman framework are operator-valued tempered distributions: maps from S(\u211d\u207f) to operators on Hilbert space. The Wightman axioms require fields to be tempered so their Fourier transforms exist (needed for the positive energy/spectrum condition axiom).",
    diffRationale: "Doll\u2019s formalization (arXiv:2510.24060) provides Schwartz functions and tempered distributions in Lean4 including Sobolev spaces. However, this is on a branch (not Mathlib main), and the nuclear topology on S and completeness of S\u2019 needed for Wightman go beyond what\u2019s been formalized.",
    ref: "Reed & Simon Vol. I, Ch. V", url: "https://en.wikipedia.org/wiki/Distribution_(mathematics)#Tempered_distributions_and_Fourier_transform",
    links: [
      { title: "Doll: Formalizing tempered distributions (arXiv:2510.24060)", url: "https://arxiv.org/abs/2510.24060", type: "paper" },
      { title: "Tempered distribution (Wikipedia)", url: "https://en.wikipedia.org/wiki/Distribution_(mathematics)#Tempered_distributions_and_Fourier_transform", type: "wiki" },
      { title: "Mathlib: SchwartzSpace (foundation)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html", type: "mathlib" },
      { title: "Doll\u2019s Lean4 source code", url: "https://github.com/mcdoll/mathlib4/tree/formal_schwartz", type: "lean" },
    ]
  },
  ovd: {
    desc: "Maps from test functions to operators on Hilbert space; quantum fields are these",
    relevance: "Quantum fields ARE operator-valued distributions: for each test function f \u2208 S(\u211d\u2074), the quantum field \u03c6(f) is an unbounded operator on Hilbert space. This is Wightman Axiom W3 and is the mathematical object the entire Yang-Mills problem is about \u2014 proving a specific OVD exists and has a mass gap.",
    diffRationale: "Requires combining three independently hard formalizations: tempered distributions (partial), unbounded operators (no library), and strong operator topology on unbounded operators (absent from Mathlib). No proof assistant has formalized OVDs. Domain management for \u03c6(f)\u03c6(g) on dense invariant domains is a dependent-type nightmare.",
    ref: "Streater & Wightman, Ch. 3", url: "https://en.wikipedia.org/wiki/Wightman_axioms",
    links: [
      { title: "Wightman axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wightman_axioms", type: "wiki" },
      { title: "Wightman QFT (Scholarpedia)", url: "http://www.scholarpedia.org/article/Wightman_quantum_field_theory", type: "wiki" },
      { title: "Wightman axioms (nLab)", url: "https://ncatlab.org/nlab/show/Wightman+axioms", type: "wiki" },
      { title: "Axioms of Relativistic QFT (LMU lecture notes)", url: "https://www.mathematik.uni-muenchen.de/~schotten/LNP-cft-pdf/08_978-3-540-68625-5_Ch08_23-08-08.pdf", type: "paper" },
    ]
  },
  gaussian: {
    desc: "Probability measures on infinite-dimensional spaces; basis for path integrals",
    relevance: "The Euclidean path integral for Yang-Mills is formally a Gaussian measure perturbed by the interaction. Constructive QFT (Glimm-Jaffe program) builds the Yang-Mills measure as a limit of Gaussians on finite-dimensional approximations. Gaussian measures are the mathematical foundation for making the path integral rigorous.",
    diffRationale: "Degenne\u2019s Brownian motion project (arXiv:2511.20118) has formalized Gaussian measures on Banach/Hilbert spaces in Lean4 including the Kolmogorov extension theorem, but this is being migrated to Mathlib and is not yet merged. Cameron-Martin theory and infinite-dimensional integration-by-parts are missing.",
    ref: "Glimm & Jaffe, Ch. 3", url: "https://en.wikipedia.org/wiki/Gaussian_measure",
    links: [
      { title: "Degenne: Formalization of Brownian motion (arXiv:2511.20118)", url: "https://arxiv.org/abs/2511.20118", type: "paper" },
      { title: "Brownian motion Lean4 formalization (GitHub)", url: "https://github.com/RemyDegenne/brownian-motion", type: "lean" },
      { title: "Gaussian measure (Wikipedia)", url: "https://en.wikipedia.org/wiki/Gaussian_measure", type: "wiki" },
      { title: "Brownian motion blueprint (Lean4)", url: "https://remydegenne.github.io/brownian-motion/blueprint/", type: "lean" },
    ]
  },
  refl_pos: {
    desc: "Euclidean time reflection symmetry ensuring unitarity of the reconstructed theory",
    relevance: "Reflection positivity is the key OS axiom enabling reconstruction of a unitary Minkowski QFT from Euclidean correlators. For Yang-Mills, the most promising constructive approach (Balaban, Glimm-Jaffe) works in Euclidean space and needs reflection positivity to recover a physical Hilbert space with a self-adjoint Hamiltonian whose spectrum defines the mass gap.",
    diffRationale: "No proof assistant has formalized reflection positivity. It requires Gaussian measures on function spaces (partial), a time-reflection operator \u0398 on Euclidean path space, the OS positivity condition \u27e8\u0398f, f\u27e9 \u2265 0, and a GNS-like Hilbert space construction as a quotient. The interplay between measure theory, operator theory, and geometric time-reflection is highly non-trivial.",
    ref: "Osterwalder & Schrader (1973)", url: "https://en.wikipedia.org/wiki/Schwinger_function",
    links: [
      { title: "Neeb & Olafsson: Reflection Positivity (arXiv:1802.09037)", url: "https://arxiv.org/abs/1802.09037", type: "paper" },
      { title: "Jaffe: Reflection Positivity Then and Now (arXiv:1802.07880)", url: "https://arxiv.org/abs/1802.07880", type: "paper" },
      { title: "OS axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Schwinger_function", type: "wiki" },
      { title: "Jaffe: Constructive QFT Perspective (arXiv:1203.3991)", url: "https://arxiv.org/abs/1203.3991", type: "paper" },
      { title: "Jaffe & Witten: Quantum Yang-Mills Theory (Clay)", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf", type: "paper" },
    ]
  },
  matrix_lie: {
    desc: "SU(n), SO(n) as smooth manifolds with group structure; gauge symmetry groups",
    relevance: "Matrix Lie groups serve as the gauge symmetry groups in Yang-Mills theory. The Clay problem requires a compact simple Lie group G, and all such groups are matrix Lie groups \u2014 making their formalization the algebraic foundation of the entire proof.",
    diffRationale: "Mathlib4 has the LieGroup typeclass, GL(n) as a Lie group instance, and algebraic groups U(n)/SU(n)/SL(n)/O(n) as matrix subgroups. Medium difficulty comes from bridging these: proving matrix subgroups inherit smooth manifold structure and satisfy LieGroup, which requires submanifold theory Mathlib has only partially.",
    ref: "Hall, Lie Groups Ch. 1-3", url: "https://en.wikipedia.org/wiki/Matrix_group",
    links: [
      { title: "Mathlib: LieGroup typeclass", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/Algebra/LieGroup.html", type: "mathlib" },
      { title: "Mathlib: UnitsOfNormedAlgebra (GL(n) instance)", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/Instances/UnitsOfNormedAlgebra.html", type: "mathlib" },
      { title: "Mathlib: UnitaryGroup", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/UnitaryGroup.html", type: "mathlib" },
      { title: "Wikipedia: Matrix group", url: "https://en.wikipedia.org/wiki/Matrix_group", type: "wiki" },
    ]
  },
  compact_simple: {
    desc: "Classification of compact simple Lie groups; constrains which gauge theories exist",
    relevance: "The Clay problem statement literally requires \u2018a compact simple non-abelian Lie group G\u2019 as gauge group. The classification (A\u2099, B\u2099, C\u2099, D\u2099, E\u2086, E\u2087, E\u2088, F\u2084, G\u2082) constrains which gauge theories exist and is needed to universally quantify the theorem.",
    diffRationale: "Mathlib4 has semisimple/simple Lie algebra definitions, Killing form, root systems, Cartan matrices, and Weyl groups. But the full Dynkin classification is not complete, and the bridge from compact simple Lie GROUPS to simple Lie ALGEBRAS (via the Lie group-algebra correspondence) is missing.",
    ref: "Knapp, Representation Theory", url: "https://en.wikipedia.org/wiki/Simple_Lie_group#Compact",
    links: [
      { title: "Mathlib: Semisimple Lie algebras", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Lie/Semisimple/Basic.html", type: "mathlib" },
      { title: "Mathlib: Killing form", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Lie/Killing.html", type: "mathlib" },
      { title: "Mathlib: Root systems and Cartan matrices", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/RootSystem/CartanMatrix.html", type: "mathlib" },
      { title: "Classification of compact simple Lie groups (Wikipedia)", url: "https://en.wikipedia.org/wiki/Simple_Lie_group#Compact", type: "wiki" },
    ]
  },
  principal_bundle: {
    desc: "Fiber bundle with structure group G acting freely on fibers; geometric home of gauge fields",
    relevance: "Principal G-bundles are the geometric stage on which gauge theory is performed. A gauge field (connection) lives on a principal bundle, curvature is the bundle\u2019s curvature 2-form, and gauge transformations are bundle automorphisms. Without principal bundles, the Yang-Mills action cannot be stated.",
    diffRationale: "Mathlib4 has topological/smooth fiber bundles and vector bundles, but NO principal bundle definition. The FiberBundle API uses type families E : B \u2192 Type* rather than projections P \u2192 M, making principal bundles non-trivial. Must define free right G-action, equivariant trivializations, and smooth structure \u2014 significant original work.",
    ref: "Nakahara, Ch. 9", url: "https://en.wikipedia.org/wiki/Principal_bundle",
    links: [
      { title: "Mathlib: FiberBundle.Basic", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/FiberBundle/Basic.html", type: "mathlib" },
      { title: "Mathlib: Smooth vector bundles", url: "https://github.com/leanprover-community/mathlib4/tree/master/Mathlib/Geometry/Manifold/VectorBundle", type: "mathlib" },
      { title: "Principal bundle (Wikipedia)", url: "https://en.wikipedia.org/wiki/Principal_bundle", type: "wiki" },
      { title: "nLab: Connection on a bundle", url: "https://ncatlab.org/nlab/show/connection+on+a+bundle", type: "wiki" },
    ]
  },
  connection: {
    desc: "Ehresmann connection: Lie-algebra-valued 1-form on the total space encoding parallel transport",
    relevance: "A connection on a principal G-bundle IS the gauge field. The gauge potential A\u03bc in Yang-Mills is the local representative of an Ehresmann connection. Without connections, there is no gauge field to write an action for.",
    diffRationale: "Requires combining partially-available pieces: Lie-algebra-valued differential forms (exterior algebra exists but not diff forms on manifolds), the adjoint representation Ad : G \u2192 Aut(\ud835\udd24), and fundamental vector fields. Mathlib4 recently added CovariantDerivative for vector bundles, but principal connections need the full Ehresmann machinery on the total space.",
    ref: "Nakahara, Ch. 10", url: "https://en.wikipedia.org/wiki/Connection_(principal_bundle)",
    links: [
      { title: "Mathlib: CovariantDerivative on vector bundles", url: "https://github.com/leanprover-community/mathlib4/tree/master/Mathlib/Geometry/Manifold/VectorBundle/CovariantDerivative", type: "mathlib" },
      { title: "Mathlib: Lie algebra of a Lie group", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/GroupLieAlgebra.html", type: "mathlib" },
      { title: "Connection (principal bundle) \u2014 Wikipedia", url: "https://en.wikipedia.org/wiki/Connection_(principal_bundle)", type: "wiki" },
      { title: "Kobayashi & Nomizu: Foundations of Diff. Geometry Vol. I, Ch. II", url: "https://onlinelibrary.wiley.com/doi/book/10.1002/9781119500438", type: "paper" },
    ]
  },
  curvature: {
    desc: "Curvature 2-form F = dA + A\u2227A; measures failure of parallel transport to commute",
    relevance: "The curvature F appears directly in the Yang-Mills action S[A] = (1/4g\u00b2) \u222b Tr(F\u2227\u22c6F) and in the field equations d_A \u22c6F = 0. It encodes all gauge-invariant physical information about the connection and is the non-abelian generalization of the electromagnetic field tensor.",
    diffRationale: "Given upstream connection definitions, curvature is derived via the structure equation. Medium difficulty reflects that computing F = dA + [A,A] requires exterior derivatives of Lie-algebra-valued forms and the Lie bracket \u2014 straightforward given upstream definitions but needing careful formalization of the wedge product for \ud835\udd24-valued forms.",
    ref: "Nakahara, Ch. 10.3", url: "https://en.wikipedia.org/wiki/Curvature_form",
    links: [
      { title: "Mathlib: ExteriorAlgebra.Basic", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorAlgebra/Basic.html", type: "mathlib" },
      { title: "Curvature form (Wikipedia)", url: "https://en.wikipedia.org/wiki/Curvature_form", type: "wiki" },
      { title: "nLab: Yang-Mills theory", url: "https://ncatlab.org/nlab/show/Yang-Mills+theory", type: "wiki" },
      { title: "Nakahara: Geometry, Topology and Physics, Ch. 10.3", url: "https://www.taylorfrancis.com/books/mono/10.1201/9781315275826/geometry-topology-physics-mikio-nakahara", type: "paper" },
    ]
  },
  hodge: {
    desc: "Hodge dual maps k-forms to (n-k)-forms using the metric; needed for Yang-Mills action",
    relevance: "The Hodge star is essential for the Yang-Mills action: S[A] = \u222b Tr(F\u2227\u22c6F). Without it, the Yang-Mills equations d_A \u22c6F = 0 cannot be formulated. It encodes the Riemannian metric of spacetime into the differential form language.",
    diffRationale: "Mathlib4 has exterior algebras with wedge products and grading, inner product spaces, and Riemannian manifolds, but NO Hodge star operator. The definition is straightforward (use the metric to identify k-forms with (n-k)-forms via the volume form), but requires connecting exterior powers with the fiber metric \u2014 bridging algebraic and geometric sides currently separate in Mathlib.",
    ref: "Nakahara, Ch. 7.9", url: "https://en.wikipedia.org/wiki/Hodge_star_operator",
    links: [
      { title: "Mathlib: ExteriorAlgebra.Basic", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorAlgebra/Basic.html", type: "mathlib" },
      { title: "Mathlib: Riemannian vector bundles", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/VectorBundle/Riemannian.html", type: "mathlib" },
      { title: "Hodge star operator (Wikipedia)", url: "https://en.wikipedia.org/wiki/Hodge_star_operator", type: "wiki" },
      { title: "Mathlib: ExteriorPower.Pairing", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/ExteriorPower/Pairing.html", type: "mathlib" },
    ]
  },
  ym_action: {
    desc: "S[A] = (1/4g\u00b2) \u222b Tr(F\u2227\u22c6F); the classical Yang-Mills functional",
    relevance: "THE defining functional of Yang-Mills theory. Classical field equations arise as its Euler-Lagrange equations, and the quantum theory (whose existence is the Millennium Problem) is formally defined by the path integral over this action. Every downstream component derives from this functional.",
    diffRationale: "Sits at the confluence of multiple missing Mathlib components: curvature F requires connections on principal bundles (absent), Hodge star (absent), integration of bundle-valued forms on manifolds (requires combining measure theory with manifold theory), and the Killing form trace. Each dependency is individually substantial.",
    ref: "Jaffe & Witten (2000)", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/",
    links: [
      { title: "nLab: Yang-Mills theory (action functional)", url: "https://ncatlab.org/nlab/show/Yang-Mills+theory", type: "wiki" },
      { title: "Jaffe & Witten: Quantum Yang-Mills Theory (Clay, PDF)", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf", type: "paper" },
      { title: "Donaldson & Kronheimer: Geometry of 4-Manifolds, Ch. 2", url: "https://global.oup.com/academic/product/the-geometry-of-4-manifolds-9780198502692", type: "paper" },
      { title: "Yang-Mills theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory", type: "wiki" },
    ]
  },
  ym_equations: {
    desc: "Euler-Lagrange equations d_A \u22c6F = 0 plus Bianchi identity d_A F = 0",
    relevance: "The Yang-Mills equations are the equations of motion for gauge fields. Classical solutions (instantons, monopoles, flat connections) are the starting point for the quantum theory. They encode gauge covariance and are the non-abelian generalization of Maxwell\u2019s equations.",
    diffRationale: "Medium because once the Yang-Mills action is defined, the equations are its Euler-Lagrange equations. The covariant exterior derivative d_A on ad(P)-valued forms is a standard construction. The Bianchi identity d_A F = 0 follows from d\u00b2 = 0 and the Jacobi identity. Main work is defining d_A properly.",
    ref: "Donaldson & Kronheimer, Ch. 2", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_equations",
    links: [
      { title: "Yang-Mills equations (Wikipedia)", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_equations", type: "wiki" },
      { title: "nLab: Yang-Mills theory (equations of motion)", url: "https://ncatlab.org/nlab/show/Yang-Mills+theory", type: "wiki" },
      { title: "Yang-Mills existence and mass gap (Wikipedia)", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap", type: "wiki" },
    ]
  },
  lagrangian: {
    desc: "Action principle and Euler-Lagrange equations from calculus of variations",
    relevance: "The Yang-Mills action IS a Lagrangian: the field equations are its Euler-Lagrange equations. Lagrangian mechanics provides the variational framework turning the action functional into field equations, and Noether\u2019s theorem (which depends on this formalism) gives conserved currents from gauge symmetry.",
    diffRationale: "Hard because formalizing calculus of variations requires functional derivatives (Fr\u00e9chet derivatives on infinite-dimensional function spaces). Mathlib4 has Fr\u00e9chet derivatives on normed spaces but not variational calculus. PhysLean has begun work (EulerLagrange.lean) but the field-theoretic (infinite-dimensional) case is not covered.",
    ref: "Arnold, Mathematical Methods of Classical Mechanics", url: "https://en.wikipedia.org/wiki/Lagrangian_mechanics",
    links: [
      { title: "PhysLean: Euler-Lagrange equations", url: "https://github.com/HEPLean/PhysLean/tree/master/PhysLean/ClassicalMechanics", type: "lean" },
      { title: "PhysLean: Variational calculus", url: "https://github.com/HEPLean/PhysLean/tree/master/PhysLean/Mathematics/VariationalCalculus", type: "lean" },
      { title: "Mathlib: Fr\u00e9chet derivative", url: "https://github.com/leanprover-community/mathlib4/tree/master/Mathlib/Analysis/Calculus/FDeriv", type: "mathlib" },
      { title: "Lagrangian mechanics (Wikipedia)", url: "https://en.wikipedia.org/wiki/Lagrangian_mechanics", type: "wiki" },
    ]
  },
  noether: {
    desc: "Every continuous symmetry yields a conserved quantity; energy, momentum, charge",
    relevance: "Gauge invariance of the Yang-Mills action implies conservation of the non-abelian charge current. In the quantum theory, this becomes the Ward-Takahashi identities constraining correlation functions. Translation invariance gives energy-momentum conservation essential for defining the mass gap spectrally.",
    diffRationale: "Medium because the particle mechanics version is a straightforward application of Euler-Lagrange plus chain rule. The hard field-theoretic version (jet bundles, gauge symmetries) can be deferred. Given PhysLean\u2019s EulerLagrange.lean, the particle version should be achievable.",
    ref: "Noether (1918)", url: "https://en.wikipedia.org/wiki/Noether%27s_theorem",
    links: [
      { title: "PhysLean: Classical mechanics Lagrangian module", url: "https://github.com/HEPLean/PhysLean/tree/master/PhysLean/ClassicalMechanics/Lagrangian", type: "lean" },
      { title: "nLab: Noether\u2019s theorem (jet bundle formulation)", url: "https://ncatlab.org/nlab/show/Noether%27s+theorem", type: "wiki" },
      { title: "Noether\u2019s theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Noether%27s_theorem", type: "wiki" },
      { title: "HEPLean/PhysLean (arXiv:2405.08863)", url: "https://arxiv.org/abs/2405.08863", type: "paper" },
    ]
  },
  wightman: {
    desc: "7 axioms defining a relativistic QFT: Hilbert space, Poincar\u00e9 covariance, locality, spectrum condition, vacuum, completeness, temperedness",
    relevance: "The Wightman axioms are the formal mathematical definition of a relativistic QFT. The Clay Millennium Problem literally asks for a Wightman theory (or equivalent OS theory) for Yang-Mills \u2014 they are the target language in which the mass gap theorem must be stated.",
    diffRationale: "Requires operator-valued tempered distributions (not in Mathlib), the Poincar\u00e9 group acting unitarily with positive-energy spectral condition, and a domain for field operator products \u2014 each a substantial gap requiring unbounded operator theory, distribution theory, and Lie group representations.",
    ref: "Streater & Wightman (1964)", url: "https://en.wikipedia.org/wiki/Wightman_axioms",
    links: [
      { title: "Wightman axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wightman_axioms", type: "wiki" },
      { title: "Wightman axioms (nLab)", url: "https://ncatlab.org/nlab/show/Wightman+axioms", type: "wiki" },
      { title: "Jaffe & Witten: Quantum Yang-Mills Theory (Clay, PDF)", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf", type: "paper" },
      { title: "LeanMillenniumPrizeProblems (Lean4)", url: "https://github.com/lean-dojo/LeanMillenniumPrizeProblems", type: "lean" },
      { title: "Wightman QFT (Scholarpedia)", url: "http://www.scholarpedia.org/article/Wightman_quantum_field_theory", type: "wiki" },
    ]
  },
  mass_gap_def: {
    desc: "Spectral gap \u0394 > 0 of the Hamiltonian: spectrum is {0} \u222a [\u0394, \u221e)",
    relevance: "The mass gap is the central quantity of the Millennium Problem \u2014 the statement asks to prove the Hamiltonian\u2019s spectrum has the form {0} \u222a [\u0394, \u221e) with \u0394 > 0. Without a rigorous spectral definition, the theorem statement itself cannot be expressed.",
    diffRationale: "For bounded self-adjoint operators, Mathlib already has spectrum and spectral theory. Medium difficulty arises from needing to extend to unbounded operators via projection-valued measures \u2014 the definitions are straightforward once spectral measure machinery exists, but that machinery is the bottleneck.",
    ref: "Jaffe & Witten (2000), p.3", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/",
    links: [
      { title: "Mass gap (Wikipedia)", url: "https://en.wikipedia.org/wiki/Mass_gap", type: "wiki" },
      { title: "Yang-Mills mass gap (nLab)", url: "https://ncatlab.org/nlab/show/mass+gap", type: "wiki" },
      { title: "Mathlib: InnerProductSpace.Spectrum", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html", type: "mathlib" },
      { title: "Yang-Mills existence and mass gap (Wikipedia)", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap", type: "wiki" },
    ]
  },
  os_axioms: {
    desc: "Euclidean axioms equivalent to Wightman via Wick rotation; often easier to verify",
    relevance: "The OS axioms provide the Euclidean formulation of QFT, the natural setting for lattice gauge theory and constructive methods. All practical approaches to the mass gap (Balaban\u2019s program, lattice Monte Carlo) work in Euclidean space and must satisfy OS axioms to guarantee a valid Minkowski QFT via reconstruction.",
    diffRationale: "Requires formalizing Schwinger functions as distributions on (\u211d\u1d48)\u207f with analyticity, symmetry, clustering, and reflection positivity properties. Reflection positivity is particularly subtle \u2014 it involves a quadratic form via time-reflection that must be shown positive, connecting to measure theory on distributional spaces not available in Mathlib.",
    ref: "Osterwalder & Schrader (1973, 1975)", url: "https://en.wikipedia.org/wiki/Schwinger_function",
    links: [
      { title: "Schwinger function / OS axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Schwinger_function", type: "wiki" },
      { title: "OS theorem (nLab)", url: "https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem", type: "wiki" },
      { title: "Jaffe: Constructive QFT (arXiv:1203.3991)", url: "https://arxiv.org/abs/1203.3991", type: "paper" },
      { title: "Jaffe: Constructive Quantum Field Theory", url: "https://www.arthurjaffe.com/Assets/pdf/CQFT.pdf", type: "paper" },
    ]
  },
  os_recon: {
    desc: "Reconstruct Minkowski QFT from Euclidean correlators satisfying OS axioms",
    relevance: "The reconstruction theorem is the bridge from Euclidean to Minkowski physics \u2014 the mechanism by which lattice gauge theory results can yield a genuine relativistic QFT. Without it, lattice mass gap results cannot produce the Millennium Problem\u2019s conclusion.",
    diffRationale: "Involves analytic continuation from Euclidean to Minkowski (Wick rotation t \u2192 -it), requiring that Schwinger functions satisfying OS0-OS4 plus a growth condition analytically continue to Wightman distributions. The original OS proof had a gap requiring the extra condition E0\u2019. Formalizing this delicate interplay of distribution theory and analytic continuation is a multi-month effort.",
    ref: "Osterwalder & Schrader (1975)", url: "https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem",
    links: [
      { title: "OS theorem (nLab)", url: "https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem", type: "wiki" },
      { title: "Hamiltonian Renormalisation from OS Reconstruction (arXiv:1711.05685)", url: "https://arxiv.org/abs/1711.05685", type: "paper" },
      { title: "Glimm & Jaffe: Quantum Physics (Functional Integral)", url: "https://books.google.com/books/about/Quantum_Physics.html?id=VSjjBwAAQBAJ", type: "paper" },
      { title: "Summers: Perspective on Constructive QFT (arXiv:1203.3991)", url: "https://arxiv.org/pdf/1203.3991", type: "paper" },
    ]
  },
  free_field: {
    desc: "Free massive scalar: first complete Wightman theory. Proves the axioms are satisfiable",
    relevance: "The simplest non-trivial Wightman theory and essential test case \u2014 if our formalization cannot construct the free field and prove it satisfies the axioms, the framework is broken. It provides the mass gap = m example and the Fock space structure that interacting theories perturb around.",
    diffRationale: "Construction requires the symmetric Fock space over the mass-shell Hilbert space L\u00b2(H_m), creation/annihilation operators as unbounded operators, smearing with test functions for OVDs, and verifying all 7 Wightman axioms. Each step touches analysis infrastructure (Sobolev spaces, distributional kernels, oscillatory integrals) that Mathlib lacks.",
    ref: "Reed & Simon Vol. II, Ch. X.7", url: "https://en.wikipedia.org/wiki/Free_field",
    links: [
      { title: "Wightman axioms \u2014 free field (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wightman_axioms", type: "wiki" },
      { title: "QFT Wightman axioms (Oxford lecture notes)", url: "https://users.ox.ac.uk/~mert2060/GeomQuant/Wightman-Axioms.pdf", type: "paper" },
      { title: "Ford: Quantum Field Theory I \u2014 Free Fields", url: "https://nicf.net/articles/qft-free-fields/", type: "wiki" },
      { title: "Fock space (Encyclopedia of Mathematics)", url: "https://encyclopediaofmath.org/wiki/Fock_space", type: "wiki" },
    ]
  },
  fock: {
    desc: "Symmetric/antisymmetric tensor algebra over single-particle Hilbert space",
    relevance: "Fock space is the Hilbert space of multi-particle quantum states and natural habitat for free quantum fields. The vacuum, particle number operator, creation/annihilation operators, and free-field Hamiltonian all live here. It is the starting point for perturbative and constructive approaches to interacting QFT.",
    diffRationale: "Building bosonic Fock space F(H) = \u2102 \u2295 H \u2295 Sym\u00b2(H) \u2295 ... requires completed symmetric tensor products of Hilbert spaces and direct sum completion. Mathlib has tensor products and exterior algebras but NOT symmetric tensor products of Hilbert spaces with their inner product, nor infinite direct sums with Fock inner product. Creation/annihilation operators are unbounded, adding another dependency.",
    ref: "Reed & Simon Vol. II, Ch. X.7", url: "https://en.wikipedia.org/wiki/Fock_space",
    links: [
      { title: "Fock space (Wikipedia)", url: "https://en.wikipedia.org/wiki/Fock_space", type: "wiki" },
      { title: "Fock space (Encyclopedia of Mathematics)", url: "https://encyclopediaofmath.org/wiki/Fock_space", type: "wiki" },
      { title: "Mathlib overview: Algebra (tensor products, exterior algebra)", url: "https://leanprover-community.github.io/mathlib-overview.html", type: "mathlib" },
      { title: "Fock Space: A Model of Linear Exponential Types (Blute et al.)", url: "https://www.math.mcgill.ca/rags/fock/fock.pdf", type: "paper" },
    ]
  },
  schrodinger: {
    desc: "i\u0127 \u2202\u03c8/\u2202t = H\u03c8; time evolution from Stone\u2019s theorem applied to the Hamiltonian",
    relevance: "Governs time evolution in QM and QFT. Via Stone\u2019s theorem, it establishes the correspondence between self-adjoint Hamiltonians and unitary time evolution \u2014 the mechanism making the mass gap (a spectral property of H) physically meaningful as the decay rate of correlations.",
    diffRationale: "The rigorous statement via Stone\u2019s theorem requires Mathlib\u2019s existing semigroup theory plus the spectral theorem for unbounded self-adjoint operators. The equation itself is a definition once Stone\u2019s theorem is available, but that theorem is the substantial prerequisite.",
    ref: "Reed & Simon Vol. II, Ch. X", url: "https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation",
    links: [
      { title: "Stone\u2019s theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups", type: "wiki" },
      { title: "Stone\u2019s theorem lecture notes (OU)", url: "https://math.ou.edu/~cremling/teaching/lecturenotes/fa-new/ln13.pdf", type: "paper" },
      { title: "Mathlib: InnerProductSpace.LinearPMap", url: "https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html", type: "mathlib" },
    ]
  },
  epstein_glaser: {
    desc: "Causal perturbation theory: renormalization as extension of distributions, no cutoffs needed",
    relevance: "Provides a mathematically rigorous framework for renormalization avoiding ill-defined manipulations. For Yang-Mills, it offers a rigorous perturbative expansion respecting causality and Lorentz covariance \u2014 essential for connecting the perturbative regime (asymptotic freedom) to the non-perturbative mass gap.",
    diffRationale: "Core construction requires extending distributions defined away from diagonals to all of spacetime \u2014 a subtle problem involving H\u00f6rmander\u2019s scaling degree and causal factorization. Demands tempered distributions on \u211d\u207f (not in Mathlib), wavefront set analysis, and the inductive Bogoliubov-Epstein-Glaser construction, each a research-level formalization project.",
    ref: "Epstein & Glaser (1973)", url: "https://en.wikipedia.org/wiki/Causal_perturbation_theory",
    links: [
      { title: "Causal perturbation theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Causal_perturbation_theory", type: "wiki" },
      { title: "Causal perturbation theory (nLab)", url: "https://ncatlab.org/nlab/show/causal+perturbation+theory", type: "wiki" },
      { title: "Multiplicative Renormalization in CPT (arXiv:2512.09918)", url: "https://arxiv.org/abs/2512.09918", type: "paper" },
      { title: "Prange: Epstein-Glaser Renormalization (DESY thesis)", url: "https://www.physik.uni-hamburg.de/th2/ag-fredenhagen/dokumente/desy-thesis-00-047.pdf", type: "paper" },
    ]
  },
  lattice: {
    desc: "Regularize gauge theory on a discrete spacetime lattice; preserves gauge invariance exactly",
    relevance: "The primary regularization scheme for non-perturbative Yang-Mills. By discretizing spacetime with spacing a, it provides a well-defined finite-dimensional approximation where the functional integral becomes an ordinary integral over compact group variables. Starting point for Balaban\u2019s constructive program and the lattice-to-continuum mass gap strategy.",
    diffRationale: "Requires a lattice structure (\u2124\u1d48) with link variables in compact Lie group G, parallel transport via path-ordered products, gauge transformations at vertices, and Wilson loops. Lean4/Mathlib has compact groups and finite products but lacks the combinatorial lattice infrastructure and partition function formulation.",
    ref: "Wilson (1974)", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory",
    links: [
      { title: "Lattice gauge theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory", type: "wiki" },
      { title: "Lattice gauge theories (Scholarpedia)", url: "http://www.scholarpedia.org/article/Lattice_gauge_theories", type: "wiki" },
      { title: "Tong: Lattice Gauge Theory (Cambridge lectures)", url: "https://www.damtp.cam.ac.uk/user/tong/gaugetheory/4lattice.pdf", type: "paper" },
      { title: "Wilson: Origins of Lattice Gauge Theory (arXiv:hep-lat/0412043)", url: "https://arxiv.org/abs/hep-lat/0412043", type: "paper" },
    ]
  },
  wilson: {
    desc: "Wilson\u2019s lattice action using path-ordered exponentials around plaquettes",
    relevance: "The standard lattice discretization of Yang-Mills: S_W = \u03b2 \u2211 (1 - (1/N) Re Tr U_p). Converges to the continuum Yang-Mills action as a \u2192 0. Its properties (gauge invariance, positive definiteness, correct classical limit) are prerequisites for the lattice mass gap program.",
    diffRationale: "A finite sum of traces of products of group elements, computationally well-defined. Mathlib has matrix groups, traces, and finite sums. Medium difficulty from proving the correct classical limit (expanding U = exp(iaA) and matching the continuum F\u00b2 term) and gauge invariance under vertex transformations.",
    ref: "Wilson (1974), Phys. Rev. D 10", url: "https://en.wikipedia.org/wiki/Wilson_action",
    links: [
      { title: "Wilson action (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wilson_action", type: "wiki" },
      { title: "Wilson loop (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wilson_loop", type: "wiki" },
      { title: "Tong: Lattice Gauge Theory (Wilson action derivation)", url: "https://www.damtp.cam.ac.uk/user/tong/gaugetheory/4lattice.pdf", type: "paper" },
      { title: "Kogut: Lattice Gauge Theory and Spin Systems (Rev. Mod. Phys.)", url: "https://scalettar.physics.ucdavis.edu/p219a/RevModPhys.51.659.pdf", type: "paper" },
    ]
  },
  transfer: {
    desc: "Transfer matrix connects Euclidean lattice to Hamiltonian formulation",
    relevance: "Connects the Euclidean lattice partition function to the Hamiltonian via Z = Tr(T\u207f), with eigenvalues exp(-E_n). The mass gap on the lattice equals -log(\u03bb\u2081/\u03bb\u2080) where \u03bb\u2080, \u03bb\u2081 are the two largest eigenvalues. This is how Euclidean lattice data yields spectral (Hamiltonian) information \u2014 the crucial bridge in the lattice strategy.",
    diffRationale: "Constructing the transfer matrix requires defining the Hilbert space of states on a spatial lattice slice (L\u00b2 of gauge configurations on links), decomposing the Wilson action into spatial/temporal plaquettes, and proving T is a positive self-adjoint trace-class operator. Gauge invariance constraints (Gauss\u2019s law) complicate the Hilbert space structure.",
    ref: "Kogut & Susskind (1975)", url: "https://en.wikipedia.org/wiki/Transfer-matrix_method",
    links: [
      { title: "Tong: Lattice Gauge Theory (transfer matrix)", url: "https://www.damtp.cam.ac.uk/user/tong/gaugetheory/4lattice.pdf", type: "paper" },
      { title: "Kogut: Lattice Gauge Theory (Rev. Mod. Phys. 51, 659)", url: "https://scalettar.physics.ucdavis.edu/p219a/RevModPhys.51.659.pdf", type: "paper" },
      { title: "Transfer-matrix method (Wikipedia)", url: "https://en.wikipedia.org/wiki/Transfer-matrix_method", type: "wiki" },
      { title: "Spectral calculations with MPS for SU(2) lattice gauge (Phys. Rev. X)", url: "https://journals.aps.org/prx/abstract/10.1103/PhysRevX.7.041046", type: "paper" },
    ]
  },
  lattice_gap: {
    desc: "Mass gap on finite lattice: spectral gap of the transfer matrix",
    relevance: "Proving a spectral gap for the transfer matrix on a finite lattice is a concrete, well-posed stepping stone. On a finite lattice with coupling g, the transfer matrix has discrete spectrum and the gap can be bounded below using cluster expansions. This must be established before the much harder continuum limit.",
    diffRationale: "Requires cluster expansion methods (Glimm-Jaffe-Spencer) or Balaban\u2019s renormalization group to control the gap uniformly in lattice volume. Even on a finite lattice, the Hilbert space is infinite-dimensional (L\u00b2 of gauge fields), so the gap is not automatic. Formalizing cluster expansions \u2014 combinatorial estimates on polymer activities \u2014 is substantial.",
    ref: "Balaban (1984-1989) series", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory",
    links: [
      { title: "Chatterjee: Mass gap implies quark confinement (WHCGP)", url: "https://web.math.ucsb.edu/~drm/WHCGP/beam-confinement-3-WHCGP-trans.pdf", type: "paper" },
      { title: "Douglas: Status of Yang-Mills Millennium Problem (Clay)", url: "https://www.claymath.org/library/annual_report/douglas_quantum_yang_mills.pdf", type: "paper" },
      { title: "Existence and Mass Gap in QYM Theory (MDPI survey)", url: "https://www.mdpi.com/2813-9542/2/1/2", type: "paper" },
      { title: "Quantum computation of mass gap (arXiv:2512.21282)", url: "https://arxiv.org/html/2512.21282", type: "paper" },
    ]
  },
  continuum: {
    desc: "Taking lattice spacing a \u2192 0 while preserving the mass gap; requires asymptotic freedom",
    relevance: "THE core technical challenge of the lattice strategy. Asymptotic freedom tells us g(a) \u2192 0 as a \u2192 0, and the question is whether \u0394(a) converges to \u0394 > 0. This is what Balaban\u2019s 10-paper series (1984-1989) partially established for 3D. Extending to 4D is essentially the Millennium Problem.",
    diffRationale: "One of the hardest formalizations in the project. Requires Balaban\u2019s multi-scale renormalization group: block-spin transformations, background field expansions, cluster expansions at each scale, and uniform bounds on effective actions. The mathematical content spans ~500 pages of dense analysis. In Lean4, this means formalizing the entire RG framework plus detailed Gaussian integral estimates.",
    ref: "Balaban (1989)", url: "https://en.wikipedia.org/wiki/Continuum_limit",
    links: [
      { title: "Balaban: RG approach to lattice gauge theories (Comm. Math. Phys. 1984)", url: "https://link.springer.com/article/10.1007/BF01215223", type: "paper" },
      { title: "Balaban: UV stability of 3D lattice gauge theories", url: "https://link.springer.com/article/10.1007/BF01229380", type: "paper" },
      { title: "Dimock: The RG According to Balaban, I (Rev. Math. Phys.)", url: "https://www.worldscientific.com/doi/10.1142/S0129055X13300100", type: "paper" },
      { title: "Lattice gauge theories (Scholarpedia, continuum limit)", url: "http://www.scholarpedia.org/article/Lattice_gauge_theories", type: "wiki" },
    ]
  },
  ym_mass_gap: {
    desc: "Clay Millennium Problem: prove existence of a QYM theory with mass gap \u0394 > 0 for any compact simple G",
    relevance: "This IS the target theorem \u2014 the Clay Millennium Prize Problem ($1,000,000). For any compact simple gauge group G, prove that quantum Yang-Mills theory on \u211d\u2074 exists as a non-trivial Wightman QFT with Hamiltonian spectral gap \u0394 > 0. Everything in PhysProof exists to formalize this statement and provide scaffolding toward its resolution.",
    diffRationale: "An open Millennium Prize Problem \u2014 unsolved in 25+ years since Jaffe-Witten\u2019s formulation. The difficulty is not merely formalization but the underlying mathematics. Even stating it precisely in Lean4 requires the full stack (Wightman axioms, gauge theory, spectral theory). Proving it would require completing Balaban\u2019s program in 4D or an entirely new approach. The \u2018millennium\u2019 rating reflects this is beyond current mathematical knowledge.",
    ref: "Jaffe & Witten (2000)", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/",
    links: [
      { title: "Clay Mathematics Institute: Yang-Mills problem", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/", type: "wiki" },
      { title: "Jaffe & Witten: Quantum Yang-Mills Theory (official statement, PDF)", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf", type: "paper" },
      { title: "Yang-Mills existence and mass gap (Wikipedia)", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap", type: "wiki" },
      { title: "LeanMillenniumPrizeProblems (Lean4 formalization)", url: "https://github.com/lean-dojo/LeanMillenniumPrizeProblems", type: "lean" },
      { title: "PhysLean: Digitalising physics in Lean 4", url: "https://github.com/HEPLean/PhysLean", type: "lean" },
      { title: "Tooby-Smith: Interactive Theorem Provers in Physics (Adv. Sci. 2025)", url: "https://advanced.onlinelibrary.wiley.com/doi/10.1002/advs.202517294", type: "paper" },
    ]
  },
  leandojo_audit: {
    desc: "Side-by-side comparison of PhysProof vs LeanDojo's LeanMillenniumPrizeProblems formalization",
    relevance: "Identifies 7 Clay completeness gaps by comparing our formalization against lean-dojo's sorry-free parameterized Yang-Mills statement. Drives Phase 5 gap-closure work.",
    diffRationale: "Already complete. Ported LeanDojo's Mathlib v4.26 code to v4.29.0-rc6 and documented structural differences.",
    ref: "LeanDojo (2025)", url: "https://github.com/lean-dojo/LeanMillenniumPrizeProblems",
    links: [
      { title: "LeanMillenniumPrizeProblems (GitHub)", url: "https://github.com/lean-dojo/LeanMillenniumPrizeProblems", type: "lean" },
      { title: "LeanDojo: Theorem Proving with Retrieval-Augmented Language Models", url: "https://leandojo.org/", type: "paper" },
    ]
  },
  clustering: {
    desc: "Correlation decay |⟨Ω, O(x)O(y)Ω⟩| ≤ e^{-C|x-y|} controlled by mass gap (Clay §4)",
    relevance: "Clay explicitly requires clustering as a consequence of the mass gap. LeanDojo formalizes it; PhysProof does not yet have it.",
    diffRationale: "Medium. Requires spectral measure infrastructure and exponential decay estimates.",
    ref: "Jaffe & Witten §4", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
    links: []
  },
  stress_tensor: {
    desc: "Symmetric conserved T_μν with H = ∫ T₀₀ d³x (Clay requirement)",
    relevance: "Clay requires the stress-energy tensor connecting the Hamiltonian to local energy density. PhysProof has energyMomentumOp but not T_μν.",
    diffRationale: "Medium. Needs distributional conservation law and connection to Hamiltonian.",
    ref: "Jaffe & Witten §4", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
    links: []
  },
  local_op_assign: {
    desc: "Injective map from gauge-invariant polynomials in F_μν to quantum operators (Clay §4)",
    relevance: "Connects classical gauge theory (Phase 2) to quantum theory (Phase 3). Clay requires this correspondence explicitly.",
    diffRationale: "Hard. Requires both gauge theory infrastructure and operator-valued distributions.",
    ref: "Jaffe & Witten §4", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
    links: []
  },
  short_distance: {
    desc: "Quantum correlators match perturbative predictions at small scales (Clay §4)",
    relevance: "Asymptotic freedom means the theory is perturbatively accessible at short distances. Clay requires this agreement.",
    diffRationale: "Medium. Requires perturbative QFT infrastructure not yet built.",
    ref: "Jaffe & Witten §4", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
    links: []
  },
  ope: {
    desc: "Operator product expansion with finite-support coefficients",
    relevance: "Standard QFT structure. LeanDojo includes it; less central to Clay statement but good completeness.",
    diffRationale: "Medium. Can defer — not required for the core mass gap statement.",
    ref: "Wilson (1969)", url: "https://en.wikipedia.org/wiki/Operator_product_expansion",
    links: []
  },
  finite_mass: {
    desc: "The supremum of mass gaps is finite: sSup {Δ | hasMassGap Δ} < ∞",
    relevance: "Ensures the mass gap is a finite physical mass, not an artifact. LeanDojo includes this; PhysProof does not.",
    diffRationale: "Easy once spectral infrastructure exists. Follows from spectral measure properties.",
    ref: "Jaffe & Witten §4", url: "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
    links: []
  },
  pvm_bridge: {
    desc: "Bridge between Mathlib's CFC and projection-valued measures for the unbounded spectral theorem",
    relevance: "Mathlib has CFC (Continuous Functional Calculus) for C*-algebras but NOT projection-valued measures. This phase builds PVMs directly and shows CFC-compatible bounded operators admit a PVM, creating the base case for the unbounded spectral theorem via bounded transform.",
    diffRationale: "500\u20131500 lines estimated. Must build PVM infrastructure from scratch (no Mathlib support), then connect to CFC. PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help but is not merged.",
    ref: "Reed & Simon Vol. I, Ch. VII", url: "https://en.wikipedia.org/wiki/Projection-valued_measure",
    links: [
      { title: "Mathlib PR #36520: Compact self-adjoint spectral theorem", url: "https://github.com/leanprover-community/mathlib4/pull/36520", type: "mathlib" },
      { title: "Projection-valued measure (Wikipedia)", url: "https://en.wikipedia.org/wiki/Projection-valued_measure", type: "wiki" },
      { title: "Borel functional calculus (Wikipedia)", url: "https://en.wikipedia.org/wiki/Borel_functional_calculus", type: "wiki" },
    ]
  },
  poincare: {
    desc: "The Poincar\u00e9 group: semidirect product of Lorentz group and spacetime translations",
    relevance: "The Wightman axioms require a strongly continuous unitary representation of the Poincar\u00e9 group. Without formalizing this symmetry group, the axioms cannot even be stated. The spectral condition (positive energy) is defined via the translation subgroup's spectrum.",
    diffRationale: "Mathlib has Lorentz group basics via PhysLean. Need: semidirect product structure, covering group (SL(2,\u2102) \u22c9 \u211d\u2074), strongly continuous unitary representations, and the spectral condition on the translation generators.",
    ref: "Streater & Wightman Ch. 1", url: "https://en.wikipedia.org/wiki/Poincar%C3%A9_group",
    links: [
      { title: "Poincar\u00e9 group (Wikipedia)", url: "https://en.wikipedia.org/wiki/Poincar%C3%A9_group", type: "wiki" },
      { title: "PhysLean: Lorentz group formalization", url: "https://physlean.com/", type: "lean" },
      { title: "Wightman axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Wightman_axioms", type: "wiki" },
    ]
  },
  phys_constants: {
    desc: "Fundamental physical constants (\u210f, c, G) as typed quantities with dimensional analysis",
    relevance: "The Yang-Mills action and mass gap definition use coupling constants and physical units. Type-safe constants prevent dimensional errors throughout the formalization.",
    diffRationale: "Straightforward once Units.lean is complete. Define constants with correct dimensions and verify basic relations.",
    ref: "NIST CODATA fundamental constants",
    links: [{ title: "NIST CODATA constants", url: "https://physics.nist.gov/cuu/Constants/", type: "wiki" }]
  },
  convention: {
    desc: "Metric signature conventions and index notation for relativistic physics",
    relevance: "Consistent sign conventions (-,+,+,+) vs (+,-,-,-) affect every formula in QFT. Formalizing the choice prevents sign errors.",
    diffRationale: "Simple definitions. The main challenge is ensuring downstream code uses the convention consistently.",
    ref: "Peskin & Schroeder conventions",
    links: [{ title: "Metric signature (Wikipedia)", url: "https://en.wikipedia.org/wiki/Metric_signature", type: "wiki" }]
  },
  semigroup: {
    desc: "Strongly continuous one-parameter semigroups and the Hille-Yosida generation theorem",
    relevance: "C\u2080-semigroups provide the mathematical framework for time evolution in dissipative quantum systems. The Hille-Yosida theorem characterizes which unbounded operators generate semigroups.",
    diffRationale: "Mathlib has no C\u2080-semigroup library. Must build: strong continuity, infinitesimal generators, resolvent estimates, and the full Hille-Yosida theorem.",
    ref: "Engel & Nagel: One-Parameter Semigroups",
    links: [
      { title: "C\u2080-semigroup (Wikipedia)", url: "https://en.wikipedia.org/wiki/C0-semigroup", type: "wiki" },
      { title: "Hille-Yosida theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Hille%E2%80%93Yosida_theorem", type: "wiki" },
    ]
  },
  representations: {
    desc: "Adjoint, fundamental, and tensor product representations of Lie groups",
    relevance: "Yang-Mills theory requires the adjoint representation for gauge fields and fundamental representations for matter fields. The structure constants and Killing form come from representation theory.",
    diffRationale: "Mathlib has abstract representation theory but not concrete matrix representations of SU(n)/SO(n). Must bridge abstract and concrete.",
    ref: "Hall: Lie Groups, Lie Algebras, Ch. 4",
    links: [
      { title: "Representation theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Representation_theory", type: "wiki" },
      { title: "Adjoint representation (Wikipedia)", url: "https://en.wikipedia.org/wiki/Adjoint_representation", type: "wiki" },
    ]
  },
  associated_bundle: {
    desc: "Associated bundle P \u00d7_G F construction for vector bundles from principal bundles",
    relevance: "Matter fields in Yang-Mills theory live in associated bundles. The construction P \u00d7_G V (where V is a representation of G) gives the vector bundle where fermion/boson fields take values.",
    diffRationale: "Requires careful handling of the quotient by the diagonal G-action. Mathlib has FiberBundle but not the associated bundle construction.",
    ref: "Husem\u00f6ller: Fibre Bundles, Ch. 4",
    links: [{ title: "Associated bundle (Wikipedia)", url: "https://en.wikipedia.org/wiki/Associated_bundle", type: "wiki" }]
  },
  gauge_transform: {
    desc: "Gauge group, gauge orbits, and gauge equivalence of connections",
    relevance: "Physical observables in Yang-Mills theory must be gauge-invariant. The gauge group acts on connections, and the Yang-Mills action is invariant under this action. The mass gap must be defined on gauge orbits.",
    diffRationale: "Requires proving the gauge group is an infinite-dimensional Lie group acting smoothly on connections. Domain management for the transformed operators is nontrivial.",
    ref: "Donaldson & Kronheimer: Geometry of 4-Manifolds",
    links: [{ title: "Gauge transformation (Wikipedia)", url: "https://en.wikipedia.org/wiki/Gauge_transformation", type: "wiki" }]
  },
  hamiltonian: {
    desc: "Hamiltonian mechanics via Legendre transform from Lagrangian formalism",
    relevance: "The Hamiltonian generates time evolution and its spectrum defines the mass gap. The Legendre transform connects the Lagrangian (action principle) to the Hamiltonian (energy operator).",
    diffRationale: "Moderate. Requires formalizing the Legendre transform and canonical Poisson brackets on cotangent bundles.",
    ref: "Arnold: Mathematical Methods of Classical Mechanics",
    links: [{ title: "Hamiltonian mechanics (Wikipedia)", url: "https://en.wikipedia.org/wiki/Hamiltonian_mechanics", type: "wiki" }]
  },
  maxwell: {
    desc: "Maxwell's equations as U(1) Yang-Mills theory \u2014 the abelian special case",
    relevance: "Electromagnetism is the simplest gauge theory (G = U(1)). It serves as a concrete test case: the free photon field is a Wightman QFT with mass gap = 0. Verifying Maxwell as a special case of Yang-Mills validates the general framework.",
    diffRationale: "Should follow directly from YangMillsClassical.lean by specializing G = U(1). The abelian case simplifies many formulas (F = dA, no A \u2227 A term).",
    ref: "Jackson: Classical Electrodynamics",
    links: [{ title: "Maxwell's equations (Wikipedia)", url: "https://en.wikipedia.org/wiki/Maxwell%27s_equations", type: "wiki" }]
  },
  hilbert_qm: {
    desc: "Hilbert space formulation of quantum mechanics: states, observables, Born rule",
    relevance: "The mathematical framework for all quantum physics. States are vectors in H, observables are self-adjoint operators, and measurement probabilities come from the Born rule |<\u03c6|\u03c8>|\u00b2.",
    diffRationale: "Mostly definitional work building on Mathlib's InnerProductSpace. The Born rule and measurement postulates need careful formalization.",
    ref: "von Neumann: Mathematical Foundations of QM",
    links: [{ title: "Mathematical formulation of QM (Wikipedia)", url: "https://en.wikipedia.org/wiki/Mathematical_formulation_of_quantum_mechanics", type: "wiki" }]
  },
  harmonic_osc: {
    desc: "Quantum harmonic oscillator with creation/annihilation operators and Fock space",
    relevance: "The harmonic oscillator is the building block of free quantum field theory. Creation/annihilation operators (a\u2020, a) and the number operator N = a\u2020a form the basis of second quantization.",
    diffRationale: "Requires proving the CCR algebra [a, a\u2020] = 1 and diagonalizing the Hamiltonian H = \u210f\u03c9(N + 1/2) on Fock space.",
    ref: "Sakurai: Modern Quantum Mechanics, Ch. 2",
    links: [{ title: "Quantum harmonic oscillator (Wikipedia)", url: "https://en.wikipedia.org/wiki/Quantum_harmonic_oscillator", type: "wiki" }]
  },
  haag_kastler: {
    desc: "Algebraic quantum field theory: local observables as C*-algebras on spacetime regions",
    relevance: "Alternative axiomatization of QFT complementing Wightman. Local algebras A(O) assigned to spacetime regions satisfy isotony, locality, and covariance. Provides operator-algebraic tools for proving structural theorems.",
    diffRationale: "Mathlib has C*-algebras and von Neumann algebras. Need to formalize: net of local algebras, Haag-Kastler axioms, and connection to Wightman framework.",
    ref: "Haag: Local Quantum Physics",
    links: [{ title: "Local quantum field theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Local_quantum_field_theory", type: "wiki" }]
  },
  mass_gap_lattice: {
    desc: "Lattice approach to proving the Yang-Mills mass gap via discrete approximation",
    relevance: "One of the main attack strategies: prove the mass gap on a finite lattice, then take the continuum limit. Wilson's lattice gauge theory provides a non-perturbative definition.",
    diffRationale: "Hard. Requires lattice gauge theory, transfer matrix methods, and controlled continuum limits. No existing formalization to build on.",
    ref: "Wilson (1974), Creutz: Quarks, Gluons and Lattices",
    links: [{ title: "Lattice gauge theory (Wikipedia)", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory", type: "wiki" }]
  },
  mass_gap_os: {
    desc: "Euclidean approach to the mass gap via Osterwalder-Schrader reconstruction",
    relevance: "Alternative strategy: construct the Euclidean (imaginary time) theory, verify OS axioms including reflection positivity, then reconstruct the Minkowski QFT via the OS reconstruction theorem.",
    diffRationale: "Hard. Requires Euclidean functional integrals, reflection positivity, and the full OS reconstruction theorem. More analytical than the lattice approach.",
    ref: "Glimm & Jaffe: Quantum Physics, Ch. 6-8",
    links: [{ title: "Osterwalder-Schrader axioms (Wikipedia)", url: "https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms", type: "wiki" }]
  },
  bf_syntax: {
    desc: "Brainfuck instruction set, machine state, small-step operational semantics, and a total recursive-descent parser with well-founded recursion",
    relevance: "Wheeler\u2019s \u201cIt from Bit\u201d thesis: every physical quantity derives from binary choices. BF is the minimal Turing-complete language operating on bytes \u2014 the computational substrate grounding the connection between computation and the mass gap.",
    diffRationale: "Medium. Defining the inductive types and step relation is straightforward. The parser requires well-founded recursion on list length. Step determinism proof is a mechanical case split.",
    ref: "M\u00fcller (1993), BF specification; Wheeler (1990), \u201cInformation, Physics, Quantum\u201d",
    links: [{ title: "Wheeler: It from Bit (1990)", url: "https://philpapers.org/rec/WHEIFB", type: "paper" }]
  },
  bf_interpreter: {
    desc: "Fuel-bounded BF interpreter with soundness proof: every interpreter step corresponds to a formal BFStep derivation",
    relevance: "Bridges the gap between executable computation and formal semantics. The soundness proof (fully sorry-free) ensures that #eval demonstrations are logically meaningful, not just empirically correct.",
    diffRationale: "Medium. The interpreter mirrors BFStep constructors. Soundness is a case split on instruction type. Run-agrees-with-step uses induction on fuel.",
    ref: "Standard interpreter correctness technique"
  },
  bf_gap_detector: {
    desc: "Concrete 95-character BF program that detects spectral gaps in finite spectra, with unary and bitmap encodings",
    relevance: "The \u201cbit\u201d in \u201cIt from Bit\u201d: a BF program that computes whether a finite spectrum has a mass gap. Verified on 4 test spectra via #eval. Uses 2/1 sentinel encoding for clean read-loop termination.",
    diffRationale: "Hard. Designing a correct BF program for gap detection requires creative algorithm design within severe constraints. The bitmap variant (sorry\u2019d) requires bit manipulation in BF.",
    ref: "Wheeler (1990); Clay Mathematics Institute, Yang-Mills problem"
  },
  bf_turing_complete: {
    desc: "Register machine model and (sorry\u2019d) compilation to BF, establishing BF as a universal model of computation",
    relevance: "Turing completeness means BF can simulate any computation \u2014 including, in principle, the full Yang-Mills mass gap calculation. The \u201cbit\u201d substrate is computationally universal.",
    diffRationale: "Hard. The register machine model is easy. The compilation and simulation theorem require detailed tape-region encoding proofs.",
    ref: "B\u00f6hm (1964); M\u00fcller (1993), BF Turing completeness"
  },
  bf_gap_correctness: {
    desc: "Sorry\u2019d theorems asserting the BF programs correctly compute hasGap: the formal connection between the executable BF code and the boolean specification",
    relevance: "The correctness theorems are the formal bridge between \u201cthe BF program outputs 1\u201d and \u201chasGap returns true.\u201d Without these, the BF program is just an empirical demo.",
    diffRationale: "Medium. Requires symbolic tracing of BF execution. The unary detector is a linear scan; the bitmap detector involves UInt8 bit operations.",
    ref: "Standard program verification technique"
  },
  bf_it_from_bit: {
    desc: "The philosophical capstone: FiniteSpectrumHasGap \u2194 hasGap (proved), and the meta-theorem connecting physics to BF computation (sorry\u2019d)",
    relevance: "Wheeler\u2019s thesis made literal: the \u201cit\u201d (spectral gap) emerges from \u201cbits\u201d (a BF computation). The type of the meta-theorem \u2014 checked by Lean\u2019s kernel, itself bit manipulation \u2014 IS the proof that physics can be reduced to computation.",
    diffRationale: "Medium. The hasGap_iff proof requires careful handling of the \u0394\u22652 edge case. The meta-theorem chains two sorry\u2019d correctness results.",
    ref: "Wheeler (1990), \u201cInformation, Physics, Quantum: The Search for Links\u201d",
    links: [{ title: "Wheeler: It from Bit (1990)", url: "https://philpapers.org/rec/WHEIFB", type: "paper" }, { title: "Clay: Yang-Mills Mass Gap", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/", type: "wiki" }]
  },
  bf_bridge: {
    desc: "Bridge connecting discrete FiniteSpectrumHasGap (from BF computation) to continuous HasMassGap (from spectral theory)",
    relevance: "The forward direction: a continuous mass gap implies the BF detector finds a gap. The reverse: if BF finds gaps in all finite approximations, the continuous spectrum has a gap. This is the formal \u201cIt \u2194 Bit\u201d at the level of spectral theory.",
    diffRationale: "Hard. The forward direction discretizes continuous spectral gaps. The reverse requires a limiting argument: finite point-mass approximations of spectral measures.",
    ref: "Reed & Simon, Methods of Modern Mathematical Physics, Vol. I",
    links: [{ title: "Spectral theorem (Wikipedia)", url: "https://en.wikipedia.org/wiki/Spectral_theorem", type: "wiki" }]
  },
  crystal_lattice: {
    desc: "Bravais lattice, reciprocal lattice, Brillouin zone, periodic potential",
    relevance: "Foundation for all solid-state physics -- periodic structures that produce band gaps",
    diffRationale: "3 sorrys (position, reciprocal, BrillouinZone). Definitions are standard but need careful Mathlib integration.",
    ref: "Ashcroft & Mermin, Solid State Physics, Ch. 4-5",
    links: [{ title: "PhysProof/Physics/CondensedMatter/CrystalLattice.lean", url: "#", type: "lean" }]
  },
  tight_binding: {
    desc: "Tight-binding Hamiltonian as Hermitian matrix, wraps to UnboundedOperator",
    relevance: "Simplest model producing band structure -- bounded operator on C^N with domain=top",
    diffRationale: "6 sorrys (sshModel, matrix_isHermitian, toCLM, toUnboundedOperator, isSelfAdjoint, spectrum_eq_eigenvalues). Key bridge from finite-dim to spectral framework.",
    ref: "Ashcroft & Mermin, Solid State Physics, Ch. 10",
    links: [{ title: "PhysProof/Physics/CondensedMatter/TightBinding.lean", url: "#", type: "lean" }]
  },
  bloch_theory: {
    desc: "Bloch waves, band structure E_n(k), direct and indirect band gaps",
    relevance: "Band structure is the k-space decomposition that reveals spectral gaps in crystals",
    diffRationale: "2 sorrys (BandStructure energy ordering is axiomatized, hasIndirectBandGap needs sup/inf). Clean mathematical definitions.",
    ref: "Ashcroft & Mermin, Solid State Physics, Ch. 8",
    links: [{ title: "PhysProof/Physics/CondensedMatter/BlochTheory.lean", url: "#", type: "lean" }]
  },
  band_gap: {
    desc: "HasBandGap := HasMassGap -- the definitional equality that unifies QCD and condensed matter",
    relevance: "MILESTONE: Band gap IS mass gap. Same predicate, different Hamiltonian. Connects transistors to Yang-Mills.",
    diffRationale: "3 sorrys (ssh_has_band_gap, silicon_has_band_gap). band_gap_it_from_bit compiles without sorry!",
    ref: "Ashcroft & Mermin Ch. 28; Su-Schrieffer-Heeger PRL 42 (1979)",
    links: [{ title: "PhysProof/Physics/CondensedMatter/BandGap.lean", url: "#", type: "lean" }]
  },
  corr_decay: {
    desc: "Spectral gap <-> exponential correlation decay (Hastings-Koma / Nachtergaele-Sims)",
    relevance: "Unifies lattice gauge theory (confinement) with condensed matter (insulation) via shared spectral infrastructure",
    diffRationale: "4 sorrys (IsGroundState, exponential clustering, converse, dichotomy). The clustering theorem is ~500 lines in full generality.",
    ref: "Nachtergaele & Sims, Commun. Math. Phys. 265 (2006)",
    links: [{ title: "PhysProof/Analysis/SpectralGap/CorrelationDecay.lean", url: "#", type: "lean" }]
  },
  gap_undecidability: {
    desc: "Spectral gap undecidability (Cubitt-Perez-Garcia-Wolf 2015)",
    relevance: "MILESTONE: The irony -- transistors exist because of a spectral gap, but computation cannot decide spectral gaps in general",
    diffRationale: "3 sorrys (hasSpectralGap defn, spectral_gap_undecidable, gap_detector_correct_but_not_universal). The original paper is 146 pages.",
    ref: "Cubitt, Perez-Garcia & Wolf, Nature 528, 207-211 (2015); arXiv:1502.04573",
    links: [{ title: "PhysProof/Targets/SpectralGapUndecidability.lean", url: "#", type: "lean" }]
  },
  spectral_hierarchy: {
    desc: "QCD mass gap -> hadrons -> crystals -> band gap -> transistors -> this proof",
    relevance: "Philosophical capstone: traces the chain from Yang-Mills to the computer verifying it, with HasMassGap at both ends",
    diffRationale: "2 sorrys (atoms_form_crystals, spectral_gap_hierarchy). confinement_implies_stable_hadrons and hierarchy_meets_undecidability have no sorry!",
    ref: "Original synthesis connecting QCD confinement to solid-state band gaps",
    links: [{ title: "PhysProof/Targets/SpectralGapHierarchy.lean", url: "#", type: "lean" }]
  },
};

// Build edges from blocks
var EDGES = [];
NODES.forEach(function(n) {
  (n.blocks || []).forEach(function(tid) {
    EDGES.push({ from: n.id, to: tid });
  });
});

// Critical path edge set for highlighting
var CRITICAL_PATH = ["unbounded_basic","adjoint","spectrum","pvm_bridge","spectral_measure","spectral_thm","stones_thm","ovd","wightman","ym_mass_gap"];
var CRITICAL_PATH_ITFROMBIT = ["bf_syntax","bf_interpreter","bf_gap_detector","bf_gap_correctness","bf_it_from_bit","bf_bridge","ym_mass_gap"];
var CRITICAL_EDGES = {};
for (var ci = 0; ci < CRITICAL_PATH.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH[ci] + '->' + CRITICAL_PATH[ci+1]] = true;
}
for (var ci = 0; ci < CRITICAL_PATH_ITFROMBIT.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH_ITFROMBIT[ci] + '->' + CRITICAL_PATH_ITFROMBIT[ci+1]] = true;
}
// Cross-path critical edge: spectral_measure feeds into bf_bridge
CRITICAL_EDGES["spectral_measure->bf_bridge"] = true;
var CRITICAL_NODES = {};
CRITICAL_PATH.forEach(function(id) { CRITICAL_NODES[id] = true; });
CRITICAL_PATH_ITFROMBIT.forEach(function(id) { CRITICAL_NODES[id] = true; });
var AUDIT_NODES = {};
NODES.forEach(function(n) { if (n.audit) AUDIT_NODES[n.id] = true; });

var DIFF_STARS = {
  millennium: "\\u2605\\u2605\\u2605\\u2605\\u2605",
  "very-hard": "\\u2605\\u2605\\u2605\\u2605",
  hard: "\\u2605\\u2605\\u2605",
  medium: "\\u2605\\u2605",
  easy: "\\u2605",
};

// ============================================================
// Markdown renderer (for CLAUDE.md modal and lessons)
// ============================================================

function renderMd(src) {
  var lines = (src||"").split("\\n"), out = [], inCode = false, inList = false, listTag = "";
  for (var i = 0; i < lines.length; i++) {
    var L = lines[i];
    if (L.match(/^\`\`\`/)) {
      if (inCode) { out.push("</code></pre>"); inCode = false; }
      else { if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<pre style="background:#1a1a1a;border:1px solid #333;border-radius:4px;padding:8px;overflow-x:auto;font-size:11px;line-height:1.5;margin:6px 0"><code>'); inCode = true; }
      continue;
    }
    if (inCode) { out.push(esc(L) + "\\n"); continue; }
    if (!L.trim()) { if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push("<br>"); continue; }
    var hm = L.match(/^(#{1,6})\\s+(.*)/);
    if (hm) {
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      var hl = hm[1].length, sz = [22,18,15,13,12,11][hl-1];
      out.push('<div style="font-size:'+sz+'px;font-weight:700;color:#eee;margin:12px 0 6px">' + inlineMd(hm[2]) + "</div>");
      continue;
    }
    if (L.match(/^\\s*[-*+]\\s/)) {
      if (!inList || listTag !== "ul") { if (inList) out.push("</" + listTag + ">"); out.push('<ul style="margin:4px 0 4px 16px;color:#bbb">'); inList = true; listTag = "ul"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*[-*+]\\s+/, "")) + "</li>");
      continue;
    }
    var olm = L.match(/^\\s*\\d+[.)]\\s/);
    if (olm) {
      if (!inList || listTag !== "ol") { if (inList) out.push("</" + listTag + ">"); out.push('<ol style="margin:4px 0 4px 16px;color:#bbb">'); inList = true; listTag = "ol"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*\\d+[.)]\\s+/, "")) + "</li>");
      continue;
    }
    if (L.match(/^>/)) {
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      out.push('<div style="border-left:3px solid #333;padding-left:10px;color:#999;margin:4px 0">' + inlineMd(L.replace(/^>+\\s?/, "")) + "</div>");
      continue;
    }
    if (L.match(/^[-*_]{3,}\\s*$/)) { if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<hr style="border:none;border-top:1px solid #333;margin:8px 0">'); continue; }
    if (inList) { out.push("</" + listTag + ">"); inList = false; }
    out.push('<div style="margin:4px 0;color:#bbb;line-height:1.6">' + inlineMd(L) + "</div>");
  }
  if (inCode) out.push("</code></pre>");
  if (inList) out.push("</" + listTag + ">");
  return out.join("");
}
function inlineMd(s) {
  s = esc(s);
  s = s.replace(/\`([^\`]+)\`/g, '<code style="background:#1a1a1a;padding:1px 4px;border-radius:3px;font-size:0.9em;color:#daa">$1</code>');
  s = s.replace(/\\*\\*([^*]+)\\*\\*/g, "<strong style=\\"color:#eee\\">$1</strong>");
  s = s.replace(/\\*([^*]+)\\*/g, "<em>$1</em>");
  s = s.replace(/\\[([^\\]]+)\\]\\(([^)]+)\\)/g, '<a href="$2" style="color:var(--amber);text-decoration:underline" target="_blank">$1</a>');
  // Make .lean file paths clickable — opens the file viewer modal
  // Build lookup from bare filename → full path using NODES data
  if (!inlineMd._fileMap) {
    inlineMd._fileMap = {};
    NODES.forEach(function(n) {
      if (n.file) {
        var basename = n.file.split('/').pop();
        inlineMd._fileMap[basename] = 'PhysProof/' + n.file;
      }
    });
  }
  var leanPathRe = new RegExp('((?:PhysProof)?' + '[A-Z][A-Za-z0-9]*(?:[/\\\\\\\\][A-Za-z0-9]+)*\\\\.lean)', 'g');
  s = s.replace(leanPathRe, function(m) {
    var p;
    if (m.indexOf('PhysProof') === 0) {
      p = m;
    } else if (m.indexOf('/') === -1 && inlineMd._fileMap[m]) {
      // Bare filename like "Semigroup.lean" — resolve via node lookup
      p = inlineMd._fileMap[m];
    } else {
      p = 'PhysProof/' + m;
    }
    return '<a href="#" onclick="openLeanFile(\\'' + p + '\\');return false" style="color:var(--amber);text-decoration:underline;cursor:pointer">' + m + '</a>';
  });
  return s;
}

function trunc(s, n) { return s.length > n ? s.slice(0, n-1) + "\\u2026" : s; }

// ============================================================
// Header & Stats rendering (static shell — rendered once, updated on data refresh)
// ============================================================

function renderHeader() {
  // Skip re-render while popups are visible to avoid nuking them mid-use
  if (logoTooltipVisible || alffaVideoPinned || stracheyVisible) return;
  var navLinks = [
    { href: '/', label: 'Graph', id: 'graph' },
    { href: '/live', label: 'Live', id: 'live' },
  ];
  var syncHtml = '';
  var isRecent = false;
  var bsColor = 'var(--green)';
  if (appData) {
    var syncTime = appData.lastSync || (appData.state && appData.state.synced_at);
    var activityTime = appData.lastActivity;
    var latestTime = syncTime;
    if (activityTime && (!syncTime || new Date(activityTime) > new Date(syncTime))) {
      latestTime = activityTime;
    }
    var buildStatus = (appData.state && appData.state.build_status) || 'unknown';
    if (latestTime) {
      bsColor = buildStatus === 'clean' ? 'var(--green)' : 'var(--red)';
      isRecent = (Date.now() - new Date(latestTime).getTime()) < 600000;
      syncHtml = 'Last activity ' + relTime(latestTime) + ' | build: ' + esc(buildStatus)
;
    } else {
      syncHtml = '&#9675; no sync yet';
    }
  } else {
    syncHtml = '&#9675; loading...';
  }

  var liveDot = isRecent
    ? '<span id="claude-spinner" style="font-size:13px;margin-right:2px;margin-left:-2px;vertical-align:middle" class="claude-spinner">\u00b7</span>'
    : '<span style="color:#555;font-size:10px;margin-right:2px;margin-left:-2px;vertical-align:middle">&bull;</span>';
  var navHtml = navLinks.map(function(n) {
    var label = n.label;
    if (n.id === 'live') label = liveDot + label;
    return '<a href="' + n.href + '" class="nav-link' + (n.id === currentView ? ' active' : '') + '" data-nav="' + n.id + '">' + label + '</a>';
  }).join('');

  document.getElementById('header').innerHTML =
    '<div class="pp-header">'
    + '<div style="display:flex;align-items:flex-start;gap:14px">'
    + '<div style="display:flex;flex-direction:column;align-items:center;margin-top:6px"><div class="logo-wrap" id="logo-wrap">${LOGO_SVG}<div class="logo-tooltip" id="logo-tooltip"><button class="tooltip-close" id="logo-tooltip-close">&times;</button>'
    + '<p><strong>1. The U-loop</strong> \u2014 The overall shape references John Archibald Wheeler\u2019s \u201Cparticipatory universe\u201D diagram: a U where the observer at one end looks back at the origin, creating a self-referential loop. Wheeler argued reality is a closed circuit between observer and observed. The loop is continuous but open at the top \u2014 it reaches <em>toward</em> closure without claiming completion, mirroring the subtitle\u2019s \u201Ctoward a tractable, constructive \u2018it from bit.\u2019\u201D</p>'
    + '<p><strong>Filled dot (left) = \u201CBit\u201D</strong> \u2014 Represents constructive proof, type theory, formal information. It\u2019s solid because proofs in constructive type theory are <em>witnesses</em> \u2014 complete computational objects you can run, not just existence claims. The line merges seamlessly into it: in a constructive foundation, the formal system is self-contained and self-justifying.</p>'
    + '<p><strong>Open dot (right) = \u201CIt\u201D</strong> \u2014 Represents physics, physical reality. It\u2019s hollow because reality is what the formalization reaches toward but doesn\u2019t claim to <em>be</em>. The line meets it from outside without penetrating the interior \u2014 foundational physics is the target, not the starting material. The openness also signals the empirical: physics always has room for the next observation to reshape the structure.</p>'
    + '<p><strong>The gapped turnstile</strong> \u2014 The two horizontal bars form a broken turnstile symbol (\u22A2), which in logic and type theory means \u201Cproves\u201D or \u201Cthe context entails the term.\u201D The gap between them serves double duty:</p>'
    + '<p>\u2022 It\u2019s the <strong>mass gap</strong> (\u0394 > 0) from the Yang-Mills problem \u2014 the spectral gap between vacuum and the first excited state, the sharpest open challenge where this program meets irreducible physics</p>'
    + '<p>\u2022 It represents the <strong>constructive gap</strong> \u2014 the space between what type theory can currently formalize (classical gauge fields, categorical quantum mechanics) and what remains unconstructed (non-perturbative QFT, renormalization, confinement). The project lives in this gap, working to narrow it</p>'
    + '</div></div>'
    + '<a href="#" onclick="document.getElementById(\\u0027claude-md-modal\\u0027).style.display=\\u0027flex\\u0027;return false" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;border-radius:3px;border:1.5px solid transparent;background:linear-gradient(var(--bg),var(--bg)) padding-box,linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF) border-box;letter-spacing:0.5px;margin-top:-20px;position:relative;z-index:1;display:inline-block"><span style="background:linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text">CLAUDE.md</span></a>'
    + '<a href="https://git.sr.ht/~thisness-us/PhysProof-alpha" target="_blank" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;letter-spacing:0.5px;margin-top:2px;display:inline-flex;align-items:center;gap:3px;color:#999"><svg width=10 height=10 viewBox="0 0 16 16" style="vertical-align:middle"><circle cx=8 cy=8 r=7 fill=none stroke=currentColor stroke-width=2></circle></svg>sr.ht</a>'
    + '</div>'
    + '<div>'
    + '<h1 style="display:flex;align-items:flex-start;gap:2px">PhysProof<span class="alffa-wrap" id="alffa-wrap" style="margin-top:-2px">${ALFFA_SVG}</span></h1>'
    + '<div class="pp-subtitle">Formalizing foundational physics in computational type theory <span class="strachey-wrap" id="strachey-wrap"><span class="strachey-dots">&middot;&middot;&middot;</span><div class="strachey-tooltip" id="strachey-tooltip"><button class="tooltip-close" id="strachey-tooltip-close">&times;</button>&ldquo;It has long been my personal view that the separation of practical and theoretical work is artificial and injurious. Much of the practical work done in computing, both in software and in hardware design, is unsound and clumsy because the people who do it have not any clear understanding of the fundamental design principles of their work. Most of the abstract mathematical and theoretical work is sterile because it has no point of contact with real computing. One of the central aims of the Programming Research Group as a teaching and research group has been to set up an atmosphere in which this separation cannot happen.&rdquo;<div class="strachey-attr">&mdash; <a href="https://www.cs.ox.ac.uk/activities/concurrency/courses/stracheys.html" target="_blank">Christopher Strachey</a></div></div></span> toward a tractable, constructive \\u201cit from bit\\u201d</div>'
    + '<div id="stats-inline"></div>'
    + '</div>'
    + '</div>'
    + '<div style="display:flex;align-items:center;gap:12px">'
    + '<div style="display:flex;gap:6px">' + navHtml + '</div>'
    + '</div>'
    + '</div>';

  // Bind nav click handlers (pushState)
  document.querySelectorAll('[data-nav]').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.preventDefault();
      var viewId = el.getAttribute('data-nav');
      navigateTo(viewId);
    });
  });

  // Claude spinner for live indicator (rainbow)
  (function() {
    var el = document.getElementById('claude-spinner');
    if (!el) return;
    var frames = ['\u00b7', '\u2722', '\u2733', '\u2217', '\u273b', '\u273d'];
    var colors = ['#FF4444', '#FF8822', '#FFCC00', '#22DD77', '#3399FF', '#AA55FF'];
    var i = 0;
    if (window._claudeSpinnerTimer) clearInterval(window._claudeSpinnerTimer);
    window._claudeSpinnerTimer = setInterval(function() {
      i = (i + 1) % frames.length;
      el.textContent = frames[i];
      el.style.color = colors[i];
    }, 140);
  })();

  // Logo tooltip: click to toggle
  var logoWrap = document.getElementById('logo-wrap');
  var logoTip = document.getElementById('logo-tooltip');
  var logoClose = document.getElementById('logo-tooltip-close');
  var sparkTimer = null;
  function triggerSparks() {
    var sparks = document.getElementById('logo-sparks');
    if (!sparks) return;
    sparks.style.opacity = '1';
    sparks.classList.add('logo-spark-active');
    setTimeout(function() {
      sparks.classList.remove('logo-spark-active');
      sparks.style.opacity = '0';
    }, 1200);
  }
  function cancelSparks() {
    clearTimeout(sparkTimer);
    sparkTimer = null;
    var sparks = document.getElementById('logo-sparks');
    if (sparks) { sparks.classList.remove('logo-spark-active'); sparks.style.opacity = '0'; }
  }
  if (logoWrap && logoTip) {
    if (logoTooltipVisible) logoTip.classList.add('visible');
    logoWrap.addEventListener('click', function() {
      logoTooltipVisible = !logoTooltipVisible;
      logoTip.classList.toggle('visible');
      if (logoTooltipVisible) {
        sparkTimer = setTimeout(triggerSparks, 4300);
      } else {
        cancelSparks();
      }
    });
  }
  if (logoClose) {
    logoClose.addEventListener('click', function(e) {
      e.stopPropagation();
      logoTooltipVisible = false;
      logoTip.classList.remove('visible');
      cancelSparks();
    });
  }

  // Strachey quote: click to toggle
  var stracheyWrap = document.getElementById('strachey-wrap');
  var stracheyTip = document.getElementById('strachey-tooltip');
  var stracheyClose = document.getElementById('strachey-tooltip-close');
  if (stracheyWrap && stracheyTip) {
    if (stracheyVisible) stracheyTip.classList.add('visible');
    stracheyWrap.addEventListener('click', function() {
      stracheyVisible = !stracheyVisible;
      stracheyTip.classList.toggle('visible');
    });
  }
  if (stracheyClose) {
    stracheyClose.addEventListener('click', function(e) {
      e.stopPropagation();
      stracheyVisible = false;
      stracheyTip.classList.remove('visible');
    });
  }

  // Alffa video: click to toggle
  var alffaWrap = document.getElementById('alffa-wrap');
  var alffaPopup = document.getElementById('alffa-video-popup');
  var alffaContent = document.getElementById('alffa-video-content');
  var alffaClose = document.getElementById('alffa-video-close');

  function showAlffaVideo() {
    var rect = alffaWrap.getBoundingClientRect();
    var popW = 533, popH = 400;
    var left = rect.right + 16;
    var top = rect.top;
    if (left + popW > window.innerWidth) left = rect.left - popW - 16;
    if (top + popH > window.innerHeight - 8) top = window.innerHeight - popH - 8;
    if (top < 8) top = 8;
    alffaPopup.style.left = left + 'px';
    alffaPopup.style.top = top + 'px';
    alffaPopup.classList.add('visible');
    alffaVideoVisible = true;
    requestAnimationFrame(function() {
      alffaContent.innerHTML = '<iframe src="https://www.youtube.com/embed/ROW78Gybjm0?autoplay=1&mute=1" allow="autoplay; encrypted-media" allowfullscreen></iframe>';
    });
  }

  function hideAlffaVideo() {
    alffaVideoVisible = false;
    alffaPopup.classList.remove('visible');
    alffaContent.innerHTML = '';
  }

  if (alffaWrap) {
    alffaWrap.addEventListener('click', function() {
      if (alffaVideoVisible) { hideAlffaVideo(); }
      else { showAlffaVideo(); }
    });
  }
  if (alffaClose) {
    alffaClose.addEventListener('click', function(e) {
      e.stopPropagation();
      hideAlffaVideo();
    });
  }

  // Wheeler quote video: click to toggle
  var wheelerPopup = document.getElementById('wheeler-video-popup');
  var wheelerContent = document.getElementById('wheeler-video-content');
  var wheelerClose = document.getElementById('wheeler-video-close');
  var wheelerVideoVisible = false;

  function showWheelerVideo(quoteEl) {
    var rect = quoteEl.getBoundingClientRect();
    var popW = 533, popH = 400;
    var left = Math.max(8, rect.left + (rect.width - popW) / 2);
    var top = rect.top - popH - 12;
    if (top < 8) top = rect.bottom + 12;
    if (left + popW > window.innerWidth - 8) left = window.innerWidth - popW - 8;
    wheelerPopup.style.left = left + 'px';
    wheelerPopup.style.top = top + 'px';
    wheelerPopup.classList.add('visible');
    wheelerVideoVisible = true;
    requestAnimationFrame(function() {
      wheelerContent.innerHTML = '<iframe src="https://www.youtube.com/embed/ITH8jip-3VA?autoplay=1&mute=1" allow="autoplay; encrypted-media" allowfullscreen></iframe>';
    });
  }

  function hideWheelerVideo() {
    wheelerVideoVisible = false;
    wheelerPopup.classList.remove('visible');
    wheelerContent.innerHTML = '';
  }

  document.addEventListener('click', function(e) {
    var quoteEl = e.target.closest('.wheeler-quote-wrap');
    if (quoteEl) {
      if (wheelerVideoVisible) { hideWheelerVideo(); }
      else { showWheelerVideo(quoteEl); }
      return;
    }
  });

  if (wheelerClose) {
    wheelerClose.addEventListener('click', function(e) {
      e.stopPropagation();
      hideWheelerVideo();
    });
  }
}

function renderStats() {
  if (!appData) return;
  var state = appData.state;
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var st = db.stats || {};
  var sorrys = db.sorrys || [];

  // Compute stats from sorry_db (source of truth), aggregated per file
  var totalSorry = 0, doneSorry = 0, moduleCount = 0, fileStatusCounts = {};
  // Sum proven count from session journals (more accurate than sorry-db scanner)
  var sessionProven = appData.totalSessionProven || 0;
  if (!sessionProven) { (appData.sessions || []).forEach(function(s) { sessionProven += (s.sorrys_proved || 0); }); }
  if (sorrys.length > 0) {
    var fileMap = {};
    sorrys.forEach(function(s) {
      var f = (s.file || "").replace(/^PhysProof\\//, "");
      if (!fileMap[f]) fileMap[f] = { total: 0, done: 0, statuses: [] };
      fileMap[f].total++;
      if (s.status === "done") fileMap[f].done++;
      fileMap[f].statuses.push(s.status);
    });
    var files = Object.keys(fileMap);
    moduleCount = files.length;
    files.forEach(function(f) {
      var fm = fileMap[f];
      totalSorry += fm.total - fm.done;
      doneSorry += fm.done;
      // Derive module-level status (same logic as mergeApiData)
      var status;
      if (fm.done === fm.total) {
        status = "done";
      } else if (fm.statuses.indexOf("stuck") >= 0) {
        status = "stuck";
      } else if (fm.statuses.indexOf("in-progress") >= 0) {
        status = "in-progress";
      } else if (fm.statuses.indexOf("ready") >= 0) {
        status = "ready";
      } else if (fm.statuses.every(function(st) { return st === "blocked" || st === "done"; })) {
        status = "blocked";
      } else {
        status = "open";
      }
      fileStatusCounts[status] = (fileStatusCounts[status] || 0) + 1;
    });
  } else {
    // Fallback to NODES if no API data yet (exclude planned nodes)
    var seen = {};
    NODES.forEach(function(n) {
      if (n.status === "planned") return;
      if (!seen[n.file]) { seen[n.file] = true; moduleCount++; }
      totalSorry += n.sorry;
      if (n.status === "done") doneSorry += n.sorry;
      var s = n.status || "open";
      fileStatusCounts[s] = (fileStatusCounts[s] || 0) + 1;
    });
  }
  // Milestones are a curated designation, only in NODES
  var milestones = 0, milestoneDone = 0;
  NODES.forEach(function(n) { if (n.milestone) { milestones++; if (n.status === "done") milestoneDone++; } });
  var readyCount = (fileStatusCounts["ready"]||0) + (fileStatusCounts["open"]||0);
  var blockedCount = fileStatusCounts["blocked"]||0;
  var stuckCount = fileStatusCounts["stuck"]||0;
  var inProgressCount = fileStatusCounts["in-progress"]||0;
  var doneModules = fileStatusCounts["done"]||0;
  // Use session journal proven count (accurate) over sorry-db done count (misses new lemmas)
  var provenCount = Math.max(doneSorry, sessionProven);
  var totalAllSorry = totalSorry + provenCount;
  var pct = totalAllSorry > 0 ? Math.round(provenCount / totalAllSorry * 100) : 0;
  var sessionCount = appData.sessionCount || (appData.sessions || []).length;
  var eventCount = (appData.events || []).length;

  // Velocity: average proofs per session
  var velocity = sessionCount > 0 ? (provenCount / sessionCount).toFixed(1) : '0';

  // Current session activity: collect all active work from current session
  var currentActivity = '';
  var events = appData.events || [];
  // Walk backwards to find current session events
  var sessionEvents = [];
  for (var ei = events.length - 1; ei >= 0; ei--) {
    if (events[ei].type === 'session_end') break;
    sessionEvents.unshift(events[ei]);
  }
  // Find the most recent event per target (dedup) and the latest overall message
  var latestByTarget = {};
  var latestEvent = null;
  for (var sei = 0; sei < sessionEvents.length; sei++) {
    var sev = sessionEvents[sei];
    if (sev.type === 'attempt' || sev.type === 'strategy' || sev.type === 'code' || sev.type === 'proved' || sev.type === 'stuck' || sev.type === 'error') {
      if (sev.target) latestByTarget[sev.target] = sev;
      latestEvent = sev;
    }
  }
  if (latestEvent) {
    // Use the message if descriptive, otherwise fall back to target
    var desc = (latestEvent.message && latestEvent.message.length > 10) ? esc(latestEvent.message) : esc(latestEvent.target || '');
    var activeTargets = Object.keys(latestByTarget);
    var targetCount = activeTargets.length;
    if (latestEvent.type === 'proved') {
      currentActivity = '<span style="color:var(--green)">\u2713</span> ' + desc;
    } else if (latestEvent.type === 'stuck') {
      currentActivity = '<span style="color:var(--red)">\u2717</span> ' + desc;
    } else if (latestEvent.type === 'error') {
      currentActivity = '<span style="color:var(--red)">\u26a0</span> ' + desc;
    } else {
      currentActivity = desc;
    }
  }

  var sep = '<span class="pp-stat-sep">|</span>';
  var html = '<div class="pp-stats">';

  // 1. Progress bar + sorrys proved / open
  html += '<div class="pp-stat" style="gap:3px">'
    + '<div class="pp-stat-value" style="color:var(--green)">' + provenCount + '</div>'
    + '<div class="pp-stat-value" style="color:var(--text3);font-size:14px">/</div>'
    + '<div class="pp-stat-value" style="color:var(--red)">' + totalAllSorry + '</div>'
    + '<div class="pp-stat-label">proved</div>'
    + '<div class="pp-progress">'
    + '<div class="pp-progress-bar"><div class="pp-progress-fill" style="width:' + pct + '%;background:var(--green)"></div></div>'
    + '<div class="pp-progress-pct">' + pct + '%</div>'
    + '</div>'
    + '</div>';
  html += sep;

  // 2. Unblocked count (replaces "ready to attempt")
  html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--amber)">' + readyCount + '</div><div class="pp-stat-label">unblocked</div></div>';
  if (blockedCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--gray)">' + blockedCount + '</div><div class="pp-stat-label">blocked</div></div>'; }
  if (stuckCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--red)">' + stuckCount + '</div><div class="pp-stat-label">stuck</div></div>'; }
  if (inProgressCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--blue)">' + inProgressCount + '</div><div class="pp-stat-label">in progress</div></div>'; }
  html += sep;

  // 3. Velocity
  html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--purple)">' + velocity + '</div><div class="pp-stat-label">proofs / session</div></div>';
  html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--text2)">' + sessionCount + '</div><div class="pp-stat-label">sessions</div></div>';

  // 4. Last activity + build status
  var syncTime = appData.lastSync || (appData.state && appData.state.synced_at);
  var activityTime = appData.lastActivity;
  var latestTime = syncTime;
  if (activityTime && (!syncTime || new Date(activityTime) > new Date(syncTime))) {
    latestTime = activityTime;
  }
  var buildStatus = (appData.state && appData.state.build_status) || 'unknown';
  if (latestTime) {
    var bsColor = buildStatus === 'clean' ? 'var(--green)' : 'var(--red)';
    html += sep;
    html += '<div class="pp-stat"><div class="pp-stat-label" style="font-size:10px">Last activity ' + relTime(latestTime) + ' | build: <span style="color:' + bsColor + '">' + esc(buildStatus) + '</span></div></div>';
  }

  html += '</div>';

  var target = document.getElementById('stats-inline') || document.getElementById('stats-row');
  if (target) target.innerHTML = html;
}

// ============================================================
// Graph View
// ============================================================

function mergeApiData(sorrys) {
  if (!sorrys || !sorrys.length) return;
  var fileMap = {};
  sorrys.forEach(function(s) {
    var f = (s.file || "").replace(/^PhysProof\\//, "");
    var sc = s.sorry_count || 1;
    if (!fileMap[f]) fileMap[f] = { total: 0, done: 0, tokens: 0, doneTokens: 0, statuses: [], difficulties: [] };
    fileMap[f].total++;
    fileMap[f].tokens += sc;
    if (s.status === "done") { fileMap[f].done++; fileMap[f].doneTokens += sc; }
    fileMap[f].statuses.push(s.status);
    if (s.difficulty) fileMap[f].difficulties.push(s.difficulty);
  });
  var diffOrder = ["trivial","easy","medium","hard","very-hard","millennium"];
  NODES.forEach(function(n) {
    var fm = fileMap[n.file];
    if (fm) {
      n.sorry = fm.tokens - fm.doneTokens;
      if (fm.done === fm.total) {
        n.status = "done";
      } else if (fm.statuses.indexOf("stuck") >= 0) {
        n.status = "stuck";
      } else if (fm.statuses.indexOf("in-progress") >= 0) {
        n.status = "in-progress";
      } else if (fm.statuses.indexOf("open") >= 0 || fm.statuses.indexOf("ready") >= 0) {
        n.status = "ready";
      } else if (fm.statuses.every(function(st) { return st === "blocked" || st === "done"; })) {
        n.status = "blocked";
      }
      var maxDiff = 0;
      fm.difficulties.forEach(function(d) {
        var idx = diffOrder.indexOf(d);
        if (idx > maxDiff) maxDiff = idx;
      });
      if (fm.difficulties.length > 0) n.difficulty = diffOrder[maxDiff];
    } else if (n.status !== "planned" && n.sorry > 0) {
      // File not in sorry-db means all sorrys were eliminated
      n.sorry = 0;
      n.status = "done";
    }
  });
}

function renderGraphView() {
  var content = document.getElementById('content');

  var html = '<div class="main-3col">'
    + '<div class="graph-wrap">'
    + '<div id="graph-svg"></div>'
    + '<div id="legend"></div>'
    + '</div>'
    + '<div class="right-sidebar">'
    + '<div class="detail-panel" id="detail-panel">'
    + '<div class="detail-empty">Click a node to inspect</div>'
    + '</div>'
    + '</div>'
    + '</div>'
    + WHEELER_QUOTE;

  content.innerHTML = html;

  renderGraph();
  renderDetail();
  renderLegend();
}

function renderGraph() {
  var graphEl = document.getElementById("graph-svg");
  if (!graphEl) return;

  // Responsive sizing based on container width
  var containerW = graphEl.parentElement ? graphEl.parentElement.clientWidth : window.innerWidth;
  var compact = containerW < 700;
  var mid = !compact && containerW < 1000;

  var nodeW = compact ? 100 : 120;
  var nodeH = compact ? 40 : 46;
  var colW = compact ? 112 : (mid ? 126 : 140);
  var rowH = nodeH + (colW - nodeW);
  var offX = compact ? 10 : 30;
  var offY = compact ? 28 : 36;
  var pad = compact ? 10 : 16;
  var labelLen = compact ? 14 : 19;
  var fontSize = compact ? 7 : 8;

  // Determine max columns that fit
  var maxCols = Math.max(2, Math.floor((containerW - offX * 2) / colW));

  // Build responsive positions: re-flow nodes per phase if needed
  var layoutNodes = NODES.map(function(n) {
    return { id: n.id, phase: n.phase, ox: n.x, oy: n.y, lx: n.x, ly: n.y };
  });

  // Find the original max x across all nodes
  var origMaxX = 0;
  NODES.forEach(function(n) { if (n.x > origMaxX) origMaxX = n.x; });

  // If viewport can fit all columns, use original positions
  // Otherwise, re-flow each phase's nodes into maxCols columns
  if (maxCols < origMaxX + 1) {
    // Group nodes by phase
    var phaseNodes = {};
    layoutNodes.forEach(function(ln) {
      if (!phaseNodes[ln.phase]) phaseNodes[ln.phase] = [];
      phaseNodes[ln.phase].push(ln);
    });
    [0,1,2,3,4,5].forEach(function(p) {
      var pn = phaseNodes[p];
      if (!pn) return;
      // Sort by original y then x to preserve reading order
      pn.sort(function(a, b) { return a.oy - b.oy || a.ox - b.ox; });
      // Assign to rows of maxCols width
      pn.forEach(function(ln, i) {
        ln.lx = i % maxCols;
        ln.ly = Math.floor(i / maxCols);
      });
    });
  }

  // Resolve overlapping nodes: ensure minimum vertical spacing per column
  // Minimum ly gap = nodeH / rowH (so center-to-center >= nodeH pixels)
  var minGap = 1;  // minimum 1 full rowH between nodes in same column
  var colGroups = {};
  layoutNodes.forEach(function(ln) {
    var key = ln.phase + ':' + ln.lx;
    if (!colGroups[key]) colGroups[key] = [];
    colGroups[key].push(ln);
  });
  Object.keys(colGroups).forEach(function(key) {
    var col = colGroups[key];
    if (col.length < 2) return;
    col.sort(function(a, b) { return a.ly - b.ly; });
    for (var i = 1; i < col.length; i++) {
      var needed = col[i - 1].ly + minGap;
      if (col[i].ly < needed) col[i].ly = needed;
    }
  });

  // Build a lookup from node id to layout position
  var layoutMap = {};
  layoutNodes.forEach(function(ln) { layoutMap[ln.id] = ln; });

  // Auto-compute phase bounds from layout positions
  var phaseMeta = {};
  layoutNodes.forEach(function(ln) {
    if (!phaseMeta[ln.phase]) phaseMeta[ln.phase] = { minY: ln.ly, maxY: ln.ly, maxX: ln.lx };
    if (ln.ly < phaseMeta[ln.phase].minY) phaseMeta[ln.phase].minY = ln.ly;
    if (ln.ly > phaseMeta[ln.phase].maxY) phaseMeta[ln.phase].maxY = ln.ly;
    if (ln.lx > phaseMeta[ln.phase].maxX) phaseMeta[ln.phase].maxX = ln.lx;
  });

  // Compute cumulative Y offsets so phases stack with gaps
  var phaseGap = compact ? 16 : 24;
  var phaseYStart = {};
  var cumY = 0;
  [0,1,2,3,4,5].forEach(function(p) {
    var m = phaseMeta[p];
    if (!m) return;
    phaseYStart[p] = cumY;
    var rows = m.maxY - m.minY;
    cumY += offY + rows * rowH + nodeH + pad * 2 + phaseGap;
  });

  function gx(n) {
    var ln = layoutMap[n.id];
    return offX + ln.lx * colW + colW / 2;
  }
  function gy(n) {
    var ln = layoutMap[n.id];
    var m = phaseMeta[n.phase];
    return phaseYStart[n.phase] + offY + pad + (ln.ly - m.minY) * rowH + nodeH / 2;
  }

  var maxLX = 0;
  layoutNodes.forEach(function(ln) { if (ln.lx > maxLX) maxLX = ln.lx; });
  var W = offX * 2 + (maxLX + 1) * colW;
  var svgH = cumY - phaseGap + 10;

  var phaseBgs = [0,1,2,3,4,5].map(function(p) {
    var m = phaseMeta[p];
    if (!m) return null;
    var rows = m.maxY - m.minY;
    return { p: p, y: phaseYStart[p], h: offY + rows * rowH + nodeH + pad * 2 };
  }).filter(Boolean);

  // Phase progress: count sorry tokens from sorry-db (total = open + done per file)
  var phaseStats = {};
  for (var pp = 0; pp <= 5; pp++) phaseStats[pp] = { total: 0, done: 0 };
  var apiSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
  if (apiSorrys.length > 0) {
    // Build file→phase lookup from NODES
    var filePhase = {};
    NODES.forEach(function(n) { if (n.file) filePhase[n.file] = n.phase; });
    apiSorrys.forEach(function(s) {
      var f = (s.file || '').replace('PhysProof' + '/', '');
      var phase = filePhase[f];
      if (!phase) return;
      var sc = s.sorry_count || 1;
      phaseStats[phase].total += sc;
      if (s.status === 'done') phaseStats[phase].done += sc;
    });
  } else {
    // Fallback to NODES static data
    NODES.forEach(function(n) {
      if (n.status === 'planned') return;
      phaseStats[n.phase].total += n.sorry;
      if (n.status === 'done') phaseStats[n.phase].done += n.sorry;
    });
  }

  var svg = '<svg viewBox="0 0 '+W+' '+svgH+'" style="background:#0c0c0c;border-radius:8px">';

  // Phase tinted backgrounds (drawn first, behind everything)
  phaseBgs.forEach(function(b) {
    var phC = PHASE_COLORS[b.p];
    svg += '<rect x="0" y="'+b.y+'" width="'+W+'" height="'+b.h+'" fill="'+phC+'" opacity="0.12"/>';
  });

  // Edges drawn next (see below), then phase labels drawn on top after edges
  var phaseLabelsHtml = '';
  phaseBgs.forEach(function(b) {
    var ps = phaseStats[b.p];
    var pct = ps.total > 0 ? Math.round((ps.done / ps.total) * 100) : 0;
    var pctW = ps.total > 0 ? (ps.done / ps.total) * 100 : 0;
    var phC = PHASE_COLORS[b.p];
    var phLabel = 'PHASE '+b.p+': '+PHASE_NAMES[b.p].toUpperCase();
    var lblW = phLabel.length * 8.5 + 16;
    phaseLabelsHtml += '<rect x="0" y="'+(b.y)+'" width="'+lblW+'" height="26" fill="#0c0c0c" opacity="0.9"/>';
    phaseLabelsHtml += '<text x="8" y="'+(b.y+18)+'" font-size="14" fill="'+phC+'" opacity="1"'
      + ' font-family="\\'JetBrains Mono\\', monospace" font-weight="600" letter-spacing="0.08em">'
      + phLabel+'</text>';
    var barW = 140, barH = 8, barX = W - barW - 8, barY = b.y + 7;
    phaseLabelsHtml += '<rect x="'+(barX-6)+'" y="'+(b.y)+'" width="'+(barW+20)+'" height="26" fill="#0c0c0c" opacity="0.9"/>';
    phaseLabelsHtml += '<rect x="'+barX+'" y="'+barY+'" width="'+barW+'" height="'+barH+'" rx="3" fill="#1a1a1a"/>';
    if (pctW > 0) {
      phaseLabelsHtml += '<rect x="'+barX+'" y="'+barY+'" width="'+(barW * pctW / 100)+'" height="'+barH+'" rx="3" fill="'+phC+'" opacity="0.7"/>';
    }
    phaseLabelsHtml += '<text x="'+(barX - 6)+'" y="'+(barY + 9)+'" text-anchor="end" font-size="14" fill="'+phC+'" opacity="0.9"'
      + ' font-family="\\'JetBrains Mono\\', monospace" font-weight="500">'
      + ps.done+'/'+ps.total+' · '+pct+'%</text>';
  });

  // Helper to compute edge path
  function edgePath(e) {
    var from = NODES.find(function(n){return n.id===e.from;});
    var to = NODES.find(function(n){return n.id===e.to;});
    if (!from || !to) return null;
    var x1 = gx(from), y1 = gy(from), x2 = gx(to), y2 = gy(to);
    var dy = y2 - y1;
    var ey1 = y1 + nodeH/2, ey2 = y2 - nodeH/2;
    if (Math.abs(dy) < rowH * 0.3) { ey1 = y1; ey2 = y2; }
    var mx = (x1 + x2) / 2, my = (ey1 + ey2) / 2;
    return 'M'+x1+' '+ey1+' C'+x1+' '+my+', '+x2+' '+my+', '+x2+' '+ey2;
  }
  // Render normal edges first (underneath)
  EDGES.forEach(function(e) {
    var isCritical = !!(CRITICAL_EDGES[e.from + '->' + e.to] || CRITICAL_EDGES[e.to + '->' + e.from]);
    var isAuditEdge = !!(AUDIT_NODES[e.from] || AUDIT_NODES[e.to]);
    if (isCritical || isAuditEdge) return;
    var d = edgePath(e);
    if (!d) return;
    var isSelected = selectedNode && (selectedNode.id === e.from || selectedNode.id === e.to);
    svg += '<path d="'+d+'" fill="none" stroke="'+(isSelected ? '#BA7517' : '#555')+'"'
      + ' stroke-width="'+(isSelected ? 1.5 : 0.8)+'" opacity="'+(isSelected ? 1 : 0.5)+'"/>';
  });
  // Render critical path edges on top — bright blue with glow
  EDGES.forEach(function(e) {
    var isCritical = !!(CRITICAL_EDGES[e.from + '->' + e.to] || CRITICAL_EDGES[e.to + '->' + e.from]);
    if (!isCritical) return;
    var d = edgePath(e);
    if (!d) return;
    svg += '<path d="'+d+'" fill="none" stroke="#3B82F6" stroke-width="6" opacity="0.15"/>';
    svg += '<path d="'+d+'" fill="none" stroke="#3B82F6" stroke-width="2.5" opacity="0.9"/>';
  });
  // Render audit edges — dashed amber
  EDGES.forEach(function(e) {
    var isAuditEdge = !!(AUDIT_NODES[e.from] || AUDIT_NODES[e.to]);
    if (!isAuditEdge) return;
    var d = edgePath(e);
    if (!d) return;
    svg += '<path d="'+d+'" fill="none" stroke="#D97706" stroke-width="1" opacity="0.5" stroke-dasharray="4 3"/>';
  });

  // Phase labels on top of edges
  svg += phaseLabelsHtml;

  // Detect ALL active nodes from current session events
  // Collects every target being worked on and maps each to a graph node file
  var activeFiles = {};  // file -> event type
  var evts = appData ? (appData.events || []) : [];
  var allSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];

  // Helper: resolve a target name to a node file
  function resolveTargetFile(target) {
    if (!target) return null;
    // Match against sorry-db decl_name or name
    for (var si = 0; si < allSorrys.length; si++) {
      if (allSorrys[si].decl_name === target || (allSorrys[si].name && allSorrys[si].name.indexOf(target) >= 0)) {
        return (allSorrys[si].file || '').replace('PhysProof' + '/', '');
      }
    }
    // Fallback: match against node ids/files
    for (var ni = 0; ni < NODES.length; ni++) {
      var nid = NODES[ni].id.replace(/_/g, '');
      var tgt = target.replace(/_/g, '').toLowerCase();
      if (nid === tgt || (NODES[ni].file && NODES[ni].file.toLowerCase().indexOf(tgt) >= 0)) {
        return NODES[ni].file;
      }
    }
    return null;
  }

  // Walk current session events and collect all active targets
  for (var ai = evts.length - 1; ai >= 0; ai--) {
    if (evts[ai].type === 'session_end') break;
  }
  var sessionStart = ai + 1;
  for (var ai2 = sessionStart; ai2 < evts.length; ai2++) {
    var aev = evts[ai2];
    if (!(aev.type === 'attempt' || aev.type === 'strategy' || aev.type === 'code' || aev.type === 'proved' || aev.type === 'stuck' || aev.type === 'error')) continue;

    // Try resolving the target directly
    var file = resolveTargetFile(aev.target);
    if (file) {
      activeFiles[file] = aev.type;
    }
    // Also scan the message for sorry/decl names (handles batch events like "parallel_blitz")
    if (aev.message) {
      var words = aev.message.split(/[\s,;—]+/);
      for (var wi = 0; wi < words.length; wi++) {
        var wf = resolveTargetFile(words[wi]);
        if (wf) activeFiles[wf] = activeFiles[wf] || aev.type;
      }
    }
  }

  NODES.forEach(function(n) {
    var px = gx(n), py = gy(n);
    var sc = STATUS_COLORS[n.status] || "#555";
    var isSelected = selectedNode && selectedNode.id === n.id;
    var isConnected = selectedNode && EDGES.some(function(e) {
      return (e.from === selectedNode.id && e.to === n.id) || (e.to === selectedNode.id && e.from === n.id);
    });
    var opacity = !selectedNode ? 1 : (isSelected || isConnected) ? 1 : 0.55;
    var phColor = PHASE_COLORS[n.phase];

    var isActive = !!activeFiles[n.file];

    svg += '<g data-id="'+n.id+'" style="cursor:pointer" opacity="'+opacity+'">';

    // Pulsing glow for the node currently being worked on
    if (isActive) {
      var aft = activeFiles[n.file];
      var glowColor = aft === 'proved' ? '#1D9E75' : aft === 'stuck' || aft === 'error' ? '#E24B4A' : '#BA7517';
      svg += '<rect x="'+(px-nodeW/2-4)+'" y="'+(py-nodeH/2-4)+'" width="'+(nodeW+8)+'" height="'+(nodeH+8)+'" rx="8"'
        + ' fill="none" stroke="'+glowColor+'" stroke-width="2"'
        + ' style="animation:node-pulse 2s ease-in-out infinite"/>';
    }

    if (n.milestone) {
      svg += '<rect x="'+(px-nodeW/2-2)+'" y="'+(py-nodeH/2-2)+'" width="'+(nodeW+4)+'" height="'+(nodeH+4)+'" rx="7"'
        + ' fill="none" stroke="'+phColor+'" stroke-width="1.5" opacity="0.6"'
        + (n.id === "ym_mass_gap" ? '' : ' stroke-dasharray="3 2"') + '/>';
    }

    var isPlanned = n.status === "planned";
    var isCriticalNode = !!CRITICAL_NODES[n.id];
    var isAudit = !!n.audit;
    var nodeStroke = isSelected ? sc : isAudit ? '#D97706' : isPlanned ? '#3a3a50' : isCriticalNode ? '#3B82F6' : '#4a4a4a';
    var nodeStrokeW = isSelected ? 1.5 : isAudit ? 1.2 : isCriticalNode ? 1.5 : 1;
    var nodeFill = isSelected ? '#222' : isAudit ? '#15120d' : isPlanned ? '#131318' : '#191919';
    var nodeDash = isAudit ? ' stroke-dasharray="5 2"' : isPlanned ? ' stroke-dasharray="4 2"' : '';
    svg += '<rect x="'+(px-nodeW/2)+'" y="'+(py-nodeH/2)+'" width="'+nodeW+'" height="'+nodeH+'" rx="5"'
      + ' fill="'+nodeFill+'"'
      + ' stroke="'+nodeStroke+'"'
      + ' stroke-width="'+nodeStrokeW+'"'
      + nodeDash +'/>';

    // Status indicator: diamond for audit, spinner for active, glyph for normal
    var dotCx = px-nodeW/2+10, dotCy = py-6;
    if (isActive && !isAudit) {
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="12" class="node-spinner"'
        + ' style="animation:node-spin-color 0.84s steps(1) infinite"'
        + '>\u2733</text>';
    } else if (isAudit) {
      svg += '<polygon points="'+dotCx+','+(dotCy-4)+' '+(dotCx+4)+','+dotCy+' '+dotCx+','+(dotCy+4)+' '+(dotCx-4)+','+dotCy+'" fill="'+sc+'"/>';
    } else {
      var statusIcon = STATUS_ICONS[n.status] || '\u25CF';
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="10" fill="'+sc+'">'+statusIcon+'</text>';
    }

    svg += '<text x="'+(px-nodeW/2+19)+'" y="'+(py-3)+'" font-size="'+fontSize+'" fill="'+(isAudit ? '#D97706' : isPlanned ? '#888' : '#eee')+'"'
      + ' font-family="\\'JetBrains Mono\\', monospace" font-weight="'+(n.milestone ? 600 : 400)+'">'
      + esc(trunc(n.label, labelLen)) + '</text>';

    // Bottom-right label: audit gap/done vs sorry count
    var bottomRight = isAudit ? (n.status === 'done' ? '\\u2713 audit' : 'gap') : (isPlanned ? 'planned' : n.sorry+' sorry');
    svg += '<text x="'+(px+nodeW/2-6)+'" y="'+(py+15)+'" font-size="7" fill="'+(isAudit ? '#92400E' : isPlanned ? '#666' : '#999')+'" text-anchor="end"'
      + ' font-family="\\'JetBrains Mono\\', monospace">'+bottomRight+'</text>';

    var diffLabel = {millennium:"\\u2605\\u2605\\u2605\\u2605\\u2605", "very-hard":"\\u2605\\u2605\\u2605\\u2605", hard:"\\u2605\\u2605\\u2605", medium:"\\u2605\\u2605", easy:"\\u2605"};
    svg += '<text x="'+(px-nodeW/2+10)+'" y="'+(py+15)+'" font-size="6.5" fill="'+(isAudit ? '#92400E' : '#999')+'"'
      + ' font-family="\\'JetBrains Mono\\', monospace">'+(diffLabel[n.difficulty] || "\\u2605")+'</text>';

    svg += '</g>';
  });

  svg += '</svg>';
  graphEl.innerHTML = svg;

  document.querySelectorAll("[data-id]").forEach(function(el) {
    el.addEventListener("click", function() {
      var id = el.getAttribute("data-id");
      if (selectedNode && selectedNode.id === id) {
        selectedNode = null;
      } else {
        selectedNode = NODES.find(function(n){return n.id===id;}) || null;
      }
      renderGraph();
      renderDetail();
    });
  });

  // Animate node spinner characters (rainbow symbol cycle)
  if (window._nodeSpinnerTimer) clearInterval(window._nodeSpinnerTimer);
  var nodeSpinners = graphEl.querySelectorAll('.node-spinner');
  if (nodeSpinners.length > 0) {
    var nsFrames = ['\u00b7', '\u2722', '\u2733', '\u2217', '\u273b', '\u273d'];
    var nsIdx = 0;
    window._nodeSpinnerTimer = setInterval(function() {
      nsIdx = (nsIdx + 1) % nsFrames.length;
      nodeSpinners.forEach(function(s) { s.textContent = nsFrames[nsIdx]; });
    }, 140);
  }
}

function renderDetail() {
  var panel = document.getElementById("detail-panel");
  if (!panel) return;
  if (!selectedNode) {
    panel.innerHTML = '<div class="detail-empty">Click a node to inspect</div>';
    return;
  }
  var n = selectedNode;
  var sc = STATUS_COLORS[n.status] || "#555";
  var blockedByNodes = NODES.filter(function(x){return (n.blockedBy||[]).indexOf(x.id) >= 0;});
  var blocksNodes = NODES.filter(function(x){return (n.blocks||[]).indexOf(x.id) >= 0;});
  var nref = NODE_REFS[n.id];

  var html = '<div class="detail-content">';

  // Header
  html += '<div class="detail-header">';
  html += '<span style="color:'+sc+';font-size:13px;margin-right:4px">'+(STATUS_ICONS[n.status] || '\u25CF')+'</span>';
  html += '<a href="#" class="detail-name blueprint-link" data-file="PhysProof/'+esc(n.file || '')+'" style="flex:1;color:#eee;text-decoration:none;border-bottom:1px dashed var(--border)">'+esc(n.label)+'</a>';
  html += '<span class="detail-badge" style="background:'+PHASE_COLORS[n.phase]+'22;color:'+PHASE_COLORS[n.phase]+'">Phase '+n.phase+'</span>';
  html += '</div>';

  // Status grid
  html += '<div class="detail-grid">';
  [["Status", n.status], ["Difficulty", n.difficulty], ["Sorry\u2019s", n.sorry]].forEach(function(kv) {
    html += '<div><span class="k">'+kv[0]+': </span><span class="v">'+esc(String(kv[1]))+'</span></div>';
  });
  if (n.file) {
    html += '<div><span class="k">File: </span><a href="#" class="lean-file-link" data-file="PhysProof/'+esc(n.file)+'" style="color:var(--cyan);text-decoration:none;border-bottom:1px solid var(--border)">'+esc((n.file||"").split("/").pop())+'</a></div>';
  }
  html += '</div>';


  // Description box with source
  if (nref) {
    html += '<div style="margin-bottom:12px;padding:8px;border-radius:4px;background:#1a1a1a;border:1px solid #2a2a2a">';
    html += '<div style="font-size:10px;color:#ccc;line-height:1.5;margin-bottom:4px">'+esc(nref.desc)+'</div>';
    html += '<div style="font-size:9px"><span style="color:#777">Source: </span>';
    html += '<a href="'+nref.url+'" target="_blank" rel="noopener" style="color:var(--amber);text-decoration:none">'+esc(nref.ref)+'</a></div>';
    html += '</div>';
  }

  // Relevance section
  if (nref && nref.relevance) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--amber)">Why this matters</div>';
    html += '<div class="detail-section-body">'+esc(nref.relevance)+'</div>';
    html += '</div>';
  }

  // Difficulty rationale section
  if (nref && nref.diffRationale) {
    var diffColors = { millennium:"#993556", "very-hard":"#E24B4A", hard:"#BA7517", medium:"#5b9bd5", easy:"#1D9E75" };
    var dc = diffColors[n.difficulty] || "#999";
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:'+dc+'">Why '+esc(n.difficulty)+'</div>';
    html += '<div class="detail-section-body">'+esc(nref.diffRationale)+'</div>';
    html += '</div>';
  }

  // Dependencies
  if (blockedByNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--red)">Blocked by</div>';
    blockedByNodes.forEach(function(bn) {
      html += '<div class="dep-item"><span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> '+esc(bn.label)+'</div>';
    });
    html += '</div>';
  }

  if (blocksNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--green)">Unblocks</div>';
    blocksNodes.forEach(function(bn) {
      html += '<div class="dep-item"><span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> '+esc(bn.label)+'</div>';
    });
    html += '</div>';
  }

  // Research links
  if (nref && nref.links && nref.links.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:#888">Research &amp; references</div>';
    nref.links.forEach(function(link) {
      html += '<div class="detail-link">';
      html += '<span class="detail-link-badge '+esc(link.type)+'">'+esc(link.type)+'</span>';
      html += '<a href="'+link.url+'" target="_blank" rel="noopener">'+esc(link.title)+'</a>';
      html += '</div>';
    });
    html += '</div>';
  }

  // Sorrys in this file
  if (n.file && appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) {
    var nodePath = n.file.replace(/\\.lean$/, '');
    var fileSorrys = appData.state.sorry_db.sorrys.filter(function(s) {
      if (!s.file || s.status === 'done') return false;
      var sf = s.file.replace(/\\.lean$/, '');
      return sf.indexOf(nodePath) >= 0;
    });
    if (fileSorrys.length > 0) {
      var totalTokens = fileSorrys.reduce(function(a, s) { return a + (s.sorry_count || 1); }, 0);
      var withStrategy = fileSorrys.filter(function(s) { return s.strategy; }).length;
      var withRef = fileSorrys.filter(function(s) { return s.reference; }).length;
      var thms = fileSorrys.filter(function(s) { return s.kind === 'theorem'; }).length;
      var defs = fileSorrys.filter(function(s) { return s.kind === 'def'; }).length;

      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" style="color:var(--cyan)">Open sorrys (' + totalTokens + ' sorry tokens in ' + fileSorrys.length + ' declarations)</div>';

      // Summary badges
      html += '<div style="display:flex;flex-wrap:wrap;gap:6px;margin-bottom:8px">';
      if (thms) html += '<span style="font-size:8px;padding:2px 6px;border-radius:3px;background:#185FA522;color:#3399FF">'+thms+' theorems</span>';
      if (defs) html += '<span style="font-size:8px;padding:2px 6px;border-radius:3px;background:#534AB722;color:#AA55FF">'+defs+' definitions</span>';
      if (withStrategy) html += '<span style="font-size:8px;padding:2px 6px;border-radius:3px;background:#1D9E7522;color:#22DD77">'+withStrategy+' have strategy</span>';
      if (withRef) html += '<span style="font-size:8px;padding:2px 6px;border-radius:3px;background:#BA751722;color:var(--amber)">'+withRef+' have references</span>';
      var needsResearch = fileSorrys.filter(function(s) { return !s.strategy && !s.reference; }).length;
      if (needsResearch) html += '<span style="font-size:8px;padding:2px 6px;border-radius:3px;background:#E24B4A22;color:var(--red)">'+needsResearch+' need research</span>';
      html += '</div>';

      fileSorrys.forEach(function(s) {
        var sSc = STATUS_COLORS[s.status] || '#555';
        var count = s.sorry_count || 1;
        var kindColor = s.kind === 'theorem' ? '#3399FF' : (s.kind === 'def' ? '#AA55FF' : '#888');
        var kindLabel = s.kind === 'theorem' ? 'thm' : (s.kind === 'def' ? 'def' : (s.kind || '?'));

        html += '<div style="margin-bottom:8px;padding:6px 8px;background:#0d0d0d;border-radius:4px;border-left:2px solid '+sSc+'">';

        // Header row: kind badge, name, sorry count, difficulty
        html += '<div style="display:flex;align-items:center;gap:5px;font-size:10px;margin-bottom:3px">';
        html += '<span style="font-size:7px;padding:1px 4px;border-radius:2px;background:'+kindColor+'22;color:'+kindColor+';font-weight:700;text-transform:uppercase;flex-shrink:0">'+kindLabel+'</span>';
        html += '<span style="font-family:monospace;color:#ddd;font-weight:600;flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="'+esc(s.name || '')+'">'+esc(s.name || 'unknown')+'</span>';
        if (count > 1) {
          html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:var(--amber);color:#000;font-weight:700;flex-shrink:0">'+count+'</span>';
        }
        if (s.difficulty && s.difficulty !== 'unknown') {
          var diffColors = {easy:'#22DD77','medium':'#FFCC00','hard':'#FF8822','very-hard':'#FF4444','millennium':'#AA55FF'};
          html += '<span style="font-size:7px;color:'+(diffColors[s.difficulty]||'#888')+';flex-shrink:0;font-weight:600">'+esc(s.difficulty)+'</span>';
        }
        html += '</div>';

        // Description
        if (s.description) {
          html += '<div style="font-size:9px;color:var(--text2);line-height:1.5;margin-top:2px">'+esc(s.description)+'</div>';
        }

        // Strategy
        if (s.strategy) {
          html += '<div style="font-size:9px;color:#22DD77;line-height:1.4;margin-top:4px"><span style="font-weight:600;color:#22DD77aa">Strategy:</span> '+esc(s.strategy)+'</div>';
        }

        // Reference
        if (s.reference) {
          html += '<div style="font-size:9px;color:var(--amber);line-height:1.4;margin-top:2px"><span style="font-weight:600;color:#BA7517aa">Ref:</span> '+esc(s.reference)+'</div>';
        }

        // Estimated lines
        if (s.estimated_lines && s.estimated_lines > 0) {
          html += '<div style="font-size:8px;color:var(--text3);margin-top:2px">~'+s.estimated_lines+' lines est.</div>';
        }

        html += '</div>';
      });
      html += '</div>';
    }
  }

  // Millennium special box
  if (n.id === "ym_mass_gap") {
    html += '<div class="millennium-box">Clay Millennium Prize Problem #6. Worth $1,000,000. '
      + 'Every dependency must be discharged first. Then this sorry requires a mathematical breakthrough '
      + 'that doesn\\u2019t exist yet.</div>';
  }

  html += '</div>';
  panel.innerHTML = html;
  panel.scrollTop = 0;

  // Bind lean file links
  panel.querySelectorAll('.lean-file-link').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.preventDefault();
      openLeanFile(el.getAttribute('data-file'));
    });
  });

  // Bind blueprint links (node title)
  panel.querySelectorAll('.blueprint-link').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.preventDefault();
      openBlueprint(el.getAttribute('data-file'));
    });
  });
}

function openBlueprint(filePath) {
  var modal = document.getElementById('blueprint-modal');
  var body = document.getElementById('blueprint-body');
  var title = document.getElementById('blueprint-title');
  var shortName = filePath.split('/').pop().replace('.lean', '');
  title.textContent = shortName + ' — Blueprint';
  body.innerHTML = '<span style="color:#666">Loading blueprint...</span>';
  modal.style.display = 'flex';

  fetch('/api/blueprint?path=' + encodeURIComponent(filePath))
    .then(function(r) {
      if (!r.ok) throw new Error('Blueprint not found');
      return r.text();
    })
    .then(function(bpHtml) {
      body.innerHTML = bpHtml;
      // Render KaTeX math in $...$ spans
      if (!window.katex) {
        var s = document.createElement('script');
        s.src = 'https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js';
        s.onload = function() { renderBlueprintMath(body); };
        document.head.appendChild(s);
      } else {
        renderBlueprintMath(body);
      }
    })
    .catch(function(err) {
      body.innerHTML = '<span style="color:var(--red)">' + esc(err.message) + '</span>';
    });
}

function renderBlueprintMath(container) {
  container.querySelectorAll('.bp-math').forEach(function(el) {
    var tex = el.getAttribute('data-tex');
    if (tex && window.katex) {
      try { window.katex.render(tex, el, { throwOnError: false, displayMode: false }); }
      catch(e) { /* keep text fallback */ }
    }
  });
  container.querySelectorAll('.bp-math-block').forEach(function(el) {
    var tex = el.getAttribute('data-tex');
    if (tex && window.katex) {
      try { window.katex.render(tex, el, { throwOnError: false, displayMode: true }); }
      catch(e) { /* keep text fallback */ }
    }
  });
}

var shikiHighlighter = null;
function openLeanFile(filePath) {
  var modal = document.getElementById('lean-file-modal');
  var body = document.getElementById('lean-file-body');
  var title = document.getElementById('lean-file-title');
  title.textContent = filePath;
  body.innerHTML = '<span style="color:#666">Loading...</span>';
  modal.style.display = 'flex';

  fetch('/api/file?path=' + encodeURIComponent(filePath))
    .then(function(r) {
      if (!r.ok) throw new Error('File not found');
      return r.text();
    })
    .then(function(code) {
      // Store raw code for copy button
      body.setAttribute('data-raw', code);
      // Try Shiki highlighting
      if (shikiHighlighter) {
        body.innerHTML = shikiHighlighter.codeToHtml(code, { lang: 'lean4', theme: 'github-dark' });
        return;
      }
      // Load Shiki on first use
      body.innerHTML = '<span style="color:#666">Loading syntax highlighter...</span>';
      import('https://esm.sh/shiki@3.4.2').then(function(mod) {
        return mod.createHighlighter({ themes: ['github-dark'], langs: ['lean4'] });
      }).then(function(hl) {
        shikiHighlighter = hl;
        body.innerHTML = hl.codeToHtml(code, { lang: 'lean4', theme: 'github-dark' });
      }).catch(function() {
        // Fallback: plain pre
        body.innerHTML = '<pre style="color:#ccc;white-space:pre-wrap">' + esc(code) + '</pre>';
      });
    })
    .catch(function(err) {
      body.innerHTML = '<span style="color:var(--red)">' + esc(err.message) + '</span>';
    });
}

// Copy button handler
document.getElementById('lean-copy-btn').addEventListener('click', function() {
  var raw = document.getElementById('lean-file-body').getAttribute('data-raw');
  if (raw) {
    navigator.clipboard.writeText(raw).then(function() {
      var btn = document.getElementById('lean-copy-btn');
      btn.textContent = 'Copied!';
      btn.style.color = 'var(--green)';
      setTimeout(function() { btn.textContent = 'Copy'; btn.style.color = ''; }, 1500);
    });
  }
});

function renderLegend() {
  var legendEl = document.getElementById("legend");
  if (!legendEl) return;
  var html = '<div class="legend">';
  Object.keys(STATUS_COLORS).forEach(function(s) {
    var icon = STATUS_ICONS[s] || '\u25CF';
    html += '<div class="legend-item"><span style="color:'+STATUS_COLORS[s]+';font-size:11px">' + icon + '</span>'+s+'</div>';
  });
  html += '<div class="legend-item"><span style="color:#993556;font-size:9px;letter-spacing:-2px">\u25A1\u25A1</span>milestone</div>';
  html += '<div class="legend-item" style="margin-left:8px;color:#999">\\u2605 = difficulty</div>';
  html += '<div class="legend-item" style="color:#999">N sorry = open proofs</div>';
  html += '<div class="legend-item" style="margin-left:8px"><span style="display:inline-block;width:18px;height:2.5px;background:#3B82F6;border-radius:1px;vertical-align:middle"></span> critical path</div>';
  html += '<div class="legend-item"><span style="display:inline-block;width:18px;height:1.5px;background:#BA7517;border-radius:1px;vertical-align:middle"></span> selected</div>';
  html += '<div class="legend-item" style="margin-left:8px"><span style="display:inline-block;width:18px;height:1.5px;background:#D97706;border-radius:1px;vertical-align:middle;border-top:1px dashed #D97706"></span> audit gap</div>';
  html += '</div>';
  legendEl.innerHTML = html;
}


// ============================================================
// Live View
// ============================================================

var ICONS = {
  attempt:'\\u25b6', error:'\\u2717', insight:'\\u2726', proved:'\\u2713', stuck:'\\u23f8',
  code:'{ }', strategy:'\\u25ce', milestone:'\\u2605', build:'\\u2699',
  session_start:'\\u2192', session_end:'\\u25a1', note:'\\u00b7'
};
var TYPE_LABELS = {
  attempt:'attempt', error:'error', insight:'insight', proved:'proved',
  stuck:'stuck', code:'code', strategy:'strategy', milestone:'milestone',
  build:'build', session_start:'session', session_end:'done', note:'note'
};
var TYPE_COLORS = {
  proved:'var(--green)', error:'var(--red)', insight:'var(--purple)',
  milestone:'var(--coral)', strategy:'var(--pink)', attempt:'var(--blue)',
  stuck:'var(--amber)'
};

function renderLiveView() {
  if (!appData) return;
  var state = appData.state;
  var events = appData.events || [];
  var sessions = appData.sessions || [];
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var sorrys = db.sorrys || [];
  var evts = events.slice().reverse();

  var content = document.getElementById('content');
  var html = '<div class="live-container">';

  // Journal panel (left column)
  html += '<div class="main">';

  html += '<div class="journal-panel">'
    + '<div class="journal-header">Session journal</div>';
  if (sessions.length === 0) {
    html += '<div class="journal-empty">No sessions recorded yet.<br>Push via <code>POST /api/session</code></div>';
  } else {
    var revSessions = sessions.slice().reverse();
    html += revSessions.map(function(s, ri) {
      var isFirst = ri === 0;
      var sid = esc(String(s.id || s.session_id || '?'));
      var hasContent = !!(s.markdown);
      return '<div class="journal-entry' + (isFirst ? ' open' : '') + '" id="je-' + sid + '">'
        + '<div class="journal-entry-header" onclick="toggleJournal(&#39;' + sid + '&#39;)">'
        + '<span class="journal-chevron">&#9654;</span>'
        + '<span class="journal-id">#' + sid + '</span>'
        + '<span class="journal-goal-short">' + esc(s.goal || '') + '</span>'
        + '<span class="journal-meta">'
        + (s.sorrys_proved ? '<span class="journal-badge">' + s.sorrys_proved + ' proved</span>' : '')
        + '<span>' + relTime(s.timestamp) + '</span>'
        + '</span>'
        + '</div>'
        + '<div class="journal-content">'
        + (hasContent ? renderMd(s.markdown) : '<div style="color:var(--text3);font-size:10px">' + esc(s.summary || 'No content') + '</div>')
        + '</div>'
        + '</div>';
    }).join('');
  }
  html += '</div>';

  html += '<div class="feed">'
    + '<div class="feed-header">'
    + '<div class="feed-title">Live proof activity</div>'
    + '<div style="font-size:9px;color:var(--text3)">' + evts.length + ' events</div>'
    + '</div>'
    + (evts.length === 0 ? '<div class="empty">No activity yet. Start a Claude Code session and use <code>emit.sh</code> to push events.</div>' : '')
    + evts.slice(0, 100).map(function(e) {
        return '<div class="event ev-' + esc(e.type) + '">'
          + '<div class="event-top">'
          + '<div class="event-icon">' + (ICONS[e.type] || '\\u00b7') + '</div>'
          + '<div class="event-type" style="color:' + (TYPE_COLORS[e.type] || 'var(--text3)') + '">' + esc(TYPE_LABELS[e.type] || e.type) + '</div>'
          + (e.target ? '<div class="event-target">' + esc(e.target) + '</div>' : '')
          + '<div class="event-time">' + relTime(e.timestamp) + '</div>'
          + '</div>'
          + (e.message && e.type !== 'code' ? '<div class="event-message">' + esc(e.message) + '</div>' : '')
          + (e.type === 'code' && e.message ? '<div class="event-code">' + esc(e.message) + '</div>' : '')
          + (e.branch ? '<div class="event-branch">&#9095; ' + esc(e.branch) + ' ' + esc(e.git_hash || '') + '</div>' : '')
          + '</div>';
      }).join('')
    + '</div>';

  html += '</div>';


  html += '</div>';
  html += WHEELER_QUOTE;
  content.innerHTML = html;
}

// ============================================================
// Router & Navigation
// ============================================================

function navigateTo(viewId) {
  if (viewId === currentView) return;
  currentView = viewId;
  var pathMap = { graph: '/', live: '/live' };
  history.pushState({ view: viewId }, '', pathMap[viewId]);
  document.title = VIEW_TITLES[viewId] || 'PhysProof';
  renderHeader();
  renderStats();
  renderCurrentView();
}

function renderCurrentView() {
  if (currentView === 'graph') {
    renderGraphView();
  } else if (currentView === 'live') {
    renderLiveView();
  }
}

// Handle browser back/forward
window.addEventListener('popstate', function(e) {
  var viewId = 'graph';
  if (e.state && e.state.view) {
    viewId = e.state.view;
  } else {
    // Derive from current URL
    viewId = VIEW_IDS[window.location.pathname] || 'graph';
  }
  currentView = viewId;
  document.title = VIEW_TITLES[viewId] || 'PhysProof';
  renderHeader();
  renderStats();
  renderCurrentView();
});

// ============================================================
// Data fetching & initialization
// ============================================================

async function fetchData() {
  try {
    var resp = await fetch('/api/state');
    appData = await resp.json();

    // Merge API data into graph NODES
    if (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) {
      mergeApiData(appData.state.sorry_db.sorrys);
    }

    // Preserve scroll position and open journal entries across data refreshes
    var scrollY = window.scrollY;
    var openEntries = {};
    document.querySelectorAll('.journal-entry.open').forEach(function(el) {
      openEntries[el.id] = true;
    });
    renderHeader();
    renderStats();
    renderCurrentView();
    // Restore open journal entries
    Object.keys(openEntries).forEach(function(id) {
      var el = document.getElementById(id);
      if (el) el.classList.add('open');
    });
    window.scrollTo(0, scrollY);
  } catch (err) {
    document.getElementById('content').innerHTML =
      '<div class="error">Failed to load: ' + esc(err.message) + '</div>';
  }
}

function loadClaudeMd() {
  if (claudeMdLoaded) return;
  claudeMdLoaded = true;
  fetch("/api/claude-md").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("claude-md-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

// Determine initial view from URL
currentView = VIEW_IDS[window.location.pathname] || 'graph';
document.title = VIEW_TITLES[currentView] || 'PhysProof';

// Replace initial history state so popstate works correctly
history.replaceState({ view: currentView }, '', window.location.pathname);

// Initial render with loading state
renderHeader();
document.getElementById('content').innerHTML = '<div class="loading">Loading PhysProof state...</div>';

// Fetch data and render
fetchData();
loadClaudeMd();

// Periodic refresh — fetches data and re-renders current view
setInterval(fetchData, 30000);

// Re-render graph on resize (debounced)
var resizeTimer = null;
window.addEventListener('resize', function() {
  clearTimeout(resizeTimer);
  resizeTimer = setTimeout(function() {
    if (currentView === 'graph') renderGraph();
  }, 200);
});
</script>
</body>
</html>`;

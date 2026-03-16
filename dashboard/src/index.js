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
        const include = url.searchParams.get("include") || "";
        const wantSessions = include.includes("sessions");
        const wantEvents = include.includes("events");
        const fetches = [
          env.PHYSPROOF.get("current-state", "json"),
          wantSessions ? env.PHYSPROOF.get("sessions", "json") : Promise.resolve(null),
          env.PHYSPROOF.get("history", "json"),
          wantEvents ? env.PHYSPROOF.get("events", "json") : Promise.resolve(null),
          env.PHYSPROOF.get("last-sync"),
          env.PHYSPROOF.get("last-activity"),
        ];
        const [state, sessions, history, events, lastSync, lastActivity] = await Promise.all(fetches);
        const safeSessions = sessions || [];
        const safeHistory = history || [];
        const safeEvents = events || [];
        return Response.json({
          state: state || defaultState(),
          sessions: safeSessions.slice(-30),
          sessionCount: safeSessions.length,
          totalSessionProven: 0,
          history: safeHistory.slice(-100),
          events: safeEvents.slice(-200),
          lastSync,
          lastActivity,
        }, { headers: corsHeaders });
      }

      if (path === "/api/event" && request.method === "POST") {
        const authErr = checkAuth();
        if (authErr) return authErr;
        const eventBody = await request.text();
        if (eventBody.length > 100 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const event = JSON.parse(eventBody);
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
        const rawBody = await request.text();
        if (rawBody.length > 2 * 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = JSON.parse(rawBody);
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
        const rawBody = await request.text();
        if (rawBody.length > 2 * 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = JSON.parse(rawBody);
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
        if (!filePath || !/^PhysProof\/[\w/]+\.lean$/.test(filePath)) {
          return new Response("Invalid path", { status: 400, headers: corsHeaders });
        }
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
      const status = err instanceof SyntaxError ? 400 : 500;
      const message = err instanceof SyntaxError ? "Invalid JSON" : "Internal server error";
      return Response.json({ error: message }, { status, headers: corsHeaders });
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

// Logo SVG v3 (Wheeler U-loop + mass gap turnstile, refined geometry)
const LOGO_SVG = '<svg viewBox="0 0 81 117" width="66" height="95" fill="none" style="flex-shrink:0;overflow:visible">'
// Left vertical + right vertical
+ '<path d="M10 17V79" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M71 21V79" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
// Turnstile bars
+ '<path d="M10 49H30" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M51 49H71" stroke="#EEEEEE" stroke-width="7" stroke-linecap="square"/>'
// Filled dot (bit) and hollow dot (it)
+ '<path d="M10 20C15.5228 20 20 15.5228 20 10C20 4.47715 15.5228 0 10 0C4.47715 0 0 4.47715 0 10C0 15.5228 4.47715 20 10 20Z" fill="#EEEEEE"/>'
+ '<path d="M71 1.25C75.8325 1.25 79.75 5.16751 79.75 10C79.75 14.8325 75.8325 18.75 71 18.75C66.1675 18.75 62.25 14.8325 62.25 10C62.25 5.16751 66.1675 1.25 71 1.25Z" stroke="#EEEEEE" stroke-width="2.5"/>'
// 4-pointed star sparks in turnstile gap (hidden, animated by JS)
+ '<g id="logo-sparks" style="opacity:0">'
+ '<path d="M37 49C37 47.5 38 46 38 46C38 46 39 47.5 39 49C39 50.5 38 52 38 52C38 52 37 50.5 37 49Z" fill="#FF4444" class="logo-spark" style="transform-origin:38px 49px"/>'
+ '<path d="M40 47C40 45.8 41 44.5 41 44.5C41 44.5 42 45.8 42 47C42 48.2 41 49.5 41 49.5C41 49.5 40 48.2 40 47Z" fill="#FFCC00" class="logo-spark" style="transform-origin:41px 47px"/>'
+ '<path d="M43 49.5C43 48 44 46.5 44 46.5C44 46.5 45 48 45 49.5C45 51 44 52.5 44 52.5C44 52.5 43 51 43 49.5Z" fill="#3399FF" class="logo-spark" style="transform-origin:44px 49.5px"/>'
+ '<path d="M40 51C40 50 41 48.5 41 48.5C41 48.5 42 50 42 51C42 52 41 53.5 41 53.5C41 53.5 40 52 40 51Z" fill="#22DD77" class="logo-spark" style="transform-origin:41px 51px"/>'
+ '</g>'
// Striated rainbow arch — 6 concentric arcs
+ '<path d="M7 82C7 91.0174 10.5295 99.6654 16.8119 106.042C23.0944 112.418 31.6152 116 40.5 116C49.3848 116 57.9056 112.418 64.1881 106.042C70.4705 99.6654 74 91.0174 74 82" stroke="#FF4444" stroke-width="1.8"/>'
+ '<path d="M8 82C8 90.7521 11.4241 99.1458 17.519 105.335C23.614 111.523 31.8805 115 40.5 115C49.1195 115 57.386 111.523 63.481 105.335C69.5759 99.1458 73 90.7521 73 82" stroke="#FF8822" stroke-width="1.8"/>'
+ '<path d="M9 82C9 90.4869 12.3187 98.6263 18.2261 104.627C24.1335 110.629 32.1457 114 40.5 114C48.8543 114 56.8665 110.629 62.7739 104.627C68.6813 98.6263 72 90.4869 72 82" stroke="#FFCC00" stroke-width="1.8"/>'
+ '<path d="M10 82C10 90.2217 13.2134 98.1067 18.9332 103.92C24.6531 109.734 32.4109 113 40.5 113C48.5891 113 56.3469 109.734 62.0668 103.92C67.7866 98.1067 71 90.2217 71 82" stroke="#22DD77" stroke-width="1.8"/>'
+ '<path d="M11 82C11 89.9565 14.108 97.5871 19.6404 103.213C25.1727 108.839 32.6761 112 40.5 112C48.3239 112 55.8273 108.839 61.3596 103.213C66.892 97.5871 70 89.9565 70 82" stroke="#3399FF" stroke-width="1.8"/>'
+ '<path d="M12 82C12 89.6913 15.0027 97.0675 20.3475 102.506C25.6922 107.945 32.9413 111 40.5 111C48.0587 111 55.3078 107.945 60.6525 102.506C65.9973 97.0675 69 89.6913 69 82" stroke="#AA55FF" stroke-width="1.8"/>'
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
.detail-section-body { font-size: 11px; color: #999; line-height: 1.55; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
.detail-prose { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
.code-block { font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace; }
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
#wheeler-essay-modal .modal-body { white-space:normal; }
#wheeler-essay-modal h2 { margin:0 0 2px; }
#wheeler-essay-modal h3 { margin:0 0 4px; }
#wheeler-essay-modal p { margin:0 0 8px; }
#wheeler-essay-modal ol { margin-top:0; }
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

<div id="wheeler-essay-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content" style="max-width:700px">
    <button class="modal-close" onclick="document.getElementById('wheeler-essay-modal').style.display='none'">&times;</button>
    <div class="modal-body" style="font-size:12px;line-height:1.7">
      <h2 style="color:var(--amber);margin:0 0 2px">THE UNIVERSE AS A COMPUTER</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:8px">John Archibald Wheeler &middot; c. 1980?</div>
      <h3 style="margin:0 0 6px">Possible Meanings of the Metaphor</h3>
      <p style="color:var(--text2);font-size:11px;line-height:1.8;margin:0 0 10px"><em>NOTE: Such metaphors tend to be at once useful and misleading. They are understood only intuitively, vaguely, partially, ambiguously, and abstractly by their authors and users. They are apt to be polysemous&mdash;possessed of multiple and complex meanings, both relevant and irrelevant. Moreover, in the present instance the utilitarian and natural meaning of the very words universe and computer is unknown to an indefinite degree! Physicists who are trying to conceive a new cosmology based in part on the metaphor of the universe as a computer may find the following list clarifying, heuristic, provocative, useful for self-criticism or discussion, &amp;c. It is a partial list that needs to be extended, systematized, edited, explained, and illuminated by examples and corollaries.</em></p>
      <ol style="padding-left:20px;color:var(--text);margin-top:0">
        <li>May be more or less similar or identical to a Turing machine or serial computer, or be wholly or partly 1-dimensional.</li>
        <li>May comprise the equivalent of serial computers operating, either independently or interdependently, in a parallel array.</li>
        <li>May resemble more nearly a completely parallel computer whose elements are not sub-computers.</li>
        <li>May represent a hybrid serial and parallel computer.</li>
        <li>May represent a hierarchy, network, and/or series of many serial or parallel computers.</li>
        <li>May represent an infinite or finite set of computers.</li>
        <li>May represent a computer of infinite size, complexity, subdivisibility (componentry), age, lifespan, sophistication, perfection, power, connectivity, programming, knowledge, intelligence, dimensionality, activity, strangeness, and/or the like.</li>
        <li>May (or physics may) reduce to pure mathematics, numbers, or &lsquo;order&rsquo;.</li>
        <li>May use or reduce entirely to information, symbols, computer-like rules, states, decisions, operations, markers, pointers, arrays, structures, programs, sets, and/or the like.</li>
        <li>May be like a computer in being instructible and programmable&mdash;or re-instructible, re-programmable, controllable, and manipulable.</li>
        <li>May reduce to a computer at a higher, lower, or ultimate level (scale).</li>
        <li>May be treated as equivalent to a computer if the treatment is sufficiently elaborate, universal, clever, and/or absolute.</li>
        <li>May represent a set of (finitely or infinitely) homogeneous or heterogeneous computers.</li>
        <li>May represent a digital or binary computer.</li>
        <li>May represent an analogue computer of finite, infinite, or infinitesimal self-similarity.</li>
        <li>May be mechanical in the sense of being possessed of machinelike entities or phenomena&mdash;or of parts, operations, laws, &amp;c that are surprisingly or absolutely simple, regular, interchangeable, interlocking, perfect, universal, reliable, deterministic, knowable, predictable, finite, utilitarian, teleological, rational, constructible, symmetric, efficient, irreducible, repetitive, and/or the like.</li>
        <li>May behave like a computer on occasion or in special situations.</li>
        <li>May use a (central or omnipresent) model of itself.</li>
        <li>May be simulated by a computer with arbitrarily great accuracy.</li>
        <li>May represent a superficial pattern projected, in effect, on a background&mdash;or something like a program or simulation of a universe that is running on an independent and truly real computer but is not itself real or fundamental.</li>
        <li>All natural phenomena, entities, and systems (be they trees, rocks, molecules, bacteria, men, societies, rivers, stars, diseases, clouds, or whatever) may be computers or computer-like (have programs, perform computations, use circuitry, possess memory, use languages, process information, use Boolean logic, or the like).</li>
        <li>May be clock-like or use universally or locally synchronized parts or processes.</li>
        <li>All known laws may be controlled or created by higher laws (possibly arranged in a hierarchy or network).</li>
        <li>The universe or all physical phenomena may be reducible to computation or a single great calculation.</li>
        <li>May reduce to or be controlled by, or be expressible as, pure (Boolean or non-Boolean) logic.</li>
        <li>May be a mind, mind-like, or thought-like, or be reducible to or treatable by pure thought.</li>
        <li>May possess a (finite or infinite) computer-like or other memory; or memories and memory processes may exist in all natural phenomena (trees, rocks, genomes, &amp;c).</li>
        <li>May wholly or in part consist of cellular automata, or be a single great or infinite cellular automaton.</li>
        <li>Physical processes, phenomena, entities, events, quantities, laws, states, and relationships (such as apparent movement, mass, fundamental physical constants, particle populations, 3-space, spacetime, volcanoes, and ocean waves) may be representational, programmatic, or computational illusions&mdash;or be infinitely ambiguous&mdash;rather than truly fundamental or real; and per se, may be alterable or transcendable by gaining knowledge of and control over their &lsquo;programs&rsquo; or an equivalent. Put otherwise, all phenomena, &amp;c may appear or behave as they do because of internal programs, self-models, rules, or computation to which man can gain access.</li>
        <li>May be a lattice&mdash;or spacetime may be wholly quantized.</li>
        <li>All quantum numbers may reduce to a single quantum number.</li>
        <li>May essentially represent but a single, individual particle, event, or computer (that somehow generates the illusion of a multifarious world); or a single iterative or recursive operation repeating itself forever or toward a finite future destiny.</li>
        <li>May represent more or less homogeneous or heterogeneous iterative or recursive processes, entities, phenomena, laws, quanta, measurements, disturbances, &amp;c.</li>
        <li>It may be possible to show that information and computation are fundamentally indistinguishable and hence equivalent, or that all of the following must in a similar way be equivalent: information, computation, energy, mass, space, time, and/or the like.</li>
        <li>May be an asynchronous computer (computer with asynchronous parts).</li>
        <li>May be a computer that functions statistically and indeterministically.</li>
        <li>May be more or less lifelike (possessed of biological features such as homeostasis, growth, self-reproduction, self-evolution, competition, purpose, or memory).</li>
        <li>As science progresses and becomes more complex, difficult, mathematical, and abstract, reliance on the computer may become total; and this may make a purely computational representation of the universe expedient, and justify present-day steps in that direction.</li>
        <li>No one knows how simple, powerful, universal, natural, and/or complex computers might ultimately become&mdash;and it might be in these ultimate senses that the universe is or resembles a &lsquo;computer&rsquo;. (It might even be possible to devise revolutionary types of computers by studying and applying computational or computer-like properties of the universe.)</li>
        <li>May function in ways similar or identical to such computer or mental processes as generalization, recognition, categorization, error correction, time sequence retention, induction, symbolic logic, analogical reasoning, and/or the like.</li>
        <li>May use holonomical memory, correlations, or laws, something like a computer&rsquo;s content-addressable memory, and/or the like.</li>
        <li>May represent an anastomotic network of everywhere diverging, converging, and interacting causes and effects, and in this way resemble a computer&rsquo;s structure and functioning.</li>
        <li>May be in some profound sense a function of the mind, and hence half-mental; or respond in entirely different ways dependent on how it is &lsquo;addressed&rsquo;.</li>
        <li>Local phenomena may be controlled from a distance or by larger systems.</li>
        <li>May represent a great hierarchical network of specialized &lsquo;administrators&rsquo; or &lsquo;administrative&rsquo; processes, functions, systems, laws, constraints, &amp;c. Also, may contain things analogous to questions, answers, experiments, orders, requests, negotiations, conversations, messages, traffic cops, supervisors, inspectors, translators, arbitrators, pioneers, &amp;c.</li>
        <li>May be totally finitistic&mdash;or finite everywhere and in every way.</li>
        <li>May be &lsquo;centralized&rsquo; and &lsquo;centralistically&rsquo; controlled.</li>
        <li>All that exists in the universe (including relationships, entities, interactions, laws, &amp;c that are conventionally thought of as being inert, static, or time-invariant) may in fact be time-asymmetric or an uninterrupted process of change or of cosmoplastic or cosmopoietic interadjustments and interchanges; in this &lsquo;everywhere-always-novel universe&rsquo; work and information-processing could be omnipresent and quintessential.</li>
      </ol>
    </div>
  </div>
</div>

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
function renderInline(s) {
  var h = esc(s);
  h = h.replace(/\\[([^\\]]+)\\]\\((https?:\\/\\/[^)]+)\\)/g, '<a href="$2" target="_blank" rel="noopener" style="color:inherit;text-decoration:underline;text-underline-offset:2px">$1</a>');
  h = h.replace(/\\*\\*([^*]+)\\*\\*/g, '<strong>$1</strong>');
  return h;
}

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
      + ''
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
// Graph data — layout, fallbacks & node builder
// ============================================================

// Layout coordinates (rendering concern only — kept in dashboard)
var NODE_LAYOUT = {
  bf_syntax:{x:0,y:-3.5}, bf_interpreter:{x:1,y:-3.5}, bf_gap_detector:{x:2,y:-3.5},
  bf_turing_complete:{x:1,y:-2.9}, bf_gap_correctness:{x:3,y:-3.5}, bf_it_from_bit:{x:4,y:-3.5},
  bf_bridge:{x:5,y:-3.5},
  units:{x:0,y:0}, phys_constants:{x:0,y:0.6}, convention:{x:0,y:1.2},
  unbounded_basic:{x:1,y:0}, adjoint:{x:2,y:0}, spectrum:{x:3,y:0},
  pvm_bridge:{x:4,y:0}, spectral_measure:{x:5,y:0}, spectral_thm:{x:6,y:0},
  stones_thm:{x:7,y:0}, semigroup:{x:1,y:0.6},
  schwartz:{x:3,y:1.3}, tempered_dist:{x:4,y:1.3}, ovd:{x:5.5,y:1.3},
  gaussian:{x:1,y:1.3}, refl_pos:{x:2,y:1.3}, poincare:{x:0,y:1.9},
  matrix_lie:{x:0,y:3}, compact_simple:{x:1,y:3}, representations:{x:1,y:4},
  principal_bundle:{x:2,y:3}, connection:{x:3,y:3}, curvature:{x:4,y:3},
  associated_bundle:{x:2,y:4}, gauge_transform:{x:3,y:4}, hodge:{x:4,y:4},
  ym_action:{x:5,y:3}, ym_equations:{x:6,y:3},
  lagrangian:{x:0,y:5}, hamiltonian:{x:1,y:6}, noether:{x:2,y:5}, maxwell:{x:5,y:5},
  hilbert_qm:{x:6,y:6}, schrodinger:{x:7,y:5.5}, harmonic_osc:{x:7,y:6},
  wightman:{x:2,y:5.5}, mass_gap_def:{x:3,y:6.5},
  os_axioms:{x:0,y:5.5}, os_recon:{x:1,y:6.5}, haag_kastler:{x:0,y:6.5},
  fock:{x:5,y:5.5}, free_field:{x:4,y:5.5}, epstein_glaser:{x:5,y:6.5},
  lattice:{x:0,y:8}, wilson:{x:1,y:8}, transfer:{x:2,y:8},
  lattice_gap:{x:3,y:8}, continuum:{x:4.5,y:8},
  mass_gap_lattice:{x:5.5,y:8}, mass_gap_os:{x:6.5,y:8},
  crystal_lattice:{x:8,y:0}, tight_binding:{x:9,y:0}, bloch_theory:{x:10,y:0},
  band_gap:{x:11,y:0}, corr_decay:{x:8,y:0.6},
  gap_undecidability:{x:7.5,y:8},
  ym_mass_gap:{x:3,y:9.5}, spectral_hierarchy:{x:9,y:9.5},
  leandojo_audit:{x:5.5,y:10.3},
  clustering:{x:1,y:10.3}, stress_tensor:{x:2.2,y:10.3},
  local_op_assign:{x:3.4,y:10.5}, short_distance:{x:5.5,y:11.2},
  ope:{x:6.7,y:10.3}, finite_mass:{x:4.5,y:11.2}
};

// Fallback nodes for planned files not yet in source.
var FALLBACK_NODES = [
  { id:"pvm_bridge", label:"PVM Bridge", phase:1, status:"planned", difficulty:"very-hard", blocks:["spectral_measure"], blockedBy:["spectrum"], sorry:0, file:"Analysis/SpectralTheory/PVMBridge.lean", milestone:true, desc:"Bridge between Mathlib CFC and projection-valued measures", relevance:"Mathlib has CFC but NOT PVMs.", diffRationale:"500-1500 lines.", ref:"Reed & Simon Vol. I, Ch. VII", url:"https://en.wikipedia.org/wiki/Projection-valued_measure" },
  { id:"schwartz", label:"Schwartz Space", phase:1, status:"planned", difficulty:"medium", blocks:["tempered_dist"], blockedBy:[], sorry:0, file:"Analysis/Distribution/SchwartzSpace.lean", desc:"Rapidly decreasing smooth functions", relevance:"Test function space for tempered distributions.", diffRationale:"Mathlib HAS SchwartzSpace.", ref:"Rudin Ch. 7", url:"https://en.wikipedia.org/wiki/Schwartz_space" },
  { id:"tempered_dist", label:"Tempered Distributions", phase:1, status:"planned", difficulty:"hard", blocks:["ovd"], blockedBy:["schwartz"], sorry:0, file:"Analysis/Distribution/TemperedDistribution.lean", desc:"Continuous linear functionals on Schwartz space", relevance:"Quantum fields are operator-valued tempered distributions.", diffRationale:"Nuclear topology needed.", ref:"Reed & Simon Vol. I, Ch. V", url:"https://en.wikipedia.org/wiki/Distribution_(mathematics)" },
  { id:"ovd", label:"Op-Valued Distributions", phase:1, status:"planned", difficulty:"very-hard", blocks:["wightman"], blockedBy:["stones_thm","tempered_dist"], sorry:0, file:"Analysis/Distribution/OperatorValuedDistribution.lean", desc:"Maps from test functions to operators", relevance:"Quantum fields ARE OVDs.", diffRationale:"No proof assistant has formalized OVDs.", ref:"Streater & Wightman, Ch. 3", url:"https://en.wikipedia.org/wiki/Wightman_axioms" },
  { id:"gaussian", label:"Gaussian Measures", phase:1, status:"planned", difficulty:"hard", blocks:["refl_pos"], blockedBy:[], sorry:0, file:"Analysis/FunctionalIntegral/GaussianMeasure.lean", desc:"Probability measures on infinite-dimensional spaces", relevance:"Path integral foundation.", diffRationale:"Degenne has Gaussian measures in Lean4.", ref:"Glimm & Jaffe, Ch. 3", url:"https://en.wikipedia.org/wiki/Gaussian_measure" },
  { id:"refl_pos", label:"Reflection Positivity", phase:1, status:"planned", difficulty:"hard", blocks:["os_axioms"], blockedBy:["gaussian"], sorry:0, file:"Analysis/FunctionalIntegral/ReflectionPositivity.lean", desc:"Euclidean time reflection symmetry", relevance:"Key OS axiom.", diffRationale:"No formalization exists.", ref:"Osterwalder & Schrader (1973)", url:"https://en.wikipedia.org/wiki/Schwinger_function" },
  { id:"poincare", label:"Poincar\u00e9 Group", phase:1, status:"planned", difficulty:"hard", blocks:["wightman"], blockedBy:[], sorry:0, file:"Physics/QFT/Axioms/PoincareGroup.lean", desc:"Semidirect product R4 x| SO+(1,3)", relevance:"Wightman axiom W2.", diffRationale:"PhysLean has Lorentz but not Poincare.", ref:"Weinberg Vol. I", url:"https://en.wikipedia.org/wiki/Poincar%C3%A9_group" },
  { id:"hodge", label:"Hodge Star", phase:2, status:"planned", difficulty:"medium", blocks:["ym_action"], blockedBy:[], sorry:0, file:"Geometry/Riemannian/HodgeStar.lean", desc:"Hodge dual maps k-forms to (n-k)-forms", relevance:"Essential for YM action.", diffRationale:"Mathlib has no Hodge star.", ref:"Nakahara Ch. 7.9", url:"https://en.wikipedia.org/wiki/Hodge_star_operator" },
  { id:"epstein_glaser", label:"Epstein-Glaser", phase:3, status:"planned", difficulty:"very-hard", blocks:[], blockedBy:[], sorry:0, file:"Physics/QFT/Renormalization/EpsteinGlaser.lean", desc:"Causal perturbation theory", relevance:"Rigorous renormalization.", diffRationale:"Requires wavefront set analysis.", ref:"Epstein & Glaser (1973)", url:"https://en.wikipedia.org/wiki/Causal_perturbation_theory" },
  { id:"lattice", label:"Lattice Gauge Theory", phase:4, status:"planned", difficulty:"hard", blocks:["wilson"], blockedBy:[], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", desc:"Gauge theory on discrete lattice", relevance:"Non-perturbative regularization.", diffRationale:"Requires lattice infrastructure.", ref:"Wilson (1974)", url:"https://en.wikipedia.org/wiki/Lattice_gauge_theory" },
  { id:"wilson", label:"Wilson Action", phase:4, status:"planned", difficulty:"medium", blocks:["transfer"], blockedBy:["lattice"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", desc:"Lattice action using plaquettes", relevance:"Standard discretization.", diffRationale:"Finite sum of traces.", ref:"Wilson (1974)", url:"https://en.wikipedia.org/wiki/Wilson_action" },
  { id:"transfer", label:"Transfer Matrix", phase:4, status:"planned", difficulty:"hard", blocks:["lattice_gap"], blockedBy:["wilson"], sorry:0, file:"Physics/QFT/Constructive/TransferMatrix.lean", desc:"Connects Euclidean lattice to Hamiltonian", relevance:"Mass gap = -log(lambda1/lambda0).", diffRationale:"Requires lattice Hilbert space.", ref:"Kogut & Susskind (1975)", url:"https://en.wikipedia.org/wiki/Transfer-matrix_method" },
  { id:"lattice_gap", label:"Lattice Mass Gap", phase:4, status:"planned", difficulty:"hard", blocks:["continuum"], blockedBy:["transfer","corr_decay"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", milestone:true, desc:"Spectral gap of transfer matrix", relevance:"Stepping stone.", diffRationale:"Requires cluster expansions.", ref:"Balaban (1984-1989)", url:"https://en.wikipedia.org/wiki/Lattice_gauge_theory" },
  { id:"continuum", label:"Continuum Limit", phase:4, status:"planned", difficulty:"very-hard", blocks:["ym_mass_gap"], blockedBy:["lattice_gap","os_recon"], sorry:0, file:"Physics/QFT/Constructive/ContinuumLimit.lean", desc:"Lattice spacing a -> 0", relevance:"THE core challenge.", diffRationale:"~500 pages of analysis.", ref:"Balaban (1989)", url:"https://en.wikipedia.org/wiki/Continuum_limit" },
  { id:"leandojo_audit", label:"LeanDojo Audit", phase:5, status:"done", difficulty:"easy", blocks:["clustering","stress_tensor","local_op_assign","short_distance","ope","finite_mass"], blockedBy:[], sorry:0, file:"Audit/LeanDojo/Comparison.lean", audit:true, desc:"PhysProof vs LeanDojo comparison", relevance:"Identifies 7 gaps.", diffRationale:"Complete.", ref:"LeanDojo (2025)", url:"https://github.com/lean-dojo/LeanMillenniumPrizeProblems" },
  { id:"clustering", label:"Clustering Property", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Correlation decay from mass gap", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"stress_tensor", label:"Stress-Energy Tensor", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Conserved T_uv", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"local_op_assign", label:"Local Operator Map", phase:5, status:"planned", difficulty:"hard", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Gauge-invariant polynomials to operators", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"short_distance", label:"Short-Distance Agreement", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Match perturbative predictions", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"ope", label:"Operator Product Expansion", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"OPE with finite coefficients", ref:"Wilson (1969)", url:"https://en.wikipedia.org/wiki/Operator_product_expansion" },
  { id:"finite_mass", label:"Finite Mass (m < \u221e)", phase:5, status:"planned", difficulty:"easy", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Targets/YangMillsMassGap.lean", audit:true, desc:"Mass gap is finite", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" }
];

var NODES = [];

function buildNodes(apiNodes, sorrys) {
  var nodeMap = {};
  if (apiNodes && apiNodes.length) {
    apiNodes.forEach(function(n) {
      var node = {};
      Object.keys(n).forEach(function(k) { node[k] = n[k]; });
      node.file = (node.file || "").replace(/^PhysProof\\//, "");
      node.sorry = node.sorry || 0;
      node.status = node.status || "open";
      node.phase = node.phase || 0;
      node.blocks = node.blocks || [];
      node.blockedBy = node.blockedBy || [];
      nodeMap[node.id] = node;
    });
  }
  FALLBACK_NODES.forEach(function(n) {
    if (!nodeMap[n.id]) {
      var node = {};
      Object.keys(n).forEach(function(k) { node[k] = n[k]; });
      nodeMap[n.id] = node;
    }
  });
  Object.keys(nodeMap).forEach(function(id) {
    var layout = NODE_LAYOUT[id];
    if (layout) { nodeMap[id].x = layout.x; nodeMap[id].y = layout.y; }
  });
  NODES = [];
  Object.keys(nodeMap).forEach(function(id) { NODES.push(nodeMap[id]); });
  if (sorrys && sorrys.length) { mergeApiData(sorrys); }
  EDGES = [];
  NODES.forEach(function(n) {
    (n.blocks || []).forEach(function(tid) { EDGES.push({ from: n.id, to: tid }); });
  });
  CRITICAL_NODES = {};
  CRITICAL_PATH.forEach(function(id) { CRITICAL_NODES[id] = true; });
  CRITICAL_PATH_ITFROMBIT.forEach(function(id) { CRITICAL_NODES[id] = true; });
  AUDIT_NODES = {};
  NODES.forEach(function(n) { if (n.audit) AUDIT_NODES[n.id] = true; });
}

// Critical path definitions
var CRITICAL_PATH = ["unbounded_basic","adjoint","spectrum","pvm_bridge","spectral_measure","spectral_thm","stones_thm","ovd","wightman","ym_mass_gap"];
var CRITICAL_PATH_ITFROMBIT = ["bf_syntax","bf_interpreter","bf_gap_detector","bf_gap_correctness","bf_it_from_bit","bf_bridge","ym_mass_gap"];
var CRITICAL_EDGES = {};
for (var ci = 0; ci < CRITICAL_PATH.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH[ci] + "->" + CRITICAL_PATH[ci+1]] = true;
}
for (var ci = 0; ci < CRITICAL_PATH_ITFROMBIT.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH_ITFROMBIT[ci] + "->" + CRITICAL_PATH_ITFROMBIT[ci+1]] = true;
}
CRITICAL_EDGES["spectral_measure->bf_bridge"] = true;
var CRITICAL_NODES = {};
var AUDIT_NODES = {};
var EDGES = [];

var DIFF_STARS = {
  millennium: "\u2605\u2605\u2605\u2605\u2605",
  "very-hard": "\u2605\u2605\u2605\u2605",
  hard: "\u2605\u2605\u2605",
  medium: "\u2605\u2605",
  easy: "\u2605",
};

// ============================================================
// Markdown renderer (for CLAUDE.md modal and lessons)
// ============================================================

function renderMd(src) {
  var lines = (src||"").split("\\n"), out = [], inCode = false, inList = false, listTag = "", paraLines = [];
  function flushPara() {
    if (paraLines.length > 0) {
      out.push('<p style="margin:6px 0;color:#bbb;line-height:1.6">' + inlineMd(paraLines.join(" ")) + "</p>");
      paraLines = [];
    }
  }
  for (var i = 0; i < lines.length; i++) {
    var L = lines[i];
    if (L.match(/^\`\`\`/)) {
      flushPara();
      if (inCode) { out.push("</code></pre>"); inCode = false; }
      else { if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<pre style="background:#1a1a1a;border:1px solid #333;border-radius:4px;padding:8px;overflow-x:auto;font-size:11px;line-height:1.5;margin:6px 0" class="code-block"><code>'); inCode = true; }
      continue;
    }
    if (inCode) { out.push(esc(L) + "\\n"); continue; }
    if (!L.trim()) { flushPara(); if (inList) { out.push("</" + listTag + ">"); inList = false; } continue; }
    var hm = L.match(/^(#{1,6})\\s+(.*)/);
    if (hm) {
      flushPara();
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      var hl = hm[1].length, sz = [16,14,13,12,11,11][hl-1];
      var mt = hl <= 2 ? 14 : 10;
      out.push('<div style="font-size:'+sz+'px;font-weight:600;color:#eee;margin:'+mt+'px 0 4px">' + inlineMd(hm[2]) + "</div>");
      continue;
    }
    if (L.match(/^\\s*[-*+]\\s/)) {
      flushPara();
      if (!inList || listTag !== "ul") { if (inList) out.push("</" + listTag + ">"); out.push('<ul style="margin:4px 0 4px 16px;color:#bbb">'); inList = true; listTag = "ul"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*[-*+]\\s+/, "")) + "</li>");
      continue;
    }
    var olm = L.match(/^\\s*\\d+[.)]\\s/);
    if (olm) {
      flushPara();
      if (!inList || listTag !== "ol") { if (inList) out.push("</" + listTag + ">"); out.push('<ol style="margin:4px 0 4px 16px;color:#bbb">'); inList = true; listTag = "ol"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*\\d+[.)]\\s+/, "")) + "</li>");
      continue;
    }
    if (L.match(/^>/)) {
      flushPara();
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      out.push('<div style="border-left:3px solid #333;padding-left:10px;color:#999;margin:4px 0">' + inlineMd(L.replace(/^>+\\s?/, "")) + "</div>");
      continue;
    }
    if (L.match(/^[-*_]{3,}\\s*$/)) { flushPara(); if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<hr style="border:none;border-top:1px solid #333;margin:8px 0">'); continue; }
    if (inList) { flushPara(); out.push("</" + listTag + ">"); inList = false; }
    // Accumulate consecutive text lines into a paragraph
    paraLines.push(L);
  }
  flushPara();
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
    + '<a href="#" onclick="document.getElementById(\\u0027claude-md-modal\\u0027).style.display=\\u0027flex\\u0027;return false" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;border-radius:3px;border:1.5px solid transparent;background:linear-gradient(var(--bg),var(--bg)) padding-box,linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF) border-box;letter-spacing:0.5px;margin-top:-8px;position:relative;z-index:1;display:inline-block"><span style="background:linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text">CLAUDE.md</span></a>'
    + '<a href="https://git.sr.ht/~thisness-us/PhysProof-alpha" target="_blank" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;letter-spacing:0.5px;margin-top:2px;display:inline-flex;align-items:center;gap:3px;color:#999"><svg width=10 height=10 viewBox="0 0 16 16" style="vertical-align:middle"><circle cx=8 cy=8 r=7 fill=none stroke=currentColor stroke-width=2></circle></svg>sr.ht</a>'
    + '</div>'
    + '<div>'
    + '<h1 style="display:flex;align-items:flex-start;gap:2px"><a href="#" onclick="openLeanFile(\\u0027PhysProof.lean\\u0027);return false" style="color:inherit;text-decoration:none">PhysProof</a><span class="alffa-wrap" id="alffa-wrap" style="margin-top:-2px">${ALFFA_SVG}</span></h1>'
    + '<div class="pp-subtitle">Formalizing foundational physics in <a href="#" onclick="document.getElementById(\\u0027wheeler-essay-modal\\u0027).style.display=\\u0027flex\\u0027;return false" style="color:inherit;text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;text-decoration-color:#666">computational</a> type theory <span class="strachey-wrap" id="strachey-wrap"><span class="strachey-dots">&middot;&middot;&middot;</span><div class="strachey-tooltip" id="strachey-tooltip"><button class="tooltip-close" id="strachey-tooltip-close">&times;</button>&ldquo;It has long been my personal view that the separation of practical and theoretical work is artificial and injurious. Much of the practical work done in computing, both in software and in hardware design, is unsound and clumsy because the people who do it have not any clear understanding of the fundamental design principles of their work. Most of the abstract mathematical and theoretical work is sterile because it has no point of contact with real computing. One of the central aims of the Programming Research Group as a teaching and research group has been to set up an atmosphere in which this separation cannot happen.&rdquo;<div class="strachey-attr">&mdash; <a href="https://www.cs.ox.ac.uk/activities/concurrency/courses/stracheys.html" target="_blank">Christopher Strachey</a></div></div></span> toward a tractable, constructive \\u201cit from bit\\u201d</div>'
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

  // ── All stats from .sorry-db (single source of truth, generated by sorry-scan.sh) ──
  var apiStats = st || {};
  var provenCount = apiStats.done || 0;
  var readyCount = apiStats.ready || 0;
  var blockedCount = apiStats.blocked || 0;
  var stuckCount = apiStats.stuck || 0;
  var inProgressCount = apiStats.in_progress || 0;
  var totalOpen = apiStats.total || 0;
  var totalAllSorry = totalOpen + provenCount;
  var pct = totalAllSorry > 0 ? Math.round(provenCount / totalAllSorry * 100) : 0;

  // Session count: highest session ID from journals (handles gaps like missing session-010)
  var sessionsList = appData.sessions || [];
  var sessionCount = appData.sessionCount || 0;
  sessionsList.forEach(function(s) {
    var sid = parseInt(s.session_id || s.id || '0', 10);
    if (sid > sessionCount) sessionCount = sid;
  });

  // Milestones counted from NODES (curated designation, not in sorry-db)
  var milestones = 0, milestoneDone = 0;
  NODES.forEach(function(n) { if (n.milestone) { milestones++; if (n.status === "done") milestoneDone++; } });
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

  // Phase progress: read from sorry_db.stats.phases (authoritative, computed by sorry-scan.sh)
  var phaseStats = {};
  for (var pp = 0; pp <= 5; pp++) phaseStats[pp] = { total: 0, done: 0 };
  var _db = (appData && appData.state && appData.state.sorry_db) || {};
  var apiPhases = ((_db.stats || {}).phases) || {};
  if (Object.keys(apiPhases).length > 0) {
    for (var pp = 0; pp <= 5; pp++) {
      var ap = apiPhases[String(pp)] || {};
      phaseStats[pp].done = ap.done_tokens || 0;
      phaseStats[pp].total = (ap.open_tokens || 0) + (ap.done_tokens || 0);
    }
  } else {
    // Fallback: compute from NODES if sorry-db has no phase stats yet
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
  var nref = n;  // metadata now on node itself (from @dashboard blocks)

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


  // Description card — always shown
  if (nref && nref.desc) {
    html += '<div class="detail-prose" style="margin-bottom:12px;padding:8px 10px;border-radius:4px;background:#1a1a1a;border:1px solid #2a2a2a">';
    html += '<div style="font-size:11px;color:#ccc;line-height:1.55">'+renderInline(nref.desc)+'</div>';
    html += '</div>';
  }

  // Why this matters
  if (nref && nref.relevance) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--amber)">Why this matters</div>';
    html += '<div class="detail-section-body">'+renderInline(nref.relevance)+'</div>';
    html += '</div>';
  }

  // Why <difficulty>
  if (nref && nref.diffRationale) {
    var diffColors = { millennium:"#993556", "very-hard":"#E24B4A", hard:"#BA7517", medium:"#5b9bd5", easy:"#1D9E75" };
    var dc = diffColors[n.difficulty] || "#999";
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:'+dc+'">Why '+esc(n.difficulty)+'</div>';
    html += '<div class="detail-section-body">'+renderInline(nref.diffRationale)+'</div>';
    html += '</div>';
  }

  // Body — full markdown documentation from @dashboard block
  if (nref && nref.body) {
    html += '<div class="detail-section" style="margin-bottom:12px">';
    html += '<div class="detail-section-title" style="color:#888">Documentation</div>';
    html += '<div class="detail-prose" style="font-size:11px;line-height:1.6">'+renderMd(nref.body)+'</div>';
    html += '</div>';
  }

  // Dependencies
  if (blockedByNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--red)">Blocked by</div>';
    blockedByNodes.forEach(function(bn) {
      html += '<div class="dep-item">';
      html += '<span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> ';
      html += '<a href="#" class="dep-nav-link" data-node-id="'+esc(bn.id)+'" style="color:var(--text2);text-decoration:none;border-bottom:1px dashed #333">'+esc(bn.label)+'</a>';
      if (bn.sorry > 0) html += ' <span style="font-size:8px;color:#666">('+bn.sorry+' sorry'+(bn.sorry!==1?'s':'')+')</span>';
      html += '</div>';
    });
    html += '</div>';
  }

  if (blocksNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--green)">Unblocks</div>';
    blocksNodes.forEach(function(bn) {
      html += '<div class="dep-item">';
      html += '<span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> ';
      html += '<a href="#" class="dep-nav-link" data-node-id="'+esc(bn.id)+'" style="color:var(--text2);text-decoration:none;border-bottom:1px dashed #333">'+esc(bn.label)+'</a>';
      if (bn.sorry > 0) html += ' <span style="font-size:8px;color:#666">('+bn.sorry+' sorry'+(bn.sorry!==1?'s':'')+')</span>';
      html += '</div>';
    });
    html += '</div>';
  }

  // References — unified: primary source (ref/url) + research links
  var hasRef = nref && nref.ref;
  var hasLinks = nref && nref.links && nref.links.length > 0;
  if (hasRef || hasLinks) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:#888">References</div>';
    // Primary source reference
    if (hasRef) {
      html += '<div class="detail-link">';
      html += '<span class="detail-link-badge" style="background:#2a2a1a;color:#dbbb5b">source</span>';
      if (nref.url) {
        html += '<a href="'+nref.url+'" target="_blank" rel="noopener">'+esc(nref.ref)+'</a>';
      } else {
        html += '<span style="color:var(--amber)">'+esc(nref.ref)+'</span>';
      }
      html += '</div>';
    }
    // Additional research links
    if (hasLinks) {
      nref.links.forEach(function(link) {
        html += '<div class="detail-link">';
        html += '<span class="detail-link-badge '+esc(link.type)+'">'+esc(link.type)+'</span>';
        html += '<a href="'+link.url+'" target="_blank" rel="noopener">'+esc(link.title)+'</a>';
        html += '</div>';
      });
    }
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
          html += '<div style="font-size:9px;color:var(--text2);line-height:1.5;margin-top:2px">'+renderInline(s.description)+'</div>';
        }

        // Strategy
        if (s.strategy) {
          html += '<div style="font-size:9px;color:#22DD77;line-height:1.4;margin-top:4px"><span style="font-weight:600;color:#22DD77aa">Strategy:</span> '+renderInline(s.strategy)+'</div>';
        }

        // Reference
        if (s.reference) {
          html += '<div style="font-size:9px;color:var(--amber);line-height:1.4;margin-top:2px"><span style="font-weight:600;color:#BA7517aa">Ref:</span> '+renderInline(s.reference)+'</div>';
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

  // Bind dependency navigation links
  panel.querySelectorAll('.dep-nav-link').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.preventDefault();
      var nodeId = el.getAttribute('data-node-id');
      var target = NODES.find(function(n) { return n.id === nodeId; });
      if (target) {
        selectedNode = target;
        renderDetail();
        renderGraph();
      }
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
        + ''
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
    var resp = await fetch('/api/state?include=sessions,events');
    appData = await resp.json();

    // Build NODES from API @dashboard data + fallbacks + layout
    var sdb = (appData && appData.state && appData.state.sorry_db) || {};
    buildNodes(sdb.nodes || [], sdb.sorrys || []);

    // Preserve scroll position and open journal entries across data refreshes
    var scrollY = window.scrollY;
    var openEntries = {};
    document.querySelectorAll('.journal-entry.open').forEach(function(el) {
      openEntries[el.id] = true;
    });
    var journalPanel = document.querySelector('.journal-panel');
    var journalScrollTop = journalPanel ? journalPanel.scrollTop : 0;
    renderHeader();
    renderStats();
    renderCurrentView();
    // Restore open journal entries
    Object.keys(openEntries).forEach(function(id) {
      var el = document.getElementById(id);
      if (el) el.classList.add('open');
    });
    window.scrollTo(0, scrollY);
    // Restore journal panel internal scroll position
    var restoredPanel = document.querySelector('.journal-panel');
    if (restoredPanel) restoredPanel.scrollTop = journalScrollTop;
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

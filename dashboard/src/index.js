// PhysProof Dashboard — Cloudflare Worker
// Serves three views and accepts sync from local Claude Code sessions.
//
// Views:
//   GET  /              → dependency graph (master view)
//   GET  /table         → sorry database table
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

    try {
      // === API Routes ===

      if (path === "/api/state") {
        const state = await env.PHYSPROOF.get("current-state", "json");
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        const history = await env.PHYSPROOF.get("history", "json") || [];
        const events = await env.PHYSPROOF.get("events", "json") || [];
        return Response.json({
          state: state || defaultState(),
          sessions: sessions.slice(-10),
          history: history.slice(-100),
          events: events.slice(-200),
          lastSync: await env.PHYSPROOF.get("last-sync"),
        }, { headers: corsHeaders });
      }

      if (path === "/api/event" && request.method === "POST") {
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
        }
        const event = await request.json();
        event.received_at = new Date().toISOString();
        const events = await env.PHYSPROOF.get("events", "json") || [];
        events.push(event);
        await env.PHYSPROOF.put("events", JSON.stringify(events.slice(-500)));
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
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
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
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
        }
        const body = await request.json();
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        sessions.push({
          id: body.session_id || sessions.length + 1,
          summary: body.summary || "",
          goal: body.goal || "",
          result: body.result || "",
          sorrys_proved: body.sorrys_proved || 0,
          timestamp: new Date().toISOString(),
        });
        await env.PHYSPROOF.put("sessions", JSON.stringify(sessions.slice(-100)));
        return Response.json({ ok: true }, { headers: corsHeaders });
      }

      if (path === "/api/claude-md") {
        const claudeMd = await env.PHYSPROOF.get("claude-md") || "No CLAUDE.md synced yet.";
        return new Response(claudeMd, { headers: { ...corsHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      // === Dashboard Views ===

      if (path === "/" || path === "/index.html") {
        return new Response(GRAPH_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      if (path === "/table") {
        return new Response(TABLE_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      if (path === "/live") {
        return new Response(LIVE_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      return new Response("Not found", { status: 404 });

    } catch (err) {
      return Response.json({ error: err.message }, { status: 500, headers: corsHeaders });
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

// ============================================================
// Shared JS — injected into all three views
// ============================================================

const SHARED_JS = `
var STATUS_COLORS = {
  done: "#1D9E75", ready: "#BA7517", open: "#888780",
  blocked: "#5F5E5A", stuck: "#E24B4A", "in-progress": "#185FA5",
};
var PHASE_COLORS = { 1: "#1D9E75", 2: "#534AB7", 3: "#D85A30", 4: "#185FA5", 5: "#993556" };
var PHASE_NAMES = { 1: "Foundations", 2: "Classical Gauge", 3: "Axiomatic QFT", 4: "Lattice", 5: "The Prize" };

function getPhase(file) {
  if (!file) return 1;
  var f = file.toLowerCase();
  if (f.includes("target") || f.includes("massgap")) return 5;
  if (f.includes("lattice") || f.includes("continuum") || f.includes("transfer") || f.includes("wilson")) return 4;
  if (f.includes("qft") || f.includes("wightman") || f.includes("osterwalder") || f.includes("fock") || f.includes("freefield") || f.includes("free_field") || f.includes("brst") || f.includes("renorm") || f.includes("schrodinger")) return 3;
  if (f.includes("gauge") || f.includes("bundle") || f.includes("connection") || f.includes("curvature") || f.includes("hodge") || f.includes("lie") || f.includes("classical") || f.includes("lagrang") || f.includes("hamilton") || f.includes("noether") || f.includes("maxwell") || f.includes("yang")) return 2;
  return 1;
}
function relTime(iso) {
  if (!iso) return "never";
  var m = Math.floor((Date.now() - new Date(iso)) / 60000);
  if (m < 1) return "just now";
  if (m < 60) return m + "m ago";
  var h = Math.floor(m / 60);
  if (h < 24) return h + "h ago";
  return Math.floor(h / 24) + "d ago";
}
function esc(s) { return (s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
`;

// ============================================================
// Shared CSS — common root variables matching graph view palette
// ============================================================

const SHARED_CSS = `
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
}
.nav-link {
  font-size: 10px; color: #999; text-decoration: none;
  padding: 4px 10px; border-radius: 4px;
  background: var(--bg2); border: 1px solid var(--border);
}
.nav-link:hover { color: var(--amber); border-color: var(--amber); }
`;

// ============================================================
// TABLE VIEW — sorry database table
// ============================================================

const TABLE_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PhysProof — Sorry Database</title>
<style>
  ${SHARED_CSS}

  body { padding: 24px; max-width: 960px; margin: 0 auto; }
  h1 { font-size: 20px; font-weight: 700; color: #eee; letter-spacing: -0.02em; }
  .subtitle { font-size: 10px; color: var(--text3); margin-top: 2px; }
  .sync-badge {
    font-size: 9px; padding: 3px 8px; border-radius: 4px;
    background: var(--bg1); border: 1px solid var(--border); color: var(--text3);
  }
  .sync-badge.live { border-color: #1D9E7544; color: var(--green); }
  .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }

  .stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; margin-bottom: 20px; }
  .stat {
    background: var(--bg1); border-radius: 6px; padding: 12px 8px;
    text-align: center; border: 1px solid var(--border);
  }
  .stat-value { font-size: 24px; font-weight: 700; }
  .stat-label { font-size: 9px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.06em; margin-top: 3px; }

  .phases { display: flex; gap: 3px; margin-bottom: 20px; }
  .phase { flex: 1; }
  .phase-label { font-size: 9px; font-weight: 600; margin-bottom: 3px; text-transform: uppercase; letter-spacing: 0.05em; }
  .phase-bar { height: 24px; background: var(--bg1); border-radius: 4px; overflow: hidden; position: relative; }
  .phase-fill { height: 100%; border-radius: 4px; transition: width 0.8s ease; }
  .phase-pct {
    position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%);
    font-size: 10px; font-weight: 600;
  }
  .phase-sub { font-size: 9px; color: var(--text3); margin-top: 2px; }

  .chart-container { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); padding: 16px; margin-bottom: 20px; }
  .chart-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 12px; }
  .chart-svg { width: 100%; }

  .table-container { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); overflow: hidden; margin-bottom: 20px; }
  .table-header {
    display: flex; justify-content: space-between; align-items: center;
    padding: 12px 16px; border-bottom: 1px solid var(--border);
  }
  .table-title { font-size: 11px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: 0.05em; }
  .table-filter { display: flex; gap: 4px; }
  .filter-btn {
    font-size: 9px; padding: 2px 8px; border-radius: 3px;
    background: var(--bg2); border: 1px solid var(--border); color: var(--text3);
    cursor: pointer; font-family: inherit;
  }
  .filter-btn.active { border-color: var(--amber); color: var(--amber); background: #BA751711; }

  .sorry-row {
    display: grid; grid-template-columns: 24px 1fr 80px 70px 50px 50px;
    align-items: center; padding: 8px 16px; border-bottom: 1px solid #1a1a1a11;
    font-size: 11px; transition: background 0.15s;
  }
  .sorry-row:hover { background: #ffffff04; }
  .sorry-dot { width: 8px; height: 8px; border-radius: 50%; }
  .sorry-name { color: #ddd; font-weight: 500; }
  .sorry-file { color: var(--text3); font-size: 9px; }
  .sorry-diff { font-size: 9px; color: var(--text3); }
  .sorry-status { font-size: 9px; padding: 2px 6px; border-radius: 3px; text-align: center; font-weight: 600; }
  .sorry-count { font-size: 10px; color: var(--text3); text-align: right; }
  .sorry-blocks { font-size: 10px; color: var(--text3); text-align: right; }

  .sessions { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); padding: 16px; margin-bottom: 20px; }
  .session-entry { padding: 8px 0; border-bottom: 1px solid #1a1a1a; font-size: 11px; }
  .session-entry:last-child { border: none; }
  .session-id { color: var(--purple); font-weight: 600; }
  .session-time { color: var(--text3); font-size: 9px; }

  .workflow {
    padding: 12px 16px; border-radius: 6px;
    background: var(--bg1); border: 1px solid var(--border);
    font-size: 10px; color: var(--text3); line-height: 1.7;
  }
  .workflow code { color: var(--green); }
  .loading { text-align: center; padding: 60px; color: var(--text3); }
  .error { text-align: center; padding: 60px; color: var(--red); }

  @media (max-width: 640px) {
    .stats { grid-template-columns: repeat(3, 1fr); }
    .sorry-row { grid-template-columns: 20px 1fr 60px 50px; }
    .sorry-file, .sorry-count, .sorry-blocks { display: none; }
  }
</style>
</head>
<body>

<div id="app" class="loading">Loading PhysProof state...</div>

<script>
${SHARED_JS}

var currentFilter = 'all';

function render(data) {
  var state = data.state;
  var sessions = data.sessions;
  var history = data.history;
  var lastSync = data.lastSync;
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var stats = db.stats || {};
  var sorrys = db.sorrys || [];
  var buildStatus = (state && state.build_status) || 'unknown';

  // Phase breakdown
  var phaseStats = {};
  for (var p = 1; p <= 5; p++) phaseStats[p] = { total: 0, done: 0 };
  sorrys.forEach(function(s) {
    var p = getPhase(s.file);
    phaseStats[p].total += s.sorry || 1;
    if (s.status === 'done') phaseStats[p].done += s.sorry || 1;
  });

  // Filtered sorrys
  var filtered = sorrys.filter(function(s) {
    if (currentFilter === 'all') return s.status !== 'done';
    return s.status === currentFilter;
  });

  var chartData = (history || []).slice(-40);

  var app = document.getElementById('app');
  app.className = '';
  app.innerHTML =
    '<div class="header">'
    + '<div style="display:flex;align-items:center;gap:12px">'
    + '<div>'
    + '<h1>PhysProof</h1>'
    + '<div class="subtitle">Lean4 proof system for the Yang-Mills mass gap &middot; ' + sorrys.length + ' modules tracked</div>'
    + '</div>'
    + '</div>'
    + '<div style="display:flex;gap:6px;align-items:center">'
    + '<a href="/" class="nav-link">Graph</a>'
    + '<a href="/live" class="nav-link">Live</a>'
    + '<span class="sync-badge ' + (lastSync ? 'live' : '') + '">'
    + (lastSync ? '&bull; synced ' + relTime(lastSync) : '&cir; no sync yet')
    + '</span>'
    + '</div>'
    + '</div>'

    + '<div class="stats">'
    + '<div class="stat"><div class="stat-value" style="color:var(--text)">' + (stats.total || 0) + '</div><div class="stat-label">Open</div></div>'
    + '<div class="stat"><div class="stat-value" style="color:var(--green)">' + (stats.done || 0) + '</div><div class="stat-label">Proven</div></div>'
    + '<div class="stat"><div class="stat-value" style="color:var(--amber)">' + (stats.ready || 0) + '</div><div class="stat-label">Ready</div></div>'
    + '<div class="stat"><div class="stat-value" style="color:var(--gray)">' + (stats.blocked || 0) + '</div><div class="stat-label">Blocked</div></div>'
    + '<div class="stat"><div class="stat-value" style="color:var(--red)">' + (stats.stuck || 0) + '</div><div class="stat-label">Stuck</div></div>'
    + '<div class="stat"><div class="stat-value" style="color:' + (buildStatus === 'clean' ? 'var(--green)' : 'var(--red)') + '">' + (buildStatus === 'clean' ? '&check;' : '&cross;') + '</div><div class="stat-label">Build</div></div>'
    + '</div>'

    + '<div class="phases">'
    + [1,2,3,4,5].map(function(p) {
        var ps = phaseStats[p];
        var pct = ps.total > 0 ? Math.round((ps.done / ps.total) * 100) : 0;
        return '<div class="phase">'
          + '<div class="phase-label" style="color:' + PHASE_COLORS[p] + '">' + PHASE_NAMES[p] + '</div>'
          + '<div class="phase-bar">'
          + '<div class="phase-fill" style="width:' + pct + '%;background:' + PHASE_COLORS[p] + '"></div>'
          + '<span class="phase-pct" style="color:' + (pct > 50 ? '#fff' : '#666') + '">' + pct + '%</span>'
          + '</div>'
          + '<div class="phase-sub">' + ps.done + '/' + ps.total + '</div>'
          + '</div>';
      }).join('')
    + '</div>'

    + (chartData.length > 1 ? renderChart(chartData) : '')

    + '<div class="table-container">'
    + '<div class="table-header">'
    + '<div class="table-title">Sorry Database (' + filtered.length + ')</div>'
    + '<div class="table-filter">'
    + ['all','open','ready','blocked','stuck','done'].map(function(f) {
        return '<button class="filter-btn ' + (currentFilter === f ? 'active' : '') + '" onclick="setFilter(\\''+f+'\\')">'+f+'</button>';
      }).join('')
    + '</div>'
    + '</div>'
    + filtered.slice(0, 50).map(function(s) {
        var sc = STATUS_COLORS[s.status] || '#555';
        return '<div class="sorry-row">'
          + '<div class="sorry-dot" style="background:'+sc+'"></div>'
          + '<div>'
          + '<div class="sorry-name">'+esc(s.name || 'unknown')+'</div>'
          + '<div class="sorry-file">'+esc(s.file || '')+'</div>'
          + '</div>'
          + '<div class="sorry-status" style="background:'+sc+'22;color:'+sc+'">'+ esc(s.status)+'</div>'
          + '<div class="sorry-diff">'+esc(s.difficulty || '?')+'</div>'
          + '<div class="sorry-count">'+(s.attempts || 0)+' att</div>'
          + '<div class="sorry-blocks">'+((s.blocks || []).length)+'&rarr;</div>'
          + '</div>';
      }).join('')
    + (filtered.length > 50 ? '<div style="padding:8px 16px;font-size:10px;color:#555">...and ' + (filtered.length - 50) + ' more</div>' : '')
    + '</div>'

    + (sessions && sessions.length > 0 ? '<div class="sessions"><div class="chart-title">Recent Sessions</div>'
      + sessions.slice(-5).reverse().map(function(s) {
          return '<div class="session-entry">'
            + '<span class="session-id">#'+(s.id||'?')+'</span> '
            + '<span class="session-time">'+relTime(s.timestamp)+'</span>'
            + (s.sorrys_proved > 0 ? '<span style="color:var(--green);font-size:10px"> +'+s.sorrys_proved+' proven</span>' : '')
            + '<div style="color:var(--text2);margin-top:2px">'+esc(s.summary || s.goal || '')+'</div>'
            + '</div>';
        }).join('')
      + '</div>' : '')

    + '<div class="workflow">'
    + '<strong style="color:var(--text2)">WORKFLOW:</strong> '
    + '<code>make session</code> &rarr; Claude Code reads briefing &rarr; picks top sorry &rarr; '
    + 'edit / <code>lake build</code> / fix &rarr; '
    + '<code>update-sorry.py</code> &rarr; journal &rarr; '
    + '<code>make end</code> &rarr; <code>push-dashboard.sh</code> syncs here'
    + '</div>';
}

function renderChart(data) {
  var W = 880, H = 140, PAD = 40;
  var plotW = W - PAD * 2, plotH = H - PAD;
  var maxVal = Math.max.apply(null, data.map(function(d) { return Math.max(d.total || 0, d.done || 0); }).concat([1]));

  function x(i) { return PAD + (i / (data.length - 1)) * plotW; }
  function y(v) { return H - PAD/2 - (v / maxVal) * plotH; }

  var totalLine = data.map(function(d, i) { return (i === 0 ? 'M' : 'L') + x(i).toFixed(1) + ' ' + y(d.total).toFixed(1); }).join(' ');
  var doneLine = data.map(function(d, i) { return (i === 0 ? 'M' : 'L') + x(i).toFixed(1) + ' ' + y(d.done).toFixed(1); }).join(' ');
  var doneArea = doneLine + ' L' + x(data.length-1).toFixed(1) + ' ' + y(0).toFixed(1) + ' L' + x(0).toFixed(1) + ' ' + y(0).toFixed(1) + ' Z';

  return '<div class="chart-container">'
    + '<div class="chart-title">Progress over time</div>'
    + '<svg viewBox="0 0 ' + W + ' ' + H + '" class="chart-svg">'
    + '<path d="' + doneArea + '" fill="#1D9E7515"/>'
    + '<path d="' + totalLine + '" fill="none" stroke="#E24B4A" stroke-width="1.5" opacity="0.6"/>'
    + '<path d="' + doneLine + '" fill="none" stroke="#1D9E75" stroke-width="1.5"/>'
    + (data.length > 0
        ? '<circle cx="' + x(data.length-1).toFixed(1) + '" cy="' + y(data[data.length-1].done).toFixed(1) + '" r="3" fill="#1D9E75"/>'
        + '<circle cx="' + x(data.length-1).toFixed(1) + '" cy="' + y(data[data.length-1].total).toFixed(1) + '" r="3" fill="#E24B4A"/>'
        : '')
    + '<text x="' + (W-PAD) + '" y="15" text-anchor="end" font-size="9" fill="#E24B4A" font-family="JetBrains Mono">open</text>'
    + '<text x="' + (W-PAD) + '" y="27" text-anchor="end" font-size="9" fill="#1D9E75" font-family="JetBrains Mono">proven</text>'
    + '</svg>'
    + '</div>';
}

function setFilter(f) {
  currentFilter = f;
  fetchAndRender();
}

async function fetchAndRender() {
  try {
    var resp = await fetch('/api/state');
    var data = await resp.json();
    render(data);
  } catch (err) {
    document.getElementById('app').className = 'error';
    document.getElementById('app').textContent = 'Failed to load: ' + err.message;
  }
}

fetchAndRender();
setInterval(fetchAndRender, 30000);
</script>
</body>
</html>`;

// ============================================================
// GRAPH VIEW — dependency graph (master view)
// ============================================================

const GRAPH_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PhysProof — Dependency Graph</title>
<style>
  ${SHARED_CSS}

  body { padding: 20px; min-height: 100vh; }
  .header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 16px; }
  h1 { font-size: 28px; font-weight: 700; color: #eee; letter-spacing: -0.03em; }
  .subtitle { font-size: 11px; color: #999; margin-top: 4px; }
  .last-sync { font-size: 9px; color: #666; margin-top: 4px; }

  .stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; margin-bottom: 20px; }
  .stat { background: var(--bg1); border-radius: 6px; padding: 10px 8px; text-align: center; border: 1px solid var(--border); }
  .stat-value { font-size: 22px; font-weight: 700; }
  .stat-label { font-size: 10px; color: #999; text-transform: uppercase; letter-spacing: 0.05em; margin-top: 2px; }

  .phases { display: flex; gap: 2px; margin-bottom: 24px; }
  .phase { flex: 1; }
  .phase-label { font-size: 10px; font-weight: 600; margin-bottom: 3px; letter-spacing: 0.05em; text-transform: uppercase; }
  .phase-bar { height: 28px; background: var(--bg2); border-radius: 4px; overflow: hidden; position: relative; }
  .phase-fill { height: 100%; border-radius: 4px; transition: width 0.6s ease; }
  .phase-pct { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); font-size: 11px; font-weight: 600; }
  .phase-sub { font-size: 10px; color: #999; margin-top: 2px; }

  .main-3col { display: grid; grid-template-columns: 1fr 320px; gap: 12px; }
  .right-sidebar { position: sticky; top: 20px; display: flex; flex-direction: column; gap: 12px; max-height: calc(100vh - 220px); }
  .lessons-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--bg2); padding: 12px; overflow-y: auto; flex: 1; min-height: 0; }
  .panel-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; border-bottom: 1px solid var(--border); padding-bottom: 6px; }
  .graph-wrap svg { width: 100%; display: block; }
  .detail-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--bg2); flex-shrink: 0; }
  .detail-empty { padding: 16px; color: var(--text3); font-size: 13px; text-align: center; font-style: italic; }
  .detail-content { padding: 16px; }
  .detail-header { display: flex; align-items: center; gap: 8px; margin-bottom: 10px; }
  .detail-dot { width: 10px; height: 10px; border-radius: 50%; display: inline-block; }
  .detail-name { font-size: 15px; font-weight: 700; color: #eee; }
  .detail-badge { font-size: 9px; padding: 2px 6px; border-radius: 3px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; }
  .detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-bottom: 12px; font-size: 11px; }
  .detail-grid .k { color: var(--text3); }
  .detail-grid .v { color: #aaa; }
  .detail-file { font-size: 10px; color: #444; margin-bottom: 10px; }
  .dep-title { font-size: 10px; font-weight: 600; margin-bottom: 3px; text-transform: uppercase; letter-spacing: 0.05em; }
  .dep-item { font-size: 11px; color: var(--text2); display: flex; align-items: center; gap: 4px; margin-bottom: 2px; }
  .millennium-box { margin-top: 12px; padding: 10px; border-radius: 6px; background: #99355611; border: 1px solid #99355633; font-size: 11px; color: #993556; line-height: 1.5; }

  .legend { display: flex; gap: 14px; flex-wrap: wrap; margin-top: 12px; margin-bottom: 4px; }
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
  .modal-close { position:absolute; top:8px; right:12px; font-size:18px; color:#666; cursor:pointer; background:none; border:none; font-family:inherit; }
  .modal-close:hover { color:#ccc; }
  .modal-body { font-size:11px; color:#bbb; line-height:1.7; white-space:pre-wrap; }
  .modal-body h1,.modal-body h2,.modal-body h3 { color:#eee; margin:12px 0 4px; }
  .modal-body code { color:var(--green); background:#1a1a1a; padding:1px 4px; border-radius:2px; }
  .workflow { margin-top: 20px; padding: 12px; border-radius: 6px; background: var(--bg1); border: 1px solid var(--bg2); font-size: 10px; color: #444; line-height: 1.6; }
  .workflow .wf-label { color: var(--text3); font-weight: 600; }

  @media (max-width: 700px) {
    .main-3col { grid-template-columns: 1fr; }
    .stats { grid-template-columns: repeat(3, 1fr); }
  }
</style>
</head>
<body>

<div class="header">
  <div style="display:flex;align-items:center;gap:14px">
    <svg viewBox="-2 -2 104 100" width="56" height="54" style="flex-shrink:0;overflow:visible">
      <path d="M 20 18 V 60 A 30 30 0 0 0 80 60 V 18" fill="none" stroke="#eee" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
      <line x1="20" y1="40" x2="40" y2="40" stroke="#eee" stroke-width="7" stroke-linecap="round"/>
      <line x1="60" y1="40" x2="80" y2="40" stroke="#eee" stroke-width="7" stroke-linecap="round"/>
      <circle cx="20" cy="11" r="8" fill="#eee"/>
      <circle cx="80" cy="11" r="8" fill="none" stroke="#eee" stroke-width="5"/>
    </svg>
    <div>
      <h1 style="display:flex;align-items:center;gap:10px">PhysProof <svg viewBox="0 0 250 62" height="22" style="opacity:0.45"><g fill="none" stroke="#eee" stroke-linecap="round" stroke-linejoin="round"><circle cx="8" cy="39" r="4" fill="#E07A5F" stroke="none"/><circle cx="24" cy="40" r="3.5" fill="#E07A5F" stroke="none"/><circle cx="40" cy="38" r="4.2" fill="#E07A5F" stroke="none"/><path d="M 80 24 C 74 14, 55 15, 55 30 C 55 44, 68 49, 79 42 C 87 37, 84 27, 80 24" stroke-width="5"/><path d="M 82 14 C 81 26, 79 38, 85 54" stroke-width="5"/><path d="M 101 2 C 98 14, 100 34, 104 54" stroke-width="5"/><path d="M 134 -2 C 126 -5, 115 3, 118 17 C 120 31, 122 43, 124 56" stroke-width="5"/><path d="M 108 24 C 117 20, 130 21, 138 26" stroke-width="4.5"/><path d="M 166 1 C 158 -3, 147 5, 149 19 C 151 33, 153 44, 155 56" stroke-width="5"/><path d="M 141 26 C 150 22, 162 23, 170 28" stroke-width="4.5"/><path d="M 204 26 C 198 16, 179 17, 178 32 C 177 45, 189 51, 202 44 C 209 40, 207 30, 204 26" stroke-width="5"/><path d="M 206 16 C 205 28, 203 40, 208 55" stroke-width="5"/></g></svg></h1>
      <div class="subtitle">Formalizing physics in type theory &mdash; making Wheeler&rsquo;s &ldquo;it from bit&rdquo; formally tractable &nbsp;<a href="#" onclick="document.getElementById('claude-md-modal').style.display='flex';return false" style="color:var(--amber);text-decoration:none;font-size:9px;border:1px solid var(--amber);padding:1px 5px;border-radius:3px;opacity:0.7">CLAUDE.md</a></div>
      <div class="last-sync" id="last-sync-info"></div>
    </div>
  </div>
  <div style="display:flex;gap:6px">
    <a href="/table" class="nav-link">Table</a>
    <a href="/live" class="nav-link">Live</a>
  </div>
</div>

<div id="stats-row"></div>
<div id="phase-bar"></div>

<div class="main-3col">
  <div class="graph-wrap">
    <div id="graph-svg"></div>
    <div id="legend"></div>
    <div id="critical-path"></div>
  </div>
  <div class="right-sidebar">
    <div class="detail-panel" id="detail-panel">
      <div class="detail-empty">Click a node to inspect</div>
    </div>
    <div class="lessons-panel" id="lessons-panel">
      <div class="panel-title">Lessons Learned</div>
      <div id="lessons-content" style="font-size:10px;color:#999;line-height:1.6">Loading...</div>
    </div>
  </div>
</div>

<div class="workflow">
  <span class="wf-label">WORKFLOW: </span>
  <span style="color:var(--green)">make session</span> &rarr; Claude Code reads briefing &rarr; picks top sorry &rarr;
  edit/<span style="color:var(--amber)">lake build</span>/fix loop &rarr;
  <span style="color:var(--purple)">update-sorry.py</span> &rarr; journal &rarr;
  <span style="color:var(--coral)">make end</span>
</div>

<div id="claude-md-modal" class="modal-overlay" onclick="if(event.target===this)this.style.display='none'">
  <div class="modal-content">
    <button class="modal-close" onclick="document.getElementById('claude-md-modal').style.display='none'">&times;</button>
    <div class="modal-body" id="claude-md-body">Loading CLAUDE.md...</div>
  </div>
</div>

<script>
${SHARED_JS}

var STATUS_ICONS = {
  done: "\\u2713", ready: "\\u25C9", open: "\\u25CB",
  blocked: "\\u23F8", stuck: "\\u2717", "in-progress": "\\u27F3",
};

var DIFF_STARS = {
  millennium: "\\u2605\\u2605\\u2605\\u2605\\u2605",
  "very-hard": "\\u2605\\u2605\\u2605\\u2605",
  hard: "\\u2605\\u2605\\u2605",
  medium: "\\u2605\\u2605",
  easy: "\\u2605",
};

var NODES = [
  // Phase 1: Foundations
  { id:"units", label:"Units & Dimensions", phase:1, status:"open", difficulty:"easy", x:0, y:0, blocks:["ym_action"], blockedBy:[], sorry:2, file:"Foundations/Units.lean" },
  { id:"unbounded_basic", label:"Unbounded Operators", phase:1, status:"open", difficulty:"hard", x:1, y:0, blocks:["adjoint"], blockedBy:[], sorry:5, file:"Analysis/UnboundedOperator/Basic.lean" },
  { id:"adjoint", label:"Adjoint & Self-Adjoint", phase:1, status:"open", difficulty:"hard", x:2, y:0, blocks:["spectrum"], blockedBy:["unbounded_basic"], sorry:4, file:"Analysis/UnboundedOperator/Adjoint.lean" },
  { id:"spectrum", label:"Spectrum", phase:1, status:"open", difficulty:"medium", x:3, y:0, blocks:["spectral_measure"], blockedBy:["adjoint"], sorry:3, file:"Analysis/UnboundedOperator/Spectrum.lean" },
  { id:"spectral_measure", label:"Spectral Measures", phase:1, status:"open", difficulty:"very-hard", x:4, y:0, blocks:["spectral_thm"], blockedBy:["spectrum"], sorry:4, file:"Analysis/UnboundedOperator/SpectralMeasure.lean" },
  { id:"spectral_thm", label:"Spectral Theorem", phase:1, status:"blocked", difficulty:"very-hard", x:5, y:0, blocks:["stones_thm","mass_gap_def"], blockedBy:["spectral_measure"], sorry:1, file:"Analysis/UnboundedOperator/SpectralTheorem.lean", milestone:true },
  { id:"stones_thm", label:"Stone's Theorem", phase:1, status:"blocked", difficulty:"hard", x:6, y:0, blocks:["schrodinger","ovd"], blockedBy:["spectral_thm"], sorry:1, file:"Analysis/UnboundedOperator/StonesTheorem.lean", milestone:true },
  { id:"schwartz", label:"Schwartz Space", phase:1, status:"open", difficulty:"medium", x:3, y:1.3, blocks:["tempered_dist"], blockedBy:[], sorry:2, file:"Analysis/Distribution/SchwartzSpace.lean" },
  { id:"tempered_dist", label:"Tempered Distributions", phase:1, status:"open", difficulty:"hard", x:4, y:1.3, blocks:["ovd"], blockedBy:["schwartz"], sorry:3, file:"Analysis/Distribution/TemperedDistribution.lean" },
  { id:"ovd", label:"Op-Valued Distributions", phase:1, status:"blocked", difficulty:"very-hard", x:5.5, y:1.3, blocks:["wightman"], blockedBy:["stones_thm","tempered_dist"], sorry:2, file:"Analysis/Distribution/OperatorValuedDistribution.lean" },
  { id:"gaussian", label:"Gaussian Measures", phase:1, status:"open", difficulty:"hard", x:1, y:1.3, blocks:["refl_pos"], blockedBy:[], sorry:2, file:"Analysis/FunctionalIntegral/GaussianMeasure.lean" },
  { id:"refl_pos", label:"Reflection Positivity", phase:1, status:"blocked", difficulty:"hard", x:2, y:1.3, blocks:["os_axioms"], blockedBy:["gaussian"], sorry:2, file:"Analysis/FunctionalIntegral/ReflectionPositivity.lean" },

  // Phase 2: Classical Gauge
  { id:"matrix_lie", label:"Matrix Lie Groups", phase:2, status:"open", difficulty:"medium", x:0, y:3, blocks:["compact_simple"], blockedBy:[], sorry:3, file:"Algebra/LieGroup/MatrixLieGroup.lean" },
  { id:"compact_simple", label:"Compact Simple Groups", phase:2, status:"open", difficulty:"medium", x:1, y:3, blocks:["principal_bundle","ym_mass_gap"], blockedBy:["matrix_lie"], sorry:2, file:"Algebra/LieGroup/CompactSimple.lean" },
  { id:"principal_bundle", label:"Principal G-Bundles", phase:2, status:"open", difficulty:"hard", x:2, y:3, blocks:["connection"], blockedBy:["compact_simple"], sorry:5, file:"Geometry/FiberBundle/PrincipalBundle.lean", milestone:true },
  { id:"connection", label:"Connections", phase:2, status:"blocked", difficulty:"hard", x:3, y:3, blocks:["curvature"], blockedBy:["principal_bundle"], sorry:3, file:"Geometry/FiberBundle/Connection.lean" },
  { id:"curvature", label:"Curvature 2-Form", phase:2, status:"blocked", difficulty:"medium", x:4, y:3, blocks:["ym_action"], blockedBy:["connection"], sorry:2, file:"Geometry/FiberBundle/Curvature.lean" },
  { id:"hodge", label:"Hodge Star", phase:2, status:"open", difficulty:"medium", x:3, y:4, blocks:["ym_action"], blockedBy:[], sorry:2, file:"Geometry/Riemannian/HodgeStar.lean" },
  { id:"ym_action", label:"Yang-Mills Action", phase:2, status:"blocked", difficulty:"hard", x:5, y:3, blocks:["ym_equations"], blockedBy:["curvature","hodge","units"], sorry:2, file:"Physics/Classical/YangMillsClassical.lean", milestone:true },
  { id:"ym_equations", label:"Yang-Mills Equations", phase:2, status:"blocked", difficulty:"medium", x:6, y:3, blocks:["ym_mass_gap"], blockedBy:["ym_action"], sorry:2, file:"Physics/Classical/YangMillsClassical.lean" },
  { id:"lagrangian", label:"Lagrangian Mechanics", phase:2, status:"open", difficulty:"hard", x:0, y:4, blocks:["noether"], blockedBy:[], sorry:3, file:"Physics/Classical/Lagrangian.lean" },
  { id:"noether", label:"Noether's Theorem", phase:2, status:"blocked", difficulty:"medium", x:1, y:4, blocks:[], blockedBy:["lagrangian"], sorry:1, file:"Physics/Classical/Noether.lean" },

  // Phase 3: Axiomatic QFT
  { id:"wightman", label:"Wightman Axioms", phase:3, status:"blocked", difficulty:"very-hard", x:2, y:5.5, blocks:["free_field","mass_gap_def","os_recon","ym_mass_gap"], blockedBy:["ovd"], sorry:7, file:"Physics/QFT/Axioms/WightmanAxioms.lean", milestone:true },
  { id:"mass_gap_def", label:"Mass Gap Definition", phase:3, status:"blocked", difficulty:"medium", x:3, y:6.5, blocks:["ym_mass_gap"], blockedBy:["spectral_thm","wightman"], sorry:1, file:"Physics/QFT/Axioms/WightmanAxioms.lean" },
  { id:"os_axioms", label:"OS Axioms", phase:3, status:"blocked", difficulty:"hard", x:0, y:5.5, blocks:["os_recon"], blockedBy:["refl_pos"], sorry:5, file:"Physics/QFT/Axioms/OsterwalderSchrader.lean" },
  { id:"os_recon", label:"OS Reconstruction", phase:3, status:"blocked", difficulty:"very-hard", x:1, y:6.5, blocks:["continuum"], blockedBy:["os_axioms","wightman"], sorry:1, file:"Physics/QFT/Axioms/Reconstruction.lean", milestone:true },
  { id:"free_field", label:"Free Scalar Field", phase:3, status:"blocked", difficulty:"hard", x:4, y:5.5, blocks:[], blockedBy:["wightman"], sorry:3, file:"Physics/QFT/FreeField/ScalarField.lean" },
  { id:"fock", label:"Fock Space", phase:3, status:"open", difficulty:"hard", x:5, y:5.5, blocks:["free_field"], blockedBy:[], sorry:3, file:"Physics/QFT/FreeField/FockSpace.lean" },
  { id:"schrodinger", label:"Schr\\u00f6dinger Eq.", phase:3, status:"blocked", difficulty:"medium", x:6, y:5.5, blocks:[], blockedBy:["stones_thm"], sorry:1, file:"Physics/Quantum/SchrodingerEquation.lean" },
  { id:"epstein_glaser", label:"Epstein-Glaser", phase:3, status:"open", difficulty:"very-hard", x:5, y:6.5, blocks:[], blockedBy:[], sorry:2, file:"Physics/QFT/Renormalization/EpsteinGlaser.lean" },

  // Phase 4: Lattice
  { id:"lattice", label:"Lattice Gauge Theory", phase:4, status:"open", difficulty:"hard", x:0, y:8, blocks:["wilson"], blockedBy:[], sorry:3, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean" },
  { id:"wilson", label:"Wilson Action", phase:4, status:"blocked", difficulty:"medium", x:1, y:8, blocks:["transfer"], blockedBy:["lattice"], sorry:2, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean" },
  { id:"transfer", label:"Transfer Matrix", phase:4, status:"blocked", difficulty:"hard", x:2, y:8, blocks:["lattice_gap"], blockedBy:["wilson"], sorry:2, file:"Physics/QFT/Constructive/TransferMatrix.lean" },
  { id:"lattice_gap", label:"Lattice Mass Gap", phase:4, status:"blocked", difficulty:"hard", x:3, y:8, blocks:["continuum"], blockedBy:["transfer"], sorry:1, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", milestone:true },
  { id:"continuum", label:"Continuum Limit", phase:4, status:"blocked", difficulty:"very-hard", x:4.5, y:8, blocks:["ym_mass_gap"], blockedBy:["lattice_gap","os_recon"], sorry:1, file:"Physics/QFT/Constructive/ContinuumLimit.lean" },

  // Phase 5: The Prize
  { id:"ym_mass_gap", label:"Yang-Mills Mass Gap", phase:5, status:"blocked", difficulty:"millennium", x:3, y:9.5, blocks:[], blockedBy:["wightman","mass_gap_def","ym_equations","compact_simple","continuum"], sorry:1, file:"Targets/YangMillsMassGap.lean", milestone:true },
];

var NODE_REFS = {
  units: { desc: "Type-safe dimensional analysis preventing unit errors in physics formulas", ref: "Buckingham pi theorem", url: "https://en.wikipedia.org/wiki/Buckingham_%CF%80_theorem" },
  unbounded_basic: { desc: "Linear operators not defined on the full Hilbert space; foundation of quantum mechanics", ref: "Reed & Simon Vol. I, Ch. VIII", url: "https://en.wikipedia.org/wiki/Unbounded_operator" },
  adjoint: { desc: "Self-adjointness ensures real eigenvalues and spectral decomposition; symmetric != self-adjoint for unbounded ops", ref: "Reed & Simon Vol. II, Ch. X", url: "https://en.wikipedia.org/wiki/Self-adjoint_operator" },
  spectrum: { desc: "Resolvent set and spectral decomposition for unbounded operators", ref: "Reed & Simon Vol. I, Thm VII.11", url: "https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)" },
  spectral_measure: { desc: "Projection-valued measures assigning orthogonal projections to Borel sets", ref: "Reed & Simon Vol. I, Ch. VII", url: "https://en.wikipedia.org/wiki/Projection-valued_measure" },
  spectral_thm: { desc: "Every self-adjoint operator has a unique spectral decomposition T = \\u222b \\u03bb dE(\\u03bb)", ref: "Reed & Simon Vol. I, Thm VIII.4", url: "https://en.wikipedia.org/wiki/Spectral_theorem" },
  stones_thm: { desc: "Bijection between self-adjoint operators and strongly continuous unitary groups U(t) = e^{itA}", ref: "Reed & Simon Vol. I, Thm VIII.7", url: "https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups" },
  schwartz: { desc: "Rapidly decreasing smooth functions; natural domain for Fourier transforms", ref: "Rudin, Functional Analysis Ch. 7", url: "https://en.wikipedia.org/wiki/Schwartz_space" },
  tempered_dist: { desc: "Continuous linear functionals on Schwartz space; includes Dirac delta", ref: "Reed & Simon Vol. I, Ch. V", url: "https://en.wikipedia.org/wiki/Tempered_distribution" },
  ovd: { desc: "Maps from test functions to operators on Hilbert space; quantum fields are these", ref: "Streater & Wightman, Ch. 3", url: "https://en.wikipedia.org/wiki/Wightman_axioms#Operator-valued_distributions" },
  gaussian: { desc: "Probability measures on infinite-dimensional spaces; basis for path integrals", ref: "Glimm & Jaffe, Ch. 3", url: "https://en.wikipedia.org/wiki/Gaussian_measure" },
  refl_pos: { desc: "Euclidean time reflection symmetry ensuring unitarity of the reconstructed theory", ref: "Osterwalder & Schrader (1973)", url: "https://en.wikipedia.org/wiki/Schwinger_function#Osterwalder%E2%80%93Schrader_axioms" },
  matrix_lie: { desc: "SU(n), SO(n) as smooth manifolds with group structure; gauge symmetry groups", ref: "Hall, Lie Groups Ch. 1-3", url: "https://en.wikipedia.org/wiki/Matrix_group" },
  compact_simple: { desc: "Classification of compact simple Lie groups; constrains which gauge theories exist", ref: "Knapp, Representation Theory", url: "https://en.wikipedia.org/wiki/Simple_Lie_group#Compact" },
  principal_bundle: { desc: "Fiber bundle with structure group G acting freely on fibers; geometric home of gauge fields", ref: "Nakahara, Ch. 9", url: "https://en.wikipedia.org/wiki/Principal_bundle" },
  connection: { desc: "Ehresmann connection: Lie-algebra-valued 1-form on the total space encoding parallel transport", ref: "Nakahara, Ch. 10", url: "https://en.wikipedia.org/wiki/Connection_(principal_bundle)" },
  curvature: { desc: "Curvature 2-form F = dA + A\\u2227A; measures failure of parallel transport to commute", ref: "Nakahara, Ch. 10.3", url: "https://en.wikipedia.org/wiki/Curvature_form" },
  hodge: { desc: "Hodge dual maps k-forms to (n-k)-forms using the metric; needed for Yang-Mills action", ref: "Nakahara, Ch. 7.9", url: "https://en.wikipedia.org/wiki/Hodge_star_operator" },
  ym_action: { desc: "S[A] = (1/4g\\u00b2) \\u222b Tr(F\\u2227\\u22c6F); the classical Yang-Mills functional", ref: "Jaffe & Witten (2000)", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/" },
  ym_equations: { desc: "Euler-Lagrange equations d_A \\u22c6F = 0 plus Bianchi identity d_A F = 0", ref: "Donaldson & Kronheimer, Ch. 2", url: "https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_equations" },
  lagrangian: { desc: "Action principle and Euler-Lagrange equations from calculus of variations", ref: "Arnold, Mathematical Methods of Classical Mechanics", url: "https://en.wikipedia.org/wiki/Lagrangian_mechanics" },
  noether: { desc: "Every continuous symmetry yields a conserved quantity; energy, momentum, charge", ref: "Noether (1918)", url: "https://en.wikipedia.org/wiki/Noether%27s_theorem" },
  wightman: { desc: "7 axioms defining a relativistic QFT: Hilbert space, Poincar\\u00e9 covariance, locality, spectrum condition, vacuum, completeness, temperedness", ref: "Streater & Wightman (1964)", url: "https://en.wikipedia.org/wiki/Wightman_axioms" },
  mass_gap_def: { desc: "Spectral gap \\u0394 > 0 of the Hamiltonian: spectrum is {0} \\u222a [\\u0394, \\u221e)", ref: "Jaffe & Witten (2000), p.3", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/" },
  os_axioms: { desc: "Euclidean axioms equivalent to Wightman via Wick rotation; often easier to verify", ref: "Osterwalder & Schrader (1973, 1975)", url: "https://en.wikipedia.org/wiki/Schwinger_function" },
  os_recon: { desc: "Reconstruct Minkowski QFT from Euclidean correlators satisfying OS axioms", ref: "Osterwalder & Schrader (1975)", url: "https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_theorem" },
  free_field: { desc: "Free massive scalar: first complete Wightman theory. Proves the axioms are satisfiable", ref: "Reed & Simon Vol. II, Ch. X.7", url: "https://en.wikipedia.org/wiki/Free_field" },
  fock: { desc: "Symmetric/antisymmetric tensor algebra over single-particle Hilbert space", ref: "Reed & Simon Vol. II, Ch. X.7", url: "https://en.wikipedia.org/wiki/Fock_space" },
  schrodinger: { desc: "i\\u0127 \\u2202\\u03c8/\\u2202t = H\\u03c8; time evolution from Stone's theorem applied to the Hamiltonian", ref: "Reed & Simon Vol. II, Ch. X", url: "https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation" },
  epstein_glaser: { desc: "Causal perturbation theory: renormalization as extension of distributions, no cutoffs needed", ref: "Epstein & Glaser (1973)", url: "https://en.wikipedia.org/wiki/Causal_perturbation_theory" },
  lattice: { desc: "Regularize gauge theory on a discrete spacetime lattice; preserves gauge invariance exactly", ref: "Wilson (1974)", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory" },
  wilson: { desc: "Wilson's lattice action using path-ordered exponentials around plaquettes", ref: "Wilson (1974), Phys. Rev. D 10", url: "https://en.wikipedia.org/wiki/Wilson_action" },
  transfer: { desc: "Transfer matrix connects Euclidean lattice to Hamiltonian formulation", ref: "Kogut & Susskind (1975)", url: "https://en.wikipedia.org/wiki/Transfer-matrix_method" },
  lattice_gap: { desc: "Mass gap on finite lattice: spectral gap of the transfer matrix", ref: "Balaban (1984-1989) series", url: "https://en.wikipedia.org/wiki/Lattice_gauge_theory#Mass_gap" },
  continuum: { desc: "Taking lattice spacing a \\u2192 0 while preserving the mass gap; requires asymptotic freedom", ref: "Balaban (1989)", url: "https://en.wikipedia.org/wiki/Continuum_limit" },
  ym_mass_gap: { desc: "Clay Millennium Problem: prove existence of a QYM theory with mass gap \\u0394 > 0 for any compact simple G", ref: "Jaffe & Witten (2000)", url: "https://www.claymath.org/millennium/yang-mills-the-maths-gap/" },
};

// Build edges from blocks
var EDGES = [];
NODES.forEach(function(n) {
  (n.blocks || []).forEach(function(tid) {
    EDGES.push({ from: n.id, to: tid });
  });
});

var selectedNode = null;

// Merge live data from API — updates status, difficulty, and sorry count
function mergeApiData(sorrys) {
  if (!sorrys || !sorrys.length) return;
  var fileMap = {};
  sorrys.forEach(function(s) {
    var f = (s.file || "").replace(/^PhysProof\\//, "");
    if (!fileMap[f]) fileMap[f] = { total: 0, done: 0, statuses: [], difficulties: [] };
    fileMap[f].total++;
    if (s.status === "done") fileMap[f].done++;
    fileMap[f].statuses.push(s.status);
    if (s.difficulty) fileMap[f].difficulties.push(s.difficulty);
  });
  var diffOrder = ["trivial","easy","medium","hard","very-hard","millennium"];
  NODES.forEach(function(n) {
    var fm = fileMap[n.file];
    if (fm) {
      n.sorry = fm.total - fm.done;
      // Derive node status from sorry statuses
      if (fm.done === fm.total) {
        n.status = "done";
      } else if (fm.statuses.indexOf("stuck") >= 0) {
        n.status = "stuck";
      } else if (fm.statuses.indexOf("in-progress") >= 0) {
        n.status = "in-progress";
      } else if (fm.statuses.indexOf("ready") >= 0) {
        n.status = "ready";
      } else if (fm.statuses.every(function(st) { return st === "blocked" || st === "done"; })) {
        n.status = "blocked";
      }
      // Use highest difficulty from file
      var maxDiff = 0;
      fm.difficulties.forEach(function(d) {
        var idx = diffOrder.indexOf(d);
        if (idx > maxDiff) maxDiff = idx;
      });
      if (fm.difficulties.length > 0) n.difficulty = diffOrder[maxDiff];
    }
  });
}

function trunc(s, n) { return s.length > n ? s.slice(0, n-1) + "\\u2026" : s; }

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
  return s;
}

function renderStats() {
  var totalSorry = 0, doneSorry = 0, milestones = 0, statusCounts = {};
  NODES.forEach(function(n) {
    totalSorry += n.sorry;
    if (n.status === "done") doneSorry += n.sorry;
    if (n.milestone) milestones++;
    statusCounts[n.status] = (statusCounts[n.status] || 0) + 1;
  });
  var items = [
    { label: "Modules", value: NODES.length, color: "#aaa" },
    { label: "Sorry's", value: totalSorry, color: "#E24B4A" },
    { label: "Proven", value: doneSorry, color: "#1D9E75" },
    { label: "Ready", value: (statusCounts["ready"]||0) + (statusCounts["open"]||0), color: "#BA7517" },
    { label: "Blocked", value: statusCounts["blocked"]||0, color: "#5F5E5A" },
    { label: "Milestones", value: milestones, color: "#993556" },
  ];
  document.getElementById("stats-row").innerHTML = '<div class="stats">' + items.map(function(s) {
    return '<div class="stat"><div class="stat-value" style="color:'+s.color+'">'+s.value+'</div><div class="stat-label">'+s.label+'</div></div>';
  }).join("") + '</div>';
}

function renderPhases() {
  var phaseStats = {};
  for (var p = 1; p <= 5; p++) phaseStats[p] = { total: 0, done: 0 };
  NODES.forEach(function(n) {
    phaseStats[n.phase].total += n.sorry;
    if (n.status === "done") phaseStats[n.phase].done += n.sorry;
  });
  document.getElementById("phase-bar").innerHTML = '<div class="phases">' + [1,2,3,4,5].map(function(p) {
    var ps = phaseStats[p];
    var pct = ps.total > 0 ? Math.round((ps.done / ps.total) * 100) : 0;
    return '<div class="phase">'
      + '<div class="phase-label" style="color:'+PHASE_COLORS[p]+'">'+PHASE_NAMES[p]+'</div>'
      + '<div class="phase-bar">'
      + '<div class="phase-fill" style="width:'+pct+'%;background:'+PHASE_COLORS[p]+'"></div>'
      + '<span class="phase-pct" style="color:'+(pct > 50 ? '#fff' : '#888')+'">'+pct+'%</span>'
      + '</div>'
      + '<div class="phase-sub">'+ps.done+'/'+ps.total+" sorry's</div>"
      + '</div>';
  }).join("") + '</div>';
}

function renderGraph() {
  var W = 900, colW = 115, rowH = 72, offX = 20, offY = 30;
  var nodeW = 105, nodeH = 42;
  var phaseYOffset = { 1:0, 2:20, 3:40, 4:60, 5:70 };

  function gx(n) { return offX + n.x * colW + colW / 2; }
  function gy(n) { return (phaseYOffset[n.phase] || 0) + offY + n.y * rowH + 18; }

  var phaseBgs = [
    { p:1, y:0, h:210 }, { p:2, y:215, h:210 },
    { p:3, y:430, h:200 }, { p:4, y:635, h:100 }, { p:5, y:740, h:90 },
  ];

  var svgH = 870;
  var svg = '<svg viewBox="0 0 '+W+' '+svgH+'" style="background:#0a0a0a;border-radius:8px;border:1px solid #1a1a1a">';

  phaseBgs.forEach(function(b) {
    svg += '<rect x="0" y="'+b.y+'" width="'+W+'" height="'+b.h+'" fill="'+PHASE_COLORS[b.p]+'" opacity="0.07"/>';
    svg += '<text x="'+(W-6)+'" y="'+(b.y+14)+'" text-anchor="end" font-size="9" fill="'+PHASE_COLORS[b.p]+'" opacity="0.85"'
      + ' font-family="\\'JetBrains Mono\\', monospace" font-weight="600" letter-spacing="0.08em">'
      + 'PHASE '+b.p+': '+PHASE_NAMES[b.p].toUpperCase()+'</text>';
  });

  EDGES.forEach(function(e) {
    var from = NODES.find(function(n){return n.id===e.from;});
    var to = NODES.find(function(n){return n.id===e.to;});
    if (!from || !to) return;
    var x1 = gx(from), y1 = gy(from), x2 = gx(to), y2 = gy(to);
    var isSelected = selectedNode && (selectedNode.id === e.from || selectedNode.id === e.to);
    var dx = x2 - x1, dy = y2 - y1;
    var mx = x1 + dx * 0.5;
    var curveOff = Math.abs(dy) > 100 ? dx * 0.15 : 0;
    svg += '<path d="M'+x1+' '+(y1+nodeH/2)+' C'+(mx+curveOff)+' '+(y1+nodeH/2)+', '+(mx-curveOff)+' '+(y2-nodeH/2)+', '+x2+' '+(y2-nodeH/2)+'"'
      + ' fill="none" stroke="'+(isSelected ? '#BA7517' : '#333')+'"'
      + ' stroke-width="'+(isSelected ? 1.2 : 0.5)+'" opacity="'+(isSelected ? 0.9 : 0.4)+'"/>';
  });

  NODES.forEach(function(n) {
    var px = gx(n), py = gy(n);
    var sc = STATUS_COLORS[n.status] || "#555";
    var isSelected = selectedNode && selectedNode.id === n.id;
    var isConnected = selectedNode && EDGES.some(function(e) {
      return (e.from === selectedNode.id && e.to === n.id) || (e.to === selectedNode.id && e.from === n.id);
    });
    var opacity = !selectedNode ? 1 : (isSelected || isConnected) ? 1 : 0.55;
    var phColor = PHASE_COLORS[n.phase];

    svg += '<g data-id="'+n.id+'" style="cursor:pointer" opacity="'+opacity+'">';

    if (n.milestone) {
      svg += '<rect x="'+(px-nodeW/2-2)+'" y="'+(py-nodeH/2-2)+'" width="'+(nodeW+4)+'" height="'+(nodeH+4)+'" rx="7"'
        + ' fill="none" stroke="'+phColor+'" stroke-width="1.5" opacity="0.4"'
        + (n.id === "ym_mass_gap" ? '' : ' stroke-dasharray="3 2"') + '/>';
    }

    svg += '<rect x="'+(px-nodeW/2)+'" y="'+(py-nodeH/2)+'" width="'+nodeW+'" height="'+nodeH+'" rx="5"'
      + ' fill="'+(isSelected ? '#1e1e1e' : '#151515')+'"'
      + ' stroke="'+(isSelected ? sc : '#3a3a3a')+'" stroke-width="'+(isSelected ? 1.5 : 0.8)+'"/>';

    svg += '<circle cx="'+(px-nodeW/2+10)+'" cy="'+(py-5)+'" r="4" fill="'+sc+'"/>';

    svg += '<text x="'+(px-nodeW/2+19)+'" y="'+(py-2)+'" font-size="7.5" fill="#e0e0e0"'
      + ' font-family="\\'JetBrains Mono\\', monospace" font-weight="'+(n.milestone ? 600 : 400)+'">'
      + esc(trunc(n.label, 16)) + '</text>';

    svg += '<text x="'+(px+nodeW/2-6)+'" y="'+(py+14)+'" font-size="7" fill="#888" text-anchor="end"'
      + ' font-family="\\'JetBrains Mono\\', monospace">'+n.sorry+' sorry</text>';

    var diffLabel = {millennium:"\\u2605\\u2605\\u2605\\u2605\\u2605", "very-hard":"\\u2605\\u2605\\u2605\\u2605", hard:"\\u2605\\u2605\\u2605", medium:"\\u2605\\u2605", easy:"\\u2605"};
    svg += '<text x="'+(px-nodeW/2+10)+'" y="'+(py+14)+'" font-size="6.5" fill="#777"'
      + ' font-family="\\'JetBrains Mono\\', monospace">'+(diffLabel[n.difficulty] || "\\u2605")+'</text>';

    svg += '</g>';
  });

  svg += '</svg>';
  document.getElementById("graph-svg").innerHTML = svg;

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
}

function renderDetail() {
  var panel = document.getElementById("detail-panel");
  if (!selectedNode) {
    panel.innerHTML = '<div class="detail-empty">Click a node to inspect</div>';
    return;
  }
  var n = selectedNode;
  var sc = STATUS_COLORS[n.status] || "#555";
  var blockedByNodes = NODES.filter(function(x){return (n.blockedBy||[]).indexOf(x.id) >= 0;});
  var blocksNodes = NODES.filter(function(x){return (n.blocks||[]).indexOf(x.id) >= 0;});

  var html = '<div class="detail-content">';
  html += '<div class="detail-header">';
  html += '<span class="detail-dot" style="background:'+sc+'"></span>';
  html += '<span class="detail-name">'+esc(n.label)+'</span>';
  html += '<span class="detail-badge" style="background:'+PHASE_COLORS[n.phase]+'22;color:'+PHASE_COLORS[n.phase]+'">Phase '+n.phase+'</span>';
  html += '</div>';

  html += '<div class="detail-grid">';
  [["Status", n.status], ["Difficulty", n.difficulty], ["Sorry's", n.sorry], ["File", (n.file||"").split("/").pop()]].forEach(function(kv) {
    html += '<div><span class="k">'+kv[0]+': </span><span class="v">'+esc(String(kv[1]))+'</span></div>';
  });
  html += '</div>';

  if (n.file) {
    html += '<div class="detail-file">PhysProof/'+esc(n.file)+'</div>';
  }

  var nref = NODE_REFS[n.id];
  if (nref) {
    html += '<div style="margin-bottom:10px;padding:8px;border-radius:4px;background:#1a1a1a;border:1px solid #2a2a2a">';
    html += '<div style="font-size:10px;color:#ccc;line-height:1.5;margin-bottom:4px">'+esc(nref.desc)+'</div>';
    html += '<div style="font-size:9px"><span style="color:#777">Source: </span>';
    html += '<a href="'+nref.url+'" target="_blank" rel="noopener" style="color:var(--amber);text-decoration:none">'+esc(nref.ref)+'</a></div>';
    html += '</div>';
  }

  if (blockedByNodes.length > 0) {
    html += '<div style="margin-bottom:8px"><div class="dep-title" style="color:var(--red)">Blocked by</div>';
    blockedByNodes.forEach(function(bn) {
      html += '<div class="dep-item"><span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> '+esc(bn.label)+'</div>';
    });
    html += '</div>';
  }

  if (blocksNodes.length > 0) {
    html += '<div><div class="dep-title" style="color:var(--green)">Unblocks</div>';
    blocksNodes.forEach(function(bn) {
      html += '<div class="dep-item"><span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span> '+esc(bn.label)+'</div>';
    });
    html += '</div>';
  }

  if (n.id === "ym_mass_gap") {
    html += '<div class="millennium-box">Clay Millennium Prize Problem #6. Worth $1,000,000. '
      + 'Every dependency must be discharged first. Then this sorry requires a mathematical breakthrough '
      + 'that doesn\\u2019t exist yet.</div>';
  }

  html += '</div>';
  panel.innerHTML = html;
}

function renderLegend() {
  var html = '<div class="legend">';
  Object.keys(STATUS_COLORS).forEach(function(s) {
    html += '<div class="legend-item"><span class="legend-dot" style="background:'+STATUS_COLORS[s]+'"></span>'+s+'</div>';
  });
  html += '<div class="legend-item"><span class="legend-ms"></span>milestone</div>';
  html += '<div class="legend-item" style="margin-left:8px;color:#999">\\u2605 = difficulty</div>';
  html += '<div class="legend-item" style="color:#999">N sorry = open proofs</div>';
  html += '</div>';
  document.getElementById("legend").innerHTML = html;
}

function renderCriticalPath() {
  var path = ["unbounded_basic","adjoint","spectrum","spectral_measure","spectral_thm","stones_thm","ovd","wightman","ym_mass_gap"];
  var html = '<div class="critical-path"><div class="cp-title">Critical path \\u2192 Yang-Mills</div><div class="cp-items">';
  path.forEach(function(id, i) {
    var n = NODES.find(function(x){return x.id===id;});
    if (!n) return;
    var sc = STATUS_COLORS[n.status];
    html += '<div class="cp-node" style="background:'+sc+'22;color:'+sc+';border:1px solid '+sc+'44">'+esc(trunc(n.label, 12))+'</div>';
    if (i < path.length - 1) html += '<span class="cp-arrow">\\u2192</span>';
  });
  html += '</div></div>';
  document.getElementById("critical-path").innerHTML = html;
}

function renderAll() {
  renderStats();
  renderPhases();
  renderGraph();
  renderDetail();
  renderLegend();
  renderCriticalPath();
}

fetch("/api/state").then(function(r){return r.json();}).then(function(data) {
  if (data && data.state && data.state.sorry_db && data.state.sorry_db.sorrys) {
    mergeApiData(data.state.sorry_db.sorrys);
  }
  var ls = data && data.lastSync;
  var lsEl = document.getElementById("last-sync-info");
  if (ls) {
    var ago = Math.floor((Date.now() - new Date(ls).getTime()) / 60000);
    var agoStr = ago < 1 ? "just now" : ago < 60 ? ago+"m ago" : Math.floor(ago/60)+"h ago";
    lsEl.innerHTML = "\\u25cf Last synced "+agoStr+" &middot; build: "+(data.state.build_status||"?");
    lsEl.style.color = data.state.build_status === "clean" ? "#1D9E75" : "#E24B4A";
  }
  var lessons = (data && data.state && data.state.lessons) || "";
  var lc = document.getElementById("lessons-content");
  if (lessons.trim()) {
    lc.innerHTML = renderMd(lessons);
  } else {
    lc.innerHTML = '<div style="color:#777;font-style:italic">No lessons synced yet. Run push-dashboard.sh after creating JOURNAL/lessons-learned.md</div>';
  }
  renderAll();
}).catch(function() {
  renderAll();
});
fetch("/api/claude-md").then(function(r){return r.text();}).then(function(txt){
  var el=document.getElementById("claude-md-body");
  el.innerHTML=renderMd(txt);
}).catch(function(){});
</script>
</body>
</html>`;

// ============================================================
// LIVE VIEW — real-time activity feed
// ============================================================

const LIVE_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>PhysProof — Live Activity</title>
<style>
${SHARED_CSS}

body { overflow-x: hidden; }
.container { max-width: 1100px; margin: 0 auto; padding: 20px; }

.header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 24px; padding-bottom: 16px; border-bottom: 1px solid var(--border); }
.logo { font-size: 13px; font-weight: 700; color: #fff; letter-spacing: 0.1em; }
.logo span { color: var(--purple); }
.tagline { font-size: 10px; color: var(--text3); margin-top: 4px; }
.live-dot { width: 6px; height: 6px; border-radius: 50%; background: var(--green); display: inline-block; animation: pulse 2s infinite; margin-right: 6px; }
@keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: .3; } }
.sync-info { font-size: 9px; color: var(--text3); text-align: right; }

.stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 6px; margin-bottom: 20px; }
.stat { background: var(--bg1); border: 1px solid var(--border); border-radius: 6px; padding: 12px 8px; text-align: center; }
.stat-val { font-size: 28px; font-weight: 700; line-height: 1; }
.stat-label { font-size: 8px; color: var(--text3); text-transform: uppercase; letter-spacing: .08em; margin-top: 6px; }

.phases { display: flex; gap: 3px; margin-bottom: 20px; }
.phase { flex: 1; }
.phase-name { font-size: 8px; color: var(--text3); text-transform: uppercase; letter-spacing: .06em; margin-bottom: 3px; }
.phase-track { height: 6px; background: var(--bg2); border-radius: 3px; overflow: hidden; }
.phase-fill { height: 100%; border-radius: 3px; transition: width 1s ease; }
.phase-pct { font-size: 9px; color: var(--text3); margin-top: 2px; text-align: center; }

.main { display: grid; grid-template-columns: 1fr 340px; gap: 16px; }
@media(max-width:800px) { .main { grid-template-columns: 1fr; } }

.feed { background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; max-height: 680px; overflow-y: auto; }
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

.sidebar { display: flex; flex-direction: column; gap: 12px; }
.panel { background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow: hidden; }
.panel-header { padding: 10px 14px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; }

.sorry-item { padding: 8px 14px; border-bottom: 1px solid #ffffff04; display: grid; grid-template-columns: 8px 1fr auto; gap: 8px; align-items: center; font-size: 10px; }
.sorry-dot { width: 8px; height: 8px; border-radius: 50%; }
.sorry-name { color: var(--text); font-weight: 500; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.sorry-meta { color: var(--text3); font-size: 9px; }
.sorry-status { font-size: 8px; padding: 2px 6px; border-radius: 3px; font-weight: 600; }

.journey { padding: 10px 14px; }
.journey-title { font-size: 10px; color: var(--green); font-weight: 600; margin-bottom: 8px; }
.journey-step { display: flex; gap: 8px; padding: 4px 0; font-size: 10px; color: var(--text2); }
.journey-step::before { content: ''; width: 2px; background: var(--border); flex-shrink: 0; margin-top: 4px; }
.journey-step.j-proved::before { background: var(--green); }
.journey-step.j-error::before { background: var(--red); }
.journey-step.j-insight::before { background: var(--purple); }
.journey-step.j-attempt::before { background: var(--blue); }

.lesson { padding: 8px 14px; border-bottom: 1px solid #ffffff04; font-size: 10px; color: var(--text2); line-height: 1.5; }
.lesson-tag { font-size: 8px; color: var(--purple); font-weight: 600; text-transform: uppercase; margin-bottom: 2px; }

.footer { margin-top: 20px; padding: 12px 16px; background: var(--bg1); border: 1px solid var(--border); border-radius: 6px; font-size: 10px; color: var(--text3); line-height: 1.7; }
.footer code { color: var(--green); }

.empty { padding: 40px; text-align: center; color: var(--text3); font-size: 11px; }
</style>
</head>
<body>
<div class="container" id="app">
  <div class="empty">Connecting to PhysProof...</div>
</div>

<script>
${SHARED_JS}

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

function render(data) {
  var state = data.state;
  var events = data.events || [];
  var sessions = data.sessions || [];
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var st = db.stats || {};
  var sorrys = db.sorrys || [];
  var evts = events.slice().reverse();

  // Build proof journeys
  var journeys = {};
  events.forEach(function(e) {
    if (!e.target) return;
    if (!journeys[e.target]) journeys[e.target] = [];
    journeys[e.target].push(e);
  });
  var provedJourneys = Object.entries(journeys)
    .filter(function(pair) { return pair[1].some(function(e) { return e.type === 'proved'; }); })
    .slice(-3);

  var insights = evts.filter(function(e) { return e.type === 'insight'; }).slice(0, 5);

  // Phase stats
  var ps = {};
  for (var p = 1; p <= 5; p++) ps[p] = { total: 0, done: 0 };
  sorrys.forEach(function(s) { var p = getPhase(s.file); ps[p].total += (s.sorry || 1); if (s.status === 'done') ps[p].done += (s.sorry || 1); });

  document.getElementById('app').innerHTML =
    '<div class="header">'
    + '<div>'
    + '<div class="logo">PHYS<span>PROOF</span></div>'
    + '<div class="tagline">AI-assisted formal proof system for the Yang-Mills mass gap &middot; Lean4</div>'
    + '</div>'
    + '<div style="display:flex;gap:6px;align-items:center">'
    + '<a href="/" class="nav-link">Graph</a>'
    + '<a href="/table" class="nav-link">Table</a>'
    + '<div class="sync-info">'
    + (state && state.synced_at ? '<span class="live-dot"></span>synced ' + relTime(state.synced_at) : '&#9675; awaiting first sync')
    + (state && state.git_hash ? '<br>' + esc(state.git_hash) : '')
    + '</div>'
    + '</div>'
    + '</div>'

    + '<div class="stats">'
    + '<div class="stat"><div class="stat-val" style="color:var(--text)">' + (st.total || 0) + '</div><div class="stat-label">Open sorry\'s</div></div>'
    + '<div class="stat"><div class="stat-val" style="color:var(--green)">' + (st.done || 0) + '</div><div class="stat-label">Proven</div></div>'
    + '<div class="stat"><div class="stat-val" style="color:var(--amber)">' + (st.ready || 0) + '</div><div class="stat-label">Ready</div></div>'
    + '<div class="stat"><div class="stat-val" style="color:var(--gray)">' + (st.blocked || 0) + '</div><div class="stat-label">Blocked</div></div>'
    + '<div class="stat"><div class="stat-val" style="color:var(--red)">' + (st.stuck || 0) + '</div><div class="stat-label">Stuck</div></div>'
    + '<div class="stat"><div class="stat-val" style="color:' + (state && state.build_status === 'clean' ? 'var(--green)' : 'var(--red)') + '">' + (state && state.build_status === 'clean' ? '&#10003;' : '&#10007;') + '</div><div class="stat-label">Build</div></div>'
    + '</div>'

    + '<div class="phases">'
    + [1,2,3,4,5].map(function(p) {
        var pct = ps[p].total > 0 ? Math.round(ps[p].done / ps[p].total * 100) : 0;
        return '<div class="phase">'
          + '<div class="phase-name" style="color:' + PHASE_COLORS[p] + '">' + PHASE_NAMES[p] + '</div>'
          + '<div class="phase-track"><div class="phase-fill" style="width:' + pct + '%;background:' + PHASE_COLORS[p] + '"></div></div>'
          + '<div class="phase-pct">' + ps[p].done + '/' + ps[p].total + '</div>'
          + '</div>';
      }).join('')
    + '</div>'

    + '<div class="main">'
    + '<div class="feed">'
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
    + '</div>'

    + '<div class="sidebar">'
    + (provedJourneys.length > 0
        ? '<div class="panel">'
        + '<div class="panel-header">Proof journeys</div>'
        + provedJourneys.map(function(pair) {
            var target = pair[0], evs = pair[1];
            return '<div class="journey">'
              + '<div class="journey-title">&#10003; ' + esc(target) + '</div>'
              + evs.map(function(e) {
                  return '<div class="journey-step j-' + esc(e.type) + '">'
                    + '<span style="color:var(--text3);min-width:32px">' + relTime(e.timestamp) + '</span> '
                    + (e.message ? esc(e.message).substring(0, 80) : '(' + esc(e.type) + ')')
                    + '</div>';
                }).join('')
              + '</div>';
          }).join('')
        + '</div>'
        : '')

    + (insights.length > 0
        ? '<div class="panel">'
        + '<div class="panel-header">Discoveries</div>'
        + insights.map(function(e) {
            return '<div class="lesson">'
              + '<div class="lesson-tag">' + esc(e.target || 'general') + '</div>'
              + esc(e.message || '')
              + '</div>';
          }).join('')
        + '</div>'
        : '')

    + '<div class="panel">'
    + '<div class="panel-header">Sorry database (' + sorrys.filter(function(s) { return s.status !== 'done'; }).length + ')</div>'
    + sorrys.filter(function(s) { return s.status !== 'done'; }).slice(0, 15).map(function(s) {
        return '<div class="sorry-item">'
          + '<div class="sorry-dot" style="background:' + (STATUS_COLORS[s.status] || '#555') + '"></div>'
          + '<div>'
          + '<div class="sorry-name">' + esc(s.name || '?') + '</div>'
          + '<div class="sorry-meta">' + esc(s.difficulty || '?') + ' &middot; ' + (s.attempts || 0) + ' att &middot; ' + ((s.blocks || []).length) + '&rarr;</div>'
          + '</div>'
          + '<div class="sorry-status" style="background:' + (STATUS_COLORS[s.status] || '#555') + '22;color:' + (STATUS_COLORS[s.status] || '#555') + '">' + esc(s.status) + '</div>'
          + '</div>';
      }).join('')
    + '</div>'

    + (sessions && sessions.length > 0
        ? '<div class="panel">'
        + '<div class="panel-header">Sessions</div>'
        + sessions.slice(-5).reverse().map(function(s) {
            return '<div class="sorry-item" style="grid-template-columns:1fr auto">'
              + '<div>'
              + '<div class="sorry-name">#' + esc(String(s.session_id || s.id || '?')) + '</div>'
              + '<div class="sorry-meta">' + esc((s.summary || s.goal || '').substring(0, 60)) + '</div>'
              + '</div>'
              + '<div style="font-size:9px;color:var(--text3)">' + relTime(s.timestamp) + '</div>'
              + '</div>';
          }).join('')
        + '</div>'
        : '')

    + '</div>'
    + '</div>'

    + '<div class="footer">'
    + '<strong style="color:var(--text2)">Emit from Claude Code:</strong> '
    + '<code>./scripts/emit.sh attempt "target" "message"</code> &middot; '
    + '<code>proved</code> &middot; <code>error</code> &middot; <code>insight</code> &middot; '
    + '<code>strategy</code> &middot; <code>code</code> &middot; <code>stuck</code> &middot; <code>milestone</code>'
    + '</div>';
}

async function fetchAndRender() {
  try {
    var r = await fetch('/api/state');
    var d = await r.json();
    render(d);
  } catch(e) {
    document.getElementById('app').innerHTML = '<div class="empty" style="color:var(--red)">Failed: ' + esc(e.message) + '</div>';
  }
}
fetchAndRender();
setInterval(fetchAndRender, 15000);
</script>
</body>
</html>`;

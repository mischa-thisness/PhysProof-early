// PhysProof Dashboard v2 — Live Activity Feed + Intelligence Showcase
//
// New endpoint:
//   POST /api/event  → push live activity event (attempt, error, insight, proved, code, etc.)
//   GET  /api/events → get recent events
//
// Add to existing worker's fetch handler, or replace src/index.js entirely.

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;
    const cors = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, X-Sync-Key",
    };

    if (request.method === "OPTIONS") return new Response(null, { headers: cors });

    try {
      // === Existing endpoints ===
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
        }, { headers: cors });
      }

      // === NEW: Live activity events ===
      if (path === "/api/event" && request.method === "POST") {
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: cors });
        }

        const event = await request.json();
        event.received_at = new Date().toISOString();

        const events = await env.PHYSPROOF.get("events", "json") || [];
        events.push(event);
        await env.PHYSPROOF.put("events", JSON.stringify(events.slice(-500)));

        return Response.json({ ok: true }, { headers: cors });
      }

      if (path === "/api/events") {
        const events = await env.PHYSPROOF.get("events", "json") || [];
        const limit = parseInt(url.searchParams.get("limit") || "50");
        return Response.json(events.slice(-limit), { headers: cors });
      }

      if (path === "/api/sync" && request.method === "POST") {
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: cors });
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
        return Response.json({ ok: true, timestamp: state.synced_at }, { headers: cors });
      }

      if (path === "/api/session" && request.method === "POST") {
        const key = request.headers.get("X-Sync-Key");
        if (key !== env.SYNC_KEY) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: cors });
        }
        const body = await request.json();
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        sessions.push({ ...body, timestamp: new Date().toISOString() });
        await env.PHYSPROOF.put("sessions", JSON.stringify(sessions.slice(-100)));
        return Response.json({ ok: true }, { headers: cors });
      }

      if (path === "/" || path === "/index.html") {
        return new Response(DASHBOARD_HTML, {
          headers: { "Content-Type": "text/html; charset=utf-8" },
        });
      }

      return new Response("Not found", { status: 404 });
    } catch (err) {
      return Response.json({ error: err.message }, { status: 500, headers: cors });
    }
  }
};

function defaultState() {
  return {
    sorry_db: { stats: { total: 0, done: 0, ready: 0, blocked: 0, stuck: 0 }, sorrys: [] },
    build_status: "no data", synced_at: null,
  };
}

const DASHBOARD_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>PhysProof — Live Proof Intelligence</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&family=IBM+Plex+Sans:wght@400;500;600&display=swap');
*{margin:0;padding:0;box-sizing:border-box}
:root{
  --bg:#08080a;--bg1:#0f1012;--bg2:#16171a;--bg3:#1e1f23;
  --border:#252629;--text:#d4d4d8;--text2:#8b8b93;--text3:#52525a;
  --green:#22c55e;--green-dim:#15803d;--amber:#eab308;--amber-dim:#a16207;
  --red:#ef4444;--red-dim:#b91c1c;--blue:#3b82f6;--blue-dim:#1e40af;
  --purple:#a855f7;--purple-dim:#7e22ce;--coral:#f97316;--pink:#ec4899;
  --cyan:#06b6d4;
  --mono:'JetBrains Mono',monospace;--sans:'IBM Plex Sans',sans-serif;
}
body{background:var(--bg);color:var(--text);font-family:var(--mono);overflow-x:hidden}
.container{max-width:1100px;margin:0 auto;padding:20px}

/* Header */
.header{display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:24px;padding-bottom:16px;border-bottom:1px solid var(--border)}
.logo{font-size:13px;font-weight:700;color:#fff;letter-spacing:0.1em}
.logo span{color:var(--purple)}
.tagline{font-size:10px;color:var(--text3);margin-top:4px;font-family:var(--sans)}
.live-dot{width:6px;height:6px;border-radius:50%;background:var(--green);display:inline-block;animation:pulse 2s infinite;margin-right:6px}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.3}}
.sync-info{font-size:9px;color:var(--text3);text-align:right}

/* Stats */
.stats{display:grid;grid-template-columns:repeat(6,1fr);gap:6px;margin-bottom:20px}
.stat{background:var(--bg1);border:1px solid var(--border);border-radius:6px;padding:12px 8px;text-align:center}
.stat-val{font-size:28px;font-weight:700;line-height:1}
.stat-label{font-size:8px;color:var(--text3);text-transform:uppercase;letter-spacing:.08em;margin-top:6px;font-family:var(--sans)}
.stat-delta{font-size:9px;margin-top:2px}

/* Phase bars */
.phases{display:flex;gap:3px;margin-bottom:20px}
.phase{flex:1}
.phase-name{font-size:8px;color:var(--text3);text-transform:uppercase;letter-spacing:.06em;margin-bottom:3px;font-family:var(--sans)}
.phase-track{height:6px;background:var(--bg2);border-radius:3px;overflow:hidden}
.phase-fill{height:100%;border-radius:3px;transition:width 1s ease}
.phase-pct{font-size:9px;color:var(--text3);margin-top:2px;text-align:center}

/* Main grid: feed left, sorry list right */
.main{display:grid;grid-template-columns:1fr 340px;gap:16px}
@media(max-width:800px){.main{grid-template-columns:1fr}}

/* Activity feed */
.feed{background:var(--bg1);border:1px solid var(--border);border-radius:8px;max-height:680px;overflow-y:auto}
.feed-header{padding:12px 16px;border-bottom:1px solid var(--border);display:flex;justify-content:space-between;align-items:center;position:sticky;top:0;background:var(--bg1);z-index:1}
.feed-title{font-size:10px;font-weight:600;color:var(--text2);text-transform:uppercase;letter-spacing:.06em;font-family:var(--sans)}
.feed::-webkit-scrollbar{width:4px}
.feed::-webkit-scrollbar-track{background:transparent}
.feed::-webkit-scrollbar-thumb{background:var(--border);border-radius:2px}

.event{padding:10px 16px;border-bottom:1px solid #ffffff06;transition:background .15s}
.event:hover{background:#ffffff03}
.event-top{display:flex;align-items:center;gap:8px;margin-bottom:4px}
.event-icon{width:18px;height:18px;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:10px;flex-shrink:0}
.event-type{font-size:9px;font-weight:600;text-transform:uppercase;letter-spacing:.05em}
.event-target{font-size:11px;color:var(--text);font-weight:500}
.event-time{font-size:9px;color:var(--text3);margin-left:auto;white-space:nowrap}
.event-message{font-size:11px;color:var(--text2);line-height:1.5;padding-left:26px;font-family:var(--sans)}
.event-code{font-size:10px;color:var(--cyan);background:var(--bg);border:1px solid var(--border);border-radius:4px;padding:8px 10px;margin:6px 0 0 26px;white-space:pre-wrap;word-break:break-all;max-height:120px;overflow-y:auto;font-family:var(--mono)}
.event-branch{font-size:8px;color:var(--text3);padding-left:26px;margin-top:2px}

/* Event type colors */
.ev-attempt .event-icon{background:#3b82f620;color:var(--blue)}
.ev-error .event-icon{background:#ef444420;color:var(--red)}
.ev-insight .event-icon{background:#a855f720;color:var(--purple)}
.ev-proved .event-icon{background:#22c55e20;color:var(--green)}
.ev-stuck .event-icon{background:#eab30820;color:var(--amber)}
.ev-code .event-icon{background:#06b6d420;color:var(--cyan)}
.ev-strategy .event-icon{background:#ec489920;color:var(--pink)}
.ev-milestone .event-icon{background:#f9731620;color:var(--coral)}
.ev-build .event-icon{background:#52525a20;color:var(--text2)}
.ev-session_start .event-icon{background:#a855f720;color:var(--purple)}
.ev-session_end .event-icon{background:#22c55e20;color:var(--green)}
.ev-note .event-icon{background:#52525a20;color:var(--text3)}

.ev-proved{background:#22c55e08;border-left:2px solid var(--green)}
.ev-milestone{background:#f9731608;border-left:2px solid var(--coral)}
.ev-error .event-message{color:var(--red-dim)}

/* Sorry sidebar */
.sidebar{display:flex;flex-direction:column;gap:12px}
.panel{background:var(--bg1);border:1px solid var(--border);border-radius:8px;overflow:hidden}
.panel-header{padding:10px 14px;border-bottom:1px solid var(--border);font-size:10px;font-weight:600;color:var(--text2);text-transform:uppercase;letter-spacing:.06em;font-family:var(--sans)}

.sorry-item{padding:8px 14px;border-bottom:1px solid #ffffff04;display:grid;grid-template-columns:8px 1fr auto;gap:8px;align-items:center;font-size:10px}
.sorry-dot{width:8px;height:8px;border-radius:50%}
.sorry-name{color:var(--text);font-weight:500;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sorry-meta{color:var(--text3);font-size:9px}
.sorry-status{font-size:8px;padding:2px 6px;border-radius:3px;font-weight:600}

/* Proof journey (mini timeline for a proved sorry) */
.journey{padding:10px 14px}
.journey-title{font-size:10px;color:var(--green);font-weight:600;margin-bottom:8px;font-family:var(--sans)}
.journey-step{display:flex;gap:8px;padding:4px 0;font-size:10px;color:var(--text2)}
.journey-step::before{content:'';width:2px;background:var(--border);flex-shrink:0;margin-top:4px}
.journey-step.j-proved::before{background:var(--green)}
.journey-step.j-error::before{background:var(--red)}
.journey-step.j-insight::before{background:var(--purple)}
.journey-step.j-attempt::before{background:var(--blue)}

/* Lessons panel */
.lesson{padding:8px 14px;border-bottom:1px solid #ffffff04;font-size:10px;color:var(--text2);line-height:1.5;font-family:var(--sans)}
.lesson-tag{font-size:8px;color:var(--purple);font-weight:600;text-transform:uppercase;margin-bottom:2px;font-family:var(--mono)}

/* Footer */
.footer{margin-top:20px;padding:12px 16px;background:var(--bg1);border:1px solid var(--border);border-radius:6px;font-size:10px;color:var(--text3);line-height:1.7;font-family:var(--sans)}
.footer code{color:var(--green);font-family:var(--mono);font-size:9px}

.empty{padding:40px;text-align:center;color:var(--text3);font-size:11px;font-family:var(--sans)}
</style>
</head>
<body>
<div class="container" id="app">
  <div class="empty">Connecting to PhysProof...</div>
</div>

<script>
const ICONS={
  attempt:'▶',error:'✗',insight:'✦',proved:'✓',stuck:'⏸',
  code:'{ }',strategy:'◎',milestone:'★',build:'⚙',
  session_start:'→',session_end:'□',note:'·'
};
const TYPE_LABELS={
  attempt:'attempt',error:'error',insight:'insight',proved:'proved',
  stuck:'stuck',code:'code',strategy:'strategy',milestone:'milestone',
  build:'build',session_start:'session',session_end:'done',note:'note'
};
const STATUS_COLORS={
  done:'#22c55e',ready:'#eab308',open:'#8b8b93',
  blocked:'#52525a',stuck:'#ef4444','in-progress':'#3b82f6'
};

function getPhase(file){
  if(!file)return 1;const f=file.toLowerCase();
  if(f.includes('target')||f.includes('massgap'))return 5;
  if(f.includes('lattice')||f.includes('continuum')||f.includes('transfer'))return 4;
  if(f.includes('qft')||f.includes('wightman')||f.includes('osterwalder')||f.includes('fock')||f.includes('brst')||f.includes('renorm')||f.includes('schrodinger'))return 3;
  if(f.includes('gauge')||f.includes('bundle')||f.includes('connection')||f.includes('curvature')||f.includes('hodge')||f.includes('lie')||f.includes('classical')||f.includes('lagrang')||f.includes('hamilton')||f.includes('noether')||f.includes('maxwell')||f.includes('yang'))return 2;
  return 1;
}
const PHASE_COLORS=['','#22c55e','#a855f7','#f97316','#3b82f6','#ec4899'];
const PHASE_NAMES=['','Foundations','Classical Gauge','Axiomatic QFT','Lattice','The Prize'];

function relTime(iso){
  if(!iso)return'never';
  const m=Math.floor((Date.now()-new Date(iso))/60000);
  if(m<1)return'now';if(m<60)return m+'m';
  const h=Math.floor(m/60);if(h<24)return h+'h';
  return Math.floor(h/24)+'d';
}

function render(data){
  const{state,events,sessions,history}=data;
  const db=state?.sorry_db||{stats:{},sorrys:[]};
  const st=db.stats||{};
  const sorrys=db.sorrys||[];
  const evts=(events||[]).slice().reverse();
  const ls=state?.lessons||'';

  // Build proof journeys: group events by target for recently proved
  const journeys={};
  (events||[]).forEach(e=>{
    if(!e.target)return;
    if(!journeys[e.target])journeys[e.target]=[];
    journeys[e.target].push(e);
  });
  const provedJourneys=Object.entries(journeys)
    .filter(([_,evs])=>evs.some(e=>e.type==='proved'))
    .slice(-3);

  // Extract lessons from recent insights
  const insights=evts.filter(e=>e.type==='insight').slice(0,5);

  // Phase stats
  const ps={};
  for(let p=1;p<=5;p++)ps[p]={total:0,done:0};
  sorrys.forEach(s=>{const p=getPhase(s.file);ps[p].total+=(s.sorry||1);if(s.status==='done')ps[p].done+=(s.sorry||1);});

  document.getElementById('app').innerHTML=\`
    <div class="header">
      <div>
        <div class="logo">PHYS<span>PROOF</span></div>
        <div class="tagline">AI-assisted formal proof system for the Yang-Mills mass gap · Lean4</div>
      </div>
      <div class="sync-info">
        \${state?.synced_at?'<span class="live-dot"></span>synced '+relTime(state.synced_at):'○ awaiting first sync'}
        \${state?.git_hash?'<br>'+state.git_hash:''}
      </div>
    </div>

    <div class="stats">
      <div class="stat"><div class="stat-val" style="color:var(--text)">\${st.total||0}</div><div class="stat-label">Open sorry's</div></div>
      <div class="stat"><div class="stat-val" style="color:var(--green)">\${st.done||0}</div><div class="stat-label">Proven</div></div>
      <div class="stat"><div class="stat-val" style="color:var(--amber)">\${st.ready||0}</div><div class="stat-label">Ready</div></div>
      <div class="stat"><div class="stat-val" style="color:var(--text3)">\${st.blocked||0}</div><div class="stat-label">Blocked</div></div>
      <div class="stat"><div class="stat-val" style="color:var(--red)">\${st.stuck||0}</div><div class="stat-label">Stuck</div></div>
      <div class="stat"><div class="stat-val" style="color:\${state?.build_status==='clean'?'var(--green)':'var(--red)'}">\${state?.build_status==='clean'?'✓':'✗'}</div><div class="stat-label">Build</div></div>
    </div>

    <div class="phases">
      \${[1,2,3,4,5].map(p=>{
        const pct=ps[p].total>0?Math.round(ps[p].done/ps[p].total*100):0;
        return\`<div class="phase">
          <div class="phase-name" style="color:\${PHASE_COLORS[p]}">\${PHASE_NAMES[p]}</div>
          <div class="phase-track"><div class="phase-fill" style="width:\${pct}%;background:\${PHASE_COLORS[p]}"></div></div>
          <div class="phase-pct">\${ps[p].done}/\${ps[p].total}</div>
        </div>\`;
      }).join('')}
    </div>

    <div class="main">
      <!-- Activity feed -->
      <div class="feed">
        <div class="feed-header">
          <div class="feed-title">Live proof activity</div>
          <div style="font-size:9px;color:var(--text3)">\${evts.length} events</div>
        </div>
        \${evts.length===0?'<div class="empty">No activity yet. Start a Claude Code session and use <code>emit.sh</code> to push events.</div>':''}
        \${evts.slice(0,100).map(e=>\`
          <div class="event ev-\${e.type}">
            <div class="event-top">
              <div class="event-icon">\${ICONS[e.type]||'·'}</div>
              <div class="event-type" style="color:\${
                e.type==='proved'?'var(--green)':e.type==='error'?'var(--red)':
                e.type==='insight'?'var(--purple)':e.type==='milestone'?'var(--coral)':
                e.type==='strategy'?'var(--pink)':e.type==='attempt'?'var(--blue)':
                e.type==='stuck'?'var(--amber)':'var(--text3)'
              }">\${TYPE_LABELS[e.type]||e.type}</div>
              \${e.target?'<div class="event-target">'+e.target+'</div>':''}
              <div class="event-time">\${relTime(e.timestamp)}</div>
            </div>
            \${e.message?'<div class="event-message">'+escHtml(e.message)+'</div>':''}
            \${e.type==='code'&&e.message?'<div class="event-code">'+escHtml(e.message)+'</div>':''}
            \${e.branch?'<div class="event-branch">⎇ '+e.branch+' '+( e.git_hash||'')+'</div>':''}
          </div>
        \`).join('')}
      </div>

      <!-- Sidebar -->
      <div class="sidebar">
        \${provedJourneys.length>0?\`
          <div class="panel">
            <div class="panel-header">Proof journeys</div>
            \${provedJourneys.map(([target,evs])=>\`
              <div class="journey">
                <div class="journey-title">✓ \${target}</div>
                \${evs.map(e=>\`
                  <div class="journey-step j-\${e.type}">
                    <span style="color:var(--text3);min-width:32px">\${relTime(e.timestamp)}</span>
                    \${e.message?escHtml(e.message).substring(0,80):'(\${e.type})'}
                  </div>
                \`).join('')}
              </div>
            \`).join('')}
          </div>
        \`:''}

        \${insights.length>0?\`
          <div class="panel">
            <div class="panel-header">Discoveries</div>
            \${insights.map(e=>\`
              <div class="lesson">
                <div class="lesson-tag">\${e.target||'general'}</div>
                \${escHtml(e.message||'')}
              </div>
            \`).join('')}
          </div>
        \`:''}

        <div class="panel">
          <div class="panel-header">Sorry database (\${sorrys.filter(s=>s.status!=='done').length})</div>
          \${sorrys.filter(s=>s.status!=='done').slice(0,15).map(s=>\`
            <div class="sorry-item">
              <div class="sorry-dot" style="background:\${STATUS_COLORS[s.status]||'#555'}"></div>
              <div>
                <div class="sorry-name">\${s.name||'?'}</div>
                <div class="sorry-meta">\${s.difficulty||'?'} · \${s.attempts||0} att · \${(s.blocks||[]).length}→</div>
              </div>
              <div class="sorry-status" style="background:\${STATUS_COLORS[s.status]}22;color:\${STATUS_COLORS[s.status]}">\${s.status}</div>
            </div>
          \`).join('')}
        </div>

        \${sessions&&sessions.length>0?\`
          <div class="panel">
            <div class="panel-header">Sessions</div>
            \${sessions.slice(-5).reverse().map(s=>\`
              <div class="sorry-item" style="grid-template-columns:1fr auto">
                <div>
                  <div class="sorry-name">#\${s.session_id||s.id||'?'}</div>
                  <div class="sorry-meta">\${(s.summary||s.goal||'').substring(0,60)}</div>
                </div>
                <div style="font-size:9px;color:var(--text3)">\${relTime(s.timestamp)}</div>
              </div>
            \`).join('')}
          </div>
        \`:''}
      </div>
    </div>

    <div class="footer">
      <strong style="color:var(--text2)">Emit from Claude Code:</strong>
      <code>./scripts/emit.sh attempt "target" "message"</code> ·
      <code>proved</code> · <code>error</code> · <code>insight</code> ·
      <code>strategy</code> · <code>code</code> · <code>stuck</code> · <code>milestone</code>
    </div>
  \`;
}

function escHtml(s){return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')}

async function fetchAndRender(){
  try{
    const r=await fetch('/api/state');
    const d=await r.json();
    render(d);
  }catch(e){
    document.getElementById('app').innerHTML='<div class="empty" style="color:var(--red)">Failed: '+e.message+'</div>';
  }
}
fetchAndRender();
setInterval(fetchAndRender,15000);
</script>
</body>
</html>`;

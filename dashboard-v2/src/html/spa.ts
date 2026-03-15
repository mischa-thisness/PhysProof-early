/**
 * SPA HTML template for the PhysProof GSD Dashboard.
 *
 * Contains:
 * - WebSocket client with exponential backoff reconnection
 * - Status indicator (green/amber/red dot)
 * - Catch-up on reconnect via lastSeen timestamp
 * - Basic sorry stats display from /api/state
 * - Live event feed panel
 *
 * Minimal academic styling -- Phase 3 does the full visual design.
 */
export const SPA_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>PhysProof GSD Dashboard</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }

    body {
      font-family: Georgia, "Times New Roman", serif;
      background: #faf8f5;
      color: #2c2c2c;
      line-height: 1.6;
      padding: 1.5rem;
      max-width: 960px;
      margin: 0 auto;
    }

    header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      border-bottom: 1px solid #d4c9b8;
      padding-bottom: 1rem;
      margin-bottom: 1.5rem;
    }

    h1 {
      font-size: 1.5rem;
      font-weight: 400;
      letter-spacing: 0.02em;
    }

    .ws-status {
      display: flex;
      align-items: center;
      gap: 0.4rem;
      font-size: 0.8rem;
      color: #666;
    }

    .ws-dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #999;
      transition: background 0.3s ease;
    }

    .ws-dot.green { background: #4caf50; }
    .ws-dot.amber { background: #ff9800; }
    .ws-dot.red { background: #f44336; }

    .stats {
      display: flex;
      gap: 2rem;
      margin-bottom: 1.5rem;
      padding: 1rem;
      background: #f5f0e8;
      border-radius: 4px;
      border: 1px solid #e0d6c8;
    }

    .stat {
      text-align: center;
    }

    .stat-value {
      font-size: 2rem;
      font-weight: 700;
      display: block;
    }

    .stat-label {
      font-size: 0.75rem;
      text-transform: uppercase;
      letter-spacing: 0.08em;
      color: #666;
    }

    .stat-value.open { color: #c62828; }
    .stat-value.done { color: #2e7d32; }

    #feed {
      border: 1px solid #e0d6c8;
      border-radius: 4px;
      max-height: 400px;
      overflow-y: auto;
      background: #fff;
    }

    .feed-header {
      padding: 0.6rem 1rem;
      font-size: 0.8rem;
      text-transform: uppercase;
      letter-spacing: 0.08em;
      color: #666;
      border-bottom: 1px solid #e0d6c8;
      background: #faf8f5;
      position: sticky;
      top: 0;
    }

    .feed-item {
      padding: 0.5rem 1rem;
      border-bottom: 1px solid #f0ebe3;
      font-size: 0.85rem;
    }

    .feed-item:last-child { border-bottom: none; }

    .feed-item .time {
      color: #999;
      font-size: 0.75rem;
      margin-right: 0.5rem;
      font-family: monospace;
    }

    .feed-item .type {
      font-weight: 600;
      margin-right: 0.3rem;
    }

    .feed-empty {
      padding: 2rem;
      text-align: center;
      color: #999;
      font-style: italic;
    }

    footer {
      margin-top: 1.5rem;
      padding-top: 1rem;
      border-top: 1px solid #d4c9b8;
      font-size: 0.75rem;
      color: #999;
      text-align: center;
    }
  </style>
</head>
<body>
  <header>
    <h1>PhysProof GSD Dashboard</h1>
    <div class="ws-status">
      <div class="ws-dot" id="wsDot"></div>
      <span id="wsLabel">connecting</span>
    </div>
  </header>

  <div class="stats" id="stats">
    <div class="stat">
      <span class="stat-value open" id="statOpen">--</span>
      <span class="stat-label">Open Sorrys</span>
    </div>
    <div class="stat">
      <span class="stat-value done" id="statDone">--</span>
      <span class="stat-label">Proved</span>
    </div>
    <div class="stat">
      <span class="stat-value" id="statTotal">--</span>
      <span class="stat-label">Total</span>
    </div>
  </div>

  <div id="feed">
    <div class="feed-header">Live Feed</div>
    <div class="feed-empty" id="feedEmpty">Waiting for events...</div>
  </div>

  <footer>
    PhysProof v2 &mdash; Lean4 Theorem Proving Dashboard
  </footer>

  <script>
    class DashboardWS {
      constructor() {
        this.ws = null;
        this.attempt = 0;
        this.lastSeen = 0;
        this.maxDelay = 30000;
      }

      connect() {
        const proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
        this.ws = new WebSocket(proto + '//' + location.host + '/ws');

        this.ws.onopen = () => {
          this.attempt = 0;
          this.setIndicator('green', 'connected');
          if (this.lastSeen > 0) {
            this.ws.send(JSON.stringify({ type: 'catch-up', lastSeen: this.lastSeen }));
          }
        };

        this.ws.onmessage = (e) => {
          try {
            const data = JSON.parse(e.data);
            this.lastSeen = Date.now();
            if (data.type === 'catch-up' && Array.isArray(data.events)) {
              data.events.forEach(ev => this.addEvent(ev));
            } else {
              this.addEvent(data);
            }
          } catch {}
        };

        this.ws.onclose = () => {
          this.setIndicator('amber', 'reconnecting');
          const delay = Math.min(1000 * Math.pow(2, this.attempt), this.maxDelay);
          this.attempt++;
          setTimeout(() => this.connect(), delay);
        };

        this.ws.onerror = () => {
          this.setIndicator('red', 'error');
          if (this.ws) this.ws.close();
        };
      }

      setIndicator(color, label) {
        const dot = document.getElementById('wsDot');
        const lbl = document.getElementById('wsLabel');
        dot.className = 'ws-dot ' + color;
        lbl.textContent = label;
      }

      addEvent(event) {
        const feed = document.getElementById('feed');
        const empty = document.getElementById('feedEmpty');
        if (empty) empty.remove();

        const item = document.createElement('div');
        item.className = 'feed-item';

        const time = event.received_at || event.timestamp || '';
        const timeStr = time ? new Date(time).toLocaleTimeString() : '';

        item.innerHTML =
          '<span class="time">' + timeStr + '</span>' +
          '<span class="type">[' + (event.type || '?') + ']</span> ' +
          (event.target ? '<strong>' + event.target + '</strong> ' : '') +
          (event.message || '');

        // Insert after header (position 1)
        const header = feed.querySelector('.feed-header');
        if (header && header.nextSibling) {
          feed.insertBefore(item, header.nextSibling);
        } else {
          feed.appendChild(item);
        }

        // Keep feed manageable (max 200 items)
        const items = feed.querySelectorAll('.feed-item');
        if (items.length > 200) {
          items[items.length - 1].remove();
        }
      }
    }

    // Load initial state
    async function loadState() {
      try {
        const res = await fetch('/api/state');
        const state = await res.json();
        const stats = state?.sorry_db?.stats || {};
        document.getElementById('statOpen').textContent = stats.open ?? '--';
        document.getElementById('statDone').textContent = stats.done ?? '--';
        document.getElementById('statTotal').textContent =
          (stats.open != null && stats.done != null)
            ? (stats.open + stats.done)
            : '--';
      } catch {}
    }

    // Load recent events on page load
    async function loadRecentEvents() {
      try {
        const res = await fetch('/api/events');
        const events = await res.json();
        if (Array.isArray(events) && events.length > 0) {
          // Show most recent 50, oldest first so newest ends up on top
          const recent = events.slice(-50);
          recent.forEach(ev => dashWS.addEvent(ev));
          dashWS.lastSeen = Date.now();
        }
      } catch {}
    }

    // Initialize
    loadState();
    const dashWS = new DashboardWS();
    loadRecentEvents();
    dashWS.connect();
  </script>
</body>
</html>`;

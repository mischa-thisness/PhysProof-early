/**
 * SPA HTML template for the PhysProof GSD Dashboard.
 *
 * Contains:
 * - WebSocket client with exponential backoff reconnection
 * - Status indicator (green/amber/red dot)
 * - Catch-up on reconnect via lastSeen timestamp
 * - Basic sorry stats display from /api/state
 * - D3 force-directed dependency graph with phase clustering
 * - Live event feed panel
 *
 * D3 graph features:
 * - File-level nodes (~42) with color-coded status
 * - Fill-percentage circles (proved/total ratio)
 * - Phase clustering with convex hull outlines
 * - Edges with directional indication
 * - Zoom, pan, and drag interactions
 * - ResizeObserver for dynamic sizing
 * - Variable node sizing by declaration count
 */
export const SPA_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>PhysProof GSD Dashboard</title>
  <script src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }

    body {
      font-family: Georgia, "Times New Roman", serif;
      background: #faf8f5;
      color: #2c2c2c;
      line-height: 1.6;
      padding: 1.5rem;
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

    #graph-container {
      width: 100%;
      height: 65vh;
      min-height: 400px;
      position: relative;
      border: 1px solid #e0d6c8;
      border-radius: 4px;
      background: #fff;
      margin-bottom: 1.5rem;
      overflow: hidden;
    }

    #graph-container svg {
      display: block;
    }

    #graph-loading {
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      color: #999;
      font-style: italic;
      font-size: 0.9rem;
    }

    .node text {
      font-size: 10px;
      fill: #555;
      pointer-events: none;
    }

    .node:hover circle {
      stroke-width: 3;
    }

    .node { cursor: pointer; }

    .hull {
      fill-opacity: 0.06;
      stroke-opacity: 0.3;
      stroke-width: 1.5;
    }

    .phase-label {
      font-size: 16px;
      fill: #555;
      font-weight: 700;
      text-anchor: middle;
      pointer-events: none;
      letter-spacing: 0.05em;
      text-transform: uppercase;
    }

    @keyframes pulse {
      0%, 100% { opacity: 0.7; }
      50% { opacity: 1; }
    }
    .node-in-progress circle.fill-circle {
      animation: pulse 2s ease-in-out infinite;
    }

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

    /* ===== Detail Sidebar ===== */
    .sidebar {
      position: fixed;
      top: 0;
      right: 0;
      width: 380px;
      max-width: 90vw;
      height: 100vh;
      background: #faf8f5;
      border-left: 1px solid #d4c9b8;
      padding: 1.5rem;
      overflow-y: auto;
      transform: translateX(100%);
      transition: transform 0.3s ease;
      z-index: 100;
      box-shadow: -4px 0 12px rgba(0,0,0,0.08);
    }

    .sidebar.visible {
      transform: translateX(0);
    }

    .sidebar-close {
      position: absolute;
      top: 0.8rem;
      right: 0.8rem;
      background: none;
      border: none;
      font-size: 1.5rem;
      cursor: pointer;
      color: #666;
      padding: 0.3rem 0.5rem;
      line-height: 1;
    }

    .sidebar-close:hover {
      color: #333;
    }

    .sidebar h2 {
      font-size: 1.1rem;
      font-weight: 600;
      margin-bottom: 0.5rem;
      padding-right: 2rem;
    }

    .sidebar-meta {
      font-size: 0.8rem;
      color: #666;
      margin-bottom: 1rem;
      padding-bottom: 0.8rem;
      border-bottom: 1px solid #e0d6c8;
    }

    .sidebar-actions {
      margin-bottom: 0.8rem;
    }

    .sidebar-actions button {
      font-size: 0.75rem;
      padding: 0.3rem 0.6rem;
      border: 1px solid #d4c9b8;
      border-radius: 3px;
      background: #fff;
      cursor: pointer;
      color: #555;
    }

    .sidebar-actions button:hover {
      background: #f5f0e8;
    }

    .sorry-item {
      padding: 0.5rem 0;
      border-bottom: 1px solid #f0ebe3;
      cursor: pointer;
    }

    .sorry-item:hover {
      background: #f5f0e8;
    }

    .sorry-item .sorry-header {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      font-size: 0.85rem;
    }

    .sorry-status-dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      flex-shrink: 0;
    }

    .sorry-status-dot.open { background: #c62828; }
    .sorry-status-dot.done { background: #2e7d32; }

    .sorry-name {
      font-family: monospace;
      font-size: 0.8rem;
      flex: 1;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .sorry-line {
      font-size: 0.7rem;
      color: #999;
    }

    .sorry-detail {
      display: none;
      padding: 0.5rem 0 0.5rem 1rem;
      font-size: 0.8rem;
      color: #444;
      border-left: 2px solid #e0d6c8;
      margin: 0.3rem 0;
    }

    .sorry-detail.expanded {
      display: block;
    }

    .sorry-detail dt {
      font-weight: 600;
      color: #666;
      margin-top: 0.4rem;
      font-size: 0.75rem;
      text-transform: uppercase;
      letter-spacing: 0.05em;
    }

    .sorry-detail dd {
      margin: 0.1rem 0 0.3rem 0;
    }

    .sorry-detail pre {
      background: #f5f0e8;
      padding: 0.4rem;
      border-radius: 3px;
      font-size: 0.75rem;
      overflow-x: auto;
      white-space: pre-wrap;
      word-break: break-word;
    }

    /* Declaration node styles (smaller than file nodes) */
    .decl-node circle {
      stroke-width: 1.5;
    }

    .decl-node text {
      font-size: 8px;
      fill: #666;
    }

    .cluster-enclosure {
      fill-opacity: 0.08;
      stroke-opacity: 0.35;
      stroke-width: 2;
      stroke-dasharray: 6 3;
      pointer-events: none;
    }

    /* ===== Search Bar ===== */
    .graph-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 0.5rem;
      gap: 1rem;
    }

    .search-bar {
      display: flex;
      gap: 0.4rem;
      flex: 1;
      max-width: 480px;
    }

    .search-bar input {
      flex: 1;
      padding: 0.4rem 0.7rem;
      border: 1px solid #d4c9b8;
      border-radius: 3px;
      font-family: Georgia, "Times New Roman", serif;
      font-size: 0.85rem;
      background: #fff;
      color: #2c2c2c;
      outline: none;
      transition: border-color 0.2s;
    }

    .search-bar input:focus {
      border-color: #8b7355;
    }

    .search-bar input::placeholder {
      color: #aaa;
      font-style: italic;
    }

    .search-bar button {
      padding: 0.4rem 0.8rem;
      border: 1px solid #d4c9b8;
      border-radius: 3px;
      background: #f5f0e8;
      font-family: Georgia, "Times New Roman", serif;
      font-size: 0.8rem;
      cursor: pointer;
      color: #555;
      white-space: nowrap;
    }

    .search-bar button:hover {
      background: #ebe4d8;
    }

    .graph-toolbar .graph-label {
      font-size: 0.8rem;
      text-transform: uppercase;
      letter-spacing: 0.08em;
      color: #999;
    }

    /* ===== Search Results in Sidebar ===== */
    .search-result-item {
      padding: 0.6rem 0;
      border-bottom: 1px solid #f0ebe3;
      cursor: pointer;
    }

    .search-result-item:hover {
      background: #f5f0e8;
    }

    .search-result-name {
      font-family: monospace;
      font-size: 0.85rem;
      font-weight: 600;
      color: #2c2c2c;
    }

    .search-result-file {
      font-size: 0.7rem;
      color: #888;
      margin-top: 0.15rem;
    }

    .search-result-snippet {
      font-size: 0.75rem;
      color: #555;
      margin-top: 0.3rem;
      line-height: 1.4;
      max-height: 4.8em;
      overflow: hidden;
      white-space: pre-wrap;
      word-break: break-word;
      font-family: monospace;
      background: #f5f0e8;
      padding: 0.3rem 0.5rem;
      border-radius: 3px;
      border-left: 2px solid #d4c9b8;
    }

    .search-result-score {
      font-size: 0.65rem;
      color: #aaa;
      margin-top: 0.2rem;
    }

    .search-loading,
    .search-empty {
      text-align: center;
      color: #999;
      font-style: italic;
      padding: 2rem 0;
    }

    .search-clear {
      font-size: 0.75rem;
      color: #888;
      cursor: pointer;
      text-decoration: underline;
      margin-left: 0.5rem;
    }

    .search-clear:hover {
      color: #555;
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

  <div class="graph-toolbar">
    <div class="search-bar">
      <input type="text" id="searchInput" placeholder="Search definitions, theorems, comments...">
      <button id="searchBtn">Search</button>
    </div>
    <span class="graph-label">Dependency Graph</span>
  </div>

  <div id="graph-container">
    <div id="graph-loading">Loading graph...</div>
  </div>

  <div id="feed">
    <div class="feed-header">Live Feed</div>
    <div class="feed-empty" id="feedEmpty">Waiting for events...</div>
  </div>

  <div id="detail-sidebar" class="sidebar hidden">
    <button class="sidebar-close" id="sidebarClose">&times;</button>
    <h2 id="sidebar-title"></h2>
    <div class="sidebar-meta" id="sidebarMeta"></div>
    <div class="sidebar-actions" id="sidebarActions"></div>
    <div class="sidebar-sorrys" id="sidebarSorrys"></div>
  </div>

  <footer>
    PhysProof v2 &mdash; Lean4 Theorem Proving Dashboard
  </footer>

  <script>
    // ===== WebSocket Client =====
    class DashboardWS {
      constructor() {
        this.ws = null;
        this.attempt = 0;
        this.lastSeen = 0;
        this.maxDelay = 30000;
      }

      connect() {
        var proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
        this.ws = new WebSocket(proto + '//' + location.host + '/ws');

        this.ws.onopen = function() {
          dashWS.attempt = 0;
          dashWS.setIndicator('green', 'connected');
          if (dashWS.lastSeen > 0) {
            dashWS.ws.send(JSON.stringify({ type: 'catch-up', lastSeen: dashWS.lastSeen }));
          }
        };

        this.ws.onmessage = function(e) {
          try {
            var data = JSON.parse(e.data);
            dashWS.lastSeen = Date.now();
            if (data.type === 'catch-up' && Array.isArray(data.events)) {
              data.events.forEach(function(ev) { dashWS.addEvent(ev); });
            } else {
              dashWS.addEvent(data);
            }
          } catch(err) {}
        };

        this.ws.onclose = function() {
          dashWS.setIndicator('amber', 'reconnecting');
          var delay = Math.min(1000 * Math.pow(2, dashWS.attempt), dashWS.maxDelay);
          dashWS.attempt++;
          setTimeout(function() { dashWS.connect(); }, delay);
        };

        this.ws.onerror = function() {
          dashWS.setIndicator('red', 'error');
          if (dashWS.ws) dashWS.ws.close();
        };
      }

      setIndicator(color, label) {
        var dot = document.getElementById('wsDot');
        var lbl = document.getElementById('wsLabel');
        dot.className = 'ws-dot ' + color;
        lbl.textContent = label;
      }

      addEvent(event) {
        var feed = document.getElementById('feed');
        var empty = document.getElementById('feedEmpty');
        if (empty) empty.remove();

        var item = document.createElement('div');
        item.className = 'feed-item';

        var time = event.received_at || event.timestamp || '';
        var timeStr = time ? new Date(time).toLocaleTimeString() : '';

        item.innerHTML =
          '<span class="time">' + timeStr + '</span>' +
          '<span class="type">[' + (event.type || '?') + ']</span> ' +
          (event.target ? '<strong>' + event.target + '</strong> ' : '') +
          (event.message || '');

        var header = feed.querySelector('.feed-header');
        if (header && header.nextSibling) {
          feed.insertBefore(item, header.nextSibling);
        } else {
          feed.appendChild(item);
        }

        var items = feed.querySelectorAll('.feed-item');
        if (items.length > 200) {
          items[items.length - 1].remove();
        }

        // --- Graph update logic ---
        if (!graphNodes || !graphNodes.length) return;

        if (event.type === 'sorry_resolved' && event.target) {
          // Find which file-level node contains this sorry
          var fileNode = null;
          for (var gi = 0; gi < graphNodes.length; gi++) {
            var gn = graphNodes[gi];
            if (gn.sorrys && gn.sorrys.some(function(s) { return s.name === event.target; })) {
              fileNode = gn;
              break;
            }
          }

          if (fileNode) {
            // Update the sorry status in the node data
            var sorry = null;
            for (var si = 0; si < fileNode.sorrys.length; si++) {
              if (fileNode.sorrys[si].name === event.target) {
                sorry = fileNode.sorrys[si];
                break;
              }
            }
            if (sorry) sorry.status = 'done';

            // Recalculate file node stats
            var proved = 0;
            for (var pi = 0; pi < fileNode.sorrys.length; pi++) {
              if (fileNode.sorrys[pi].status !== 'open') proved++;
            }
            fileNode.provedCount = proved;
            fileNode.sorryCount = fileNode.totalDeclarations - proved;
            fileNode.fillRatio = fileNode.totalDeclarations > 0 ? proved / fileNode.totalDeclarations : 0;

            // Update overall status
            if (fileNode.sorryCount === 0) {
              fileNode.status = 'proved';
            } else if (fileNode.provedCount > 0) {
              fileNode.status = 'partial';
            }

            // Animate fill transition (1.5s)
            window._animateFillTransition(fileNode, 1500);

            // Trigger ripple cascade to downstream dependents
            window._triggerRipple(fileNode.id);

            // If sidebar is showing this node, refresh its content
            if (window._sidebarNodeId === fileNode.id) {
              showSidebar(fileNode, 'file');
            }
          }
        }

        if (event.type === 'sorry_start' && event.target) {
          // Mark sorry as in-progress
          var targetNode = null;
          for (var ti = 0; ti < graphNodes.length; ti++) {
            var tn = graphNodes[ti];
            if (tn.sorrys && tn.sorrys.some(function(s) { return s.name === event.target; })) {
              targetNode = tn;
              break;
            }
          }
          if (targetNode) {
            var targetSorry = null;
            for (var tsi = 0; tsi < targetNode.sorrys.length; tsi++) {
              if (targetNode.sorrys[tsi].name === event.target) {
                targetSorry = targetNode.sorrys[tsi];
                break;
              }
            }
            if (targetSorry) targetSorry.status = 'in-progress';
            targetNode.status = 'in-progress';
            window._updateNodeStatus(targetNode.id, 'in-progress');
          }
        }

        if (event.type === 'state_refresh') {
          // Reload state from API and rebuild graph
          fetch('/api/state')
            .then(function(res) { return res.json(); })
            .then(function(state) {
              window._graphState = state;
              initGraph(state);
            })
            .catch(function() {});
        }
      }
    }

    // ===== Phase Configuration =====
    var phasePositions = {
      'Analysis':          { x: 0.5,  y: 0.2  },
      'Geometry':          { x: 0.85, y: 0.35 },
      'Algebra':           { x: 0.85, y: 0.65 },
      'Foundations':       { x: 0.15, y: 0.35 },
      'Physics/Classical': { x: 0.15, y: 0.65 },
      'Physics/Quantum':   { x: 0.35, y: 0.8  },
      'Physics/QFT':       { x: 0.65, y: 0.8  },
      'Targets':           { x: 0.5,  y: 0.95 }
    };

    var phaseColors = {
      'Analysis':          '#5c6bc0',
      'Geometry':          '#26a69a',
      'Algebra':           '#8d6e63',
      'Foundations':       '#78909c',
      'Physics/Classical': '#7e57c2',
      'Physics/Quantum':   '#ef5350',
      'Physics/QFT':       '#ff7043',
      'Targets':           '#ffa726'
    };

    function statusColor(d) {
      if (d.status === 'proved') return '#2e7d32';
      if (d.status === 'in-progress') return '#ff9800';
      if (d.status === 'planned') return '#888';
      return '#c62828';
    }

    function nodeRadius(d) {
      return Math.max(8, Math.min(25, 5 + Math.sqrt(d.totalDeclarations) * 3));
    }

    // ===== Graph Data Model =====
    function classifyPhase(filePath) {
      if (!filePath) return 'Targets';
      var fp = filePath.replace(/\\\\/g, '/');
      if (fp.indexOf('Analysis/') !== -1) return 'Analysis';
      if (fp.indexOf('Geometry/') !== -1) return 'Geometry';
      if (fp.indexOf('Algebra/') !== -1) return 'Algebra';
      if (fp.indexOf('Foundations/') !== -1) return 'Foundations';
      if (fp.indexOf('Physics/Classical') !== -1 || fp.indexOf('Classical/') !== -1) return 'Physics/Classical';
      if (fp.indexOf('Physics/Quantum') !== -1 || fp.indexOf('Quantum/') !== -1) return 'Physics/Quantum';
      if (fp.indexOf('Physics/QFT') !== -1 || fp.indexOf('QFT/') !== -1) return 'Physics/QFT';
      if (fp.indexOf('Targets/') !== -1) return 'Targets';
      return 'Foundations';
    }

    function buildGraphData(state) {
      var sorrys = (state && state.sorry_db && state.sorry_db.sorrys) || [];
      var rawEdges = (state && state.sorry_db && state.sorry_db.edges) || [];

      // Group sorrys by file
      var fileMap = {};
      sorrys.forEach(function(s) {
        if (!fileMap[s.file]) {
          fileMap[s.file] = [];
        }
        fileMap[s.file].push(s);
      });

      // Build file-level nodes
      var nodes = [];
      var nodeIds = {};
      Object.keys(fileMap).forEach(function(file) {
        var entries = fileMap[file];
        var moduleId = file.replace(/\\.lean\$/, '').replace(/\\//g, '.');
        var parts = file.split('/');
        var label = parts[parts.length - 1].replace(/\\.lean$/, '');
        var phase = classifyPhase(file);
        var total = entries.length;
        var openCount = 0;
        var provedCount = 0;
        var hasInProgress = false;
        entries.forEach(function(e) {
          if (e.status === 'open') {
            openCount++;
          } else {
            provedCount++;
          }
          if (e.status === 'in-progress') hasInProgress = true;
        });
        var fillRatio = total > 0 ? provedCount / total : 0;
        var status;
        if (provedCount === total) {
          status = 'proved';
        } else if (openCount === total) {
          status = 'sorry';
        } else if (hasInProgress) {
          status = 'in-progress';
        } else {
          status = 'partial';
        }

        var node = {
          id: moduleId,
          file: file,
          label: label,
          phase: phase,
          totalDeclarations: total,
          sorryCount: openCount,
          provedCount: provedCount,
          fillRatio: fillRatio,
          status: status,
          sorrys: entries
        };
        nodes.push(node);
        nodeIds[moduleId] = true;
      });

      // Map edges to file-level node IDs, deduplicate
      var edgeSet = {};
      var links = [];
      rawEdges.forEach(function(e) {
        var srcId = e.source.replace(/\\.lean\$/, '').replace(/\\//g, '.');
        var tgtId = e.target.replace(/\\.lean\$/, '').replace(/\\//g, '.');
        if (srcId === tgtId) return;
        if (!nodeIds[srcId] || !nodeIds[tgtId]) return;
        var key = srcId + '->' + tgtId;
        if (!edgeSet[key]) {
          edgeSet[key] = true;
          links.push({ source: srcId, target: tgtId });
        }
      });

      return { nodes: nodes, links: links };
    }

    // ===== Expand/Collapse =====
    window._expandedNodes = {};

    function createClipForNode(d) {
      var r = nodeRadius(d);
      var clipId = 'fill-' + _nextClipIndex;
      var fillY = r - 2 * r * d.fillRatio;
      var clip = graphDefs.append('clipPath').attr('id', clipId);
      clip.append('rect')
        .attr('x', -r)
        .attr('y', fillY)
        .attr('width', 2 * r)
        .attr('height', 2 * r)
        .attr('class', 'fill-rect');
      d._clipIndex = _nextClipIndex;
      _nextClipIndex++;
    }

    function rerenderNodes() {
      if (!nodeGroup || !linkGroup || !graphSimulation) return;

      // Re-join node data
      nodeElements = nodeGroup.selectAll('.node')
        .data(graphNodes, function(d) { return d.id; });

      // Remove exiting nodes
      nodeElements.exit().remove();

      // Enter new nodes
      var entered = nodeElements.enter().append('g')
        .attr('class', function(d) {
          var cls = d.isDeclarationNode ? 'node decl-node' : 'node';
          if (d.status === 'in-progress') cls += ' node-in-progress';
          return cls;
        });

      entered.append('circle')
        .attr('class', 'hit-area')
        .attr('r', function(d) { return nodeRadius(d); })
        .attr('fill', 'transparent')
        .attr('stroke', 'none');

      entered.append('circle')
        .attr('class', 'outline-circle')
        .attr('r', function(d) { return nodeRadius(d); })
        .attr('fill', 'none')
        .attr('stroke', function(d) { return statusColor(d); })
        .attr('stroke-width', function(d) { return d.isDeclarationNode ? 1.5 : 2; })
        .attr('stroke-dasharray', function(d) {
          return d.status === 'planned' ? '4 3' : null;
        });

      entered.append('circle')
        .attr('class', 'fill-circle')
        .attr('r', function(d) { return nodeRadius(d); })
        .attr('fill', function(d) { return statusColor(d); })
        .attr('opacity', 0.7)
        .attr('clip-path', function(d) { return 'url(#fill-' + d._clipIndex + ')'; });

      entered.append('text')
        .attr('dy', function(d) { return nodeRadius(d) + 14; })
        .attr('text-anchor', 'middle')
        .text(function(d) { return d.label; });

      // Merge enter + update selections
      nodeElements = entered.merge(nodeElements);

      // Re-apply click handler
      nodeElements.on('click', function(event, d) {
        event.stopPropagation();
        if (d.isDeclarationNode) {
          showSidebar(d, 'declaration');
        } else {
          expandNode(d);
          showSidebar(d, 'file');
        }
      });

      // Re-apply double-click handler for collapse
      nodeElements.on('dblclick', function(event, d) {
        event.stopPropagation();
        if (d.isDeclarationNode && d.parentFileId) {
          collapseNode(d.parentFileId);
        }
      });

      // Re-apply drag
      nodeElements.call(d3.drag()
        .on('start', function(event, d) {
          if (!event.active) graphSimulation.alphaTarget(0.3).restart();
          d.fx = d.x;
          d.fy = d.y;
        })
        .on('drag', function(event, d) {
          d.fx = event.x;
          d.fy = event.y;
        })
        .on('end', function(event, d) {
          if (!event.active) graphSimulation.alphaTarget(0);
          d.fx = null;
          d.fy = null;
        }));

      // Re-join link data
      linkElements = linkGroup.selectAll('line')
        .data(graphLinks, function(d) {
          var srcId = typeof d.source === 'object' ? d.source.id : d.source;
          var tgtId = typeof d.target === 'object' ? d.target.id : d.target;
          return srcId + '->' + tgtId;
        });

      linkElements.exit().remove();

      var enteredLinks = linkElements.enter().append('line')
        .attr('stroke', '#bbb')
        .attr('stroke-width', 1.5)
        .attr('stroke-opacity', 0.6);

      linkElements = enteredLinks.merge(linkElements);
    }

    function expandNode(fileNode) {
      if (!fileNode || !fileNode.id) return;
      if (window._expandedNodes[fileNode.id]) return; // already expanded

      var entries = fileNode.sorrys || [];
      if (entries.length === 0) return;

      // Cap at 12 visible declaration nodes
      var showEntries = entries;
      var summaryNode = null;
      if (entries.length > 12) {
        showEntries = entries.slice(0, 11);
        summaryNode = {
          id: fileNode.id + '::_more',
          parentFileId: fileNode.id,
          isDeclarationNode: true,
          isSummaryNode: true,
          label: '+' + (entries.length - 11) + ' more',
          fullName: fileNode.id + '::_more',
          x: fileNode.x + (Math.random() - 0.5) * 20,
          y: fileNode.y + (Math.random() - 0.5) * 20,
          status: 'sorry',
          sorry: {},
          phase: fileNode.phase,
          totalDeclarations: entries.length - 11,
          sorryCount: 0,
          provedCount: 0,
          fillRatio: 0,
          sorrys: entries.slice(11),
          file: fileNode.file
        };
      }

      // Create declaration nodes
      var declNodes = [];
      showEntries.forEach(function(sorry) {
        var dn = {
          id: fileNode.id + '::' + sorry.name,
          parentFileId: fileNode.id,
          isDeclarationNode: true,
          label: sorry.name ? sorry.name.split('.').pop() : '(unnamed)',
          fullName: sorry.name,
          x: fileNode.x + (Math.random() - 0.5) * 20,
          y: fileNode.y + (Math.random() - 0.5) * 20,
          status: sorry.status === 'open' ? 'sorry' : 'proved',
          sorry: sorry,
          phase: fileNode.phase,
          totalDeclarations: 1,
          sorryCount: sorry.status === 'open' ? 1 : 0,
          provedCount: sorry.status !== 'open' ? 1 : 0,
          fillRatio: sorry.status !== 'open' ? 1 : 0,
          sorrys: [sorry],
          file: fileNode.file
        };
        declNodes.push(dn);
      });
      if (summaryNode) {
        declNodes.push(summaryNode);
      }

      // Remove file node from the nodes array
      var fileNodeIndex = graphNodes.indexOf(fileNode);
      if (fileNodeIndex !== -1) {
        graphNodes.splice(fileNodeIndex, 1);
      }

      // Remove clipPath for the file node
      graphDefs.select('#fill-' + fileNode._clipIndex).remove();

      // Hide edges connected to this file node
      var hiddenEdges = [];
      linkGroup.selectAll('line').each(function(d, i) {
        var srcId = typeof d.source === 'object' ? d.source.id : d.source;
        var tgtId = typeof d.target === 'object' ? d.target.id : d.target;
        if (srcId === fileNode.id || tgtId === fileNode.id) {
          d3.select(this).style('display', 'none');
          hiddenEdges.push(d);
        }
      });

      // Add declaration nodes
      declNodes.forEach(function(dn) {
        createClipForNode(dn);
        graphNodes.push(dn);
      });

      // Create intra-cluster links for tight clustering
      var clusterLinks = [];
      for (var i = 0; i < declNodes.length; i++) {
        for (var j = i + 1; j < declNodes.length; j++) {
          var cl = { source: declNodes[i].id, target: declNodes[j].id, _isClusterLink: true };
          clusterLinks.push(cl);
          graphLinks.push(cl);
        }
      }

      // Draw cluster enclosure
      var enclosureId = 'cluster-enc-' + fileNode.id.replace(/\\./g, '-');
      var encColor = phaseColors[fileNode.phase] || '#999';
      hullGroup.append('circle')
        .attr('id', enclosureId)
        .attr('class', 'cluster-enclosure')
        .attr('cx', fileNode.x || 0)
        .attr('cy', fileNode.y || 0)
        .attr('r', 60)
        .attr('fill', encColor)
        .attr('stroke', encColor);

      // Store expansion state
      window._expandedNodes[fileNode.id] = {
        originalNode: fileNode,
        declNodes: declNodes,
        hiddenEdges: hiddenEdges,
        clusterLinks: clusterLinks,
        enclosureId: enclosureId
      };

      // Update global references
      window._graphNodes = graphNodes;
      window._graphLinks = graphLinks;

      // Re-render and restart simulation
      rerenderNodes();

      // Update simulation with new nodes
      graphSimulation.nodes(graphNodes);
      graphSimulation.force('link', d3.forceLink(graphLinks)
        .id(function(d) { return d.id; })
        .distance(function(d) { return d._isClusterLink ? 15 : 80; })
        .strength(function(d) { return d._isClusterLink ? 0.8 : 0.4; }));
      graphSimulation.alpha(0.3).restart();
    }

    function collapseNode(fileNodeId) {
      var state = window._expandedNodes[fileNodeId];
      if (!state) return;

      var declNodes = state.declNodes;
      var originalNode = state.originalNode;

      // Calculate centroid of declaration cluster
      var cx = 0, cy = 0, count = 0;
      declNodes.forEach(function(dn) {
        if (dn.x != null && dn.y != null) {
          cx += dn.x;
          cy += dn.y;
          count++;
        }
      });
      if (count > 0) {
        originalNode.x = cx / count;
        originalNode.y = cy / count;
      }

      // Remove declaration nodes from graphNodes
      graphNodes = graphNodes.filter(function(d) {
        return d.parentFileId !== fileNodeId;
      });

      // Remove cluster links from graphLinks
      graphLinks = graphLinks.filter(function(d) {
        return !d._isClusterLink ||
          !(declNodes.some(function(dn) {
            var srcId = typeof d.source === 'object' ? d.source.id : d.source;
            var tgtId = typeof d.target === 'object' ? d.target.id : d.target;
            return srcId === dn.id || tgtId === dn.id;
          }));
      });

      // Remove clipPaths for declaration nodes
      declNodes.forEach(function(dn) {
        graphDefs.select('#fill-' + dn._clipIndex).remove();
      });

      // Recalculate file node stats from sorrys (in case a sorry resolved while expanded)
      var entries = originalNode.sorrys || [];
      var openCount = 0, provedCount = 0, hasInProgress = false;
      entries.forEach(function(e) {
        if (e.status === 'open') openCount++;
        else provedCount++;
        if (e.status === 'in-progress') hasInProgress = true;
      });
      originalNode.sorryCount = openCount;
      originalNode.provedCount = provedCount;
      originalNode.totalDeclarations = entries.length;
      originalNode.fillRatio = entries.length > 0 ? provedCount / entries.length : 0;
      if (provedCount === entries.length) originalNode.status = 'proved';
      else if (openCount === entries.length) originalNode.status = 'sorry';
      else if (hasInProgress) originalNode.status = 'in-progress';
      else originalNode.status = 'partial';

      // Re-add original file node
      createClipForNode(originalNode);
      graphNodes.push(originalNode);

      // Restore hidden edges
      state.hiddenEdges.forEach(function(d) {
        linkGroup.selectAll('line')
          .filter(function(ld) { return ld === d; })
          .style('display', null);
      });

      // Remove cluster enclosure
      if (state.enclosureId) {
        hullGroup.select('#' + state.enclosureId).remove();
      }

      // Clean up expansion state
      delete window._expandedNodes[fileNodeId];

      // Update global references
      window._graphNodes = graphNodes;
      window._graphLinks = graphLinks;

      // Re-render and restart simulation
      rerenderNodes();

      graphSimulation.nodes(graphNodes);
      graphSimulation.force('link', d3.forceLink(graphLinks)
        .id(function(d) { return d.id; })
        .distance(function(d) { return d._isClusterLink ? 15 : 80; })
        .strength(function(d) { return d._isClusterLink ? 0.8 : 0.4; }));
      graphSimulation.alpha(0.2).restart();

      // If sidebar was showing this file, close it directly (no re-collapse)
      if (window._sidebarNodeId === fileNodeId) {
        var sb = document.getElementById('detail-sidebar');
        sb.classList.remove('visible');
        sb.classList.add('hidden');
        window._sidebarNodeId = null;
        window._sidebarExpandedFileId = null;
      }
    }

    // Expose globally for console testing
    window._expandNode = expandNode;
    window._collapseNode = collapseNode;

    // ===== Detail Sidebar =====
    window._sidebarNodeId = null;
    window._sidebarExpandedFileId = null;

    function renderSorryItem(sorry, startExpanded) {
      var isOpen = sorry.status === 'open';
      var dotClass = isOpen ? 'open' : 'done';
      var shortName = sorry.name ? sorry.name.split('.').pop() : '(unnamed)';
      var line = sorry.line != null ? 'L' + sorry.line : '';

      var itemDiv = document.createElement('div');
      itemDiv.className = 'sorry-item';

      var headerDiv = document.createElement('div');
      headerDiv.className = 'sorry-header';
      headerDiv.innerHTML =
        '<span class="sorry-status-dot ' + dotClass + '"></span>' +
        '<span class="sorry-name" title="' + (sorry.name || '') + '">' + shortName + '</span>' +
        '<span class="sorry-line">' + line + '</span>';

      var detailDiv = document.createElement('div');
      detailDiv.className = 'sorry-detail' + (startExpanded ? ' expanded' : '');

      var dl = document.createElement('dl');
      if (sorry.description) {
        dl.innerHTML += '<dt>Description</dt><dd>' + sorry.description + '</dd>';
      }
      if (sorry.strategy) {
        dl.innerHTML += '<dt>Strategy</dt><dd>' + sorry.strategy + '</dd>';
      }
      if (sorry.difficulty) {
        dl.innerHTML += '<dt>Difficulty</dt><dd>' + sorry.difficulty + '</dd>';
      }
      if (sorry.kind) {
        dl.innerHTML += '<dt>Kind</dt><dd>' + sorry.kind + '</dd>';
      }
      if (sorry.sorry_count != null) {
        dl.innerHTML += '<dt>Sorry Count</dt><dd>' + sorry.sorry_count + '</dd>';
      }
      // --- Architectural state fields ---
      if (sorry.statement_typechecks != null) {
        var tcColor = sorry.statement_typechecks ? '#2e7d32' : '#c62828';
        var tcLabel = sorry.statement_typechecks ? '✓ Yes' : '✗ No';
        dl.innerHTML += '<dt>Statement Typechecks</dt><dd style="color:' + tcColor + ';font-weight:600">' + tcLabel + '</dd>';
      }
      if (sorry.dummy_model_candidate) {
        dl.innerHTML += '<dt>Dummy Model Candidate</dt><dd><code>' + sorry.dummy_model_candidate + '</code></dd>';
      }
      if (sorry.is_axiom_candidate) {
        dl.innerHTML += '<dt>Axiom Candidate</dt><dd style="color:#7e57c2;font-weight:600">⚡ Yes — can be axiomatised</dd>';
      }
      if (sorry.downgrade_strategy) {
        dl.innerHTML += '<dt>Downgrade Strategy</dt><dd>' + sorry.downgrade_strategy + '</dd>';
      }
      if (sorry.universe_polymorphism && sorry.universe_polymorphism.length) {
        dl.innerHTML += '<dt>Universe Polymorphism</dt><dd><code>' + sorry.universe_polymorphism.join(', ') + '</code></dd>';
      }
      if (sorry.missing_typeclasses && sorry.missing_typeclasses.length) {
        dl.innerHTML += '<dt>Missing Typeclasses</dt><dd style="color:#c62828"><code>' + sorry.missing_typeclasses.join(', ') + '</code></dd>';
      }
      if (sorry.known_elaborator_errors) {
        dl.innerHTML += '<dt>Elaborator Errors</dt><dd><pre>' + sorry.known_elaborator_errors + '</pre></dd>';
      }
      if (sorry.required_mathlib_imports && sorry.required_mathlib_imports.length) {
        dl.innerHTML += '<dt>Required Mathlib Imports</dt><dd><code>' + sorry.required_mathlib_imports.join(', ') + '</code></dd>';
      }
      if (sorry.external_tracker_url) {
        dl.innerHTML += '<dt>External Tracker</dt><dd><a href="' + sorry.external_tracker_url + '" target="_blank" rel="noopener" style="color:#5c6bc0">' + sorry.external_tracker_url + '</a></dd>';
      }
      detailDiv.appendChild(dl);

      headerDiv.onclick = function(e) {
        e.stopPropagation();
        detailDiv.classList.toggle('expanded');
      };

      itemDiv.appendChild(headerDiv);
      itemDiv.appendChild(detailDiv);
      return itemDiv;
    }

    function showSidebar(node, mode) {
      var sidebar = document.getElementById('detail-sidebar');
      var title = document.getElementById('sidebar-title');
      var meta = document.getElementById('sidebarMeta');
      var actions = document.getElementById('sidebarActions');
      var sorrysDiv = document.getElementById('sidebarSorrys');

      // Clear previous content
      sorrysDiv.innerHTML = '';
      actions.innerHTML = '';

      if (mode === 'file') {
        title.textContent = node.label || node.id;
        var pct = (node.fillRatio * 100).toFixed(0);
        meta.innerHTML =
          '<div><strong>Phase:</strong> ' + node.phase + '</div>' +
          '<div><strong>File:</strong> ' + (node.file || node.id) + '</div>' +
          '<div><strong>Declarations:</strong> ' + node.totalDeclarations + '</div>' +
          '<div><strong>Proved:</strong> ' + node.provedCount + ' / Open: ' + node.sorryCount + '</div>' +
          '<div><strong>Fill:</strong> ' + pct + '%</div>';

        // Show collapse button if this file is currently expanded
        if (window._expandedNodes && window._expandedNodes[node.id]) {
          var colBtn = document.createElement('button');
          colBtn.textContent = 'Collapse';
          colBtn.onclick = function() { collapseNode(node.id); };
          actions.appendChild(colBtn);
        }

        // Render each sorry entry
        var entries = node.sorrys || [];
        entries.forEach(function(sorry) {
          sorrysDiv.appendChild(renderSorryItem(sorry, false));
        });
      } else if (mode === 'declaration') {
        var sorry = node.sorry || (node.sorrys && node.sorrys[0]) || {};
        var shortName = node.label || (sorry.name ? sorry.name.split('.').pop() : '(unnamed)');
        title.textContent = shortName;

        meta.innerHTML =
          '<div><strong>Status:</strong> ' + (node.status || 'unknown') + '</div>' +
          '<div><strong>File:</strong> ' + (node.file || (sorry.file || '')) + '</div>' +
          (sorry.line != null ? '<div><strong>Line:</strong> ' + sorry.line + '</div>' : '') +
          (sorry.kind ? '<div><strong>Kind:</strong> ' + sorry.kind + '</div>' : '');

        // Render the single sorry pre-expanded
        sorrysDiv.appendChild(renderSorryItem(sorry, true));
      }

      sidebar.classList.add('visible');
      sidebar.classList.remove('hidden');
      window._sidebarNodeId = node.id;

      // Track which file was expanded for auto-collapse on sidebar close
      if (mode === 'file' && window._expandedNodes && window._expandedNodes[node.id]) {
        window._sidebarExpandedFileId = node.id;
      } else if (mode === 'declaration' && node.parentFileId) {
        window._sidebarExpandedFileId = node.parentFileId;
      }
    }

    function hideSidebar() {
      var sidebar = document.getElementById('detail-sidebar');
      sidebar.classList.remove('visible');
      sidebar.classList.add('hidden');

      // Auto-collapse all expanded nodes when sidebar closes
      var allExpanded = Object.keys(window._expandedNodes || {});
      for (var ci = 0; ci < allExpanded.length; ci++) {
        collapseNode(allExpanded[ci]);
      }
      window._sidebarExpandedFileId = null;
      window._sidebarNodeId = null;
      window._searchMode = false;
    }

    // Escape key dismisses sidebar
    document.addEventListener('keydown', function(e) {
      if (e.key === 'Escape') hideSidebar();
    });

    // X button click dismisses sidebar (set up immediately -- element exists in DOM)
    var _sidebarCloseBtn = document.getElementById('sidebarClose');
    if (_sidebarCloseBtn) _sidebarCloseBtn.onclick = hideSidebar;

    // ===== Graph Globals =====
    var graphSvg, graphGroup, hullGroup, linkGroup, nodeGroup, graphDefs;
    var graphSimulation, graphNodes, graphLinks;
    var graphWidth, graphHeight;
    var nodeElements, linkElements;
    var _nextClipIndex = 0;

    // ===== Graph Initialization =====
    function initGraph(state) {
      var container = document.getElementById('graph-container');
      var loading = document.getElementById('graph-loading');

      var data = buildGraphData(state);
      graphNodes = data.nodes;
      graphLinks = data.links;

      if (graphNodes.length === 0) {
        if (loading) loading.textContent = 'No data to display';
        return;
      }

      // Remove loading text
      if (loading) loading.remove();

      // Container dimensions
      graphWidth = container.clientWidth;
      graphHeight = container.clientHeight;

      // Create SVG
      graphSvg = d3.select('#graph-container').append('svg')
        .attr('width', graphWidth)
        .attr('height', graphHeight);

      // Defs for glow filter and clipPaths
      graphDefs = graphSvg.append('defs');

      // Glow filter
      var filter = graphDefs.append('filter')
        .attr('id', 'glow')
        .attr('x', '-50%').attr('y', '-50%')
        .attr('width', '200%').attr('height', '200%');
      filter.append('feGaussianBlur')
        .attr('stdDeviation', '3')
        .attr('result', 'coloredBlur');
      var feMerge = filter.append('feMerge');
      feMerge.append('feMergeNode').attr('in', 'coloredBlur');
      feMerge.append('feMergeNode').attr('in', 'SourceGraphic');

      // ClipPaths for fill percentage per node
      graphNodes.forEach(function(d, i) {
        var r = nodeRadius(d);
        var clipId = 'fill-' + i;
        var fillY = r - 2 * r * d.fillRatio;
        var clip = graphDefs.append('clipPath').attr('id', clipId);
        clip.append('rect')
          .attr('x', -r)
          .attr('y', fillY)
          .attr('width', 2 * r)
          .attr('height', 2 * r)
          .attr('class', 'fill-rect');
        d._clipIndex = i;
      });
      _nextClipIndex = graphNodes.length;

      // Main group (zoom target)
      graphGroup = graphSvg.append('g');

      // Layer order: hulls (back), links (middle), nodes (front)
      hullGroup = graphGroup.append('g').attr('class', 'hull-layer');
      linkGroup = graphGroup.append('g').attr('class', 'link-layer');
      nodeGroup = graphGroup.append('g').attr('class', 'node-layer');

      // Render edges
      linkElements = linkGroup.selectAll('line')
        .data(graphLinks)
        .join('line')
        .attr('stroke', '#bbb')
        .attr('stroke-width', 1.5)
        .attr('stroke-opacity', 0.6)
        .each(function(d, i) {
          d3.select(this).attr('id', 'edge-' + i);
        });

      // Render nodes
      nodeElements = nodeGroup.selectAll('.node')
        .data(graphNodes, function(d) { return d.id; })
        .join(function(enter) {
          var g = enter.append('g')
            .attr('class', function(d) {
              return d.status === 'in-progress' ? 'node node-in-progress' : 'node';
            });

          // Invisible hit area (fills entire circle for easy clicking)
          g.append('circle')
            .attr('class', 'hit-area')
            .attr('r', function(d) { return nodeRadius(d); })
            .attr('fill', 'transparent')
            .attr('stroke', 'none');

          // Outer circle (outline)
          g.append('circle')
            .attr('class', 'outline-circle')
            .attr('r', function(d) { return nodeRadius(d); })
            .attr('fill', 'none')
            .attr('stroke', function(d) { return statusColor(d); })
            .attr('stroke-width', 2)
            .attr('stroke-dasharray', function(d) {
              return d.status === 'planned' ? '4 3' : null;
            });

          // Inner fill circle (clipped)
          g.append('circle')
            .attr('class', 'fill-circle')
            .attr('r', function(d) { return nodeRadius(d); })
            .attr('fill', function(d) { return statusColor(d); })
            .attr('opacity', 0.7)
            .attr('clip-path', function(d) { return 'url(#fill-' + d._clipIndex + ')'; });

          // Label text
          g.append('text')
            .attr('dy', function(d) { return nodeRadius(d) + 14; })
            .attr('text-anchor', 'middle')
            .text(function(d) { return d.label; });

          return g;
        });

      // ===== Force Simulation =====
      graphSimulation = d3.forceSimulation(graphNodes)
        .force('link', d3.forceLink(graphLinks).id(function(d) { return d.id; }).distance(80).strength(0.4))
        .force('charge', d3.forceManyBody().strength(-250).distanceMax(400))
        .force('collide', d3.forceCollide().radius(function(d) { return nodeRadius(d) + 25; }))
        .force('center', d3.forceCenter(graphWidth / 2, graphHeight / 2))
        .force('x', d3.forceX(function(d) {
          var pos = phasePositions[d.phase];
          return pos ? pos.x * graphWidth : graphWidth / 2;
        }).strength(0.15))
        .force('y', d3.forceY(function(d) {
          var pos = phasePositions[d.phase];
          return pos ? pos.y * graphHeight : graphHeight / 2;
        }).strength(0.15))
        .alphaDecay(0.02)
        .velocityDecay(0.4)
        .on('tick', ticked);

      // ===== Tick Handler =====
      function ticked() {
        // Update edge positions
        linkElements
          .attr('x1', function(d) { return d.source.x; })
          .attr('y1', function(d) { return d.source.y; })
          .attr('x2', function(d) { return d.target.x; })
          .attr('y2', function(d) { return d.target.y; });

        // Update node positions
        nodeElements
          .attr('transform', function(d) { return 'translate(' + d.x + ',' + d.y + ')'; });

        // Update clipPath rects for fill percentage (follow node positions)
        graphNodes.forEach(function(d) {
          var r = nodeRadius(d);
          var fillY = r - 2 * r * d.fillRatio;
          graphDefs.select('#fill-' + d._clipIndex + ' rect')
            .attr('y', fillY);
        });

        // Update cluster enclosure positions
        var expIds = Object.keys(window._expandedNodes || {});
        for (var ei = 0; ei < expIds.length; ei++) {
          var es = window._expandedNodes[expIds[ei]];
          if (!es || !es.enclosureId) continue;
          var dn = es.declNodes;
          var ecx = 0, ecy = 0, ec = 0, md = 0;
          for (var di = 0; di < dn.length; di++) {
            if (dn[di].x != null) { ecx += dn[di].x; ecy += dn[di].y; ec++; }
          }
          if (ec > 0) {
            ecx /= ec; ecy /= ec;
            for (var dj = 0; dj < dn.length; dj++) {
              if (dn[dj].x != null) {
                var dd = Math.sqrt((dn[dj].x - ecx) * (dn[dj].x - ecx) + (dn[dj].y - ecy) * (dn[dj].y - ecy));
                if (dd > md) md = dd;
              }
            }
            hullGroup.select('#' + es.enclosureId)
              .attr('cx', ecx).attr('cy', ecy).attr('r', md + 25);
          }
        }

        // Update convex hulls
        updateHulls();
      }

      // ===== Convex Hulls =====
      function updateHulls() {
        var phaseGroups = {};
        graphNodes.forEach(function(d) {
          if (!phaseGroups[d.phase]) phaseGroups[d.phase] = [];
          phaseGroups[d.phase].push(d);
        });

        var hullData = [];
        Object.keys(phaseGroups).forEach(function(phase) {
          var phaseNodes = phaseGroups[phase];
          if (phaseNodes.length < 3) return;
          var points = phaseNodes.map(function(d) { return [d.x, d.y]; });
          var hull = d3.polygonHull(points);
          if (hull) {
            // Expand hull outward from centroid by 25px padding
            var cx = d3.mean(hull, function(p) { return p[0]; });
            var cy = d3.mean(hull, function(p) { return p[1]; });
            var expanded = hull.map(function(pt) {
              var dx = pt[0] - cx;
              var dy = pt[1] - cy;
              var dist = Math.sqrt(dx * dx + dy * dy);
              if (dist === 0) return pt;
              var pad = 25;
              return [pt[0] + (dx / dist) * pad, pt[1] + (dy / dist) * pad];
            });
            hullData.push({ phase: phase, hull: expanded, cx: cx, cy: cy });
          }
        });

        var hullLine = d3.line().curve(d3.curveCatmullRomClosed);

        // Hull paths
        hullGroup.selectAll('path.hull')
          .data(hullData, function(d) { return d.phase; })
          .join('path')
          .attr('class', 'hull')
          .attr('d', function(d) { return hullLine(d.hull); })
          .attr('fill', function(d) { return phaseColors[d.phase] || '#999'; })
          .attr('stroke', function(d) { return phaseColors[d.phase] || '#999'; });

        // Phase labels at centroid
        hullGroup.selectAll('text.phase-label')
          .data(hullData, function(d) { return d.phase; })
          .join('text')
          .attr('class', 'phase-label')
          .attr('x', function(d) { return d.cx; })
          .attr('y', function(d) { return d.cy - 30; })
          .text(function(d) { return d.phase; });
      }

      // ===== Zoom & Pan =====
      var zoom = d3.zoom()
        .scaleExtent([0.3, 4])
        .on('zoom', function(event) {
          graphGroup.attr('transform', event.transform);
        });

      graphSvg.call(zoom);
      graphSvg.on('dblclick.zoom', null);
      window._graphZoom = zoom;

      // ===== Drag =====
      function dragStarted(event, d) {
        if (!event.active) graphSimulation.alphaTarget(0.3).restart();
        d.fx = d.x;
        d.fy = d.y;
      }

      function dragged(event, d) {
        d.fx = event.x;
        d.fy = event.y;
      }

      function dragEnded(event, d) {
        if (!event.active) graphSimulation.alphaTarget(0);
        d.fx = null;
        d.fy = null;
      }

      nodeElements.call(d3.drag()
        .on('start', dragStarted)
        .on('drag', dragged)
        .on('end', dragEnded));

      // ===== Node Click Handler =====
      nodeElements.on('click', function(event, d) {
        event.stopPropagation();
        if (d.isDeclarationNode) {
          // Declaration node: show declaration-level sidebar
          showSidebar(d, 'declaration');
        } else {
          // File node: expand into declarations AND show sidebar
          expandNode(d);
          showSidebar(d, 'file');
        }
      });

      // ===== Double-click to Collapse =====
      nodeElements.on('dblclick', function(event, d) {
        event.stopPropagation();
        if (d.isDeclarationNode && d.parentFileId) {
          collapseNode(d.parentFileId);
        }
      });

      // ===== SVG Background Click (dismiss sidebar) =====
      graphSvg.on('click', function(event) {
        // Only dismiss if click was directly on the SVG or the graphGroup background
        var target = event.target;
        if (target === graphSvg.node() || target === graphGroup.node()) {
          hideSidebar();
        }
      });

      // ===== ResizeObserver =====
      var resizeObserver = new ResizeObserver(function(entries) {
        for (var i = 0; i < entries.length; i++) {
          var rect = entries[i].contentRect;
          if (rect.width !== graphWidth || rect.height !== graphHeight) {
            graphWidth = rect.width;
            graphHeight = rect.height;
            requestAnimationFrame(function() {
              graphSvg.attr('width', graphWidth).attr('height', graphHeight);
              graphSimulation
                .force('center', d3.forceCenter(graphWidth / 2, graphHeight / 2))
                .force('x', d3.forceX(function(d) {
                  var pos = phasePositions[d.phase];
                  return pos ? pos.x * graphWidth : graphWidth / 2;
                }).strength(0.15))
                .force('y', d3.forceY(function(d) {
                  var pos = phasePositions[d.phase];
                  return pos ? pos.y * graphHeight : graphHeight / 2;
                }).strength(0.15))
                .alpha(0.3)
                .restart();
            });
          }
        }
      });
      resizeObserver.observe(container);

      // Store state globally for WebSocket updates
      window._graphState = state;
      window._graphNodes = graphNodes;
      window._graphLinks = graphLinks;
      window._graphSimulation = graphSimulation;
    }

    // ===== Animation Choreography =====

    function animateFillTransition(node, durationMs) {
      if (!node || node._clipIndex == null) return;
      var r = nodeRadius(node);
      var newY = r - 2 * r * node.fillRatio;
      var clipRect = graphDefs.select('#fill-' + node._clipIndex + ' rect');

      // Animate the clipPath rect to reveal new fill level
      clipRect.transition()
        .duration(durationMs || 1500)
        .attr('y', newY);

      // Transition the circle colors to match new status
      var newColor = statusColor(node);
      var nodeEl = nodeGroup.selectAll('.node')
        .filter(function(d) { return d.id === node.id; });

      nodeEl.select('.outline-circle')
        .transition()
        .duration(durationMs || 1500)
        .attr('stroke', newColor);

      nodeEl.select('.fill-circle')
        .transition()
        .duration(durationMs || 1500)
        .attr('fill', newColor);

      // If fully proved, celebrate with a brief scale pulse
      if (node.fillRatio >= 1) {
        nodeEl.transition()
          .duration(300)
          .attr('transform', function(d) {
            return 'translate(' + d.x + ',' + d.y + ') scale(1.2)';
          })
          .transition()
          .duration(300)
          .attr('transform', function(d) {
            return 'translate(' + d.x + ',' + d.y + ') scale(1)';
          });
      }
    }

    function triggerRipple(sourceNodeId) {
      if (!graphNodes || !graphLinks) return;

      // Build reverse adjacency: for each node that is a target,
      // find which nodes import it (source depends on target, so
      // ripple goes target -> source, i.e. to the importers)
      var reverseAdj = {};
      graphLinks.forEach(function(link) {
        var tgtId = typeof link.target === 'object' ? link.target.id : link.target;
        var srcId = typeof link.source === 'object' ? link.source.id : link.source;
        if (!reverseAdj[tgtId]) reverseAdj[tgtId] = [];
        reverseAdj[tgtId].push({ importerId: srcId, link: link });
      });

      // BFS from sourceNodeId through reverse adjacency
      var visited = {};
      var queue = [{ id: sourceNodeId, depth: 0 }];
      visited[sourceNodeId] = true;
      var rippleQueue = []; // { link, depth }

      while (queue.length > 0) {
        var current = queue.shift();
        var neighbors = reverseAdj[current.id] || [];
        for (var i = 0; i < neighbors.length; i++) {
          var neighbor = neighbors[i];
          if (!visited[neighbor.importerId]) {
            visited[neighbor.importerId] = true;
            rippleQueue.push({ link: neighbor.link, depth: current.depth + 1 });
            queue.push({ id: neighbor.importerId, depth: current.depth + 1 });
          }
        }
      }

      // Stagger ripple effects at 300ms per depth level
      rippleQueue.forEach(function(item) {
        var delay = item.depth * 300;
        var linkEl = linkGroup.selectAll('line')
          .filter(function(d) { return d === item.link; });

        setTimeout(function() {
          // Glow filter
          linkEl.attr('filter', 'url(#glow)');
          setTimeout(function() {
            linkEl.attr('filter', null);
          }, 600);

          // Green color wave
          linkEl.attr('stroke', '#4caf50')
            .transition()
            .duration(600)
            .attr('stroke', '#bbb');

          // Thickness pulse
          linkEl.transition()
            .duration(300)
            .attr('stroke-width', 4)
            .transition()
            .duration(300)
            .attr('stroke-width', 1.5);
        }, delay);
      });
    }

    function updateNodeStatus(nodeId, newStatus) {
      if (!graphNodes) return;
      var node = null;
      for (var i = 0; i < graphNodes.length; i++) {
        if (graphNodes[i].id === nodeId) {
          node = graphNodes[i];
          break;
        }
      }
      if (!node) return;

      var oldStatus = node.status;
      node.status = newStatus;

      var nodeEl = nodeGroup.selectAll('.node')
        .filter(function(d) { return d.id === nodeId; });

      if (newStatus === 'in-progress') {
        nodeEl.classed('node-in-progress', true);
      } else if (oldStatus === 'in-progress') {
        nodeEl.classed('node-in-progress', false);
      }
    }

    // Expose animation functions globally for WebSocket handler (Plan 02-03) and console testing
    window._animateFillTransition = animateFillTransition;
    window._triggerRipple = triggerRipple;
    window._updateNodeStatus = updateNodeStatus;

    // ===== Semantic Search =====
    window._searchMode = false;

    function escapeHtml(str) {
      var div = document.createElement('div');
      div.textContent = str;
      return div.innerHTML;
    }

    function showSearchResults(results, query) {
      var sidebar = document.getElementById('detail-sidebar');
      var title = document.getElementById('sidebar-title');
      var meta = document.getElementById('sidebarMeta');
      var actions = document.getElementById('sidebarActions');
      var sorrysDiv = document.getElementById('sidebarSorrys');

      window._searchMode = true;
      sorrysDiv.innerHTML = '';
      actions.innerHTML = '';

      title.textContent = 'Search Results';

      meta.innerHTML = '<div>' + results.length + ' results for \\u201c' +
        escapeHtml(query) + '\\u201d' +
        '<span class="search-clear" id="searchClearLink">clear</span></div>';

      document.getElementById('searchClearLink').onclick = function() {
        clearSearch();
      };

      if (results.length === 0) {
        sorrysDiv.innerHTML = '<div class="search-empty">No results found</div>';
      } else {
        results.forEach(function(r) {
          var item = document.createElement('div');
          item.className = 'search-result-item';

          var snippet = r.text || '';
          if (snippet.length > 300) snippet = snippet.substring(0, 300) + '...';

          item.innerHTML =
            '<div class="search-result-name">' + escapeHtml(r.name || '(unnamed)') + '</div>' +
            '<div class="search-result-file">' + escapeHtml(r.file) + ':' + r.lineStart + '\\u2013' + r.lineEnd + '</div>' +
            '<div class="search-result-snippet">' + escapeHtml(snippet) + '</div>' +
            '<div class="search-result-score">relevance: ' + (r.score * 100).toFixed(1) + '%</div>';

          item.onclick = function() {
            navigateToSearchResult(r);
          };

          sorrysDiv.appendChild(item);
        });
      }

      sidebar.classList.add('visible');
      sidebar.classList.remove('hidden');
      window._sidebarNodeId = '__search__';
    }

    function navigateToSearchResult(result) {
      if (!graphNodes || !graphSvg || !nodeGroup) return;

      // Find the graph node matching this file
      var moduleId = result.file.replace(/\\.lean$/, '').replace(/\\//g, '.');
      var node = null;
      for (var i = 0; i < graphNodes.length; i++) {
        if (graphNodes[i].id === moduleId || graphNodes[i].file === result.file) {
          node = graphNodes[i];
          break;
        }
      }

      if (node && window._graphZoom) {
        // Zoom to node
        var scale = 2;
        var x = -node.x * scale + graphWidth / 2;
        var y = -node.y * scale + graphHeight / 2;
        graphSvg.transition()
          .duration(750)
          .call(window._graphZoom.transform, d3.zoomIdentity.translate(x, y).scale(scale));

        // Highlight node briefly
        var nodeEl = nodeGroup.selectAll('.node')
          .filter(function(d) { return d.id === node.id; });
        nodeEl.select('.outline-circle')
          .attr('stroke', '#1565c0')
          .attr('stroke-width', 4)
          .transition()
          .delay(1500)
          .duration(500)
          .attr('stroke', statusColor(node))
          .attr('stroke-width', 2);
      }
    }

    function clearSearch() {
      window._searchMode = false;
      document.getElementById('searchInput').value = '';
      hideSidebar();

      // Remove any lingering node highlights
      if (nodeGroup) {
        nodeGroup.selectAll('.node .outline-circle')
          .attr('stroke-width', 2)
          .each(function(d) {
            d3.select(this).attr('stroke', statusColor(d));
          });
      }
    }

    async function performSearch(query) {
      if (!query || !query.trim()) {
        if (window._searchMode) clearSearch();
        return;
      }

      var sidebar = document.getElementById('detail-sidebar');
      var title = document.getElementById('sidebar-title');
      var meta = document.getElementById('sidebarMeta');
      var actions = document.getElementById('sidebarActions');
      var sorrysDiv = document.getElementById('sidebarSorrys');

      // Show loading state
      title.textContent = 'Searching\\u2026';
      meta.innerHTML = '';
      actions.innerHTML = '';
      sorrysDiv.innerHTML = '<div class="search-loading">Searching\\u2026</div>';
      sidebar.classList.add('visible');
      sidebar.classList.remove('hidden');

      try {
        var res = await fetch('/api/search?q=' + encodeURIComponent(query.trim()) + '&limit=15');
        var data = await res.json();
        if (data.message && (!data.results || data.results.length === 0)) {
          title.textContent = 'Search';
          sorrysDiv.innerHTML = '<div class="search-empty">' + escapeHtml(data.message) + '</div>';
          window._searchMode = true;
          window._sidebarNodeId = '__search__';
        } else {
          showSearchResults(data.results || [], query.trim());
        }
      } catch(err) {
        sorrysDiv.innerHTML = '<div class="search-empty">Search failed: ' + escapeHtml(err.message || 'unknown error') + '</div>';
        title.textContent = 'Search Error';
      }
    }

    // Wire up search bar
    document.getElementById('searchBtn').onclick = function() {
      var query = document.getElementById('searchInput').value;
      performSearch(query);
    };

    document.getElementById('searchInput').addEventListener('keydown', function(e) {
      if (e.key === 'Enter') {
        performSearch(this.value);
      }
      if (e.key === 'Escape') {
        if (window._searchMode) {
          clearSearch();
          e.stopPropagation();
        }
      }
    });

    // ===== State Loading =====
    async function loadState() {
      try {
        var res = await fetch('/api/state');
        var state = await res.json();
        var stats = (state && state.sorry_db && state.sorry_db.stats) || {};
        document.getElementById('statOpen').textContent = stats.open != null ? stats.open : '--';
        document.getElementById('statDone').textContent = stats.done != null ? stats.done : '--';
        document.getElementById('statTotal').textContent =
          (stats.open != null && stats.done != null)
            ? (stats.open + stats.done)
            : '--';

        // Initialize graph with loaded state
        initGraph(state);
      } catch(err) {
        var loading = document.getElementById('graph-loading');
        if (loading) loading.textContent = 'Failed to load graph data';
      }
    }

    // Load recent events on page load
    async function loadRecentEvents() {
      try {
        var res = await fetch('/api/events');
        var events = await res.json();
        if (Array.isArray(events) && events.length > 0) {
          var recent = events.slice(-50);
          recent.forEach(function(ev) { dashWS.addEvent(ev); });
          dashWS.lastSeen = Date.now();
        }
      } catch(err) {}
    }

    // Initialize
    loadState();
    var dashWS = new DashboardWS();
    loadRecentEvents();
    dashWS.connect();
  </script>
  <script>
    window.hypothesisConfig = function () {
      return {
        showHighlights: "whenSidebarOpen",
        branding: {
          appBackgroundColor: "#faf8f5",
          accentColor: "#5b7a3a",
          selectionFontFamily: "Georgia, 'Times New Roman', serif",
          annotationFontFamily: "Georgia, 'Times New Roman', serif"
        }
      };
    };
  </script>
  <script src="https://hypothes.is/embed.js" async></script>
</body>
</html>`;

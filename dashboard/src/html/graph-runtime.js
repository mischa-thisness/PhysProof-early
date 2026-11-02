// Small, disposable indexes for the current SVG. Rebuilt only with the SVG,
// so interaction never keeps references to an earlier layout or route.
export const GRAPH_RUNTIME_JS = String.raw`
// The SVG and compact list use one predicate and one lens inventory. A
// filter dims cards in the SVG and removes rows from the list; the matching
// set and count are identical in both representations.
function graphNodeIsFrontier(node) {
  return !!(node && (node.isFrontier || node.is_frontier || node.status === 'open' || node.status === 'ready' || node.status === 'stuck'));
}
function graphNodeMatchesControls(node) {
  var filters = GRAPH_FILTERS || {};
  if (filters.hideProved && node.status === 'done' && !(node.sorry > 0)) return false;
  if (filters.onlyFrontier && !graphNodeIsFrontier(node)) return false;
  if (filters.axiomOnly && !(node.axiom_count > 0)) return false;
  var query = (GRAPH_SEARCH || '').trim().toLowerCase();
  if (!query) return true;
  return [node.label, node.id, node.file, node.cluster, node.ref].join(' ').toLowerCase().indexOf(query) >= 0;
}
function graphLensNodes() {
  return (NODES || []).filter(function(node) { return _bandKeyForLens(GRAPH_LENS || 'phase', node) >= 0; });
}
function graphControlCounts() {
  var nodes = graphLensNodes();
  return { total: nodes.length, matches: nodes.filter(graphNodeMatchesControls).length };
}
function updateGraphControlCount() {
  var el = document.getElementById('graph-search-count');
  if (!el) return;
  var counts = graphControlCounts();
  var text = counts.matches + ' / ' + counts.total + ' nodes';
  if (el.textContent !== text) el.textContent = text;
  var options = document.getElementById('graph-options-toggle');
  if (options) {
    var enabled = ['hideProved','onlyFrontier','axiomOnly'].filter(function(k) { return !!GRAPH_FILTERS[k]; }).length
      + ['criticalPath','contagion','sorryDeps','imports','pathway'].filter(function(k) { return !!GRAPH_OVERLAYS[k]; }).length;
    options.textContent = 'Options' + (enabled ? ' · ' + enabled : '');
  }
}
function refreshGraphList() {
  var list = document.querySelector('.graph-list-view');
  if (!list) return;
  list.outerHTML = renderListView();
  bindListViewHandlers();
  renderGraphCoverage();
  renderGraphNodeLinkNotice();
}
var _graphControlsOptionsOpen = false;
function toggleGraphOptions() {
  _graphControlsOptionsOpen = !_graphControlsOptionsOpen;
  var panel = document.getElementById('graph-controls-options');
  var button = document.getElementById('graph-options-toggle');
  if (panel) panel.hidden = !_graphControlsOptionsOpen;
  if (button) button.setAttribute('aria-expanded', String(_graphControlsOptionsOpen));
}
function resetGraphFilters() {
  GRAPH_FILTERS = {};
  GRAPH_SEARCH = '';
  if (typeof _graphSearchTimer !== 'undefined' && _graphSearchTimer) clearTimeout(_graphSearchTimer);
  _writeGraphStateToURL();
  renderGraphControls();
  _applyGraphFilterOpacity();
  refreshGraphList();
}
function renderCompactGraphControls() {
  var el = document.getElementById('graph-controls');
  if (!el) return;
  var active = document.activeElement;
  var focusId = active && el.contains(active) ? active.id : '';
  var selection = focusId === 'graph-search' ? [active.selectionStart, active.selectionEnd] : null;
  function select(id, label, value, choices, handler) {
    return '<label class="graph-control-select" for="' + id + '"><span>' + label + '</span><select id="' + id + '" onchange="' + handler + '(this.value)">'
      + choices.map(function(choice) { return '<option value="' + choice[0] + '"' + (choice[0] === value ? ' selected' : '') + '>' + esc(choice[1]) + '</option>'; }).join('') + '</select></label>';
  }
  function toggle(id, label, on, action, title, extra) {
    return '<button type="button" id="' + id + '" aria-pressed="' + !!on + '" onclick="' + action + '" title="' + esc(title) + '"' + (extra || '') + '>' + label + '</button>';
  }
  var lensChoices = [['phase','Phase'],['layer','Layer'],['track','Track'],['pillar','Pillar'],['cluster','Cluster'],['frontier','Frontier + context']];
  var colorChoices = [['status','Status'],['kind','Declaration kind'],['trust','Axiom dependence'],['heat','Curated dependents'],['recency','Proof recency'],['grounding','Benchmark links']];
  var html = '<div class="graph-controls-primary graph-controls-row">'
    + select('graph-lens', 'Group', GRAPH_LENS, lensChoices, 'setGraphLens')
    + select('graph-color', 'Color', GRAPH_COLOR_MODE, colorChoices, 'setGraphColorMode')
    + '<input id="graph-search" type="search" placeholder="Search nodes, files, topics…" aria-label="Search graph nodes" value="' + esc(GRAPH_SEARCH || '') + '" oninput="onGraphSearchInput(this.value)">'
    + '<span id="graph-search-count" role="status" aria-live="polite"></span>'
    + '<button type="button" id="graph-options-toggle" aria-expanded="' + _graphControlsOptionsOpen + '" aria-controls="graph-controls-options" onclick="toggleGraphOptions()">Options</button>'
    + '<button type="button" id="graph-filter-reset" onclick="resetGraphFilters()" title="Clear search and all node filters">Reset filters</button></div>'
    + '<div id="graph-controls-options" class="graph-controls-options"' + (_graphControlsOptionsOpen ? '' : ' hidden') + '>'
    + '<div class="graph-control-group" role="group" aria-label="Node filters"><span class="graph-control-label">Focus</span>';
  var filters = [
    ['hideProved','Fade completed','Fade records marked done with no local sorry tokens. This does not certify an axiom-free theorem.'],
    ['onlyFrontier','Frontier','Show open, ready, stuck, and frontier-tagged records. Other SVG cards fade; list rows are filtered.'],
    ['axiomOnly','Declares axioms','Show files declaring at least one axiom. This is local declaration data, not the full transitive axiom closure.']
  ];
  filters.forEach(function(f) {
    html += toggle('graph-filter-' + f[0], f[1], GRAPH_FILTERS[f[0]], 'toggleGraphFilter(&#39;' + f[0] + '&#39;)', f[2], ' data-graph-filter="' + f[0] + '" data-label="' + f[1] + '"');
  });
  html += '<span class="graph-control-note">Filters combine; unmatched graph cards fade.</span></div>'
    + '<div class="graph-control-group" role="group" aria-label="Connection overlays"><span class="graph-control-label">Edges</span>';
  [
    ['criticalPath','Milestones','toggleCriticalPath','Author-curated milestone storylines, not a computed critical path.'],
    ['contagion','Audit propagation','toggleContagion','Recorded transitive audit propagation when available; otherwise one-hop curated neighbours. An empty overlay has no mapped affected edges.'],
    ['sorryDeps','Curated links','toggleSorryDeps','Hand-authored conceptual blocks tags. These are not extracted Lean imports.'],
    ['imports','Lean imports','toggleImports','Extracted Lean imports between represented modules. Coverage excludes source modules absent from this curated map.']
  ].forEach(function(o) { html += toggle('graph-overlay-' + o[0], o[1], GRAPH_OVERLAYS[o[0]], o[2] + '()', o[3]); });
  html += '</div><div class="graph-control-group" role="group" aria-label="Graph exploration"><span class="graph-control-label">Explore</span>'
    + toggle('graph-spine-toggle','Bootstrap chain',window._bootstrapSpineOpen,'toggleBootstrapSpine()','Show the curated It-from-Bit to Yang-Mills chain.')
    + toggle('graph-path-toggle','Trace a path',window._activeGeodesic,'toggleGeodesicBar()','Find a route through curated conceptual connections, with its direction and limits shown.')
    + toggle('graph-timeline-toggle','Timeline',showTimeline,'toggleTimeline()','Show recorded proof events by session.')
    + toggle('graph-motion-toggle','Motion',GRAPH_MOTION,'toggleGraphMotion()','Animate graph edges when visible. Reduced-motion preferences take precedence.')
    + '<a href="/atlas">Proof Atlas ↗</a></div>';
  html += select('graph-story', 'Story', GRAPH_OVERLAYS.pathway || '', [['','None']].concat(NAMED_PATHWAYS.map(function(p) { return [p.id,p.label]; })), 'setGraphPathway');
  html += '</div>';
  el.innerHTML = html;
  updateGraphControlCount();
  if (focusId) {
    var next = document.getElementById(focusId);
    if (next) {
      next.focus({ preventScroll: true });
      if (selection && typeof next.setSelectionRange === 'function' && selection[0] !== null) {
        try { next.setSelectionRange(selection[0], selection[1]); } catch (_) {}
      }
    }
  }
}

var _graphRuntime = null;
var _graphMotionMedia = window.matchMedia('(prefers-reduced-motion: reduce)');

function graphAttr(el, key, value) {
  value = String(value);
  if (el.getAttribute(key) !== value) el.setAttribute(key, value);
}
function graphStyle(el, key, value) {
  if (el.style[key] !== value) el.style[key] = value;
}
// Visual filter and selection state stays on the record when a card is culled.
// Mutating a hidden SVG descendant can still invalidate SVG layout, so defer
// its styles until it is revealed and apply them before it can be painted.
function graphNodeStyle(entry, key, value) {
  entry.styles[key] = value;
  if (entry.visible) graphStyle(entry.el, key, value);
}
function graphNodeOpacity(entry, value) {
  entry.opacity = value;
  if (entry.visible) graphAttr(entry.el, 'opacity', value);
}
function setGraphNodeVisible(entry, visible) {
  if (visible) {
    if (entry.opacity != null) graphAttr(entry.el, 'opacity', entry.opacity);
    Object.keys(entry.styles).forEach(function(key) {
      graphStyle(entry.el, key, entry.styles[key]);
    });
  }
  entry.visible = visible;
  graphStyle(entry.el, 'display', visible ? '' : 'none');
}
function disposeGraphRuntime() {
  if (_graphRuntime) {
    if (_graphRuntime.visibility) _graphRuntime.visibility.disconnect();
    if (_graphRuntime.motion) _graphRuntime.motion.disconnect();
    if (_graphRuntime.frame) cancelAnimationFrame(_graphRuntime.frame);
    window.removeEventListener('scroll', _graphRuntime.scheduleViewport, true);
    window.removeEventListener('resize', _graphRuntime.scheduleViewport);
  }
  _graphRuntime = null;
  if (window._nodeSpinnerTimer) clearInterval(window._nodeSpinnerTimer);
  window._nodeSpinnerTimer = null;
}
function captureGraphViewport(root, width) {
  var rect = root.getBoundingClientRect(), clips = [];
  var left = 0, top = 0, right = window.innerWidth, bottom = window.innerHeight;
  for (var parent = root.parentElement; parent; parent = parent.parentElement) {
    var style = getComputedStyle(parent);
    var x = /auto|scroll|hidden|clip/.test(style.overflowX);
    var y = /auto|scroll|hidden|clip/.test(style.overflowY);
    if (x || y) {
      clips.push({ el: parent, x: x, y: y });
      var r = parent.getBoundingClientRect();
      if (x) { left = Math.max(left, r.left); right = Math.min(right, r.right); }
      if (y) { top = Math.max(top, r.top); bottom = Math.min(bottom, r.bottom); }
    }
  }
  var scale = rect.width / width;
  return { clips: clips, matrix: { a: scale, d: scale, e: rect.left, f: rect.top }, bounds: { left: left, top: top, right: right, bottom: bottom } };
}
function installGraphRuntime(root, viewport) {
  var svg = root.querySelector('svg');
  if (!svg) return;
  var rt = _graphRuntime = {
    root: root, svg: svg, visible: true,
    nodes: Array.from(svg.querySelectorAll('g[data-id]')).map(function(el) {
      var id = el.getAttribute('data-id');
      var body = el.querySelector('.graph-node-body');
      return { el: el, id: id, body: body, styles: Object.create(null), visible: false,
        selected: !!(selectedNode && selectedNode.id === id),
        x: Number(body.getAttribute('x')), y: Number(body.getAttribute('y')),
        w: Number(body.getAttribute('width')), h: Number(body.getAttribute('height')) };
    }),
    edges: Array.from(svg.querySelectorAll('path[data-from], circle[data-from]')).map(function(el) {
      return { el: el, from: el.getAttribute('data-from'), to: el.getAttribute('data-to') };
    }),
    deps: Array.from(svg.querySelectorAll('.sorry-dep-edge')).map(function(el) {
      return { el: el, from: el.getAttribute('data-dep-from'), to: el.getAttribute('data-dep-to') };
    }),
    rainbow: Array.from(svg.querySelectorAll('.dp-rainbow-border'))
  };
  // Keep all node records/positions for search and arrow navigation, but only
  // ask SVG to lay out and paint cards near the clipped viewport. The explicit
  // viewBox fixes the full scroll extent even while distant cards are hidden.
  rt.byId = Object.create(null);
  rt.nodes.forEach(function(n) { rt.byId[n.id] = n; });
  rt.clips = viewport.clips;
  rt.scheduleViewport = function() {
    if (rt.frame || _graphRuntime !== rt) return;
    rt.frame = requestAnimationFrame(function() { rt.frame = 0; updateGraphViewport(); });
  };
  window.addEventListener('scroll', rt.scheduleViewport, { capture: true, passive: true });
  window.addEventListener('resize', rt.scheduleViewport, { passive: true });
  // Seed from the old container geometry, measured BEFORE the DOM write.
  // Reading getScreenCTM here would lay out the new SVG twice on every build.
  updateGraphViewport(viewport);
  rt.scheduleViewport();
  if (window.IntersectionObserver) {
    rt.visibility = new IntersectionObserver(function(entries) {
      if (_graphRuntime !== rt) return;
      rt.visible = entries[0].isIntersecting;
      syncGraphMotion();
    });
    rt.visibility.observe(svg);
  }
  syncGraphMotion();
}
function updateGraphViewport(viewport) {
  var rt = currentGraphRuntime();
  if (!rt) return;
  var m = viewport ? viewport.matrix : rt.svg.getScreenCTM();
  if (!m || !m.a || !m.d) {
    rt.nodes.forEach(function(n) { setGraphNodeVisible(n, true); });
    return;
  }
  var left = 0, top = 0, right = window.innerWidth, bottom = window.innerHeight;
  if (viewport) {
    left = viewport.bounds.left; top = viewport.bounds.top;
    right = viewport.bounds.right; bottom = viewport.bounds.bottom;
  } else {
    rt.clips.forEach(function(c) {
      var r = c.el.getBoundingClientRect();
      if (c.x) { left = Math.max(left, r.left); right = Math.min(right, r.right); }
      if (c.y) { top = Math.max(top, r.top); bottom = Math.min(bottom, r.bottom); }
    });
  }
  // One screen of overscan keeps fast scrolls populated and makes scroll work
  // proportional to cards crossing the boundary, not to every SVG child.
  var margin = Math.max(180, bottom - top);
  var x0 = (left - margin - m.e) / m.a, x1 = (right + margin - m.e) / m.a;
  var y0 = (top - margin - m.f) / m.d, y1 = (bottom + margin - m.f) / m.d;
  rt.nodes.forEach(function(n) {
    var visible = n.x + n.w + 16 >= x0 && n.x - 16 <= x1 && n.y + n.h + 16 >= y0 && n.y - 16 <= y1;
    setGraphNodeVisible(n, visible);
  });
}
function revealGraphOption(el) {
  // Arrow/Home/End can target a card outside the rendered window. Reveal it
  // before native focus scrolls it into view; the scroll listener reculls.
  var rt = currentGraphRuntime();
  var entry = rt && rt.byId[el.getAttribute('data-id')];
  if (entry && entry.el === el) setGraphNodeVisible(entry, true);
  else graphStyle(el, 'display', '');
}
function currentGraphRuntime() {
  var root = document.getElementById('graph-svg');
  return _graphRuntime && _graphRuntime.root === root && _graphRuntime.svg.isConnected ? _graphRuntime : null;
}
function graphMotionAllowed() {
  var rt = currentGraphRuntime();
  return !!(rt && rt.visible && GRAPH_MOTION && !document.hidden && !_graphMotionMedia.matches);
}
function syncGraphMotion() {
  var rt = currentGraphRuntime();
  if (!rt) return;
  var allowed = graphMotionAllowed();
  rt.svg.classList.toggle('graph-static', !GRAPH_MOTION);
  rt.svg.classList.toggle('graph-motion', !!GRAPH_MOTION);
  rt.svg.classList.toggle('graph-suspended', !allowed);
  // CSS cannot change SMIL's dur/repeatCount attributes. Stop its timeline.
  if (allowed && rt.svg.unpauseAnimations) rt.svg.unpauseAnimations();
  else if (rt.svg.pauseAnimations) rt.svg.pauseAnimations();
  if (allowed && !rt.motion && window.IntersectionObserver) {
    rt.motion = new IntersectionObserver(function(entries) {
      if (_graphRuntime !== rt) return;
      entries.forEach(function(entry) { entry.target.classList.toggle('graph-offscreen', !entry.isIntersecting); });
    }, { rootMargin: '80px' });
    rt.nodes.forEach(function(n) { rt.motion.observe(n.el); });
    rt.edges.forEach(function(e) { rt.motion.observe(e.el); });
  } else if (!allowed && rt.motion) {
    rt.motion.disconnect();
    rt.motion = null;
  }
  initNodeSpinners();
}
if (_graphMotionMedia.addEventListener) _graphMotionMedia.addEventListener('change', syncGraphMotion);
`;

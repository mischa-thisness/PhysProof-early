// Small, disposable indexes for the current SVG. Rebuilt only with the SVG,
// so interaction never keeps references to an earlier layout or route.
export const GRAPH_RUNTIME_JS = String.raw`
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

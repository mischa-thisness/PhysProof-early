// Session Horizon — orchestrator
// ---------------------------------------------------------------
// Loads session data, wires up the renderer, assembles the four
// layers, runs the animation loop, dispatches pointer events to
// the right layer, and drives the side-panel UI.
//
// Target: modern browsers with WebGL2 + ES modules + importmap.

import * as THREE from 'three';

import { HorizonLayer }     from './horizon.mjs';
import { GraphLayer }       from './graph.mjs';
import { ConstructorLayer } from './constructor.mjs';
import { ThreadsLayer }     from './threads.mjs';
import { SidePanel }        from './ui.mjs';

// --- Query params / session selection ---
const params = new URLSearchParams(window.location.search);
const sessionId = params.get('session') ?? '247';

// --- Load data ---
const url = `./data/session-${sessionId}.json`;
const data = await fetch(url).then(r => {
  if (!r.ok) throw new Error(`failed to load ${url}`);
  return r.json();
});

// --- DOM references ---
const stage        = document.getElementById('stage');
const sceneCanvas  = document.getElementById('scene');
const threadCanvas = document.getElementById('threads');
const panelEl      = document.getElementById('panel');
const headerEl     = document.getElementById('header');
const fpsEl        = document.getElementById('fps');

// --- Populate header from data ---
headerEl.innerHTML = `
  <span class="entry-num">#${data.session.number}</span>
  <span class="entry-title">${escHtml(data.session.title)}</span>
  <span class="entry-meta">
    ${data.session.date} ·
    ${data.session.agents} agent${data.session.agents === 1 ? '' : 's'} ·
    ${data.session.proved} proved · ${data.session.open_at_end} open
  </span>
`;

// --- Renderer ---
const renderer = new THREE.WebGLRenderer({
  canvas: sceneCanvas,
  antialias: true,
  alpha: false,
  powerPreference: 'high-performance'
});
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.outputColorSpace = THREE.SRGBColorSpace;

// --- Layers ---
const horizon = new HorizonLayer(renderer, data.horizon);
const graph   = new GraphLayer(data);
const ctor    = new ConstructorLayer(data.constructor);
const threads = new ThreadsLayer(threadCanvas, data.threads);

// Tint horizon by dominant domain of touched nodes
{
  const dc = data.legend?.domain_colors ?? {};
  const touched = data.nodes.filter(n => n.touched_this_session);
  const counts = {};
  touched.forEach(n => counts[n.domain] = (counts[n.domain] ?? 0) + 1);
  const top = Object.entries(counts).sort((a, b) => b[1] - a[1])[0];
  if (top) horizon.setTint(dc[top[0]] ?? '#71e1f7');
}

// --- Side panel ---
const panel = new SidePanel(panelEl);

// --- Pointer state ---
const pointer = {
  x: 0, y: 0,
  ndcX: 0, ndcY: 0,
  pixelX: 0, pixelY: 0,
  inside: false,
  dragging: false,
  dragStart: null
};

function updatePointer(e) {
  const rect = stage.getBoundingClientRect();
  pointer.pixelX = e.clientX - rect.left;
  pointer.pixelY = e.clientY - rect.top;
  pointer.ndcX = (pointer.pixelX / rect.width) * 2 - 1;
  pointer.ndcY = -((pointer.pixelY / rect.height) * 2 - 1);
  pointer.inside = true;
}

function probe() {
  // priority: node > constructor organelle > thread > horizon background
  const nid = graph.pickAtNDC(pointer.ndcX, pointer.ndcY);
  if (nid) {
    const node = graph.getNode(nid);
    return { kind: 'node', id: node.data.explain_id ?? 'proof_graph', nodeData: node.data };
  }
  const rect = stage.getBoundingClientRect();
  const aspect = rect.width / rect.height;
  const cid = ctor.probeAtNDC(pointer.ndcX, pointer.ndcY, aspect);
  if (cid) return { kind: 'concept', id: cid };
  const tid = threads.probeAtPixel(pointer.pixelX * window.devicePixelRatio,
                                   pointer.pixelY * window.devicePixelRatio);
  if (tid) return { kind: 'thread', id: tid };
  const hid = horizon.probeAtNDC(pointer.ndcX, pointer.ndcY);
  if (hid) return { kind: 'concept', id: hid };
  return null;
}

stage.addEventListener('pointermove', e => {
  updatePointer(e);
  const hit = probe();
  panel.setHover(hit);
  graph.nudge(pointer.ndcX, pointer.ndcY);
  threads.setPointer(
    pointer.pixelX * window.devicePixelRatio,
    pointer.pixelY * window.devicePixelRatio,
    true
  );
  // dragging = extra camera rotation
  if (pointer.dragging && pointer.dragStart) {
    const dx = e.clientX - pointer.dragStart.x;
    const dy = e.clientY - pointer.dragStart.y;
    graph.nudge(dx * 0.005, dy * 0.005);
  }
});

stage.addEventListener('pointerleave', () => {
  pointer.inside = false;
  threads.setPointer(-1, -1, false);
  panel.setHover(null);
});

stage.addEventListener('pointerdown', e => {
  pointer.dragging = true;
  pointer.dragStart = { x: e.clientX, y: e.clientY, moved: false };
});
stage.addEventListener('pointerup', e => {
  pointer.dragging = false;
  // Treat as click if pointer didn't move much
  if (pointer.dragStart) {
    const dx = e.clientX - pointer.dragStart.x;
    const dy = e.clientY - pointer.dragStart.y;
    if (Math.hypot(dx, dy) < 5) {
      const hit = probe();
      if (hit) panel.pin(hit);
    }
    pointer.dragStart = null;
  }
});

// Keyboard
window.addEventListener('keydown', e => {
  if (e.key === 'Escape') panel.unpin();
});

// --- Resize ---
function resize() {
  const rect = stage.getBoundingClientRect();
  renderer.setSize(rect.width, rect.height, false);
  horizon.resize();
  graph.setAspect(rect.width / rect.height);
  ctor.setAspect(rect.width / rect.height);

  threadCanvas.width = rect.width * window.devicePixelRatio;
  threadCanvas.height = rect.height * window.devicePixelRatio;
  threadCanvas.style.width = rect.width + 'px';
  threadCanvas.style.height = rect.height + 'px';
}
window.addEventListener('resize', resize);
resize();

// --- Animation loop ---
let frame = 0;
let fpsLast = performance.now();
let fpsFrames = 0;
let lastT = performance.now() / 1000;

function loop(now) {
  const t = now / 1000;
  const dt = Math.max(0.001, Math.min(0.05, t - lastT));
  lastT = t;

  // Horizon pulse — a gentle 0.6 Hz beat modulated by session energy
  const energyScale = Math.min(1.0, (data.session.energy_joules ?? 0) / 1e6);
  const pulse = 0.3 + 0.2 * Math.sin(t * 0.6) + 0.3 * energyScale;

  horizon.update(t, pulse);
  graph.update(t, dt);
  ctor.update(t);

  // Three-stage render: horizon fills, then graph, then ctor overlay.
  renderer.clear(true, true, false);
  horizon.render();
  renderer.clearDepth();
  graph.render(renderer);
  renderer.clearDepth();
  ctor.render(renderer);

  // Threads (Canvas2D overlay, separate context)
  threads.render(t);

  // FPS display
  fpsFrames++;
  if (now - fpsLast > 500) {
    const fps = fpsFrames / ((now - fpsLast) / 1000);
    fpsEl.textContent = fps.toFixed(0) + ' fps';
    fpsFrames = 0;
    fpsLast = now;
  }

  frame++;
  requestAnimationFrame(loop);
}
requestAnimationFrame(loop);

function escHtml(s) {
  return (s ?? '').replace(/[&<>"']/g, c => (
    { '&':'&amp;', '<':'&lt;', '>':'&gt;', '"':'&quot;', "'":'&#39;' }[c]
  ));
}

// Expose for debugging
window.__horizon = { data, graph, horizon, ctor, threads, panel, renderer };

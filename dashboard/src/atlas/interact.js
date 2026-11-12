// Proof Atlas — pointer + keyboard interaction.
//
// pointer → pick → hover (tooltip); click → select; drag → pan (inertia);
// wheel → zoom about cursor; pinch; double-tap/-click → zoom in ×2;
// long-press (phone) → tooltip. Keyboard: arrows pan, +/- zoom, 0 fit, Esc
// clear, / search, 1 2 3 band snap, comma/period cycle labelled nodes, Enter open,
// ↓/↑ jump to highest-fan-in dep / dependent, [ ] session step, ? shortcuts,
// L layout, S stage (galaxy/blueprint), T time-lapse, G guide, N names.
export function createInteract(o) {
  const { canvas, camera, renderer, app } = o;
  const motionOK = o.motionOK !== false;
  const pointers = new Map();
  let dragging = false, moved = false, downX = 0, downY = 0, lastX = 0, lastY = 0;
  let pinchDist = 0, pinchScale = 1, pinchMid = null;
  let hoverTimer = 0, lastHoverAt = 0, longPress = 0;
  let lastTap = 0;
  let hoverVersion = 0;
  const HOVER_MS = 40;

  function rel(ev) { const r = canvas.getBoundingClientRect(); return [ev.clientX - r.left, ev.clientY - r.top]; }
  function fine() { try { return matchMedia('(pointer: fine)').matches; } catch (e) { return true; } }

  async function doHover(x, y) {
    if (!fine() || dragging || pointers.size) return;
    const now = performance.now();
    if (now - lastHoverAt < HOVER_MS) { clearTimeout(hoverTimer); hoverTimer = setTimeout(() => doHover(x, y), HOVER_MS); return; }
    lastHoverAt = now;
    const version = ++hoverVersion;
    const idx = await renderer.pick(x, y);
    if (version !== hoverVersion || dragging || pointers.size) return;
    app.hover(idx, x, y);
    canvas.classList.toggle('is-pointing', idx >= 0);
  }

  canvas.addEventListener('pointerdown', (ev) => {
    clearTimeout(hoverTimer); hoverVersion++;
    canvas.focus({ preventScroll: true });
    canvas.setPointerCapture(ev.pointerId);
    const [x, y] = rel(ev);
    pointers.set(ev.pointerId, { x, y });
    if (pointers.size === 1) {
      dragging = true; moved = false; downX = lastX = x; downY = lastY = y;
      camera.stop();
      camera.beginDrag();
      if (!fine()) { clearTimeout(longPress); longPress = setTimeout(async () => { const idx = await renderer.pick(x, y); app.hover(idx, x, y, true); }, 450); }
    } else if (pointers.size === 2) {
      const ps = Array.from(pointers.values());
      pinchDist = Math.hypot(ps[0].x - ps[1].x, ps[0].y - ps[1].y); pinchScale = camera.scale;
      pinchMid = [(ps[0].x + ps[1].x) / 2, (ps[0].y + ps[1].y) / 2];
      dragging = false;
      clearTimeout(longPress);
    }
  });
  canvas.addEventListener('pointermove', (ev) => {
    const [x, y] = rel(ev);
    if (pointers.has(ev.pointerId)) pointers.set(ev.pointerId, { x, y });
    if (pointers.size === 2 && pinchMid) {
      const ps = Array.from(pointers.values());
      const d = Math.hypot(ps[0].x - ps[1].x, ps[0].y - ps[1].y);
      const mid = [(ps[0].x + ps[1].x) / 2, (ps[0].y + ps[1].y) / 2];
      if (pinchDist > 0) {
        const target = pinchScale * d / pinchDist;
        camera.zoomAt(mid[0], mid[1], target / camera.scale);
        camera.panBy(mid[0] - pinchMid[0], mid[1] - pinchMid[1]);
        camera._vx = camera._vy = 0;
      }
      pinchMid = mid;
      return;
    }
    if (dragging) {
      const dx = x - lastX, dy = y - lastY;
      if (!moved && Math.hypot(x - downX, y - downY) > 4) { moved = true; canvas.classList.add('is-dragging'); clearTimeout(longPress); app.hover(-1); }
      if (moved) { camera.panBy(dx, dy); }
      lastX = x; lastY = y;
      return;
    }
    doHover(x, y);
  });
  const finish = (ev) => {
    const [x, y] = rel(ev);
    pointers.delete(ev.pointerId);
    clearTimeout(longPress);
    if (pointers.size < 2) pinchMid = null;
    if (dragging && pointers.size === 0) {
      dragging = false;
      canvas.classList.remove('is-dragging');
      if (moved && ev.type !== 'pointercancel') { camera.releaseWithInertia(); if (motionOK) renderer.requestFrame(); }
      else if (ev.type === 'pointercancel') camera.stop();
      else if (ev.type !== 'pointercancel') {
        const now = performance.now();
        if (now - lastTap < 320 && !fine()) { camera.zoomAt(x, y, 2); lastTap = 0; }
        else { lastTap = now; renderer.pick(x, y).then((idx) => app.select(idx, { fromClick: true })); }
      }
    }
    if (pointers.size === 0) { dragging = false; camera._dragging = false; }
  };
  canvas.addEventListener('pointerup', finish);
  canvas.addEventListener('pointercancel', finish);
  canvas.addEventListener('pointerleave', () => { clearTimeout(hoverTimer); hoverVersion++; if (!dragging) app.hover(-1); canvas.classList.remove('is-pointing'); });
  canvas.addEventListener('wheel', (ev) => {
    ev.preventDefault();
    const [x, y] = rel(ev);
    let dy = ev.deltaY;
    if (ev.deltaMode === 1) dy *= 16; else if (ev.deltaMode === 2) dy *= 120;
    if (ev.ctrlKey) dy *= 3; // trackpad pinch
    camera.wheel(x, y, dy);
  }, { passive: false });
  canvas.addEventListener('dblclick', (ev) => { ev.preventDefault(); const [x, y] = rel(ev); camera.zoomAt(x, y, 2); });
  canvas.addEventListener('contextmenu', (ev) => ev.preventDefault());

  // ---- keyboard (on the canvas and document when nothing editable has focus)
  function editable(el) { return el && (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA' || el.tagName === 'SELECT' || el.isContentEditable); }
  document.addEventListener('keydown', (ev) => {
    if (ev.defaultPrevented || ev.metaKey || ev.ctrlKey) return;
    if (editable(document.activeElement)) { if (ev.key === 'Escape') { document.activeElement.blur(); app.escape(); } return; }
    // Native controls keep their Enter/Space/arrow/Tab behavior. In particular,
    // pressing Enter on a menu item must not also select the hovered node.
    if (document.activeElement?.closest('button, a, summary, [role="menu"]') && ev.key !== 'Escape' && ev.key !== '/' && ev.key !== 'x' && ev.key !== 'X') return;
    const step = 60;
    switch (ev.key) {
      case 'ArrowLeft': if (app.tourActive && app.tourActive()) { app.tourStep(-1); } else if (ev.altKey) { app.jump('dep'); } else camera.panBy(step, 0); break;
      case 'ArrowRight': if (app.tourActive && app.tourActive()) { app.tourStep(1); } else if (ev.altKey) { app.jump('dependent'); } else camera.panBy(-step, 0); break;
      case 'ArrowUp': if (app.hasSelection()) app.jump('dependent'); else camera.panBy(0, step); break;
      case 'ArrowDown': if (app.hasSelection()) app.jump('dep'); else camera.panBy(0, -step); break;
      case '+': case '=': camera.zoomAt(camera.width / 2, camera.height / 2, 1.25); break;
      case '-': case '_': camera.zoomAt(camera.width / 2, camera.height / 2, 0.8); break;
      case '0': app.fit(); break;
      case 'Escape': app.escape(); break;
      case '/': ev.preventDefault(); app.focusSearch(); break;
      case '1': app.bandSnap(0); break;
      case '2': app.bandSnap(1); break;
      case '3': app.bandSnap(2); break;
      case '.': app.cycleLabel(1); break;
      case ',': app.cycleLabel(-1); break;
      case 'Enter': app.enter(); break;
      case '[': app.stepSession(-1, ev.shiftKey ? 10 : 1); break;
      case ']': app.stepSession(1, ev.shiftKey ? 10 : 1); break;
      case '?': app.toggleKeys(); break;
      case 'l': case 'L': app.toggleLayout(); break;
      case 's': case 'S': if (app.toggleStage) app.toggleStage(); break;
      case 'b': case 'B': if (app.toggleBook) app.toggleBook(); break;
      case 't': case 'T': app.toggleTime(); break;
      case 'g': case 'G': app.toggleGuide(); break;
      case 'n': case 'N': app.toggleNames(); break;
      case 'p': case 'P': app.pulse(); break;
      case 'x': case 'X': if (app.toggleXray) app.toggleXray(); break;
      default: return;
    }
    if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', ' '].includes(ev.key)) ev.preventDefault();
    camera._vx = camera._vy = 0;
  });

  return {
    destroy() { /* listeners live with the page */ },
  };
}

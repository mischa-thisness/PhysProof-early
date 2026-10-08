// Proof Atlas — 2-D camera. {cx, cy, scale} world→screen (CSS px).
// band() from scale: < 0.55 → 0, 0.55..3.0 → 1, ≥ 3.0 → 2, ±8 % hysteresis
// (scale-based, not span-based: a 360 px phone must not flip early).
// Wheel zoom about the cursor exp(-dy*0.0015) clamped [0.05, 40]; drag with
// inertia; pinch; double-tap; fitTo(bounds); flyTo({cx,cy,scale}, ms).
// Reduced motion → no inertia, flyTo snaps.

export const BAND_T0 = 0.55, BAND_T1 = 3.0, HYST = 0.08;
export const SCALE_MIN = 0.05, SCALE_MAX = 40;

export function createCamera(opts) {
  opts = opts || {};
  const cam = {
    cx: 0, cy: 0, scale: 0.4,
    width: 1, height: 1,
    motionOK: opts.motionOK !== false,
    _band: 0,
    _vx: 0, _vy: 0, _lastMove: 0, _dragging: false,
    _fly: null,
    onChange: opts.onChange || (() => {}),
  };
  function clampScale(s) { return Math.min(SCALE_MAX, Math.max(SCALE_MIN, s)); }
  cam.setViewport = (w, h) => { cam.width = Math.max(1, w); cam.height = Math.max(1, h); cam.onChange(cam); };
  cam.worldToScreen = (x, y) => [(x - cam.cx) * cam.scale + cam.width / 2, (y - cam.cy) * cam.scale + cam.height / 2];
  cam.screenToWorld = (sx, sy) => [(sx - cam.width / 2) / cam.scale + cam.cx, (sy - cam.height / 2) / cam.scale + cam.cy];
  // mat3 (column-major) world → clip
  cam.matrix = () => {
    const sx = 2 * cam.scale / cam.width, sy = -2 * cam.scale / cam.height;
    return new Float32Array([sx, 0, 0, 0, sy, 0, -cam.cx * sx, -cam.cy * sy, 1]);
  };
  cam.band = () => {
    const s = cam.scale;
    let b = cam._band;
    if (b === 0) { if (s > BAND_T0 * (1 + HYST)) b = 1; }
    else if (b === 1) { if (s < BAND_T0 * (1 - HYST)) b = 0; else if (s > BAND_T1 * (1 + HYST)) b = 2; }
    else { if (s < BAND_T1 * (1 - HYST)) b = 1; }
    if (b === 1 && s > BAND_T1 * (1 + HYST)) b = 2;
    if (b === 2 && s < BAND_T0 * (1 - HYST)) b = 0;
    cam._band = b;
    return b;
  };
  // 0..1 progress within the current band's crossfade window (15 % of scale)
  cam.bandFade = () => {
    const s = cam.scale;
    const near = (t) => Math.min(1, Math.abs(Math.log(s / t)) / 0.15);
    return Math.min(near(BAND_T0), near(BAND_T1));
  };
  cam.zoomAt = (sx, sy, factor) => {
    const [wx, wy] = cam.screenToWorld(sx, sy);
    cam.scale = clampScale(cam.scale * factor);
    const [nx, ny] = cam.screenToWorld(sx, sy);
    cam.cx += wx - nx; cam.cy += wy - ny;
    cam._fly = null;
    cam.onChange(cam);
  };
  cam.wheel = (sx, sy, dy) => cam.zoomAt(sx, sy, Math.exp(-dy * 0.0015));
  cam.panBy = (dxPx, dyPx) => {
    cam.cx -= dxPx / cam.scale; cam.cy -= dyPx / cam.scale;
    const now = performance.now();
    const dt = Math.max(1, now - cam._lastMove);
    cam._vx = 0.6 * cam._vx + 0.4 * (dxPx / dt); cam._vy = 0.6 * cam._vy + 0.4 * (dyPx / dt);
    cam._lastMove = now;
    cam._fly = null;
    cam.onChange(cam);
  };
  cam.beginDrag = () => { cam._dragging = true; };
  cam.releaseWithInertia = () => {
    cam._dragging = false;
    if (!cam.motionOK) { cam._vx = cam._vy = 0; return; }
    if (performance.now() - cam._lastMove > 80) { cam._vx = cam._vy = 0; }
  };
  cam.setView = (cx, cy, scale) => { cam.cx = cx; cam.cy = cy; cam.scale = clampScale(scale); cam._fly = null; cam._vx = cam._vy = 0; cam.onChange(cam); };
  cam.fitTo = (b, pad) => {
    pad = pad === undefined ? 0.92 : pad;
    const w = Math.max(1e-6, b.maxX - b.minX), h = Math.max(1e-6, b.maxY - b.minY);
    const s = Math.min(cam.width / w, cam.height / h) * pad;
    cam.setView((b.minX + b.maxX) / 2, (b.minY + b.maxY) / 2, s);
  };
  cam.flyTo = (target, ms) => {
    ms = ms === undefined ? 700 : ms;
    const to = { cx: target.cx === undefined ? cam.cx : target.cx, cy: target.cy === undefined ? cam.cy : target.cy, scale: clampScale(target.scale === undefined ? cam.scale : target.scale) };
    if (!cam.motionOK || ms <= 0) { cam.setView(to.cx, to.cy, to.scale); return Promise.resolve(); }
    return new Promise((resolve) => {
      cam._fly = { from: { cx: cam.cx, cy: cam.cy, scale: cam.scale }, to, t0: performance.now(), ms, resolve };
      cam.onChange(cam);
    });
  };
  // Called once per animation frame; returns true if the camera moved.
  cam.tick = (now) => {
    let moved = false;
    if (cam._fly) {
      const f = cam._fly;
      let u = Math.min(1, (now - f.t0) / f.ms);
      const e = u < 0.5 ? 4 * u * u * u : 1 - Math.pow(-2 * u + 2, 3) / 2; // easeInOutCubic
      // interpolate scale in log space
      cam.scale = Math.exp(Math.log(f.from.scale) + (Math.log(f.to.scale) - Math.log(f.from.scale)) * e);
      cam.cx = f.from.cx + (f.to.cx - f.from.cx) * e;
      cam.cy = f.from.cy + (f.to.cy - f.from.cy) * e;
      moved = true;
      if (u >= 1) { cam._fly = null; f.resolve && f.resolve(); }
    } else if (!cam._dragging && cam.motionOK && (Math.abs(cam._vx) > 0.02 || Math.abs(cam._vy) > 0.02)) {
      cam.cx -= cam._vx * 16 / cam.scale; cam.cy -= cam._vy * 16 / cam.scale;
      cam._vx *= 0.9; cam._vy *= 0.9;
      moved = true;
      if (Math.abs(cam._vx) <= 0.02 && Math.abs(cam._vy) <= 0.02) cam._vx = cam._vy = 0;
    }
    if (moved) cam.onChange(cam);
    return moved;
  };
  cam.isAnimating = () => !!cam._fly || (!cam._dragging && cam.motionOK && (Math.abs(cam._vx) > 0.02 || Math.abs(cam._vy) > 0.02));
  cam.stop = () => { cam._fly = null; cam._vx = cam._vy = 0; cam._dragging = false; };
  cam.toV = () => cam.cx.toFixed(1) + ',' + cam.cy.toFixed(1) + ',' + cam.scale.toFixed(3);
  cam.fromV = (v) => { const p = String(v || '').split(','); if (p.length === 3) { const cx = +p[0], cy = +p[1], s = +p[2]; if (isFinite(cx) && isFinite(cy) && isFinite(s) && s > 0) { cam.setView(cx, cy, s); return true; } } return false; };
  return cam;
}

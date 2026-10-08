// Proof Atlas — the frame loop. Pass order: grid backdrop → hulls (density) →
// frame (neatline / zone ticks / dimensions / cutting plane) → rings → edges →
// points → pick FBO (only when a pick is pending and the scene changed).
// rAF with dirty flags; idles when nothing is dirty and nothing animates.
// stats {fps, p50, p95, draws, gpuMs} (+ EXT_disjoint_timer_query_webgl2
// when present). sampleLit() renders one frame into a 256² FBO and counts
// non-background pixels (independent of preserveDrawingBuffer).
import { buildNodeArrays, createNodeTextures } from './textures.js';
import { createPoints } from './points.js';
import { createEdges } from './edges.js';
import { createRings } from './rings.js';
import { createHulls } from './hulls.js';
import { createFrame } from './frame.js';
import { createPick } from './pick.js';
import { LUT } from '../palette.js';
import { STATUS } from '../data/format.js';

export function createRenderer(ctx, atlas, opts) {
  opts = opts || {};
  const gl = ctx.gl;
  let palette = opts.palette;
  const motionOK = opts.motionOK !== false;
  // Ambient shimmer is opt-in. Camera flights and explicit ancestry pulses
  // still animate; a reader studying a stationary map spends no GPU frames.
  let ambientMotion = false;
  let technical = false;
  let suspended = document.hidden;

  // ---- GPU objects (rebuilt on context restore)
  const arrays = buildNodeArrays(atlas);
  let textures, points, edges, rings, hulls, sheet, pick;
  function buildGpu() {
    textures = createNodeTextures(gl, arrays);
    points = createPoints(gl);
    edges = createEdges(gl, atlas);
    rings = createRings(gl, atlas);
    hulls = createHulls(gl, atlas);
    sheet = createFrame(gl, atlas);
    pick = createPick(gl);
    if (state.mask) textures.setMask(state.mask);
    dirty.scene = dirty.hulls = true;
    pick.invalidate();
  }

  // ---- state
  const S = atlas.S;
  let emberCount = 0;
  for (let i = 0; i < atlas.nDecl; i++) if (S.STAT[i] === STATUS.SORRY_OPEN) emberCount++;
  let sessionMin = 1e9, sessionMax = 0;
  for (let i = 0; i < atlas.nDecl; i++) { const b = S.BRTH[i]; if (b > 0) { if (b < sessionMin) sessionMin = b; if (b > sessionMax) sessionMax = b; } }
  if (sessionMin > sessionMax) { sessionMin = 0; sessionMax = 1; }
  const manifestMax = atlas.manifest.sessionMax || sessionMax;

  const state = {
    cam: null, mat: new Float32Array([1, 0, 0, 0, 1, 0, 0, 0, 1]), scale: 1, viewport: [1, 1],
    t: 0, session: 65535, lens: 0, mask: null, hasSel: false, sel: -1, hover: -1,
    pulseT0: 0, pulseOn: false, pulseDir: 1, selDepth: 0, band: 0, isolate: 0, isolateKind: 0,
    hoverModule: -1, maskCount: 0, hoverFan: 0, stage: 0,
  };
  const LENS_ID = { purity: 0, kind: 1, region: 2, age: 3, frontier: 4, empirical: 5 };
  const dirty = { scene: true, hulls: true };
  let pending = null; // {x, y, resolve}
  let raf = 0, running = false, destroyed = false, inFrame = false;
  const frameHooks = new Set();
  const stats = { fps: 0, p50: 0, p95: 0, draws: 0, frames: 0, pickPasses: 0, pickReads: 0, hullRebuilds: 0, gpuMs: null, lastFrameMs: 0 };
  const times = [];
  let fpsCount = 0, fpsT0 = 0;

  // GPU timer (optional)
  const timerExt = ctx.ext.timer;
  let timerQuery = null, timerBusy = false;

  buildGpu();
  ctx.onLost(() => { running = false; if (raf) cancelAnimationFrame(raf); raf = 0; if (pending) { pending.resolve(-1); pending = null; } });
  ctx.onRestored(() => { try { buildGpu(); } catch (e) { console.error(e); } requestFrame(); });
  ctx.onResize(() => { dirty.scene = dirty.hulls = true; if (pick) pick.invalidate(); requestFrame(); });

  function bandParams(band, scale) {
    // per-band tuning of alpha / size / glow / edge alpha / hull strength
    // smooth interpolation on log scale to avoid pops
    const s = Math.log(Math.max(1e-3, scale));
    const b0 = Math.log(0.55), b1 = Math.log(3.0);
    const u01 = Math.min(1, Math.max(0, (s - b0 + 0.3) / 0.6));   // 0 at band 0, 1 into band 1
    const u12 = Math.min(1, Math.max(0, (s - b1 + 0.3) / 0.6));   // 0 in band 1, 1 into band 2
    return {
      pointAlpha: 0.42 + 0.58 * u01,
      pointGlow: 0.24 + 0.40 * u01 - 0.20 * u12,
      sizeMul: 0.85 + 0.15 * u01,
      edgeAlpha: 0.035 * u01 * (1 - u12) + 0.06 * u12,
      starAlpha: 0.10 + 0.15 * u12,
      hullK: (1 - u12),
      ringAlpha: 0.14 * (1 - 0.6 * u12),
      towerAlpha: 0.30 * (1 - u01) + 0.08 * u01 * (1 - u12),
      coreAlpha: 0.55 - 0.3 * u12,
      edgeWidth: 1.0,
    };
  }

  function drawScene(target) {
    // target: {devW, devH, cssW, cssH, mat, scale}
    const bp = bandParams(state.band, target.scale);
    const now = performance.now() / 1000;
    const pal = palette;
    const lut = pal.lut;
    const common = {
      mat: target.mat, viewport: [target.cssW, target.cssH], scale: target.scale, t: state.t, session: state.session,
      hasSel: state.hasSel, sel: state.sel, hover: state.hover, time: now, pulseT0: state.pulseT0 / 1000, pulseOn: state.pulseOn, pulseDir: state.pulseDir,
      selDepth: state.selDepth, motion: motionOK && (ambientMotion || state.pulseOn), lens: state.lens, lut, sessionMin, sessionMax: manifestMax,
      nDecl: atlas.nDecl, isolate: state.isolate, isolateKind: state.isolateKind, aa: 0.75 / ctx.dpr,
      stage: state.stage, ringPx: 1.2, ghost: state.session !== 65535,
    };
    const bpStage = state.stage === 1;
    gl.viewport(0, 0, target.devW, target.devH);
    gl.disable(gl.DEPTH_TEST); gl.disable(gl.CULL_FACE);
    const st = pal.css && pal.css.stageRgb ? pal.css.stageRgb : [0.051, 0.051, 0.051];
    gl.clearColor(st[0], st[1], st[2], 1); gl.clear(gl.COLOR_BUFFER_BIT);
    let draws = 0;
    const lineCol = lut.subarray(LUT.LINE * 3, LUT.LINE * 3 + 3);
    const hatchCol = lut.subarray(LUT.HATCH * 3, LUT.HATCH * 3 + 3);
    // blueprint backdrop: the subliminal 24 / 120 px drafting grid
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
    if (bpStage) {
      sheet.drawGrid({ cssW: target.cssW, cssH: target.cssH, dpr: target.isSample ? 1 : ctx.dpr, col: lineCol, minorA: 0.06, majorA: 0.11 });
      draws++;
    }
    // hulls
    if (bp.hullK > 0 && (dirty.hulls || target.isSample)) {
      hulls.rebuild(textures, Object.assign({}, common, { devW: target.devW, devH: target.devH }));
      stats.hullRebuilds++;
      dirty.hulls = false;
      // hulls.rebuild binds its own FBOs and leaves the DEFAULT framebuffer
      // bound. When drawScene is rendering into an offscreen target (sampleLit)
      // that silently redirected every later pass to the canvas and left the
      // sample buffer never written — so sampleLit read an all-zero texture and
      // counted every pixel as "lit" because zero differs from the stage
      // colour. Re-bind the caller's target, and restore the viewport the
      // rebuild left at the hull FBO size.
      gl.bindFramebuffer(gl.FRAMEBUFFER, target.fbo || null);
      gl.viewport(0, 0, target.devW, target.devH);
    }
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
    if (bp.hullK > 0) { hulls.composite({
      devW: target.devW, devH: target.devH, k: bp.hullK,
      cam: state.cam ? [state.cam.cx, state.cam.cy] : [0, 0],
      scale: target.scale, dpr: target.isSample ? 1 : ctx.dpr, t: state.t,
      hatchA: bpStage ? 0.17 : 0.06, hatchCol,
    }); draws++; }
    // the drawing's frame: neatline, zone ticks, dimensions, cutting plane
    if (technical) { sheet.draw({
      mat: target.mat, t: state.t, col: lineCol, dimCol: lineCol,
      alpha: bpStage ? 0.55 : 0.26,
      dimAlpha: (bpStage ? 0.60 : 0.32) * (1 - 0.55 * Math.min(1, Math.max(0, (Math.log(Math.max(1e-3, target.scale)) - Math.log(3.0) + 0.3) / 0.6))),
      cutAlpha: (bpStage ? 0.50 : 0.24) * (1 - state.t),
    }); draws++; }
    // rings + core + towers
    const ringCol = lut.subarray(LUT.RING * 3, LUT.RING * 3 + 3);
    const pureCol = lut.subarray(LUT.PULSE * 3, LUT.PULSE * 3 + 3);
    rings.draw({ mat: target.mat, viewport: [target.cssW, target.cssH], t: state.t, col: ringCol, alpha: bp.ringAlpha, towerAlpha: bp.towerAlpha, towerCol: pureCol, coreCol: pureCol, coreAlpha: bp.coreAlpha }); draws += 2;
    // edges
    const edgeCol = lut.subarray(LUT.EDGE * 3, LUT.EDGE * 3 + 3);
    // lit-thread damping: many lit nodes (a bedrock star, a hub) → fainter threads
    const litN = state.hasSel ? state.maskCount : (state.hover >= 0 ? state.hoverFan : 0);
    const maskScale = litN > 300 ? Math.max(0.12, 300 / litN) : 1;
    const eu = Object.assign({}, common, { alpha: bp.edgeAlpha, starAlpha: bp.starAlpha, width: bp.edgeWidth, col: edgeCol, colLit: pureCol, maskScale });
    if (bp.edgeAlpha > 0.001 || state.hasSel || state.hover >= 0) { edges.draw(textures, eu); draws++; }
    if (state.hasSel || state.hover >= 0) { edges.drawStars(textures, eu); draws++; }
    // points
    points.draw(textures, atlas.N, Object.assign({}, common, { sizeMul: bp.sizeMul, alphaMul: bp.pointAlpha, glowMul: bp.pointGlow, pickMode: false })); draws++;
    return draws;
  }

  function frame(ts) {
    raf = 0;
    if (destroyed || ctx.lost || suspended) { running = false; return; }
    inFrame = true;
    const t0 = performance.now();
    let camMoved = false;
    // tick notifies cameraChanged itself. Do not schedule a second rAF from
    // that callback while this frame is already running.
    if (state.cam) camMoved = state.cam.tick(t0);
    const pulseActive = state.pulseOn && (t0 - state.pulseT0) < 3000;
    if (state.pulseOn && !pulseActive) { state.pulseOn = false; dirty.scene = true; }
    const emberAnim = motionOK && ambientMotion && emberCount > 0 && state.band >= 1;
    const animating = pulseActive || emberAnim || camMoved || (state.cam && state.cam.isAnimating());
    if (dirty.scene || animating) {
      let gpuBegan = false;
      if (timerExt && !timerBusy) { timerQuery = timerQuery || gl.createQuery(); gl.beginQuery(timerExt.TIME_ELAPSED_EXT, timerQuery); timerBusy = true; gpuBegan = true; }
      const target = { devW: ctx.w, devH: ctx.h, cssW: ctx.cssW, cssH: ctx.cssH, mat: state.mat, scale: state.scale };
      try { stats.draws = drawScene(target); } catch (e) { console.error(e); }
      if (gpuBegan) gl.endQuery(timerExt.TIME_ELAPSED_EXT);
      dirty.scene = false;
      // Colour, hover and pulse do not move the pick geometry. Invalidating
      // here rebuilt a full-resolution ID buffer on every hover/pulse frame.
      stats.frames++;
      for (const fn of frameHooks) { try { fn(state, t0); } catch (e) { console.error(e); } }
    }
    if (timerExt && timerBusy && !gl.getParameter(timerExt.GPU_DISJOINT_EXT)) {
      if (gl.getQueryParameter(timerQuery, gl.QUERY_RESULT_AVAILABLE)) { stats.gpuMs = gl.getQueryParameter(timerQuery, gl.QUERY_RESULT) / 1e6; timerBusy = false; }
    } else if (timerExt && timerBusy) { timerBusy = false; }
    // pending pick
    if (pending) {
      const p = pending; pending = null;
      try {
        if (!pick.valid) {
          stats.pickPasses++;
          pick.render(ctx.w, ctx.h, () => {
            const bp = bandParams(state.band, state.scale);
            points.draw(textures, atlas.N, {
              mat: state.mat, viewport: [ctx.cssW, ctx.cssH], scale: state.scale, t: state.t, session: state.session,
              hasSel: false, sel: -1, hover: -1, time: 0, pulseT0: 0, pulseOn: false, selDepth: 0, motion: false,
              sizeMul: bp.sizeMul, alphaMul: 1, glowMul: 0, lens: 0, lut: palette.lut, sessionMin, sessionMax: manifestMax,
              pickMode: true, nDecl: atlas.nDecl, isolate: state.isolate, isolateKind: state.isolateKind, aa: 1,
            });
          });
        }
        stats.pickReads++;
        p.resolve(pick.read(p.x * ctx.dpr, p.y * ctx.dpr));
      } catch (e) { p.resolve(-1); }
    }
    const dt = performance.now() - t0;
    stats.lastFrameMs = dt;
    times.push(dt); if (times.length > 120) times.shift();
    fpsCount++;
    if (t0 - fpsT0 >= 1000) { stats.fps = Math.round(fpsCount * 1000 / Math.max(1, t0 - fpsT0)); fpsCount = 0; fpsT0 = t0; const s = times.slice().sort((a, b) => a - b); stats.p50 = s[Math.floor(s.length * 0.5)] || 0; stats.p95 = s[Math.floor(s.length * 0.95)] || 0; }
    inFrame = false;
    if (animating || dirty.scene || pending) { requestFrame(); }
    else running = false;
  }
  function requestFrame() {
    if (destroyed || suspended || ctx.lost || inFrame) return;
    if (!raf) { running = true; raf = requestAnimationFrame(frame); }
  }
  function onVisibility() {
    suspended = document.hidden;
    if (suspended) {
      if (raf) cancelAnimationFrame(raf);
      raf = 0; running = false;
      if (pending) { pending.resolve(-1); pending = null; }
    } else { dirty.scene = true; requestFrame(); }
  }
  document.addEventListener('visibilitychange', onVisibility);
  function syncCamera() {
    const cam = state.cam; if (!cam) return;
    state.mat = cam.matrix(); state.scale = cam.scale; state.viewport = [cam.width, cam.height];
    const b = cam.band();
    if (b !== state.band) state.band = b;
    dirty.scene = dirty.hulls = true;
    pick.invalidate();
  }

  const renderer = {
    stats, atlas, get textures() { return textures; }, get palette() { return palette; }, bounds: arrays.bounds,
    positions: arrays.pos, get ringGrid() { return rings.grid; }, get towers() { return rings.towers; },
    frontier: arrays.frontier,
    get frame() { return sheet; },
    get sectors() { return sheet.sectors; }, get bands() { return sheet.bands; },
    get dimensions() { return sheet.dimensions; }, get cutMarks() { return sheet.cutMarks; },
    setStage(name) { const v = name === 'blueprint' ? 1 : 0; if (v !== state.stage) { state.stage = v; dirty.scene = dirty.hulls = true; requestFrame(); } },
    getStage() { return state.stage === 1 ? 'blueprint' : 'galaxy'; },
    setCamera(cam) { state.cam = cam; syncCamera(); requestFrame(); },
    cameraChanged() { if (!state.cam) return; syncCamera(); requestFrame(); },
    setLayoutT(t) { t = Math.min(1, Math.max(0, t)); if (t !== state.t) { state.t = t; dirty.scene = dirty.hulls = true; pick.invalidate(); requestFrame(); } },
    setSession(s) { s = (s === null || s === undefined) ? 65535 : s; if (s !== state.session) { state.session = s; dirty.scene = dirty.hulls = true; pick.invalidate(); requestFrame(); } },
    getSession() { return state.session; },
    setAmbientMotion(on) { ambientMotion = !!on && motionOK; dirty.scene = true; requestFrame(); },
    setTechnical(on) { technical = !!on; dirty.scene = true; requestFrame(); },
    getAmbientMotion() { return ambientMotion; },
    // Overlay-only changes need a drawn frame to run the label hooks.
    overlayChanged() { dirty.scene = true; requestFrame(); },
    setLens(id) { const v = LENS_ID[id] !== undefined ? LENS_ID[id] : 0; if (v !== state.lens) { state.lens = v; dirty.scene = true; requestFrame(); } },
    setMask(u8) { state.mask = u8 || null; textures.setMask(u8); state.hasSel = !!u8; let c = 0; if (u8) for (let i = 0; i < u8.length; i++) if (u8[i]) c++; state.maskCount = c; dirty.scene = true; requestFrame(); },
    setSelection(idx) { idx = idx === undefined ? -1 : idx; if (idx !== state.sel) { state.sel = idx; state.selDepth = (idx >= 0 && idx < atlas.nDecl && S.DPTH[idx] !== 255) ? S.DPTH[idx] : 0; dirty.scene = true; requestFrame(); } },
    setHover(idx) { idx = idx === undefined ? -1 : idx; if (idx !== state.hover) { state.hover = idx; state.hoverFan = idx >= 0 ? (idx >= atlas.nDecl ? atlas.srev.off[idx + 1] - atlas.srev.off[idx] : S.SOFF[idx + 1] - S.SOFF[idx]) : 0; dirty.scene = true; requestFrame(); } },
    // dir: +1 (default) the ancestry pulse travelling INWARD from the selection toward the bedrock;
    // -1 the evidence flood travelling OUTWARD from a cited datum through everything that leans on it
    setPulse(t0, dir) { state.pulseT0 = t0 || 0; state.pulseOn = !!t0 && motionOK; state.pulseDir = dir === -1 ? -1 : 1; dirty.scene = true; requestFrame(); },
    setBand(b) { if (b !== state.band) { state.band = b; dirty.scene = dirty.hulls = true; requestFrame(); } },
    setIsolate(mode, kind) { mode = mode | 0; kind = kind | 0; if (mode !== state.isolate || kind !== state.isolateKind) { state.isolate = mode; state.isolateKind = kind; dirty.scene = dirty.hulls = true; pick.invalidate(); requestFrame(); } },
    setPalette(p) { palette = p; dirty.scene = dirty.hulls = true; requestFrame(); },
    pick(x, y) { if (destroyed || suspended || ctx.lost) return Promise.resolve(-1); return new Promise((resolve) => { if (pending) pending.resolve(-1); pending = { x, y, resolve }; requestFrame(); }); },
    requestFrame, onFrame(fn) { frameHooks.add(fn); return () => frameHooks.delete(fn); },
    get state() { return state; },
    invalidate() { dirty.scene = dirty.hulls = true; requestFrame(); },
    // Debug: one frame into a 256² FBO → count of non-background pixels, plus
    // the pixel actually painted in the corner. The corner is the ground the
    // stage clears to — the only honest way to assert a stage really changed
    // what the GPU paints rather than only what a CSS variable says.
    sampleLit(opts2) {
      const W = 256, H = 256;
      const fbo = gl.createFramebuffer(), tex = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, tex);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, W, H, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST); gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, tex, 0);
      let lit = 0;
      let corner = [0, 0, 0];
      try {
        // same world centre; scale adjusted so the current css viewport maps onto 256²
        const cam = state.cam;
        const cssW = cam ? cam.width : W, cssH = cam ? cam.height : H;
        const k = Math.min(W / cssW, H / cssH);
        const scale = state.scale * k;
        const cx = cam ? cam.cx : 0, cy = cam ? cam.cy : 0;
        const sx = 2 * scale / W, sy = -2 * scale / H;
        const mat = new Float32Array([sx, 0, 0, 0, sy, 0, -cx * sx, -cy * sy, 1]);
        const savedHulls = dirty.hulls;
        drawScene({ devW: W, devH: H, cssW: W, cssH: H, mat, scale, isSample: true, fbo });
        dirty.hulls = true; // the sample overwrote the hull FBO at 64²; force rebuild
        const buf = new Uint8Array(W * H * 4);
        gl.readPixels(0, 0, W, H, gl.RGBA, gl.UNSIGNED_BYTE, buf);
        const st = palette.css && palette.css.stageRgb ? palette.css.stageRgb : [0.051, 0.051, 0.051];
        const br = Math.round(st[0] * 255), bg = Math.round(st[1] * 255), bb = Math.round(st[2] * 255);
        for (let i = 0; i < buf.length; i += 4) { if (Math.abs(buf[i] - br) > 6 || Math.abs(buf[i + 1] - bg) > 6 || Math.abs(buf[i + 2] - bb) > 6) lit++; }
        corner = [buf[0], buf[1], buf[2]];
        void savedHulls;
      } finally {
        gl.bindFramebuffer(gl.FRAMEBUFFER, null);
        gl.deleteFramebuffer(fbo); gl.deleteTexture(tex);
        dirty.scene = true; requestFrame();
      }
      return (opts2 && opts2.detail) ? { lit, corner } : lit;
    },
    destroy() { destroyed = true; document.removeEventListener('visibilitychange', onVisibility); if (raf) cancelAnimationFrame(raf); if (pending) pending.resolve(-1); textures.destroy(); points.destroy(); edges.destroy(); rings.destroy(); hulls.destroy(); sheet.destroy(); pick.destroy(); },
    emberCount, sessionMin, sessionMax: manifestMax,
  };
  return renderer;
}

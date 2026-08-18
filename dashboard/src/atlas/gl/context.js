// Proof Atlas — WebGL2 context: DPR cap 2, ResizeObserver, context loss.
//
// createContext(canvas) → { gl, dpr, cssW, cssH, w, h, onResize(fn),
// onLost(fn), onRestored(fn), resize(), lost } or null when WebGL2 is
// unavailable. Sizes: css px (cssW/cssH) and device px (w/h).
export const GL_ATTRS = { antialias: false, alpha: false, premultipliedAlpha: true, powerPreference: 'high-performance', preserveDrawingBuffer: false, depth: false, stencil: false };

export function createContext(canvas, opts) {
  opts = opts || {};
  let gl = null;
  try { gl = canvas.getContext('webgl2', Object.assign({}, GL_ATTRS, opts.attrs || {})); } catch (e) { gl = null; }
  if (!gl) return null;
  const ctx = {
    gl, canvas, dpr: 1, cssW: 1, cssH: 1, w: 1, h: 1, lost: false,
    _resize: new Set(), _lost: new Set(), _restored: new Set(),
    onResize(fn) { ctx._resize.add(fn); return () => ctx._resize.delete(fn); },
    onLost(fn) { ctx._lost.add(fn); return () => ctx._lost.delete(fn); },
    onRestored(fn) { ctx._restored.add(fn); return () => ctx._restored.delete(fn); },
    resize() {
      const dpr = Math.min(2, Math.max(1, (typeof devicePixelRatio === 'number' ? devicePixelRatio : 1)));
      const rect = canvas.getBoundingClientRect();
      const cssW = Math.max(1, Math.round(rect.width || canvas.clientWidth || 1));
      const cssH = Math.max(1, Math.round(rect.height || canvas.clientHeight || 1));
      const w = Math.max(1, Math.round(cssW * dpr)), h = Math.max(1, Math.round(cssH * dpr));
      const changed = w !== canvas.width || h !== canvas.height || dpr !== ctx.dpr || cssW !== ctx.cssW || cssH !== ctx.cssH;
      if (changed) {
        canvas.width = w; canvas.height = h;
        ctx.dpr = dpr; ctx.cssW = cssW; ctx.cssH = cssH; ctx.w = w; ctx.h = h;
        for (const fn of ctx._resize) fn(ctx);
      }
      return changed;
    },
    // Extensions we merely note (all sampling here is NEAREST, so no float-linear needed).
    ext: {
      timer: gl.getExtension('EXT_disjoint_timer_query_webgl2'),
      colorBufferFloat: null, // not needed: we never render INTO float textures
    },
    info() {
      const dbg = gl.getExtension('WEBGL_debug_renderer_info');
      return {
        renderer: dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
        vendor: dbg ? gl.getParameter(dbg.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR),
        version: gl.getParameter(gl.VERSION),
        maxTex: gl.getParameter(gl.MAX_TEXTURE_SIZE),
        maxVertexTextures: gl.getParameter(gl.MAX_VERTEX_TEXTURE_IMAGE_UNITS),
      };
    },
  };
  canvas.addEventListener('webglcontextlost', (e) => { e.preventDefault(); ctx.lost = true; for (const fn of ctx._lost) fn(ctx); }, false);
  canvas.addEventListener('webglcontextrestored', () => { ctx.lost = false; ctx.resize(); for (const fn of ctx._restored) fn(ctx); }, false);
  if (typeof ResizeObserver !== 'undefined') {
    const ro = new ResizeObserver(() => ctx.resize());
    ro.observe(canvas.parentElement || canvas);
    ctx._ro = ro;
  } else if (typeof window !== 'undefined') {
    window.addEventListener('resize', () => ctx.resize());
  }
  ctx.resize();
  return ctx;
}

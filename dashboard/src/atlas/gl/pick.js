// Proof Atlas — ID-buffer picking. RGBA8 FBO at device size; a points-only
// pass in pick mode (id+1 in RGB, +3 px slop, no glow); at most ONE
// readPixels(1×1) per frame. The pick pass is re-rendered only when the scene
// changed since the last one, so hovering over a still scene costs a single
// 4-byte read per event.
export function createPick(gl) {
  let fbo = null, tex = null, w = 0, h = 0;
  let valid = false;
  const px = new Uint8Array(4);
  function ensure(fw, fh) {
    if (fw === w && fh === h && fbo) return;
    w = fw; h = fh;
    if (tex) { gl.deleteTexture(tex); gl.deleteFramebuffer(fbo); }
    tex = gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, tex);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    fbo = gl.createFramebuffer();
    gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, tex, 0);
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    valid = false;
  }
  return {
    invalidate() { valid = false; },
    get valid() { return valid; },
    // render(devW, devH, drawFn): drawFn() issues the pick-mode points draw.
    render(devW, devH, drawFn) {
      ensure(devW, devH);
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
      gl.viewport(0, 0, w, h);
      gl.disable(gl.BLEND);
      gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
      drawFn();
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      valid = true;
    },
    // read(xDev, yDevFromTop) → node index or -1
    read(x, y) {
      if (!fbo || !valid) return -1;
      const ix = Math.max(0, Math.min(w - 1, Math.round(x)));
      const iy = Math.max(0, Math.min(h - 1, Math.round(h - 1 - y)));
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
      gl.readPixels(ix, iy, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px);
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      const id = px[0] | (px[1] << 8) | (px[2] << 16);
      return id === 0 ? -1 : id - 1;
    },
    destroy() { if (tex) { gl.deleteTexture(tex); gl.deleteFramebuffer(fbo); } },
  };
}

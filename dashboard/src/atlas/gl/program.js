// Proof Atlas — shader compile/link with a uniform-location cache.
export function createProgram(gl, vsSrc, fsSrc, name) {
  const compile = (type, src) => {
    const sh = gl.createShader(type);
    gl.shaderSource(sh, src);
    gl.compileShader(sh);
    if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS) && !gl.isContextLost()) {
      const log = gl.getShaderInfoLog(sh);
      gl.deleteShader(sh);
      throw new Error('[atlas] shader ' + (name || '') + ' ' + (type === gl.VERTEX_SHADER ? 'VS' : 'FS') + ' failed: ' + log);
    }
    return sh;
  };
  const vs = compile(gl.VERTEX_SHADER, vsSrc), fs = compile(gl.FRAGMENT_SHADER, fsSrc);
  const prog = gl.createProgram();
  gl.attachShader(prog, vs); gl.attachShader(prog, fs);
  gl.linkProgram(prog);
  if (!gl.getProgramParameter(prog, gl.LINK_STATUS) && !gl.isContextLost()) {
    const log = gl.getProgramInfoLog(prog);
    throw new Error('[atlas] program ' + (name || '') + ' link failed: ' + log);
  }
  gl.deleteShader(vs); gl.deleteShader(fs);
  const cache = new Map();
  const attribs = new Map();
  return {
    prog, name,
    use() { gl.useProgram(prog); },
    u(n) { let l = cache.get(n); if (l === undefined) { l = gl.getUniformLocation(prog, n); cache.set(n, l); } return l; },
    a(n) { let l = attribs.get(n); if (l === undefined) { l = gl.getAttribLocation(prog, n); attribs.set(n, l); } return l; },
    // Typed setters (no-op when the uniform was optimised out).
    f(n, v) { const l = this.u(n); if (l !== null) gl.uniform1f(l, v); },
    i(n, v) { const l = this.u(n); if (l !== null) gl.uniform1i(l, v); },
    v2(n, x, y) { const l = this.u(n); if (l !== null) gl.uniform2f(l, x, y); },
    v3(n, x, y, z) { const l = this.u(n); if (l !== null) gl.uniform3f(l, x, y, z); },
    v4(n, x, y, z, w) { const l = this.u(n); if (l !== null) gl.uniform4f(l, x, y, z, w); },
    m3(n, m) { const l = this.u(n); if (l !== null) gl.uniformMatrix3fv(l, false, m); },
    fv3(n, arr) { const l = this.u(n); if (l !== null) gl.uniform3fv(l, arr); },
    fv1(n, arr) { const l = this.u(n); if (l !== null) gl.uniform1fv(l, arr); },
    tex(n, unit, tex, target) { const l = this.u(n); if (l === null) return; gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(target || gl.TEXTURE_2D, tex); gl.uniform1i(l, unit); },
    destroy() { gl.deleteProgram(prog); },
  };
}

// Shared GLSL helpers (prepended to shaders).
export const GLSL_HEADER = '#version 300 es\nprecision highp float;\nprecision highp int;\nprecision highp usampler2D;\n';
export const GLSL_TEXEL = 'ivec2 nodeTexel(int i) { return ivec2(i & 255, i >> 8); }\n';

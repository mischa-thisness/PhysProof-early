// PhysProof-Argon — Custom WebGL2 Multi-Pass 3D Engine
// Renders 21,747 Proof Atlas declarations + 431 Milestone Dependency Graph Citadels +
// 1,024 Mathlib Bedrock Stars + 3D Curved Dependency Filaments + Live Emission Beams at 60fps.

import { MAX_BODIES } from './wasm-kernel.js';

function mat4Identity() {
  const m = new Float32Array(16);
  m[0] = 1; m[5] = 1; m[10] = 1; m[15] = 1;
  return m;
}

function mat4Perspective(fovRad, aspect, near, far, ndcShiftX = 0, ndcShiftY = 0) {
  const f = 1.0 / Math.tan(fovRad / 2);
  const nf = 1 / (near - far);
  const m = new Float32Array(16);
  m[0] = f / aspect;
  m[5] = f;
  m[8] = -ndcShiftX;
  m[9] = -ndcShiftY;
  m[10] = (far + near) * nf;
  m[11] = -1;
  m[14] = 2 * far * near * nf;
  return m;
}

function mat4LookAt(eye, center, up) {
  let zx = eye[0] - center[0], zy = eye[1] - center[1], zz = eye[2] - center[2];
  let len = Math.hypot(zx, zy, zz) || 1;
  zx /= len; zy /= len; zz /= len;

  let xx = up[1] * zz - up[2] * zy;
  let xy = up[2] * zx - up[0] * zz;
  let xz = up[0] * zy - up[1] * zx;
  len = Math.hypot(xx, xy, xz) || 1;
  xx /= len; xy /= len; xz /= len;

  const yx = zy * xz - zz * xy;
  const yy = zz * xx - zx * xz;
  const yz = zx * xy - zy * xx;

  const m = new Float32Array(16);
  m[0] = xx; m[1] = yx; m[2] = zx; m[3] = 0;
  m[4] = xy; m[5] = yy; m[6] = zy; m[7] = 0;
  m[8] = xz; m[9] = yz; m[10] = zz; m[11] = 0;
  m[12] = -(xx * eye[0] + xy * eye[1] + xz * eye[2]);
  m[13] = -(yx * eye[0] + yy * eye[1] + yz * eye[2]);
  m[14] = -(zx * eye[0] + zy * eye[1] + zz * eye[2]);
  m[15] = 1;
  return m;
}

function mat4Multiply(a, b) {
  const out = new Float32Array(16);
  for (let c = 0; c < 4; c++) {
    for (let r = 0; r < 4; r++) {
      out[c * 4 + r] =
        a[0 * 4 + r] * b[c * 4 + 0] +
        a[1 * 4 + r] * b[c * 4 + 1] +
        a[2 * 4 + r] * b[c * 4 + 2] +
        a[3 * 4 + r] * b[c * 4 + 3];
    }
  }
  return out;
}

function compileShader(gl, type, src) {
  const s = gl.createShader(type);
  gl.shaderSource(s, src);
  gl.compileShader(s);
  if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) {
    const info = gl.getShaderInfoLog(s);
    gl.deleteShader(s);
    throw new Error('WebGL2 shader compile error: ' + info);
  }
  return s;
}

function createProgram(gl, vsSrc, fsSrc) {
  const p = gl.createProgram();
  const vs = compileShader(gl, gl.VERTEX_SHADER, vsSrc);
  const fs = compileShader(gl, gl.FRAGMENT_SHADER, fsSrc);
  gl.attachShader(p, vs);
  gl.attachShader(p, fs);
  gl.linkProgram(p);
  if (!gl.getProgramParameter(p, gl.LINK_STATUS)) {
    const info = gl.getProgramInfoLog(p);
    throw new Error('WebGL2 program link error: ' + info);
  }
  return p;
}

// Build a low-poly sphere/octahedron hybrid mesh for instanced 3D nodes
function createSphereMesh(latBands = 8, lonBands = 12) {
  const verts = [];
  const norms = [];
  const indices = [];
  for (let lat = 0; lat <= latBands; lat++) {
    const theta = (lat * Math.PI) / latBands;
    const sinT = Math.sin(theta);
    const cosT = Math.cos(theta);
    for (let lon = 0; lon <= lonBands; lon++) {
      const phi = (lon * 2 * Math.PI) / lonBands;
      const x = Math.cos(phi) * sinT;
      const y = cosT;
      const z = Math.sin(phi) * sinT;
      verts.push(x, y, z);
      norms.push(x, y, z);
    }
  }
  for (let lat = 0; lat < latBands; lat++) {
    for (let lon = 0; lon < lonBands; lon++) {
      const first = lat * (lonBands + 1) + lon;
      const second = first + lonBands + 1;
      indices.push(first, second, first + 1);
      indices.push(second, second + 1, first + 1);
    }
  }
  const interleaved = new Float32Array(indices.length * 6);
  for (let i = 0; i < indices.length; i++) {
    const idx = indices[i] * 3;
    interleaved[i * 6 + 0] = verts[idx + 0];
    interleaved[i * 6 + 1] = verts[idx + 1];
    interleaved[i * 6 + 2] = verts[idx + 2];
    interleaved[i * 6 + 3] = norms[idx + 0];
    interleaved[i * 6 + 4] = norms[idx + 1];
    interleaved[i * 6 + 5] = norms[idx + 2];
  }
  return { data: interleaved, vertexCount: indices.length };
}

const BG_VS = `#version 300 es
precision highp float;
const vec2 pos[4] = vec2[4](
  vec2(-1.0, -1.0),
  vec2( 1.0, -1.0),
  vec2(-1.0,  1.0),
  vec2( 1.0,  1.0)
);
out vec2 v_uv;
void main() {
  vec2 p = pos[gl_VertexID];
  v_uv = p * 0.5 + 0.5;
  gl_Position = vec4(p, 0.999, 1.0);
}
`;

const BG_FS = `#version 300 es
precision highp float;
in vec2 v_uv;
uniform float u_time;
uniform vec2 u_res;
uniform vec2 u_camAngles;
out vec4 fragColor;

float hash21(vec2 p) {
  p = fract(p * vec2(234.34, 435.345));
  p += dot(p, p + 34.23);
  return fract(p.x * p.y);
}

void main() {
  vec2 uv = (v_uv - 0.5) * vec2(u_res.x / max(u_res.y, 1.0), 1.0);
  float r = length(uv);

  // Deep argon obsidian space gradient
  vec3 col = mix(vec3(0.032, 0.045, 0.088), vec3(0.010, 0.014, 0.028), smoothstep(0.0, 1.15, r));

  // Subtle rotational nebula glow
  float ang = atan(uv.y, uv.x) + u_camAngles.x * 0.35;
  float wave = sin(ang * 3.0 + r * 5.0 - u_time * 0.15) * 0.5 + 0.5;
  float wave2 = cos(ang * 5.0 - r * 7.0 + u_camAngles.y * 0.5) * 0.5 + 0.5;
  col += vec3(0.025, 0.065, 0.14) * wave * exp(-r * 2.2);
  col += vec3(0.06, 0.025, 0.11) * wave2 * exp(-r * 2.6);

  // Subtle starfield dust
  vec2 grid = floor((uv + u_camAngles * 0.08) * 95.0);
  float h = hash21(grid);
  if (h > 0.992) {
    float twinkle = 0.5 + 0.5 * sin(u_time * 2.5 + h * 100.0);
    col += vec3(0.45, 0.68, 0.98) * (h - 0.992) * 85.0 * twinkle;
  }

  fragColor = vec4(col, 1.0);
}
`;

const NODE_VS = `#version 300 es
precision highp float;
layout(location = 0) in vec3 a_meshPos;
layout(location = 1) in vec3 a_meshNorm;
layout(location = 2) in vec4 a_posRad;     // xyz = world pos, w = radius
layout(location = 3) in vec4 a_colorAlpha; // rgb = color, a = alpha/visibility
layout(location = 4) in vec4 a_meta;       // x = energy, y = bodyType, z = highlightState, w = layerTag

uniform mat4 u_viewProj;
uniform vec3 u_camPos;
uniform float u_time;
uniform float u_globalScale;

out vec3 v_norm;
out vec3 v_worldPos;
out vec4 v_color;
out vec4 v_meta;

void main() {
  float vis = a_colorAlpha.a;
  if (vis <= 0.01 || a_posRad.w <= 0.0001) {
    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    return;
  }

  float energy = a_meta.x;
  float bodyType = a_meta.y;
  float hi = a_meta.z;

  // Dynamic pulse expansion when energized or selected/hovered
  float pulse = 1.0 + energy * 0.65 + (hi >= 1.5 ? 0.38 * (0.6 + 0.4 * sin(u_time * 6.0)) : 0.0);
  // Milestone Citadels (bodyType == 1) have slightly elongated vertical crystal geometry
  vec3 localPos = a_meshPos;
  if (bodyType > 0.5 && bodyType < 1.5) {
    localPos.y *= 1.38;
  } else if (bodyType > 2.5) {
    // Paper / Glossary Monolith
    localPos.x *= 0.85;
    localPos.y *= 1.75;
    localPos.z *= 0.85;
  }

  vec3 worldPos = a_posRad.xyz + localPos * (a_posRad.w * u_globalScale * pulse);
  v_worldPos = worldPos;
  v_norm = a_meshNorm;
  v_color = a_colorAlpha;
  v_meta = a_meta;

  gl_Position = u_viewProj * vec4(worldPos, 1.0);
}
`;

const NODE_FS = `#version 300 es
precision highp float;
in vec3 v_norm;
in vec3 v_worldPos;
in vec4 v_color;
in vec4 v_meta;

uniform vec3 u_camPos;
uniform float u_time;
uniform int uAlphaPass;

out vec4 fragColor;

void main() {
  float vAlpha = v_color.a;
  if (uAlphaPass == 1 && vAlpha < 0.92) discard;
  if (uAlphaPass == 2 && vAlpha >= 0.92) discard;

  vec3 N = normalize(v_norm);
  vec3 V = normalize(u_camPos - v_worldPos);
  vec3 L1 = normalize(vec3(0.55, 0.82, 0.45));
  vec3 L2 = normalize(vec3(-0.65, -0.35, -0.55));

  float diff1 = max(dot(N, L1), 0.0);
  float diff2 = max(dot(N, L2), 0.0) * 0.35;
  float fresnel = pow(1.0 - max(dot(N, V), 0.0), 2.4);

  vec3 base = v_color.rgb;
  float energy = v_meta.x;
  float bodyType = v_meta.y;
  float hi = v_meta.z;

  // Lit PBR-style shading + self-illumination
  vec3 col = base * (0.42 + 0.58 * diff1 + diff2) + base * fresnel * 0.75;

  // Milestone Citadel crystalline rim
  if (bodyType > 0.5 && bodyType < 1.5) {
    col += vec3(0.35, 0.85, 1.0) * fresnel * 0.55;
  }

  // Energy cascade or live emission boost
  if (energy > 0.01) {
    vec3 glowCol = mix(vec3(0.25, 0.95, 1.0), vec3(1.0, 0.82, 0.28), clamp(energy, 0.0, 1.0));
    col = mix(col, glowCol * 1.35, clamp(energy * 0.85, 0.0, 0.95));
  }

  // Hover / Selected / Anchor highlight rim
  if (hi >= 0.9) {
    vec3 hiCol = hi > 3.5
      ? vec3(1.0, 0.38, 0.65) // Active live emission target
      : (hi > 2.5 ? vec3(0.45, 0.92, 1.0) : vec3(1.0, 0.95, 0.65));
    col = mix(col, hiCol * 1.25, 0.45 + 0.45 * fresnel);
  }

  fragColor = vec4(col, v_color.a);
}
`;

const LINE_VS = `#version 300 es
precision highp float;
layout(location = 0) in vec4 a_posT;   // xyz = worldPos, w = t [0..1] along edge
layout(location = 1) in vec4 a_color;  // rgba

uniform mat4 u_viewProj;
out vec4 v_color;
out float v_t;

void main() {
  v_color = a_color;
  v_t = a_posT.w;
  gl_Position = u_viewProj * vec4(a_posT.xyz, 1.0);
}
`;

const LINE_FS = `#version 300 es
precision highp float;
in vec4 v_color;
in float v_t;
uniform float u_time;
out vec4 fragColor;

void main() {
  // Animated directional pulse packet traveling from t=0 to t=1
  float flow = fract(v_t * 2.5 - u_time * 0.85);
  float packet = smoothstep(0.0, 0.18, flow) * (1.0 - smoothstep(0.18, 0.45, flow));
  vec3 col = v_color.rgb + vec3(0.45, 0.85, 1.0) * packet * 0.75;
  float alpha = v_color.a * (0.65 + 0.55 * packet);
  fragColor = vec4(col, clamp(alpha, 0.0, 1.0));
}
`;

export function createArgonGL3D(canvas, physicsKernel) {
  if (!canvas || typeof canvas.getContext !== 'function') {
    return null;
  }
  const gl = canvas.getContext('webgl2', {
    antialias: true,
    alpha: false,
    powerPreference: 'high-performance',
    preserveDrawingBuffer: false
  });
  if (!gl) {
    return null;
  }

  const bgProg = createProgram(gl, BG_VS, BG_FS);
  const nodeProg = createProgram(gl, NODE_VS, NODE_FS);
  const lineProg = createProgram(gl, LINE_VS, LINE_FS);

  // Empty VAO for full-screen background pass
  const bgVao = gl.createVertexArray();

  // Instanced sphere VAO (5x8 tessellation cuts vertex count by 2.4x while preserving smooth shading)
  const sphereMesh = createSphereMesh(5, 8);
  const nodeVao = gl.createVertexArray();
  gl.bindVertexArray(nodeVao);

  const meshVbo = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, meshVbo);
  gl.bufferData(gl.ARRAY_BUFFER, sphereMesh.data, gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 24, 0);
  gl.enableVertexAttribArray(1);
  gl.vertexAttribPointer(1, 3, gl.FLOAT, false, 24, 12);

  // Per-instance buffer: 12 floats per body (posRad:4, colorAlpha:4, meta:4)
  const instanceData = new Float32Array(MAX_BODIES * 12);
  const instanceVbo = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, instanceVbo);
  gl.bufferData(gl.ARRAY_BUFFER, instanceData.byteLength, gl.DYNAMIC_DRAW);

  const BYTES_PER_INST = 12 * 4;
  gl.enableVertexAttribArray(2);
  gl.vertexAttribPointer(2, 4, gl.FLOAT, false, BYTES_PER_INST, 0);
  gl.vertexAttribDivisor(2, 1);

  gl.enableVertexAttribArray(3);
  gl.vertexAttribPointer(3, 4, gl.FLOAT, false, BYTES_PER_INST, 16);
  gl.vertexAttribDivisor(3, 1);

  gl.enableVertexAttribArray(4);
  gl.vertexAttribPointer(4, 4, gl.FLOAT, false, BYTES_PER_INST, 32);
  gl.vertexAttribDivisor(4, 1);

  // Line VAO for 3D dependency filaments, orbital rings, and live activity beams
  const lineVao = gl.createVertexArray();
  gl.bindVertexArray(lineVao);
  const lineVbo = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, lineVbo);
  const MAX_LINE_VERTS = 180000;
  const lineData = new Float32Array(MAX_LINE_VERTS * 8); // posT(4) + color(4)
  gl.bufferData(gl.ARRAY_BUFFER, lineData.byteLength, gl.DYNAMIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, 0);
  gl.enableVertexAttribArray(1);
  gl.vertexAttribPointer(1, 4, gl.FLOAT, false, 32, 16);

  gl.bindVertexArray(null);

  // Uniform locations
  const bgUniforms = {
    time: gl.getUniformLocation(bgProg, 'u_time'),
    res: gl.getUniformLocation(bgProg, 'u_res'),
    camAngles: gl.getUniformLocation(bgProg, 'u_camAngles')
  };
  const nodeUniforms = {
    viewProj: gl.getUniformLocation(nodeProg, 'u_viewProj'),
    camPos: gl.getUniformLocation(nodeProg, 'u_camPos'),
    time: gl.getUniformLocation(nodeProg, 'u_time'),
    globalScale: gl.getUniformLocation(nodeProg, 'u_globalScale'),
    alphaPass: gl.getUniformLocation(nodeProg, 'uAlphaPass')
  };
  const lineUniforms = {
    viewProj: gl.getUniformLocation(lineProg, 'u_viewProj'),
    time: gl.getUniformLocation(lineProg, 'u_time')
  };

  // Camera state with smooth spring interpolation
  const camera = {
    yaw: 0.45,
    pitch: 0.42,
    distance: 2.55,
    targetX: 0,
    targetY: 0.04,
    targetZ: 0,
    goalYaw: 0.45,
    goalPitch: 0.42,
    goalDistance: 2.55,
    goalTargetX: 0,
    goalTargetY: 0.04,
    goalTargetZ: 0,
    ndcShiftX: 0,
    ndcShiftY: 0,
    goalNdcShiftX: 0,
    goalNdcShiftY: 0,
    autoOrbit: true,
    autoOrbitSpeed: 0.055,
    fov: (48 * Math.PI) / 180,
    near: 0.02,
    far: 35.0,
    eye: [0, 1, 2.5],
    viewMat: mat4Identity(),
    projMat: mat4Identity(),
    viewProjMat: mat4Identity(),
    globalScale: 1.0
  };

  // Persistent node color & meta arrays (updated when lens/filter/selection changes)
  const colorR = new Float32Array(MAX_BODIES);
  const colorG = new Float32Array(MAX_BODIES);
  const colorB = new Float32Array(MAX_BODIES);
  const bodyTypeArr = new Float32Array(MAX_BODIES);
  const highlightArr = new Float32Array(MAX_BODIES);
  const layerTagArr = new Float32Array(MAX_BODIES);

  let bodyCount = 0;
  let instancesDirty = true;
  let uploadCount = 0;
  let lastUploadedBytes = 0;
  let staticLineVertCount = 0; // Orbital rings + backbone edges
  let dynamicLineVertCount = 0; // Active selection / cascade / paper / live emission beams

  function markInstancesDirty() {
    instancesDirty = true;
  }

  function packInstances(n) {
    const { posX, posY, posZ, radius, energy, visible } = physicsKernel.views;
    let maxEnergy = 0;
    for (let i = 0; i < n; i++) {
      const b = i * 12;
      const e = energy[i];
      if (e > maxEnergy) maxEnergy = e;
      instanceData[b + 0] = posX[i];
      instanceData[b + 1] = posY[i];
      instanceData[b + 2] = posZ[i];
      instanceData[b + 3] = radius[i];
      instanceData[b + 4] = colorR[i];
      instanceData[b + 5] = colorG[i];
      instanceData[b + 6] = colorB[i];
      instanceData[b + 7] = visible[i];
      instanceData[b + 8] = e;
      instanceData[b + 9] = bodyTypeArr[i];
      instanceData[b + 10] = highlightArr[i];
      instanceData[b + 11] = layerTagArr[i];
    }
    const sub = instanceData.subarray(0, n * 12);
    gl.bindBuffer(gl.ARRAY_BUFFER, instanceVbo);
    gl.bufferSubData(gl.ARRAY_BUFFER, 0, sub);
    uploadCount++;
    lastUploadedBytes = sub.byteLength;
    // Stay dirty while an energy pulse is actively decaying; otherwise go idle (0 bytes/sec).
    instancesDirty = maxEnergy > 0.0005;
  }

  function pushLineSegment(offsetVerts, x0, y0, z0, x1, y1, z1, r, g, b, a, t0 = 0, t1 = 1) {
    if (offsetVerts + 2 > MAX_LINE_VERTS) return offsetVerts;
    let base = offsetVerts * 8;
    lineData[base + 0] = x0;
    lineData[base + 1] = y0;
    lineData[base + 2] = z0;
    lineData[base + 3] = t0;
    lineData[base + 4] = r;
    lineData[base + 5] = g;
    lineData[base + 6] = b;
    lineData[base + 7] = a;

    base += 8;
    lineData[base + 0] = x1;
    lineData[base + 1] = y1;
    lineData[base + 2] = z1;
    lineData[base + 3] = t1;
    lineData[base + 4] = r;
    lineData[base + 5] = g;
    lineData[base + 6] = b;
    lineData[base + 7] = a;
    return offsetVerts + 2;
  }

  function pushCurvedArc(offsetVerts, x0, y0, z0, x1, y1, z1, arcLift, r, g, b, a, segments = 8) {
    const mx = (x0 + x1) * 0.5;
    const my = (y0 + y1) * 0.5 + arcLift;
    const mz = (z0 + z1) * 0.5;
    let px = x0, py = y0, pz = z0;
    let v = offsetVerts;
    for (let s = 1; s <= segments; s++) {
      const t = s / segments;
      const it = 1 - t;
      const nx = it * it * x0 + 2 * it * t * mx + t * t * x1;
      const ny = it * it * y0 + 2 * it * t * my + t * t * y1;
      const nz = it * it * z0 + 2 * it * t * mz + t * t * z1;
      v = pushLineSegment(v, px, py, pz, nx, ny, nz, r, g, b, a, (s - 1) / segments, t);
      px = nx; py = ny; pz = nz;
    }
    return v;
  }

  function rebuildStaticLines(rings, backboneEdges) {
    let v = 0;
    // 1. Orbital horizon & stratigraphic reference rings
    const ringRadii = rings || [0.24, 0.52, 0.78, 1.04];
    for (let ri = 0; ri < ringRadii.length; ri++) {
      const rad = ringRadii[ri];
      const segs = 72;
      const y = ri === 0 ? -0.05 : (ri === 3 ? 0.12 : 0.0);
      for (let s = 0; s < segs; s++) {
        const a0 = (s / segs) * Math.PI * 2;
        const a1 = ((s + 1) / segs) * Math.PI * 2;
        v = pushLineSegment(
          v,
          Math.cos(a0) * rad, y, Math.sin(a0) * rad,
          Math.cos(a1) * rad, y, Math.sin(a1) * rad,
          0.22, 0.42, 0.68, 0.18,
          s / segs, (s + 1) / segs
        );
      }
    }

    // 2. Milestone Dependency Graph & Module Backbone Edges
    if (backboneEdges && backboneEdges.length) {
      const { targetX, targetY, targetZ } = physicsKernel.views;
      for (let i = 0; i < backboneEdges.length; i++) {
        const e = backboneEdges[i];
        const u = e.u, w = e.v;
        if (u < 0 || w < 0 || u >= bodyCount || w >= bodyCount) continue;
        v = pushCurvedArc(
          v,
          targetX[u], targetY[u], targetZ[u],
          targetX[w], targetY[w], targetZ[w],
          e.lift || 0.06,
          e.r || 0.25, e.g || 0.58, e.b || 0.88, e.a || 0.24,
          4
        );
      }
    }
    staticLineVertCount = v;
    dynamicLineVertCount = 0;
    gl.bindBuffer(gl.ARRAY_BUFFER, lineVbo);
    gl.bufferSubData(gl.ARRAY_BUFFER, 0, lineData.subarray(0, staticLineVertCount * 8));
  }

  function setDynamicFilaments(filaments, shockwaves) {
    let v = staticLineVertCount;
    const { posX, posY, posZ } = physicsKernel.views;

    if (filaments && filaments.length) {
      for (let i = 0; i < filaments.length; i++) {
        const f = filaments[i];
        const x0 = f.u !== undefined ? posX[f.u] : f.x0;
        const y0 = f.u !== undefined ? posY[f.u] : f.y0;
        const z0 = f.u !== undefined ? posZ[f.u] : f.z0;
        const x1 = f.v !== undefined ? posX[f.v] : f.x1;
        const y1 = f.v !== undefined ? posY[f.v] : f.y1;
        const z1 = f.v !== undefined ? posZ[f.v] : f.z1;
        v = pushCurvedArc(
          v, x0, y0, z0, x1, y1, z1,
          f.lift !== undefined ? f.lift : 0.12,
          f.r, f.g, f.b, f.a,
          f.segments || 8
        );
      }
    }

    // 3D Live Emission Shockwave Rings & Vertical Telemetry Columns
    if (shockwaves && shockwaves.length) {
      for (let i = 0; i < shockwaves.length; i++) {
        const sw = shockwaves[i];
        const cx = sw.idx !== undefined ? posX[sw.idx] : sw.x;
        const cy = sw.idx !== undefined ? posY[sw.idx] : sw.y;
        const cz = sw.idx !== undefined ? posZ[sw.idx] : sw.z;
        const rad = sw.radius || 0.12;
        const segs = 36;
        for (let s = 0; s < segs; s++) {
          const a0 = (s / segs) * Math.PI * 2;
          const a1 = ((s + 1) / segs) * Math.PI * 2;
          v = pushLineSegment(
            v,
            cx + Math.cos(a0) * rad, cy, cz + Math.sin(a0) * rad,
            cx + Math.cos(a1) * rad, cy, cz + Math.sin(a1) * rad,
            sw.r, sw.g, sw.b, sw.a,
            s / segs, (s + 1) / segs
          );
        }
        // Vertical telemetry beam
        v = pushLineSegment(
          v,
          cx, cy - 0.12, cz,
          cx, cy + 0.55, cz,
          sw.r, sw.g, sw.b, sw.a * 0.85,
          0, 1
        );
      }
    }

    dynamicLineVertCount = v - staticLineVertCount;
    gl.bindBuffer(gl.ARRAY_BUFFER, lineVbo);
    gl.bufferSubData(
      gl.ARRAY_BUFFER,
      staticLineVertCount * 8 * 4,
      lineData.subarray(staticLineVertCount * 8, v * 8)
    );
  }

  function updateCamera(dt) {
    if (camera.autoOrbit) {
      camera.goalYaw += camera.autoOrbitSpeed * dt;
    }
    const lerp = Math.min(1.0, dt * 8.5);
    camera.yaw += (camera.goalYaw - camera.yaw) * lerp;
    camera.pitch += (camera.goalPitch - camera.pitch) * lerp;
    camera.distance += (camera.goalDistance - camera.distance) * lerp;
    camera.targetX += (camera.goalTargetX - camera.targetX) * lerp;
    camera.targetY += (camera.goalTargetY - camera.targetY) * lerp;
    camera.targetZ += (camera.goalTargetZ - camera.targetZ) * lerp;
    camera.ndcShiftX += (camera.goalNdcShiftX - camera.ndcShiftX) * lerp;
    camera.ndcShiftY += (camera.goalNdcShiftY - camera.ndcShiftY) * lerp;

    const cp = Math.cos(camera.pitch);
    const sp = Math.sin(camera.pitch);
    const cy = Math.cos(camera.yaw);
    const sy = Math.sin(camera.yaw);

    camera.eye[0] = camera.targetX + camera.distance * cp * sy;
    camera.eye[1] = camera.targetY + camera.distance * sp;
    camera.eye[2] = camera.targetZ + camera.distance * cp * cy;

    const aspect = Math.max(window.innerWidth || canvas.width, 1) / Math.max(window.innerHeight || canvas.height, 1);
    camera.projMat = mat4Perspective(camera.fov, aspect, camera.near, camera.far, camera.ndcShiftX, camera.ndcShiftY);
    camera.viewMat = mat4LookAt(camera.eye, [camera.targetX, camera.targetY, camera.targetZ], [0, 1, 0]);
    camera.viewProjMat = mat4Multiply(camera.projMat, camera.viewMat);
  }

  function projectToScreen(x, y, z) {
    const m = camera.viewProjMat;
    const cx = m[0] * x + m[4] * y + m[8] * z + m[12];
    const cy = m[1] * x + m[5] * y + m[9] * z + m[13];
    const cz = m[2] * x + m[6] * y + m[10] * z + m[14];
    const cw = m[3] * x + m[7] * y + m[11] * z + m[15];
    if (cw <= 0.05) return null;
    const ndcX = cx / cw;
    const ndcY = cy / cw;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const w = window.innerWidth || (canvas.width / dpr);
    const h = window.innerHeight || (canvas.height / dpr);
    return {
      x: (ndcX * 0.5 + 0.5) * w,
      y: (1.0 - (ndcY * 0.5 + 0.5)) * h,
      depth: cz / cw,
      w: cw
    };
  }

  function screenToRay(clientX, clientY) {
    const rect = canvas.getBoundingClientRect();
    const nx = (((clientX - rect.left) / Math.max(rect.width, 1)) * 2 - 1) - (camera.ndcShiftX || 0);
    const ny = (1 - ((clientY - rect.top) / Math.max(rect.height, 1)) * 2) - (camera.ndcShiftY || 0);

    const aspect = Math.max(rect.width, 1) / Math.max(rect.height, 1);
    const tanHalfFov = Math.tan(camera.fov * 0.5);

    // Camera basis vectors from viewMat
    const vm = camera.viewMat;
    const right = [vm[0], vm[4], vm[8]];
    const up = [vm[1], vm[5], vm[9]];
    const fwd = [-vm[2], -vm[6], -vm[10]];

    let dx = fwd[0] + right[0] * nx * aspect * tanHalfFov + up[0] * ny * tanHalfFov;
    let dy = fwd[1] + right[1] * nx * aspect * tanHalfFov + up[1] * ny * tanHalfFov;
    let dz = fwd[2] + right[2] * nx * aspect * tanHalfFov + up[2] * ny * tanHalfFov;
    const len = Math.hypot(dx, dy, dz) || 1;
    return {
      ox: camera.eye[0],
      oy: camera.eye[1],
      oz: camera.eye[2],
      dx: dx / len,
      dy: dy / len,
      dz: dz / len
    };
  }

  function renderFrame(timeSec, dt) {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const targetW = Math.max(1, Math.floor((window.innerWidth || 1280) * dpr));
    const targetH = Math.max(1, Math.floor((window.innerHeight || 800) * dpr));
    if (canvas.width !== targetW || canvas.height !== targetH) {
      canvas.width = targetW;
      canvas.height = targetH;
    }
    updateCamera(dt);
    const n = bodyCount;

    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.clearColor(0.01, 0.014, 0.028, 1.0);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);

    // Pass 1: Deep-field background
    gl.disable(gl.DEPTH_TEST);
    gl.disable(gl.BLEND);
    gl.useProgram(bgProg);
    gl.uniform1f(bgUniforms.time, timeSec);
    gl.uniform2f(bgUniforms.res, canvas.width, canvas.height);
    gl.uniform2f(bgUniforms.camAngles, camera.yaw, camera.pitch);
    gl.bindVertexArray(bgVao);
    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);

    // Pass 2: 3D Lines / Filaments / Beams (additive blend)
    const totalLineVerts = staticLineVertCount + dynamicLineVertCount;
    if (totalLineVerts > 0) {
      gl.enable(gl.DEPTH_TEST);
      gl.depthMask(false);
      gl.enable(gl.BLEND);
      gl.blendFunc(gl.SRC_ALPHA, gl.ONE);
      gl.useProgram(lineProg);
      gl.uniformMatrix4fv(lineUniforms.viewProj, false, camera.viewProjMat);
      gl.uniform1f(lineUniforms.time, timeSec);
      gl.bindVertexArray(lineVao);
      gl.drawArrays(gl.LINES, 0, totalLineVerts);
      gl.depthMask(true);
    }

    // Pass 3: Instanced 3D Spheres, Milestone Citadels & Bedrock Stars
    if (n > 0) {
      gl.enable(gl.DEPTH_TEST);
      gl.enable(gl.BLEND);
      gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);
      gl.useProgram(nodeProg);
      gl.uniformMatrix4fv(nodeUniforms.viewProj, false, camera.viewProjMat);
      gl.uniform3f(nodeUniforms.camPos, camera.eye[0], camera.eye[1], camera.eye[2]);
      gl.uniform1f(nodeUniforms.time, timeSec);
      gl.uniform1f(nodeUniforms.globalScale, camera.globalScale);

      gl.bindVertexArray(nodeVao);
      if (instancesDirty) {
        packInstances(n);
      }
      // Pass 3a: Opaque spheres (vAlpha >= 0.92) write depth normally
      gl.depthMask(true);
      gl.uniform1i(nodeUniforms.alphaPass, 1);
      gl.drawArraysInstanced(gl.TRIANGLES, 0, sphereMesh.vertexCount, n);

      // Pass 3b: Translucent / dimmed spheres (vAlpha < 0.92) test depth without punching holes
      gl.depthMask(false);
      gl.uniform1i(nodeUniforms.alphaPass, 2);
      gl.drawArraysInstanced(gl.TRIANGLES, 0, sphereMesh.vertexCount, n);
      gl.depthMask(true);
    }

    gl.bindVertexArray(null);
  }

  return {
    gl,
    camera,
    colorR,
    colorG,
    colorB,
    bodyTypeArr,
    highlightArr,
    layerTagArr,
    markInstancesDirty,
    isInstancesDirty() {
      return instancesDirty;
    },
    getUploadStats() {
      return { uploadCount, lastUploadedBytes, instancesDirty };
    },
    setBodyCount(n) {
      bodyCount = Math.min(n | 0, MAX_BODIES);
      instancesDirty = true;
    },
    getBodyCount() {
      return bodyCount;
    },
    setViewportCenterOffset(shiftX = 0, shiftY = 0, snap = false) {
      camera.goalNdcShiftX = Math.max(-0.55, Math.min(0.55, shiftX));
      camera.goalNdcShiftY = Math.max(-0.45, Math.min(0.45, shiftY));
      if (snap) {
        camera.ndcShiftX = camera.goalNdcShiftX;
        camera.ndcShiftY = camera.goalNdcShiftY;
        updateCamera(0);
      }
    },
    rebuildStaticLines,
    setDynamicFilaments,
    projectToScreen,
    screenToRay,
    renderFrame,
    flyTo(x, y, z, dist = 0.85) {
      camera.autoOrbit = false;
      camera.goalTargetX = x;
      camera.goalTargetY = y;
      camera.goalTargetZ = z;
      camera.goalDistance = dist;
    },
    resetView() {
      camera.goalTargetX = 0;
      camera.goalTargetY = 0.04;
      camera.goalTargetZ = 0;
      camera.goalDistance = 2.55;
      camera.goalPitch = 0.42;
      camera.autoOrbit = true;
    }
  };
}

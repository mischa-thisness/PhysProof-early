// Proof Atlas — instanced point sprites: one TRIANGLE_STRIP quad per node from
// gl_InstanceID, all per-node data fetched from the node textures.
//
// VS: p = mix(sun, strata, smoothstep(u_t)); alive = birth <= u_session (bedrock
// birth 0 always alive); statusAt = (has sorry record ∧ proved > u_session)
// ? SORRY_OPEN : status; radius from the fan-in law
// r = clamp(1 + 0.9·log2(1+fanIn), 1, 9) wu → screen px clamped [1.5, 28].
// FS: procedural SDF glyphs — disc, hollow ring (SORRY_PERMANENT), square
// (DEF/STRUCTURE/OPAQUE), diamond (INSTANCE), 4-ray star (AXIOM), 6-ray star
// (BEDROCK_STAR), crossed circle (VACUOUS), dashed ring (SORRY_TAINTED), disc +
// outer ring (AXIOM_DISCHARGED), notch (CONDITIONAL_FORM), ember (SORRY_OPEN);
// gaussian glow skirt (~3× radius); colour from the 96-entry LUT; mask →
// brightness + travelling pulse; premultiplied output for ONE, ONE_MINUS_SRC_ALPHA.
// Pick mode: id+1 in RGB, no glow, +3 px slop.
//
// TWO CHANNELS. The glyph fill answers "how honestly was this earned"; a thin
// ring drawn around it answers the orthogonal question "is the record of it
// complete and well-formed" — leanblueprint's border/fill idiom, in our
// vocabulary. Channel per node (v_chan): 0 none (definitions), 1 faint
// (censused and well-formed), 2 dashed (UNCENSUSED — not matched to the axiom
// census), 3 broken/3-gap (CONDITIONAL_FORM or VACUOUS — the statement itself
// is malformed), 4 heavy pale (bedrock). ~1.2 px screen-space, DPR-aware, faded
// out below a ~3 px glyph radius where a ring would only be noise.
//
// THIRD CHANNEL (s888) — how the statement touches the world. u_aux2 carries the
// empirical layer (role, klass|bits, band position, honesty bits); a plain disc
// or square gets an interior MARK cut out of its fill: reticle (a cited datum
// record), band-dot with the bead inside the slit (a prediction proved inside
// its declared band, bead at the datum's true position), bead beyond a short
// slit (a claim proved OUTSIDE a band), two slits (a `_matches_derived` lock).
// Every honesty special glyph outranks a mark; marks fade in above ~5-6 px.
// Mirrored by markForNode() in ui/legend.js. Isolate mode 4 = by mark group.
//
// EMPIRICAL LENS (u_lens == 5): colour is accuracy and verdict — one sea-green
// hue on the discrimination class of the statement's scored claim (bright =
// the test could have failed, dim = decades of room, grey-green = could not
// have failed by construction), the datum cyan on measurements, the bright
// green on derived locks; verdicts ride ONLY beside a mark (purple = proved
// outside a band, red = the project's own miss with a proved negation, grey =
// a rejected mutant). Roles that only mention a datum keep the base hue at
// 0.75; everything without a role dims like the frontier lens. A record built
// from several measurements reads as a triangle (glyph 13) under this lens.
//
// FRONTIER LENS (u_lens == 4): aux.a carries the precomputed "every
// prerequisite is already proved" flag; frontier nodes take u_lut[28], the rest
// go dim. u_stage (0 galaxy / 1 blueprint) trims the glow so the blueprint
// stage reads as linework rather than light.
import { createProgram, GLSL_HEADER, GLSL_TEXEL } from './program.js';
import { STATUS } from '../data/format.js';

export const POINT_VS = GLSL_HEADER + GLSL_TEXEL + `
uniform sampler2D u_pos; uniform usampler2D u_attr; uniform usampler2D u_aux; uniform sampler2D u_mask;
uniform usampler2D u_aux2;   // empirical layer: (role, klass|bits, band position, honesty bits)
uniform mat3 u_mat; uniform vec2 u_viewport; uniform float u_scale;
uniform float u_t; uniform float u_session;
uniform int u_hasSel; uniform int u_sel; uniform int u_hover;
uniform float u_time; uniform float u_pulseT0; uniform int u_pulseOn; uniform float u_selDepth; uniform float u_motion;
uniform float u_pulseDir;   // +1 inward (ancestry), -1 outward (the evidence flood from a cited datum)
uniform float u_sizeMul; uniform float u_alphaMul; uniform float u_glowMul;
uniform int u_lens; uniform vec3 u_lut[96];
uniform float u_sessionMin; uniform float u_sessionMax;
uniform int u_pickMode; uniform int u_nDecl; uniform int u_isolate; uniform int u_isolateKind;
uniform int u_stage; uniform float u_ringPx; uniform int u_ghost;
out vec2 v_p;            // px offset from centre (css px)
flat out float v_r;      // core radius px
flat out float v_q;      // quad half-size px
flat out int v_glyph;
flat out vec4 v_col;     // premultiplied-ready rgb + alpha
flat out float v_glow;
flat out int v_id;
flat out float v_ring;   // 0 none, 1 hover, 2 selected
flat out float v_ember;  // ember pulse phase strength
flat out float v_chan;   // census channel: 0 none, 1 faint, 2 dashed, 3 broken, 4 bedrock
flat out vec3 v_chanCol; // that channel's colour
flat out float v_chanA;  // channel alpha (fades out on tiny glyphs)
flat out float v_ghost;  // 1 = not yet born at u_session: hidden-line outline
flat out int v_mark;     // third channel: 0 none, 1 reticle, 2 band-dot in, 3 band-dot out, 4 lock
flat out float v_markX;  // bead x in units of r (band-dot forms)
flat out float v_markA;  // mark alpha: fades in above ~5-6 px, 0 in pick mode / on ghosts

void main() {
  int i = gl_InstanceID;
  ivec2 t = nodeTexel(i);
  vec4 pos4 = texelFetch(u_pos, t, 0);
  uvec4 a = texelFetch(u_attr, t, 0);
  uvec4 x = texelFetch(u_aux, t, 0);
  uvec4 e = texelFetch(u_aux2, t, 0);
  float m = texelFetch(u_mask, t, 0).r;
  int kind = int(a.r & 255u); int status = int(a.r >> 8u);
  int region = int(a.g & 255u); int trust = int(a.g >> 8u);
  float birth = float(a.b); float proved = float(a.a);
  float fanLog = float(x.r) / 16.0; int depth = int(x.g); int flags = int(x.b);
  // empirical layer (all zero / pos 255 when the bin carries no EMP* sections)
  int empRole = int(e.r); int empQ = int(e.g); int empPos = int(e.b); int empX = int(e.a);
  bool bedrock = i >= u_nDecl;
  bool born = bedrock || birth <= u_session;
  int statusAt = status;
  if ((flags & 32) != 0 && proved > 0.0 && proved > u_session) statusAt = 1;
  // isolate (legend click): 0 none, 1 by status, 2 by kind, 3 by region
  bool isolatedOut = false;
  if (u_isolate == 1 && statusAt != u_isolateKind && !(u_isolateKind == 7 && statusAt == 7)) isolatedOut = true;
  if (u_isolate == 2 && kind != u_isolateKind) isolatedOut = true;
  if (u_isolate == 3 && region != u_isolateKind) isolatedOut = true;
  // 4 = by how it touches the world: 1 cited datum, 2 prediction in band, 3 proved outside, 4 derived lock
  if (u_isolate == 4) { int mg = (empRole == 1) ? 1 : (empRole == 3) ? 2 : (empRole == 4 || empRole == 5 || empRole == 11) ? 3 : (empRole == 7) ? 4 : 0; if (mg != u_isolateKind) isolatedOut = true; }
  // Time-lapse: a statement that does not exist yet at u_session used to be
  // absent. Absence reads as "there is nothing here"; the drawing convention
  // for a feature that exists but is not in this view is a HIDDEN LINE — so
  // draw it as a faint dashed outline instead of dropping it.
  float ghost = 0.0;
  if (!born) { if (u_ghost == 1 && u_pickMode == 0 && !isolatedOut) ghost = 1.0; }
  bool alive = (born || ghost > 0.5) && !isolatedOut;
  if (!alive) { gl_Position = vec4(4.0, 4.0, 4.0, 1.0); v_p = vec2(0.0); v_r = 0.0; v_q = 0.0; v_glyph = 0; v_col = vec4(0.0); v_glow = 0.0; v_id = -1; v_ring = 0.0; v_ember = 0.0; v_chan = 0.0; v_chanCol = vec3(0.0); v_chanA = 0.0; v_ghost = 0.0; v_mark = 0; v_markX = 0.0; v_markA = 0.0; return; }

  vec2 p = mix(pos4.xy, pos4.zw, smoothstep(0.0, 1.0, u_t));
  float rwu = clamp(1.0 + 0.9 * fanLog, 1.0, 9.0);
  float rpx = clamp(rwu * u_scale, 1.5, 28.0);
  if (bedrock) rpx = clamp((1.5 + 0.35 * fanLog) * max(1.0, sqrt(u_scale)), 1.5, 14.0);
  // shapes need ~3px to resolve; floor only under the Kind lens where the
  // shape IS the message (costs a little clutter, buys legibility)
  if (u_lens == 1 && !bedrock) rpx = max(rpx, 3.0);
  if (u_lens == 5 && !bedrock && empRole != 0 && empRole != 2 && empRole != 12) rpx = max(rpx, 3.0);
  rpx *= u_sizeMul;

  // glyph — MIRRORED by shapeForNode() in ui/legend.js (the JS single
  // source the legend/inspect/tooltip read); change BOTH or the key lies
  int g = 0;
  if (statusAt == 2) g = 1;
  else if (statusAt == 10 || statusAt == 11 || statusAt == 13) g = 2;
  else if (statusAt == 12) g = 3;
  else if (statusAt == 0) g = 4;
  else if (statusAt == 15) g = 5;
  else if (statusAt == 4) g = 6;
  else if (statusAt == 3) g = 7;
  else if (statusAt == 5) g = 8;
  else if (statusAt == 16) g = 9;
  else if (statusAt == 1) g = 10;
  else if (statusAt == 6) g = 11;
  if (kind == 2 || kind == 3 || kind == 4 || kind == 5 || kind == 8 || kind == 9) { if (g == 0) g = 2; }
  if (kind == 6 && g == 0) g = 3;
  // Kind lens: shape and colour BOTH say kind (double encoding, readable
  // without colour). Other lenses keep the status-first shapes above.
  if (u_lens == 1 && !bedrock) {
    if (kind == 2 || kind == 3) g = 2;
    else if (kind == 4 || kind == 5) g = 3;
    else if (kind == 6) g = 12;
    else if (kind == 7) g = 4;
    else if (kind == 8) g = 5;
    else if (kind == 9) g = 11;
    else g = 0;
  }
  // Empirical lens: a record built from several cited measurements reads as a triangle
  if (u_lens == 5 && !bedrock && empRole == 8 && (g == 0 || g == 2)) g = 13;
  // definitions / instances are the scaffolding, not the honesty story: a touch quieter than theorems
  float defDim = (g == 2 || g == 3) ? 0.78 : 1.0;

  // ---- third channel: how the statement touches the world — MIRRORED by
  // markForNode() in ui/legend.js; change BOTH or the key lies. Marks live
  // inside a plain disc or square only: every honesty special glyph wins.
  int mark = 0; float markX = 0.0;
  if (empRole > 0 && !bedrock && (g == 0 || g == 2)) {
    if (empRole == 1) mark = 1;
    else if (empRole == 7) mark = 4;
    else if (empRole == 3) mark = 2;
    else if (empRole == 4 || empRole == 5 || empRole == 11) mark = 3;
    if (mark == 2) {
      // the bead at the datum's true position along the declared band (EMPP 1..253), held off the ends
      float tpos = (empPos >= 1 && empPos <= 253) ? clamp((float(empPos) - 1.0) / 252.0, 0.12, 0.88) : 0.5;
      markX = (tpos * 2.0 - 1.0) * 0.60;
    } else if (mark == 3) {
      // the bead beyond the binding end: below the band's low end (EMPP 0) sits left, above it right
      markX = (empPos == 0) ? -0.85 : 0.85;
    }
  }

  // colour by lens
  vec3 col;
  if (u_lens == 0) {
    int idx = statusAt;
    if (statusAt == 7) idx = 20 + ((trust >= 1 && trust <= 4) ? trust : 0);
    col = u_lut[idx];
  } else if (u_lens == 1) {
    col = u_lut[32 + min(kind, 12)];
  } else if (u_lens == 2) {
    col = bedrock ? u_lut[15] : u_lut[48 + min(region, 12)];
  } else if (u_lens == 4) {
    // frontier: cyan where every prerequisite is already proved, dim elsewhere
    col = (x.a > 0u && !bedrock) ? u_lut[28] : u_lut[63];
  } else if (u_lens == 5) {
    // empirical: accuracy and verdict (see the header). LUT: 65 datum, 66 lock, 67 own miss,
    // 68 outside, 69 mutant, 70 base hue, 72..75 the discrimination ramp, 63 dim
    int klass = empQ & 15;
    bool byConstruction = (klass == 4 || klass == 5 || klass == 6) || ((empX & 32) != 0);
    if (bedrock) col = u_lut[15];
    else if (empRole == 0 || empRole == 2 || empRole == 12) col = u_lut[63];
    else if (empRole == 1) col = u_lut[65];
    else if (empRole == 7) col = u_lut[66];
    else if (empRole == 11) col = u_lut[69];
    else if ((empQ & 64) != 0) col = u_lut[67];
    // outside = data/verdict.js 'outside' past the own miss above: no MUTANT, then a falsifier (4)
    // or negation (5) role whatever CONTAINED says, else NEGATED only without CONTAINED
    else if ((empQ & 128) == 0 && (empRole == 4 || empRole == 5 || ((empQ & 32) != 0 && (empQ & 16) == 0))) col = u_lut[68];
    else if (empRole == 3 || empRole == 6) col = byConstruction ? u_lut[75] : (klass == 1) ? u_lut[72] : (klass == 2) ? u_lut[73] : (klass == 3) ? u_lut[74] : u_lut[75];
    else col = u_lut[70];
  } else {
    float u = clamp((birth - u_sessionMin) / max(1.0, u_sessionMax - u_sessionMin), 0.0, 1.0);
    col = bedrock ? u_lut[15] : mix(u_lut[61], u_lut[62], u);
  }
  if (bedrock && !(u_hover == i)) col = u_lut[15];
  if (bedrock && u_hover == i) col = u_lut[18];

  float alpha = u_alphaMul * defDim;
  float glow = u_glowMul * defDim;
  if (u_stage == 1) glow *= 0.45;   // blueprint: linework, not light
  if (ghost > 0.5) { alpha = 0.15; glow = 0.0; }
  if (u_lens == 4 && !(x.a > 0u)) { alpha *= 0.30; glow *= 0.15; }
  if (u_lens == 5 && !bedrock) {
    // the empirical lens dims what carries no role (as the frontier lens does) and quiets "mentions a datum"
    if (empRole == 0 || empRole == 2 || empRole == 12) { alpha *= 0.30; glow *= 0.15; }
    else if (empRole == 9) alpha *= 0.75;
  }
  float ring = 0.0;
  if (u_hasSel == 1) {
    if (m <= 0.0) { col = mix(col, u_lut[63], 0.7); alpha *= 0.32; glow *= 0.25; }
    else {
      col *= 1.0 + 0.55 * m;
      alpha = min(1.0, alpha * 1.25);
      glow *= 1.6;
      if (u_pulseOn == 1) {
        float dt = u_time - u_pulseT0;
        float d = bedrock ? -1.0 : float(depth);
        // one wavefront per depth level, travelling inward from the selection — or outward,
        // through everything that leans on a cited datum (the evidence flood: ambient, a flood
        // rather than a resolve, in the flood colour)
        float front = u_selDepth - u_pulseDir * dt * 9.0;
        float w = exp(-pow((d - front) * 0.9, 2.0));
        float cone = clamp(dt * 4.0, 0.0, 1.0);
        if (u_motion < 0.5) { w = 0.0; cone = 1.0; }
        col = mix(col, (u_pulseDir < 0.0) ? u_lut[64] : u_lut[19], 0.75 * w) * (1.0 + 1.5 * w) * cone + col * (1.0 - cone) * 0.5;
        glow *= 1.0 + 3.0 * w;
        rpx *= 1.0 + 0.5 * w;
      }
    }
  }
  // a selected leaf must show its mark: the floor rises to 6.5 px when it carries one
  if (i == u_sel) { ring = 2.0; rpx = max(rpx, (mark > 0) ? 6.5 : 4.0); }
  else if (i == u_hover) { ring = 1.0; rpx = max(rpx, 3.0); }
  float markA = (mark > 0 && ghost < 0.5 && u_pickMode == 0) ? ((mark == 4) ? smoothstep(6.0, 7.0, rpx) : smoothstep(5.0, 6.0, rpx)) : 0.0;

  float ember = 0.0;
  if (statusAt == 1) {
    ember = (u_motion > 0.5) ? 0.5 + 0.5 * sin(u_time * 5.0 + float(i) * 0.37) : 0.5;
    glow *= 1.5 + ember;
  }

  // ---- second channel: census / statement health, as a ring around the glyph
  float chan = 0.0;
  if (bedrock) chan = 4.0;
  else if (statusAt == 17) chan = 2.0;                       // UNCENSUSED
  else if (statusAt == 6 || statusAt == 4) chan = 3.0;       // CONDITIONAL_FORM / VACUOUS
  else if (statusAt <= 9) chan = 1.0;                        // proof-carrying and censused
  vec3 chanCol = u_lut[29];
  if (chan > 3.5) chanCol = u_lut[31];
  else if (chan > 2.5) chanCol = u_lut[45];
  else if (chan > 1.5) chanCol = u_lut[30];
  float chanA = smoothstep(2.2, 3.6, rpx) * (chan > 0.5 ? 1.0 : 0.0);
  if (ghost > 0.5) chanA = 0.0;
  if (chan < 1.5) chanA *= (u_stage == 1) ? 0.45 : 0.30;     // "well-formed" whispers
  if (u_pickMode == 1) chanA = 0.0;

  float q = rpx * ((u_pickMode == 1) ? 1.0 : 3.2) + ((u_pickMode == 1) ? 3.0 : 2.0);
  if (chanA > 0.0) q = max(q, rpx + u_ringPx * 2.0 + 5.0);
  if (ring > 0.0) q = max(q, rpx + 8.0);
  vec2 corner = vec2(((gl_VertexID & 1) == 0) ? -1.0 : 1.0, ((gl_VertexID & 2) == 0) ? -1.0 : 1.0);
  vec3 clip = u_mat * vec3(p, 1.0);
  clip.xy += corner * q * 2.0 / u_viewport;
  gl_Position = vec4(clip.xy, 0.0, 1.0);
  v_p = corner * q;
  v_r = rpx; v_q = q; v_glyph = g;
  v_col = vec4(col, alpha);
  v_glow = glow;
  v_id = i;
  v_ring = ring;
  v_ember = ember;
  v_chan = chan; v_chanCol = chanCol; v_chanA = chanA;
  v_ghost = ghost;
  v_mark = mark; v_markX = markX; v_markA = markA;
}
`;

export const POINT_FS = GLSL_HEADER + `
in vec2 v_p; flat in float v_r; flat in float v_q; flat in int v_glyph; flat in vec4 v_col; flat in float v_glow; flat in int v_id; flat in float v_ring; flat in float v_ember;
flat in float v_chan; flat in vec3 v_chanCol; flat in float v_chanA; flat in float v_ghost;
flat in int v_mark; flat in float v_markX; flat in float v_markA;
uniform int u_pickMode; uniform float u_aa; uniform float u_time; uniform vec3 u_lut[96]; uniform float u_ringPx;
out vec4 o;

// equilateral triangle, apex up (glyph 13: a record built from several cited measurements)
float sdTri(vec2 p, float r) {
  const float k = sqrt(3.0);
  p.y = -p.y;
  p.x = abs(p.x) - r; p.y = p.y + r / k;
  if (p.x + k * p.y > 0.0) p = vec2(p.x - k * p.y, -k * p.x - p.y) / 2.0;
  p.x -= clamp(p.x, -2.0 * r, 0.0);
  return -length(p) * sign(p.y);
}
float sdStar(vec2 p, float r, float rays, float inner) {
  float ang = atan(p.y, p.x);
  float rr = r * (inner + (1.0 - inner) * pow(abs(cos(rays * 0.5 * ang)), 6.0));
  return length(p) - rr;
}
void main() {
  if (v_id < 0) discard;
  float len = length(v_p);
  float r = v_r;
  if (u_pickMode == 1) {
    if (len > r + 3.0) discard;
    int id = v_id + 1;
    o = vec4(float(id & 255) / 255.0, float((id >> 8) & 255) / 255.0, float((id >> 16) & 255) / 255.0, 1.0);
    return;
  }
  float aa = max(0.6, u_aa);
  float d;
  vec2 p = v_p;
  if (v_ghost > 0.5) {
    // hidden-line convention: a dashed outline where the statement will be
    float gd = abs(len - max(r, 2.0)) - 0.7;
    float gk = 1.0 - smoothstep(-aa, aa, gd);
    float gang = atan(p.y, p.x);
    gk *= step(0.0, sin(gang * 9.0));
    float ga = gk * v_col.a;
    o = vec4(v_col.rgb * ga, ga);
    return;
  }
  float ringMul = 1.0;
  if (v_glyph == 1) { d = abs(len - r * 0.72) - r * 0.28; }
  else if (v_glyph == 2) { d = max(abs(p.x), abs(p.y)) - r * 0.85; }
  else if (v_glyph == 3) { d = (abs(p.x) + abs(p.y)) * 0.85 - r; }
  else if (v_glyph == 4) { d = sdStar(p, r * 1.6, 4.0, 0.22); }
  else if (v_glyph == 5) { d = sdStar(p, r * 1.5, 6.0, 0.30); }
  else if (v_glyph == 6) { d = len - r; float bar = min(abs(p.x - p.y), abs(p.x + p.y)) * 0.7071 - max(0.6, r * 0.14); d = min(d, max(bar, len - r * 1.45)); }
  else if (v_glyph == 7) { d = abs(len - r * 0.72) - r * 0.28; float ang = atan(p.y, p.x); if (sin(ang * 6.0) < 0.0 && len > r * 0.45) d = 1e3; }
  else if (v_glyph == 8) { d = len - r * 0.8; float outer = abs(len - r * 1.35) - max(0.6, r * 0.12); d = min(d, outer); }
  else if (v_glyph == 9) { d = abs(len - r * 0.8) - r * 0.2; }
  else if (v_glyph == 11) { d = len - r; float notch = length(p - vec2(r * 0.9, 0.0)) - r * 0.45; d = max(d, -notch); }
  else if (v_glyph == 12) { d = len - r * 0.55; float spokes = min(abs(p.x), abs(p.y)) - max(0.6, r * 0.16); d = min(d, max(spokes, len - r * 1.3)); }
  else if (v_glyph == 13) { d = sdTri(p, r * 1.15); }
  else { d = len - r; }
  float core = 1.0 - smoothstep(-aa, aa, d);
  float glow = exp(-(len * len) / (2.0 * pow(r * 1.05 + 0.5, 2.0))) * 0.42 * v_glow;
  glow += exp(-(len * len) / (2.0 * pow(r * 2.2 + 1.0, 2.0))) * 0.10 * v_glow;
  glow *= 1.0 - smoothstep(0.62, 1.0, len / max(v_q, 1.0));   // window: no visible quad edge
  if (v_glyph == 10) { glow *= 1.0 + 0.8 * v_ember; }
  // ---- third channel: the interior mark, CUT OUT of the fill (reads at any
  // fill colour and on both stages — it is the stage showing through)
  if (v_mark > 0 && v_markA > 0.0) {
    float md = 1e3;
    float w = max(0.7, r * 0.13);
    if (v_mark == 1) {
      // reticle: a + that stops short of the rim
      md = max(min(abs(p.x), abs(p.y)) - w, len - r * 0.62);
    } else if (v_mark == 2 || v_mark == 3) {
      // band-dot: a rounded slit (the declared band) and a bead (the datum);
      // the "out" form shortens the slit and pushes it opposite the bead
      float halfLen = (v_mark == 2) ? r * 0.60 : r * 0.38;
      float slitX = (v_mark == 3) ? ((v_markX < 0.0) ? r * 0.22 : -r * 0.22) : 0.0;
      vec2 q = vec2(p.x - slitX, p.y);
      float slit = length(vec2(max(abs(q.x) - halfLen, 0.0), q.y)) - w * 0.9;
      float bead = length(p - vec2(v_markX * r, 0.0)) - max(0.9, r * 0.21);
      md = min(slit, bead);
    } else if (v_mark == 4) {
      // lock: two slits (=) — a derived cross-reference
      float hw = r * 0.45;
      float s1 = length(vec2(max(abs(p.x) - hw, 0.0), p.y - r * 0.30)) - w * 0.8;
      float s2 = length(vec2(max(abs(p.x) - hw, 0.0), p.y + r * 0.30)) - w * 0.8;
      md = min(s1, s2);
    }
    float ck = (1.0 - smoothstep(-aa, aa, md)) * v_markA;
    core *= 1.0 - ck;
    glow *= 1.0 - 0.8 * ck;
  }
  float cover = core + glow * (1.0 - core * 0.6);
  vec3 rgb = v_col.rgb;
  if (v_glyph == 5 && core > 0.0) rgb = mix(rgb, vec3(1.0), 0.5 * core);
  if (v_glyph == 8) { float outerMask = 1.0 - smoothstep(-aa, aa, abs(len - r * 1.35) - max(0.6, r * 0.12)); rgb = mix(rgb, u_lut[21], outerMask); }
  float a = clamp(cover, 0.0, 1.0) * v_col.a;
  // ---- census channel ring (drafting linework, not glow)
  if (v_chanA > 0.0) {
    float rr = r + u_ringPx * 1.6 + 1.6;
    float hw = max(0.5, u_ringPx * 0.5);   // 'half' is reserved in GLSL
    float cd = abs(len - rr) - hw;
    float ck = 1.0 - smoothstep(-aa, aa, cd);
    if (ck > 0.0) {
      float ang = atan(p.y, p.x);
      float gate = 1.0;
      if (v_chan > 1.5 && v_chan < 2.5) {
        // dashed: an even tick pattern around the circumference
        gate = step(0.0, sin(ang * 14.0));
      } else if (v_chan > 2.5 && v_chan < 3.5) {
        // broken: exactly three gaps — the drawing convention for "incomplete"
        gate = 1.0 - step(0.80, abs(sin(ang * 1.5)));
      }
      float ca = ck * gate * v_chanA;
      rgb = mix(rgb, v_chanCol, clamp(ca / max(a + ca, 1e-3), 0.0, 1.0));
      a = max(a, ca * 0.9);
    }
  }
  // hover / selection ring
  if (v_ring > 0.0) {
    float rr = r + (v_ring > 1.5 ? 4.0 : 3.0);
    float ringD = abs(len - rr) - 1.0;
    float rk = 1.0 - smoothstep(-aa, aa, ringD);
    vec3 rc = v_ring > 1.5 ? u_lut[19] : vec3(1.0);
    rgb = mix(rgb, rc, rk);
    a = max(a, rk * 0.95);
  }
  o = vec4(rgb * a, a);
}
`;

export function createPoints(gl) {
  const prog = createProgram(gl, POINT_VS, POINT_FS, 'points');
  const vao = gl.createVertexArray();
  return {
    prog, vao,
    // u: {mat, viewport:[w,h], scale, t, session, hasSel, sel, hover, time, pulseT0, pulseOn, selDepth, motion,
    //     sizeMul, alphaMul, glowMul, lens, lut, sessionMin, sessionMax, pickMode, nDecl, isolate, isolateKind,
    //     aa, stage (0 galaxy / 1 blueprint), ringPx (css px, DPR-aware)}
    draw(textures, N, u) {
      prog.use();
      gl.bindVertexArray(vao);
      textures.bind(prog, 0);
      prog.m3('u_mat', u.mat);
      prog.v2('u_viewport', u.viewport[0], u.viewport[1]);
      prog.f('u_scale', u.scale);
      prog.f('u_t', u.t);
      prog.f('u_session', u.session);
      prog.i('u_hasSel', u.hasSel ? 1 : 0);
      prog.i('u_sel', u.sel);
      prog.i('u_hover', u.hover);
      prog.f('u_time', u.time);
      prog.f('u_pulseT0', u.pulseT0);
      prog.i('u_pulseOn', u.pulseOn ? 1 : 0);
      prog.f('u_pulseDir', u.pulseDir === undefined ? 1 : u.pulseDir);
      prog.f('u_selDepth', u.selDepth);
      prog.f('u_motion', u.motion ? 1 : 0);
      prog.f('u_sizeMul', u.sizeMul);
      prog.f('u_alphaMul', u.alphaMul);
      prog.f('u_glowMul', u.glowMul);
      prog.i('u_lens', u.lens);
      prog.fv3('u_lut', u.lut);
      prog.f('u_sessionMin', u.sessionMin);
      prog.f('u_sessionMax', u.sessionMax);
      prog.i('u_pickMode', u.pickMode ? 1 : 0);
      prog.i('u_nDecl', u.nDecl);
      prog.i('u_isolate', u.isolate | 0);
      prog.i('u_isolateKind', u.isolateKind | 0);
      prog.f('u_aa', u.aa);
      prog.i('u_stage', u.stage | 0);
      prog.f('u_ringPx', u.ringPx === undefined ? 1.2 : u.ringPx);
      prog.i('u_ghost', u.ghost ? 1 : 0);
      gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, N);
      gl.bindVertexArray(null);
    },
    destroy() { prog.destroy(); gl.deleteVertexArray(vao); },
  };
}

export { STATUS };

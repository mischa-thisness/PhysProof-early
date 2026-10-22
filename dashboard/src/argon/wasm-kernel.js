// PhysProof-Argon — Embedded WebAssembly 3D Physics, Morphing & Ray-Picking Kernel
// Compiles a zero-dependency WebAssembly module in-memory for 60fps updates across
// 21,747 Proof Atlas declarations + 431 Milestone Dependency Graph nodes + 1,024 Stars.

export const MAX_BODIES = 32768;
const STRIDE_BYTES = MAX_BODIES * 4; // 131,072 bytes per Float32 channel

export const OFFSETS = {
  posX: 0 * STRIDE_BYTES,
  posY: 1 * STRIDE_BYTES,
  posZ: 2 * STRIDE_BYTES,
  targetX: 3 * STRIDE_BYTES,
  targetY: 4 * STRIDE_BYTES,
  targetZ: 5 * STRIDE_BYTES,
  velX: 6 * STRIDE_BYTES,
  velY: 7 * STRIDE_BYTES,
  velZ: 8 * STRIDE_BYTES,
  radius: 9 * STRIDE_BYTES,
  energy: 10 * STRIDE_BYTES,
  visible: 11 * STRIDE_BYTES
};

function uleb128(val) {
  const out = [];
  let v = val >>> 0;
  do {
    let b = v & 0x7f;
    v >>>= 7;
    if (v !== 0) b |= 0x80;
    out.push(b);
  } while (v !== 0);
  return out;
}

function sleb128(val) {
  const out = [];
  let v = val | 0;
  let more = true;
  while (more) {
    let b = v & 0x7f;
    v >>= 7;
    if ((v === 0 && (b & 0x40) === 0) || (v === -1 && (b & 0x40) !== 0)) {
      more = false;
    } else {
      b |= 0x80;
    }
    out.push(b);
  }
  return out;
}

function f32Bytes(val) {
  const buf = new ArrayBuffer(4);
  new DataView(buf).setFloat32(0, val, true);
  return Array.from(new Uint8Array(buf));
}

function section(id, payload) {
  return [id, ...uleb128(payload.length), ...payload];
}

function encodeStr(str) {
  const bytes = [];
  for (let i = 0; i < str.length; i++) bytes.push(str.charCodeAt(i));
  return [...uleb128(bytes.length), ...bytes];
}

/**
 * Builds the binary WebAssembly module exporting:
 * - memory (32 pages = 2MB linear Float32 arena)
 * - step_physics(count: i32, dt: f32, pull: f32, damp: f32, decay: f32) -> f32
 * - ray_pick(count: i32, ox: f32, oy: f32, oz: f32, dx: f32, dy: f32, dz: f32, hitScale: f32) -> i32
 */
export function buildWasmBinary() {
  const I32 = 0x7f;
  const F32 = 0x7d;

  // Type section:
  // type 0: (i32, f32, f32, f32, f32) -> (f32)
  // type 1: (i32, f32, f32, f32, f32, f32, f32, f32) -> (i32)
  const typeSection = section(1, [
    2,
    0x60, 5, I32, F32, F32, F32, F32, 1, F32,
    0x60, 8, I32, F32, F32, F32, F32, F32, F32, F32, 1, I32
  ]);

  // Function section: func 0 -> type 0, func 1 -> type 1
  const funcSection = section(3, [2, 0, 1]);

  // Memory section: 1 memory, min 32 pages (2 MB)
  const memSection = section(5, [1, 0x00, ...uleb128(32)]);

  // Export section: memory, step_physics, ray_pick
  const exportSection = section(7, [
    3,
    ...encodeStr('memory'), 0x02, 0,
    ...encodeStr('step_physics'), 0x00, 0,
    ...encodeStr('ray_pick'), 0x00, 1
  ]);

  // Function 0: step_physics(count:0, dt:1, pull:2, damp:3, decay:4) -> f32
  // Locals:
  // 5: i (i32)
  // 6: ptr (i32)
  // 7: motion (f32)
  // 8: vx (f32)
  // 9: px (f32)
  // 10: e (f32)
  const fn0Locals = [
    2,
    2, I32, // locals 5, 6
    4, F32  // locals 7, 8, 9, 10
  ];

  // Helper for updating one coordinate channel:
  // vel[ptr] = (vel[ptr] + (target[ptr] - pos[ptr]) * pull) * damp
  // pos[ptr] = pos[ptr] + vel[ptr] * dt
  // motion += abs(vel[ptr])
  function coordUpdateCode(posOff, targetOff, velOff) {
    return [
      // px = pos[ptr]
      0x20, 6, // local.get $ptr
      0x2a, 2, ...uleb128(posOff), // f32.load align=4 offset=posOff
      0x21, 9, // local.set $px

      // vx = (vel[ptr] + (target[ptr] - px) * pull) * damp
      0x20, 6, // local.get $ptr (for vel store)
      0x20, 6, // local.get $ptr
      0x2a, 2, ...uleb128(velOff), // f32.load vel
      0x20, 6, // local.get $ptr
      0x2a, 2, ...uleb128(targetOff), // f32.load target
      0x20, 9, // local.get $px
      0x93, // f32.sub (target - px)
      0x20, 2, // local.get $pull
      0x94, // f32.mul
      0x92, // f32.add
      0x20, 3, // local.get $damp
      0x94, // f32.mul
      0x22, 8, // local.tee $vx
      0x38, 2, ...uleb128(velOff), // f32.store vel[ptr] = vx

      // pos[ptr] = px + vx * dt
      0x20, 6, // local.get $ptr
      0x20, 9, // local.get $px
      0x20, 8, // local.get $vx
      0x20, 1, // local.get $dt
      0x94, // f32.mul
      0x92, // f32.add
      0x38, 2, ...uleb128(posOff), // f32.store pos[ptr]

      // motion = motion + abs(vx)
      0x20, 7, // local.get $motion
      0x20, 8, // local.get $vx
      0x8b, // f32.abs
      0x92, // f32.add
      0x21, 7 // local.set $motion
    ];
  }

  const fn0Instructions = [
    // i = 0, motion = 0.0
    0x41, ...sleb128(0), 0x21, 5,
    0x43, ...f32Bytes(0.0), 0x21, 7,

    // block $break (0)
    0x02, 0x40,
      // loop $top (0)
      0x03, 0x40,
        // if (i >= count) br $break (1)
        0x20, 5, 0x20, 0, 0x4f, // i32.ge_u
        0x0d, 1, // br_if 1

        // ptr = i << 2
        0x20, 5, 0x41, 2, 0x74, 0x21, 6,

        ...coordUpdateCode(OFFSETS.posX, OFFSETS.targetX, OFFSETS.velX),
        ...coordUpdateCode(OFFSETS.posY, OFFSETS.targetY, OFFSETS.velY),
        ...coordUpdateCode(OFFSETS.posZ, OFFSETS.targetZ, OFFSETS.velZ),

        // energy[ptr] = max(0.0, energy[ptr] - decay)
        0x20, 6, // local.get $ptr (for store)
        0x20, 6, // local.get $ptr (for load)
        0x2a, 2, ...uleb128(OFFSETS.energy),
        0x20, 4, // local.get $decay
        0x93, // f32.sub
        0x43, ...f32Bytes(0.0),
        0x97, // f32.max
        0x38, 2, ...uleb128(OFFSETS.energy),

        // i = i + 1
        0x20, 5, 0x41, 1, 0x6a, 0x21, 5,
        0x0c, 0, // br $top
      0x0b, // end loop
    0x0b, // end block

    0x20, 7, // return motion
    0x0b // end func
  ];

  // Function 1: ray_pick(count:0, ox:1, oy:2, oz:3, dx:4, dy:5, dz:6, hitScale:7) -> i32
  // Locals:
  // 8: i (i32)
  // 9: ptr (i32)
  // 10: bestIdx (i32)
  // 11: bestT (f32)
  // 12: vx (f32)
  // 13: vy (f32)
  // 14: vz (f32)
  // 15: tca (f32)
  // 16: d2 (f32)
  // 17: r (f32)
  const fn1Locals = [
    2,
    3, I32, // 8, 9, 10
    7, F32  // 11..17
  ];

  const fn1Instructions = [
    // i = 0, bestIdx = -1, bestT = 1e9
    0x41, ...sleb128(0), 0x21, 8,
    0x41, ...sleb128(-1), 0x21, 10,
    0x43, ...f32Bytes(1e9), 0x21, 11,

    0x02, 0x40, // block $break
      0x03, 0x40, // loop $top
        0x20, 8, 0x20, 0, 0x4f, // i >= count
        0x0d, 1,

        // ptr = i << 2
        0x20, 8, 0x41, 2, 0x74, 0x21, 9,

        // check visible[ptr] > 0.05
        0x20, 9,
        0x2a, 2, ...uleb128(OFFSETS.visible),
        0x43, ...f32Bytes(0.05),
        0x5e, // f32.gt
        0x04, 0x40, // if visible
          // vx = posX[ptr] - ox
          0x20, 9, 0x2a, 2, ...uleb128(OFFSETS.posX), 0x20, 1, 0x93, 0x21, 12,
          // vy = posY[ptr] - oy
          0x20, 9, 0x2a, 2, ...uleb128(OFFSETS.posY), 0x20, 2, 0x93, 0x21, 13,
          // vz = posZ[ptr] - oz
          0x20, 9, 0x2a, 2, ...uleb128(OFFSETS.posZ), 0x20, 3, 0x93, 0x21, 14,

          // tca = vx*dx + vy*dy + vz*dz
          0x20, 12, 0x20, 4, 0x94,
          0x20, 13, 0x20, 5, 0x94, 0x92,
          0x20, 14, 0x20, 6, 0x94, 0x92,
          0x22, 15, // local.tee $tca

          // if (tca > 0.0 && tca < bestT)
          0x43, ...f32Bytes(0.0), 0x5e, // tca > 0
          0x20, 15, 0x20, 11, 0x5d, // tca < bestT
          0x71, // i32.and
          0x04, 0x40,
            // d2 = (vx*vx + vy*vy + vz*vz) - tca*tca
            0x20, 12, 0x20, 12, 0x94,
            0x20, 13, 0x20, 13, 0x94, 0x92,
            0x20, 14, 0x20, 14, 0x94, 0x92,
            0x20, 15, 0x20, 15, 0x94,
            0x93,
            0x21, 16, // local.set $d2

            // r = radius[ptr] * hitScale
            0x20, 9, 0x2a, 2, ...uleb128(OFFSETS.radius),
            0x20, 7, 0x94,
            0x22, 17, // local.tee $r
            0x20, 17, 0x94, // r * r
            0x20, 16, // d2
            0x5e, // r*r > d2
            0x04, 0x40,
              0x20, 15, 0x21, 11, // bestT = tca
              0x20, 8, 0x21, 10,  // bestIdx = i
            0x0b,
          0x0b,
        0x0b,

        // i = i + 1
        0x20, 8, 0x41, 1, 0x6a, 0x21, 8,
        0x0c, 0,
      0x0b,
    0x0b,

    0x20, 10, // return bestIdx
    0x0b
  ];

  const body0 = [...fn0Locals, ...fn0Instructions];
  const body1 = [...fn1Locals, ...fn1Instructions];

  const codeSection = section(10, [
    2,
    ...uleb128(body0.length), ...body0,
    ...uleb128(body1.length), ...body1
  ]);

  return new Uint8Array([
    0x00, 0x61, 0x73, 0x6d, // \0asm
    0x01, 0x00, 0x00, 0x00, // version 1
    ...typeSection,
    ...funcSection,
    ...memSection,
    ...exportSection,
    ...codeSection
  ]);
}

export async function createArgonPhysicsKernel() {
  let wasmExports = null;
  let buffer = null;
  let mode = 'wasm';

  try {
    const bytes = buildWasmBinary();
    const res = await WebAssembly.instantiate(bytes, {});
    wasmExports = res.instance.exports;
    buffer = wasmExports.memory.buffer;
  } catch (err) {
    mode = 'js-simd-fallback';
    buffer = new ArrayBuffer(32 * 65536);
  }

  const views = {
    posX: new Float32Array(buffer, OFFSETS.posX, MAX_BODIES),
    posY: new Float32Array(buffer, OFFSETS.posY, MAX_BODIES),
    posZ: new Float32Array(buffer, OFFSETS.posZ, MAX_BODIES),
    targetX: new Float32Array(buffer, OFFSETS.targetX, MAX_BODIES),
    targetY: new Float32Array(buffer, OFFSETS.targetY, MAX_BODIES),
    targetZ: new Float32Array(buffer, OFFSETS.targetZ, MAX_BODIES),
    velX: new Float32Array(buffer, OFFSETS.velX, MAX_BODIES),
    velY: new Float32Array(buffer, OFFSETS.velY, MAX_BODIES),
    velZ: new Float32Array(buffer, OFFSETS.velZ, MAX_BODIES),
    radius: new Float32Array(buffer, OFFSETS.radius, MAX_BODIES),
    energy: new Float32Array(buffer, OFFSETS.energy, MAX_BODIES),
    visible: new Float32Array(buffer, OFFSETS.visible, MAX_BODIES)
  };

  function stepPhysicsFallback(count, dt, pull, damp, decay) {
    const { posX, posY, posZ, targetX, targetY, targetZ, velX, velY, velZ, energy } = views;
    let motion = 0;
    for (let i = 0; i < count; i++) {
      const vx = (velX[i] + (targetX[i] - posX[i]) * pull) * damp;
      const vy = (velY[i] + (targetY[i] - posY[i]) * pull) * damp;
      const vz = (velZ[i] + (targetZ[i] - posZ[i]) * pull) * damp;
      velX[i] = vx;
      velY[i] = vy;
      velZ[i] = vz;
      posX[i] += vx * dt;
      posY[i] += vy * dt;
      posZ[i] += vz * dt;
      motion += Math.abs(vx) + Math.abs(vy) + Math.abs(vz);
      const e = energy[i] - decay;
      energy[i] = e > 0 ? e : 0;
    }
    return motion;
  }

  function rayPickFallback(count, ox, oy, oz, dx, dy, dz, hitScale) {
    const { posX, posY, posZ, radius, visible } = views;
    let bestIdx = -1;
    let bestT = 1e9;
    for (let i = 0; i < count; i++) {
      if (visible[i] <= 0.05) continue;
      const vx = posX[i] - ox;
      const vy = posY[i] - oy;
      const vz = posZ[i] - oz;
      const tca = vx * dx + vy * dy + vz * dz;
      if (tca > 0 && tca < bestT) {
        const d2 = vx * vx + vy * vy + vz * vz - tca * tca;
        const r = radius[i] * hitScale;
        if (r * r > d2) {
          bestT = tca;
          bestIdx = i;
        }
      }
    }
    return bestIdx;
  }

  return {
    mode,
    views,
    stepPhysics(count, dt = 0.016, stiffness = 8.5, damping = 0.82, decayRate = 0.45) {
      const pull = stiffness * dt;
      const decay = decayRate * dt;
      if (wasmExports) {
        return wasmExports.step_physics(count | 0, dt, pull, damping, decay);
      }
      return stepPhysicsFallback(count | 0, dt, pull, damping, decay);
    },
    rayPick(count, ox, oy, oz, dx, dy, dz, hitScale = 1.35) {
      if (wasmExports) {
        return wasmExports.ray_pick(count | 0, ox, oy, oz, dx, dy, dz, hitScale);
      }
      return rayPickFallback(count | 0, ox, oy, oz, dx, dy, dz, hitScale);
    }
  };
}

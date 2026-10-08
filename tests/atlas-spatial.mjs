import assert from 'node:assert/strict';
import { createSpatialIndex } from '../dashboard/src/atlas/graph/spatial.js';

// An independent brute-force oracle: every visible node must be a candidate,
// including negative cells, exact boundaries, tiny windows and both layouts.
let seed = 42;
const rand = () => { seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0; return seed / 2 ** 32; };
const pos = new Float32Array(8000);
for (let i = 0; i < pos.length; i++) pos[i] = (rand() - 0.5) * 4000;
pos.set([-128, 0, 128, -128], 0);
const index = createSpatialIndex(pos, 2000);
let cases = 0;
for (const t of [0, 1, 0.5]) for (let k = 0; k < 80; k++) {
  const x = (rand() - 0.5) * 5000, y = (rand() - 0.5) * 5000;
  const w = k === 0 ? 10000 : rand() * 500, h = k === 0 ? 10000 : rand() * 500;
  const candidates = index.query(t, x, y, x + w, y + h), found = new Set(candidates);
  assert.equal(found.size, candidates.length, 'no duplicate candidates');
  for (let i = 0; i < 2000; i++) {
    const px = pos[4 * i] * (1 - t) + pos[4 * i + 2] * t;
    const py = pos[4 * i + 1] * (1 - t) + pos[4 * i + 3] * t;
    if (px >= x && px <= x + w && py >= y && py <= y + h) assert(found.has(i), `visible node ${i} missing at layout ${t}`);
  }
  cases++;
}
assert(index.query(0, -128, 0, -128, 0).includes(0));
assert(index.query(1, 128, -128, 128, -128).includes(0));
assert(index.query(0, -25, -25, 25, 25).length < 100, 'close zoom reduces the candidate set');
console.log(`PASS: ${cases} viewport comparisons, layout morph fallback, boundaries, deduplication and candidate reduction`);

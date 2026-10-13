// Exercise the shipped resolver without a Worker build or browser network.
// Optional real-index controls: node tests/lean-refs-resolution.mjs --index PATH
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { createHash } from 'node:crypto';
import vm from 'node:vm';
import { LEAN_REFS_JS } from '../dashboard/src/lib/lean-refs.js';

async function resolver(index) {
  const window = {};
  const document = { readyState: 'loading', body: { querySelectorAll: () => [] }, addEventListener() {} };
  vm.runInNewContext(LEAN_REFS_JS, { window, document,
    fetch: async () => ({ ok: true, json: async () => index }) });
  assert.equal(await new Promise(resolve => window.PPLeanRefs.load(resolve)), true);
  return window.PPLeanRefs;
}
function target(hit) { return hit && [hit.file, hit.line]; }

const file = 'PhysProof/A/Shared.lean';
const fixture = { f: [file, 'PhysProof/B/Shared.lean', 'PhysProof/Unique.lean'],
  ns: ['Alpha', 'Beta'], o: [
    [[10, 'd', 'C', 0], [11, 'd', 'D', 0], [12, 'd', 'run', 0],
      [13, 'd', 'xy', 0], [14, 'd', 'foo', 0],
      [20, 't', 'same_file', 0], [21, 't', 'same_file', 1],
      [30, 't', 'qualified_collision', 0], [31, 't', 'qualified_collision', 0],
      [40, 't', 'unique_theorem', 0], [40, 't', 'unique_theorem', 0],
      [50, 't', 'same_line', 0], [50, 't', 'same_line', 1],
      [60, 't', 'different_kind', 0], [60, 'd', 'different_kind', 0],
      [70, 't', 'cross_file', 0]],
    [[80, 't', 'cross_file', 1]], []] };
const refs = await resolver(fixture);
for (const name of ['C', 'D', 'run', 'xy', 'foo']) {
  assert.equal(refs.resolveToken(name), null, 'short bare prose token stays plain: ' + name);
  assert.ok(refs.resolveToken('Alpha.' + name), 'explicit qualified short name remains usable: ' + name);
}
for (const name of ['same_file', 'same_line', 'cross_file', 'qualified_collision', 'different_kind',
  'Alpha.qualified_collision', 'Alpha.different_kind']) {
  assert.equal(refs.resolveDecl(name), null, 'ambiguous declaration refuses: ' + name);
  assert.equal(refs.resolveToken(name), null, 'ambiguous prose token refuses: ' + name);
}
assert.deepEqual(target(refs.resolveToken('Alpha.same_file')), [file, 20]);
assert.deepEqual(target(refs.resolveToken('Beta.same_file')), [file, 21]);
assert.deepEqual(target(refs.resolveToken('Alpha.same_line')), [file, 50]);
assert.deepEqual(target(refs.resolveToken('Beta.same_line')), [file, 50]);
for (const name of ['unique_theorem', 'Alpha.unique_theorem']) {
  assert.deepEqual(target(refs.resolveToken(name)), [file, 40], 'exact duplicate entry is harmless');
}
for (const name of ['constructor', 'toString', '__proto__', 'norm_num', 'unknown_decl']) {
  assert.equal(refs.resolveDecl(name), null, 'unindexed names cannot borrow Object properties');
  assert.equal(refs.resolveToken(name), null);
}
const explicitObjectName = await resolver({ f: [file], ns: ['Alpha'], o: [[[90, 'd', 'constructor', 0]]] });
assert.deepEqual(target(explicitObjectName.resolveToken('Alpha.constructor')), [file, 90]);
assert.deepEqual(target(refs.resolveToken(file + ':123:7')), [file, 123]);
assert.deepEqual(target(refs.resolveToken('A/Shared.lean')), [file, 0]);
assert.deepEqual(target(refs.resolveToken('PhysProof.A.Shared')), [file, 0]);
assert.deepEqual(target(refs.resolveToken('Unique.lean')), ['PhysProof/Unique.lean', 0]);
assert.equal(refs.resolveToken('Shared.lean'), null, 'ambiguous file basename refuses');
assert.equal(refs.resolveToken('PhysProof/Missing.lean'), null);
console.log('PASS fixtures: short prose, same-file/line/namespace/kind ambiguity, duplicate idempotence, qualified names, paths and prototype names.');

const arg = process.argv.indexOf('--index');
if (arg >= 0) {
  assert.ok(process.argv[arg + 1], '--index requires a declaration-index path');
  const bytes = fs.readFileSync(process.argv[arg + 1]);
  const index = JSON.parse(bytes);
  const actual = await resolver(index);
  const expectedFile = 'PhysProof/Foundations/ItFromBit/CertifiedSuperoptimization.lean';
  for (const name of ['run', 'D', 'C']) assert.equal(actual.resolveToken(name), null, 'observed STOKE false link: ' + name);
  for (const name of ['check_iff', 'accept_preserves']) {
    const fi = index.f.indexOf(expectedFile);
    const rows = index.o[fi].filter(row => row[2] === name);
    assert.equal(rows.length, 1, 'positive control exists uniquely in the current index');
    for (const token of [name, 'PhysProof.ItFromBit.CertifiedSuperoptimization.' + name]) {
      assert.deepEqual(target(actual.resolveToken(token)), [expectedFile, rows[0][0]], token);
    }
  }
  assert.deepEqual(target(actual.resolveToken(expectedFile)), [expectedFile, 0]);
  assert.deepEqual(target(actual.resolveToken('PhysProof.Foundations.ItFromBit.CertifiedSuperoptimization')), [expectedFile, 0]);

  // Every ambiguous index alias must refuse, including qualified collisions
  // produced by the source scanner and collisions confined to one file.
  const identities = new Map();
  for (const [fi, rows] of index.o.entries()) for (const row of rows) {
    const full = row.length > 3 && index.ns[row[3]] ? index.ns[row[3]] + '.' + row[2] : row[2];
    for (const name of new Set([row[2], full])) {
      if (!identities.has(name)) identities.set(name, new Set());
      identities.get(name).add(JSON.stringify([index.f[fi], row[0], row[1], full]));
    }
  }
  let collisions = 0;
  for (const [name, targets] of identities) if (targets.size > 1) {
    assert.equal(actual.resolveDecl(name), null, 'real-index ambiguous declaration: ' + name);
    assert.equal(actual.resolveToken(name), null, 'real-index ambiguous token: ' + name);
    collisions++;
  }
  assert.ok(collisions > 0, 'real-index negative controls are populated');
  console.log('PASS canonical index: ' + index.f.length + ' files; ' + collisions + ' ambiguous aliases refused; exact STOKE theorem links retained; SHA256 ' + createHash('sha256').update(bytes).digest('hex'));
}

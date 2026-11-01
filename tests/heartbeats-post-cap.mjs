// The heartbeats POST cap lives in two languages: the Worker refuses a body
// over it with 413 (dashboard/src/api/routes.js), and scripts/sync-heartbeats.sh
// warns, without failing, once heartbeats.json passes 85% of it. This fails if
// the two caps disagree, if the warning stops firing past 85%, if it fires
// below or becomes fatal, or if a failed POST swallows it. The script runs in
// a scratch copy with a stub curl on PATH. No network.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync, chmodSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const SCRIPT = fileURLToPath(new URL('../scripts/sync-heartbeats.sh', import.meta.url));
const m = readFileSync(SCRIPT, 'utf8').match(/^HB_CAP_BYTES=\$\(\(\s*([\d\s*]+?)\s*\)\)$/m);
assert.ok(m, 'sync-heartbeats.sh defines HB_CAP_BYTES=$((...))');
const CAP = m[1].split('*').reduce((a, f) => a * Number(f.trim()), 1);
assert.ok(Number.isSafeInteger(CAP) && CAP > 0, 'HB_CAP_BYTES evaluates: ' + m[1]);
let passed = 0;
function ok(name) { passed++; console.log('PASS ' + name); }

// 1. The Worker's cap is the script's: CAP units are stored, CAP + 1 are 413.
const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, v); },
  async get(k) { return stored.has(k) ? stored.get(k) : null; },
} };
async function post(body) {
  const url = new URL('/api/heartbeats', 'https://example.test');
  return handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body }), env, url.pathname, url);
}
let r = await post('x'.repeat(CAP + 1));
assert.equal(r.status, 413, 'the Worker refuses one unit over the script cap');
assert.deepEqual(await r.json(), { error: 'Request too large' });
assert.ok(!stored.has('heartbeats'), 'a refused POST stores nothing');
r = await post('x'.repeat(CAP));
assert.equal(r.status, 200, 'the Worker accepts a body of exactly the script cap');
assert.equal(stored.get('heartbeats').length, CAP);
stored.clear();
ok('the Worker and sync-heartbeats.sh share one cap: ' + CAP + ' (' + CAP / 1048576 + ' MiB)');

// 2. The 85% warning, in a scratch project with a stub curl that answers 200,
// or the status in STUB_HTTP.
const root = mkdtempSync(path.join(tmpdir(), 'hb-cap-'));
try {
  mkdirSync(path.join(root, 'scripts'));
  mkdirSync(path.join(root, 'bin'));
  copyFileSync(SCRIPT, path.join(root, 'scripts/sync-heartbeats.sh'));
  writeFileSync(path.join(root, 'bin/curl'), '#!/bin/sh\nprintf "${STUB_HTTP:-200}"\n');
  chmodSync(path.join(root, 'bin/curl'), 0o755);
  const run = (bytes, http = '200') => {
    writeFileSync(path.join(root, 'heartbeats.json'), '{"entries":[],"pad":"' + 'x'.repeat(bytes - 23) + '"}');
    assert.equal(readFileSync(path.join(root, 'heartbeats.json')).length, bytes);
    return spawnSync('bash', [path.join(root, 'scripts/sync-heartbeats.sh')], { encoding: 'utf8', env: {
      PATH: path.join(root, 'bin') + ':' + process.env.PATH, HOME: root, STUB_HTTP: http,
      PHYSPROOF_DASH_URL: 'https://dashboard.invalid', PHYSPROOF_SYNC_KEY: 'test-only',
    } });
  };
  const threshold = Math.floor(CAP * 0.85);
  for (const [bytes, warns] of [[4096, false], [threshold, false], [threshold + 1, true], [CAP, true]]) {
    const res = run(bytes);
    assert.equal(res.status, 0, bytes + ' bytes: the sync still succeeds\n' + res.stderr);
    assert.match(res.stdout, /heartbeats\.json synced to dashboard \(/, 'the acknowledgement emit-heartbeat.sh waits for');
    assert.equal(/over 85% of the \d+-byte POST cap/.test(res.stderr), warns, bytes + ' bytes: warning ' + (warns ? 'expected' : 'not expected') + '\n' + res.stderr);
    assert.equal(res.stdout.includes('85%'), false, 'the warning goes to stderr');
  }
  assert.ok(readFileSync(path.join(root, '.sync-heartbeats.log'), 'utf8').includes('WARN near-cap bytes=' + CAP + ' cap=' + CAP), 'the warning is logged');
  // The warning comes before the POST, so a refused sync still carries it.
  rmSync(path.join(root, '.sync-heartbeats.log'));
  const refused = run(CAP, '413');
  assert.equal(refused.status, 1, 'a 413 fails the sync\n' + refused.stderr);
  assert.match(refused.stderr, /over 85% of the \d+-byte POST cap/, 'the warning survives a failed POST\n' + refused.stderr);
  assert.match(readFileSync(path.join(root, '.sync-heartbeats.log'), 'utf8'),
    new RegExp('WARN near-cap bytes=' + CAP + ' cap=' + CAP + '\\n.* FAIL http=413 '), 'the warning is logged, then the failure');
} finally {
  rmSync(root, { recursive: true, force: true });
}
ok('sync-heartbeats.sh warns on stderr past 85% of the cap, stays silent at or below it, never fails for it, and keeps it when the POST fails');

console.log('PASS heartbeats POST cap: ' + passed + ' cases');

import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

// Exercise the real suite with disposable prepared modules, never source edits.
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const { CLIENT_APP_JS: source } = await import(pathToFileURL(path.join(root, 'dashboard/src/html/client-app.js')));
const start = source.indexOf('\nfunction renderDerivedModal() {');
const end = source.indexOf('\nfunction ', start + 1);
assert.ok(start >= 0 && end > start);
const modal = source.slice(start, end);
const call = 'evReviewedAdvances()';
assert.equal(modal.split(call).length, 2, 'one review summary insertion in the real modal');
const variants = [
  ['naming-count-as-reviewed', 'count'],
  ['benchmark-count-as-reviewed', 'ebS.total_experiments'],
  ['all-catalogue-rows-as-reviewed', 'evEvidence.rows.length'],
  ['fixed-review-count', '3'],
];
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'header-bounds-mutations-'));
try {
  for (const [name, count] of variants) {
    const replacement = call + ".replace(/\\d+ reviewed bound rows/, (" + count + ") + ' reviewed bound rows')";
    const code = source.slice(0, start) + modal.replace(call, replacement) + source.slice(end);
    const modulePath = path.join(tmp, name + '.mjs');
    fs.writeFileSync(modulePath, 'export const CLIENT_APP_JS = ' + JSON.stringify(code) + ';\n');
    const result = spawnSync(process.execPath, ['tests/header-stats-regression.mjs'], {
      cwd: root, encoding: 'utf8', timeout: 30000,
      env: { ...process.env, PHYSPROOF_CLIENT_MODULE: pathToFileURL(modulePath).href, LAKE_NO_EMIT: '1' },
    });
    assert.equal(result.status, 1, name + ' must fail: ' + result.stderr);
    const failures = (result.stdout + result.stderr).split('\n').filter(line => line.startsWith('FAIL '));
    assert.equal(failures.length, 1, name + ' must fail only the targeted distinction');
    assert.match(failures[0], /^FAIL derived naming census stays distinct from reviewed rows and benchmark records:/);
    console.log('PASS mutation detected: ' + name + ' (suite exit 1)');
    console.log(failures[0]);
  }
} finally {
  fs.rmSync(tmp, { recursive: true, force: true });
}

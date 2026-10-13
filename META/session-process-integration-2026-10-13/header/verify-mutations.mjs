import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath, pathToFileURL } from 'node:url';

// Mutate disposable module copies only. The real header suite consumes them
// through its existing prepared-module input; production files stay untouched.
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const sourcePath = path.join(root, 'dashboard/src/html/client-app.js');
const { CLIENT_APP_JS: source } = await import(pathToFileURL(sourcePath));
const start = source.indexOf('\nfunction refreshLiveActivity() {');
assert.ok(start >= 0, 'the production refresh helper exists');
const end = source.indexOf('\nfunction ', start + 1);
assert.ok(end > start, 'the helper has a bounded extraction');
const helper = source.slice(start, end);
const toggle = "link.classList.toggle('is-live', on);";
assert.ok(helper.includes(toggle), 'the mutation targets real deactivation');
const variants = [
  ['no-op-refresh', source.slice(0, start) + '\nfunction refreshLiveActivity() {}\n' + source.slice(end)],
  ['broken-deactivation', source.slice(0, start)
    + helper.replace(toggle, "if (on) link.classList.add('is-live');") + source.slice(end)],
];
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'header-activity-mutations-'));
try {
  for (const [name, code] of variants) {
    const modulePath = path.join(tmp, name + '.mjs');
    fs.writeFileSync(modulePath, 'export const CLIENT_APP_JS = ' + JSON.stringify(code) + ';\n');
    const result = spawnSync(process.execPath, ['tests/header-stats-regression.mjs'], {
      cwd: root, encoding: 'utf8', timeout: 30000,
      env: { ...process.env, PHYSPROOF_CLIENT_MODULE: pathToFileURL(modulePath).href, LAKE_NO_EMIT: '1' },
    });
    assert.equal(result.status, 1, name + ' must make the real suite fail: ' + result.stderr);
    const failures = (result.stdout + result.stderr).split('\n').filter(line => line.startsWith('FAIL '));
    assert.equal(failures.length, 1, name + ' must fail only the targeted C3 behavior');
    assert.match(failures[0], /^FAIL C3: updateRelativeTimes rewrites ages and toggles live navigation activity:/);
    console.log('PASS mutation detected: ' + name + ' (suite exit 1)');
    console.log(failures[0]);
  }
} finally {
  fs.rmSync(tmp, { recursive: true, force: true });
}

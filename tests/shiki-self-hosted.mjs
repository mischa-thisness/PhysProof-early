// The Lean viewer's syntax highlighter is served by the Worker from the pinned
// `shiki` devDependency (dashboard/src/lib/shiki-lean.js), not imported from a
// CDN's generated bundle. Checks that the client imports the path the Worker
// serves, that the path carries the pinned version, and that the entry module
// highlights Lean with both themes. Needs `npm ci` in dashboard/. No network.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createHighlighter } from '../dashboard/src/lib/shiki-lean.js';

const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
const index = read('../dashboard/src/index.js');
const client = read('../dashboard/src/html/client-app.js');
const pkg = JSON.parse(read('../dashboard/package.json'));
const lock = JSON.parse(read('../dashboard/package-lock.json'));

const m = index.match(/const SHIKI_LEAN_PATH = '([^']+)';/);
assert.ok(m, 'index.js defines SHIKI_LEAN_PATH');
const servedPath = m[1];
assert.ok(index.includes("import SHIKI_LEAN_JS from 'shiki:client';"), 'Worker bundles the shiki entry');

const version = pkg.devDependencies.shiki;
assert.match(version, /^\d+\.\d+\.\d+$/, 'shiki is pinned to an exact version');
assert.equal(lock.packages['node_modules/shiki'].version, version, 'lockfile matches package.json');
assert.equal(servedPath, `/vendor/shiki-lean-${version}.js`, 'served path names the pinned version');

assert.ok(client.includes(`import('${servedPath}')`), 'client imports the self-hosted path');
assert.ok(!/cdn\.jsdelivr\.net\/npm\/shiki/.test(client), 'client no longer imports shiki from jsDelivr');

const hl = await createHighlighter();
const code = 'theorem two_eq : (2 : Nat) = 1 + 1 := by\n  rfl\n';
for (const theme of ['github-dark', 'github-light']) {
  const html = hl.codeToHtml(code, { lang: 'lean4', theme });
  assert.ok(html.includes('class="shiki'), theme + ': shiki markup');
  assert.equal((html.match(/class="line"/g) || []).length, 3, theme + ': one span per line');
  assert.ok(new Set(html.match(/color:#[0-9A-Fa-f]{6}/g)).size >= 3, theme + ': tokens are coloured');
}
console.log('shiki-self-hosted: ok');

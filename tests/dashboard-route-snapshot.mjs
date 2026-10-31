// Route snapshot for refactors that must not change what the dashboard serves.
// Imports a built Worker bundle, requests every GET route it can discover from
// the router sources against an empty in-memory KV, and records status,
// content-type, cache-control, length and sha256 per route. Snapshot the bundle
// before and after a change, then compare: an invisible refactor leaves every
// row identical. With an empty KV the Atom and RSS feeds stamp the request time,
// so they differ between any two runs that fall in different seconds.
//
//   node tests/dashboard-route-snapshot.mjs [dist/index.js] > before.json
//   node tests/dashboard-route-snapshot.mjs --compare before.json after.json
import { readFileSync, copyFileSync, mkdtempSync, rmSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SRC = path.join(ROOT, 'dashboard/src');
const TIME_STAMPED = new Set(['/atom.xml', '/api/atom.xml', '/feed.xml', '/heartbeats.xml']);

if (process.argv[2] === '--compare') {
  const [a, b] = process.argv.slice(3).map(f => JSON.parse(readFileSync(f, 'utf8')));
  const keys = [...new Set([...Object.keys(a), ...Object.keys(b)])].sort();
  const changed = keys.filter(k => JSON.stringify(a[k]) !== JSON.stringify(b[k]));
  for (const k of changed) {
    console.log((TIME_STAMPED.has(k) ? '  (time-stamped) ' : '  CHANGED ') + k + '\n    before ' + JSON.stringify(a[k]) + '\n    after  ' + JSON.stringify(b[k]));
  }
  const real = changed.filter(k => !TIME_STAMPED.has(k));
  console.log(`${keys.length} routes, ${real.length} changed` + (changed.length > real.length ? `, ${changed.length - real.length} time-stamped` : ''));
  process.exit(real.length ? 1 : 0);
}

const bundle = path.resolve(process.argv[2] || path.join(ROOT, 'dashboard/dist/index.js'));
// Import a copy with an .mjs name: dashboard/package.json has no "type".
const dir = mkdtempSync(path.join(tmpdir(), 'route-snapshot-'));
const mod = path.join(dir, 'worker.mjs');
copyFileSync(bundle, mod);
const worker = (await import(pathToFileURL(mod).href)).default;
rmSync(dir, { recursive: true, force: true });

const kv = new Map();
const env = { SYNC_KEY: 'snapshot-only', PHYSPROOF: {
  async get(k, t) { const v = kv.get(k); if (v == null) return null; const ty = typeof t === 'object' ? t?.type : t; return ty === 'json' ? JSON.parse(v) : v; },
  async getWithMetadata(k, t) { return { value: await this.get(k, t), metadata: null }; },
  async put(k, v) { kv.set(k, typeof v === 'string' ? v : String(v)); },
  async delete(k) { kv.delete(k); },
  async list(o = {}) { const p = o.prefix || ''; return { keys: [...kv.keys()].filter(k => k.startsWith(p)).map(name => ({ name })), list_complete: true }; },
} };
const ctx = { waitUntil() {}, passThroughOnException() {} };

const sources = ['index.js', 'api/routes.js', 'api/atlas.js', 'lib/site-registry.js']
  .map(f => readFileSync(path.join(SRC, f), 'utf8')).join('\n');
const routes = new Set(['/', '/live', '/papers', '/atlas', '/progress', '/roadmap', '/sorrys', '/glossary', '/validation', '/nonexistent-route']);
for (const m of sources.matchAll(/(?:path\s*===\s*|startsWith\(\s*)['"](\/[A-Za-z0-9_\-./]*)['"]/g)) routes.add(m[1]);
for (const m of sources.matchAll(/href:\s*['"](\/[A-Za-z0-9_\-./]*)['"]/g)) routes.add(m[1]);
for (const m of readFileSync(path.join(SRC, 'fonts/fonts.js'), 'utf8').matchAll(/'([\w.-]+\.woff2)'\s*:/g)) routes.add('/fonts/' + m[1]);

const result = {};
for (const r of [...routes].sort()) {
  try {
    const res = await worker.fetch(new Request('https://physproof.thisness.us' + r), env, ctx);
    const buf = Buffer.from(await res.arrayBuffer());
    result[r] = { status: res.status, type: res.headers.get('content-type'), cache: res.headers.get('cache-control'),
      len: buf.length, sha256: createHash('sha256').update(buf).digest('hex') };
  } catch (e) { result[r] = { error: String(e && e.message || e).slice(0, 200) }; }
}
process.stdout.write(JSON.stringify(result, null, 1) + '\n');
console.error(Object.keys(result).length + ' routes from ' + path.relative(process.cwd(), bundle));

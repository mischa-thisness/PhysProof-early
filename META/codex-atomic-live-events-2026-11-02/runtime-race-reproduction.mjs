// Read-only reproduction against the exact predecessor handler. The barrier
// forces both requests to read the same KV value before either writes it.
// This demonstrates a possible lost-update mechanism, not the production
// cause of any particular missing archived event.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';

const base = '4cee15d68151a8a7290cf94b5095858c4ecca05b';
const root = fileURLToPath(new URL('../../', import.meta.url));
const routeUrl = new URL('../../dashboard/src/api/routes.js', import.meta.url);
const source = execFileSync('git', ['show', base + ':dashboard/src/api/routes.js'], { cwd: root, encoding: 'utf8' });
const rewritten = source.replace(/from (['"])(\.[^'"]+)\1/g, (_, quote, path) => 'from ' + quote + new URL(path, routeUrl).href + quote);
const { handleApiRequest } = await import('data:text/javascript;base64,' + Buffer.from(rewritten).toString('base64'));

async function collision(ids, messages) {
  const values = new Map();
  let reads = 0, release;
  const gate = new Promise(resolve => { release = resolve; });
  const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
    async get(key, type) {
      const value = values.get(key) ?? null;
      const result = type === 'json' && value !== null ? JSON.parse(value) : value;
      if (key === 'events') { if (++reads === 2) release(); await gate; }
      return result;
    },
    async put(key, value) { values.set(key, value); },
  } };
  const responses = await Promise.all(ids.map((id, i) => {
    const url = new URL('https://example.test/api/event');
    const body = { event_id: id, type: 'insight', message: messages[i], target: 'race',
      session_id: '1028', investigation_id: 'atomic-live-events', agent: 'Codex test', timestamp: '2026-11-02T19:00:00Z' };
    return handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body: JSON.stringify(body) }), env, url.pathname, url);
  }));
  return { statuses: responses.map(r => r.status), replies: await Promise.all(responses.map(r => r.json())), retained: JSON.parse(values.get('events')) };
}

const distinct = await collision(['distinct-a', 'distinct-b'], ['a', 'b']);
assert.deepEqual(distinct.statuses, [200, 200]);
assert.equal(distinct.retained.length, 1);
const conflict = await collision(['same-id', 'same-id'], ['original', 'changed']);
assert.deepEqual(conflict.statuses, [200, 200]);
assert.equal(conflict.retained.length, 1);
console.log(JSON.stringify({ base, routes_sha256: createHash('sha256').update(source).digest('hex'),
  distinct: { statuses: distinct.statuses, retained_ids: distinct.retained.map(e => e.event_id) },
  conflict: { statuses: conflict.statuses, retained_messages: conflict.retained.map(e => e.message) },
  result: 'Reproduced: both accepted, only one retained; conflicting identities both accepted.' }, null, 2));

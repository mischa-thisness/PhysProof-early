import assert from 'node:assert/strict';
import { handleApiRequest } from '../dashboard/src/api/routes.js';

const stored = new Map();
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { stored.set(k, v); },
  async get(k, type) { const v = stored.get(k); return type === 'json' && v ? JSON.parse(v) : v || null; },
} };
const universe = { energy: { total_proofs: 0, est_joules_per_proof: 0 }, computed_at: 'fixture' };
const url = new URL('https://example.test/api/sync');
const response = await handleApiRequest(new Request(url, { method: 'POST', headers: { 'X-Sync-Key': 'test-only' }, body: JSON.stringify({ sorry_db: { stats: { done: 0 } }, universe_metrics: universe }) }), env, url.pathname, url);
assert.equal(response.status, 200);
assert.deepEqual(JSON.parse(stored.get('universe-metrics') || 'null'), universe);
console.log('PASS /api/sync stores the universe snapshot with state, including zero values');

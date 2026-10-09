import assert from 'node:assert/strict';
import vm from 'node:vm';
import { CLIENT_APP_JS } from '../dashboard/src/html/client-app.js';

const declarations = CLIENT_APP_JS.slice(CLIENT_APP_JS.indexOf('var heartbeatsData ='), CLIENT_APP_JS.indexOf('var heartbeatsRetryAt =') + 'var heartbeatsRetryAt = 0;'.length);
const loader = CLIENT_APP_JS.slice(CLIENT_APP_JS.indexOf('function fetchHeartbeats('), CLIENT_APP_JS.indexOf('function renderHeartbeatsPanel('));
const fixture = { entries: [{ label: '1', body_md: 'A reflection.' }], count: 1 };
let now = 100000;
const elements = { 'hb-scroll': { innerHTML: 'Loading heartbeats...' }, 'hb-lastgen': { textContent: '' } };
let request, calls = 0, timeout;
const ctx = vm.createContext({
  Date: { now: () => now }, AbortController, Promise,
  setTimeout: fn => { timeout = fn; return 1; }, clearTimeout() {},
  console: { warn() {} }, refreshHeartbeatsPill() {},
  document: { getElementById: id => elements[id] },
  fetch: (url, options) => {
    calls++;
    return new Promise((resolve, reject) => {
      request = { resolve, reject };
      options.signal.addEventListener('abort', () => reject(new Error('Aborted')));
    });
  },
});
vm.runInContext(declarations + loader, ctx);
let a, b;
const first = ctx.fetchHeartbeats(d => { a = d; });
const concurrent = ctx.fetchHeartbeats(d => { b = d; });
assert.equal(calls, 1);
request.resolve({ ok: true, json: async () => fixture });
await Promise.all([first, concurrent]);
assert.equal(a, fixture); assert.equal(b, fixture);
ctx.fetchHeartbeats(() => {}); assert.equal(calls, 1, 'fresh cache avoids another request');

now += 61000;
let cached;
const refresh = ctx.fetchHeartbeats(d => { cached = d; });
assert.equal(cached, fixture, 'stale reflections remain visible while refreshing');
request.reject(new Error('Offline'));
await refresh;
assert.match(elements['hb-lastgen'].textContent, /saved reflections/);

ctx.heartbeatsData = null; ctx.heartbeatsRetryAt = 0;
const hung = ctx.fetchHeartbeats(() => assert.fail('timeout cannot report success'));
timeout(); await hung;
assert.match(elements['hb-scroll'].innerHTML, /Retry heartbeats/);
assert.equal(ctx.heartbeatsPromise, null, 'timeout releases the in-flight request');
ctx.heartbeatsRetryAt = 0;
const retry = ctx.fetchHeartbeats(d => { a = d; });
request.resolve({ ok: true, json: async () => fixture }); await retry;
assert.equal(a, fixture);
console.log('PASS: production heartbeat initialization, concurrent subscribers, cache, failed refresh, timeout and retry');

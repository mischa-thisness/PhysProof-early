import assert from 'node:assert/strict';
import { createStore, fromURL } from '../dashboard/src/atlas/state.js';

const writes = [];
globalThis.location = { pathname: '/atlas', hash: '', search: '' };
globalThis.history = {
  pushState: (state, _, url) => writes.push({ push: true, state, url }),
  replaceState: (state, _, url) => writes.push({ push: false, state, url }),
};
const store = createStore(fromURL(''));
store.set({ focus: 'r:operators' });
assert.equal(writes.length, 1);
assert.equal(writes[0].push, true);
store.set({ v: '12,34,0.5' });
assert.equal(writes.length, 1, 'ordinary camera changes are debounced');
store.flush();
assert.equal(writes.length, 2, 'explicit navigation writes before returning');
assert.equal(fromURL(writes[1].url.split('?')[1]).v, '12,34,0.5');
store.set({ v: '50,50,1' });
// A restoring subscriber may itself publish state. None of it should rewrite
// browser history, including an older queued camera update.
store.subscribe((s, keys) => { if (keys.includes('focus')) store.set({ zone: 'BEDROCK/0' }); });
store.restore({ ...store.snapshot(), focus: null, v: '0,0,1' });
await new Promise((r) => setTimeout(r, 350));
assert.equal(writes.length, 2, 'Back/Forward restoration produces no delayed URL write');
assert.equal(store.get().v, '0,0,1');
console.log('PASS: focus history, debounced camera, immediate fit persistence and silent Back/Forward restoration');

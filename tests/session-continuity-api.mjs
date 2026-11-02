import assert from 'node:assert/strict';
import { handleApiRequest } from '../dashboard/src/api/routes.js';
import { createLiveEventFixture } from './live-event-store.mjs';

const stored = new Map(); let writes = 0;
const env = { SYNC_KEY: 'test-only', PHYSPROOF: {
  async put(k, v) { writes++; stored.set(k, v); },
  async get(k, type) { const v = stored.get(k); return type === 'json' && v ? JSON.parse(v) : v || null; },
} };
const liveEvents = await createLiveEventFixture();
env.LIVE_EVENTS = liveEvents.namespace;
try {
async function request(path, body, key = 'test-only') {
  const url = new URL(path, 'https://example.test');
  const init = body === undefined ? {} : { method: 'POST', headers: { 'X-Sync-Key': key }, body: JSON.stringify(body) };
  return handleApiRequest(new Request(url, init), env, url.pathname, url);
}
let response = await request('/api/session-continuity');
assert.equal(response?.status, 503, 'missing continuity report is explicitly unavailable');
const capsule = {schema_version:1,id:'capsule',kind:'session',recorded_at:'2026-10-04T21:00:00Z',author:'codex',session_id:'916',
 title:'Observed',outcome:'Checked',changes:['Added records'],uncertainty:'Publication unknown',next_decision:'Verify',evidence:[{label:'record',path:'JOURNAL/session-916.md'}]};
const report = {schema_version:1,generated_at:'2026-10-04T21:00:00Z',source_revision:'a'.repeat(40),sessions:{'916':capsule},investigations:[],followups:[],decisions:[],events:[],warnings:[]};
response=await request('/api/sync',{session_continuity:report},'wrong');assert.equal(response.status,401);assert.equal(writes,0);
response=await request('/api/sync',{session_continuity:report});assert.equal(response.status,200);
assert.deepEqual(await (await request('/api/session-continuity')).json(),report);
await request('/api/sync',{git_hash:'legacy-client'});
assert.deepEqual(JSON.parse(stored.get('session-continuity')),report,'legacy sync must preserve the latest valid report');
for(const bad of [null,{...report,schema_version:2},{...report,sessions:[]},
 {...report,sessions:{'916':{...capsule,evidence:[{label:'private',path:'../../.ssh/id_rsa'}]}}},
 {...report,sessions:{'916':{...capsule,evidence:[{label:'script',url:'javascript:alert(1)'}]}}},
 {...report,events:[{event_id:'bad',type:'note',message:3,timestamp:'2026-10-04T21:00:00Z'}]},
 {...report,events:[{event_id:'bad',type:'note',message:'Observation'}]},
 {...report,sessions:{'916':{...capsule,record_path:'/etc/passwd'}}},
 {...report,followups:[{...capsule,kind:'followup',status:'resolved',summary:'Fixed',subject:{kind:'event',id:'event'},evidence:[]}]}]) {
  const before=writes;response=await request('/api/sync',{git_hash:'must-not-write',session_continuity:bad});
  assert.equal(response.status,400,'invalid nested records rejected');assert.equal(writes,before,'validation happens before every KV write');
  assert.deepEqual(JSON.parse(stored.get('session-continuity')),report);
}
stored.set('session-continuity','{corrupt');assert.equal((await request('/api/session-continuity')).status,503);
const event={event_id:'event-one',session_id:'916',investigation_id:'continuity',agent:'codex',type:'note',target:'same',message:'Observed state',timestamp:'2026-10-04T21:00:00Z'};
assert.equal((await request('/api/event',event)).status,200);
assert.equal((await request('/api/event',event)).status,200);
assert.equal((await (await request('/api/events')).json()).length,1,'retry keeps one event by stable ID');
assert.equal((await request('/api/event',{...event,event_id:'event-two',session_id:'917'})).status,200);
assert.equal((await (await request('/api/events')).json()).length,2,'same text in different explicit events is not deduplicated');
const before=writes;assert.equal((await request('/api/event',{...event,message:'Different content'})).status,409);
assert.equal(writes,before,'identity conflict never overwrites an event');
for (const [label, original, changed] of [
  ['long message', {...event, message:'x'.repeat(2100)+'A'}, {...event, message:'x'.repeat(2100)+'B'}],
  ['long target', {...event, target:'x'.repeat(150)+'A'}, {...event, target:'x'.repeat(150)+'B'}],
  ['hypothesis promotion', {...event, type:'insight', message:'[hypothesis] Same'}, {...event, type:'hypothesis', message:'Same'}],
  ['nested received_at', {...event, details:{received_at:'one'}}, {...event, details:{received_at:'two'}}],
]) {
  const id='identity-'+label.replaceAll(' ','-');
  assert.equal((await request('/api/event',{...original,event_id:id})).status,200);
  const before=writes;
  assert.equal((await request('/api/event',{...original,event_id:id})).status,200,'exact original retry accepted');
  assert.equal(writes,before,'exact original retry does not write');
  assert.equal((await request('/api/event',{...changed,event_id:id})).status,409,label+' must not hide changed original identity');
  assert.equal(writes,before,'changed original identity never writes');
}
assert.equal((await request('/api/event',{...event,event_id:'../../bad'})).status,400);
for(const bad of [{...event,event_id:'invalid-number',message:42},{...event,event_id:'invalid-object',message:{}},
 {...event,event_id:'bad-target',target:17},{...event,event_id:'bad-time',timestamp:'yesterday'},
 {...event,event_id:'impossible-day',timestamp:'2026-02-30T21:00:00Z'},
 {type:'insight',message:42},{type:'insight',message:{}}]) {
  const before=writes;assert.equal((await request('/api/event',bad)).status,400,'malformed text/metadata rejected before transformations');
  assert.equal(writes,before);
}
console.log('PASS continuity API: missing/invalid reports, nested safe evidence, pre-write validation, legacy preservation, stable IDs and identity conflicts');
} finally { await liveEvents.dispose(); }

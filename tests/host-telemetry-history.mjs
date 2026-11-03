import assert from 'node:assert/strict';
import vm from 'node:vm';
import { SURFACE_REFRESH_JS, SURFACE_REFRESH_CSS } from '../dashboard/src/html/surface-refresh.js';

const now = Date.parse('2026-11-02T22:30:00Z');
class Clock extends Date { static now() { return now; } }
const escape = value => String(value).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const body = {innerHTML:'', contains() { return false; }};
const ctx = {Date:Clock, Number, Math, Map, setInterval() {}, esc:escape, currentView:'live',
  document:{getElementById:id => id === 'host-details-body' ? body : null, activeElement:null}};
vm.createContext(ctx);
vm.runInContext(SURFACE_REFRESH_JS, ctx);
const sample = (age, fields={}) => ({sampled_at:new Clock(now-age*1000).toISOString(), ...fields});

const inputs = [sample(0,{cpu_avg:20}), sample(60,{cpu_avg:10}), sample(0,{cpu_avg:30}), sample(-600,{cpu_avg:99}), {sampled_at:'invalid',cpu_avg:70}];
const ordered = ctx.telemetrySamples(inputs,now);
assert.equal(ordered.length,2,'deduplicate timestamps and reject invalid/future clock observations');
assert.equal(ordered[0].cpu_avg,10);
assert.equal(ordered[1].cpu_avg,30,'latest observation for a duplicate timestamp wins');
assert.equal(inputs[0].cpu_avg,20,'normalizing never mutates inputs');
assert.equal(ctx.telemetryState(inputs,now).sample.cpu_avg,30,'latest time, not arrival order, defines current sample');
assert.equal(ctx.telemetryState([sample(-600)],now).state,'unavailable','future timestamps cannot claim freshness');
assert.equal(ctx.telemetryState([sample(400),sample(-600)],now).state,'unavailable');
assert.equal(ctx.telemetryState([{sampled_at:sample(400).sampled_at,received_at:sample(0).sampled_at}],now).state,'unavailable','late delivery does not renew collection time');
assert.equal(ctx.telemetryWindow(ordered),'1m 0s history · 2 samples');
assert.equal(ctx.telemetryTrend([sample(30,{mem_avail_gb:4}),sample(0,{mem_avail_gb:6})],'mem_avail_gb','GiB'),'↑ 2.0 GiB across window');
assert.equal(ctx.telemetryTrend([sample(30,{mem_avail_gb:4}),sample(0,{mem_avail_gb:null})],'mem_avail_gb','GiB'),'Trend unavailable');
assert.equal(ctx.telemetryTrend([sample(30,{mem_avail_gb:0}),sample(0,{mem_avail_gb:0})],'mem_avail_gb','GiB'),'Steady across window','zero remains a valid measurement');

const lines = [{key:'cpu_avg',label:'CPU',unit:'%',className:'host-line-primary'}];
const path = ctx.telemetrySpark([sample(180,{cpu_avg:0}),sample(150,{cpu_avg:null}),sample(120,{cpu_avg:50}),sample(0,{cpu_avg:100})],lines,100,'CPU');
assert.match(path,/M2\.0,36\.0 M100\.7,20\.0 M298\.0,4\.0/,'missing values and long time gaps split paths; elapsed time fixes x positions');
assert.doesNotMatch(path,/(?:NaN|Infinity)/);
assert.match(ctx.telemetrySpark([sample(0,{cpu_avg:null})],lines,100,'CPU'),/History unavailable/);
assert.match(ctx.telemetrySpark([sample(0,{cpu_avg:0})],lines,100,'CPU'),/M150\.0,36\.0/,'a single observation is a point');
assert.match(ctx.telemetryChart([{lean_rss_gb:5.2}],'lean_rss_gb','Lean RAM · GiB'),/0–5\.2<\/figcaption>/,'a fractional scale ceiling retains its measured precision');
assert.match(ctx.telemetryChart([{cpu_avg:42}],'cpu_avg','CPU %',100),/0–100<\/figcaption>/,'integer scale ceilings remain compact');

ctx.appData={sysmetrics:[sample(30,{cpu_avg:0,mem_avail_gb:20,disk_read_mbs:0,disk_write_mbs:0}),sample(0,{
  cpu_avg:40,cpu_count:16,mem_avail_gb:18,mem_total_gb:64,disk_read_mbs:10,disk_write_mbs:2,
  disk_free_gb:220,disk_total_gb:1000,disk_used_gb:780,lean_count:3,lean_rss_gb:5.12,
  lake_building:true,build_completed:42,build_total:100,build_elapsed_s:90,
  lake_procs:[{module:'PhysProof.Example<script>',elapsed_s:90}],lean_procs:[{module:'PhysProof.Example<script>',rss_mb:2048,elapsed_s:20}]
})]};
const html=ctx.renderTelemetryHeader();
assert.equal((html.match(/<article class="host-instrument/g)||[]).length,4);
assert.match(html,/Build observed/);
assert.match(html,/aria-valuenow="42"/);
assert.match(html,/title="42 \/ 100 jobs reported · 1m 30s elapsed"/,'compact progress retains an exact hover description');
assert.match(html,/42 \/ 100 jobs reported/);
assert.match(html,/Sample mean 20\.0 %/,'summary describes available sample values');
assert.match(html,/220\.0 GiB free/);
assert.match(html,/PhysProof.Example&lt;script&gt;/);
assert.doesNotMatch(html,/<script>/);
assert.equal((html.match(/<button /g)||[]).length,1,'sole header action keeps modal focus and old browser selectors stable');
ctx.renderTelemetryDetails();
assert.match(body.innerHTML,/latest 60 observations/);
assert.match(body.innerHTML,/Free drive capacity/);
assert.match(body.innerHTML,/up to eight of each kind/);
assert.match(body.innerHTML,/2\.0 MiB\/s/);
assert.match(body.innerHTML,/2048\.0 MiB/);
assert.doesNotMatch(body.innerHTML,/<script>/);

ctx.appData.sysmetrics=[sample(0,{disk_read_mbs:0,disk_write_mbs:null})];
assert.match(ctx.renderTelemetryHeader(),/<small>R<\/small> 0\.0/,'compact readout preserves a measured zero');
assert.match(ctx.renderTelemetryHeader(),/title="Write unavailable">—/,'one missing I\/O value remains explicitly unavailable');
assert.doesNotMatch(ctx.renderTelemetryHeader(),/Unavailable<small> (?:compilers|GiB available)/,'missing metrics omit misleading units and fit compact cards');

ctx.appData.sysmetrics=[sample(90,{lake_building:true,lean_count:3,build_completed:10,build_total:20})];
assert.match(ctx.renderTelemetryHeader(),/Last observation/);
assert.match(ctx.renderTelemetryHeader(),/current machine activity is unknown/);
assert.doesNotMatch(ctx.renderTelemetryHeader(),/role="progressbar"/,'stale samples cannot claim current progress');
ctx.appData.sysmetrics=[sample(0,{lake_building:true,build_completed:30,build_total:20})];
assert.doesNotMatch(ctx.renderTelemetryHeader(),/role="progressbar"/,'inconsistent job counts do not become percentages');
ctx.appData.sysmetrics=[];
assert.match(ctx.renderTelemetryHeader(),/Waiting for a timestamped machine sample/);
assert.doesNotMatch(ctx.renderTelemetryHeader(),/(?:NaN|Infinity)/);
assert.match(SURFACE_REFRESH_CSS,/\.sc-live \.host-observatory\{display:flex/);
console.log('PASS: timestamp order/deduplication/future rejection, exact history span, null/zero trends, time-scaled gap paths, build status boundaries, HTML escaping, four instruments, historical modal.');

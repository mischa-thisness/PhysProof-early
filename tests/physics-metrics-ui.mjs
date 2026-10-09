import assert from 'node:assert/strict';
import vm from 'node:vm';
import { PHYSICS_METRICS_JS } from '../dashboard/src/html/physics-metrics.js';

const c = vm.createContext({ esc: s => String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;') });
vm.runInContext(PHYSICS_METRICS_JS,c);
assert.equal(c.pmEnergyValue(45,3,{session_count:10,total_proofs:2}),.675);
for (const bad of [-1,NaN,Infinity,null]) assert.equal(c.pmEnergyValue(bad,3,{session_count:10,total_proofs:2}),null);
assert.equal(c.pmEnergyValue(45,3,{session_count:10,total_proofs:0}),null);
assert.equal(c.pmThresholdCount({dependent_histogram:{0:10,1:5,5:3,7:2}},5),5);
assert.equal(c.pmThresholdCount({dependent_histogram:{0:10,1:5,5:3,7:2}},6),2);
assert.equal(c.pmThresholdCount({},5),null);
assert.equal(c.pmEntropy([0,0,3,3,3,3]),2);
assert.equal(c.pmEntropy([0,0]),null);
assert.match(c.pmSource('Analysis/Test.lean','<script>'),/PhysProof%2FAnalysis%2FTest.lean/);
assert.doesNotMatch(c.pmSource('Analysis/Test.lean','<script>'),/<script>/);
assert.equal(c.pmSource('','Unknown'), 'Unknown');
for (const fn of ['pmSpectral','pmSpectralSpread','pmDependents','pmCompression','pmEnergy']) {
  assert.match(c[fn](null),/id="pm-title"/);
  assert.doesNotMatch(c[fn](null),/NaN|Infinity/);
}
assert.match(c.renderPhysicsStats(null),/Snapshot unavailable/);
const h=c.renderPhysicsStats({spectral:{component_count:2,spectral_gap:3,von_neumann_entropy:2,effective_modes:4},energy:{}});
assert.match(h,/components/);
assert.match(h,/effective modes/);
assert.match(h,/Unmetered/);
assert.doesNotMatch(h,/energy \/ proof|classical|K \/ decl/);
console.log('PASS: physics report calculations, unknown states, literal labels, and source-link escaping');

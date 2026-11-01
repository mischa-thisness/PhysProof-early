#!/usr/bin/env node
import assert from 'node:assert/strict';
import { graphFileHref } from '../dashboard/src/atlas/ui/inspect.js';

const paths = [
  'PhysProof/Combinatorics/PlaneColoring/Basic.lean',
  'PhysProof/Analysis/UnboundedOperator/Basic.lean',
  'PhysProof/Wheeler/Basic.lean',
  'PhysProof/Computable/HydrogenDiracEnclosure.lean',
  'PhysProof/Validation/ParticlePhysics/HydrogenDiracEnclosure.lean',
  'PhysProof/Example/Space and # λ.lean',
];
const links = paths.map(graphFileHref);
assert.equal(new Set(links).size, paths.length, 'same basenames must retain distinct identities');
for (let i = 0; i < links.length; i++) {
  assert.match(links[i], /^\/#node:/);
  assert.equal(decodeURIComponent(links[i].slice('/#node:'.length)), paths[i]);
  assert.equal(links[i].split('#').length, 2, 'path characters cannot alter the fragment boundary');
}
console.log(`PASS ${paths.length} exact graph-file links including colliding basenames and reserved characters`);

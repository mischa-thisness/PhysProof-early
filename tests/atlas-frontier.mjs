#!/usr/bin/env node
// Regression: declaration kind does not establish its kernel axiom closure.
import assert from 'node:assert/strict';
import { computeFrontier, frontierCount } from '../dashboard/src/atlas/graph/traverse.js';
import { STATUS, TRUST } from '../dashboard/src/atlas/data/format.js';

let checks = 0;
function fixture(status = STATUS.DEF, trust = TRUST.KERNEL_PURE) {
  return { N: 2, nDecl: 2, S: {
    STAT: [STATUS.SORRY_OPEN, status], TRST: [TRUST.SORRY, trust],
    EOFF: [0, 1, 1], ETGT: [1],
  } };
}
function candidate(atlas, expected, label) {
  const mask = computeFrontier(atlas);
  assert.equal(mask[0], expected, label);
  assert.equal(frontierCount(mask), expected, label + ' count');
  checks++;
}

for (const status of [STATUS.KERNEL_PURE, STATUS.DEF, STATUS.STRUCTURE, STATUS.INSTANCE, STATUS.OPAQUE, STATUS.OTHER]) {
  candidate(fixture(status), 1, `eligible status ${status} with known pure closure`);
  for (const trust of [TRUST.MATHLIB_DEBT, TRUST.PHYSICS_STANDARD, TRUST.PHYSICS_EXTENDED,
    TRUST.PLACEHOLDER, TRUST.COMPILER_TRUSTED, TRUST.SORRY, TRUST.UNSTRATIFIED, TRUST.UNCENSUSED, undefined]) {
    const atlas = fixture(status); atlas.S.TRST[1] = trust;
    candidate(atlas, 0, `status ${status} must not conceal closure ${trust}`);
  }
}
for (const status of [STATUS.AXIOM, STATUS.SORRY_PERMANENT, STATUS.CONDITIONAL_FORM, STATUS.UNCENSUSED, 254]) {
  candidate(fixture(status), 0, `ineligible prerequisite status ${status} stays excluded`);
}
for (const section of ['STAT', 'TRST', 'EOFF', 'ETGT']) {
  const atlas = fixture(); delete atlas.S[section];
  candidate(atlas, 0, `missing ${section} fails closed`);
}
for (const section of ['STAT', 'TRST', 'EOFF']) {
  const atlas = fixture(); atlas.S[section] = [];
  candidate(atlas, 0, `truncated ${section} fails closed`);
}
for (const target of [-1, 2, 999, undefined, 0.5]) {
  const atlas = fixture(); atlas.S.ETGT[0] = target;
  candidate(atlas, 0, `invalid dependency target ${target} fails closed`);
}
for (const offsets of [[0, 2, 2], [1, 0, 1], [-1, 0, 1], [undefined, 1, 1], [0, 0.5, 1], [1, 1, 1], [0, 0, 0]]) {
  const atlas = fixture(); atlas.S.EOFF = offsets;
  candidate(atlas, 0, `malformed offsets ${offsets} fail closed`);
}
for (const trust of [TRUST.UNCENSUSED, undefined, -1, 100]) {
  const atlas = fixture(); atlas.S.TRST[0] = trust;
  candidate(atlas, 0, `unknown candidate closure ${trust} fails closed`);
}
for (const status of [STATUS.SORRY_OPEN, STATUS.CARRIES_AXIOM, STATUS.SORRY_TAINTED,
  STATUS.AXIOM_DISCHARGED, STATUS.CONDITIONAL_FORM, STATUS.VACUOUS, STATUS.COMPILER_TRUSTED,
  STATUS.UNCENSUSED]) {
  const atlas = fixture(); atlas.S.STAT[0] = status; atlas.S.EOFF = [0, 0, 0]; atlas.S.ETGT = [];
  candidate(atlas, +(status === STATUS.SORRY_OPEN || status === STATUS.CARRIES_AXIOM),
    `zero-edge candidate rule for status ${status}`);
}
const mixed = fixture();
mixed.N = mixed.nDecl = 3;
mixed.S.STAT.push(STATUS.STRUCTURE); mixed.S.TRST.push(TRUST.SORRY);
mixed.S.EOFF = [0, 2, 2, 2]; mixed.S.ETGT = [1, 2];
candidate(mixed, 0, 'one nonpure dependency blocks a mixed prerequisite set');
const bedrock = fixture();
bedrock.N = 3; bedrock.S.STAT.push(STATUS.BEDROCK_STAR); bedrock.S.TRST.push(TRUST.KERNEL_PURE);
bedrock.S.EOFF = [0, 1, 1, 1];
candidate(bedrock, 1, 'valid empty bedrock row preserves a pure prerequisite candidate');
bedrock.S.EOFF = [0, 1, 1, 2]; bedrock.S.ETGT = [1, 0];
candidate(bedrock, 0, 'internal graph cannot carry outgoing bedrock edges');
console.log(`PASS ${checks} frontier closure, malformed evidence and zero-edge cases`);

#!/usr/bin/env node
// The Proof Atlas gzip budget is written in three places: the builder's
// GZ_BUDGET, graph-audit's error threshold and the deploy script's Layer 4
// size probe. They measure different bytes (emitted gz, manifest gzBytes,
// served transfer) against one limit, so only the thresholds must agree; a
// raise that misses one copy would block or wave through a deploy on its own.
// Reads the three files as text and runs none of them. Refactoring a copy into
// a shared constant needs a matching change to its pattern below.
//
//   node tests/atlas-budget-agreement.mjs          # this checkout
//   node tests/atlas-budget-agreement.mjs ROOT     # another tree (mutant control)
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = process.argv[2] || join(dirname(fileURLToPath(import.meta.url)), '..');

// An integer literal or a product of them: `1048576`, `1024 * 1024`.
const NUM = String.raw`\d[\d_]*(?:\s*\*\s*\d[\d_]*)*`;
const value = expr => expr.split('*').reduce((n, f) => n * Number(f.trim().replaceAll('_', '')), 1);

const SOURCES = [
  ['scripts/build-proof-atlas.py', new RegExp(String.raw`^GZ_BUDGET\s*=\s*(${NUM})\s*$`, 'gm')],
  // The error threshold, not any other gz comparison graph-audit may grow.
  ['scripts/graph-audit.py', new RegExp(String.raw`isinstance\(gz,\s*int\)\s+and\s+gz\s*>\s*(${NUM})`, 'g')],
  ['scripts/deploy-dashboard.sh', /\$\{ATLAS_LEN(?::-0)?\}"?\s+-le\s+(\d+)/g],
];

let fails = 0;
const found = [];
for (const [file, re] of SOURCES) {
  let text;
  try { text = readFileSync(join(ROOT, file), 'utf8'); }
  catch (e) { fails++; console.log(`  FAIL ${file}: cannot read (${e.code})`); continue; }
  const values = [...text.matchAll(re)].map(m => value(m[1]));
  if (!values.length) { fails++; console.log(`  FAIL ${file}: budget threshold not found (/${re.source}/)`); continue; }
  for (const v of values) found.push([file, v]);
}
// No copy is the reference: when they disagree, any one of them may be stale.
const distinct = [...new Set(found.map(([, v]) => v))];
for (const [file, v] of found) console.log(`  ${distinct.length === 1 ? 'ok  ' : '    '} ${file}: ${v} bytes`);
if (distinct.length > 1) { fails++; console.log(`  FAIL the copies disagree: ${distinct.join(' vs ')} bytes`); }
if (fails) {
  console.log(`atlas budget agreement: ${fails} failure(s); all three copies must state one threshold`);
  process.exit(1);
}
console.log(`PASS: atlas gzip budget agrees in all ${found.length} places (${distinct[0]} bytes = ${distinct[0] / 1024} KiB)`);

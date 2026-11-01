// Reproduce the frontier delta against the immutable public Atlas payload.
// Usage: node META/atlas-frontier-truthfulness-2026-11-01/audit-public.mjs [artifact-directory]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { buildAtlas } from '../../dashboard/src/atlas/data/loader.js';
import { computeFrontier, frontierCount } from '../../dashboard/src/atlas/graph/traverse.js';
import { STATUS_NAMES, TRUST } from '../../dashboard/src/atlas/data/format.js';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '../..');
const dir = path.resolve(process.argv[2] || path.join(here, 'public-atlas'));
const manifest = JSON.parse(fs.readFileSync(path.join(dir, 'manifest.json'), 'utf8'));
const bytes = fs.readFileSync(path.join(dir, `atlas-${manifest.hash}.bin`));
const atlas = buildAtlas(manifest, bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
const base = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd';
const oldSource = execFileSync('git', ['show', base + ':dashboard/src/atlas/graph/traverse.js'], { cwd: root, encoding: 'utf8' })
  .replace("'../data/format.js'", JSON.stringify(pathToFileURL(path.join(root, 'dashboard/src/atlas/data/format.js')).href));
const before = await import('data:text/javascript;base64,' + Buffer.from(oldSource).toString('base64'));
const oldMask = before.computeFrontier(atlas), newMask = computeFrontier(atlas);
const removed = [];
for (let i = 0; i < atlas.nDecl; i++) {
  if (!oldMask[i] || newMask[i]) continue;
  const blockedBy = [];
  for (let e = atlas.S.EOFF[i]; e < atlas.S.EOFF[i + 1]; e++) {
    const t = atlas.S.ETGT[e];
    if (atlas.S.TRST[t] !== TRUST.KERNEL_PURE) blockedBy.push({
      name: atlas.str(atlas.S.NAME[t]), status: STATUS_NAMES[atlas.S.STAT[t]], trust: atlas.S.TRST[t],
    });
  }
  removed.push({ name: atlas.str(atlas.S.NAME[i]), status: STATUS_NAMES[atlas.S.STAT[i]], blockedBy });
}
console.log(JSON.stringify({ base, publicHash: manifest.hash, sourceRevision: manifest.sources.gitHead,
  binarySha256: createHash('sha256').update(bytes).digest('hex'), counts: manifest.counts,
  oldCandidates: frontierCount(oldMask), newCandidates: frontierCount(newMask), removed,
  interpretation: 'Candidate selection over recorded direct project-reference dependencies; not proof feasibility or complete logical prerequisites.' }, null, 2));

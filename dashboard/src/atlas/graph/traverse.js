// Proof Atlas — BFS over the CSR graphs → highlight masks.
//
// ancestry(i): everything node i rests on (forward CSR: EOFF/ETGT, "what a
// proof mentions"), plus the bedrock stars/plates it cites directly.
// descendants(i): everything resting on i (reverse CSR).
// Both return {mask: Uint8Array(N), depthOf: Int16Array(N) (-1 = untouched),
// count, maxDepth, touchedStars}. Mask weights: 255 = the node itself,
// 200 = touched, 0 = untouched. ≤ 2 ms at 10k nodes.

export function bfs(atlas, start, dir, opts) {
  opts = opts || {};
  const N = atlas.N;
  const S = atlas.S;
  const off = dir === 'down' ? atlas.rev.off : S.EOFF;
  const tgt = dir === 'down' ? atlas.rev.tgt : S.ETGT;
  const mask = new Uint8Array(N);
  const depthOf = new Int16Array(N).fill(-1);
  const queue = new Int32Array(N);
  let head = 0, tail = 0, count = 0, maxDepth = 0;
  const limit = opts.limit || N;
  const push = (i, d) => { if (depthOf[i] >= 0) return; depthOf[i] = d; mask[i] = i === start ? 255 : 200; queue[tail++] = i; count++; if (d > maxDepth) maxDepth = d; };
  push(start, 0);
  while (head < tail && count < limit) {
    const i = queue[head++];
    const d = depthOf[i] + 1;
    for (let j = off[i]; j < off[i + 1]; j++) push(tgt[j], d);
  }
  const touchedStars = [];
  if (dir === 'up') {
    // bedrock stars/plates cited by any touched decl
    for (let q = 0; q < tail; q++) {
      const i = queue[q];
      if (i >= atlas.nDecl) continue;
      for (let j = S.SOFF[i]; j < S.SOFF[i + 1]; j++) {
        const t = S.STGT[j];
        if (mask[t] === 0) { mask[t] = 160; depthOf[t] = depthOf[i] + 1; touchedStars.push(t); }
      }
    }
  } else if (start >= atlas.nDecl) {
    // starting from a star: everything citing it (srev) then their descendants
    for (let j = atlas.srev.off[start]; j < atlas.srev.off[start + 1]; j++) push(atlas.srev.tgt[j], 1);
    while (head < tail && count < limit) {
      const i = queue[head++];
      const d = depthOf[i] + 1;
      for (let j = off[i]; j < off[i + 1]; j++) push(tgt[j], d);
    }
  }
  return { mask, depthOf, count, maxDepth, touchedStars, order: queue.subarray(0, tail) };
}

export function ancestry(atlas, i, opts) { return bfs(atlas, i, 'up', opts); }
export function descendants(atlas, i, opts) { return bfs(atlas, i, 'down', opts); }

// Mask for a whole module / region (all its decls lit).
export function moduleMask(atlas, m) {
  const mask = new Uint8Array(atlas.N);
  const S = atlas.S;
  for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) mask[i] = 230;
  return { mask, count: S.MOFF[m + 1] - S.MOFF[m] };
}
export function regionMask(atlas, r) {
  const mask = new Uint8Array(atlas.N);
  const S = atlas.S;
  let count = 0;
  for (let i = 0; i < atlas.nDecl; i++) if (S.REGN[i] === r) { mask[i] = 230; count++; }
  return { mask, count };
}
// Modules touched by a mask (distinct MODL of lit decls).
export function modulesTouched(atlas, mask) {
  const seen = new Set();
  for (let i = 0; i < atlas.nDecl; i++) if (mask[i]) seen.add(atlas.S.MODL[i]);
  return seen;
}
// Neighbours of i sorted by fan-in desc (for the inspect lists / ↑↓ jumps).
export function sortedNeighbours(atlas, i, dir, limit) {
  const S = atlas.S;
  const off = dir === 'down' ? atlas.rev.off : S.EOFF;
  const tgt = dir === 'down' ? atlas.rev.tgt : S.ETGT;
  const out = [];
  for (let j = off[i]; j < off[i + 1]; j++) out.push(tgt[j]);
  out.sort((a, b) => S.FANI[b] - S.FANI[a] || a - b);
  return limit ? out.slice(0, limit) : out;
}

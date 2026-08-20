// Proof Atlas — BFS over the CSR graphs → highlight masks.
//
// ancestry(i): everything node i rests on (forward CSR: EOFF/ETGT, "what a
// proof mentions"), plus the bedrock stars/plates it cites directly.
// descendants(i): everything resting on i (reverse CSR).
// Both return {mask: Uint8Array(N), depthOf: Int16Array(N) (-1 = untouched),
// count, maxDepth, touchedStars}. Mask weights: 255 = the node itself,
// 200 = touched, 0 = untouched. ≤ 2 ms at 10k nodes.
//
// computeFrontier(atlas): the "ready to be closed" pass — one sweep over the
// forward CSR, see below.
import { STATUS } from '../data/format.js';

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

// ---------------------------------------------------------------- frontier
// computeFrontier(atlas) → Uint8Array(N), 1 = "closable today".
//
// This is leanblueprint's `can_prove` in PhysProof's vocabulary: a statement is
// on the frontier when it is NOT yet proved from the bedrock alone, but every
// prerequisite it names already IS. Nothing between it and the bedrock is
// missing — only the proof itself.
//
//   frontier(i)  ⇔  status(i) ∉ {KERNEL_PURE, DEF, STRUCTURE, INSTANCE,
//                                OPAQUE, OTHER, bedrock}
//                ∧  every out-edge target is KERNEL_PURE or definition-like
//
// A node with zero dependency edges counts only when it is a genuine open item
// (SORRY_OPEN or an axiom-carrier): a leaf definition is not "ready to close",
// it is already done. Bedrock nodes are excluded — they are the ground, not
// work. One pass over the CSR; O(N + E).
const PURE_LIKE = new Set([STATUS.KERNEL_PURE, STATUS.DEF, STATUS.STRUCTURE, STATUS.INSTANCE, STATUS.OPAQUE, STATUS.OTHER, STATUS.BEDROCK_STAR, STATUS.BEDROCK_PLATE]);
const OPEN_LIKE = new Set([STATUS.SORRY_OPEN, STATUS.SORRY_TAINTED, STATUS.CARRIES_AXIOM, STATUS.AXIOM_DISCHARGED, STATUS.CONDITIONAL_FORM, STATUS.VACUOUS, STATUS.COMPILER_TRUSTED, STATUS.UNCENSUSED]);

export function computeFrontier(atlas) {
  const S = atlas.S, N = atlas.N, nDecl = atlas.nDecl;
  const out = new Uint8Array(N);
  for (let i = 0; i < nDecl; i++) {
    const st = S.STAT[i];
    if (!OPEN_LIKE.has(st)) continue;              // already done, or an axiom by choice
    let allPure = true, deps = 0;
    for (let j = S.EOFF[i]; j < S.EOFF[i + 1]; j++) {
      const t = S.ETGT[j];
      if (t >= N) continue;
      deps++;
      if (!PURE_LIKE.has(S.STAT[t])) { allPure = false; break; }
    }
    if (!allPure) continue;
    if (deps === 0 && !(st === STATUS.SORRY_OPEN || st === STATUS.CARRIES_AXIOM)) continue;
    out[i] = 1;
  }
  return out;
}
export function frontierCount(mask) { let c = 0; for (let i = 0; i < mask.length; i++) if (mask[i]) c++; return c; }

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

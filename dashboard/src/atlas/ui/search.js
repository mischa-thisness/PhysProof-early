// Proof Atlas — search box: declaration / module names, ranked by fan-in
// (modules by declaration count), Enter → focus the top hit.
import { humanise } from '../labels.js';

export function createSearch(input, results, atlas, opts) {
  opts = opts || {};
  const S = atlas.S;
  const onPick = opts.onPick || (() => {});
  let hits = [], active = -1, timer = 0;
  // lower-case haystacks built once
  const declNames = new Array(atlas.N);
  for (let i = 0; i < atlas.N; i++) declNames[i] = atlas.name(i).toLowerCase();
  const modNames = new Array(atlas.M);
  for (let m = 0; m < atlas.M; m++) modNames[m] = atlas.moduleName(m).toLowerCase();

  function query(q) {
    q = q.trim().toLowerCase();
    hits = []; active = -1;
    if (q.length < 2) { render(); return; }
    const terms = q.split(/\s+/);
    const scored = [];
    for (let m = 0; m < atlas.M; m++) {
      const hay = modNames[m]; let ok = true; for (const t of terms) if (hay.indexOf(t) < 0) { ok = false; break; }
      if (ok) scored.push({ kind: 'm', idx: m, score: 50 + Math.log2(1 + S.MCNT[m]) + (hay.endsWith('.' + q) ? 20 : 0) });
    }
    for (let i = 0; i < atlas.N; i++) {
      const hay = declNames[i]; let ok = true; for (const t of terms) if (hay.indexOf(t) < 0) { ok = false; break; }
      if (!ok) continue;
      const short = hay.slice(hay.lastIndexOf('.') + 1);
      let sc = Math.log2(1 + S.FANI[i]) * 2;
      if (short === q) sc += 30; else if (short.startsWith(q)) sc += 12; else if (hay.startsWith(q)) sc += 8;
      if (i >= atlas.nDecl) sc += 3;
      scored.push({ kind: 'd', idx: i, score: sc });
    }
    scored.sort((a, b) => b.score - a.score);
    hits = scored.slice(0, 40);
    render();
  }
  function render() {
    results.innerHTML = '';
    if (!hits.length) { results.hidden = true; input.setAttribute('aria-expanded', 'false'); return; }
    hits.forEach((h, k) => {
      const b = document.createElement('button'); b.type = 'button'; b.className = 'a-hit' + (k === active ? ' is-active' : ''); b.setAttribute('role', 'option');
      const nm = document.createElement('span'); nm.className = 'a-name';
      const meta = document.createElement('span'); meta.className = 'a-meta';
      if (h.kind === 'm') { nm.textContent = atlas.moduleName(h.idx).replace(/^PhysProof\./, ''); meta.textContent = 'file · ' + S.MCNT[h.idx]; }
      else {
        const full = atlas.name(h.idx);
        nm.textContent = full.replace(/^PhysProof\./, '');
        nm.title = humanise(full);
        meta.textContent = (h.idx >= atlas.nDecl ? 'bedrock · ' : '') + 'fan-in ' + S.FANI[h.idx];
      }
      b.append(nm, meta);
      b.addEventListener('click', () => choose(h));
      results.appendChild(b);
    });
    results.hidden = false; input.setAttribute('aria-expanded', 'true');
  }
  function choose(h) { results.hidden = true; input.setAttribute('aria-expanded', 'false'); input.blur(); onPick(h); }
  input.addEventListener('input', () => { clearTimeout(timer); timer = setTimeout(() => query(input.value), 80); });
  input.addEventListener('focus', () => { if (hits.length) { results.hidden = false; input.setAttribute('aria-expanded', 'true'); } });
  input.addEventListener('keydown', (ev) => {
    if (ev.key === 'ArrowDown') { active = Math.min(hits.length - 1, active + 1); render(); ev.preventDefault(); }
    else if (ev.key === 'ArrowUp') { active = Math.max(0, active - 1); render(); ev.preventDefault(); }
    else if (ev.key === 'Enter') { if (hits.length) choose(hits[Math.max(0, active)]); ev.preventDefault(); }
    else if (ev.key === 'Escape') { results.hidden = true; input.setAttribute('aria-expanded', 'false'); input.blur(); }
  });
  document.addEventListener('pointerdown', (ev) => { if (!results.contains(ev.target) && ev.target !== input) { results.hidden = true; input.setAttribute('aria-expanded', 'false'); } });
  return { query, focus: () => { input.focus(); input.select(); }, hits: () => hits };
}

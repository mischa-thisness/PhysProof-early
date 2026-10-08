// Proof Atlas — search box: declaration / module names, ranked by fan-in
// (modules by declaration count), Enter → focus the top hit.
import { humanise } from '../labels.js';

export function createSearch(input, results, atlas, opts) {
  opts = opts || {};
  const S = atlas.S;
  const onPick = opts.onPick || (() => {});
  let hits = [], active = -1, timer = 0, lastQuery = '';
  // lower-case haystacks built once
  const declNames = new Array(atlas.N);
  for (let i = 0; i < atlas.N; i++) declNames[i] = atlas.name(i).toLowerCase();
  const modNames = new Array(atlas.M);
  for (let m = 0; m < atlas.M; m++) modNames[m] = (atlas.moduleName(m) + ' ' + (atlas.manifest.moduleLabels?.[m] || '')).toLowerCase();
  const regNames = Array.from({ length: atlas.R }, (_, r) => (atlas.regionName(r) + ' ' + atlas.regionSlug(r) + ' ' + atlas.regionGloss(r)).toLowerCase());

  function query(q) {
    q = q.trim().toLowerCase();
    lastQuery = q;
    hits = []; active = -1;
    if (q.length < 2) { render(); return; }
    const terms = q.split(/\s+/);
    const scored = [];
    for (let r = 0; r < atlas.R; r++) if (terms.every((t) => regNames[r].includes(t))) scored.push({ kind: 'r', idx: r, score: 85 });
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
    input.removeAttribute('aria-activedescendant');
    if (!hits.length) {
      results.hidden = lastQuery.length < 2; input.setAttribute('aria-expanded', String(!results.hidden));
      if (!results.hidden) { const empty = document.createElement('div'); empty.className = 'a-search-empty'; empty.setAttribute('role', 'status'); empty.textContent = 'No matches. Try a region, a file name or a Lean identifier.'; results.append(empty); }
      return;
    }
    hits.forEach((h, k) => {
      const b = document.createElement('button'); b.type = 'button'; b.className = 'a-hit' + (k === active ? ' is-active' : ''); b.setAttribute('role', 'option');
      b.id = 'atlas-hit-' + k; b.tabIndex = -1; b.setAttribute('aria-selected', String(k === active));
      const nm = document.createElement('span'); nm.className = 'a-name';
      const meta = document.createElement('span'); meta.className = 'a-meta';
      if (h.kind === 'r') { nm.textContent = atlas.regionName(h.idx); meta.textContent = 'region'; }
      else if (h.kind === 'm') { nm.textContent = atlas.manifest.moduleLabels?.[h.idx] || atlas.moduleName(h.idx).replace(/^PhysProof\./, ''); nm.title = atlas.moduleName(h.idx); meta.textContent = 'file · ' + S.MCNT[h.idx]; }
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
    if (active >= 0) { input.setAttribute('aria-activedescendant', 'atlas-hit-' + active); results.children[active]?.scrollIntoView({ block: 'nearest' }); }
  }
  function dismiss() { clearTimeout(timer); results.hidden = true; input.setAttribute('aria-expanded', 'false'); input.removeAttribute('aria-activedescendant'); }
  function choose(h) { dismiss(); input.blur(); onPick(h); }
  input.addEventListener('input', () => { clearTimeout(timer); timer = setTimeout(() => query(input.value), 80); });
  input.addEventListener('focus', () => { if (hits.length) { results.hidden = false; input.setAttribute('aria-expanded', 'true'); } });
  input.addEventListener('keydown', (ev) => {
    // A fast Enter/arrow must use what is in the field, even inside the debounce.
    if (['Enter', 'ArrowDown', 'ArrowUp'].includes(ev.key) && input.value.trim().toLowerCase() !== lastQuery) {
      clearTimeout(timer); query(input.value);
    }
    if (ev.key === 'ArrowDown') { active = Math.min(hits.length - 1, active + 1); render(); ev.preventDefault(); }
    else if (ev.key === 'ArrowUp') { active = Math.max(0, active - 1); render(); ev.preventDefault(); }
    else if (ev.key === 'Enter') { if (hits.length) choose(hits[Math.max(0, active)]); ev.preventDefault(); }
    else if (ev.key === 'Escape') { dismiss(); ev.preventDefault(); ev.stopPropagation(); input.blur(); }
  });
  document.addEventListener('pointerdown', (ev) => { if (!results.contains(ev.target) && ev.target !== input) dismiss(); });
  return { query, focus: () => { input.focus(); input.select(); }, hits: () => hits };
}

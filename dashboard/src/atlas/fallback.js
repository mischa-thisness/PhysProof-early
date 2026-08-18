// Proof Atlas — no-WebGL2 / no-data fallback: a DOM outline of continents →
// files → honesty tallies with PPLeanRefs links (≥ 200 chars, explanatory
// sentence first). Also served for ?nogl=1. Never throws.
import { STATUS, KIND, STATUS_NAMES, NONE_U8 } from './data/format.js';
import { STATUS_PLAIN } from './palette.js';

const REASON_TEXT = {
  nogl: 'Your browser did not give this page a WebGL2 canvas, so the map is shown as an outline instead of a drawing.',
  unpublished: 'The atlas data has not been published for this deployment yet, so there is nothing to draw. The outline below is empty until the next deploy runs the atlas builder.',
  format: 'The atlas data on the server is newer than the page you loaded (or arrived damaged). Reload to fetch the matching client.',
  network: 'The atlas data could not be fetched. Check your connection and reload.',
  error: 'The atlas hit an error while starting. The outline below is what could be shown without the drawing.',
};

export function renderFallback(host, reason, atlas, opts) {
  opts = opts || {};
  host.hidden = false;
  host.innerHTML = '';
  const h = document.createElement('h2'); h.textContent = 'Proof Atlas — outline view';
  const p = document.createElement('p');
  p.textContent = (REASON_TEXT[reason] || REASON_TEXT.error) + ' What follows is the same information the map draws: every Lean file of the project grouped into plain-language continents, and for each file how many of its declarations are proved from the mathematical bedrock alone, how many rest on assumptions the project chose, and how many are gaps still open. Distance from the centre of the drawn map is the number of reasoning steps between a statement and that bedrock; here that number is listed per file as its tallest chain.';
  host.append(h, p);
  if (opts.detail) { const d = document.createElement('p'); d.className = 'a-tally'; d.textContent = String(opts.detail); host.appendChild(d); }
  const back = document.createElement('p');
  back.innerHTML = '<a href="/">Back to the dashboard</a> · <a href="/glossary#proof-atlas">What is the Proof Atlas?</a>' + (reason === 'nogl' && !opts.forced ? ' · <a href="?">Retry with WebGL2</a>' : '') + (reason === 'format' ? ' · <a href="javascript:location.reload()">Reload</a>' : '');
  host.appendChild(back);
  if (!atlas) {
    const e = document.createElement('p'); e.className = 'a-tally';
    e.textContent = 'No atlas data is loaded in this session, so the outline has no entries. The declaration-level source viewer on the dashboard still works.';
    host.appendChild(e);
    return;
  }
  const S = atlas.S;
  const statusLabel = (idx) => STATUS_PLAIN[STATUS_NAMES[idx]] || STATUS_NAMES[idx] || String(idx);
  for (let r = 0; r < atlas.R; r++) {
    const det = document.createElement('details');
    if (r === 0) det.open = true;
    const sum = document.createElement('summary');
    let n = 0, th = 0, pure = 0;
    for (let i = 0; i < atlas.nDecl; i++) if (S.REGN[i] === r) { n++; if (S.KIND[i] === KIND.theorem || S.KIND[i] === KIND.lemma) { th++; if (S.STAT[i] === STATUS.KERNEL_PURE) pure++; } }
    sum.textContent = atlas.regionName(r) + ' — ' + n + ' declarations, ' + (th ? Math.round(100 * pure / th) : 0) + '% of theorems kernel-pure';
    const gl = document.createElement('div'); gl.className = 'a-tally'; gl.textContent = atlas.regionGloss(r);
    det.append(sum, gl);
    const ul = document.createElement('ul');
    const mods = []; for (let m = 0; m < atlas.M; m++) if (S.MREG[m] === r) mods.push(m);
    mods.sort((a, b) => S.MCNT[b] - S.MCNT[a]);
    for (const m of mods) {
      const li = document.createElement('li');
      const code = document.createElement('code'); code.textContent = atlas.moduleFile(m); code.className = 'lean-ref'; code.setAttribute('data-lean-file', atlas.moduleFile(m)); code.tabIndex = 0;
      code.addEventListener('click', () => { if (window.PPLeanRefs && window.PPLeanRefs.open) window.PPLeanRefs.open(atlas.moduleFile(m), 1); else location.href = '/?file=' + encodeURIComponent(atlas.moduleFile(m)); });
      const tal = new Map(); let maxD = 0;
      for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) { tal.set(S.STAT[i], (tal.get(S.STAT[i]) || 0) + 1); const d = S.DPTH[i]; if (d !== NONE_U8 && d > maxD) maxD = d; }
      const parts = Array.from(tal.entries()).sort((a, b) => b[1] - a[1]).map(([k, v]) => v + ' ' + statusLabel(k));
      const t = document.createElement('span'); t.className = 'a-tally'; t.textContent = ' — ' + S.MCNT[m] + ' declarations · tallest chain ' + maxD + ' steps · ' + parts.join(', ');
      li.append(code, t);
      ul.appendChild(li);
    }
    det.appendChild(ul);
    host.appendChild(det);
  }
  const bed = document.createElement('details');
  const bs = document.createElement('summary'); bs.textContent = 'Mathematical Bedrock — ' + atlas.nStar + ' named constants and ' + atlas.nPlate + ' library namespaces the project takes as given';
  bed.appendChild(bs);
  const bul = document.createElement('ul');
  const stars = []; for (let i = atlas.nDecl; i < atlas.N; i++) stars.push(i);
  stars.sort((a, b) => S.FANI[b] - S.FANI[a]);
  for (const i of stars.slice(0, 60)) { const li = document.createElement('li'); li.textContent = atlas.name(i) + ' — ' + S.FANI[i] + ' statements rest on it'; bul.appendChild(li); }
  bed.appendChild(bul);
  host.appendChild(bed);
}

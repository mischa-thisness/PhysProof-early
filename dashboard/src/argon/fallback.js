// PhysProof-Argon — Accessible Semantic HTML Fallback Directory (No-WebGL2 / ?nogl=1)
// Mirrors dashboard/src/atlas/fallback.js: never throws, renders domain clusters,
// live search, module honesty tallies, and cross-scale links to /atlas, /results, and /labs.

import { STATUS, KIND, STATUS_NAMES, NONE_U8 } from '../atlas/data/format.js';
import { STATUS_PLAIN } from '../atlas/palette.js';

function escHtml(s) {
  return String(s == null ? '' : s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export function renderArgonFallback(host, opts = {}) {
  if (!host) return;
  const {
    atlas = null,
    stateData = null,
    regionNames = [],
    papers = [],
    forced = false,
    reason = 'nogl'
  } = opts;

  if (typeof document !== 'undefined') {
    if (document.body) document.body.classList.add('argon-fallback-mode');
    const boot = document.getElementById('argon-boot-overlay');
    if (boot) boot.classList.add('argon-boot-hidden');
  }
  host.hidden = false;

  const reasonCopy = reason === 'nogl'
    ? 'Your browser or environment did not provide a WebGL2 context, so PhysProof-Argon is presenting an accessible semantic directory instead of the 3D instanced canvas.'
    : 'The 3D WebGL2 renderer could not start in this session; all Proof Atlas continents, Lean modules, milestone nodes, and companion papers remain browsable below.';

  const nested = (stateData && stateData.state) || stateData || {};
  const rawNodes = Array.isArray(nested?.sorry_db?.nodes)
    ? nested.sorry_db.nodes
    : (Array.isArray(nested?.nodes) ? nested.nodes : []);

  const clusters = [];
  if (atlas && atlas.R && atlas.S) {
    const S = atlas.S;
    const statusLabel = (idx) => STATUS_PLAIN[STATUS_NAMES[idx]] || STATUS_NAMES[idx] || String(idx);
    for (let r = 0; r < atlas.R; r++) {
      let declCount = 0;
      let thmCount = 0;
      let pureCount = 0;
      for (let i = 0; i < atlas.nDecl; i++) {
        if (S.REGN[i] === r) {
          declCount++;
          if (S.KIND[i] === KIND.theorem || S.KIND[i] === KIND.lemma) {
            thmCount++;
            if (S.STAT[i] === STATUS.KERNEL_PURE) pureCount++;
          }
        }
      }
      const mods = [];
      for (let m = 0; m < atlas.M; m++) {
        if (S.MREG[m] === r) mods.push(m);
      }
      mods.sort((a, b) => S.MCNT[b] - S.MCNT[a]);
      const items = mods.map((m) => {
        const file = atlas.moduleFile(m);
        const tal = new Map();
        let maxD = 0;
        for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) {
          tal.set(S.STAT[i], (tal.get(S.STAT[i]) || 0) + 1);
          const d = S.DPTH[i];
          if (d !== NONE_U8 && d > maxD) maxD = d;
        }
        const parts = Array.from(tal.entries())
          .sort((a, b) => b[1] - a[1])
          .slice(0, 3)
          .map(([k, v]) => `${v} ${statusLabel(k)}`);
        return {
          title: file,
          href: `/?file=${encodeURIComponent(file)}`,
          meta: `${S.MCNT[m]} declarations · chain depth ${maxD} · ${parts.join(', ')}`,
          searchText: `${file} ${atlas.regionName(r)} ${parts.join(' ')}`.toLowerCase()
        };
      });
      const purePct = thmCount
        ? (pureCount === thmCount ? '100' : (Math.floor(((100 * pureCount) / thmCount) * 10) / 10).toFixed(1))
        : '0.0';
      clusters.push({
        name: atlas.regionName(r),
        gloss: typeof atlas.regionGloss === 'function' ? atlas.regionGloss(r) : '',
        summary: `${declCount.toLocaleString()} declarations · ${purePct}% of theorems kernel-pure · ${mods.length} modules`,
        items
      });
    }
  } else {
    const byDomain = new Map();
    const names = regionNames.length ? regionNames : [
      'Yang–Mills & QFT',
      'Information & Bridges',
      'Quantum Foundations',
      'Mathematics & Foundations',
      'Empirical Validation'
    ];
    for (const n of names) byDomain.set(n, []);
    for (const nd of rawNodes) {
      const mod = String(nd.module || nd.file || 'PhysProof');
      const id = String(nd.id || nd.name || mod);
      let bucket = names[0];
      if (/Information|Wheeler|Entropy|Awareness/i.test(mod)) bucket = names[1] || names[0];
      else if (/Quantum|Bell|CHSH|Decoherence/i.test(mod)) bucket = names[2] || names[0];
      else if (/Validation|Test/i.test(mod)) bucket = names[names.length - 1];
      else if (/Analysis|Algebra|Measure|Computation|Honesty/i.test(mod)) bucket = names[3] || names[0];
      if (!byDomain.has(bucket)) byDomain.set(bucket, []);
      const file = mod.endsWith('.lean') ? mod : `${mod.replace(/\./g, '/')}.lean`;
      byDomain.get(bucket).push({
        title: id,
        href: `/?file=${encodeURIComponent(file)}`,
        meta: `${file}${nd.phase !== undefined ? ` · Phase ${nd.phase}` : ''}`,
        searchText: `${id} ${file} ${nd.notes || ''}`.toLowerCase()
      });
    }
    for (const [domName, items] of byDomain.entries()) {
      if (items.length === 0 && rawNodes.length > 0) continue;
      clusters.push({
        name: domName,
        gloss: 'Grouped Lean 4 formalization modules and milestone declarations.',
        summary: `${items.length} indexed entries`,
        items
      });
    }
  }

  host.innerHTML =
    `<section class="argon-fb-wrap">` +
      `<header class="argon-fb-head">` +
        `<div class="argon-fb-eyebrow">PHYSPROOF · ARGON SEMANTIC DIRECTORY</div>` +
        `<h2>Proof Cosmos — Accessible Outline View</h2>` +
        `<p>${escHtml(reasonCopy)} Every domain cluster below links directly to the Lean 4 source viewer, the 2D Proof Atlas, Verified Results, and Interactive Proof Labs.</p>` +
        `<nav class="argon-fb-links" aria-label="Observatory Views">` +
          `<a href="/">Architecture Observatory</a>` +
          `<a href="/atlas">2D Proof Atlas</a>` +
          `<a href="/results">Verified Results</a>` +
          `<a href="/labs">Interactive Labs</a>` +
          `<a href="/papers">Companion Papers</a>` +
          `<a href="/glossary">631-Term Glossary</a>` +
          (!forced ? `<a href="?">Retry 3D WebGL2</a>` : '') +
        `</nav>` +
        `<div class="argon-fb-search-row">` +
          `<label for="argon-fallback-search">Filter modules, theorems, or continents</label>` +
          `<input id="argon-fallback-search" type="search" placeholder="e.g. YangMills, OSTheory, ShortGapDetector, SheafOfSorries…" autocomplete="off"/>` +
        `</div>` +
      `</header>` +
      `<div id="argon-fb-clusters" class="argon-fb-clusters">` +
        clusters.map((c, idx) =>
          `<details class="argon-fb-cluster"${idx === 0 ? ' open' : ''}>` +
            `<summary><strong>${escHtml(c.name)}</strong> <span>${escHtml(c.summary)}</span></summary>` +
            (c.gloss ? `<p class="argon-fb-gloss">${escHtml(c.gloss)}</p>` : '') +
            `<ul class="argon-fb-list">` +
              (c.items.length
                ? c.items.slice(0, 120).map((it) =>
                    `<li data-fb-search="${escHtml(it.searchText)}">` +
                      `<a href="${escHtml(it.href)}"><code>${escHtml(it.title)}</code></a>` +
                      `<span class="argon-fb-meta"> — ${escHtml(it.meta)}</span>` +
                    `</li>`
                  ).join('')
                : `<li><span class="argon-fb-meta">Explore declarations via <a href="/atlas">/atlas</a> or <a href="/results">/results</a>.</span></li>`) +
            `</ul>` +
          `</details>`
        ).join('') +
      `</div>` +
      (papers.length
        ? `<section class="argon-fb-papers"><h3>Companion &amp; Pillar Papers (${papers.length})</h3><div class="argon-fb-paper-chips">` +
            papers.slice(0, 28).map((p) => `<a class="argon-mini-chip chip-amber" href="${escHtml(p.href)}">${escHtml(p.label)}</a>`).join('') +
          `</div></section>`
        : '') +
    `</section>`;

  const input = host.querySelector('#argon-fallback-search');
  if (input) {
    input.addEventListener('input', () => {
      const q = input.value.trim().toLowerCase();
      host.querySelectorAll('.argon-fb-cluster').forEach((det) => {
        const rows = Array.from(det.querySelectorAll('li[data-fb-search]'));
        if (!rows.length) return;
        let shown = 0;
        for (const li of rows) {
          const match = !q || (li.getAttribute('data-fb-search') || '').includes(q);
          li.hidden = !match;
          if (match) shown++;
        }
        det.hidden = Boolean(q && shown === 0);
        if (q && shown > 0) det.open = true;
      });
    });
  }
}

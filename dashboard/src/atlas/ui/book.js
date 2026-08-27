// Proof Atlas — the Book: the drawing's companion document (blueprint milestone B).
//
// leanblueprint's insight is that a formalization is a PAIR — a graph and a
// document — and every prior art renders them as two pages that link to each
// other. This panel is the document half rendered INTO the same viewport as
// the drawing, scroll-linked in both directions: scrolling the Book eases the
// camera over the continent being read (a peek — mask + flight, no selection,
// no history entries), and selecting anything on the map scrolls the Book to
// its chapter. Chapters are the thirteen continents in bin order, prefaced by
// the bedrock and the seven named routes. Everything shown is either already
// in the manifest (authored chapter paragraphs, module descriptions, literature
// refs, pathway prose) or computed from the bin the page already holds (the
// schedule tables); landmark statements are the one thing fetched — each
// chapter pulls its region's detail shard the first time it is opened, through
// the loader's memoised atlas.detail(), so an unopened Book costs nothing.
//
// Degradation contract (same as the margin): every manifest field is optional.
// No regions[].chapter → chapters open with the gloss alone; no moduleDescs →
// schedule rows only; no pathways → the routes section is absent. The Book
// never blocks boot and never throws for a missing field. The validation
// continent (manifest.validation.region, by slug) additionally carries the
// s888 VALIDATION LEDGER — per-file tallies from the bin, per-domain median
// margins from the manifest, the proved misses with their docstrings from the
// shard — only when atlas.hasEmpirical.
import { STATUS_NAMES, STATUS, NONE_U8, EMP_ROLE, EMPQ } from '../data/format.js';
import { STATUS_PLAIN } from '../palette.js';
import { humanise, shortDeclName } from '../labels.js';
import { gloss as glossTerm, STATUS_GLOSS } from './gloss.js';

const SORRY_SET = new Set([STATUS.SORRY_OPEN, STATUS.SORRY_PERMANENT, STATUS.SORRY_TAINTED]);

export function createBook(el, atlas, opts) {
  opts = opts || {};
  const app = opts.app || {};
  const motionOK = opts.motionOK !== false;
  const S = atlas.S;
  const manifest = atlas.manifest || {};
  const regionsMeta = Array.isArray(manifest.regions) ? manifest.regions : [];
  const moduleDescs = Array.isArray(manifest.moduleDescs) ? manifest.moduleDescs : [];
  const moduleRefs = Array.isArray(manifest.moduleRefs) ? manifest.moduleRefs : [];
  const moduleLabels = Array.isArray(manifest.moduleLabels) ? manifest.moduleLabels : [];
  const pathways = Array.isArray(manifest.pathways) ? manifest.pathways : [];
  if (!el) return { open: () => {}, close: () => {}, isOpen: () => false, reveal: () => {}, setActiveRoute: () => {}, chapterCount: () => 0 };

  // ---- static skeleton -----------------------------------------------------
  el.innerHTML = '';
  const head = document.createElement('div'); head.className = 'a-bk-head';
  const h2 = document.createElement('h2'); h2.textContent = 'The Book';
  const hint = document.createElement('span'); hint.className = 'a-bk-hint'; hint.textContent = 'the drawing, as chapters';
  const print = document.createElement('button'); print.type = 'button'; print.className = 'a-btn a-small'; print.textContent = 'Print';
  print.title = 'Print the open chapters (collapsed chapters stay collapsed)';
  print.addEventListener('click', () => { try { window.print(); } catch (e) {} });
  const x = document.createElement('button'); x.className = 'a-x'; x.type = 'button'; x.innerHTML = '&times;'; x.setAttribute('aria-label', 'Close the book');
  x.addEventListener('click', () => { if (app.onClose) app.onClose(); });
  head.append(h2, hint, print, x);
  const scroll = document.createElement('div'); scroll.className = 'a-bk-scroll';
  el.append(head, scroll);

  // scroll→camera sync must never fight reveal(): after a programmatic scroll
  // the observer sees every heading it passed, so it is muted for a beat.
  let suppressUntil = 0;
  const mute = (ms) => { suppressUntil = performance.now() + (ms || 900); };

  // ---- intro: what the book is, and the bedrock ----------------------------
  const intro = document.createElement('section'); intro.className = 'a-bk-intro';
  const ip = document.createElement('p');
  ip.textContent = 'Each chapter below is one continent of the drawing. The schedule tables are computed live from the same data the map renders; the paragraphs are authored; the landmark statements are fetched from the atlas itself when a chapter is first opened. Scroll, and the camera follows; select anything on the map, and the book turns to its page.';
  intro.appendChild(ip);
  const bedrockChapter = manifest.bedrock && manifest.bedrock.chapter;
  if (bedrockChapter) {
    const bh = document.createElement('h3'); bh.textContent = 'Prologue — the bedrock';
    const bp = document.createElement('p'); bp.textContent = bedrockChapter;
    intro.append(bh, bp);
  }
  scroll.appendChild(intro);

  // ---- the routes (named pathways) -----------------------------------------
  let activeRoute = -1;
  const routeBtns = [];
  if (pathways.length) {
    const sec = document.createElement('section'); sec.className = 'a-bk-routes';
    const rh = document.createElement('h3'); rh.textContent = 'Routes through the proof';
    const rp = document.createElement('p'); rp.className = 'a-bk-dim';
    rp.textContent = 'Curated walks, file to file, from a question to its answer. Showing a route draws it on the drawing.';
    sec.append(rh, rp);
    pathways.forEach((pw, k) => {
      const row = document.createElement('div'); row.className = 'a-bk-route';
      const sw = document.createElement('span'); sw.className = 'a-bk-swatch';
      if (pw.color) sw.style.background = pw.color;
      const body = document.createElement('div'); body.className = 'a-bk-route-body';
      const name = document.createElement('strong'); name.textContent = pw.label || pw.id || 'route';
      const desc = document.createElement('p'); desc.textContent = pw.description || '';
      body.append(name, desc);
      const btn = document.createElement('button'); btn.type = 'button'; btn.className = 'a-btn a-small';
      btn.textContent = 'Show route';
      btn.setAttribute('aria-pressed', 'false');
      btn.addEventListener('click', () => {
        const on = activeRoute !== k;
        if (app.showRoute) app.showRoute(on ? k : null);
        setActiveRoute(on ? k : -1);
      });
      routeBtns.push(btn);
      const tourBtn = document.createElement('button'); tourBtn.type = 'button'; tourBtn.className = 'a-btn a-small';
      tourBtn.textContent = 'Tour';
      tourBtn.title = 'Walk this route stop by stop, with the story';
      tourBtn.addEventListener('click', () => { if (app.startTour) app.startTour(k); });
      const btns = document.createElement('div'); btns.className = 'a-bk-route-btns';
      btns.append(btn, tourBtn);
      row.append(sw, body, btns);
      sec.appendChild(row);
    });
    scroll.appendChild(sec);
  }
  function setActiveRoute(k) {
    activeRoute = typeof k === 'number' ? k : -1;
    routeBtns.forEach((b, j) => {
      b.setAttribute('aria-pressed', j === activeRoute ? 'true' : 'false');
      b.textContent = j === activeRoute ? 'Hide route' : 'Show route';
    });
  }

  // ---- per-region precomputation (one pass over the decls) -----------------
  // modules of each region, in bin order; per-module pure/sorry/axiom tallies
  const regionModules = Array.from({ length: atlas.R }, () => []);
  for (let m = 0; m < atlas.M; m++) { const r = S.MREG[m]; if (r !== NONE_U8 && r < atlas.R) regionModules[r].push(m); }
  function moduleStats(m) {
    let pure = 0, sorry = 0, ax = 0;
    const a = S.MOFF[m], b = S.MOFF[m + 1];
    for (let i = a; i < b; i++) {
      const st = S.STAT[i];
      if (st === STATUS.KERNEL_PURE) pure++;
      else if (SORRY_SET.has(st)) sorry++;
      else if (st === STATUS.AXIOM) ax++;
    }
    return { n: b - a, pure, sorry, ax };
  }
  function landmarksOf(r, cap) {
    const idx = [];
    for (let i = 0; i < atlas.nDecl; i++) if (S.REGN[i] === r) idx.push(i);
    idx.sort((a, b) => S.FANI[b] - S.FANI[a]);
    return idx.slice(0, cap || 6);
  }

  // ---- the validation ledger (s888) -----------------------------------------
  // Only the continent the manifest names (validation.region, resolved through regionBySlug — never
  // an index) carries it. Every figure is computed from EMPR/EMPQ over [MOFF[m], MOFF[m+1]) or read
  // from manifest.validation; the tightest margins and the misses' docstrings arrive with the shard.
  // Words are authored and count-free; each column head carries its definition.
  const validationRegion = (atlas.hasEmpirical && atlas.validation && atlas.validation.region && atlas.regionBySlug) ? atlas.regionBySlug.get(atlas.validation.region) : undefined;
  function validationLedger(r) {
    const S2 = atlas.S, V = atlas.validation || {};
    const frag = document.createDocumentFragment();
    const h = document.createElement('h4'); h.className = 'a-bk-lmh'; h.textContent = 'Validation ledger';
    const how = document.createElement('p'); how.className = 'a-bk-plain';
    how.textContent = 'How to read a validation statement: a cited datum (a Measurement record — value, uncertainty, source), a declared band the theorem must land in, the consistency proof that it does (or the proved miss that it does not), a falsifier saying what would have refuted it, and the cross-references to what rests on it. Think of each as an arrow shot at a target: the band is the target, the datum the arrow, and the decades of room say how big the target was. Every figure below is computed from the atlas data; the words are authored.';
    const conf = document.createElement('span'); conf.className = 'a-conf'; conf.textContent = 'Analogy confidence 80'; conf.title = 'How faithfully the analogy preserves the real structure (0–100)';
    const brk = document.createElement('p'); brk.className = 'a-bk-dim';
    brk.textContent = 'Where this breaks: a band is a target drawn before the shot only when the docstring says so — the ledger cannot tell a pre-registered band from one drawn around the arrow, which is why the by-construction classes are listed apart and never ranked as tightest.';
    frag.append(h, how, conf, brk);

    // ---- per file
    const wrap = document.createElement('div'); wrap.className = 'a-bk-tablewrap';
    const table = document.createElement('table'); table.className = 'a-bk-sched a-bk-ledger';
    const thead = document.createElement('thead'); const hr = document.createElement('tr');
    for (const [txt, title, gid] of [['FILE', 'the Lean source file', null], ['DATA', 'cited datum records: Measurement literals joined to a benchmark row', 'measurement-struct'], ['IN', 'claims proved inside their declared band', 'testable-prediction'], ['OUT', 'claims proved outside a band: falsifiers that fired, honest misses, rejected mutants', 'falsifier'], ['LOCKS', 'theorems named _matches_derived: the bound is a kernel computation in this library', null], ['NEGATED', 'statements carrying a negated claim', null], ['TIGHTEST', 'the smallest approach margin in the file, in decades of room (by-construction classes excluded)', 'experimental-tension']]) {
      const th = document.createElement('th'); th.textContent = txt; th.title = title; if (gid) glossTerm(th, gid); hr.appendChild(th);
    }
    thead.appendChild(hr); table.appendChild(thead);
    const tbody = document.createElement('tbody');
    const fileRows = [];
    for (const m of regionModules[r]) {
      let data = 0, inB = 0, out = 0, locks = 0, neg = 0;
      for (let i = S2.MOFF[m]; i < S2.MOFF[m + 1]; i++) {
        const role = S2.EMPR[i], q = S2.EMPQ[i];
        if (role === EMP_ROLE.measurement) data++;
        if ((role === EMP_ROLE.prediction || role === EMP_ROLE.derived) && (q & EMPQ.CONTAINED)) inB++;
        if (role === EMP_ROLE.falsifier || role === EMP_ROLE.negation || role === EMP_ROLE.mutant_rejected) out++;
        if (role === EMP_ROLE.derived) locks++;
        if (q & EMPQ.NEGATED) neg++;
      }
      if (!(data || inB || out || locks || neg)) continue;
      const tr = document.createElement('tr'); tr.tabIndex = 0; tr.dataset.m = String(m);
      const cells = [(moduleLabels[m] || atlas.moduleFile(m).split('/').pop()), String(data), String(inB), String(out), String(locks), String(neg), '…'];
      cells.forEach((c, j) => { const td = document.createElement('td'); td.textContent = c; if (j === 0) td.title = atlas.moduleName(m); tr.appendChild(td); });
      const go = () => { mute(1100); if (app.focusModule) app.focusModule(m); };
      tr.addEventListener('click', go);
      tr.addEventListener('keydown', (ev) => { if (ev.key === 'Enter') go(); });
      tbody.appendChild(tr);
      fileRows.push({ m, tr });
    }
    table.appendChild(tbody); wrap.appendChild(table); frag.appendChild(wrap);

    // ---- per domain (from the manifest: n scored claims, median approach margin)
    const doms = V.domains && typeof V.domains === 'object' ? Object.entries(V.domains) : [];
    if (doms.length) {
      const dh = document.createElement('p'); dh.className = 'a-bk-dim'; dh.textContent = 'By domain — the honest headline is the distribution of margins, never a pass count.';
      const dw = document.createElement('div'); dw.className = 'a-bk-tablewrap';
      const dt = document.createElement('table'); dt.className = 'a-bk-sched a-bk-ledger-dom';
      const dth = document.createElement('thead'); const dhr = document.createElement('tr');
      for (const [txt, title] of [['DOMAIN', 'the benchmark row’s domain'], ['SCORED', 'scored claims joined to this domain’s data'], ['MEDIAN MARGIN', 'median approach margin, in decades of room before the theorem would have broken']]) { const th = document.createElement('th'); th.textContent = txt; th.title = title; dhr.appendChild(th); }
      dth.appendChild(dhr); dt.appendChild(dth);
      const dtb = document.createElement('tbody');
      doms.sort((a, b) => (b[1].n || 0) - (a[1].n || 0));
      for (const [name, d] of doms) {
        const tr = document.createElement('tr');
        for (const c of [name.replace(/_/g, ' '), String(d.n || 0), (typeof d.median === 'number' ? d.median.toFixed(2) + ' dec' : '—')]) { const td = document.createElement('td'); td.textContent = c; tr.appendChild(td); }
        dtb.appendChild(tr);
      }
      dt.appendChild(dtb); dw.appendChild(dt); frag.append(dh, dw);
    }

    // ---- the proved misses: the project's own predictions proved outside their band, and the planted errors caught
    const misses = [];
    for (let i = 0; i < atlas.nDecl; i++) { if (S2.REGN[i] !== r) continue; const q = S2.EMPQ[i]; if ((q & EMPQ.OWN_MISS) || S2.EMPR[i] === EMP_ROLE.mutant_rejected) misses.push(i); }
    const mh = document.createElement('p'); mh.className = 'a-bk-dim';
    mh.textContent = misses.length ? 'Kept on the books — proved misses and planted errors, each with what the source says about it:' : 'No proved miss and no rejected mutant in this continent.';
    if (misses.length) glossTerm(mh, 'mutation-testing');
    frag.appendChild(mh);
    const ml = document.createElement('ul'); ml.className = 'a-bk-ledger-fail a-list';
    const missLis = [];
    for (const i of misses) {
      const li = document.createElement('li');
      const nb = document.createElement('button'); nb.type = 'button'; nb.className = 'a-bk-link';
      nb.textContent = humanise(shortDeclName(atlas.name(i))); nb.title = atlas.name(i);
      nb.addEventListener('click', () => { mute(1100); if (app.focusNode) app.focusNode(i); });
      const word = document.createElement('span'); word.className = 'a-bk-status';
      word.textContent = (S2.EMPQ[i] & EMPQ.MUTANT) ? 'planted error, rejected' : 'own miss — corroborated by a proved negation';
      const quote = document.createElement('p'); quote.className = 'a-bk-dim a-bk-ledger-quote'; quote.textContent = '…';
      li.append(nb, word, quote); ml.appendChild(li); missLis.push({ i, quote });
    }
    frag.appendChild(ml);

    // ---- links
    const lk = document.createElement('p'); lk.className = 'a-bk-dim';
    for (const [href, text] of [['/falsifiers', 'the falsifiers page'], ['/validation-as-proof', 'Validation as Proof'], ['/glossary#testable-prediction', 'testable prediction']]) {
      const a = document.createElement('a'); a.href = href; a.target = '_blank'; a.rel = 'noopener'; a.textContent = text; lk.appendChild(a); lk.appendChild(document.createTextNode(' · '));
    }
    lk.removeChild(lk.lastChild);
    frag.appendChild(lk);

    // ---- the shard: tightest margin per file, the misses' docstrings (first sentence, quoted)
    atlas.detail(r).then((shard) => {
      const nodes = (shard && shard.nodes) || {};
      for (const { m, tr } of fileRows) {
        let best = null;
        for (let i = S2.MOFF[m]; i < S2.MOFF[m + 1]; i++) {
          const rec = nodes[String(i)]; const em = rec && rec.emp;
          if (!em || typeof em.m !== 'number' || !Number.isFinite(em.m)) continue;
          const k = em.k || ''; if (k === 'SELF_BANDED_TAUTOLOGY' || k === 'UNDEFINED_ZERO_WIDTH' || k === 'UNFALSIFIABLE_BY_WIDTH') continue;
          if (best === null || em.m < best) best = em.m;
        }
        const td = tr.children[6]; if (td) td.textContent = best === null ? '—' : best.toFixed(2) + ' dec';
      }
      for (const { i, quote } of missLis) {
        const rec = nodes[String(i)];
        const doc = rec && rec.doc ? String(rec.doc).trim() : '';
        if (doc) { const first = doc.split(/(?<=[.!?])\s+/)[0]; quote.textContent = '«' + first.slice(0, 220) + (first.length > 220 ? '…' : '') + '»'; }
        else quote.textContent = '(no docstring in the shard)';
      }
    }).catch(() => { /* the ledger stands without the shard; ellipses stay */ });
    return frag;
  }

  // ---- chapters -------------------------------------------------------------
  const chapters = [];       // r → {det, body, built, modSecs: Map(m → element)}
  const moduleChapter = (m) => S.MREG[m];
  for (let r = 0; r < atlas.R; r++) {
    const det = document.createElement('details'); det.className = 'a-bk-ch'; det.dataset.r = String(r);
    const sum = document.createElement('summary');
    const num = document.createElement('span'); num.className = 'a-bk-num'; num.textContent = String(r + 1).padStart(2, '0');
    const nm = document.createElement('span'); nm.className = 'a-bk-name'; nm.textContent = atlas.regionName(r);
    const meta = document.createElement('span'); meta.className = 'a-bk-meta';
    const nMods = regionModules[r].length;
    let nDecls = 0; for (const m of regionModules[r]) nDecls += S.MCNT[m];
    meta.textContent = nMods + ' files · ' + nDecls + ' declarations';
    sum.append(num, nm, meta);
    const body = document.createElement('div'); body.className = 'a-bk-body';
    det.append(sum, body);
    scroll.appendChild(det);
    const ch = { det, body, built: false, modSecs: new Map() };
    chapters.push(ch);
    det.addEventListener('toggle', () => { if (det.open && !ch.built) buildChapter(r); });
    // the summary itself is a map link: opening a chapter frames its continent
    sum.addEventListener('click', () => { mute(1100); if (app.peekRegion) app.peekRegion(r); });
  }

  function buildChapter(r) {
    const ch = chapters[r]; ch.built = true;
    const body = ch.body;
    const authored = regionsMeta[r] && regionsMeta[r].chapter;
    if (authored) { const p = document.createElement('p'); p.className = 'a-bk-chapter'; p.textContent = authored; body.appendChild(p); }
    const gloss = document.createElement('p'); gloss.className = 'a-bk-dim'; gloss.textContent = atlas.regionGloss(r);
    body.appendChild(gloss);

    // schedule table — the ASME schedule idiom: one row per file, live numbers
    const mods = regionModules[r];
    if (mods.length) {
      const wrap = document.createElement('div'); wrap.className = 'a-bk-tablewrap';
      const table = document.createElement('table'); table.className = 'a-bk-sched';
      const thead = document.createElement('thead'); const hr = document.createElement('tr');
      for (const [txt, title, gid] of [['#', '', null], ['FILE', 'the Lean source file', null], ['DECLS', 'declarations in the file', null], ['PURE', 'proved from the bedrock alone', 'kernel-pure'], ['SORRY', 'gaps, open or permanent', 'sorry-db'], ['AXIOM', 'assumptions the project chose', 'axiom-closure']]) {
        const th = document.createElement('th'); th.textContent = txt; if (title) th.title = title; if (gid) glossTerm(th, gid); hr.appendChild(th);
      }
      thead.appendChild(hr); table.appendChild(thead);
      const tbody = document.createElement('tbody');
      mods.forEach((m, k) => {
        const st = moduleStats(m);
        const tr = document.createElement('tr'); tr.tabIndex = 0; tr.dataset.m = String(m);
        const cells = [String(k + 1), (moduleLabels[m] || atlas.moduleFile(m).split('/').pop()), String(st.n), st.n ? Math.round(100 * st.pure / st.n) + '%' : '—', String(st.sorry), String(st.ax)];
        cells.forEach((c, j) => { const td = document.createElement('td'); td.textContent = c; if (j === 1) td.title = atlas.moduleName(m); tr.appendChild(td); });
        const go = () => { mute(1100); if (app.focusModule) app.focusModule(m); };
        tr.addEventListener('click', go);
        tr.addEventListener('keydown', (ev) => { if (ev.key === 'Enter') go(); });
        tbody.appendChild(tr);
      });
      table.appendChild(tbody); wrap.appendChild(table); body.appendChild(wrap);
    }
    if (validationRegion !== undefined && r === validationRegion) {
      try { body.appendChild(validationLedger(r)); } catch (e) { console.error(e); }
    }

    // module sections — the document half of the pair, from the manifest now,
    // enriched (plain gloss, phase) when the shard arrives below
    for (const m of mods) {
      const sec = document.createElement('section'); sec.className = 'a-bk-mod'; sec.dataset.m = String(m);
      const h = document.createElement('h4');
      const hb = document.createElement('button'); hb.type = 'button'; hb.className = 'a-bk-link';
      hb.textContent = moduleLabels[m] || atlas.moduleFile(m).split('/').pop();
      hb.title = 'Frame ' + atlas.moduleName(m) + ' on the drawing';
      hb.addEventListener('click', () => { mute(1100); if (app.focusModule) app.focusModule(m); });
      h.appendChild(hb);
      const file = document.createElement('code'); file.className = 'a-bk-file'; file.textContent = atlas.moduleFile(m);
      sec.append(h, file);
      if (moduleDescs[m]) { const p = document.createElement('p'); p.textContent = moduleDescs[m]; sec.appendChild(p); }
      if (moduleRefs[m]) { const p = document.createElement('p'); p.className = 'a-bk-ref'; p.textContent = moduleRefs[m]; sec.appendChild(p); }
      ch.modSecs.set(m, sec);
      body.appendChild(sec);
    }

    // landmarks — statements arrive with the region's detail shard
    const lms = landmarksOf(r, 6);
    if (lms.length) {
      const lh = document.createElement('h4'); lh.className = 'a-bk-lmh'; lh.textContent = 'Landmark statements';
      const lp = document.createElement('p'); lp.className = 'a-bk-dim'; lp.textContent = 'The most leaned-on statements of this continent.';
      const list = document.createElement('div'); list.className = 'a-bk-lms';
      body.append(lh, lp, list);
      for (const i of lms) {
        const lm = document.createElement('div'); lm.className = 'a-bk-lm';
        const nb = document.createElement('button'); nb.type = 'button'; nb.className = 'a-bk-link';
        nb.textContent = humanise(shortDeclName(atlas.name(i)));
        nb.title = atlas.name(i);
        nb.addEventListener('click', () => { mute(1100); if (app.focusNode) app.focusNode(i); });
        const stName = STATUS_NAMES[S.STAT[i]];
        const badge = document.createElement('span'); badge.className = 'a-bk-status'; badge.textContent = STATUS_PLAIN[stName] || stName;
        glossTerm(badge, STATUS_GLOSS[stName]);
        const pre = document.createElement('pre'); pre.className = 'a-bk-sig'; pre.textContent = '…';
        lm.append(nb, badge, pre);
        list.appendChild(lm);
      }
      atlas.detail(r).then((shard) => {
        const nodes = (shard && shard.nodes) || {};
        const pres = list.querySelectorAll('.a-bk-sig');
        lms.forEach((i, k) => {
          const rec = nodes[String(i)];
          const pre = pres[k]; if (!pre) return;
          if (rec && rec.sig) pre.textContent = rec.sig;
          else pre.remove();
        });
        // enrich module sections with the shard's plain glosses and phases
        const smods = (shard && shard.modules) || {};
        for (const [m, sec] of chapters[r].modSecs) {
          const rec = smods[String(m)];
          if (!rec) continue;
          if (rec.plain && !sec.querySelector('.a-bk-plain')) {
            const p = document.createElement('p'); p.className = 'a-bk-plain'; p.textContent = rec.plain;
            sec.appendChild(p);
          }
          if (typeof rec.phase === 'number') {
            const h = sec.querySelector('h4');
            if (h && !h.querySelector('.a-bk-phase')) { const ph = document.createElement('span'); ph.className = 'a-bk-phase'; ph.textContent = 'phase ' + rec.phase; h.appendChild(ph); }
          }
        }
      }).catch(() => { /* a missing shard leaves the ellipses; the chapter still reads */ });
    }
  }

  // ---- book→camera: the topmost visible chapter heading steers the peek ----
  // Threshold play: a summary counts when it enters the top half of the panel.
  const seen = new Map();
  const io = typeof IntersectionObserver === 'function' ? new IntersectionObserver((entries) => {
    for (const e of entries) seen.set(e.target, e.isIntersecting);
    if (performance.now() < suppressUntil) return;
    if (!isOpen()) return;
    let top = null, topY = Infinity;
    for (const [t2, vis] of seen) { if (!vis) continue; const y = t2.getBoundingClientRect().top; if (y < topY) { topY = y; top = t2; } }
    if (!top) return;
    const r = parseInt(top.parentElement.dataset.r, 10);
    if (!Number.isNaN(r) && r !== lastPeek) { lastPeek = r; if (app.peekRegion) app.peekRegion(r); }
  }, { root: scroll, rootMargin: '0px 0px -55% 0px' }) : null;
  let lastPeek = -1;
  if (io) for (const ch of chapters) io.observe(ch.det.querySelector('summary'));

  // ---- map→book -------------------------------------------------------------
  function reveal(kind, idx) {
    if (!isOpen()) return;
    mute(1100);
    let r = -1, target = null;
    if (kind === 'r') { r = idx; }
    else if (kind === 'm') { r = moduleChapter(idx); }
    else if (kind === 'd' && idx < atlas.nDecl) { r = S.REGN[idx]; }
    if (r === NONE_U8 || r < 0 || r >= atlas.R) { scroll.scrollTo({ top: 0, behavior: motionOK ? 'smooth' : 'auto' }); return; }
    const ch = chapters[r];
    if (!ch.det.open) { ch.det.open = true; if (!ch.built) buildChapter(r); }
    if (kind === 'm') target = ch.modSecs.get(idx) || ch.det;
    else if (kind === 'd') target = ch.modSecs.get(S.MODL[idx]) || ch.det;
    else target = ch.det;
    lastPeek = r;
    try { target.scrollIntoView({ behavior: motionOK ? 'smooth' : 'auto', block: 'start' }); } catch (e) { target.scrollIntoView(); }
  }

  function isOpen() { return !el.hidden; }

  return {
    open: () => { el.hidden = false; },
    close: () => { el.hidden = true; },
    isOpen,
    reveal,
    setActiveRoute,
    chapterCount: () => chapters.length,
    // the harness reaches in: how many chapters carry an authored paragraph
    authoredCount: () => regionsMeta.filter((r2) => r2 && r2.chapter).length,
  };
}

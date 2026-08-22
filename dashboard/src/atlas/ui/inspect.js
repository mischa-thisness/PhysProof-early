// Proof Atlas — the inspect panel (aside; bottom sheet ≤ 599 px).
//
// Declaration sections, in order: header (name, kind badge, status pill +
// plain word) · breadcrumb Atlas › Continent › Module › Decl · Statement
// (shard; "truncated — open source" when flagged) · Docstring (shard) · In
// plain language (module PLAIN + PLG confidence) · Honesty (proof kind, axiom
// closure with level + reason, marks cf/ad/ev/uh; click an axiom = static
// downstream fill + "reaches N statements in K modules") · Position (depth
// "N steps above bedrock", continent, fan-in/out) · Rests on / Rested on by
// (clickable, sorted by fan-in) · Provenance (born session, last commit
// subject, sorry attempt sessions) · Actions: Light ancestry (pulse), Open
// source (PPLeanRefs.open + full-viewer link), Open in Graph view, Copy link.
// Module / continent / bedrock focus render their own summaries.
import { STATUS, KIND, KIND_NAMES, STATUS_NAMES, FLAG, TRUST, NONE_U8, NONE_U16 } from '../data/format.js';
import { STATUS_PLAIN, statusCss } from '../palette.js';
import { drawGlyph, shapeForNode, SHAPE_WORD } from './legend.js';
import { gloss, STATUS_GLOSS } from './gloss.js';
import { sortedNeighbours } from '../graph/traverse.js';
import { humanise, shortDeclName } from '../labels.js';
import { word } from './guide.js';

const TRUST_LABEL = { 0: 'kernel-pure', 1: 'L2 Mathlib debt', 2: 'L3 physics standard', 3: 'L4 physics extended', 4: 'L5 placeholder', 5: 'compiler-trusted', 6: 'sorry', 7: 'unstratified', 255: 'not in census' };
const MARK_LABEL = { cf: 'conditional form (takes its conclusion as a hypothesis)', ad: 'axiom-discharged (body is the axiom it discharges)', ev: 'ex-falso / vacuous', uh: 'unused hypothesis' };
const PLG_BAND = (c) => (c >= 80 ? 'strong analogy' : c >= 60 ? 'fair analogy' : c >= 40 ? 'loose analogy' : 'weak analogy');

function el(tag, cls, text) { const e = document.createElement(tag); if (cls) e.className = cls; if (text !== undefined && text !== null) e.textContent = text; return e; }
function sec(title) { const s = el('div', 'a-sec'); s.appendChild(el('h4', null, title)); return s; }
function fileBase(path) { return String(path || '').split('/').pop().replace(/\.lean$/, ''); }

export function createInspect(root, atlas, opts) {
  opts = opts || {};
  let pal = opts.palette;
  let names = opts.names || 'plain';
  const S = atlas.S;
  const app = opts.app || {};
  let current = null; // {kind:'d'|'m'|'r'|'b', idx}
  let listExpanded = { up: false, down: false };

  function statusOf(i) { return S.STAT[i]; }
  function kindName(i) { return KIND_NAMES[S.KIND[i]] || 'other'; }
  function statusName(i) { return STATUS_NAMES[S.STAT[i]] || 'OTHER'; }
  function pill(text, color, title) { const b = el('span', 'a-badge', ''); if (color) { const d = el('span', 'a-dot'); d.style.background = color; b.appendChild(d); } b.appendChild(document.createTextNode(text)); if (title) b.title = title; return b; }
  function crumbBtn(text, fn, title) { const b = el('button', null, text); b.type = 'button'; if (title) b.title = title; b.addEventListener('click', fn); return b; }
  function nodeButton(i, extra) {
    const b = el('button'); b.type = 'button';
    const dot = el('span', 'a-dot'); dot.style.background = statusCss(pal, S.STAT[i], S.TRST[i]); dot.style.cssText += ';width:8px;height:8px;border-radius:50%;flex:0 0 8px';
    const nm = el('span', 'a-nm', names === 'lean' ? atlas.name(i).replace(/^PhysProof\./, '') : humanise(shortDeclName(atlas.name(i)))); nm.title = atlas.name(i);
    const fi = el('span', 'a-fi', extra !== undefined ? extra : String(S.FANI[i]));
    b.append(dot, nm, fi);
    b.addEventListener('click', () => app.focusNode && app.focusNode(i));
    b.addEventListener('mouseenter', () => app.hoverNode && app.hoverNode(i));
    b.addEventListener('mouseleave', () => app.hoverNode && app.hoverNode(-1));
    return b;
  }
  function list(items, limit, key) {
    const ul = el('ul', 'a-list');
    const n = listExpanded[key] ? items.length : Math.min(limit, items.length);
    for (let k = 0; k < n; k++) { const li = el('li'); li.appendChild(nodeButton(items[k])); ul.appendChild(li); }
    if (items.length > n) { const li = el('li'); const more = el('button', 'a-more', 'show all ' + items.length); more.type = 'button'; more.addEventListener('click', () => { listExpanded[key] = true; render(current); }); li.appendChild(more); ul.appendChild(li); }
    return ul;
  }
  function head(title, kindLabel, statusIdx, trust, plainWord, kindIdx) {
    const h = el('div', 'a-panel-head');
    const box = el('div'); box.style.cssText = 'flex:1 1 auto;min-width:0';
    if (statusIdx !== undefined && statusIdx !== null) {
      // the node's own mark from the drawing, so the shape language is
      // learnable exactly where a reader asks "what is this thing?"
      const trow = el('div'); trow.style.cssText = 'display:flex;align-items:flex-start;gap:8px';
      const cv = document.createElement('canvas'); cv.className = 'a-ins-glyph';
      cv.width = 44; cv.height = 44; cv.style.cssText = 'width:22px;height:22px;flex:0 0 auto;margin-top:1px';
      const shape = shapeForNode(statusIdx, kindIdx);
      drawGlyph(cv, shape, statusCss(pal, statusIdx, trust));
      const wordTxt = SHAPE_WORD[shape] || shape;
      cv.title = wordTxt + ' — the mark this node carries on the drawing';
      cv.setAttribute('role', 'img'); cv.setAttribute('aria-label', 'Map glyph: ' + wordTxt);
      const t = el('div', 'a-ins-title', title); t.style.cssText = 'flex:1 1 auto;min-width:0';
      trow.append(cv, t);
      box.appendChild(trow);
    } else box.appendChild(el('div', 'a-ins-title', title));
    const badges = el('div', 'a-badges');
    if (kindLabel) badges.appendChild(pill(kindLabel));
    if (statusIdx !== undefined && statusIdx !== null) {
      const stPill = pill((names === 'lean' ? (STATUS_NAMES[statusIdx] || '').toLowerCase().replace(/_/g, ' ') : (STATUS_PLAIN[STATUS_NAMES[statusIdx]] || '')), statusCss(pal, statusIdx, trust), STATUS_NAMES[statusIdx] + (statusIdx === STATUS.CARRIES_AXIOM ? ' · ' + (TRUST_LABEL[trust] || '') : ''));
      gloss(stPill, STATUS_GLOSS[STATUS_NAMES[statusIdx]]);
      badges.appendChild(stPill);
    }
    if (plainWord) badges.appendChild(pill(plainWord));
    box.appendChild(badges);
    const x = el('button', 'a-x'); x.type = 'button'; x.innerHTML = '&times;'; x.setAttribute('aria-label', 'Close inspect'); x.addEventListener('click', () => app.close && app.close());
    h.append(box, x);
    return h;
  }
  function crumbs(parts) {
    const c = el('div', 'a-sec'); c.style.marginTop = '4px';
    const nav = el('nav'); nav.setAttribute('aria-label', 'Panel breadcrumb'); nav.style.cssText = 'display:flex;flex-wrap:wrap;gap:2px;align-items:center;color:var(--text3)';
    parts.forEach((p, k) => { if (k) nav.appendChild(el('span', 'a-sep', ' › ')); const b = crumbBtn(p.text, p.fn, p.title); b.style.cssText = 'background:none;border:0;color:var(--text2);cursor:pointer;padding:2px 4px;border-radius:3px;font-size:12px'; nav.appendChild(b); });
    c.appendChild(nav); return c;
  }
  function actions(items) {
    const a = el('div', 'a-actions');
    for (const it of items) {
      if (it.href) { const l = el('a', 'a-btn a-small', it.label); l.href = it.href; if (it.blank) { l.target = '_blank'; l.rel = 'noopener'; } if (it.title) l.title = it.title; a.appendChild(l); }
      else { const b = el('button', 'a-btn a-small', it.label); b.type = 'button'; if (it.title) b.title = it.title; b.addEventListener('click', it.fn); a.appendChild(b); }
    }
    return a;
  }
  function copyLink(btn) {
    const url = location.href;
    const done = () => { const t = btn.textContent; btn.textContent = 'copied'; setTimeout(() => { btn.textContent = t; }, 1200); };
    if (navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(url).then(done, done); else { try { prompt('Copy this link', url); } catch (e) { /* ignore */ } }
  }

  // ---------------------------------------------------------------- decl
  function renderDecl(i, shard) {
    const body = el('div', 'a-panel-body');
    const m = S.MODL[i], r = S.REGN[i];
    const full = atlas.name(i);
    const st = statusOf(i), trust = S.TRST[i], flags = S.FLAG[i];
    const kindLbl = word(kindName(i), names);
    root.appendChild(head(names === 'lean' ? full : humanise(shortDeclName(full)), kindLbl, st, trust, (names !== 'lean' && kindLbl !== (KIND_NAMES[S.KIND[i]] || '')) ? (KIND_NAMES[S.KIND[i]] || '') : null, S.KIND[i]));
    body.appendChild(crumbs([
      { text: 'Atlas', fn: () => app.focusRoot && app.focusRoot() },
      { text: atlas.regionName(r), fn: () => app.focusRegion && app.focusRegion(r), title: atlas.regionGloss(r) },
      { text: m !== NONE_U16 ? fileBase(atlas.moduleFile(m)) + '.lean' : '—', fn: () => m !== NONE_U16 && app.focusModule && app.focusModule(m), title: m !== NONE_U16 ? atlas.moduleName(m) : '' },
      { text: shortDeclName(full), fn: () => app.focusNode && app.focusNode(i), title: full },
    ]));
    if (names === 'lean') { const fn = el('div', 'a-muted', full); fn.style.cssText = 'font-size:12px;word-break:break-all;margin-top:2px'; body.appendChild(fn); }
    const nd = shard && shard.nodes ? shard.nodes[String(i)] : null;
    // statement
    const s1 = sec('Statement');
    if (nd && nd.sig) { const pre = el('pre', null, nd.sig); s1.appendChild(pre); if (nd.trunc) s1.appendChild(el('div', 'a-muted', 'truncated — open source for the full statement')); }
    else s1.appendChild(el('div', 'a-muted', shard ? 'no statement recorded' : 'loading…'));
    body.appendChild(s1);
    // docstring
    const s2 = sec('Docstring');
    if (nd && nd.doc) s2.appendChild(el('div', 'a-plain', nd.doc)); else s2.appendChild(el('div', 'a-muted', (flags & FLAG.HAS_DOC) ? (shard ? 'docstring not in shard' : 'loading…') : 'no docstring'));
    body.appendChild(s2);
    // plain language
    const md = shard && shard.modules && m !== NONE_U16 ? shard.modules[String(m)] : null;
    const s3 = sec('In plain language');
    if (md && md.plain) {
      const p = el('div', 'a-plain', md.plain);
      s3.appendChild(p);
      if (md.plainConf !== undefined && md.plainConf !== null) { const c = el('span', 'a-conf', 'confidence ' + md.plainConf + ' · ' + PLG_BAND(md.plainConf)); c.title = 'How faithfully the analogy preserves the real structure (0–100)'; s3.appendChild(c); }
      if (md.plainBreaks) s3.appendChild(el('div', 'a-muted', 'Where this breaks: ' + md.plainBreaks));
      s3.appendChild(el('div', 'a-muted', '(the file’s gloss — this statement shares it)'));
    } else s3.appendChild(el('div', 'a-muted', shard ? 'no plain-language gloss for this file yet' : 'loading…'));
    body.appendChild(s3);
    // honesty
    const s4 = sec('Honesty');
    const dl = el('dl', 'a-kv');
    const kv = (k, v) => { dl.appendChild(el('dt', null, k)); const d = el('dd'); if (typeof v === 'string') d.textContent = v; else d.appendChild(v); dl.appendChild(d); };
    kv('status', (STATUS_PLAIN[STATUS_NAMES[st]] || '') + ' (' + (STATUS_NAMES[st] || '').toLowerCase().replace(/_/g, ' ') + ')');
    kv('trust', TRUST_LABEL[trust] || String(trust));
    if (nd && nd.sorry) {
      // attempts is a list of [session, result] pairs (see build-proof-atlas.py
      // shard writer); it used to be string-concatenated ("812,failed,813,ok")
      // and an empty [] is truthy, so "0 attempts" showed as " ·  attempts".
      const at = Array.isArray(nd.sorry.attempts) ? nd.sorry.attempts : [];
      kv('proof kind', (nd.sorry.kind || nd.sorry.status || '—') + (at.length ? ' · ' + at.length + (at.length === 1 ? ' attempt' : ' attempts') : ''));
    }
    const marks = [];
    if (flags & FLAG.CONDITIONAL_FORM) marks.push('cf'); if (flags & FLAG.AXIOM_DISCHARGED) marks.push('ad'); if (flags & FLAG.EXFALSO_VACUOUS) marks.push('ev'); if (flags & FLAG.UNUSED_HYP) marks.push('uh');
    if (nd && Array.isArray(nd.marks)) for (const mk of nd.marks) if (marks.indexOf(mk) < 0) marks.push(mk);
    if (marks.length) { const box = el('div'); for (const mk of marks) box.appendChild(pill(mk, null, MARK_LABEL[mk] || mk)); kv('marks', box); }
    if (nd && Array.isArray(nd.closure) && nd.closure.length) {
      const box = el('ul', 'a-list');
      for (const ax of nd.closure) {
        const ai = typeof ax === 'number' ? ax : atlas.byName.get(String(ax));
        const li = el('li');
        if (ai !== undefined && ai >= 0) {
          const b = nodeButton(ai, TRUST_LABEL[S.TRST[ai]] || '');
          b.title = 'Click: light everything that rests on this assumption';
          b.addEventListener('click', (ev) => { ev.stopPropagation(); app.flood && app.flood(ai); }, true);
          li.appendChild(b);
        } else li.appendChild(el('span', 'a-muted', String(ax)));
        box.appendChild(li);
      }
      kv('axiom closure', box);
    } else if (nd && Array.isArray(nd.closure)) kv('axiom closure', st === STATUS.KERNEL_PURE ? 'empty — proved from the bedrock alone' : 'none recorded');
    if (nd && nd.carriers) kv('carriers', String(nd.carriers) + ' statements rest on this axiom');
    if (S.KIND[i] === KIND.axiom) { const b = el('button', 'a-more', 'light everything resting on this assumption'); b.type = 'button'; b.addEventListener('click', () => app.flood && app.flood(i)); kv('reach', b); }
    s4.appendChild(dl);
    body.appendChild(s4);
    // position
    const s5 = sec('Position');
    const d = S.DPTH[i];
    const pdl = el('dl', 'a-kv');
    const pkv = (k, v) => { pdl.appendChild(el('dt', null, k)); pdl.appendChild(el('dd', null, v)); };
    pkv('depth', d === NONE_U8 ? 'n/a' : d + ' ' + (d === 1 ? 'step' : 'steps') + ' above bedrock' + (S.HGHT[i] !== NONE_U8 ? ' · height ' + S.HGHT[i] : ''));
    pkv('continent', atlas.regionName(r));
    pkv('file', m !== NONE_U16 ? atlas.moduleFile(m) + (S.LINE[i] ? ':' + S.LINE[i] : '') : '—');
    pkv('leans on it', S.FANI[i] + ' · rests on ' + S.FANO[i] + ' · cites ' + atlas.starDeg(i) + ' bedrock constants');
    if (S.LOC[i]) pkv('extent', S.LOC[i] + ' source lines');
    s5.appendChild(pdl);
    body.appendChild(s5);
    // rests on / rested on by
    const up = sortedNeighbours(atlas, i, 'up'), down = sortedNeighbours(atlas, i, 'down');
    const stars = []; for (let j = S.SOFF[i]; j < S.SOFF[i + 1]; j++) stars.push(S.STGT[j]); stars.sort((a, b) => S.FANI[b] - S.FANI[a]);
    const s6 = sec('Rests on (' + up.length + ')'); s6.appendChild(up.length ? list(up, 12, 'up') : el('div', 'a-muted', stars.length ? 'nothing inside PhysProof — only bedrock' : 'nothing recorded'));
    if (stars.length) { const sb = el('div', 'a-muted', 'bedrock: ' + stars.slice(0, 8).map((k) => atlas.name(k)).join(', ') + (stars.length > 8 ? ' …' : '')); sb.style.marginTop = '4px'; s6.appendChild(sb); }
    body.appendChild(s6);
    const s7 = sec('Rested on by (' + down.length + ')'); s7.appendChild(down.length ? list(down, 12, 'down') : el('div', 'a-muted', 'nothing rests on it yet (a frontier statement)'));
    body.appendChild(s7);
    // provenance
    const s8 = sec('Provenance');
    const vdl = el('dl', 'a-kv');
    const vkv = (k, v) => { vdl.appendChild(el('dt', null, k)); vdl.appendChild(el('dd', null, v)); };
    vkv('born', S.BRTH[i] ? 'session ' + S.BRTH[i] + ' (file’s first commit)' : 'unknown');
    if (m !== NONE_U16) vkv('file last touched', 'session ' + S.MLST[m]);
    if (S.PROV[i]) vkv('sorry closed', 'session ' + S.PROV[i]);
    if (nd && nd.sorry && Array.isArray(nd.sorry.attempts) && nd.sorry.attempts.length) {
      vkv('attempt sessions', nd.sorry.attempts.map((p2) => (Array.isArray(p2) ? 's' + p2[0] + (p2[1] ? ' (' + p2[1] + ')' : '') : String(p2))).join(', '));
    }
    if (nd && nd.prov) vkv('last commit', String(nd.prov)); else if (md && md.prov) vkv('last commit', String(md.prov));
    s8.appendChild(vdl);
    body.appendChild(s8);
    // actions
    const file = m !== NONE_U16 ? atlas.moduleFile(m) : '';
    const line = S.LINE[i] || 1;
    body.appendChild(actions([
      { label: 'Light ancestry', title: 'Pulse the chain this statement rests on, down to the bedrock (P)', fn: () => app.pulse && app.pulse(i) },
      { label: 'Open source', title: 'Open ' + file + ' at line ' + line, fn: () => { if (window.PPLeanRefs && window.PPLeanRefs.open) window.PPLeanRefs.open(file, line); else window.open('/?file=' + encodeURIComponent(file) + '#L' + line, '_blank'); } },
      { label: 'full viewer ↗', href: '/?file=' + encodeURIComponent(file) + '#L' + line, blank: true, title: 'Open in the dashboard source viewer' },
      { label: 'Graph view ↗', href: '/#node:' + fileBase(file), blank: true, title: 'Open this file’s node in the dashboard Graph view' },
      { label: 'Copy link', fn: (ev) => copyLink(ev.currentTarget) },
    ]));
    root.appendChild(body);
  }
  // ---------------------------------------------------------------- module
  function renderModule(m, shard) {
    const body = el('div', 'a-panel-body');
    const md = shard && shard.modules ? shard.modules[String(m)] : null;
    const r = S.MREG[m];
    const label = (md && md.label) || fileBase(atlas.moduleFile(m));
    root.appendChild(head(names === 'lean' ? atlas.moduleName(m) : label, word('module', names), null, 0, null));
    body.appendChild(crumbs([
      { text: 'Atlas', fn: () => app.focusRoot && app.focusRoot() },
      { text: atlas.regionName(r), fn: () => app.focusRegion && app.focusRegion(r) },
      { text: fileBase(atlas.moduleFile(m)) + '.lean', fn: () => {} },
    ]));
    const s0 = sec('File');
    s0.appendChild(el('div', 'a-plain', atlas.moduleFile(m)));
    if (md && md.desc) s0.appendChild(el('div', 'a-muted', md.desc));
    body.appendChild(s0);
    const s1 = sec('In plain language');
    if (md && md.plain) { s1.appendChild(el('div', 'a-plain', md.plain)); if (md.plainConf !== undefined) { const c = el('span', 'a-conf', 'confidence ' + md.plainConf + ' · ' + PLG_BAND(md.plainConf)); s1.appendChild(c); } if (md.plainBreaks) s1.appendChild(el('div', 'a-muted', 'Where this breaks: ' + md.plainBreaks)); }
    else s1.appendChild(el('div', 'a-muted', shard ? 'no plain-language gloss for this file yet' : 'loading…'));
    body.appendChild(s1);
    // tallies
    const tal = new Map();
    for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) tal.set(S.STAT[i], (tal.get(S.STAT[i]) || 0) + 1);
    const s2 = sec('Honesty tally (' + S.MCNT[m] + ' declarations)');
    const box = el('div', 'a-badges');
    for (const [stIdx, n] of Array.from(tal.entries()).sort((a, b) => b[1] - a[1])) box.appendChild(pill(n + ' ' + (names === 'lean' ? STATUS_NAMES[stIdx].toLowerCase().replace(/_/g, ' ') : STATUS_PLAIN[STATUS_NAMES[stIdx]]), statusCss(pal, stIdx, 0)));
    s2.appendChild(box);
    const tdl = el('dl', 'a-kv');
    const tkv = (k, v) => { tdl.appendChild(el('dt', null, k)); tdl.appendChild(el('dd', null, v)); };
    tkv('kernel trust tier', S.MTIR[m] === 0 ? 'pure' : S.MTIR[m] === 1 ? 'compiler-transitive' : S.MTIR[m] === 2 ? 'compiler-direct' : 'unknown');
    if (S.MPHS[m] !== NONE_U8) tkv('dashboard phase', String(S.MPHS[m]));
    tkv('sessions', 'born ' + S.MBRT[m] + ' · last touched ' + S.MLST[m]);
    // module edges
    let outMods = 0; for (let j = S.MEOF[m]; j < S.MEOF[m + 1]; j++) outMods++;
    tkv('imports (by use)', outMods + ' files');
    s2.appendChild(tdl);
    body.appendChild(s2);
    // top decls
    const decls = []; for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) decls.push(i);
    decls.sort((a, b) => S.FANI[b] - S.FANI[a] || a - b);
    const s3 = sec('Declarations (by how much leans on them)'); s3.appendChild(list(decls, 15, 'up'));
    body.appendChild(s3);
    const file = atlas.moduleFile(m);
    body.appendChild(actions([
      { label: 'Light this file', title: 'Highlight every declaration in this file', fn: () => app.lightModule && app.lightModule(m) },
      { label: 'Open source', fn: () => { if (window.PPLeanRefs && window.PPLeanRefs.open) window.PPLeanRefs.open(file, 1); else window.open('/?file=' + encodeURIComponent(file), '_blank'); } },
      { label: 'Graph view ↗', href: '/#node:' + fileBase(file), blank: true },
      { label: 'Copy link', fn: (ev) => copyLink(ev.currentTarget) },
    ]));
    root.appendChild(body);
  }
  // ---------------------------------------------------------------- region
  function renderRegion(r) {
    const body = el('div', 'a-panel-body');
    root.appendChild(head(atlas.regionName(r), word('continent', names), null, 0, null));
    body.appendChild(crumbs([{ text: 'Atlas', fn: () => app.focusRoot && app.focusRoot() }, { text: atlas.regionName(r), fn: () => {} }]));
    const s0 = sec('What it is'); s0.appendChild(el('div', 'a-plain', atlas.regionGloss(r))); body.appendChild(s0);
    const tal = new Map(); let n = 0, th = 0, pure = 0;
    for (let i = 0; i < atlas.nDecl; i++) if (S.REGN[i] === r) { n++; tal.set(S.STAT[i], (tal.get(S.STAT[i]) || 0) + 1); if (S.KIND[i] === KIND.theorem || S.KIND[i] === KIND.lemma) { th++; if (S.STAT[i] === STATUS.KERNEL_PURE) pure++; } }
    const s1 = sec('Honesty tally (' + n + ' declarations · ' + th + ' theorems · ' + (th ? Math.round(100 * pure / th) : 0) + '% of theorems kernel-pure)');
    const box = el('div', 'a-badges');
    for (const [stIdx, c] of Array.from(tal.entries()).sort((a, b) => b[1] - a[1])) box.appendChild(pill(c + ' ' + (names === 'lean' ? STATUS_NAMES[stIdx].toLowerCase().replace(/_/g, ' ') : STATUS_PLAIN[STATUS_NAMES[stIdx]]), statusCss(pal, stIdx, 0)));
    s1.appendChild(box); body.appendChild(s1);
    // modules
    const mods = []; for (let m = 0; m < atlas.M; m++) if (S.MREG[m] === r) mods.push(m);
    mods.sort((a, b) => S.MCNT[b] - S.MCNT[a]);
    const s2 = sec('Files (' + mods.length + ')');
    const ul = el('ul', 'a-list');
    for (const m of mods.slice(0, listExpanded.up ? mods.length : 20)) { const li = el('li'); const b = el('button'); b.type = 'button'; const nm = el('span', 'a-nm', fileBase(atlas.moduleFile(m)) + '.lean'); nm.title = atlas.moduleName(m); const fi = el('span', 'a-fi', String(S.MCNT[m])); b.append(nm, fi); b.addEventListener('click', () => app.focusModule && app.focusModule(m)); li.appendChild(b); ul.appendChild(li); }
    if (mods.length > 20 && !listExpanded.up) { const li = el('li'); const more = el('button', 'a-more', 'show all ' + mods.length); more.type = 'button'; more.addEventListener('click', () => { listExpanded.up = true; render(current); }); li.appendChild(more); ul.appendChild(li); }
    s2.appendChild(ul); body.appendChild(s2);
    body.appendChild(actions([
      { label: 'Light this continent', fn: () => app.lightRegion && app.lightRegion(r) },
      { label: 'Glossary ↗', href: '/glossary#atlas-continent', blank: true },
      { label: 'Copy link', fn: (ev) => copyLink(ev.currentTarget) },
    ]));
    root.appendChild(body);
  }
  // ---------------------------------------------------------------- bedrock star / plate
  function renderStar(i) {
    const body = el('div', 'a-panel-body');
    const isPlate = atlas.isPlate(i);
    root.appendChild(head(atlas.name(i), isPlate ? word('plate', names) : word('star', names), S.STAT[i], 0, null, S.KIND[i]));
    body.appendChild(crumbs([{ text: 'Atlas', fn: () => app.focusRoot && app.focusRoot() }, { text: 'Mathematical Bedrock', fn: () => {} }, { text: atlas.name(i), fn: () => {} }]));
    const citers = []; for (let j = atlas.srev.off[i]; j < atlas.srev.off[i + 1]; j++) citers.push(atlas.srev.tgt[j]);
    citers.sort((a, b) => S.FANI[b] - S.FANI[a]);
    const s0 = sec('What it is');
    s0.appendChild(el('div', 'a-plain', isPlate ? 'A whole library namespace the project draws on. Everything under it is taken as given: mathematics checked upstream, not here.' : 'A Mathlib or Lean constant the project takes as given. It sits in the bedrock: the closer to the exact centre, the more of PhysProof leans on it.'));
    body.appendChild(s0);
    const s1 = sec('Reach');
    s1.appendChild(el('div', 'a-plain', S.FANI[i] + ' statements rest directly on ' + atlas.name(i) + (citers.length !== S.FANI[i] ? ' (' + citers.length + ' drawn as star edges)' : '')));
    body.appendChild(s1);
    const s2 = sec('Cited by (top)'); s2.appendChild(list(citers, 15, 'down')); body.appendChild(s2);
    body.appendChild(actions([
      { label: 'Light everything resting on it', fn: () => app.flood && app.flood(i) },
      { label: 'Glossary ↗', href: '/glossary#bedrock-star', blank: true },
      { label: 'Copy link', fn: (ev) => copyLink(ev.currentTarget) },
    ]));
    root.appendChild(body);
  }

  function render(target) {
    current = target;
    root.innerHTML = '';
    if (!target) { root.hidden = true; return; }
    root.hidden = false;
    try {
      if (target.kind === 'd') {
        const i = target.idx;
        if (i >= atlas.nDecl) { renderStar(i); return; }
        const r = S.REGN[i];
        renderDecl(i, target.shard || null);
        if (!target.shard && r !== NONE_U8) {
          atlas.detail(r).then((shard) => { if (current && current.kind === 'd' && current.idx === i) render({ kind: 'd', idx: i, shard }); }).catch((e) => { if (current && current.kind === 'd' && current.idx === i) render({ kind: 'd', idx: i, shard: { nodes: {}, modules: {}, error: String(e && e.message) } }); });
        }
      } else if (target.kind === 'm') {
        const m = target.idx;
        renderModule(m, target.shard || null);
        if (!target.shard) atlas.detail(S.MREG[m]).then((shard) => { if (current && current.kind === 'm' && current.idx === m) render({ kind: 'm', idx: m, shard }); }).catch(() => { if (current && current.kind === 'm' && current.idx === m) render({ kind: 'm', idx: m, shard: { nodes: {}, modules: {} } }); });
      } else if (target.kind === 'r') renderRegion(target.idx);
      else if (target.kind === 'b') renderStar(target.idx);
    } catch (e) {
      console.error(e);
      root.appendChild(el('div', 'a-panel-body', 'Could not render this entry: ' + (e && e.message)));
    }
  }
  return {
    render, close: () => render(null),
    setPalette(p) { pal = p; if (current) render(current); },
    setNames(m) { names = m; if (current) render(current); },
    text: () => root.textContent || '',
    current: () => current,
  };
}

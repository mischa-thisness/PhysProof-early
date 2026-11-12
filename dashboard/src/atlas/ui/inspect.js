// Proof Atlas — the inspect panel (aside; bottom sheet ≤ 599 px).
//
// Declaration sections, in order: header (name, kind badge, status pill +
// plain word) · breadcrumb Atlas › Continent › Module › Decl · Source statement
// excerpt (shard; scope note + Open source; truncation when flagged) · Docstring (shard) · In
// plain language (module PLAIN + PLG confidence) · Honesty (proof kind, axiom
// closure with level + reason, marks cf/ad/ev/uh; click an axiom = static
// downstream fill + "reaches N statements in K modules") · Position (depth
// "N steps above bedrock", continent, fan-in/out) · Rests on / Rested on by
// (clickable, sorted by fan-in) · Provenance (file origin estimate, recorded
// commit date and subject, sorry attempt sessions) · Actions: Light ancestry (pulse), full
// source viewer, Open in Graph view, Copy link.
// Module / continent / bedrock focus render their own summaries.
import { STATUS, KIND, KIND_NAMES, STATUS_NAMES, FLAG, TRUST, NONE_U8, NONE_U16, EMP_ROLE, EMP_ROLE_NAMES, EMP_KLASS_NAMES, EMPQ, EMPX } from '../data/format.js';
import { STATUS_PLAIN, statusCss } from '../palette.js';
import { drawGlyph, shapeForNode, SHAPE_WORD, markForNode, MARK_SHORT, MARK_WORD, ROLE_WORD } from './legend.js';
import { bandDotSvg, fracToNum, fmtNum, fmtMeasure } from './banddot.js';
import { gloss, STATUS_GLOSS } from './gloss.js';
import { empVerdict, VERDICT_LINE, negationNote } from '../data/verdict.js';
import { sortedNeighbours } from '../graph/traverse.js';
import { humanise, shortDeclName } from '../labels.js';
import { word } from './guide.js';

const TRUST_LABEL = { 0: 'kernel-pure', 1: 'L2 Mathlib debt', 2: 'L3 physics standard', 3: 'L4 physics extended', 4: 'L5 placeholder', 5: 'compiler-trusted', 6: 'sorry', 7: 'unstratified', 255: 'not matched to the axiom census' };
const MARK_LABEL = { cf: 'conditional form (takes its conclusion as a hypothesis)', ad: 'axiom-discharged (body is the axiom it discharges)', ev: 'ex-falso / vacuous', uh: 'unused hypothesis' };
const PLG_BAND = (c) => (c >= 80 ? 'strong analogy' : c >= 60 ? 'fair analogy' : c >= 40 ? 'loose analogy' : 'weak analogy');

// Shards record [Unix timestamp, session parsed from the commit or 0, subject].
// MLST is interpolated and cannot supply an exact last-change session.
export function formatFileCommit(prov) {
  if (!Array.isArray(prov)) return 'commit provenance not recorded';
  const timestamp = Number(prov[0]);
  const date = new Date(timestamp * 1000);
  const parts = [timestamp > 0 && Number.isFinite(date.getTime())
    ? date.toISOString().replace('T', ' ').replace(/\.\d{3}Z$/, ' UTC')
    : 'date not recorded'];
  const session = Number(prov[1]);
  if (Number.isInteger(session) && session > 0) parts.push('session ' + session);
  if (typeof prov[2] === 'string' && prov[2].trim()) parts.push(prov[2].trim());
  return parts.join(' · ');
}

// Preserve module identity across files with the same basename. The Graph
// reader resolves this exact repository-relative path, or reports it missing.
export function graphFileHref(file) { return '/#node:' + encodeURIComponent(file); }

// ---- the third channel (s888): "Touches the world". Words for the discrimination classes and the
// authored plain-language bank keyed by role x class — analogy, self-rated confidence, and where
// it breaks (PLAIN-LANGUAGE-PROTOCOL: the confidence is the honesty valve; breaks always stated).
const KLASS_WORD = {
  DISCRIMINATING: 'discriminating — the test could plausibly have failed (no more than a decade of room)',
  WEAK: 'weak — one to six decades of room before the theorem would have broken',
  NON_DISCRIMINATING: 'non-discriminating — more than six decades of room',
  UNFALSIFIABLE_BY_WIDTH: 'unfalsifiable by width — the bound has no informative finite endpoint',
  SELF_BANDED_TAUTOLOGY: 'could not have failed by construction — the bound IS the measurement’s own ±σ window',
  UNDEFINED_ZERO_WIDTH: 'could not have failed by construction — a zero-width measurement',
  NEGATED_CLAIM: 'a negated claim — proved NOT inside the band',
  HYPOTHESIS_POSITION: 'a hypothesis — the containment is assumed, so the theory is refuted if the datum sits inside',
  unscored: 'unscored — the scanner found the site but no band it could measure',
  unparsed: 'unparsed — the bound did not parse',
};
const PLG_EMP = {
  measurement: { text: 'A datum record is a witness statement on file: the number, its stated uncertainty, who measured it and where it was published. Nothing here is proved — it is what the world said, copied into the library.', conf: 85, breaks: 'a record can be copied wrongly; the kernel checks arithmetic against it, never the citation itself.' },
  datum_record: { text: 'A Measurement-typed record with no benchmark row: a theory-side number or a toy wearing the datum’s uniform.', conf: 70, breaks: 'the uniform is the same; only the missing row tells them apart.' },
  prediction: {
    DISCRIMINATING: { text: 'An arrow shot at a small target: the proved band is barely wider than the measurement, so the theorem could have missed and did not.', conf: 80, breaks: 'landing inside a narrow band once proves consistency, not truth — a wrong theory can also land inside it.' },
    WEAK: { text: 'An arrow shot at a barn door with room to spare: the datum sits inside, but the band was wide enough that a miss was unlikely.', conf: 80, breaks: 'the decades of room are the honest number; the tick alone flatters the test.' },
    NON_DISCRIMINATING: { text: 'An arrow shot at the side of a hill: the band is so wide that almost any value would have landed inside.', conf: 85, breaks: 'this still records a real relationship between a theorem and a datum; it just could not have failed.' },
    byc: { text: 'A target drawn around the arrow after it landed: the bound is the measurement’s own window, or has no width, so the statement could not have failed by construction.', conf: 90, breaks: 'by-construction claims can still be honest bookkeeping (a definition anchored to data) — they are simply not tests.' },
    other: { text: 'A prediction whose band the scanner could not measure: the site is real, the room is unknown.', conf: 55, breaks: 'without a parsed band there is no way to say how tight the test was; open the source.' },
  },
  derived: { text: 'A lock on the bound: instead of quoting a number from a paper, the theorem ties its band to a computation the kernel performed inside this library.', conf: 75, breaks: 'the lock is the theorem’s NAME matching the project’s _matches_derived convention; the atlas does not re-derive the bound.' },
  falsifier: { text: 'A trap that sprang: the statement proves the datum sits OUTSIDE the band, so whatever predicted the band is refuted — or the project’s own prediction missed and says so.', conf: 80, breaks: 'a proved miss is a fact about a band and a datum, not a verdict on the theory behind them; read the docstring.' },
  negation: { text: 'A proved miss: the literal sits outside the interval, kept on the books instead of quietly widened.', conf: 80, breaks: 'the negation is as exact as the literal; a later edition of the datum can move it.' },
  mutant_rejected: { text: 'A planted wrong answer the check caught: the datum was deliberately falsified and the containment proof failed, as it should.', conf: 90, breaks: 'one caught mutant shows the check can fail; it does not measure how many kinds of error it would catch.' },
  falsifier_chain: { text: 'Modus tollens armed: if the theory needed the datum inside that band, the theory is out.', conf: 75, breaks: 'the chain refutes a hypothesis, not a named theory; which theory sits behind the hypothesis is prose.' },
  triangle: { text: 'A structure built from several cited measurements at once — the shape the numbers make together.', conf: 70, breaks: 'the structure is a type-level record; the measurements inside it carry their own tests.' },
  anchored: { text: 'This statement mentions a cited datum in its statement or its working.', conf: 75, breaks: 'mentioning a datum is not being tested against it; only the marks say a band was checked.' },
  covered_axiom: { text: 'An assumption some datum-bearing statement leans on: the experiment would not have been checkable without it.', conf: 65, breaks: 'leaning on an assumption is a kernel fact; whether the datum truly supports the assumption is not.' },
  framework: { text: 'The instrument itself: the definitions and lemmas every validation statement is written with.', conf: 85, breaks: 'the framework touches no datum of its own.' },
};
function plgFor(roleName, klassName, byC) {
  const bank = PLG_EMP[roleName];
  if (!bank) return null;
  if (roleName !== 'prediction') return bank;
  if (byC) return bank.byc;
  return bank[klassName] || bank.other;
}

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
  function head(title, kindLabel, statusIdx, trust, plainWord, kindIdx, markShape) {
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
      trow.appendChild(cv);
      if (markShape) {
        // the third channel's mark, drawn the way the drawing draws it (a cut-out in the fill)
        const mv = document.createElement('canvas'); mv.className = 'a-ins-mark';
        mv.width = 44; mv.height = 44; mv.style.cssText = 'width:22px;height:22px;flex:0 0 auto;margin-top:1px';
        drawGlyph(mv, markShape, statusCss(pal, statusIdx, trust));
        const mw = (MARK_SHORT[markShape] || markShape) + ' — ' + (MARK_WORD[markShape] || '');
        mv.title = mw + ' (how this statement touches the world)';
        mv.setAttribute('role', 'img'); mv.setAttribute('aria-label', 'Map mark: ' + mw);
        trow.appendChild(mv);
      }
      trow.appendChild(t);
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
    const file = m !== NONE_U16 ? atlas.moduleFile(m) : '';
    const line = S.LINE[i] || 1;
    const full = atlas.name(i);
    const st = statusOf(i), trust = S.TRST[i], flags = S.FLAG[i];
    const kindLbl = word(kindName(i), names);
    const empRole = atlas.hasEmpirical ? S.EMPR[i] : 0;
    const markShape = empRole ? markForNode(empRole, shapeForNode(st, S.KIND[i])) : null;
    root.appendChild(head(names === 'lean' ? full : humanise(shortDeclName(full)), kindLbl, st, trust, (names !== 'lean' && kindLbl !== (KIND_NAMES[S.KIND[i]] || '')) ? (KIND_NAMES[S.KIND[i]] || '') : null, S.KIND[i], markShape));
    body.appendChild(crumbs([
      { text: 'Atlas', fn: () => app.focusRoot && app.focusRoot() },
      { text: atlas.regionName(r), fn: () => app.focusRegion && app.focusRegion(r), title: atlas.regionGloss(r) },
      { text: m !== NONE_U16 ? fileBase(atlas.moduleFile(m)) + '.lean' : '—', fn: () => m !== NONE_U16 && app.focusModule && app.focusModule(m), title: m !== NONE_U16 ? atlas.moduleName(m) : '' },
      { text: shortDeclName(full), fn: () => app.focusNode && app.focusNode(i), title: full },
    ]));
    if (names === 'lean') { const fn = el('div', 'a-muted', full); fn.style.cssText = 'font-size:12px;word-break:break-all;margin-top:2px'; body.appendChild(fn); }
    const nd = shard && shard.nodes ? shard.nodes[String(i)] : null;
    // statement
    const s1 = sec('Source statement excerpt');
    if (S.KIND[i] === KIND.theorem || S.KIND[i] === KIND.lemma) s1.appendChild(el('div', 'a-plain', 'Kernel-pure means no extra axioms were recorded; the theorem’s hypotheses still apply.'));
    if (nd && nd.sig) { const pre = el('pre', null, nd.sig); s1.appendChild(pre); if (nd.trunc) s1.appendChild(el('div', 'a-muted', 'truncated — open source for the full statement')); }
    else s1.appendChild(el('div', 'a-muted', shard ? 'no statement recorded' : 'loading…'));
    s1.appendChild(el('div', 'a-muted', 'This source excerpt is not a complete list of assumptions; it may omit hypotheses, surrounding variables, and implicit arguments.'));
    s1.appendChild(actions([
      { label: 'Open source', title: 'Open ' + file + ' at line ' + line, fn: () => { if (window.PPLeanRefs && window.PPLeanRefs.open) window.PPLeanRefs.open(file, line); else window.open('/?file=' + encodeURIComponent(file) + '#L' + line, '_blank'); } },
    ]));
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
    } else if (nd && Array.isArray(nd.closure)) {
      kv('axiom closure', (st === STATUS.KERNEL_PURE && trust === TRUST.KERNEL_PURE) ? '0 project axioms recorded' : 'none recorded');
    } else {
      kv('axiom closure', (st === STATUS.KERNEL_PURE && trust === TRUST.KERNEL_PURE) ? '0 project axioms (census)' : 'Axioms: unrecorded');
    }
    if (nd && nd.carriers) kv('carriers', String(nd.carriers) + ' statements rest on this axiom');
    if (S.KIND[i] === KIND.axiom) { const b = el('button', 'a-more', 'light everything resting on this assumption'); b.type = 'button'; b.addEventListener('click', () => app.flood && app.flood(i)); kv('reach', b); }
    s4.appendChild(dl);
    // 4-Axis Epistemic X-Ray breakdown (TCB · Proof kind · Witness · Flags)
    const STD_LEAN_AXIOMS = new Set(['propext', 'Classical.choice', 'Quot.sound']);
    const hasExplicitPureClosure = !!(nd && Array.isArray(nd.closure) && nd.closure.every((ax) => STD_LEAN_AXIOMS.has(String(ax))));
    const xPrism = el('div', 'a-xray-prism');
    const tcbAxis = (st === STATUS.SORRY_OPEN || st === STATUS.SORRY_PERMANENT || st === STATUS.SORRY_TAINTED || trust === TRUST.SORRY)
      ? 'sorryAx'
      : (st === STATUS.AXIOM || st === STATUS.CARRIES_AXIOM || st === STATUS.AXIOM_DISCHARGED || (trust >= 1 && trust <= 4))
        ? 'User Axiom'
        : (st === STATUS.COMPILER_TRUSTED || trust === TRUST.COMPILER_TRUSTED)
          ? 'native_decide'
          : ((st === STATUS.KERNEL_PURE && trust === TRUST.KERNEL_PURE) || hasExplicitPureClosure)
            ? 'Kernel-Pure'
            : 'Axioms: unrecorded';
    const recordedProofKind = (nd && nd.sorry && typeof nd.sorry.kind === 'string' && nd.sorry.kind.trim())
      ? nd.sorry.kind.trim()
      : ((nd && typeof nd.proof_kind === 'string' && nd.proof_kind.trim()) ? nd.proof_kind.trim() : 'Proof kind: unrecorded');
    const witAxis = empRole
      ? (EMP_ROLE_NAMES[empRole] || 'empirical').replace(/_/g, ' ')
      : ((flags & FLAG.CONDITIONAL_FORM) ? 'conditional-spec' : 'Witness: unrecorded');
    const tenAxis = marks.length ? marks.join(' · ') : '0 detector flags';
    for (const [axName, axVal] of [['TCB', tcbAxis], ['Proof kind', recordedProofKind], ['Witness', witAxis], ['Flags', tenAxis]]) {
      const cell = el('div', 'a-xray-cell');
      cell.appendChild(el('span', 'a-xray-k', axName));
      cell.appendChild(el('strong', 'a-xray-v', axVal));
      xPrism.appendChild(cell);
    }
    s4.appendChild(xPrism);
    body.appendChild(s4);
    // ---- the third channel: how this statement touches the world (only when the atlas carries the layer)
    if (empRole) {
      try { body.appendChild(touchesTheWorld(i, empRole, nd, markShape)); } catch (e) { console.error(e); body.appendChild(el('div', 'a-muted', 'Could not render the empirical section: ' + (e && e.message))); }
    }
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
    const s7 = sec('Rested on by (' + down.length + ')'); s7.appendChild(down.length ? list(down, 12, 'down') : el('div', 'a-muted', 'no recorded consumers'));
    body.appendChild(s7);
    // provenance
    const s8 = sec('Provenance');
    const vdl = el('dl', 'a-kv');
    const vkv = (k, v) => { vdl.appendChild(el('dt', null, k)); vdl.appendChild(el('dd', null, v)); };
    vkv('file origin estimate', S.BRTH[i] ? 'session ' + S.BRTH[i] : 'unknown');
    if (m !== NONE_U16) vkv('file last commit', formatFileCommit(md && md.prov));
    if (S.PROV[i]) vkv('sorry closed', 'session ' + S.PROV[i]);
    if (nd && nd.sorry && Array.isArray(nd.sorry.attempts) && nd.sorry.attempts.length) {
      vkv('attempt sessions', nd.sorry.attempts.map((p2) => (Array.isArray(p2) ? 's' + p2[0] + (p2[1] ? ' (' + p2[1] + ')' : '') : String(p2))).join(', '));
    }
    s8.appendChild(vdl);
    body.appendChild(s8);
    // actions
    body.appendChild(actions([
      { label: 'Light ancestry', title: 'Pulse the chain this statement rests on, down to the bedrock (P)', fn: () => app.pulse && app.pulse(i) },
      { label: 'full viewer ↗', href: '/?file=' + encodeURIComponent(file) + '#L' + line, blank: true, title: 'Open in the dashboard source viewer' },
      { label: 'Graph view ↗', href: graphFileHref(file), blank: true, title: 'Find this exact file in the dashboard Graph view' },
      { label: 'Copy link', fn: (ev) => copyLink(ev.currentTarget) },
    ]));
    root.appendChild(body);
  }
  // ---------------------------------------------------------------- touches the world (s888)
  // Every figure comes from the bin (role, klass bits, band position) or the shard's emp record
  // (exact Fraction strings from the Lean literal, the YAML row labelled as such); every string is
  // count-free; a verdict word appears only beside the fact that earns it.
  function touchesTheWorld(i, role, nd, markShape) {
    const s = sec('Touches the world');
    { const h4 = s.querySelector('h4'); if (h4) gloss(h4, 'validation-as-proof'); }
    const q = S.EMPQ[i], x = S.EMPX[i];
    const roleName = EMP_ROLE_NAMES[role] || 'none';
    const em = nd && nd.emp ? nd.emp : null;
    const klassName = EMP_KLASS_NAMES[q & EMPQ.KLASS_MASK] || 'unscored';
    const byC = klassName === 'SELF_BANDED_TAUTOLOGY' || klassName === 'UNDEFINED_ZERO_WIDTH' || klassName === 'UNFALSIFIABLE_BY_WIDTH' || !!(x & EMPX.DEFINITIONAL);
    const dl = el('dl', 'a-kv');
    const kv = (k, v) => { dl.appendChild(el('dt', null, k)); const d = el('dd'); if (typeof v === 'string') d.textContent = v; else d.appendChild(v); dl.appendChild(d); };
    const link = (href, text) => { const a = el('a', null, text); a.href = href; a.target = '_blank'; a.rel = 'noopener'; return a; };
    // the role, in words; every role the pipeline recorded when there are several
    let roleLine = ROLE_WORD[roleName] || roleName;
    if (em && Array.isArray(em.roles) && em.roles.length > 1) roleLine += ' (also: ' + em.roles.filter((r2) => r2 !== roleName).map((r2) => (ROLE_WORD[r2] || r2)).join('; ') + ')';
    if (markShape) roleLine += ' — drawn as ' + (MARK_SHORT[markShape] || markShape);
    kv('role', roleLine);
    if (!em) { kv('details', nd ? 'no empirical record in this shard' : 'loading…'); s.appendChild(dl); return s; }
    const isDatum = role === EMP_ROLE.measurement || role === EMP_ROLE.datum_record;
    const isBand = role === EMP_ROLE.prediction || role === EMP_ROLE.derived || role === EMP_ROLE.falsifier || role === EMP_ROLE.negation || role === EMP_ROLE.mutant_rejected || role === EMP_ROLE.falsifier_chain;
    const emp = (pal && pal.css && pal.css.emp) || {};
    if (isDatum) {
      const v = fracToNum(em.v), u = fracToNum(em.u);
      if (v !== null) kv('value', fmtMeasure(v, u) + (em.un ? ' ' + em.un : '') + (em.v && /\//.test(String(em.v)) ? '  (exact: ' + em.v + (em.u ? ' ± ' + em.u : '') + ')' : ''));
      if (em.un) kv('unit', em.un + ' (from the @experiment block)');
      if (em.l_dimension) kv('dimension', String(em.l_dimension).replace(/^Dimension\./, ''));
      if (em.dn) kv('experiment', em.dn);
      if (em.l_source || em.cite) kv('source', em.l_source || em.cite);
      if (em.l_year || em.y) kv('year', String(em.l_year || em.y));
      if (em.lab) kv('lab', em.lab + ' (from the @experiment block)');
      const doi = em.l_doi || em.doi;
      if (doi) kv('DOI', link('https://doi.org/' + doi, doi + ' ↗'));
      if (em.tb || em.bn) kv('theory bound', (em.bn ? em.bn : '') + (em.tb ? (em.bn ? ' — ' : '') + em.tb : '') + ' (from the @experiment block)');
      if (em.w) kv('witness level', 'declared ' + em.w);
      if (em.pass !== undefined && em.pass !== null) kv('YAML says', 'pass: ' + String(em.pass) + ' (hand-authored; only a proved negation on another statement corroborates a miss)');
      if (em.rows && em.rows > 1) kv('benchmark rows', em.rows + ' rows share this record');
      if (em.toy) kv('hygiene', 'flagged a toy record by the measurement-hygiene report');
      if (role === EMP_ROLE.datum_record) kv('benchmark row', 'none — a theory constant, a toy, or a demonstration');
      if (em.d) { const di = atlas.byName.get(String(em.d)); kv('⊢ derived lock in this file', di !== undefined ? nodeButton(di) : el('span', 'a-plain', String(em.d))); }
    }
    if (isBand) {
      // the picture: the proved band as a wash, the datum as a bead with whiskers
      const lo = em.b ? fracToNum(em.b[0]) : null, hi = em.b ? fracToNum(em.b[1]) : null;
      const val = fracToNum(em.mv), sg = fracToNum(em.mu);
      // data/verdict.js decides: own miss, mutant, a falsifier or negation role (outside), then
      // CONTAINED over NEGATED, as the producer's tally counts a prediction or derived lock
      const vk = empVerdict(role, q);
      const beadCol = vk === 'own-miss' ? (emp.ownMiss || pal.css.red) : vk === 'mutant' ? (emp.mutant || pal.css.text3) : vk === 'outside' ? (emp.outside || pal.css.text2)
        : byC ? ((emp.klass && emp.klass[3]) || pal.css.text3) : klassName === 'DISCRIMINATING' ? ((emp.klass && emp.klass[0]) || pal.css.text) : klassName === 'WEAK' ? ((emp.klass && emp.klass[1]) || pal.css.text2) : ((emp.klass && emp.klass[2]) || pal.css.text3);
      let picVal = val;
      if (picVal === null && role === EMP_ROLE.negation && em.lit !== undefined) picVal = fracToNum(em.lit);
      if (picVal !== null && (lo !== null || hi !== null)) {
        const svg = bandDotSvg({ lo, hi, openHi: !!(x & EMPX.OPEN_HIGH) || hi === null, openLo: !!(x & EMPX.OPEN_LOW) || lo === null, val: picVal, sigma: sg || 0, color: beadCol, ground: pal && pal.css ? pal.css.stage : undefined,
          title: 'The proved band as a wash, the datum as a bead with its ±σ whiskers' });
        if (svg) { const wrap = el('div', 'a-bd-wrap'); wrap.appendChild(svg); s.appendChild(wrap); }
      }
      if (em.braw) kv('bound (Lean)', String(em.braw));
      if (em.b) kv('band', '[' + (lo === null ? '−∞' : fmtNum(lo)) + ', ' + (hi === null || (x & EMPX.OPEN_HIGH) ? '∞' : fmtNum(hi)) + ']' + ((x & EMPX.APPROX_ENDPOINT) ? ' — an endpoint is approximate here; the exact bound is the Lean text' : ''));
      if (val !== null) kv('datum', fmtMeasure(val, sg) + (em.mv && /\//.test(String(em.mv)) ? '  (exact: ' + em.mv + (em.mu ? ' ± ' + em.mu : '') + ')' : ''));
      if (role === EMP_ROLE.negation && em.lit !== undefined) kv('proves', em.lit + ' ∉ the interval');
      // the verdict: icon + word, only beside the fact that earns it; then any
      // negation riding on the statement (both worded in data/verdict.js)
      if (VERDICT_LINE[vk]) kv('verdict', VERDICT_LINE[vk]);
      const negNote = negationNote(role, q, x);
      if (negNote) kv('note', negNote);
      // accuracy: the approach margin in decades, with its class word
      if (typeof em.m === 'number' && Number.isFinite(em.m)) kv('margin', em.m.toFixed(2) + ' decades of room before the theorem would have broken — ' + (KLASS_WORD[klassName] || klassName));
      else if (byC) kv('margin', 'not on the ramp — ' + (KLASS_WORD[klassName] || 'could not have failed by construction'));
      else if (klassName !== 'unscored' || em.k) kv('class', KLASS_WORD[em.k || klassName] || (em.k || klassName));
      if (typeof em.sd === 'number' && Number.isFinite(em.sd)) kv('slack', em.sd.toFixed(2) + ' decades (band width over measurement width)');
      if (em.side) kv('binding side', em.side + ((x & EMPX.EDGE_FROM_DATA) ? ' — this edge was set from the data itself' : ''));
      if (x & EMPX.DEFINITIONAL) kv('witness level', 'declared definitional — the band was set by definition, not by a test');
      if (em.sk) kv('claim', em.sk + (em.via ? ' — inherited from the instance ' + String(em.via).replace(/^PhysProof\./, '') : ''));
      if (Array.isArray(em.meas) && em.meas.length) { const box = el('ul', 'a-list'); for (const mi of em.meas.slice(0, 4)) { const li = el('li'); li.appendChild(nodeButton(mi)); box.appendChild(li); } kv('measurement', box); }
      if (em.mf) kv('measured in', String(em.mf));
      if (em.d) { const di = atlas.byName.get(String(em.d)); kv('⊢ derived lock in this file', di !== undefined ? nodeButton(di) : el('span', 'a-plain', String(em.d))); }
      if (role === EMP_ROLE.derived) kv('lock', 'named ' + '_matches_derived' + ' — the bound is a kernel computation in this library' + (em.outside_pill_scope ? ' (outside the dashboard pill’s scope)' : ''));
      if (em.hyp) kv('chain', 'the containment is a hypothesis of this statement (modus tollens)');
    }
    if (Array.isArray(em.ds) && em.ds.length) kv('docstring says', em.ds.map((d) => '«' + d + '»').join(', '));
    if (role === EMP_ROLE.triangle && Array.isArray(em.meas)) kv('built from', em.meas.length + ' cited measurements');
    if (role === EMP_ROLE.anchored && Array.isArray(em.meas) && em.meas.length) { const box = el('ul', 'a-list'); for (const mi of em.meas.slice(0, 4)) { const li = el('li'); li.appendChild(nodeButton(mi)); box.appendChild(li); } kv('mentions', box); }
    s.appendChild(dl);
    // plain language: the authored analogy for this role x class, with its confidence and where it breaks
    const plg = plgFor(roleName, klassName, byC);
    if (plg) {
      const p = el('div', 'a-plain', plg.text); p.style.marginTop = '6px'; s.appendChild(p);
      const c = el('span', 'a-conf', 'confidence ' + plg.conf + ' · ' + PLG_BAND(plg.conf)); c.title = 'How faithfully the analogy preserves the real structure (0–100)'; s.appendChild(c);
      s.appendChild(el('div', 'a-muted', 'Where this breaks: ' + plg.breaks));
    }
    // provenance: the three timestamps this section was joined from
    const src = em.src || {};
    const vsrc = (atlas.validation && atlas.validation.sources) || {};
    const stamp = ['benchmark ' + String(src.benchmark || vsrc.benchmark || '?').slice(0, 10), 'slack ' + String(src.slack || vsrc.slack || '?').slice(0, 10) + (src.slackRefreshed ? ' (refreshed in memory at build)' : ''), vsrc.matrix ? 'matrix ' + String(vsrc.matrix).slice(0, 10) : ''].filter(Boolean).join(' · ');
    const st2 = el('div', 'a-muted', 'joined from: ' + stamp); st2.style.cssText = 'font-size:11px;margin-top:4px'; s.appendChild(st2);
    return s;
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
    tkv('file origin estimate', S.MBRT[m] ? 'session ' + S.MBRT[m] : 'unknown');
    tkv('file last commit', formatFileCommit(md && md.prov));
    // module edges
    let outMods = 0; for (let j = S.MEOF[m]; j < S.MEOF[m + 1]; j++) outMods++;
    tkv('imports (by use)', outMods + ' files');
    s2.appendChild(tdl);
    let mPure = 0, mCompiler = 0, mAxiom = 0, mSorry = 0, mUnrecorded = 0;
    for (let i = S.MOFF[m]; i < S.MOFF[m + 1]; i++) {
      const stI = S.STAT[i], trI = S.TRST[i];
      if (stI === STATUS.SORRY_OPEN || stI === STATUS.SORRY_PERMANENT || stI === STATUS.SORRY_TAINTED || trI === TRUST.SORRY) mSorry++;
      else if (stI === STATUS.AXIOM || stI === STATUS.CARRIES_AXIOM || stI === STATUS.AXIOM_DISCHARGED || (trI >= 1 && trI <= 4)) mAxiom++;
      else if (stI === STATUS.COMPILER_TRUSTED || trI === TRUST.COMPILER_TRUSTED) mCompiler++;
      else if (stI === STATUS.KERNEL_PURE && trI === TRUST.KERNEL_PURE) mPure++;
      else mUnrecorded++;
    }
    const mPrism = el('div', 'a-xray-prism');
    for (const [kLbl, vVal] of [['Kernel-Pure', String(mPure)], ['native_decide', String(mCompiler)], ['User Axiom', String(mAxiom)], ['sorryAx / Unrec', mSorry + ' / ' + mUnrecorded]]) {
      const cell = el('div', 'a-xray-cell');
      cell.appendChild(el('span', 'a-xray-k', kLbl));
      cell.appendChild(el('strong', 'a-xray-v', vVal));
      mPrism.appendChild(cell);
    }
    s2.appendChild(mPrism);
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
      { label: 'Graph view ↗', href: graphFileHref(file), blank: true },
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
    const purePct = th ? (pure === th ? '100' : (Math.floor(1000 * pure / th) / 10).toFixed(1)) : '0';
    const s1 = sec('Honesty tally (' + n + ' declarations · ' + th + ' theorems · ' + purePct + '% of theorems kernel-pure)');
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

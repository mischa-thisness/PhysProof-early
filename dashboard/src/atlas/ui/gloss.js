// Proof Atlas — glossary rollovers: the PLAIN gloss, where the jargon is.
//
// One shared popover for the whole page, delegated from the stage root; any
// element carrying data-gloss="<id>" (set via the exported gloss() helper —
// explicit, curated, never regex auto-linking) gets a dotted underline and,
// on hover (250 ms), keyboard focus, or touch tap, the glossary entry's
// plain-language excerpt with a link to the full entry. The excerpts are
// BAKED INTO the bundle at build time (data/gloss.gen.js, generated from
// dashboard/src/html/glossary.js by scripts/atlas-gloss-gen.mjs, fail-loud
// on a missing id) — no fetch, no KV, works offline.
import { GLOSS } from '../data/gloss.gen.js';

// Where a STATUS pill should point: the nearest glossary entry that explains
// the word on the pill. Shared by inspect and the Book so the two agree.
export const STATUS_GLOSS = {
  KERNEL_PURE: 'kernel-pure', CARRIES_AXIOM: 'axiom-closure', AXIOM: 'axiom-closure',
  AXIOM_DISCHARGED: 'axiom-discharge', CONDITIONAL_FORM: 'conditional-form',
  VACUOUS: 'proof-kind', SORRY_OPEN: 'sorry-db', SORRY_PERMANENT: 'sorry-db',
  SORRY_TAINTED: 'sorry-db', COMPILER_TRUSTED: 'native-decide',
  UNCENSUSED: 'honest-count', BEDROCK_STAR: 'bedrock-star', BEDROCK_PLATE: 'bedrock',
};

export function gloss(el, id) {
  if (!GLOSS[id]) return el;              // unknown id: mark nothing, never throw
  el.dataset.gloss = id;
  el.classList.add('a-glossable');
  if (el.tabIndex < 0 && el.tagName !== 'A' && el.tagName !== 'BUTTON') el.tabIndex = 0;
  return el;
}

export function createGloss(root) {
  if (!root) return { hide: () => {} };
  const pop = document.createElement('div');
  pop.id = 'atlas-glosspop'; pop.setAttribute('role', 'tooltip'); pop.hidden = true;
  const t = document.createElement('strong');
  const p = document.createElement('p');
  const a = document.createElement('a'); a.target = '_blank'; a.rel = 'noopener'; a.textContent = 'full entry →';
  pop.append(t, p, a);
  root.appendChild(pop);

  let showTimer = 0, hideTimer = 0, openFor = null;
  function show(el) {
    if (window.PPGlossary) { hide(); return; }
    const id = el.dataset.gloss; const e = GLOSS[id]; if (!e) return;
    openFor = el;
    t.textContent = e.t; p.textContent = e.p; a.href = '/glossary#' + id;
    pop.hidden = false;
    el.setAttribute('aria-describedby', 'atlas-glosspop');
    // position: below the term, clamped into the root; flip above when the
    // bottom would clip
    const rr = root.getBoundingClientRect(), tr = el.getBoundingClientRect();
    pop.style.left = '0px'; pop.style.top = '0px';       // measure at origin
    const pw = pop.offsetWidth, ph = pop.offsetHeight;
    let x = tr.left - rr.left + Math.min(0, rr.right - tr.left - pw - 8);
    let y = tr.bottom - rr.top + 6;
    if (y + ph > rr.height - 8) y = tr.top - rr.top - ph - 6;
    pop.style.left = Math.max(8, Math.round(x)) + 'px';
    pop.style.top = Math.max(8, Math.round(y)) + 'px';
  }
  function hide() {
    clearTimeout(showTimer); clearTimeout(hideTimer);
    if (openFor) openFor.removeAttribute('aria-describedby');
    openFor = null; pop.hidden = true;
  }
  root.addEventListener('pointerover', (ev) => {
    if (window.PPGlossary) { hide(); return; }
    const el = ev.target && ev.target.closest && ev.target.closest('[data-gloss]');
    if (el) { clearTimeout(showTimer); clearTimeout(hideTimer); showTimer = setTimeout(() => show(el), 250); return; }
    if (pop.contains(ev.target)) { clearTimeout(hideTimer); return; }   // popover is hoverable (its link is clickable)
    if (!pop.hidden) { clearTimeout(hideTimer); hideTimer = setTimeout(hide, 160); }
    clearTimeout(showTimer);
  });
  root.addEventListener('focusin', (ev) => {
    if (window.PPGlossary) { hide(); return; }
    const el = ev.target && ev.target.closest && ev.target.closest('[data-gloss]');
    if (el) show(el); else if (!pop.contains(ev.target)) hide();
  });
  // touch: first tap opens (and, on a link/button, still activates — the
  // popover is additive, never a click trap); tapping elsewhere closes
  root.addEventListener('pointerdown', (ev) => {
    if (window.PPGlossary) { hide(); return; }
    if (ev.pointerType !== 'touch') return;
    const el = ev.target && ev.target.closest && ev.target.closest('[data-gloss]');
    if (el) { if (openFor === el) hide(); else show(el); }
    else if (!pop.contains(ev.target)) hide();
  });
  document.addEventListener('keydown', (ev) => { if (ev.key === 'Escape' && !pop.hidden) hide(); });
  root.addEventListener('scroll', hide, true);
  return { hide };
}

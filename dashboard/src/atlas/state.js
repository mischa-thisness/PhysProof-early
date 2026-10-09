// Proof Atlas — URL-backed store.
//
// {layout:'sun'|'strata', lens:'purity'|'kind'|'region'|'age'|'frontier'|'empirical',
//  stage:'galaxy'|'blueprint', zone:'<SECTOR>/<band>'|null,
//  focus:'d:<fullName>'|'m:<Module.Path>'|'r:<slug>'|'b:<Const>'|null,
//  v:'x,y,s', t:<session>|null, names:'plain'|'lean', book:bool, tour:'<pathway-id>'|null, stop:<int>|null, debug, nogl}
// pushState on focus change; debounced replaceState (250 ms) for the camera;
// popstate restores focus + camera. Query keys: layout lens stage zone focus v
// t names book tour stop debug nogl.

export const LAYOUTS = new Set(['sun', 'strata']);
// 'empirical' (s888) is accepted by the URL and coerced back to 'purity' by main.js when the atlas carries no experimental data
export const LENSES = new Set(['purity', 'kind', 'region', 'age', 'frontier', 'empirical']);
export const STAGES = new Set(['galaxy', 'blueprint']);
export const NAMES = new Set(['plain', 'lean']);
// Zone strings are "<SECTOR>/<band>": the region slug uppercased (letters,
// digits and dashes) and a 1-based depth-band number (0 = the bedrock core).
export const ZONE_RE = /^[A-Z0-9-]{1,24}\/\d{1,2}$/;

export function fromURL(search) {
  const q = new URLSearchParams(search || (typeof location !== 'undefined' ? location.search : ''));
  const layout = q.get('layout');
  const lens = q.get('lens');
  const stage = q.get('stage');
  const zone = (q.get('zone') || '').toUpperCase();
  const names = q.get('names');
  const t = q.get('t');
  const focus = q.get('focus');
  const v = q.get('v');
  return {
    layout: LAYOUTS.has(layout) ? layout : 'sun',
    lens: LENSES.has(lens) ? lens : 'purity',
    stage: STAGES.has(stage) ? stage : 'galaxy',
    zone: ZONE_RE.test(zone) ? zone : null,
    focus: focus && /^[dmrb]:.+/.test(focus) ? focus : null,
    v: v && /^-?[\d.]+,-?[\d.]+,[\d.]+$/.test(v) ? v : null,
    t: t !== null && /^\d{1,5}$/.test(t) ? parseInt(t, 10) : null,
    names: NAMES.has(names) ? names : 'plain',
    book: q.get('book') === '1',
    validation: /^[a-zA-Z0-9_.'-]{1,180}$/.test(q.get('validation') || '') ? q.get('validation') : null,
    tour: /^[a-z0-9-]{1,40}$/.test(q.get('tour') || '') ? q.get('tour') : null,
    stop: /^\d{1,3}$/.test(q.get('stop') || '') ? parseInt(q.get('stop'), 10) : null,
    debug: q.get('debug') === '1',
    nogl: q.get('nogl') === '1',
  };
}

export function toQuery(state) {
  const q = new URLSearchParams();
  if (state.layout && state.layout !== 'sun') q.set('layout', state.layout);
  if (state.lens && state.lens !== 'purity') q.set('lens', state.lens);
  if (state.stage && state.stage !== 'galaxy') q.set('stage', state.stage);
  if (state.zone) q.set('zone', state.zone);
  if (state.focus) q.set('focus', state.focus);
  if (state.v) q.set('v', state.v);
  if (state.t !== null && state.t !== undefined) q.set('t', String(state.t));
  if (state.names && state.names !== 'plain') q.set('names', state.names);
  if (state.book) q.set('book', '1');
  if (state.validation) q.set('validation', state.validation);
  if (state.tour) { q.set('tour', state.tour); if (state.stop !== null && state.stop !== undefined && state.stop > 0) q.set('stop', String(state.stop)); }
  if (state.debug) q.set('debug', '1');
  if (state.nogl) q.set('nogl', '1');
  const s = q.toString();
  return s ? '?' + s : '';
}

export function createStore(initial) {
  const state = Object.assign({}, initial);
  const listeners = new Set();
  let replaceTimer = 0;
  let suppress = false;

  function emit(keys) {
    for (const fn of listeners) { try { fn(state, keys); } catch (e) { console.error(e); } }
  }
  function writeURL(push) {
    if (typeof history === 'undefined' || suppress) return;
    const url = location.pathname + toQuery(state) + location.hash;
    try {
      if (push) history.pushState({ atlas: snapshot() }, '', url);
      else history.replaceState({ atlas: snapshot() }, '', url);
    } catch (e) { /* opaque origins refuse; harmless */ }
  }
  function snapshot() {
    return { layout: state.layout, lens: state.lens, stage: state.stage, zone: state.zone, focus: state.focus, v: state.v, t: state.t, names: state.names, book: state.book, validation: state.validation, tour: state.tour, stop: state.stop, debug: state.debug, nogl: state.nogl };
  }
  const store = {
    get: () => state,
    subscribe(fn) { listeners.add(fn); return () => listeners.delete(fn); },
    // set(patch, {push}) — focus changes push, everything else replaces (debounced).
    set(patch, opts) {
      opts = opts || {};
      const changed = [];
      for (const k of Object.keys(patch)) {
        if (state[k] !== patch[k]) { state[k] = patch[k]; changed.push(k); }
      }
      if (!changed.length) return;
      emit(changed);
      if (opts.silent || suppress) return;
      const push = opts.push !== undefined ? opts.push : changed.includes('focus');
      if (push) { clearTimeout(replaceTimer); writeURL(true); }
      else {
        clearTimeout(replaceTimer);
        replaceTimer = setTimeout(() => writeURL(false), 250);
      }
    },
    // Explicit navigation such as Fit map commits its final camera before a
    // reload; pointer-driven updates still use the debounce above.
    flush() { clearTimeout(replaceTimer); writeURL(false); },
    snapshot,
    // Restore from popstate without writing the URL back.
    restore(snap) {
      clearTimeout(replaceTimer);
      suppress = true;
      try { store.set(snap, { silent: false }); } finally { suppress = false; }
    },
  };
  if (typeof window !== 'undefined') {
    window.addEventListener('popstate', (ev) => {
      const snap = (ev.state && ev.state.atlas) || fromURL(location.search);
      const patch = {};
      for (const k of ['layout', 'lens', 'stage', 'zone', 'focus', 'v', 't', 'names', 'book', 'validation', 'tour', 'stop']) patch[k] = snap[k] === undefined ? null : snap[k];
      if (patch.layout === null) patch.layout = 'sun';
      if (patch.lens === null) patch.lens = 'purity';
      if (patch.stage === null) patch.stage = 'galaxy';
      if (patch.names === null) patch.names = 'plain';
      if (patch.book === null) patch.book = false;
      store.restore(patch);
    });
  }
  return store;
}

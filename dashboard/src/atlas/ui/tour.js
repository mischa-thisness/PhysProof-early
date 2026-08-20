// Proof Atlas — guided tours: the named pathways as narrated walkthroughs.
//
// A tour is a pathway played one stop at a time. The pipeline ships each
// pathway with `stops` — one entry PER proof-chain step id, `{f, l, d}` =
// file, human label, narration — while `steps` stays the deduplicated file
// list the route polyline draws. Two consecutive stops can therefore share a
// file: the camera holds still and only the prose advances, which is the
// correct reading of "two chapters in one file".
//
// The player is deliberately user-paced (no autoplay): Next/Prev, clickable
// progress dots, ← → while a tour is active, Esc to leave. Every advance is
// announced to the screen reader through the app's say(). The card renders
// from manifest data only; a pathway without `stops` (an older manifest)
// falls back to its `steps` files with the file name as the label, so the
// feature degrades instead of breaking — the margin's contract.
export function createTour(el, atlas, opts) {
  opts = opts || {};
  const app = opts.app || {};
  const pathways = Array.isArray(atlas.manifest && atlas.manifest.pathways) ? atlas.manifest.pathways : [];
  if (!el) return { start: () => false, exit: () => {}, next: () => {}, prev: () => {}, goto: () => {}, isActive: () => false, current: () => null, byId: () => -1 };

  let active = -1;      // pathway index
  let stop = -1;        // stop index within the pathway
  let stops = [];       // resolved stops for the active pathway

  el.hidden = true;
  el.innerHTML = '';
  const swatch = document.createElement('span'); swatch.className = 'a-tour-swatch';
  const title = document.createElement('strong'); title.className = 'a-tour-route';
  const count = document.createElement('span'); count.className = 'a-tour-count';
  const x = document.createElement('button'); x.type = 'button'; x.className = 'a-x'; x.innerHTML = '&times;';
  x.setAttribute('aria-label', 'Leave the tour');
  x.addEventListener('click', () => exit());
  const head = document.createElement('div'); head.className = 'a-tour-head';
  head.append(swatch, title, count, x);
  const stopTitle = document.createElement('h3'); stopTitle.className = 'a-tour-stop';
  const prose = document.createElement('p'); prose.className = 'a-tour-prose';
  const file = document.createElement('code'); file.className = 'a-tour-file';
  const dots = document.createElement('div'); dots.className = 'a-tour-dots'; dots.setAttribute('role', 'tablist');
  const prev = document.createElement('button'); prev.type = 'button'; prev.className = 'a-btn a-small'; prev.textContent = '← Prev';
  const next = document.createElement('button'); next.type = 'button'; next.className = 'a-btn a-small a-tour-next';
  prev.addEventListener('click', () => step(-1));
  next.addEventListener('click', () => { if (stop >= stops.length - 1) exit(); else step(1); });
  const nav = document.createElement('div'); nav.className = 'a-tour-nav';
  nav.append(prev, dots, next);
  el.append(head, stopTitle, prose, file, nav);
  el.setAttribute('role', 'region');
  el.setAttribute('aria-label', 'Guided tour');

  function byId(id) { return pathways.findIndex((p) => p && p.id === id); }
  function resolvedStops(pw) {
    if (Array.isArray(pw.stops) && pw.stops.length) return pw.stops;
    // older manifest: fall back to the polyline files, labelled by file name
    return (pw.steps || []).map((f) => ({ f, l: String(f).split('/').pop().replace(/\.lean$/, ''), d: '' }));
  }

  function render() {
    const pw = pathways[active]; if (!pw) return;
    swatch.style.background = pw.color || '';
    title.textContent = pw.label || pw.id;
    count.textContent = 'stop ' + (stop + 1) + ' of ' + stops.length;
    const sp = stops[stop] || {};
    stopTitle.textContent = sp.l || '';
    prose.textContent = sp.d || '';
    prose.hidden = !sp.d;
    file.textContent = sp.f || '';
    prev.disabled = stop <= 0;
    next.textContent = stop >= stops.length - 1 ? 'Finish' : 'Next →';
    dots.innerHTML = '';
    stops.forEach((s2, k) => {
      const d = document.createElement('button'); d.type = 'button'; d.className = 'a-tour-dot' + (k === stop ? ' is-here' : '');
      d.setAttribute('aria-label', 'Stop ' + (k + 1) + ': ' + (s2.l || s2.f));
      d.setAttribute('aria-selected', k === stop ? 'true' : 'false');
      d.addEventListener('click', () => goto(k));
      dots.appendChild(d);
    });
  }

  function announce() {
    const pw = pathways[active]; const sp = stops[stop] || {};
    if (app.say) app.say('Tour ' + (pw.label || pw.id) + ', stop ' + (stop + 1) + ' of ' + stops.length + ': ' + (sp.l || '') + '. ' + (sp.d || ''));
  }

  function goto(k) {
    if (active < 0) return;
    stop = Math.max(0, Math.min(stops.length - 1, k | 0));
    render();
    if (app.onStop) app.onStop({ pathway: active, stop, file: (stops[stop] || {}).f });
    announce();
  }
  function step(dir) { goto(stop + (dir < 0 ? -1 : 1)); }

  function start(which, atStop) {
    const k = typeof which === 'string' ? byId(which) : which | 0;
    const pw = pathways[k];
    if (!pw) return false;
    stops = resolvedStops(pw);
    if (!stops.length) return false;
    active = k;
    el.hidden = false;
    if (app.onStart) app.onStart(k);
    goto(atStop | 0);
    return true;
  }

  function exit() {
    if (active < 0) return;
    const was = active;
    active = -1; stop = -1; stops = [];
    el.hidden = true;
    if (app.onExit) app.onExit(was);
    if (app.say) app.say('Tour ended.');
  }

  return {
    start, exit, next: () => { if (stop >= stops.length - 1) exit(); else step(1); }, prev: () => step(-1), goto,
    isActive: () => active >= 0,
    current: () => (active < 0 ? null : { pathway: active, id: (pathways[active] || {}).id, stop, of: stops.length, file: (stops[stop] || {}).f }),
    byId,
  };
}

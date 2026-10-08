// A keyboard-accessible index beside the spatial map. Counts describe source
// declarations, never an invented proof completion percentage.
export function createExplorer(el, atlas, app) {
  const S = atlas.S;
  const regions = Array.from({ length: atlas.R }, () => ({ modules: 0, declarations: 0 }));
  for (let m = 0; m < atlas.M; m++) if (regions[S.MREG[m]]) regions[S.MREG[m]].modules++;
  for (let i = 0; i < atlas.nDecl; i++) if (regions[S.REGN[i]]) regions[S.REGN[i]].declarations++;
  const make = (tag, cls, text) => { const e = document.createElement(tag); e.className = cls; if (text) e.textContent = text; return e; };
  const head = make('div', 'a-ex-head');
  const heading = make('h2', '', 'Explore the proof');
  const close = make('button', 'a-x', '×'); close.type = 'button'; close.setAttribute('aria-label', 'Close explorer'); close.onclick = app.close;
  head.append(heading, close);
  const body = make('div', 'a-ex-body');
  const intro = make('p', 'a-ex-intro', 'Choose a region, then follow the dependencies down to a statement.');
  const overview = make('button', 'a-ex-overview', 'All regions'); overview.type = 'button'; overview.onclick = app.overview;
  const count = make('span', 'a-ex-count', atlas.nDecl.toLocaleString() + ' declarations'); overview.append(count);
  const title = make('h3', 'a-ex-label', 'Regions');
  const list = make('div', 'a-ex-regions');
  const buttons = regions.map((r, i) => {
    const b = make('button', 'a-ex-region'); b.type = 'button'; b.dataset.region = String(i);
    b.style.setProperty('--region', 'var(--atlas-region-' + Math.min(12, i) + ')');
    const text = make('span', 'a-ex-region-text');
    text.append(make('strong', '', atlas.regionName(i)), make('span', '', r.modules + ' files · ' + r.declarations.toLocaleString() + ' declarations'));
    b.append(make('span', 'a-ex-dot'), text, make('span', 'a-ex-arrow', '↗'));
    b.title = atlas.regionGloss(i); b.onclick = () => app.region(i);
    list.append(b); return b;
  });
  body.append(intro, overview, title, list);
  const routes = atlas.manifest.pathways || [];
  if (routes.length) {
    const tours = make('details', 'a-ex-tours'); tours.append(make('summary', '', 'Guided journeys'));
    routes.forEach((r, i) => { const b = make('button', 'a-ex-route', r.label || r.id); b.type = 'button'; b.onclick = () => app.tour(i); tours.append(b); });
    body.append(tours);
  }
  const footer = make('p', 'a-ex-foot', 'Position shows dependency depth. Size shows reuse. Neither measures scientific importance.');
  el.replaceChildren(head, body, footer);
  return {
    select(region) {
      overview.setAttribute('aria-pressed', region < 0 ? 'true' : 'false');
      buttons.forEach((b, i) => b.setAttribute('aria-pressed', region === i ? 'true' : 'false'));
    },
  };
}

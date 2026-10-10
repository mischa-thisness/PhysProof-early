// Both this observatory and the Atlas read /api/unified-validation. Render data
// as text, never HTML; source names, references and comments are untrusted prose.
const $ = id => document.getElementById(id);
const node = (tag, text, cls) => { const n = document.createElement(tag); if (text !== undefined) n.textContent = text; if (cls) n.className = cls; return n; };
const pretty = s => (s || 'other').replaceAll('_', ' ').replace(/\b\w/g, c => c.toUpperCase());
const sourceURL = a => '/?file=' + encodeURIComponent(a.file) + '#L' + a.line;
const svgNode = (tag, attrs, text) => { const n = document.createElementNS('http://www.w3.org/2000/svg', tag); for (const [k, v] of Object.entries(attrs || {})) n.setAttribute(k, v); if (text !== undefined) n.textContent = text; return n; };
const colors = { registered: '#74dcc6', unregistered: '#efc47b', refutation: '#b6a4eb', unreviewed: '#718591' };
let data, selected, mode = 'registration', points = new Map(), visible = new Set();
const shortNumber = v => typeof v === 'number' ? (v !== 0 && (Math.abs(v) < .0001 || Math.abs(v) > 1e7) ? v.toExponential(4) : String(v)) : String(v ?? '—');

function color(row) { return mode === 'review' ? (row.review_status === 'reviewed_bound' ? colors.registered : colors.unreviewed) : row.registered ? colors.registered : row.claims.length ? colors.refutation : colors.unregistered; }
function sourceLink(anchor, label) { const a = node('a', label || anchor.name); a.href = sourceURL(anchor); return a; }

function drawCHSH() {
  const cert = data.chsh_certificate; if (!cert) return;
  $('uv-chsh').hidden = false;
  const rows = (cert.rows || []).map(id => data.rows.find(r => r.id === id));
  if (!rows.length || rows.some(r => !r || !Number.isFinite(r.value) || !Number.isFinite(r.uncertainty)) || !Number.isFinite(cert.numerator) || !(cert.denominator > 0)) { $('uv-radius-status').textContent = 'Certificate inputs are incomplete. The uncertainty demonstration is unavailable.'; $('uv-radius').disabled = true; return; }
  const limit = cert.numerator / cert.denominator;
  const limiting = rows.filter(r => r.uncertainty > 0 && Math.abs(Math.min((r.value - 2) / r.uncertainty, (2 * Math.sqrt(2) - r.value) / r.uncertainty) - limit) < 1e-6).map(r => r.lean_def.replace(/_chsh$/, '').replace(/(\d{4})/, ' $1').replaceAll('_', ' ').replace(/^./, c => c.toUpperCase())).join(', ');
  const threshold = cert.numerator + '/' + cert.denominator + ' ≈ ' + (cert.numerator / cert.denominator).toFixed(3);
  const scale = x => (x - 1.6) / 1.5 * 600;
  const update = () => {
    const ticks = Number($('uv-radius').value), k = ticks / 100;
    $('uv-radius-value').textContent = k.toFixed(2) + ' ×';
    const separated = ticks * cert.denominator < 100 * cert.numerator;
    const status = $('uv-radius-status'); status.dataset.separated = String(separated);
    status.textContent = !cert.current ? 'Source review is stale. The diagram is arithmetic only; refresh the certificate review.' :
      separated ? 'All ' + rows.length + ' recorded intervals remain inside (2, 2√2]. Certified threshold: k < ' + threshold + '.' + (limiting ? ' Limiting record: ' + limiting + '.' : '') :
        'The common separation is lost at k ≥ ' + threshold + '.' + (limiting ? ' Limiting record: ' + limiting + '.' : '') + ' This does not establish a local-hidden-variable explanation.';
    $('uv-windows').replaceChildren(...rows.map(row => {
      const low = row.value - k * row.uncertainty, high = row.value + k * row.uncertainty;
      const good = low > 2 && high <= 2 * Math.sqrt(2), color = good ? colors.registered : colors.unregistered;
      const wrap = node('div', undefined, 'uv-window-row'); wrap.dataset.id = row.id;
      const label = row.lean_def.replace(/_chsh$/, '').replace(/_eth$/, '').replace(/(\d{4})/, ' $1').replace('storz', 'Storz 2023').replaceAll('_', ' ').replace(/^./, c => c.toUpperCase());
      const button = node('button', label); button.type = 'button'; button.addEventListener('click', () => { choose(row.id); $('uv-detail').scrollIntoView({ block: 'start', behavior: 'auto' }); });
      const svg = svgNode('svg', { viewBox: '0 0 600 32', preserveAspectRatio: 'none', role: 'img', 'aria-label': label + ': ' + low.toFixed(4) + ' to ' + high.toFixed(4) });
      svg.append(svgNode('rect', { x: scale(2), y: 0, width: scale(2 * Math.sqrt(2)) - scale(2), height: 32, fill: '#74dcc610' }));
      for (const x of [2, 2 * Math.sqrt(2)]) svg.append(svgNode('line', { x1: scale(x), x2: scale(x), y1: 0, y2: 32, stroke: '#718591', 'stroke-dasharray': '2 4', 'vector-effect': 'non-scaling-stroke' }));
      svg.append(svgNode('line', { x1: scale(low), x2: scale(high), y1: 16, y2: 16, stroke: color, 'stroke-width': 2, 'vector-effect': 'non-scaling-stroke' }));
      for (const x of [low, high]) svg.append(svgNode('line', { x1: scale(x), x2: scale(x), y1: 10, y2: 22, stroke: color, 'vector-effect': 'non-scaling-stroke' }));
      svg.append(svgNode('line', { x1: scale(row.value), x2: scale(row.value), y1: 12, y2: 20, stroke: '#eef4f5', 'stroke-width': 4, 'vector-effect': 'non-scaling-stroke' }));
      wrap.append(button, svg, node('small', row.value.toFixed(4) + ' ± ' + (k * row.uncertainty).toFixed(4))); return wrap;
    }));
  };
  $('uv-chsh-source').append(sourceLink(cert.theorem, 'Read the certificate'), document.createTextNode(' · '), sourceLink(cert.radius_theorem, 'Read the sharp-threshold proof'));
  $('uv-radius').addEventListener('input', update); update();
}

function drawMap() {
  const svg = $('uv-map');
  const backdrop = svgNode('g', { 'aria-hidden': 'true' });
  for (let x = 20; x < 860; x += 28) for (let y = 10; y < 550; y += 28) backdrop.append(svgNode('circle', { cx: x, cy: y, r: .65, fill: '#a0b2bf', opacity: .12 }));
  for (const r of [88, 156, 240]) backdrop.append(svgNode('ellipse', { cx: 430, cy: 280, rx: r * 1.36, ry: r, fill: 'none', stroke: '#7ea4b4', 'stroke-opacity': .11, 'stroke-dasharray': r === 156 ? '3 9' : 'none' }));
  svg.append(backdrop);
  const domains = Object.keys(data.counts.domains).sort();
  const spokes = svgNode('g', { 'aria-hidden': 'true' }); svg.append(spokes);
  const root = svgNode('g', { 'aria-hidden': 'true' });
  root.append(svgNode('circle', { cx: 430, cy: 280, r: 67, fill: '#12242e', stroke: '#74dcc6', 'stroke-opacity': .6 }), svgNode('circle', { cx: 430, cy: 280, r: 75, fill: 'none', stroke: '#74dcc6', 'stroke-opacity': .17 }), svgNode('text', { x: 430, y: 282, 'text-anchor': 'middle', class: 'uv-core' }, '1'), svgNode('text', { x: 430, y: 307, 'text-anchor': 'middle', class: 'uv-root-label' }, 'SCOPED THEOREM'));
  const selectedPath = svgNode('path', { id: 'uv-selected-path', fill: 'none', stroke: '#74dcc6', 'stroke-width': 1.5, opacity: .7, 'stroke-dasharray': '4 5', 'aria-hidden': 'true' }); svg.append(selectedPath, root);
  domains.forEach((domain, index) => {
    const angle = -Math.PI / 2 + index * 2 * Math.PI / domains.length;
    const cx = 430 + Math.cos(angle) * 290, cy = 280 + Math.sin(angle) * 177;
    const rows = data.rows.filter(r => r.domain === domain);
    spokes.append(svgNode('path', { d: `M430,280 Q${430 + Math.cos(angle + .2) * 130},${280 + Math.sin(angle + .2) * 105} ${cx},${cy}`, fill: 'none', stroke: '#6b8d9b', 'stroke-opacity': .22 }));
    rows.forEach((row, j) => {
      const theta = j * 2.399963, radius = 5.2 * Math.sqrt(j);
      const x = cx + Math.cos(theta) * radius, y = cy + Math.sin(theta) * radius;
      const dot = svgNode('circle', { cx: x, cy: y, r: 3.6, fill: color(row), class: 'uv-dot', 'data-id': row.id });
      dot.append(svgNode('title', {}, row.display_name || row.name));
      dot.addEventListener('click', () => { if (visible.has(row.id)) choose(row.id); });
      svg.append(dot); points.set(row.id, { dot, x, y, cx, cy });
    });
    const labelY = cy + (Math.sin(angle) > .1 ? 1 : -1) * (5.2 * Math.sqrt(rows.length) + 24);
    const label = svgNode('text', { x: cx, y: labelY, 'text-anchor': 'middle' });
    const words = pretty(domain).split(' ');
    const lines = words.join(' ').length > 22 ? [words.slice(0, Math.ceil(words.length / 2)).join(' '), words.slice(Math.ceil(words.length / 2)).join(' ')] : [words.join(' ')];
    lines.forEach((line, k) => label.append(svgNode('tspan', { x: cx, dy: k ? 17 : 0 }, line)));
    svg.append(label);
  });
}

function recolor() {
  for (const row of data.rows) {
    const p = points.get(row.id); p.dot.setAttribute('fill', color(row)); p.dot.setAttribute('opacity', visible.has(row.id) ? 1 : .12);
    p.dot.setAttribute('r', row.id === selected ? 6 : 3.6); p.dot.setAttribute('stroke', row.id === selected ? '#fff' : 'none');
  }
  const entries = mode === 'review' ? [['Reviewed bound trail', ''], ['Needs review / stale', 'unreviewed']] : [['Registered comparison', ''], ['Refutation only', 'out'], ['Unregistered', 'open']];
  $('uv-legend').replaceChildren(...entries.map(([label, cls]) => { const span = node('span'); span.append(node('i', '', 'uv-key ' + cls), document.createTextNode(label)); return span; }));
}

function choose(id, updateURL = true) {
  const row = data.rows.find(r => r.id === id); if (!row) return;
  selected = id;
  if (updateURL) { const url = new URL(location.href); url.searchParams.set('experiment', id); history.replaceState(null, '', url); }
  const el = $('uv-detail'); el.replaceChildren();
  const reviewed = row.review_status === 'reviewed_bound';
  el.append(node('p', 'Benchmark annotation: ' + (row.metadata_pass === false ? 'flagged false' : row.metadata_pass === true ? 'true' : 'not recorded') + '. This metadata is distinct from the registered theorem and derivation review.', 'uv-note'));
  el.append(node('div', pretty(row.domain) + ' / ' + (row.year || 'undated'), 'uv-label'), node('h2', row.display_name || row.name));
  el.append(node('span', reviewed ? 'Reviewed bound trail' : row.review_status === 'stale_review' ? 'Review needs refresh' : 'Derivation trail unreviewed', 'uv-badge' + (reviewed ? '' : ' pending')));
  el.append(node('div', shortNumber(row.value) + ' ± ' + shortNumber(row.uncertainty), 'uv-reading'), node('div', row.unit || 'Unit not recorded', 'uv-dim'));
  el.append(node('p', 'Declared band: ' + (row.theory_bound || 'See the Lean statement'), 'uv-dim'));
  if (row.evidence_audit) {
    const audit = row.evidence_audit, section = node('section', undefined, 'uv-source-audit');
    section.dataset.current = String(audit.current);
    section.append(node('h3', audit.title), node('p', 'Source audit · ' + audit.author + ' · ' + audit.date + ' · ' + (audit.current ? 'Matches this source snapshot.' : 'Stale: source or annotation changed; refresh required.') + ' This is not a physical derivation review.', 'uv-note'), node('p', audit.finding));
    for (const [label,key] of [['Exact check','check'],['Limits','limits'],['What remains','next_action']]) section.append(node('h4',label),node('p',audit[key]));
    const links = node('ul');
    for (const step of audit.steps) { const li = node('li');li.append(sourceLink(step,step.label));links.append(li); }
    section.append(links);
    for (const source of audit.primary_sources) {
      const p = node('p'), a = node('a',source.label);a.href=source.url;a.target='_blank';a.rel='noopener noreferrer';
      p.append(a,document.createTextNode(' · '+source.note));section.append(p);
    }
    el.append(section);
  }
  if (row.review) el.append(node('p', row.review.claim, 'uv-dim'));
  else el.append(node('p', 'The formal comparison and the derivation of its physical prediction are separate checks. This row has no current authored derivation review.', 'uv-dim'));
  const ol = node('ol', undefined, 'uv-trail');
  for (const step of row.trail) { const li = node('li'); li.dataset.role = step.role; li.append(node('b', step.label), sourceLink(step)); ol.append(li); }
  el.append(ol, node('p', 'The trail is a reading guide. Its links do not assert that one step logically implies the next.', 'uv-dim'));
  const note = row.review ? row.review.inputs_note : 'Values and uncertainties are encoded inputs. A source reference or metadata pass flag alone does not certify the experiment or derive its prediction.';
  el.append(node('p', note, 'uv-note'));
  if (row.review) {
    const limits = node('details'); limits.append(node('summary', 'Scope and review limits'), node('p', row.review.limits), node('p', 'Source review: ' + row.review.author + ' · ' + row.review.date)); el.append(limits);
  }
  const claims = node('details'); claims.append(node('summary', row.claims.length + ' registered claims · ' + row.source_leads.length + ' source leads'));
  const ul = node('ul');
  for (const claim of row.claims) { const li = node('li'); li.append(document.createTextNode(pretty(claim.kind) + ': '), sourceLink(claim)); ul.append(li); }
  claims.append(ul);
  if (row.source_leads.length) {
    claims.append(node('p', 'These names occur in the same source file. They are leads for review, not evidence that this row’s prediction has been derived.'));
    const leads = node('ul'); for (const lead of row.source_leads) { const li = node('li'); li.append(sourceLink(lead)); leads.append(li); } claims.append(leads);
  }
  el.append(claims);
  const ref = node('p', row.reference || 'No reference recorded.', 'uv-dim');
  const doiValue = String(row.doi || '').replace(/^https?:\/\/(?:dx\.)?doi\.org\//, '');
  if (/^10\.\d{4,9}\//.test(doiValue)) { const doi = node('a', 'Source ↗'); doi.href = 'https://doi.org/' + doiValue; doi.target = '_blank'; doi.rel = 'noopener noreferrer'; ref.append(document.createTextNode(' '), doi); } el.append(ref);
  const actions = node('div', undefined, 'uv-actions'); const atlas = node('a', 'Trace in Atlas ↗', 'uv-button primary'); atlas.href = '/atlas?validation=' + encodeURIComponent(row.id); actions.append(atlas, sourceLink(row.measurement, 'Lean source')); el.append(actions);
  $('uv-live').textContent = 'Selected ' + (row.display_name || row.name) + '. ' + (reviewed ? 'Reviewed bound trail.' : 'Derivation review pending.');
  const p = points.get(id);
  $('uv-selected-path').setAttribute('d', `M430,280 Q${p.cx},280 ${p.cx},${p.cy} L${p.x},${p.y}`);
  document.querySelectorAll('#uv-rows tr').forEach(tr => tr.dataset.selected = String(tr.dataset.id === selected)); recolor();
}

function filter() {
  const q = $('uv-search').value.toLowerCase().trim(), domain = $('uv-domain').value, status = $('uv-status').value;
  const rows = data.rows.filter(r => (!domain || r.domain === domain) &&
    (!q || [r.display_name, r.name, r.lean_def, r.reference, r.lab].join(' ').toLowerCase().includes(q)) &&
    (!status || (status === 'flagged' ? r.metadata_pass === false : status === 'registered' ? r.registered : status === 'unregistered' ? !r.registered : status === 'reviewed' ? r.review_status === 'reviewed_bound' : r.review_status !== 'reviewed_bound')));
  const url = new URL(location.href); for (const [key,id] of [['q','uv-search'],['domain','uv-domain'],['status','uv-status']]) { const value = $(id).value; if(value)url.searchParams.set(key,value);else url.searchParams.delete(key); } history.replaceState(null,'',url);
  visible = new Set(rows.map(r => r.id));
  const existing = $('uv-filter-note'); if(existing)existing.remove();
  if(selected && !visible.has(selected)) { const note=node('p','The selected experiment is outside the current filters. Reset the filters to show its row.','uv-detail-filter-note');note.id='uv-filter-note';$('uv-detail').prepend(note); } $('uv-showing').textContent = rows.length + ' / ' + data.rows.length + ' benchmark rows';
  const body = $('uv-rows'); body.replaceChildren();
  for (const row of rows) {
    const tr = node('tr'); tr.dataset.id = row.id; tr.dataset.selected = String(row.id === selected);
    const name = node('td'), button = node('button', row.display_name || row.name); button.type = 'button'; button.addEventListener('click', () => choose(row.id));
    name.append(button, node('small', (row.lab || row.source_file) + (row.year ? ' · ' + row.year : '')));
    tr.append(name, node('td', pretty(row.domain), 'uv-domain-col uv-dim'), node('td', row.registered ? 'Included' : row.claims.length ? 'Refutation only' : 'Unregistered', 'uv-col-status'), node('td', row.review_status === 'reviewed_bound' ? 'Bound reviewed' : row.review_status === 'stale_review' ? 'Review stale' : 'Needs review', 'uv-col-status'));
    body.append(tr);
  }
  $('uv-empty').hidden = rows.length !== 0; recolor();
}

async function boot() {
  try {
    const response = await fetch('/api/unified-validation'); if (!response.ok) throw new Error('Catalogue request returned ' + response.status);
    data = await response.json(); if (data.schema_version !== 1 || !Array.isArray(data.rows) || !data.rows.length) throw new Error('Catalogue unavailable or incompatible');
    $('uv-total').textContent = data.counts.rows; $('uv-registered').textContent = data.counts.registered; $('uv-reviewed').textContent = data.counts.reviewed;
    $('uv-theorem').href = sourceURL(data.hub);
    $('uv-scope').textContent = data.counts.predictions + ' prediction claims, ' + data.counts.bands + ' bespoke band claims and ' + data.counts.refutations + ' refutations are assembled with the CHSH state-prediction and uncertainty certificate. Counts are claims; a measurement may have several.';
    $('uv-receipt').textContent = data.verification.scope + ' Source ' + data.source_fingerprint.slice(0, 12) + (data.verification.checked_at ? ' · checked ' + data.verification.checked_at.slice(0, 10) : '');
    if (data.verification.receipt) {
      const receipt = node('a','Read the build receipt');
      receipt.href = 'https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/main/item/' + data.verification.receipt.split('/').map(encodeURIComponent).join('/');
      $('uv-receipt').append(document.createTextNode(' · '),receipt);
    }
    Object.keys(data.counts.domains).sort().forEach(d => { const option = node('option', pretty(d)); option.value = d; $('uv-domain').append(option); });
    const initial = new URLSearchParams(location.search); for(const [key,id] of [['q','uv-search'],['domain','uv-domain'],['status','uv-status']]) { if(initial.has(key))$(id).value=initial.get(key); }
    drawMap(); filter(); drawCHSH();
    const requested = new URLSearchParams(location.search).get('experiment');
    choose(data.rows.some(r => r.id === requested) ? requested : (data.rows.find(r => visible.has(r.id) && r.review_status === 'reviewed_bound') || data.rows.find(r => visible.has(r.id)) || data.rows[0]).id, false);
    filter();
    if (requested && !data.rows.some(r => r.id === requested)) $('uv-live').textContent = 'Requested experiment not found. Showing the first reviewed trail.';
    $('uv-reset').addEventListener('click', () => { ['uv-search','uv-domain','uv-status'].forEach(id => $(id).value='');filter();$('uv-search').focus(); });
    $('uv-search').addEventListener('input', filter); $('uv-domain').addEventListener('change', filter); $('uv-status').addEventListener('change', filter);
    document.querySelectorAll('[data-mode]').forEach(b => b.addEventListener('click', () => { mode = b.dataset.mode; document.querySelectorAll('[data-mode]').forEach(c => c.setAttribute('aria-pressed', String(c === b))); recolor(); }));
    window.__unifiedValidation = { counts: data.counts, selected: () => selected };
  } catch (error) {
    $('uv-error').hidden = false; $('uv-error').textContent = 'The validation catalogue could not be loaded. ' + error.message; const retry=node('button','Retry','uv-button');retry.type='button';retry.onclick=()=>location.reload();$('uv-error').append(retry);
    $('uv-detail').replaceChildren(node('p', 'The Lean theorem and methodology remain available through the links above.'));
  }
}
boot();

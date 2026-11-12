import { PAPER_GUIDES, PAPER_TOPICS, READING_PATHS } from '../lib/reading-guide.js';

export const PAPERS_JS = 'var PAPER_GUIDES=' + JSON.stringify(PAPER_GUIDES) + ';\n'
  + 'var PAPER_TOPICS=' + JSON.stringify(PAPER_TOPICS) + ';\n'
  + 'var READING_PATHS=' + JSON.stringify(READING_PATHS) + ';\n' + String.raw`
function _ensureTheoPhysEvalPaper() {
  if (typeof PP_PAPERS !== 'undefined' && Array.isArray(PP_PAPERS) && !PP_PAPERS.some(function(p) { return p.href === '/theophyseval-gemini-4-argon'; })) {
    PP_PAPERS.push({
      href: '/theophyseval-gemini-4-argon',
      label: 'TheoPhysEval, Compiled (Gemini 4 Argon)',
      date: 'October 2026 \u00b7 V1.0',
      tip: 'Chandra et al. (2026) TheoPhysEval audited across 60 primary sources, evaluated locally by Gemini 4 Argon at 396/400 points (99.00%, 49/50 full solves), and compiled into twenty Lean 4 claims with zero sorrys'
    });
  }
}
if (typeof Promise !== 'undefined') Promise.resolve().then(_ensureTheoPhysEvalPaper);
function _ensureTheoPhysEvalGPT6Paper() {
  if (typeof PP_PAPERS !== 'undefined' && Array.isArray(PP_PAPERS) && !PP_PAPERS.some(function(p) { return p.href === '/theophyseval-gpt6'; })) {
    PP_PAPERS.push({"href": "/theophyseval-gpt6", "label": "TheoPhysEval: a local audit (GPT-6-Astra)", "date": "October 2026 \u00b7 Local audit", "tip": "Eight audit-assisted local calculations, a source audit, and Lean certificates distinguish numerical evidence from formal guarantees."});
  }
}
if (typeof Promise !== 'undefined') Promise.resolve().then(_ensureTheoPhysEvalGPT6Paper);
function _ensureClusterAreaLawPaper() {
  if (typeof PP_PAPERS !== 'undefined' && Array.isArray(PP_PAPERS) && !PP_PAPERS.some(function(p) { return p.href === '/cluster-area-law'; })) {
    PP_PAPERS.push({
      href: '/cluster-area-law',
      label: 'The Four-Key Vault on the 3\u00d73 Lattice',
      date: 'November 2026 \u00b7 V1.0',
      tip: 'Six sessions on the 3\u00d73 lattice (s1054\u2013s1059, +11,216 net Lean lines, 283 new pure-kernel-guarded declarations, 108 inline examples): the two minimal 3-site recovery keys (FGH, FGK) for the 9-qubit cluster code, 2\u00d72 supported-operator code compression, zero regional entropy for unique ground states of computational-basis diagonal operators (no spectral gap used), and the Boolean perturbation calculus of lattice entanglement'
    });
  }
}
if (typeof Promise !== 'undefined') Promise.resolve().then(_ensureClusterAreaLawPaper);
function renderPapersView() {
  _ensureTheoPhysEvalPaper();
  _ensureTheoPhysEvalGPT6Paper();
  _ensureClusterAreaLawPaper();
  function card(p, kind) {
    var guide = PAPER_GUIDES[p.href];
    return '<a href="' + p.href + '" class="pp-paper-card"' + (guide ? ' data-paper="' + p.href + '"' : '') + '>'
      + (p.date ? '<div class="pp-paper-date">' + p.date + '</div>' : '')
      + '<h3 class="pp-paper-name">' + esc(p.label) + '</h3>'
      + '<div class="pp-paper-thesis">' + esc(guide ? guide.contribution : (p.tip || '')) + '</div>'
      + (guide ? '<p class="pp-paper-scope"><strong>Scope</strong> ' + esc(guide.limit) + '</p><div class="pp-paper-topics">' + guide.topics.map(function(t) { return '<span>' + esc(PAPER_TOPICS[t]) + '</span>'; }).join('') + '</div>' : '')
      + '<div class="pp-paper-kind">' + kind + '<span aria-hidden="true">Read ↗</span></div></a>';
  }
  function collection(id, title, items, kind, filterable) {
    return '<section class="pp-paper-collection"' + (filterable ? ' data-paper-collection' : '') + ' aria-labelledby="' + id + '"><h2 id="' + id + '" tabindex="-1" class="pp-surface-section">' + title + '</h2>'
      + '<div class="pp-paper-grid">' + items.map(function(p) { return card(p, kind); }).join('') + '</div></section>';
  }
  var readingHrefs = PP_READING_TOOL_HREFS;
  var readingTools = readingHrefs.map(function(href) { return PP_MORE_ROUTES.find(function(p) { return p.href === href; }); }).filter(Boolean);
  var proofStories = PP_ESSAYS.filter(function(p) { return !PP_FIRST_PERSON.some(function(essay) { return essay.href === p.href; }); });
  var research = PP_PAPERS.concat(PP_PILLARS);
  var catalog = research.concat(PP_MORE_ROUTES);
  var paths = '<details class="pp-reading-paths"><summary>Choose a reading path <span>' + READING_PATHS.length + ' suggested routes</span></summary><div class="pp-path-grid">'
    + READING_PATHS.map(function(path) {
      return '<section><h3>' + esc(path.title) + '</h3><p>' + esc(path.description) + '</p><ol>' + path.steps.map(function(step) {
        var p = catalog.find(function(p) { return p.href === step.href; });
        return '<li><a href="' + step.href + '">' + esc(p.label) + '</a><span>' + esc(step.why) + '</span></li>';
      }).join('') + '</ol></section>';
    }).join('') + '</div></details>';
  var body = '<nav class="pp-collection-nav" aria-label="Paper collections">'
    + [['companion-papers','Companion papers',PP_PAPERS.length],['pillar-papers','Pillar papers',PP_PILLARS.length],['first-person-essays','First-person essays',PP_FIRST_PERSON.length],['proof-stories','Proof stories',proofStories.length],['reading-tools','Reading tools',readingTools.length]].map(function(c) {
      return '<a href="#' + c[0] + '">' + c[1] + '<span>' + c[2] + '</span></a>';
    }).join('') + '</nav>' + paths
    + '<form class="pp-paper-filter" role="search" aria-label="Filter research papers"><div><label for="paper-find">Find a paper</label><input id="paper-find" type="search" placeholder="Title, idea, or scope…" autocomplete="off"></div>'
    + '<div><label for="paper-topic">Topic</label><select id="paper-topic"><option value="">All topics</option>' + Object.keys(PAPER_TOPICS).map(function(t) { return '<option value="' + t + '">' + esc(PAPER_TOPICS[t]) + '</option>'; }).join('') + '</select></div>'
    + '<button type="reset" class="pp-button">Clear filters</button><p id="paper-results" role="status" aria-live="polite" aria-atomic="true"></p></form>'
    + '<div id="paper-empty" class="pp-paper-empty" hidden><h2>No matching papers</h2><p>Try a broader idea, choose another topic, or clear the filters. Essays and reading tools remain below.</p></div>'
    + collection('companion-papers','Companion papers <span>Newest first</span>',PP_PAPERS.slice().reverse(),'companion paper',true)
    + collection('pillar-papers','Pillar papers',PP_PILLARS,'pillar paper',true)
    + collection('first-person-essays','First-person essays',PP_FIRST_PERSON,'essay')
    + collection('proof-stories','Proof stories',proofStories.map(function(p) { return {href:p.href,label:p.label,tip:p.desc}; }),'research narrative')
    + '<section class="pp-paper-collection" aria-labelledby="reading-tools"><h2 id="reading-tools" tabindex="-1" class="pp-surface-section">Reading tools</h2><p class="pp-reading-note">Paper manifests collect declared proof debt. Trace a declaration, check a term, or explore a model alongside the papers; each explorer describes what its calculations establish.</p>'
    + '<div class="pp-reading-tools">' + readingTools.map(function(p) { return '<a href="' + p.href + '" class="pp-reading-tool"><strong>' + esc(p.label) + '<span aria-hidden="true">↗</span></strong><span>' + esc(p.desc) + '</span></a>'; }).join('') + '</div></section>'
    + '<div class="pp-paper-subscribe">Follow the research: <a href="/feed.xml">Session journals RSS</a><a href="/atom.xml">Proved theorems Atom</a><a href="/heartbeats.xml">Heartbeats RSS</a></div>';
  _surfaceShell('Papers','Read the arguments, follow their Lean anchors, and inspect what remains open.',body,'min(96vw,1400px)');
  var form = document.querySelector('.pp-paper-filter'), find = document.getElementById('paper-find'), topic = document.getElementById('paper-topic');
  var params = new URLSearchParams(location.search);
  find.value = params.get('find') || '';
  topic.value = PAPER_TOPICS[params.get('topic')] ? params.get('topic') : '';
  function filter(writeURL) {
    var words = find.value.trim().toLocaleLowerCase().split(/\s+/).filter(Boolean), count = 0;
    document.querySelectorAll('[data-paper]').forEach(function(el) {
      var href = el.getAttribute('data-paper'), guide = PAPER_GUIDES[href], p = research.find(function(p) { return p.href === href; });
      var text = [p.label,p.tip,guide.contribution,guide.limit,guide.topics.map(function(t) { return PAPER_TOPICS[t]; }).join(' ')].join(' ').toLocaleLowerCase();
      var match = (!topic.value || guide.topics.indexOf(topic.value) !== -1) && words.every(function(w) { return text.indexOf(w) !== -1; });
      el.hidden = !match; if (match) count++;
    });
    document.querySelectorAll('[data-paper-collection]').forEach(function(el) { el.hidden = !el.querySelector('[data-paper]:not([hidden])'); });
    document.getElementById('paper-results').textContent = count + ' of ' + research.length + ' research papers' + (topic.value ? ' · ' + PAPER_TOPICS[topic.value] : '') + '. Essays and tools below.';
    document.getElementById('paper-empty').hidden = count !== 0;
    if (writeURL) {
      var url = new URL(location.href);
      if (find.value.trim()) url.searchParams.set('find',find.value.trim()); else url.searchParams.delete('find');
      if (topic.value) url.searchParams.set('topic',topic.value); else url.searchParams.delete('topic');
      history.replaceState(history.state,'',url.pathname + url.search + url.hash);
    }
  }
  find.addEventListener('input',function() { filter(true); });
  topic.addEventListener('change',function() { filter(true); });
  form.addEventListener('submit',function(e) { e.preventDefault(); filter(true); });
  form.addEventListener('reset',function(e) { e.preventDefault(); find.value=''; topic.value=''; filter(true); find.focus(); });
  filter(false);
  document.querySelector('.pp-collection-nav').addEventListener('click',function(e) {
    var link=e.target.closest('a[href^="#"]');
    if (!link || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    var heading=document.getElementById(link.hash.slice(1)); if (!heading) return;
    if (heading.closest('[hidden]')) { find.value=''; topic.value=''; filter(true); }
    e.preventDefault(); history.pushState(history.state,'',link.hash); heading.scrollIntoView({block:'start'}); heading.focus({preventScroll:true});
  });
  if (location.hash) {
    var heading=document.getElementById(location.hash.slice(1));
    if (heading && heading.closest('.pp-paper-collection') && !heading.closest('[hidden]')) requestAnimationFrame(function() { heading.scrollIntoView({block:'start'}); });
  }
}
`;

#!/usr/bin/env node
// Matcher + real-browser interaction regressions. The browser executes the
// esbuild-minified runtime, including the helper naming used by Wrangler.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import puppeteer from 'puppeteer';
import { createGlossaryMatcher, withGlossaryTooltips, GLOSSARY_TOOLTIP_LOADER } from '../dashboard/src/lib/glossary-tooltips.js';
import { withChrome } from '../dashboard/src/lib/satellite-chrome.js';
import { GLOSSARY_INDEX } from '../dashboard/src/lib/glossary-index.js';
const canonicalMatcher = createGlossaryMatcher(GLOSSARY_INDEX);
assert.deepEqual(canonicalMatcher.find('file confidence; analogy confidence; confidence score; PLG; plg').map(m => m.id),
  ['confidence', 'analogy-fidelity', 'plain-language-gloss'], 'file quality, analogy fidelity and generic scores stay distinct; PLG is case-sensitive');
const rawPaper = '<html><head><title>Own paper</title></head><body><p>mass gap</p></body></html>';
assert.equal(withGlossaryTooltips(rawPaper), rawPaper.replace('</body>', GLOSSARY_TOOLTIP_LOADER + '</body>'));
assert.equal(withGlossaryTooltips(withGlossaryTooltips(rawPaper)), withGlossaryTooltips(rawPaper));
assert.equal(withChrome(rawPaper, '/unregistered-reading-surface'), withGlossaryTooltips(rawPaper), 'unknown page keeps its authored chrome and gains only one loader');
assert.equal(withGlossaryTooltips('<p>mass gap</p>'), '<p>mass gap</p>' + GLOSSARY_TOOLTIP_LOADER);
console.log('PASS: idempotent shared loader preserves authored and unregistered reading-page markup.');
const require = createRequire(import.meta.url);
const { build } = require('../dashboard/node_modules/esbuild');
const fixtureEntries = [
  { id: 'gap', title: 'mass gap', match_terms: ['mass gap', 'mass gaps'], definition: 'Short excerpt.',
    popup_definition: 'An interval above the vacuum without excited spectral values. This does not prove the Yang–Mills mass gap.' },
  { id: 'gap-long', title: 'positive mass gap', match_terms: ['positive mass gap'], definition: 'A strictly positive lower separation.' },
  { id: 'yang-mills', title: 'Yang–Mills', match_terms: ['Yang–Mills'], definition: 'Gauge field theory.' },
  { id: 'awareness', title: 'AWARENESS', match_terms: ['AWARENESS'], definition: 'Technical project anchor.' },
  { id: 'sat', title: 'SAT', match_terms: ['SAT'], definition: 'Boolean satisfiability.' },
  { id: 'sorry', title: 'Lean sorry placeholder', match_terms: ['Lean sorry placeholder'], code_terms: ['sorry'], definition: 'An unfinished Lean proof.' },
  { id: 'sorryax', title: 'sorryAx', match_terms: ['sorryAx'], definition: 'The axiom used by unfinished proofs.' },
  { id: 'hilbert', title: 'Hilbert space', aliases: ['complete', 'space'], match_terms: ['Hilbert space'], definition: 'A complete inner product space.' },
  { id: 'cafe', title: 'café', match_terms: ['café'], definition: 'Unicode boundary fixture.' },
  { id: 'disabled', title: 'ordinary', match_terms: [], definition: 'Must never match automatically.' },
  { id: 'ambiguous-one', title: 'shared word', match_terms: ['shared word'], definition: 'One sense.' },
  { id: 'ambiguous-two', title: 'shared word', match_terms: ['shared word'], definition: 'Another sense.' },
  { id: 'literal', title: 'literal', match_terms: ['literal'], definition: '<img src=x onerror=alert(1)> is only text.' },
];
const matcher = createGlossaryMatcher(fixtureEntries);
const ids = text => matcher.find(text).map(match => match.id);
assert.deepEqual(ids('positive mass gap; mass gaps; mass gapless; premass gap'), ['gap-long', 'gap']);
assert.deepEqual(ids('Yang-Mills Yang – Mills Yang—Mills'), ['yang-mills', 'yang-mills', 'yang-mills']);
assert.deepEqual(ids('AWARENESS awareness Awareness'), ['awareness']);
assert.deepEqual(ids('Hilbert\n\u00a0space SAT sat Sat'), ['hilbert', 'sat']);
assert.deepEqual(ids('café décafé caféine 2café café_'), ['cafe']);
assert.deepEqual(ids('ordinary space complete shared word'), []);
assert.deepEqual(ids('mass gap mass gap'), ['gap', 'gap']);
assert.deepEqual(ids('I am sorry about the lake intro.'), []);
assert.deepEqual(matcher.find('sorry Sorry SORRY', {code:true}).map(m => m.id), ['sorry']);
console.log('PASS: longest terms, Unicode boundaries, whitespace/dash variants, case-sensitive acronyms, aliases excluded, ambiguity suppressed.');

const compiled = await build({ stdin: {
  contents: 'import { createGlossaryMatcher, installGlossaryTooltips } from "./dashboard/src/lib/glossary-tooltips.js";'
    + 'installGlossaryTooltips(' + JSON.stringify(fixtureEntries) + ',createGlossaryMatcher);',
  resolveDir: new URL('..', import.meta.url).pathname,
}, bundle: true, minify: true, keepNames: true, format: 'iife', target: 'es2022', write: false });
const runtime = compiled.outputFiles[0].text;
const fixture = `<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"></head><body>
<main style="margin:30px;max-width:700px;font:18px/1.6 system-ui">
<p id="prose">The positive mass gap, mass gap and Yang–Mills theory. SAT sat. ordinary space complete shared word.</p>
<p id="mixed"><strong>mass gap</strong>, café, literal.</p>
<article><p id="inline">A positive <em>mass</em> <strong>gap</strong> and mass <i>gap</i>.</p></article>
<p id="code"><code>sorryAx</code> and <code>mass gap + source</code>. <code id="code-only">sorry</code> <code id="code-fragment">sorry + source</code></p>
<p id="ordinary-prose">I am sorry about the lake intro.</p>
<p id="early-source"><code class="lean-ref" data-lean-file="PhysProof/Example.lean">sorryAx</code></p>
<article><pre id="source">mass gap sorryAx <code class="lean-ref" data-lean-file="PhysProof/Example.lean">sorryAx</code></pre></article><article><div class="katex" id="math">mass gap</div></article>
<article><p id="raw-math">$mass gap$ and \\(mass gap\\) and $$mass gap$$.</p></article>
<article><svg id="svg"><text>mass gap</text></svg></article><article><button id="control">mass gap</button></article>
<article><p contenteditable="true" id="editable">mass gap</p></article>
<article><label id="input-label" for="test-input">mass gap</label><input id="test-input"></article>
<article><div role="listbox" id="listbox"><div class="phase">mass gap</div><div role="option" tabindex="-1">Hilbert space</div></div></article>
<article><div id="focusable-card" tabindex="0"><p>mass gap</p></div></article><article><div role="img" id="img-role" aria-label="Spectrum">mass gap</div></article>
<article><div id="focus-target" tabindex="-1"><p>mass gap</p></div></article>
<article><div id="scroll-region" role="region" tabindex="0" aria-label="Scrollable table"><p>mass gap</p></div></article>
<article id="split-article"><p id="split">mass gap <a href="/elsewhere">elsewhere</a> and mass gap.</p></article>
<article id="authored-article"><p><a href="/glossary#gap">Authored definition</a> beside mass gap.</p></article>
<article><p id="before-disclosure">mass gap</p><details id="disclosure"><summary>More</summary><p>The mass gap again.</p></details></article>
<aside id="aside-panel"><p>The mass gap, read beside the text.</p></aside><section id="plain-section"><p>The mass gap within the page.</p></section>
<section id="named-section" aria-label="Guide"><p>A mass gap, and a mass gap.</p></section>
<section id="closed-panel" aria-label="Legend" hidden><p>mass gap and mass gap.</p></section>
<article><div id="closed-note" hidden><p>Hilbert space</p></div><p id="after-closed">Hilbert space and Hilbert space</p></article>
<article id="hidden-repeats"><div hidden><p>mass gap and mass gap</p><p>mass gap again</p></div></article>
<article id="handoff"><p id="handoff-first">mass gap</p><p id="handoff-split">Hilbert space and mass <em>gap</em></p><p id="handoff-last">mass gap last</p></article>
<div role="log" id="stream"></div>
<article><p><a id="existing" href="/destination">mass gap</a> <a id="explicit" href="/glossary#gap" aria-describedby="help">Authored glossary link</a></p></article>
<span id="help">Original link description.</span><article><p data-gloss="gap" id="atlas">mass gap</p></article>
<a data-gloss="gap" id="atlas-link" href="/destination">Curated Atlas link</a>
<article class="glossary-entry"><div class="glossary-entry-heading"><h3>mass gap</h3></div><p class="entry-definition">A Hilbert space can have a mass gap.</p></article>
<article id="dynamic"></article><button id="after">After text</button>
<div role="dialog" aria-modal="true" id="modal" style="border:1px solid;padding:10px"><p>mass gap</p><button id="modal-last">Last modal control</button></div>
</main><script defer src="/glossary-tooltips.js"></script></body></html>`;
const server = http.createServer((req, res) => {
  res.setHeader('Content-Type', (req.url === '/glossary-tooltips.js' ? 'application/javascript' : 'text/html') + '; charset=utf-8');
  res.end(req.url === '/glossary-tooltips.js' ? runtime : fixture);
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const base = 'http://127.0.0.1:' + server.address().port;
let browser;
try {
  const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--use-gl=swiftshader'] };
  const config = puppeteer.configuration;
  if (!config.executablePath && config.defaultBrowser === 'chrome' && !config.chrome?.version && !fs.existsSync(puppeteer.executablePath())) {
    launch.executablePath = puppeteer.executablePath('chrome');
  }
  browser = await puppeteer.launch(launch);
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(String(error)));
  await page.setViewport({ width: 1050, height: 900 });
  await page.goto(base, { waitUntil: 'networkidle0' });
  await page.waitForSelector('#prose [data-pp-glossary]');
  await page.waitForFunction(() => window.PPGlossary.pending === 0);
  assert.deepEqual(await page.$$eval('#prose [data-pp-glossary]', nodes => nodes.map(node => node.dataset.ppGlossary)), ['gap-long', 'gap', 'yang-mills', 'sat']);
  assert.equal(await page.$eval('#prose', node => node.textContent), 'The positive mass gap, mass gap and Yang–Mills theory. SAT sat. ordinary space complete shared word.');
  // Each exemption except #atlas and #existing sits in its own article, where it
  // would hold the first link; those two are covered by their own code paths.
  for (const selector of ['#source', '#math', '#raw-math', '#svg', '#control', '#editable', '#input-label', '#atlas', '#existing']) {
    assert.equal(await page.$$eval(selector + ' [data-pp-glossary]', nodes => nodes.length), 0, selector);
  }
  assert.equal(await page.$eval('#early-source code', node => node.dataset.ppGlossary), 'sorryax', 'existing inline source link has a popup');
  assert.equal(await page.$eval('#code code', node => node.dataset.ppGlossary), 'sorryax');
  assert.equal(await page.$eval('#code-only', node => node.dataset.ppGlossary), 'sorry');
  assert.equal(await page.$$eval('#ordinary-prose [data-pp-glossary], #code-fragment[data-pp-glossary]', nodes => nodes.length), 0);
  assert.equal(await page.$$eval('#code code [data-pp-glossary]', nodes => nodes.length), 0, 'inline code must not gain nested controls');
  assert.equal(await page.$eval('#explicit', node => node.dataset.ppGlossary), 'gap');
  assert.equal(await page.$eval('#atlas', node => node.dataset.ppGlossary), 'gap', 'curated Atlas element uses shared popup without a wrapper');
  assert.equal(await page.$eval('#existing', node => node.getAttribute('href')), '/destination');
  assert.equal(await page.$eval('#existing', node => node.dataset.ppGlossary), 'gap', 'exact authored link labels have definitions without wrappers');
  assert.deepEqual(await page.$$eval('#inline [data-pp-glossary]', nodes => nodes.map(node => node.dataset.ppGlossary)), ['gap-long', 'gap']);
  assert.equal(await page.$eval('#inline', node => node.textContent), 'A positive mass gap and mass gap.');
  assert.equal(await page.$$eval('#inline button em, #inline button strong, #inline button i', nodes => nodes.length), 3);
  await page.click('#input-label');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'test-input', 'form label retains its normal input-focus click');
  console.log('PASS: original text, inline code and authored links preserved; source, math, forms, editable text and Atlas triggers exempt.');

  // Widgets keep their own semantics and click: no focus stop nests inside a
  // list row, a focusable card or an image. Focus targets and scroll regions
  // only carry tabindex to receive focus, so their prose is still read.
  for (const selector of ['#listbox', '#focusable-card', '#img-role']) {
    assert.equal(await page.$$eval(selector + ' [data-pp-glossary]', nodes => nodes.length), 0, selector);
  }
  for (const selector of ['#focus-target', '#scroll-region']) {
    assert.equal(await page.$$eval(selector + ' [data-pp-glossary]', nodes => nodes.length), 1, selector);
  }
  await page.evaluate(() => document.querySelector('#listbox [role="option"]').addEventListener('click', () => { window.optionClicked = true; }));
  await page.click('#listbox [role="option"]');
  assert.equal(await page.evaluate(() => window.optionClicked), true, 'a click on a list row reaches the row');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), true);
  console.log('PASS: list rows, focusable cards and images gain no nested term buttons; focus targets and scroll regions stay annotated.');

  // One link per term per reading scope, at its first occurrence. #prose took
  // main's mass gap; authored glossary links neither count nor change; a
  // disclosure is read on its own.
  assert.deepEqual(await page.$$eval('#mixed [data-pp-glossary]', nodes => nodes.map(node => node.dataset.ppGlossary)), ['cafe', 'literal']);
  assert.deepEqual(await page.$eval('#split', p => [p.querySelectorAll('[data-pp-glossary]').length,
    p.querySelector('[data-pp-glossary]').compareDocumentPosition(p.querySelector('a')) === Node.DOCUMENT_POSITION_FOLLOWING]), [1, true], 'first text node of a split block keeps the link');
  assert.deepEqual(await page.$eval('#authored-article', node => [node.querySelectorAll('[data-pp-glossary]').length, node.querySelectorAll('.pp-glossary-term').length]), [2, 1]);
  assert.equal(await page.$$eval('#before-disclosure [data-pp-glossary], #disclosure [data-pp-glossary]', nodes => nodes.length), 2);
  // An aside or named section is read on its own; an unnamed section is part
  // of main. A link in a closed part of a scope does not serve its visible
  // text, while a closed scope still links each term only once.
  for (const [selector, count] of [['#aside-panel', 1], ['#plain-section', 0], ['#named-section', 1], ['#closed-panel', 1], ['#closed-note', 1], ['#after-closed', 1], ['#hidden-repeats', 1]]) {
    assert.equal(await page.$$eval(selector + ' [data-pp-glossary]', nodes => nodes.length), count, selector);
  }
  // A lost link passes on even when the next repeat is split by emphasis in a
  // block that already holds a term button, and so no longer matches.
  await page.evaluate(() => document.querySelector('#handoff-first').remove());
  await page.waitForFunction(() => window.PPGlossary.pending === 0 && document.querySelector('#handoff [data-pp-glossary="gap"]'));
  assert.deepEqual(await page.$$eval('#handoff [data-pp-glossary]', nodes => nodes.map(node => node.parentElement.id + ' ' + node.dataset.ppGlossary)),
    ['handoff-split hilbert', 'handoff-last gap']);
  // A log is read as one stream: re-rendering it links its new first entry
  // once, and removing the linked entry hands the link to the next one.
  const streamHtml = label => Array.from({ length: 40 }, (_, i) =>
    '<div class="event" id="event-' + i + '"><p>' + label + ' ' + i + ': mass gap, mass gap and Hilbert space.</p></div>').join('');
  const streamLinks = () => page.$$eval('#stream [data-pp-glossary]', nodes => nodes.map(node =>
    node.closest('.event').id + ' ' + node.dataset.ppGlossary + ' after ' + JSON.stringify(node.previousSibling.textContent)));
  await page.evaluate(html => { document.querySelector('#stream').innerHTML = html; }, streamHtml('Event'));
  await page.waitForFunction(() => window.PPGlossary.pending === 0 && document.querySelectorAll('#stream [data-pp-glossary]').length > 0);
  assert.deepEqual(await streamLinks(), ['event-0 gap after "Event 0: "', 'event-0 hilbert after ", mass gap and "']);
  await page.evaluate(html => { document.querySelector('#stream').innerHTML = html; }, streamHtml('Update'));
  await page.waitForFunction(() => window.PPGlossary.pending === 0 && document.querySelector('#stream [data-pp-glossary]')?.parentElement.textContent.startsWith('Update'));
  assert.deepEqual(await streamLinks(), ['event-0 gap after "Update 0: "', 'event-0 hilbert after ", mass gap and "']);
  await page.evaluate(() => document.querySelector('#event-0').remove());
  await page.waitForFunction(() => window.PPGlossary.pending === 0 && document.querySelectorAll('#stream [data-pp-glossary]').length === 2);
  assert.deepEqual(await streamLinks(), ['event-1 gap after "Update 1: "', 'event-1 hilbert after ", mass gap and "']);
  // A feed trimmed one row at a time in one task still leaves exactly one link.
  await page.evaluate(() => { for (let i = 1; i <= 5; i++) document.querySelector('#stream').removeChild(document.querySelector('#event-' + i)); });
  await page.waitForFunction(() => window.PPGlossary.pending === 0 && document.querySelectorAll('#event-6 [data-pp-glossary]').length === 2);
  assert.deepEqual(await streamLinks(), ['event-6 gap after "Update 6: "', 'event-6 hilbert after ", mass gap and "']);
  console.log('PASS: first occurrence per article, aside, named section, disclosure, log and main; a hidden part links its own repeats once; re-rendered and removed links leave exactly one per scope.');

  await page.evaluate(() => {
    const style = document.documentElement.style;
    style.setProperty('--bg2', '#101820'); style.setProperty('--fg', '#f0f3f5'); style.setProperty('--rule', '#4e5862'); style.setProperty('--accent', '#a28de8');
    document.querySelector('#prose [data-pp-glossary="gap"]').focus();
  });
  assert.deepEqual(await page.$eval('#pp-glossary-popup', node => { const style=getComputedStyle(node); return [style.backgroundColor,style.color,style.borderTopColor]; }), ['rgb(16, 24, 32)','rgb(240, 243, 245)','rgb(78, 88, 98)'], 'legacy growth/manifest theme variables retain popup contrast');
  await page.keyboard.press('Escape');
  await page.evaluate(() => ['--bg2','--fg','--rule','--accent'].forEach(name => document.documentElement.style.removeProperty(name)));
  await page.hover('#prose [data-pp-glossary="gap"]');
  await page.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.match(await page.$eval('#pp-glossary-definition', node => node.textContent), /does not prove/);
  await page.hover('#pp-glossary-full');
  await new Promise(resolve => setTimeout(resolve, 300));
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), false, 'popup remains pointer reachable');
  await page.keyboard.press('Escape');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), true);
  await page.focus('#explicit');
  assert.equal(await page.$eval('#explicit', node => node.getAttribute('aria-describedby')), 'help pp-glossary-definition');
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-close');
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-full');
  await page.keyboard.press('Escape');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'explicit');
  assert.equal(await page.$eval('#explicit', node => node.getAttribute('aria-describedby')), 'help');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.hidden), true);
  await page.focus('#modal [data-pp-glossary]');
  assert.equal(await page.$eval('#pp-glossary-popup', node => node.parentElement.id), 'modal');
  await page.keyboard.press('Tab');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'pp-glossary-close');
  await page.keyboard.press('Escape');
  console.log('PASS: hover to popup, full qualified definition, keyboard traversal, Escape, description restoration and modal accessibility subtree.');

  const dynamicLinks = () => page.$$eval('#dynamic [data-pp-glossary]', nodes => nodes.map(node => node.parentElement.id + ' ' + node.dataset.ppGlossary));
  await page.evaluate(() => {
    document.querySelector('#dynamic').innerHTML = '<p id="journal">New journal: mass gap.</p><p id="heartbeat">Heartbeat: Hilbert space and mass gap.</p>';
  });
  await page.waitForSelector('#heartbeat [data-pp-glossary="hilbert"]');
  await page.evaluate(() => {
    document.querySelector('#dynamic').appendChild(document.createTextNode(' mass gap'));
    window.PPGlossary.annotate(document.body);
    window.PPGlossary.annotate(document.body);
  });
  await page.waitForFunction(() => window.PPGlossary.pending === 0);
  assert.deepEqual(await dynamicLinks(), ['journal gap', 'heartbeat hilbert'], 'late and repeated annotation adds no second link');
  assert.equal(await page.$$eval('[data-pp-glossary] [data-pp-glossary]', nodes => nodes.length), 0);
  await page.evaluate(() => { document.querySelector('#journal').textContent = 'Updated journal: Yang-Mills.'; });
  await page.waitForSelector('#journal [data-pp-glossary="yang-mills"]');
  await page.waitForSelector('#heartbeat [data-pp-glossary="gap"]');
  assert.deepEqual(await dynamicLinks(), ['journal yang-mills', 'heartbeat hilbert', 'heartbeat gap'], 'a replaced link passes to the next occurrence');
  await page.focus('#mixed [data-pp-glossary="literal"]');
  assert.equal(await page.$$eval('#pp-glossary-definition img', nodes => nodes.length), 0);
  assert.match(await page.$eval('#pp-glossary-definition', node => node.textContent), /<img/);
  await page.evaluate(() => {
    const code = document.querySelector('#code code');
    code.classList.add('lean-ref'); code.dataset.leanFile = 'PhysProof/Example.lean';
    code.addEventListener('click', () => { window.sourceClicked = true; });
  });
  await page.evaluate(() => document.querySelector('#early-source code').addEventListener('click', () => { window.earlySourceClicked = true; }));
  await page.click('#early-source code');
  assert.equal(await page.evaluate(() => window.earlySourceClicked), true, 'existing source-reference action remains available');
  await page.click('#code code');
  assert.equal(await page.evaluate(() => window.sourceClicked), true, 'late source-reference enhancement retains source action');
  console.log('PASS: late journal/heartbeat renders, text changes, idempotence, literal definition safety and late source-reference click.');

  // Model a long run of separate articles: all complete across bounded slices.
  await page.evaluate(() => { document.querySelector('#dynamic').innerHTML = Array.from({ length: 600 }, () => '<article><p>mass gap</p></article>').join(''); });
  await page.waitForFunction(() => document.querySelectorAll('#dynamic [data-pp-glossary]').length === 600);
  assert.equal(await page.$$eval('[data-pp-glossary] [data-pp-glossary]', nodes => nodes.length), 0);
  await page.goto(base + '/glossary', { waitUntil: 'networkidle0' });
  assert.equal(await page.$$eval('.glossary-entry-heading .pp-glossary-term', nodes => nodes.length), 0, 'dictionary headings do not gain self triggers');
  assert.equal(await page.$$eval('.entry-definition [data-pp-glossary]', nodes => nodes.length), 2, 'dictionary definition prose has cross-concept popups');
  assert.equal(await page.$eval('#explicit', node => node.dataset.ppGlossary), 'gap');
  await page.evaluate(() => {
    const p = document.createElement('p'); p.id = 'distant'; p.style.marginTop = '5000px'; p.textContent = 'mass gap'; document.body.appendChild(p);
  });
  await page.waitForSelector('#distant [data-pp-glossary]');
  await page.evaluate(() => document.querySelector('#distant [data-pp-glossary]').focus({ preventScroll: true }));
  assert.ok(await page.$eval('#pp-glossary-popup', node => { const r = node.getBoundingClientRect(); return r.top >= 0 && r.bottom <= innerHeight; }), 'offscreen focus still shows a reachable popup during scroll');
  await page.keyboard.press('Escape');
  console.log('PASS: bounded processing completes long content; dictionary cross-references and offscreen focus remain accessible.');

  const touch = await browser.newPage();
  touch.on('pageerror', error => errors.push(String(error)));
  await touch.setViewport({ width: 390, height: 844, isMobile: true, hasTouch: true, deviceScaleFactor: 1 });
  await touch.goto(base, { waitUntil: 'networkidle0' });
  await touch.tap('#prose [data-pp-glossary="gap"]');
  await touch.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.equal(await touch.$eval('#pp-glossary-popup', node => {
    const r = node.getBoundingClientRect(); return r.left >= 0 && r.right <= innerWidth && r.top >= 0 && r.bottom <= innerHeight;
  }), true, 'popup fits mobile viewport');
  await touch.tap('#pp-glossary-close');
  assert.equal(await touch.$eval('#pp-glossary-popup', node => node.hidden), true);
  await touch.tap('#explicit');
  await touch.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.equal(new URL(touch.url()).pathname, '/', 'first touch previews authored glossary link');
  await Promise.all([touch.waitForNavigation(), touch.tap('#pp-glossary-full')]);
  assert.equal(new URL(touch.url()).pathname, '/glossary');
  assert.equal(new URL(touch.url()).hash, '#gap');
  await touch.goto(base, { waitUntil: 'networkidle0' });
  await touch.tap('#atlas-link');
  await touch.waitForSelector('#pp-glossary-popup:not([hidden])');
  assert.equal(new URL(touch.url()).pathname, '/', 'first Atlas touch previews instead of immediately following');
  await Promise.all([touch.waitForNavigation(), touch.tap('#atlas-link')]);
  assert.equal(new URL(touch.url()).pathname, '/destination', 'second Atlas touch retains authored action');
  await touch.goto(base, { waitUntil: 'networkidle0' });
  await touch.tap('#prose [data-pp-glossary="gap"]');
  await touch.keyboard.press('Escape');
  await touch.focus('#existing');
  await Promise.all([touch.waitForNavigation(), touch.keyboard.press('Enter')]);
  assert.equal(new URL(touch.url()).pathname, '/destination', 'keyboard link activation works after touch input');
  for (const legacy of [false, true]) {
    const drawerPage = await browser.newPage();
    drawerPage.on('pageerror', error => errors.push(String(error)));
    if (legacy) await drawerPage.evaluateOnNewDocument(() => { HTMLElement.prototype.showPopover = undefined; HTMLElement.prototype.hidePopover = undefined; });
    await drawerPage.setViewport({width:390,height:844,isMobile:true,hasTouch:true});
    await drawerPage.goto(base, {waitUntil:'networkidle0'});
    await drawerPage.evaluate(() => {
      const drawer = document.createElement('div'); drawer.id = 'drawer'; drawer.setAttribute('role','dialog'); drawer.setAttribute('aria-modal','true'); drawer.setAttribute('aria-owns','authored-owned');
      drawer.style.cssText = 'position:fixed;bottom:52px;left:0;right:0;max-height:50vh;transform:translateY(0);overflow-y:auto;padding:15px;background:white';
      drawer.innerHTML = '<p>A mass gap is discussed here.</p><button>Drawer control</button>'; document.body.appendChild(drawer);
    });
    await drawerPage.waitForSelector('#drawer [data-pp-glossary]');
    await drawerPage.focus('#drawer [data-pp-glossary]');
    assert.ok(await drawerPage.$eval('#pp-glossary-popup', node => {const r=node.getBoundingClientRect();return r.top>=0&&r.bottom<=innerHeight&&r.left>=0&&r.right<=innerWidth;}), 'transformed drawer popup fits viewport, legacy=' + legacy);
    await drawerPage.keyboard.press('Tab');
    assert.equal(await drawerPage.evaluate(() => document.activeElement.id), 'pp-glossary-close');
    await drawerPage.keyboard.press('Tab');
    assert.equal(await drawerPage.evaluate(() => document.activeElement.id), 'pp-glossary-full');
    await drawerPage.keyboard.press('Escape');
    assert.equal(await drawerPage.$eval('#drawer',node=>node.getAttribute('aria-owns')), 'authored-owned');
    if (legacy) {
      await drawerPage.evaluate(() => {
        const dialog = document.createElement('dialog'); dialog.id='native-dialog';
        dialog.style.cssText='position:fixed;top:560px;left:5px;margin:0;width:330px;height:240px;transform:translateY(0);overflow:auto';
        dialog.innerHTML='<p>mass gap</p><button>Native dialog control</button>'; document.body.appendChild(dialog); dialog.showModal();
      });
      await drawerPage.waitForSelector('#native-dialog [data-pp-glossary]');
      await drawerPage.focus('#native-dialog [data-pp-glossary]');
      assert.equal(await drawerPage.$eval('#pp-glossary-popup',node=>node.parentElement.id),'native-dialog');
      assert.ok(await drawerPage.$eval('#pp-glossary-popup', node => {const r=node.getBoundingClientRect(), d=node.parentElement.getBoundingClientRect();return r.top>=d.top&&r.bottom<=d.bottom&&r.bottom<=innerHeight;}), 'native modal fallback remains visible inside the non-inert dialog');
      await drawerPage.keyboard.press('Tab');
      assert.equal(await drawerPage.evaluate(() => document.activeElement.id), 'pp-glossary-close');
      await drawerPage.keyboard.press('Tab');
      assert.equal(await drawerPage.evaluate(() => document.activeElement.id), 'pp-glossary-full');
      await drawerPage.keyboard.press('Escape');
      assert.ok(await drawerPage.evaluate(() => document.activeElement.matches('#native-dialog [data-pp-glossary]')));
    }
    await drawerPage.close();
  }
  console.log('PASS: transformed mobile drawers and native-modal legacy fallback retain visible keyboard-accessible popups.');
  assert.deepEqual(errors, []);
  console.log('PASS: touch previews, accessible dismiss, viewport geometry, full-entry navigation and zero browser errors.');
} finally {
  if (browser) await browser.close();
  await new Promise(resolve => server.close(resolve));
}

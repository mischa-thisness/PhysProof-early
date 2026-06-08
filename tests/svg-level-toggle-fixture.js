#!/usr/bin/env node
//
// Deterministic verification of the tri-level SVG selector mechanism.
//
// Instead of driving the 1.6MB live SPA (which holds long-poll connections open
// and is flaky under headless Chromium in CI), this mounts the *real* moving
// parts in isolation and exercises them in a real browser layout engine:
//   - the real CSS              (dashboard/src/styles/base.js  -> BASE_CSS)
//   - the real toggle JS block  (dashboard/src/html/shell.js   -> pp* funcs)
//   - the real variant data     (heartbeats.json entry #304)
// So the computed display:none/block switch, the active-button class, the body
// attribute, and localStorage persistence are all verified against the genuine
// source — nothing is reimplemented.
//
const fs = require('fs');
const path = require('path');
const http = require('http');
const puppeteer = require('puppeteer');

const ROOT = path.resolve(__dirname, '..');

// ---- 1. real CSS -----------------------------------------------------------
const baseSrc = fs.readFileSync(path.join(ROOT, 'dashboard/src/styles/base.js'), 'utf8');
const cssStart = baseSrc.indexOf('`', baseSrc.indexOf('BASE_CSS')) + 1;
const cssEnd = baseSrc.indexOf('`', cssStart);
const BASE_CSS = baseSrc.slice(cssStart, cssEnd);
if (!/pp-lvl-intuitive/.test(BASE_CSS)) { console.error('FATAL: BASE_CSS extraction missed pp-lvl rules'); process.exit(2); }

// ---- 2. real toggle JS block ----------------------------------------------
const shellSrc = fs.readFileSync(path.join(ROOT, 'dashboard/src/html/shell.js'), 'utf8');
const jsStart = shellSrc.indexOf('function ppGetSvgLevel()');
const jsEnd = shellSrc.indexOf('function hbSvgHtml(e)');
const PP_JS = shellSrc.slice(jsStart, jsEnd);
for (const fn of ['ppSetSvgLevel', 'ppSvgLevelControl', 'ppHasVariantContent', 'ppSvgSlotsHtml', 'ppResolveDesktop', 'ppSvgLevelInit']) {
  if (!PP_JS.includes(fn)) { console.error('FATAL: pp* JS block missing ' + fn); process.exit(2); }
}

// ---- 3. real #304 variant data --------------------------------------------
const hb = JSON.parse(fs.readFileSync(path.join(ROOT, 'heartbeats.json'), 'utf8'));
const entry304 = (hb.entries || []).find(e => String(e.n) === '304' && e.svg_variants);
if (!entry304) { console.error('FATAL: entry #304 with svg_variants not found in heartbeats.json'); process.exit(2); }

const html = '<!doctype html><html><head><meta charset="utf-8"><style>' + BASE_CSS + '</style></head>'
  + '<body><div id="ctl-mount"></div><div id="card-mount"></div>'
  + '<script>window.__E304__ = ' + JSON.stringify(entry304) + ';</' + 'script>'
  + '<script>' + PP_JS + '</' + 'script>'
  + '<script>'
  + 'document.getElementById("ctl-mount").innerHTML = ppSvgLevelControl();'
  + 'document.getElementById("card-mount").innerHTML = '
  + '  \'<article class="hb-card"><div class="hb-card-head"><span class="hb-card-n">#304</span></div>\''
  + '  + \'<div class="hb-card-svg">\' + ppSvgSlotsHtml(window.__E304__) + \'</div></article>\';'
  + 'ppSetSvgLevel(ppGetSvgLevel());'  // re-sync active button to whatever level is current
  + '</' + 'script></body></html>';

let pass = 0, fail = 0;
function check(name, cond, detail) {
  if (cond) { console.log('  ✓ ' + name); pass++; }
  else { console.log('  ✗ ' + name + (detail ? '  -- ' + detail : '')); fail++; }
}

function probe() {
  function vis(sel) {
    const el = document.querySelector(sel);
    if (!el) return false;
    const cs = getComputedStyle(el);
    return cs.display !== 'none' && cs.visibility !== 'hidden';
  }
  function visibleSvgSig() {
    const lv = document.body.getAttribute('data-pp-level');
    const slot = document.querySelector('.pp-lvl-' + lv);
    if (!slot) return 'NO-SLOT';
    let chosen = '';
    slot.querySelectorAll('svg').forEach(function (g) { if (g.offsetParent !== null && !chosen) chosen = g.outerHTML; });
    if (!chosen) { const f = slot.querySelector('svg'); chosen = f ? f.outerHTML : ''; }
    let h = 0; for (let i = 0; i < chosen.length; i++) h = (h * 31 + chosen.charCodeAt(i)) | 0;
    return h + ':' + chosen.length;
  }
  const on = [];
  document.querySelectorAll('.pp-lvl-btn.pp-lvl-on').forEach(b => on.push(b.getAttribute('data-pplevel')));
  return {
    bodyLevel: document.body.getAttribute('data-pp-level'),
    onButtons: on,
    btnLabels: Array.from(document.querySelectorAll('.pp-lvl-ctl .pp-lvl-btn')).map(b => b.getAttribute('data-pplevel')),
    visI: vis('.pp-lvl-intuitive'), visU: vis('.pp-lvl-undergrad'), visG: vis('.pp-lvl-grad'),
    svgSig: visibleSvgSig(),
    stored: (function () { try { return localStorage.getItem('ppSvgLevel'); } catch (_) { return 'ERR'; } })(),
    nSlots: document.querySelectorAll('.pp-lvl').length
  };
}

async function clickLevel(page, lvl) {
  await page.evaluate(function (l) {
    const b = document.querySelector('.pp-lvl-btn[data-pplevel="' + l + '"]');
    if (b) b.click();
  }, lvl);
  await new Promise(r => setTimeout(r, 60));
}

(async function main() {
  console.log('Tri-level SVG selector — isolated-mechanism verification');
  console.log('CSS  : real BASE_CSS (' + BASE_CSS.length + ' chars)');
  console.log('JS   : real pp* block (' + PP_JS.length + ' chars)');
  console.log('Data : heartbeats.json #304 ("' + (entry304.title || '') + '")\n');

  // Serve the fixture from a real http origin so localStorage is available
  // (opaque about:blank / data: / file: origins block it in headless Chromium).
  const server = http.createServer(function (req, res) {
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(html);
  });
  await new Promise(function (r) { server.listen(0, '127.0.0.1', r); });
  const PORT = server.address().port;
  const URL = 'http://127.0.0.1:' + PORT + '/';

  const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox', '--disable-setuid-sandbox'] });
  try {
    const page = await browser.newPage();
    await page.setViewport({ width: 1400, height: 900 }); // desktop ( >1023px )
    // clean slate so the "no localStorage => undergrad default" assertion is real
    await page.goto(URL, { waitUntil: 'load' });
    await page.evaluate(function () { try { localStorage.clear(); } catch (_) {} });
    await page.reload({ waitUntil: 'load' });
    await page.waitForSelector('.pp-lvl-ctl .pp-lvl-btn', { timeout: 5000 });

    console.log('[A] Default state (no stored level => undergrad)');
    let s = await page.evaluate(probe);
    check('3 buttons [intuitive,undergrad,grad]', JSON.stringify(s.btnLabels) === '["intuitive","undergrad","grad"]', JSON.stringify(s.btnLabels));
    check('3 .pp-lvl slots mounted', s.nSlots === 3, 'n=' + s.nSlots);
    check('body[data-pp-level] = undergrad', s.bodyLevel === 'undergrad', s.bodyLevel);
    check('active button = [undergrad]', JSON.stringify(s.onButtons) === '["undergrad"]', JSON.stringify(s.onButtons));
    check('only undergrad slot visible', s.visU && !s.visI && !s.visG, `i=${s.visI} u=${s.visU} g=${s.visG}`);
    const sigU = s.svgSig;

    console.log('\n[B] Click grad');
    await clickLevel(page, 'grad');
    s = await page.evaluate(probe);
    check('body[data-pp-level] = grad', s.bodyLevel === 'grad', s.bodyLevel);
    check('active button = [grad]', JSON.stringify(s.onButtons) === '["grad"]', JSON.stringify(s.onButtons));
    check('only grad slot visible', s.visG && !s.visI && !s.visU, `i=${s.visI} u=${s.visU} g=${s.visG}`);
    check('visible SVG changed vs undergrad', s.svgSig !== sigU, `grad=${s.svgSig} undergrad=${sigU}`);
    const sigG = s.svgSig;

    console.log('\n[C] Click intuitive');
    await clickLevel(page, 'intuitive');
    s = await page.evaluate(probe);
    check('body[data-pp-level] = intuitive', s.bodyLevel === 'intuitive', s.bodyLevel);
    check('active button = [intuitive]', JSON.stringify(s.onButtons) === '["intuitive"]', JSON.stringify(s.onButtons));
    check('only intuitive slot visible', s.visI && !s.visU && !s.visG, `i=${s.visI} u=${s.visU} g=${s.visG}`);
    check('visible SVG distinct from grad AND undergrad', s.svgSig !== sigG && s.svgSig !== sigU, s.svgSig);
    check('localStorage persisted = intuitive', s.stored === 'intuitive', s.stored);

    console.log('\n[D] Persistence: reload with stored level');
    await page.evaluate(function () { try { localStorage.setItem('ppSvgLevel', 'grad'); } catch (_) {} });
    await page.reload({ waitUntil: 'load' });
    await page.waitForSelector('.pp-lvl-ctl .pp-lvl-btn', { timeout: 5000 });
    s = await page.evaluate(probe);
    check('stored grad applied to body on load', s.bodyLevel === 'grad', s.bodyLevel);
    check('stored grad => grad slot visible', s.visG && !s.visI && !s.visU, `i=${s.visI} u=${s.visU} g=${s.visG}`);
    check('stored grad => grad button active', JSON.stringify(s.onButtons) === '["grad"]', JSON.stringify(s.onButtons));

    console.log('\n[E] Invalid level is rejected (guard in ppSetSvgLevel)');
    await page.evaluate(function () { ppSetSvgLevel('phd'); });
    s = await page.evaluate(probe);
    check('invalid "phd" ignored, stays grad', s.bodyLevel === 'grad' && s.stored === 'grad', `body=${s.bodyLevel} stored=${s.stored}`);

    console.log('\n[F] ppHasVariantContent gate (decides whether a panel shows the toggle)');
    const g = await page.evaluate(function (e304) {
      return {
        nullList: ppHasVariantContent(null),
        empty: ppHasVariantContent([]),
        noSvg: ppHasVariantContent([{ n: 1 }]),
        flatSvgOnly: ppHasVariantContent([{ n: 1, svg: '<svg/>' }]),
        hasVariant: ppHasVariantContent([{ svg_variants: { grad: { desktop: '<svg/>' } } }]),
        mixed: ppHasVariantContent([{ n: 1, svg: '<svg/>' }, e304]),
        e304: ppHasVariantContent([e304])
      };
    }, entry304);
    check('null list => false', g.nullList === false);
    check('empty list => false', g.empty === false);
    check('entry without svg => false', g.noSvg === false);
    check('legacy flat svg (no variants) => false', g.flatSvgOnly === false);
    check('entry with svg_variants => true', g.hasVariant === true);
    check('mixed list with one variant entry => true', g.mixed === true);
    check('real #304 => true', g.e304 === true);

    console.log('\n----------------------------------------');
    console.log('RESULT: ' + pass + ' passed, ' + fail + ' failed');
    await browser.close();
    server.close();
    process.exit(fail === 0 ? 0 : 1);
  } catch (e) {
    console.error('FATAL: ' + (e && e.stack || e));
    await browser.close();
    server.close();
    process.exit(2);
  }
})();
